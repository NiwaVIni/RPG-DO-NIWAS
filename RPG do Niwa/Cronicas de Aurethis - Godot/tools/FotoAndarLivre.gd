extends Node

## Prova em IMAGEM do andar livre: na batalha de verdade, o primeiro herói anda
## DUAS vezes pela área azul (pelo mesmo `_confirmar` da tecla Enter) e a tela é
## fotografada depois de cada passo. O azul tem de continuar aceso e do mesmo
## tamanho, e o estado tem de ser MOVER, não o menu.
##
##   godot --path . res://tools/FotoAndarLivre.tscn
## Saída: capturas/_layout/andar_livre_1.png, andar_livre_2.png

var _cena: Node = null


func _ready() -> void:
	_cena = load("res://scenes/tactics/TacticsScene.tscn").instantiate()
	add_child(_cena)
	var espera := 0
	while espera < 60 * 30:
		await get_tree().process_frame
		espera += 1
		var b = _cena.get("batalha")
		if b != null and b.atual != null and b.atual.is_ally \
				and int(_cena.get("_estado")) == int(_cena.Estado.MOVER):
			break
	await get_tree().create_timer(1.2).timeout
	var b: TacticsBattle = _cena.get("batalha")
	var u := b.atual
	var area: Array[Vector2i] = b.tiles_de_movimento().duplicate()
	## Pelas SETAS, casa a casa (`andar_para`), como o jogador: cada trecho tenta
	## um lado; o que sair do azul é recusado.
	var trechos := [Vector2i(1, 0), Vector2i(0, 1)]
	for i in range(trechos.size()):
		var passos := 0
		for _k in range(2):
			if _cena.andar_para(trechos[i]):
				passos += 1
				var s: UnitSprite3D = (_cena.get("_sprites") as Dictionary)[u]
				while s.andando():
					await get_tree().process_frame
		await get_tree().create_timer(0.8).timeout
		var caminho := "res://capturas/_layout/andar_livre_%d.png" % (i + 1)
		DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://capturas/_layout"))
		get_viewport().get_texture().get_image().save_png(caminho)
		print("[trecho %d] %d passo(s) · %s em %s · estado MOVER=%s · azul %d/%d casas · foto %s" % [
			i + 1, passos, u.unit_name, u.cell,
			int(_cena.get("_estado")) == int(_cena.Estado.MOVER),
			b.tiles_de_movimento().size(), area.size(), caminho])
	## Fora do azul: anda até recusar, e confere que parou na borda.
	var recusou := false
	for _k in range(12):
		if not _cena.andar_para(Vector2i(-1, 0)):
			recusou = true
			break
		var s2: UnitSprite3D = (_cena.get("_sprites") as Dictionary)[u]
		while s2.andando():
			await get_tree().process_frame
	print("[borda] recusou ao sair do azul=%s · em %s · dentro do azul=%s" % [
		recusou, u.cell, area.has(u.cell)])
	_cena._confirmar()
	await get_tree().process_frame
	print("[enter] abriu o menu=%s" % [int(_cena.get("_estado")) == int(_cena.Estado.MENU)])
	get_tree().quit()
