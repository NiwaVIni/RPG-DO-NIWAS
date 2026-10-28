extends SceneTree

## MONTANHA E RIO DÃO PARA DERIVAR? MEDE, NÃO ESCOLHE.
##
##   godot --headless --path . --script res://tools/MedeClassesNovas.gd
##
## O cliente pediu em 26/10/2026 que montanha e rio fechem. Antes de pintar uma
## célula, as contagens — porque as duas classes têm armadilha nomeada:
##
##   · nos Fiordes a conífera escura já respondeu "azul e escuro" uma vez, e foi
##     a textura que a separou da água;
##   · montanha nevada vai responder "claro como estrada", pela mesma porta por
##     onde a duna e a estrada do Âmbar não se separam por cor.
##
## ## O RIO SAI DE GRAÇA, e isto é achado e não escolha
##
## A derivação já separa água que ENCOSTA NA BORDA (mar) de água de dentro: é a
## regra que existe desde 21/10. Então **rio é a água de dentro**, sem signal
## novo nenhum. E a TRAVESSIA — "os caminhos corretos" dele — é onde a fita
## gravada cruza o rio: ponte e vau são exatamente isso, e não precisam de
## detector próprio.
##
## ## A MONTANHA NÃO SAI, e esta ferramenta não finge que sai
##
## Aqui se imprime a DISTRIBUIÇÃO de três sinais sobre o terreno que hoje anda,
## por bioma. Se nenhum separar, isso aparece como faixas que se sobrepõem, e a
## resposta é captura para o olho decidir — não limiar escolhido no escuro.

const RAIO := 2


func _initialize() -> void:
	print("== AS CLASSES NOVAS, MEDIDAS ==\n")
	print("1. O RIO: agua de dentro contra agua da borda")
	print("%-11s %8s %8s %8s %10s" % [
		"bioma", "fecha", "borda", "dentro", "na fita"])
	for macro: Dictionary in MundoMapa.MACROBIOMAS:
		var bioma := String(macro["id"])
		var m := MascaraDoMundo.mascara(bioma)
		if m.is_empty():
			continue
		var borda := _toca_a_borda(m)
		var fita := MascaraDoMundo.estrada(bioma)
		var fecha := 0
		var de_borda := 0
		var de_dentro := 0
		var dentro_na_fita := 0
		for i in m.size():
			if m[i] != 0:
				continue
			fecha += 1
			if borda[i] == 1:
				de_borda += 1
			else:
				de_dentro += 1
				if not fita.is_empty() and fita[i] == 1:
					dentro_na_fita += 1
		print("%-11s %8d %8d %8d %10d" % [
			bioma, fecha, de_borda, de_dentro, dentro_na_fita])
	print("  'dentro' sao as candidatas a RIO; 'na fita' as candidatas a TRAVESSIA.")
	print("  NOTA: a fita gravada passa por cima do fechado so onde o tracado")
	print("  pagou CUSTO_PONTE, entao 'na fita' zero quer dizer que nenhuma ponte")
	print("  foi tracada — e nao que o rio nao tenha onde ser cruzado.\n")

	## ## A PERGUNTA QUE DECIDE SE O RIO E TRABALHO OU CONTABILIDADE
	##
	## As celulas de "dentro" acima JA FECHAM — elas sao `mascara == 0` hoje.
	## Chama-las de RIO muda o rotulo e nao o mundo. O pedido do cliente ("nem
	## andar nos rios") so tem efeito onde ha agua ABERTA, e isso e outra conta:
	## pixel de cara azulada que a derivacao deixou passar. O vau do Valeclaro
	## esta aberto DE PROPOSITO e esta escrito no DEMO.bat — e por isso que esta
	## linha existe separada, em vez de eu supor que rio fechado e rio fechado.
	print("3. AGUA QUE HOJE ANDA: o que o pedido dele de fato muda")
	print("%-11s %10s %10s %8s" % ["bioma", "azulada", "azulada ABERTA", "% do mapa"])
	for macro3: Dictionary in MundoMapa.MACROBIOMAS:
		var bioma3 := String(macro3["id"])
		var tex3 := load(String(macro3["arte"])) as Texture2D
		if tex3 == null:
			continue
		var m3 := MascaraDoMundo.mascara(bioma3)
		var img3 := MascaraDoMundo.reduzir(tex3.get_image())
		var L3 := MascaraDoMundo.LARGURA
		var A3 := MascaraDoMundo.ALTURA
		var azul := 0
		var azul_aberta := 0
		for y in A3:
			for x in L3:
				var c := img3.get_pixel(x, y)
				var dominancia := 255.0 * (c.b - maxf(c.r, c.g))
				if dominancia < 12.0:
					continue
				azul += 1
				if m3[y * L3 + x] == 1:
					azul_aberta += 1
		print("%-11s %10d %10d %8.1f%%" % [bioma3, azul, azul_aberta,
			100.0 * azul_aberta / float(L3 * A3)])
	print("  azulada ABERTA e o unico lugar onde fechar o rio muda o jogo.
")

	print("2. A MONTANHA: tres sinais sobre o terreno que HOJE anda")
	print("%-11s %-10s %6s %6s %6s %6s %6s" % [
		"bioma", "sinal", "p10", "p25", "mediana", "p75", "p90"])
	for macro2: Dictionary in MundoMapa.MACROBIOMAS:
		var bioma2 := String(macro2["id"])
		var tex := load(String(macro2["arte"])) as Texture2D
		if tex == null:
			continue
		var m2 := MascaraDoMundo.mascara(bioma2)
		var img := MascaraDoMundo.reduzir(tex.get_image())
		var brilhos: Array[float] = []
		var cinzas: Array[float] = []
		var variacoes: Array[float] = []
		var L := MascaraDoMundo.LARGURA
		var A := MascaraDoMundo.ALTURA
		for y in A:
			for x in L:
				if m2[y * L + x] == 0:
					continue
				var c := img.get_pixel(x, y)
				brilhos.append(float(MascaraDoMundo.brilho(c)))
				## "Cinza" e a falta de cor: maximo menos minimo dos canais.
				## Rocha e neve sao cinzas; duna, mata e lava nao.
				cinzas.append(255.0 * (maxf(maxf(c.r, c.g), c.b)
					- minf(minf(c.r, c.g), c.b)))
				variacoes.append(_variacao(img, x, y))
		_faixa(bioma2, "brilho", brilhos)
		_faixa(bioma2, "cinzice", cinzas)
		_faixa(bioma2, "variacao", variacoes)
	print("\n  Faixas que se sobrepoem entre biomas querem dizer que o sinal NAO")
	print("  separa montanha de nada — e ai o proximo passo e captura, nao limiar.")
	quit(0)


func _faixa(bioma: String, nome: String, v: Array[float]) -> void:
	if v.is_empty():
		return
	v.sort()
	print("%-11s %-10s %6.0f %6.0f %6.0f %6.0f %6.0f" % [bioma, nome,
		v[int(v.size() * 0.10)], v[int(v.size() * 0.25)], v[v.size() / 2],
		v[int(v.size() * 0.75)], v[int(v.size() * 0.90)]])


## O desvio do brilho na vizinhanca: textura.
func _variacao(img: Image, x: int, y: int) -> float:
	var L := MascaraDoMundo.LARGURA
	var A := MascaraDoMundo.ALTURA
	var soma := 0.0
	var soma2 := 0.0
	var n := 0
	for dy in range(-RAIO, RAIO + 1):
		for dx in range(-RAIO, RAIO + 1):
			var nx := x + dx
			var ny := y + dy
			if nx < 0 or ny < 0 or nx >= L or ny >= A:
				continue
			var b := float(MascaraDoMundo.brilho(img.get_pixel(nx, ny)))
			soma += b
			soma2 += b * b
			n += 1
	if n < 2:
		return 0.0
	var media := soma / n
	return sqrt(maxf(0.0, soma2 / n - media * media))


## As celulas fechadas que se ligam a borda do mapa: o mar.
func _toca_a_borda(m: PackedByteArray) -> PackedByteArray:
	var L := MascaraDoMundo.LARGURA
	var A := MascaraDoMundo.ALTURA
	var toca := PackedByteArray()
	toca.resize(m.size())
	var fila: Array[int] = []
	for x in L:
		for y in [0, A - 1]:
			var i := int(y) * L + x
			if m[i] == 0 and toca[i] == 0:
				toca[i] = 1
				fila.append(i)
	for y in A:
		for x in [0, L - 1]:
			var i := y * L + int(x)
			if m[i] == 0 and toca[i] == 0:
				toca[i] = 1
				fila.append(i)
	while not fila.is_empty():
		var c: int = fila.pop_back()
		var cx := c % L
		var cy := c / L
		for d: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
			var nx := cx + d.x
			var ny := cy + d.y
			if nx < 0 or ny < 0 or nx >= L or ny >= A:
				continue
			var i2 := ny * L + nx
			if toca[i2] == 1 or m[i2] != 0:
				continue
			toca[i2] = 1
			fila.append(i2)
	return toca
