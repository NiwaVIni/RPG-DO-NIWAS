class_name StatBar
extends Control

## Barra de HP/Stamina desenhada por código, com moldura escura e preenchimento
## proporcional — o visual compacto que o layout de batalha usa nos painéis.

var valor: float = 1.0
var cor_cheia: Color = Color(0.35, 0.80, 0.45)
var cor_fundo: Color = Color(0.10, 0.10, 0.14, 0.9)
## Marcas verticais opcionais (usado pela Stamina, que tem 7 pontos).
var divisoes: int = 0

func configurar(cor: Color, marcas: int = 0) -> void:
	cor_cheia = cor
	divisoes = marcas
	queue_redraw()

func set_valor(v: float) -> void:
	valor = clampf(v, 0.0, 1.0)
	queue_redraw()

func _draw() -> void:
	var r := Rect2(Vector2.ZERO, size)
	draw_rect(r, cor_fundo)

	var preenchido := Rect2(Vector2.ZERO, Vector2(size.x * valor, size.y))
	draw_rect(preenchido, cor_cheia)

	if divisoes > 1:
		var passo := size.x / float(divisoes)
		for i in range(1, divisoes):
			var x := passo * float(i)
			draw_line(Vector2(x, 0), Vector2(x, size.y), Color(0, 0, 0, 0.45), 1.0)

	draw_rect(r, Color(0.85, 0.85, 0.90, 0.55), false, 1.0)
