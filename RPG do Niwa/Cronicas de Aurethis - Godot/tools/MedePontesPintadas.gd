extends SceneTree

## QUANTAS PONTES A ARTE PINTA QUE O JOGO NAO DEIXA ATRAVESSAR?
##
##   godot --headless --path . --script res://tools/MedePontesPintadas.gd
##
## O cliente pintou ponte de pedra nos quatro mapas. Hoje, onde a ponte cruza
## lava, rio ou canion, a celula esta FECHADA e o jogador nao passa: **a arte
## promete uma travessia que o jogo nega**. Este numero e o tamanho dessa
## promessa falsa.
##
## ## Como uma ponte e procurada, e por que o universo e pequeno
##
## Nao se varre o mapa inteiro atras de "coisa parecida com ponte". Varre-se
## so o FECHADO — 6% a 25% do mapa, conforme o bioma — atras de celula que
## PARECA TRACO: mais clara que a vizinhanca imediata. Ponte de pedra sobre
## lava escura ou sobre agua e exatamente isso.
##
## O detector de traco e CEGO por construcao: ele acende um terco do mapa
## quando solto. Preso dentro do fechado, o universo cai para alguns milhares
## de celulas, e o que sobra ainda e TETO e nao medida — por isso a saida
## separa as manchas por tamanho e a captura sai junto. Numero de ponte sem
## captura olhada nao vale, e esta ferramenta nao finge que vale.
##
## ## O que conta como ponte, declarado antes de contar
##
## Uma mancha de celulas fechadas que parecem traco so conta como PONTE se ela
## ENCOSTA EM DOIS LADOS ABERTOS — senao e brilho de lava, espuma de onda ou
## pedra clara no meio do canion, e nenhum desses leva ninguem a lugar nenhum.
## Travessia que nao liga dois lados nao e travessia.

const RAIO := 3
const ACIMA_DA_VIZINHANCA := 10.0
const MANCHA_MINIMA := 3
const SAIDA := "res://capturas/pontes_%s.png"


func _initialize() -> void:
	print("== PONTES PINTADAS QUE O JOGO NAO DEIXA ATRAVESSAR ==\n")
	print("%-11s %8s %9s %8s %9s  %s" % [
		"bioma", "fechado", "parecem", "manchas", "LIGAM", "tamanhos das que ligam"])
	var total_pontes := 0
	for macro: Dictionary in MundoMapa.MACROBIOMAS:
		var bioma := String(macro["id"])
		var tex := load(String(macro.get("arte", ""))) as Texture2D
		if tex == null:
			continue
		var m := MascaraDoMundo.mascara(bioma)
		if m.is_empty():
			continue
		var parece := _parece_traco(tex.get_image(), m)
		var manchas := _manchas(parece)
		var ligam: Array = []
		for mancha: Array in manchas:
			if mancha.size() >= MANCHA_MINIMA and _liga_dois_lados(mancha, m):
				ligam.append(mancha.size())
		ligam.sort()
		ligam.reverse()
		total_pontes += ligam.size()
		var quantas_parecem := 0
		for i in parece.size():
			if parece[i] == 1:
				quantas_parecem += 1
		print("%-11s %8d %9d %8d %9d  %s" % [
			bioma, _conta_zeros(m), quantas_parecem, manchas.size(), ligam.size(),
			ligam if not ligam.is_empty() else "nenhuma"])
		_capturar(bioma, tex, m, parece)
	print("\nPONTES QUE LIGAM DOIS LADOS, nos quatro: %d" % total_pontes)
	print("Cada uma delas e um lugar onde a pintura mostra passagem e o jogo recusa.")
	print("TETO e nao medida: o detector e cego e as capturas em capturas/pontes_*.png")
	print("existem para o olho separar ponte de brilho de lava.")
	quit(0)


## Celula FECHADA que parece traco: mais clara que a mediana da vizinhanca.
func _parece_traco(pintura: Image, m: PackedByteArray) -> PackedByteArray:
	var img := MascaraDoMundo.reduzir(pintura)
	var L := MascaraDoMundo.LARGURA
	var A := MascaraDoMundo.ALTURA
	var e := PackedByteArray()
	e.resize(L * A)
	for y in A:
		for x in L:
			var i := y * L + x
			if m[i] != 0:
				continue
			var meu := float(MascaraDoMundo.brilho(img.get_pixel(x, y)))
			var volta: Array[float] = []
			for dy in range(-RAIO, RAIO + 1):
				for dx in range(-RAIO, RAIO + 1):
					var nx := x + dx
					var ny := y + dy
					if nx < 0 or ny < 0 or nx >= L or ny >= A or (dx == 0 and dy == 0):
						continue
					volta.append(float(MascaraDoMundo.brilho(img.get_pixel(nx, ny))))
			if volta.is_empty():
				continue
			volta.sort()
			if meu - volta[volta.size() / 2] >= ACIMA_DA_VIZINHANCA:
				e[i] = 1
	return e


## As manchas ligadas de celulas que parecem traco.
func _manchas(parece: PackedByteArray) -> Array:
	var L := MascaraDoMundo.LARGURA
	var A := MascaraDoMundo.ALTURA
	var visto := PackedByteArray()
	visto.resize(parece.size())
	var saida: Array = []
	for i in parece.size():
		if parece[i] == 0 or visto[i] == 1:
			continue
		var mancha: Array = []
		var fila: Array[int] = [i]
		visto[i] = 1
		while not fila.is_empty():
			var c: int = fila.pop_back()
			mancha.append(c)
			for d: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
				var nx := c % L + d.x
				var ny := c / L + d.y
				if nx < 0 or ny < 0 or nx >= L or ny >= A:
					continue
				var j := ny * L + nx
				if visto[j] == 0 and parece[j] == 1:
					visto[j] = 1
					fila.append(j)
		saida.append(mancha)
	return saida


## A mancha encosta em DOIS lados abertos que nao se alcancam contornando-a?
##
## A conta barata e honesta: olha os vizinhos abertos da mancha e exige pelo
## menos dois, em lados OPOSTOS da caixa dela. Ponte liga margem a margem.
func _liga_dois_lados(mancha: Array, m: PackedByteArray) -> bool:
	var L := MascaraDoMundo.LARGURA
	var A := MascaraDoMundo.ALTURA
	var minx := L
	var maxx := -1
	var miny := A
	var maxy := -1
	for c: int in mancha:
		minx = mini(minx, c % L)
		maxx = maxi(maxx, c % L)
		miny = mini(miny, c / L)
		maxy = maxi(maxy, c / L)
	var esq := false
	var dir := false
	var cima := false
	var baixo := false
	for c2: int in mancha:
		for d: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
			var nx := c2 % L + d.x
			var ny := c2 / L + d.y
			if nx < 0 or ny < 0 or nx >= L or ny >= A:
				continue
			if m[ny * L + nx] != 1:
				continue
			if nx <= minx:
				esq = true
			if nx >= maxx:
				dir = true
			if ny <= miny:
				cima = true
			if ny >= maxy:
				baixo = true
	return (esq and dir) or (cima and baixo)


func _conta_zeros(m: PackedByteArray) -> int:
	var n := 0
	for i in m.size():
		if m[i] == 0:
			n += 1
	return n


func _capturar(bioma: String, tex: Texture2D, m: PackedByteArray,
		parece: PackedByteArray) -> void:
	var img := tex.get_image().duplicate() as Image
	img.convert(Image.FORMAT_RGBA8)
	img.resize(724, 543, Image.INTERPOLATE_LANCZOS)
	var L := MascaraDoMundo.LARGURA
	var A := MascaraDoMundo.ALTURA
	for y in 543:
		for x in 724:
			var i := clampi(int(y * A / 543.0), 0, A - 1) * L \
				+ clampi(int(x * L / 724.0), 0, L - 1)
			if parece[i] == 1:
				img.set_pixel(x, y, img.get_pixel(x, y).lerp(Color(0.2, 1.0, 0.4), 0.70))
			elif m[i] == 0:
				img.set_pixel(x, y, img.get_pixel(x, y).lerp(Color(1.0, 0.2, 0.2), 0.45))
	img.save_png(ProjectSettings.globalize_path(SAIDA % bioma))
