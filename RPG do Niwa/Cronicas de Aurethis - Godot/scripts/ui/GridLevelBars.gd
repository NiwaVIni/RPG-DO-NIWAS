class_name GridLevelBars
extends Control

## Traços que mostram até que nível da grade de Elementos o personagem liberou
## nesta batalha. Os traços acesos sobem conforme ele acerta ataques físicos.
##
## Peça da cena de batalha antiga (`scenes/battle/BattleScene3D.gd`), mantida
## enquanto ela existir; a batalha tática não usa este mostrador.

const TOTAL := 8

var nivel: int = 1

func definir(n: int) -> void:
	nivel = clampi(n, 0, TOTAL)
	queue_redraw()

func _draw() -> void:
	var largura := size.x / float(TOTAL)
	var traco_l := largura * 0.68
	var altura := maxf(2.0, size.y * 0.30)

	for i: int in range(TOTAL):
		var aceso := i < nivel
		# Os traços acesos crescem um pouco para a direita, dando a leitura
		# de progresso mesmo de relance.
		var h := altura * (1.0 + float(i) * 0.10) if aceso else altura
		var x := largura * float(i)
		var y := size.y * 0.5 - h * 0.5
		var cor := Color(0.55, 0.95, 0.45) if aceso else Color(0.20, 0.34, 0.22)
		draw_rect(Rect2(x, y, traco_l, h), cor)
