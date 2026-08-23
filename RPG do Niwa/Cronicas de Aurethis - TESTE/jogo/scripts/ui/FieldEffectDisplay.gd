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

func _elipse(centro: Vector2, raio: Vector2, lados: int = 40) -> PackedVector2Array:
	var pts := PackedVector2Array()
	for i in lados:
		var a := TAU * float(i) / float(lados)
		pts.append(centro + Vector2(cos(a) * raio.x, sin(a) * raio.y))
	return pts

func _draw() -> void:
	var w := size.x
	var h := size.y
	if w <= 0.0 or h <= 0.0:
		return

	var centro := Vector2(w * 0.5, h * 0.5)

	# Moldura: cápsula escura com contorno claro, para o indicador ler como
	# peça do sistema e não como enfeite solto sobre a arena.
	draw_colored_polygon(_elipse(centro, Vector2(w * 0.5, h * 0.5)), COR_MOLDURA)
	draw_colored_polygon(_elipse(centro, Vector2(w * 0.5 - 2.0, h * 0.5 - 2.0)),
		Color(0.07, 0.08, 0.11))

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

		var contorno := _elipse(c, Vector2(raio, raio))
		draw_polyline(contorno + PackedVector2Array([contorno[0]]),
			COR_MOLDURA if preenchido else Color(0.38, 0.40, 0.46), 1.5)

		# Anel de destaque no elemento mais recente.
		if preenchido and i == novo_idx:
			var realce := _elipse(c, Vector2(raio + 5.0, raio + 5.0))
			draw_polyline(realce + PackedVector2Array([realce[0]]),
				Color(1.0, 0.92, 0.55, 0.9), 2.0)
