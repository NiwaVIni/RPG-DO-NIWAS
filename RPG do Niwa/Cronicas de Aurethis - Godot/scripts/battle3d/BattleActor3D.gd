class_name BattleActor3D
extends Node3D

## Modelo 3D de um combatente, montado por código a partir de primitivas.
## Cada papel de combate tem proporções e arma próprias, e cada personagem
## a paleta do seu elemento (GDD seção 3). São formas originais e genéricas.
##
## Hierarquia montada:
##   self
##    └ Corpo            (inclina/salta sem mexer na posição do ator)
##       ├ Torso, Cabeça, Pernas
##       ├ BracoE_Pivo → BracoE  (+ escudo/arma secundária)
##       ├ BracoD_Pivo → BracoD → Arma
##       └ Extras        (chapéu, auréola, capa, orbe)
##    └ PontoDeCast      (onde a magia se forma)

const ALTURA_BASE := 1.7

## Emitido quando o jogador clica neste modelo dentro da arena.
signal clicado(ator: BattleActor3D)

var combatente: Combatant
var papel: String = ""
var arma_nome: String = ""
var eh_inimigo: bool = false
var posicao_base: Vector3

var corpo: Node3D
var braco_d_pivo: Node3D
var braco_e_pivo: Node3D
var perna_d_pivo: Node3D
var perna_e_pivo: Node3D
var ponto_cast: Marker3D

## Intensidade da passada, 0 parado e 1 correndo. Os tweens de ataque animam
## este valor, e o _process traduz em balanço de pernas e braço livre — sem
## isso o personagem deslizava até o alvo com as pernas paradas.
var locomocao: float = 0.0
var _fase_passo: float = 0.0
var _malhas: Array[MeshInstance3D] = []
var _material_por_malha: Dictionary = {}
## Cor de fábrica de cada material. Guardada na montagem porque o flash de dano
## não pode ler a cor no momento do golpe: dois golpes seguidos leriam o
## vermelho do flash anterior como "original" e o boneco ficaria vermelho.
var _cor_original: Dictionary = {}
var _tween_dano: Tween

# ------------------------------------------------------------------ montagem

func montar(c: Combatant, papel_nome: String, arma: String) -> void:
	combatente = c
	papel = papel_nome
	arma_nome = arma
	eh_inimigo = c.is_enemy

	corpo = Node3D.new()
	corpo.name = "Corpo"
	add_child(corpo)

	ponto_cast = Marker3D.new()
	ponto_cast.name = "PontoDeCast"
	ponto_cast.position = Vector3(0.0, 1.15, 0.45)
	add_child(ponto_cast)

	if eh_inimigo:
		_montar_inimigo()
	else:
		_montar_personagem()

	_montar_area_de_clique()

## Corpo de colisão só para o jogador poder mirar clicando no modelo dentro
## da arena. Não participa de física — existe para o picking do viewport.
func _montar_area_de_clique() -> void:
	var corpo_clique := StaticBody3D.new()
	corpo_clique.name = "AreaClique"
	corpo_clique.input_ray_pickable = true
	add_child(corpo_clique)

	var forma := CollisionShape3D.new()
	var caixa := BoxShape3D.new()
	caixa.size = Vector3(1.1, 1.8, 1.1)
	forma.shape = caixa
	forma.position = Vector3(0, 0.9, 0)
	corpo_clique.add_child(forma)

	corpo_clique.input_event.connect(
		func(_cam, evento: InputEvent, _pos, _normal, _idx):
			if evento is InputEventMouseButton and evento.pressed \
					and evento.button_index == MOUSE_BUTTON_LEFT:
				clicado.emit(self))

func _paleta() -> Array:
	if eh_inimigo:
		return [Color(0.40, 0.55, 0.38), Color(0.75, 0.85, 0.55)]
	return CharacterPortrait.PALETAS.get(
		combatente.display_name, [Color(0.4, 0.4, 0.45), Color(0.8, 0.8, 0.8)])

## `metalico` deixa armadura e arma refletindo a luz da arena, enquanto pano
## e pele ficam foscos. É o que separa o Tanque blindado do Mago de manto
## mesmo com as duas peças usando a mesma cor base.
func _mat(cor: Color, brilho: float = 0.0, metalico: float = 0.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = cor
	m.metallic = clampf(metalico, 0.0, 1.0)
	m.roughness = lerpf(0.85, 0.32, clampf(metalico, 0.0, 1.0))
	if brilho > 0.0:
		m.emission_enabled = true
		m.emission = cor
		m.emission_energy_multiplier = brilho
	return m

func _malha(mesh: Mesh, cor: Color, pos: Vector3, pai: Node3D,
		brilho: float = 0.0, metalico: float = 0.0) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	var material := _mat(cor, brilho, metalico)
	mi.material_override = material
	mi.position = pos
	pai.add_child(mi)
	_malhas.append(mi)
	_material_por_malha[mi] = material
	_cor_original[mi] = cor
	return mi

func _caixa(tam: Vector3) -> BoxMesh:
	var b := BoxMesh.new()
	b.size = tam
	return b

func _capsula(raio: float, altura: float) -> CapsuleMesh:
	var c := CapsuleMesh.new()
	c.radius = raio
	c.height = altura
	return c

func _esfera(raio: float) -> SphereMesh:
	var s := SphereMesh.new()
	s.radius = raio
	s.height = raio * 2.0
	return s

func _montar_personagem() -> void:
	var p := _paleta()
	var roupa: Color = p[0]
	var destaque: Color = p[1]
	var pele := Color(0.85, 0.72, 0.60)

	# Proporções por papel. A variação precisa ser GRANDE: com valores
	# próximos todos viravam o mesmo boneco de cor diferente. Aqui o Tanque
	# é baixo e largo, o Mago é alto e estreito, e a silhueta identifica a
	# classe antes de o jogador ler o nome no card.
	var largura := 0.42
	var altura_torso := 0.70
	var robustez := 0.14
	var altura_perna := 0.80
	var ombreira := 0.0        # raio da ombreira; 0 = sem
	var metalico := 0.0
	match papel:
		"Guerreiro":
			largura = 0.54; altura_torso = 0.74; robustez = 0.17
			altura_perna = 0.84; ombreira = 0.19; metalico = 0.65
		"Tanque":
			# Baixo e maciço: pernas curtas empurram o volume para cima.
			largura = 0.72; altura_torso = 0.76; robustez = 0.23
			altura_perna = 0.62; ombreira = 0.20; metalico = 0.80
		"Ladino":
			largura = 0.33; altura_torso = 0.64; robustez = 0.105
			altura_perna = 0.88; metalico = 0.15
		"Monge":
			largura = 0.38; altura_torso = 0.66; robustez = 0.13
			altura_perna = 0.90; metalico = 0.0
		"Mago", "Invocador":
			largura = 0.34; altura_torso = 0.72; robustez = 0.10
			altura_perna = 0.92; metalico = 0.0
		"Clérigo":
			largura = 0.38; altura_torso = 0.72; robustez = 0.11
			altura_perna = 0.88; metalico = 0.10
		"Bardo/Suporte":
			largura = 0.40; altura_torso = 0.68; robustez = 0.12
			altura_perna = 0.86; metalico = 0.05

	var y_quadril := altura_perna
	var y_torso := y_quadril + altura_torso * 0.5
	var y_ombro := y_quadril + altura_torso - 0.06
	var y_cabeca := y_quadril + altura_torso + 0.20
	var comprimento_braco := altura_torso * 0.82

	# Pernas ou manto conforme o papel.
	if papel in ["Mago", "Clérigo", "Invocador"]:
		# Manto cônico: alarga para baixo e some com as pernas, dando a
		# silhueta de torre que distingue o conjurador de longe.
		var manto := _malha(CylinderMesh.new(), roupa,
			Vector3(0, y_quadril * 0.62, 0), corpo, 0.0, metalico)
		var cm := manto.mesh as CylinderMesh
		cm.top_radius = largura * 0.52
		cm.bottom_radius = largura * 1.15
		cm.height = y_quadril * 1.24
		manto.scale = Vector3(1.0, 1.0, 0.82)
	else:
		# Pernas com pivô no quadril, para poderem girar na passada.
		perna_e_pivo = Node3D.new()
		perna_e_pivo.position = Vector3(-largura * 0.26, altura_perna, 0)
		corpo.add_child(perna_e_pivo)
		_malha(_caixa(Vector3(robustez, altura_perna, robustez)), roupa.darkened(0.28),
			Vector3(0, -altura_perna * 0.5, 0), perna_e_pivo, 0.0, metalico * 0.5)

		perna_d_pivo = Node3D.new()
		perna_d_pivo.position = Vector3(largura * 0.26, altura_perna, 0)
		corpo.add_child(perna_d_pivo)
		_malha(_caixa(Vector3(robustez, altura_perna, robustez)), roupa.darkened(0.28),
			Vector3(0, -altura_perna * 0.5, 0), perna_d_pivo, 0.0, metalico * 0.5)

	_malha(_caixa(Vector3(largura, altura_torso, largura * 0.55)), roupa,
		Vector3(0, y_torso, 0), corpo, 0.0, metalico)

	# Cinto: corta o torso na horizontal e ajuda a ler a altura do quadril.
	_malha(_caixa(Vector3(largura * 1.04, altura_torso * 0.13, largura * 0.60)),
		roupa.darkened(0.45), Vector3(0, y_quadril + altura_torso * 0.14, 0), corpo,
		0.0, metalico * 0.6)

	_malha(_esfera(0.17), pele, Vector3(0, y_cabeca, 0), corpo)
	# Cabelo como calota sobre a cabeça.
	var cabelo := _malha(_esfera(0.175), destaque, Vector3(0, y_cabeca + 0.045, -0.01), corpo)
	cabelo.scale = Vector3(1.0, 0.62, 1.0)

	braco_e_pivo = Node3D.new()
	braco_e_pivo.position = Vector3(-largura * 0.5 - 0.05, y_ombro, 0)
	corpo.add_child(braco_e_pivo)
	_malha(_caixa(Vector3(robustez * 0.85, comprimento_braco, robustez * 0.85)),
		roupa.lightened(0.08), Vector3(0, -comprimento_braco * 0.5, 0), braco_e_pivo,
		0.0, metalico * 0.7)

	braco_d_pivo = Node3D.new()
	braco_d_pivo.position = Vector3(largura * 0.5 + 0.05, y_ombro, 0)
	corpo.add_child(braco_d_pivo)
	_malha(_caixa(Vector3(robustez * 0.85, comprimento_braco, robustez * 0.85)),
		roupa.lightened(0.08), Vector3(0, -comprimento_braco * 0.5, 0), braco_d_pivo,
		0.0, metalico * 0.7)

	# Ombreiras nas classes blindadas: é o volume que mais separa o
	# Guerreiro e o Tanque das classes de pano.
	if ombreira > 0.0:
		for lado in [-1.0, 1.0]:
			# Abaixo da linha do ombro e bem para fora: na altura da cabeça
			# as ombreiras liam como três cabeças em fila.
			var pad := _malha(_esfera(ombreira), destaque.darkened(0.10),
				Vector3(lado * (largura * 0.5 + ombreira * 0.35), y_ombro - 0.07, 0),
				corpo, 0.0, metalico)
			pad.scale = Vector3(1.15, 0.58, 1.0)

	_montar_extras(papel, destaque, roupa, y_cabeca, largura)
	_montar_arma(destaque)

func _montar_extras(qual: String, destaque: Color, roupa: Color, y_cabeca: float, largura: float) -> void:
	match qual:
		"Mago":
			var chapeu := _malha(CylinderMesh.new(), destaque, Vector3(0, y_cabeca + 0.30, 0), corpo)
			var cm := chapeu.mesh as CylinderMesh
			cm.top_radius = 0.0
			cm.bottom_radius = 0.26
			cm.height = 0.44
		"Clérigo":
			var aureola := _malha(TorusMesh.new(), destaque, Vector3(0, y_cabeca + 0.28, 0), corpo, 1.6)
			var tm := aureola.mesh as TorusMesh
			tm.inner_radius = 0.16
			tm.outer_radius = 0.20
		"Ladino":
			var capuz := _malha(_esfera(0.21), roupa.lightened(0.10), Vector3(0, y_cabeca + 0.03, -0.03), corpo)
			capuz.scale = Vector3(1.0, 0.85, 1.05)
		"Monge":
			_malha(_caixa(Vector3(0.36, 0.06, 0.36)), destaque, Vector3(0, y_cabeca + 0.09, 0), corpo)
		"Invocador":
			var orbe := _malha(_esfera(0.13), destaque, Vector3(-0.42, 1.35, 0.10), corpo, 2.2)
			orbe.name = "OrbeFlutuante"
		"Bardo/Suporte":
			var capa := _malha(_caixa(Vector3(largura * 1.1, 0.85, 0.05)), roupa.lightened(0.15),
				Vector3(0, 1.05, -largura * 0.35), corpo)
			capa.rotation_degrees.x = -6.0

func _montar_arma(destaque: Color) -> void:
	var mao := Node3D.new()
	mao.name = "Mao"
	mao.position = Vector3(0, -0.58, 0)
	braco_d_pivo.add_child(mao)

	var aco := Color(0.78, 0.80, 0.86)
	var madeira := Color(0.42, 0.30, 0.20)

	match arma_nome:
		"Espada longa":
			_malha(_caixa(Vector3(0.07, 0.95, 0.02)), aco, Vector3(0, 0.42, 0.10), mao)
			_malha(_caixa(Vector3(0.26, 0.05, 0.05)), destaque, Vector3(0, 0.0, 0.10), mao)
		"Machado duplo":
			_malha(_caixa(Vector3(0.05, 0.85, 0.05)), madeira, Vector3(0, 0.36, 0.10), mao)
			var lam_a := _malha(_caixa(Vector3(0.30, 0.30, 0.03)), aco, Vector3(0.16, 0.68, 0.10), mao)
			lam_a.rotation_degrees.z = 18.0
			var lam_b := _malha(_caixa(Vector3(0.30, 0.30, 0.03)), aco, Vector3(-0.16, 0.68, 0.10), mao)
			lam_b.rotation_degrees.z = -18.0
		"Adagas gêmeas":
			_malha(_caixa(Vector3(0.05, 0.42, 0.02)), aco, Vector3(0, 0.20, 0.10), mao)
			_malha(_caixa(Vector3(0.05, 0.42, 0.02)), aco, Vector3(0, 0.20, 0.10), braco_e_pivo)
		"Arco":
			var arco := _malha(TorusMesh.new(), madeira, Vector3(0, 0.24, 0.10), mao)
			var tm := arco.mesh as TorusMesh
			tm.inner_radius = 0.30
			tm.outer_radius = 0.34
			arco.scale = Vector3(1.0, 1.0, 0.12)
			arco.rotation_degrees.y = 90.0
		"Cajado", "Cajado sagrado", "Totem":
			_malha(_caixa(Vector3(0.05, 1.25, 0.05)), madeira, Vector3(0, 0.42, 0.10), mao)
			_malha(_esfera(0.12), destaque, Vector3(0, 1.05, 0.10), mao, 1.8)
		"Grimório":
			_malha(_caixa(Vector3(0.30, 0.38, 0.09)), destaque, Vector3(0, 0.05, 0.14), mao)
		"Martelo sagrado":
			_malha(_caixa(Vector3(0.05, 0.80, 0.05)), madeira, Vector3(0, 0.34, 0.10), mao)
			_malha(_caixa(Vector3(0.26, 0.24, 0.24)), aco, Vector3(0, 0.72, 0.10), mao)
		"Escudo e maça":
			_malha(_caixa(Vector3(0.05, 0.62, 0.05)), madeira, Vector3(0, 0.26, 0.10), mao)
			_malha(_caixa(Vector3(0.20, 0.22, 0.20)), aco, Vector3(0, 0.58, 0.10), mao)
			_montar_escudo(destaque)
		"Lança e escudo":
			_malha(_caixa(Vector3(0.05, 1.45, 0.05)), madeira, Vector3(0, 0.52, 0.10), mao)
			var ponta := _malha(_caixa(Vector3(0.10, 0.30, 0.03)), aco, Vector3(0, 1.32, 0.10), mao)
			ponta.rotation_degrees.z = 45.0
			_montar_escudo(destaque)
		"Chicote-lâmina":
			for i in 4:
				_malha(_caixa(Vector3(0.04, 0.20, 0.04)), aco,
					Vector3(0.0, 0.10 - float(i) * 0.19, 0.10 + float(i) * 0.05), mao)
		"Cristal":
			var cristal := _malha(_esfera(0.16), destaque, Vector3(0, 0.18, 0.12), mao, 2.4)
			cristal.scale = Vector3(0.8, 1.4, 0.8)
		"Alaúde":
			var corpo_alaude := _malha(_esfera(0.20), madeira, Vector3(0, 0.10, 0.16), mao)
			corpo_alaude.scale = Vector3(1.0, 1.15, 0.55)
			_malha(_caixa(Vector3(0.04, 0.52, 0.04)), madeira.darkened(0.2), Vector3(0, 0.44, 0.16), mao)
		"Flauta":
			var f := _malha(_capsula(0.035, 0.62), destaque, Vector3(0, 0.16, 0.14), mao)
			f.rotation_degrees.x = 90.0
		_:
			# Punhos: sem arma, só reforço nas mãos.
			_malha(_caixa(Vector3(0.16, 0.14, 0.16)), destaque, Vector3(0, -0.02, 0.02), mao)
			_malha(_caixa(Vector3(0.16, 0.14, 0.16)), destaque, Vector3(0, -0.60, 0.02), braco_e_pivo)

func _montar_escudo(destaque: Color) -> void:
	var escudo := _malha(_caixa(Vector3(0.44, 0.60, 0.06)), destaque.darkened(0.15),
		Vector3(-0.10, -0.52, 0.14), braco_e_pivo)
	escudo.name = "Escudo"

func _montar_inimigo() -> void:
	var p := _paleta()
	var base: Color = p[0]
	var brilho_cor: Color = p[1]

	match combatente.enemy_data.family if combatente.enemy_data else "":
		"Geleiformes":
			var gota := _malha(_esfera(0.55), base, Vector3(0, 0.52, 0), corpo)
			gota.scale = Vector3(1.0, 0.85, 1.0)
			_malha(_esfera(0.09), brilho_cor, Vector3(-0.18, 0.68, 0.44), corpo, 1.4)
			_malha(_esfera(0.09), brilho_cor, Vector3(0.18, 0.68, 0.44), corpo, 1.4)
		"Trapaceiros das Sombras":
			_malha(_caixa(Vector3(0.34, 0.30, 0.30)), base.darkened(0.25), Vector3(0, 0.20, 0), corpo)
			_malha(_caixa(Vector3(0.42, 0.50, 0.30)), base, Vector3(0, 0.62, 0), corpo)
			_malha(_esfera(0.20), base.lightened(0.10), Vector3(0, 1.02, 0), corpo)
			var orelha_a := _malha(_caixa(Vector3(0.08, 0.26, 0.04)), base, Vector3(-0.16, 1.20, 0), corpo)
			orelha_a.rotation_degrees.z = 22.0
			var orelha_b := _malha(_caixa(Vector3(0.08, 0.26, 0.04)), base, Vector3(0.16, 1.20, 0), corpo)
			orelha_b.rotation_degrees.z = -22.0
			_malha(_esfera(0.06), Color(0.95, 0.35, 0.30), Vector3(-0.08, 1.05, 0.18), corpo, 2.0)
			_malha(_esfera(0.06), Color(0.95, 0.35, 0.30), Vector3(0.08, 1.05, 0.18), corpo, 2.0)
		_:
			_malha(_capsula(0.35, 1.10), base, Vector3(0, 0.60, 0), corpo)
			_malha(_esfera(0.22), base.lightened(0.15), Vector3(0, 1.25, 0), corpo)

	ponto_cast.position = Vector3(0, 0.90, 0.35)

# ----------------------------------------------------------------- animações

## Movimento contínuo do boneco: respiração quando parado e passada quando
## avança. Sem isso o personagem ou fica de estátua ou desliza pelo chão.
func _process(delta: float) -> void:
	if corpo == null or combatente == null:
		return
	if not combatente.is_alive():
		return

	var t := Time.get_ticks_msec() / 1000.0
	# Defasagem por instância para os três não respirarem em uníssono.
	var fase := float(get_instance_id() % 100) * 0.06

	if locomocao > 0.01:
		_animar_passada(delta)
	else:
		_fase_passo = 0.0
		# Respiração: o tronco sobe e desce e o peso troca de perna devagar.
		corpo.position.y = sin(t * 1.8 + fase) * 0.022
		corpo.rotation.z = sin(t * 1.2 + fase) * 0.014
		var respiro := sin(t * 1.8 + fase)
		if perna_e_pivo:
			perna_e_pivo.rotation.x = lerpf(perna_e_pivo.rotation.x, respiro * 0.02, 0.15)
		if perna_d_pivo:
			perna_d_pivo.rotation.x = lerpf(perna_d_pivo.rotation.x, -respiro * 0.02, 0.15)
		# O braço livre acompanha a respiração de leve.
		if braco_e_pivo:
			braco_e_pivo.rotation.x = lerpf(braco_e_pivo.rotation.x, respiro * 0.06, 0.12)

	var orbe := corpo.get_node_or_null("OrbeFlutuante")
	if orbe:
		orbe.position.y = 1.35 + sin(t * 2.4) * 0.09

## Ciclo de passada. As pernas alternam, o tronco sobe a cada apoio e o
## braço livre contrabalança — o braço da arma fica com o tween do golpe.
func _animar_passada(delta: float) -> void:
	_fase_passo += delta * 13.0
	var s := sin(_fase_passo)

	if perna_e_pivo:
		perna_e_pivo.rotation.x = s * 0.85 * locomocao
	if perna_d_pivo:
		perna_d_pivo.rotation.x = -s * 0.85 * locomocao
	if braco_e_pivo:
		braco_e_pivo.rotation.x = -s * 0.55 * locomocao

	# Dois apoios por ciclo: o quique usa o valor absoluto.
	corpo.position.y = absf(s) * 0.06 * locomocao
	corpo.rotation.z = s * 0.05 * locomocao

## Ataque de quem nao tem membros: o corpo inteiro recua, avanca e volta.
## O peso do movimento cresce com o nivel do golpe, como nos personagens.
func _investida(i: int, avanco: Vector3) -> void:
	var recuo: float = [0.18, 0.30, 0.45][i]
	var salto: float = [0.10, 0.22, 0.40][i]
	var direcao := (avanco - global_position)
	direcao.y = 0.0
	var atras := posicao_base - direcao.normalized() * recuo

	var t := create_tween()
	t.set_trans(Tween.TRANS_CUBIC)
	t.tween_property(self, "global_position", atras, 0.14).set_ease(Tween.EASE_OUT)
	if corpo:
		t.parallel().tween_property(corpo, "rotation:x", -0.20 - 0.10 * i, 0.14)
	t.set_trans(Tween.TRANS_EXPO)
	t.tween_property(self, "global_position", avanco + Vector3(0, salto, 0), 0.13).set_ease(Tween.EASE_IN)
	if corpo:
		t.parallel().tween_property(corpo, "rotation:x", 0.28 + 0.12 * i, 0.13)
	t.tween_interval(0.08 + 0.04 * i)
	t.set_trans(Tween.TRANS_SINE)
	t.tween_property(self, "global_position", posicao_base, 0.26).set_ease(Tween.EASE_IN_OUT)
	if corpo:
		t.parallel().tween_property(corpo, "rotation:x", 0.0, 0.20)
	await t.finished
	locomocao = 0.0
	_fase_passo = 0.0

func animar_ataque(tier: int, alvo_pos: Vector3) -> void:
	if corpo == null:
		return
	var direcao := (alvo_pos - global_position)
	direcao.y = 0.0
	var dist := direcao.length()
	var avanco := global_position + direcao.normalized() * maxf(0.0, dist - 1.6)

	# Cada nível tem uma COREOGRAFIA própria, não os mesmos passos com números
	# diferentes — era isso que fazia Fraco e Feroz parecerem o mesmo golpe.
	var i := clampi(tier, 0, 2)

	# Feroz para mais longe do alvo: o golpe pesado precisa de espaço para o arco.
	var recuo_alvo: float = [1.35, 1.5, 1.75][i]
	avanco = global_position + direcao.normalized() * maxf(0.0, dist - recuo_alvo)

	# Inimigo nao tem braco nem perna montados: o corpo dele e uma gota, uma
	# caixa ou uma capsula. Tentar girar `braco_d_pivo` aqui quebrava a
	# animacao inteira toda vez que um inimigo atacava, e junto com ela a
	# interrupcao que a camera precisa acompanhar. Quem nao tem membros ataca
	# com o corpo todo: uma investida.
	if braco_d_pivo == null:
		await _investida(i, avanco)
		return

	var t := create_tween()

	match i:
		AttackTiers.FRACO:
			# Estocada curta e seca: quase sem preparo, entra e sai.
			t.set_trans(Tween.TRANS_QUAD)
			t.tween_property(self, "global_position", avanco, 0.12).set_ease(Tween.EASE_OUT)
			t.parallel().tween_property(self, "locomocao", 1.0, 0.05)
			t.parallel().tween_property(braco_d_pivo, "rotation:x", 0.55, 0.10)
			t.tween_property(self, "locomocao", 0.0, 0.05)
			t.set_trans(Tween.TRANS_EXPO)
			t.tween_property(braco_d_pivo, "rotation:x", -1.75, 0.06).set_ease(Tween.EASE_IN)
			t.parallel().tween_property(corpo, "rotation:x", 0.14, 0.06)
			t.tween_interval(0.05)
			t.set_trans(Tween.TRANS_SINE)
			t.tween_property(braco_d_pivo, "rotation:x", 0.0, 0.14)
			t.parallel().tween_property(corpo, "rotation:x", 0.0, 0.14)
			t.parallel().tween_property(self, "global_position", posicao_base, 0.18)

		AttackTiers.FORTE:
			# Passo lateral, arco amplo e parada no fim do golpe.
			t.set_trans(Tween.TRANS_CUBIC)
			t.tween_property(braco_d_pivo, "rotation:x", 1.15, 0.16).set_ease(Tween.EASE_OUT)
			t.parallel().tween_property(corpo, "rotation:y", -0.30, 0.16)
			t.parallel().tween_property(self, "global_position", avanco, 0.20).set_ease(Tween.EASE_OUT)
			t.parallel().tween_property(self, "locomocao", 1.0, 0.07)
			t.tween_property(self, "locomocao", 0.0, 0.06)
			t.set_trans(Tween.TRANS_EXPO)
			t.tween_property(braco_d_pivo, "rotation:x", -2.75, 0.08).set_ease(Tween.EASE_IN)
			t.parallel().tween_property(corpo, "rotation:y", 0.22, 0.08)
			t.parallel().tween_property(corpo, "rotation:x", 0.22, 0.08)
			t.tween_interval(0.12)
			t.set_trans(Tween.TRANS_SINE)
			t.tween_property(braco_d_pivo, "rotation:x", 0.0, 0.20)
			t.parallel().tween_property(corpo, "rotation:x", 0.0, 0.20)
			t.parallel().tween_property(corpo, "rotation:y", 0.0, 0.20)
			t.parallel().tween_property(self, "global_position", posicao_base, 0.26).set_ease(Tween.EASE_IN_OUT)

		_:
			# Feroz: recua para tomar impulso, salta sobre o alvo e desce de cima.
			var impulso := posicao_base - direcao.normalized() * 0.55
			t.set_trans(Tween.TRANS_BACK)
			t.tween_property(self, "global_position", impulso, 0.20).set_ease(Tween.EASE_OUT)
			t.parallel().tween_property(braco_d_pivo, "rotation:x", 1.85, 0.20)
			t.parallel().tween_property(corpo, "rotation:x", -0.28, 0.20)

			t.tween_interval(0.10)   # pausa dramática antes do salto

			t.set_trans(Tween.TRANS_QUINT)
			# Subida do salto: pernas recolhidas, não em passada.
			t.tween_property(self, "global_position", avanco + Vector3(0, 0.55, 0), 0.16).set_ease(Tween.EASE_OUT)
			if perna_e_pivo:
				t.parallel().tween_property(perna_e_pivo, "rotation:x", -0.75, 0.16)
			if perna_d_pivo:
				t.parallel().tween_property(perna_d_pivo, "rotation:x", -0.45, 0.16)
			t.set_trans(Tween.TRANS_EXPO)
			t.tween_property(self, "global_position", avanco, 0.09).set_ease(Tween.EASE_IN)
			if perna_e_pivo:
				t.parallel().tween_property(perna_e_pivo, "rotation:x", 0.30, 0.09)
			if perna_d_pivo:
				t.parallel().tween_property(perna_d_pivo, "rotation:x", 0.30, 0.09)
			t.parallel().tween_property(braco_d_pivo, "rotation:x", -3.35, 0.09).set_ease(Tween.EASE_IN)
			t.parallel().tween_property(corpo, "rotation:x", 0.34, 0.09)

			t.tween_interval(0.16)   # segura o impacto
			t.set_trans(Tween.TRANS_SINE)
			t.tween_property(braco_d_pivo, "rotation:x", 0.0, 0.24)
			t.parallel().tween_property(corpo, "rotation:x", 0.0, 0.24)
			t.parallel().tween_property(self, "global_position", posicao_base, 0.32).set_ease(Tween.EASE_IN_OUT)
			t.parallel().tween_property(self, "locomocao", 0.0, 0.10)
			if perna_e_pivo:
				t.parallel().tween_property(perna_e_pivo, "rotation:x", 0.0, 0.24)
			if perna_d_pivo:
				t.parallel().tween_property(perna_d_pivo, "rotation:x", 0.0, 0.24)

	await t.finished
	# Volta ao repouso: sem isso a passada podia terminar com uma perna
	# travada para fora e o boneco ficava manco no idle.
	locomocao = 0.0
	_fase_passo = 0.0

func animar_conjuracao(cor: Color) -> void:
	if corpo == null:
		return
	var t := create_tween()
	t.set_trans(Tween.TRANS_SINE)
	# Ergue os dois braços e recua meio passo enquanto a magia se forma.
	t.tween_property(braco_d_pivo, "rotation:x", -2.4, 0.28)
	t.parallel().tween_property(braco_e_pivo, "rotation:x", -2.4, 0.28)
	t.parallel().tween_property(self, "global_position",
		posicao_base + Vector3(0, 0, 0.25), 0.28)
	await t.finished

func animar_liberacao() -> void:
	if corpo == null:
		return
	var t := create_tween()
	t.set_trans(Tween.TRANS_BACK)
	t.tween_property(braco_d_pivo, "rotation:x", 0.35, 0.14).set_ease(Tween.EASE_OUT)
	t.parallel().tween_property(braco_e_pivo, "rotation:x", 0.35, 0.14)
	t.tween_property(braco_d_pivo, "rotation:x", 0.0, 0.20)
	t.parallel().tween_property(braco_e_pivo, "rotation:x", 0.0, 0.20)
	t.parallel().tween_property(self, "global_position", posicao_base, 0.20)
	await t.finished

## Reação ao golpe: cambaleia para trás, dobra o tronco e se recompõe.
## Sem tingir o modelo — a leitura do acerto vem do movimento e do número
## de dano que sobe sobre o alvo. `peso` (0..2) casa a reação com o nível
## do golpe: o Feroz tem que jogar o alvo bem mais longe que o Fraco.
func animar_dano(peso: int = 0) -> void:
	if corpo == null:
		return
	var p := clampi(peso, 0, 2)
	var recuo: float = [-0.22, -0.38, -0.62][p]
	var giro: float = [0.16, 0.26, 0.40][p]
	var volta: float = [0.20, 0.26, 0.34][p]
	# Cancela o tranco anterior para dois golpes seguidos não se somarem
	# e deixarem o boneco torto.
	if _tween_dano and _tween_dano.is_valid():
		_tween_dano.kill()
	corpo.position.z = 0.0
	corpo.rotation.x = 0.0

	_tween_dano = create_tween()
	_tween_dano.set_trans(Tween.TRANS_QUAD)
	_tween_dano.tween_property(corpo, "position:z", recuo, 0.07).set_ease(Tween.EASE_OUT)
	_tween_dano.parallel().tween_property(corpo, "rotation:x", giro, 0.07)
	_tween_dano.tween_property(corpo, "position:z", 0.0, volta).set_ease(Tween.EASE_OUT)
	_tween_dano.parallel().tween_property(corpo, "rotation:x", 0.0, volta)

func animar_defesa() -> void:
	if corpo == null:
		return
	var t := create_tween()
	t.tween_property(braco_e_pivo, "rotation:x", -1.3, 0.16)
	t.tween_interval(0.25)
	t.tween_property(braco_e_pivo, "rotation:x", 0.0, 0.20)
	await t.finished

func animar_morte() -> void:
	if corpo == null:
		return
	var t := create_tween()
	t.set_trans(Tween.TRANS_QUAD)
	t.tween_property(corpo, "rotation:x", -PI * 0.5, 0.45).set_ease(Tween.EASE_IN)
	t.parallel().tween_property(corpo, "position:y", -0.25, 0.45)
	for mi in _malhas:
		var mat: StandardMaterial3D = _material_por_malha[mi]
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		t.parallel().tween_property(mat, "albedo_color:a", 0.30, 0.45)
	await t.finished

func destacar(ativo: bool) -> void:
	scale = Vector3.ONE * (1.06 if ativo else 1.0)
