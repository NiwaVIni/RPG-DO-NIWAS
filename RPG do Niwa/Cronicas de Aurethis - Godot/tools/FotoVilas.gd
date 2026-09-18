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
	## As masmorras, com os bichos a vista. Duas fotos cada: parado e depois de
	## seis rondas, que e onde se ve se eles saem do lugar.
	for id: String in Vilas.masmorras():
		var cova := VilaCena.new()
		root.add_child(cova)
		cova.montar(id, lider)
		for i in 18:
			await process_frame
		root.get_texture().get_image().save_png("res://%s/masmorra_%s.png" % [pasta, id])
		for r in 6:
			cova.rondar_conferencia()
			for i in 4:
				await process_frame
		root.get_texture().get_image().save_png(
			"res://%s/masmorra_%s_ronda.png" % [pasta, id])
		cova.free()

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
		## A segunda foto, com o grupo PERTO DO FUNDO da rua. E o enquadramento
		## da referencia do cliente: fachadas em cima, calcada e calcamento
		## embaixo. Da entrada a camera corta as fachadas do fundo, e a foto so
		## da entrada nao mostrava a rua que o jogador ve ao chegar nela.
		var g := Vilas.grade(id)
		var perto := Vector2i(g.width / 2, 2)
		for dy in 4:
			var c := perto + Vector2i(0, dy)
			if g.pisavel(c):
				cena._repor_na_casa(c)
				break
		## Quarenta quadros: a camera DESLIZA ate o grupo, e com dez a foto saia
		## no meio do caminho, com o grupo ainda no alto da tela.
		for i in 40:
			await process_frame
		root.get_texture().get_image().save_png("res://%s/%s_fundo.png" % [pasta, id])
		cena.free()
	quit()
