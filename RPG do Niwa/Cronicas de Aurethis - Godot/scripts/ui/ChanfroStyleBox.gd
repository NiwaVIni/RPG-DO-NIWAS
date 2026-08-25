class_name ChanfroStyleBox
extends StyleBox

## Caixa da HUD com cantos chanfrados: em vez de arredondar, dois cantos
## opostos são cortados em diagonal.
##
## É o recorte que afasta a HUD da cara de "card" moderno sem cair no quadrado
## puro. Forma geométrica própria, montada aqui do zero — nenhum contorno,
## proporção de moldura ou marca vem de arte de terceiro.
##
## Godot não tem isso pronto — StyleBoxFlat só arredonda — então o desenho
## é feito à mão via RenderingServer.

@export var cor_fundo: Color = Color(0.04, 0.05, 0.07, 0.94)
@export var cor_borda: Color = Color(0.80, 0.82, 0.88)
@export var espessura: float = 2.0
@export var chanfro: float = 13.0

## Quais cantos cortar. O padrão é superior-direito e inferior-esquerdo.
@export var cortar_sup_dir: bool = true
@export var cortar_inf_esq: bool = true
@export var cortar_sup_esq: bool = false
@export var cortar_inf_dir: bool = false

func _contorno(rect: Rect2) -> PackedVector2Array:
	var x := rect.position.x
	var y := rect.position.y
	var w := rect.size.x
	var h := rect.size.y
	var c: float = minf(chanfro, minf(w, h) * 0.5)

	var pts := PackedVector2Array()

	# Superior-esquerdo
	if cortar_sup_esq:
		pts.append(Vector2(x + c, y))
	else:
		pts.append(Vector2(x, y))

	# Superior-direito
	if cortar_sup_dir:
		pts.append(Vector2(x + w - c, y))
		pts.append(Vector2(x + w, y + c))
	else:
		pts.append(Vector2(x + w, y))

	# Inferior-direito
	if cortar_inf_dir:
		pts.append(Vector2(x + w, y + h - c))
		pts.append(Vector2(x + w - c, y + h))
	else:
		pts.append(Vector2(x + w, y + h))

	# Inferior-esquerdo
	if cortar_inf_esq:
		pts.append(Vector2(x + c, y + h))
		pts.append(Vector2(x, y + h - c))
	else:
		pts.append(Vector2(x, y + h))

	if cortar_sup_esq:
		pts.append(Vector2(x, y + c))

	return pts

func _draw(to_canvas_item: RID, rect: Rect2) -> void:
	var pts := _contorno(rect)
	if pts.size() < 3:
		return

	var cores := PackedColorArray()
	for i in pts.size():
		cores.append(cor_fundo)
	RenderingServer.canvas_item_add_polygon(to_canvas_item, pts, cores)

	# A borda fecha o contorno voltando ao primeiro ponto.
	var linha := pts.duplicate()
	linha.append(pts[0])
	var cores_borda := PackedColorArray()
	for i in linha.size():
		cores_borda.append(cor_borda)
	RenderingServer.canvas_item_add_polyline(to_canvas_item, linha, cores_borda, espessura)

func _get_draw_rect(rect: Rect2) -> Rect2:
	return rect
