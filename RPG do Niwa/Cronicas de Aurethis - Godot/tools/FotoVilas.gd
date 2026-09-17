extends SceneTree

## Foto de cada povoado por dentro, e uma do balcao aberto.
##   godot --path . --script res://tools/FotoVilas.gd -- capturas/vilas
## Sem --headless: precisa desenhar.

func _initialize() -> void:
	_rodar.call_deferred()


func _rodar() -> void:
	var pasta := "capturas/vilas"
	var args := OS.get_cmdline_user_args()
	if not args.is_empty():
		pasta = args[0]
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://" + pasta))
	root.size = Vector2i(1280, 720)
	var lider := UnitFactory.do_personagem("Lu", 8)
	## Os interiores primeiro: casa, taberna e salão de castelo. São eles que
	## mostram a mobília, e é a mobília que muda mais.
	for id: String in Vilas.interiores():
		var sala := VilaCena.new()
		root.add_child(sala)
		sala.montar(id, lider)
		for i in 16:
			await process_frame
		root.get_texture().get_image().save_png("res://%s/sala_%s.png" % [pasta, id])
		sala.free()
	for id: String in Vilas.ordem():
		var cena := VilaCena.new()
		root.add_child(cena)
		cena.montar(id, lider)
		for i in 20:
			await process_frame
		if id == "ravena_praca":
			var dono: Dictionary = (Vilas.obter(id)["npcs"] as Array).filter(
				func(n: Dictionary) -> bool: return n.has("loja"))[0]
			cena.abrir_loja(dono)
			for i in 5:
				await process_frame
			root.get_texture().get_image().save_png("res://%s/%s_loja.png" % [pasta, id])
			cena.hud.loja.fechar()
			for i in 3:
				await process_frame
		root.get_texture().get_image().save_png("res://%s/%s.png" % [pasta, id])
		cena.free()
	quit()
