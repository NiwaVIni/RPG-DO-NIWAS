extends SceneTree

## Lista os chefes e mini-chefes: quem pode guardar a sala do fundo da masmorra.
##   godot --headless --path . --script res://tools/ListaPapeis.gd

func _initialize() -> void:
	var dir := DirAccess.open(UnitFactory.ENEMY_DIR)
	for f in dir.get_files():
		if not f.ends_with(".tres"):
			continue
		var ed := load(UnitFactory.ENEMY_DIR + f) as EnemyData
		if ed == null:
			continue
		var p := Bestiario.papel_de(ed)
		if p == Bestiario.CHEFE or p == Bestiario.MINI_CHEFE:
			print("%s | %s" % [f.get_basename(), p])
	quit()
