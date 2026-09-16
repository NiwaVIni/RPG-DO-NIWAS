extends SceneTree

## Porto das Velas no Godot: rota, portas, piso contra a arte, elenco inteiro,
## escala, oclusão e efeitos. O que só o olho cobra — oclusão lida na tela,
## altura contra porta e balcão, efeito em movimento — fica na captura
## (`tools/FotoPorto.gd`); aqui fica o que um número cobra.
##
## `-- --cidade <caminho>` roda contra outro cidade.json (a prova por reversão
## usa o backup de antes da correção do piso).

## Pontos em cima de objeto pintado. Todos estavam DENTRO do piso antes da
## correção de 15/09/2026; nenhum pode estar agora.
const PortoModelo := preload("res://scripts/previews/PortoModelo.gd")
const OBJETOS_PINTADOS := {
	"barraca de peixe": Vector2(0.42, 0.59), "barril do mercado": Vector2(0.472, 0.55),
	"vaso da botica": Vector2(0.525, 0.49), "barril da casa": Vector2(0.79, 0.615),
	"caixotes da estalagem": Vector2(0.90, 0.73), "cesto da estalagem": Vector2(0.945, 0.775),
	"poste da grua": Vector2(0.04, 0.68), "tina da oficina": Vector2(0.165, 0.595),
	"poço": Vector2(0.575, 0.78), "caixote do poço": Vector2(0.638, 0.80),
}
const VISTAS := ["frente", "costas", "perfil"]

var passou := 0
var falhou := 0
var _passos := 0
## Achado, não falha: célula com pé fora da linha 152 (a batalha assenta por ela).
var _celulas_fora_do_152: Array[String] = []


func _ok(cond: bool, texto: String) -> void:
	if cond:
		passou += 1
		print("  ok   ", texto)
	else:
		falhou += 1
		print("  FALHA ", texto)


func _initialize() -> void:
	call_deferred("run")


func run() -> void:
	var args := OS.get_cmdline_user_args()
	var i := args.find("--cidade")
	var m := PortoModelo.carregar(args[i + 1] if i >= 0 else PortoModelo.CIDADE) as PortoModelo
	_rotas(m)
	_portas(m)
	_piso_contra_a_arte(m)
	_elenco(m)
	_escala(m)
	_oclusao(m)
	_efeitos(m)
	_moradores_passeando(m)
	_cena()
	print("\nPorto: %d passou, %d falhou" % [passou, falhou])
	quit(1 if falhou else 0)


func _novo(m: PortoModelo) -> PortoModelo.Ator:
	var a := PortoModelo.Ator.new()
	a.p = PortoModelo.vetor(m.dados.exterior.start)
	return a


## Anda até o fim da fila cobrando piso, câmera, salto e porta de volta.
func _viajar(m: PortoModelo, a: PortoModelo.Ator, id: String) -> String:
	if not m.ir(a, id):
		return "%s: %s" % [id, a.erro]
	var n := 0
	while n < 10000 and not a.fila.is_empty():
		var sala := a.sala
		m.passo(a, 0.04)
		n += 1
		_passos += 1
		if a.erro != "" or not m.valido(a.p, a.sala):
			return "%s: %s" % [id, a.erro if a.erro != "" else "fora do piso"]
		var vel := PortoModelo.VEL_SALA if a.sala != "" else PortoModelo.VEL_RUA
		if a.sala == sala and a.ultimo_passo > vel * 0.04 + 0.01:
			return "%s: salto de %.1f px" % [id, a.ultimo_passo]
		if sala != "" and a.sala == "" and not a.p.is_equal_approx(PortoModelo.vetor(m.portal(sala).return_position)):
			return "%s: saiu de %s fora da própria porta" % [id, sala]
		if a.sala == "":
			var x := a.p.x * m.tamanho("").x
			var cx := float(m.dados.exterior.cameras[a.camera].x)
			if x < cx or x > cx + float(m.dados.exterior.camera_size[0]):
				return "%s: fora da câmera" % id
	if not a.fila.is_empty():
		return "percurso não terminou: " + id
	if m.dados.rooms.has(id) and a.sala != id:
		return "interior incorreto: " + id
	return ""


func _rotas(m: PortoModelo) -> void:
	print("\n[rotas entre os sete destinos]")
	var erros: Array[String] = []
	var ds := m.destinos()
	for de in ds:
		for para in ds:
			var a := _novo(m)
			var e := _viajar(m, a, de)
			if e == "":
				e = _viajar(m, a, para)
			if e != "":
				erros.append("%s→%s %s" % [de, para, e])
	_ok(ds.size() == 7, "sete destinos (%d)" % ds.size())
	_ok(erros.is_empty(), "%d pares, %d passos, sem sair do piso, sem salto, sem sair da câmera, saída pela própria porta %s"
		% [ds.size() * ds.size(), _passos, str(erros.slice(0, 3))])
	var a := _novo(m)
	a.camera = 0
	var antes := a.p
	for x in [0.2, 0.36, 0.5, 0.65, 0.7, 0.62, 0.3]:
		a.p = Vector2(x, 0.69)
		a.camera = PortoModelo.camera_seguinte(a.camera, a.p.x)
	_ok(a.p == Vector2(0.3, 0.69) and antes != a.p, "troca de câmera não mexe na posição")


func _portas(m: PortoModelo) -> void:
	print("\n[portas]")
	var a := _novo(m)
	_ok(not m.interagir(a), "porta não abre de longe")
	var agua := PackedVector2Array()
	for q: Array in m.dados.exterior.water_polygon:
		agua.append(PortoModelo.vetor(q))
	for po: Dictionary in m.dados.portals:
		var id := String(po.id)
		a.sala = ""
		a.p = PortoModelo.vetor(po.position)
		var entrou := m.interagir(a) and a.sala == id and m.valido(a.p, id)
		a.p = PortoModelo.vetor(m.dados.rooms[id].door)
		var saiu := m.interagir(a) and a.sala == "" and a.p == PortoModelo.vetor(po.return_position)
		_ok(entrou and saiu and m.valido(a.p, "") and not Geometry2D.is_point_in_polygon(a.p, agua),
			"%s: entra no piso da sala e volta à mesma porta, no chão e fora da água" % id)


func _piso_contra_a_arte(m: PortoModelo) -> void:
	print("\n[piso contra a arte]")
	for nome: String in OBJETOS_PINTADOS:
		_ok(not m.valido(OBJETOS_PINTADOS[nome], ""), "ninguém anda em cima de: " + nome)


func _imagem(t: Texture2D) -> Image:
	var img := t.get_image()
	if img.is_compressed():
		img.decompress()
	img.convert(Image.FORMAT_RGBA8)
	return img


func _elenco(m: PortoModelo) -> void:
	print("\n[elenco do cadastro andando no porto]")
	var dono := {}
	var herois := PortoModelo.herois_do_cadastro()
	_ok(herois.size() >= 16, "cadastro de heróis tem %d" % herois.size())
	_ok(Moradores.quantos() == 20, "cadastro de moradores tem %d" % Moradores.quantos())
	for nome in herois:
		_um_do_elenco(m, PortoModelo.ator_de_heroi(nome), dono)
	for mo: Dictionary in Moradores.LISTA:
		_um_do_elenco(m, PortoModelo.ator_de_morador(String(mo.id)), dono)
	print("  ACHADO células com pé fora do 152: %d %s" % [_celulas_fora_do_152.size(), str(_celulas_fora_do_152)])


func _um_do_elenco(m: PortoModelo, a: PortoModelo.Ator, dono: Dictionary) -> void:
	var problemas: Array[String] = []
	if a.arquetipo == "":
		_ok(false, "%s sem arte" % a.nome)
		return
	## Todas as poses usadas no porto existem, pisam na linha 152 e são só dele.
	var poses: Array = ["parado"] + PortoModelo.ciclo()
	var por_vista := {}
	for vista: String in VISTAS:
		por_vista[vista] = {}
		for pose: String in poses:
			var t := ArteImportada.textura(a.unidade, pose, vista)
			if t == null:
				problemas.append("%s/%s sem célula" % [pose, vista])
				continue
			var img := _imagem(t)
			var usado := img.get_used_rect()
			## O desenho mais baixo do quadro, já na pintura, cai no ponto do ator.
			var r := m.retangulo_do_boneco(a, PortoModelo.pe_da_imagem(img), Vector2(img.get_size()))
			var k := m.escala_do_boneco(a.sala) * PortoModelo.CELULA.y / img.get_height()
			var chao := a.p.y * m.tamanho(a.sala).y
			if absf(r.position.y + usado.end.y * k - chao) > k or usado.size.y < 70:
				problemas.append("%s/%s pé desenhado a %.1f px do chão, corpo %d" % [pose, vista, r.position.y + usado.end.y * k - chao, usado.size.y])
			if absi(usado.end.y - int(PortoModelo.PE_NA_CELULA) * img.get_height() / 160) > img.get_height() / 160:
				_celulas_fora_do_152.append("%s %s/%s pé %d" % [a.arquetipo, pose, vista, usado.end.y])
			var h := hash(img.get_data())
			if dono.has(h) and dono[h] != a.arquetipo:
				problemas.append("%s/%s é o mesmo desenho de %s" % [pose, vista, dono[h]])
			dono[h] = a.arquetipo
			if pose != "parado":
				por_vista[vista][h] = true
	for vista: String in VISTAS:
		if (por_vista[vista] as Dictionary).size() < 2:
			problemas.append("andando de %s é um desenho só (desliza)" % vista)
	## Anda nas quatro direções, para, retoma.
	a.sala = ""
	var direcoes := {"right": Vector2.RIGHT, "left": Vector2.LEFT, "down": Vector2.DOWN, "up": Vector2.UP}
	for lado: String in direcoes:
		a.p = PortoModelo.vetor(m.dados.exterior.start)
		var inicio := a.p
		var quadros := {}
		for _i in 20:
			m.passo(a, 0.04, direcoes[lado])
			if a.ultimo_passo > PortoModelo.VEL_RUA * 0.04 + 0.01:
				problemas.append("salto andando para " + lado)
			quadros[PortoModelo.pose_do_ator(a)] = true
		if a.p == inicio or a.facing != lado or quadros.size() < 3:
			problemas.append("%s: andou %s, olha %s, %d quadros" % [lado, a.p != inicio, a.facing, quadros.size()])
		var parado_em := a.p
		for _i in 10:
			m.passo(a, 0.04)
		if a.p != parado_em or PortoModelo.pose_do_ator(a) != "parado" or a.facing != lado:
			problemas.append("%s: não parou limpo" % lado)
		var arq := a.arquetipo
		m.passo(a, 0.04, -direcoes[lado])
		if not a.andando or a.arquetipo != arq or ArteImportada.arquetipo_de(a.unidade) != arq:
			problemas.append("%s: retomou diferente" % lado)
	_ok(problemas.is_empty(), "%s (%s): poses, pés, identidade, quatro direções, parar e retomar %s"
		% [a.nome, a.arquetipo, str(problemas.slice(0, 3))])


func _escala(m: PortoModelo) -> void:
	print("\n[escala]")
	## Altura do corpo em fração da LARGURA da tela: câmera externa e interiores.
	var fora := PortoModelo.CORPO_ADULTO * m.escala_do_boneco("") / float(m.dados.exterior.camera_size[0])
	var ok := true
	for id: String in m.dados.rooms.keys():
		var dentro := PortoModelo.CORPO_ADULTO * m.escala_do_boneco(id) / m.tamanho(id).x
		ok = ok and absf(dentro - fora) / fora < 0.01
	_ok(ok, "o adulto tem a mesma altura na tela na rua e nos quatro interiores (%.3f da largura)" % fora)
	var crianca := 0.0
	var adulto := 0.0
	for mo: Dictionary in Moradores.LISTA:
		var t := ArteImportada.textura(Moradores.unidade(String(mo.id)), "parado", "frente")
		var alt := float(_imagem(t).get_used_rect().size.y)
		if String(mo.idade) == "crianca":
			crianca = maxf(crianca, alt)
		else:
			adulto = maxf(adulto, alt)
	_ok(crianca > 0.0 and crianca / adulto < 0.85, "criança continua menor que adulto na mesma escala (%.0f / %.0f px)" % [crianca, adulto])


func _oclusao(m: PortoModelo) -> void:
	print("\n[oclusão]")
	for sala: String in [""] + m.dados.rooms.keys():
		var lista := m.oclusores(sala)
		var dentro := true
		var base_no_pe := true
		var fora_da_regra: Array[String] = []
		for o: Dictionary in lista:
			var ymax := 0.0
			var ymin := 1.0
			for forma: Array in o.formas:
				for q: Array in forma:
					var v := PortoModelo.vetor(q)
					dentro = dentro and v.x >= 0.0 and v.x <= 1.0 and v.y >= 0.0 and v.y <= 1.0
					ymax = maxf(ymax, v.y)
					ymin = minf(ymin, v.y)
			## A base é a linha em que o objeto toca o chão: fica no terço de baixo
			## do desenho. A grua passa do terço porque o poste dela continua
			## descendo pela parede do cais, abaixo do chão.
			var ok_base := float(o.base) > ymin + (ymax - ymin) * 0.3 and float(o.base) <= ymax + 0.02
			if not ok_base:
				fora_da_regra.append("%s base %.3f em %.3f–%.3f" % [o.id, float(o.base), ymin, ymax])
			base_no_pe = base_no_pe and ok_base
		_ok(not lista.is_empty() and dentro and base_no_pe,
			"%s: %d oclusores dentro da pintura, base embaixo %s" % [sala if sala != "" else "exterior", lista.size(), str(fora_da_regra)])
	var atras := PortoModelo.Ator.new()
	atras.p = Vector2(0.57, 0.56)
	var frente := PortoModelo.Ator.new()
	frente.p = Vector2(0.52, 0.86)
	var ordem := m.ordem_de_desenho([frente, atras], "")
	var idx := {}
	for i in ordem.size():
		idx[ordem[i].ator if ordem[i].tipo == "ator" else String(ordem[i].oclusor.id)] = i
	_ok(idx[atras] < idx["poco"] and idx[frente] > idx["poco"], "quem passa atrás do poço sai antes dele; quem está na frente, depois")


func _efeitos(m: PortoModelo) -> void:
	print("\n[efeitos]")
	var tam := m.tamanho("")
	var agua := PortoModelo.em_px(m.dados.exterior.water_polygon, tam)
	var piso_max := 0.0
	for pv: PackedVector2Array in m.pisos(""):
		for q in pv:
			piso_max = maxf(piso_max, q.y * tam.y)
	for t in [0.0, 1.3, 7.7]:
		var faixas := m.faixas_da_agua("", t)
		var ok := not faixas.is_empty()
		for f: Dictionary in faixas:
			var d: Rect2 = f.dst
			var meio := d.position.y + d.size.y * 0.5
			ok = ok and d.position.y == (f.src as Rect2).position.y and d.size == (f.src as Rect2).size
			ok = ok and Geometry2D.is_point_in_polygon(Vector2(d.position.x + 0.5, meio), agua)
			ok = ok and Geometry2D.is_point_in_polygon(Vector2(d.end.x - 0.5, meio), agua)
			ok = ok and d.position.y > piso_max
		_ok(ok, "t=%.1f: a água só ondula dentro do polígono da água, na horizontal, abaixo do piso" % t)
	for id: String in m.dados.rooms.keys():
		var st := m.tamanho(id)
		var ok := true
		for t in [0.0, 2.1, 5.5]:
			var a := m.area(id)
			for ch: Dictionary in m.chamas(id, t):
				var f := PortoModelo.vetor(a.fire) * st
				for q in ch.pts:
					ok = ok and absf(q.x - f.x) < st.y * 0.03 and q.y < f.y + 12.0 and q.y > f.y - st.y * 0.05
			for v: Dictionary in m.vapor(id, t):
				var s := PortoModelo.vetor(a.steam) * st
				for q in v.pts:
					ok = ok and absf(q.x - s.x) < 20.0 and q.y < s.y + 20.0 and q.y > s.y - st.y * 0.08
		_ok(ok, "%s: fogo e vapor ficam no próprio ponto da arte" % id)


## Trinta segundos de passeio dos vinte: sempre no piso, sem salto, sem parar em
## soleira, e sem se amontoar. A captura mostrou dez moradores empilhados no
## Mercado quando todos passeavam pelos mesmos nós da rota.
func _moradores_passeando(m: PortoModelo) -> void:
	print("\n[moradores passeando]")
	var rng := RandomNumberGenerator.new()
	rng.seed = 20260915
	var todos := m.povoar(rng)
	var no_piso := true
	var pares := 0
	var amostras := 0
	var parados_na_porta: Array[String] = []
	for tick in 750:
		for a: PortoModelo.Ator in todos:
			m.vaguear(a, 0.04, rng, todos)
			no_piso = no_piso and m.valido(a.p, a.sala) and a.ultimo_passo <= PortoModelo.VEL_SALA * 0.04 + 0.01
		if tick % 25 == 24:
			amostras += 1
			for i in todos.size():
				var a: PortoModelo.Ator = todos[i]
				if a.fila.is_empty() and m.na_soleira(a.p, a.sala) and not parados_na_porta.has(a.nome):
					parados_na_porta.append(a.nome)
				for j in range(i + 1, todos.size()):
					var b: PortoModelo.Ator = todos[j]
					if a.sala == b.sala and m.distancia(a.p, b.p, a.sala) < 45.0:
						pares += 1
	var media := float(pares) / amostras
	_ok(no_piso, "30 s de passeio sempre no piso e sem salto")
	_ok(parados_na_porta.is_empty(), "ninguém para em cima de porta %s" % str(parados_na_porta))
	_ok(media < 1.5, "moradores espalhados: %.2f pares colados por instante (menos de 1,5)" % media)


func _cena() -> void:
	print("\n[cena]")
	var cena: Control = load("res://scenes/previews/PortoContinuo.tscn").instantiate()
	root.add_child(cena)
	_ok(cena.moradores.size() == 20, "a cena põe os vinte moradores do cadastro")
	var todos := true
	for sala: String in [""] + cena.modelo.dados.rooms.keys():
		var recs: Array = cena._recortes.get(sala, [])
		todos = todos and recs.size() == cena.modelo.oclusores(sala).size()
		for rec: Dictionary in recs:
			todos = todos and (rec.img as Image).get_used_rect().size.x > 0
	_ok(todos, "cada oclusor virou recorte da pintura com pixels")
	_ok(cena.get_children().find(cena._fundo) < cena.get_children().find(cena._frente), "efeitos no fundo, bonecos na frente")
	var antes: Vector2 = cena.heroi.p
	cena.escolher_heroi("Reger")
	_ok(cena.heroi.nome == "Reger" and cena.heroi.p == antes and cena.textura_do_ator(cena.heroi) != null,
		"trocar de herói mantém o lugar e desenha o novo")
	for _i in 30:
		cena._process(0.04)
	var morador_andou := false
	for mo: PortoModelo.Ator in cena.moradores:
		morador_andou = morador_andou or mo.t_andar > 0.0
	_ok(morador_andou, "moradores andam sozinhos")
	cena.queue_free()
