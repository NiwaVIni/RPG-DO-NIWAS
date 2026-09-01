extends Node

## Testes das regras de combate, sem cena e sem interface.
## Rodam em segundos por linha de comando e cobrem justamente o que é caro
## verificar na mão: Stamina, janela de ação, interrupção e troca de comando.
##
##   godot --headless --path . res://tests/Tests.tscn
##
## Sai com código 0 se tudo passar, 1 se algo falhar.

const CHARACTER_DIR := "res://data/characters/"
const NIVEL := 5

var _passou := 0
var _falhou := 0
var _skills: Dictionary = {}
var _chars: Dictionary = {}

func _ready() -> void:
	_skills = SkillDatabase.build_all()
	_carregar_personagens()

	_teste_formula_dano()
	_teste_stamina_bloqueia_acao()
	_teste_combo_encadeia()
	_teste_janela_fecha_e_nao_volta()
	_teste_ordem_da_troca()
	_teste_interrupcao_so_com_inimigo_apto()
	_teste_ciclo_reabre_sem_travar()
	_teste_elemento_custa_stamina_e_carga()
	_teste_carga_elemental_sobe_batendo()

	print("")
	print("=== %d passou, %d falhou ===" % [_passou, _falhou])
	get_tree().quit(1 if _falhou > 0 else 0)

# ------------------------------------------------------------------ utilidades

func _carregar_personagens() -> void:
	var dir := DirAccess.open(CHARACTER_DIR)
	if dir == null:
		return
	dir.list_dir_begin()
	var f := dir.get_next()
	while f != "":
		if f.ends_with(".tres"):
			var data: CharacterData = load(CHARACTER_DIR + f)
			_chars[data.character_name] = data
		f = dir.get_next()
	dir.list_dir_end()

func _ok(condicao: bool, descricao: String) -> void:
	if condicao:
		_passou += 1
		print("  ok   %s" % descricao)
	else:
		_falhou += 1
		print("  FALHOU  %s" % descricao)

func _quase(a: float, b: float, tolerancia := 0.001) -> bool:
	return absf(a - b) <= tolerancia

func _heroi(nome: String) -> Combatant:
	return Combatant.from_character(_chars[nome], NIVEL, _skills)

func _inimigo(caminho: String) -> Combatant:
	return Combatant.from_enemy(load(caminho), NIVEL)

## Monta uma batalha isolada para cada teste, sem depender de estado anterior.
func _montar(nomes: Array, qtd_inimigos: int = 2) -> void:
	var grupo: Array[Combatant] = []
	for n in nomes:
		grupo.append(_heroi(n))
	var reserva: Array[Combatant] = []
	var inimigos: Array[Combatant] = []
	for i in qtd_inimigos:
		inimigos.append(_inimigo("res://data/enemies/Geleiforme_Comum.tres"))
	BattleManager.setup_battle(grupo, reserva, inimigos)

# ---------------------------------------------------------------------- testes

func _teste_formula_dano() -> void:
	print("\n[fórmula de dano]")

	# Mitigação proporcional: nunca zera, nem contra Defesa muito alta.
	var d_alta := StatFormulas.physical_damage(50.0, 400.0, 1.0)
	_ok(d_alta > 1, "Defesa altíssima ainda deixa passar mais que o mínimo (%d)" % d_alta)

	# Mais Defesa tem que doer menos, sempre.
	var d_baixa := StatFormulas.physical_damage(50.0, 10.0, 1.0)
	var d_media := StatFormulas.physical_damage(50.0, 60.0, 1.0)
	_ok(d_baixa > d_media and d_media > d_alta,
		"dano cai conforme a Defesa sobe (%d > %d > %d)" % [d_baixa, d_media, d_alta])

	# Com Defesa igual a K, metade do golpe passa.
	var meio := StatFormulas.physical_damage(100.0, StatFormulas.K_MITIGACAO, 1.0)
	_ok(_quase(float(meio), 50.0, 1.0), "Defesa == K deixa passar metade (%d)" % meio)

	# O Tanque no nível 5 não pode mais ser imune ao inimigo comum.
	var kobbin := _heroi("Kobbin")
	var geleiforme := _inimigo("res://data/enemies/Geleiforme_Comum.tres")
	var no_tanque := StatFormulas.physical_damage(
		geleiforme.atk, kobbin.def, AttackTiers.poder(AttackTiers.FEROZ))
	_ok(no_tanque >= 10, "Feroz do Geleiforme fura o Tanque (%d de dano)" % no_tanque)

func _teste_stamina_bloqueia_acao() -> void:
	print("\n[Stamina bloqueia ação]")
	_montar(["Ronin", "Gabideus", "Kobbin"])

	var ronin: Combatant = BattleManager.active_party[0]
	_ok(ronin.can_act(), "com 7.0 de Stamina pode agir")

	ronin.stamina = 0.9
	_ok(not ronin.can_act(), "com 0.9 de Stamina não pode agir")

	ronin.stamina = 1.0
	_ok(ronin.can_act(), "com exatamente 1.0 pode agir")

func _teste_combo_encadeia() -> void:
	print("\n[combo encadeia sem passar a vez]")
	_montar(["Ronin", "Gabideus", "Kobbin"])

	var ronin: Combatant = BattleManager.active_party[0]
	BattleManager.selected = ronin
	var alvo: Combatant = BattleManager.enemies[0]
	alvo.hp = 9999   # não pode morrer no meio e encerrar o combo
	alvo.max_hp = 9999
	# Inimigos sem Stamina: a interrupção é aleatória e deixaria o teste
	# passando ou falhando conforme o sorteio.
	for e in BattleManager.enemies:
		e.stamina = 0.0

	var antes := ronin.stamina
	BattleManager.atacar(AttackTiers.FRACO, alvo)

	_ok(ronin.stamina < antes, "o golpe gastou Stamina (%.1f → %.1f)" % [antes, ronin.stamina])
	_ok(BattleManager.selected == ronin,
		"o comando continua com quem atacou (combo aberto)")

func _teste_janela_fecha_e_nao_volta() -> void:
	print("\n[janela de ação não volta com Stamina recuperada]")
	_montar(["Ronin", "Gabideus", "Kobbin"])

	var ronin: Combatant = BattleManager.active_party[0]
	BattleManager.selected = ronin
	var alvo: Combatant = BattleManager.enemies[0]
	alvo.hp = 9999
	alvo.max_hp = 9999

	# Deixa o Ronin com Stamina para um único golpe fraco.
	ronin.stamina = 1.0
	BattleManager.atacar(AttackTiers.FRACO, alvo)

	_ok(BattleManager.selected != ronin,
		"o comando saiu de quem ficou sem Stamina")
	_ok(BattleManager.action_window_spent.get("Ronin", false),
		"a janela do Ronin foi marcada como gasta")

	# O ponto do teste: devolver Stamina NÃO pode devolver o comando.
	ronin.stamina = 5.0
	_ok(not BattleManager.pode_receber_comando(ronin),
		"mesmo com 5.0 de Stamina ele não pode receber comando de novo")

	BattleManager.selecionar(ronin)
	_ok(BattleManager.selected != ronin,
		"clicar no card dele também não devolve o comando")

func _teste_ordem_da_troca() -> void:
	print("\n[ordem da troca segue a party]")
	_montar(["Ronin", "Gabideus", "Kobbin"])

	var ronin: Combatant = BattleManager.active_party[0]
	var gabideus: Combatant = BattleManager.active_party[1]
	BattleManager.selected = ronin

	# Ronin sai de cena; o próximo na ordem é a Gabideus, não o primeiro da lista.
	BattleManager._marcar_janela_gasta(ronin)
	ronin.stamina = 0.0
	BattleManager._passar_comando()

	_ok(BattleManager.selected == gabideus,
		"o comando foi para o próximo da ordem (Gabideus)")

func _teste_interrupcao_so_com_inimigo_apto() -> void:
	print("\n[interrupção precisa de inimigo apto]")
	_montar(["Ronin", "Gabideus", "Kobbin"])

	for e in BattleManager.enemies:
		e.stamina = 0.0
	_ok(not BattleManager._deve_interromper_combo(),
		"sem inimigo com Stamina não há interrupção")
	_ok(BattleManager._inimigo_interruptor() == null,
		"e não há quem interrompa")

	# Com todos aptos, o escolhido é o de maior Stamina.
	BattleManager.enemies[0].stamina = 2.0
	BattleManager.enemies[1].stamina = 6.0
	_ok(BattleManager._inimigo_interruptor() == BattleManager.enemies[1],
		"o interruptor é o inimigo com mais Stamina")

func _teste_elemento_custa_stamina_e_carga() -> void:
	print("\n[Elemento custa Stamina e carga elemental]")
	_montar(["Gabideus", "Ronin", "Kobbin"])

	var gabideus: Combatant = BattleManager.active_party[0]
	BattleManager.selected = gabideus

	var cura: SkillData = _skills["gabideus_cura"]
	_ok(_quase(cura.stamina_cost, 7.0), "o Elemento custa 7 de Stamina")

	# Sem Stamina para agir não sai Elemento nenhum — o portão agora é o mesmo
	# dos golpes físicos.
	gabideus.stamina = 0.2
	_ok(not BattleManager.usar_elemento(cura, gabideus),
		"não conjura com Stamina abaixo de 1.0")

	# Carga insuficiente tranca o nível, mesmo com a barra cheia.
	gabideus.stamina = 7.0
	gabideus.element_power = 1
	if cura.element_level > 1:
		_ok(not BattleManager.usar_elemento(cura, gabideus),
			"não conjura nível %d com carga 1" % cura.element_level)

	# Com carga e Stamina, sai — e cobra os dois.
	gabideus.element_power = Combatant.ELEMENT_POWER_MAX
	var carga_antes := gabideus.element_power
	var ok := BattleManager.usar_elemento(cura, gabideus)

	_ok(ok, "conjura com carga e Stamina suficientes")
	_ok(gabideus.element_power == carga_antes - cura.element_level,
		"a conjuração gastou %d de carga (%d → %d)" % [
			cura.element_level, carga_antes, gabideus.element_power])
	_ok(BattleManager.action_window_spent.get("Gabideus", false),
		"conjurar encerrou a janela de ação")
	_ok(not BattleManager.pode_receber_comando(gabideus),
		"e o comando não fica com quem acabou de conjurar")

	# A grade continua sendo um portão à parte: o mesmo Elemento não sai duas vezes.
	_ok(not gabideus.elemento_disponivel(cura),
		"o Elemento usado sai da grade nesta batalha")

func _teste_carga_elemental_sobe_batendo() -> void:
	print("\n[carga elemental sobe batendo e trava a assinatura]")
	_montar(["Gabideus", "Ronin", "Kobbin"])

	var gabideus: Combatant = BattleManager.active_party[0]
	BattleManager.selected = gabideus

	var assinatura: SkillData = _skills["gabideus_luz_restauradora"]
	_ok(assinatura.element_level > 1, "a assinatura mora num nível alto da grade (%d)" % assinatura.element_level)

	# Começo de batalha: carga mínima, assinatura trancada mesmo com a barra cheia.
	gabideus.stamina = 7.0
	_ok(gabideus.element_power == Combatant.ELEMENT_POWER_MIN,
		"a batalha começa com a carga no mínimo (%d)" % gabideus.element_power)
	_ok(not BattleManager.usar_elemento(assinatura, gabideus),
		"a assinatura está trancada sem carga")

	# Bater carrega: Feroz vale 3, e o teto é 8.
	gabideus.ganhar_element_power(AttackTiers.ganho_elemento(AttackTiers.FEROZ))
	_ok(gabideus.element_power == Combatant.ELEMENT_POWER_MIN + 3,
		"um Feroz somou 3 de carga (%d)" % gabideus.element_power)

	gabideus.ganhar_element_power(99)
	_ok(gabideus.element_power == Combatant.ELEMENT_POWER_MAX,
		"a carga satura em %d" % Combatant.ELEMENT_POWER_MAX)

	# Agora a assinatura sai — e cobra a barra inteira de Stamina.
	gabideus.stamina = 7.0
	_ok(BattleManager.usar_elemento(assinatura, gabideus),
		"com carga cheia a assinatura sai")
	_ok(gabideus.element_power == Combatant.ELEMENT_POWER_MAX - assinatura.element_level,
		"a assinatura descarregou %d de carga (%d)" % [assinatura.element_level, gabideus.element_power])

	# O custo é medido no combatente isolado, NÃO na Stamina que sobra depois de
	# conjurar: o turno inimigo roda em seguida e devolve Stamina ao grupo por
	# sorteio, então olhar o valor final daria um teste que passa ou falha
	# conforme a rolagem.
	var isolado := Combatant.new()
	isolado.stamina = Combatant.STAMINA_MAX
	isolado.spend_stamina(assinatura.stamina_cost)
	_ok(_quase(isolado.stamina, 0.0),
		"conjurar tira a barra inteira (%.1f → %.1f)" % [
			Combatant.STAMINA_MAX, isolado.stamina])
	_ok(not isolado.can_act(), "e quem conjurou não pode agir de novo na sequência")

	# O piso protege o nível 1: descarregar nunca tranca o personagem por completo.
	gabideus.element_power = 1
	gabideus.gastar_element_power(5)
	_ok(gabideus.element_power == Combatant.ELEMENT_POWER_MIN,
		"a carga nunca cai abaixo de %d" % Combatant.ELEMENT_POWER_MIN)

func _teste_ciclo_reabre_sem_travar() -> void:
	print("\n[ciclo reabre quando todos gastaram a janela]")
	_montar(["Ronin", "Gabideus", "Kobbin"])

	# Todo mundo com Stamina, mas todas as janelas fechadas: se o ciclo não
	# reabrisse, a busca por alguém apto giraria para sempre.
	for c in BattleManager.active_party:
		c.stamina = 7.0
		BattleManager._marcar_janela_gasta(c)

	_ok(BattleManager._primeiro_que_pode_agir() == null,
		"com todas as janelas gastas ninguém está apto")

	BattleManager._iniciar_novo_ciclo()
	_ok(BattleManager._primeiro_que_pode_agir() != null,
		"reabrir o ciclo devolve alguém apto")
	_ok(BattleManager.action_window_spent.is_empty(),
		"o novo ciclo limpou as marcas")
