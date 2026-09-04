extends Node

## Folha de contato do GERADOR de criaturas, sem a arte importada por cima.
##
## Existe por causa de um ponto cego que só apareceu ao acrescentar dezesseis
## famílias: a `FolhaBestiario` mostra o que o JOGO mostra, e o que o jogo mostra
## é a folha desenhada sempre que existe uma. Desenhei duas silhuetas novas
## (`alcateia` e `ossada`) e elas não apareceram em lugar nenhum daquela folha —
## a arte importada cobre as duas. Eu tinha escrito dois desenhos que ninguém,
## nem eu, jamais tinha visto.
##
## O gerador não é decoração: é o que entra em campo quando a folha não cobre a
## pose, quando o bicho não tem arquétipo, e quando alguém equipa uma arma. Se
## ele estiver quebrado, o defeito espera escondido até o dia em que aparecer.
##
## Uma linha por FORMA, e dentro dela uma coluna por posto — é a comparação que
## importa, porque o posto é o que deveria acrescentar peça à silhueta.
##
##   godot --headless --path . res://tools/FolhaFormas.tscn

const PASTA := "res://data/enemies/"

## Um representante por forma, escolhido à mão: o bicho cuja família usa aquele
## contorno e que tem os três postos, quando existe um assim.
const AMOSTRAS := [
	["eco", ["Eco Comum", "Eco Elite", "Eco Ancestral"]],
	["elemental", ["Espirito Igneo", "Espirito Glacial", "Vespa Rainha"]],
	["geleia", ["Geleiforme Comum", "Geleiforme Elite", "Geleiforme Ancestral"]],
	["colosso", ["Colosso Comum", "Colosso Elite", "Colosso Ancestral"]],
	["monolito", ["Guardiao de Pedra Comum", "Guardiao de Pedra Elite",
		"Guardiao de Pedra Ancestral"]],
	["trapaceiro", ["Trapaceiro Comum", "Trapaceiro Elite", "Trapaceiro Ancestral"]],
	["wyrm", ["Wyrm Comum", "Wyrm Elite", "Wyrm Ancestral"]],
	["mare", ["Fera da Mare Comum", "Fera da Mare Elite", "Fera da Mare Ancestral"]],
	## As duas novas. A Ossada e a Alcateia não têm "Elite" nem "Ancestral" no
	## nome — têm "Coroada" e "Alfa", que é o que `posto_de` precisou aprender.
	["alcateia", ["Filhote Faminto", "Lobo da Nevoa", "Alfa de Nevoa"]],
	["ossada", ["Ossada Rasa", "Ossada Armada", "Ossada Coroada"]],
]

const POSES := [
	["parado", SpriteFactory.FRENTE],
	["parado", SpriteFactory.COSTAS],
	["parado", SpriteFactory.PERFIL],
	["ataque", SpriteFactory.FRENTE],
	["dano", SpriteFactory.FRENTE],
]
const ZOOM := 2
const MARGEM := 6
const FUNDO := Color(0.20, 0.21, 0.26, 1.0)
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
	var colunas := AMOSTRAS[0][1].size() * POSES.size() + 1
	var larg := MARGEM + colunas * (cel_l + MARGEM)
	var alt := MARGEM + AMOSTRAS.size() * (cel_a + MARGEM)
	var folha := Image.create(larg, alt, false, Image.FORMAT_RGBA8)
	folha.fill(FUNDO)

	var faltando: Array[String] = []
	var y := MARGEM
	for par: Array in AMOSTRAS:
		var forma := String(par[0])
		var x := MARGEM
		for nome: String in par[1]:
			if not por_nome.has(nome):
				faltando.append(nome)
				x += POSES.size() * (cel_l + MARGEM)
				continue
			var u := UnitFactory.do_inimigo(por_nome[nome])
			for pose: Array in POSES:
				var tex := SpriteFactory.gerar(u, String(pose[0]), String(pose[1]))
				if tex != null:
					_colar(folha, tex.get_image(), x, y, false)
				x += cel_l + MARGEM
		## Última coluna: a silhueta do quadro de frente do posto mais alto.
		var alto_nome := String(par[1][par[1].size() - 1])
		if por_nome.has(alto_nome):
			var u2 := UnitFactory.do_inimigo(por_nome[alto_nome])
			var t2 := SpriteFactory.gerar(u2, "parado", SpriteFactory.FRENTE)
			if t2 != null:
				_fundo_claro(folha, x, y, cel_l, cel_a)
				_colar(folha, t2.get_image(), x, y, true)
		print("  %-12s %s" % [forma, ", ".join(par[1])])
		y += cel_a + MARGEM

	if not faltando.is_empty():
		printerr("Fichas ausentes: ", ", ".join(faltando))

	var destino := OS.get_user_data_dir() + "/folha_formas.png"
	if folha.save_png(destino) == OK:
		print("\nFOLHA OK -> ", destino)
	else:
		printerr("Nao gravou ", destino)
	get_tree().quit(0)


## Cola a célula ampliada. O `silhueta` chapa tudo que tem alfa em preto — é a
## coluna que responde "duas famílias diferentes ainda parecem diferentes quando
## a cor morre?", que é a única pergunta que a distância faz.
func _colar(folha: Image, img: Image, x: int, y: int, silhueta: bool) -> void:
	for j in range(img.get_height()):
		for i in range(img.get_width()):
			var c := img.get_pixel(i, j)
			if c.a <= 0.02:
				continue
			if silhueta:
				c = Color(0.06, 0.06, 0.10, 1.0)
			for dy in range(ZOOM):
				for dx in range(ZOOM):
					var px := x + i * ZOOM + dx
					var py := y + j * ZOOM + dy
					if px >= 0 and py >= 0 and px < folha.get_width() and py < folha.get_height():
						folha.set_pixel(px, py, c)


func _fundo_claro(folha: Image, x: int, y: int, w: int, h: int) -> void:
	for j in range(h):
		for i in range(w):
			if x + i < folha.get_width() and y + j < folha.get_height():
				folha.set_pixel(x + i, y + j, FUNDO_SILHUETA)
