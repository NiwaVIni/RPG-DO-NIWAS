extends SceneTree

## A MALHA DE ESTRADAS dos quatro biomas, traçada sobre a pintura.
##
##   godot --headless --path . --script res://tools/TracaEstradas.gd
##
## O cliente mandou barrar fora da estrada e desenhar o que faltar. Medido
## antes: sem tom de estrada, **21 das 25 regiões do jogo ficam inalcançáveis**.
## Este é o piloto de um bioma só — o Âmbar, que tem o traçado mais legível —
## para o Diretor olhar antes de a malha ser repetida nos outros três.
##
## ## Como a estrada é traçada, e por que assim
##
## Não se procura a estrada: **caminha-se entre as regiões pelo caminho mais
## barato**, e o preço de cada célula é o que diz se ela parece estrada.
##
##   parece estrada   custo 1   (fita mais clara que a vizinhança imediata)
##   terreno aberto   custo 8   (atravessa, mas só se não houver fita)
##   célula fechada   custo 60  (é ponte sobre cânion; cara de propósito)
##
## O resultado é que o caminho **segue o traçado pintado onde ele existe** —
## porque é oito vezes mais barato — e corta terreno só onde não há traçado. E
## as duas categorias que o Diretor pediu **saem da própria conta**, em vez de
## serem opinião minha: cada célula do caminho já sabe se foi barata (seguiu a
## pintura) ou cara (invenção).
##
## A malha liga as seis regiões por árvore geradora mínima: seis regiões, cinco
## ligações, nenhuma redundante. Estrada a mais é mapa a menos.

## O tom do terreno na camada gravada: o meio da faixa entre os dois cortes
## de `MascaraDoMundo` (128 fecha, 192 e estrada). Ver a nota em
## `_gravar_tres_tons()`.
const TOM_DO_TERRENO := 160

const CUSTO_ESTRADA := 1
const CUSTO_TERRENO := 8
const CUSTO_PONTE := 60
const SAIDA := "res://capturas/camada_de_caminhada/%s_estrada.png"
## Acima disto, um caminho entre duas regiões é tão pintado que descartá-lo
## seria jogar fora traçado que existe na arte. Ver `_ligacoes_descartadas`.
const LIGACAO_PINTADA := 0.70

var _L := MascaraDoMundo.LARGURA
var _A := MascaraDoMundo.ALTURA


func _initialize() -> void:
	## `--bioma <id>` roda um só. A varredura dos quatro numa corrida leva mais
	## tempo do que a sessão aguenta, e corrida cortada no meio nao e resultado.
	var so := Snapshot.arg("--bioma", "")
	for macro: Dictionary in MundoMapa.MACROBIOMAS:
		var id := String(macro["id"])
		if so == "" or so == id:
			_um_bioma(id, macro)
	quit(0)


func _um_bioma(BIOMA: String, macro: Dictionary) -> void:
	var tex := load(String(macro.get("arte", ""))) as Texture2D
	if tex == null:
		push_error("sem pintura para " + BIOMA)
		return
	var fechado := MascaraDoMundo.mascara(BIOMA)
	var parece := _parece_estrada(tex.get_image(), fechado)
	var largura := _largura_do_traco(parece)

	print("\n== ESTRADAS DE %s ==" % BIOMA.to_upper())
	print("largura MEDIDA do traço na arte: %d célula(s)" % largura)

	var ids := MundoMapa.regioes_do_bioma(BIOMA)
	var casa := {}
	for id: String in ids:
		var p: Vector2 = MundoMapa.REGIOES[id]["pos"]
		casa[id] = clampi(int(p.y * _A), 0, _A - 1) * _L + clampi(int(p.x * _L), 0, _L - 1)

	## Árvore geradora mínima sobre as regiões, pelo custo do terreno.
	var ligadas: Array[String] = [ids[0]]
	var faltam: Array[String] = []
	var usadas := {}
	for id: String in ids:
		if id != ids[0]:
			faltam.append(id)
	var estrada := PackedByteArray()
	estrada.resize(_L * _A)
	while not faltam.is_empty():
		var melhor_custo := 1 << 30
		var melhor_caminho: Array[int] = []
		var melhor_id := ""
		var melhor_par := ""
		for alvo: String in faltam:
			for origem: String in ligadas:
				var c := _caminho(int(casa[origem]), int(casa[alvo]), parece, fechado)
				if not c.is_empty() and int(c[0]) < melhor_custo:
					melhor_custo = int(c[0])
					melhor_caminho = c.slice(1)
					melhor_id = alvo
					melhor_par = "%s|%s" % [origem, alvo]
		usadas[melhor_par] = true
		if melhor_id == "":
			push_error("regiões sem caminho possível")
			break
		for i: int in melhor_caminho:
			estrada[i] = 1
		ligadas.append(melhor_id)
		faltam.erase(melhor_id)

	_engrossar(estrada, largura)

	## As duas contagens que o Diretor pediu.
	var seguiu := 0
	var inventou := 0
	var ponte := 0
	for i in estrada.size():
		if estrada[i] == 0:
			continue
		if not fechado.is_empty() and fechado[i] == 0:
			ponte += 1
		elif parece[i] == 1:
			seguiu += 1
		else:
			inventou += 1
	var total := seguiu + inventou + ponte
	print("células de estrada: %d (%.1f%% do mapa)" % [total, 100.0 * total / (_L * _A)])
	print("   SEGUEM traço visível: %d (%.0f%%)" % [seguiu, 100.0 * seguiu / maxi(total, 1)])
	print("   INVENÇÃO em terreno : %d (%.0f%%)" % [inventou, 100.0 * inventou / maxi(total, 1)])
	print("   PONTE sobre fechado : %d (%.0f%%)" % [ponte, 100.0 * ponte / maxi(total, 1)])

	## Conectividade com a regra do cliente: anda-se na estrada e em mais nada.
	var alcance := _alcancaveis(ids, casa, estrada)
	print("regiões alcançáveis só pela estrada: %d de %d" % [alcance, ids.size()])

	_fitas_nao_usadas(estrada, parece)
	_capturar(BIOMA, tex, estrada, parece, fechado)
	print("captura: %s" % (SAIDA % BIOMA))

	## A ESCOLHA DA MALHA É UMA BANDEIRA, e isso é de propósito: trocar entre a
	## mínima e a cheia custa uma corrida de dois minutos e não mexe em leitura,
	## movimento nem cobrança. Decisão de jogo não deve pedir conserto de código.
	if Snapshot.arg("--cheia", "") != "":
		_malha_cheia(BIOMA, tex, ids, casa, parece, fechado, largura, total)
	elif Snapshot.arg("--gravar", "") != "":
		_gravar_tres_tons(BIOMA, fechado, estrada)


## A MALHA CHEIA: usar as ligações que JÁ ESTÃO PINTADAS em vez de descartá-las.
##
## A árvore mínima liga tudo com o menor número de trechos e, por isso, joga
## fora estrada desenhada — medido: ela usa 7 a 17 das 16 a 53 fitas grandes de
## traço de cada mapa. No centro dos Fiordes isso se vê a olho nu: a estrada
## larga que desce da ponte fica de fora e a malha dá a volta.
##
## ## O CRITÉRIO, e por que ele não repete o erro circular
##
## Não se pergunta "que fração deste caminho é pintada" — isso o caminho garante
## sozinho, porque foi escolhido por ser barato. Pergunta-se **quanto custou por
## célula**: rota em cima de traço custa perto de 1, rota inventada custa perto
## de 8. O sinal não está no valor de um par, está na **diferença entre pares** —
## e por isso a distribuição vai impressa antes de qualquer corte, para se ver
## se ela separa alguma coisa ou se está saturada como a conta anterior.
func _malha_cheia(bioma: String, tex: Texture2D, ids: Array, casa: Dictionary,
		parece: PackedByteArray, fechado: PackedByteArray, largura: int,
		minimas: int) -> void:
	var pares: Array = []
	for i in ids.size():
		for j in range(i + 1, ids.size()):
			var c := _caminho(int(casa[ids[i]]), int(casa[ids[j]]), parece, fechado)
			if c.size() < 3:
				continue
			var passos := c.size() - 1
			pares.append({"custo": float(c[0]) / passos, "caminho": c.slice(1)})
	if pares.is_empty():
		return
	pares.sort_custom(func(a, b): return float(a["custo"]) < float(b["custo"]))
	var menor := float(pares[0]["custo"])
	var meio := float(pares[pares.size() / 2]["custo"])
	var maior := float(pares[pares.size() - 1]["custo"])
	print("  custo por célula dos %d pares: menor %.2f, mediana %.2f, maior %.2f"
		% [pares.size(), menor, meio, maior])
	if maior - menor < 0.5:
		print("  SATURADO: todos os pares custam o mesmo, o criterio nao separa nada")
		return

	## Entra quem custa menos que a mediana: a metade mais pintada do mapa.
	var estrada := PackedByteArray()
	estrada.resize(_L * _A)
	var ligacoes := 0
	for p: Dictionary in pares:
		if float(p["custo"]) > meio:
			continue
		ligacoes += 1
		for i: int in p["caminho"]:
			estrada[i] = 1
	_engrossar(estrada, largura)

	var seguiu := 0
	var inventou := 0
	var total := 0
	for i in estrada.size():
		if estrada[i] == 0:
			continue
		total += 1
		if parece[i] == 1:
			seguiu += 1
		elif fechado.is_empty() or fechado[i] == 1:
			inventou += 1
	print("  MALHA CHEIA: %d ligações (a mínima usa %d), %d células (%.1f%% do mapa, era %.1f%%)"
		% [ligacoes, ids.size() - 1, total, 100.0 * total / (_L * _A),
			100.0 * minimas / (_L * _A)])
	print("  segue o traço: %.0f%%" % [100.0 * seguiu / maxi(total, 1)])
	_fitas_nao_usadas(estrada, parece)
	_capturar(bioma + "_cheia", tex, estrada, parece, fechado)
	if Snapshot.arg("--gravar", "") != "":
		_gravar_tres_tons(bioma, fechado, estrada)


## GRAVA A CAMADA EM TRÊS TONS, por cima da de dois.
##
## ## QUAL MALHA FOI GRAVADA, E POR QUE ESTA
##
## A gravada nos quatro é a MÍNIMA, por decisão do cliente de 25/10/2026,
## tomada COM AS DUAS CAPTURAS DOS FIORDES NA FRENTE — a da mínima e a da
## cheia, lado a lado. No mesmo dia, antes de ver as imagens, ele havia dito
## "use a malha cheia nos quatro"; depois de vê-las, corrigiu: "A mínima mesmo,
## foi depois de ver as imagens". Vale a segunda; a primeira fica escrita aqui
## para que ninguém a reencontre num log e pense que o código divergiu dela.
##
## A ALTERNATIVA CHEIA FOI MEDIDA E RECUSADA, não esquecida: `_malha_cheia()`
## continua no arquivo, atrás de `--cheia`, com a sua captura e a sua conta de
## fitas. Ela liga mais pares e aproveita traço pintado que a mínima descarta
## (7 a 17 das 16 a 53 fitas grandes de cada mapa), e custa 7,4 a 10,8% do mapa
## contra 6,0 a 6,3% da mínima. O que decidiu não foi nenhum desses números —
## foi a imagem.
##
##   preto  (0)    fecha        — mar, cânion, lava
##   cinza  (128)  terreno      — aberto, mas fora da estrada
##   branco (255)  estrada
##
## A compatibilidade é de graça e foi desenhada antes: PNG de **dois** tons —
## os que estavam no disco até agora — tem só preto e branco, então tudo que
## não fecha lê como estrada, que é o comportamento de antes desta decisão.
func _gravar_tres_tons(bioma: String, fechado: PackedByteArray,
		estrada: PackedByteArray) -> void:
	var arte := String(MundoMapa.macrobioma(bioma).get("arte", ""))
	if arte == "":
		return
	var img := Image.create(_L, _A, false, Image.FORMAT_RGBA8)
	var conta := {"fecha": 0, "terreno": 0, "estrada": 0}
	for y in _A:
		for x in _L:
			var i := y * _L + x
			## `Color8(160,...)`, e nao `Color(0.5,...)`: meio tom em fracao
			## grava 127 — `set_pixel` TRUNCA —, e 127 esta UM ABAIXO do corte
			## de 128, de modo que o terreno inteiro dos quatro mapas voltava
			## do leitor como FECHADO. Nenhuma cobranca via, porque a regra da
			## estrada ja barra o cinza e andar nao mudava; quem pegou foi a
			## captura. 160 e o meio da faixa entre os dois cortes (128 e 192)
			## e sai exato em byte, longe das duas fronteiras.
			var cor := Color8(TOM_DO_TERRENO, TOM_DO_TERRENO, TOM_DO_TERRENO)
			var chave := "terreno"
			if not fechado.is_empty() and fechado[i] == 0:
				cor = Color.BLACK
				chave = "fecha"
			elif estrada[i] == 1:
				cor = Color.WHITE
				chave = "estrada"
			conta[chave] = int(conta[chave]) + 1
			img.set_pixel(x, y, cor)
	var n := float(_L * _A)

	## ## POR QUE ESTE GERADOR LE O PROPRIO PRODUTO, DE PROPOSITO
	##
	## A regra geral e "gerador le a fonte, nunca o proprio produto". Aqui ela
	## fica num MEIO-TERMO declarado, decidido pelo Diretor em 25/10/2026, e o
	## motivo nao e conveniencia.
	##
	## A mascara do FECHADO e AUTORAL. Ela saiu de cinco regras medidas sobre a
	## pintura, mas foi CORRIGIDA A MAO depois: o rio gelado, o poco do oasis, o
	## respingo na pedra. Nenhuma dessas tres correcoes sai de regra nenhuma —
	## sao decisoes de quem olhou. Se o tracado derivasse o fechado da pintura,
	## ele trabalharia sobre uma verdade PIOR do que a que ja esta no arquivo, e
	## jogaria fora o que mais custou a semana.
	##
	## O perigo nunca foi reler o proprio produto: foi reler SEM CONFERIR. E em
	## 25/10/2026 o preco disso ficou medido — uma camada gravada com o terreno
	## em 127 voltou do leitor inteira fechada, virou entrada da rodada
	## seguinte, e os quatro mapas foram regravados degenerados sem passar por
	## ninguem. Duas coisas fecham essa porta, e e por elas que o meio-termo se
	## sustenta:
	##
	##   1. IDEMPOTENCIA — com o terreno em 160, longe dos dois cortes, gravar e
	##      reler devolve a mesma camada, entao a releitura nao DERIVA nada;
	##   2. a GUARDA abaixo, que RECUSA GRAVAR o degenerado em vez de denunciar
	##      depois de gravado.
	##
	## Se algum dia o tom voltar para a fronteira de um corte, ou a guarda sair,
	## o meio-termo deixa de valer e a regra pura volta a ser a certa.
	##
	## GUARDA CONTRA O LACO: este gerador LE a camada que ele mesmo grava
	## (`MascaraDoMundo.mascara()` prefere o arquivo), entao uma camada
	## estragada se propaga — foi o que aconteceu em 25/10/2026, quando o
	## cinza gravado em 127 voltou do leitor como fechado e a rodada seguinte
	## gravou os quatro mapas com terreno 0%. Camada sem terreno nenhum e
	## degenerada por construcao: nao ha o que a regra da estrada barre.
	if int(conta["terreno"]) == 0:
		push_error(("%s: camada DEGENERADA (terreno 0%%, fecha %.1f%%) — nada "
			+ "gravado. A camada lida ja esta estragada: regere o rascunho "
			+ "com tools/DesenhaCamadaDeCaminhada.gd antes de tracar.")
			% [bioma, 100.0 * int(conta["fecha"]) / n])
		return

	img.save_png(ProjectSettings.globalize_path(arte.get_basename() + "_caminho.png"))
	print("  GRAVADO em tres tons: fecha %.1f%%, terreno %.1f%%, estrada %.1f%%" % [
		100.0 * int(conta["fecha"]) / n, 100.0 * int(conta["terreno"]) / n,
		100.0 * int(conta["estrada"]) / n])


## Quais células parecem estrada: mais claras que a vizinhança e abertas.
func _parece_estrada(pintura: Image, fechado: PackedByteArray) -> PackedByteArray:
	var img := MascaraDoMundo.reduzir(pintura)
	var e := PackedByteArray()
	e.resize(_L * _A)
	for y in _A:
		for x in _L:
			var i := y * _L + x
			if not fechado.is_empty() and fechado[i] == 0:
				continue
			var meu := float(MascaraDoMundo.brilho(img.get_pixel(x, y)))
			var volta: Array[float] = []
			for dy in range(-3, 4):
				for dx in range(-3, 4):
					var nx := x + dx
					var ny := y + dy
					if nx < 0 or ny < 0 or nx >= _L or ny >= _A or (dx == 0 and dy == 0):
						continue
					volta.append(float(MascaraDoMundo.brilho(img.get_pixel(nx, ny))))
			volta.sort()
			if meu - volta[volta.size() / 2] >= 12.0:
				e[i] = 1
	return e


## A largura do traço, MEDIDA e não escolhida: a mediana das corridas
## horizontais de células que parecem estrada. Medir em vez de escolher deixa a
## decisão com a arte do cliente, sem ele precisar decidir.
func _largura_do_traco(parece: PackedByteArray) -> int:
	var corridas: Array[int] = []
	for y in _A:
		var n := 0
		for x in _L:
			if parece[y * _L + x] == 1:
				n += 1
			elif n > 0:
				corridas.append(n)
				n = 0
		if n > 0:
			corridas.append(n)
	if corridas.is_empty():
		return 2
	corridas.sort()
	return clampi(corridas[corridas.size() / 2], 1, 3)


## Dijkstra de uma região a outra. Devolve [custo, celulas...] ou vazio.
func _caminho(de: int, ate: int, parece: PackedByteArray, fechado: PackedByteArray) -> Array[int]:
	var dist := {}
	var veio := {}
	dist[de] = 0
	var fila: Array[int] = [de]
	while not fila.is_empty():
		var melhor := 0
		for k in fila.size():
			if int(dist[fila[k]]) < int(dist[fila[melhor]]):
				melhor = k
		var c: int = fila[melhor]
		fila.remove_at(melhor)
		if c == ate:
			break
		for d: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
			var nx := c % _L + d.x
			var ny := c / _L + d.y
			if nx < 0 or ny < 0 or nx >= _L or ny >= _A:
				continue
			var j := ny * _L + nx
			var custo := CUSTO_TERRENO
			if not fechado.is_empty() and fechado[j] == 0:
				custo = CUSTO_PONTE
			elif parece[j] == 1:
				custo = CUSTO_ESTRADA
			var novo: int = int(dist[c]) + custo
			if not dist.has(j) or novo < int(dist[j]):
				dist[j] = novo
				veio[j] = c
				fila.append(j)
	if not dist.has(ate):
		return []
	var saida: Array[int] = [int(dist[ate])]
	var atual := ate
	while atual != de:
		saida.append(atual)
		atual = int(veio[atual])
	saida.append(de)
	return saida


## Engrossa a fita para a largura medida.
func _engrossar(estrada: PackedByteArray, largura: int) -> void:
	if largura <= 1:
		return
	var raio := largura / 2
	var copia := estrada.duplicate()
	for y in _A:
		for x in _L:
			if copia[y * _L + x] == 0:
				continue
			for dy in range(-raio, raio + 1):
				for dx in range(-raio, raio + 1):
					var nx := x + dx
					var ny := y + dy
					if nx >= 0 and ny >= 0 and nx < _L and ny < _A:
						estrada[ny * _L + nx] = 1


func _alcancaveis(ids: Array, casa: Dictionary, estrada: PackedByteArray) -> int:
	var raiz: int = int(casa[ids[0]])
	var visto := {raiz: true}
	var fila: Array[int] = [raiz]
	while not fila.is_empty():
		var c: int = fila.pop_back()
		for d: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
			var nx := c % _L + d.x
			var ny := c / _L + d.y
			if nx < 0 or ny < 0 or nx >= _L or ny >= _A:
				continue
			var j := ny * _L + nx
			if estrada[j] == 1 and not visto.has(j):
				visto[j] = true
				fila.append(j)
	var n := 0
	for id: String in ids:
		if visto.has(int(casa[id])):
			n += 1
	return n


## POR QUE NAO EXISTE AQUI UMA CONTA DE "ligacoes descartadas".
##
## Tentei medir, para cada par de regioes que a arvore minima NAO usou, que
## fracao do caminho entre elas cai em celula com traco. Deu 82% a 95% em TODOS
## os pares dos quatro biomas — e o numero nao vale nada: **o caminho e
## escolhido por ser barato, e barato e justamente "cai em celula com traco"**.
## A conta responde a propria pergunta com a propria premissa.
##
## O que ficou no lugar dela e `_fitas_nao_usadas`, que pergunta a PINTURA em
## vez de perguntar ao caminho.
##
## A PERGUNTA SEM CIRCULARIDADE: quanto do traço pintado a malha deixou de fora?
##
## Em vez de perguntar ao caminho se ele é pintado — o que ele é por construção
## —, pergunta-se à PINTURA quanto dela a malha não usou. Fita grande de traço
## que a árvore não encostou é caminho que existe no desenho e foi descartado
## por economia. Fita pequena é respingo do detector.
const FITA_QUE_CONTA := 40


func _fitas_nao_usadas(estrada: PackedByteArray, parece: PackedByteArray) -> void:
	var visto := {}
	var grandes := 0
	var usadas := 0
	for i in parece.size():
		if parece[i] == 0 or visto.has(i):
			continue
		var corpo: Array[int] = []
		var fila: Array[int] = [i]
		visto[i] = true
		var tocada := false
		while not fila.is_empty():
			var c: int = fila.pop_back()
			corpo.append(c)
			if estrada[c] == 1:
				tocada = true
			for d: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
				var nx := c % _L + d.x
				var ny := c / _L + d.y
				if nx < 0 or ny < 0 or nx >= _L or ny >= _A:
					continue
				var j := ny * _L + nx
				if parece[j] == 1 and not visto.has(j):
					visto[j] = true
					fila.append(j)
		if corpo.size() >= FITA_QUE_CONTA:
			grandes += 1
			if tocada:
				usadas += 1
	print("fitas de traço com %d+ células: %d, e a malha usa %d" % [
		FITA_QUE_CONTA, grandes, usadas])


## A captura que só o olho julga: VERDE onde a estrada segue o traço pintado,
## VERMELHO onde ela é invenção, AZUL onde é ponte sobre o cânion.
func _capturar(bioma: String, tex: Texture2D, estrada: PackedByteArray,
		parece: PackedByteArray, fechado: PackedByteArray) -> void:
	var img := tex.get_image().duplicate() as Image
	img.convert(Image.FORMAT_RGBA8)
	img.resize(724, 543, Image.INTERPOLATE_LANCZOS)
	for y in 543:
		for x in 724:
			var cx := clampi(int(x * _L / 724.0), 0, _L - 1)
			var cy := clampi(int(y * _A / 543.0), 0, _A - 1)
			var i := cy * _L + cx
			if estrada[i] == 0:
				continue
			var cor := Color.RED
			if not fechado.is_empty() and fechado[i] == 0:
				cor = Color.DODGER_BLUE
			elif parece[i] == 1:
				cor = Color.LIME_GREEN
			img.set_pixel(x, y, img.get_pixel(x, y).lerp(cor, 0.75))
	img.save_png(ProjectSettings.globalize_path(SAIDA % bioma))
