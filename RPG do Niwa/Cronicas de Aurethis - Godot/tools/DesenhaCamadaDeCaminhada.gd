extends SceneTree

## DESENHA O RASCUNHO da camada de caminhada dos quatro biomas.
##
##   godot --headless --path . --script res://tools/DesenhaCamadaDeCaminhada.gd
##
## O contrato está no cabeçalho de `scripts/mundo/MascaraDoMundo.gd`: um PNG por
## bioma ao lado da pintura, `<arte>_caminho.png`, **181 x 135**, um canal lido
## com corte em 128 — **escuro fecha, claro anda**.
##
## Isto gera o RASCUNHO, que é corrigido depois contra a pintura. O rascunho não
## é a derivação crua: ele acrescenta a regra que a derivação não tinha e que é
## a diferença entre "água" e "mar".
##
## ## A REGRA NOVA: o mar é a água que ENCOSTA NA BORDA
##
## A derivação por cor achava água em todo lugar escuro e azulado — e, nos
## Fiordes, **a conífera escura responde sim aos dois critérios**: azul domina e
## é escura. Daí os 23% de floresta pintada de mar, colada na estrada.
##
## Num mapa-múndi o mar é uma coisa só e ele toca a moldura da pintura. Então o
## rascunho mantém apenas os corpos de água **conectados à borda** e devolve à
## terra todo o resto — a conífera, a sombra do cânion, o telhado azul. Lago de
## verdade cai junto, e isso é DECLARADO: lago se repõe à mão na correção, que é
## mais barato do que separar lago de sombra por cor.
##
## O que sai daqui ainda não entra no jogo: `MascaraDoMundo` só lê o arquivo
## depois de o Diretor conferir os quatro com o olho.

const SAIDA_SUFIXO := "_caminho.png"
const CONFERENCIA := "res://capturas/camada_de_caminhada"


func _initialize() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(CONFERENCIA))
	print("== RASCUNHO DA CAMADA DE CAMINHADA ==")
	print("%-11s %8s %8s %8s   %s" % [
		"bioma", "cru", "so mar", "devolvido", "arquivo"])
	for macro: Dictionary in MundoMapa.MACROBIOMAS:
		var bioma := String(macro["id"])
		var caminho_arte := String(macro["arte"])
		var tex := load(caminho_arte) as Texture2D
		if tex == null:
			push_error("sem pintura para " + bioma)
			continue

		var cru := MascaraDoMundo.derivar(tex.get_image())
		_acrescentar_agua_clara(cru, tex.get_image())
		## A ORDEM, e ela custou duas tentativas:
		##
		## 1. com a textura DEPOIS do abismo, ela **reabria a lava** — o veio é
		##    claro no meio e escuro na borda, ou seja textura altíssima —, e o
		##    mapa saía com os rios limpos mesmo com a regra da lava correta;
		## 2. com a textura ANTES, o Véu Rubro fechou **92%**: a regra do abismo
		##    sozinha come o basalto inteiro, e era a textura que vinha
		##    aparando a rocha e deixando só os fossos lisos.
		##
		## Então a textura roda DEPOIS (ela é o aparo do abismo, além de separar
		## mar de mata) e a lava é **reposta** em seguida: é a única coisa que
		## nenhuma outra regra pode desfazer.
		_acrescentar_abismo(cru, tex.get_image())
		_tirar_o_que_e_textura(cru, tex.get_image())
		_tirar_respingo(cru)
		_repor_lava(cru)
		var so_mar := _so_o_que_encosta_na_borda(cru)
		var antes := MascaraDoMundo.fracao_de(cru)
		var depois := MascaraDoMundo.fracao_de(so_mar)

		_camada[bioma] = so_mar
		var destino := caminho_arte.get_basename() + SAIDA_SUFIXO
		_gravar(so_mar, destino)
		_conferir(bioma, tex, so_mar)
		print("%-11s %7.1f%% %7.1f%% %7.1f%%   %s" % [
			bioma, antes * 100.0, depois * 100.0, (antes - depois) * 100.0,
			destino.get_file()])
	print("\nconferencia visual em %s (magenta = fecha)" % CONFERENCIA)
	print("\n== AS REGIOES CAEM EM CELULA ABERTA? ==")
	print("(a cobranca que ja existe para Valeclaro, aplicada aos quatro)")
	var presas: Array[String] = []
	for macro: Dictionary in MundoMapa.MACROBIOMAS:
		var bioma := String(macro["id"])
		var m: PackedByteArray = _camada.get(bioma, PackedByteArray())
		if m.is_empty():
			continue
		var fora: Array[String] = []
		for id: String in MundoMapa.regioes_do_bioma(bioma):
			var p: Vector2 = MundoMapa.REGIOES[id]["pos"]
			var cx := clampi(int(p.x * MascaraDoMundo.LARGURA), 0, MascaraDoMundo.LARGURA - 1)
			var cy := clampi(int(p.y * MascaraDoMundo.ALTURA), 0, MascaraDoMundo.ALTURA - 1)
			if m[cy * MascaraDoMundo.LARGURA + cx] == 0:
				fora.append(id)
		presas.append_array(fora)
		print("%-11s %d regioes, %d em celula FECHADA %s" % [
			bioma, MundoMapa.regioes_do_bioma(bioma).size(), fora.size(),
			fora if not fora.is_empty() else ""])
	print("TOTAL preso: %d" % presas.size())
	quit(0)


## A TERCEIRA REGRA: a água CLARA também é água.
##
## A derivação do jogo pede "azul domina E é escura", e por isso enxerga o mar
## de Valeclaro e não enxerga **o rio turquesa do cânion do Âmbar nem o poço do
## oásis**, que são claros. No Véu Rubro acontece o mesmo com o lago do meio.
## Medido: os dois biomas fecham **0,0%** pela derivação — a cor não é
## imprecisa ali, é inerte.
##
## A camada é um ARQUIVO, não a derivação: ela pode usar uma regra melhor,
## porque quem confere é o olho e não o limiar. Aqui o teste de água clara é
## "azul e verde bem acima do vermelho" — a assinatura de turquesa —, com um
## piso de brilho para não pegar a sombra azulada que a outra regra já trata.
const AZUL_SOBRE_VERMELHO := 24
const VERDE_SOBRE_VERMELHO := 16
const BRILHO_DE_AGUA_CLARA := 110


## E a conta é feita na ARTE EM TAMANHO CHEIO, não na redução.
##
## O rio do cânion do Âmbar tem uma ou duas células de largura na grade de
## 181 x 135, e a arte é 8x isso: reduzir primeiro mistura a água com a rocha
## das bordas e o turquesa **desaparece na média**. Medido: pela redução, Âmbar
## e Véu Rubro fecham 0,0% com esta regra também. Contando pixel a pixel no
## bloco de 8 x 8 e fechando a célula quando metade dele é água, o rio
## sobrevive.
## RETOQUE 2 (12/10): era 0,5 e o poço do oásis do Âmbar ficava aberto — ele
## tem três células e a borda de pedra come metade de cada uma. Com um terço, o
## poço fecha; a duna não entra por não ser turquesa em fração nenhuma.
const PEDACO_DE_AGUA := 0.33


func _acrescentar_agua_clara(m: PackedByteArray, pintura: Image) -> void:
	var img := pintura.duplicate() as Image
	img.convert(Image.FORMAT_RGBA8)
	var L := MascaraDoMundo.LARGURA
	var A := MascaraDoMundo.ALTURA
	var px := img.get_width() / float(L)
	var py := img.get_height() / float(A)
	for y in A:
		for x in L:
			if m[y * L + x] == 0:
				continue
			var x0 := int(x * px)
			var y0 := int(y * py)
			var x1 := mini(int((x + 1) * px), img.get_width())
			var y1 := mini(int((y + 1) * py), img.get_height())
			var agua := 0
			var n := 0
			for yy in range(y0, y1):
				for xx in range(x0, x1):
					var c := img.get_pixel(xx, yy)
					var r := int(c.r * 255.0)
					var g := int(c.g * 255.0)
					var b := int(c.b * 255.0)
					n += 1
					if b - r >= AZUL_SOBRE_VERMELHO and g - r >= VERDE_SOBRE_VERMELHO \
							and MascaraDoMundo.brilho(c) >= BRILHO_DE_AGUA_CLARA:
						agua += 1
			if n > 0 and float(agua) / n >= PEDACO_DE_AGUA:
				m[y * L + x] = 0


## A QUARTA REGRA, e ela é para os dois biomas onde ÁGUA NÃO É A BARREIRA.
##
## Medido na arte em tamanho cheio: pixels com azul acima do vermelho são
## **22% em Valeclaro e 62% nos Fiordes**, contra **1,9% no Âmbar e 0,6% no Véu
## Rubro**. Nesses dois a água não é o assunto — mesmo detectada com perfeição,
## ela fecharia meio por cento do mapa. O que barra ali é **o abismo do cânion**
## e **os fossos de basalto**, e o cabeçalho de `MascaraDoMundo` já tinha a
## medida da cor: estrada rgb(181,129,79), duna rgb(198,149,99), **fundo do
## abismo rgb(119,83,58)**. A estrada e a duna não se separam por cor; o fundo
## do abismo se separa por BRILHO.
##
## Então, só onde a água é irrelevante, fecha-se o que é escuro demais para ser
## chão de andar. O limiar fica entre o abismo medido (119) e a estrada (181).
const AGUA_IRRELEVANTE := 0.02
const BRILHO_DE_ABISMO := 140
const LAVA_SOBRE_AZUL := 150
const LAVA_VERMELHO_MINIMO := 170
## Um quarto da célula basta: lava é sinal forte e veio fino.
const PEDACO_DE_LAVA := 0.25


## As células de lava da pintura em curso, para nenhuma regra posterior as
## reabrir. Andar dentro de um rio de lava é o erro mais visível que um mapa
## pode ter, e ele não se resolve por prioridade de regra: resolve-se repondo.
var _lava: Array[int] = []
## A camada de cada bioma, guardada para a cobrança das regiões no fim.
var _camada := {}


## RETOQUE 3 (12/10): o RESPINGO sai.
##
## Nos dois mapas escuros sobrava pedra em sombra fechada em manchinhas de duas
## ou três células, espalhadas pela encosta. Em campo isso é o pior tipo de
## parede — invisível, no meio do caminho, e o jogador não tem o que culpar. O
## corte é o mesmo `MANCHA_MINIMA` que a derivação já usa para o mesmo
## problema, para não haver dois números dizendo a mesma coisa.
##
## Roda ANTES de repor a lava: veio fino de lava tem poucas células e seria
## varrido junto.
func _tirar_respingo(m: PackedByteArray) -> void:
	var L := MascaraDoMundo.LARGURA
	var A := MascaraDoMundo.ALTURA
	var visto := {}
	for i in m.size():
		if m[i] == 1 or visto.has(i):
			continue
		var corpo: Array[int] = []
		var fila: Array[int] = [i]
		visto[i] = true
		while not fila.is_empty():
			var c: int = fila.pop_back()
			corpo.append(c)
			for d: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
				var nx := c % L + d.x
				var ny := c / L + d.y
				if nx < 0 or ny < 0 or nx >= L or ny >= A:
					continue
				var j := ny * L + nx
				if m[j] == 0 and not visto.has(j):
					visto[j] = true
					fila.append(j)
		if corpo.size() < MascaraDoMundo.MANCHA_MINIMA:
			for c2: int in corpo:
				m[c2] = 1


func _repor_lava(m: PackedByteArray) -> void:
	for i: int in _lava:
		m[i] = 0
	_lava.clear()


## Que fatia desta célula é lava, contada na arte em tamanho cheio.
func _pedaco_de_lava(pintura: Image, cx: int, cy: int) -> float:
	var img := pintura
	var px := img.get_width() / float(MascaraDoMundo.LARGURA)
	var py := img.get_height() / float(MascaraDoMundo.ALTURA)
	var x0 := int(cx * px)
	var y0 := int(cy * py)
	var x1 := mini(int((cx + 1) * px), img.get_width())
	var y1 := mini(int((cy + 1) * py), img.get_height())
	var lava := 0
	var n := 0
	for yy in range(y0, y1):
		for xx in range(x0, x1):
			var c := img.get_pixel(xx, yy)
			n += 1
			if int(c.r * 255.0) - int(c.b * 255.0) >= LAVA_SOBRE_AZUL \
					and int(c.r * 255.0) >= LAVA_VERMELHO_MINIMO:
				lava += 1
	return 0.0 if n == 0 else float(lava) / n


func _acrescentar_abismo(m: PackedByteArray, pintura: Image) -> void:
	var img := pintura.duplicate() as Image
	img.convert(Image.FORMAT_RGBA8)
	## Só entra onde a água não dá conta: senão este corte fecharia a sombra da
	## mata em Valeclaro e a rocha molhada dos Fiordes.
	var azulado := 0
	var total := 0
	for y in range(0, img.get_height(), 4):
		for x in range(0, img.get_width(), 4):
			var c0 := img.get_pixel(x, y)
			total += 1
			if int(c0.b * 255.0) - int(c0.r * 255.0) >= 10:
				azulado += 1
	if total == 0 or float(azulado) / total > AGUA_IRRELEVANTE:
		return

	var reduzida := MascaraDoMundo.reduzir(pintura)
	var cheia := pintura.duplicate() as Image
	cheia.convert(Image.FORMAT_RGBA8)
	var L := MascaraDoMundo.LARGURA
	for y in MascaraDoMundo.ALTURA:
		for x in L:
			var c := reduzida.get_pixel(x, y)
			if MascaraDoMundo.brilho(c) < BRILHO_DE_ABISMO:
				m[y * L + x] = 0
			## A LAVA, e ela é a companheira obrigatória da regra do abismo.
			##
			## A regra de cima fecha "o que é escuro demais para ser chão" — e a
			## lava é **a coisa mais clara da pintura**, então aquele critério a
			## deixa passar POR CONSTRUÇÃO. O mapa saía com os rios de lava
			## abertos e o jogador atravessando a pé: o erro mais visível que um
			## mapa pode ter, e nenhuma conclusão anterior sobre "a barreira
			## funcional é o basalto" sobrevive a essa tela.
			##
			## Os números que separam lava de areia, medidos nas duas pinturas:
			## com `r - b >= 150` e `r >= 170`, o Véu Rubro fecha **3,04%** e o
			## Âmbar **0,02%** — ou seja, a duna alaranjada não é pega. Com o
			## corte em 120 o Âmbar iria a 7% e a regra comeria deserto.
			##
			## E a conta é na ARTE CHEIA, pelo mesmo motivo do rio do cânion: o
			## veio de lava tem uma célula de largura, e a média do bloco com o
			## basalto escuro em volta derruba o vermelho abaixo do corte —
			## rgb(255,100,20) misturado meio a meio com rgb(40,35,30) vira
			## rgb(147,67,25), que não é lava para nenhuma regra. Na primeira
			## tentativa a lava continuou aberta exatamente por isso.
			elif _pedaco_de_lava(cheia, x, y) >= PEDACO_DE_LAVA:
				m[y * L + x] = 0
				_lava.append(y * L + x)


## A SEGUNDA REGRA NOVA: água é LISA, floresta é TEXTURA.
##
## A cor sozinha não separa mar de conífera nos Fiordes — pinheiro na sombra é
## azulado e escuro, que é a definição de água por cor, e metade dele encosta na
## borda, então nem a regra do mar o tira. Mas a pintura dá outro sinal, e este
## não depende de paleta nenhuma: **o mar é uma superfície lisa e a mata é um
## picotado de copas**. Medindo a variação dentro da célula na arte em tamanho
## cheio, as duas se separam sem escolher cor a dedo.
##
## O limiar está em `VARIACAO_DE_MATA`, e a conta é o desvio médio do brilho
## dentro do bloco de 8 x 8 pixels que cada célula ocupa na arte.
const VARIACAO_DE_MATA := 16.0
## Acima disto a célula é azul demais para ser mata, e a regra da textura não a
## derruba. O valor é MEDIDO e não escolhido: com o dobro do `AZUL_MINIMO` (16)
## a conífera inteira voltava — Fiordes saltou de 13,8% para 24,3% e Valeclaro
## de 9,8% para 15,7%, ou seja a isenção devolveu a floresta que a regra tinha
## acabado de tirar. O corte real está acima da conífera e abaixo do mar.
const AZUL_DE_AGUA_MESMO := 40


func _tirar_o_que_e_textura(m: PackedByteArray, pintura: Image) -> void:
	var L := MascaraDoMundo.LARGURA
	var A := MascaraDoMundo.ALTURA
	var img := pintura.duplicate() as Image
	img.convert(Image.FORMAT_RGBA8)
	var reduzida := MascaraDoMundo.reduzir(pintura)
	var px := img.get_width() / float(L)
	var py := img.get_height() / float(A)
	for y in A:
		for x in L:
			var i := y * L + x
			if m[i] == 1:
				continue
			var x0 := int(x * px)
			var y0 := int(y * py)
			var x1 := mini(int((x + 1) * px), img.get_width())
			var y1 := mini(int((y + 1) * py), img.get_height())
			var soma := 0.0
			var n := 0
			for yy in range(y0, y1):
				for xx in range(x0, x1):
					soma += float(MascaraDoMundo.brilho(img.get_pixel(xx, yy)))
					n += 1
			if n == 0:
				continue
			var media := soma / n
			var desvio := 0.0
			for yy in range(y0, y1):
				for xx in range(x0, x1):
					desvio += absf(float(MascaraDoMundo.brilho(img.get_pixel(xx, yy))) - media)
			if desvio / n <= VARIACAO_DE_MATA:
				continue
			## RETOQUE 1 (12/10): a textura NAO derruba o que e azul demais
			## para ser mata. O rio gelado do centro dos Fiordes ficava aberto
			## porque o gelo e picotado — textura altissima — e a regra o
			## devolvia a terra junto com a conifera. Agua de verdade continua
			## azul mesmo quando quebrada; conifera na sombra fica na faixa de
			## baixo. O corte e o dobro do `AZUL_MINIMO` da classe.
			if MascaraDoMundo.dominancia_azul(reduzida.get_pixel(x, y)) \
					>= AZUL_DE_AGUA_MESMO:
				continue
			m[i] = 1


## Quantas células um corpo de água precisa ter para valer como LAGO e ficar,
## mesmo sem tocar a borda. Abaixo disto é respingo: sombra, telhado, poça de
## textura que escapou. O poço do oásis e o lago do Véu Rubro passam; as
## manchinhas de dois ou três pixels, não.
const CORPO_DE_LAGO := 20


## Mantém fechado o que é MAR (toca a borda) ou LAGO (corpo grande); devolve à
## terra o resto. Varredura em largura a partir de toda célula fechada da
## moldura, e depois uma segunda passada pelos corpos de dentro.
func _so_o_que_encosta_na_borda(m: PackedByteArray) -> PackedByteArray:
	var L := MascaraDoMundo.LARGURA
	var A := MascaraDoMundo.ALTURA
	var fora := PackedByteArray()
	fora.resize(m.size())
	for i in fora.size():
		fora[i] = 1
	var fila: Array[int] = []
	var visto := {}
	for x in L:
		for y in [0, A - 1]:
			var i := int(y) * L + x
			if m[i] == 0 and not visto.has(i):
				visto[i] = true
				fila.append(i)
	for y in A:
		for x in [0, L - 1]:
			var i := y * L + int(x)
			if m[i] == 0 and not visto.has(i):
				visto[i] = true
				fila.append(i)
	while not fila.is_empty():
		var c: int = fila.pop_back()
		fora[c] = 0
		var cx := c % L
		var cy := c / L
		for d: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
			var nx := cx + d.x
			var ny := cy + d.y
			if nx < 0 or ny < 0 or nx >= L or ny >= A:
				continue
			var j := ny * L + nx
			if m[j] == 0 and not visto.has(j):
				visto[j] = true
				fila.append(j)

	## Os corpos de DENTRO: ficam os que são grandes o bastante para ser lago.
	for i in m.size():
		if m[i] == 1 or visto.has(i):
			continue
		var corpo: Array[int] = []
		var fila2: Array[int] = [i]
		visto[i] = true
		while not fila2.is_empty():
			var c2: int = fila2.pop_back()
			corpo.append(c2)
			var cx2 := c2 % L
			var cy2 := c2 / L
			for d2: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
				var nx2 := cx2 + d2.x
				var ny2 := cy2 + d2.y
				if nx2 < 0 or ny2 < 0 or nx2 >= L or ny2 >= A:
					continue
				var j2 := ny2 * L + nx2
				if m[j2] == 0 and not visto.has(j2):
					visto[j2] = true
					fila2.append(j2)
		if corpo.size() >= CORPO_DE_LAGO:
			for c3: int in corpo:
				fora[c3] = 0
	return fora


## Grava no formato do contrato: 181 x 135, cinza, escuro fecha e claro anda.
func _gravar(m: PackedByteArray, destino: String) -> void:
	var L := MascaraDoMundo.LARGURA
	var A := MascaraDoMundo.ALTURA
	var img := Image.create(L, A, false, Image.FORMAT_RGBA8)
	for y in A:
		for x in L:
			var anda := m[y * L + x] == 1
			img.set_pixel(x, y, Color.WHITE if anda else Color.BLACK)
	img.save_png(ProjectSettings.globalize_path(destino))


## A mesma máscara por cima da pintura, para o olho conferir sem acreditar em
## número nenhum.
func _conferir(bioma: String, tex: Texture2D, m: PackedByteArray) -> void:
	var img := tex.get_image().duplicate() as Image
	img.convert(Image.FORMAT_RGBA8)
	img.resize(724, 543, Image.INTERPOLATE_LANCZOS)
	var L := MascaraDoMundo.LARGURA
	var A := MascaraDoMundo.ALTURA
	for y in 543:
		for x in 724:
			var cx := clampi(int(x * L / 724.0), 0, L - 1)
			var cy := clampi(int(y * A / 543.0), 0, A - 1)
			if m[cy * L + cx] == 0:
				img.set_pixel(x, y, img.get_pixel(x, y).lerp(Color.MAGENTA, 0.7))
	img.save_png(ProjectSettings.globalize_path("%s/%s.png" % [CONFERENCIA, bioma]))
