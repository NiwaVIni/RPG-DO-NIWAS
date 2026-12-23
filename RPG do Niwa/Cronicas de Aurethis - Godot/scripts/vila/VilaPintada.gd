class_name VilaPintada
extends Control

## Uma vila andada DENTRO da pintura: o boneco passa por cima do quadro, entre
## uma tela e outra, fala com os mesmos moradores e usa as mesmas lojas.
##
## É a irmã da `VilaCena` (3D) e do `PortoContinuo`. Do Porto vem o elenco
## (`PortoModelo.Ator`, com a passada desenhada); da `VilaCena` vem a HUD
## inteira — caixa, loja, estalagem e escolha são os MESMOS painéis, para uma
## melhoria num deles valer aqui também.
##
## Os interiores continuam sendo a `VilaCena`: a porta da pintura abre a sala
## que já existia e a saída dela devolve o jogador à calçada.

signal saiu
signal progresso_mudou
## A história pediu alguma coisa que esta cena não sabe fazer (viajar, lutar).
signal gesto(id: String)

const PortoModelo := preload("res://scripts/previews/PortoModelo.gd")

## Quantos pixels da pintura cabem na altura da tela. Menor = mais perto.
const JANELA := 660.0
const VELOCIDADE := 190.0
## O adulto da pintura tem a altura das portas dela, como no Porto.
const CORPO := 104.0
const ALCANCE := 78.0
const ESPACO_PESSOAL := 30.0
const PASSO_SONORO := 46.0

var id := ""
var qual := ""
var progresso: ProgressoMundo = null
var campanha: Campanha = null
var hud: VilaHUD = null

var _tela := {}
var _heroi: PortoModelo.Ator = null
var _lider: TacticalUnit = null
var _gente: Array[Dictionary] = []
var _pintura: Texture2D = null
var _tampas: Array[Dictionary] = []
var _texturas := {}
var _pes := {}
var _sala: VilaCena = null
var _missao := ""
var _pergunta := ""
var _loja_de := {}
var _estalagem_de := {}
var _andado := 0.0
## Quem acabou de chegar por uma passagem não volta por ela no mesmo passo.
var _saida_armada := false


func _init() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	clip_contents = true


func montar(vila: String, quem: TacticalUnit, tela_pedida := "", onde := Vector2.INF) -> void:
	id = vila
	_lider = quem
	_heroi = PortoModelo.ator_de_heroi(quem.unit_name)
	_montar_hud()
	_ir_para(tela_pedida if tela_pedida != "" else VilasPintadas.inicio(vila), onde)


func _montar_hud() -> void:
	hud = VilaHUD.new()
	hud.name = "VilaHUD"
	add_child(hud)
	hud.caixa.ancorar(Vector2.INF)
	hud.caixa.terminou.connect(_fala_terminou)
	hud.loja.fechou.connect(_painel_fechou)
	hud.loja.comprou.connect(func(_i: String) -> void: progresso_mudou.emit())
	hud.estalagem.fechou.connect(_painel_fechou)
	hud.estalagem.descansou.connect(func(_g: int) -> void: progresso_mudou.emit())
	hud.escolha.escolheu.connect(_escolheu)
	hud.escolha.fechou.connect(_painel_fechou)


func _ir_para(nova: String, onde := Vector2.INF) -> void:
	qual = nova
	_tela = VilasPintadas.tela(id, nova)
	_pintura = load(String(_tela["imagem"])) as Texture2D
	_heroi.p = onde if onde != Vector2.INF else Vector2(_tela["entrada"])
	_heroi.andando = false
	_saida_armada = false
	_montar_gente()
	_recortar_tampas()
	var regiao := MundoMapa.regiao_da_vila(id)
	hud.nomear("%s — %s" % [String(MundoMapa.vila_de(regiao).get("nome", id)),
		String(_tela["nome"])])
	_atualizar_dica()
	queue_redraw()


func _montar_gente() -> void:
	_gente.clear()
	var onde: Dictionary = _tela.get("gente", {})
	for n: Dictionary in Vilas.obter(id).get("npcs", []):
		if onde.has(String(n["id"])):
			_por_gente(n, Vector2(onde[n["id"]]))
	for v: Dictionary in VilasPintadas.VISITAS.get(id, []):
		if String(v["tela"]) == qual and RumoDaCampanha.visita_presente(String(v["id"]), campanha):
			_por_gente(v, Vector2(v["em"]))


## Refaz a lista de quem está na tela: a história pode ter trazido alguém.
func reunir() -> void:
	_montar_gente()
	_atualizar_dica()


func _por_gente(n: Dictionary, em: Vector2) -> void:
	var a: PortoModelo.Ator = PortoModelo.ator_de_morador(String(n["morador"]))
	a.p = em
	_gente.append({"dados": n, "ator": a})


## --- Andar -----------------------------------------------------------------

func ocupada() -> bool:
	return hud == null or hud.caixa.aberta() or hud.loja.aberta() \
		or hud.estalagem.aberta() or hud.escolha.aberta() or _sala != null


func _process(delta: float) -> void:
	if _heroi == null or _sala != null:
		return
	var dir := Vector2.ZERO
	if not ocupada() and visible:
		if Controles.canonica_segurada(KEY_LEFT) or Controles.canonica_segurada(KEY_A):
			dir.x -= 1.0
		if Controles.canonica_segurada(KEY_RIGHT) or Controles.canonica_segurada(KEY_D):
			dir.x += 1.0
		if Controles.canonica_segurada(KEY_UP) or Controles.canonica_segurada(KEY_W):
			dir.y -= 1.0
		if Controles.canonica_segurada(KEY_DOWN) or Controles.canonica_segurada(KEY_S):
			dir.y += 1.0
	andar(dir, delta)
	queue_redraw()


## Um passo. Público para a conferência poder andar sem teclado.
func andar(dir: Vector2, delta: float) -> void:
	delta = minf(delta, 0.05)
	var antes := _heroi.p
	if dir != Vector2.ZERO:
		var v := dir.normalized() * VELOCIDADE * delta
		## Um eixo de cada vez: encostar na parede em diagonal DESLIZA por ela.
		for passo: Vector2 in [Vector2(v.x, 0.0), Vector2(0.0, v.y)]:
			if _livre(_heroi.p + passo):
				_heroi.p += passo
	var d := _heroi.p - antes
	_heroi.andando = d.length() > 0.01
	if not _heroi.andando:
		return
	_heroi.t_andar += delta
	if absf(d.x) > absf(d.y):
		_heroi.facing = "right" if d.x > 0.0 else "left"
	else:
		_heroi.facing = "down" if d.y > 0.0 else "up"
	_andado += d.length()
	if _andado >= PASSO_SONORO:
		_andado = 0.0
		Som.tocar("passo", -10.0)
	_atualizar_dica()
	_conferir_saida()


func _livre(p: Vector2) -> bool:
	if not VilasPintadas.pisavel(_tela, p):
		return false
	for g: Dictionary in _gente:
		var q: Vector2 = (g["ator"] as PortoModelo.Ator).p
		## Só barra quem está CHEGANDO perto: se alguém nascer em cima do
		## jogador, ele tem de poder sair.
		if p.distance_to(q) < ESPACO_PESSOAL \
				and p.distance_to(q) < _heroi.p.distance_to(q):
			return false
	return true


func _conferir_saida() -> void:
	var em_cima := {}
	for s: Dictionary in _tela.get("saidas", []):
		if (s["area"] as Rect2).has_point(_heroi.p):
			em_cima = s
	if em_cima.is_empty():
		_saida_armada = true
		return
	if not _saida_armada:
		return
	if String(em_cima["para"]) == "mapa":
		saiu.emit()
		return
	_ir_para(String(em_cima["para"]), Vector2(em_cima["chega"]))
	gesto.emit("chegou_" + qual)


## --- Falar, entrar e usar ---------------------------------------------------

func gente_perto() -> Dictionary:
	var melhor := {}
	var menor := ALCANCE
	for g: Dictionary in _gente:
		var d := _heroi.p.distance_to((g["ator"] as PortoModelo.Ator).p)
		if d < menor:
			menor = d
			melhor = g
	return melhor


func _perto_de(lista: Array) -> Dictionary:
	for x: Dictionary in lista:
		if _heroi.p.distance_to(Vector2(x["em"])) < ALCANCE * 0.75:
			return x
	return {}


func ponto_perto() -> Dictionary:
	for p: Dictionary in VilasPintadas.PONTOS.get(id, []):
		if String(p["tela"]) == qual and _heroi.p.distance_to(Vector2(p["em"])) < ALCANCE \
				and RumoDaCampanha.ponto_ativo(String(p["id"]), campanha):
			return p
	return {}


## A porta ao alcance, se nenhuma pessoa estiver MAIS PERTO. Sem esta conta quem
## mora ao lado da própria porta ficava com o Enter, e não se entrava nunca.
func porta_perto() -> Dictionary:
	var porta := _perto_de(_tela.get("portas", []))
	if porta.is_empty():
		return {}
	var g := gente_perto()
	if not g.is_empty() and _heroi.p.distance_to((g["ator"] as PortoModelo.Ator).p) \
			< _heroi.p.distance_to(Vector2(porta["em"])):
		return {}
	return porta


func usar() -> void:
	var ponto := ponto_perto()
	if not ponto.is_empty():
		gesto.emit(String(ponto["id"]))
		return
	var porta := porta_perto()
	if not porta.is_empty():
		_entrar(String(porta["para"]))
		return
	var g := gente_perto()
	if not g.is_empty():
		_falar_com(g)


func _falar_com(g: Dictionary) -> void:
	var n: Dictionary = g["dados"]
	var a: PortoModelo.Ator = g["ator"]
	var d := _heroi.p - a.p
	if absf(d.x) > absf(d.y):
		a.facing = "right" if d.x > 0.0 else "left"
	else:
		a.facing = "down" if d.y > 0.0 else "up"
	if n.has("gesto"):
		gesto.emit(String(n["gesto"]))
		return
	hud.esconder_dica(true)
	_loja_de = n if n.has("loja") else {}
	_estalagem_de = n if n.has("estalagem") else {}
	var dito := String(n["dialogo"])
	## Missão à espera de resposta fala antes da conversa de todo dia, como na
	## vila 3D.
	var pendente := GatilhosDaCampanha.missao_a_fechar(dito, campanha)
	if not pendente.is_empty():
		_missao = pendente
		_loja_de = {}
		hud.escolha.abrir(FalasDaCampanha.pergunta_da_missao(pendente),
			FalasDaCampanha.opcoes_da_missao(pendente))
		return
	var nova := FalasDaCampanha.reacao(dito, campanha)
	hud.caixa.abrir(nova if not nova.is_empty() else Falas.conversa(dito))


func abrir_cena(conversa: Array) -> bool:
	if conversa.is_empty() or hud == null:
		return false
	_loja_de = {}
	_estalagem_de = {}
	hud.esconder_dica(true)
	hud.caixa.ancorar(Vector2.INF)
	hud.caixa.abrir(conversa)
	return true


## Uma pergunta da história. A resposta volta como `gesto("<id>:<opção>")`.
func perguntar(qual_pergunta: String, texto: String, opcoes: Array) -> bool:
	_pergunta = qual_pergunta
	hud.esconder_dica(true)
	return hud.escolha.abrir(texto, opcoes)


func _escolheu(opcao: String) -> void:
	if not _pergunta.is_empty():
		var p := _pergunta
		_pergunta = ""
		_painel_fechou()
		gesto.emit("%s:%s" % [p, opcao])
		return
	var missao := _missao
	_missao = ""
	if campanha == null or missao.is_empty() or not campanha.fechar_missao(missao, opcao):
		_painel_fechou()
		return
	var cena := FalasDaCampanha.cena_de_fim(missao, opcao)
	campanha.ver_cena(cena)
	progresso_mudou.emit()
	if not abrir_cena(FalasDaCampanha.conversa(cena)):
		_painel_fechou()


func _fala_terminou() -> void:
	if not _loja_de.is_empty():
		var n := _loja_de
		_loja_de = {}
		hud.loja.abrir(String(n["nome"]), n.get("loja", []), progresso, id)
		return
	if not _estalagem_de.is_empty():
		var e := _estalagem_de
		_estalagem_de = {}
		hud.estalagem.abrir(String(e["nome"]), progresso)
		return
	_painel_fechou()
	gesto.emit("fala_terminou")


func _painel_fechou() -> void:
	_missao = ""
	_pergunta = ""
	hud.esconder_dica(false)
	_atualizar_dica()


func _entrar(sala: String) -> void:
	Som.tocar("porta")
	_sala = VilaCena.new()
	_sala.name = "Sala"
	add_child(_sala)
	_sala.progresso = progresso
	_sala.campanha = campanha
	_sala.progresso_mudou.connect(func() -> void: progresso_mudou.emit())
	_sala.saiu.connect(_ao_sair_da_sala)
	hud.visible = false
	_sala.montar(sala, _lider)


func _ao_sair_da_sala() -> void:
	Som.tocar("porta")
	_sala.queue_free()
	_sala = null
	hud.visible = true
	_atualizar_dica()


func _atualizar_dica() -> void:
	if hud == null:
		return
	var texto := "Setas/WASD andar   ·   Esc volta ao mapa"
	var porta := porta_perto()
	var g := gente_perto()
	var ponto := ponto_perto()
	if not ponto.is_empty():
		texto = "Enter: %s" % String(ponto["nome"])
	elif not porta.is_empty():
		texto = "Enter: entrar n%s" % String(porta["nome"])
	elif not g.is_empty():
		texto = "Enter: falar com %s" % String((g["dados"] as Dictionary)["nome"])
	hud.dizer(texto)


func _unhandled_input(evento: InputEvent) -> void:
	if _sala != null or not visible or hud == null:
		return
	evento = Controles.na_porta(evento)
	if not (evento is InputEventKey) or not evento.pressed or evento.echo:
		return
	var tecla := (evento as InputEventKey).keycode
	get_viewport().set_input_as_handled()
	if hud.loja.aberta():
		hud.loja.tecla(tecla)
	elif hud.estalagem.aberta():
		hud.estalagem.tecla(tecla)
	elif hud.escolha.aberta():
		hud.escolha.tecla(tecla)
	elif hud.caixa.aberta():
		match tecla:
			KEY_ENTER, KEY_KP_ENTER, KEY_SPACE:
				hud.caixa.avancar()
			KEY_ESCAPE, KEY_BACKSPACE:
				hud.caixa.fechar()
	else:
		match tecla:
			KEY_ENTER, KEY_KP_ENTER, KEY_SPACE, KEY_E:
				usar()
			KEY_ESCAPE, KEY_BACKSPACE:
				saiu.emit()


## --- Desenho ----------------------------------------------------------------

## O pedaço da pintura que a tela mostra, com o jogador no meio e sem nunca
## passar da borda do quadro.
func enquadramento() -> Rect2:
	var pintura := Vector2(_pintura.get_size())
	var alt := minf(JANELA, pintura.y)
	var larg := alt * size.x / maxf(size.y, 1.0)
	if larg > pintura.x:
		larg = pintura.x
		alt = larg * size.y / maxf(size.x, 1.0)
	var canto := _heroi.p - Vector2(larg * 0.5, alt * 0.58)
	return Rect2(canto.clamp(Vector2.ZERO, pintura - Vector2(larg, alt)), Vector2(larg, alt))


func _draw() -> void:
	if _sala != null or _pintura == null or _heroi == null:
		return
	var vista := enquadramento()
	var k := size.y / vista.size.y
	draw_texture_rect_region(_pintura, Rect2(Vector2.ZERO, size), vista)
	draw_set_transform(-vista.position * k, 0.0, Vector2(k, k))
	for p: Dictionary in _tela.get("portas", []):
		draw_circle(Vector2(p["em"]) - Vector2(0, 6), 4.0, Color(0.96, 0.85, 0.55, 0.75))
	for p: Dictionary in VilasPintadas.PONTOS.get(id, []):
		if String(p["tela"]) == qual and RumoDaCampanha.ponto_ativo(String(p["id"]), campanha):
			var pulso := 0.5 + 0.5 * sin(Time.get_ticks_msec() * 0.005)
			draw_arc(Vector2(p["em"]), 20.0 + 8.0 * pulso, 0.0, TAU, 32,
				Color(0.62, 0.82, 1.0, 0.9 - 0.4 * pulso), 3.0)
	## De trás para a frente, pela linha do pé: gente e tampas na mesma fila.
	var fila: Array[Dictionary] = [{"y": _heroi.p.y, "ator": _heroi}]
	for g: Dictionary in _gente:
		var a: PortoModelo.Ator = g["ator"]
		fila.append({"y": a.p.y, "ator": a, "visita": (g["dados"] as Dictionary).has("gesto")})
	for t: Dictionary in _tampas:
		fila.append({"y": float(t["base"]), "tampa": t})
	fila.sort_custom(func(x: Dictionary, y: Dictionary) -> bool: return float(x["y"]) < float(y["y"]))
	for f: Dictionary in fila:
		if f.has("tampa"):
			draw_texture((f["tampa"] as Dictionary)["tex"], (f["tampa"] as Dictionary)["pos"])
		else:
			_desenhar_ator(f["ator"], vista, k)
			if bool(f.get("visita", false)):
				_desenhar_chamado((f["ator"] as PortoModelo.Ator).p)
	draw_set_transform(Vector2.ZERO)


## O losango por cima de quem tem assunto da história.
func _desenhar_chamado(pe: Vector2) -> void:
	var c := pe - Vector2(0, CORPO + 26.0 + 4.0 * sin(Time.get_ticks_msec() * 0.004))
	draw_colored_polygon(PackedVector2Array([c + Vector2(0, -11), c + Vector2(8, 0),
		c + Vector2(0, 11), c + Vector2(-8, 0)]), Color(0.98, 0.86, 0.42))


func _desenhar_ator(a: PortoModelo.Ator, vista: Rect2, k: float) -> void:
	var sombra := PackedVector2Array()
	for i in 16:
		var ang := TAU * i / 16.0
		sombra.append(a.p + Vector2(cos(ang) * CORPO * 0.20, sin(ang) * CORPO * 0.05 - 1.0))
	draw_colored_polygon(sombra, Color(0.06, 0.07, 0.08, 0.28))
	var par: Array = PortoModelo.vista_do_ator(a)
	var tex := _textura(a, PortoModelo.pose_do_ator(a), String(par[0]))
	if tex == null:
		return
	var tam := Vector2(tex.get_size())
	var e := CORPO / PortoModelo.CORPO_ADULTO * PortoModelo.CELULA.y / tam.y
	var r := Rect2(-tam.x * 0.5 * e, -_pe(tex) * e, tam.x * e, tam.y * e)
	draw_set_transform((a.p - vista.position) * k, 0.0,
		Vector2(-k if bool(par[1]) else k, k))
	draw_texture_rect(tex, r, false)
	draw_set_transform(-vista.position * k, 0.0, Vector2(k, k))


func _textura(a: PortoModelo.Ator, pose: String, lado: String) -> Texture2D:
	var chave := "%s|%s|%s" % [a.arquetipo, pose, lado]
	if not _texturas.has(chave):
		_texturas[chave] = ArteImportada.textura(a.unidade, pose, lado)
	return _texturas[chave]


func _pe(tex: Texture2D) -> float:
	var chave := tex.get_instance_id()
	if not _pes.has(chave):
		var img := tex.get_image()
		if img.is_compressed():
			img.decompress()
		_pes[chave] = float(PortoModelo.pe_da_imagem(img))
	return float(_pes[chave])


func _recortar_tampas() -> void:
	_tampas.clear()
	var lista: Array = _tela.get("tampas", [])
	if lista.is_empty():
		return
	var img := _pintura.get_image()
	if img.is_compressed():
		img.decompress()
	img.convert(Image.FORMAT_RGBA8)
	for t: Dictionary in lista:
		var forma := VilasPintadas.poligono(t["forma"])
		var caixa := Rect2(forma[0], Vector2.ZERO)
		for q in forma:
			caixa = caixa.expand(q)
		var ci := Rect2i(caixa).intersection(Rect2i(Vector2i.ZERO, img.get_size()))
		var sub := img.get_region(ci)
		for y in ci.size.y:
			for x in ci.size.x:
				if not Geometry2D.is_point_in_polygon(Vector2(ci.position) + Vector2(x, y), forma):
					sub.set_pixel(x, y, Color(0, 0, 0, 0))
		_tampas.append({"tex": ImageTexture.create_from_image(sub),
			"pos": Vector2(ci.position), "base": float(t["base"])})


## Para a conferência: onde o grupo está, e em que tela.
func lugar_do_grupo() -> Dictionary:
	return {"tela": qual, "em": _heroi.p if _heroi != null else Vector2.ZERO}
