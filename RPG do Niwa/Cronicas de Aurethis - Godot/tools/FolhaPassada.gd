extends Node

## Salva o CICLO DE CAMINHADA de um herói em PNG, quadro a quadro e ampliado.
##
## Existe porque a pergunta "as pernas se mexem?" não se responde numa captura
## de jogo: o ciclo dura um sexto de segundo e a captura pega um quadro
## qualquer. Aqui as quatro imagens saem lado a lado, paradas, e a diferença
## entre elas — ou a falta dela — aparece de uma olhada.
##
## Foi assim que o defeito foi confirmado: de frente, três dos quatro quadros
## eram a MESMA imagem, e o quarto diferia por um pixel.
func _ready() -> void:
	var quem := "Lu"
	for arg in OS.get_cmdline_user_args():
		if arg != "--quem" and not arg.begins_with("--"):
			quem = arg
	var u := UnitFactory.do_personagem(quem, "vanguarda", 8)
	if ArteImportada.arquetipo_de(u) == "":
		print("sem arte desenhada para ", quem)
		get_tree().quit()
		return

	for vista: String in ["frente", "costas", "perfil"]:
		var tiras: Array[Image] = []
		for pose: String in UnitSprite3D.CICLO_PAR + UnitSprite3D.CICLO_IMPAR:
			var tex := ArteImportada.textura(u, pose, vista)
			if tex == null:
				continue
			var img := tex.get_image()
			img.resize(img.get_width() * 3, img.get_height() * 3,
				Image.INTERPOLATE_NEAREST)
			tiras.append(img)
		if tiras.is_empty():
			continue
		var l: int = tiras[0].get_width()
		var a: int = tiras[0].get_height()
		var folha := Image.create_empty(l * tiras.size(), a, false,
			tiras[0].get_format())
		for i in range(tiras.size()):
			folha.blit_rect(tiras[i], Rect2i(0, 0, l, a), Vector2i(i * l, 0))
		folha.save_png("res://capturas/_layout/passada_%s.png" % vista)
		print("passada_", vista, ".png  ", tiras.size(), " quadros")
	get_tree().quit()
