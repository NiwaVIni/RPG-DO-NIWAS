extends SceneTree

## Teste automatizado do sistema de batalha, rodável sem interface gráfica:
##   godot --headless --script res://scripts/core/BattleTest.gd

func _initialize() -> void:
	var skills := SkillDatabase.build_all()

	var ronin: CharacterData = load("res://data/characters/Ronin.tres")
	var gabideus: CharacterData = load("res://data/characters/Gabideus.tres")
	var kobbin: CharacterData = load("res://data/characters/Kobbin.tres")
	var lu: CharacterData = load("res://data/characters/Lu.tres")

	print("=== Fichas no nível 5 (fórmulas do GDD) ===")
	for c in [ronin, lu, gabideus, kobbin]:
		print("%s (%s, %s): HP %d  MP %d  ATK %.1f  DEF %.1f  MAT %.1f  AGI %.1f" % [
			c.character_name, c.role_name, c.subtype,
			c.mhp(5), c.mmp(5), c.atk(5), c.def(5), c.mat(5), c.agi(5)])

	print("\n=== Curva de XP ===")
	for lv in [2, 10, 30, 50]:
		print("Nível %d: %d XP" % [lv, StatFormulas.xp_required(lv)])

	print("\n=== Escala de inimigo (base 100, área ref 10) ===")
	print("Comum, grupo nv 20: %.1f" % StatFormulas.scale_enemy_stat(100.0, 20.0, 10.0, false))
	print("Chefe,  grupo nv 20: %.1f" % StatFormulas.scale_enemy_stat(100.0, 20.0, 10.0, true))

	var active: Array[Combatant] = [
		Combatant.from_character(ronin, 5, skills),
		Combatant.from_character(gabideus, 5, skills),
		Combatant.from_character(kobbin, 5, skills),
	]
	var reserve: Array[Combatant] = [Combatant.from_character(lu, 5, skills)]
	var enemies: Array[Combatant] = [
		Combatant.from_enemy(load("res://data/enemies/Geleiforme_Comum.tres")),
		Combatant.from_enemy(load("res://data/enemies/Trapaceiro_das_Sombras.tres")),
	]

	var bm: Node = load("res://scripts/core/BattleManager.gd").new()
	root.add_child(bm)
	bm.log_message.connect(func(t): print("[log] " + t))

	print("\n=== Batalha automatizada ===")
	bm.setup_battle(active, reserve, enemies)

	print("\n-- teste de troca livre (Kobbin sai, Lu entra) --")
	var before: String = bm.current_actor().display_name
	bm.swap_character(2, reserve[0])
	var after: String = bm.current_actor().display_name
	print("Turno antes da troca: %s | depois: %s -> %s" % [before, after,
		"OK (troca não gastou o turno)" if before == after else "FALHA"])

	print("\n-- teste de skills (dano físico, mágico e cura) --")
	var ronin_c: Combatant = bm.current_actor()
	print("MP de Ronin antes: %d" % ronin_c.mp)
	bm.player_use_skill(skills["ronin_golpe_fendente"], bm.enemies[0])
	print("MP de Ronin depois: %d (custo 5 debitado: %s)" % [ronin_c.mp,
		"OK" if ronin_c.mp == ronin_c.max_mp - 5 else "FALHA"])

	var hops := 0
	while bm.in_battle and bm.current_actor().display_name != "Gabideus" and hops < 20:
		hops += 1
		var alive: Array = bm.enemies.filter(func(e): return e.is_alive())
		if alive.is_empty():
			break
		bm.player_basic_attack(alive[0])

	if bm.in_battle and bm.current_actor().display_name == "Gabideus":
		var gabideus_c: Combatant = bm.current_actor()
		gabideus_c.take_damage(60)
		var hp_before := gabideus_c.hp
		bm.player_use_skill(skills["gabideus_cura"], gabideus_c)
		print("Cura de Gabideus: HP %d -> %d (%s)" % [hp_before, gabideus_c.hp,
			"OK" if gabideus_c.hp > hp_before else "FALHA"])

	var guard := 0
	while bm.in_battle and guard < 200:
		guard += 1
		if not bm.is_player_turn():
			continue
		var actor: Combatant = bm.current_actor()
		var alive_enemies: Array = bm.enemies.filter(func(e): return e.is_alive())
		if alive_enemies.is_empty():
			break
		bm.player_basic_attack(alive_enemies[0])

	print("\nBatalha terminou após %d ações. in_battle=%s" % [guard, bm.in_battle])
	quit()
