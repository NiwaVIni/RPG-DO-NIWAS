class_name TileOverlay
extends Node3D

## Os tiles pintados por cima do terreno: alcance de movimento, alcance de
## ataque, área de efeito e o cursor.
##
## É a camada que carrega quase toda a informação tática. Regra que vale para
## tudo aqui: nada pode ficar opaco a ponto de esconder o piso. O jogador
## precisa continuar vendo que aquele tile é escombro DEPOIS de pintado de azul,
## senão o custo de movimento vira armadilha.

## Um fio acima do topo do tile, para não brigar por profundidade com ele.
const ALTURA := 0.018

const CORES := {
	## Azul-arroxeado translúcido: para onde dá para ir.
	"movimento": Color(0.35, 0.48, 0.95, 0.34),
	## Vermelho quente: onde a arma alcança.
	"ataque":    Color(0.95, 0.35, 0.30, 0.34),
	## Âmbar: a área que a habilidade vai cobrir.
	"area":      Color(0.98, 0.72, 0.28, 0.42),
	## Verde: alcance de habilidade de suporte.
	"apoio":     Color(0.40, 0.92, 0.62, 0.32),
	## Marca discreta sob quem já agiu.
	"gasto":     Color(0.15, 0.15, 0.18, 0.40),
}

var terreno: TerrainBuilder = null

## Uma raiz por camada, para limpar uma sem tocar nas outras.
var _camadas: Dictionary = {}
var _materiais: Dictionary = {}
var _cursor: Node3D = null
var _cursor_celula := Vector2i.ZERO
var _fase := 0.0


func montar(terra: TerrainBuilder) -> void:
	terreno = terra
	for chave in CORES.keys():
		var raiz := Node3D.new()
		raiz.name = "Camada_" + chave
		add_child(raiz)
		_camadas[chave] = raiz
		_materiais[chave] = _material(CORES[chave])
	_montar_cursor()


## Material de decalque: transparente, sem luz e sem escrever profundidade — se
## escrevesse, dois tiles vizinhos brigariam pela mesma borda e piscariam.
func _material(cor: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = cor
	m.albedo_texture = _textura_tile(cor)
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	m.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	return m


## O tile pintado tem a borda mais forte que o miolo. Assim vinte tiles juntos
## continuam se lendo como vinte quadrados, e não como uma mancha só — que é o
## erro clássico que faz o jogador contar passo errado.
static func _textura_tile(cor: Color) -> ImageTexture:
	var n := 16
	var img := Image.create(n, n, false, Image.FORMAT_RGBA8)
	for y in range(n):
		for x in range(n):
			var borda := mini(mini(x, y), mini(n - 1 - x, n - 1 - y))
			var a := 0.55
			if borda == 0:
				a = 1.0
			elif borda == 1:
				a = 0.85
			img.set_pixel(x, y, Color(1, 1, 1, a))
	return ImageTexture.create_from_image(img)


## Pinta uma camada. Substitui o conteúdo anterior dela por inteiro.
func pintar(camada: String, celulas: Array) -> void:
	var raiz: Node3D = _camadas.get(camada, null)
	if raiz == null:
		return
	for filho in raiz.get_children():
		filho.queue_free()
	for c in celulas:
		if not terreno.grid.pisavel(c):
			continue
		var m := MeshInstance3D.new()
		var quad := QuadMesh.new()
		quad.size = Vector2(TerrainBuilder.TILE - TerrainBuilder.JUNTA, TerrainBuilder.TILE - TerrainBuilder.JUNTA)
		m.mesh = quad
		m.material_override = _materiais[camada]
		m.rotation_degrees.x = -90.0
		m.position = terreno.topo(c) + Vector3(0.0, ALTURA, 0.0)
		raiz.add_child(m)


func limpar(camada: String) -> void:
	pintar(camada, [])


func limpar_tudo() -> void:
	for chave in _camadas.keys():
		limpar(chave)


## --- Cursor ---

## Moldura branca de quatro cantos. Cantos em vez de quadrado inteiro porque o
## quadrado competiria com os tiles pintados; o canto lê como "seleção" mesmo
## por cima de azul.
func _montar_cursor() -> void:
	_cursor = Node3D.new()
	_cursor.name = "Cursor"
	add_child(_cursor)

	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(1, 1, 1, 1)
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED

	var meio := (TerrainBuilder.TILE - TerrainBuilder.JUNTA) * 0.5
	var comprimento := 0.30
	var espessura := 0.055
	for sx in [-1.0, 1.0]:
		for sz in [-1.0, 1.0]:
			for eixo in range(2):
				var m := MeshInstance3D.new()
				var quad := QuadMesh.new()
				if eixo == 0:
					quad.size = Vector2(comprimento, espessura)
					m.position = Vector3(sx * (meio - comprimento * 0.5), 0.0, sz * meio)
				else:
					quad.size = Vector2(espessura, comprimento)
					m.position = Vector3(sx * meio, 0.0, sz * (meio - comprimento * 0.5))
				m.mesh = quad
				m.material_override = mat
				m.rotation_degrees.x = -90.0
				_cursor.add_child(m)


func mover_cursor(c: Vector2i) -> void:
	_cursor_celula = c
	if _cursor and terreno != null:
		_cursor.position = terreno.topo(c) + Vector3(0.0, ALTURA * 2.0, 0.0)


func mostrar_cursor(v: bool) -> void:
	if _cursor:
		_cursor.visible = v


func celula_do_cursor() -> Vector2i:
	return _cursor_celula


func _process(delta: float) -> void:
	_fase += delta
	if _cursor == null or not _cursor.visible:
		return
	## Pulsa de leve. É o único elemento animado da camada, e é o que o olho
	## procura primeiro quando volta para a tela.
	var p := 1.0 + sin(_fase * 5.0) * 0.06
	_cursor.scale = Vector3(p, 1.0, p)
