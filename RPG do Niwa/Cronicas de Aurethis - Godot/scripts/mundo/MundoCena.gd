class_name MundoCena
extends Node

## O mapa-múndi por onde se ANDA: a ilha, o mar em volta e o líder atravessando
## a trilha de uma região à outra.
##
## Substitui a tela de lista — `MundoScreen` — como o modo normal de viajar. A
## lista continua existindo e continua certa; o que ela não faz é responder
## "onde eu estou", e essa é a pergunta que uma imagem de mundo responde e um
## menu não.
##
## ## Tudo aqui é reuso, e isso é a decisão de projeto
##
## Chão: `BattleGrid`, a partir da arte ASCII de `MapaMundo`. Relevo:
## `TerrainBuilder`, no bioma `mundo`. Câmera: `TacticsCamera`. Boneco:
## `UnitSprite3D`, com a mesma caminhada da vila e do combate. Render: o mesmo
## SubViewport rebaixado.
##
## Não é economia de linha: é o que garante que o mundo, a vila e o campo de
## batalha tenham a mesma matéria. Um mapa-múndi com pipeline próprio daria ao
## jogo um terceiro lugar que parece de outro jogo — e a passagem entre eles é
## justamente quando o jogador está atento.
##
## O boneco também não muda de tamanho por asset: `escala_da_placa` já divide o
## `pixel_size` pela altura da textura, então basta o mundo pedir um `PIXEL`
## menor. Medi com a sessão irmã antes de decidir: um recorte próprio a vinte e
## sete pixels não compra nada sobre a mesma textura desenhada pequena, porque a
## redução que a placa faz por mipmap é indistinguível da feita à mão nessa
## faixa. O rosto se perde nos dois — ele já tem nove pixels na arte cheia —, e o
## que identifica alguém nessa escala é a silhueta e a cor.

## O grupo chegou à praça de uma região.
signal chegou(regiao: String)
## O jogador desistiu do mapa.
signal saiu

const ALTURA_RETRO := 540.0

## O boneco no mundo é MENOR que na vila.
##
## Na imagem que o cliente mandou, o personagem ocupa cerca de um doze avos da
## altura da tela contra um oitavo na cidade. Não é capricho de escala: é o que
## diz que ali se atravessa um país e não uma praça. O número sai da razão entre
## os dois — 0,0182 da vila vezes dois terços.
const PIXEL_MUNDO := 0.0122

var grade: BattleGrid = null
var terreno: TerrainBuilder = null
var cam: TacticsCamera = null

var _retro: SubViewportContainer = null
var _mundo: SubViewport = null
var _fator := 1
var _lider: UnitSprite3D = null
var _unidade: TacticalUnit = null
var _onde := ""

const SETAS := {
	KEY_UP: Vector2i(0, 1), KEY_W: Vector2i(0, 1),
	KEY_DOWN: Vector2i(0, -1), KEY_S: Vector2i(0, -1),
	KEY_LEFT: Vector2i(-1, 0), KEY_A: Vector2i(-1, 0),
	KEY_RIGHT: Vector2i(1, 0), KEY_D: Vector2i(1, 0),
}


## Monta a ilha com o grupo na praça de `regiao`.
func montar(regiao: String, quem: TacticalUnit) -> void:
	_onde = regiao
	_unidade = quem
	grade = MapaMundo.grade()
	_montar_render()
	_montar_mundo()
	_montar_marcos()
	_montar_lider(regiao)
	get_viewport().size_changed.connect(_ajustar_render)
	_ajustar_render()


func _montar_render() -> void:
	_retro = SubViewportContainer.new()
	_retro.stretch = true
	_retro.set_anchors_preset(Control.PRESET_FULL_RECT)
	_retro.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_retro.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_retro)

	_mundo = SubViewport.new()
	_mundo.handle_input_locally = false
	_mundo.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	_retro.add_child(_mundo)


func _montar_mundo() -> void:
	terreno = TerrainBuilder.new()
	terreno.name = "Terreno"
	_mundo.add_child(terreno)
	terreno.definir_bioma("mundo")
	terreno.construir(grade)

	cam = TacticsCamera.new()
	cam.name = "Camera"
	_mundo.add_child(cam)
	var camera := Camera3D.new()
	camera.current = true
	cam.add_child(camera)
	cam.montar(camera, terreno)
	cam.definir_desvio_hud(TacticsCamera.DESVIO_SEM_FAIXA)
	cam.enquadrar_mundo()

	var sol := DirectionalLight3D.new()
	sol.rotation_degrees = Vector3(-52.0, -34.0, 0.0)
	sol.light_energy = 0.92
	sol.light_color = Color(1.0, 0.96, 0.88)
	sol.shadow_enabled = true
	sol.directional_shadow_max_distance = 70.0
	_mundo.add_child(sol)

	var amb := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.07, 0.10, 0.13)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.36, 0.44, 0.52)
	env.ambient_light_energy = 0.34
	amb.environment = env
	_mundo.add_child(amb)


## O MARCO de cada região: o que se vê no mapa antes de saber o nome.
##
## Na referência do cliente as regiões não são pontos: são coisas desenhadas —
## um casario, uma boca de caverna, um ancoradouro. É por isso que aquele mapa
## se lê sem legenda, e é o que separa um mundo de um diagrama de nós.
##
## Aqui o marco reusa as peças que já existem: quem tem povoado ganha uma CASA
## reduzida (a mesma de `Fachadas`, que já sabe ser casa, sobrado ou loja), e
## quem é ermo ganha o MARCO DE ESQUINA de `MobiliaRua`, aumentado, que vira um
## menir. Duas peças que eu não precisei desenhar, e o mapa passa a distinguir
## de longe onde mora gente e onde não mora.
##
## Fica meio tile atrás da praça e reduzido a dois terços. Meio tile
## porque a praça é onde o jogador pisa, e uma casa em cima dela seria uma casa
## dentro do grupo; dois terços porque no mapa-múndi um povoado inteiro cabe num
## tile — e porque a primeira tentativa, a um terço, saiu do tamanho de um grão
## escuro que não se lia como nada.
func _montar_marcos() -> void:
	## O marco usa a paleta da VILA, e nao a do mundo.
	##
	## A do mundo e escura de proposito — mata e rocha —, e uma casa pintada com
	## ela vira uma mancha preta no verde: foi o que a captura mostrou, doze
	## borroes que nao se liam como nada. Na referencia o casario e a coisa mais
	## CLARA da ilha depois da praia, e e por isso que se acha uma vila no mapa
	## sem procurar. Parede clara e telha vermelha contra copa escura.
	var b: Dictionary = TerrainBuilder.BIOMAS["vila"]
	for id: String in MapaMundo.CELULA_DA_REGIAO:
		var c: Vector2i = MapaMundo.CELULA_DA_REGIAO[id]
		var tem_vila := not MundoMapa.vila_de(id).is_empty()
		var no: Node3D
		if tem_vila:
			no = Fachadas.montar(Fachadas.tipo_de(c), b)
			no.scale = Vector3.ONE * 0.62
		else:
			no = MobiliaRua.montar("marco", b)
			no.scale = Vector3.ONE * 1.5
		var p := terreno.topo(c)
		no.position = Vector3(p.x, p.y, p.z - TerrainBuilder.TILE * 0.5)
		no.name = "Marco_" + id
		_mundo.add_child(no)


func _montar_lider(regiao: String) -> void:
	_unidade.cell = MapaMundo.entrada_de(regiao)
	_unidade.facing = Vector2i(0, 1)
	_lider = UnitSprite3D.new()
	_lider.name = "Lider"
	_lider.camera = cam
	## O boneco encolhe AQUI e não numa folha de arte. Ver `PIXEL_MUNDO`.
	_lider.pixel = PIXEL_MUNDO
	_mundo.add_child(_lider)
	_lider.montar(_unidade, terreno)
	_lider.marcar_ativo(true)
	grade.colocar(_unidade, _unidade.cell)
	cam.focar_unidade(terreno.topo(_unidade.cell))


func _ajustar_render() -> void:
	var janela := get_viewport().get_visible_rect().size
	if janela.y <= 0.0:
		return
	_fator = maxi(1, int(round(janela.y / ALTURA_RETRO)))
	_mundo.size = Vector2i(janela / float(_fator))


## --- Entrada ---

func _unhandled_input(evento: InputEvent) -> void:
	if evento is InputEventKey and evento.pressed and not evento.echo:
		var e := evento as InputEventKey
		match e.keycode:
			KEY_Q:
				cam.girar(-1)
			KEY_E:
				cam.girar(1)
			KEY_ENTER, KEY_KP_ENTER, KEY_SPACE:
				_entrar_aqui()
			KEY_ESCAPE, KEY_BACKSPACE:
				saiu.emit()
		get_viewport().set_input_as_handled()


func _process(_delta: float) -> void:
	if _lider == null:
		return
	if _lider.andando():
		cam.focar_unidade(_lider.base_no_chao())
		return
	var passo := Vector2i.ZERO
	for tecla: int in SETAS:
		if Input.is_key_pressed(tecla):
			passo = SETAS[tecla]
			break
	if passo != Vector2i.ZERO:
		andar_para(cam.direcao_de_tela(passo))


## UM passo em coordenadas de grade. Pública pelo mesmo motivo que a da vila: é
## por onde o mundo inteiro se move, e um teste que não possa dar um passo só
## consegue conferir os atalhos.
func andar_para(dir: Vector2i) -> void:
	if dir == Vector2i.ZERO or _lider == null:
		return
	_unidade.facing = dir
	var destino := _unidade.cell + dir
	if not _pode_pisar(destino):
		return
	var origem := _unidade.cell
	grade.remover(_unidade)
	_unidade.cell = destino
	grade.colocar(_unidade, destino)
	_lider.andar([origem, destino], true)
	var r := MapaMundo.regiao_em(destino)
	if r != "":
		_onde = r


func _pode_pisar(c: Vector2i) -> bool:
	if not grade.dentro(c) or not grade.pisavel(c) or not grade.livre(c):
		return false
	return absi(grade.altura(c) - grade.altura(_unidade.cell)) <= BattleGrid.DEGRAU_MAXIMO


## Entra na região em que o grupo está. Fora de uma praça não faz nada — e não
## fazer nada é o certo: o mapa não tem outra ação, e inventar uma para o botão
## não ficar mudo seria pior que o silêncio.
func _entrar_aqui() -> void:
	var r := MapaMundo.regiao_em(_unidade.cell)
	if r != "":
		chegou.emit(r)


## Em que célula o grupo está. Para o teste poder perguntar.
func celula_do_grupo() -> Vector2i:
	return _unidade.cell if _unidade != null else Vector2i.ZERO


## Em que região o grupo esteve por último.
func regiao_atual() -> String:
	return _onde
