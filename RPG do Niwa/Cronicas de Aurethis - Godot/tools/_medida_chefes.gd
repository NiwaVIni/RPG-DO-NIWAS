extends SceneTree

func _initialize() -> void:
	var dir := DirAccess.open("res://data/enemies")
	var nomes := dir.get_files()
	nomes.sort()
	print("arquivo|nome|papel|niv|golpes|mhp|passa|agi|agi_ref|exp|exp_calc")
	for f in nomes:
		if not f.ends_with(".tres"):
			continue
		var ed = load("res://data/enemies/" + f)
		var p := Bestiario.papel_de(ed)
		if p != "chefe" and p != "mini_chefe":
			continue
		print("%s|%s|%s|%d|%d|%d|%.1f|%d|%.1f|%d|%d" % [
			f, ed.enemy_name, p, ed.level, Bestiario.golpes_para_cair(ed), int(ed.mhp),
			Bestiario.passa(ed), int(ed.agi), Bestiario.agi_ref(ed.level),
			ed.exp_reward, Bestiario.exp_de(ed)])
	quit(0)
