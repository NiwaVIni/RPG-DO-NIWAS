extends Node

## TODAS as células de perfil de cada herói, viradas para a ESQUERDA como o
## campo desenha.
##
## Existe porque `FolhaFacing` olha só a pose `parado`, e uma folha importada
## não é obrigada a desenhar todas as células para o mesmo lado. O relato do
## cliente — "o Reger vira ao contrário no fim do turno" — pode vir de uma
## célula que só aparece depois de andar ou de agir, e que a folha de direções
## nunca mostrou.
##
## Cada linha é um herói. Cada casa é uma CÉLULA distinta (coluna + derivada)
## que alguma pose leva à vista de perfil; a etiqueta diz a primeira pose que
## cai nela. O desenho de toda casa tem de olhar para a ESQUERDA.
const ZOOM := 2
const CASA := Vector2i(160, 170)


func _ready() -> void:
	var linhas: Array[Image] = []
	var relato: Array[String] = []
	for nome: String in Identidades.nomes():
		var u := UnitFactory.do_personagem(nome, 8)
		var arq := ArteImportada.arquetipo_de(u)
		if arq == "":
			continue
		## A escolha do campo para "olhando para a esquerda".
		var escolha := UnitSprite3D.vista_para(Vector2i(-1, 0), 0)
		var vista := String(escolha[0])
		var espelha := bool(escolha[1])

		var vistas_celula := {}
		var quadros: Array[Image] = []
		var rotulos: Array[String] = []
		for pose: String in ArteImportada.POSE_PARA_COLUNA:
			var r := ArteImportada.resolver(arq, pose, vista)
			var coluna := int(r.get("coluna", -1))
			if coluna < 0:
				continue
			var chave := "%d@%s" % [coluna, String(r.get("derivada", ""))]
			if vistas_celula.has(chave):
				continue
			vistas_celula[chave] = pose
			var tex := ArteImportada.textura(u, pose, vista)
			if tex == null:
				continue
			## Cópia, nunca a imagem do cache. Ver `FolhaPassada`.
			var img := Image.create_empty(1, 1, false, Image.FORMAT_RGBA8)
			img.copy_from(tex.get_image())
			img.convert(Image.FORMAT_RGBA8)
			if espelha:
				img.flip_x()
			quadros.append(img)
			rotulos.append("%s c%s" % [pose, chave])

		var linha := Image.create_empty(CASA.x * maxi(1, quadros.size()), CASA.y,
			false, Image.FORMAT_RGBA8)
		linha.fill(Color(0.24, 0.29, 0.35))
		for i in range(quadros.size()):
			var q: Image = quadros[i]
			var rec := Rect2i(0, 0, mini(q.get_width(), CASA.x), mini(q.get_height(), CASA.y))
			linha.blend_rect(q, rec, Vector2i(i * CASA.x + (CASA.x - rec.size.x) / 2,
				CASA.y - rec.size.y))
		linhas.append(linha)
		relato.append("%-9s %s" % [nome, " | ".join(rotulos)])

	var larg := 0
	for l in linhas:
		larg = maxi(larg, l.get_width())
	var folha := Image.create_empty(larg, CASA.y * linhas.size(), false, Image.FORMAT_RGBA8)
	folha.fill(Color(0.16, 0.18, 0.22))
	for i in range(linhas.size()):
		folha.blit_rect(linhas[i], Rect2i(Vector2i.ZERO, linhas[i].get_size()),
			Vector2i(0, i * CASA.y))
	folha.resize(folha.get_width() * ZOOM / 2, folha.get_height() * ZOOM / 2,
		Image.INTERPOLATE_NEAREST)
	folha.save_png("res://capturas/_layout/perfis_esquerda.png")
	print("perfis_esquerda.png — cada casa tem de olhar para a ESQUERDA")
	for linha_txt in relato:
		print("  ", linha_txt)
	get_tree().quit()
