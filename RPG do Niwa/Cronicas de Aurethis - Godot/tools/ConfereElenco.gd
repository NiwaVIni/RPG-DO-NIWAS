extends SceneTree

## Conferência do elenco inteiro por linha de comando, sem abrir janela.
##
## Percorre os dezesseis personagens nas oito builds e os vinte e cinco
## inimigos, e reprova qualquer um que entre em campo quebrado: número zerado,
## sem habilidade, árvore travada, família sem resistência ou sem paleta.
##
## Existe porque teste de unidade não pega AUSÊNCIA. Uma família sem entrada
## numa tabela devolve o valor padrão calado, e foi assim que dez inimigos
## passaram muito tempo sem habilidade própria e todos desenhados com a mesma
## paleta. Aqui a lacuna vira uma linha na tela.
##
##   godot --headless --path . --script tools/ConfereElenco.gd

func _init() -> void:
	var faltas := 0
	var g := ProgressionGraph.obter()
	print("--- 16 personagens ---")
	var dir := DirAccess.open("res://data/characters/")
	var nomes: Array[String] = []
	for f in dir.get_files():
		if f.ends_with(".tres"):
			nomes.append(f.get_basename())
	print("fichas encontradas: %d" % nomes.size())
	for nome in nomes:
		var linha := "  %-9s" % nome
		for bid in BuildLibrary.ids():
			var pc := CharacterProgress.inicial(nome, "", 20, String(bid))
			var comprados := 0
			for _i in range(60):
				var achou := false
				for id in g.ordem:
					if g.pode_adquirir(id, pc.adquiridos, pc.pontos()):
						pc.adquirir(id)
						comprados += 1
						achou = true
						break
				if not achou:
					break
			var u := UnitFactory.do_personagem(nome, String(bid), 8, pc)
			if u.max_hp <= 0.0 or u.atk <= 0.0 or u.move_range <= 0:
				print("  FALHA numero em %s/%s" % [nome, bid]); faltas += 1
			if batalha_sem_hab(u):
				print("  FALHA sem habilidade em %s/%s" % [nome, bid]); faltas += 1
			if comprados < 5:
				print("  FALHA arvore travada em %s/%s (%d nos)" % [nome, bid, comprados]); faltas += 1
			linha += " %s:%d" % [String(bid).substr(0, 3), comprados]
		print(linha)
	print("--- bestiario ---")
	var d2 := DirAccess.open("res://data/enemies/")
	for f in d2.get_files():
		if not f.ends_with(".tres"):
			continue
		var ed: EnemyData = load("res://data/enemies/" + f)
		var u := UnitFactory.do_inimigo(ed)
		var hab := u.skill.nome if u.skill != null else "SEM HABILIDADE"
		var res := u.resistencias.size()
		var pal := SpriteFactory.PALETAS_INIMIGO.has(u.palette_key)
		if u.skill == null or res == 0 or not pal:
			faltas += 1
		print("  %-28s mov %d alc %d  %-16s resist %d  paleta %s" % [
			ed.enemy_name, u.move_range, u.attack_range, hab, res,
			"ok" if pal else "FALTA"])
	print("\n=== faltas: %d ===" % faltas)
	quit()

func batalha_sem_hab(u: TacticalUnit) -> bool:
	return u.skills.is_empty()
