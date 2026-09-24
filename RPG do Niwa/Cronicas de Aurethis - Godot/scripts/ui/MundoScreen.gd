class_name MundoScreen
extends CanvasLayer

## O mapa-múndi jogável: a PINTURA em tela cheia, o grupo andando por cima dela.
##
## ## O que as fotos do cliente mostram (23/09/2026)
##
## O cliente mandou doze capturas do jogo que ele quer e mandou descartar o que
## não fosse aquilo. No mapa-múndi as fotos dizem quatro coisas, e as quatro
## mudaram esta tela:
##
## 1. **A pintura ocupa a tela inteira.** Não há painel ao lado, não há moldura,
##    não há título em barra. A arte é a tela.
## 2. **Os lugares já estão DESENHADOS na pintura** — o porto com os píeres, as
##    roças da campina, o castelo no alto. Marcador geométrico em cima disso é
##    legenda sobre o desenho: saiu. O nome aparece numa plaquinha pequena
##    quando o grupo chega perto, como na foto.
## 3. **A lente acompanha o grupo.** A foto mostra um PEDAÇO da ilha, não a ilha
##    inteira: o boneco é grande o bastante para se reconhecer quem é. Aqui a
##    pintura é desenhada ampliada (`ZOOM`) e rola atrás do boneco, presa nas
##    bordas da arte.
## 4. **Quase nada de interface.** Uma linha de dica embaixo e, quando há o que
##    escolher no lugar em que se está, uma listinha curta ali mesmo — e não uma
##    coluna permanente ocupando um terço da tela.
##
## ## O que esta tela NÃO decide
##
## Quem pode ir aonde continua sendo `MundoMapa.alcancaveis` com os meios
## ganhos: a trava de bioma é decisão do cliente (ADR-020) e não muda por causa
## de aparência. Destino fechado continua DIZENDO o motivo — é a mesma regra do
## menu de batalha, e ela vale mais aqui, onde a distância entre ver e poder é a
## progressão inteira do jogo. O que mudou é onde o motivo aparece: na plaquinha
## do lugar, quando o grupo chega nele, em vez de numa lista que ninguém leu.

## O jogador escolheu uma batalha desta região.
signal entrar_no_campo(id: String)
## O jogador entrou na vila desta região.
##
## Sinal SEPARADO, e não um `entrar(tipo, id)` que servisse aos dois. Campo e
## vila levam a cenas diferentes, com regras diferentes: um gasta o grupo numa
## batalha, o outro não gasta nada. Um sinal só obrigaria quem escuta a
## desempacotar o tipo antes de saber o que fazer, e é exatamente aí que um dia
## alguém esquece um caso.
signal entrar_na_vila(id: String)
## O jogador vai DESCER numa das cinco masmorras. E a mesma cena da vila: um
## lugar por onde se anda. O que muda e quem mora nele (ver `Vilas.bichos`).
signal entrar_na_masmorra(id: String)
## O jogador fechou o mapa.
signal fechar()

## Proporção das pinturas do Codex (1448×1086). A arte nunca estica: pintura
## deformada é pintura errada.
const PROPORCAO_ARTE := 1448.0 / 1086.0
const ARTE := Vector2(1448.0, 1086.0)

## Quanto a pintura é ampliada além de caber na altura da tela.
##
## Medido nas fotos: o quadro do cliente mostra cerca de metade da largura da
## ilha, e o boneco tem uns 12% da altura da tela. Com a pintura apenas caindo
## dentro da tela (zoom 1), a mesma ilha aparecia inteira e o boneco ficava do
## tamanho de um marcador — foi o que ele recusou.
const ZOOM := 1.9

## Altura do boneco, em fração da altura da tela.
const ALTO_DO_HEROI := 0.13

## A posição do boneco, na fração da pintura (0..1), como o `pos` das regiões.
var heroi := Vector2(-1.0, -1.0)
## Para onde o boneco olha: baixo, cima, esquerda, direita, na tela.
var olhar := Vector2i(0, 1)
## Qual chibi de `art/mundo_herois` anda no mapa (o líder). Quem abre o mapa
## pode trocar; sem troca é o Niwa.
var arte_do_heroi := "niwa_final"
## Fração da LARGURA da pintura por segundo. Mais devagar que a primeira versão:
## com a pintura ampliada, 0,20 atravessava a tela em três segundos.
const VELOCIDADE_HEROI := 0.12
## Quão perto do lugar, na fração da largura, o boneco "está" nele.
const RAIO_CHEGADA := 0.045
const DICA_ANDAR := "WASD / setas / controle andam    ·    Q / E olham outra região    ·    Esc fecha."

var _progresso: ProgressoMundo = null
var _escala := 1.0

## Qual das quatro pinturas está na tela. Abre na do lugar onde o grupo está;
## Q e E folheiam as outras, para o jogador ver o mundo inteiro sem viajar. A
## pintura FOLHEADA aparece inteira, e não ampliada: ali não há boneco para
## seguir, e o que se quer é a vista de longe.
var _bioma_visto := ""
var _texturas := {}

var _raiz: Control = null
var _mapa: Control = null
var _dica: Label = null

## MODO LIVRE, so para teste: qualquer lugar do mapa abre ao confirmar,
## sem barca, sem provisao e sem o castelo do bioma anterior. Liga com
## `-- --mundo-livre` na linha de comando (ver TESTES/MUNDO_LIVRE.bat). O jogo
## normal nao tem como ligar isto: a trava de bioma e decisao do cliente
## (ADR-020), e o modo livre existe para ele conferir cidade e masmorra sem
## precisar vencer a campanha ate la. No modo livre os lugares ganham um ponto
## desenhado, que o jogo normal nao tem: quem testa precisa achar a masmorra sem
## conhecer a pintura de cor.
var livre := OS.get_cmdline_user_args().has("--mundo-livre")


func _ready() -> void:
	## Acima do acampamento (50) e abaixo da rede (60): o mapa abre por cima do
	## preparo e sai de baixo da rede quando ela é chamada de dentro dele.
	layer = 52
	_montar()
	get_viewport().size_changed.connect(_ajustar)
	visible = false


func abrir(p: ProgressoMundo) -> void:
	_progresso = p
	_bioma_visto = MundoMapa.bioma_de(p.regiao)
	## O boneco reaparece em cima do lugar onde o grupo esta.
	if MundoMapa.existe(p.regiao):
		heroi = MundoMapa.REGIOES[p.regiao]["pos"]
	visible = true
	_remontar()


## --- Montagem ----------------------------------------------------------------

func _montar() -> void:
	_raiz = Control.new()
	_raiz.set_anchors_preset(Control.PRESET_FULL_RECT)
	var fundo := ColorRect.new()
	fundo.color = Color(0.04, 0.05, 0.07)
	fundo.set_anchors_preset(Control.PRESET_FULL_RECT)
	_raiz.add_child(fundo)
	add_child(_raiz)

	_escala = TelaEstilo.escala_de(_tela())

	## Uma superfície só, do tamanho da tela: pintura, boneco, plaquinha e a
	## listinha do lugar são desenhados nela, em ordem. Com nós de interface
	## por cima da arte, cada um traria o próprio fundo e a moldura voltava
	## pela porta de trás.
	_mapa = Control.new()
	_mapa.name = "Mapa"
	_mapa.set_anchors_preset(Control.PRESET_FULL_RECT)
	_mapa.draw.connect(_desenhar_mapa)
	## Sem clique (cliente, 22/09/2026): o grupo ANDA pela pintura e confirma
	## em cima do lugar. O clique nas linhas entre cidades saiu inteiro.
	_mapa.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_raiz.add_child(_mapa)

	## A dica é a única coisa que continua sendo texto de interface, porque ela
	## muda a cada passo e tem de poder ser lida sem esforço.
	_dica = TelaEstilo.rotulo(DICA_ANDAR, int(12.0 * _escala), TelaEstilo.TEXTO)
	_dica.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	_dica.offset_left = 12.0 * _escala
	_dica.offset_top = -26.0 * _escala
	_dica.offset_bottom = -6.0 * _escala
	_raiz.add_child(_dica)


func _remontar() -> void:
	if _progresso == null:
		return
	if _dica != null:
		_dica.text = _dica_do_lugar()
	_mapa.queue_redraw()


## --- O grupo anda pela pintura (cliente, 22/09/2026) -----------------------
##
## "O personagem anda livre pelo mapa com WASD, setas e controle. Cidades e
## masmorras sao pontos: o jogador chega e confirma para entrar." Ir e a pe e
## sem custo; o que continua valendo e a TRAVA: o lugar so abre se
## `MundoMapa.alcancaveis` o alcanca com os meios ganhos (barca, passagem do
## castelo). Pintura nao tem mapa de colisao: o boneco anda por toda a arte.

func _heroi_na_tela() -> bool:
	return _progresso != null and _bioma_visto == MundoMapa.bioma_de(_progresso.regiao)


## A direcao pedida agora: setas e controle pelas acoes `ui_*`, WASD a parte.
func _direcao_pedida() -> Vector2:
	var v := Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	if Input.is_physical_key_pressed(KEY_A):
		v.x -= 1.0
	if Input.is_physical_key_pressed(KEY_D):
		v.x += 1.0
	if Input.is_physical_key_pressed(KEY_W):
		v.y -= 1.0
	if Input.is_physical_key_pressed(KEY_S):
		v.y += 1.0
	return v.limit_length(1.0)


func _process(delta: float) -> void:
	if not visible or _progresso == null:
		return
	var dir := _direcao_pedida()
	if dir == Vector2.ZERO:
		return
	## Andar olhando outra regiao traz a pintura de volta para onde o grupo esta.
	if not _heroi_na_tela():
		_bioma_visto = MundoMapa.bioma_de(_progresso.regiao)
	andar(dir, delta)


## Anda o boneco. Publico para o teste. A pintura e 4:3, entao o passo em Y e
## corrigido pela proporcao: a mesma velocidade na tela nas duas direcoes.
func andar(dir: Vector2, delta: float) -> void:
	if dir == Vector2.ZERO:
		return
	heroi += Vector2(dir.x, dir.y * PROPORCAO_ARTE) * VELOCIDADE_HEROI * delta
	heroi = heroi.clamp(Vector2(0.02, 0.03), Vector2(0.98, 0.97))
	if absf(dir.x) >= absf(dir.y):
		olhar = Vector2i(1 if dir.x > 0.0 else -1, 0)
	else:
		olhar = Vector2i(0, 1 if dir.y > 0.0 else -1)
	_dica.text = _dica_do_lugar()
	_mapa.queue_redraw()


## O lugar debaixo do boneco, ou "". So os da pintura em que ele esta.
func lugar_aqui() -> String:
	if _progresso == null:
		return ""
	var melhor := ""
	var perto := RAIO_CHEGADA
	for id: String in MundoMapa.regioes_do_bioma(MundoMapa.bioma_de(_progresso.regiao)):
		var p: Vector2 = MundoMapa.REGIOES[id]["pos"]
		var d := ((p - heroi) * Vector2(1.0, 1.0 / PROPORCAO_ARTE)).length()
		if d <= perto:
			perto = d
			melhor = id
	return melhor


func _aberto(id: String) -> bool:
	return livre or MundoMapa.alcancaveis(_progresso.vencidos).has(id)


## Por que este lugar ainda nao abre: o bioma trancado, ou o meio que falta.
func _motivo_de(id: String) -> String:
	var nome := String(MundoMapa.REGIOES[id]["nome"])
	for r: Dictionary in MundoMapa.rotas_de(id):
		var meio := String(r["meio"])
		if not _progresso.meios().has(meio) and MundoMapa.MEIOS.has(meio):
			return "%s: precisa de %s." % [nome, String(MundoMapa.MEIOS[meio]["nome"])]
	return "%s: %s." % [nome, _motivo_do_bloqueio()]


## A rota que sai deste lugar para OUTRA pintura, ou vazio.
func _fronteira(id: String) -> Dictionary:
	for r: Dictionary in MundoMapa.rotas_de(id):
		if MundoMapa.bioma_de(String(r["para"])) != MundoMapa.bioma_de(id):
			return r
	return {}


func _dica_do_lugar() -> String:
	var id := lugar_aqui()
	if id == "":
		return DICA_ANDAR
	if not _aberto(id):
		return _motivo_de(id)
	var o_que := "ficar em %s" % String(MundoMapa.REGIOES[id]["nome"])
	var v := MundoMapa.vila_de(id)
	if not v.is_empty():
		o_que = "entrar em %s" % String(v["nome"])
	elif Vilas.e_masmorra(id):
		o_que = "descer em %s" % Vilas.nome(id)
	var texto := "Enter / A: %s" % o_que
	if not (MundoMapa.REGIOES[id]["campos"] as Array).is_empty():
		texto += "    ·    1-%d: batalhas" % (MundoMapa.REGIOES[id]["campos"] as Array).size()
	var f := _fronteira(id)
	if not f.is_empty():
		texto += "    ·    F / Y: seguir para %s" % String(
			MundoMapa.REGIOES[String(f["para"])]["nome"])
	return texto


## Confirma o lugar debaixo do boneco. Devolve "" quando entrou, ou o motivo.
## Vila e masmorra abrem direto; lugar so de batalha vira o lugar atual, e as
## batalhas dele saem pelas teclas de numero.
func confirmar() -> String:
	var id := lugar_aqui()
	if id == "":
		return "Ande até uma cidade ou masmorra para entrar."
	if not _aberto(id):
		return _motivo_de(id)
	_progresso.regiao = id
	_remontar()
	var v := MundoMapa.vila_de(id)
	if not v.is_empty():
		entrar_na_vila.emit(String(v["id"]))
	elif Vilas.e_masmorra(id):
		entrar_na_masmorra.emit(id)
	return ""


## A batalha de número `n` (1 a 9) do lugar em que o grupo está. Devolve "" ao
## abrir, ou o motivo. As batalhas saíram da coluna lateral para cá: o painel
## permanente é o que as fotos do cliente não têm.
func escolher_batalha(n: int) -> String:
	var id := lugar_aqui()
	if id == "" or not _aberto(id):
		return "Ande até um lugar aberto para lutar."
	var campos: Array = MundoMapa.REGIOES[id]["campos"]
	if n < 1 or n > campos.size():
		return "Aqui não há batalha %d." % n
	_progresso.regiao = id
	entrar_no_campo.emit(String(campos[n - 1]))
	return ""


## Atravessa para a outra pintura pela rota de fronteira deste lugar (o castelo
## vencido abre a passagem). Devolve "" quando foi, ou o motivo.
func seguir_fronteira() -> String:
	var id := lugar_aqui()
	var f := _fronteira(id) if id != "" else {}
	if f.is_empty():
		return "Daqui não há fronteira."
	var para := String(f["para"])
	if not livre and not _progresso.meios().has(String(f["meio"])):
		return _motivo_de(para)
	_progresso.regiao = para
	_bioma_visto = MundoMapa.bioma_de(para)
	heroi = MundoMapa.REGIOES[para]["pos"]
	_remontar()
	return ""


## O quadro do chibi: 0-3 frente, 4-7 perfil (direita), 8-11 costas; o 1 de
## cada trio e o parado. A troca de quadro da caminhada e da ANIMACOES: aqui
## so se escolhe a DIRECAO, com o quadro parado dela.
func quadro_do_heroi() -> int:
	if olhar.y < 0:
		return 9
	if olhar.x != 0:
		return 5
	return 1


## --- A pintura ----------------------------------------------------------------
##
## O mapa é a pintura do Codex do macrobioma visto. Até 16/09/2026 isto era um
## grafo de pontos sobre fundo liso, e o cliente o recusou: o mapa do mundo é o
## que o Codex pintou (ADR-020). Em 23/09 ele recusou a segunda versão pelo
## motivo oposto — a pintura estava lá, mas encolhida num quadro com painel ao
## lado. Agora ela é a tela.

func _desenhar_mapa() -> void:
	if _progresso == null:
		return
	var tam := _mapa.size
	if tam.x <= 4.0 or tam.y <= 4.0:
		return
	if _bioma_visto == "":
		_bioma_visto = MundoMapa.bioma_de(_progresso.regiao)
	## Com o grupo nesta pintura, a vista é ampliada e rola atrás dele; olhando
	## outra região, a pintura aparece inteira.
	var area := vista_da_arte(tam) if _heroi_na_tela() else retangulo_da_arte(tam)
	var macro := MundoMapa.macrobioma(_bioma_visto)
	var tex := _textura(String(macro.get("arte", "")))
	if tex != null:
		_mapa.draw_texture_rect(tex, area, false)
	else:
		_mapa.draw_rect(area, Color(0.10, 0.12, 0.16))

	var alcance := MundoMapa.alcancaveis(_progresso.vencidos)
	var aberto := false
	for id: String in MundoMapa.regioes_do_bioma(_bioma_visto):
		if alcance.has(id):
			aberto = true
			break

	## Os lugares NÃO ganham marcador: eles já estão pintados na arte. O que
	## aparece é o nome, e só do que está perto do grupo — é a plaquinha da foto.
	## No modo livre entra um ponto em cada um, porque quem testa não conhece a
	## pintura de cor.
	for id: String in MundoMapa.regioes_do_bioma(_bioma_visto):
		var c := _ponto(id, area)
		if livre:
			_mapa.draw_circle(c, 5.0 * _escala, Color(1, 1, 1, 0.55))
		var perto := ((MundoMapa.REGIOES[id]["pos"] as Vector2) - heroi).length()
		if _heroi_na_tela() and perto <= RAIO_CHEGADA * 3.0:
			_rotulo_com_fundo(c + Vector2(0.0, 10.0 * _escala),
				String(MundoMapa.REGIOES[id]["nome"]), int(13.0 * _escala),
				Color(1, 1, 1) if alcance.has(id) else Color(0.78, 0.74, 0.70), true)

	_desenhar_heroi(area)

	## Região ainda fechada: a pintura aparece, escurecida, com o motivo.
	## Esconder o mundo que falta não ensina nada; mostrar e dizer o que abre
	## é o que faz o jogador querer chegar lá.
	if livre:
		aberto = true
		_rotulo_com_fundo(Vector2(12.0, 12.0) * _escala,
			"MODO LIVRE (teste) — todo lugar abre", int(13.0 * _escala), TelaEstilo.PONTO)
	if not aberto:
		_mapa.draw_rect(Rect2(Vector2.ZERO, tam), Color(0, 0, 0, 0.55))
		_rotulo_com_fundo(tam * 0.5, _motivo_do_bloqueio(), int(16.0 * _escala),
			TelaEstilo.TITULO, true)

	_desenhar_placa(tam)


## A plaquinha do canto: onde o grupo está, a provisão e, quando ele pisa num
## lugar com batalhas, a lista numerada delas. É o canto de baixo da foto do
## cliente, e nada mais que isso.
func _desenhar_placa(tam: Vector2) -> void:
	var corpo := int(13.0 * _escala)
	var linha := 22.0 * _escala
	## A pilha começa ACIMA da linha de dica, e não em cima dela: na primeira
	## captura a lista de batalhas caiu sobre o texto do rodapé e as duas
	## ficaram ilegíveis.
	var y := tam.y - 78.0 * _escala
	var aqui := lugar_aqui()
	var campos: Array = MundoMapa.REGIOES[aqui]["campos"] if aqui != "" else []
	if aqui != "" and _aberto(aqui):
		for i in range(campos.size() - 1, -1, -1):
			var campo := String(campos[i])
			var m := TerrainMaps.obter(campo)
			_rotulo_com_fundo(Vector2(12.0 * _escala, y),
				"%d  %s  %s" % [i + 1, "✓" if _progresso.venceu(campo) else "•",
					String(m["nome"])], corpo,
				TelaEstilo.TEXTO_FRACO if _progresso.venceu(campo) else TelaEstilo.TEXTO)
			y -= linha
	var onde := String(MundoMapa.REGIOES[_progresso.regiao]["nome"]) \
		if MundoMapa.existe(_progresso.regiao) else "Aurethis"
	_rotulo_com_fundo(Vector2(12.0 * _escala, y),
		"Provisões %d/%d    ·    %d moedas" % [_progresso.provisoes,
			ProgressoMundo.PROVISAO_MAXIMA, _progresso.moedas], corpo,
		TelaEstilo.TEXTO_FRACO)
	y -= linha * 1.2
	_rotulo_com_fundo(Vector2(12.0 * _escala, y), onde, int(16.0 * _escala),
		TelaEstilo.TITULO)
	## Qual das quatro pinturas está na tela, no alto à direita: no rodapé ela
	## disputava lugar com a plaquinha.
	var macro := MundoMapa.macrobioma(_bioma_visto)
	var i2 := _indice_do_bioma(_bioma_visto)
	_rotulo_com_fundo(Vector2(tam.x - 260.0 * _escala, 12.0 * _escala),
		"Q ◀   %s  (%d/%d)   ▶ E" % [String(macro.get("nome", "")), i2 + 1,
			MundoMapa.MACROBIOMAS.size()], int(14.0 * _escala), TelaEstilo.TITULO)


func _desenhar_heroi(area: Rect2) -> void:
	if not _heroi_na_tela():
		return
	var tex := _textura("res://art/mundo_herois/%s_%d.png" % [arte_do_heroi, quadro_do_heroi()])
	var pe := area.position + area.size * heroi
	var alto := _mapa.size.y * ALTO_DO_HEROI
	var larg := alto * 192.0 / 160.0
	## A sombra vem primeiro e é o que assenta o boneco na pintura: sem ela ele
	## flutua sobre a arte, e isso a captura mostra na hora.
	_mapa.draw_circle(pe, alto * 0.14, Color(0, 0, 0, 0.38))
	if tex == null:
		_mapa.draw_circle(pe - Vector2(0.0, alto * 0.2), alto * 0.16, TelaEstilo.PONTO)
		return
	## O pe da folha esta na linha 152 de 160.
	var r := Rect2(pe - Vector2(larg * 0.5, alto * 152.0 / 160.0), Vector2(larg, alto))
	if olhar.x < 0:
		r = Rect2(r.position + Vector2(larg, 0), Vector2(-larg, alto))
	_mapa.draw_texture_rect(tex, r, false)


## Texto com uma faixa escura por trás. Sobre a pintura, texto solto não se lê.
func _rotulo_com_fundo(onde: Vector2, texto: String, corpo: int, cor: Color,
		centrado := false) -> void:
	var fonte := _mapa.get_theme_default_font()
	var med := fonte.get_string_size(texto, HORIZONTAL_ALIGNMENT_LEFT, -1.0, corpo)
	var x := onde.x - (med.x * 0.5 if centrado else 0.0)
	var folga := 4.0 * _escala
	_mapa.draw_rect(Rect2(Vector2(x - folga, onde.y), med + Vector2(folga * 2.0, folga)),
		Color(0, 0, 0, 0.62))
	_mapa.draw_string(fonte, Vector2(x, onde.y + med.y - folga * 0.5), texto,
		HORIZONTAL_ALIGNMENT_LEFT, -1.0, corpo, cor)


func _motivo_do_bloqueio() -> String:
	var i := _indice_do_bioma(_bioma_visto)
	if i <= 0:
		return "Região fechada"
	var anterior: Dictionary = MundoMapa.MACROBIOMAS[i - 1]
	var castelo := String(MundoMapa.REGIOES[String(anterior["castelo"])]["nome"])
	return "Fechada — vença o %s" % castelo


func _indice_do_bioma(id: String) -> int:
	for i in MundoMapa.MACROBIOMAS.size():
		if String(MundoMapa.MACROBIOMAS[i]["id"]) == id:
			return i
	return 0


func _textura(caminho: String) -> Texture2D:
	if caminho == "":
		return null
	if not _texturas.has(caminho):
		_texturas[caminho] = load(caminho) if ResourceLoader.exists(caminho) else null
	return _texturas[caminho]


## Onde a pintura fica quando ela aparece INTEIRA: o maior retângulo 4:3 que
## cabe, centrado. É a vista de quem folheia outra região — e a prova, no teste,
## de que a arte não estica.
func retangulo_da_arte(tam: Vector2) -> Rect2:
	var larg := tam.x
	var alt := larg / PROPORCAO_ARTE
	if alt > tam.y:
		alt = tam.y
		larg = alt * PROPORCAO_ARTE
	return Rect2((tam - Vector2(larg, alt)) * 0.5, Vector2(larg, alt))


## Onde a pintura fica quando o GRUPO está nela: ampliada por `ZOOM` e centrada
## no boneco, presa nas bordas da arte para não sobrar fundo vazio. Pública para
## o teste: é ela que garante as duas coisas que a foto exige — a pintura cobre
## a tela e a arte não estica.
func vista_da_arte(tam: Vector2) -> Rect2:
	var s := (tam.y / ARTE.y) * ZOOM
	var desenho := ARTE * s
	var pos := tam * 0.5 - heroi * desenho
	## Presa nas bordas: quando a pintura ampliada é maior que a tela, ela nunca
	## deixa aparecer o vazio; quando é menor (tela muito larga), ela centra.
	pos.x = clampf(pos.x, tam.x - desenho.x, 0.0) if desenho.x >= tam.x \
		else (tam.x - desenho.x) * 0.5
	pos.y = clampf(pos.y, tam.y - desenho.y, 0.0) if desenho.y >= tam.y \
		else (tam.y - desenho.y) * 0.5
	return Rect2(pos, desenho)


func _ponto(id: String, area: Rect2) -> Vector2:
	var p: Vector2 = MundoMapa.REGIOES[id]["pos"]
	return area.position + area.size * p


## Qual pintura está na tela. Público para teste e captura.
func bioma_visto() -> String:
	return _bioma_visto


func folhear(passo: int) -> void:
	var n := MundoMapa.MACROBIOMAS.size()
	var i := (_indice_do_bioma(_bioma_visto) + passo + n) % n
	_bioma_visto = String(MundoMapa.MACROBIOMAS[i]["id"])
	_mapa.queue_redraw()


## --- Ajuste -------------------------------------------------------------------

func _tela() -> Vector2:
	return Vector2(get_viewport().get_visible_rect().size)


func _ajustar() -> void:
	_escala = TelaEstilo.escala_de(_tela())
	_dica.add_theme_font_size_override("font_size", int(12.0 * _escala))
	_dica.offset_left = 12.0 * _escala
	_dica.offset_top = -26.0 * _escala
	_dica.offset_bottom = -6.0 * _escala
	_remontar()


func _unhandled_input(evento: InputEvent) -> void:
	if not visible:
		return
	if evento is InputEventKey and evento.pressed and not evento.echo:
		var tecla := (evento as InputEventKey).keycode
		if tecla == KEY_Q:
			folhear(-1)
			get_viewport().set_input_as_handled()
			return
		if tecla == KEY_E:
			folhear(1)
			get_viewport().set_input_as_handled()
			return
		if tecla >= KEY_1 and tecla <= KEY_9:
			_dica.text = _ou_dica(escolher_batalha(int(tecla) - int(KEY_1) + 1))
			get_viewport().set_input_as_handled()
			return
		if (evento as InputEventKey).physical_keycode == KEY_F:
			_dica.text = _ou_dica(seguir_fronteira())
			get_viewport().set_input_as_handled()
			return
	if evento is InputEventJoypadButton and evento.pressed \
			and (evento as InputEventJoypadButton).button_index == JOY_BUTTON_Y:
		_dica.text = _ou_dica(seguir_fronteira())
		get_viewport().set_input_as_handled()
		return
	if evento.is_action_pressed("ui_accept"):
		_dica.text = _ou_dica(confirmar())
		get_viewport().set_input_as_handled()
		return
	if evento.is_action_pressed("ui_cancel"):
		visible = false
		fechar.emit()
		get_viewport().set_input_as_handled()


func _ou_dica(motivo: String) -> String:
	return motivo if motivo != "" else _dica_do_lugar()
