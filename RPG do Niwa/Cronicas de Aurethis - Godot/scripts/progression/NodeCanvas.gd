class_name NodeCanvas
extends Control

## Desenha a rede de progressão: o céu ao fundo, as linhas, os nós e o cursor.
##
## Tudo é desenhado à mão em `_draw`, sem cena nem textura. O motivo é o mesmo do
## resto do projeto — arte gerada em código é auditável e não depende de asset de
## procedência incerta — mas aqui tem um segundo motivo prático: são os sessenta e
## um nós da rede mudando de estado a cada compra, e um nó por Control custaria
## sessenta e um nós de árvore recalculando layout a cada quadro.
##
## Este Control só MOSTRA e responde a "onde eu cliquei". Quem decide se um nó
## pode ser comprado é `ProgressionGraph`; quem guarda o que foi comprado é
## `CharacterProgress`.

signal no_apontado(id: String)
signal no_clicado(id: String)

## Formas por tipo. Cor sozinha não basta: em tela pequena, e para quem não
## distingue vermelho de verde, a silhueta é o que separa um nó de ataque de um
## nó de suporte.
const LADOS := {
	"fisico": 3, "magia": 4, "defesa": 4,
	"suporte": 6, "mobilidade": 3, "especial": 8,
}

const FUNDO := Color(0.043, 0.047, 0.078)
const FUNDO_LONGE := Color(0.086, 0.075, 0.145)
const LINHA_MORTA := Color(0.25, 0.27, 0.38, 0.55)
const LINHA_VIVA := Color(0.62, 0.72, 0.96, 0.95)
const TEXTO := Color(0.94, 0.95, 0.99)
const TEXTO_FRACO := Color(0.60, 0.64, 0.76)

## Raio do nó em unidades de rede (antes da escala de tela).
const RAIO_NO := 22.0

var grafo: ProgressionGraph = null
var adquiridos: Array = []
## Os nós por onde o tabuleiro passou sem acender. Desenhados como pisados, e
## não como acesos: é o que faz o caminho andado aparecer na roda.
var visitados: Array = []
var pontos: int = 0
var selecionado: String = ""
var cor_da_trilha: Color = Color(0.7, 0.7, 0.9)

var _tempo := 0.0
var _escala := 1.0
var _centro := Vector2.ZERO
## Explosões de desbloqueio em curso: {pos, t, cor}.
var _fx: Array = []
## Sacudida curta quando uma compra é recusada.
var _tremor := 0.0
## 0 a 1: a rede cresce do centro quando a tela abre.
var _entrada := 0.0
var _estrelas: Array = []
var _apontado := ""


func _ready() -> void:
	grafo = ProgressionGraph.obter()
	mouse_filter = Control.MOUSE_FILTER_STOP
	_semear_estrelas()
	set_process(true)


## Campo de estrelas fixo, gerado com semente constante para não cintilar
## aleatoriamente a cada abertura da tela. A profundidade vem de três camadas
## com brilhos diferentes.
func _semear_estrelas() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 20260822
	for i in range(220):
		_estrelas.append({
			"p": Vector2(rng.randf(), rng.randf()),
			"r": rng.randf_range(0.6, 1.9),
			"b": rng.randf_range(0.18, 0.85),
			"f": rng.randf_range(0.0, TAU),
		})


func abrir_animacao() -> void:
	_entrada = 0.0


func _process(delta: float) -> void:
	_tempo += delta
	_entrada = minf(1.0, _entrada + delta * 1.7)
	if _tremor > 0.0:
		_tremor = maxf(0.0, _tremor - delta * 4.0)
	var i := _fx.size() - 1
	while i >= 0:
		_fx[i]["t"] += delta
		if _fx[i]["t"] > 0.85:
			_fx.remove_at(i)
		i -= 1
	queue_redraw()


func celebrar(id: String, cor: Color) -> void:
	_fx.append({"pos": id, "t": 0.0, "cor": cor})


func recusar() -> void:
	_tremor = 1.0


## --- Geometria ---------------------------------------------------------------

## Recalcula escala e centro para a rede inteira caber com folga. Feito a cada
## desenho porque a tela pode ser redimensionada a qualquer momento — inclusive
## por girar o celular.
func _enquadrar() -> void:
	var r := grafo.limites()
	var tam := size
	if tam.x <= 4.0 or tam.y <= 4.0:
		return
	## A folga acomoda o raio do nó e o rótulo que aparece sob o selecionado.
	var folga := RAIO_NO * 3.2
	var largura := maxf(1.0, r.size.x + folga * 2.0)
	var altura := maxf(1.0, r.size.y + folga * 2.0)
	_escala = minf(tam.x / largura, tam.y / altura)
	_centro = tam * 0.5 - r.get_center() * _escala


func tela_de(id: String) -> Vector2:
	var p := grafo.posicao(id) * _escala + _centro
	if _tremor > 0.0:
		p += Vector2(sin(_tempo * 60.0), cos(_tempo * 71.0)) * _tremor * 4.0
	return p


## Nó sob um ponto da tela, ou string vazia. Usa raio um pouco maior que o
## desenhado: mira apertada em tela sensível ao toque é frustrante.
func no_em(ponto: Vector2) -> String:
	var alcance := RAIO_NO * _escala * 1.5
	for id in grafo.ordem:
		if tela_de(id).distance_to(ponto) <= alcance:
			return id
	return ""


## --- Desenho -----------------------------------------------------------------

func _draw() -> void:
	if grafo == null:
		return
	_enquadrar()
	_desenhar_ceu()
	_desenhar_arestas()
	_desenhar_nos()
	_desenhar_fx()
	_desenhar_cursor()
	_desenhar_legenda()


## Céu: um gradiente radial falso feito de anéis concêntricos, mais poeira e
## estrelas. Anéis e não `draw_rect` com shader porque o custo é irrisório em
## quarenta passos e não exige material nenhum.
func _desenhar_ceu() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), FUNDO)
	var meio := size * 0.5
	var maior := size.length() * 0.5
	for i in range(24):
		var t := float(i) / 24.0
		var raio := maior * (1.0 - t)
		var c := FUNDO.lerp(FUNDO_LONGE, pow(1.0 - t, 2.2) * 0.9)
		draw_circle(meio, raio, Color(c.r, c.g, c.b, 0.5))

	for e in _estrelas:
		var p: Vector2 = Vector2(e["p"]) * size
		## Cintilar devagar e fora de fase: junto, viraria um pisca-pisca.
		var brilho: float = float(e["b"]) * (0.65 + 0.35 * sin(_tempo * 0.9 + float(e["f"])))
		draw_circle(p, float(e["r"]), Color(0.86, 0.90, 1.0, brilho * 0.7))


func _desenhar_arestas() -> void:
	var vizinhos_do_sel := grafo.vizinhos(selecionado) if selecionado != "" else []
	for par in grafo.arestas():
		var a := String(par[0])
		var b := String(par[1])
		var pa := tela_de(a)
		var pb := tela_de(b)

		var ambos := _pisado(a) and _pisado(b)
		var toca_sel := a == selecionado or b == selecionado
		var vizinho_do_sel := vizinhos_do_sel.has(a) or vizinhos_do_sel.has(b)

		var cor := LINHA_MORTA
		var grossura := 1.6 * _escala
		if ambos:
			## Trilha percorrida: recebe a cor da trilha do personagem, e é o que
			## faz cada build desenhar um caminho visualmente próprio.
			cor = cor_da_trilha
			cor.a = 0.9
			grossura = 3.0 * _escala
		elif toca_sel or vizinho_do_sel:
			## Linha que "acende" ao navegar: mostra para onde as setas levam.
			var pulso := 0.55 + 0.45 * sin(_tempo * 3.4)
			cor = LINHA_VIVA
			cor.a = 0.35 + 0.45 * pulso
			grossura = 2.2 * _escala

		draw_line(pa, pb, cor, maxf(1.0, grossura), true)


func _desenhar_nos() -> void:
	for id in grafo.ordem:
		_desenhar_no(id)


func _desenhar_no(id: String) -> void:
	var d := grafo.no(id)
	var tipo := String(d.get("tipo", "especial"))
	var base := NodeCatalog.cor_do_tipo(tipo)
	var p := tela_de(id)

	## A rede nasce do centro quando a tela abre. Nós de fora entram depois: o
	## atraso por anel é o que faz a animação parecer crescimento e não um
	## zoom de tudo junto.
	var anel := float(d.get("anel", 0))
	var atraso := clampf((_entrada - anel * 0.09) / 0.5, 0.0, 1.0)
	if atraso <= 0.001:
		return
	var suave := 1.0 - pow(1.0 - atraso, 3.0)

	var tem := adquiridos.has(id)
	var fronteira := grafo.na_fronteira(id, _pisados())
	var pode := fronteira and pontos >= grafo.custo(id)

	var raio := RAIO_NO * _escala * suave
	var lados: int = LADOS.get(tipo, 6)
	var giro := PI if tipo == "mobilidade" else 0.0

	if tem:
		## Adquirido: preenchido, com um halo constante.
		_halo(p, raio * 2.0, base, 0.22)
		_forma(p, raio, lados, giro, base)
		_forma(p, raio * 0.52, lados, giro, Color(1, 1, 1, 0.85))
	elif pode:
		## Comprável: pulsa. É o único estado que se mexe sozinho, e por isso o
		## olho encontra sozinho onde dá para gastar.
		var pulso := 0.5 + 0.5 * sin(_tempo * 3.2 + anel)
		_halo(p, raio * (2.0 + pulso * 0.9), base, 0.10 + pulso * 0.20)
		_contorno(p, raio, lados, giro, base, 2.4 * _escala)
		_forma(p, raio * 0.34, lados, giro, base)
	elif fronteira:
		## Alcançável mas sem pontos: aparece, não pulsa. A diferença entre
		## "ainda não" e "nunca" tem que estar na tela.
		_contorno(p, raio, lados, giro, Color(base.r, base.g, base.b, 0.65), 1.8 * _escala)
	else:
		## Bloqueado: apagado, mas nunca invisível — esconder o futuro tira do
		## jogador a chance de planejar.
		var apagado := Color(base.r * 0.45, base.g * 0.45, base.b * 0.5, 0.5)
		_contorno(p, raio * 0.88, lados, giro, apagado, 1.4 * _escala)


func _forma(p: Vector2, raio: float, lados: int, giro: float, cor: Color) -> void:
	if raio < 0.6:
		return
	draw_colored_polygon(_poligono(p, raio, lados, giro), cor)


func _contorno(p: Vector2, raio: float, lados: int, giro: float,
		cor: Color, grossura: float) -> void:
	if raio < 0.6:
		return
	var pts := _poligono(p, raio, lados, giro)
	pts.append(pts[0])
	draw_polyline(pts, cor, maxf(1.0, grossura), true)


func _poligono(p: Vector2, raio: float, lados: int, giro: float) -> PackedVector2Array:
	var pts := PackedVector2Array()
	for i in range(lados):
		var a := giro - PI * 0.5 + TAU * float(i) / float(lados)
		pts.append(p + Vector2(cos(a), sin(a)) * raio)
	return pts


## Brilho: anéis concêntricos com alfa decrescente. Não é blur de verdade, e não
## precisa ser — a três pixels de distância o olho não sabe a diferença.
func _halo(p: Vector2, raio: float, cor: Color, forca: float) -> void:
	for i in range(5):
		var t := float(i) / 5.0
		draw_circle(p, raio * (0.55 + t * 0.75),
			Color(cor.r, cor.g, cor.b, forca * (1.0 - t) * 0.5))


func _desenhar_fx() -> void:
	for f in _fx:
		var p := tela_de(String(f["pos"]))
		var t := float(f["t"]) / 0.85
		var cor: Color = f["cor"]
		## Anel que abre e desbota.
		var raio := RAIO_NO * _escala * (1.0 + t * 4.2)
		draw_arc(p, raio, 0.0, TAU, 40,
			Color(cor.r, cor.g, cor.b, (1.0 - t) * 0.9), 3.0 * _escala, true)
		## Faíscas saindo em oito direções.
		for i in range(8):
			var a := TAU * float(i) / 8.0 + t * 1.2
			var d := Vector2(cos(a), sin(a))
			var de := p + d * raio * 0.55
			var ate := p + d * raio * 0.95
			draw_line(de, ate, Color(1, 1, 1, (1.0 - t) * 0.7), 2.0 * _escala, true)


## Cursor: dois arcos girando em sentidos opostos em volta do nó escolhido.
## Anel cheio some contra o halo do nó adquirido; arco vazado sempre aparece.
func _desenhar_cursor() -> void:
	if selecionado == "" or not grafo.existe(selecionado):
		return
	var p := tela_de(selecionado)
	var raio := RAIO_NO * _escala * (1.75 + 0.10 * sin(_tempo * 3.0))
	## Iterar um literal de Array entrega Variant, e a inferencia de tipo cai
	## junto — dai o `: float` explicito.
	for lado: float in [0.0, PI]:
		var giro: float = _tempo * 1.5 * (1.0 if lado == 0.0 else -1.0) + lado
		for i in range(2):
			var ini: float = giro + PI * float(i)
			draw_arc(p, raio, ini, ini + PI * 0.42, 18, TEXTO, 2.6 * _escala, true)

	## Rótulo colado no nó. O painel lateral já mostra tudo, mas ler o nome sem
	## desviar o olho do cursor é o que faz a navegação fluir.
	var fonte := get_theme_default_font()
	if fonte == null:
		return
	## 17 e não 13: o rótulo saía do tamanho de uma nota de rodapé embaixo de um
	## nó que pulsa e brilha, e era ilegível justamente porque o olho estava
	## ocupado com o nó. É o nome da coisa que se vai comprar — tem de ser lido
	## sem chegar mais perto da tela.
	var tamanho := int(maxf(15.0, 17.0 * _escala))
	var texto := String(grafo.no(selecionado).get("rotulo", ""))
	var largura := fonte.get_string_size(texto, HORIZONTAL_ALIGNMENT_LEFT,
		-1, tamanho).x
	var onde := p + Vector2(-largura * 0.5, raio + float(tamanho) + 4.0)
	draw_string_outline(fonte, onde, texto, HORIZONTAL_ALIGNMENT_LEFT, -1,
		tamanho, 4, FUNDO)
	draw_string(fonte, onde, texto, HORIZONTAL_ALIGNMENT_LEFT, -1, tamanho, TEXTO)


## Legenda das seis famílias de nó, no canto de baixo à esquerda.
##
## O comentário do `NodeCatalog` diz que a cor é "o que deixa o jogador ler a
## rede sem legenda depois dos primeiros minutos". Estava certo na segunda
## metade e errado na primeira: **nos primeiros minutos não havia nada.** Seis
## formas e seis cores, e nenhum lugar na tela dizendo que o hexágono verde é
## suporte. O jogador aprendia clicando em tudo.
##
## Fica no canto de baixo à esquerda porque a rede é um disco centrado: os
## quatro cantos são o único espaço que nunca tem nó em cima, e o de baixo à
## esquerda é o mais longe do painel lateral.
func _desenhar_legenda() -> void:
	var fonte := get_theme_default_font()
	if fonte == null or size.y < 260.0:
		return
	var tamanho := int(maxf(10.0, 12.0 * _escala))
	var passo := float(tamanho) + 8.0
	var tipos := NodeCatalog.TIPOS.keys()
	## A margem de baixo reserva a linha de dica, que o `ProgressionScreen`
	## desenha POR CIMA deste canvas. Sem ela a legenda nascia debaixo de
	## "Setas navegar" e as duas viravam um borrão — a primeira versão fez
	## exatamente isso, e só a captura mostrou.
	var rodape := 34.0 * maxf(1.0, _escala)
	var base := Vector2(16.0, size.y - passo * float(tipos.size()) - rodape)
	## Entra junto com a rede, e não antes: legenda pronta sobre um campo vazio
	## é a primeira coisa que o olho lê, e a primeira coisa não é ela.
	var alfa := clampf((_entrada - 0.45) / 0.4, 0.0, 1.0)
	if alfa <= 0.01:
		return
	for i in range(tipos.size()):
		var tipo := String(tipos[i])
		var cor := NodeCatalog.cor_do_tipo(tipo)
		cor.a = alfa
		var centro := base + Vector2(7.0, passo * float(i))
		_forma(centro, 6.0, int(LADOS.get(tipo, 6)),
			PI if tipo == "mobilidade" else 0.0, cor)
		var txt := Color(TEXTO_FRACO.r, TEXTO_FRACO.g, TEXTO_FRACO.b, alfa)
		draw_string(fonte, centro + Vector2(14.0, float(tamanho) * 0.38),
			NodeCatalog.nome_do_tipo(tipo), HORIZONTAL_ALIGNMENT_LEFT, -1,
			tamanho, txt)


## --- Mouse -------------------------------------------------------------------

func _gui_input(evento: InputEvent) -> void:
	if evento is InputEventMouseMotion:
		var sob := no_em((evento as InputEventMouseMotion).position)
		if sob != _apontado:
			_apontado = sob
			if sob != "":
				no_apontado.emit(sob)
	elif evento is InputEventMouseButton:
		var mb := evento as InputEventMouseButton
		if mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT:
			var sob2 := no_em(mb.position)
			if sob2 != "":
				no_clicado.emit(sob2)
				accept_event()


## Aceso ou andado: os dois contam como pisados para o desenho das ligações.
func _pisado(id: String) -> bool:
	return adquiridos.has(id) or visitados.has(id)


func _pisados() -> Array:
	var saida: Array = adquiridos.duplicate()
	for id in visitados:
		if not saida.has(id):
			saida.append(id)
	return saida
