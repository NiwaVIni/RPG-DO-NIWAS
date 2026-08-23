class_name SpellFX
extends Node3D

## Efeitos visuais das magias. Cada cor elemental tem carga, viagem e impacto
## próprios — fogo estoura, gelo cai em lascas, vento gira, terra sobe do chão,
## luz desce em coluna e trevas implodem.
##
## Tudo montado com primitivas e partículas, sem asset externo.

const DURACAO_CARGA := 0.45
const DURACAO_VIAGEM := 0.28

static func cor_de(nome_cor: String) -> Color:
	if FieldEffect.COLORS.has(nome_cor):
		return FieldEffect.COLORS[nome_cor]["cor"]
	return Color(0.85, 0.85, 0.90)

static func _mat_brilho(cor: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = cor
	m.emission_enabled = true
	m.emission = cor
	m.emission_energy_multiplier = 3.0
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	return m

static func _esfera(raio: float) -> SphereMesh:
	var s := SphereMesh.new()
	s.radius = raio
	s.height = raio * 2.0
	return s

## Orbe que se forma nas mãos de quem conjura, cresce e pulsa.
static func carga(pai: Node3D, ponto: Vector3, nome_cor: String) -> Node3D:
	var cor := cor_de(nome_cor)
	var orbe := MeshInstance3D.new()
	orbe.mesh = _esfera(0.10)
	orbe.material_override = _mat_brilho(cor)
	orbe.position = ponto
	orbe.scale = Vector3.ZERO
	pai.add_child(orbe)

	# Anel que gira em volta do orbe enquanto carrega.
	var anel := MeshInstance3D.new()
	var tm := TorusMesh.new()
	tm.inner_radius = 0.20
	tm.outer_radius = 0.24
	anel.mesh = tm
	anel.material_override = _mat_brilho(cor.lightened(0.25))
	orbe.add_child(anel)

	var luz := OmniLight3D.new()
	luz.light_color = cor
	luz.light_energy = 0.0
	luz.omni_range = 4.0
	orbe.add_child(luz)

	var t := orbe.create_tween()
	t.set_trans(Tween.TRANS_BACK)
	t.tween_property(orbe, "scale", Vector3.ONE * 1.35, DURACAO_CARGA).set_ease(Tween.EASE_OUT)
	t.parallel().tween_property(luz, "light_energy", 2.2, DURACAO_CARGA)
	t.parallel().tween_property(anel, "rotation:y", TAU * 2.0, DURACAO_CARGA)
	return orbe

## Leva o orbe carregado até o alvo.
static func viajar(orbe: Node3D, destino: Vector3) -> void:
	if not is_instance_valid(orbe):
		return
	var t := orbe.create_tween()
	t.set_trans(Tween.TRANS_QUAD)
	t.tween_property(orbe, "global_position", destino, DURACAO_VIAGEM).set_ease(Tween.EASE_IN)
	await t.finished

## Impacto no alvo, com formato próprio por cor.
static func impacto(pai: Node3D, ponto: Vector3, nome_cor: String) -> void:
	var cor := cor_de(nome_cor)
	match nome_cor:
		"vermelho": _impacto_fogo(pai, ponto, cor)
		"azul": _impacto_gelo(pai, ponto, cor)
		"verde": _impacto_vento(pai, ponto, cor)
		"amarelo": _impacto_terra(pai, ponto, cor)
		"branco": _impacto_luz(pai, ponto, cor)
		"preto": _impacto_trevas(pai, ponto, cor)
		_: _clarao(pai, ponto, cor, 1.0)

static func _clarao(pai: Node3D, ponto: Vector3, cor: Color, escala: float) -> MeshInstance3D:
	var bola := MeshInstance3D.new()
	bola.mesh = _esfera(0.35)
	var mat := _mat_brilho(cor)
	bola.material_override = mat
	bola.position = ponto
	bola.scale = Vector3.ZERO
	pai.add_child(bola)

	var luz := OmniLight3D.new()
	luz.light_color = cor
	luz.light_energy = 4.0
	luz.omni_range = 6.0
	bola.add_child(luz)

	var t := bola.create_tween()
	t.tween_property(bola, "scale", Vector3.ONE * (2.2 * escala), 0.22).set_ease(Tween.EASE_OUT)
	t.parallel().tween_property(mat, "albedo_color:a", 0.0, 0.34)
	t.parallel().tween_property(luz, "light_energy", 0.0, 0.34)
	t.tween_callback(bola.queue_free)
	return bola

static func _particulas(pai: Node3D, ponto: Vector3, cor: Color, quantidade: int,
		vel_min: float, vel_max: float, gravidade: float, raio_forma: float) -> void:
	var p := GPUParticles3D.new()
	p.position = ponto
	p.amount = quantidade
	p.lifetime = 0.85
	p.one_shot = true
	p.explosiveness = 0.92

	var mat := ParticleProcessMaterial.new()
	mat.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_SPHERE
	mat.emission_sphere_radius = raio_forma
	mat.direction = Vector3(0, 1, 0)
	mat.spread = 180.0
	mat.initial_velocity_min = vel_min
	mat.initial_velocity_max = vel_max
	mat.gravity = Vector3(0, gravidade, 0)
	mat.scale_min = 0.10
	mat.scale_max = 0.26
	mat.color = cor
	p.process_material = mat

	var quad := QuadMesh.new()
	quad.size = Vector2(0.22, 0.22)
	p.draw_pass_1 = quad
	p.material_override = _mat_brilho(cor)

	pai.add_child(p)
	p.emitting = true
	p.finished.connect(p.queue_free)

static func _impacto_fogo(pai: Node3D, ponto: Vector3, cor: Color) -> void:
	_clarao(pai, ponto, cor, 1.2)
	_particulas(pai, ponto, cor, 60, 3.0, 6.0, 2.5, 0.3)
	_particulas(pai, ponto + Vector3(0, 0.4, 0), cor.lightened(0.35), 30, 1.5, 3.5, 3.0, 0.5)

static func _impacto_gelo(pai: Node3D, ponto: Vector3, cor: Color) -> void:
	_clarao(pai, ponto, cor, 0.8)
	# Lascas caindo em volta do alvo.
	for i in 7:
		var lasca := MeshInstance3D.new()
		var b := BoxMesh.new()
		b.size = Vector3(0.09, 0.62, 0.09)
		lasca.mesh = b
		var mat := _mat_brilho(cor.lightened(0.2))
		lasca.material_override = mat
		var ang := TAU * float(i) / 7.0
		lasca.position = ponto + Vector3(cos(ang) * 0.55, 2.2, sin(ang) * 0.55)
		lasca.rotation_degrees = Vector3(randf_range(-18, 18), randf_range(0, 360), randf_range(-18, 18))
		pai.add_child(lasca)
		var t := lasca.create_tween()
		t.set_trans(Tween.TRANS_QUAD)
		t.tween_interval(float(i) * 0.035)
		t.tween_property(lasca, "position:y", ponto.y + 0.1, 0.20).set_ease(Tween.EASE_IN)
		t.tween_property(mat, "albedo_color:a", 0.0, 0.22)
		t.tween_callback(lasca.queue_free)

static func _impacto_vento(pai: Node3D, ponto: Vector3, cor: Color) -> void:
	# Anéis que sobem girando.
	for i in 3:
		var anel := MeshInstance3D.new()
		var tm := TorusMesh.new()
		tm.inner_radius = 0.30
		tm.outer_radius = 0.38
		anel.mesh = tm
		var mat := _mat_brilho(cor)
		anel.material_override = mat
		anel.position = ponto + Vector3(0, float(i) * 0.22, 0)
		pai.add_child(anel)
		var t := anel.create_tween()
		t.set_trans(Tween.TRANS_SINE)
		t.tween_interval(float(i) * 0.06)
		t.parallel().tween_property(anel, "position:y", ponto.y + 2.0, 0.55)
		t.parallel().tween_property(anel, "rotation:y", TAU * 2.5, 0.55)
		t.parallel().tween_property(anel, "scale", Vector3(1.7, 1.7, 1.7), 0.55)
		t.parallel().tween_property(mat, "albedo_color:a", 0.0, 0.55)
		t.tween_callback(anel.queue_free)
	_particulas(pai, ponto, cor, 40, 2.0, 4.0, 1.2, 0.4)

static func _impacto_terra(pai: Node3D, ponto: Vector3, cor: Color) -> void:
	# Estacas de pedra irrompendo do chão.
	for i in 5:
		var pedra := MeshInstance3D.new()
		var cm := CylinderMesh.new()
		cm.top_radius = 0.0
		cm.bottom_radius = 0.22
		cm.height = 1.1
		pedra.mesh = cm
		var mat := _mat_brilho(cor.darkened(0.15))
		pedra.material_override = mat
		var ang := TAU * float(i) / 5.0
		var alvo_pos := ponto + Vector3(cos(ang) * 0.6, 0.0, sin(ang) * 0.6)
		pedra.position = alvo_pos - Vector3(0, 1.3, 0)
		pedra.rotation_degrees = Vector3(randf_range(-12, 12), 0, randf_range(-12, 12))
		pai.add_child(pedra)
		var t := pedra.create_tween()
		t.set_trans(Tween.TRANS_BACK)
		t.tween_interval(float(i) * 0.05)
		t.tween_property(pedra, "position:y", alvo_pos.y + 0.2, 0.22).set_ease(Tween.EASE_OUT)
		t.tween_interval(0.16)
		t.tween_property(pedra, "position:y", alvo_pos.y - 1.4, 0.26).set_ease(Tween.EASE_IN)
		t.tween_callback(pedra.queue_free)
	_particulas(pai, ponto, cor.darkened(0.2), 35, 1.5, 3.5, 6.0, 0.5)

static func _impacto_luz(pai: Node3D, ponto: Vector3, cor: Color) -> void:
	# Coluna descendo do alto.
	var coluna := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = 0.55
	cm.bottom_radius = 0.55
	cm.height = 5.0
	coluna.mesh = cm
	var mat := _mat_brilho(cor)
	mat.albedo_color.a = 0.55
	coluna.material_override = mat
	coluna.position = ponto + Vector3(0, 2.5, 0)
	coluna.scale = Vector3(0.1, 1.0, 0.1)
	pai.add_child(coluna)

	var luz := OmniLight3D.new()
	luz.light_color = cor
	luz.light_energy = 3.5
	luz.omni_range = 7.0
	luz.position = Vector3(0, -2.0, 0)
	coluna.add_child(luz)

	var t := coluna.create_tween()
	t.set_trans(Tween.TRANS_CUBIC)
	t.tween_property(coluna, "scale", Vector3(1.0, 1.0, 1.0), 0.18).set_ease(Tween.EASE_OUT)
	t.tween_interval(0.20)
	t.parallel().tween_property(mat, "albedo_color:a", 0.0, 0.40)
	t.parallel().tween_property(luz, "light_energy", 0.0, 0.40)
	t.tween_callback(coluna.queue_free)
	_particulas(pai, ponto, cor, 40, 0.8, 2.2, -1.5, 0.45)

static func _impacto_trevas(pai: Node3D, ponto: Vector3, cor: Color) -> void:
	# Esfera que cresce e implode puxando partículas para dentro.
	var bola := MeshInstance3D.new()
	bola.mesh = _esfera(0.5)
	var mat := _mat_brilho(cor)
	mat.emission_energy_multiplier = 1.5
	bola.material_override = mat
	bola.position = ponto
	bola.scale = Vector3.ZERO
	pai.add_child(bola)

	var t := bola.create_tween()
	t.set_trans(Tween.TRANS_CUBIC)
	t.tween_property(bola, "scale", Vector3.ONE * 1.7, 0.30).set_ease(Tween.EASE_OUT)
	t.tween_property(bola, "scale", Vector3.ZERO, 0.22).set_ease(Tween.EASE_IN)
	t.tween_callback(bola.queue_free)
	_particulas(pai, ponto, cor.lightened(0.3), 45, 2.5, 4.5, 0.0, 0.7)

## Efeito de cura: brilho subindo em volta do alvo.
static func cura(pai: Node3D, ponto: Vector3) -> void:
	var cor := Color(0.45, 0.95, 0.55)
	_particulas(pai, ponto, cor, 45, 1.2, 2.8, -2.0, 0.45)
	_clarao(pai, ponto + Vector3(0, 0.6, 0), cor, 0.7)

## Rastro do golpe físico — um arco claro no ponto de impacto.
static func corte(pai: Node3D, ponto: Vector3, tier: int) -> void:
	var cor: Color = [Color(0.95, 0.95, 1.0), Color(1.0, 0.92, 0.65), Color(1.0, 0.70, 0.45)][clampi(tier, 0, 2)]
	var escala: float = [0.7, 1.0, 1.4][clampi(tier, 0, 2)]

	var arco := MeshInstance3D.new()
	var tm := TorusMesh.new()
	tm.inner_radius = 0.35
	tm.outer_radius = 0.46
	arco.mesh = tm
	var mat := _mat_brilho(cor)
	arco.material_override = mat
	arco.position = ponto
	arco.rotation_degrees = Vector3(72.0, 0.0, randf_range(-40.0, 40.0))
	arco.scale = Vector3(0.3, 0.3, 0.3) * escala
	pai.add_child(arco)

	var t := arco.create_tween()
	t.set_trans(Tween.TRANS_QUAD)
	t.tween_property(arco, "scale", Vector3.ONE * 1.5 * escala, 0.16).set_ease(Tween.EASE_OUT)
	t.parallel().tween_property(mat, "albedo_color:a", 0.0, 0.22)
	t.tween_callback(arco.queue_free)
	_particulas(pai, ponto, cor, int(14 * escala), 1.5, 3.5, 3.0, 0.2)
