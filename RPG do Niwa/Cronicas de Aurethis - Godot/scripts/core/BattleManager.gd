extends Node

## Autoload. Combate no modelo Chrono Cross:
## - Não há ordem de turno fixa. Quem tem Stamina >= 1 pode agir.
## - Cada ação custa Stamina; quem age devolve Stamina para os outros.
## - Ataque em três níveis (Fraco/Forte/Feroz): acertar sobe a precisão
##   dos golpes seguintes e libera níveis da grade de Elementos.
## - Elementos substituem MP: cada um se esgota ao ser usado na batalha.
## - Efeito de Campo: as 3 últimas cores usadas alteram o poder elemental.
##
## A troca livre de personagem do GDD (seção 5) foi mantida e não custa Stamina.

signal log_message(text: String)
signal state_changed()
signal battle_ended(victory: bool)

## Emitido a cada ação para a cena 3D animar. A cena enfileira e toca em ordem,
## porque a resolução das regras aqui é síncrona e pode disparar várias ações
## seguidas (o grupo age, depois cada inimigo).
##   tipo: "ataque" | "elemento" | "cura" | "defesa" | "morte"
signal acao_visual(ator: Combatant, alvos: Array, tipo: String, tier: int, cor: String)

const MAX_ACTIVE := 3

## Fração da Stamina gasta que retorna para os outros combatentes.
const DEVOLUCAO_STAMINA := 0.5

## Chance de um inimigo cortar o combo entre dois golpes físicos.
const CHANCE_INTERRUPCAO_INIMIGA := 0.25

var active_party: Array[Combatant] = []
var reserve_party: Array[Combatant] = []
var enemies: Array[Combatant] = []

var field := FieldEffect.new()
var in_battle := false

## Personagem que o jogador está comandando agora.
var selected: Combatant = null

## Quem já encerrou a janela de ação do ciclo atual.
## Cair abaixo de 1.0 de Stamina fecha a janela em definitivo: recuperar
## Stamina depois NÃO devolve o comando na hora, senão o mesmo personagem
## roubaria a vez de volta toda vez que um aliado ou inimigo agisse.
var action_window_spent: Dictionary = {}

func setup_battle(active: Array[Combatant], reserve: Array[Combatant], enemy_list: Array[Combatant]) -> void:
	active_party = active
	reserve_party = reserve
	enemies = enemy_list
	field.clear()
	in_battle = true

	action_window_spent.clear()
	for c in active_party + reserve_party + enemies:
		c.reset_para_nova_batalha()

	selected = _primeiro_que_pode_agir()
	log_message.emit("A batalha começou! %d inimigo(s) surgiram." % enemies.size())
	state_changed.emit()

## Pode receber comando agora? Não basta ter Stamina: a janela de ação do
## ciclo atual precisa estar aberta.
func pode_receber_comando(c: Combatant) -> bool:
	return c != null and c.is_alive() and c.stamina >= 1.0 \
		and not action_window_spent.get(c.display_name, false)

## Fecha a janela de quem acabou de sair do ritmo.
func _marcar_janela_gasta(c: Combatant) -> void:
	if c != null and not action_window_spent.get(c.display_name, false):
		action_window_spent[c.display_name] = true

## Novo ciclo: todas as janelas reabrem. Só quem tiver Stamina volta a agir.
func _iniciar_novo_ciclo() -> void:
	action_window_spent.clear()

## Próximo apto na ordem da party, começando DEPOIS de quem está no comando.
## Assim o comando circula entre os três em vez de voltar sempre ao primeiro.
func _primeiro_que_pode_agir() -> Combatant:
	var n := active_party.size()
	if n == 0:
		return null
	var inicio := active_party.find(selected)
	for i in n:
		var c: Combatant = active_party[(inicio + 1 + i) % n] if inicio != -1 else active_party[i]
		if pode_receber_comando(c):
			return c
	return null

## Passa o comando adiante avisando no log quem ficou sem Stamina e quem assumiu.
func _passar_comando() -> void:
	var anterior := selected
	var proximo := _primeiro_que_pode_agir()

	if anterior != null and anterior != proximo and anterior.is_alive() \
			and anterior.stamina < 1.0:
		log_message.emit("%s ficou sem Stamina." % anterior.display_name)

	selected = proximo
	if proximo != null and proximo != anterior:
		log_message.emit("%s assume o comando." % proximo.display_name)

## Nível da grade que este combatente consegue conjurar agora. É a carga
## elemental dele — mantido como função porque a interface toda chama por aqui.
func nivel_liberado(c: Combatant) -> int:
	return c.element_power if c != null else Combatant.ELEMENT_POWER_MIN

func selecionar(c: Combatant) -> void:
	if c != null and active_party.has(c) and pode_receber_comando(c):
		selected = c
		state_changed.emit()

## Devolve Stamina a todos, menos a quem acabou de agir.
func _devolver_stamina(quem_agiu: Combatant, custo: float) -> void:
	var ganho := custo * DEVOLUCAO_STAMINA
	for c in active_party + enemies:
		if c != quem_agiu and c.is_alive():
			c.recover_stamina(ganho)

func atacar(tier: int, target: Combatant) -> bool:
	var actor := selected
	if actor == null or not actor.can_act() or target == null or not target.is_alive():
		return false

	var custo := AttackTiers.custo_stamina(tier)
	var acertou := randf() < AttackTiers.precisao(tier, actor.hit_bonus)

	actor.spend_stamina(custo)

	acao_visual.emit(actor, [target], "ataque", tier, "")

	if acertou:
		var dmg := StatFormulas.physical_damage(actor.atk, target.def, AttackTiers.poder(tier))
		target.take_damage(dmg)
		actor.hit_bonus += 1
		# Acertar carrega o Elemento: é o único jeito de subir a grade.
		actor.ganhar_element_power(AttackTiers.ganho_elemento(tier))
		log_message.emit("%s — %s em %s: %d de dano. (carga %d/%d)" % [
			actor.display_name, AttackTiers.nome(tier), target.display_name, dmg,
			actor.element_power, Combatant.ELEMENT_POWER_MAX])
	else:
		log_message.emit("%s — %s errou o golpe em %s." % [
			actor.display_name, AttackTiers.nome(tier), target.display_name])

	# A janela fecha AQUI, antes de qualquer devolução de Stamina. Se a marca
	# viesse depois, a interrupção inimiga devolveria Stamina ao ator e ele
	# apareceria apto de novo, reabrindo uma janela que já tinha acabado.
	if actor.stamina < 1.0:
		_marcar_janela_gasta(actor)

	_devolver_stamina(actor, custo)

	# O golpe físico NÃO passa a vez automaticamente: enquanto a janela estiver
	# aberta e o alvo estiver de pé, o personagem segue encadeando. O inimigo
	# só entra por interrupção, com chance.
	if _check_battle_end():
		return true

	if pode_receber_comando(actor) and target.is_alive():
		if _deve_interromper_combo():
			var interruptor := _inimigo_interruptor()
			if interruptor != null:
				_turno_dos_inimigos(interruptor)
				if _check_battle_end():
					return true

		if pode_receber_comando(actor) and target.is_alive():
			selected = actor
			state_changed.emit()
			return true

	# Combo encerrado: sem Stamina, alvo caído ou o próprio ator derrubado.
	_depois_da_acao()
	return true

## Entre um golpe e outro, um inimigo apto pode cortar o ritmo do combo.
func _deve_interromper_combo() -> bool:
	var candidatos := enemies.filter(func(e): return e.is_alive() and e.can_act())
	if candidatos.is_empty():
		return false
	return randf() < CHANCE_INTERRUPCAO_INIMIGA

## Quem interrompe é o inimigo apto com mais Stamina acumulada.
func _inimigo_interruptor() -> Combatant:
	var candidatos := enemies.filter(func(e): return e.is_alive() and e.can_act())
	if candidatos.is_empty():
		return null
	var escolhido: Combatant = candidatos[0]
	for e in candidatos:
		if e.stamina > escolhido.stamina:
			escolhido = e
	return escolhido

## Conjurar tem TRÊS portões: Stamina para agir, o Elemento ainda não gasto e
## carga elemental suficiente para o nível dele. O custo de Stamina é alto de
## propósito — quem conjura sai do ritmo por um bom tempo, e a Stamina pode
## ficar negativa, que é como este sistema representa "vai demorar a voltar".
func usar_elemento(skill: SkillData, target: Combatant = null) -> bool:
	var actor := selected
	if actor == null or not actor.can_act():
		return false
	if not actor.elemento_disponivel(skill):
		log_message.emit("%s já usou %s nesta batalha." % [actor.display_name, skill.skill_name])
		return false
	if skill.element_level > actor.element_power:
		log_message.emit("%s não tem carga para o nível %d (carga %d)." % [
			actor.display_name, skill.element_level, actor.element_power])
		return false

	actor.consumir_elemento(skill)
	actor.spend_stamina(skill.stamina_cost)
	# Conjurar descarrega o Elemento na medida do nível usado: uma assinatura
	# de nível 4 devolve o personagem ao começo da grade, um Elemento básico
	# quase não pesa. É isso que faz valer a pena encadear golpes antes.
	actor.gastar_element_power(skill.element_level)

	var mult := field.power_multiplier(skill.color)
	var affected: Array[Combatant] = []
	match skill.target_type:
		"single_enemy":
			if target:
				affected.append(target)
		"all_enemies":
			affected.assign(enemies.filter(func(e): return e.is_alive()))
		"single_ally":
			affected.append(target if target else actor)
		"all_allies":
			affected.assign(active_party.filter(func(a): return a.is_alive()))
		"self":
			affected.append(actor)

	var tipo_visual := "cura" if skill.heal_power > 0.0 else "elemento"
	log_message.emit("%s conjura %s." % [
		actor.display_name, String(FieldEffect.COLORS[skill.color]["nome"])])
	# Nos Elementos o campo `tier` carrega o tier da habilidade (2 = básica,
	# 5 = assinatura), que a cena usa para dosar o peso da animação.
	acao_visual.emit(actor, affected, tipo_visual, skill.tier, skill.color)

	for t in affected:
		if skill.physical_power > 0.0:
			var dmg := StatFormulas.physical_damage(actor.atk, t.def, skill.physical_power * mult)
			t.take_damage(dmg)
			log_message.emit("%s usa %s em %s: %d de dano." % [actor.display_name, skill.skill_name, t.display_name, dmg])
		elif skill.magical_power > 0.0:
			var dmg := StatFormulas.magical_damage(actor.mat, t.mdf, skill.magical_power * mult)
			t.take_damage(dmg)
			log_message.emit("%s usa %s em %s: %d de dano." % [actor.display_name, skill.skill_name, t.display_name, dmg])
		elif skill.heal_power > 0.0:
			var amount := int(round(StatFormulas.heal_amount(actor.mat, skill.heal_power) * mult))
			t.heal(amount)
			log_message.emit("%s usa %s em %s: recupera %d HP." % [actor.display_name, skill.skill_name, t.display_name, amount])
		else:
			log_message.emit("%s usa %s." % [actor.display_name, skill.skill_name])

	field.push(skill.color)
	log_message.emit("Elemento de %s fortalece o campo." %
		String(FieldEffect.COLORS[skill.color]["nome"]))

	# Conjurar encerra a janela do ciclo, independente da Stamina que sobrou.
	_marcar_janela_gasta(actor)
	_devolver_stamina(actor, skill.stamina_cost)
	_depois_da_acao()
	return true

func defender() -> bool:
	var actor := selected
	if actor == null or not actor.can_act():
		return false
	# Defender devolve Stamina ao grupo em vez de gastar.
	actor.spend_stamina(1.0)
	for c in active_party:
		if c != actor and c.is_alive():
			c.recover_stamina(1.5)
	acao_visual.emit(actor, [], "defesa", -1, "")
	log_message.emit("%s defende e cede o ritmo ao grupo." % actor.display_name)
	# Ceder o ritmo é justamente encerrar a própria janela do ciclo.
	_marcar_janela_gasta(actor)
	_depois_da_acao()
	return true

## Troca livre de personagem — não custa Stamina (GDD seção 5).
func swap_character(active_slot_index: int, incoming: Combatant) -> bool:
	if active_slot_index < 0 or active_slot_index >= active_party.size():
		return false
	if not reserve_party.has(incoming) or not incoming.is_alive():
		return false

	var outgoing: Combatant = active_party[active_slot_index]
	active_party[active_slot_index] = incoming
	reserve_party.erase(incoming)
	reserve_party.append(outgoing)
	if selected == outgoing:
		selected = incoming if incoming.can_act() else _primeiro_que_pode_agir()

	log_message.emit("%s saiu, %s entrou em campo! (troca livre, sem custo de Stamina)" % [
		outgoing.display_name, incoming.display_name])
	state_changed.emit()
	return true

## Fuga: chance baseada na Agilidade do grupo contra a dos inimigos.
func fugir() -> bool:
	var actor := selected
	if actor == null or not actor.can_act():
		return false
	var agi_grupo := 0.0
	for c in active_party:
		if c.is_alive():
			agi_grupo += c.agi
	var agi_inimigos := 0.0
	for e in enemies:
		if e.is_alive():
			agi_inimigos += e.agi
	var chance := clampf(0.35 + (agi_grupo - agi_inimigos) * 0.02, 0.15, 0.9)

	if randf() < chance:
		in_battle = false
		log_message.emit("O grupo escapou da batalha!")
		battle_ended.emit(false)
		return true

	actor.spend_stamina(2.0)
	log_message.emit("A fuga falhou!")
	_devolver_stamina(actor, 2.0)
	_depois_da_acao()
	return false

func _depois_da_acao() -> void:
	state_changed.emit()
	if _check_battle_end():
		return

	# Inimigos com Stamina agem.
	_turno_dos_inimigos()
	if _check_battle_end():
		return

	# Se quem estava selecionado não pode mais agir, o comando passa adiante.
	if selected == null or not pode_receber_comando(selected):
		_passar_comando()

	# Ninguém elegível pode significar duas coisas diferentes: ou todos já
	# gastaram a janela (fecha o ciclo e reabre), ou falta Stamina a todos
	# (o tempo precisa correr). Reabrir o ciclo primeiro é o que impede o
	# laço abaixo de girar para sempre.
	if selected == null:
		_iniciar_novo_ciclo()
		_passar_comando()

	# Ainda ninguém: é falta de Stamina mesmo. O tempo corre até alguém voltar.
	while selected == null and in_battle:
		_avancar_tempo()
		if _check_battle_end():
			return
		_iniciar_novo_ciclo()
		_passar_comando()

	state_changed.emit()

## Todo mundo recupera um pouco de Stamina — usado quando o grupo travou.
func _avancar_tempo() -> void:
	for c in active_party + enemies:
		if c.is_alive():
			c.recover_stamina(1.0)
	_turno_dos_inimigos()

## UM inimigo age por vez de agir do jogador — o que tiver mais Stamina.
## Deixar os três atacarem em sequência a cada clique do jogador dava a eles
## três ações para cada uma do grupo; agora a vez alterna de verdade e a
## Stamina define a ordem, como o resto do sistema.
## `forcar_inimigo` é usado pela interrupção de combo, que já escolheu quem age.
func _turno_dos_inimigos(forcar_inimigo: Combatant = null) -> void:
	var inimigo := forcar_inimigo if forcar_inimigo != null else _proximo_inimigo()
	if inimigo == null:
		return

	var alvos := active_party.filter(func(a): return a.is_alive())
	if alvos.is_empty():
		return

	var alvo: Combatant = alvos[randi() % alvos.size()]
	var tier: int = randi() % 3
	var custo := AttackTiers.custo_stamina(tier)

	# Sem Stamina para o nível sorteado, o inimigo desce para o golpe fraco
	# em vez de ficar com a barra negativa.
	if inimigo.stamina < custo:
		tier = AttackTiers.FRACO
		custo = AttackTiers.custo_stamina(tier)

	var interrompendo := forcar_inimigo != null
	inimigo.spend_stamina(custo)
	acao_visual.emit(inimigo, [alvo], "ataque", tier, "")

	if randf() < AttackTiers.precisao(tier, inimigo.hit_bonus):
		var dmg := StatFormulas.physical_damage(inimigo.atk, alvo.def, AttackTiers.poder(tier))
		alvo.take_damage(dmg)
		inimigo.hit_bonus += 1
		log_message.emit("%s %s— %s em %s: %d de dano." % [
			inimigo.display_name, "interrompe " if interrompendo else "",
			AttackTiers.nome(tier), alvo.display_name, dmg])
	else:
		log_message.emit("%s %s— %s errou em %s." % [
			inimigo.display_name, "tentou interromper " if interrompendo else "",
			AttackTiers.nome(tier), alvo.display_name])

	_devolver_stamina(inimigo, custo)
	_check_battle_end()

## O inimigo vivo com mais Stamina acumulada, ou null se nenhum pode agir.
func _proximo_inimigo() -> Combatant:
	var escolhido: Combatant = null
	for e in enemies:
		if not e.is_alive() or not e.can_act():
			continue
		if escolhido == null or e.stamina > escolhido.stamina:
			escolhido = e
	return escolhido

func _check_battle_end() -> bool:
	if not in_battle:
		return true
	if enemies.all(func(e): return not e.is_alive()):
		in_battle = false
		log_message.emit("Vitória! Todos os inimigos foram derrotados.")
		battle_ended.emit(true)
		return true
	var vivos_ativos := active_party.any(func(a): return a.is_alive())
	var vivos_reserva := reserve_party.any(func(a): return a.is_alive())
	if not vivos_ativos and not vivos_reserva:
		in_battle = false
		log_message.emit("Derrota... o grupo caiu em batalha.")
		battle_ended.emit(false)
		return true
	return false
