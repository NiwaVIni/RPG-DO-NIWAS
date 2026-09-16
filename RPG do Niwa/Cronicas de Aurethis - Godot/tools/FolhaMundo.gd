extends Node

## Desenha o mapa-múndi: as doze regiões, as rotas entre elas e o que cada uma
## exige. É a folha que responde de olho o que os testes respondem em número.
##
##   godot --headless --path . res://tools/FolhaMundo.tscn
##
## O teste prova que o mundo ABRE (nenhuma região fica trancada). Ele não prova
## que o mundo é bem desenhado — se tudo depende de um gargalo, se metade das
## regiões é folha de árvore, se a ordem faz sentido geográfico. Isso é olho, e
## é para isso que a imagem existe.
##
## A cor da rota diz o MEIO: a pé é claro, e cada meio ganho depois é mais
## quente. Assim dá para ver de longe onde o mundo se fecha e onde ele abre.

const CEL := 92
const MARGEM := 60
const RAIO := 20

const COR_FUNDO := Color(0.11, 0.12, 0.16)
const COR_TEXTO := Color(0.92, 0.92, 0.95)
const COR_FRACA := Color(0.55, 0.57, 0.64)
const COR_MEIO := {
	"a_pe": Color(0.60, 0.66, 0.74),
	"barca": Color(0.36, 0.72, 0.82),
	"corda": Color(0.92, 0.72, 0.34),
	"tunel": Color(0.82, 0.44, 0.40),
}
## Região que o grupo alcança só a pé — pintada mais clara, para a primeira
## metade da campanha se distinguir do resto num olhar.
const COR_INICIAL := Color(0.72, 0.78, 0.86)
const COR_TARDIA := Color(0.44, 0.42, 0.52)


func _ready() -> void:
	var w := 12 * CEL + MARGEM * 2
	var h := 8 * CEL + MARGEM * 2
	var img := Image.create(w, h, false, Image.FORMAT_RGBA8)
	img.fill(COR_FUNDO)

	var a_pe := MundoMapa.alcancaveis([])

	## Rotas primeiro, para os pontos ficarem por cima delas.
	for r: Dictionary in MundoMapa.ROTAS:
		var a := _centro(String(r["de"]))
		var b := _centro(String(r["para"]))
		var cor: Color = COR_MEIO.get(String(r["meio"]), COR_FRACA)
		_linha(img, a, b, cor, 3)
		## O custo, no meio da rota.
		_texto(img, (a + b) / 2 + Vector2i(0, -10), str(int(r["custo"])), cor)

	for id: String in MundoMapa.REGIOES:
		var c := _centro(id)
		var cheia: Color = COR_INICIAL if a_pe.has(id) else COR_TARDIA
		_disco(img, c, RAIO, cheia)
		_disco(img, c, RAIO - 5, COR_FUNDO.lerp(cheia, 0.35))
		## Quantos campos a região tem, dentro do ponto.
		var n: int = (MundoMapa.REGIOES[id]["campos"] as Array).size()
		_texto(img, c + Vector2i(-3, -3), str(n), COR_TEXTO)
		_texto(img, c + Vector2i(-RAIO, RAIO + 6),
			String(MundoMapa.REGIOES[id]["nome"]), COR_TEXTO)

	var destino := "user://folha_mundo.png"
	var erro := img.save_png(destino)
	if erro == OK:
		print("FOLHA OK -> ", ProjectSettings.globalize_path(destino))
	else:
		printerr("FOLHA FALHOU ", erro)

	_relatorio()
	get_tree().quit(0 if erro == OK else 1)


## O texto do mundo em linha de comando, que é o que se lê rápido.
func _relatorio() -> void:
	print("\n=== o mundo, região por região ===")
	var a_pe := MundoMapa.alcancaveis([])
	for id: String in MundoMapa.REGIOES:
		var r: Dictionary = MundoMapa.REGIOES[id]
		print("\n  %-9s %s%s" % [id, String(r["nome"]),
			"" if a_pe.has(id) else "   (exige meio de travessia)"])
		print("            campos: %s" % ", ".join(r["campos"]))
		for rota: Dictionary in MundoMapa.rotas_de(id):
			print("            -> %-9s %-16s %s, custo %d" % [
				rota["para"], rota["nome"],
				String(MundoMapa.MEIOS[rota["meio"]]["nome"]), int(rota["custo"])])
	print("\n  regiões a pé: %d de %d" % [a_pe.size(), MundoMapa.REGIOES.size()])
	print("  trancadas: %s" % ("nenhuma"
		if MundoMapa.regioes_trancadas().is_empty()
		else ", ".join(MundoMapa.regioes_trancadas())))


func _centro(id: String) -> Vector2i:
	## `pos` virou fração da pintura (0 a 1) com o mundo do Codex; a folha
	## espalha isso numa grade de 12 por 8 casas, como antes.
	var p: Vector2 = MundoMapa.REGIOES[id]["pos"]
	return Vector2i(MARGEM + int(p.x * 11.0 * CEL), MARGEM + int(p.y * 7.0 * CEL))


func _disco(img: Image, c: Vector2i, raio: int, cor: Color) -> void:
	for y in range(-raio, raio + 1):
		for x in range(-raio, raio + 1):
			if x * x + y * y > raio * raio:
				continue
			var p := c + Vector2i(x, y)
			if p.x >= 0 and p.y >= 0 and p.x < img.get_width() and p.y < img.get_height():
				img.set_pixelv(p, cor)


func _linha(img: Image, a: Vector2i, b: Vector2i, cor: Color, grossura: int) -> void:
	var passos: int = maxi(absi(b.x - a.x), absi(b.y - a.y))
	if passos == 0:
		return
	for i in range(passos + 1):
		var t := float(i) / float(passos)
		var p := Vector2i(roundi(lerpf(a.x, b.x, t)), roundi(lerpf(a.y, b.y, t)))
		for dy in range(-grossura, grossura + 1):
			for dx in range(-grossura, grossura + 1):
				var q := p + Vector2i(dx, dy)
				if q.x >= 0 and q.y >= 0 and q.x < img.get_width() and q.y < img.get_height():
					img.set_pixelv(q, cor)


## Texto em fonte de blocos 3x5. O construtor não tem fonte, e puxar uma só
## para uma folha de conferência seria trazer um recurso para dentro do jogo
## por causa de uma imagem que só a equipe olha.
const GLIFOS := {
	"0": ["111", "101", "101", "101", "111"], "1": ["010", "110", "010", "010", "111"],
	"2": ["111", "001", "111", "100", "111"], "3": ["111", "001", "111", "001", "111"],
	"4": ["101", "101", "111", "001", "001"], "5": ["111", "100", "111", "001", "111"],
	"6": ["111", "100", "111", "101", "111"], "7": ["111", "001", "010", "010", "010"],
	"8": ["111", "101", "111", "101", "111"], "9": ["111", "101", "111", "001", "111"],
	"A": ["111", "101", "111", "101", "101"], "B": ["110", "101", "110", "101", "110"],
	"C": ["111", "100", "100", "100", "111"], "D": ["110", "101", "101", "101", "110"],
	"E": ["111", "100", "111", "100", "111"], "F": ["111", "100", "111", "100", "100"],
	"G": ["111", "100", "101", "101", "111"], "H": ["101", "101", "111", "101", "101"],
	"I": ["111", "010", "010", "010", "111"], "J": ["001", "001", "001", "101", "111"],
	"K": ["101", "101", "110", "101", "101"], "L": ["100", "100", "100", "100", "111"],
	"M": ["101", "111", "111", "101", "101"], "N": ["101", "111", "111", "111", "101"],
	"O": ["111", "101", "101", "101", "111"], "P": ["111", "101", "111", "100", "100"],
	"Q": ["111", "101", "101", "111", "001"], "R": ["111", "101", "110", "101", "101"],
	"S": ["111", "100", "111", "001", "111"], "T": ["111", "010", "010", "010", "010"],
	"U": ["101", "101", "101", "101", "111"], "V": ["101", "101", "101", "101", "010"],
	"W": ["101", "101", "111", "111", "101"], "X": ["101", "101", "010", "101", "101"],
	"Y": ["101", "101", "010", "010", "010"], "Z": ["111", "001", "010", "100", "111"],
	" ": ["000", "000", "000", "000", "000"], ".": ["000", "000", "000", "000", "010"],
	"-": ["000", "000", "111", "000", "000"],
}


func _texto(img: Image, canto: Vector2i, texto: String, cor: Color) -> void:
	var x := canto.x
	for ch in texto.to_upper():
		var g: Variant = GLIFOS.get(ch, GLIFOS[" "])
		for ly in range(5):
			var linha: String = (g as Array)[ly]
			for lx in range(3):
				if linha[lx] != "1":
					continue
				for sy in range(2):
					for sx in range(2):
						var p := Vector2i(x + lx * 2 + sx, canto.y + ly * 2 + sy)
						if p.x >= 0 and p.y >= 0 and p.x < img.get_width() \
								and p.y < img.get_height():
							img.set_pixelv(p, cor)
		x += 8
