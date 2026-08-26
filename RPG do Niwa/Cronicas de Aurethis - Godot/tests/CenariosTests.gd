extends Node

## Testes dos campos de batalha — a Frente C (Cenários).
##
##   godot --headless --path . res://tests/CenariosTests.tscn
##
## Suíte separada de propósito. `tests/TacticsTests.gd` é arquivo compartilhado
## e testa a REGRA do jogo; aqui se testa o DESENHO dos mapas, que é outra
## coisa e muda com muito mais frequência. Juntar as duas faria toda mudança de
## cenário mexer num arquivo de outra frente.
##
## O que cada mapa tem de provar, sem exceção:
##
##   1. gera uma grade com as dimensões que o desenho promete;
##   2. é CONEXO — dá para andar de qualquer casa pisável até qualquer outra,
##      respeitando o degrau máximo. Um mapa com uma ilha isolada parece certo
##      na tela e trava a batalha na primeira rodada;
##   3. os dois lados têm ponto de partida para todo mundo, e nenhum deles cai
##      dentro de coluna, abismo ou em cima de outro. O elenco é de 16 com
##      SUBSTITUIÇÃO EM CAMPO, então "todo mundo" não é mais cinco: cada lado
##      declara nove pontos e precisa de casa livre em volta deles, senão a
##      unidade que entra no meio da luta nasce longe de onde deveria;
##   4. os dois lados começam SEPARADOS, e a uma distância que a mobilidade
##      baixa do elenco (3 a 5 casas) fecha em duas rodadas;
##   5. os segredos ficam em casas em que dá para pisar — segredo em cima de
##      abismo é segredo que ninguém acha nunca.

## Mobilidade de referência do elenco. Está aqui como número explícito porque é
## a premissa que dimensiona todos os mapas: se um dia ela subir, os campos
## precisam crescer junto, e é este teste que vai avisar.
const MOBILIDADE := 4
## Rodadas até o primeiro contato que o projeto considera saudável.
const RODADAS_ATE_CONTATO := 3
## Pontos de partida exigidos por lado. Sai da regra do cliente: elenco de 16
## com substituição durante a batalha.
const PONTOS_POR_LADO := 9
## Casas livres que precisam exister perto do bloco de partida de cada lado,
## além dos próprios pontos. É onde a substituição põe quem entra depois.
const RESERVA_MINIMA := 8
## Até que distância uma casa conta como "perto do bloco de partida".
const RAIO_DA_RESERVA := 2

var _passou := 0
var _falhou := 0


func _ready() -> void:
	_teste_catalogo()
	for id: String in TerrainMaps.ORDEM:
		_teste_mapa(id)
	_teste_mapas_sao_distintos()
	_teste_mundo()

	print("\n%d passou, %d falhou" % [_passou, _falhou])
	get_tree().quit(1 if _falhou > 0 else 0)


func _ok(cond: bool, texto: String) -> void:
	if cond:
		_passou += 1
		print("  ok   " + texto)
	else:
		_falhou += 1
		printerr("  FALHA " + texto)


## --- Catálogo ---

func _teste_catalogo() -> void:
	print("\n[o catálogo de campos]")
	_ok(TerrainMaps.ORDEM.size() >= 6, "há pelo menos 6 campos (%d)" % TerrainMaps.ORDEM.size())
	var faltando: Array[String] = []
	for id: String in TerrainMaps.ORDEM:
		if not TerrainMaps.existe(id):
			faltando.append(id)
	_ok(faltando.is_empty(), "toda entrada da ORDEM existe em MAPAS")

	var ids := {}
	var nomes := {}
	var biomas := {}
	for id: String in TerrainMaps.ORDEM:
		var m := TerrainMaps.obter(id)
		ids[String(m["id"])] = true
		nomes[String(m["nome"])] = true
		biomas[String(m.get("bioma", ""))] = true
	_ok(ids.size() == TerrainMaps.ORDEM.size(), "nenhum id repetido")
	_ok(nomes.size() == TerrainMaps.ORDEM.size(), "nenhum nome repetido")
	_ok(not biomas.has(""), "nenhum campo ficou sem bioma")

	## O bioma tem de EXISTIR no construtor.
	##
	## Esta é a checagem que faltava, e ela cobre uma falha calada: o
	## `TerrainBuilder._escolher_bioma` faz `_bioma = id if BIOMAS.has(id) else
	## BIOMA_PADRAO`. Um bioma escrito errado — ou um bioma novo que o mapa
	## declara antes de a paleta existir — não quebra nada: o campo é montado
	## com as cores de RUÍNA e ninguém é avisado. A geleira sairia cor de pedra
	## quente e o teste continuaria verde.
	var sem_paleta: Array[String] = []
	for id: String in TerrainMaps.ORDEM:
		var bioma := String(TerrainMaps.obter(id).get("bioma", ""))
		if not TerrainBuilder.BIOMAS.has(bioma):
			sem_paleta.append("%s→%s" % [id, bioma])
	_ok(sem_paleta.is_empty(), "todo bioma declarado existe no construtor%s" % (
		"" if sem_paleta.is_empty() else " — sem paleta: " + ", ".join(sem_paleta)))

	## Bioma REPETIDO é permitido, e deixou de ser erro de propósito.
	##
	## A regra antiga era `biomas.size() == ORDEM.size()`: um bioma próprio por
	## campo. Ela fazia sentido com seis campos, porque ali obrigava cada mapa a
	## ser visualmente distinto do vizinho. Com vinte, ela obrigaria a escrever
	## vinte paletas — e, pior, proibiria a coisa certa: dois campos da MESMA
	## região devem parecer a mesma região. Duas clareiras da mesma mata pintadas
	## de cores diferentes seriam mentira de cenário, não variedade.
	##
	## O que garante que os campos não são intercambiáveis não é a cor, e nunca
	## foi: é o PERFIL DE TERRENO, cobrado em `_teste_mapas_sao_distintos`. Aquele
	## teste continua exigindo que nenhum par de campos tenha o mesmo perfil.
	## Este aqui passou a cobrar o que a cor de fato precisa garantir — que a
	## paleta exista — em vez de contá-las.
	_ok(biomas.size() >= 6, "o jogo usa pelo menos seis paletas distintas (%d)"
		% biomas.size())

	## Um id que não existe não pode derrubar a batalha: cai no campo padrão.
	var perdido := TerrainMaps.obter("nao_existe")
	_ok(String(perdido["id"]) == "vaelthar", "id desconhecido cai em Vaelthar")


## --- Um mapa ---

func _teste_mapa(id: String) -> void:
	var m := TerrainMaps.obter(id)
	print("\n[%s — %s]" % [id, String(m["nome"])])

	var g := BattleGrid.new()
	g.carregar(m["mapa"])
	var linhas: Array = m["mapa"]

	## 1. Dimensões.
	_ok(g.height == linhas.size() and g.width > 0,
		"gera grade de %dx%d" % [g.width, g.height])
	var retangular := true
	for linha in linhas:
		if String(linha).length() != g.width:
			retangular = false
	_ok(retangular, "todas as linhas do desenho têm a mesma largura")

	var pisaveis := _pisaveis(g)
	_ok(pisaveis.size() >= 40, "%d casas pisáveis (mínimo 40)" % pisaveis.size())

	## 2. Conexo.
	var alcancadas := _inundar(g, pisaveis[0])
	_ok(alcancadas.size() == pisaveis.size(),
		"conexo: %d de %d casas pisáveis se alcançam andando" % [alcancadas.size(), pisaveis.size()])

	## 3. Pontos de partida.
	var aliados: Array = m["aliados"]
	var inimigos: Array = m["inimigos"]
	_ok(aliados.size() >= PONTOS_POR_LADO and inimigos.size() >= PONTOS_POR_LADO,
		"%d pontos de partida para o grupo e %d para o inimigo (mínimo %d)"
		% [aliados.size(), inimigos.size(), PONTOS_POR_LADO])

	## Distribuição: um lado inteiro numa fileira só vira uma parede de corpos
	## e a substituição não tem para onde entrar sem empurrar alguém.
	for par: Array in [[aliados, "grupo"], [inimigos, "inimigo"]]:
		var pontos: Array = par[0]
		var fileiras := {}
		var colunas := {}
		for c: Vector2i in pontos:
			fileiras[c.y] = true
			colunas[c.x] = true
		_ok(fileiras.size() >= 2 and colunas.size() >= 5,
			"os pontos do %s se espalham em profundidade (%d fileiras, %d colunas)"
			% [String(par[1]), fileiras.size(), colunas.size()])

	var fora: Array[String] = []
	var todos := {}
	var sobrepostos := 0
	for lado: Array in [aliados, inimigos]:
		for c: Vector2i in lado:
			if not g.pisavel(c):
				fora.append("(%d,%d)" % [c.x, c.y])
			if todos.has(c):
				sobrepostos += 1
			todos[c] = true
	_ok(fora.is_empty(), "nenhuma unidade nasce em obstáculo ou fora do mapa"
		+ ("" if fora.is_empty() else " — " + ", ".join(fora)))
	_ok(sobrepostos == 0, "nenhum ponto de partida se sobrepõe a outro")

	## Os pontos de partida também têm de estar no MESMO pedaço de mapa que o
	## resto: um spawn numa ilha faz a unidade nascer e nunca poder agir.
	var ilhados: Array[String] = []
	for c: Vector2i in todos.keys():
		if g.pisavel(c) and not alcancadas.has(c):
			ilhados.append("(%d,%d)" % [c.x, c.y])
	_ok(ilhados.is_empty(), "todo ponto de partida está no pedaço principal do mapa")

	## Espaço para a substituição: quem entra no meio da batalha precisa de casa
	## livre PERTO de onde o lado dele entrou. Sem isso a busca por casa livre
	## acaba jogando o reforço do outro lado do campo, o que é pior do que não
	## poder trocar.
	for par: Array in [[aliados, "grupo"], [inimigos, "inimigo"]]:
		var pontos: Array = par[0]
		var reserva := 0
		for c: Vector2i in _pisaveis(g):
			if todos.has(c):
				continue
			var perto := false
			for p: Vector2i in pontos:
				if BattleGrid.distancia(c, p) <= RAIO_DA_RESERVA:
					perto = true
					break
			if perto and alcancadas.has(c):
				reserva += 1
		_ok(reserva >= RESERVA_MINIMA,
			"o %s tem %d casas de reserva a até %d de distância (mínimo %d)"
			% [String(par[1]), reserva, RAIO_DA_RESERVA, RESERVA_MINIMA])

	## 4. Separação e distância de contato.
	var mais_perto := 9999
	for a: Vector2i in aliados:
		for e: Vector2i in inimigos:
			mais_perto = mini(mais_perto, BattleGrid.distancia(a, e))
	_ok(mais_perto >= 4, "os dois lados começam separados (mais perto: %d casas)" % mais_perto)

	## Custo real do caminho, não distância em linha reta: num mapa de água ou
	## de garganta os dois números não têm nada a ver um com o outro.
	var custo := _custo_entre(g, aliados, inimigos)
	var teto := MOBILIDADE * RODADAS_ATE_CONTATO
	_ok(custo > 0 and custo <= teto,
		"contato em %d pontos de movimento, cabe em %d rodadas (teto %d)"
		% [custo, RODADAS_ATE_CONTATO, teto])

	## 5. Segredos.
	var segredos: Dictionary = m.get("segredos", {})
	var segredo_ruim: Array[String] = []
	for c: Vector2i in segredos.keys():
		if not g.pisavel(c):
			segredo_ruim.append("(%d,%d)" % [c.x, c.y])
	_ok(segredo_ruim.is_empty(), "os %d segredos estão em casa pisável" % segredos.size())


## --- Distinção entre campos ---

## Dois mapas podem ser bonitos e ainda assim serem o mesmo mapa. O que separa
## um do outro é a MISTURA DE TERRENO: um campo em que 60% das casas custam 1 e
## um campo em que 60% custam 3 não jogam parecido nem por acidente.
func _teste_mapas_sao_distintos() -> void:
	print("\n[cada campo joga diferente do outro]")
	var perfis := {}
	for id: String in TerrainMaps.ORDEM:
		var m := TerrainMaps.obter(id)
		var g := BattleGrid.new()
		g.carregar(m["mapa"])
		perfis[id] = _perfil(g)

	for id: String in TerrainMaps.ORDEM:
		var p: Dictionary = perfis[id]
		print("       %-9s custo1=%d custo2=%d custo3=%d bloqueado=%d alturas=%d"
			% [id, p["c1"], p["c2"], p["c3"], p["bloq"], p["alturas"]])

	var iguais: Array[String] = []
	for i in range(TerrainMaps.ORDEM.size()):
		for j in range(i + 1, TerrainMaps.ORDEM.size()):
			var a: String = TerrainMaps.ORDEM[i]
			var b: String = TerrainMaps.ORDEM[j]
			if _muito_parecidos(perfis[a], perfis[b]):
				iguais.append("%s~%s" % [a, b])
	_ok(iguais.is_empty(), "nenhum par de campos tem o mesmo perfil de terreno"
		+ ("" if iguais.is_empty() else " — " + ", ".join(iguais)))

	## Pelo menos um campo tem de exercitar cada eixo, senão o eixo é código
	## morto: custo alto, bloqueio pesado e desnível de verdade.
	var tem_agua := false
	var tem_bloqueio := false
	var tem_relevo := false
	for id: String in TerrainMaps.ORDEM:
		var p: Dictionary = perfis[id]
		var total: int = maxi(1, int(p["c1"]) + int(p["c2"]) + int(p["c3"]))
		if float(p["c3"]) / float(total) > 0.30:
			tem_agua = true
		if int(p["bloq"]) >= 20:
			tem_bloqueio = true
		if int(p["alturas"]) >= 4:
			tem_relevo = true
	_ok(tem_agua, "algum campo é dominado por terreno caro")
	_ok(tem_bloqueio, "algum campo é dominado por obstáculo")
	_ok(tem_relevo, "algum campo usa quatro níveis de altura")


## --- O mapa-mundi ---

## O mundo tem de ABRIR INTEIRO, e esta e a unica maneira de saber.
##
## Um grafo com portoes esconde o defeito melhor que qualquer outra estrutura
## deste projeto: se o meio que abre uma regiao so puder ser ganho DENTRO dela,
## o mundo tranca — e tranca em silencio. O jogo roda, a regiao existe na
## tabela, a tela desenha o ponto, e ninguem nunca chega la. Nao da para ver
## isso lendo a lista de rotas; so percorrendo o grafo com os meios que o
## jogador teria em cada momento.
##
## `MundoMapa.regioes_trancadas` simula a campanha: alcanca o que da, vence tudo
## que alcancou, ve se isso abriu mais, repete ate parar de abrir.
func _teste_mundo() -> void:
	print("
[o mapa-mundi]")

	## Toda rota liga regioes que existem. Um id errado aqui viraria uma rota
	## que nao leva a lugar nenhum, e `rotas_de` a devolveria assim mesmo.
	var pontas_ruins: Array[String] = []
	for r: Dictionary in MundoMapa.ROTAS:
		for ponta: String in ["de", "para"]:
			if not MundoMapa.existe(String(r[ponta])):
				pontas_ruins.append("%s→%s" % [r["de"], r["para"]])
	_ok(pontas_ruins.is_empty(), "toda rota liga duas regioes que existem%s" % (
		"" if pontas_ruins.is_empty() else " — " + ", ".join(pontas_ruins)))

	## Todo campo do jogo pertence a exatamente uma regiao, e toda regiao so
	## aponta para campos que existem. Um campo orfao e um campo que o jogador
	## nunca alcanca; um campo em duas regioes aparece duas vezes no mundo.
	var sem_regiao: Array[String] = []
	for id: String in TerrainMaps.ORDEM:
		if MundoMapa.regiao_do_campo(id) == "":
			sem_regiao.append(id)
	_ok(sem_regiao.is_empty(), "todo campo pertence a uma regiao%s" % (
		"" if sem_regiao.is_empty() else " — orfaos: " + ", ".join(sem_regiao)))

	var fantasmas: Array[String] = []
	var contagem := {}
	for regiao: String in MundoMapa.REGIOES:
		for campo: String in MundoMapa.REGIOES[regiao]["campos"]:
			contagem[campo] = int(contagem.get(campo, 0)) + 1
			if not TerrainMaps.existe(campo):
				fantasmas.append("%s→%s" % [regiao, campo])
	_ok(fantasmas.is_empty(), "nenhuma regiao aponta para campo inexistente%s" % (
		"" if fantasmas.is_empty() else " — " + ", ".join(fantasmas)))
	var repetidos: Array[String] = []
	for campo: String in contagem:
		if int(contagem[campo]) > 1:
			repetidos.append(campo)
	_ok(repetidos.is_empty(), "nenhum campo esta em duas regioes%s" % (
		"" if repetidos.is_empty() else " — " + ", ".join(repetidos)))

	## O meio de travessia tem de ser ganhavel FORA da regiao que ele abre.
	var trancadas := MundoMapa.regioes_trancadas()
	_ok(trancadas.is_empty(), "o mundo abre inteiro, sem trava%s" % (
		"" if trancadas.is_empty() else " — inalcancaveis: " + ", ".join(trancadas)))

	## A pe, o grupo tem de alcancar o campo que da o PRIMEIRO meio. Sem isto a
	## campanha comeca trancada, que e a trava de todas a mais facil de nao ver.
	var a_pe := MundoMapa.alcancaveis([])
	_ok(a_pe.size() >= 2, "a pe da para sair do inicio (%d regioes)" % a_pe.size())

	## --- O progresso salvo aguenta arquivo ruim ---
	##
	## Mesma regra do `PartyLoadout`: nunca deve ser possivel perder o jogo por
	## causa de um JSON estranho. E o caso que mais importa e o da REGIAO QUE
	## SUMIU — um save apontando para um lugar que o mundo nao tem mais deixaria
	## o grupo parado num ponto sem rotas, sem erro nenhum na tela.
	var vazio := ProgressoMundo.de_dicionario(null)
	_ok(vazio.regiao == MundoMapa.INICIO, "save nulo cai no inicio da campanha")
	var perdido := ProgressoMundo.de_dicionario({"regiao": "atlantida"})
	_ok(perdido.regiao == MundoMapa.INICIO, "regiao que nao existe cai no inicio")
	var sujo := ProgressoMundo.de_dicionario({
		"regiao": MundoMapa.INICIO, "vencidos": ["porto", "campo_fantasma"],
		"provisoes": "muitas"})
	_ok(sujo.vencidos == ["porto"], "campo que nao existe some da lista de vencidos")
	_ok(sujo.provisoes == ProgressoMundo.PROVISAO_INICIAL,
		"provisao ilegivel volta ao padrao")

	## --- Viajar cobra, e so cobra quando anda ---
	var p := ProgressoMundo.inicial()
	var antes := p.provisoes
	_ok(not p.viajar("vurn"), "nao da para viajar para uma regiao nao vizinha")
	_ok(p.provisoes == antes, "e a tentativa falha NAO cobra provisao")
	_ok(p.viajar("ravena"), "a primeira rota, a pe, funciona")
	_ok(p.provisoes == antes - 1, "e ela cobrou o custo dela")

	## Sem barca nao se atravessa; com barca, sim. E a prova de que o portao
	## e o meio, e nao a distancia.
	var q := ProgressoMundo.inicial()
	var so_barca := false
	for d: Dictionary in q.destinos():
		if String(d["meio"]) == "barca":
			so_barca = not bool(d["pode"])
	_ok(so_barca, "a rota de barca comeca fechada")
	q.vencer("porto")
	var abriu := false
	for d: Dictionary in q.destinos():
		if String(d["meio"]) == "barca" and bool(d["pode"]):
			abriu = true
	_ok(abriu, "e vencer o Porto de Selane abre ela")


## --- Ferramentas ---

func _pisaveis(g: BattleGrid) -> Array[Vector2i]:
	var fora: Array[Vector2i] = []
	for y in range(g.height):
		for x in range(g.width):
			var c := Vector2i(x, y)
			if g.pisavel(c):
				fora.append(c)
	return fora


## Inundação pelas quatro direções, respeitando o degrau máximo. É a mesma
## regra de passagem do pathfinder, sem a parte de ocupação — aqui interessa a
## GEOGRAFIA, não quem está em pé onde.
func _inundar(g: BattleGrid, inicio: Vector2i) -> Dictionary:
	var vistos := {inicio: true}
	var fila: Array[Vector2i] = [inicio]
	while not fila.is_empty():
		var c: Vector2i = fila.pop_back()
		for d: Vector2i in BattleGrid.CARDEAIS:
			var n := c + d
			if vistos.has(n) or not g.pisavel(n):
				continue
			if absi(g.altura(n) - g.altura(c)) > BattleGrid.DEGRAU_MAXIMO:
				continue
			vistos[n] = true
			fila.append(n)
	return vistos


## Dijkstra do bloco aliado até o inimigo mais barato de alcançar. Devolve o
## custo de movimento acumulado — que é o número que decide em quantas rodadas
## os dois lados se encontram.
func _custo_entre(g: BattleGrid, origens: Array, destinos: Array) -> int:
	var alvo := {}
	for c: Vector2i in destinos:
		alvo[c] = true

	var custo := {}
	var fila: Array[Vector2i] = []
	for c: Vector2i in origens:
		if g.pisavel(c):
			custo[c] = 0
			fila.append(c)

	while not fila.is_empty():
		## Fila de prioridade simples. São ~90 casas por mapa; uma estrutura
		## melhor aqui não pagaria a leitura que custaria.
		var melhor := 0
		for i in range(1, fila.size()):
			if int(custo[fila[i]]) < int(custo[fila[melhor]]):
				melhor = i
		var c: Vector2i = fila[melhor]
		fila.remove_at(melhor)
		var atual := int(custo[c])
		if alvo.has(c):
			return atual

		for d: Vector2i in BattleGrid.CARDEAIS:
			var n := c + d
			if not g.pisavel(n):
				continue
			if absi(g.altura(n) - g.altura(c)) > BattleGrid.DEGRAU_MAXIMO:
				continue
			var novo := atual + g.custo(n)
			if not custo.has(n) or novo < int(custo[n]):
				custo[n] = novo
				fila.append(n)
	return -1


func _perfil(g: BattleGrid) -> Dictionary:
	var c1 := 0
	var c2 := 0
	var c3 := 0
	var bloq := 0
	var alturas := {}
	for y in range(g.height):
		for x in range(g.width):
			var c := Vector2i(x, y)
			if not g.pisavel(c):
				bloq += 1
				continue
			alturas[g.altura(c)] = true
			match g.custo(c):
				1: c1 += 1
				2: c2 += 1
				_: c3 += 1
	return {"c1": c1, "c2": c2, "c3": c3, "bloq": bloq, "alturas": alturas.size()}


## Dois perfis são "o mesmo mapa" se as quatro contagens batem de perto. A
## folga é apertada de propósito: a intenção é pegar o caso em que alguém
## duplica um mapa e troca só a paleta.
func _muito_parecidos(a: Dictionary, b: Dictionary) -> bool:
	for chave: String in ["c1", "c2", "c3", "bloq"]:
		if absi(int(a[chave]) - int(b[chave])) > 3:
			return false
	return int(a["alturas"]) == int(b["alturas"])
