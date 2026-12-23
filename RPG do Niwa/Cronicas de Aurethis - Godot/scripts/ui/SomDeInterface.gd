class_name SomDeInterface
extends Node

## O clique dos menus, num lugar só.
##
## Fica por ÚLTIMO na árvore da cena, e é isso que o faz funcionar: o Godot
## entrega o `_input` de baixo para cima, então este nó ouve a tecla antes de
## qualquer tela dizer que ela já foi usada. Ele só ouve — não consome nada.

## Há um menu aberto? Quem sabe é a cena.
var em_menu := Callable()


func _init() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS


func _input(evento: InputEvent) -> void:
	if not em_menu.is_valid() or not bool(em_menu.call()):
		return
	## `traduzir` e não `na_porta`: a porta também PEDE a pausa, e este nó ouve
	## antes de todas as telas. Ele abriria a pausa e o mesmo toque a fecharia.
	evento = Controles.traduzir(evento)
	if not (evento is InputEventKey) or not evento.pressed or evento.echo:
		return
	match (evento as InputEventKey).keycode:
		KEY_UP, KEY_DOWN, KEY_LEFT, KEY_RIGHT, KEY_W, KEY_A, KEY_S, KEY_D:
			Som.tocar("cursor")
		KEY_ENTER, KEY_KP_ENTER, KEY_SPACE:
			Som.tocar("confirma")
		KEY_ESCAPE, KEY_BACKSPACE:
			Som.tocar("cancela")
