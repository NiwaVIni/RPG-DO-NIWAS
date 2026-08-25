class_name Pixel
extends RefCounted

## Primitivas de desenho para os sprites.
##
## Separado do `SpriteFactory` porque a diferença entre um boneco provisório e
## um sprite de jogo não está no formato das peças — está em COMO cada peça é
## sombreada. Isolar isso aqui deixou o arquivo de personagens falar só de
## anatomia e roupa, e deixou o acabamento ser melhorado num lugar só.
##
## Convenção que vale para tudo: a luz vem de CIMA e da DIREITA. Toda peça é
## sombreada por essa mesma direção — é a coerência disso, mais do que a
## quantidade de tons, que faz o conjunto parecer desenhado por uma pessoa.

const TRANSPARENTE := Color(0, 0, 0, 0)

## Contorno levemente azulado em vez de preto puro. Preto absoluto endurece o
## sprite e o descola do cenário; um roxo muito escuro lê como preto e assenta.
const CONTORNO := Color(0.086, 0.075, 0.125, 1.0)

## Direção da luz, já normalizada. x positivo = direita, y negativo = cima.
const LUZ := Vector2(0.62, -0.78)


## Rampa de tons de uma cor: sombra funda, sombra, base, luz, brilho.
## Cinco degraus é o suficiente para dar volume sem virar degradê — e degradê
## num sprite pequeno vira sujeira quando a câmera afasta.
static func rampa(base: Color) -> Array:
	return [
		base.darkened(0.42).lerp(Color(0.16, 0.14, 0.26), 0.22),
		base.darkened(0.22),
		base,
		base.lightened(0.16),
		base.lightened(0.34).lerp(Color(1, 1, 1), 0.10),
	]


## Escolhe o degrau da rampa a partir de quanto a superfície aponta para a luz.
## `n` vai de -1 (virado para longe) a 1 (de cara para a luz).
static func tom(r: Array, n: float, deslocamento := 0) -> Color:
	var i := int(round((n * 0.5 + 0.5) * 4.0)) + deslocamento
	return r[clampi(i, 0, 4)]


static func px(img: Image, x: int, y: int, c: Color) -> void:
	if x < 0 or y < 0 or x >= img.get_width() or y >= img.get_height():
		return
	img.set_pixel(x, y, c)


static func ret(img: Image, x: int, y: int, w: int, h: int, c: Color) -> void:
	for j in range(y, y + h):
		for i in range(x, x + w):
			px(img, i, j, c)


## Retângulo com volume cilíndrico: escuro nas laterais, claro no lado da luz.
## Uso em braço, perna e tronco — tudo que é aproximadamente um tubo.
static func tubo(img: Image, x: int, y: int, w: int, h: int, base: Color, virada := 0.0) -> void:
	var r := rampa(base)
	for i in range(w):
		## Posição no tubo, de -1 (borda esquerda) a 1 (borda direita).
		var u := (float(i) / maxf(float(w - 1), 1.0)) * 2.0 - 1.0
		var n := clampf(u * LUZ.x + virada, -1.0, 1.0)
		for j in range(h):
			px(img, x + i, y + j, tom(r, n))


## Esfera achatada, sombreada pela direção da luz. É a peça mais usada: cabeça,
## ombro, capuz, punho, pomo de cajado.
static func esfera(img: Image, cx: float, cy: float, rx: float, ry: float,
		base: Color, deslocamento := 0) -> void:
	var r := rampa(base)
	for j in range(int(cy - ry) - 1, int(cy + ry) + 2):
		for i in range(int(cx - rx) - 1, int(cx + rx) + 2):
			var dx := (float(i) - cx) / maxf(rx, 0.01)
			var dy := (float(j) - cy) / maxf(ry, 0.01)
			var d := dx * dx + dy * dy
			if d > 1.0:
				continue
			var n := dx * LUZ.x + dy * LUZ.y
			## Perto da borda a superfície vira para longe da câmera: escurece,
			## e é isso que arredonda a peça em vez de deixá-la de adesivo.
			n -= d * 0.45
			px(img, i, j, tom(r, clampf(n, -1.0, 1.0), deslocamento))


## Chapa plana com uma leve virada — ombreira, aba de chapéu, lâmina.
static func chapa(img: Image, cx: float, cy: float, rx: float, ry: float,
		base: Color, inclinacao := 0.0) -> void:
	var r := rampa(base)
	for j in range(int(cy - ry) - 1, int(cy + ry) + 2):
		for i in range(int(cx - rx) - 1, int(cx + rx) + 2):
			var dx := (float(i) - cx) / maxf(rx, 0.01)
			var dy := (float(j) - cy) / maxf(ry, 0.01)
			if dx * dx + dy * dy > 1.0:
				continue
			var n := clampf(dx * LUZ.x * 0.7 + inclinacao, -1.0, 1.0)
			px(img, i, j, tom(r, n))


## Trapézio: base maior embaixo. O tronco de todo mundo sai daqui.
static func tronco(img: Image, cx: float, topo: int, base_y: int,
		meia_cima: float, meia_baixo: float, cor: Color, virada := 0.0) -> void:
	var r := rampa(cor)
	for j in range(topo, base_y + 1):
		var t := float(j - topo) / maxf(float(base_y - topo), 1.0)
		var meia := lerpf(meia_cima, meia_baixo, t)
		var i0 := int(round(cx - meia))
		var i1 := int(round(cx + meia))
		for i in range(i0, i1 + 1):
			var u := (float(i - i0) / maxf(float(i1 - i0), 1.0)) * 2.0 - 1.0
			var n := clampf(u * LUZ.x + virada - t * 0.25, -1.0, 1.0)
			px(img, i, j, tom(r, n))


## Linha grossa entre dois pontos. Serve para cabo de arma e cinta.
static func linha(img: Image, a: Vector2, b: Vector2, espessura: float, cor: Color) -> void:
	var passos := int(maxf(absf(b.x - a.x), absf(b.y - a.y))) + 1
	var r := rampa(cor)
	for i in range(passos + 1):
		var p: Vector2 = a.lerp(b, float(i) / float(passos))
		var meia := espessura * 0.5
		for jy in range(int(p.y - meia), int(p.y + meia) + 1):
			for jx in range(int(p.x - meia), int(p.x + meia) + 1):
				var u := (float(jx) - p.x) / maxf(meia, 0.5)
				px(img, jx, jy, tom(r, clampf(u * LUZ.x, -1.0, 1.0)))


## --- Acabamento ---

## Contorno escuro em volta do que é opaco. Feito sobre uma cópia, senão o
## contorno recém-escrito viraria matéria-prima para mais contorno.
static func contornar(img: Image) -> void:
	var copia := img.duplicate() as Image
	for y in range(img.get_height()):
		for x in range(img.get_width()):
			if copia.get_pixel(x, y).a > 0.0:
				continue
			var tem := false
			for d: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
				var nx := x + d.x
				var ny := y + d.y
				if nx < 0 or ny < 0 or nx >= img.get_width() or ny >= img.get_height():
					continue
				if copia.get_pixel(nx, ny).a > 0.0:
					tem = true
					break
			if tem:
				img.set_pixel(x, y, CONTORNO)


## Brilho de borda: clareia um fio na quina de cima e da direita, onde a luz
## rasparia. É barato e é o que mais separa o sprite do fundo — sem isso o
## personagem "afunda" no cenário quando o chão é claro.
static func realce(img: Image, forca := 0.55) -> void:
	var copia := img.duplicate() as Image
	var l := img.get_width()
	var a := img.get_height()
	for y in range(a):
		for x in range(l):
			var c := copia.get_pixel(x, y)
			if c.a <= 0.0 or c.is_equal_approx(CONTORNO):
				continue
			## Só a quina: precisa ter vazio (ou contorno) acima OU à direita.
			var vazio_cima := y == 0 or copia.get_pixel(x, y - 1).a <= 0.0 or copia.get_pixel(x, y - 1).is_equal_approx(CONTORNO)
			var vazio_dir := x == l - 1 or copia.get_pixel(x + 1, y).a <= 0.0 or copia.get_pixel(x + 1, y).is_equal_approx(CONTORNO)
			if vazio_cima or vazio_dir:
				img.set_pixel(x, y, c.lightened(forca * (0.75 if vazio_cima and vazio_dir else 0.5)))


## Sombra de contato: escurece a fileira de baixo do corpo, onde ele encosta no
## chão. Ancorar o sprite assim é o que impede a sensação de figura colada.
static func assentar(img: Image, linhas := 3, forca := 0.30) -> void:
	var a := img.get_height()
	for y in range(maxi(0, a - linhas), a):
		var t := float(a - y) / float(linhas)
		for x in range(img.get_width()):
			var c := img.get_pixel(x, y)
			if c.a > 0.0 and not c.is_equal_approx(CONTORNO):
				img.set_pixel(x, y, c.darkened(forca * t))


## --- Primitivas minerais ---
##
## `esfera`, `tubo` e `tronco` só sabem fazer curva, e curva é o que faz tudo
## parecer a mesma criatura de longe. Quina é a outra metade do vocabulário:
## é o que separa pedra de fumaça sem depender de cor nenhuma.

## Losango. Base das criaturas de cristal e do núcleo dos elementais.
static func losango(img: Image, cx: float, cy: float, rx: float, ry: float,
		base: Color, deslocamento := 0) -> void:
	var r := rampa(base)
	for j in range(int(cy - ry) - 1, int(cy + ry) + 2):
		var t := 1.0 - absf(float(j) - cy) / maxf(ry, 0.01)
		if t <= 0.0:
			continue
		var meia := rx * t
		for i in range(int(round(cx - meia)), int(round(cx + meia)) + 1):
			var u := (float(i) - cx) / maxf(meia, 0.5)
			var w := (float(j) - cy) / maxf(ry, 0.01)
			var n := clampf(u * LUZ.x + w * LUZ.y * 0.7, -1.0, 1.0)
			px(img, i, j, tom(r, n, deslocamento))


## Bloco de pedra: retângulo com dois cantos opostos lascados. O retângulo puro
## lê como caixa de cenário; a lasca é o que o faz ler como rocha partida.
static func bloco(img: Image, x: int, y: int, w: int, h: int, base: Color,
		corte := 2, virada := 0.0) -> void:
	var r := rampa(base)
	for j in range(h):
		for i in range(w):
			if i + j < corte or (w - 1 - i) + (h - 1 - j) < corte:
				continue
			var u := (float(i) / maxf(float(w - 1), 1.0)) * 2.0 - 1.0
			var vv := (float(j) / maxf(float(h - 1), 1.0)) * 2.0 - 1.0
			var n := clampf(u * LUZ.x + vv * LUZ.y * 0.55 + virada, -1.0, 1.0)
			px(img, x + i, y + j, tom(r, n))


## Cunha triangular apontando numa direção. Chifre, presa, barbatana, espinho —
## tudo que precisa sair da silhueta e terminar em ponta.
static func cunha(img: Image, base_c: Vector2, ponta: Vector2, largura: float,
		cor: Color) -> void:
	var r := rampa(cor)
	var passos := int(base_c.distance_to(ponta)) + 1
	var eixo := (ponta - base_c).normalized()
	var perp := Vector2(-eixo.y, eixo.x)
	for i in range(passos + 1):
		var t := float(i) / float(passos)
		var c: Vector2 = base_c.lerp(ponta, t)
		var meia := largura * 0.5 * (1.0 - t)
		var k := int(meia) + 1
		for s in range(-k, k + 1):
			var q: Vector2 = c + perp * float(s)
			var n := clampf(float(s) / maxf(meia, 0.5) * (perp.x * LUZ.x + perp.y * LUZ.y)
				+ (1.0 - t) * -0.2, -1.0, 1.0)
			if absf(float(s)) > meia + 0.5:
				continue
			px(img, int(round(q.x)), int(round(q.y)), tom(r, n))
