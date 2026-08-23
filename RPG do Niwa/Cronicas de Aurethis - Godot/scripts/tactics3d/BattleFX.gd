class_name BattleFX
extends Node3D

## Números de dano e efeitos de habilidade.
##
## Tudo desenhado com malha e Label3D, nada de arquivo de partícula. Mantém o
## projeto autossuficiente e, na prática, um efeito de PS1 é feito de poucos
## elementos grandes e rápidos — não de mil partículas finas.


## Número que salta e sobe. `cor` separa dano de cura sem o jogador ter que ler.
static func numero(pai: Node3D, pos: Vector3, texto: String, cor: Color, grande := false) -> void:
	var l := Label3D.new()
	l.text = texto
	l.font_size = 92 if grande else 64
	l.outline_size = 26
	l.outline_modulate = Color(0.04, 0.03, 0.06, 1.0)
	l.modulate = cor
	l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	## Sem teste de profundidade: o número precisa aparecer mesmo se estourar
	## dentro de uma coluna. Informação de combate nunca pode ficar escondida.
	l.no_depth_test = true
	l.pixel_size = 0.0022
	l.position = pos + Vector3(0.0, 1.3, 0.0)
	pai.add_child(l)

	## Salto curto e queda: dá peso ao impacto. Um número que só sobe reto
	## parece notificação de aplicativo.
	var tw := l.create_tween()
	tw.set_parallel(true)
	tw.tween_property(l, "position:y", l.position.y + 0.75, 0.30).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_property(l, "scale", Vector3.ONE * (1.25 if grande else 1.0), 0.16).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.chain().tween_property(l, "position:y", l.position.y + 0.45, 0.22).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.chain().tween_interval(0.24)
	tw.chain().tween_property(l, "modulate:a", 0.0, 0.28)
	tw.chain().tween_callback(l.queue_free)


## Texto curto no lugar do golpe: "Errou", "Crítico", "Pelas costas".
static func etiqueta(pai: Node3D, pos: Vector3, texto: String, cor: Color) -> void:
	var l := Label3D.new()
	l.text = texto
	l.font_size = 44
	l.outline_size = 20
	l.outline_modulate = Color(0.04, 0.03, 0.06, 1.0)
	l.modulate = cor
	l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	l.no_depth_test = true
	l.pixel_size = 0.0022
	l.position = pos + Vector3(0.0, 1.95, 0.0)
	pai.add_child(l)

	var tw := l.create_tween()
	tw.tween_property(l, "position:y", l.position.y + 0.5, 0.6).set_trans(Tween.TRANS_SINE)
	tw.parallel().tween_property(l, "modulate:a", 0.0, 0.6).set_delay(0.3)
	tw.tween_callback(l.queue_free)


## Impacto de golpe físico: um clarão curto e um anel que abre no chão.
static func impacto(pai: Node3D, pos: Vector3, cor: Color) -> void:
	_clarao(pai, pos + Vector3(0.0, 0.7, 0.0), cor, 0.5, 0.22)
	_anel(pai, pos, cor, 1.5, 0.34)


## Habilidade: sobe uma coluna de luz, estoura e abre dois anéis. `fx` escolhe o
## sabor; a cor vem da própria habilidade, então uma habilidade nova ganha
## efeito coerente sem código novo.
static func habilidade(pai: Node3D, pos: Vector3, cor: Color, fx: String) -> void:
	match fx:
		"cura":
			_coluna(pai, pos, cor, 2.4, 0.55, true)
			_anel(pai, pos, cor, 2.2, 0.6)
		"chama", "eco", "gelo":
			_clarao(pai, pos + Vector3(0, 0.9, 0), cor, 1.5, 0.34)
			_anel(pai, pos, cor, 3.0, 0.42)
			_anel(pai, pos, cor.lightened(0.35), 2.0, 0.30)
		"terra":
			_anel(pai, pos, cor, 3.2, 0.5)
			_estilhacos(pai, pos, cor)
		"arco":
			_anel(pai, pos, cor, 2.6, 0.26)
		_:
			_clarao(pai, pos + Vector3(0, 0.8, 0), cor, 1.1, 0.28)
			_anel(pai, pos, cor, 2.2, 0.34)


## --- Peças ---

static func _material(cor: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = cor
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	## Aditivo: efeito de energia soma luz em vez de tapar o que está atrás,
	## que é o que mantém a leitura tática durante a magia.
	m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	m.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	return m


static func _clarao(pai: Node3D, pos: Vector3, cor: Color, tamanho: float, tempo: float) -> void:
	var m := MeshInstance3D.new()
	var esfera := SphereMesh.new()
	esfera.radius = 0.5
	esfera.height = 1.0
	esfera.radial_segments = 10
	esfera.rings = 6
	m.mesh = esfera
	m.material_override = _material(cor)
	m.position = pos
	m.scale = Vector3.ONE * 0.2
	pai.add_child(m)

	var tw := m.create_tween()
	tw.set_parallel(true)
	tw.tween_property(m, "scale", Vector3.ONE * tamanho, tempo).set_trans(Tween.TRANS_QUINT).set_ease(Tween.EASE_OUT)
	tw.tween_property(m.material_override, "albedo_color:a", 0.0, tempo)
	tw.chain().tween_callback(m.queue_free)


## Anel horizontal que abre no chão. É o elemento que comunica ÁREA, então ele
## fica rente ao piso, onde a área realmente vale.
static func _anel(pai: Node3D, pos: Vector3, cor: Color, tamanho: float, tempo: float) -> void:
	var m := MeshInstance3D.new()
	var toro := TorusMesh.new()
	toro.inner_radius = 0.40
	toro.outer_radius = 0.50
	toro.rings = 16
	m.mesh = toro
	m.material_override = _material(cor)
	m.position = pos + Vector3(0.0, 0.06, 0.0)
	m.scale = Vector3(0.2, 1.0, 0.2)
	pai.add_child(m)

	var tw := m.create_tween()
	tw.set_parallel(true)
	tw.tween_property(m, "scale", Vector3(tamanho, 0.6, tamanho), tempo).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tw.tween_property(m.material_override, "albedo_color:a", 0.0, tempo)
	tw.chain().tween_callback(m.queue_free)


## Coluna de luz. Usada na cura, subindo — o sentido do movimento é o que
## diferencia curar de queimar antes de a cor ser processada.
static func _coluna(pai: Node3D, pos: Vector3, cor: Color, altura: float, tempo: float, subindo: bool) -> void:
	var m := MeshInstance3D.new()
	var cil := CylinderMesh.new()
	cil.top_radius = 0.42
	cil.bottom_radius = 0.42
	cil.height = altura
	cil.radial_segments = 10
	m.mesh = cil
	m.material_override = _material(cor)
	m.position = pos + Vector3(0.0, altura * 0.5, 0.0)
	m.scale = Vector3(0.3, 0.1 if subindo else 1.0, 0.3)
	pai.add_child(m)

	var tw := m.create_tween()
	tw.set_parallel(true)
	tw.tween_property(m, "scale", Vector3(1.0, 1.0, 1.0), tempo * 0.5).set_trans(Tween.TRANS_QUINT).set_ease(Tween.EASE_OUT)
	tw.tween_property(m.material_override, "albedo_color:a", 0.0, tempo).set_delay(tempo * 0.3)
	tw.chain().tween_callback(m.queue_free)


## Cacos que pulam do chão. Poucos e grandes, ao gosto da época.
static func _estilhacos(pai: Node3D, pos: Vector3, cor: Color) -> void:
	for i in range(7):
		var m := MeshInstance3D.new()
		var caixa := BoxMesh.new()
		caixa.size = Vector3(0.16, 0.24, 0.16)
		m.mesh = caixa
		var mat := StandardMaterial3D.new()
		mat.albedo_color = cor
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		m.material_override = mat
		m.position = pos
		pai.add_child(m)

		var ang := TAU * float(i) / 7.0
		var destino := pos + Vector3(cos(ang), 0.0, sin(ang)) * 1.1 + Vector3(0.0, 0.9, 0.0)
		var tw := m.create_tween()
		tw.tween_property(m, "position", destino, 0.22).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		tw.parallel().tween_property(m, "rotation", Vector3(ang * 2.0, ang, ang * 1.5), 0.5)
		tw.tween_property(m, "position:y", pos.y, 0.28).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		tw.parallel().tween_property(mat, "albedo_color:a", 0.0, 0.28)
		tw.tween_callback(m.queue_free)


## Subida de nivel: coluna dourada subindo, anel e faiscas. Sobe, sempre — e a
## direcao do movimento que diz "melhorou" antes de qualquer texto ser lido.
static func nivel(pai: Node3D, pos: Vector3) -> void:
	var ouro := Color(1.0, 0.86, 0.40)
	_coluna(pai, pos, ouro, 3.4, 0.85, true)
	_anel(pai, pos, ouro, 2.6, 0.55)
	_anel(pai, pos, Color(1.0, 0.96, 0.72), 1.7, 0.40)
	_faiscas(pai, pos, ouro, 12, 2.0)


## Vitoria: faiscas subindo devagar em volta de um ponto. Chamado uma vez por
## aliado de pe, para a comemoracao ser do GRUPO e nao um efeito solto no centro.
static func celebrar(pai: Node3D, pos: Vector3) -> void:
	_anel(pai, pos, Color(1.0, 0.92, 0.58), 2.2, 0.7)
	_faiscas(pai, pos, Color(1.0, 0.90, 0.55), 9, 2.6)


## Faiscas que sobem e apagam. Poucas e grandes, ao gosto da epoca — nuvem de
## particulas finas nao combina com pixel grosso.
static func _faiscas(pai: Node3D, pos: Vector3, cor: Color, quantas: int, altura: float) -> void:
	var rng := RandomNumberGenerator.new()
	rng.randomize()
	for i in range(quantas):
		var m := MeshInstance3D.new()
		var caixa := BoxMesh.new()
		var lado := rng.randf_range(0.07, 0.15)
		caixa.size = Vector3(lado, lado, lado)
		m.mesh = caixa
		m.material_override = _material(cor)
		var ang := rng.randf() * TAU
		var raio := rng.randf_range(0.15, 0.75)
		m.position = pos + Vector3(cos(ang) * raio, 0.1, sin(ang) * raio)
		pai.add_child(m)

		var tempo := rng.randf_range(0.55, 1.05)
		var tw := m.create_tween()
		tw.set_parallel(true)
		tw.tween_property(m, "position:y", m.position.y + altura * rng.randf_range(0.6, 1.0), tempo).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		tw.tween_property(m, "rotation", Vector3(ang * 3.0, ang * 2.0, ang), tempo)
		tw.tween_property(m.material_override, "albedo_color:a", 0.0, tempo).set_delay(tempo * 0.35)
		tw.chain().tween_callback(m.queue_free)


## Clarao branco no impacto critico: cresce rapido e some, cobrindo o alvo por
## dois quadros. E o que faz o critico DOER na tela.
static func estouro(pai: Node3D, pos: Vector3, cor: Color) -> void:
	_clarao(pai, pos + Vector3(0.0, 0.75, 0.0), Color(1, 1, 1, 1), 2.2, 0.16)
	_anel(pai, pos, cor, 3.4, 0.32)
	_faiscas(pai, pos, cor, 8, 1.4)
