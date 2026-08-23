class_name TargetCursor3D
extends Node3D

## Cursor que paira sobre o combatente sob mira, dentro da arena.
## Substitui a antiga lista de nomes no menu: o alvo passa a ser escolhido
## olhando para o campo de batalha, não lendo texto.

const COR := Color(0.92, 0.22, 0.24)

var _seta: Label3D
var _tempo := 0.0

func _ready() -> void:
	# Seta desenhada como glifo em billboard: de qualquer ângulo da câmera
	# ela continua lendo como um marcador apontando para o alvo. Uma malha 3D
	# nesta inclinação virava um quadrado sem direção.
	_seta = Label3D.new()
	_seta.text = "▼"
	_seta.font_size = 128
	_seta.pixel_size = 0.0042
	_seta.modulate = COR
	_seta.outline_size = 28
	_seta.outline_modulate = Color(0, 0, 0, 0.85)
	_seta.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_seta.no_depth_test = true
	add_child(_seta)

func _process(delta: float) -> void:
	_tempo += delta
	# Sobe e desce de leve para chamar atenção sem piscar.
	_seta.position.y = sin(_tempo * 4.5) * 0.10

## Move o cursor para cima do alvo indicado.
func mirar(ator: Node3D, altura: float) -> void:
	if ator == null:
		visible = false
		return
	visible = true
	global_position = ator.global_position + Vector3(0, altura, 0)
