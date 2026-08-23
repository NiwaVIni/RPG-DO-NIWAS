class_name GroundMarker3D
extends Node3D

## Círculo no chão sob o combatente. Serve para dois papéis:
## dourado sob o personagem que está no comando, vermelho sob o alvo mirado.
## Fica rente ao piso da arena e gira devagar para não parecer decalque parado.

var _anel: MeshInstance3D
var _mat: StandardMaterial3D
var _tempo := 0.0
var _pulsa := true

func montar(cor: Color, raio: float = 0.85, pulsa: bool = true) -> void:
	_pulsa = pulsa

	_anel = MeshInstance3D.new()
	var tm := TorusMesh.new()
	tm.inner_radius = raio * 0.80
	tm.outer_radius = raio
	tm.rings = 32
	_anel.mesh = tm

	_mat = StandardMaterial3D.new()
	_mat.albedo_color = cor
	_mat.emission_enabled = true
	_mat.emission = cor
	_mat.emission_energy_multiplier = 2.2
	_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_mat.albedo_color.a = 0.85
	_anel.material_override = _mat

	# Ligeiramente acima do piso para não brigar com a superfície da arena.
	_anel.position.y = 0.04
	add_child(_anel)

func _process(delta: float) -> void:
	if _anel == null:
		return
	_tempo += delta
	_anel.rotation.y = _tempo * 0.9
	if _pulsa:
		var p := 0.90 + sin(_tempo * 3.2) * 0.10
		_anel.scale = Vector3(p, 1.0, p)
		_mat.emission_energy_multiplier = 1.8 + sin(_tempo * 3.2) * 0.7

func definir_cor(cor: Color) -> void:
	if _mat:
		_mat.albedo_color = Color(cor.r, cor.g, cor.b, 0.85)
		_mat.emission = cor
