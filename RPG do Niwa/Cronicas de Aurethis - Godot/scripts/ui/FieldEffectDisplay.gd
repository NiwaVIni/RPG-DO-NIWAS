class_name FieldEffectDisplay
extends Control

## Indicador do Efeito de Campo: UM elemento visual só, oval e compacto,
## no canto superior esquerdo. As três posições internas são os três últimos
## Elementos usados, do mais ANTIGO à esquerda para o mais NOVO à direita.
##
## Só apresentação — a regra de quem entra e sai continua em FieldEffect.gd.

const COR_MOLDURA := Color(0.88, 0.88, 0.92)
const COR_VAZIO := Color(0.20, 0.20, 0.24)

## Cores dos slots já na ordem de exibição (antigo → novo).
var slots_exibidos: Array[String] = []

func definir(slots_do_campo: Array) -> void:
	# FieldEffect guarda o mais recente na frente; aqui a leitura é ao
	# contrário, então a lista é invertida na hora de desenhar.
	slots_exibidos.clear()
	for i in range(slots_do_campo.size() - 1, -1, -1):
		slots_exibidos.append(slots_do_campo[i])
	queue_redraw()

## Contorno da elipse. Muitos lados de proposito: `draw_colored_polygon` nao
## suaviza serrilhado, entao a unica defesa contra a escadinha no contorno e ter
## segmentos curtos o bastante para o olho nao separar - somado a linha
## antisserrilhada desenhada por cima da borda.
func _elipse(centro: Vector2, raio: Vector2, lados: int = 96) -> PackedVector2Array:
	var pts := PackedVector2Array()
	for i in lados:
		var a := TAU * float(i) / float(lados)
		pts.append(centro + Vector2(cos(a) * raio.x, sin(a) * raio.y))
	return pts

## Contorno fechado e antisserrilhado. Fechar o traco importa: sem repetir o
## primeiro ponto sobrava um vao visivel no encontro das pontas.
func _contornar(pts: PackedVector2Array, cor: Color, largura: float) -> void:
	draw_polyline(pts + PackedVector2Array([pts[0]]), cor, largura, true)

func _draw() -> void:
	var w := size.x
	var h := size.y
	if w <= 0.0 or h <= 0.0:
		return

	var centro := Vector2(w * 0.5, h * 0.5)

	# Moldura: cápsula escura com contorno claro, para o indicador ler como
	# peça do sistema e não como enfeite solto sobre a arena.
	draw_colored_polygon(_elipse(centro, Vector2(w * 0.5 - 1.0, h * 0.5 - 1.0)),
		Color(0.07, 0.08, 0.11))
	_contornar(_elipse(centro, Vector2(w * 0.5 - 1.0, h * 0.5 - 1.0)), COR_MOLDURA, 1.6)

	# Três slots circulares iguais, do mais antigo (esquerda) ao mais novo
	# (direita). O mais novo ganha um anel externo para se destacar.
	var raio := h * 0.30
	var passo := w * 0.235
	var x0 := w * 0.50 - passo
	var novo_idx := slots_exibidos.size() - 1

	for i in 3:
		var c := Vector2(x0 + passo * float(i), centro.y)
		var preenchido := i < slots_exibidos.size()
		var cor := COR_VAZIO
		if preenchido:
			cor = FieldEffect.COLORS[slots_exibidos[i]]["cor"]

		# Poço do slot, sempre visível mesmo vazio.
		draw_colored_polygon(_elipse(c, Vector2(raio + 3.0, raio + 3.0)),
			Color(0.16, 0.17, 0.21))
		draw_colored_polygon(_elipse(c, Vector2(raio, raio)), cor)

		_contornar(_elipse(c, Vector2(raio, raio)),
			COR_MOLDURA if preenchido else Color(0.38, 0.40, 0.46), 1.5)

		# Anel de destaque no elemento mais recente.
		if preenchido and i == novo_idx:
			_contornar(_elipse(c, Vector2(raio + 5.0, raio + 5.0)),
				Color(1.0, 0.92, 0.55, 0.9), 2.0)
