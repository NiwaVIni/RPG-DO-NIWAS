class_name FaixaDeRumo
extends CanvasLayer

## A faixa do rumo, no alto à direita: uma frase com o que fazer a seguir.
##
## Uma peça só para o mapa-múndi, o Porto e as vilas. Quem decide QUANDO ela
## aparece é a `TacticsScene`, que é quem sabe que tela está aberta.

var _caixa: PanelContainer = null
var _texto: Label = null


func _init() -> void:
	layer = 40
	visible = false
	var raiz := MarginContainer.new()
	raiz.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	raiz.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	raiz.add_theme_constant_override("margin_top", 18)
	raiz.add_theme_constant_override("margin_right", 22)
	raiz.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(raiz)
	_caixa = PanelContainer.new()
	_caixa.add_theme_stylebox_override("panel",
		TelaEstilo.caixa(TelaEstilo.FUNDO_HUD, TelaEstilo.PONTO, 1, 10))
	_caixa.mouse_filter = Control.MOUSE_FILTER_IGNORE
	raiz.add_child(_caixa)
	_texto = TelaEstilo.rotulo("", 16, TelaEstilo.TEXTO)
	_texto.custom_minimum_size = Vector2(380.0, 0.0)
	_caixa.add_child(_texto)


func mostrar(texto: String) -> void:
	visible = texto != ""
	if visible and _texto.text != "◆ " + texto:
		_texto.text = "◆ " + texto
		Som.tocar("rumo", -8.0)


func esconder() -> void:
	visible = false


func texto() -> String:
	return _texto.text
