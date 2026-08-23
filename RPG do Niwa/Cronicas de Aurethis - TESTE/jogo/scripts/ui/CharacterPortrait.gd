class_name CharacterPortrait
extends Control

## Retrato-placeholder desenhado por código. Cada papel de combate tem uma
## silhueta própria e cada personagem uma paleta derivada do seu elemento
## (GDD seção 3), para que os 16 sejam distinguíveis de relance sem arte final.
##
## São formas originais e genéricas de fantasia — a arte definitiva entra depois.

## Paleta por personagem: [cor da roupa, cor de destaque (cabelo/detalhe)]
const PALETAS := {
	"Kael":    [Color(0.30, 0.38, 0.55), Color(0.85, 0.78, 0.55)],
	"Brenna":  [Color(0.55, 0.28, 0.25), Color(0.90, 0.55, 0.25)],
	"Sable":   [Color(0.25, 0.28, 0.32), Color(0.45, 0.75, 0.50)],
	"Rook":    [Color(0.35, 0.42, 0.30), Color(0.80, 0.70, 0.45)],
	"Ondina":  [Color(0.25, 0.50, 0.70), Color(0.65, 0.88, 0.95)],
	"Pyrrhus": [Color(0.60, 0.25, 0.20), Color(0.95, 0.65, 0.25)],
	"Wren":    [Color(0.88, 0.86, 0.80), Color(0.95, 0.85, 0.45)],
	"Tobias":  [Color(0.75, 0.72, 0.62), Color(0.85, 0.70, 0.35)],
	"Garrik":  [Color(0.45, 0.40, 0.32), Color(0.70, 0.60, 0.35)],
	"Ymira":   [Color(0.40, 0.45, 0.40), Color(0.75, 0.72, 0.60)],
	"Fenn":    [Color(0.35, 0.55, 0.50), Color(0.90, 0.88, 0.80)],
	"Kiri":    [Color(0.42, 0.38, 0.52), Color(0.70, 0.85, 0.70)],
	"Orin":    [Color(0.38, 0.32, 0.48), Color(0.80, 0.60, 0.85)],
	"Sela":    [Color(0.45, 0.42, 0.60), Color(0.75, 0.85, 0.95)],
	"Vex":     [Color(0.50, 0.30, 0.42), Color(0.90, 0.70, 0.55)],
	"Nyla":    [Color(0.35, 0.40, 0.58), Color(0.85, 0.80, 0.90)],
}

const PELE := Color(0.85, 0.72, 0.60)
const CONTORNO := Color(0.10, 0.10, 0.14, 0.85)

var character_name: String = ""
var role_name: String = ""
var esmaecido: bool = false

func setup(nome: String, papel: String) -> void:
	character_name = nome
	role_name = papel
	queue_redraw()

func set_esmaecido(v: bool) -> void:
	if esmaecido != v:
		esmaecido = v
		queue_redraw()

func _paleta() -> Array:
	return PALETAS.get(character_name, [Color(0.4, 0.4, 0.45), Color(0.8, 0.8, 0.8)])

func _draw() -> void:
	var w := size.x
	var h := size.y
	if w <= 0.0 or h <= 0.0:
		return

	var p := _paleta()
	var roupa: Color = p[0]
	var destaque: Color = p[1]
	var pele := PELE

	if esmaecido:
		roupa = roupa.darkened(0.55)
		destaque = destaque.darkened(0.55)
		pele = pele.darkened(0.55)

	# Proporções relativas para o retrato escalar junto com o painel.
	var cx := w * 0.5
	var cabeca_r := h * 0.16
	var cabeca_y := h * 0.26

	match role_name:
		"Guerreiro":
			_corpo_largo(cx, h, roupa, 0.30)
			_arma_lamina(cx + w * 0.28, h, destaque)
		"Ladino":
			_corpo_esguio(cx, h, roupa)
			_capuz(cx, cabeca_y, cabeca_r, roupa.lightened(0.1))
		"Mago":
			_manto(cx, h, roupa)
			_chapeu_pontudo(cx, cabeca_y - cabeca_r, cabeca_r, destaque)
		"Clérigo":
			_manto(cx, h, roupa)
			_auréola(cx, cabeca_y - cabeca_r * 1.5, cabeca_r, destaque)
		"Tanque":
			_corpo_largo(cx, h, roupa, 0.38)
			_escudo(cx - w * 0.30, h * 0.55, w * 0.16, h * 0.30, destaque)
		"Monge":
			_corpo_esguio(cx, h, roupa)
			_faixa(cx, cabeca_y - cabeca_r * 0.35, cabeca_r, destaque)
		"Invocador":
			_manto(cx, h, roupa)
			_orbe(cx + w * 0.26, h * 0.42, h * 0.07, destaque)
		_:
			# Bardo/Suporte e qualquer papel novo
			_corpo_esguio(cx, h, roupa)
			_capa(cx, h, roupa.lightened(0.15))
			_orbe(cx + w * 0.24, h * 0.55, h * 0.05, destaque)

	# Cabeça e cabelo, comuns a todos.
	draw_circle(Vector2(cx, cabeca_y), cabeca_r, pele)
	draw_arc(Vector2(cx, cabeca_y), cabeca_r, PI, TAU, 16, destaque, cabeca_r * 0.55)
	draw_arc(Vector2(cx, cabeca_y), cabeca_r, 0.0, TAU, 24, CONTORNO, 1.5)

func _corpo_largo(cx: float, h: float, cor: Color, meia_largura: float) -> void:
	var w := size.x
	var ombro := h * 0.42
	var pts := PackedVector2Array([
		Vector2(cx - w * meia_largura, ombro),
		Vector2(cx + w * meia_largura, ombro),
		Vector2(cx + w * (meia_largura - 0.06), h * 0.95),
		Vector2(cx - w * (meia_largura - 0.06), h * 0.95),
	])
	draw_colored_polygon(pts, cor)
	draw_polyline(pts + PackedVector2Array([pts[0]]), CONTORNO, 1.5)

func _corpo_esguio(cx: float, h: float, cor: Color) -> void:
	var w := size.x
	var pts := PackedVector2Array([
		Vector2(cx - w * 0.20, h * 0.44),
		Vector2(cx + w * 0.20, h * 0.44),
		Vector2(cx + w * 0.14, h * 0.95),
		Vector2(cx - w * 0.14, h * 0.95),
	])
	draw_colored_polygon(pts, cor)
	draw_polyline(pts + PackedVector2Array([pts[0]]), CONTORNO, 1.5)

func _manto(cx: float, h: float, cor: Color) -> void:
	var w := size.x
	var pts := PackedVector2Array([
		Vector2(cx - w * 0.16, h * 0.42),
		Vector2(cx + w * 0.16, h * 0.42),
		Vector2(cx + w * 0.34, h * 0.95),
		Vector2(cx - w * 0.34, h * 0.95),
	])
	draw_colored_polygon(pts, cor)
	draw_polyline(pts + PackedVector2Array([pts[0]]), CONTORNO, 1.5)

func _capa(cx: float, h: float, cor: Color) -> void:
	var w := size.x
	var pts := PackedVector2Array([
		Vector2(cx - w * 0.22, h * 0.44),
		Vector2(cx - w * 0.36, h * 0.92),
		Vector2(cx - w * 0.10, h * 0.80),
	])
	draw_colored_polygon(pts, cor)

func _capuz(cx: float, y: float, r: float, cor: Color) -> void:
	var pts := PackedVector2Array([
		Vector2(cx - r * 1.35, y + r * 0.5),
		Vector2(cx, y - r * 1.30),
		Vector2(cx + r * 1.35, y + r * 0.5),
	])
	draw_colored_polygon(pts, cor)
	draw_polyline(pts + PackedVector2Array([pts[0]]), CONTORNO, 1.5)

func _chapeu_pontudo(cx: float, y: float, r: float, cor: Color) -> void:
	var pts := PackedVector2Array([
		Vector2(cx - r * 1.5, y + r * 0.35),
		Vector2(cx + r * 1.5, y + r * 0.35),
		Vector2(cx + r * 0.2, y - r * 1.9),
	])
	draw_colored_polygon(pts, cor)
	draw_polyline(pts + PackedVector2Array([pts[0]]), CONTORNO, 1.5)

func _auréola(cx: float, y: float, r: float, cor: Color) -> void:
	draw_arc(Vector2(cx, y), r * 0.95, 0.0, TAU, 24, cor, 3.0)

func _faixa(cx: float, y: float, r: float, cor: Color) -> void:
	draw_rect(Rect2(cx - r * 1.15, y - r * 0.18, r * 2.3, r * 0.36), cor)

func _arma_lamina(x: float, h: float, cor: Color) -> void:
	var largura := size.x * 0.05
	draw_rect(Rect2(x - largura * 0.5, h * 0.30, largura, h * 0.55), cor)
	draw_rect(Rect2(x - largura * 1.6, h * 0.62, largura * 3.2, h * 0.035), cor.darkened(0.3))

func _escudo(x: float, y: float, w: float, h: float, cor: Color) -> void:
	var pts := PackedVector2Array([
		Vector2(x - w * 0.5, y - h * 0.5),
		Vector2(x + w * 0.5, y - h * 0.5),
		Vector2(x + w * 0.5, y + h * 0.2),
		Vector2(x, y + h * 0.5),
		Vector2(x - w * 0.5, y + h * 0.2),
	])
	draw_colored_polygon(pts, cor)
	draw_polyline(pts + PackedVector2Array([pts[0]]), CONTORNO, 1.5)

func _orbe(x: float, y: float, r: float, cor: Color) -> void:
	draw_circle(Vector2(x, y), r, cor)
	draw_arc(Vector2(x, y), r, 0.0, TAU, 20, CONTORNO, 1.2)
