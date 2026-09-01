extends Control

## Layout de batalha no arranjo do Chrono Cross:
##   - campo de inimigos ocupando a parte de cima
##   - Efeito de Campo (3 slots de cor) no canto superior esquerdo
##   - painéis do grupo embaixo à esquerda: retrato, HP e barra de Stamina
##   - janela de comandos embaixo à direita: Atacar (Fraco/Forte/Feroz),
##     Elemento (grade por nível), Defender e Trocar
##   - log de batalha na faixa inferior
##
## A arte é placeholder gerada por código (ver CharacterPortrait.gd).

const CHARACTER_DIR := "res://data/characters/"
const ACTIVE_NAMES := ["Ronin", "Gabideus", "Kobbin"]
const BATTLE_LEVEL := 5

const COR_FUNDO := Color(0.09, 0.11, 0.16)
const COR_PAINEL := Color(0.13, 0.16, 0.24, 0.95)
const COR_PAINEL_ATIVO := Color(0.22, 0.30, 0.45, 0.98)
const COR_BORDA := Color(0.55, 0.65, 0.85, 0.7)
const COR_HP := Color(0.35, 0.80, 0.45)
const COR_STAMINA := Color(0.95, 0.80, 0.30)

var all_skills: Dictionary = {}
var all_characters: Dictionary = {}

# Nós de UI
var campo_inimigos: HBoxContainer
var painel_grupo: VBoxContainer
var painel_comandos: VBoxContainer
var caixa_field: HBoxContainer
var label_field: Label
var log_label: RichTextLabel
var label_status: Label

# Estado da interface
var menu: String = "raiz"          # "raiz" | "atacar" | "elemento" | "trocar"
var tier_pendente: int = -1
var elemento_pendente: SkillData = null
var aguardando_alvo: String = ""   # "" | "inimigo" | "aliado"

func _ready() -> void:
	all_skills = SkillDatabase.build_all()
	_load_all_characters()
	_build_ui()

	BattleManager.log_message.connect(_on_log_message)
	BattleManager.state_changed.connect(_refresh)
	BattleManager.battle_ended.connect(_on_battle_ended)

	_start_battle()

func _load_all_characters() -> void:
	var dir := DirAccess.open(CHARACTER_DIR)
	if dir == null:
		return
	dir.list_dir_begin()
	var file_name := dir.get_next()
	while file_name != "":
		if file_name.ends_with(".tres"):
			var data: CharacterData = load(CHARACTER_DIR + file_name)
			all_characters[data.character_name] = data
		file_name = dir.get_next()
	dir.list_dir_end()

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
		Combatant.from_enemy(load("res://data/enemies/Trapaceiro_das_Sombras.tres"), BATTLE_LEVEL),
	]

	BattleManager.setup_battle(active, reserve, enemy_list)
	_refresh()

# ---------------------------------------------------------------- construção

func _build_ui() -> void:
	var fundo := ColorRect.new()
	fundo.color = COR_FUNDO
	fundo.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(fundo)

	var raiz := VBoxContainer.new()
	raiz.set_anchors_preset(Control.PRESET_FULL_RECT)
	raiz.add_theme_constant_override("separation", 6)
	add_child(raiz)

	# --- faixa superior: Efeito de Campo + status
	var topo := HBoxContainer.new()
	topo.add_theme_constant_override("separation", 12)
	topo.custom_minimum_size = Vector2(0, 34)
	raiz.add_child(topo)

	var margem_topo := Control.new()
	margem_topo.custom_minimum_size = Vector2(10, 0)
	topo.add_child(margem_topo)

	caixa_field = HBoxContainer.new()
	caixa_field.add_theme_constant_override("separation", 4)
	topo.add_child(caixa_field)
	for i in FieldEffect.SLOTS:
		var slot := ColorRect.new()
		slot.custom_minimum_size = Vector2(22, 22)
		slot.color = Color(0.2, 0.2, 0.25)
		caixa_field.add_child(slot)

	label_field = Label.new()
	label_field.text = "Campo neutro"
	label_field.add_theme_font_size_override("font_size", 13)
	topo.add_child(label_field)

	label_status = Label.new()
	label_status.text = ""
	label_status.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	label_status.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	label_status.add_theme_font_size_override("font_size", 13)
	topo.add_child(label_status)

	var margem_topo2 := Control.new()
	margem_topo2.custom_minimum_size = Vector2(10, 0)
	topo.add_child(margem_topo2)

	# --- campo de batalha: inimigos
	var area_campo := PanelContainer.new()
	area_campo.size_flags_vertical = Control.SIZE_EXPAND_FILL
	area_campo.add_theme_stylebox_override("panel", _stylebox(Color(0.11, 0.14, 0.20), COR_BORDA))
	raiz.add_child(area_campo)

	var centro := CenterContainer.new()
	area_campo.add_child(centro)

	campo_inimigos = HBoxContainer.new()
	campo_inimigos.add_theme_constant_override("separation", 28)
	centro.add_child(campo_inimigos)

	# --- faixa inferior: grupo (esq.) + comandos (dir.)
	var base := HBoxContainer.new()
	base.add_theme_constant_override("separation", 8)
	base.custom_minimum_size = Vector2(0, 250)
	raiz.add_child(base)

	painel_grupo = VBoxContainer.new()
	painel_grupo.add_theme_constant_override("separation", 6)
	painel_grupo.custom_minimum_size = Vector2(430, 0)
	base.add_child(painel_grupo)

	var col_dir := VBoxContainer.new()
	col_dir.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	col_dir.add_theme_constant_override("separation", 6)
	base.add_child(col_dir)

	var caixa_cmd := PanelContainer.new()
	caixa_cmd.add_theme_stylebox_override("panel", _stylebox(COR_PAINEL, COR_BORDA))
	caixa_cmd.custom_minimum_size = Vector2(0, 140)
	col_dir.add_child(caixa_cmd)

	painel_comandos = VBoxContainer.new()
	painel_comandos.add_theme_constant_override("separation", 4)
	caixa_cmd.add_child(painel_comandos)

	var caixa_log := PanelContainer.new()
	caixa_log.add_theme_stylebox_override("panel", _stylebox(Color(0.08, 0.10, 0.15), COR_BORDA))
	caixa_log.size_flags_vertical = Control.SIZE_EXPAND_FILL
	col_dir.add_child(caixa_log)

	log_label = RichTextLabel.new()
	log_label.scroll_following = true
	log_label.add_theme_font_size_override("normal_font_size", 12)
	caixa_log.add_child(log_label)

func _stylebox(fundo: Color, borda: Color) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = fundo
	sb.border_color = borda
	sb.set_border_width_all(1)
	sb.set_corner_radius_all(4)
	sb.set_content_margin_all(8)
	return sb

## queue_free() só remove no fim do frame; remove_child tira na hora e evita
## que os nós antigos ainda contem no layout ao reconstruir o painel.
func _clear(container: Node) -> void:
	for c in container.get_children():
		container.remove_child(c)
		c.queue_free()

# ---------------------------------------------------------------- atualização

func _refresh() -> void:
	_refresh_field()
	_refresh_inimigos()
	_refresh_grupo()
	_refresh_comandos()

	var atual := BattleManager.selected
	if atual:
		label_status.text = "Comandando: %s   •   Stamina %.1f" % [atual.display_name, atual.stamina]
	else:
		label_status.text = ""

func _refresh_field() -> void:
	var slots := BattleManager.field.slots
	for i in caixa_field.get_child_count():
		var rect := caixa_field.get_child(i) as ColorRect
		if i < slots.size():
			rect.color = FieldEffect.COLORS[slots[i]]["cor"]
		else:
			rect.color = Color(0.2, 0.2, 0.25)
	label_field.text = BattleManager.field.describe()

func _refresh_inimigos() -> void:
	_clear(campo_inimigos)
	for e in BattleManager.enemies:
		var col := VBoxContainer.new()
		col.add_theme_constant_override("separation", 4)
		col.alignment = BoxContainer.ALIGNMENT_CENTER

		var forma := ColorRect.new()
		forma.custom_minimum_size = Vector2(84, 84)
		forma.color = Color(0.45, 0.55, 0.40) if e.is_alive() else Color(0.22, 0.22, 0.25)
		col.add_child(forma)

		var nome := Label.new()
		nome.text = e.display_name
		nome.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		nome.add_theme_font_size_override("font_size", 12)
		col.add_child(nome)

		var barra := StatBar.new()
		barra.custom_minimum_size = Vector2(90, 8)
		barra.configurar(Color(0.85, 0.35, 0.35))
		barra.set_valor(e.hp_ratio())
		col.add_child(barra)

		var hp := Label.new()
		hp.text = "%d/%d" % [e.hp, e.max_hp]
		hp.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		hp.add_theme_font_size_override("font_size", 11)
		col.add_child(hp)

		if aguardando_alvo == "inimigo" and e.is_alive():
			var b := Button.new()
			b.text = "Alvo"
			b.pressed.connect(_on_alvo_inimigo.bind(e))
			col.add_child(b)

		campo_inimigos.add_child(col)

func _refresh_grupo() -> void:
	_clear(painel_grupo)
	for i in BattleManager.active_party.size():
		var c: Combatant = BattleManager.active_party[i]
		var ativo := c == BattleManager.selected

		var painel := PanelContainer.new()
		painel.add_theme_stylebox_override("panel",
			_stylebox(COR_PAINEL_ATIVO if ativo else COR_PAINEL, COR_BORDA))
		painel_grupo.add_child(painel)

		var linha := HBoxContainer.new()
		linha.add_theme_constant_override("separation", 8)
		painel.add_child(linha)

		var retrato := CharacterPortrait.new()
		retrato.custom_minimum_size = Vector2(56, 64)
		retrato.setup(c.display_name, c.character_data.role_name if c.character_data else "")
		retrato.set_esmaecido(not c.is_alive())
		linha.add_child(retrato)

		var col := VBoxContainer.new()
		col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		col.add_theme_constant_override("separation", 2)
		linha.add_child(col)

		var nome := Label.new()
		nome.text = "%s   Nv %d" % [c.display_name, c.level]
		nome.add_theme_font_size_override("font_size", 13)
		col.add_child(nome)

		var hp_barra := StatBar.new()
		hp_barra.custom_minimum_size = Vector2(0, 9)
		hp_barra.configurar(COR_HP)
		hp_barra.set_valor(c.hp_ratio())
		col.add_child(hp_barra)

		var hp_txt := Label.new()
		hp_txt.text = "HP %d/%d" % [c.hp, c.max_hp]
		hp_txt.add_theme_font_size_override("font_size", 11)
		col.add_child(hp_txt)

		var st_barra := StatBar.new()
		st_barra.custom_minimum_size = Vector2(0, 9)
		st_barra.configurar(COR_STAMINA, int(Combatant.STAMINA_MAX))
		st_barra.set_valor(c.stamina_ratio())
		col.add_child(st_barra)

		var st_txt := Label.new()
		st_txt.text = "Stamina %.1f   •   Grade nível %d" % [
			maxf(0.0, c.stamina), BattleManager.nivel_liberado(c)]
		st_txt.add_theme_font_size_override("font_size", 11)
		col.add_child(st_txt)

		var botoes := VBoxContainer.new()
		linha.add_child(botoes)

		if aguardando_alvo == "aliado" and c.is_alive():
			var alvo_btn := Button.new()
			alvo_btn.text = "Alvo"
			alvo_btn.pressed.connect(_on_alvo_aliado.bind(c))
			botoes.add_child(alvo_btn)
		elif not ativo and c.can_act() and aguardando_alvo == "":
			var sel := Button.new()
			sel.text = "Comandar"
			sel.pressed.connect(func(): BattleManager.selecionar(c))
			botoes.add_child(sel)

func _refresh_comandos() -> void:
	_clear(painel_comandos)

	if not BattleManager.in_battle:
		return

	if aguardando_alvo != "":
		var aviso := Label.new()
		aviso.text = "Escolha o alvo." if aguardando_alvo == "inimigo" else "Escolha o aliado."
		painel_comandos.add_child(aviso)
		painel_comandos.add_child(_botao("Cancelar", _cancelar))
		return

	var atual := BattleManager.selected
	if atual == null:
		painel_comandos.add_child(_texto("Ninguém tem Stamina para agir..."))
		return

	match menu:
		"atacar":
			painel_comandos.add_child(_texto("Ataque — precisão sobe a cada acerto"))
			for tier in AttackTiers.DATA.size():
				var custo := AttackTiers.custo_stamina(tier)
				var precisao := AttackTiers.precisao(tier, atual.hit_bonus) * 100.0
				var b := _botao("%s   (%.0f Stamina, %.0f%%)" % [
					AttackTiers.nome(tier), custo, precisao],
					func(): _escolher_tier(tier))
				b.disabled = atual.stamina < 1.0
				painel_comandos.add_child(b)
			painel_comandos.add_child(_botao("Voltar", func(): _ir_para("raiz")))

		"elemento":
			painel_comandos.add_child(_texto("Grade de Elementos — liberado até o nível %d"
				% BattleManager.nivel_liberado(atual)))
			var niveis := atual.niveis_da_grade()
			if niveis.is_empty():
				painel_comandos.add_child(_texto("(sem Elementos equipados)"))
			for nivel in niveis:
				for skill in atual.element_grid[nivel]:
					var usado := not atual.elemento_disponivel(skill)
					var travado: bool = skill.element_level > BattleManager.nivel_liberado(atual)
					var rotulo := "Nv%d  %s  [%s]" % [
						skill.element_level, skill.skill_name,
						FieldEffect.COLORS[skill.color]["nome"]]
					if usado:
						rotulo += "  — usado"
					var b := _botao(rotulo, func(): _escolher_elemento(skill))
					b.disabled = usado or travado or atual.stamina < 1.0
					painel_comandos.add_child(b)
			painel_comandos.add_child(_botao("Voltar", func(): _ir_para("raiz")))

		"trocar":
			painel_comandos.add_child(_texto("Trocar — não custa Stamina"))
			var grade := GridContainer.new()
			grade.columns = 3
			painel_comandos.add_child(grade)
			for r in BattleManager.reserve_party:
				var b := _botao("%s (HP %d)" % [r.display_name, r.hp], func(): _trocar_por(r))
				b.disabled = not r.is_alive()
				grade.add_child(b)
			painel_comandos.add_child(_botao("Voltar", func(): _ir_para("raiz")))

		_:
			var linha := HBoxContainer.new()
			linha.add_theme_constant_override("separation", 6)
			painel_comandos.add_child(linha)
			var b_atk := _botao("Atacar", func(): _ir_para("atacar"))
			b_atk.disabled = not atual.can_act()
			linha.add_child(b_atk)
			var b_ele := _botao("Elemento", func(): _ir_para("elemento"))
			b_ele.disabled = not atual.can_act()
			linha.add_child(b_ele)
			var b_def := _botao("Defender", _defender)
			b_def.disabled = not atual.can_act()
			linha.add_child(b_def)
			linha.add_child(_botao("Trocar", func(): _ir_para("trocar")))

func _botao(texto: String, acao: Callable) -> Button:
	var b := Button.new()
	b.text = texto
	b.add_theme_font_size_override("font_size", 13)
	b.pressed.connect(acao)
	return b

func _texto(t: String) -> Label:
	var l := Label.new()
	l.text = t
	l.add_theme_font_size_override("font_size", 12)
	return l

# ---------------------------------------------------------------- interações

func _ir_para(destino: String) -> void:
	menu = destino
	_refresh_comandos()

func _cancelar() -> void:
	aguardando_alvo = ""
	tier_pendente = -1
	elemento_pendente = null
	menu = "raiz"
	_refresh()

func _escolher_tier(tier: int) -> void:
	tier_pendente = tier
	elemento_pendente = null
	aguardando_alvo = "inimigo"
	_refresh()

func _escolher_elemento(skill: SkillData) -> void:
	elemento_pendente = skill
	tier_pendente = -1
	match skill.target_type:
		"single_enemy":
			aguardando_alvo = "inimigo"
			_refresh()
		"single_ally":
			aguardando_alvo = "aliado"
			_refresh()
		_:
			BattleManager.usar_elemento(skill)
			_cancelar()

func _on_alvo_inimigo(alvo: Combatant) -> void:
	if tier_pendente >= 0:
		BattleManager.atacar(tier_pendente, alvo)
	elif elemento_pendente:
		BattleManager.usar_elemento(elemento_pendente, alvo)
	_cancelar()

func _on_alvo_aliado(alvo: Combatant) -> void:
	if elemento_pendente:
		BattleManager.usar_elemento(elemento_pendente, alvo)
	_cancelar()

func _defender() -> void:
	BattleManager.defender()
	_cancelar()

func _trocar_por(incoming: Combatant) -> void:
	var slot := BattleManager.active_party.find(BattleManager.selected)
	if slot == -1:
		slot = 0
	BattleManager.swap_character(slot, incoming)
	_cancelar()

func _on_log_message(text: String) -> void:
	log_label.append_text(text + "\n")

func _on_battle_ended(victory: bool) -> void:
	aguardando_alvo = ""
	menu = "raiz"
	_clear(painel_comandos)
	var l := Label.new()
	l.text = "VITÓRIA!" if victory else "DERROTA"
	l.add_theme_font_size_override("font_size", 24)
	painel_comandos.add_child(l)
