extends Node

## Prova em IMAGEM de que a câmera do jogador anda sem mexer em ninguém.
##
## A suíte cobra o ângulo e o quarto de volta; o que ela não vê é a tela. Aqui a
## batalha de verdade abre, espera a vez do primeiro herói, fotografa, arrasta a
## câmera e aproxima, espera assentar e fotografa de novo. Junto das duas fotos
## sai, por unidade, a casa, a direção e a textura que a placa mostra antes e
## depois — o desenho pode trocar entre `parado` e `parado2` (é a respiração),
## mas a VISTA e a CASA não.
##
## Roda com janela, porque precisa de render:
##   godot --path . res://tools/FotoCameraDoJogador.tscn -- --test-lucca
## Saída: capturas/_layout/camera_antes.png, camera_depois.png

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
	## A câmera chega ao herói por suavização.
	await get_tree().create_timer(1.6).timeout
	var antes := _estado_do_campo()
	_foto("res://capturas/_layout/camera_antes.png")

	var cam: TacticsCamera = _cena.get("cam")
	var t := 0.0
	while t < 0.6:
		await get_tree().process_frame
		var d := get_process_delta_time()
		t += d
		cam.arrastar(Vector2(1.0, -0.6).normalized() * TacticsCamera.ARRASTE_VEL * d)
	cam.aproximar(-2.0)
	await get_tree().create_timer(1.6).timeout
	var depois := _estado_do_campo()
	_foto("res://capturas/_layout/camera_depois.png")

	var iguais := 0
	for nome: String in antes.keys():
		var a: Dictionary = antes[nome]
		var z: Dictionary = depois.get(nome, {})
		var mesmo: bool = z.get("casa") == a["casa"] and z.get("facing") == a["facing"] \
			and z.get("vista") == a["vista"] and z.get("espelho") == a["espelho"]
		if mesmo:
			iguais += 1
		print("[%s] casa %s -> %s · direção %s -> %s · vista %s/%s -> %s/%s%s" % [
			nome, a["casa"], z.get("casa"), a["facing"], z.get("facing"),
			a["vista"], a["espelho"], z.get("vista"), z.get("espelho"),
			"" if mesmo else "   <<< MUDOU"])
	print("[resumo] %d de %d unidades com casa, direção e vista iguais; angulo %.1f; quartos %d" % [
		iguais, antes.size(), cam.angulo_alvo(), cam.quartos_do_jogador()])
	get_tree().quit()


func _estado_do_campo() -> Dictionary:
	var saida := {}
	var sprites: Dictionary = _cena.get("_sprites")
	for u in sprites.keys():
		var s: UnitSprite3D = sprites[u]
		saida["%s@%d" % [u.unit_name, u.get_instance_id()]] = {
			"casa": u.cell, "facing": u.facing,
			"vista": s._vista, "espelho": s._espelhado,
		}
	return saida


func _foto(caminho: String) -> void:
	var img := get_viewport().get_texture().get_image()
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://capturas/_layout"))
	img.save_png(caminho)
	print("foto: ", caminho)
