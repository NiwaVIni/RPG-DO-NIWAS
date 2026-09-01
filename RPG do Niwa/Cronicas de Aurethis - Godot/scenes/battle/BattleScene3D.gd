extends Node3D

## Cena de batalha 3D. Todos os combatentes ativos (grupo e inimigos) ficam
## em campo com seus modelos; a reserva só aparece no menu de troca.
##
## Interface no arranjo da referência do Chrono Cross:
##   topo-esquerda .... Efeito de Campo (anéis coloridos)
##   base-esquerda .... menu de comandos (Atacar/Elemento/Defender/Fugir)
##   base-centro ...... painéis dos 3 personagens (LV, HP, Stamina)
##
## As ações do BattleManager chegam pelo sinal `acao_visual` e entram numa
## fila, para que ataque do grupo e contra-ataques inimigos toquem em ordem
## em vez de todos ao mesmo tempo.

const CHARACTER_DIR := "res://data/characters/"
const ACTIVE_NAMES := ["Ronin", "Gabideus", "Kobbin"]
const BATTLE_LEVEL := 5

## O grupo fica adiantado no palco, mas não tão à frente a ponto de a HUD
## cortar as pernas: com a câmera mais próxima, cada unidade de Z empurra
## bem mais o personagem para baixo na tela.
##
## Os inimigos ficam bem mais recuados que o grupo, e com o X desalinhado do
## grupo de propósito: em colunas espelhadas cada inimigo ficava escondido
## exatamente atrás de um personagem. Desencontrados, eles aparecem nos vãos.
const POS_GRUPO := [Vector3(-1.9, 0, 0.2), Vector3(0.1, 0, 0.7), Vector3(1.9, 0, 0.2)]
const POS_INIMIGO := [Vector3(-2.9, 0, -3.8), Vector3(0.6, 0, -4.5), Vector3(2.8, 0, -3.4)]

## Folga entre a faixa do HUD e a borda de baixo da tela.
const RODAPE_FOLGA := 12.0

const COR_PAINEL := Color(0.04, 0.05, 0.07, 0.92)
const COR_BORDA := Color(0.80, 0.82, 0.88)
const COR_HP := Color(0.30, 0.85, 0.92)
const COR_STAMINA := Color(0.95, 0.82, 0.30)

var all_skills: Dictionary = {}
var all_characters: Dictionary = {}

var camera: Camera3D
var cam: BattleCameraController
var atores: Dictionary = {}          # Combatant -> BattleActor3D

# UI
var menu_box: VBoxContainer
var caixa_menu: PanelContainer
var paineis_box: HBoxContainer
var field_display: FieldEffectDisplay
var label_field: Label
var painel_elementos: PanelContainer
var grade_elementos: VBoxContainer
var log_label: RichTextLabel
var label_titulo: Label

# Estado da interface
# menu: "raiz" | "forca" | "elemento" | "trocar"
var menu: String = "raiz"
var elemento_pendente: SkillData = null

# Mira na arena: o alvo é escolhido olhando o campo, não lendo uma lista.
var mira_ativa := false
var mira_lado := "inimigo"          # "inimigo" | "aliado"
var mira_idx := 0
var mira_lista: Array[Combatant] = []
var acao_pendente := ""             # "ataque" | "elemento"
var alvo_escolhido: Combatant = null
var cursor_arena: TargetCursor3D

# Marcadores no chão: dourado sob quem está no comando, vermelho sob o alvo.
var marca_ativo: GroundMarker3D
var marca_alvo: GroundMarker3D

# Índice do comando em foco no menu, para o destaque forte do item selecionado.
var foco_idx := 0
var _botoes_menu: Array[Button] = []

# A fila de animação vive em BattleAnimator; aqui fica só o HP a exibir,
# que ela atualiza por sinal enquanto as animações tocam.
var animator: BattleAnimator
var hp_exibido: Dictionary = {}      # Combatant -> int

## Atalho: a interface consulta isso em vários pontos para se recolher
## enquanto a fila toca.
var animando: bool:
	get: return animator != null and animator.animando

func _ready() -> void:
	# Necessário para o clique do mouse alcançar os modelos dentro da arena.
	get_viewport().physics_object_picking = true

	all_skills = SkillDatabase.build_all()
	_load_all_characters()
	_montar_cenario()
	_montar_ui()

	animator = BattleAnimator.new()
	add_child(animator)
	animator.hp_exibido_mudou.connect(_on_hp_exibido_mudou)
	animator.fila_iniciou.connect(_on_fila_iniciou)
	animator.fila_terminou.connect(_refresh_ui)

	BattleManager.log_message.connect(_on_log_message)
	BattleManager.state_changed.connect(_on_state_changed)
	BattleManager.battle_ended.connect(_on_battle_ended)
	BattleManager.acao_visual.connect(animator.enfileirar)

	_start_battle()

	if Snapshot.pedido():
		Snapshot.capturar_e_sair(self)
	elif Snapshot.tira_pedida():
		_demo_camera()

## Roteiro automatico, so para conferir a camera em MOVIMENTO: mira num inimigo,
## desfere um golpe do nivel pedido e grava uma tira de frames.
##
## Nao toca em regra nenhuma - chama exatamente os mesmos comandos que os botoes
## do menu chamam. Existe porque um PNG parado nao mostra percurso de camera.
func _demo_camera() -> void:
	var tier := int(Snapshot.arg("--demo-tier", "2"))
	var passos := int(Snapshot.arg("--demo-alvo", "1"))

	# Deixa a camera passear ANTES de abrir a tira. Sem isto nao da para
	# conferir a saida da orbita: a gravacao acabaria muito antes de a camera
	# ter girado o bastante para o caminho de volta ser longo.
	var atraso := float(Snapshot.arg("--demo-atraso", "0"))
	if atraso > 0.0:
		await get_tree().create_timer(atraso).timeout

	# Roda em paralelo ao roteiro: a tira precisa estar gravando enquanto a
	# camera se move, nao depois.
	Snapshot.gravar_tira(self, Snapshot.tira_prefixo(),
		Snapshot.tira_quantos(), Snapshot.tira_cada())

	await get_tree().create_timer(0.35).timeout

	var acao := Snapshot.arg("--demo-acao", "ataque")
	if acao == "ocioso":
		# Nao faz NADA de proposito: e o estado de espera que precisa ser
		# conferido. Uma tira longa aqui mostra se a camera esta passeando ou
		# congelada, que um quadro parado nunca revela.
		await get_tree().create_timer(float(Snapshot.arg("--demo-espera", "12"))).timeout
		_demo_encerrar()
		return
	if acao == "painel":
		# So abre o painel de Elementos e congela: e o estado que precisa ser
		# conferido, e ele some assim que uma magia e escolhida.
		_ir("elemento")
		await get_tree().create_timer(0.60).timeout
		_demo_encerrar()
		return
	if acao == "elemento":
		await _demo_elemento(passos)
		return

	_comando_atacar()
	await get_tree().create_timer(0.70).timeout
	for i in passos:
		_mover_mira(1)
		await get_tree().create_timer(0.55).timeout
	_confirmar_mira()
	await get_tree().create_timer(0.45).timeout
	_escolher_tier(tier)
	await get_tree().create_timer(2.2).timeout
	_demo_encerrar()

## Mesma ideia do roteiro de ataque, para conferir a camera de magia: abre o
## painel de Elementos, escolhe o primeiro disponivel e mira.
func _demo_elemento(passos: int) -> void:
	_ir("elemento")
	await get_tree().create_timer(0.60).timeout
	# Primeiro elemento de alvo unico que o personagem tenha na grade.
	var escolhida: SkillData = null
	var niveis := BattleManager.selected.element_grid.keys()
	niveis.sort()
	for nivel in niveis:
		for s in BattleManager.selected.element_grid[nivel]:
			if s.target_type == "single_enemy":
				escolhida = s
				break
		if escolhida:
			break
	if escolhida == null:
		get_tree().quit()
		return
	_escolher_elemento(escolhida)
	await get_tree().create_timer(0.70).timeout
	for i in passos:
		_mover_mira(1)
		await get_tree().create_timer(0.50).timeout
	_confirmar_mira()
	await get_tree().create_timer(3.2).timeout
	_demo_encerrar()

## Fim de roteiro: se pediram `--demo-snap`, guarda um quadro do estado final
## (util para conferir o Efeito de Campo, que so tem cor DEPOIS de alguem
## conjurar) e so entao encerra.
func _demo_encerrar() -> void:
	var destino := Snapshot.arg("--demo-snap", "")
	if destino != "":
		Snapshot.capturar_agora(self, destino)
	get_tree().quit()

func _load_all_characters() -> void:
	var dir := DirAccess.open(CHARACTER_DIR)
	if dir == null:
		return
	dir.list_dir_begin()
	var f := dir.get_next()
	while f != "":
		if f.ends_with(".tres"):
			var data: CharacterData = load(CHARACTER_DIR + f)
			all_characters[data.character_name] = data
		f = dir.get_next()
	dir.list_dir_end()

# ------------------------------------------------------------------- cenário

func _montar_cenario() -> void:
	var env := WorldEnvironment.new()
	var e := Environment.new()
	e.background_mode = Environment.BG_COLOR
	e.background_color = Color(0.06, 0.07, 0.11)
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color(0.42, 0.46, 0.58)
	e.ambient_light_energy = 0.85
	# Névoa fraca e um pouco mais clara que o fundo: o terreno precisa ser
	# VISÍVEL antes de sumir. Com névoa densa da cor do fundo ele era
	# apagado por completo e a arena voltava a parecer flutuar no vazio.
	e.fog_enabled = true
	e.fog_light_color = Color(0.11, 0.12, 0.17)
	e.fog_density = 0.008
	e.glow_enabled = true
	e.glow_intensity = 0.55
	e.glow_bloom = 0.18
	env.environment = e
	add_child(env)

	var sol := DirectionalLight3D.new()
	sol.rotation_degrees = Vector3(-52, -38, 0)
	sol.light_energy = 1.15
	sol.light_color = Color(1.0, 0.96, 0.88)
	sol.shadow_enabled = true
	add_child(sol)

	var preenchimento := DirectionalLight3D.new()
	preenchimento.rotation_degrees = Vector3(-20, 140, 0)
	preenchimento.light_energy = 0.35
	preenchimento.light_color = Color(0.60, 0.72, 1.0)
	add_child(preenchimento)

	# Chão que se estende muito além da arena e some na névoa. Sem ele o
	# disco terminava numa borda dura contra o vazio, e a batalha parecia
	# acontecer numa plataforma flutuando no escuro.
	var terreno := MeshInstance3D.new()
	var cil_terreno := CylinderMesh.new()
	cil_terreno.top_radius = 46.0
	cil_terreno.bottom_radius = 46.0
	cil_terreno.height = 0.4
	cil_terreno.radial_segments = 48
	terreno.mesh = cil_terreno
	var mat_terreno := StandardMaterial3D.new()
	# Escuro e frio, contra a plataforma quente e clara: é o CONTRASTE que
	# faz a arena ler como palco iluminado. Terreno da mesma cor da arena
	# apagava a borda e virava tudo um lavado só.
	mat_terreno.albedo_color = Color(0.14, 0.135, 0.155)
	mat_terreno.roughness = 1.0
	terreno.material_override = mat_terreno
	terreno.position = Vector3(0, -0.42, 0)
	add_child(terreno)

	# Arena circular, agora uma plataforma assentada no terreno.
	var chao := MeshInstance3D.new()
	var cil := CylinderMesh.new()
	cil.top_radius = 7.5
	cil.bottom_radius = 7.5
	cil.height = 0.3
	chao.mesh = cil
	var mat_chao := StandardMaterial3D.new()
	mat_chao.albedo_color = Color(0.30, 0.27, 0.23)
	mat_chao.roughness = 0.95
	chao.material_override = mat_chao
	chao.position = Vector3(0, -0.15, 0)
	add_child(chao)

	var borda := MeshInstance3D.new()
	var tm := TorusMesh.new()
	tm.inner_radius = 7.4
	tm.outer_radius = 7.8
	borda.mesh = tm
	var mat_borda := StandardMaterial3D.new()
	mat_borda.albedo_color = Color(0.45, 0.40, 0.32)
	borda.material_override = mat_borda
	add_child(borda)

	# A câmera não é fixa: quem a posiciona é o BattleCameraController, que a
	# desloca conforme o estado da batalha (alvo, golpe, magia, interrupção).
	# Aqui só se monta o conjunto; o enquadramento inicial é o plano geral
	# definido pelas constantes do controlador.
	#
	# O enquadramento neutro é o mesmo que já estava aprovado — câmera alta e
	# próxima, inclinada -32° com FOV 45. A separação entre a linha da frente e
	# a do fundo vem da distância real entre elas no palco (ver POS_INIMIGO):
	# afastar os inimigos preserva a profundidade sem levantar o ponto de vista.
	camera = Camera3D.new()
	cam = BattleCameraController.new()
	add_child(cam)
	cam.montar(camera)

	# Preenchimento preso ao BRAÇO da câmera, e por isso girando junto com ela.
	#
	# **Why:** o `sol` e o `preenchimento` acima têm ângulo fixo, calibrados para
	# o ponto de vista da frente. Quando o passeio ocioso passa para o lado
	# oposto da arena, os personagens ficam contra a luz e viram silhuetas
	# pretas — de frente não dava para ver ninguém, que era justamente o que a
	# volta completa deveria mostrar.
	#
	# Como é filho do rig sem rotação própria, aponta sempre no eixo da lente:
	# de qualquer ângulo da órbita o elenco recebe alguma luz frontal. Fraco e
	# sem sombra de propósito — a intenção é tornar legível, não reacender a
	# cena nem competir com as sombras do `sol`, que continuam desenhando o
	# relevo do palco.
	var luz_camera := DirectionalLight3D.new()
	luz_camera.light_energy = 0.55
	luz_camera.light_color = Color(0.98, 0.96, 0.94)
	luz_camera.shadow_enabled = false
	cam.add_child(luz_camera)

func _start_battle() -> void:
	var active: Array[Combatant] = []
	for n in ACTIVE_NAMES:
		active.append(Combatant.from_character(all_characters[n], BATTLE_LEVEL, all_skills))

	var reserve: Array[Combatant] = []
	var nomes := all_characters.keys()
	nomes.sort()
	for n in nomes:
		if not ACTIVE_NAMES.has(n):
			reserve.append(Combatant.from_character(all_characters[n], BATTLE_LEVEL, all_skills))

	var enemy_list: Array[Combatant] = [
		Combatant.from_enemy(load("res://data/enemies/Geleiforme_Comum.tres"), BATTLE_LEVEL),
		Combatant.from_enemy(load("res://data/enemies/Geleiforme_Comum.tres"), BATTLE_LEVEL),
		Combatant.from_enemy(load("res://data/enemies/Trapaceiro_Comum.tres"), BATTLE_LEVEL),
	]

	BattleManager.setup_battle(active, reserve, enemy_list)

	for i in active.size():
		_criar_ator(active[i], POS_GRUPO[i], 0.0)
	for i in enemy_list.size():
		_criar_ator(enemy_list[i], POS_INIMIGO[i], 180.0)

	for c in active + enemy_list:
		hp_exibido[c] = c.hp

	marca_ativo = GroundMarker3D.new()
	marca_ativo.montar(Color(1.0, 0.82, 0.30), 0.95)
	add_child(marca_ativo)

	marca_alvo = GroundMarker3D.new()
	marca_alvo.montar(Color(0.95, 0.25, 0.25), 0.95)
	marca_alvo.visible = false
	add_child(marca_alvo)

	# `atores` é passado por referência: o animador enxerga trocas de
	# personagem feitas aqui sem precisar ser avisado.
	animator.configurar(self, cam, atores)

	_refresh_ui()

# --------------------------------------------------- retorno do animador

func _on_hp_exibido_mudou(mapa: Dictionary) -> void:
	hp_exibido = mapa
	_refresh_paineis()

## A fila começou: recolhe menu e painel de Elementos para não ficarem
## por cima da animação que acabaram de disparar.
func _on_fila_iniciou() -> void:
	# Enquanto a fila toca, quem dirige a camera e o animador. O enquadramento
	# ocioso e invalidado para ser refeito quando a fila terminar.
	_enquadre = ""
	_limpar(menu_box)
	# Esconder a CAIXA, nao so esvaziar o conteudo: um painel preto vazio ficava
	# no canto durante toda a animacao, e agora que a camera se move ele aparece
	# em cima da acao.
	if caixa_menu:
		caixa_menu.visible = false
	if painel_elementos:
		painel_elementos.visible = false

func _criar_ator(c: Combatant, pos: Vector3, giro: float) -> void:
	var ator := BattleActor3D.new()
	add_child(ator)
	var papel := ""
	var arma := ""
	if c.character_data:
		papel = c.character_data.role_name
		arma = c.character_data.weapon
	ator.montar(c, papel, arma)
	ator.position = pos
	ator.posicao_base = pos
	ator.rotation_degrees.y = giro
	ator.clicado.connect(_on_ator_clicado)
	atores[c] = ator

func _ator(c: Combatant) -> BattleActor3D:
	return atores.get(c)

# ------------------------------------------------------------------------ UI

func _montar_ui() -> void:
	var camada := CanvasLayer.new()
	add_child(camada)

	# --- Efeito de Campo, topo-esquerda: um indicador oval único
	var topo := HBoxContainer.new()
	topo.position = Vector2(22, 16)
	topo.add_theme_constant_override("separation", 8)
	camada.add_child(topo)

	field_display = FieldEffectDisplay.new()
	field_display.custom_minimum_size = Vector2(158, 46)
	topo.add_child(field_display)

	label_field = Label.new()
	label_field.text = "EFEITO DE CAMPO"
	# Rotulo discreto: quem le a tela precisa das tres cores, nao do texto. Com
	# 13px claros ele competia com o proprio indicador.
	label_field.add_theme_font_size_override("font_size", 10)
	label_field.add_theme_color_override("font_color", Color(0.62, 0.64, 0.72))
	label_field.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	topo.add_child(label_field)

	# --- Título da ação, canto superior direito
	label_titulo = Label.new()
	label_titulo.text = ""
	# 28 e nao 40: com 40 o rotulo passava por cima da caixa de log logo abaixo
	# e virava a coisa mais pesada da tela por um segundo inteiro.
	label_titulo.add_theme_font_size_override("font_size", 28)
	label_titulo.add_theme_color_override("font_color", Color(1, 1, 1, 0.85))
	# Âncoras por offset: definir `size` num Control ancorado é sobrescrito
	# depois do _ready(), e o rótulo sairia do lugar ao redimensionar a janela.
	label_titulo.anchor_left = 1.0
	label_titulo.anchor_right = 1.0
	label_titulo.offset_left = -380.0
	label_titulo.offset_right = -30.0
	label_titulo.offset_top = 36.0
	label_titulo.offset_bottom = 96.0
	label_titulo.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	camada.add_child(label_titulo)

	# --- Log, acima dos painéis
	var log_panel := PanelContainer.new()
	# Log pequeno e translúcido: informa sem disputar atenção com a arena.
	log_panel.anchor_left = 1.0
	log_panel.anchor_right = 1.0
	log_panel.offset_left = -372.0
	log_panel.offset_right = -22.0
	log_panel.offset_top = 92.0
	# Alto o bastante para as linhas caberem INTEIRAS, contando as que quebram
	# em duas. Com 84px a primeira linha aparecia cortada ao meio, porque o
	# RichTextLabel rolava para o fim e o topo ficava fora da caixa.
	log_panel.offset_bottom = 202.0
	var sb_log := _sb(Color(0.02, 0.03, 0.05, 0.55), Color(0.62, 0.66, 0.76, 0.45))
	sb_log.espessura = 1.0
	sb_log.chanfro = 9.0
	log_panel.add_theme_stylebox_override("panel", sb_log)
	camada.add_child(log_panel)

	log_label = RichTextLabel.new()
	# Sem rolagem: a caixa comporta o log inteiro, e a barra de rolagem que
	# aparecia na borda direita era ruido de janela de sistema numa tela que
	# nao tem nenhuma outra.
	log_label.scroll_active = false
	log_label.bbcode_enabled = true
	log_label.add_theme_font_size_override("normal_font_size", 12)
	log_label.add_theme_color_override("default_color", Color(0.88, 0.90, 0.95, 0.85))
	log_panel.add_child(log_label)

	# --- Faixa inferior única: [MENU] [P1] [P2] [P3], encostados entre si.
	# A arena fica com o resto da tela; a HUD ocupa só a tira de baixo.
	var base := HBoxContainer.new()
	base.anchor_top = 1.0
	base.anchor_right = 1.0
	base.anchor_bottom = 1.0
	base.offset_left = 30.0
	base.offset_right = -30.0
	# O estado mais alto é o menu de força: alvo + 3 golpes + Elemento +
	# Trocar alvo + Voltar. A faixa é dimensionada por ele.
	#
	# Faixa enxuta de propósito: com 200px de altura a HUD subia até a cintura
	# dos personagens e cortava as pernas de quem estivesse na frente.
	base.offset_top = -150.0
	base.offset_bottom = -RODAPE_FOLGA
	base.add_theme_constant_override("separation", 9)
	camada.add_child(base)

	caixa_menu = PanelContainer.new()
	# Largura minima fixa, altura pelo conteudo: nos estados curtos (so
	# "Voltar", por exemplo) uma altura travada em 138 deixava um retangulo
	# preto vazio ocupando o canto. Ancorado pela base, ele cresce para cima.
	caixa_menu.custom_minimum_size = Vector2(196, 0)
	caixa_menu.size_flags_vertical = Control.SIZE_SHRINK_END
	caixa_menu.add_theme_stylebox_override("panel", _sb(COR_PAINEL, COR_BORDA))
	base.add_child(caixa_menu)

	menu_box = VBoxContainer.new()
	menu_box.add_theme_constant_override("separation", 1)
	caixa_menu.add_child(menu_box)

	# Vão elástico: o menu fica ancorado na esquerda e as fichas do grupo são
	# empurradas para a direita, como na referência. Sem ele o HBoxContainer
	# empacotava tudo à esquerda e sobrava um buraco de ~370px na direita.
	var vao := Control.new()
	vao.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vao.mouse_filter = Control.MOUSE_FILTER_IGNORE
	base.add_child(vao)

	paineis_box = HBoxContainer.new()
	paineis_box.add_theme_constant_override("separation", 9)
	paineis_box.size_flags_vertical = Control.SIZE_SHRINK_END
	base.add_child(paineis_box)

	# --- Painel de Elementos: abre acima da faixa inferior, sem cobrir a
	# arena inteira. A batalha continua visível atrás dele.
	painel_elementos = PanelContainer.new()
	painel_elementos.anchor_top = 1.0
	painel_elementos.anchor_bottom = 1.0
	painel_elementos.offset_left = 30.0
	painel_elementos.offset_right = 462.0
	painel_elementos.offset_top = -318.0
	# Encostado logo acima do menu de comandos, na mesma margem esquerda: os
	# dois leem como uma coluna so. O -210 daqui vinha da faixa de 200px que a
	# HUD tinha antes; com a faixa em 150 o painel flutuava solto no meio da
	# tela, em cima do personagem ativo.
	painel_elementos.offset_bottom = -158.0
	painel_elementos.add_theme_stylebox_override("panel",
		_sb(Color(0.05, 0.06, 0.09, 0.94), Color(1.0, 0.90, 0.55)))
	painel_elementos.visible = false
	camada.add_child(painel_elementos)

	var col_el := VBoxContainer.new()
	col_el.add_theme_constant_override("separation", 3)
	painel_elementos.add_child(col_el)

	var titulo_el := Label.new()
	titulo_el.text = "ELEMENTOS"
	titulo_el.add_theme_font_size_override("font_size", 12)
	titulo_el.add_theme_color_override("font_color", Color(1.0, 0.90, 0.55))
	col_el.add_child(titulo_el)

	grade_elementos = VBoxContainer.new()
	grade_elementos.add_theme_constant_override("separation", 2)
	col_el.add_child(grade_elementos)

## Caixa da HUD: fundo escuro quase opaco, borda clara fina e dois cantos
## opostos chanfrados. O corte diagonal é o que dá a cara de HUD de batalha
## em vez de card arredondado.
func _sb(fundo: Color, borda: Color, _raio: int = 2) -> ChanfroStyleBox:
	var sb := ChanfroStyleBox.new()
	sb.cor_fundo = fundo
	sb.cor_borda = borda
	sb.espessura = 2.0
	sb.chanfro = 13.0
	sb.content_margin_left = 10.0
	sb.content_margin_right = 10.0
	sb.content_margin_top = 6.0
	sb.content_margin_bottom = 6.0
	return sb

func _limpar(n: Node) -> void:
	for c in n.get_children():
		n.remove_child(c)
		c.queue_free()

# ------------------------------------------------------------- atualização UI

func _on_state_changed() -> void:
	if not animando:
		_refresh_ui()

func _refresh_ui() -> void:
	_refresh_field()
	_refresh_paineis()
	_refresh_menu()
	_refresh_painel_elementos()
	_refresh_destaque()

## Painel de Elementos: nome, cor do tipo, nível e custo de Stamina.
## Só aparece no estado "elemento" e nunca cobre a arena inteira.
func _refresh_painel_elementos() -> void:
	if painel_elementos == null:
		return

	var atual := BattleManager.selected
	var mostrar := menu == "elemento" and atual != null and not animando
	painel_elementos.visible = mostrar
	if not mostrar:
		return

	_limpar(grade_elementos)
	var niveis := atual.niveis_da_grade()
	var linhas := 0

	if niveis.is_empty():
		grade_elementos.add_child(_txt("(nenhum Elemento equipado)", 13, Color(0.70, 0.72, 0.78)))
		linhas = 1
	else:
		var liberado := BattleManager.nivel_liberado(atual)
		for nivel in niveis:
			for skill in atual.element_grid[nivel]:
				var usado := not atual.elemento_disponivel(skill)
				var travado: bool = skill.element_level > liberado
				# Elemento não pede Stamina: só grade e disponibilidade.
				grade_elementos.add_child(
					_linha_elemento(skill, usado, travado, false))
				linhas += 1

	# A base do painel acompanha o TOPO REAL do menu de comandos, que muda de
	# altura conforme o estado. Fixar a base fazia o painel descolar e sobrar um
	# vao de arena entre os dois justamente quando o menu encolhia.
	#
	# `_refresh_menu` roda antes deste metodo em `_refresh_ui`, entao o tamanho
	# minimo consultado aqui ja e o do conteudo novo.
	var altura_menu := caixa_menu.get_combined_minimum_size().y if caixa_menu else 138.0
	painel_elementos.offset_bottom = -(RODAPE_FOLGA + altura_menu + 8.0)

	# O painel encolhe até o conteúdo: com altura fixa ele sobrava espaço
	# vazio e tapava o personagem ativo no meio da arena.
	var altura := 40.0 + float(linhas) * 28.0
	painel_elementos.offset_top = painel_elementos.offset_bottom - altura

func _linha_elemento(skill: SkillData, usado: bool, travado: bool, sem_stamina: bool) -> Control:
	var indisponivel := usado or travado or sem_stamina

	var botao := Button.new()
	botao.flat = true
	botao.disabled = indisponivel
	botao.custom_minimum_size = Vector2(0, 26)
	botao.pressed.connect(func(): _escolher_elemento(skill))

	var linha := HBoxContainer.new()
	linha.add_theme_constant_override("separation", 8)
	linha.mouse_filter = Control.MOUSE_FILTER_IGNORE
	linha.set_anchors_preset(Control.PRESET_FULL_RECT)
	botao.add_child(linha)

	# Bolinha da cor elemental — o mesmo código de cor do Efeito de Campo.
	var bolinha := ColorRect.new()
	bolinha.custom_minimum_size = Vector2(14, 14)
	bolinha.color = SpellFX.cor_de(skill.color)
	bolinha.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	if indisponivel:
		bolinha.color = bolinha.color.darkened(0.55)
	linha.add_child(bolinha)

	var nome := Label.new()
	nome.text = skill.skill_name
	nome.add_theme_font_size_override("font_size", 14)
	nome.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	nome.add_theme_color_override("font_color",
		Color(0.45, 0.47, 0.52) if indisponivel else Color(0.96, 0.96, 1.0))
	linha.add_child(nome)

	var tipo := Label.new()
	tipo.text = String(FieldEffect.COLORS[skill.color]["nome"])
	tipo.add_theme_font_size_override("font_size", 11)
	tipo.add_theme_color_override("font_color",
		SpellFX.cor_de(skill.color).darkened(0.55 if indisponivel else 0.0))
	linha.add_child(tipo)

	var detalhe := Label.new()
	if usado:
		detalhe.text = "usado"
	elif travado:
		detalhe.text = "Nv%d travado" % skill.element_level
	else:
		detalhe.text = "Nv%d" % skill.element_level
	detalhe.add_theme_font_size_override("font_size", 11)
	detalhe.add_theme_color_override("font_color",
		Color(0.55, 0.57, 0.62) if indisponivel else Color(0.80, 0.83, 0.90))
	linha.add_child(detalhe)

	return botao

func _refresh_field() -> void:
	field_display.definir(BattleManager.field.slots)
	label_field.text = "EFEITO DE CAMPO"

## Enquadramento ocioso em vigor, para não reemitir a mesma pose a cada
## refresh: repetir a chamada mataria o tween no meio e a câmera travaria.
var _enquadre := ""

## A câmera segue quem está no comando enquanto o jogador decide. Fora da fila
## de animação e fora da mira, este é o único ponto que a comanda.
func _atualizar_camera_ociosa() -> void:
	if cam == null or animando or mira_ativa:
		return
	var ativo := BattleManager.selected
	var chave := str(ativo.get_instance_id()) if ativo != null else "geral"
	var ator_ativo: BattleActor3D = null
	if ativo != null and ativo.is_alive():
		ator_ativo = _ator(ativo)

	if chave != _enquadre:
		_enquadre = chave
		if ator_ativo:
			# Recentragem lenta: trocar de personagem ativo não pode parecer corte.
			cam.camera_recentrar(ator_ativo)
		else:
			cam.camera_plano_geral()

	# O passeio é religado SEMPRE, não só quando o enquadramento muda. Toda
	# ação passa por `_aplicar`, que desliga a deriva; se o religamento
	# dependesse da troca de personagem, a câmera congelaria da segunda ação em
	# diante — que é justamente o estado parado que não parece Chrono Cross.
	cam.camera_livre(ator_ativo)

func _refresh_destaque() -> void:
	for c in atores.keys():
		_ator(c).destacar(c == BattleManager.selected)

	_atualizar_camera_ociosa()

	# Círculo dourado no chão acompanha quem está no comando.
	if marca_ativo:
		var ativo := BattleManager.selected
		var ator_ativo := _ator(ativo) if ativo else null
		if ator_ativo and ativo.is_alive():
			marca_ativo.visible = true
			marca_ativo.global_position = ator_ativo.posicao_base
		else:
			marca_ativo.visible = false

	# Círculo vermelho só existe enquanto o jogador está mirando.
	if marca_alvo:
		if mira_ativa and mira_idx < mira_lista.size():
			var ator_alvo := _ator(mira_lista[mira_idx])
			if ator_alvo:
				marca_alvo.visible = true
				marca_alvo.global_position = ator_alvo.posicao_base
			else:
				marca_alvo.visible = false
		else:
			marca_alvo.visible = false

func _refresh_paineis() -> void:
	_limpar(paineis_box)
	for c in BattleManager.active_party:
		# Altura pelo CONTEUDO, nao pela faixa: com 138 sobrava um vao preto de
		# quase 40px embaixo de cada card. Alinhados pela base, cards e menu
		# terminam na mesma linha mesmo tendo alturas diferentes.
		var painel := PanelContainer.new()
		painel.custom_minimum_size = Vector2(214, 106)
		painel.size_flags_vertical = Control.SIZE_SHRINK_END
		var ativo := c == BattleManager.selected
		# Fora do ritmo tanto por Stamina quanto por janela já gasta: nos dois
		# casos o personagem não pode receber comando agora.
		var esgotado := c.is_alive() and not BattleManager.pode_receber_comando(c)

		# Destaque do ativo: só a borda acende. Não muda tamanho nem empurra
		# os painéis vizinhos, para a faixa continuar alinhada.
		var cor_borda := COR_BORDA
		if ativo:
			cor_borda = Color(1.0, 0.86, 0.35)
		elif esgotado:
			cor_borda = Color(0.34, 0.36, 0.42)
		painel.add_theme_stylebox_override("panel", _sb(COR_PAINEL, cor_borda))

		# Sem Stamina o card recua visualmente: o jogador enxerga de relance
		# quem está fora do ritmo e não pode receber comando.
		if esgotado:
			painel.modulate = Color(0.62, 0.64, 0.70)
		# Clicar no painel passa o comando para aquele personagem.
		painel.mouse_filter = Control.MOUSE_FILTER_STOP
		if BattleManager.pode_receber_comando(c) and not ativo:
			painel.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
			painel.gui_input.connect(func(ev: InputEvent):
				if ev is InputEventMouseButton and ev.pressed \
						and ev.button_index == MOUSE_BUTTON_LEFT:
					BattleManager.selecionar(c))
		paineis_box.add_child(painel)

		var col := VBoxContainer.new()
		col.add_theme_constant_override("separation", 2)
		painel.add_child(col)

		# Topo: nome a esquerda, Elementos da grade a direita.
		#
		# O "Nv 5" que ficava aqui saiu: a linha logo abaixo ja mostra um nivel
		# (o da grade), e dois numeros chamados "nivel" lado a lado so faziam o
		# jogador ler duas vezes para descobrir que eram coisas diferentes.
		# Chrono Cross tambem nao mostra nivel de personagem em batalha.
		var linha_topo := HBoxContainer.new()
		linha_topo.add_theme_constant_override("separation", 6)
		col.add_child(linha_topo)

		var nome := Label.new()
		nome.text = c.display_name
		nome.add_theme_font_size_override("font_size", 18)
		nome.add_theme_color_override("font_color", Color(1, 1, 1))
		nome.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		linha_topo.add_child(nome)

		# Um ponto por Elemento da grade, apagado quando ja foi gasto. Subiu
		# para o topo: no rodape ficava espremido contra a borda e lia como
		# sujeira, e aqui ele acompanha o nome como um estado do personagem.
		var indicadores := HBoxContainer.new()
		indicadores.add_theme_constant_override("separation", 3)
		indicadores.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		linha_topo.add_child(indicadores)
		for nivel_grade in c.niveis_da_grade():
			for skill in c.element_grid[nivel_grade]:
				var ponto := ColorRect.new()
				ponto.custom_minimum_size = Vector2(9, 9)
				ponto.tooltip_text = skill.skill_name
				var cor := SpellFX.cor_de(skill.color)
				ponto.color = cor if c.elemento_disponivel(skill) else cor.darkened(0.68)
				indicadores.add_child(ponto)

		# Bloco de HP: rotulo miudo, numero grande, barra colada embaixo. E o
		# numero que domina o card, como na referencia.
		var linha_hp := HBoxContainer.new()
		linha_hp.add_theme_constant_override("separation", 5)
		col.add_child(linha_hp)
		linha_hp.add_child(_rotulo("HP", Color(0.58, 0.80, 0.86)))

		var hp_val: int = hp_exibido.get(c, c.hp)
		var hp := Label.new()
		hp.text = "%d / %d" % [hp_val, c.max_hp]
		hp.add_theme_font_size_override("font_size", 19)
		hp.add_theme_color_override("font_color", Color(1, 1, 1))
		hp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		hp.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		linha_hp.add_child(hp)

		var barra_hp := StatBar.new()
		barra_hp.custom_minimum_size = Vector2(0, 7)
		barra_hp.configurar(COR_HP)
		barra_hp.set_valor(float(hp_val) / float(c.max_hp))
		col.add_child(barra_hp)

		# Bloco de Stamina, com o mesmo desenho do bloco de HP: rotulo, valor,
		# barra. Entre os dois entra o nivel da grade, que e o outro recurso da
		# rodada. O ritmo repetido e o que faz os tres cards lerem como um so
		# painel em vez de tres listas diferentes.
		var linha_sta := HBoxContainer.new()
		linha_sta.add_theme_constant_override("separation", 5)
		col.add_child(linha_sta)
		linha_sta.add_child(_rotulo("LV", Color(0.52, 0.84, 0.48)))

		var lv_num := Label.new()
		lv_num.text = str(BattleManager.nivel_liberado(c))
		lv_num.add_theme_font_size_override("font_size", 14)
		lv_num.add_theme_color_override("font_color", Color(0.55, 0.95, 0.45))
		linha_sta.add_child(lv_num)

		var barras := GridLevelBars.new()
		barras.custom_minimum_size = Vector2(64, 10)
		barras.definir(BattleManager.nivel_liberado(c))
		barras.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		barras.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		linha_sta.add_child(barras)

		linha_sta.add_child(_rotulo("STA", Color(0.86, 0.76, 0.40)))

		var sta := Label.new()
		sta.text = "%.1f" % maxf(0.0, c.stamina)
		sta.add_theme_font_size_override("font_size", 14)
		sta.add_theme_color_override("font_color", Color(0.96, 0.94, 0.88))
		linha_sta.add_child(sta)

		var barra_sta := StatBar.new()
		barra_sta.custom_minimum_size = Vector2(0, 6)
		barra_sta.configurar(COR_STAMINA, int(Combatant.STAMINA_MAX))
		barra_sta.set_valor(c.stamina_ratio())
		col.add_child(barra_sta)

## Rotulo miudo em maiuscula que abre cada bloco do card (HP, LV, STA). Existe
## como funcao porque sao tres e precisam ser identicos: e a repeticao exata
## deles que amarra o ritmo das linhas.
func _rotulo(t: String, cor: Color) -> Label:
	var l := Label.new()
	l.text = t
	l.add_theme_font_size_override("font_size", 11)
	l.add_theme_color_override("font_color", cor)
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	return l

func _refresh_menu() -> void:
	_limpar(menu_box)
	if caixa_menu:
		caixa_menu.visible = true
	_botoes_menu.clear()
	if not BattleManager.in_battle or animando:
		return

	# Durante a mira o alvo está na arena: a caixa do menu só instrui.
	if mira_ativa:
		var quem := "inimigo" if mira_lado == "inimigo" else "aliado"
		menu_box.add_child(_txt("Escolha o %s" % quem, 15, Color(1, 0.86, 0.35)))
		menu_box.add_child(_txt("← →  mover", 12, Color(0.72, 0.74, 0.80)))
		menu_box.add_child(_txt("Enter  confirmar", 12, Color(0.72, 0.74, 0.80)))
		_opcao("Cancelar", _cancelar)
		_aplicar_foco()
		return

	var atual := BattleManager.selected
	if atual == null:
		menu_box.add_child(_txt("Aguardando Stamina...", 14, Color(0.75, 0.75, 0.8)))
		return

	match menu:
		"forca":
			# O alvo fica fixo no topo: o jogador emenda vários golpes nele
			# sem precisar remirar a cada acerto.
			var nome_alvo := alvo_escolhido.display_name if alvo_escolhido else "—"
			menu_box.add_child(_txt("ALVO: %s" % nome_alvo, 12, Color(1.0, 0.72, 0.40)))
			for tier in AttackTiers.DATA.size():
				var pr := AttackTiers.precisao(tier, atual.hit_bonus) * 100.0
				var custo := AttackTiers.custo_stamina(tier)
				# Custo e chance lado a lado: a decisão de gastar a barra num
				# golpe caro precisa dos dois números à vista.
				var b := _opcao("%-6s Sta %.1f  %.0f%%" % [
					AttackTiers.nome(tier), custo, pr],
					func(): _escolher_tier(tier))
				b.disabled = atual.stamina < custo
			var b_el := _opcao("Elemento", func(): _ir("elemento"))
			b_el.disabled = not BattleManager.pode_receber_comando(atual)
			var b_tr := _opcao("Trocar alvo", _comando_atacar)
			b_tr.disabled = not BattleManager.pode_receber_comando(atual)
			_opcao("Voltar", _cancelar)
		"elemento":
			# A lista em si vive no painel próprio acima da faixa; aqui fica
			# só a saída, para o menu não duplicar a informação.
			menu_box.add_child(_txt("Escolha o Elemento", 13, Color(1.0, 0.90, 0.55)))
			_opcao("Voltar", func(): _ir("raiz"))
		"trocar":
			for r in BattleManager.reserve_party:
				var b := _opcao(r.display_name, func(): _trocar(r))
				b.disabled = not r.is_alive()
			_opcao("Voltar", func(): _ir("raiz"))
		_:
			# Para trocar o personagem em comando, clique no painel dele embaixo.
			var b_atk := _opcao("Atacar", _comando_atacar)
			b_atk.disabled = not BattleManager.pode_receber_comando(atual)
			var b_ele := _opcao("Elemento", func(): _ir("elemento"))
			b_ele.disabled = not BattleManager.pode_receber_comando(atual)
			var b_def := _opcao("Defender", _defender)
			b_def.disabled = not BattleManager.pode_receber_comando(atual)
			_opcao("Trocar", func(): _ir("trocar"))
			var b_fug := _opcao("Fugir", _fugir)
			b_fug.disabled = not BattleManager.pode_receber_comando(atual)

	_aplicar_foco()

## Item de menu com o cursor de losango: some quando o item não está sob o
## foco e reaparece ao passar o mouse, como o marcador vermelho da referência.
func _opcao(texto: String, acao: Callable) -> Button:
	# PanelContainer por fora porque só ele desenha o fundo do item em foco;
	# um HBoxContainer sozinho ignora stylebox.
	var linha := PanelContainer.new()
	# Sem foco o item não desenha nada: o fundo padrão do PanelContainer
	# deixaria cinco retângulos cinzas empilhados no menu.
	linha.add_theme_stylebox_override("panel", StyleBoxEmpty.new())
	var conteudo := HBoxContainer.new()
	conteudo.add_theme_constant_override("separation", 6)
	linha.add_child(conteudo)

	var b := Button.new()
	b.text = texto
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.add_theme_font_size_override("font_size", 15)
	b.flat = true
	b.pressed.connect(acao)
	# O tema padrão do botão reserva margem vertical demais: com 6 linhas o
	# menu estourava a faixa. Aqui a linha fica só com a altura do texto.
	for estado in ["normal", "hover", "pressed", "disabled", "focus"]:
		var vazio := StyleBoxEmpty.new()
		vazio.content_margin_left = 2.0
		vazio.content_margin_right = 2.0
		vazio.content_margin_top = 1.0
		vazio.content_margin_bottom = 1.0
		b.add_theme_stylebox_override(estado, vazio)

	# O cursor ocupa espaço mesmo apagado: esconder com `visible` faria o
	# container reposicionar o botão no hover, e ele fugiria do ponteiro
	# bem na hora do clique.
	var cursor := _cursor_losango()
	cursor.modulate.a = 0.0

	conteudo.add_child(cursor)
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	conteudo.add_child(b)
	menu_box.add_child(linha)

	# Passar o mouse move o foco, para teclado e mouse comandarem o mesmo
	# destaque em vez de brigarem por dois realces diferentes na tela.
	if not b.disabled:
		var meu_idx := _botoes_menu.size()
		b.mouse_entered.connect(func():
			foco_idx = meu_idx
			_aplicar_foco())

	_botoes_menu.append(b)
	b.set_meta("cursor", cursor)
	b.set_meta("linha", linha)
	return b

## Realce do item em foco: fundo próprio, borda clara e o losango aceso.
func _aplicar_foco() -> void:
	if _botoes_menu.is_empty():
		return
	foco_idx = clampi(foco_idx, 0, _botoes_menu.size() - 1)

	for i in _botoes_menu.size():
		var b: Button = _botoes_menu[i]
		if not is_instance_valid(b):
			continue
		var em_foco := i == foco_idx and not b.disabled
		var cursor: Control = b.get_meta("cursor")
		cursor.modulate.a = 1.0 if em_foco else 0.0

		var linha: Control = b.get_meta("linha")
		if em_foco:
			var sb := StyleBoxFlat.new()
			sb.bg_color = Color(0.24, 0.30, 0.44, 0.95)
			sb.border_color = Color(1.0, 0.90, 0.55)
			sb.set_border_width_all(1)
			sb.set_corner_radius_all(2)
			sb.content_margin_left = 3.0
			sb.content_margin_right = 3.0
			linha.add_theme_stylebox_override("panel", sb)
			b.add_theme_color_override("font_color", Color(1, 1, 1))
		else:
			linha.add_theme_stylebox_override("panel", StyleBoxEmpty.new())
			b.remove_theme_color_override("font_color")

## Move o foco pulando itens desabilitados.
func _mover_foco(passo: int) -> void:
	if _botoes_menu.is_empty():
		return
	var n := _botoes_menu.size()
	for _t in n:
		foco_idx = wrapi(foco_idx + passo, 0, n)
		var b: Button = _botoes_menu[foco_idx]
		if is_instance_valid(b) and not b.disabled:
			break
	_aplicar_foco()

func _acionar_foco() -> void:
	if foco_idx < 0 or foco_idx >= _botoes_menu.size():
		return
	var b: Button = _botoes_menu[foco_idx]
	if is_instance_valid(b) and not b.disabled:
		b.emit_signal("pressed")

func _cursor_losango() -> Control:
	var c := Control.new()
	c.custom_minimum_size = Vector2(14, 14)
	c.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	c.draw.connect(func():
		var pts := PackedVector2Array([
			Vector2(2, 7), Vector2(7, 2), Vector2(12, 7), Vector2(7, 12)])
		c.draw_colored_polygon(pts, Color(0.90, 0.20, 0.22)))
	return c

func _txt(t: String, tam: int, cor: Color) -> Label:
	var l := Label.new()
	l.text = t
	l.add_theme_font_size_override("font_size", tam)
	l.add_theme_color_override("font_color", cor)
	return l

# ----------------------------------------------------------------- interação

func _ir(destino: String) -> void:
	menu = destino
	foco_idx = 0
	_titulo(destino.capitalize() if destino != "raiz" else "")
	_refresh_menu()
	# O painel de Elementos vive fora do menu_box, então precisa ser
	# atualizado junto com a troca de estado.
	_refresh_painel_elementos()

func _titulo(t: String) -> void:
	label_titulo.text = t
	label_titulo.modulate.a = 1.0
	if t != "":
		var tw := create_tween()
		tw.tween_interval(1.0)
		tw.tween_property(label_titulo, "modulate:a", 0.0, 0.5)

func _cancelar() -> void:
	_encerrar_mira()
	elemento_pendente = null
	alvo_escolhido = null
	acao_pendente = ""
	menu = "raiz"
	foco_idx = 0
	_refresh_ui()

# --- mira na arena -----------------------------------------------------------

## "Atacar" agora não abre lista: acende o cursor sobre o primeiro inimigo.
func _comando_atacar() -> void:
	acao_pendente = "ataque"
	elemento_pendente = null
	_titulo("Atacar")
	_iniciar_mira("inimigo")

func _iniciar_mira(lado: String) -> void:
	mira_lado = lado
	mira_lista.clear()
	var fonte := BattleManager.enemies if lado == "inimigo" else BattleManager.active_party
	for c in fonte:
		if c.is_alive():
			mira_lista.append(c)
	if mira_lista.is_empty():
		_cancelar()
		return

	mira_ativa = true
	mira_idx = 0
	# A mira assume o controle da camera; ao sair, o enquadramento ocioso
	# precisa ser recalculado do zero.
	_enquadre = ""

	if cursor_arena == null:
		cursor_arena = TargetCursor3D.new()
		add_child(cursor_arena)
	_atualizar_cursor()
	_refresh_menu()

func _encerrar_mira() -> void:
	mira_ativa = false
	mira_lista.clear()
	if cursor_arena:
		cursor_arena.visible = false
	_enquadre = ""

func _atualizar_cursor() -> void:
	if not mira_ativa or cursor_arena == null:
		return
	mira_idx = wrapi(mira_idx, 0, mira_lista.size())
	var alvo: Combatant = mira_lista[mira_idx]
	var ator := _ator(alvo)
	_refresh_destaque()
	# O cursor fica logo acima da cabeça; os inimigos são mais baixos que os
	# personagens, então a folga muda conforme o tipo.
	cursor_arena.mirar(ator, 2.15 if not alvo.is_enemy else 1.45)

	# A câmera acompanha a mira: desloca o suficiente para o alvo escolhido
	# ficar claramente visível ao lado de quem vai agir.
	if cam:
		cam.camera_focar_alvo(_ator(BattleManager.selected), ator)

func _mover_mira(passo: int) -> void:
	if not mira_ativa:
		return
	mira_idx = wrapi(mira_idx + passo, 0, mira_lista.size())
	_atualizar_cursor()

## Confirma o alvo sob o cursor. Ataque segue para a escolha de força;
## Elemento executa direto.
func _confirmar_mira() -> void:
	if not mira_ativa or mira_lista.is_empty():
		return
	alvo_escolhido = mira_lista[mira_idx]
	_encerrar_mira()

	if acao_pendente == "ataque":
		menu = "forca"
		_refresh_ui()
	elif acao_pendente == "elemento" and elemento_pendente:
		BattleManager.usar_elemento(elemento_pendente, alvo_escolhido)
		_cancelar()

## Clique direto no modelo dentro da arena.
func _on_ator_clicado(ator: BattleActor3D) -> void:
	if not mira_ativa:
		return
	var idx := mira_lista.find(ator.combatente)
	if idx == -1:
		return
	mira_idx = idx
	_atualizar_cursor()
	_confirmar_mira()

func _unhandled_input(evento: InputEvent) -> void:
	if animando or not BattleManager.in_battle:
		return
	if not (evento is InputEventKey and evento.pressed and not evento.echo):
		return

	# Mirando: as setas horizontais percorrem os alvos na arena.
	if mira_ativa:
		match evento.keycode:
			KEY_LEFT, KEY_A:
				_mover_mira(-1)
				get_viewport().set_input_as_handled()
			KEY_RIGHT, KEY_D:
				_mover_mira(1)
				get_viewport().set_input_as_handled()
			KEY_ENTER, KEY_KP_ENTER, KEY_SPACE:
				_confirmar_mira()
				get_viewport().set_input_as_handled()
			KEY_ESCAPE:
				_cancelar()
				get_viewport().set_input_as_handled()
		return

	# Fora da mira: as setas verticais percorrem os comandos do menu.
	match evento.keycode:
		KEY_UP, KEY_W:
			_mover_foco(-1)
			get_viewport().set_input_as_handled()
		KEY_DOWN, KEY_S:
			_mover_foco(1)
			get_viewport().set_input_as_handled()
		KEY_ENTER, KEY_KP_ENTER, KEY_SPACE:
			_acionar_foco()
			get_viewport().set_input_as_handled()
		KEY_ESCAPE:
			if menu != "raiz":
				_cancelar()
				get_viewport().set_input_as_handled()

# --- ações -------------------------------------------------------------------

## Golpe físico não fecha a janela de comando: se o personagem ainda tem
## Stamina e o alvo continua de pé, o menu de força reabre no mesmo alvo para
## o jogador emendar o próximo golpe.
func _escolher_tier(tier: int) -> void:
	if alvo_escolhido == null or not alvo_escolhido.is_alive():
		_cancelar()
		return

	_titulo(AttackTiers.nome(tier))
	var ator_antes := BattleManager.selected
	BattleManager.atacar(tier, alvo_escolhido)

	# Decidir antes da fila drenar mostraria o menu por baixo da animação e
	# leria Stamina/HP de um estado que ainda vai mudar.
	while animando:
		await get_tree().process_frame

	# `pode_receber_comando` e não `can_act`: quem caiu abaixo de 1.0 durante o
	# combo teve a janela fechada, mesmo que a interrupção inimiga tenha
	# devolvido Stamina no meio do caminho.
	if BattleManager.in_battle \
			and ator_antes != null \
			and BattleManager.pode_receber_comando(ator_antes) \
			and alvo_escolhido != null \
			and alvo_escolhido.is_alive() \
			and BattleManager.selected == ator_antes:
		menu = "forca"
		foco_idx = 0
		_refresh_ui()
		return

	_cancelar()

func _escolher_elemento(skill: SkillData) -> void:
	elemento_pendente = skill
	acao_pendente = "elemento"
	_titulo(skill.skill_name)
	match skill.target_type:
		"single_enemy":
			_iniciar_mira("inimigo")
		"single_ally":
			_iniciar_mira("aliado")
		_:
			BattleManager.usar_elemento(skill)
			_cancelar()

func _defender() -> void:
	BattleManager.defender()
	_cancelar()

func _fugir() -> void:
	BattleManager.fugir()
	_cancelar()

func _trocar(incoming: Combatant) -> void:
	var slot := BattleManager.active_party.find(BattleManager.selected)
	if slot == -1:
		slot = 0
	var saindo: Combatant = BattleManager.active_party[slot]
	if BattleManager.swap_character(slot, incoming):
		_trocar_ator(saindo, incoming, slot)
	_cancelar()

## Troca os modelos em campo: quem sai afunda, quem entra desce do alto.
func _trocar_ator(saindo: Combatant, entrando: Combatant, slot: int) -> void:
	var pos: Vector3 = POS_GRUPO[slot]
	var ator_saindo: BattleActor3D = _ator(saindo)
	if ator_saindo:
		var t := ator_saindo.create_tween()
		t.tween_property(ator_saindo, "position:y", -2.5, 0.30).set_ease(Tween.EASE_IN)
		t.tween_callback(ator_saindo.queue_free)
		atores.erase(saindo)

	_criar_ator(entrando, pos + Vector3(0, 4.0, 0), 0.0)
	hp_exibido[entrando] = entrando.hp
	var novo: BattleActor3D = _ator(entrando)
	novo.posicao_base = pos
	var t2 := novo.create_tween()
	t2.set_trans(Tween.TRANS_BOUNCE)
	t2.tween_property(novo, "position", pos, 0.45).set_ease(Tween.EASE_OUT)

const LOG_MAX_LINHAS := 4

var _log_linhas: Array[String] = []

## O log guarda só as últimas mensagens: uma janelinha do que acabou de
## acontecer, sem virar um paredão de texto ao lado da arena.
func _on_log_message(text: String) -> void:
	_log_linhas.append(text)
	while _log_linhas.size() > LOG_MAX_LINHAS:
		_log_linhas.pop_front()

	log_label.clear()
	for i in _log_linhas.size():
		# As mais antigas desbotam, deixando a última em evidência.
		# Queda mais forte que antes: a ultima mensagem precisa se destacar de
		# relance, e com o piso em 0.40 as quatro liam com o mesmo peso.
		var alfa := 0.26 + 0.74 * (float(i + 1) / float(_log_linhas.size()))
		log_label.push_color(Color(0.90, 0.92, 0.97, alfa))
		log_label.add_text(_log_linhas[i] + "\n")
		log_label.pop()

func _on_battle_ended(victory: bool) -> void:
	_encerrar_mira()
	menu = "raiz"
	await get_tree().create_timer(0.6).timeout
	_limpar(menu_box)
	menu_box.add_child(_txt("VITÓRIA!" if victory else "DERROTA", 26,
		Color(1, 0.9, 0.4) if victory else Color(0.9, 0.4, 0.4)))
