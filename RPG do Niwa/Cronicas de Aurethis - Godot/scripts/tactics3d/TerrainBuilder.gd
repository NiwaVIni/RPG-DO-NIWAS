class_name TerrainBuilder
extends Node3D

## Constrói o campo de batalha em 3D a partir da BattleGrid.
##
## É a ponte entre a grade (que só sabe de Vector2i) e o mundo (que só sabe de
## Vector3). Toda conversão célula↔mundo passa por aqui — nenhum outro arquivo
## deve saber quanto vale um tile em metros.
##
## A construção é por tile, não uma malha só. Fica mais caro que unir tudo, mas
## permite acender, apagar e destacar um tile individual — que é metade da
## linguagem visual de um jogo tático.

## Lado do tile em unidades de mundo.
const TILE := 1.0
## Altura de um degrau. Baixo de propósito: degrau alto vira parede na
## isométrica e esconde quem está atrás.
const DEGRAU := 0.42
## Quanto o tile desce abaixo do próprio topo. Fino de propósito: com bloco
## grosso a câmera enxerga o fundo das frestas e o piso vira um monte de cubos
## soltos em vez de chão. A profundidade da borda do mapa quem dá é a
## plataforma de sustentação, não o tile.
const ESPESSURA := 0.55

## Vão entre tiles. É o que desenha a grade sem eu precisar riscar linha —
## estreito, senão a fresta compete com o piso em vez de só separá-lo.
const JUNTA := 0.022

var grid: BattleGrid = null

## cell -> Node3D do tile, para destaque e consulta.
var _tiles: Dictionary = {}
var _raiz_tiles: Node3D = null
var _raiz_cenario: Node3D = null


## --- Conversão de coordenadas ---

## Centro do TOPO da célula: é onde uma unidade pisa.
func topo(c: Vector2i) -> Vector3:
	var h := float(grid.altura(c)) * DEGRAU if grid != null else 0.0
	return Vector3(float(c.x) * TILE, h, float(c.y) * TILE)


## Centro geométrico do campo, na altura média. Serve de pivô para a câmera.
func centro() -> Vector3:
	if grid == null:
		return Vector3.ZERO
	return Vector3(
		float(grid.width - 1) * TILE * 0.5,
		DEGRAU * 1.0,
		float(grid.height - 1) * TILE * 0.5)


## Raio que embrulha o campo inteiro. A câmera usa para nunca cortar o cenário.
func raio() -> float:
	if grid == null:
		return 6.0
	var meio_x := float(grid.width) * TILE * 0.5
	var meio_z := float(grid.height) * TILE * 0.5
	return sqrt(meio_x * meio_x + meio_z * meio_z)


func tile_no(c: Vector2i) -> Node3D:
	return _tiles.get(c, null)


## --- Construção ---

func construir(g: BattleGrid) -> void:
	grid = g
	for filho in get_children():
		filho.queue_free()
	_tiles.clear()

	_raiz_tiles = Node3D.new()
	_raiz_tiles.name = "Tiles"
	add_child(_raiz_tiles)

	_raiz_cenario = Node3D.new()
	_raiz_cenario.name = "Cenario"
	add_child(_raiz_cenario)

	var mat_piso := {
		"laje": RetroTexture.material(RetroTexture.laje(1)),
		"musgo": RetroTexture.material(RetroTexture.musgo(2)),
		"escombro": RetroTexture.material(RetroTexture.escombro(3)),
		"agua": RetroTexture.material(RetroTexture.agua(4), false),
	}
	var mat_parede := RetroTexture.material(RetroTexture.parede(5))
	var mat_coluna := RetroTexture.material(RetroTexture.coluna(6))

	for y in range(grid.height):
		for x in range(grid.width):
			var c := Vector2i(x, y)
			var terreno := grid.terreno(c)
			if terreno == "abismo":
				continue
			if terreno == "coluna":
				_montar_coluna(c, mat_parede, mat_coluna)
				continue
			_montar_tile(c, mat_piso.get(terreno, mat_piso["laje"]), mat_parede)

	_montar_entorno(mat_parede, mat_coluna)


## Um tile é um bloco com textura de alvenaria e uma tampa com a textura do
## piso. Dois nós em vez de um porque o BoxMesh só aceita um material, e a
## diferença entre o topo e a lateral é o que faz a altura ser legível.
func _montar_tile(c: Vector2i, mat_topo: Material, mat_lado: Material) -> void:
	var h := float(grid.altura(c)) * DEGRAU
	var lado := TILE - JUNTA

	var bloco := MeshInstance3D.new()
	var caixa := BoxMesh.new()
	caixa.size = Vector3(lado, ESPESSURA, lado)
	bloco.mesh = caixa
	bloco.material_override = mat_lado
	## O topo da caixa encosta na altura da célula.
	bloco.position = Vector3(float(c.x) * TILE, h - ESPESSURA * 0.5, float(c.y) * TILE)
	bloco.name = "Tile_%d_%d" % [c.x, c.y]

	var tampa := MeshInstance3D.new()
	var plano := PlaneMesh.new()
	plano.size = Vector2(lado, lado)
	tampa.mesh = plano
	tampa.material_override = mat_topo
	## Um fio acima da caixa para não brigar por profundidade (z-fighting).
	tampa.position = Vector3(0.0, ESPESSURA * 0.5 + 0.001, 0.0)
	bloco.add_child(tampa)

	_montar_colisao(bloco, lado, c)
	_raiz_tiles.add_child(bloco)
	_tiles[c] = bloco


## Corpo de colisao do tile. Existe para o mouse e o toque acharem a celula
## por raio — sem isso o cursor so responderia a teclado, e o requisito de
## funcionar em celular cairia por terra.
func _montar_colisao(bloco: MeshInstance3D, lado: float, c: Vector2i) -> void:
	var corpo := StaticBody3D.new()
	var forma := CollisionShape3D.new()
	var caixa := BoxShape3D.new()
	caixa.size = Vector3(lado, ESPESSURA, lado)
	forma.shape = caixa
	corpo.add_child(forma)
	## A celula viaja com o corpo: quem recebe o raio le direto daqui.
	corpo.set_meta("celula", c)
	bloco.add_child(corpo)


## Coluna quebrada: bloqueia passagem e quebra a linha do horizonte. As alturas
## variam com a célula para a fileira não parecer estampada.
func _montar_coluna(c: Vector2i, mat_base: Material, mat_fuste: Material) -> void:
	var base_h := float(grid.altura(c)) * DEGRAU
	_montar_tile_bruto(c, base_h, mat_base)

	## Coluna em degrau alto e mais alta: acompanha a arquitetura em vez de
	## repetir o mesmo poste no mapa inteiro.
	var altura_fuste := 2.6 if grid.altura(c) >= 2 else 1.7
	## Variação determinística: a mesma coluna tem sempre a mesma quebra.
	altura_fuste *= 0.8 + float((c.x * 7 + c.y * 13) % 5) * 0.1

	var fuste := MeshInstance3D.new()
	var cil := CylinderMesh.new()
	cil.top_radius = 0.30
	cil.bottom_radius = 0.36
	cil.height = altura_fuste
	cil.radial_segments = 8  ## poucos lados de propósito: silhueta de PS1
	fuste.mesh = cil
	fuste.material_override = mat_fuste
	fuste.position = Vector3(float(c.x) * TILE, base_h + altura_fuste * 0.5, float(c.y) * TILE)
	fuste.name = "Coluna_%d_%d" % [c.x, c.y]
	_raiz_cenario.add_child(fuste)


## Bloco sem tampa, usado como pedestal de coluna.
func _montar_tile_bruto(c: Vector2i, h: float, mat: Material) -> void:
	var lado := TILE - JUNTA
	var bloco := MeshInstance3D.new()
	var caixa := BoxMesh.new()
	caixa.size = Vector3(lado, ESPESSURA, lado)
	bloco.mesh = caixa
	bloco.material_override = mat
	bloco.position = Vector3(float(c.x) * TILE, h - ESPESSURA * 0.5, float(c.y) * TILE)
	_raiz_tiles.add_child(bloco)
	_tiles[c] = bloco


## O que fica FORA da grade. Existe só para a câmera ter para onde olhar quando
## passeia: sem isso, o campo flutua num vazio e o passeio denuncia que o mundo
## acaba na borda do tabuleiro.
func _montar_entorno(mat_pedra: Material, mat_coluna: Material) -> void:
	var meio := centro()

	## Planalto distante, bem abaixo do campo: dá fundo sem competir.
	var chao := MeshInstance3D.new()
	var plano := PlaneMesh.new()
	plano.size = Vector2(120.0, 120.0)
	chao.mesh = plano
	var mat_chao := RetroTexture.material(RetroTexture.laje(9, Color(0.30, 0.29, 0.31)))
	chao.mesh.surface_set_material(0, mat_chao)
	chao.material_override = mat_chao
	chao.position = Vector3(meio.x, -6.0, meio.z)
	_raiz_cenario.add_child(chao)

	## Ruínas soltas em volta, em anel. Posições determinísticas para o cenário
	## ser sempre o mesmo — surpresa aqui só atrapalharia a comparação visual.
	var r := raio()
	for i in range(14):
		var ang := TAU * float(i) / 14.0 + 0.4
		var dist := r + 3.5 + float((i * 37) % 7) * 0.9
		var pos := Vector3(meio.x + cos(ang) * dist, 0.0, meio.z + sin(ang) * dist)

		var m := MeshInstance3D.new()
		var cil := CylinderMesh.new()
		cil.top_radius = 0.34
		cil.bottom_radius = 0.42
		cil.height = 1.2 + float((i * 53) % 9) * 0.55
		cil.radial_segments = 7
		m.mesh = cil
		m.material_override = mat_coluna
		## Metade das ruínas afunda um pouco: fileira alinhada parece cenografia.
		m.position = pos + Vector3(0.0, cil.height * 0.5 - 1.4 - float(i % 3) * 0.5, 0.0)
		m.rotation.z = deg_to_rad(float((i * 29) % 11) - 5.0)
		_raiz_cenario.add_child(m)

	## Plataforma de sustentação: o "penhasco" em que as ruínas se apoiam.
	var base := MeshInstance3D.new()
	var caixa := BoxMesh.new()
	caixa.size = Vector3(float(grid.width) * TILE + 2.2, 6.0, float(grid.height) * TILE + 2.2)
	base.mesh = caixa
	base.material_override = mat_pedra
	## O topo encosta logo abaixo do tile mais baixo: é ele que tapa o vazio entre
	## as frestas e dá o penhasco na borda do mapa.
	base.position = Vector3(meio.x, -ESPESSURA - 3.0 + 0.06, meio.z)
	_raiz_cenario.add_child(base)
