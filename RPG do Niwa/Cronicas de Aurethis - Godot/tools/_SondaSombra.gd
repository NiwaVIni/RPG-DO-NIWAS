extends SceneTree

func _initialize() -> void:
	_rodar.call_deferred()

func _rodar() -> void:
	root.size = Vector2i(640, 360)
	var lider := UnitFactory.do_personagem("Lu", 8)
	var cena := VilaCena.new()
	root.add_child(cena)
	cena.montar("selane_docas", lider)
	for i in 8:
		await process_frame
	var sp: Node = cena.find_child("Lider", true, false)
	print("lider: ", sp, "  pos=", (sp as Node3D).global_position if sp is Node3D else "?")
	if sp != null:
		for f: Node in sp.get_children():
			if f is MeshInstance3D:
				var m := f as MeshInstance3D
				print("  filho malha: ", m.name, " visivel=", m.visible,
					" transp=", m.transparency, " y_local=", m.position.y,
					" y_global=", m.global_position.y,
					" camadas=", m.layers)
			else:
				print("  filho: ", f.name, " (", f.get_class(), ")")
	print("chao do terreno em (6,8): ", cena.terreno.topo(Vector2i(6, 8)))
	quit()
