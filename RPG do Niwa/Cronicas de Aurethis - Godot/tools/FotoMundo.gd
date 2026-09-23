extends SceneTree

## Foto do mapa-mundi andado: o boneco em cima do porto, andando, e perto da
## Campina com a dica de entrar.
##   godot --path . --script res://tools/FotoMundo.gd -- capturas/mundo
## Sem --headless: precisa desenhar.

func _initialize() -> void:
	_rodar.call_deferred()


func _rodar() -> void:
	var pasta := "capturas/mundo"
	var args := OS.get_cmdline_user_args()
	if not args.is_empty():
		pasta = args[0]
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://" + pasta))
	root.size = Vector2i(1280, 720)
	var tela := MundoScreen.new()
	root.add_child(tela)
	var p := ProgressoMundo.inicial()
	tela.abrir(p)
	await _foto(tela, "%s/mundo_inicio.png" % pasta)
	var alvo: Vector2 = MundoMapa.REGIOES["campina_do_sol"]["pos"]
	for i in 400:
		if tela.lugar_aqui() == "campina_do_sol":
			break
		tela.andar((alvo - tela.heroi).normalized(), 1.0 / 30.0)
	await _foto(tela, "%s/mundo_campina.png" % pasta)
	tela.andar(Vector2(-1, 0), 0.4)
	await _foto(tela, "%s/mundo_esquerda.png" % pasta)
	tela.andar(Vector2(0, -1), 0.4)
	await _foto(tela, "%s/mundo_costas.png" % pasta)
	quit()


func _foto(tela: MundoScreen, caminho: String) -> void:
	tela._mapa.queue_redraw()
	for i in 8:
		await process_frame
	root.get_texture().get_image().save_png("res://" + caminho)
