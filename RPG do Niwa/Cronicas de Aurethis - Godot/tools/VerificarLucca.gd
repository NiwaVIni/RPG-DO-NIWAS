extends SceneTree

func _initialize() -> void:
	var unit := UnitFactory.do_personagem("Lucca", "vigilia", 8)
	var count := 0
	for pose in ["parado", "andar_a", "andar_b", "ataque", "magia", "dano", "derrota"]:
		for vista in ["frente", "costas", "perfil"]:
			var texture := ArteImportada.textura(unit, pose, vista)
			if texture == null or texture.get_image().get_used_rect().size == Vector2i.ZERO:
				push_error("Lucca: missing texture for %s / %s" % [pose, vista])
				quit(1)
				return
			count += 1
	var walk_a := ArteImportada.textura(unit, "andar_a", "perfil").get_image().get_data()
	var walk_b := ArteImportada.textura(unit, "andar_b", "perfil").get_image().get_data()
	if walk_a == walk_b:
		push_error("Lucca walking frames are identical")
		quit(1)
		return
	print("LUCCA OK: %d pose/view textures; distinct walk frames." % count)
	quit(0)
