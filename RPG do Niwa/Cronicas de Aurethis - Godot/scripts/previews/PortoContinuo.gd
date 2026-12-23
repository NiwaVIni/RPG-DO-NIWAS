extends Control

## Porto das Velas no Godot: a referência `art/areas_conectadas/porto_v2/EXPLORAR.html`
## (sete destinos, rua contínua, câmera próxima e efeitos) com o ELENCO DE VERDADE.
##
## A regra — piso, rota, portas, câmera, passo e efeitos — está em `PortoModelo`.
## Esta cena só lê tecla e desenha. Os moradores são os vinte do cadastro
## (`Moradores.LISTA`), e o herói é qualquer um de `Identidades.HEROIS`, andando
## pelas células desenhadas do jogo e não por uma pose estática.
##
## Duas camadas recortadas no quadro 4:3: o FUNDO (pintura e efeitos, filtro
## suave, porque a pintura é reduzida nos interiores) e a FRENTE (bonecos e
## oclusores, pixel nítido). Os efeitos ficam no fundo, então nenhum deles passa
## por cima de personagem.
##
## Teclas: setas/WASD andam, E usa a porta, 1–7 caminham até um destino, Tab troca
## o herói, N mostra/esconde os moradores, F liga/desliga os efeitos, Esc sai.
## `-- --heroi Nome` abre com aquele herói.

## O jogador saiu da cidade. Só serve quando a cena está DENTRO do jogo; na
## prévia solta, Esc continua a fechar a janela.
signal saiu

const PortoModelo := preload("res://scripts/previews/PortoModelo.gd")

## Quem anda. Vazio = a prévia escolhe pelo `--heroi`, como sempre fez.
##
## Entrou em 11/11/2026, quando esta cena deixou de ser só prévia e passou a ser
## a cidade do jogo: lá fora quem anda é `_loadout.ordem[0]`, e a cena não tem
## como saber disso sozinha.
var heroi_pedido := ""

## SOLTA quer dizer "aberta por fora, como prévia". Dentro do jogo é `false`, e
## aí o Esc **não fecha a janela** — devolve ao mapa-múndi. Fechar o jogo
## inteiro porque o jogador quis sair de uma cidade seria o pior defeito que
## esta integração podia trazer.
var solta := true

## A caixa de fala, só dentro do jogo.
##
## A prévia nunca precisou dela — era para olhar a cidade andar. Dentro do jogo
## é por aqui que a campanha fala: a cena das docas toca na primeira chegada ao
## Porto, e sem caixa ela não teria onde aparecer. É a MESMA `CaixaDeDialogo`
## da vila 3D, e isso é de propósito: dois jeitos de mostrar uma fala divergem
## no dia em que um deles ganhar uma melhoria.
var caixa: CaixaDeDialogo = null

## O balcão da loja e o da hospedaria, só dentro do jogo.
##
## **As QUATRO PORTAS DA PINTURA passam a ser os interiores do Porto** (cliente,
## 11/11/2026), no lugar dos quatro que o jogo tinha. Duas delas ganham balcão:
##
##   Botica das Ervas → a loja do Porto. A loja de `Vilas` é da "Vendedora do
##     cais" e vende erva, essência e pedra; a Botica é literalmente uma loja de
##     ervas na pintura. O balcão é a PORTA, e não um morador: pôr o lojista
##     dentro pediria uma posição na pintura que ninguém desenhou.
##   Estalagem → hospedaria com descanso pago (decisão da cliente no mesmo dia).
##     **O Porto não tinha nenhuma** — só 2 das 16 cidades têm —, e esta é a
##     primeira cidade do jogo: ter onde descansar logo no começo ajuda quem
##     está a aprender.
##
## Oficina Naval e Casa do Pescador abrem e mostram o interior pintado, sem
## balcão. Não é esquecimento: não há serviço do jogo que caiba nelas hoje.
var loja: LojaPainel = null
var estalagem: EstalagemPainel = null

## O progresso do grupo — moedas, bolsa, desgaste. Vem de fora; sem ele os dois
## balcões não abrem, porque não há a quem cobrar nem quem descansar.
var progresso: ProgressoMundo = null

## Alguma coisa mudou no progresso (compra ou descanso). Quem ouve é que grava.
signal progresso_mudou

## A sala em que se entrou, para quem está de fora decidir o que abrir.
signal entrou_na_sala(id: String)
const FUNDO := Color("#151c21")
const TEXTO := Color("#eee6d2")
const TEXTO_FRACO := Color("#acbdbd")
const MARGEM_TOPO := 58.0
const MARGEM_BASE := 86.0

var modelo: PortoModelo
var heroi: PortoModelo.Ator
var moradores: Array = []
var herois: Array[String] = []
var efeitos := true
var mostrar_moradores := true
var tempo := 0.0
var rng := RandomNumberGenerator.new()
## Movimento pedido por fora (captura), somado ao das teclas.
var direcao_forcada := Vector2.ZERO
var usar_teclado := true

var _pinturas := {}
var _recortes := {}
var _texturas := {}
var _fundo: Control
var _frente: Control
var _fonte: Font
var _xform := Transform2D.IDENTITY


func _ready() -> void:
	modelo = PortoModelo.carregar() as PortoModelo
	_fonte = ThemeDB.fallback_font
	_pinturas[""] = load(PortoModelo.RAIZ + String(modelo.dados.exterior.image))
	for id: String in modelo.dados.rooms.keys():
		_pinturas[id] = load(PortoModelo.RAIZ + String(modelo.dados.rooms[id].image))
	herois = PortoModelo.herois_do_cadastro()
	var pedido := heroi_pedido if heroi_pedido != "" else _argumento("--heroi", "Alan")
	heroi = PortoModelo.ator_de_heroi(herois[maxi(0, herois.find(pedido))])
	heroi.p = PortoModelo.vetor(modelo.dados.exterior.start)
	rng.seed = 20260915
	moradores = modelo.povoar(rng)
	for sala: String in _pinturas.keys():
		_recortes[sala] = _recortar_oclusores(sala)
	_fundo = _camada(CanvasItem.TEXTURE_FILTER_LINEAR, _desenhar_fundo)
	_frente = _camada(CanvasItem.TEXTURE_FILTER_NEAREST, _desenhar_frente)
	_posicionar_camadas()
	resized.connect(_posicionar_camadas)
	if not solta:
		caixa = CaixaDeDialogo.new()
		caixa.name = "CaixaDeDialogo"
		add_child(caixa)
		caixa.ancorar(Vector2.INF)
		loja = LojaPainel.new()
		loja.name = "Loja"
		add_child(loja)
		estalagem = EstalagemPainel.new()
		estalagem.name = "Estalagem"
		add_child(estalagem)
		loja.comprou.connect(func(_i: String) -> void: progresso_mudou.emit())
		estalagem.descansou.connect(func(_g: int) -> void: progresso_mudou.emit())


## Abre uma conversa aqui dentro. Devolve `false` quando não havia nada para
## abrir — conversa vazia abriria uma caixa em branco, que é pior que nada.
func abrir_cena(conversa: Array) -> bool:
	if caixa == null or conversa.is_empty():
		return false
	caixa.ancorar(Vector2.INF)
	caixa.abrir(conversa)
	return true


func falando() -> bool:
	return caixa != null and caixa.aberta()


func _argumento(nome: String, padrao: String) -> String:
	var args := OS.get_cmdline_user_args()
	var i := args.find(nome)
	return args[i + 1] if i >= 0 and i + 1 < args.size() else padrao


func _camada(filtro: CanvasItem.TextureFilter, desenho: Callable) -> Control:
	var c := Control.new()
	c.clip_contents = true
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.texture_filter = filtro
	c.draw.connect(func() -> void: desenho.call(c))
	add_child(c)
	return c


func area_de_tela() -> Rect2:
	var alt := minf(size.y - MARGEM_TOPO - MARGEM_BASE, (size.x - 32.0) * 0.75)
	var larg := alt * 4.0 / 3.0
	return Rect2(Vector2((size.x - larg) * 0.5, MARGEM_TOPO), Vector2(larg, alt))


func _posicionar_camadas() -> void:
	var r := area_de_tela()
	for c: Control in [_fundo, _frente]:
		c.position = r.position
		c.size = r.size


# --- Controle -----------------------------------------------------------------

func _process(delta: float) -> void:
	var dt := minf(delta, PortoModelo.DT_MAX)
	tempo += dt
	var dir := direcao_forcada
	if usar_teclado:
		dir += _teclas()
	if dir != Vector2.ZERO:
		heroi.fila.clear()
	modelo.passo(heroi, dt, dir)
	var andantes: Array = moradores + [heroi]
	for m: PortoModelo.Ator in moradores:
		modelo.vaguear(m, dt, rng, andantes)
	queue_redraw()
	_fundo.queue_redraw()
	_frente.queue_redraw()


## Enquanto alguém fala, ninguém anda — a mesma regra da vila 3D, e pelo mesmo
## motivo: o grupo andar durante a fala poria o jogador longe de quem está a
## falar com ele.
func _teclas() -> Vector2:
	if falando() or no_balcao():
		return Vector2.ZERO
	## PELA PORTA, e nao por tecla FISICA.
	##
	## Ate 23/12/2026 esta funcao perguntava `Input.is_physical_key_pressed`, que
	## pula DUAS coisas de uma vez: o remapeamento (quem trocou as setas por
	## I/J/K/L via o boneco obedecer a seta antiga) e o controle INTEIRO —
	## direcional e manche —, porque botao de controle nao e tecla fisica de
	## nada. O Porto era a cidade onde o controle nao funcionava.
	##
	## `canonica_segurada` recebe a tecla DE FABRICA que este codigo ja citava e
	## responde pelo verbo dela, consultando tecla, botao e manche. Uma troca de
	## chamada; nenhum outro ajuste.
	var d := Vector2.ZERO
	if Controles.canonica_segurada(KEY_RIGHT):
		d.x += 1.0
	if Controles.canonica_segurada(KEY_LEFT):
		d.x -= 1.0
	if Controles.canonica_segurada(KEY_DOWN):
		d.y += 1.0
	if Controles.canonica_segurada(KEY_UP):
		d.y -= 1.0
	return d


## `_unhandled_input` E NAO `_unhandled_key_input`, e a diferenca e o pedido
## inteiro: a versao com `_key_` so recebe `InputEventKey`. Botao de controle
## NUNCA chegava aqui — nao era filtro mal escrito, era evento que o motor nem
## entrega. Com a porta na primeira linha, o botao vira a tecla canonica do
## verbo e cai no mesmo `match` que ja existia.
func _unhandled_input(event: InputEvent) -> void:
	event = Controles.na_porta(event)
	## A caixa fica com o teclado inteiro enquanto está aberta: Enter e espaço
	## avançam, Esc fecha a FALA e não a cidade. Sem esta porta, o Esc de quem
	## quer pular uma conversa mandava o jogador para o mapa-múndi.
	if falando():
		if event is InputEventKey and event.pressed and not event.echo:
			match (event as InputEventKey).keycode:
				KEY_ENTER, KEY_KP_ENTER, KEY_SPACE:
					caixa.avancar()
				KEY_ESCAPE:
					caixa.fechar()
		return
	## O balcão fica com o teclado inteiro, como na vila 3D. Esc fecha o
	## BALCÃO e não a cidade — quem quer sair da loja não quer sair do Porto.
	if no_balcao():
		if event is InputEventKey and event.pressed and not event.echo:
			var cod := (event as InputEventKey).keycode
			if loja != null and loja.aberta():
				loja.tecla(cod)
			else:
				estalagem.tecla(cod)
		return
	var k := event as InputEventKey
	if k == null or not k.pressed or k.echo:
		return
	match k.physical_keycode:
		KEY_E, KEY_ENTER:
			usar_porta()
		KEY_TAB:
			## Trocar de herói é ferramenta de prévia. Dentro do jogo quem anda
			## é o primeiro da ordem do grupo, e deixar o Tab trocar aqui faria
			## a cidade mostrar alguém que a party montada não tem na frente.
			if solta:
				escolher_heroi(herois[(herois.find(heroi.nome) + 1) % herois.size()])
		KEY_N:
			mostrar_moradores = not mostrar_moradores
		KEY_F:
			efeitos = not efeitos
		KEY_ESCAPE:
			if solta:
				get_tree().quit()
			else:
				saiu.emit()
		_:
			var n := int(k.physical_keycode) - int(KEY_1)
			if n >= 0 and n < modelo.destinos().size():
				caminhar_ate(modelo.destinos()[n])


func usar_porta() -> bool:
	var antes := heroi.sala
	var foi := modelo.interagir(heroi)
	## Só avisa quando ENTROU numa sala, nunca ao sair: sair é voltar à rua, e
	## abrir um balcão na rua seria a loja a perseguir o jogador.
	if foi and heroi.sala != "" and heroi.sala != antes:
		entrou_na_sala.emit(heroi.sala)
	return foi


## Algum balcão está aberto? Enquanto estiver, ninguém anda e o teclado é dele.
func no_balcao() -> bool:
	return (loja != null and loja.aberta()) \
		or (estalagem != null and estalagem.aberta())


## Abre a loja desta cidade no balcão da Botica.
func abrir_loja(quem: String, cidade: String) -> bool:
	if loja == null or progresso == null:
		return false
	loja.abrir(quem, [], progresso, cidade)
	return true


## Abre a hospedaria. O preço não é de tabela: sai do tamanho do buraco do
## grupo — ver `Descanso`.
func abrir_estalagem(quem: String) -> bool:
	if estalagem == null or progresso == null:
		return false
	estalagem.abrir(quem, progresso)
	return true


func caminhar_ate(id: String) -> bool:
	return modelo.ir(heroi, id)


## Troca quem anda sem mexer em onde se está: posição, área, câmera e lado.
func escolher_heroi(nome: String) -> void:
	var novo := PortoModelo.ator_de_heroi(nome)
	novo.p = heroi.p
	novo.sala = heroi.sala
	novo.camera = heroi.camera
	novo.facing = heroi.facing
	heroi = novo


func atores_na_sala(sala: String) -> Array:
	var r: Array = [heroi]
	if mostrar_moradores:
		for m: PortoModelo.Ator in moradores:
			if m.sala == sala:
				r.append(m)
	return r


func nome_do_destino(id: String) -> String:
	if modelo.dados.rooms.has(id):
		return String(modelo.dados.rooms[id].name)
	for c: Dictionary in modelo.dados.exterior.cameras:
		if String(c.id) == id:
			return String(c.name)
	return id


# --- Desenho ------------------------------------------------------------------

func _transformar(c: Control) -> Rect2:
	var src := modelo.enquadramento(heroi)
	var k := c.size.x / src.size.x
	_xform = Transform2D(0.0, Vector2(k, k), 0.0, Vector2(-src.position.x * k, 0.0))
	c.draw_set_transform_matrix(_xform)
	return src


func _desenhar_fundo(c: Control) -> void:
	var sala := heroi.sala
	_transformar(c)
	var pintura: Texture2D = _pinturas[sala]
	c.draw_texture(pintura, Vector2.ZERO)
	if not efeitos:
		return
	for f: Dictionary in modelo.faixas_da_agua(sala, tempo):
		c.draw_texture_rect_region(pintura, f.dst, f.src)
	for o: Dictionary in modelo.ondinhas(sala, tempo):
		c.draw_polyline(o.pts, o.cor, 1.6)
	for b: Dictionary in modelo.brilhos(sala, tempo):
		for anel in 6:
			var s := 1.0 - anel / 6.0
			c.draw_circle(b.c, b.r * s, Color(1.0, 0.76 - 0.12 * (1.0 - s), 0.31 - 0.11 * (1.0 - s), b.a / 6.0))
	for ch: Dictionary in modelo.chamas(sala, tempo):
		_leque(c, ch.pts, ch.cor)
	for v: Dictionary in modelo.vapor(sala, tempo):
		c.draw_colored_polygon(v.pts, v.cor)
	for p: Dictionary in modelo.poeira(sala, tempo):
		c.draw_rect(p.rect, p.cor)


## Chama em leque a partir do centro: a curva balança e pode se cruzar, e
## polígono cruzado não triangula.
func _leque(c: Control, pts: PackedVector2Array, cor: Color) -> void:
	var centro := Vector2.ZERO
	for q in pts:
		centro += q
	centro /= pts.size()
	for i in pts.size():
		c.draw_primitive(PackedVector2Array([centro, pts[i], pts[(i + 1) % pts.size()]]),
			PackedColorArray([cor, cor, cor]), PackedVector2Array())


func _desenhar_frente(c: Control) -> void:
	var sala := heroi.sala
	var src := _transformar(c)
	if sala == "":
		var perto := modelo.perto(heroi)
		for po: Dictionary in modelo.dados.portals:
			var q := PortoModelo.vetor(po.position) * modelo.tamanho("")
			if q.x < src.position.x or q.x > src.end.x:
				continue
			var cor := Color("#f5d386") if perto == String(po.id) else Color(243 / 255.0, 216 / 255.0, 153 / 255.0, 0.65)
			c.draw_circle(q - Vector2(0.0, 9.0), 4.0, cor)
	for it: Dictionary in modelo.ordem_de_desenho(atores_na_sala(sala), sala):
		if it.tipo == "ator":
			_desenhar_ator(c, it.ator)
		else:
			for rec: Dictionary in _recortes.get(sala, []):
				if rec.id == it.oclusor.id:
					c.draw_texture(rec.tex, rec.pos)


func _desenhar_ator(c: Control, a: PortoModelo.Ator) -> void:
	var k := modelo.escala_do_boneco(a.sala)
	var pe := a.p * modelo.tamanho(a.sala)
	var corpo := PortoModelo.CORPO_ADULTO * k
	var sombra := PackedVector2Array()
	for i in 16:
		var ang := TAU * i / 16.0
		sombra.append(pe + Vector2(cos(ang) * corpo * 0.20, sin(ang) * corpo * 0.045 - 1.0))
	c.draw_colored_polygon(sombra, Color(15 / 255.0, 18 / 255.0, 20 / 255.0, 0.23))
	var tex := textura_do_ator(a)
	if tex == null:
		return
	var info := info_da_textura(tex)
	var r := modelo.retangulo_do_boneco(a, info.pe, info.tam)
	if PortoModelo.vista_do_ator(a)[1]:
		c.draw_set_transform_matrix(_xform * Transform2D(Vector2(-1.0, 0.0), Vector2(0.0, 1.0), Vector2(2.0 * pe.x, 0.0)))
		c.draw_texture_rect(tex, r, false)
		c.draw_set_transform_matrix(_xform)
	else:
		c.draw_texture_rect(tex, r, false)


func textura_do_ator(a: PortoModelo.Ator) -> Texture2D:
	var pose := PortoModelo.pose_do_ator(a)
	var vista: String = PortoModelo.vista_do_ator(a)[0]
	var chave := "%s|%s|%s" % [a.arquetipo, pose, vista]
	if not _texturas.has(chave):
		_texturas[chave] = ArteImportada.textura(a.unidade, pose, vista)
	return _texturas[chave]


## Pé e tamanho de cada quadro, medidos uma vez: cada quadro assenta pelo
## próprio pé (ver `PortoModelo.pe_da_imagem`).
var _info := {}

func info_da_textura(tex: Texture2D) -> Dictionary:
	var id := tex.get_instance_id()
	if not _info.has(id):
		var img := tex.get_image()
		if img.is_compressed():
			img.decompress()
		_info[id] = {"pe": float(PortoModelo.pe_da_imagem(img)), "tam": Vector2(img.get_size())}
	return _info[id]


## Recorta da própria pintura os pixels de cada oclusor: o que volta por cima do
## boneco é a arte, não um desenho novo.
func _recortar_oclusores(sala: String) -> Array:
	var r: Array = []
	var lista := modelo.oclusores(sala)
	if lista.is_empty():
		return r
	var img: Image = (_pinturas[sala] as Texture2D).get_image()
	if img.is_compressed():
		img.decompress()
	img.convert(Image.FORMAT_RGBA8)
	for o: Dictionary in lista:
		var formas := modelo.formas_em_px(o, sala)
		var caixa := Rect2(formas[0][0], Vector2.ZERO)
		for f in formas:
			for q in f:
				caixa = caixa.expand(q)
		var ci := Rect2i(Vector2i(caixa.position.floor()), Vector2i(caixa.size.ceil()) + Vector2i.ONE)
		ci = ci.intersection(Rect2i(Vector2i.ZERO, img.get_size()))
		var sub := Image.create_empty(maxi(1, ci.size.x), maxi(1, ci.size.y), false, Image.FORMAT_RGBA8)
		for y in ci.size.y:
			for x in ci.size.x:
				var q := Vector2(ci.position.x + x + 0.5, ci.position.y + y + 0.5)
				for f in formas:
					if Geometry2D.is_point_in_polygon(q, f):
						sub.set_pixel(x, y, img.get_pixel(ci.position.x + x, ci.position.y + y))
						break
		r.append({"id": o.id, "tex": ImageTexture.create_from_image(sub), "pos": Vector2(ci.position), "img": sub})
	return r


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), FUNDO)
	if modelo == null:
		return
	var tela := area_de_tela()
	var lugar := String(modelo.area(heroi.sala).name) if heroi.sala != "" \
		else String(modelo.dados.exterior.cameras[heroi.camera].name)
	draw_string(_fonte, Vector2(tela.position.x, 38.0), "Porto das Velas — %s   ·   %s" % [lugar, heroi.nome],
		HORIZONTAL_ALIGNMENT_LEFT, -1, 24, TEXTO)
	var perto := modelo.perto(heroi)
	var dica := "Setas/WASD andar · E porta · 1–7 caminhar até · Tab herói · N moradores · F efeitos · Esc sair"
	if not solta:
		## Dentro do jogo a dica não pode prometer "sair" como quem fecha o
		## jogo, nem oferecer trocar de herói: quem anda é o primeiro da ordem,
		## e trocar aqui mentiria sobre a party montada lá fora.
		dica = "Setas/WASD andar · E porta · 1–7 caminhar até · N moradores · F efeitos · Esc volta ao mapa"
	if perto != "":
		dica = "E: sair para a rua" if heroi.sala != "" else "E: entrar em " + String(modelo.portal(perto).name)
	draw_string(_fonte, Vector2(tela.position.x, tela.end.y + 30.0), dica, HORIZONTAL_ALIGNMENT_LEFT, -1, 18, TEXTO)
	var legenda := PackedStringArray()
	var ds := modelo.destinos()
	for i in ds.size():
		legenda.append("%d %s" % [i + 1, nome_do_destino(ds[i])])
	var msg := heroi.erro if heroi.erro != "" else \
		("Caminhando até o destino pela cidade." if not heroi.fila.is_empty() else " · ".join(legenda))
	draw_string(_fonte, Vector2(tela.position.x, tela.end.y + 56.0), msg, HORIZONTAL_ALIGNMENT_LEFT, -1, 15, TEXTO_FRACO)
