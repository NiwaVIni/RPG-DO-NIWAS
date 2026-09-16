extends Node

## Para onde cada herói OLHA, nas quatro direções, do jeito que o campo desenha.
##
## Existe porque o relato do cliente — "mando o Vicent olhar para a esquerda e
## ele fica olhando para a direita" — não se responde olhando a folha de arte.
## A folha mostra a CÉLULA; o campo mostra a célula depois de passar por
## `UnitSprite3D.vista_para`, que escolhe frente/costas/perfil e decide se
## espelha. O defeito pode estar na célula ou na decisão, e só o resultado
## final distingue os dois.
##
## Cada linha é um herói, cada coluna uma das quatro direções cardeais na
## ordem esquerda, direita, costas, frente. Uma etiqueta e carimbada
## embaixo dela tem de concordar com ela.
const LADOS := [
	[Vector2i(-1, 0), "<-"],
	[Vector2i(1, 0), "->"],
	[Vector2i(0, -1), "cima"],
	[Vector2i(0, 1), "baixo"],
]

const ZOOM := 2

## Lado da casa da grade, em pixels do arquivo. Cabe a célula mais larga do
## elenco (151 x 160, do Bill) já ampliada pelo ZOOM.
const CASA := 340


func _ready() -> void:
	var linhas: Array[Image] = []
	var nomes: Array[String] = []
	for nome: String in Identidades.nomes():
		var u := UnitFactory.do_personagem(nome, 8)
		if ArteImportada.arquetipo_de(u) == "":
			continue
		var quadros: Array[Image] = []
		for par: Array in LADOS:
			var escolha := UnitSprite3D.vista_para(par[0] as Vector2i, 0)
			if escolha.is_empty():
				continue
			var tex := SpriteFactory.sprite(u, "parado", String(escolha[0]))
			if tex == null:
				continue
			## CÓPIA, e não a imagem do cache.
			##
			## `get_image()` de uma `ImageTexture` devolve a imagem de
			## dentro dela, e `flip_x()` altera no lugar. Sem copiar, o
			## espelho da primeira coluna ficava gravado na textura em
			## cache e a segunda coluna saía espelhada também — as duas
			## iguais, e a folha provando o contrário do que acontece.
			var img := Image.create_empty(1, 1, false, Image.FORMAT_RGBA8)
			img.copy_from(tex.get_image())
			## O ESPELHO do campo, aplicado aqui à mão.
			##
			## Em jogo quem espelha é `Sprite3D.flip_h`, que é uma propriedade
			## do nó e não toca na imagem. Sem repetir o espelho nesta folha, o
			## contato mostraria os dois perfis idênticos e não provaria nada —
			## que é exatamente o caso que se quer julgar.
			if bool(escolha[1]):
				img.flip_x()
			img.resize(img.get_width() * ZOOM, img.get_height() * ZOOM,
				Image.INTERPOLATE_NEAREST)
			quadros.append(img)
		if quadros.is_empty():
			continue
		## Casa FIXA, e não a largura da célula deste herói.
		##
		## As folhas não têm todas a mesma largura — a do Bill vai de 128 a 151
		## conforme a pose. Montando cada linha pela largura do próprio herói, a
		## grade deixa de ter colunas: a terceira coluna de um cai onde é a
		## segunda do outro, e a folha fica ilegível justo onde ela precisa
		## comparar coluna com coluna.
		var linha := Image.create_empty(CASA * quadros.size(), CASA, false,
			quadros[0].get_format())
		for i in range(quadros.size()):
			var q: Image = quadros[i]
			var rec := Rect2i(0, 0, mini(q.get_width(), CASA),
				mini(q.get_height(), CASA))
			linha.blit_rect(q, rec, Vector2i(
				i * CASA + (CASA - rec.size.x) / 2, CASA - rec.size.y))
		linhas.append(linha)
		nomes.append(nome)

	if linhas.is_empty():
		print("nenhum herói com arte desenhada")
		get_tree().quit()
		return

	var larg: int = 0
	var alt: int = 0
	for img in linhas:
		larg = maxi(larg, img.get_width())
		alt = maxi(alt, img.get_height())
	var folha := Image.create_empty(larg, alt * linhas.size(), false,
		linhas[0].get_format())
	for i in range(linhas.size()):
		folha.blit_rect(linhas[i],
			Rect2i(0, 0, linhas[i].get_width(), linhas[i].get_height()),
			Vector2i(0, i * alt))
	folha.save_png("res://capturas/_layout/facing.png")

	print("facing.png — colunas: esquerda  direita  costas  frente")
	for i in range(nomes.size()):
		print("  linha %2d  %s" % [i + 1, nomes[i]])
	get_tree().quit()
