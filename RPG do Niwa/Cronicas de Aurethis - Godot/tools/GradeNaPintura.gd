extends SceneTree

## UMA GRADE NUMERADA SOBRE A PINTURA, para marcar a mao com coordenada.
##
##   godot --headless --path . --script res://tools/GradeNaPintura.gd
##        [-- --bioma <id>]
##
## O cliente autorizou pintar montanha e travessia A MAO. "A mao" aqui nao e
## chute: e olhar a pintura e dizer em que fracao do mapa esta cada coisa. Para
## isso a pintura precisa de regua, e e so o que esta ferramenta faz — ela nao
## decide nada, nao grava camada nenhuma, so desenha linhas de 10% em 10% com
## os numeros por fora.
##
## E a ordem importa: primeiro se mede a foto, depois se desenha. Sem a grade,
## "o cone fica mais ou menos no alto a esquerda" vira um poligono errado que
## so a captura final denuncia, tres passos adiante.

const SAIDA := "res://capturas/grade_%s.png"
const LARGO := 1100
const ALTO := 825
const MARGEM := 40


func _initialize() -> void:
	var so := Snapshot.arg("--bioma", "")
	for macro: Dictionary in MundoMapa.MACROBIOMAS:
		var bioma := String(macro["id"])
		if so != "" and bioma != so:
			continue
		var tex := load(String(macro.get("arte", ""))) as Texture2D
		if tex == null:
			continue
		_grade(bioma, tex)
	quit(0)


func _grade(bioma: String, tex: Texture2D) -> void:
	var arte := tex.get_image().duplicate() as Image
	arte.convert(Image.FORMAT_RGBA8)
	arte.resize(LARGO, ALTO, Image.INTERPOLATE_LANCZOS)

	var img := Image.create(LARGO + MARGEM, ALTO + MARGEM, false, Image.FORMAT_RGBA8)
	img.fill(Color(0.05, 0.05, 0.07, 1.0))
	img.blit_rect(arte, Rect2i(0, 0, LARGO, ALTO), Vector2i(MARGEM, MARGEM))

	## Linhas de 10%, com as de 50% mais fortes: sem um eixo forte, contar
	## decimos numa grade de dez vira erro de um quadrado inteiro.
	for i in range(0, 11):
		var forte: bool = i == 5
		var cor := Color(1, 1, 1, 0.75) if forte else Color(1, 1, 1, 0.33)
		var x := MARGEM + int(LARGO * i / 10.0)
		for y in range(MARGEM, ALTO + MARGEM):
			if x < img.get_width():
				img.set_pixel(x, y, img.get_pixel(x, y).lerp(cor, cor.a))
		var y2 := MARGEM + int(ALTO * i / 10.0)
		for x2 in range(MARGEM, LARGO + MARGEM):
			if y2 < img.get_height():
				img.set_pixel(x2, y2, img.get_pixel(x2, y2).lerp(cor, cor.a))
		## O numero do decimo, desenhado como marca grossa na margem: tracos
		## contados valem mais que algarismo de 6 px, que a reducao come.
		_marcar(img, Vector2i(MARGEM + int(LARGO * i / 10.0), MARGEM / 2), i, true)
		_marcar(img, Vector2i(MARGEM / 2, MARGEM + int(ALTO * i / 10.0)), i, false)
	img.save_png(ProjectSettings.globalize_path(SAIDA % bioma))
	print("grade de %s em %s" % [bioma, SAIDA % bioma])


## `quantos` tracos de 3 px na margem, para ler o decimo sem depender de fonte.
func _marcar(img: Image, onde: Vector2i, quantos: int, horizontal: bool) -> void:
	var cor := Color(0.98, 0.86, 0.42, 1.0)
	for k in range(quantos):
		for e in range(3):
			for c in range(9):
				var p := Vector2i(onde.x + (k * 4 + e if horizontal else c - 4),
					onde.y + (c - 4 if horizontal else k * 4 + e))
				if p.x >= 0 and p.y >= 0 and p.x < img.get_width() and p.y < img.get_height():
					img.set_pixel(p.x, p.y, cor)
