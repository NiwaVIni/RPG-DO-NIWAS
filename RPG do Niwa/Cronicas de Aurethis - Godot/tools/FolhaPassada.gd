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
	var u := UnitFactory.do_personagem(quem, 8)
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
			## CÓPIA, e nunca a imagem que veio do cache.
			##
			## `get_image()` de uma `ImageTexture` devolve a imagem de DENTRO
			## dela, e `resize()` altera no lugar. Sem copiar, esta folha
			## reescrevia o cache do `ArteImportada` enquanto o lia — e o ciclo
			## repete poses (`andar_a` abre o par e fecha o ímpar), então a
			## segunda visita recebia a imagem já ampliada e ampliava de novo.
			##
			## O estrago não era um erro: era uma MENTIRA em silêncio. A célula
			## saía a 1152 px em vez de 384, o `blit_rect` de baixo copiava o
			## retângulo do tamanho do primeiro quadro, e dois dos oito quadros
			## apareciam como um boneco pequeno no canto de cima. Quem olhasse
			## a folha concluiria que o personagem encolhe duas vezes por
			## passada — coisa que o jogo nunca fez. O mesmo acidente já tinha
			## acontecido em `FolhaBestiario`, que copia por isso, e em
			## `FolhaFacing`, com `flip_x` no lugar de `resize`.
			var img := Image.create_empty(1, 1, false, Image.FORMAT_RGBA8)
			img.copy_from(tex.get_image())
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
