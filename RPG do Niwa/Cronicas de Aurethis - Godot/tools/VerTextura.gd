extends Node

## Salva as texturas geradas em PNG, ampliadas, para se poder OLHAR o que o
## codigo desenhou em vez de deduzir pela cena.
##
## Existe porque uma textura errada e indistinguivel de uma luz errada quando as
## duas so aparecem juntas na tela: o calcamento saiu branco e nao havia como
## saber se a culpa era da cor da pedra ou do ambiente. Uma imagem da textura
## sozinha responde em dez segundos.
func _ready() -> void:
	var quais := {
		"paralelo": RetroTexture.paralelo(43, Color(0.25, 0.21, 0.21)),
		"passeio": RetroTexture.passeio(44, Color(0.32, 0.28, 0.26)),
		"tabua": RetroTexture.tabua(24, Color(0.26, 0.21, 0.15)),
		"laje_vila": RetroTexture.laje(1, Color(0.25, 0.21, 0.21)),
	}
	for nome: String in quais:
		var img: Image = (quais[nome] as ImageTexture).get_image()
		var m := img.get_pixel(3, 3)
		var soma := Color(0, 0, 0)
		for y in range(img.get_height()):
			for x in range(img.get_width()):
				soma += img.get_pixel(x, y)
		var n := float(img.get_width() * img.get_height())
		print("%-10s media R%.3f G%.3f B%.3f   amostra %s" % [
			nome, soma.r / n, soma.g / n, soma.b / n, m])
		img.resize(256, 256, Image.INTERPOLATE_NEAREST)
		img.save_png("res://capturas/_layout/tex_%s.png" % nome)
	get_tree().quit()
