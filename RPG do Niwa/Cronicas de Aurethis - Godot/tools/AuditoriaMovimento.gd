extends Node

## Auditoria da movimentação de TODO MUNDO que anda: os dezesseis, os moradores
## e o bestiário inteiro — e, no fim, os moradores dentro das vilas, andando pelo
## relógio do próprio jogo.
##
## Os testes de caminhada que já existem cobram a TABELA
## (`ArteImportada.textura`) e só dos dezesseis. Moradores só eram cobrados por
## mudar de casa, e monstro nenhum por mexer as pernas. Aqui a unidade anda de
## verdade e o que se lê, a cada quadro, é a textura que está NA PLACA — o que o
## jogador vê, venha ela da folha desenhada ou do gerador.
##
##   godot --headless --path . --fixed-fps 60 res://tools/AuditoriaMovimento.tscn
##   ... -- --grupo herois|moradores|monstros|vila
##
## `--fixed-fps 60` não é enfeite: sem ele o delta é o relógio de parede, o
## headless corre, e um passo inteiro cabe em dois quadros — a contagem de
## imagens sairia baixa por AMOSTRAGEM, e não por defeito.

const DIRECOES := {
	"frente": Vector2i(0, 1), "costas": Vector2i(0, -1),
	"direita": Vector2i(1, 0), "esquerda": Vector2i(-1, 0),
}
## Três casas é caminhada; seis é corrida (`UnitSprite3D.CASAS_PARA_CORRER`).
const CASAS_ANDAR := 3
const CASAS_CORRER := 6
## Menos de três desenhos num trecho de caminhada é o boneco deslizando.
const MIN_IMAGENS := 3
const QUADROS_OCIOSO := 150
const LIMITE := 900
## Vinte segundos de vila: com pausa de 1,6 a 4,2 s, dá de quatro a doze passos
## por morador. Quem não der nenhum está preso.
const QUADROS_VILA := 1200
const PASTA := "res://capturas/_auditoria_movimento/"
const ALTURA_TIRA := 160

var _g: BattleGrid
var _terreno: TerrainBuilder
var _inicio := Vector2i(-1, -1)
var _hash_de := {}
var _relatorio: Array[String] = []
var _falhas_total := 0
var _folhas := {}


func _ready() -> void:
	var grupo := "tudo"
	var args := OS.get_cmdline_user_args()
	var i := args.find("--grupo")
	if i >= 0 and i + 1 < args.size():
		grupo = args[i + 1]
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(PASTA))

	_g = BattleGrid.new()
	_g.carregar(TerrainMaps.obter("vaelthar")["mapa"])
	_terreno = TerrainBuilder.new()
	add_child(_terreno)
	_terreno.construir(_g)
	_inicio = _trecho_plano(CASAS_CORRER)
	if _inicio.x < 0:
		print("SEM TRECHO PLANO de %d casas em vaelthar" % CASAS_CORRER)
		get_tree().quit(1)
		return

	if grupo in ["tudo", "herois"]:
		_titulo("HEROIS")
		for nome: String in Identidades.nomes():
			await _auditar("herois", nome, UnitFactory.do_personagem(nome, 8))
	if grupo in ["tudo", "moradores"]:
		_titulo("MORADORES (arquetipos)")
		for k in range(Moradores.quantos()):
			var id := String(Moradores.de(k)["id"])
			await _auditar("moradores", id, Moradores.unidade(id))
	if grupo in ["tudo", "monstros"]:
		_titulo("MONSTROS")
		var familias_vistas := {}
		var arquivos := Array(DirAccess.get_files_at("res://data/enemies/"))
		arquivos.sort()
		for arq: String in arquivos:
			if not arq.ends_with(".tres"):
				continue
			var ed := load("res://data/enemies/" + arq) as EnemyData
			if ed == null:
				_falha("monstros", arq, "o .tres nao carrega como EnemyData")
				continue
			var primeiro := not familias_vistas.has(ed.family)
			familias_vistas[ed.family] = true
			await _auditar("monstros", "%s [%s]" % [ed.enemy_name, ed.family],
				UnitFactory.do_inimigo(ed), primeiro)
	if grupo in ["tudo", "vila"]:
		_titulo("VILAS (moradores passeando pelo relogio do jogo)")
		await _auditar_vilas()

	for g: String in _folhas:
		_salvar_folha(g, _folhas[g])
	_titulo("RESUMO: %d falha(s)" % _falhas_total)
	var f := FileAccess.open(PASTA + "relatorio_%s.txt" % grupo, FileAccess.WRITE)
	if f != null:
		f.store_string("\n".join(_relatorio) + "\n")
		f.close()
	get_tree().quit(1 if _falhas_total > 0 else 0)


## Uma fileira reta e plana: degrau no meio trocaria o ciclo pela escalada, e a
## medida seria de outra coisa.
func _trecho_plano(n: int) -> Vector2i:
	for y in range(_g.height):
		for x in range(_g.width - n + 1):
			var h := _g.altura(Vector2i(x, y))
			var ok := true
			for k in range(n):
				var c := Vector2i(x + k, y)
				if not _g.pisavel(c) or _g.altura(c) != h:
					ok = false
					break
			if ok:
				return Vector2i(x, y)
	return Vector2i(-1, -1)


func _auditar(grupo: String, rotulo: String, u: TacticalUnit, na_folha := true) -> void:
	if u == null:
		_falha(grupo, rotulo, "a unidade nao monta (null)")
		return
	var s := UnitSprite3D.new()
	add_child(s)
	u.cell = _inicio
	u.facing = DIRECOES["frente"]
	s.montar(u, _terreno)
	var erros: Array[String] = []
	var avisos: Array[String] = []

	## Parado: dois tempos, senão é estátua.
	await _quadros(2)
	var ociosas := {}
	## Parado, o pé fica NO CHÃO: o nó não pode sair da base (cliente,
	## 13/09/2026, "flutuam no chão quando estão parados"). A respiração é do
	## desenho, e é cobrada logo abaixo pelas duas imagens.
	var flutuou := 0.0
	var texturas_paradas := {}
	for _q in range(QUADROS_OCIOSO):
		await get_tree().process_frame
		ociosas[_hash(s._placa.texture)] = true
		texturas_paradas[_hash(s._placa.texture)] = s._placa.texture
		flutuou = maxf(flutuou, absf(s.position.y - s._base.y))
	if ociosas.size() < 2:
		erros.append("parado sem respiro (%d imagem)" % ociosas.size())
	if flutuou > 0.001:
		erros.append("parado FLUTUA: o corpo sai %.3f do chão" % flutuou)
	var tex0 := s._placa.texture
	var altura_mundo := 0.0
	if tex0 != null:
		altura_mundo = float(tex0.get_image().get_used_rect().size.y) * s._placa.pixel_size
	var fonte := "gerador"
	if ArteImportada.textura(u, "parado", "frente") != null:
		fonte = "folha:" + ArteImportada.arquetipo_de(u)

	## Nenhuma pose desenhada traz sombra pintada: o jogo desenha a sombra
	## (cliente, 15/09/2026, poses do Ronin). Lido na PLACA, pose a pose.
	##
	## Lido NO MESMO quadro do `definir_pose`: ele repinta na hora, e no quadro
	## seguinte o ocioso devolve o parado — esperar dois quadros media o parado
	## seis vezes.
	if fonte.begins_with("folha") and grupo == "herois":
		var com_sombra: Array[String] = []
		for pose: String in ["parado", "preparo", "ataque", "dano_b", "derrota", "magia"]:
			s.definir_pose(pose)
			var tp := s._placa.texture
			if tp != null and _sombra_pintada(tp.get_image()):
				com_sombra.append(pose)
		s.definir_pose("parado")
		await _quadros(2)
		if not com_sombra.is_empty():
			erros.append("sombra pintada nas poses %s" % str(com_sombra))

	var tiras: Array[Texture2D] = []
	var todas_andando: Array[Texture2D] = []
	var por_modo := {}
	var contagem: Array[String] = []
	for modo: String in ["andar", "correr"]:
		var casas := CASAS_ANDAR if modo == "andar" else CASAS_CORRER
		por_modo[modo] = {}
		var linha: Array[String] = []
		for dir: String in DIRECOES:
			var r: Dictionary = await _andar(s, u, DIRECOES[dir], casas)
			var tag := "%s/%s" % [modo, dir]
			var n: int = (r["imagens"] as Array).size()
			todas_andando.append_array(r["imagens"])
			linha.append("%s %d" % [dir.substr(0, 3), n])
			(por_modo[modo] as Dictionary)[dir] = r["assinatura"]
			if n < MIN_IMAGENS:
				erros.append("%s: so %d imagem(ns) distinta(s) — desliza" % [tag, n])
			if int(r["nulas"]) > 0:
				erros.append("%s: %d quadro(s) SEM textura" % [tag, r["nulas"]])
			if (r["alturas"] as Dictionary).size() > 1:
				erros.append("%s: mistura folha e gerador no meio do passo (alturas %s)"
					% [tag, (r["alturas"] as Dictionary).keys()])
			if int(r["vista_errada"]) > 0:
				erros.append("%s: %d quadro(s) com a vista errada" % [tag, r["vista_errada"]])
			if not bool(r["terminou"]):
				erros.append("%s: nao terminou de andar em %d quadros" % [tag, LIMITE])
			elif not bool(r["chegou"]):
				erros.append("%s: terminou fora da casa de destino" % tag)
			if not String(r["pose_final"]).begins_with("parado"):
				erros.append("%s: ficou travado na pose '%s'" % [tag, r["pose_final"]])
			if bool(r["correu"]) != (modo == "correr"):
				erros.append("%s: o modo saiu trocado (correu=%s)" % [tag, r["correu"]])
			if modo == "andar" and dir in ["frente", "direita"]:
				tiras.append_array(r["imagens"])
		contagem.append("%s[%s]" % [modo, ", ".join(linha)])
	## O pé fica na linha 152 em todo quadro desenhado, parado e andando (DIRETOR,
	## 15/09/2026). O nó pode estar na base e o DESENHO não: quadro com o pé em 148
	## ou 156 fazia o boneco subir e afundar a cada passo (Reger e Léo de costas,
	## Thauan e Lucca de perfil), e o parado do Ronin trazia sombra pintada até 150.
	## Só gente de folha 128x160; o bestiário assenta de outro jeito.
	if fonte.begins_with("folha") and grupo in ["herois", "moradores"]:
		var pes := {}
		for t: Texture2D in texturas_paradas.values() + todas_andando:
			## Célula 1x (160 linhas) pisa no 152; HD (320) no 304.
			if t != null and t.get_height() in [160, 320]:
				var pe := t.get_image().get_used_rect().end.y
				if absi(pe - 152 * t.get_height() / 160) > t.get_height() / 160:
					pes[pe] = true
		if not pes.is_empty():
			erros.append("pé fora do chão (linha 152): quadro(s) com o pé em %s" % str(pes.keys()))
	## PASSADA PELA SETA (cliente, 17/09/2026). O jogador anda uma casa por chamada
	## encadeada. Não pode aparecer quadro de parado entre as casas, e as pernas
	## têm de alternar: o ciclo ímpar (`salto2`) tem de tocar.
	if grupo in ["herois", "moradores"]:
		var r_seta: Dictionary = await _andar_pela_seta(s, u, DIRECOES["direita"], CASAS_CORRER)
		if int(r_seta["paradas"]) > 0:
			erros.append("seta: %d quadro(s) PARADO no meio da caminhada" % r_seta["paradas"])
		if not bool(r_seta["alterna"]):
			erros.append("seta: a passada não alterna o pé (poses %s)" % str(r_seta["poses"]))
	for dir: String in DIRECOES:
		if (por_modo["andar"] as Dictionary)[dir] == (por_modo["correr"] as Dictionary)[dir]:
			avisos.append("andar e correr mostram os MESMOS desenhos em %s" % dir)

	s.queue_free()
	await get_tree().process_frame

	var estado := "OK " if erros.is_empty() else "ERRO"
	_linha("  [%s] %-34s %-26s alt %.2f  %s" % [estado, rotulo, fonte, altura_mundo,
		"  ".join(contagem)])
	for e in erros:
		_falha(grupo, rotulo, e)
	for a in avisos:
		_linha("         aviso: " + a)
	if na_folha:
		if not _folhas.has(grupo):
			_folhas[grupo] = []
		(_folhas[grupo] as Array).append(tiras)


## A sombra pintada nas três linhas de baixo do desenho: a BORDA azulada clara
## (133,148,173) e o MIOLO cinza-esverdeado (74,81,79) juntos. Contar só a cor do
## miolo confundia bota escura (Niwa, Thauan) com sombra; a borda só aparece na
## sombra. Medido nas células de todos os heróis: sombra do Ronin dá borda 5 a 27
## e miolo 24 a 89; nenhum outro herói tem borda.
static func _sombra_pintada(img: Image) -> bool:
	if img.is_compressed():
		img.decompress()
	var fim := img.get_used_rect().end.y
	var borda := 0
	var miolo := 0
	for y in range(maxi(0, fim - 3), fim):
		for x in img.get_width():
			var p := img.get_pixel(x, y)
			if p.a < 0.5:
				continue
			if absi(p.r8 - 133) <= 12 and absi(p.g8 - 148) <= 12 and absi(p.b8 - 173) <= 12:
				borda += 1
			if absi(p.r8 - 74) <= 6 and absi(p.g8 - 81) <= 6 and absi(p.b8 - 79) <= 6:
				miolo += 1
	return borda >= 4 and miolo >= 20


## Anda `casas` casas UMA POR CHAMADA encadeada, como a seta segurada, e conta
## os quadros parados no meio e as poses de caminhada vistas.
func _andar_pela_seta(s: UnitSprite3D, u: TacticalUnit, f: Vector2i, casas: int) -> Dictionary:
	u.facing = f
	u.cell = _inicio
	s.ir_para(_inicio, true)
	s.definir_pose("parado")
	await _quadros(20)
	var dados := 0
	var paradas := 0
	var poses := {}
	var q := 0
	while q < LIMITE:
		if not s.andando() and dados < casas:
			s.andar([u.cell, u.cell + f], true)
			u.cell += f
			dados += 1
		await get_tree().process_frame
		q += 1
		var p := s.pose_atual()
		if dados >= casas and not s.andando():
			break
		poses[p] = true
		if p.begins_with("parado"):
			paradas += 1
	await _quadros(30)
	return {"paradas": paradas, "poses": poses.keys(),
		"alterna": poses.has("salto2") or poses.has("andar_b2") or poses.has("correr_ar")
			or poses.has("passo_5") or poses.has("corre_5")}


func _andar(s: UnitSprite3D, u: TacticalUnit, f: Vector2i, casas: int) -> Dictionary:
	u.facing = f
	u.cell = _inicio
	s.ir_para(_inicio, true)
	s.definir_pose("parado")
	await _quadros(2)
	var esperado := UnitSprite3D.vista_para(f, 0)
	var rota: Array = []
	for k in range(casas):
		rota.append(_inicio + Vector2i(k, 0))
	var fim: Vector2i = rota[rota.size() - 1]
	s.andar(rota)
	var correu := s._correndo
	var vistos := {}
	var imagens: Array[Texture2D] = []
	var ordem: Array[int] = []
	var alturas := {}
	var vista_errada := 0
	var nulas := 0
	var q := 0
	while s.andando() and q < LIMITE:
		await get_tree().process_frame
		q += 1
		if not s.andando():
			break
		var tex := s._placa.texture
		if tex == null:
			nulas += 1
			continue
		var h := _hash(tex)
		if not vistos.has(h):
			vistos[h] = true
			imagens.append(tex)
			ordem.append(h)
		alturas[tex.get_height()] = true
		if s._vista != String(esperado[0]) or s._espelhado != bool(esperado[1]):
			vista_errada += 1
	var terminou := not s.andando()
	## O freio (22/09/2026) segura um quadro antes do parado.
	await _quadros(3 + ceili(UnitSprite3D.FREIO_SEG * 60.0))
	var topo := _terreno.topo(fim)
	var chegou := s._base.distance_to(topo) < 0.01 \
		and Vector2(s.position.x, s.position.z).distance_to(Vector2(topo.x, topo.z)) < 0.05
	ordem.sort()
	return {
		"imagens": imagens, "alturas": alturas, "vista_errada": vista_errada,
		"nulas": nulas, "terminou": terminou, "chegou": chegou,
		"pose_final": s.pose_atual(), "correu": correu, "assinatura": str(ordem),
	}


## As vilas montadas de verdade, com os moradores passeando por `_passear` — o
## caminho do jogo, e não `passear_conferencia`, que pula o relógio.
func _auditar_vilas() -> void:
	var lider := UnitFactory.do_personagem("Lu", 8)
	var lugares: Array[String] = []
	lugares.append_array(Vilas.ordem())
	lugares.append_array(Vilas.interiores())
	for id: String in lugares:
		var cena := VilaCena.new()
		add_child(cena)
		cena.montar(id, lider)
		await _quadros(2)
		var st := {}
		for chave: String in cena._bonecos:
			st[chave] = {"passos": 0, "andando": false, "quadros": 0, "min_img": 999,
				"img_passo": {}, "alturas": {}, "vista_errada": 0, "presos": 0,
				"fora": 0, "nulas": 0, "ociosas": {}, "celulas": {}}
		for _q in range(QUADROS_VILA):
			await get_tree().process_frame
			for chave: String in cena._bonecos:
				var b: UnitSprite3D = cena._bonecos[chave]
				var e: Dictionary = st[chave]
				var anda := b.andando()
				var tex := b._placa.texture
				if anda and not bool(e["andando"]):
					e["passos"] = int(e["passos"]) + 1
					e["quadros"] = 0
					e["img_passo"] = {}
				if anda:
					e["quadros"] = int(e["quadros"]) + 1
					if int(e["quadros"]) == 240:
						e["presos"] = int(e["presos"]) + 1
					if tex == null:
						e["nulas"] = int(e["nulas"]) + 1
					else:
						(e["img_passo"] as Dictionary)[_hash(tex)] = true
						(e["alturas"] as Dictionary)[tex.get_height()] = true
					var esp := UnitSprite3D.vista_para(b.unidade.facing,
						cena.cam.quartos_do_jogador())
					if b._vista != String(esp[0]) or b._espelhado != bool(esp[1]):
						e["vista_errada"] = int(e["vista_errada"]) + 1
				elif bool(e["andando"]):
					e["min_img"] = mini(int(e["min_img"]), (e["img_passo"] as Dictionary).size())
				else:
					if tex != null:
						(e["ociosas"] as Dictionary)[_hash(tex)] = true
						(e["alturas"] as Dictionary)[tex.get_height()] = true
					if b._base.distance_to(cena.terreno.topo(b.unidade.cell)) > 0.01:
						e["fora"] = int(e["fora"]) + 1
				(e["celulas"] as Dictionary)[b.unidade.cell] = true
				e["andando"] = anda
		for chave: String in cena._bonecos:
			var e: Dictionary = st[chave]
			var b: UnitSprite3D = cena._bonecos[chave]
			var rotulo := "%s/%s" % [id, chave]
			var erros: Array[String] = []
			var passos := int(e["passos"])
			var min_img := int(e["min_img"]) if int(e["min_img"]) < 999 else 0
			if passos == 0:
				erros.append("nao deu nenhum passo em %d s" % (QUADROS_VILA / 60))
			elif min_img < MIN_IMAGENS:
				erros.append("um passo com so %d imagem(ns) distinta(s) — desliza" % min_img)
			if (e["ociosas"] as Dictionary).size() < 2:
				erros.append("parado sem respiro")
			if (e["alturas"] as Dictionary).size() > 1:
				erros.append("mistura folha e gerador (alturas %s)" % (e["alturas"] as Dictionary).keys())
			if int(e["vista_errada"]) > 0:
				erros.append("%d quadro(s) andando com a vista errada" % e["vista_errada"])
			if int(e["presos"]) > 0:
				erros.append("travou andando (passo com mais de 4 s)")
			if int(e["fora"]) > 0:
				erros.append("%d quadro(s) parado fora da propria casa" % e["fora"])
			if int(e["nulas"]) > 0:
				erros.append("%d quadro(s) sem textura" % e["nulas"])
			var fonte := "gerador"
			if ArteImportada.textura(b.unidade, "parado", "frente") != null:
				fonte = "folha"
			_linha("  [%s] %-40s %-8s passos %2d  casas %d  min imagens/passo %d" % [
				"OK " if erros.is_empty() else "ERRO", rotulo, fonte, passos,
				(e["celulas"] as Dictionary).size(), min_img])
			for er in erros:
				_falha("vila", rotulo, er)
		cena.queue_free()
		await _quadros(2)


func _hash(tex: Texture2D) -> int:
	if tex == null:
		return 0
	var id := tex.get_instance_id()
	if not _hash_de.has(id):
		_hash_de[id] = hash(tex.get_image().get_data())
	return int(_hash_de[id])


func _quadros(n: int) -> void:
	for _i in range(n):
		await get_tree().process_frame


func _titulo(t: String) -> void:
	_linha("")
	_linha("== " + t + " ==")


func _linha(t: String) -> void:
	print(t)
	_relatorio.append(t)


func _falha(grupo: String, rotulo: String, texto: String) -> void:
	_falhas_total += 1
	_linha("         FALHA %s / %s: %s" % [grupo, rotulo, texto])


## Uma linha por unidade: os desenhos DISTINTOS da caminhada de frente e depois
## os de perfil, na ordem em que apareceram. Tudo levado a 160 de altura, para
## a folha e o gerador aparecerem no mesmo tamanho de tela.
func _salvar_folha(grupo: String, linhas: Array) -> void:
	var imgs: Array[Image] = []
	var largura := 0
	for tiras: Array in linhas:
		var partes: Array[Image] = []
		var w := 0
		for t: Texture2D in tiras:
			var img := Image.create_empty(1, 1, false, Image.FORMAT_RGBA8)
			img.copy_from(t.get_image())
			img.decompress()
			img.clear_mipmaps()
			img.convert(Image.FORMAT_RGBA8)
			if img.get_height() != ALTURA_TIRA:
				var k := float(ALTURA_TIRA) / float(img.get_height())
				img.resize(int(img.get_width() * k), ALTURA_TIRA, Image.INTERPOLATE_NEAREST)
			partes.append(img)
			w += img.get_width()
		var linha := Image.create_empty(maxi(1, w), ALTURA_TIRA, false, Image.FORMAT_RGBA8)
		var x := 0
		for p in partes:
			linha.blit_rect(p, Rect2i(Vector2i.ZERO, p.get_size()), Vector2i(x, 0))
			x += p.get_width()
		imgs.append(linha)
		largura = maxi(largura, w)
	if imgs.is_empty():
		return
	var folha := Image.create_empty(largura, ALTURA_TIRA * imgs.size(), false, Image.FORMAT_RGBA8)
	folha.fill(Color(0.36, 0.38, 0.42))
	for k in range(imgs.size()):
		folha.blend_rect(imgs[k], Rect2i(Vector2i.ZERO, imgs[k].get_size()),
			Vector2i(0, k * ALTURA_TIRA))
	folha.save_png(PASTA + "folha_%s.png" % grupo)
	_linha("folha -> %s" % ProjectSettings.globalize_path(PASTA + "folha_%s.png" % grupo))
