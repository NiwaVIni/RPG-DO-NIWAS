extends Node

## As dezesseis famílias novas do bestiário, uma por linha.
##
## A pergunta que esta folha responde é a que ninguém consegue responder lendo
## a tabela: **as dezesseis chegam ao campo parecendo dezesseis coisas?**
##
## Por isso cada linha traz o mesmo bicho de dois lados:
##
##   - as três primeiras colunas são o GERADOR (`gerar`), o boneco desenhado
##     por código, que é o que entra em campo quando a folha desenhada não
##     cobre a pose;
##   - a quarta é o que o JOGO mostra (`sprite`), ou seja a arte importada
##     quando existe uma, já retintada pela cor da família;
##   - a quinta chapa a quarta em preto. É a coluna honesta: a cor morre com a
##     distância, e o que sobra é o contorno. Duas linhas iguais aqui são duas
##     famílias que o jogador não vai distinguir.
##
##   godot --headless --path . res://tools/FolhaFamiliasNovas.tscn

const PASTA := "res://data/enemies/"

## Um representante por família: o de posto mais alto, que é onde a silhueta
## mostra tudo que ela sabe desenhar.
const AMOSTRAS := [
	["Vespario", "Vespa Rainha"],
	["Rei Vespa", "Vhorn, o Rei-Vespa"],
	["Alcateia da Nevoa", "Alfa de Nevoa"],
	["Alcateia de Grahl", "Grahl, o Alfa de Nevoa"],
	["Asas da Falesia", "Grito de Asa"],
	["Wyrm Branca", "Ysbra, a Wyrm Branca"],
	["Afogados", "Timoneiro Afogado"],
	["Coroa Afogada", "A Coroa Afogada"],
	["Ossada", "Ossada Coroada"],
	["Cardume", "Peixe-Lanterna"],
	["Boca da Enseada", "A Boca da Enseada"],
	["Salteadores da Enseada", "Rompe-Cais"],
	["Contramestre", "Kaelor, o Contramestre"],
	["Fungos da Mata", "Mae-Esporo"],
	["Mae Esporo", "A Mae-Esporo Antiga"],
	["Cantor de Pedra", "O Cantor de Pedra"],
]

const POSES := [
	["parado", SpriteFactory.FRENTE],
	["parado", SpriteFactory.PERFIL],
	["ataque", SpriteFactory.FRENTE],
]
const ZOOM := 2
const MARGEM := 6
const FUNDO := Color(0.20, 0.21, 0.26, 1.0)
const FUNDO_JOGO := Color(0.26, 0.24, 0.30, 1.0)
const FUNDO_SILHUETA := Color(0.80, 0.82, 0.88, 1.0)


func _ready() -> void:
	var por_nome := {}
	var dir := DirAccess.open(PASTA)
	for arquivo in dir.get_files():
		if not arquivo.ends_with(".tres"):
			continue
		var ed := load(PASTA + arquivo) as EnemyData
		if ed != null:
			por_nome[ed.enemy_name] = ed

	var cel_l := SpriteFactory.L * ZOOM
	var cel_a := SpriteFactory.A * ZOOM
	var colunas := POSES.size() + 2
	var larg := MARGEM + colunas * (cel_l + MARGEM)
	var alt := MARGEM + AMOSTRAS.size() * (cel_a + MARGEM)
	var folha := Image.create(larg, alt, false, Image.FORMAT_RGBA8)
	folha.fill(FUNDO)

	var faltando: Array[String] = []
	var y := MARGEM
	for par: Array in AMOSTRAS:
		var familia := String(par[0])
		var nome := String(par[1])
		if not por_nome.has(nome):
			faltando.append(nome)
			y += cel_a + MARGEM
			continue
		var u := UnitFactory.do_inimigo(por_nome[nome])
		var x := MARGEM
		for pose: Array in POSES:
			var tex := SpriteFactory.gerar(u, String(pose[0]), String(pose[1]))
			if tex != null:
				_colar(folha, tex.get_image(), x, y, false)
			x += cel_l + MARGEM
		var jogo := SpriteFactory.sprite(u, "parado", SpriteFactory.FRENTE)
		if jogo != null:
			_fundo(folha, x, y, cel_l, cel_a, FUNDO_JOGO)
			_colar(folha, jogo.get_image(), x, y, false)
			x += cel_l + MARGEM
			_fundo(folha, x, y, cel_l, cel_a, FUNDO_SILHUETA)
			_colar(folha, jogo.get_image(), x, y, true)
		print("  %2d  %-24s %s" % [AMOSTRAS.find(par) + 1, familia, nome])
		y += cel_a + MARGEM

	if not faltando.is_empty():
		printerr("Fichas ausentes: ", ", ".join(faltando))

	var destino := OS.get_user_data_dir() + "/folha_familias_novas.png"
	if folha.save_png(destino) == OK:
		print("\nFOLHA OK -> ", destino)
	else:
		printerr("Nao gravou ", destino)
	get_tree().quit(0)


func _colar(folha: Image, img: Image, x: int, y: int, silhueta: bool) -> void:
	var cel_l := SpriteFactory.L * ZOOM
	var cel_a := SpriteFactory.A * ZOOM
	var fonte := img
	if img.get_width() != cel_l or img.get_height() != cel_a:
		fonte = img.duplicate()
		fonte.resize(cel_l, cel_a, Image.INTERPOLATE_NEAREST
			if cel_l >= img.get_width() else Image.INTERPOLATE_LANCZOS)
	for j in range(fonte.get_height()):
		for i in range(fonte.get_width()):
			var c := fonte.get_pixel(i, j)
			if c.a <= 0.02:
				continue
			if silhueta:
				c = Color(0.06, 0.06, 0.10, 1.0)
			var px := x + i
			var py := y + j
			if px >= 0 and py >= 0 and px < folha.get_width() and py < folha.get_height():
				folha.set_pixel(px, py, c)


func _fundo(folha: Image, x: int, y: int, w: int, h: int, cor: Color) -> void:
	for j in range(h):
		for i in range(w):
			if x + i < folha.get_width() and y + j < folha.get_height():
				folha.set_pixel(x + i, y + j, cor)
