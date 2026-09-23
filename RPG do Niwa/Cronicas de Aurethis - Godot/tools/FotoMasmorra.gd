extends SceneTree

## Foto do que a masmorra nova tem de novo: o bau fechado, o mesmo bau aberto e
## a sala do chefe com o grupo do lado dele.
##   godot --path . --script res://tools/FotoMasmorra.gd -- capturas/masmorra
## Sem --headless: precisa desenhar.

func _initialize() -> void:
	_rodar.call_deferred()


func _rodar() -> void:
	var pasta := "capturas/masmorra"
	var args := OS.get_cmdline_user_args()
	if not args.is_empty():
		pasta = args[0]
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://" + pasta))
	root.size = Vector2i(1280, 720)
	var lider := UnitFactory.do_personagem("Lu", 8)
	for id: String in Vilas.masmorras():
		var cova := VilaCena.new()
		root.add_child(cova)
		cova.progresso = ProgressoMundo.inicial()
		cova.montar(id, lider)
		var g := Vilas.grade(id)

		## O primeiro bau: o grupo chega de frente, e a foto sai antes e depois
		## de abrir — a tampa girada e a unica prova de que ele abriu.
		var bau: Dictionary = (Vilas.baus(id) as Array)[0]
		var alvo := Vector2i(bau["cell"])
		var casa := alvo
		for d: Vector2i in BattleGrid.CARDEAIS:
			if g.pisavel(alvo + d):
				casa = alvo + d
				break
		cova._repor_na_casa(casa)
		cova._unidade.facing = alvo - casa
		await _foto(cova, "%s/%s_bau_fechado.png" % [pasta, id])
		print("%s: %s" % [id, cova.abrir_bau_da_frente()])
		await _foto(cova, "%s/%s_bau_aberto.png" % [pasta, id])

		## A sala do chefe.
		var chefe := ""
		for b: Dictionary in Vilas.bichos(id):
			if bool(b.get("chefe", false)):
				chefe = String(b["id"])
		var onde: Vector2i = cova.celulas_dos_bichos().get(chefe, Vector2i.ZERO)
		var perto := onde
		for d2: Vector2i in BattleGrid.CARDEAIS:
			if g.pisavel(onde + d2):
				perto = onde + d2
				break
		cova._repor_na_casa(perto)
		cova._unidade.facing = onde - perto
		await _foto(cova, "%s/%s_chefe.png" % [pasta, id])
		cova.free()
	quit()


func _foto(cova: VilaCena, caminho: String) -> void:
	for i in 12:
		await process_frame
	root.get_texture().get_image().save_png("res://" + caminho)
