extends SceneTree

## A ARTE TEM ESTRADA QUE DÊ PARA SEGUIR, OU ELA PRECISA SER INVENTADA?
##
##   godot --headless --path . --script res://tools/MedeEstradaNaPintura.gd
##
## O cliente mandou **barrar fora da estrada** e **desenhar as estradas que
## faltarem**. Antes de pintar um pixel, duas perguntas precisam de número:
##
##   1. com a estrada barrando, **quantas regiões ficam inalcançáveis?**
##   2. a pintura **tem traçado** que a camada possa seguir, ou a estrada seria
##      invenção em cima da arte do cliente?
##
## A segunda decide quem decide: seguir traçado é trabalho; inventar rodovia
## onde a arte não desenhou nenhuma é decisão dele, não minha.
##
## ## Como a estrada é procurada aqui
##
## Não por cor: já está medido que não dá — no Âmbar a estrada é rgb(181,129,79)
## e a duna rgb(198,149,99), e nenhum limiar separa as duas. O que separa é a
## FORMA: estrada é uma fita **mais clara que a vizinhança imediata**, fina e
## contínua. Então a conta é contraste local — o brilho da célula contra a
## mediana das vizinhas num raio de três — e não brilho absoluto.
##
## Isto NÃO grava nada. É medição.

const RAIO := 3
const ACIMA_DA_VIZINHANCA := 12.0


func _initialize() -> void:
	print("== A PINTURA TEM ESTRADA? ==")
	print("busca por CONTRASTE LOCAL (fita mais clara que a vizinhança), nao por cor\n")
	print("%-11s %7s %9s %10s   %s" % [
		"bioma", "estrada", "fechado", "so-estrada", "regioes alcancaveis a pe"])
	for macro: Dictionary in MundoMapa.MACROBIOMAS:
		var bioma := String(macro["id"])
		var tex := load(String(macro["arte"])) as Texture2D
		if tex == null:
			continue
		var fechado := MascaraDoMundo.mascara(bioma)
		var estrada := _estrada_da_pintura(tex.get_image(), fechado)
		var n := MascaraDoMundo.LARGURA * MascaraDoMundo.ALTURA

		## "So-estrada": o mundo como ficaria com a regra do cliente — anda-se
		## na estrada e em mais nada.
		var so_estrada := PackedByteArray()
		so_estrada.resize(n)
		var quantas := 0
		for i in n:
			so_estrada[i] = 1 if estrada[i] == 1 else 0
			if estrada[i] == 1:
				quantas += 1

		var alcance := _alcancaveis(bioma, so_estrada)
		var ids := MundoMapa.regioes_do_bioma(bioma)
		print("%-11s %6.1f%% %8.1f%% %9.1f%%   %d de %d  %s" % [
			bioma, 100.0 * quantas / n,
			100.0 * MascaraDoMundo.fracao_de(fechado),
			100.0 * quantas / n,
			alcance.size(), ids.size(),
			"" if alcance.size() == ids.size() else "FALTAM: %s" % [_faltando(ids, alcance)]])

	## ## AS DUAS FRACOES, E NENHUMA DELAS E CIRCULAR (pergunta do Diretor, 26/10)
	##
	## A conta do `TracaEstradas` ("82% a 95% segue traco") pergunta ao caminho o
	## que o caminho foi escolhido para ser: ele foi tracado POR custo baixo em
	## cima de traco, logo seguir traco esta garantido. Ela esta anotada como
	## circular na propria ferramenta.
	##
	## Estas duas nao se perguntam ao caminho, e sao DUAS porque medem coisas
	## diferentes e podem discordar:
	##
	##   A) do TRACO PINTADO, quanto a fita gravada cobre? Fracao baixa quer
	##      dizer que a malha minima jogou estrada desenhada fora.
	##   B) da FITA GRAVADA, quanto tem traco pintado embaixo? Fracao baixa quer
	##      dizer que a fita foi INVENTADA em cima da arte do cliente.
	##
	## O detector e CEGO por construcao — acende por claridade local e pega um
	## terco do mapa —, entao (A) e PISO e (B) e TETO, e as duas estao escritas
	## como tal. O olho do Diretor ja confirmou que o excesso do detector e
	## cegueira dele, nao invencao nossa.
	print("
== AS DUAS FRACOES DA ESTRADA ==")
	print("%-11s %9s %9s   %s" % ["bioma", "A) traco", "B) fita", "o que cada uma diz"])
	for macro2: Dictionary in MundoMapa.MACROBIOMAS:
		var bioma2 := String(macro2["id"])
		var tex2 := load(String(macro2["arte"])) as Texture2D
		if tex2 == null:
			continue
		var fita := MascaraDoMundo.estrada(bioma2)
		if fita.is_empty():
			print("%-11s   (sem camada de estrada)" % bioma2)
			continue
		var fechado2 := MascaraDoMundo.mascara(bioma2)
		var traco := _estrada_da_pintura(tex2.get_image(), fechado2)
		var so_traco := 0
		var traco_coberto := 0
		var so_fita := 0
		var fita_com_traco := 0
		for i2 in fita.size():
			if traco[i2] == 1:
				so_traco += 1
				if fita[i2] == 1:
					traco_coberto += 1
			if fita[i2] == 1:
				so_fita += 1
				if traco[i2] == 1:
					fita_com_traco += 1
		print("%-11s %8.1f%% %8.1f%%   traco %d cel, fita %d cel" % [
			bioma2,
			100.0 * traco_coberto / maxf(1.0, float(so_traco)),
			100.0 * fita_com_traco / maxf(1.0, float(so_fita)),
			so_traco, so_fita])
	print("(A) e PISO e (B) e TETO: o detector e cego e acende demais.")

	quit(0)


## As células que parecem estrada: mais claras que a vizinhança e abertas.
func _estrada_da_pintura(pintura: Image, fechado: PackedByteArray) -> PackedByteArray:
	var img := MascaraDoMundo.reduzir(pintura)
	var L := MascaraDoMundo.LARGURA
	var A := MascaraDoMundo.ALTURA
	var e := PackedByteArray()
	e.resize(L * A)
	for y in A:
		for x in L:
			var i := y * L + x
			if not fechado.is_empty() and fechado[i] == 0:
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
			var mediana := volta[volta.size() / 2]
			if meu - mediana >= ACIMA_DA_VIZINHANCA:
				e[i] = 1
	return e


## Que regiões se alcançam a pé neste mundo, partindo da primeira.
func _alcancaveis(bioma: String, andavel: PackedByteArray) -> Array[String]:
	var L := MascaraDoMundo.LARGURA
	var A := MascaraDoMundo.ALTURA
	var ids := MundoMapa.regioes_do_bioma(bioma)
	var saida: Array[String] = []
	if ids.is_empty():
		return saida
	var alvo := {}
	for id: String in ids:
		var p: Vector2 = MundoMapa.REGIOES[id]["pos"]
		var cx := clampi(int(p.x * L), 0, L - 1)
		var cy := clampi(int(p.y * A), 0, A - 1)
		alvo[id] = cy * L + cx
	var raiz: int = int(alvo[ids[0]])
	var visto := {raiz: true}
	var fila: Array[int] = [raiz]
	while not fila.is_empty():
		var c: int = fila.pop_back()
		for d: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
			var nx := c % L + d.x
			var ny := c / L + d.y
			if nx < 0 or ny < 0 or nx >= L or ny >= A:
				continue
			var j := ny * L + nx
			if andavel[j] == 1 and not visto.has(j):
				visto[j] = true
				fila.append(j)
	for id: String in ids:
		if visto.has(int(alvo[id])):
			saida.append(id)
	return saida


func _faltando(ids: Array, alcance: Array) -> Array[String]:
	var fora: Array[String] = []
	for id: String in ids:
		if not alcance.has(id):
			fora.append(id)
	return fora
