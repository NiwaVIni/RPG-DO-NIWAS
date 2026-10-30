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

## O boneco no mundo é MAIOR que na vila — e isso não é engano.
##
## A primeira versão o encolheu para dois terços, com o raciocínio de que um
## país é grande e quem o atravessa é pequeno. A captura provou o contrário do
## que eu escrevi: o líder saía com dez pixels de altura, indistinguível de um
## arbusto, e o jogador não achava o próprio personagem na tela.
##
## Medi o vídeo. Lá o personagem ocupa **um décimo da altura da tela** — e ele é
## visivelmente FORA DE ESCALA com o cenário: tão alto quanto uma árvore e mais
## alto que as casas do povoado ao lado dele. É a convenção do mapa-múndi, e ela
## existe porque o mapa tem dois assuntos que brigam. O cenário quer ser
## pequeno, para caber país; a pessoa quer ser grande, para ser achada. Desenhar
## os dois na mesma escala perde os dois.
##
## Então o número não sai de proporção nenhuma: sai da tela. Um décimo da altura
## a vinte e uma unidades de lente (`TacticsCamera.DIST_MUNDO`) pede 0,025 —
## acima dos 0,0182 da vila, e é assim mesmo.
const PIXEL_MUNDO := 0.025

var grade: BattleGrid = null
var terreno: TerrainBuilder = null
var cam: TacticsCamera = null
var ceu: CeuDoMundo = null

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
	_montar_ceu()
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
	sol.light_energy = 1.24
	sol.light_color = Color(1.0, 0.97, 0.90)
	sol.shadow_enabled = true
	sol.directional_shadow_max_distance = 70.0
	_mundo.add_child(sol)

	## A contraluz fria, a mesma da batalha: sem ela o boneco de roupa escura
	## vira mancha sem forma contra a mata, e no mapa-mundi ele e a unica coisa
	## que o jogador procura na tela.
	var frio := DirectionalLight3D.new()
	frio.rotation_degrees = Vector3(-30.0, 148.0, 0.0)
	frio.light_energy = 0.44
	frio.light_color = Color(0.70, 0.80, 1.0)
	frio.shadow_enabled = false
	_mundo.add_child(frio)

	## O CLIMA sai do bioma, e antes NAO SAIA.
	##
	## Este bloco montava um Environment proprio — cor de fundo escura, ambiente
	## por cor a 0,34 — e o bioma `mundo` declarava ceu, nevoa e ambiente que
	## ninguem lia. Nao dava erro e nenhum teste ficava vermelho: a tabela
	## estava certa, e o mundo simplesmente nao a consultava. E o mesmo defeito
	## que ja apareceu tres vezes neste cenario com outro nome — o valor padrao
	## silencioso —, e a terceira licao dele e que declarar nao e aplicar.
	##
	## Agora ha um CEU de verdade (e nao um fundo chapado) e o ambiente vem
	## DELE, como na batalha. Isso importa alem da luz: o oceano do mapa e
	## grande e ocupa a borda inteira do quadro, e um fundo chapado atras dele
	## faz a agua terminar num corte reto onde deveria haver horizonte.
	var amb := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	var ceu := Sky.new()
	ceu.sky_material = ProceduralSkyMaterial.new()
	env.sky = ceu
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	amb.environment = env
	_mundo.add_child(amb)
	terreno.aplicar_ambiente(env)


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
## A paleta do MARCO, escrita aqui e nao emprestada de bioma nenhum.
##
## Duas tentativas antes desta: a paleta do MUNDO deu doze borroes pretos no
## verde, e a paleta da VILA — que na rua sai clara — deu casas pretas do mesmo
## jeito. O motivo da segunda e que aquelas cores sao CALIBRADAS contra a luz da
## rua, que tem ambiente proprio e a lente a dez unidades; trazidas para uma
## peca a sessenta por cento de escala, vista de cima e de longe, elas devolvem
## outra coisa. Cor calibrada nao viaja entre cenas — e esta e a terceira vez
## que este projeto aprende isso.
##
## Na referencia o casario e a coisa mais CLARA da ilha depois da praia, e e por
## isso que se acha um povoado no mapa sem procurar por ele. Parede quase branca
## e telha vermelha contra copa escura: e o unico contraste desse tipo no quadro,
## e por isso o olho vai nele sozinho.
const PALETA_DO_MARCO := {
	"parede": Color(0.86, 0.82, 0.72),
	"coluna": Color(0.78, 0.74, 0.66),
	"telhado": Color(0.66, 0.26, 0.19),
	"laje": Color(0.52, 0.47, 0.40),
	"musgo_a": Color(0.30, 0.36, 0.22), "musgo_b": Color(0.38, 0.45, 0.26),
	"escombro": Color(0.60, 0.55, 0.46),
}


func _montar_marcos() -> void:
	var b := PALETA_DO_MARCO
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


## As nuvens e o bando. Ver `CeuDoMundo` — o porquê está lá inteiro.
func _montar_ceu() -> void:
	ceu = CeuDoMundo.new()
	ceu.name = "Ceu"
	_mundo.add_child(ceu)
	ceu.montar(grade.width, grade.height)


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
	## SEM a seta de turno.
	##
	## Ela diz "e a vez desta unidade", e no mapa-mundi nao ha vez de ninguem:
	## ha uma pessoa andando. Na captura era a coisa mais clara da tela — um
	## triangulo branco maior que a cabeca do proprio boneco, apontando para ele
	## num mapa onde ele e o unico que se mexe.
	_lider.marcar_ativo(false)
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
	## A PORTA. O evento chega traduzido (a tecla que o jogador escolheu vira a
	## tecla de fábrica) e o pedido de pausa é notado aqui. Ver `Controles`: é
	## esta linha que faz o remapeamento e o controle valerem nesta tela, sem
	## mexer em nenhum dos `match` abaixo.
	evento = Controles.na_porta(evento)
	if evento is InputEventKey and evento.pressed and not evento.echo:
		var e := evento as InputEventKey
		## Sem Q/E: a câmera não gira mais em cena nenhuma (11/09/2026).
		match e.keycode:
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
	## A pergunta vai pelo VERBO e não pela tecla (`Controles`): a seta citada
	## aqui é a de fábrica, e quem remapeou anda com a que escolheu — inclusive
	## com o direcional do controle.
	for tecla: int in SETAS:
		if Controles.canonica_segurada(tecla):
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


## No mundo se anda SÓ PELOS CAMINHOS (cliente, 30/09/2026).
##
## A grade sozinha não basta para esta pergunta: por ela quase toda a ilha é
## pisável — a água é vadeável, e morro e mata são musgo em altura 1 e 2, que um
## degrau de diferença deixa subir. Só o mar barrava, e o grupo cortava montanha,
## mata e lago em linha reta. Quem responde "isto é caminho?" é `MapaMundo`, que
## lê o desenho; ver a nota de `MapaMundo.caminhavel()` para por que a restrição
## não desceu para o terreno.
##
## As outras três perguntas continuam: a trilha ainda tem degrau (a ilha tem três
## níveis), e uma casa de trilha ocupada continua ocupada.
func _pode_pisar(c: Vector2i) -> bool:
	if not grade.dentro(c) or not grade.pisavel(c) or not grade.livre(c):
		return false
	if not MapaMundo.caminhavel().has(c):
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
