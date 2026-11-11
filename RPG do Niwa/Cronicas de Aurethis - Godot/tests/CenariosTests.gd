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
	_teste_vilas_por_dentro()
	_teste_toda_fala_tem_dono()
	_teste_a_caixa_nao_prende_ninguem()
	_teste_a_vila_e_o_mesmo_mundo()
	_teste_o_boneco_da_vila_gira_com_a_camera()
	_teste_a_bolha_de_fala_sai_de_quem_fala()
	_teste_as_portas_levam_e_trazem()
	_teste_a_parede_da_frente_sai_da_frente()
	_teste_o_recheio_das_salas()
	_teste_os_moradores_passeiam()
	_teste_morador_da_passagem()
	_teste_as_lojas_das_vilas()
	_teste_as_masmorras()
	_teste_a_rua_da_foto()
	_teste_o_pacote_nao_leva_o_que_nao_deve()
	_teste_todo_papel_escrito_existe()
	_teste_todo_retrato_declarado_existe()
	_teste_nao_ha_plantio_esquecido()
	_teste_toda_pintura_de_cidade_e_lossy()
	_teste_o_mapa_andado()
	_teste_a_perna_anda_no_mapa_mundi()
	_teste_a_batalha_no_lugar()
	_teste_a_masmorra_de_salas()
	_teste_a_cidade_densa()
	_teste_a_sala_da_foto()
	_teste_a_peca_por_oficio()
	_teste_a_sombra_de_contato()
	_teste_a_mobilia_de_rua()
	_teste_a_ilha_liga_as_regioes()
	_teste_a_chegada_nao_cai_dentro_do_marco()
	_teste_o_ceu_do_mundo_se_mexe()
	_teste_as_marcas_da_mira()
	_teste_o_catalogo_acha_toda_habilidade()
	_teste_os_numeros_do_desgaste_que_o_comentario_promete()
	_teste_a_porta_so_abre_no_botao()
	_teste_a_mascara_do_mundo_liga_as_regioes()
	_teste_todo_simbolo_de_trilha_existe_no_mapa()
	_teste_a_costa_nao_rasga()
	_teste_a_estalagem_cobra_pelo_buraco()
	_teste_toda_regiao_tem_de_onde_tirar_bicho()
	_teste_o_degrau_nao_domina_nem_cura()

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

	## --- As vilas ---
	##
	## Tres perguntas, e as tres quebram CALADAS: o jogo roda, a tabela parece
	## certa, e o defeito so aparece jogando horas.
	##
	## A primeira e a que este projeto ja pagou duas vezes — onze personagens
	## prontos que ninguem alcancava, e o mapa-mundi inteiro sem botao. Vila
	## atras de um meio de travessia que o grupo ainda nao tem e o mesmo defeito
	## com outra roupa: o recurso existe e a primeira hora de jogo nao o mostra.
	_ok(MundoMapa.tem_vila(MundoMapa.INICIO),
		"a regiao onde a campanha comeca tem vila")

	## A segunda: vila numa regiao que o mundo nunca abre. `regioes_trancadas`
	## ja cobre regiao inalcancavel, mas cobre TODAS — aqui a pergunta e mais
	## estreita e vale sozinha, porque uma vila trancada custa mais do que um
	## campo trancado: e cena, elenco e dialogo escritos para ninguem.
	var vilas_orfas: Array[String] = []
	for regiao: String in MundoMapa.REGIOES:
		if not MundoMapa.tem_vila(regiao):
			continue
		if MundoMapa.regioes_trancadas().has(regiao):
			vilas_orfas.append(regiao)
	_ok(vilas_orfas.is_empty(), "nenhuma vila fica numa regiao inalcancavel%s" % (
		"" if vilas_orfas.is_empty() else " — " + ", ".join(vilas_orfas)))

	## A terceira: id repetido. Duas vilas com o mesmo id fazem `regiao_da_vila`
	## devolver a primeira sempre, e sair da segunda largaria o grupo na regiao
	## errada — sem erro, so no lugar errado.
	var ids := MundoMapa.vilas()
	var unicos: Array[String] = []
	var repetidas: Array[String] = []
	for id: String in ids:
		if unicos.has(id):
			repetidas.append(id)
		else:
			unicos.append(id)
	_ok(repetidas.is_empty(), "nenhum id de vila se repete%s" % (
		"" if repetidas.is_empty() else " — " + ", ".join(repetidas)))

	## E o caminho de volta fecha nos dois sentidos, para cada vila.
	var volta_certa := true
	var errada := ""
	for regiao: String in MundoMapa.REGIOES:
		if not MundoMapa.tem_vila(regiao):
			continue
		var id_vila := String(MundoMapa.vila_de(regiao)["id"])
		if MundoMapa.regiao_da_vila(id_vila) != regiao:
			volta_certa = false
			errada = id_vila
	_ok(volta_certa, "sair da vila devolve a regiao dela%s" % (
		"" if volta_certa else " — " + errada))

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
	_ok(not p.viajar("bastiao_fornalhas"), "nao da para viajar para uma regiao nao vizinha")
	_ok(p.viajar("campina_do_sol"), "a primeira rota, a pe, funciona")
	## Cliente, 22/09/2026: a viagem virou a pe pela pintura do mapa, e a
	## provisao PAROU de ser gasta nela. Antes este teste cobrava o contrario
	## (a rota descontava uma provisao); agora cobra que nao desconta, porque
	## comida travando estrada prendia o jogador num canto do mundo.
	_ok(p.provisoes == antes, "e viajar NAO gasta provisao nenhuma")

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
	_ok(abriu, "e vencer o Porto das Velas abre ela")

	_teste_mundo_do_codex()


## O mundo e o que o Codex pintou (ADR-020, 16/09/2026): quatro macrobiomas,
## cada um com quatro vilas e um castelo, mais cinco dungeons. E cada
## macrobioma so abre quando o castelo do anterior cai.
func _teste_mundo_do_codex() -> void:
	print("
[o mundo do Codex]")
	var ids_bioma: Array[String] = []
	var sem_arte: Array[String] = []
	for m: Dictionary in MundoMapa.MACROBIOMAS:
		ids_bioma.append(String(m["id"]))
		if not ResourceLoader.exists(String(m["arte"])):
			sem_arte.append(String(m["id"]))
	_ok(ids_bioma.size() == 4, "o mundo tem quatro macrobiomas (%d)" % ids_bioma.size())
	_ok(sem_arte.is_empty(), "toda regiao tem a pintura do Codex no projeto%s" % _poucos(sem_arte))

	var fora: Array[String] = []
	var contagem := {}
	for id: String in MundoMapa.REGIOES:
		var r: Dictionary = MundoMapa.REGIOES[id]
		var b := String(r.get("bioma", ""))
		var pos: Vector2 = r.get("pos", Vector2(-1, -1))
		if not ids_bioma.has(b) or pos.x < 0.0 or pos.x > 1.0 or pos.y < 0.0 or pos.y > 1.0:
			fora.append(id)
		var chave := "%s/%s" % [b, String(r.get("tipo", ""))]
		contagem[chave] = int(contagem.get(chave, 0)) + 1
	_ok(fora.is_empty(), "todo lugar esta numa pintura, dentro dela%s" % _poucos(fora))
	var tortos: Array[String] = []
	for b: String in ids_bioma:
		if int(contagem.get(b + "/vila", 0)) != 4 or int(contagem.get(b + "/castelo", 0)) != 1:
			tortos.append(b)
	_ok(tortos.is_empty(), "cada macrobioma tem quatro vilas e um castelo, como o Codex pintou%s" % _poucos(tortos))
	var dungeons := 0
	for chave: String in contagem:
		if chave.ends_with("/dungeon"):
			dungeons += int(contagem[chave])
	_ok(dungeons == 5, "e sao cinco dungeons (%d)" % dungeons)

	## Toda vila pintada tem povoado por onde andar (pedido do cliente de
	## 16/09/2026: as 16, e nao so as cinco que ja existiam).
	var sem_povoado: Array[String] = []
	for id: String in MundoMapa.REGIOES:
		if String(MundoMapa.REGIOES[id].get("tipo", "")) != "vila":
			continue
		var v := MundoMapa.vila_de(id)
		if v.is_empty() or not Vilas.existe(String(v["id"])):
			sem_povoado.append(id)
	_ok(sem_povoado.is_empty(), "toda vila pintada tem povoado por onde andar%s" % _poucos(sem_povoado))

	## Nenhum nome antigo sobrou no mapa.
	var antigos := ["Selane", "Ravena", "Kernvalt", "Corvan", "Vaelthar", "Elden",
		"Mirelh", "Maréviva", "Ossos", "Vurn", "Marcos"]
	var sobrou: Array[String] = []
	for id: String in MundoMapa.REGIOES:
		for velho: String in antigos:
			if String(MundoMapa.REGIOES[id]["nome"]).contains(velho):
				sobrou.append(id)
	for campo: String in TerrainMaps.ORDEM:
		for velho: String in antigos:
			if String(TerrainMaps.obter(campo)["nome"]).contains(velho):
				sobrou.append(campo)
	_ok(sobrou.is_empty(), "nenhum lugar nem batalha usa nome antigo%s" % _poucos(sobrou))

	## A trava escolhida pelo cliente: cada fronteira abre no castelo anterior.
	for i in range(1, MundoMapa.MACROBIOMAS.size()):
		var anterior: Dictionary = MundoMapa.MACROBIOMAS[i - 1]
		var proximo := String(MundoMapa.MACROBIOMAS[i]["id"])
		## Vence tudo o que existe nos biomas anteriores, MENOS o trono do castelo.
		var trono := ""
		for meio: String in MundoMapa.MEIOS:
			var ganha := String(MundoMapa.MEIOS[meio]["ganha_em"])
			if ganha != "" and (MundoMapa.REGIOES[String(anterior["castelo"])]["campos"] as Array).has(ganha):
				trono = ganha
		var vencidos: Array[String] = []
		for j in range(i):
			for id: String in MundoMapa.regioes_do_bioma(String(MundoMapa.MACROBIOMAS[j]["id"])):
				for c: String in MundoMapa.REGIOES[id]["campos"]:
					if c != trono:
						vencidos.append(c)
		var entrou_antes := false
		for id: String in MundoMapa.alcancaveis(vencidos):
			if MundoMapa.bioma_de(id) == proximo:
				entrou_antes = true
		vencidos.append(trono)
		var entrou_depois := false
		for id: String in MundoMapa.alcancaveis(vencidos):
			if MundoMapa.bioma_de(id) == proximo:
				entrou_depois = true
		_ok(trono != "" and not entrou_antes and entrou_depois,
			"%s so abre quando o %s cai" % [String(MundoMapa.MACROBIOMAS[i]["nome"]),
				String(MundoMapa.REGIOES[String(anterior["castelo"])]["nome"])])

	## A pintura nao estica: o mapa encaixa a arte na proporcao dela.
	var tela := MundoScreen.new()
	for tam: Vector2 in [Vector2(900, 500), Vector2(500, 900), Vector2(1448, 1086)]:
		var ret := tela.retangulo_da_arte(tam)
		_ok(absf(ret.size.x / ret.size.y - MundoScreen.PROPORCAO_ARTE) < 0.01
			and ret.size.x <= tam.x + 0.5 and ret.size.y <= tam.y + 0.5,
			"a pintura cabe sem esticar em %dx%d" % [int(tam.x), int(tam.y)])
	tela.free()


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


## As vilas por dentro: da para andar nelas, e da para SAIR.
##
## Territorio novo — nao existia NPC, dialogo nem cena fora de batalha no
## projeto. Territorio novo e onde mora o erro barato, e as perguntas abaixo sao
## as formas de uma vila nascer quebrada sem dar erro nenhum.
##
## A segunda e a que mais importa. Uma vila sem saida alcancavel e a armadilha
## mais barata que um jogo pode ter: nada trava, nada avisa, o jogador
## simplesmente nao sai mais e perde a sessao. E ela nao aparece jogando a vila
## certa — aparece na sexta, na que alguem desenhou com pressa.
func _teste_vilas_por_dentro() -> void:
	print("\n[as vilas por dentro]")
	var sem_chao: Array[String] = []
	var presos: Array[String] = []
	var npc_ilhado: Array[String] = []
	var empilhados: Array[String] = []

	for id: String in Vilas.ordem():
		var v := Vilas.obter(id)
		var g := Vilas.grade(id)
		var entrada := Vector2i(v["entrada"])
		var saida := Vector2i(v["saida"])

		## (1) Entrada e saida tem de ser chao. Casa que nao e pisavel poe o
		## grupo dentro de uma parede, e o jogo nao reclama.
		if not g.pisavel(entrada) or not g.pisavel(saida):
			sem_chao.append(id)
			continue

		## (2) Da entrada tem de dar para CHEGAR na saida a pe. Existir a saida
		## nao basta: ela pode estar do outro lado de um muro.
		var alcance := _andar_de(g, entrada)
		if not alcance.has(saida):
			presos.append(id)

		## (3) E todo morador tem de ser alcancavel. NPC atras de um muro tem
		## fala escrita, arte feita, e ninguem nunca ouve.
		for n: Dictionary in v.get("npcs", []):
			var c := Vector2i(n["cell"])
			if not g.pisavel(c):
				npc_ilhado.append("%s/%s" % [id, String(n["id"])])
				continue
			## Ao LADO de uma casa alcancavel, e nao na propria: quem fala esta
			## em pe na casa dele, e o jogador chega ate ele, nao em cima.
			var vizinho := false
			for d in BattleGrid.CARDEAIS:
				if alcance.has(c + d):
					vizinho = true
			if not vizinho:
				npc_ilhado.append("%s/%s" % [id, String(n["id"])])

		## (4) Dois moradores na mesma casa, ou um morador em cima da porta.
		var vistas: Array[Vector2i] = []
		for n2: Dictionary in v.get("npcs", []):
			var c2 := Vector2i(n2["cell"])
			if vistas.has(c2) or c2 == entrada or c2 == saida:
				empilhados.append("%s/%s" % [id, String(n2["id"])])
			vistas.append(c2)

	_ok(sem_chao.is_empty(), "entrada e saida de toda vila sao chao%s" % (
		"" if sem_chao.is_empty() else " — " + ", ".join(sem_chao)))
	_ok(presos.is_empty(), "de dentro de toda vila da para chegar na saida%s" % (
		"" if presos.is_empty() else " — " + ", ".join(presos)))
	_ok(npc_ilhado.is_empty(), "todo morador esta ao alcance de quem anda%s" % (
		"" if npc_ilhado.is_empty() else " — " + ", ".join(npc_ilhado)))
	_ok(empilhados.is_empty(), "ninguem divide casa com outro nem com a porta%s" % (
		_poucos(empilhados)))

	## E o porte declarado no mapa-mundi bate com quanta gente mora ali. Um
	## posto de fronteira com oito moradores desmente a propria descricao.
	var porte_errado: Array[String] = []
	for id2: String in Vilas.ordem():
		var v2 := Vilas.obter(id2)
		var regiao := MundoMapa.regiao_da_vila(id2)
		var porte := String(MundoMapa.vila_de(regiao).get("porte", ""))
		var esperado := int(Vilas.ELENCO_POR_PORTE.get(porte, -1))
		var quantos: int = (v2.get("npcs", []) as Array).size()
		if esperado != quantos:
			porte_errado.append("%s: %s pede %d, tem %d" % [
				id2, porte, esperado, quantos])
	_ok(porte_errado.is_empty(), "o elenco de cada vila bate com o porte dela%s" % (
		"" if porte_errado.is_empty() else " — " + ", ".join(porte_errado)))

	## E o CENARIO de toda vila e cenario de vila.
	##
	## Este e o teste que faltava, e a falta dele custou uma rodada inteira. A
	## paleta "vila" existia em `TerrainBuilder` desde que o bioma foi escrito, e
	## nunca foi usada: `_escolher_bioma` so sabia perguntar a `TerrainMaps`, o
	## catalogo dos CAMPOS, onde vila nenhuma esta escrita. Toda vila caia calada
	## no bioma padrao — ruina — e as casas da praca sairam como colunas
	## quebradas de escombro. Nada dava erro. A suite ficava verde.
	##
	## As duas metades do teste sao as duas metades do defeito:
	##
	##   1. o bioma declarado tem de EXISTIR no construtor, senao ele cai no
	##      padrao em silencio (a mesma falha calada que os campos ja cobrem);
	##   2. e o bloqueio desse bioma tem de ser CASA. E o que impede um povoado
	##      novo de nascer com o cenario de um campo de batalha: numa praca onde
	##      mora gente, o que fecha a passagem e a casa de alguem.
	var sem_paleta: Array[String] = []
	var sem_casa: Array[String] = []
	for id3: String in Vilas.ordem():
		var bioma := Vilas.bioma(id3)
		if not TerrainBuilder.BIOMAS.has(bioma):
			sem_paleta.append("%s→%s" % [id3, bioma])
			continue
		var forma := String(TerrainBuilder.BIOMAS[bioma].get("bloqueio", ""))
		if forma != "casa":
			sem_casa.append("%s→%s (%s)" % [id3, bioma, forma])
	_ok(sem_paleta.is_empty(), "todo bioma de vila existe no construtor%s" % (
		"" if sem_paleta.is_empty() else " — " + ", ".join(sem_paleta)))
	_ok(sem_casa.is_empty(), "em toda vila o que bloqueia e CASA%s" % (
		"" if sem_casa.is_empty() else " — " + ", ".join(sem_casa)))

	## E a vila MONTADA tem de sair com esse bioma.
	##
	## As duas checagens de cima olham os DADOS, e por isso as duas passavam com
	## o defeito inteiro no lugar: a tabela estava certa desde sempre, e o que
	## faltava era `VilaCena` DIZER o bioma ao construtor. Um teste de tabela
	## nunca teria achado isso — foi a captura que achou, e captura ninguem
	## repete a cada mudanca.
	##
	## Entao este monta a cena de verdade, uma vila de cada vez, e pergunta ao
	## terreno construido qual bioma ele usou. Custa cinco montagens de cenario
	## no headless e paga por si: qualquer volta atras na ligacao reprova aqui.
	var lider := UnitFactory.do_personagem("Lu", 8)
	var bioma_errado: Array[String] = []
	for id4: String in Vilas.ordem():
		var cena := VilaCena.new()
		add_child(cena)
		cena.montar(id4, lider)
		var montado := cena.terreno.bioma() if cena.terreno != null else ""
		if montado != Vilas.bioma(id4):
			bioma_errado.append("%s: pediu %s, montou %s" % [
				id4, Vilas.bioma(id4), montado])
		cena.queue_free()
	_ok(bioma_errado.is_empty(), "a vila montada sai com o bioma que declarou%s" % (
		"" if bioma_errado.is_empty() else " — " + ", ".join(bioma_errado)))


## Na vila, todo boneco montado conhece a camera — e o desenho gira junto.
##
## Este teste existe por causa de um defeito que o cliente sentiu jogando e que
## a suite inteira nao via: em `VilaCena` ninguem atribuia `sprite.camera`.
##
## Sem camera, `UnitSprite3D` desenha pelo facing CRU do mundo — o que esta
## certo fora de cena (folha de modelos, testes) e errado dentro de uma cena que
## gira. Depois de um Q o boneco continuava desenhando como se a camera nao
## tivesse saido do lugar: andando para o alto da tela mostrava perfil, andando
## de lado mostrava as costas. Nada acusava, porque o padrao SEM camera e um
## valor valido — e valor neutro que funciona e o defeito que atravessa a suite.
##
## As duas metades cobram coisas diferentes de proposito. A primeira e a
## LIGACAO; sozinha, ela se satisfaria com qualquer camera amarrada ali. A
## segunda e o EFEITO, e le a quina pela camera DO PROPRIO BONECO: se a ligacao
## sumir, e por ali que ela some.
func _teste_o_boneco_da_vila_gira_com_a_camera() -> void:
	print("\n[o boneco da vila gira com a camera]")
	var lider := UnitFactory.do_personagem("Lu", 8)
	var sem_camera: Array[String] = []
	var nao_gira: Array[String] = []
	for id5: String in Vilas.ordem():
		var cena := VilaCena.new()
		add_child(cena)
		cena.montar(id5, lider)

		for b: UnitSprite3D in _bonecos_da(cena):
			## 1. LIGACAO: o boneco aponta para a camera DESTA cena.
			if b.camera != cena.cam:
				sem_camera.append("%s/%s" % [id5, b.name])
				nao_gira.append("%s/%s: sem camera" % [id5, b.name])
				continue
			## 2. EFEITO: girando a cena, a vista que este boneco desenha tem de
			## mudar. A quina e lida por `b.camera`, e nao por `cena.cam`: e o
			## caminho que o desenho percorre de verdade, e o unico que reprova
			## quando a ligacao volta a faltar.
			var facing: Vector2i = b.unidade.facing
			var antes := UnitSprite3D.vista_para(facing, b.camera.quartos_do_jogador())
			cena.cam.girar_conferencia(TacticsCamera.PASSO_GIRO)
			var depois := UnitSprite3D.vista_para(facing, b.camera.quartos_do_jogador())
			cena.cam.girar_conferencia(-TacticsCamera.PASSO_GIRO)
			if antes.is_empty() or antes == depois:
				nao_gira.append("%s/%s: quina nao muda o desenho" % [id5, b.name])
		cena.queue_free()
	_ok(sem_camera.is_empty(), "todo boneco da vila conhece a camera da cena%s" % (
		"" if sem_camera.is_empty() else " — " + ", ".join(sem_camera)))
	_ok(nao_gira.is_empty(), "e girar a cena troca o desenho do boneco%s" % (
		"" if nao_gira.is_empty() else " — " + ", ".join(nao_gira)))


## A bolha de fala sai de quem fala, e nunca cobre quem fala.
##
## `lugar_da_bolha` e estatica e pura pelo mesmo motivo que a do menu de acao: a
## colocacao depende de tela, tamanho e ancora, e um teste que monte a cena so
## consegue conferir a combinacao que aquela cena tem. Pura, o teste varre a
## tela inteira de 40 em 40 pixels e cobra as tres promessas em todos os pontos.
##
## A terceira e a que importa e a que ninguem lembra de escrever: a bolha nao
## pode cobrir a cabeca de onde ela sai. Uma bolha que cobre o falante e pior
## que uma bolha no rodape, porque promete apontar e aponta para si mesma.
func _teste_a_bolha_de_fala_sai_de_quem_fala() -> void:
	print("\n[a bolha de fala sai de quem fala]")
	var tela := Vector2(960.0, 600.0)
	var tam := Vector2(600.0, 140.0)
	var margem := 28.0
	var folga := 26.0

	## Sem ancora, a fala vai para o rodape — e nao para um canto. Fala sem dono
	## visivel ainda e fala; o rodape e onde o genero inteiro a coloca.
	var solta := CaixaDeDialogo.lugar_da_bolha(Vector2.INF, tam, tela, margem, folga)
	_ok(absf(solta.x + tam.x * 0.5 - tela.x * 0.5) < 1.0,
		"sem ancora a bolha fica centrada")
	_ok(absf(solta.y + tam.y - (tela.y - margem)) < 1.0,
		"e assentada no rodape")

	var fora: Array[String] = []
	var cobrindo: Array[String] = []
	var y := 0.0
	while y <= tela.y:
		var x := 0.0
		while x <= tela.x:
			var a := Vector2(x, y)
			var c := CaixaDeDialogo.lugar_da_bolha(a, tam, tela, margem, folga)
			if c.x < margem - 0.01 or c.y < margem - 0.01 \
					or c.x + tam.x > tela.x - margem + 0.01 \
					or c.y + tam.y > tela.y - margem + 0.01:
				fora.append("(%d,%d)" % [x, y])
			if Rect2(c, tam).has_point(a):
				cobrindo.append("(%d,%d)" % [x, y])
			x += 40.0
		y += 40.0
	_ok(fora.is_empty(), "a bolha nunca sai da tela%s" % (
		"" if fora.is_empty() else " — %d pontos, ex.: %s" % [fora.size(), fora[0]]))
	_ok(cobrindo.is_empty(), "e nunca cobre quem esta falando%s" % (
		"" if cobrindo.is_empty() else " — %d pontos, ex.: %s" % [
			cobrindo.size(), cobrindo[0]]))

	## Em cima quando cabe, embaixo quando nao cabe. As duas metades: sem a
	## segunda, um morador encostado no alto da tela ficaria com a fala presa na
	## margem, colada na testa dele.
	var meio := CaixaDeDialogo.lugar_da_bolha(Vector2(480.0, 460.0), tam, tela, margem, folga)
	_ok(meio.y + tam.y <= 460.0, "com espaco, a bolha fica ACIMA da cabeca")
	var alto := CaixaDeDialogo.lugar_da_bolha(Vector2(480.0, 30.0), tam, tela, margem, folga)
	_ok(alto.y >= 30.0, "sem espaco em cima, ela desce para baixo da cabeca")

	## E ela SEGUE quem fala na horizontal, senao a bolha de dois moradores lado
	## a lado seria a mesma bolha no mesmo lugar e o rabicho nao resolveria.
	var esq := CaixaDeDialogo.lugar_da_bolha(Vector2(360.0, 460.0), tam, tela, margem, folga)
	var dirr := CaixaDeDialogo.lugar_da_bolha(Vector2(600.0, 460.0), tam, tela, margem, folga)
	_ok(dirr.x > esq.x, "e acompanha quem fala na horizontal")


## As portas: levam a algum lugar, e trazem de volta.
##
## Sao tres degraus, e os dois primeiros nao acham o defeito que importa.
##
## (1) e (2) olham a TABELA — porta apontando para sala que existe, sala com
## saida pisavel e alcancavel a pe. Sao a mesma armadilha das vilas, agora
## dentro de casa: uma sala sem saida alcancavel nao trava, nao avisa, e o
## jogador simplesmente nao sai mais. Barato de cobrar, e tem de ser cobrado.
##
## (3) MONTA a cena e atravessa a porta de verdade. E o unico degrau que ve a
## ligacao: a soleira que chama `entrar_em`, a pilha que lembra de onde se veio,
## a `sair` que sabe distinguir "voltar para a rua" de "voltar para o mapa". Com
## a tabela inteira certa, qualquer uma dessas tres pode faltar e os dois
## primeiros degraus continuam verdes — foi assim que o bioma da vila passou uma
## rodada inteira errado.
func _teste_as_portas_levam_e_trazem() -> void:
	print("\n[as portas levam e trazem de volta]")

	## (1) Porta aponta para lugar que existe, e a soleira e chao de verdade.
	var quebradas: Array[String] = []
	for id: String in Vilas.ordem():
		var g := Vilas.grade(id)
		for p: Dictionary in Vilas.obter(id).get("portas", []):
			var c := Vector2i(p["cell"])
			if not Vilas.existe(String(p["para"])):
				quebradas.append("%s: porta para %s, que nao existe" % [id, p["para"]])
			elif not Vilas.e_dentro(String(p["para"])):
				quebradas.append("%s: porta para %s, que nao e sala" % [id, p["para"]])
			if not g.pisavel(c):
				quebradas.append("%s: soleira %s nao e pisavel" % [id, c])
			## A soleira nao pode ser a saida do povoado, senao um passo faz as
			## duas coisas e ganha a que estiver escrita primeiro no codigo.
			if c == Vector2i(Vilas.obter(id)["saida"]):
				quebradas.append("%s: soleira em cima da saida" % id)
	_ok(quebradas.is_empty(), "toda porta leva a uma sala que existe%s" % (
		"" if quebradas.is_empty() else " — " + ", ".join(quebradas)))

	## (2) Toda sala tem saida, ela e chao, e da para chegar nela andando.
	var presos: Array[String] = []
	var ilhados: Array[String] = []
	for id2: String in Vilas.interiores():
		var v := Vilas.obter(id2)
		var g2 := Vilas.grade(id2)
		var entrada := Vector2i(v["entrada"])
		var saida := Vector2i(v["saida"])
		if not g2.pisavel(entrada) or not g2.pisavel(saida):
			presos.append("%s: entrada ou saida sem chao" % id2)
			continue
		var alcance := _andar_de(g2, entrada)
		if not alcance.has(saida):
			presos.append("%s: nao se chega na saida a pe" % id2)
		## E todo morador tem de ser alcancavel: um NPC atras de um movel e
		## conteudo que ninguem le, e nada acusa.
		for n: Dictionary in v.get("npcs", []):
			var c2 := Vector2i(n["cell"])
			var perto := false
			for d in BattleGrid.CARDEAIS:
				if alcance.has(c2 + d):
					perto = true
			if not perto:
				ilhados.append("%s/%s" % [id2, n["id"]])
	_ok(presos.is_empty(), "de toda sala se sai andando%s" % (
		"" if presos.is_empty() else " — " + ", ".join(presos)))
	_ok(ilhados.is_empty(), "e todo morador de sala e alcancavel%s" % (
		"" if ilhados.is_empty() else " — " + ", ".join(ilhados)))

	## (3) A travessia de verdade, cena montada.
	var lider := UnitFactory.do_personagem("Lu", 8)
	var nao_entrou: Array[String] = []
	var nao_voltou: Array[String] = []
	var vazou: Array[String] = []
	for id3: String in Vilas.ordem():
		var portas: Array = Vilas.obter(id3).get("portas", [])
		if portas.is_empty():
			continue
		## TODAS as portas da vila, e nao so a primeira. Desde 17/09/2026 uma vila
		## tem duas ou tres (casa, loja, castelo), e testar so a primeira deixaria
		## as outras sem prova nenhuma.
		for porta: Dictionary in portas:
			var dentro := String(porta["para"])
			var soleira := Vector2i(porta["cell"])

			var cena := VilaCena.new()
			add_child(cena)
			cena.montar(id3, lider)
			## `saiu` NAO pode disparar ao atravessar uma porta: quem escuta esse
			## sinal e a cena de fora, e ela devolveria o jogador ao mapa-mundi no
			## instante em que ele entrasse numa casa.
			var saiu_disparou := [false]
			cena.saiu.connect(func() -> void: saiu_disparou[0] = true)

			## ANDA ate a soleira e pisa nela, em vez de chamar `entrar_em` direto.
			## Chamando direto, o teste passava mesmo com a soleira desligada do
			## passo — provava que a porta funciona para quem ja sabe abri-la, que e
			## a unica pessoa que nao precisa da porta.
			## A grade DA CENA, e nao uma grade nova: e nela que os moradores estao
			## de pe. Numa grade limpa a rota atravessava a praca em linha reta por
			## cima do guarda, o passo era recusado, e as direcoes seguintes eram
			## aplicadas a partir do lugar errado — o grupo saia andando para o
			## outro lado e caia na saida do povoado. O teste reprovava um defeito
			## que era dele.
			## A rota NAO pode pisar em outra porta nem na saida no caminho. Foi a
			## primeira reprovacao deste teste com duas portas por vila: em Pinho
			## Branco a rota ate a serraria passava por cima da casa da resina, o
			## jogador entrava na casa errada, e o teste acusava a porta certa.
			## Defeito do teste, do mesmo tipo do que ja tinha tracado rota por cima
			## de um morador.
			var evitar: Array[Vector2i] = [Vector2i(Vilas.obter(id3)["saida"])]
			for outra: Dictionary in portas:
				if Vector2i(outra["cell"]) != soleira:
					evitar.append(Vector2i(outra["cell"]))
			for d: Vector2i in _rota_ate(cena.grade, cena.celula_do_grupo(), soleira, evitar):
				cena.andar_para(d)
			## Desde 08/10/2026 chegar na soleira NAO entra: o passo para ali e
			## quem atravessa e o botao (pedido do cliente). Este teste andava
			## ate a porta e conferia o outro lado; agora ele tambem aperta.
			cena.atravessar()
			if cena.id != dentro:
				nao_entrou.append("%s: pediu %s, ficou em %s" % [id3, dentro, cena.id])
			## Nao se cobra a paleta "interior" pelo nome: desde 17/09/2026 o
			## castelo usa a paleta "salao", que e de pedra. O que faz a sala ser
			## sala e o ENTORNO dela ser parede, e e isso que se pergunta — cobrar
			## o nome obrigaria a mexer no teste a cada paleta nova de cômodo.
			elif cena.terreno == null or String(TerrainBuilder.BIOMAS.get(
					cena.terreno.bioma(), {}).get("entorno", "")) != "sala":
				nao_entrou.append("%s: %s montou num bioma que nao e de sala (%s)" % [
					id3, dentro, "" if cena.terreno == null else cena.terreno.bioma()])

			cena.sair()
			if cena.id != id3:
				nao_voltou.append("%s: saiu de %s e foi parar em %s" % [id3, dentro, cena.id])
			elif cena.celula_do_grupo() != soleira:
				## Volta-se PARA A SOLEIRA, e nao para a entrada do povoado. Sair de
				## uma casa e reaparecer do outro lado da praca e teletransporte com
				## porta, e o jogador perde o lugar de onde estava.
				nao_voltou.append("%s: voltou em %s, esperava %s" % [
					id3, cena.celula_do_grupo(), soleira])
			if saiu_disparou[0]:
				vazou.append(id3)
			cena.queue_free()
	_ok(nao_entrou.is_empty(), "atravessar a porta monta a sala%s" % (
		"" if nao_entrou.is_empty() else " — " + ", ".join(nao_entrou)))
	_ok(nao_voltou.is_empty(), "e sair da sala devolve o grupo a propria soleira%s" % (
		"" if nao_voltou.is_empty() else " — " + ", ".join(nao_voltou)))
	_ok(vazou.is_empty(), "sem largar o jogador no mapa-mundi no caminho%s" % (
		"" if vazou.is_empty() else " — " + ", ".join(vazou)))


## Os passos de `origem` ate `destino`, como direcoes cardeais. Lista vazia
## quando nao ha caminho — e ai o teste que a usa reprova por outro motivo, que
## e o certo: caminho inexistente ja e o defeito.
func _rota_ate(g: BattleGrid, origem: Vector2i, destino: Vector2i,
		evitar: Array[Vector2i] = []) -> Array[Vector2i]:
	var veio := {origem: origem}
	var fila: Array[Vector2i] = [origem]
	while not fila.is_empty():
		var atual: Vector2i = fila.pop_front()
		if atual == destino:
			break
		for d in BattleGrid.CARDEAIS:
			var viz: Vector2i = atual + d
			if veio.has(viz) or not g.pisavel(viz):
				continue
			## Casa ocupada nao serve: quem anda pela vila desvia de morador,
			## e uma rota que passa por dentro de gente nao e uma rota.
			if not g.livre(viz):
				continue
			if viz != destino and evitar.has(viz):
				continue
			if absi(g.altura(viz) - g.altura(atual)) > BattleGrid.DEGRAU_MAXIMO:
				continue
			veio[viz] = atual
			fila.append(viz)
	if not veio.has(destino):
		return []
	var passos: Array[Vector2i] = []
	var c := destino
	while c != origem:
		var antes: Vector2i = veio[c]
		passos.push_front(c - antes)
		c = antes
	return passos


## Dentro de casa, a parede da frente sai da frente — e so ela.
##
## Um comodo fechado visto de fora e uma caixa: sem cortar a parede de ca, a
## camera olharia para o lado de fora de um cubo. Cortar e a solucao da
## referencia, e ela tem um jeito de dar errado que nao faz barulho: cortar a
## parede ERRADA. A sala continua fechada, o jogador continua vendo madeira, e o
## que ele ve e o avesso do comodo. Nada trava, nada avisa.
##
## Por isso as quatro quinas, e por isso a conta e pura e fica em `TerrainBuilder`
## em vez de morar dentro do `_process` da vila.
func _teste_a_parede_da_frente_sai_da_frente() -> void:
	print("\n[a parede da frente sai da frente]")
	## Na quina inicial a lente esta do lado +Z, que e a parede de indice 2 (a
	## ordem das paredes e -Z, +X, +Z, -X). Este numero e a ancora de todo o
	## resto: se ele mudar, o comodo abriu pelo lado errado.
	_ok(TerrainBuilder.parede_da_frente(TacticsCamera.YAW_INICIAL) == 2,
		"na quina inicial some a parede de tras da lente")

	## Cada quarto de volta troca de parede, e as quatro sao diferentes. Uma
	## tabela errada pode acertar uma quina por acaso; nao acerta as quatro.
	var vistas: Array[int] = []
	for q: int in range(4):
		vistas.append(TerrainBuilder.parede_da_frente(
			TacticsCamera.YAW_INICIAL + TacticsCamera.PASSO_GIRO * float(q)))
	var repetidas := false
	for i: int in range(4):
		for j: int in range(4):
			if i != j and vistas[i] == vistas[j]:
				repetidas = true
	_ok(not repetidas, "as quatro quinas somem quatro paredes diferentes — %s" % str(vistas))

	## E volta inteira devolve a mesma parede: o angulo e acumulado e nunca
	## normalizado (ver `TacticsCamera.retomar_angulo_do_jogador`), entao depois
	## de algumas voltas ele passa de mil graus. Uma conta que use o angulo cru
	## sem envolve-lo comeca a errar exatamente ali, e demora dias para aparecer.
	var longe := true
	for v: int in range(-3, 4):
		if TerrainBuilder.parede_da_frente(TacticsCamera.YAW_INICIAL + 360.0 * float(v)) != 2:
			longe = false
	_ok(longe, "e voltas inteiras nao mudam nada")


## O recheio das salas: o movel esta onde se bate, e nenhuma celula fica vazia.
##
## Um interior tem duas listas que precisam concordar com o mapa ASCII, e as
## duas falham em silencio quando discordam:
##
## - Movel numa celula PISAVEL vira um armario que o jogador atravessa.
## - Celula bloqueada SEM movel declarado vira um bloqueio invisivel — o
##   jogador bate numa parede que nao existe na tela. Este e o pior dos dois,
##   porque nada aparece: o construtor cai na arca padrao so quando alguem
##   escreveu a celula no mapa e esqueceu de dizer o que ha nela.
##
## E o terceiro degrau e o tipo: nome de movel escrito errado tambem cai na arca
## padrao, e uma sala inteira de arcas foi exatamente o defeito que o cliente
## apontou. Silencio nao pode ser o comportamento de nada disso.
func _teste_o_recheio_das_salas() -> void:
	print("\n[o recheio das salas]")
	var flutuando: Array[String] = []
	var vazias: Array[String] = []
	var tipo_torto: Array[String] = []
	var tapete_torto: Array[String] = []
	var sem_janela: Array[String] = []

	for id: String in Vilas.interiores():
		var g := Vilas.grade(id)
		var moveis := Vilas.moveis(id)
		## (1) Todo movel declarado esta numa celula que BLOQUEIA.
		for c: Vector2i in moveis:
			if g.pisavel(c):
				flutuando.append("%s/%s" % [id, c])
			if not MoveisInterior.TIPOS.has(String(moveis[c])):
				tipo_torto.append("%s/%s: %s" % [id, c, moveis[c]])

		## (2) E toda celula que bloqueia tem movel declarado.
		for y: int in range(g.height):
			for x: int in range(g.width):
				var c2 := Vector2i(x, y)
				if not g.pisavel(c2) and g.terreno(c2) != "abismo" \
						and not moveis.has(c2):
					vazias.append("%s/%s" % [id, c2])

		## (3) Tapete fica onde se PISA. Tapete em cima de movel e tapete que
		## ninguem ve, e some sem dar erro.
		for t: Vector2i in Vilas.tapetes(id):
			if not g.pisavel(t):
				tapete_torto.append("%s/%s" % [id, t])

		## (4) Toda sala tem janela.
		##
		## Nao e capricho de decoracao: a janela e a unica FONTE DE LUZ do
		## comodo (ver `_montar_deco_parede`). Sem ela a sala fica so com a luz
		## ambiente, que e chapada — toda face recebe o mesmo tanto, o volume
		## some, e o cenario perde a hora do dia. Uma sala sem janela nao fica
		## escura: fica sem relevo, que e pior e mais dificil de notar.
		var tem_janela := false
		for d: Dictionary in Vilas.deco_parede(id):
			if not MoveisInterior.TIPOS_PAREDE.has(String(d.get("tipo", ""))):
				tipo_torto.append("%s/parede: %s" % [id, d.get("tipo", "")])
			if String(d.get("tipo", "")) == "janela":
				tem_janela = true
		if not tem_janela:
			sem_janela.append(id)

	_ok(flutuando.is_empty(), "todo movel fica numa celula que bloqueia%s" % (
		"" if flutuando.is_empty() else " — " + ", ".join(flutuando)))
	_ok(vazias.is_empty(), "e toda celula que bloqueia tem movel dito%s" % (
		"" if vazias.is_empty() else " — " + ", ".join(vazias)))
	_ok(tipo_torto.is_empty(), "nenhum movel tem tipo que nao existe%s" % (
		"" if tipo_torto.is_empty() else " — " + ", ".join(tipo_torto)))
	_ok(tapete_torto.is_empty(), "todo tapete fica onde se pisa%s" % (
		"" if tapete_torto.is_empty() else " — " + ", ".join(tapete_torto)))
	_ok(sem_janela.is_empty(), "e toda sala tem janela, que e a luz dela%s" % (
		"" if sem_janela.is_empty() else " — " + ", ".join(sem_janela)))

	## E o giro: encostado numa borda, o movel olha para DENTRO.
	##
	## Errar aqui e silencioso do jeito mais caro: um armario de costas continua
	## sendo um armario, so que com a louca virada para a parede — e a louca e a
	## unica coisa clara dele. A conta e pura, entao as quatro bordas custam
	## quatro linhas.
	_ok(is_equal_approx(TerrainBuilder.giro_para_dentro(Vector2i(3, 0), 7, 6), 0.0),
		"movel na borda de tras olha para a sala")
	_ok(is_equal_approx(TerrainBuilder.giro_para_dentro(Vector2i(3, 5), 7, 6), PI),
		"movel na borda da frente olha para tras")
	_ok(is_equal_approx(TerrainBuilder.giro_para_dentro(Vector2i(0, 2), 7, 6), PI * 0.5),
		"movel na borda esquerda olha para a direita")
	_ok(is_equal_approx(TerrainBuilder.giro_para_dentro(Vector2i(6, 2), 7, 6), -PI * 0.5),
		"e o da direita olha para a esquerda")


## A SALA DA FOTO: o padrao de interior de 30/09/2026.
##
## O cliente mandou uma foto de interior em 23/09 e disse, em 30/09, que a
## referencia nao estava sendo bem lida. A leitura virou numero — a foto foi
## MEDIDA pixel a pixel, e a medicao esta em
## `02-Conhecimento/Especificacao-Interiores.md`. Este teste cobra os numeros que
## sairam dela, e nao o gosto.
##
## Por que cada um deles e cobrado aqui e nao olhado na captura:
##
## 1. **Saturacao.** O defeito de fundo da sala antiga era esse, e ele nao se ve
##    numa captura isolada — so comparando duas. A foto tem 0,15 de saturacao
##    mediana; a nossa tinha 0,58. O numero e a unica forma de a proxima paleta
##    nao voltar a errar por quatro vezes sem ninguem notar.
##
## 2. **Parede mais clara que o chao.** E a quina entre as duas que diz onde a
##    sala acaba; com o mesmo valor nos dois, o comodo perde o canto. Na versao
##    anterior os dois estavam em 0,30 — empatados.
##
## 3. **Chao de pano so.** Tampa por tile repete a mesma textura a cada metro e o
##    olho acha a grade na hora; a sala passa a ser medida em quadrados em vez de
##    ser medida pela pessoa. O que se pergunta e pela MALHA — existe um `Chao_`
##    unico —, e nao pelo nome do piso: nome se troca, e o defeito volta calado.
##
## 4. **Densidade e uma peca alta.** As duas regras de composicao do kit que se
##    pode contar. A sala antiga tinha seis pecas em quarenta e duas celulas e
##    nenhuma mais alta que o boneco: um deposito, nao um lugar onde alguem
##    trabalha.
func _teste_a_sala_da_foto() -> void:
	print("\n[a sala da foto]")
	var b: Dictionary = TerrainBuilder.BIOMAS["interior"]

	## (1) Nenhuma superficie de cenario de interior passa de 0,22 de saturacao.
	var berrantes: Array[String] = []
	for chave: String in ["laje", "musgo_a", "musgo_b", "escombro", "parede",
			"coluna", "anel"]:
		var cor: Color = b[chave]
		if cor.s > 0.22:
			berrantes.append("%s (%.2f)" % [chave, cor.s])
	_ok(berrantes.is_empty(),
		"nenhuma superficie de interior passa de 0,22 de saturacao%s" % _poucos(berrantes))

	## (2) A parede e mais clara que o chao, com folga de um quinto.
	var parede: Color = b["anel"]
	var chao: Color = b["laje"]
	_ok(parede.v > chao.v * 1.20,
		"e a parede e mais clara que o chao (%.2f contra %.2f)" % [parede.v, chao.v])

	## (3) O chao de uma sala e um pano so.
	var t := TerrainBuilder.new()
	add_child(t)
	t.definir_bioma("interior")
	t.definir_recheio(Vilas.moveis("selane_armazem"),
		Vilas.deco_parede("selane_armazem"), Vilas.tapetes("selane_armazem"))
	t.construir(Vilas.grade("selane_armazem"))
	var panos := 0
	var com_tampa := 0
	for filho: Node in t.find_child("Tiles", false, false).get_children():
		if String(filho.name).begins_with("Chao_"):
			panos += 1
		elif String(filho.name).begins_with("Tile_"):
			for neto: Node in filho.get_children():
				if neto is MeshInstance3D:
					com_tampa += 1
	_ok(panos > 0, "o chao da sala e um pano so (%d malhas de chao)" % panos)
	_ok(com_tampa == 0,
		"e nenhum tile ganha tampa propria (%d ganharam)" % com_tampa)
	t.free()

	## (4) A sala-modelo: densidade e uma peca alta so.
	var g := Vilas.grade("selane_armazem")
	var moveis := Vilas.moveis("selane_armazem")
	var celulas := g.width * g.height
	var altas := 0
	for c: Vector2i in moveis:
		if MoveisInterior.ALTAS.has(String(moveis[c])):
			altas += 1
	_ok(float(moveis.size()) / float(celulas) >= 0.30,
		"a sala-modelo tem %d pecas em %d celulas" % [moveis.size(), celulas])
	_ok(altas == 1, "e uma peca alta, nao duas (%d)" % altas)

	## (5) E ela continua conexa: da soleira se chega a todo o chao.
	var vistas := _andar_de(g, Vector2i(Vilas.obter("selane_armazem")["saida"]))
	var pisaveis := 0
	for y: int in range(g.height):
		for x: int in range(g.width):
			if g.pisavel(Vector2i(x, y)):
				pisaveis += 1
	_ok(vistas.size() == pisaveis,
		"e da soleira se alcanca todo o chao (%d de %d)" % [vistas.size(), pisaveis])

	## (6) E AS TRINTA E OITO, e nao so a modelo.
	##
	## As outras trinta e sete foram adensadas em 02/10/2026 contra a mesma
	## especificacao. O que se cobra aqui e o que vale para todas: densidade,
	## limite de peca alta, caminho e a janela com chao onde cair.
	##
	## O limite de pecas altas ESCALA com a sala. "Uma alta por sala" foi medido
	## numa sala de 7x6; o que a regra quer dizer e que duas pecas altas brigam
	## pelo alto do mesmo quadro, e num salao de 11x8 elas nem aparecem juntas.
	## Uma a cada 45 celulas.
	var ralas: Array[String] = []
	var empilhadas: Array[String] = []
	var partidas: Array[String] = []
	var janela_no_movel: Array[String] = []
	for id: String in Vilas.interiores():
		var gg := Vilas.grade(id)
		var mv := Vilas.moveis(id)
		var total := gg.width * gg.height
		if float(mv.size()) / float(total) < 0.30:
			ralas.append("%s (%d/%d)" % [id, mv.size(), total])
		var alts := 0
		for c2: Vector2i in mv:
			if MoveisInterior.ALTAS.has(String(mv[c2])):
				alts += 1
		var limite: int = maxi(1, int(round(float(total) / 45.0)))
		if alts > limite:
			empilhadas.append("%s (%d, cabe %d)" % [id, alts, limite])
		var pisadas := 0
		for y2: int in range(gg.height):
			for x2: int in range(gg.width):
				if gg.pisavel(Vector2i(x2, y2)):
					pisadas += 1
		if _andar_de(gg, Vector2i(Vilas.obter(id)["saida"])).size() != pisadas:
			partidas.append(id)
		## A janela precisa de CHAO onde cair. Com ela sobre uma celula de movel,
		## a luz bate nas costas do armario e o comodo fica sem a mancha clara
		## que a referencia tem — e isso nao da erro nenhum, so some.
		for d: Dictionary in Vilas.deco_parede(id):
			if String(d.get("tipo", "")) != "janela" or int(d.get("lado", 0)) != 0:
				continue
			var cx := int(round(float(d.get("u", 0.5)) * float(gg.width) - 0.5))
			cx = clampi(cx, 0, gg.width - 1)
			if not gg.pisavel(Vector2i(cx, 0)):
				janela_no_movel.append("%s (x=%d)" % [id, cx])
	_ok(ralas.is_empty(), "as %d salas tem ao menos 0,30 peca por celula%s" % [
		Vilas.interiores().size(), _poucos(ralas)])
	_ok(empilhadas.is_empty(), "e nenhuma tem peca alta a mais%s" % _poucos(empilhadas))
	_ok(partidas.is_empty(), "e de toda soleira se alcanca todo o chao%s" % _poucos(partidas))
	_ok(janela_no_movel.is_empty(),
		"e toda janela do fundo tem chao onde cair%s" % _poucos(janela_no_movel))


## A SOMBRA DE CONTATO existe, e existe ACIMA do chao.
##
## Ela estava escrita desde sempre em `UnitSprite3D` — disco oval, material
## proprio, alfa medido — e nao aparecia em tela nenhuma. O motivo e o mesmo que
## ja tinha comido os tapetes das salas: o chao continuo e um pano que corre a
## `TerrainBuilder.ALTO_DO_CHAO` acima do tile, e a sombra estava exatamente
## nessa altura. Coplanares, o chao ganha, e a sombra some sem erro nenhum.
##
## Este teste e de DOIS niveis de propósito:
##
## 1. a constante da sombra e maior que a do chao — cobra a regra;
## 2. e o no vivo, depois de um quadro de `_process`, esta mesmo la em cima.
##
## O segundo existe porque o primeiro nao bastava: o construtor punha a sombra
## na altura certa e uma linha de `_process`, que roda todo quadro, a devolvia
## para dentro do chao com um 0,012 escrito de novo. Corrigir so o construtor
## nao mudou um pixel, e por um bom tempo a conclusao foi que o problema nao era
## altura. Cobrar a constante sem cobrar o no deixaria essa porta aberta.
## A PECA POR OFICIO: o que faz uma sala ser ELA, e nao uma sala qualquer.
##
## O defeito que isto conserta foi CONTADO, nao sentido: antes desta rodada 35
## das 38 salas carregavam o mesmo conjunto — arca, armario, banco, barril,
## caixotes, cesto, mesa, sacaria, tonel. A taberna e a botica tinham a mesma
## mobilia, e a sala dizia "interior" sem nunca dizer QUAL. Uma unica sala, em
## 38, tinha um objeto que so ela tinha.
##
## A cobranca (2) e a que faz o trabalho. Sem o teto, a cobranca (1) se
## satisfaz pondo a MESMA peca nas 38, e o enchimento volta com outro nome. Com
## 38 salas e no maximo 4 cada ficam forcados ao menos DEZ oficios distintos em
## cena: a variedade nao e pedida aqui, ela e consequencia aritmetica do teto.
func _teste_a_peca_por_oficio() -> void:
	print("
[a peca por oficio]")
	var sem_oficio: Array[String] = []
	var conta := {}

	for id: String in Vilas.interiores():
		var moveis := Vilas.moveis(id)
		var daqui := {}
		for c: Vector2i in moveis:
			var p := String(moveis[c])
			if MoveisInterior.OFICIOS.has(p):
				daqui[p] = true
		if daqui.is_empty():
			sem_oficio.append(id)
		for p: String in daqui:
			conta[p] = int(conta.get(p, 0)) + 1

	## (1) Toda sala carrega ao menos uma peca de oficio.
	_ok(sem_oficio.is_empty(),
		"toda sala tem peca de oficio (%d sem)" % sem_oficio.size())
	if not sem_oficio.is_empty():
		print("      sem oficio: ", sem_oficio)

	## (2) E nenhuma peca de oficio aparece em mais de QUATRO salas.
	var repetida := ""
	var maior := 0
	for p: String in conta:
		if int(conta[p]) > maior:
			maior = int(conta[p])
			repetida = p
	_ok(maior <= 4,
		"nenhum oficio em mais de 4 salas (maior: %s em %d)" % [repetida, maior])

	## (3) Todo oficio existe no catalogo. Sem isto uma sala pode referenciar um
	## oficio que `montar` nao conhece: a sala monta, a suite fica verde, e no
	## lugar da peca nao aparece NADA. E a familia de defeito desta casa — a peca
	## existe, o codigo esta la, e a tela nao mostra.
	var fora: Array[String] = []
	for p: String in MoveisInterior.OFICIOS:
		if not MoveisInterior.TIPOS.has(p):
			fora.append(p)
	_ok(fora.is_empty(), "todo oficio esta no catalogo (%s fora)" % str(fora))

	## (4) E nenhum oficio e peca ALTA. O oficio ocupa a altura do MEIO, que
	## estava vazia; o alto do quadro ja tem dono (uma peca alta por sala), e
	## duas massas altas brigando pelo alto foi o defeito que a sala modelo
	## documentou por escrito.
	var altas_demais: Array[String] = []
	for p: String in MoveisInterior.OFICIOS:
		if MoveisInterior.ALTAS.has(p):
			altas_demais.append(p)
	_ok(altas_demais.is_empty(), "nenhum oficio e peca alta (%s)" % str(altas_demais))

	print("      oficios em cena: %d distintos, maior repeticao %d"
		% [conta.size(), maior])


func _teste_a_sombra_de_contato() -> void:
	print("
[a sombra de contato]")
	_ok(UnitSprite3D.ALTURA_DA_SOMBRA > TerrainBuilder.ALTO_DO_CHAO,
		"a sombra fica acima do chao continuo (%.3f contra %.3f)" % [
			UnitSprite3D.ALTURA_DA_SOMBRA, TerrainBuilder.ALTO_DO_CHAO])

	var cena := VilaCena.new()
	add_child(cena)
	cena.montar("selane_docas", UnitFactory.do_personagem("Lu", 8))
	var lider: Node = cena.find_child("Lider", true, false)
	var disco: MeshInstance3D = null
	if lider != null:
		for f: Node in lider.get_children():
			if f is MeshInstance3D:
				disco = f
				break
	_ok(disco != null, "e todo boneco leva o disco de sombra")
	if disco != null:
		## `_process` CHAMADO A MAO, e nao esperado.
		##
		## A primeira versao desta cobranca lia a altura logo depois de montar e
		## dizia, num comentario, que o `_process` ja havia corrido. Nao havia:
		## montar e ler acontecem na mesma pilha de chamada, e quadro nenhum
		## passou no meio. O resultado foi uma cobranca VAZIA — ela passava com o
		## defeito de pe, e so apareceu porque a reversao a plantou de volta e
		## ela nao reprovou. Cobranca que nao reprova com o defeito plantado nao
		## esta cobrando nada.
		##
		## Chamar `_process` direto e feio e e o que torna a cobranca real: e
		## exatamente ali que estava o 0,012 escrito de novo, por cima do que o
		## construtor tinha posto.
		lider.call("_process", 0.016)
		_ok(absf(disco.position.y - UnitSprite3D.ALTURA_DA_SOMBRA) < 0.0005,
			"e o quadro seguinte nao a devolve para o chao (%.3f)" % disco.position.y)
		_ok(disco.visible and disco.transparency < 0.01,
			"e visivel, e nao transparente")

		## E A MANCHA FICA NO CHAO QUANDO O CORPO SOBE.
		##
		## Pergunta do Diretor, e ela e a certa: sombra que sobe junto com o pe
		## deixa de ser contato e vira enfeite preso no boneco — ele passa a
		## flutuar com a propria sombra a tiracolo. Em chao plano a passada nem
		## levanta o corpo (`ARCO_PASSO` e zero), mas subindo degrau levanta, e e
		## ai que isto se cobra.
		var antes_y := disco.global_position.y
		lider.set("_arco", 0.22)
		lider.call("_process", 0.016)
		_ok(absf(disco.global_position.y - antes_y) < 0.0005,
			"e com o corpo levantado 0,22 ela nao sobe junto (%.4f de diferenca)"
			% absf(disco.global_position.y - antes_y))
		## E ela ENCOLHE, que e o sinal que diz ao olho que ele saiu do chao.
		_ok(disco.scale.x < 0.98,
			"e encolhe para marcar que o pe saiu do chao (%.2f)" % disco.scale.x)
	cena.free()


## A mobilia de rua esta onde o mapa diz que ela esta.
##
## Este teste nasceu de um erro que eu ja tinha cometido uma vez com os moveis de
## dentro de casa e cometi de novo na rua: escrevi a lista de objetos em (2,1) e
## desenhei a celula "o" em (1,1). O resultado nao foi erro nenhum — o poste caiu
## no padrao ("marco") e o "poste" declarado ficou numa celula pisavel, onde
## objeto nenhum e construido. A rua saiu com cinco marcos iguais e eu so
## descobri olhando a captura.
##
## As duas metades sao as mesmas do recheio das salas, e por isso ficam juntas
## num teste so: objeto em celula que nao bloqueia e objeto que nunca aparece;
## celula "o" sem objeto dito e o padrao entrando em silencio.
func _teste_a_mobilia_de_rua() -> void:
	print("
[a mobilia de rua]")
	var flutuando: Array[String] = []
	var mudas: Array[String] = []
	var tipo_torto: Array[String] = []
	for id: String in Vilas.ordem():
		var g := Vilas.grade(id)
		var objs := Vilas.objetos(id)
		for c: Vector2i in objs:
			if g.pisavel(c) or g.altura(c) != 0:
				flutuando.append("%s/%s" % [id, c])
			if not MobiliaRua.TIPOS.has(String(objs[c])):
				tipo_torto.append("%s/%s: %s" % [id, c, objs[c]])
		for y: int in range(g.height):
			for x: int in range(g.width):
				var c2 := Vector2i(x, y)
				## Celula que bloqueia na altura ZERO e mobilia de rua: e a
				## definicao do simbolo "o". Na altura 1 e predio, e predio nao
				## precisa ser declarado — o tipo dele sai da posicao.
				if not g.pisavel(c2) and g.terreno(c2) != "abismo" \
						and g.altura(c2) == 0 and not objs.has(c2):
					mudas.append("%s/%s" % [id, c2])
	_ok(flutuando.is_empty(), "todo objeto de rua fica numa celula \"o\"%s" % (
		_poucos(flutuando)))
	_ok(mudas.is_empty(), "e toda celula \"o\" tem objeto dito%s" % _poucos(mudas))
	_ok(tipo_torto.is_empty(), "nenhum objeto de rua tem tipo que nao existe%s" % (
		_poucos(tipo_torto)))


## A ilha do mapa-mundi: toda regiao existe, e da para chegar a pe em todas.
##
## E o mesmo teste da saida da vila, um andar acima. Uma vila sem saida
## alcancavel perde a sessao do jogador; uma REGIAO sem terra ligando ate ela
## perde a campanha inteira — e do mesmo jeito calado, porque a regiao continua
## no mapa, continua na lista de viagem e continua com campo de batalha escrito.
## Nada trava. O jogador simplesmente anda pela costa e nao acha caminho.
##
## O desenho da ilha e GERADO das posicoes das regioes, entao este risco e real
## e permanente: mover uma regiao no `MundoMapa` muda a ilha, e nada garante que
## os istmos continuem se encontrando depois.
func _teste_a_ilha_liga_as_regioes() -> void:
	print("
[a ilha do mapa-mundi]")
	var g := MapaMundo.grade()
	_ok(g.width == MapaMundo.LARGURA and g.height == MapaMundo.ALTURA,
		"a ilha tem o tamanho que declara — %dx%d" % [g.width, g.height])

	## Toda praca da ilha e um lugar que existe no mundo, e a praca e chao. A ilha e
	## o prototipo anterior as pinturas do Codex e tem doze pracas; o mundo tem mais.
	var sem_praca: Array[String] = []
	var na_agua: Array[String] = []
	for id: String in MapaMundo.CELULA_DA_REGIAO:
		if not MundoMapa.REGIOES.has(id):
			sem_praca.append(id)
			continue
		var c: Vector2i = MapaMundo.CELULA_DA_REGIAO[id]
		if not g.pisavel(c):
			na_agua.append("%s em %s" % [id, c])
	_ok(sem_praca.is_empty(), "toda praca da ilha e um lugar do mundo%s" % (
		_poucos(sem_praca)))
	_ok(na_agua.is_empty(), "e nenhuma praca cai no mar%s" % _poucos(na_agua))

	## E da para ir de uma a qualquer outra ANDANDO. A varredura parte de
	## Ravena porque e a regiao do meio do mapa — partir de uma ponta faria a
	## falha aparecer sempre no mesmo lugar, e o que se quer saber e se a ilha e
	## UMA.
	var alcance := _andar_de(g, MapaMundo.CELULA_DA_REGIAO["campina_do_sol"])
	var ilhadas: Array[String] = []
	for id2: String in MapaMundo.CELULA_DA_REGIAO:
		if not alcance.has(Vector2i(MapaMundo.CELULA_DA_REGIAO[id2])):
			ilhadas.append(id2)
	_ok(ilhadas.is_empty(), "e todas se alcancam a pe a partir da Campina%s" % (
		_poucos(ilhadas)))

	## A praca tambem nao pode ser um beco: quem chega tem de poder sair dela.
	var becos: Array[String] = []
	for id3: String in MapaMundo.CELULA_DA_REGIAO:
		var c3: Vector2i = MapaMundo.CELULA_DA_REGIAO[id3]
		var vizinhos := 0
		for d in BattleGrid.CARDEAIS:
			if g.pisavel(c3 + d):
				vizinhos += 1
		if vizinhos < 2:
			becos.append("%s: %d saidas" % [id3, vizinhos])
	_ok(becos.is_empty(), "e nenhuma praca e um beco de uma saida so%s" % (
		_poucos(becos)))


## Quem chega numa regiao chega AO LADO do marco, e num chao que se pisa.
##
## Sao duas cobrancas, e a segunda so existe porque a primeira foi paga com uma
## conta: `entrada_de` passou a devolver a celula a oeste da praca, e "a oeste"
## e uma aposta sobre o que o gerador da ilha escreveu ali. Se o desenho da ilha
## mudar e aquela celula virar mata ou mar, o grupo nasce dentro de uma arvore
## ou dentro da agua — e nada quebra: ele so nao consegue andar, e quem estiver
## jogando vai achar que o teclado parou.
func _teste_a_chegada_nao_cai_dentro_do_marco() -> void:
	print("
[a chegada ao mapa-mundi]")
	var g := MapaMundo.grade()
	var em_cima: Array[String] = []
	var no_impossivel: Array[String] = []
	var longe: Array[String] = []
	for id: String in MapaMundo.CELULA_DA_REGIAO:
		var praca: Vector2i = MapaMundo.CELULA_DA_REGIAO[id]
		var onde := MapaMundo.entrada_de(id)
		if onde == praca:
			em_cima.append(id)
		if not g.pisavel(onde):
			no_impossivel.append("%s em %s (%s)" % [id, onde, g.terreno(onde)])
		## Vizinha de lado da praca: perto o bastante para o marco ficar a vista
		## e para `_entrar_aqui` ser um passo, e nao uma caminhada.
		if praca.distance_squared_to(onde) != 1:
			longe.append("%s: %s -> %s" % [id, onde, praca])
		## E o degrau ate a praca tem de ser vencivel, senao ha marco que se ve
		## e nao se alcanca.
		if g.pisavel(onde) and absi(g.altura(onde) - g.altura(praca)) > BattleGrid.DEGRAU_MAXIMO:
			longe.append("%s: degrau %d" % [id, absi(g.altura(onde) - g.altura(praca))])
	_ok(em_cima.is_empty(), "ninguem nasce dentro do proprio marco%s" % _poucos(em_cima))
	_ok(no_impossivel.is_empty(), "e toda chegada cai em chao que se pisa%s" % (
		_poucos(no_impossivel)))
	_ok(longe.is_empty(), "e a praca fica a um passo dali%s" % _poucos(longe))


## O ceu do mapa-mundi tem nuvens, elas estao SOBRE a ilha, e elas ANDAM.
##
## As tres cobrancas sao a mesma historia contada em ordem, e nenhuma das duas
## primeiras vale sozinha. Nuvem que existe mas nasce toda fora do quadro e
## nuvem que ninguem ve; nuvem que esta no lugar mas nao se move e uma mancha
## pintada no mapa — e as duas passariam num teste que so contasse nos.
##
## O movimento e medido chamando `_process` a mao com um passo grande de tempo,
## e nao esperando o relogio: um teste que espera segundos custa segundos toda
## vez que a suite roda, e a deriva medida no video e de dezesseis centesimos
## por segundo — esperar de verdade por um deslocamento visivel levaria mais
## tempo do que a suite inteira leva hoje.
func _teste_o_ceu_do_mundo_se_mexe() -> void:
	print("
[o ceu do mapa-mundi]")
	var cena := MundoCena.new()
	add_child(cena)
	cena.montar("campina_do_sol", UnitFactory.do_personagem("Lu", 8))

	var ceu := cena.ceu
	## Se esta reprovar, as cobrancas de ceu abaixo do `return` NAO correm
	## (4 delas, medidas por `censo_retorno.py` em 06/11/2026). A vermelha
	## aparece, mas a parcela da marca cai mais do que ela explica.
	_ok(ceu != null, "o mapa-mundi monta um ceu — se falhar, as cobrancas de ceu abaixo nao correm")
	if ceu == null:
		cena.queue_free()
		return

	var antes := ceu.posicoes_das_nuvens()
	_ok(antes.size() == CeuDoMundo.QUANTAS_NUVENS,
		"com as %d nuvens que declara (%d)" % [CeuDoMundo.QUANTAS_NUVENS, antes.size()])

	## Sobre a ILHA, e nao so dentro da caixa: a caixa tem dez unidades de folga
	## por lado de proposito, e uma distribuicao que caisse toda na folga
	## deixaria o mapa limpo com dezoito nuvens montadas.
	var ilha := Rect2(0.0, 0.0,
		float(MapaMundo.LARGURA) * TerrainBuilder.TILE,
		float(MapaMundo.ALTURA) * TerrainBuilder.TILE)
	_ok(ceu.nuvens_dentro(ilha) >= 3,
		"e ao menos tres delas sobre a ilha (%d)" % ceu.nuvens_dentro(ilha))

	## Alto o bastante para nao encostar em copa de arvore. A copa mais alta do
	## bioma `mundo` e `alto_bloqueio`, e uma nuvem abaixo dela atravessaria a
	## mata em vez de passar por cima.
	var copa := float(TerrainBuilder.BIOMAS["mundo"]["alto_bloqueio"])
	var baixas := 0
	for p: Vector3 in antes:
		if p.y <= copa:
			baixas += 1
	_ok(baixas == 0, "e nenhuma voa abaixo da copa (%d abaixo de %.2f)" % [baixas, copa])

	ceu._process(3.0)
	var depois := ceu.posicoes_das_nuvens()
	var andou := 0
	for i: int in range(mini(antes.size(), depois.size())):
		if not antes[i].is_equal_approx(depois[i]):
			andou += 1
	_ok(andou == antes.size(), "e todas derivam com o tempo (%d de %d)" % [
		andou, antes.size()])
	cena.queue_free()


## As duas marcas que o video de batalha mostra e que a nossa tela nao tinha: a
## mira de area DESENHADA SO EM CONTORNO, e o nome da acao pendurado em quem age.
##
## Nenhuma das duas se prova montando a batalha inteira — ela custa um tabuleiro,
## uma party e um turno —, e as duas tem uma propriedade que se prova sozinha e
## que e exatamente a que quebra se alguem desfizer o conserto.
func _teste_as_marcas_da_mira() -> void:
	print("
[as marcas da mira]")

	## (1) Toda camada declarada como VAZADA tem de existir na tabela de cores.
	##
	## O par cor/vazada era uma comparacao de texto solta no meio do laco de
	## montagem — `chave == "previa_golpe"` —, e um nome errado ali nao da erro
	## nenhum: a camada simplesmente sai PREENCHIDA, cobrindo o que estava
	## embaixo. E o defeito favorito deste projeto, o valor padrao silencioso,
	## agora numa tabela onde da para cobrar.
	var orfas: Array[String] = []
	for chave: String in TileOverlay.VAZADAS:
		if not TileOverlay.CORES.has(chave):
			orfas.append(chave)
	_ok(orfas.is_empty(), "toda camada vazada existe na tabela de cores%s" % (
		_poucos(orfas)))
	_ok(TileOverlay.VAZADAS.has("area"),
		"e a mira de area e contorno, e nao preenchimento")

	## (2) O rotulo de acao FICA sobre quem age, e fica ACIMA da seta de turno.
	##
	## A altura e a cobranca de verdade. A primeira versao nasceu a 1,72 e ficou
	## atras do triangulo que marca de quem e a vez — as duas marcas caem sobre a
	## MESMA pessoa no MESMO instante, e sobravam metades de palavra dos dois
	## lados da seta. `BattleFX.etiqueta`, que conta acontecimento, mira 1,95; o
	## rotulo de estado tem de passar disso.
	var pai := Node3D.new()
	add_child(pai)
	var l := BattleFX.rotulo_acao(pai, Vector3.ZERO, "Furo de Linha")
	_ok(l != null and l.get_parent() == pai, "o rotulo de acao nasce em quem age")
	if l != null:
		_ok(l.text == "Furo de Linha", "com o nome da acao escrito nele")
		_ok(l.position.y > 1.95, "e acima da altura da etiqueta de acontecimento"
			+ " (%.2f)" % l.position.y)
		## Opaco: `etiqueta` some por animacao de alfa, e este NAO pode sumir —
		## ele conta um estado que continua depois de a animacao acabar.
		_ok(is_equal_approx(l.modulate.a, 1.0), "e sem desbotar sozinho")
	pai.queue_free()


## `CatalogoDeHabilidades` acha TODA habilidade escrita no jogo, e o teste
## descobre quais sao elas por REFLEXAO — nao por uma segunda lista.
##
## Este teste nasceu de um defeito, e a forma dele e toda a licao. A busca por
## nome era uma lista de duas tabelas escrita a mao, e faltava
## `TacticalSkillbook.SEGUNDO`: vinte e quatro habilidades invisiveis para a
## ferramenta de captura, entre elas tres das cinco maiores areas do jogo. Pedir
## uma delas devolvia nada e a captura voltava calada ao caso facil.
##
## Um teste que repetisse a lista de tabelas erraria a lista pelo mesmo motivo
## que a ferramenta errou — seria a mesma omissao escrita duas vezes, e passaria
## verde. Por isso ele NAO le a lista: ele varre as constantes dos scripts de
## catalogo (`get_script_constant_map`), acha sozinho todo dicionario que guarda
## habilidade, e cobra que cada nome ali seja achavel. Quando alguem escrever
## `TERCEIRO`, o teste reprova no mesmo dia.
func _teste_o_catalogo_acha_toda_habilidade() -> void:
	print("
[o catalogo de habilidades]")
	var achadas := CatalogoDeHabilidades.nomes()
	_ok(achadas.size() > 40, "o catalogo conhece %d habilidades" % achadas.size())

	var invisiveis: Array[String] = []
	var tabelas_vistas := 0
	for script: Script in [NodeCatalog, TacticalSkillbook] as Array[Script]:
		for nome_const: String in script.get_script_constant_map():
			var valor: Variant = script.get_script_constant_map()[nome_const]
			if not (valor is Dictionary):
				continue
			var d: Dictionary = valor
			## Um dicionario de habilidades e o que tem entradas com `forma` e
			## `nome`. E o mesmo criterio que um humano usaria olhando o arquivo,
			## e nao depende de o dicionario se chamar algo em especial.
			var e_de_habilidade := false
			for chave: String in d:
				if d[chave] is Dictionary and Dictionary(d[chave]).has("forma") \
						and Dictionary(d[chave]).has("nome"):
					e_de_habilidade = true
					break
			if not e_de_habilidade:
				continue
			tabelas_vistas += 1
			for chave2: String in d:
				if not (d[chave2] is Dictionary):
					continue
				var n := String(Dictionary(d[chave2]).get("nome", ""))
				if not n.is_empty() and not achadas.has(n):
					invisiveis.append("%s.%s: %s" % [nome_const, chave2, n])
	_ok(tabelas_vistas >= 4,
		"e varreu %d tabelas de habilidade nos dois catalogos" % tabelas_vistas)
	_ok(invisiveis.is_empty(),
		"e nenhuma habilidade escrita e invisivel para a busca por nome%s" % (
			_poucos(invisiveis)))

	## E as que TEM AREA sao achaveis montadas, que e para o que a busca serve:
	## a captura da mira monta a habilidade pedida e desenha a forma dela.
	var sem_montar: Array[String] = []
	for n2: String in achadas:
		var h := CatalogoDeHabilidades.por_nome(n2)
		if h == null:
			sem_montar.append(n2)
	_ok(sem_montar.is_empty(), "e toda uma delas se monta pelo nome%s" % (
		_poucos(sem_montar)))


## A costa irregular do mapa-mundi nao pode RASGAR o chao nem descobrir o bloco
## por baixo.
##
## O desenho da costa deixou de ser a grade: cada canto de praia e empurrado
## para o mar por um sorteio. Sao duas invariantes, e as duas falham CALADAS.
##
## 1. **Duas celulas vizinhas tem de concordar no canto que partilham.** Se
##    discordarem, o chao abre uma fenda por onde se ve o oceano — e como as
##    fendas ficam justamente na beira da agua, elas parecem parte do desenho.
##    O risco real nao e a formula: e a tabela `CANTOS_DA_CELULA`, onde o canto
##    2 de uma celula tem de ser o canto 0 da vizinha de sudeste. Errar esse
##    mapeamento continua compilando e continua desenhando uma ilha.
##
## 2. **O empurrao nunca aponta para a terra.** Um canto puxado para dentro
##    descobre a tampa do bloco, que tem textura de parede e sai clara — o
##    defeito que ja custou quatro medicoes neste arquivo, e que na captura
##    parece iluminacao errada e nao geometria errada.
func _teste_a_costa_nao_rasga() -> void:
	print("\n[a costa do mapa-mundi]")
	var t := TerrainBuilder.new()
	add_child(t)
	t.definir_bioma("mundo")
	t.construir(MapaMundo.grade())
	var g := t.grid

	## (1) O canto partilhado. Para cada celula, o canto 2 (sudeste) tem de ser
	## o mesmo ponto que o canto 0 da celula em (+1, +1) — e o empurrao ali tem
	## de ser identico, senao as duas malhas nao se encostam.
	var discordam: Array[String] = []
	var mexidos := 0
	for y: int in range(g.height - 1):
		for x: int in range(g.width - 1):
			var c := Vector2i(x, y)
			var meu := t._empurrao_da_costa(c + TerrainBuilder.CANTOS_DA_CELULA[2])
			var dele := t._empurrao_da_costa(
				c + Vector2i(1, 1) + TerrainBuilder.CANTOS_DA_CELULA[0])
			if not meu.is_equal_approx(dele):
				discordam.append("%s: %s vs %s" % [c, meu, dele])
			if meu != Vector2.ZERO:
				mexidos += 1
	_ok(mexidos > 60, "a costa sai da grade em %d cantos" % mexidos)
	_ok(discordam.is_empty(), "e celulas vizinhas concordam no canto de ambas%s" % (
		_poucos(discordam)))

	## (2) Nunca para dentro. O empurrao e comparado com a direcao de CADA
	## celula de terra que toca o canto: se ele apontasse para alguma delas, o
	## chao recuaria e descobriria o bloco.
	var para_dentro: Array[String] = []
	for y2: int in range(g.height + 1):
		for x2: int in range(g.width + 1):
			var canto := Vector2i(x2, y2)
			var e := t._empurrao_da_costa(canto)
			if e == Vector2.ZERO:
				continue
			for d: Vector2i in TerrainBuilder.CANTOS_DA_CELULA:
				var vz := canto - Vector2i(1, 1) + d
				if not g.dentro(vz) or g.terreno(vz) == "mar":
					continue
				var para_a_terra := Vector2(float(d.x) - 0.5, float(d.y) - 0.5)
				if e.dot(para_a_terra) > 0.001:
					para_dentro.append("%s -> %s" % [canto, vz])
	_ok(para_dentro.is_empty(), "e nenhum canto recua para cima da terra%s" % (
		_poucos(para_dentro)))

	## (3) E isto vale SO no mapa-mundi. Num campo de batalha o desenho do chao
	## tem de bater com a celula, porque e contra ele que se conta passo.
	var tortos: Array[String] = []
	for id: String in TerrainBuilder.BIOMAS:
		if id != "mundo" and bool(TerrainBuilder.BIOMAS[id].get("costa_irregular", false)):
			tortos.append(id)
	_ok(tortos.is_empty(), "e so o mapa-mundi tem costa torta%s" % _poucos(tortos))
	t.queue_free()


## Uma lista de defeitos, cortada no que cabe numa linha de terminal.
##
## Existe porque uma reversao do teste do passeio despejou setecentos nomes
## repetidos e a mensagem virou ilegivel — e mensagem de falha ilegivel e quase
## tao ruim quanto falha nenhuma: quem le desiste e vai olhar o codigo. Seis
## exemplos e a CONTAGEM dizem a mesma coisa e cabem na tela.
static func _poucos(lista: Array) -> String:
	if lista.is_empty():
		return ""
	var unicos: Array[String] = []
	for x in lista:
		if not unicos.has(String(x)):
			unicos.append(String(x))
	if unicos.size() <= 6:
		return " — " + ", ".join(unicos)
	return " — %d casos, ex.: %s" % [unicos.size(), ", ".join(unicos.slice(0, 6))]


## Os moradores passeiam, e nenhum passeio quebra a vila.
##
## Gente que se mexe e o que separa uma praca de um diorama, e foi o que o
## cliente pediu olhando a referencia. Tambem e a mudanca mais facil de fazer
## errado no jogo inteiro, porque tudo o que ela quebra quebra CALADO:
##
## - Um morador que anda demais deixa de estar onde foi posto. O ferreiro ao
##   lado da bigorna vira o ferreiro no meio da rua, e a vila perde o arranjo.
## - Um morador em cima da SAIDA e uma vila da qual nao se sai. Nada trava,
##   nada avisa: o jogador empurra contra ele e conclui que ali nao e a saida.
## - Um morador em cima de uma SOLEIRA e uma casa que nao abre.
## - E dois no mesmo lugar e a grade de ocupacao desmentida, que e o defeito que
##   depois aparece a tres telas de distancia.
##
## Sessenta passos forcados em cada uma das cinco vilas cobrem os quatro.
func _teste_os_moradores_passeiam() -> void:
	print("\n[os moradores passeiam]")
	var lider := UnitFactory.do_personagem("Lu", 8)
	var longe: Array[String] = []
	var em_saida: Array[String] = []
	var empilhados: Array[String] = []
	var mexeu := 0

	for id: String in Vilas.ordem():
		var cena := VilaCena.new()
		add_child(cena)
		cena.montar(id, lider)
		var v := Vilas.obter(id)
		var casas := cena.celulas_dos_moradores()

		for _passo: int in range(60):
			cena.passear_conferencia()
			var agora := cena.celulas_dos_moradores()
			var vistas: Array[Vector2i] = []
			for quem: String in agora:
				var c: Vector2i = agora[quem]
				var casa: Vector2i = casas[quem]
				if c != casa:
					mexeu += 1
				if maxi(absi(c.x - casa.x), absi(c.y - casa.y)) > VilaCena.RAIO_PASSEIO:
					longe.append("%s/%s" % [id, quem])
				if c == Vector2i(v["saida"]) or c == Vector2i(v["entrada"]) \
						or not Vilas.porta_em(id, c).is_empty():
					em_saida.append("%s/%s em %s" % [id, quem, c])
				if vistas.has(c):
					empilhados.append("%s/%s em %s" % [id, quem, c])
				vistas.append(c)
		cena.queue_free()

	## A primeira cobranca e que eles SE MEXAM. Sem ela as tres seguintes passam
	## sozinhas com o passeio desligado — e um teste que passa com o recurso
	## desligado nao esta testando o recurso, esta testando a vila parada.
	_ok(mexeu > 0, "os moradores saem do lugar — %d passos contados" % mexeu)
	_ok(longe.is_empty(), "e nenhum se afasta de casa mais que o raio%s" % (
		_poucos(longe)))
	_ok(em_saida.is_empty(), "nenhum tapa a saida da vila nem uma porta%s" % (
		_poucos(em_saida)))
	_ok(empilhados.is_empty(), "e nenhum entra dentro de outro%s" % (
		"" if empilhados.is_empty() else " — " + ", ".join(empilhados)))



## O morador DÁ PASSAGEM (cliente, 16/09/2026: "preciso que os npcs não
## bloqueiem a passagem"). Em cada vila o jogador é posto de frente para um
## morador e anda para cima dele: tem de chegar à casa do morador, e o morador
## tem de ir para outra casa que não seja porta, saída ou entrada.
## Sem body block (cliente, 17/09/2026). Antes o morador saía da frente; agora
## o jogador passa por dentro dele, o morador fica onde está, e o Enter em cima
## dele ainda puxa conversa.
func _teste_morador_da_passagem() -> void:
	print("
[o morador não bloqueia a passagem]")
	var lider := UnitFactory.do_personagem("Lu", 8)
	var travados: Array[String] = []
	var mal_postos: Array[String] = []
	var mudos: Array[String] = []
	var testados := 0
	for id: String in Vilas.ordem():
		var cena := VilaCena.new()
		add_child(cena)
		cena.montar(id, lider)
		var v := Vilas.obter(id)
		var moradores := cena.celulas_dos_moradores()
		for quem: String in moradores:
			var m: Vector2i = moradores[quem]
			var de_onde := Vector2i(-99, -99)
			var rumo := Vector2i.ZERO
			for d: Vector2i in BattleGrid.CARDEAIS:
				var p := m - d
				if cena.grade.dentro(p) and cena.grade.pisavel(p) and cena.grade.livre(p) \
						and Vilas.porta_em(id, p).is_empty() and p != Vector2i(v["saida"]) \
						and absi(cena.grade.altura(p) - cena.grade.altura(m)) <= BattleGrid.DEGRAU_MAXIMO:
					de_onde = p
					rumo = d
					break
			if rumo == Vector2i.ZERO:
				continue
			cena.grade.remover(cena._unidade)
			cena._unidade.cell = de_onde
			cena.grade.colocar(cena._unidade, de_onde)
			cena.andar_para(rumo)
			testados += 1
			if cena.celula_do_grupo() != m:
				travados.append("%s/%s" % [id, quem])
			var agora: Vector2i = cena.celulas_dos_moradores()[quem]
			if agora != m:
				mal_postos.append("%s/%s em %s" % [id, quem, agora])
			if String(cena._npc_para_falar().get("id", "")) != quem:
				mudos.append("%s/%s" % [id, quem])
			break
		cena.queue_free()
	_ok(testados >= 3, "houve morador para testar em %d vilas" % testados)
	_ok(travados.is_empty(), "andar para cima de um morador não trava o jogador%s" % _poucos(travados))
	_ok(mal_postos.is_empty(), "e o morador não é empurrado: fica na casa dele%s" % _poucos(mal_postos))
	_ok(mudos.is_empty(), "e o Enter em cima do morador fala com ele%s" % _poucos(mudos))

## Os `UnitSprite3D` de uma vila montada: o lider e os moradores.
##
## Varre a arvore de nos em vez de pedir a `VilaCena` uma lista pronta. Uma
## lista que a propria cena mantivesse poderia ficar desatualizada junto com o
## defeito que este teste procura; a arvore e o que existe de verdade.
func _bonecos_da(no: Node) -> Array[UnitSprite3D]:
	var achados: Array[UnitSprite3D] = []
	if no is UnitSprite3D:
		achados.append(no as UnitSprite3D)
	for f: Node in no.get_children():
		achados.append_array(_bonecos_da(f))
	return achados


## As vilas cresceram, e toda vila tem loja (cliente, 17/09/2026).
##
## Cobra: tamanho minimo; um lojista por povoado, alcancavel a pe, vendendo so o
## que existe e nada que cure HP (so o Reger cura); a compra gasta moeda, recusa
## sem dinheiro e sobrevive ao save; save antigo sem moedas carrega; a bolsa
## comprada entra na batalha e volta descontada; e, na cena montada, falar com o
## lojista abre o balcao.
func _teste_as_lojas_das_vilas() -> void:
	print("
[as lojas das vilas]")
	var pequenas: Array[String] = []
	var sem_loja: Array[String] = []
	var longe: Array[String] = []
	var cura: Array[String] = []
	for id: String in Vilas.ordem():
		var g := Vilas.grade(id)
		if g.width < 13 or g.height < 10:
			pequenas.append("%s %dx%d" % [id, g.width, g.height])
		var lojistas := (Vilas.obter(id)["npcs"] as Array).filter(
			func(n: Dictionary) -> bool: return n.has("loja"))
		if lojistas.size() != 1:
			sem_loja.append("%s (%d)" % [id, lojistas.size()])
			continue
		var n: Dictionary = lojistas[0]
		if not _andar_de(g, Vector2i(Vilas.obter(id)["entrada"])).has(Vector2i(n["cell"])):
			longe.append(id)
		for item: Variant in n["loja"]:
			if not Lojas.existe(String(item)):
				cura.append("%s/%s" % [id, item])
	_ok(pequenas.is_empty(), "toda vila tem pelo menos 13x10%s" % _poucos(pequenas))
	_ok(sem_loja.is_empty(), "toda vila tem exatamente um lojista%s" % _poucos(sem_loja))
	_ok(longe.is_empty(), "e da para chegar nele a pe da entrada%s" % _poucos(longe))
	_ok(cura.is_empty(), "e ele so vende o que existe e nao cura HP%s" % _poucos(cura))

	var p := ProgressoMundo.inicial()
	var antes := p.moedas
	var prov := p.provisoes
	_ok(Lojas.comprar(p, Lojas.PROVISAO) == "" and p.provisoes == prov + 1
		and p.moedas == antes - Lojas.preco(Lojas.PROVISAO), "comprar provisão gasta a moeda e soma a provisão")
	_ok(Lojas.comprar(p, "essencia_clara") == "" and int(p.bolsa.get("essencia_clara", 0)) == 1,
		"comprar item põe o item na bolsa")
	_ok(Lojas.comprar(p, "erva_vaelthar") != "" and not p.bolsa.has("erva_vaelthar"),
		"a loja recusa item que cura HP")
	p.moedas = 1
	_ok(Lojas.comprar(p, "pedra_brasa") != "" and p.moedas == 1, "sem moeda não compra e não cobra")
	var volta := ProgressoMundo.de_dicionario(JSON.parse_string(JSON.stringify(p.para_dicionario())))
	_ok(volta.moedas == 1 and int(volta.bolsa.get("essencia_clara", 0)) == 1,
		"moedas e bolsa voltam do save")
	var velho := ProgressoMundo.de_dicionario({"regiao": MundoMapa.INICIO, "vencidos": [], "provisoes": 5})
	_ok(velho.moedas == ProgressoMundo.MOEDAS_INICIAIS and velho.bolsa.is_empty(),
		"save de antes das lojas carrega com moedas iniciais e bolsa vazia")

	var q := ProgressoMundo.inicial()
	q.bolsa = {"pedra_brasa": 3}
	var inv := q.bolsa_de_batalha()
	var base := Inventory.inicial().quantidade("pedra_brasa")
	_ok(inv.quantidade("pedra_brasa") == base + 3, "a bolsa comprada entra na batalha")
	for i in base + 1:
		inv.consumir("pedra_brasa")
	q.acertar_bolsa(inv)
	_ok(int(q.bolsa.get("pedra_brasa", 0)) == 2, "e volta descontada, gastando primeiro a de graça")

	var cena := VilaCena.new()
	add_child(cena)
	cena.montar("ravena_praca", UnitFactory.do_personagem("Lu", 8))
	var dono: Dictionary = (Vilas.obter("ravena_praca")["npcs"] as Array).filter(
		func(n: Dictionary) -> bool: return n.has("loja"))[0]
	cena._falando = null
	cena._loja_pendente = dono
	cena._fala_terminou()
	## Desde 22/09/2026 o estoque é da CIDADE (`Lojas.POR_CIDADE`), e não da
	## lista do lojista: ela só vale para vila que ainda não entrou na tabela.
	## Quem cobra a tabela é a suíte de balanço; aqui basta que o balcão abra
	## com o que a cidade vende, e que o do lojista continue dentro.
	var no_balcao := cena.hud.loja.itens()
	var faltou := ""
	for item: Variant in dono["loja"]:
		if not no_balcao.has(String(item)):
			faltou = String(item)
	_ok(cena.hud.loja.aberta() and no_balcao.size() == Lojas.itens_da_cidade("ravena_praca").size()
		and faltou == "",
		"quando a conversa com o lojista termina, o balcão abre com o estoque da cidade%s" % (
			"" if faltou == "" else " — faltou " + faltou))
	var m0 := cena.progresso.moedas
	cena.hud.loja.tecla(KEY_ENTER)
	_ok(cena.progresso.moedas < m0, "Enter no balcão compra")
	cena.hud.loja.tecla(KEY_ESCAPE)
	_ok(not cena.hud.loja.aberta(), "Esc fecha o balcão")
	cena.queue_free()


## As cinco masmorras, com o bicho a vista (cliente, 17/09/2026).
##
## Cobra: que sejam as cinco regioes de tipo "dungeon" do `MundoMapa`, e nao
## seis; que se ande da entrada a saida; que todo bicho exista como `.tres` e
## esteja ao alcance; que o campo que o encontro abre seja um campo daquela
## regiao; e, na cena montada, que encostar num bicho peca a batalha com o grupo
## dele — pelos dois lados, o passo do jogador e o passo do bicho.
func _teste_as_masmorras() -> void:
	print("\n[as cinco masmorras]")
	var do_mundo: Array[String] = []
	for id: String in MundoMapa.REGIOES:
		if String(MundoMapa.REGIOES[id].get("tipo", "")) == "dungeon":
			do_mundo.append(id)
	var nossas := Vilas.masmorras()
	nossas.sort()
	do_mundo.sort()
	_ok(nossas == do_mundo, "as masmorras sao as cinco do mapa-mundi — %s" % [nossas])

	var presas: Array[String] = []
	var bicho_torto: Array[String] = []
	var bicho_ilhado: Array[String] = []
	var campo_torto: Array[String] = []
	var na_lista_de_vilas: Array[String] = []
	for id: String in Vilas.masmorras():
		if Vilas.ordem().has(id):
			na_lista_de_vilas.append(id)
		var g := Vilas.grade(id)
		var entrada := Vector2i(Vilas.obter(id)["entrada"])
		var alcance := _andar_de(g, entrada)
		if not alcance.has(Vector2i(Vilas.obter(id)["saida"])):
			presas.append(id)
		var campo := Vilas.campo_de(id)
		if not TerrainMaps.existe(campo) \
				or not (MundoMapa.REGIOES[id]["campos"] as Array).has(campo):
			campo_torto.append("%s: %s" % [id, campo])
		for b: Dictionary in Vilas.bichos(id):
			if not alcance.has(Vector2i(b["cell"])):
				bicho_ilhado.append("%s/%s" % [id, b["id"]])
			var grupo: Array = b.get("grupo", [])
			if grupo.is_empty():
				bicho_torto.append("%s/%s sem grupo" % [id, b["id"]])
			for quem: Variant in grupo + [b["bicho"]]:
				if not ResourceLoader.exists("res://data/enemies/%s.tres" % String(quem)):
					bicho_torto.append("%s/%s: %s" % [id, b["id"], quem])
	_ok(na_lista_de_vilas.is_empty(), "masmorra nao entra na lista de povoados%s" % _poucos(na_lista_de_vilas))
	_ok(presas.is_empty(), "de dentro de toda masmorra da para chegar na saida%s" % _poucos(presas))
	_ok(bicho_ilhado.is_empty(), "todo bicho esta ao alcance de quem anda%s" % _poucos(bicho_ilhado))
	_ok(bicho_torto.is_empty(), "e todo bicho existe como .tres, com grupo%s" % _poucos(bicho_torto))
	_ok(campo_torto.is_empty(), "o campo do encontro e um campo daquela regiao%s" % _poucos(campo_torto))

	## Toda masmorra e GRUTA FECHADA, de rocha continua (referencia do cliente,
	## 17/09/2026): paleta com `"rocha": true` e entorno "gruta". A primeira
	## versao do Santuario saiu com a paleta de ruina, a ceu aberto, e lia como
	## um campo de colunas — nada no estado estava errado, so a cara.
	var ceu_aberto: Array[String] = []
	for id4: String in Vilas.masmorras():
		var b4: Dictionary = TerrainBuilder.BIOMAS.get(Vilas.bioma(id4), {})
		if not bool(b4.get("rocha", false)) or String(b4.get("entorno", "")) != "gruta":
			ceu_aberto.append("%s (%s)" % [id4, Vilas.bioma(id4)])
	_ok(ceu_aberto.is_empty(), "toda masmorra e gruta fechada de rocha%s" % _poucos(ceu_aberto))

	## NINGUEM nasce perto da entrada, e a distancia e a da VISTA do bicho mais
	## uma casa. Foi defeito achado na captura: na Necropole um bicho nascia a
	## uma casa da soleira, entao entrar na masmorra ja era comecar a batalha —
	## o jogador nem via a caverna. E ninguem nasce nas duas fileiras da entrada,
	## que e a faixa por onde se entra e se sai.
	var perto_da_entrada: Array[String] = []
	for id3: String in Vilas.masmorras():
		var g2 := Vilas.grade(id3)
		var ent2 := Vector2i(Vilas.obter(id3)["entrada"])
		for b2: Dictionary in Vilas.bichos(id3):
			var c2 := Vector2i(b2["cell"])
			var dist := maxi(absi(c2.x - ent2.x), absi(c2.y - ent2.y))
			if dist <= VilaCena.VISTA_BICHO or c2.y > g2.height - 4:
				perto_da_entrada.append("%s/%s em %s (d=%d)" % [id3, b2["id"], c2, dist])
	_ok(perto_da_entrada.is_empty(),
		"nenhum bicho nasce a menos de cinco casas da entrada%s" % _poucos(perto_da_entrada))

	## E o rodape de masmorra nao oferece conversa: nao ha com quem.
	var cena0 := VilaCena.new()
	add_child(cena0)
	cena0.montar("forja_geleira", UnitFactory.do_personagem("Lu", 8))
	## Ao NASCER o grupo esta de frente para a soleira, e a linha certa ali e a
	## da saida; um passo para dentro e a linha passa a ser a do bicho. As duas
	## sao cobradas, e nenhuma delas pode oferecer conversa: nao ha com quem.
	## O nome ESCRITO na tarja, e nao o id. A captura pegou "forja_geleira" no
	## alto da tela: o `MundoMapa` nao tem vila na regiao da masmorra, e a busca
	## caia no id. Nada no estado estava errado — so na tela.
	_ok(cena0.hud.nome_escrito() == Vilas.nome("forja_geleira"),
		"a tarja da masmorra mostra o nome escrito — \"%s\"" % cena0.hud.nome_escrito())

	var na_soleira := cena0.hud.dica_escrita()
	cena0.andar_para(Vector2i(0, -1))
	var dentro_da_cova := cena0.hud.dica_escrita()
	_ok(na_soleira.contains("masmorra") and not na_soleira.contains("falar"),
		"na soleira o rodape diz que se sai da masmorra — \"%s\"" % na_soleira)
	_ok(dentro_da_cova.contains("bicho") and not dentro_da_cova.contains("falar"),
		"e um passo dentro ele fala de bicho, e nao de conversa — \"%s\"" % dentro_da_cova)
	cena0.queue_free()

	## A cena montada: bicho na tela, ronda que anda, e o encontro pelos dois lados.
	var lider := UnitFactory.do_personagem("Lu", 8)
	var sem_boneco: Array[String] = []
	var empilhados: Array[String] = []
	var paradas: Array[String] = []
	for id2: String in Vilas.masmorras():
		var cena := VilaCena.new()
		add_child(cena)
		cena.montar(id2, lider)
		var quantos: int = (Vilas.bichos(id2) as Array).size()
		if cena.celulas_dos_bichos().size() != quantos:
			sem_boneco.append("%s: %d de %d" % [id2, cena.celulas_dos_bichos().size(), quantos])
		var antes: Dictionary = cena.celulas_dos_bichos().duplicate()
		var mexeu := false
		for i in 12:
			cena.rondar_conferencia()
			var agora := cena.celulas_dos_bichos()
			var vistas: Array[Vector2i] = []
			for chave: String in agora:
				var c: Vector2i = agora[chave]
				if vistas.has(c):
					empilhados.append("%s/%s em %s" % [id2, chave, c])
				vistas.append(c)
				if antes.get(chave, c) != c:
					mexeu = true
		if not mexeu:
			paradas.append(id2)
		cena.queue_free()
	_ok(sem_boneco.is_empty(), "todo bicho declarado aparece como boneco na cena%s" % _poucos(sem_boneco))
	_ok(paradas.is_empty(), "e a ronda tira os bichos do lugar%s" % _poucos(paradas))
	_ok(empilhados.is_empty(), "sem dois bichos na mesma casa%s" % _poucos(empilhados))

	## O ENCONTRO, dos dois lados. Andar para cima do bicho e o bicho andar para
	## cima do grupo tem de dar na mesma coisa; se so um dos dois disparasse, o
	## jogador aprenderia a empurrar o bicho de lado para atravessar de graca.
	var pedidos: Array = []
	var cena2 := VilaCena.new()
	add_child(cena2)
	cena2.montar("santuario_raizes", lider)
	cena2.encontrou_inimigo.connect(
		func(campo: String, grupo: Array) -> void: pedidos.append([campo, grupo]))
	var primeiro: Dictionary = (Vilas.bichos("santuario_raizes") as Array)[0]
	var onde := Vector2i(primeiro["cell"])
	cena2.grade.remover(cena2._unidade)
	cena2._unidade.cell = onde + Vector2i(0, 1)
	cena2.grade.colocar(cena2._unidade, cena2._unidade.cell)
	cena2.andar_para(Vector2i(0, -1))
	_ok(pedidos.size() == 1, "andar para cima do bicho pede a batalha")
	if pedidos.size() == 1:
		_ok(String(pedidos[0][0]) == Vilas.campo_de("santuario_raizes")
			and (pedidos[0][1] as Array) == (primeiro["grupo"] as Array),
			"com o campo da masmorra e o grupo daquele bicho")
	cena2.queue_free()

	## A PERSEGUICAO, medida: o grupo fica parado a QUATRO casas do bicho, na
	## fileira aberta, e a ronda tem quatro passos para chegar nele.
	##
	## A primeira versao deste teste punha o grupo na casa vizinha e pedia um
	## encontro em oito rondas — e ele passava com a perseguicao DESLIGADA, por
	## sorte de passo aleatorio. Um teste que passa sem o conserto nao esta
	## medindo o conserto: de quatro casas, andar ao acaso nao chega.
	var cena3 := VilaCena.new()
	add_child(cena3)
	cena3.montar("santuario_raizes", lider)
	var pedidos2: Array = []
	cena3.encontrou_inimigo.connect(
		func(_c: String, _g: Array) -> void: pedidos2.append(1))
	## A casa sai do DADO, e nao escrita a mao: os bichos ja mudaram de lugar uma
	## vez (nasciam perto da entrada), e um teste com a casa decorada passa a
	## medir uma caverna que nao existe mais.
	var caminhante := Vector2i.ZERO
	var grade0 := Vilas.grade("santuario_raizes")
	for b3: Dictionary in Vilas.bichos("santuario_raizes"):
		var c3 := Vector2i(b3["cell"])
		var livre := true
		for k in range(1, 5):
			if not grade0.pisavel(c3 + Vector2i(k, 0)):
				livre = false
		if livre:
			caminhante = c3
			break
	_ok(caminhante != Vector2i.ZERO,
		"ha bicho com quatro casas livres a frente no Santuario, em %s" % caminhante)
	cena3.grade.remover(cena3._unidade)
	cena3._unidade.cell = caminhante + Vector2i(4, 0)
	cena3.grade.colocar(cena3._unidade, cena3._unidade.cell)
	for i2 in 4:
		cena3.rondar_conferencia()
	_ok(not pedidos2.is_empty(), "e o bicho ve o grupo a quatro casas, vem atras e alcanca")
	cena3.queue_free()


## A rua com a cara da foto que o cliente mandou (18/09/2026).
##
## Duas regras de desenho e uma de luz, todas medidas na foto:
##   - a CALCADA ("." no mapa) corre colada nos predios, e o CALCAMENTO (",")
##     fica no meio da rua. Quando as vilas cresceram (17/09) o miolo virou um
##     laje so, e a rua passou a ler como patio;
##   - a fachada e clara e a rua e cinza medio: valor minimo 0,60 na pedra do
##     predio e 0,30 no calcamento. A paleta antiga punha a rua a 0,17 e a
##     cidade saia de noite ao meio-dia.
func _teste_a_rua_da_foto() -> void:
	print("\n[a rua da foto]")
	var calcada_solta: Array[String] = []
	var calcamento_colado: Array[String] = []
	for id: String in Vilas.ordem():
		var mapa: Array = Vilas.obter(id)["mapa"]
		var h := mapa.size()
		var w := String(mapa[0]).length()
		for y in range(h - 1):
			for x in range(w):
				var ch := String(mapa[y])[x]
				if ch != "." and ch != ",":
					continue
				var predio := false
				for dy in [-1, 0, 1]:
					for dx in [-1, 0, 1]:
						var xx: int = x + dx
						var yy: int = y + dy
						if xx >= 0 and yy >= 0 and xx < w and yy < h \
								and "#H".contains(String(mapa[yy])[xx]):
							predio = true
				if ch == "." and not predio:
					calcada_solta.append("%s (%d, %d)" % [id, x, y])
				elif ch == "," and predio:
					calcamento_colado.append("%s (%d, %d)" % [id, x, y])
	## A AGUA DE UM POVOADO E MAIS ESCURA QUE O CHAO DELE.
	##
	## Medido no canal da foto do cliente (03/10/2026): a agua dele esta em 0,17
	## de luz contra 0,43 do calcamento ao lado. A saturacao alta que ela tem so
	## funciona porque o VALOR e baixo — clara, a mesma cor vira neon.
	##
	## E era o que acontecia aqui: medida sozinha, a faixa d agua das Docas de
	## Selane dava 0,64 de saturacao e -0,235 de calor DENTRO de uma cidade que,
	## fora ela, ja estava na faixa da referencia nas duas medidas. Um objeto so
	## gritando numa cena inteira certa — e o olho vai nele antes de ir em quem
	## anda.
	##
	## A cobranca e so dos biomas que algum POVOADO mostra, e nao de todos: ha
	## biomas em que a poca clara e o assunto (o gelo, a salina, a lava da
	## caldeira), e ali ela esta certa.
	var agua_clara: Array[String] = []
	for id5: String in Vilas.ordem():
		var tem_agua := false
		for linha: String in (Vilas.obter(id5)["mapa"] as Array):
			if linha.contains("~"):
				tem_agua = true
				break
		if not tem_agua:
			continue
		var bio: Dictionary = TerrainBuilder.BIOMAS.get(Vilas.bioma(id5), {})
		var crista: Color = bio.get("agua_b", Color.BLACK)
		var chao2: Color = bio.get("laje", Color.WHITE)
		if crista.v >= chao2.v:
			agua_clara.append("%s (%s: agua %.2f, chao %.2f)" % [
				id5, Vilas.bioma(id5), crista.v, chao2.v])
	_ok(agua_clara.is_empty(),
		"a agua de povoado e mais escura que o chao dele%s" % _poucos(agua_clara))

	_ok(calcada_solta.is_empty(), "toda calcada encosta num predio%s" % _poucos(calcada_solta))
	_ok(calcamento_colado.is_empty(), "e o calcamento fica no meio da rua%s" % _poucos(calcamento_colado))

	var escuras: Array[String] = []
	for id2: String in Vilas.ordem():
		var b: Dictionary = TerrainBuilder.BIOMAS.get(Vilas.bioma(id2), {})
		var fachada: Color = b.get("parede", Color.BLACK)
		var rua: Color = b.get("musgo_a", Color.BLACK)
		if fachada.v < 0.60 or rua.v < 0.30:
			escuras.append("%s/%s (fachada %.2f, rua %.2f)" % [
				id2, Vilas.bioma(id2), fachada.v, rua.v])
	_ok(escuras.is_empty(), "fachada clara e rua cinza medio, como na foto%s" % _poucos(escuras))

	## A parede do fundo e FACHADA CONTINUA, e nao fileira de casinhas. Conta os
	## predios de fileira montados de verdade na cena: tantos quantos predios
	## vizinhos houver no fundo do mapa. Com a casa isolada, cada celula ganhava
	## telhado e quina proprios e a rua virava prateleira de casinhas.
	var sem_fileira: Array[String] = []
	var lider := UnitFactory.do_personagem("Lu", 8)
	for id3: String in ["ravena_praca", "pomar_alto", "porto_aurora"]:
		var topo := String((Vilas.obter(id3)["mapa"] as Array)[0])
		var esperado := 0
		for x in topo.length():
			var vizinho := (x > 0 and topo[x - 1] == "#") or (x < topo.length() - 1 and topo[x + 1] == "#")
			if topo[x] == "#" and vizinho:
				esperado += 1
		var cena := VilaCena.new()
		add_child(cena)
		cena.montar(id3, lider)
		var achadas := 0
		for n: Node in cena.terreno.find_children("*", "Node3D", true, false):
			if n.has_meta("fileira"):
				achadas += 1
		if achadas < esperado:
			sem_fileira.append("%s: %d de %d" % [id3, achadas, esperado])
		cena.queue_free()
	_ok(sem_fileira.is_empty(), "o fundo da rua e fachada continua de pedra%s" % _poucos(sem_fileira))

	## Mais CASAS (cliente, 22/09/2026: "precisa parecer mais como cidade"): o
	## miolo ganhou quarteiroes de casas terreas. Cobra que eles existam e que a
	## casa entre a camera e o grupo SUMA quando o grupo passa atras dela —
	## senao o quarteirao esconde o jogador (a captura pegou isso com um morador).
	var cena4 := VilaCena.new()
	add_child(cena4)
	cena4.montar("ravena_praca", lider)
	var terreas: Array = cena4.terreno._terreas.keys()
	_ok(terreas.size() >= 8, "Campina do Sol tem quarteiroes de casas no miolo (%d casas)" % terreas.size())
	var atras := Vector2i(-1, -1)
	for tc: Vector2i in terreas:
		var norte := tc + Vector2i(0, -1)
		if cena4.grade.pisavel(norte) and not terreas.has(norte):
			atras = norte
			break
	cena4._repor_na_casa(atras)
	cena4._abrir_vista_do_grupo()
	var casa_da_frente: Node3D = cena4.terreno._terreas.get(atras + Vector2i(0, 1))
	_ok(casa_da_frente != null and not casa_da_frente.visible,
		"e a casa do quarteirao que esconde o grupo some quando ele passa atras dela")
	cena4.queue_free()


## O mapa-mundi e ANDADO (cliente, 22/09/2026): o boneco anda pela pintura com
## teclado ou controle, e cidade e masmorra sao pontos em que ele confirma.
##
## Cobra: nao ha mais clique; andando se chega a cidade vizinha e confirmar
## entra nela; lugar que pede barca responde o motivo e nao entra; a fronteira
## do castelo so atravessa com a passagem; no modo livre a masmorra abre direto.
## O PACOTE NAO LEVA O QUE NAO DEVE (29/10/2026).
##
## ## Por que isto e cobranca e nao confianca
##
## `art/referencias_rostos_npcs/` tem FOTOS DE PESSOAS REAIS. Ela nao pode sair
## no pacote nem entrar em commit. Medido antes de escrever esta cobranca:
##
##   · a porta do GIT esta fechada por REGRA — `.gitignore` cobre a pasta e
##     `git ls-files` devolve ZERO arquivos rastreados;
##   · a porta do PACOTE estava fechada por COINCIDENCIA — o `.gdignore` impedia
##     a importacao e o `include_filter` era `*.json`, entao os `.jpg` nao
##     casavam. Nenhuma das duas e uma regra sobre a pasta; as duas podem mudar
##     por um motivo que nada tem a ver com fotos.
##
## Protecao que ninguem confere nao e protecao. Entao a pasta entrou no
## `exclude_filter` POR NOME, e esta cobranca vigia a linha.
##
## ## POR QUE ELA LE O ARQUIVO COMO TEXTO, e nao por `ConfigFile`
##
## Medido pelo Diretor em 29/10: linha comecando com `#` NAO e comentario para o
## `ConfigFile` do Godot — ela INVALIDA, e o resto da SECAO vai embora com ela,
## calado, ate o proximo `[cabecalho]`. Um `#` no `export_presets.cfg` apagaria
## a linha de exclusao das fotos; se esta cobranca lesse o arquivo pela mesma
## via, ela morreria no mesmo instante que a protecao, e as duas sumiriam
## juntas sem uma palavra. Lendo o arquivo como TEXTO CRU, o `#` nao esconde
## nada dela — e ha uma cobranca so para o `#`, logo abaixo.
func _teste_o_pacote_nao_leva_o_que_nao_deve() -> void:
	print("
[o pacote nao leva o que nao deve]")

	var f := FileAccess.open("res://export_presets.cfg", FileAccess.READ)
	## ATENCAO A QUEM ATRIBUIR DELTA DE MARCA: se esta linha reprovar, as
	## QUINZE cobrancas abaixo do `return` nao correm -- e entre elas esta a
	## das fotos de pessoas reais. Nao e defeito: nao se confere um arquivo
	## que nao abre. Mas a parcela cai 15 com UMA vermelha, e quem procurar
	## uma segunda causa nao vai encontrar nenhuma. Numero medido por
	## `censo_retorno.py`; se ele envelhecer, remeca-o em vez de o acreditar.
	_ok(f != null, "o export_presets.cfg abre para leitura — se falhar, as cobrancas de pacote abaixo nao correm")
	if f == null:
		return
	var texto := f.get_as_text()
	f.close()

	var linha_excluir := ""
	var linha_incluir := ""
	var com_cerquilha: Array[String] = []
	for l: String in texto.split("
"):
		var limpa := l.strip_edges()
		if limpa.begins_with("exclude_filter="):
			linha_excluir = limpa
		elif limpa.begins_with("include_filter="):
			linha_incluir = limpa
		elif limpa.begins_with("#"):
			com_cerquilha.append(limpa.substr(0, 40))

	## AS FOTOS. Esta e a linha que importa mais nesta suite inteira.
	_ok(linha_excluir.contains("art/referencias_rostos_npcs"),
		"a pasta de fotos de pessoas reais esta no exclude_filter do pacote%s"
		% ("" if linha_excluir.contains("art/referencias_rostos_npcs")
			else " — SAIU DE LA, e as fotos vao no pacote"))

	## E a porta do git, que e a outra metade. Lida do `.gitignore` como texto,
	## pelo mesmo motivo: ninguem repara numa linha que sumiu.
	var g := FileAccess.open("res://../../.gitignore", FileAccess.READ)
	var no_gitignore := false
	if g != null:
		no_gitignore = g.get_as_text().contains("art/referencias_rostos_npcs")
		g.close()
	_ok(no_gitignore,
		"e a mesma pasta esta no .gitignore, para nao entrar em commit%s"
		% ("" if no_gitignore else " — NAO ESTA, e um `git add -A` a commita"))

	## O `#` QUE APAGA A SECAO. Guarda contra o mecanismo, e nao contra o caso.
	_ok(com_cerquilha.is_empty(),
		"nenhuma linha do export_presets.cfg comeca com # (que apagaria o resto da secao)%s"
		% ("" if com_cerquilha.is_empty() else " — %s" % [com_cerquilha]))

	## O QUE O AVISO MIT EXIGE. `TERCEIROS.md` diz, nele mesmo, que tem de ir
	## junto no pacote; e cada addon guarda o seu `LICENSE`. Antes de 29/10 o
	## `include_filter` era so `*.json` e nenhum dos quatro viajava.
	## DE QUATRO PARA TRES EM 31/10/2026, E A DISTINCAO IMPORTA MAIS QUE A LISTA.
	##
	## No dia anterior eu quase tirei a LICENSE do `ps1_shader_mixer` daqui pelo
	## motivo ERRADO: eu tinha concluido que o addon nao era usado e tratei a
	## licenca como DECLARACAO SOBRE USO. O Diretor recusou, e a medida que
	## faltava era simples: `addons/` NAO estava no `exclude_filter`, entao o
	## CODIGO do addon viajava no pacote. **Licenca nao declara uso: ela acompanha
	## o codigo embarcado.** Tirar so a licenca faria o pacote levar codigo de
	## terceiro SEM a licenca dele — o problema de verdade, criado para consertar
	## um menor.
	##
	## Hoje a licenca sai pelo motivo CERTO, e junto com o codigo: o addon e
	## PLUGIN DE EDITOR (project.godot:67, `enabled=PackedStringArray(...)`), e
	## plugin de editor nao executa em jogo exportado — o codigo dele viajava no
	## `.pck` sem nunca rodar. O caminho dele entrou no `exclude_filter`, e aí
	## codigo fora do pacote e licenca fora do pacote: a declaracao fica
	## verdadeira nos dois sentidos.
	##
	## **E isto NAO e cobranca mudada para caber na conclusao** — que e
	## exatamente o que eu recusei fazer ontem, e o aviso de que eu ia faze-lo e
	## o que salvou a passada. O que mudou foi o CONJUNTO QUE ELA GUARDA, por
	## medida: o pacote passou a levar dois addons em vez de tres. A regua e a
	## mesma. Se um dia o `ps1_shader_mixer` voltar ao pacote, esta lista volta a
	## quatro pelo mesmo caminho — medida primeiro, lista depois.
	##
	## O ADDON NAO FOI APAGADO DO DISCO: ele continua na arvore e habilitado no
	## editor, funcionando para quem desenvolve. Mudou so o que o pacote leva.
	##
	## E o `psx_visuals_gd4` FICA, apesar de nao ter aparecido em busca nenhuma:
	## "nao apareceu em busca" nao e "nao e usado", ele tem `.tres` e `.png`
	## dentro, e remove-lo e decisao de conteudo da cliente.
	for alvo: String in ["TERCEIROS.md", "addons/psx_style/LICENSE",
			"addons/psx_visuals_gd4/LICENSE"]:
		_ok(linha_incluir.contains(alvo),
			"o pacote leva %s, como a licenca MIT exige" % alvo)
	## E A OUTRA METADE, que e o que torna a retirada honesta: a licenca do addon
	## excluido NAO pode estar no `include_filter`, e o CAMINHO dele TEM de estar
	## no `exclude_filter`. Sem esta linha, alguem reporia a licenca sozinha e o
	## pacote voltaria a declarar o que nao leva — ou, pior, reporia o codigo sem
	## a licenca.
	_ok(not linha_incluir.contains("addons/ps1_shader_mixer/LICENSE")
			and linha_excluir.contains("addons/ps1_shader_mixer/*"),
		"o addon que nao executa esta fora do pacote, codigo E licenca juntos")

	## O ICONE DO EXECUTAVEL. Sem ele o `.exe` sai com o boneco do Godot, e e a
	## primeira coisa que o jogador ve — antes de abrir o jogo. A arte sai de
	## `tools/DesenhaMarca.gd` e o `.ico` carrega SEIS tamanhos, porque o Windows
	## escolhe por contexto e um `.ico` de 256 so vira borrao na barra.
	var linha_icone := ""
	for l2: String in texto.split("
"):
		if l2.strip_edges().begins_with("application/icon="):
			linha_icone = l2.strip_edges()
	_ok(linha_icone.contains(".ico"),
		"o .exe tem icone proprio (%s)" % [linha_icone if linha_icone != "" else "sem linha"])
	## A EXPECTATIVA TEM DE TOCAR O DADO.
	##
	## Até 30/10/2026 esta linha era `file_exists("res://art/marca/icone.ico")`:
	## ela testava um LITERAL MEU e nunca olhava para o caminho que o preset
	## declara. A linha de cima, por sua vez, aceita qualquer coisa terminada em
	## ".ico". Então caminho danificado — byte de controle comido por ferramenta,
	## letra trocada, pasta renomeada — passava VERDE NAS DUAS, e o `.exe` sairia
	## sem ícone com a suíte limpa.
	##
	## É a mesma doença da expectativa que atravessa a função sob cobrança, na
	## forma "expectativa que nunca chega perto do dado". Agora o caminho é LIDO
	## da linha e é ELE que tem de existir.
	var caminho_icone := ""
	if linha_icone.contains("="):
		var cru := linha_icone.split("=", true, 1)[1].strip_edges()
		caminho_icone = cru.trim_prefix(char(34)).trim_suffix(char(34))
	## DOIS DEFEITOS NÃO SAEM PELA MESMA VERMELHA.
	##
	## A primeira versão desta emenda era uma linha só, com `ends_with(".ico")
	## and file_exists(...)`. Dois defeitos diferentes acendiam a mesma mensagem:
	## "o preset não declara ícone nenhum" e "o ícone declarado sumiu do disco"
	## pedem consertos opostos — um se conserta no `.cfg`, o outro no disco — e
	## quem lesse a vermelha não saberia qual dos dois tinha acontecido.
	## Separadas, cada uma diz o seu nome.
	var tem_declaracao := caminho_icone.ends_with(".ico")
	_ok(tem_declaracao, "o preset declara um caminho de icone .ico (%s)"
		% [caminho_icone if caminho_icone != "" else "NENHUM declarado"])
	_ok(tem_declaracao and FileAccess.file_exists(caminho_icone),
		"o icone DECLARADO existe no disco (%s)"
			% [caminho_icone if caminho_icone != "" else "NENHUM declarado"])

	## DANO DE BYTE NÃO APARECE NA LEITURA, E AS DUAS RÉGUAS ÓBVIAS SÃO CEGAS.
	##
	## 30/10/2026, no setor do Diretor: uma barra invertida comida por heredoc
	## virou o byte BEL (0x07) dentro de um `.bat`. Os dois verificadores dele
	## passaram — `grep -P '[^\x00-\x7F]'` devolveu 0 e o `file` disse "ASCII
	## text" — porque **BEL ESTÁ no ASCII**. Procurar não-ASCII acha mojibake e
	## não acha dano de byte.
	##
	## A régua certa conta byte de CONTROLE fora de TAB, LF e CR. Verificada com
	## controle negativo antes de entrar aqui: num arquivo escrito de propósito
	## com BEL, a régua de não-ASCII devolve 0 e esta devolve 1.
	##
	## Por que isto é cobrança de PACOTE e não de estilo: um byte invisível
	## dentro de um caminho do `exclude_filter` faz aquela linha deixar de casar
	## EM SILÊNCIO, e o que ela protegia entra no pacote. A pasta de fotos de
	## pessoas reais é protegida por uma linha dessas.
	##
	## E UMA NOTA PARA QUEM FOR SIMPLIFICAR ESTE TESTE DEPOIS: as quatro
	## cobranças que SOLETRAM a string — a pasta de fotos e os quatro itens do
	## `include_filter` — continuam protegidas contra dano de byte pela FORMA
	## delas, porque um byte no meio da string faz o `contains` falhar. Isso é
	## acidente feliz e não projeto. Trocar aquelas por uma conferência
	## genérica ("tem alguma pasta excluída?") perde essa proteção sem que nada
	## fique vermelho.
	var bytes := FileAccess.get_file_as_bytes("res://export_presets.cfg")
	var controle := 0
	for b: int in bytes:
		if b == 127 or (b < 32 and b != 9 and b != 10 and b != 13):
			controle += 1
	_ok(controle == 0,
		"o export_presets.cfg nao tem byte de controle (%d achados em %d bytes)"
			% [controle, bytes.size()])
	## Guarda de vacuidade, e não é decoração: se o arquivo não abrir, o laço não
	## roda, `controle` fica 0 e a linha de cima passa VERDE SOBRE NADA.
	_ok(bytes.size() > 0,
		"o export_presets.cfg foi lido em bytes (%d)" % bytes.size())

	## A REGUA DE DUAS COLUNAS TEM BURACO POR CONSTRUCAO, e este arquivo cai nele.
	##
	## A linha de cima conta byte de CONTROLE e deixa passar byte ALTO de
	## proposito, porque `©` em `copyright="© 2026 NiwaLuna Studios"` e texto
	## legitimo e contar byte alto como dano acusaria o acento. O preco disso: dano
	## POR byte alto cai exatamente na coluna que a gente decidiu ignorar.
	##
	## Aconteceu em 31/10/2026, no documento do Diretor: a linha que ENSINA a
	## contar byte alto estava escrita COM byte alto — U+0080 e U+00FF no lugar do
	## texto —, e nem a varredura dele nem a minha podiam pega-la.
	##
	## As duas conferencias que fecham o buraco, e nenhuma acusa acento:
	##
	##   1. IDA E VOLTA EM UTF-8. Decodificar e recodificar: se os bytes nao
	##      voltarem iguais, o arquivo nao e UTF-8 valido. Byte alto solto, meio
	##      de sequencia perdido e mojibake caem aqui;
	##   2. CONTROLE UNICODE DA FAIXA C1 (U+0080 a U+009F). Sao caracteres de
	##      controle que, em UTF-8, viram DOIS BYTES ALTOS — invisiveis para a
	##      contagem de byte e invisiveis ao olho.
	##
	## Esta linha cobra SO a faixa C1, e nao repete o controle ASCII que a de cima
	## ja cobra: dois defeitos nao saem pela mesma vermelha.
	var texto_utf8 := bytes.get_string_from_utf8()
	_ok(texto_utf8.to_utf8_buffer() == bytes,
		"o export_presets.cfg e UTF-8 valido (ida e volta devolve os %d bytes)"
			% bytes.size())
	var c1 := 0
	for i in texto_utf8.length():
		var ponto := texto_utf8.unicode_at(i)
		if ponto >= 0x80 and ponto <= 0x9F:
			c1 += 1
	_ok(c1 == 0,
		"o export_presets.cfg nao tem controle Unicode da faixa C1 (%d em %d caracteres)"
			% [c1, texto_utf8.length()])

	## A IDENTIDADE DO EXECUTAVEL, que ate 29/10/2026 era toda vazia.
	##
	## `.exe` sem autoria nao diz de quem e o jogo; `.exe` com autoria ERRADA e
	## pior, porque parece conferido. Por isso estes campos ficaram vazios ate a
	## palavra do cliente chegar, e por isso existe esta cobranca: campo que foi
	## preenchido uma vez e esvaziado depois some sem ninguem notar — ninguem
	## abre as propriedades de um `.exe` duas vezes.
	var campos := {}
	for l3: String in texto.split("
"):
		var limpo := l3.strip_edges()
		## `modify_resources` ENTRA NA LISTA, e ela e a chave que faz as outras
		## quatro existirem.
		##
		## Com ela em `false`, os quatro campos ficam escritos no arquivo e o
		## EXPORTADOR OS IGNORA POR COMPLETO: a cobranca passava verde, os
		## campos estavam la, e o `.exe` saia sem autoria nenhuma. Provado em
		## 29/10/2026 pelo controle negativo do Diretor: o `.exe` de 18/09, com
		## `modify_resources=false`, nao tem recurso de versao NENHUM — nem o
		## nome do jogo.
		##
		## E a mesma forma do `window/stretch/mode`: chave declarada, legivel, e
		## sem efeito. So que aqui ela e legivel PORQUE a chave de cima esta
		## desligada. **Sem esta linha, as outras quatro sao decoracao.**
		for chave: String in ["application/company_name=", "application/copyright=",
				"application/file_version=", "application/product_version=",
				"application/modify_resources="]:
			if limpo.begins_with(chave):
				campos[chave] = limpo.substr(chave.length()).strip_edges().trim_prefix("\"").trim_suffix("\"")
	var vazios: Array[String] = []
	for chave2: String in campos:
		if String(campos[chave2]).is_empty():
			vazios.append(chave2)
	var liga := String(campos.get("application/modify_resources=", ""))
	_ok(vazios.is_empty() and campos.size() == 5 and liga == "true",
		"o .exe leva empresa, copyright e as duas versoes, E o exportador as escreve (%d de 5; modify_resources=%s)%s"
		% [campos.size() - vazios.size(), liga if liga != "" else "AUSENTE",
			"" if vazios.is_empty() else "; vazios: %s" % [vazios]])

	## E A VERSAO NAO PODE DIVERGIR ENTRE OS DOIS ARQUIVOS.
	##
	## `project.godot` tem `config/version` e o preset tem `file_version` e
	## `product_version`. Sao tres lugares para o mesmo numero, em dois arquivos
	## de donos diferentes, e numero repetido em lugares diferentes diverge no
	## primeiro conserto por recado. A comparacao e pelo PREFIXO porque as
	## formas sao diferentes de proposito: "0.2-beta" para gente, "0.2.0.0"
	## para o Windows, que exige quatro numeros.
	var versao_do_jogo := String(ProjectSettings.get_setting("application/config/version", ""))
	var prefixo := versao_do_jogo.split("-")[0]
	var fv := String(campos.get("application/file_version=", ""))
	var pv := String(campos.get("application/product_version=", ""))
	_ok(versao_do_jogo != "" and fv.begins_with(prefixo) and pv.begins_with(prefixo),
		"a versao do preset bate com a do project.godot (jogo '%s', .exe '%s' e '%s')"
		% [versao_do_jogo, fv, pv])

	## E AS PASTAS QUE O JOGO USA NAO PODEM ENTRAR NA LISTA DE EXCLUSAO.
	##
	## Em 29/10 um briefing mandou excluir tres pastas que o jogo le — a arte de
	## caminhada, as pinturas do mapa-mundi e os sprites recortados. O nome das
	## tres parece rascunho ("conceitos", "aprovacao", "importado") e o uso e
	## producao. Excluir qualquer uma entrega um jogo sem bonecos ou sem mundo,
	## e o `.exe` so diz isso na primeira tela.
	for usada: String in ["art/herois_movimento_aprovacao",
			"art/world_maps_conceitos", "art/importado/"]:
		_ok(not linha_excluir.contains(usada),
			"%s NAO esta excluida: o jogo le dela" % usada)


func _teste_o_mapa_andado() -> void:
	print("\n[o mapa-mundi andado]")
	var tela := MundoScreen.new()
	add_child(tela)
	var p := ProgressoMundo.inicial()
	tela.livre = false
	tela.abrir(p)
	_ok(tela._mapa.mouse_filter == Control.MOUSE_FILTER_IGNORE
		and not tela.has_method("regiao_no_ponto"),
		"o mapa nao aceita mais clique")
	_ok(tela.lugar_aqui() == p.regiao, "o boneco abre em cima do lugar do grupo (%s)" % p.regiao)

	## O RODAPÉ OFERECE O ENTER EXATAMENTE ONDE ELE FAZ ALGUMA COISA.
	##
	## A primeira versão desta cobrança RE-IMPLEMENTAVA a regra do verbo — ela
	## montava "entrar em %s" / "descer em %s" / "ficar em %s" por conta própria
	## e comparava. Em 29/10/2026 outro setor acrescentou "lutar em %s" para
	## região com campo de batalha e trocou o "ficar em" por frase VAZIA onde o
	## Enter não faz nada — mudança boa e bem comentada — e a cobrança reprovou,
	## não porque a tela quebrou, mas porque **o teste era a segunda cópia da
	## regra e envelheceu sozinho**.
	##
	## Cobrança que duplica a regra não guarda a regra: ela vira mais um lugar
	## para atualizar, e reprova o conserto em vez do defeito. O que ela passa a
	## comparar é o CONSUMIDOR contra a função — o rodapé oferece o Enter se, e
	## somente se, há verbo; e a frase oferecida é a da função, sem reescrita.
	##
	## E foi assim que apareceu um defeito MEU: o rótulo em cima da cidade não
	## tratava a frase vazia, e desenharia "Enter / A: " sem verbo no mesmo lugar
	## em que o rodapé já dizia "Aqui só se passa.".
	var promessa_falsa: Array[String] = []
	for id: String in MundoMapa.REGIOES:
		if MundoMapa.bioma_de(id) != tela._bioma_visto:
			continue
		tela.heroi = MundoMapa.REGIOES[id]["pos"]
		if tela.lugar_aqui() != id or not tela._aberto(id):
			continue
		var fazer: String = tela._o_que_fazer_em(id)
		var dica: String = tela._dica_do_lugar()
		var oferece := dica.contains("Enter / A:")
		if fazer == "" and oferece:
			promessa_falsa.append("%s: sem verbo e o rodapé oferece Enter" % id)
		elif fazer != "" and not dica.contains(fazer):
			promessa_falsa.append("%s: o rodapé não diz '%s'" % [id, fazer])
	tela.heroi = MundoMapa.REGIOES[p.regiao]["pos"]
	_ok(promessa_falsa.is_empty(),
		"o rodapé oferece o Enter exatamente onde há o que fazer (%s)"
		% [promessa_falsa if not promessa_falsa.is_empty() else "confere nas do bioma"])

	## E O CONVITE SÓ EXISTE EM CIMA DO LUGAR. Ele é desenhado sob a condição
	## `id == lugar_aqui()`, e não à distância do nome (três raios de chegada):
	## convite que aparece onde o Enter não faz nada é promessa falsa. Aqui se
	## cobra a condição — a três raios, `lugar_aqui()` tem de ser vazio.
	var casa: Vector2 = MundoMapa.REGIOES[p.regiao]["pos"]
	tela.heroi = casa + Vector2(MundoScreen.RAIO_CHEGADA * 2.5, 0.0)
	var longe_demais := tela.lugar_aqui()
	tela.heroi = casa
	_ok(longe_demais == "" and tela.lugar_aqui() == p.regiao,
		"a dois raios e meio o convite não vale, em cima dele vale ('%s' -> '%s')"
		% [longe_demais, tela.lugar_aqui()])

	## TODA REGIÃO TEM CAMPO DE BATALHA.
	##
	## ## Esta linha substituiu um ANDAIME, e a diferença é o ponto
	##
	## Até 29/10/2026 havia aqui outra cobrança: ela CONGELAVA sete nomes — as
	## sete vilas que não tinham onde lutar, três nos Fiordes e quatro no Véu
	## Rubro — e reprovava se aparecesse uma oitava. Nasceu com a própria data
	## de morte escrita dentro: *"quando as sete forem preenchidas, esta
	## cobrança fica vazia e perde os dentes; que nesse dia ela seja APAGADA e
	## não deixada verde por inércia"*.
	##
	## Esse dia chegou: os sete campos foram feitos, e a velha passaria a
	## comparar uma lista vazia com sete nomes que não existem mais — verde de
	## nada contra nada, que **parece guarda e não é**.
	##
	## ANDAIME CONTRA PAREDE: a velha descrevia um buraco conhecido e morria
	## quando ele fechasse; esta afirma a PROPRIEDADE e reprova a região que
	## alguém criar amanhã sem campo. **Sem lista de exceção** — lista de
	## exceção é o andaime voltando com outro nome.
	var sem_campo: Array[String] = []
	for id4: String in MundoMapa.REGIOES:
		if (MundoMapa.REGIOES[id4].get("campos", []) as Array).is_empty():
			sem_campo.append(id4)
	_ok(sem_campo.is_empty(),
		"toda região tem campo de batalha (%d de %d)%s"
		% [(MundoMapa.REGIOES as Dictionary).size() - sem_campo.size(),
			(MundoMapa.REGIOES as Dictionary).size(),
			"" if sem_campo.is_empty() else " — sem campo: %s" % [sem_campo]])

	## A ÂNCORA QUE FALTAVA NA `TerrainMaps.ORDEM`: **mundo -> ORDEM**.
	##
	## Três cobranças já cobriam direções vizinhas (`:356` órfão da ORDEM,
	## `:363` região apontando campo inexistente, e a de ORDEM contra `MAPAS`),
	## e esta é a que ninguém cobria: **campo usado por uma região, existente em
	## `MAPAS`, e ausente da `ORDEM`**. Ele passa nas três e some da lista de
	## seleção do jogador, porque é a `ORDEM` que monta a lista.
	##
	## COMPARA PERTENCIMENTO, E NÃO TAMANHO. Eram 20 de cada lado quando isto foi
	## escrito; hoje são **27 de cada lado**, depois dos sete campos das vilas que
	## não tinham onde lutar. O argumento ficou melhor, não pior: e por
	## tamanho isto passaria para sempre — mas **duas coleções do mesmo tamanho
	## podem ser disjuntas**. Verificado por reversão em 27/10/2026 com um nome
	## trocado por outro de grafia parecida, mantendo VINTE contra VINTE: a
	## cobrança reprovou nomeando os dois lados, o que também provou que as duas
	## fontes são INDEPENDENTES — `TerrainMaps.gd:881` de um lado, os `campos`
	## das regiões em `MundoMapa.gd:116` do outro. Se fossem a mesma lista lida
	## duas vezes, renomear teria renomeado os dois e ela teria passado.
	##
	## NÃO repete a direção de `:356`: cobrança que duplica outra divide o
	## diagnóstico em duas linhas vermelhas que dizem a mesma coisa.
	var na_ordem := {}
	for campo: Variant in TerrainMaps.ORDEM:
		na_ordem[String(campo)] = true
	var fora_da_lista: Array[String] = []
	for id: String in MundoMapa.REGIOES:
		for campo2: Variant in (MundoMapa.REGIOES[id].get("campos", []) as Array):
			if not na_ordem.has(String(campo2)):
				fora_da_lista.append("%s/%s" % [id, campo2])
	_ok(fora_da_lista.is_empty(),
		"todo campo usado por uma região está na ORDEM, que monta a lista (%d na lista; fora dela: %s)"
		% [na_ordem.size(),
			fora_da_lista if not fora_da_lista.is_empty() else "nenhum"])

	var vilas: Array[String] = []
	tela.entrar_na_vila.connect(func(id: String) -> void: vilas.append(id))
	var masmorras: Array[String] = []
	tela.entrar_na_masmorra.connect(func(id: String) -> void: masmorras.append(id))

	var alvo := "campina_do_sol"
	var destino: Vector2 = MundoMapa.REGIOES[alvo]["pos"]
	## ANDA COMO O JOGADOR ANDA. Desde 27/10/2026 quem barra é o TERRENO e não a
	## estrada, então mirar o destino é o que uma pessoa faz — e é por isso que
	## esta cobrança voltou a ser sobre o mundo e não sobre a trilha.
	var passos := _andar_mirando(tela, destino, 3000)
	_ok(tela.lugar_aqui() == alvo,
		"andando como o jogador anda se chega a Campina do Sol (%d quadros)" % passos)
	_ok(tela.confirmar() == "" and p.regiao == alvo
		and vilas == [String(MundoMapa.vila_de(alvo)["id"])],
		"e confirmar ali entra na vila (%s)" % [vilas])

	tela.heroi = MundoMapa.REGIOES["observatorio_mares"]["pos"]
	var motivo := tela.confirmar()
	_ok(motivo.contains("precisa") and p.regiao == alvo and masmorras.is_empty(),
		"lugar que pede barca nao abre, e diz por que — \"%s\"" % motivo)

	tela.heroi = Vector2(0.5, 0.5)
	while tela.lugar_aqui() != "":
		tela.heroi.x += 0.05
	_ok(tela.confirmar() != "" and p.regiao == alvo, "no meio do campo nao ha o que confirmar")

	tela.heroi = MundoMapa.REGIOES["vigilia_verde"]["pos"]
	var bioma := tela.bioma_visto()
	_ok(tela.seguir_fronteira() != "" and tela.bioma_visto() == bioma,
		"a fronteira do castelo nao atravessa sem a passagem")

	var q := ProgressoMundo.inicial()
	tela.livre = true
	tela.abrir(q)
	tela.heroi = MundoMapa.REGIOES["santuario_raizes"]["pos"]
	_ok(tela.confirmar() == "" and masmorras == ["santuario_raizes"],
		"no modo livre, confirmar na masmorra desce nela")
	tela.heroi = MundoMapa.REGIOES["vigilia_verde"]["pos"]
	_ok(tela.seguir_fronteira() == "" and q.regiao == "oasis_tamara"
		and tela.bioma_visto() == MundoMapa.bioma_de("oasis_tamara")
		and tela.lugar_aqui() == "oasis_tamara",
		"e a fronteira leva a outra pintura, com o boneco no lugar de chegada")
	tela.queue_free()
func _trecho_reto_de_estrada(bioma: String, comprimento: int) -> Vector2:
	var L := MascaraDoMundo.LARGURA
	var A := MascaraDoMundo.ALTURA
	## MÁSCARA e não fita: era sobre a estrada enquanto fora dela barrava, e
	## desde 27/10/2026 cobrança de sprite volta a ser sobre ter PISTA pela
	## frente, que nunca foi a mesma coisa que ter estrada.
	var e := MascaraDoMundo.mascara(bioma)
	if e.is_empty():
		return Vector2(0.5, 0.5)
	var melhor_x := 0
	var melhor_y := 0
	var melhor_n := 0
	for y in A:
		var n := 0
		for x in L:
			if e[y * L + x] == 1:
				n += 1
				if n > melhor_n:
					melhor_n = n
					melhor_x = x - n + 1
					melhor_y = y
			else:
				n = 0
	if melhor_n < 2:
		return Vector2(0.5, 0.5)
	## Começa no pé do trecho, para a caminhada ter pista pela frente.
	return Vector2((melhor_x + 0.5) / L, (melhor_y + 0.5) / A)


## ANDA ATÉ UM PONTO COMO O JOGADOR ANDA, e devolve quantos quadros levou.
##
## O que havia aqui antes fazia BUSCA EM LARGURA a cada passo: varria as
## células de estrada e empurrava o `andar` de uma para a seguinte. Ele existiu
## por um dia — enquanto "fora da estrada barra" valeu — e saiu em 27/10/2026
## junto com a regra, porque **banco que procura caminho não faz o que a cena
## faz**. O jogador não busca: ele segura uma direção. Com o antigo, a suíte
## andava de Porto das Velas a Campina do Sol e passava verde **com o cliente
## preso** — o banco tinha um poder que a cena não dá a ninguém.
##
## Este mira o eixo que falta mais e, quando barra, tenta o outro. É o mais
## burro possível de propósito: não sabe nada que o jogador não saiba. Logo
## trecho que ele atravessa, qualquer um atravessa — é PISO, e por isso serve.
func _andar_mirando(tela: MundoScreen, destino: Vector2, limite: int) -> int:
	var passos := 0
	while passos < limite:
		var falta := destino - tela.heroi
		if falta.length() < 0.03:
			return passos
		var dir := Vector2(signf(falta.x), 0.0) if absf(falta.x) >= absf(falta.y) \
				else Vector2(0.0, signf(falta.y))
		var antes := tela.heroi
		tela.andar(dir, 1.0 / 60.0)
		passos += 1
		if tela.heroi.distance_to(antes) < 0.00001:
			var outro := Vector2(0.0, signf(falta.y)) if dir.x != 0.0 \
					else Vector2(signf(falta.x), 0.0)
			if outro == Vector2.ZERO:
				return passos
			tela.andar(outro, 1.0 / 60.0)
			passos += 1
			if tela.heroi.distance_to(antes) < 0.00001:
				return passos
	return passos


## Deste ponto se alcança aquele a pé, alagando o andável por QUATRO vizinhos?
##
## Quatro e não oito: diagonal passa por fresta de uma célula, e fresta de uma
## célula não é caminho para quem tem largura. É este o PORTÃO do mundo andado —
## o andarilho burro acima é piso, e os dois medem coisas diferentes: ele diz se
## uma pessoa consegue, isto diz se existe caminho.
func _alcanca_a_pe(bioma: String, de: Vector2, para: Vector2) -> bool:
	var m := MascaraDoMundo.mascara(bioma)
	if m.is_empty():
		return true
	var L := MascaraDoMundo.LARGURA
	var A := MascaraDoMundo.ALTURA
	var ini := clampi(int(de.y * A), 0, A - 1) * L + clampi(int(de.x * L), 0, L - 1)
	var fim := clampi(int(para.y * A), 0, A - 1) * L + clampi(int(para.x * L), 0, L - 1)
	if m[ini] == 0 or m[fim] == 0:
		return false
	var visto := PackedByteArray()
	visto.resize(m.size())
	visto[ini] = 1
	var fila: Array[int] = [ini]
	while not fila.is_empty():
		var c: int = fila.pop_back()
		if c == fim:
			return true
		for d: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
			var nx := c % L + d.x
			var ny := c / L + d.y
			if nx < 0 or ny < 0 or nx >= L or ny >= A:
				continue
			var j := ny * L + nx
			if visto[j] == 1 or m[j] == 0:
				continue
			visto[j] = 1
			fila.append(j)
	return false


func _teste_a_perna_anda_no_mapa_mundi() -> void:
	print("\n[a perna anda no mapa-mundi]")
	var tela := MundoScreen.new()
	add_child(tela)
	tela.abrir(ProgressoMundo.inicial())
	tela.arte_do_heroi = "thauan_final"

	## Um trecho andado para a direita: a vista é o perfil, e os quatro quadros
	## dela têm de aparecer.
	##
	## O ponto de partida é um TRECHO RETO DE ESTRADA achado na própria camada,
	## e não o meio da pintura: desde 25/10/2026 fora da estrada barra, e o
	## boneco parado no campo não anima coisa nenhuma. A cobrança é sobre o
	## desenho da perna, então ela precisa de chão onde a perna ande — e esse
	## chão agora tem lugar certo.
	tela.heroi = _trecho_reto_de_estrada(tela._bioma_visto, 24)
	var vistos := {}
	for i in 240:
		tela.andar(Vector2.RIGHT, 1.0 / 60.0)
		vistos[tela.quadro_do_heroi()] = true
	var certos := [MundoScreen.CHIBI_PERFIL, MundoScreen.CHIBI_PERFIL + 1,
		MundoScreen.CHIBI_PERFIL + 2, MundoScreen.CHIBI_PERFIL + 3]
	var fora: Array = vistos.keys().filter(func(q: int) -> bool: return not certos.has(q))
	_ok(vistos.size() == 4 and fora.is_empty(),
		"andando de lado aparecem os quatro quadros do perfil, e só eles (%s)" % [vistos.keys()])

	## Para a ESQUERDA são os MESMOS quatro: o espelho é do desenho, não da
	## numeração, e trocar de célula no meio da passada jogaria o pé para o
	## outro lado.
	var esq := {}
	for i in 240:
		tela.andar(Vector2.LEFT, 1.0 / 60.0)
		esq[tela.quadro_do_heroi()] = true
	_ok(esq.size() == 4 and tela.olhar.x < 0,
		"andando para a esquerda são os mesmos quatro, espelhados no desenho")

	## Parar volta ao quadro de PASSAGEM, que é a regra da casa para quem tem
	## caminhada desenhada. Parar no contato deixa a perna aberta.
	tela.parar()
	_ok(tela.quadro_do_heroi() == MundoScreen.CHIBI_PERFIL + MundoScreen.CHIBI_PARADO,
		"parando, fica no quadro de passagem do perfil (%d)" % tela.quadro_do_heroi())

	## As três vistas, pelo olhar.
	tela.andar(Vector2.UP, 1.0 / 60.0)
	var costas := tela.quadro_do_heroi()
	tela.andar(Vector2.DOWN, 1.0 / 60.0)
	var frente := tela.quadro_do_heroi()
	_ok(costas >= MundoScreen.CHIBI_COSTAS and costas < MundoScreen.CHIBI_COSTAS + 4
		and frente >= MundoScreen.CHIBI_FRENTE and frente < MundoScreen.CHIBI_FRENTE + 4,
		"subindo é a vista de costas (%d) e descendo a de frente (%d)" % [costas, frente])

	## O QUADRO SAI DA DISTÂNCIA, e não do relógio nem da contagem de chamadas:
	## o mesmo chão andado em dez passos e em cem dá o mesmo desenho.
	var a := MundoScreen.new()
	add_child(a)
	a.abrir(ProgressoMundo.inicial())
	a.arte_do_heroi = "thauan_final"
	a.heroi = Vector2(0.5, 0.5)
	var b := MundoScreen.new()
	add_child(b)
	b.abrir(ProgressoMundo.inicial())
	b.arte_do_heroi = "thauan_final"
	b.heroi = Vector2(0.5, 0.5)
	for i in 10:
		a.andar(Vector2.RIGHT, 0.1)
	for i in 100:
		b.andar(Vector2.RIGHT, 0.01)
	_ok(a.quadro_do_heroi() == b.quadro_do_heroi(),
		"a mesma distância em 10 e em 100 chamadas dá o mesmo quadro (%d)" % a.quadro_do_heroi())

	## Meia distância dá OUTRO quadro: sem isto, o de cima passaria com o
	## desenho preso, que é justamente o defeito.
	var c := MundoScreen.new()
	add_child(c)
	c.abrir(ProgressoMundo.inicial())
	c.arte_do_heroi = "thauan_final"
	c.heroi = _trecho_reto_de_estrada(c._bioma_visto, 24)
	var meio := MundoScreen.passada_na_pintura("thauan_final") * 0.5
	var dt := meio / MundoScreen.VELOCIDADE_HEROI
	c.andar(Vector2.RIGHT, dt)
	var q_meio := c.quadro_do_heroi()
	c.andar(Vector2.RIGHT, dt * 3.0)
	_ok(q_meio != c.quadro_do_heroi(),
		"meia passada e duas passadas dão desenhos diferentes (%d e %d)" % [
			q_meio, c.quadro_do_heroi()])

	## ANDAR DE LEVE NÃO TREME: encostando na direção, o desenho só avança, uma
	## coluna de cada vez, e nunca volta. Oscilar entre passagem e contato é o
	## que o relógio faria.
	var d := MundoScreen.new()
	add_child(d)
	d.abrir(ProgressoMundo.inicial())
	d.arte_do_heroi = "thauan_final"
	d.heroi = _trecho_reto_de_estrada(d._bioma_visto, 24)
	var anterior := -1
	var saltos := 0
	var voltas := 0
	for i in 600:
		d.andar(Vector2(0.08, 0.0), 1.0 / 60.0)
		var q: int = d.quadro_do_heroi()
		if anterior >= 0 and q != anterior:
			saltos += 1
			if (q - anterior + 4) % 4 != 1:
				voltas += 1
		anterior = q
	_ok(saltos >= 2 and voltas == 0,
		"andando de leve o desenho só avança, uma coluna por vez (%d trocas, %d fora de ordem)" % [
			saltos, voltas])

	## A PASSADA É MEDIDA no desenho de cada herói, e não escolhida: heróis de
	## estaturas diferentes dão passos diferentes.
	var passos := {}
	for arte: String in ["thauan_final", "bill_final", "mirim_alquimista"]:
		passos[arte] = MundoScreen.passada_do_chibi(arte)
	var distintos := {}
	for v: float in passos.values():
		distintos[roundi(v)] = true
	_ok(distintos.size() >= 2 and passos["thauan_final"] > 20.0,
		"a passada sai medida do chibi de cada um (%s)" % [passos])

	## O BONECO NÃO PODE SUMIR PARA A ESQUERDA (02/10/2026).
	##
	## O espelho era um `Rect2` de largura NEGATIVA, e retângulo de área
	## negativa não desenha: andando para a esquerda sobrava a sombra sozinha
	## deslizando pela pintura — a sombra é outro desenho e por isso ficou. Quem
	## pegou foi a captura, e não a suíte, porque a suíte roda sem desenhar. O
	## que ela pode guardar é a CONTA, nas duas maneiras conhecidas de o corpo
	## sair do quadro: lado negativo, e espelho com o eixo no canto.
	var pe := Vector2(640.0, 360.0)
	var r := MundoScreen.quadro_na_tela(pe, 94.0)
	_ok(r.size.x > 0.0 and r.size.y > 0.0,
		"o retângulo do boneco nunca tem lado negativo (%s)" % [r.size])
	var esp := MundoScreen.espelho_no_pe(pe.x)
	var e1: Vector2 = esp * r.position
	var e2: Vector2 = esp * Vector2(r.end.x, r.position.y)
	_ok(absf(minf(e1.x, e2.x) - r.position.x) < 0.01
		and absf(maxf(e1.x, e2.x) - r.end.x) < 0.01,
		"espelhado, ele ocupa o MESMO pedaço de tela — o eixo é o pé, não o canto")

	tela.queue_free()
	a.queue_free()
	b.queue_free()
	c.queue_free()
	d.queue_free()


## A batalha de masmorra acontece NO LUGAR do encontro (cliente, 22/09/2026).
##
## Cobra, nas cinco masmorras: o mapa da batalha e o desenho e a paleta da
## propria masmorra; o grupo entra perto de onde o jogador estava, e os inimigos
## a cinco passos ou mais; todas as casas de entrada sao chao; e o bicho vencido
## nao nasce de novo na mesma descida. A prova da tela inteira — preparacao,
## batalha e volta — e `tools/ConfereEncontro.gd`.
func _teste_a_batalha_no_lugar() -> void:
	print("\n[a batalha no lugar do encontro]")
	var lider := UnitFactory.do_personagem("Lu", 8)
	var tortos: Array[String] = []
	var colados: Array[String] = []
	var poucos: Array[String] = []
	for id: String in Vilas.masmorras():
		var cena := VilaCena.new()
		add_child(cena)
		cena.montar(id, lider)
		var primeiro: Dictionary = (Vilas.bichos(id) as Array)[0]
		## O grupo NA CASA do bicho, que e como o encontro acontece de verdade.
		## Com o grupo na entrada, longe dele, o teste passava mesmo com os
		## inimigos a tres passos — a reversao mostrou que ele nao media nada.
		cena._repor_na_casa(Vector2i(primeiro["cell"]))
		cena._ultimo_encontro = {"bicho": String(primeiro["id"]),
			"cell": Vector2i(primeiro["cell"]), "casa": Vector2i(primeiro["cell"])}
		var m := cena.mapa_de_batalha()
		if m["mapa"] != Vilas.obter(id)["mapa"] or String(m["bioma"]) != Vilas.bioma(id):
			tortos.append("%s: mapa ou paleta de outro lugar" % id)
		var g := Vilas.grade(id)
		for c: Vector2i in m["aliados"] + m["inimigos"]:
			if not g.pisavel(c):
				tortos.append("%s: entrada em %s nao e chao" % [id, c])
		if (m["aliados"] as Array).size() < 5 or (m["inimigos"] as Array).size() < 3:
			poucos.append("%s (%d aliados, %d inimigos)" % [id,
				(m["aliados"] as Array).size(), (m["inimigos"] as Array).size()])
		for a: Vector2i in (m["aliados"] as Array).slice(0, 5):
			for e: Vector2i in (m["inimigos"] as Array).slice(0, 3):
				if maxi(absi(a.x - e.x), absi(a.y - e.y)) < 2:
					colados.append("%s %s-%s" % [id, a, e])
		cena.queue_free()
	_ok(tortos.is_empty(), "a batalha usa o mapa e a paleta da propria masmorra%s" % _poucos(tortos))
	_ok(poucos.is_empty(), "com lugar para o grupo e para os inimigos%s" % _poucos(poucos))
	_ok(colados.is_empty(), "e ninguem comeca colado no inimigo%s" % _poucos(colados))

	## A PINTURA em tela cheia (cliente, 23/09/2026, pelas fotos dele): a arte
	## cobre a tela, rola atras do boneco e nao estica; nao ha painel ao lado; e
	## as batalhas do lugar saem pelas teclas de numero, e nao por uma coluna.
	var tam := Vector2(1280, 720)
	var tela2 := MundoScreen.new()
	add_child(tela2)
	var r := ProgressoMundo.inicial()
	tela2.abrir(r)
	tela2._mapa.size = tam
	tela2.heroi = Vector2(0.5, 0.5)
	var vista := tela2.vista_da_arte(tam)
	_ok(absf(vista.size.x / vista.size.y - MundoScreen.PROPORCAO_ARTE) < 0.01,
		"a pintura ampliada nao estica")
	_ok(vista.position.x <= 0.01 and vista.position.y <= 0.01
		and vista.end.x >= tam.x - 0.01 and vista.end.y >= tam.y - 0.01,
		"e cobre a tela inteira, sem sobrar fundo (%s)" % vista)
	var no_meio := vista.position + vista.size * tela2.heroi
	_ok(no_meio.distance_to(tam * 0.5) < 1.0,
		"com o grupo no meio da arte, a lente o poe no meio da tela")
	tela2.heroi = Vector2(0.02, 0.03)
	var canto := tela2.vista_da_arte(tam)
	_ok(absf(canto.position.x) < 0.01 and absf(canto.position.y) < 0.01,
		"e na beirada da arte ela para de rolar, em vez de mostrar vazio")

	## Nenhum painel: a tela tem a superficie da pintura e UMA linha de dica.
	var caixas := 0
	var rotulos := 0
	for no: Node in tela2.find_children("*", "Control", true, false):
		if no is BoxContainer:
			caixas += 1
		elif no is Label:
			rotulos += 1
	_ok(caixas == 0 and rotulos == 1,
		"e nao ha painel lateral nenhum (%d caixas, %d rotulos)" % [caixas, rotulos])

	var campos: Array = []
	tela2.entrar_no_campo.connect(func(id: String) -> void: campos.append(id))
	tela2.heroi = MundoMapa.REGIOES[MundoMapa.INICIO]["pos"]
	var primeiro := String((MundoMapa.REGIOES[MundoMapa.INICIO]["campos"] as Array)[0])
	_ok(tela2.escolher_batalha(1) == "" and campos == [primeiro],
		"a tecla 1 no lugar abre a primeira batalha dele (%s)" % primeiro)
	_ok(tela2.escolher_batalha(9) != "" and campos.size() == 1,
		"e numero que nao existe ali nao abre nada")
	tela2.queue_free()

	var cena2 := VilaCena.new()
	var vencido := String((Vilas.bichos("santuario_raizes") as Array)[0]["id"])
	cena2.vencidos = [vencido]
	add_child(cena2)
	cena2.montar("santuario_raizes", lider)
	_ok(not cena2.celulas_dos_bichos().has(vencido)
		and cena2.celulas_dos_bichos().size() == (Vilas.bichos("santuario_raizes") as Array).size() - 1,
		"o bicho vencido nao nasce de novo na mesma descida")
	cena2.queue_free()


## A masmorra e um LUGAR, e nao um salao (cliente, 22/09/2026): salas,
## corredores, bifurcacoes, baus e a sala do chefe. Os bichos ficam a vista,
## uns parados e outros patrulhando, e a briga so comeca por contato ou pelo
## Enter de frente — nao ha encontro ao acaso.
func _teste_a_masmorra_de_salas() -> void:
	print("\n[a masmorra de salas e corredores]")
	var lider := UnitFactory.do_personagem("Lu", 8)
	var magras: Array[String] = []
	var perto: Array[String] = []
	var sem_bau: Array[String] = []
	var sem_papel: Array[String] = []
	for id: String in Vilas.masmorras():
		var v := Vilas.obter(id)
		var g := Vilas.grade(id)
		var chao := 0
		for y in g.height:
			for x in g.width:
				if g.pisavel(Vector2i(x, y)):
					chao += 1
		if g.width < 20 or g.height < 16 or chao < 120:
			magras.append("%s (%dx%d, %d casas)" % [id, g.width, g.height, chao])
		var ent := Vector2i(v["entrada"])
		var parados := 0
		var rondas := 0
		var chefes := 0
		for b: Dictionary in Vilas.bichos(id):
			var c := Vector2i(b["cell"])
			if maxi(absi(c.x - ent.x), absi(c.y - ent.y)) < 5:
				perto.append("%s: %s em %s" % [id, String(b["id"]), c])
			if bool(b.get("chefe", false)):
				chefes += 1
			elif String(b.get("modo", "ronda")) == "parado":
				parados += 1
			elif not (b.get("rota", []) as Array).is_empty():
				rondas += 1
		if parados < 1 or rondas < 2 or chefes != 1:
			sem_papel.append("%s (%d parados, %d patrulhas, %d chefes)" % [id, parados,
				rondas, chefes])
		var baus := Vilas.baus(id)
		var ok_baus := baus.size() >= 3
		for bau: Dictionary in baus:
			var c2 := Vector2i(bau["cell"])
			if g.pisavel(c2) or String(Vilas.objetos(id).get(c2, "")) != "bau":
				ok_baus = false
			var vizinho := false
			for d: Vector2i in BattleGrid.CARDEAIS:
				if g.dentro(c2 + d) and g.pisavel(c2 + d):
					vizinho = true
			if not vizinho:
				ok_baus = false
		if not ok_baus:
			sem_bau.append("%s (%d baus)" % [id, baus.size()])
	_ok(magras.is_empty(), "as cinco masmorras sao grandes o bastante para ter salas%s"
		% _poucos(magras))
	_ok(perto.is_empty(), "e nenhum bicho nasce em cima de quem acabou de descer%s"
		% _poucos(perto))
	_ok(sem_papel.is_empty(), "cada uma tem sentinela, patrulhas e UM chefe%s" % _poucos(sem_papel))
	_ok(sem_bau.is_empty(), "e baus fechados, encostados no chao%s" % _poucos(sem_bau))

	## O que so se ve andando: a patrulha sai do lugar, a sentinela nao.
	var cena := VilaCena.new()
	add_child(cena)
	cena.montar("santuario_raizes", lider)
	var antes := cena.celulas_dos_bichos()
	for r in 8:
		cena.rondar_conferencia()
	var depois := cena.celulas_dos_bichos()
	var patrulha := ""
	var sentinela := ""
	for b: Dictionary in Vilas.bichos("santuario_raizes"):
		if not (b.get("rota", []) as Array).is_empty() and patrulha == "":
			patrulha = String(b["id"])
		if String(b.get("modo", "")) == "parado" and not bool(b.get("chefe", false)) \
				and sentinela == "":
			sentinela = String(b["id"])
	_ok(patrulha != "" and depois.get(patrulha) != antes.get(patrulha),
		"a patrulha anda pela rota dela (%s -> %s)" % [antes.get(patrulha), depois.get(patrulha)])
	_ok(sentinela != "" and depois.get(sentinela) == antes.get(sentinela),
		"e a sentinela guarda o posto (%s)" % [depois.get(sentinela)])

	## O bau da o que guarda UMA vez, e o Enter de frente e que abre.
	var bau: Dictionary = (Vilas.baus("santuario_raizes") as Array)[0]
	var casa := Vector2i(bau["cell"]) + Vector2i(0, 1)
	var g2 := Vilas.grade("santuario_raizes")
	for d: Vector2i in BattleGrid.CARDEAIS:
		if g2.pisavel(Vector2i(bau["cell"]) + d):
			casa = Vector2i(bau["cell"]) + d
			break
	cena.progresso = ProgressoMundo.inicial()
	var moedas_antes := cena.progresso.moedas
	cena._repor_na_casa(casa)
	cena._unidade.facing = Vector2i(bau["cell"]) - casa
	var ganhou := cena.abrir_bau_da_frente()
	_ok(ganhou != "" and ganhou != "vazio" and cena.progresso.moedas > moedas_antes,
		"o baú da o que guarda quando o grupo abre de frente (%s)" % ganhou)
	_ok(cena.abrir_bau_da_frente() == "vazio"
		and cena.progresso.achou("bau:" + String(bau["id"])),
		"e so uma vez: aberto, ele fica aberto no save")

	## Enter de frente num bicho tambem comeca a briga.
	var pedidos: Array = []
	cena.encontrou_inimigo.connect(func(_campo: String, grupo: Array) -> void:
		pedidos.append(grupo))
	var alvo := cena.celulas_dos_bichos()[sentinela] as Vector2i
	var lado := alvo + Vector2i(0, 1)
	for d2: Vector2i in BattleGrid.CARDEAIS:
		if g2.pisavel(alvo + d2):
			lado = alvo + d2
			break
	cena._repor_na_casa(lado)
	cena._unidade.facing = alvo - lado
	_ok(cena.bicho_na_frente() == sentinela, "o grupo ve o bicho na casa da frente")
	cena._falar()
	_ok(pedidos.size() == 1, "e o Enter de frente comeca a batalha sem encostar nele")
	cena.queue_free()

	## Chefe vencido nao volta na proxima descida.
	var chefe := ""
	for b2: Dictionary in Vilas.bichos("santuario_raizes"):
		if bool(b2.get("chefe", false)):
			chefe = String(b2["id"])
	var cena2 := VilaCena.new()
	cena2.progresso = ProgressoMundo.inicial()
	cena2.progresso.marcar("chefe:" + chefe)
	add_child(cena2)
	cena2.montar("santuario_raizes", lider)
	_ok(chefe != "" and not cena2.celulas_dos_bichos().has(chefe),
		"o chefe vencido nao nasce de novo (%s)" % chefe)
	cena2.queue_free()


## A cidade DENSA do padrao que o cliente mandou (22/09/2026): ruas estreitas,
## casas coladas, becos, telhado em duas alturas e coisa de rua. O que se cobra
## e o que da para medir no mapa — e que nada disso tenha fechado a cidade.
func _teste_a_cidade_densa() -> void:
	print("\n[a cidade densa]")
	var rala: Array[String] = []
	var sem_coisa: Array[String] = []
	var sem_beco: Array[String] = []
	var ilhadas: Array[String] = []
	var novas := ["barril", "caixas", "banca", "lampiao", "placa", "arvore"]
	for id: String in Vilas.ordem():
		var g := Vilas.grade(id)
		var predios := 0
		var altos := 0
		var chao: Array[Vector2i] = []
		for y in g.height:
			for x in g.width:
				var c := Vector2i(x, y)
				if g.pisavel(c):
					chao.append(c)
				elif g.terreno(c) == "coluna" and g.altura(c) > 0:
					predios += 1
					if g.altura(c) >= 2:
						altos += 1
		if predios < 18 or altos < 2:
			rala.append("%s (%d predios, %d altos)" % [id, predios, altos])
		## Beco: casa de chao com predio dos DOIS lados — a rua de uma casa so.
		var becos := 0
		for c2: Vector2i in chao:
			var ns := g.pisavel(c2 + Vector2i(1, 0)) or g.pisavel(c2 - Vector2i(1, 0))
			var ew := g.pisavel(c2 + Vector2i(0, 1)) or g.pisavel(c2 - Vector2i(0, 1))
			if not ns or not ew:
				becos += 1
		if becos < 3:
			sem_beco.append("%s (%d)" % [id, becos])
		var coisas := 0
		for c3: Vector2i in Vilas.objetos(id):
			if novas.has(String(Vilas.objetos(id)[c3])):
				coisas += 1
		if coisas < 1:
			sem_coisa.append(id)
		## Nada ilhado: da entrada se chega a todo o chao, e todo morador, porta
		## e lojista continua alcancavel.
		var vistos := _andar_de(g, Vector2i(Vilas.obter(id)["entrada"]))
		for c4: Vector2i in chao:
			if not vistos.has(c4):
				ilhadas.append("%s: %s" % [id, c4])
				break
		for n: Dictionary in (Vilas.obter(id).get("npcs", []) as Array):
			if not vistos.has(Vector2i(n["cell"])):
				ilhadas.append("%s: %s ilhado" % [id, String(n["id"])])
	_ok(rala.is_empty(), "toda cidade tem muitas casas, e telhado em duas alturas%s"
		% _poucos(rala))
	_ok(sem_beco.is_empty(), "com rua estreita e beco%s" % _poucos(sem_beco))
	_ok(sem_coisa.is_empty(), "e coisa de rua (barril, caixa, banca, lampiao)%s"
		% _poucos(sem_coisa))
	_ok(ilhadas.is_empty(), "e nada disso ilhou morador, porta ou canto da praca%s"
		% _poucos(ilhadas))

	## A PORTA ENCOSTA NA CASA.
	##
	## Porta nao precisa de parede para funcionar: a celula e pisavel, o gatilho
	## dispara, a sala monta, e teste nenhum tem o que reclamar. Precisa de
	## parede para fazer SENTIDO — sem ela o jogador anda ate um ponto de calcada
	## vazia e entra numa casa que esta a duas celulas dali.
	##
	## Quem pegou isto foi a planta numerada do cenario piloto (02/10/2026), e
	## nao uma captura: na tela a porta nao se ve, porque porta nao e desenhada.
	## E o tipo de defeito que so aparece quando alguem desenha o mapa no papel.
	var porta_solta: Array[String] = []
	for id4: String in Vilas.ordem():
		var g4 := Vilas.grade(id4)
		for pt: Dictionary in (Vilas.obter(id4).get("portas", []) as Array):
			var c4 := Vector2i(pt["cell"])
			var encosta := false
			for d4: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0),
					Vector2i(0, 1), Vector2i(0, -1)]:
				var v4 := c4 + d4
				if g4.dentro(v4) and g4.terreno(v4) == "coluna" and g4.altura(v4) > 0:
					encosta = true
					break
			if not encosta:
				porta_solta.append("%s/%s" % [id4, c4])
	_ok(porta_solta.is_empty(), "e toda porta de rua encosta numa casa%s"
		% _poucos(porta_solta))


## Toda fala tem dono, e nenhuma caixa prende quem le.
##
## "Toda fala tem dono" e a promessa escrita em EQUIPE.md, e ela corta dos dois
## lados: NPC apontando para conversa que nao existe abre caixa vazia, e conversa
## escrita que ninguem aponta e trabalho que nao esta no jogo. A segunda nao da
## erro nunca — e a mesma licao do "existir e ser escolhido sao perguntas
## diferentes", agora em texto.
func _teste_toda_fala_tem_dono() -> void:
	print("\n[toda fala tem dono, e nenhuma prende]")
	var apontadas: Array[String] = []
	var sem_conversa: Array[String] = []
	## Povoados E salas. Quem mora dentro de casa fala tanto quanto quem mora na
	## rua, e a promessa "toda fala tem dono" nao tem por que parar na soleira.
	## Sem os interiores nesta lista, as seis conversas de dentro sairiam como
	## orfas — que foi exatamente o que aconteceu no minuto em que elas nasceram.
	for id: String in Vilas.ordem() + Vilas.interiores():
		for n: Dictionary in Vilas.obter(id).get("npcs", []):
			var qual := String(n["dialogo"])
			apontadas.append(qual)
			if not Falas.existe(qual) or Falas.conversa(qual).is_empty():
				sem_conversa.append("%s/%s" % [id, String(n["id"])])
	_ok(sem_conversa.is_empty(), "todo morador tem o que dizer%s" % (
		"" if sem_conversa.is_empty() else " — " + ", ".join(sem_conversa)))

	var orfas: Array[String] = []
	for qual2: String in Falas.ids():
		if not apontadas.has(qual2):
			orfas.append(qual2)
	_ok(orfas.is_empty(), "nenhuma conversa escrita fica sem quem a diga%s" % (
		"" if orfas.is_empty() else " — " + ", ".join(orfas)))

	## Caixa sem texto nao mostra nada e nao da o que ler: fica aberta ate o
	## jogador apertar no escuro. Vazia depois de tirar os codigos de controle,
	## e nao antes — um "{p}" sozinho parece texto e nao e.
	var vazias: Array[String] = []
	var sem_nome: Array[String] = []
	for qual3: String in Falas.ids():
		for caixa: Dictionary in Falas.conversa(qual3):
			if Dialogo.limpo(String(caixa.get("texto", ""))).strip_edges() == "":
				vazias.append(qual3)
			if String(caixa.get("quem", "")).strip_edges() == "":
				sem_nome.append(qual3)
	_ok(vazias.is_empty(), "nenhuma caixa fica sem texto para mostrar%s" % (
		"" if vazias.is_empty() else " — " + ", ".join(vazias)))
	## Nome de quem fala em TODA caixa: e convencao do genero desde 1988, e sem
	## ele o jogador perde o fio numa roda de tres NPCs.
	_ok(sem_nome.is_empty(), "toda caixa diz quem esta falando%s" % (
		"" if sem_nome.is_empty() else " — " + ", ".join(sem_nome)))

	## E nenhuma caixa e longa a ponto de o jogador desistir de esperar. Quem
	## desiste de esperar aprende a pular tudo, inclusive o que importa.
	var arrastadas: Array[String] = []
	for qual4: String in Falas.ids():
		for caixa2: Dictionary in Falas.conversa(qual4):
			var t := Dialogo.duracao(String(caixa2["texto"]), 0.022)
			if t > 4.0:
				arrastadas.append("%s (%.1fs)" % [qual4, t])
	_ok(arrastadas.is_empty(),
		"nenhuma caixa passa de quatro segundos datilografando%s" % (
			"" if arrastadas.is_empty() else " — " + ", ".join(arrastadas)))


## Casas alcancaveis a pe a partir de uma casa, sem unidade nenhuma no caminho.
##
## Nao usa `GridPathfinder.varrer`: aquilo pede uma `TacticalUnit` com orcamento
## de movimento, e aqui nao ha turno nem custo — a pergunta e so se o chao liga.
## Inventar uma unidade de mentira so para responder isso poria a regra de
## orcamento da BATALHA dentro de uma pergunta que nao e de batalha.
func _andar_de(g: BattleGrid, origem: Vector2i) -> Array[Vector2i]:
	var vistas: Array[Vector2i] = [origem]
	var fila: Array[Vector2i] = [origem]
	while not fila.is_empty():
		var atual: Vector2i = fila.pop_front()
		for d in BattleGrid.CARDEAIS:
			var viz: Vector2i = atual + d
			if vistas.has(viz) or not g.pisavel(viz):
				continue
			## Degrau: sobe-se um de cada vez, como na batalha. A vila usa a
			## mesma grade, entao usa a mesma regra — uma vila em que se escala
			## parede seria uma vila que so existe fora do combate.
			if absi(g.altura(viz) - g.altura(atual)) > BattleGrid.DEGRAU_MAXIMO:
				continue
			vistas.append(viz)
			fila.append(viz)
	return vistas


## A caixa de fala nunca prende quem lê rápido, e nunca perde letra.
##
## As duas metades do sistema são testadas aqui juntas de propósito: `Dialogo`
## conta as letras e `CaixaDeDialogo` as mostra, e o defeito que importa mora
## na COSTURA — a caixa mostrando um índice que a contagem não reconhece. Um
## teste de cada lado passaria com a costura torta.
func _teste_a_caixa_nao_prende_ninguem() -> void:
	print("\n[a caixa de fala]")

	## Os pedaços somados são o texto limpo, letra por letra. Se discordarem, o
	## índice que a caixa usa aponta para outro texto e a última palavra some
	## ou repete — e a olho isso passa por "efeito".
	var bruto := "Você voltou.{p} Não achei que voltasse."
	var somado := ""
	for pedaco: Dictionary in Dialogo.pedacos(bruto):
		somado += String(pedaco["texto"])
	_ok(somado == Dialogo.limpo(bruto),
		"os pedaços somados dão exatamente o texto limpo")

	## E a pausa é contada uma vez só, no lugar certo: o ÚLTIMO pedaço não tem
	## pausa, porque pausa no fim seria atraso puro — depois dela só existe
	## esperar o botão que o jogador já pode apertar.
	var ps := Dialogo.pedacos(bruto)
	_ok(ps.size() == 2 and float(ps[0]["pausa"]) == Dialogo.PAUSA
			and float(ps[1]["pausa"]) == 0.0,
		"a pausa fica entre os pedaços e nunca no fim")

	var caixa := CaixaDeDialogo.new()
	add_child(caixa)
	var acabou := [false]
	caixa.terminou.connect(func() -> void: acabou[0] = true)

	var conversa: Array[Dictionary] = [
		{"quem": "A", "texto": "primeira{p} caixa"},
		{"quem": "B", "texto": "segunda caixa"},
	]
	caixa.abrir(conversa)
	_ok(caixa.aberta(), "abrir uma conversa abre a caixa")

	## Um toque enche a caixa inteira — INCLUSIVE por cima da pausa. Uma pausa
	## que sobrevivesse ao pulo seria o pedágio que a convenção existe para
	## evitar, e é o erro mais fácil de escrever aqui.
	caixa.avancar()
	_ok(caixa._texto.visible_characters == -1,
		"um toque mostra o texto inteiro, pausa e tudo")

	## O segundo toque avança de caixa, e não fecha: fechar no segundo toque é
	## como um jogador perde a metade da conversa sem saber que havia metade.
	caixa.avancar()
	_ok(caixa.aberta() and caixa._nome.text == "B",
		"o toque seguinte passa para a caixa de quem fala depois")

	## E a última fechou de verdade, avisando quem esperava.
	caixa.avancar()
	caixa.avancar()
	_ok(not caixa.aberta() and acabou[0],
		"a última caixa fecha e avisa quem esperava o fim")

	## Conversa vazia não pode abrir caixa nenhuma. Caixa em branco esperando
	## botão é indistinguível de travamento — o pior fim possível.
	acabou[0] = false
	caixa.abrir([] as Array[Dictionary])
	_ok(not caixa.aberta() and acabou[0],
		"conversa vazia não abre caixa, e devolve o controle na hora")

	caixa.queue_free()


## A vila é feita do MESMO mundo que a batalha, e não de um mundo parecido.
##
## O barato desta rodada inteira foi reusar `BattleGrid`, `TerrainBuilder`,
## `TacticsCamera` e `UnitSprite3D`. Reuso combinado em conversa não vale nada:
## basta um símbolo fora da legenda ou uma paleta inventada para a vila voltar
## a ser um segundo sistema, com a segunda safra dos mesmos defeitos. Estas
## asserções são o que impede isso de acontecer em silêncio.
func _teste_a_vila_e_o_mesmo_mundo() -> void:
	print("\n[a vila é feita do mesmo mundo que a batalha]")

	var fora: Array[String] = []
	for id: String in Vilas.ordem():
		for linha: String in Vilas.obter(id).get("mapa", []):
			for i in range(linha.length()):
				var simbolo := linha[i]
				if not BattleGrid.SIMBOLOS.has(simbolo):
					fora.append("%s: '%s'" % [id, simbolo])
	_ok(fora.is_empty(), "todo símbolo de mapa de vila está na legenda%s" % (
		"" if fora.is_empty() else " — " + ", ".join(fora)))

	## Todo morador aponta para um DESENHO que existe. Desde 13/09/2026 não há
	## boneco gerado de recuo: um `morador` errado seria um buraco na praça.
	var sem_desenho: Array[String] = []
	for id2: String in Vilas.ordem() + Vilas.interiores():
		for n: Dictionary in Vilas.obter(id2).get("npcs", []):
			var qual := String(n.get("morador", ""))
			var gente := Moradores.unidade(qual)
			if gente == null or ArteImportada.textura(gente, "parado", SpriteFactory.FRENTE) == null:
				sem_desenho.append("%s/%s: '%s'" % [id2, String(n["id"]), qual])
	_ok(sem_desenho.is_empty(), "todo morador tem desenho%s" % (
		"" if sem_desenho.is_empty() else " — " + ", ".join(sem_desenho)))

	## E cada um dos vinte ANDA com a folha dele: três quadros distintos por
	## direção. Contado em bytes, porque ter pose na tabela não é ter imagem.
	var parados: Array[String] = []
	for i in range(Moradores.quantos()):
		var mid := String(Moradores.de(i)["id"])
		var quem := Moradores.unidade(mid)
		for vista: String in [SpriteFactory.FRENTE, SpriteFactory.COSTAS, SpriteFactory.PERFIL]:
			var vistos := {}
			for pose: String in UnitSprite3D.CICLO_PAR + UnitSprite3D.CICLO_IMPAR:
				var t := SpriteFactory.sprite(quem, pose, vista)
				if t != null:
					vistos[hash(t.get_image().get_data())] = true
			if vistos.size() < 3:
				parados.append("%s/%s: %d" % [mid, vista, vistos.size()])
	_ok(parados.is_empty(), "e os vinte andam com três quadros desenhados por direção%s" % (
		"" if parados.is_empty() else " — " + ", ".join(parados.slice(0, 6))))

	## E o rumo de um morador para quem chega é sempre um CARDEAL. Diagonal cai
	## fora de `UnitSprite3D.VISTA_DO_FACING` e o morador congela na vista que
	## estava — de costas para quem falou com ele, na pior das hipóteses.
	var torto: Array[String] = []
	for id3: String in Vilas.ordem():
		var entrada := Vector2i(Vilas.obter(id3)["entrada"])
		for n2: Dictionary in Vilas.obter(id3).get("npcs", []):
			var r := VilaCena._rumo(Vector2i(n2["cell"]), entrada)
			if not UnitSprite3D.VISTA_DO_FACING.has(r):
				torto.append("%s/%s -> %s" % [id3, String(n2["id"]), str(r)])
	_ok(torto.is_empty(), "todo morador encara quem chega por um cardeal%s" % (
		"" if torto.is_empty() else " — " + ", ".join(torto)))

## OS QUATRO NÚMEROS que o comentário de `ProgressoMundo.guardar_desgaste`
## promete ao leitor, cobrados contra o que a função faz.
##
## Existe porque **comentário não roda**. A mesma frase errada — "metade do
## perdido volta", que vale para a vida e não para a ânima — apareceu em QUATRO
## arquivos, escritos por três pessoas, nenhuma copiando da outra: o nome da
## regra é mais memorável que a conta e vence quem escreve de memória. No
## próprio `guardar_desgaste` ela estava em três frases de nove linhas.
##
## Esta cobrança NÃO LÊ o texto do comentário, de propósito: ler prosa trocaria
## um jeito de ela mentir por outro, e daria mais um instrumento de que
## desconfiar. Ela afirma os valores direto, e o comentário diz onde eles estão
## fixados.
##
## **O que ela pega:** alguém mexer em `VOLTA_DE_VIDA`, em `VOLTA_DE_ANIMA` ou na
## conta, sem acertar o texto — aí fica vermelho e a pessoa é obrigada a voltar
## lá.
## **O que ela NÃO pega:** alguém escrever a frase errada num arquivo novo
## amanhã. Contra isso não há cobrança: a defesa é não repetir o número, e sim
## apontar para cá. Só um lugar diz os números, e é o lugar que tem teste.
func _teste_os_numeros_do_desgaste_que_o_comentario_promete() -> void:
	print("
[os quatro números que o comentário do desgaste promete]")
	var m := ProgressoMundo.new()
	var u := UnitFactory.do_personagem("Niwa", 20)
	u.hp = u.max_hp * 0.4
	u.mp = u.max_mp * 0.4
	m.guardar_desgaste([u])
	var d: Dictionary = m.desgaste_de(u.unit_name)
	_ok(is_equal_approx(snappedf(float(d.get("hp", -1.0)), 0.0001), 0.4),
		"na SEVERA, quem termina com 40%% de VIDA recomeça com 40%% (deu %.4f)"
			% float(d.get("hp", -1.0)))
	_ok(is_equal_approx(snappedf(float(d.get("mp", -1.0)), 0.0001), 0.4),
		"e com 40%% de ÂNIMA recomeça com 40%%: nada volta (deu %.4f)"
			% float(d.get("mp", -1.0)))

	## O caído, que é a borda que o comentário diz não precisar de regra própria.
	var caido := UnitFactory.do_personagem("Reger", 20)
	caido.hp = 0.0
	caido.mp = 0.0
	var m2 := ProgressoMundo.new()
	m2.guardar_desgaste([caido])
	var d2: Dictionary = m2.desgaste_de(caido.unit_name)
	_ok(is_equal_approx(snappedf(float(d2.get("hp", -1.0)), 0.0001),
			ProgressoMundo.PISO_DE_VIDA),
		"o caído levanta no CHÃO e não em zero (deu %.4f)" % float(d2.get("hp", -1.0)))
	_ok(is_equal_approx(snappedf(float(d2.get("mp", -1.0)), 0.0001),
			ProgressoMundo.PISO_DE_ANIMA),
		"e a ânima dele também (deu %.4f)" % float(d2.get("mp", -1.0)))

	## O CHÃO SÓ SOBE QUEM ESTÁ ABAIXO DELE. Sem esta linha, um chão que
	## nivelasse todo mundo passaria nas duas de cima — e seria o médio com
	## outro nome, devolvendo vida a quem terminou bem.
	var inteiro := UnitFactory.do_personagem("Bill", 20)
	inteiro.hp = inteiro.max_hp * 0.8
	inteiro.mp = inteiro.max_mp * 0.8
	var m3 := ProgressoMundo.new()
	m3.guardar_desgaste([inteiro])
	var d3: Dictionary = m3.desgaste_de(inteiro.unit_name)
	_ok(is_equal_approx(snappedf(float(d3.get("hp", -1.0)), 0.0001), 0.8),
		"quem terminou em 80%% continua em 80%%: o chão não devolve nada a ele (deu %.4f)"
			% float(d3.get("hp", -1.0)))

	## A CONSEQUÊNCIA, e não a constante: o chão existe para o grupo arrasado
	## conseguir se reerguer, e reerguer-se é vencer E PAGAR a estalagem. Um
	## chão baixo demais faz a noite custar mais do que a descida inteira rende,
	## e aí o jogador vence sem sair do lugar — preso com outro nome.
	##
	## Medido em 11/10/2026, grupo de cinco no chão, descida de seis lutas:
	## chão 0,10 → 0 vitórias em 18; chão 0,20 → 7 a 9, e a noite custava 101%
	## da renda; chão 0,30 → 14 a 15 vitórias, noite a 57% da renda.
	## O grupo arrasado é montado PELA REGRA e não pelas constantes: cinco
	## heróis que terminaram a luta zerados, passados por `guardar_desgaste`.
	##
	## Escrever `{"hp": PISO_DE_VIDA, ...}` à mão aqui seria a cobrança
	## escolhendo o próprio insumo — ela passaria mesmo se o chão sumisse da
	## regra, porque o chão estaria no teste. Montando pela regra, tirar o
	## `maxf` derruba esta linha junto com as outras.
	var arrasado := ProgressoMundo.inicial()
	var caidos: Array = []
	for quem: String in ["Lu", "Bill", "Reger", "Mirim", "Kobbin"]:
		var h := UnitFactory.do_personagem(quem, 20)
		h.hp = 0.0
		h.mp = 0.0
		caidos.append(h)
	arrasado.guardar_desgaste(caidos)
	var renda := 6 * ProgressoMundo.MOEDAS_POR_VITORIA
	var noite := Descanso.preco(arrasado)
	_ok(noite < renda * 0.70,
		"a noite do grupo arrasado custa %d aures, menos de 70%% da renda de uma descida (%d)"
			% [noite, renda])
	## Guarda contra cobrança vazia: se um dia `guardar_desgaste` deixar de
	## guardar, os quatro `get` acima caem no padrão e comparam -1 com os
	## números — reprovam, mas pelo motivo errado. Esta linha diz qual é.
	_ok(d.has("hp") and d.has("mp") and d2.has("hp") and d2.has("mp"),
		"e os dois heróis foram realmente guardados")

## PISAR NA SOLEIRA NAO ATRAVESSA; o botao atravessa.
##
## Pedido do cliente em 08/10/2026, jogando: "somente entro em alguma casa
## quando eu interagir com a porta". Ate entao o passo fazia as duas coisas, e
## quem so queria passar em frente a casa era engolido por ela.
##
## A cobranca e do MECANISMO e nao de uma porta nomeada: varre as soleiras de
## todos os povoados, para dentro e para fora. Cobranca escrita sobre "a casa
## do ferreiro de Porto Aurora" fica verde no dia em que alguem mover a casa.
##
## Mede as tres coisas que o jogador vive, nesta ordem:
##   parar      o passo termina EM CIMA da soleira, na mesma vila;
##   prometer   a cena diz que ha travessia ali, e com o nome certo;
##   atravessar e so o botao leva.
func _teste_a_porta_so_abre_no_botao() -> void:
	print("
[a soleira para o passo; quem atravessa e o botao]")
	var lider := UnitFactory.do_personagem("Niwa", 8)
	var engoliu: Array[String] = []
	var muda: Array[String] = []
	var nao_abriu: Array[String] = []
	var exercidas := 0
	for id: String in Vilas.ordem():
		for porta: Dictionary in Vilas.obter(id).get("portas", []):
			var soleira := Vector2i(porta["cell"])
			var cena := VilaCena.new()
			add_child(cena)
			cena.montar(id, lider)
			## ANDA ate a soleira, e nao e posto nela.
			##
			## A primeira versao punha o boneco na soleira pela grade. Passava
			## verde, e nao cobria nada: o defeito do cliente estava DENTRO do
			## passo (`andar_para` atravessava ao chegar), e um teste que nunca
			## da o passo nao exercita a linha que errava. Repor a travessia
			## automatica deixaria aquela versao verde.
			##
			## Parte de uma casa VIZINHA da soleira, que e sempre alcancavel por
			## ser um passo — sem depender de o caminho ate la estar livre.
			var de := Vector2i.ZERO
			for d: Vector2i in BattleGrid.CARDEAIS:
				if cena.grade.pisavel(soleira + d) and cena.grade.livre(soleira + d):
					de = soleira + d
					break
			if de == Vector2i.ZERO:
				cena.queue_free()
				continue
			cena.grade.remover(cena._unidade)
			cena._unidade.cell = de
			cena.grade.colocar(cena._unidade, de)
			cena.andar_para(soleira - de)
			exercidas += 1

			## 1. NAO pode ter atravessado. Esta vem PRIMEIRO, e a ordem foi
			## corrigida pela propria reversao: com a travessia automatica
			## reposta, a cena troca de povoado e o boneco aparece na entrada do
			## interior — entao a conferencia do passo tambem reprova, e era ELA
			## que acendia, dizendo "o passo nem chegou na soleira". Reprovava
			## certo e explicava errado: quem lesse iria caçar caminho
			## bloqueado em vez de porta que engole.
			if cena.id != id:
				engoliu.append("%s: virou %s so de pisar" % [id, cena.id])
				cena.queue_free()
				continue
			## 2. E o passo tem de ter ACONTECIDO. Sem isto, um passo recusado
			## daria "nao atravessou" de graca — a cobranca passaria medindo a
			## recusa em vez da soleira.
			if cena._unidade.cell != soleira:
				muda.append("%s/%s: o passo nem chegou na soleira" % [
					id, String(porta["para"])])
				cena.queue_free()
				continue
			## 2. A cena promete a travessia, e promete a certa.
			var t: Dictionary = cena.travessia_aqui()
			if t.is_empty() or String(t.get("para", "")) != String(porta["para"]):
				muda.append("%s/%s: a cena nao oferece a travessia" % [
					id, String(porta["para"])])
				cena.queue_free()
				continue
			## 3. E o botao leva.
			cena.atravessar()
			if cena.id != String(porta["para"]):
				nao_abriu.append("%s: o botao nao levou a %s (ficou em %s)" % [
					id, String(porta["para"]), cena.id])
			cena.queue_free()

	## Guarda contra cobranca vazia: sem soleira nenhuma as tres listas ficam
	## vazias e tudo passa sem ter medido nada.
	_ok(exercidas > 0, "ha %d soleiras no jogo para medir" % exercidas)
	_ok(engoliu.is_empty(), "pisar na soleira NAO atravessa%s" % (
		"" if engoliu.is_empty() else " — engoliram: " + ", ".join(engoliu)))
	_ok(muda.is_empty(), "e a cena diz que ha travessia ali%s" % (
		"" if muda.is_empty() else " — mudas: " + ", ".join(muda)))
	_ok(nao_abriu.is_empty(), "e o botao leva para o outro lado%s" % (
		"" if nao_abriu.is_empty() else " — " + ", ".join(nao_abriu)))


## Quantos corpos de agua longe da borda uma pintura pode produzir antes de a
## derivacao estar pintando sombra em vez de agua — contando os apagados.
## Valeclaro faz 8, os Fiordes fazem 33. Quinze fica no meio. Ver a cobranca.
const CORPOS_DE_DENTRO_DEMAIS := 15
## A FAIXA da fracao fechada, e nao so o piso: o piso barra a mascara vazia, o
## teto barra a mascara que engoliu o terreno junto com o mar — e essa passava
## no piso, na conectividade e nos corpos de dentro, porque as regioes seguem
## em celula aberta e ligadas pela estrada que sobrou.
##
## Os dois numeros sao MEDIDOS, nao redondos: Valeclaro fecha 13,3%, e os
## Fiordes derivados por cor fecham 34,0% comendo a neve. O teto de 30% fica
## entre os dois, com o dobro da folga para Valeclaro, e o caso que ele
## reprova e exatamente esse — Fiordes em DERIVADOS, verificado plantando.
## Se um dia uma pintura for arquipelago de verdade, o teto sobe DE PROPOSITO
## e com captura ao lado; nao sobe para a suite ficar verde.
const FECHA_DE_MENOS := 0.02
const FECHA_DEMAIS := 0.30

## Quanto da terra aberta tem de ser UM pedaco so. Ver a cobranca do rio.
const TERRA_INTEIRA := 0.99

## A MASCARA DO MAPA-MUNDI NAO PODE ILHAR NINGUEM.
##
## A regra de caminhada das pinturas e DERIVADA da cor (ver
## `scripts/mundo/MascaraDoMundo.gd`). Derivacao por cor acerta a olho e erra
## calada: um mar um tom mais claro, e a mascara abre o oceano; uma encosta na
## sombra, e ela fecha a estrada. O olho pega o primeiro caso na captura. O
## segundo so aparece quando alguem tenta chegar na vila e nao consegue — e ai
## o jogo ja foi entregue.
##
## Entao a cobranca e de ALCANCE, e nao de aparencia: toda regiao da pintura
## cai em celula aberta, e uma so enchente partindo da primeira chega em todas
## as outras.
##
## **A cobranca e de UM LADO so, e isto esta medido:** com a mascara esvaziada
## (nada bloqueia), ela aprova as quatro pinturas. Ela pega mascara que fecha
## DEMAIS e e cega para mascara que fecha de menos — por isso a asserção da
## fracao fechada logo abaixo, que e a outra metade. Conectividade sozinha
## aprova "nao ha regra nenhuma" como se fosse "a regra esta certa".
##
## A cobranca varre quem TEM regra, e nao uma lista escrita aqui. No dia em que
## os Fiordes ganharem derivacao, eles entram nesta cobranca sozinhos; uma lista
## aqui castigaria justamente quem consertasse.
func _teste_a_mascara_do_mundo_liga_as_regioes() -> void:
	var biomas: Array[String] = []
	for macro: Dictionary in MundoMapa.MACROBIOMAS:
		if MascaraDoMundo.tem_regra(String(macro["id"])):
			biomas.append(String(macro["id"]))

	## DESLIGADA de propósito é um estado legítimo, e tem de poder ser dito sem
	## deixar a suíte vermelha. O que NÃO pode é ficar calado: sem o motivo
	## escrito, esta é a linha que reprova. E o resto da cobrança não roda —
	## sem máscara nenhuma ela ficaria verde medindo o nada, que é o defeito que
	## ela existe para pegar nos outros.
	if biomas.is_empty():
		## E as cobrancas de caminhada abaixo do `return` nao correm: 14 delas,
		## medidas por `censo_retorno.py`. Correcto -- nao ha o que medir sem
		## pintura com regra -- mas a parcela da marca cai junto, e quem ler so
		## a vermelha vai atribuir a queda a outra coisa.
		_ok(MascaraDoMundo.DESLIGADA_PORQUE != "",
			"NENHUMA pintura tem regra de caminhada, e o motivo está escrito: \"%s\""
				% MascaraDoMundo.DESLIGADA_PORQUE)
		return

	var exercidas := 0
	var fora: Array[String] = []
	var ilhadas: Array[String] = []
	var fechado := ""
	var magro: Array[String] = []
	var gordo: Array[String] = []
	var partido: Array[String] = []
	var pintadas := 0
	var sombrio: Array[String] = []
	for bioma: String in biomas:
		var m := MascaraDoMundo.mascara(bioma)
		var L := MascaraDoMundo.LARGURA
		var A := MascaraDoMundo.ALTURA
		var f := MascaraDoMundo.fracao_fechada(bioma)
		fechado += " %s=%.1f%%" % [bioma, f * 100.0]

		## AS GUARDAS DA DERIVAÇÃO PULAM A CAMADA PINTADA, e isso estava escrito
		## no contrato antes de a camada existir.
		##
		## Piso, teto, terra inteira e corpos de dentro foram escritos para pegar
		## **a cor errando**: máscara vazia, máscara que engoliu o terreno, rio
		## que fechou e partiu o mapa, sombra confundida com água. Numa camada
		## feita à mão as quatro medem outra coisa — e REPROVAM o desenho certo:
		## o cânion do Âmbar parte a terra de propósito (97,4% no maior pedaço) e
		## os fossos do Véu Rubro são 44 corpos de dentro, que é o mapa dele.
		##
		## O que NÃO pula, e vale para as quatro: **região em célula fechada** e
		## **conectividade a pé**. Essas duas são sobre o jogador chegar aonde
		## precisa, e valem para qualquer máscara, venha de onde vier.
		var pintada := MascaraDoMundo.tem_camada(bioma)
		if pintada:
			pintadas += 1
		if not pintada and f < FECHA_DE_MENOS:
			magro.append("%s (%.2f%%)" % [bioma, f * 100.0])
		if not pintada and f > FECHA_DEMAIS:
			gordo.append("%s (%.1f%%)" % [bioma, f * 100.0])
		var inteiro := _maior_pedaco_aberto(m, L, A)
		if not pintada and inteiro < TERRA_INTEIRA:
			partido.append("%s (maior pedaco tem %.1f%% da terra)" % [bioma, inteiro * 100.0])
		## O numero CRU: o que sobrou mais o que foi apagado por ser sombra.
		## Contar so o que sobrou mede a limpeza, e nao a derivacao.
		var crus := MascaraDoMundo.corpos_de_dentro(bioma).size() \
				+ MascaraDoMundo.sombras_apagadas(bioma)
		if not pintada and crus > CORPOS_DE_DENTRO_DEMAIS:
			sombrio.append("%s (%d corpos)" % [bioma, crus])

		var ids := MundoMapa.regioes_do_bioma(bioma)
		exercidas += ids.size()
		var alvo := {}
		var raiz := -1
		for id: String in ids:
			var pos: Vector2 = MundoMapa.REGIOES[id]["pos"]
			var cx := clampi(int(pos.x * L), 0, L - 1)
			var cy := clampi(int(pos.y * A), 0, A - 1)
			var i := cy * L + cx
			alvo[id] = i
			if m[i] == 0:
				fora.append(id)
			elif raiz < 0:
				raiz = i

		## Enchente de quatro vizinhos a partir da primeira regiao aberta.
		var visto := {}
		if raiz >= 0:
			var fila: Array[int] = [raiz]
			visto[raiz] = true
			while not fila.is_empty():
				var c: int = fila.pop_back()
				var cx2 := c % L
				var cy2 := c / L
				for d: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0),
						Vector2i(0, 1), Vector2i(0, -1)]:
					var nx := cx2 + d.x
					var ny := cy2 + d.y
					if nx < 0 or nx >= L or ny < 0 or ny >= A:
						continue
					var ni := ny * L + nx
					if m[ni] == 1 and not visto.has(ni):
						visto[ni] = true
						fila.append(ni)
		for id: String in ids:
			if m[int(alvo[id])] == 1 and not visto.has(int(alvo[id])):
				ilhadas.append(id)

	## A ASSERCAO QUE NOMEIA O DEFEITO VEM ANTES DAS GUARDAS. Com a mascara
	## errada, quem le o vermelho tem de ler "a vila caiu no mar", e nao "a
	## cobranca exercitou poucas regioes".
	_ok(fora.is_empty(), "nenhuma regiao cai em celula fechada pela mascara (%s)"
		% [fora if not fora.is_empty() else "nenhuma"])
	_ok(ilhadas.is_empty(), "da primeira regiao se alcanca todas as outras a pe (%s)"
		% [ilhadas if not ilhadas.is_empty() else "nenhuma ilhada"])

	## QUANTAS SÃO PINTADAS, e isto não é estatística: é a cobrança de que a
	## camada está LIGADA. Se alguém mover os arquivos, renomear o sufixo ou
	## quebrar a leitura, este número cai e o jogo volta a derivar por cor sem
	## ninguém notar — que é exatamente como o quinteto fixo de bichos
	## sobreviveu meses. Zero aqui com arquivo no disco é defeito.
	_ok(pintadas == 4,
		"as quatro pinturas têm camada de caminhada LIDA do arquivo (%d de 4)" % pintadas)

	## E A CAMADA TEM TERRENO, não só estrada e mar.
	##
	## Esta cobrança nasceu de um defeito que passou verde: o tom do terreno
	## era gravado em 127 e o corte é 128, então as quatro camadas voltavam do
	## leitor com o terreno inteiro FECHADO (fechado + estrada = 100,0%). Nada
	## reprovava — a regra da estrada barra o cinza de qualquer jeito, logo
	## andar não mudava, e as guardas da derivação pulam camada pintada. Quem
	## pegou foi a captura, olhada.
	##
	## O CRITÉRIO NÃO PODE DEPENDER DO QUE O DEFEITO APAGA. A primeira versão
	## desta cobrança media "terreno aberto fora da estrada" e pulava o bioma
	## quando `tem_estrada()` era falso — e numa camada degenerada `tem_estrada`
	## é falso POR CONSTRUÇÃO, porque não existe célula aberta fora da estrada.
	## Plantado o defeito, a cobrança pulou os quatro e passou verde: `continue`
	## numa cobrança é caso não contado.
	##
	## O que se cobra é o TETO DO FECHADO, que não desaparece com o defeito:
	## camada sadia fecha 9,8 a 19,6% do mapa, e a degenerada fechava 94%. O
	## teto em 50% tem os quatro casos bem abaixo e é guarda, não medida — e
	## vale igual para camada de dois tons, que fecha o mesmo tanto.
	var fecha_demais: Array[String] = []
	for bioma: String in biomas:
		if not MascaraDoMundo.tem_camada(bioma):
			continue
		var fracao := MascaraDoMundo.fracao_de(MascaraDoMundo.mascara(bioma))
		if fracao > 0.50:
			fecha_demais.append("%s fecha %.1f%%" % [bioma, 100.0 * fracao])
	_ok(fecha_demais.is_empty(),
		"e nenhuma camada fecha mais da metade do mapa (%s)"
		% [fecha_demais if not fecha_demais.is_empty() else "a maior fecha menos de 50%"])

	## E A CAMADA DISTINGUE ESTRADA DE TERRENO nos quatro. Sem isto
	## `na_estrada()` devolve verdadeiro em tudo — é a compatibilidade com o
	## arquivo de dois tons — e a regra que o cliente pediu em 25/10/2026 fica
	## ligada sem barrar nada, em silêncio.
	var pisos := 0
	for bioma: String in biomas:
		if MascaraDoMundo.tem_estrada(bioma):
			pisos += 1
	_ok(pisos == 4,
		"e as quatro distinguem estrada de terreno (%d de 4)" % pisos)

	## E A CONECTIVIDADE A PÉ, que é o PORTÃO do mundo andado.
	##
	## Era "pela estrada" por um dia — enquanto fora dela barrava. Mudou com a
	## regra em 27/10/2026: quem fecha é o TERRENO, logo a pergunta certa volta
	## a ser se da casa de uma região se alcançam as casas de TODAS as outras do
	## bioma, alagando o andável por quatro vizinhos.
	##
	## POR QUE O PORTÃO É ESTE, E NÃO "QUANTOS TRECHOS O JOGADOR ATRAVESSA".
	## Medido em 26/10/2026: dos trechos que o andarilho burro não atravessou,
	## **23 de 23 TINHAM caminho e 0 não tinham**. Contar quantos ele atravessa
	## mede a burrice do instrumento, e portão que mede o instrumento **sobe
	## sozinho** quando alguém melhora o instrumento, sem o mundo ter mudado.
	## Aqui se mede o mundo.
	var ilhadas_a_pe: Array[String] = []
	for bioma: String in biomas:
		var ids := MundoMapa.regioes_do_bioma(bioma)
		if ids.size() <= 1:
			continue
		var casa: Vector2 = MundoMapa.REGIOES[ids[0]]["pos"]
		for k in range(1, ids.size()):
			if not _alcanca_a_pe(bioma, casa, MundoMapa.REGIOES[ids[k]]["pos"]):
				ilhadas_a_pe.append("%s/%s" % [bioma, ids[k]])
	_ok(ilhadas_a_pe.is_empty(),
		"e da casa de uma região se alcançam todas as outras A PÉ (%s)"
			% [ilhadas_a_pe if not ilhadas_a_pe.is_empty() else "todas ligadas"])

	## A OUTRA METADE: mascara que nao fecha nada passa no alcance sem ter
	## medido nada. Dois por cento e baixo de proposito — Valeclaro fecha quinze
	## —, porque o que esta sendo barrado aqui e a mascara VAZIA, e nao uma
	## pintura com pouca agua.
	_ok(magro.is_empty(), "a mascara de cada pintura fecha o bastante para ter medido algo (%s)"
		% [magro if not magro.is_empty() else "todas acima de 2%"])

	## O TETO, o outro lado do mesmo erro: o piso aprova mascara vazia, e sem
	## teto a mascara que fecha o terreno tambem passa — as regioes continuam
	## em celula aberta e ligadas pela estrada que sobrou, e o heroi nao anda
	## mais em lugar nenhum.
	##
	## O teto e guarda da DERIVACAO, e nao da mascara. Camada pintada a mao nao
	## se mede por aqui: se a intencao de quem pintou e a verdade, arquipelago
	## fechado em 45% esta certo e o teto estaria errado em recusa-lo. Quando a
	## camada existir, este laco pula quem veio de arquivo.
	_ok(gordo.is_empty(), "nenhuma mascara DERIVADA fecha o terreno junto com o mar (%s)"
		% [gordo if not gordo.is_empty() else "todas abaixo de 30%"])

	## E o caso que faz o teto valer alguma coisa, numa pintura FABRICADA aqui.
	##
	## A primeira versao desta cobranca usava os Fiordes derivados por cor, que
	## a regua mede em 34% — e nao reprovou nada: 34% e a conta so do corte de
	## cor, e a mascara que o teste le ja passou pelas duas faxinas e fecha
	## 23,0%. Numero da coluna errada. Fosse ele 31%, a cobranca nasceria
	## verde por acidente e eu teria escrito "verificado plantando" do mesmo
	## jeito.
	##
	## E mesmo que reprovasse, era caso marcado para morrer: no dia em que os
	## Fiordes ganharem camada pintada a derivacao para de rodar neles e o teto
	## fica com zero casos, verde e sem dono. Por isso a pintura e fabricada —
	## ela nao depende de bioma nenhum estar errado, e sobrevive ao conserto.
	var repintada := Image.create(
		MascaraDoMundo.LARGURA * 8, MascaraDoMundo.ALTURA * 8,
		false, Image.FORMAT_RGBA8)
	var alt := repintada.get_height()
	var larg := repintada.get_width()
	var corte := int(alt * 0.55)
	## Terra clara em cima; embaixo, o mesmo terreno repintado mais escuro — e
	## com um fio de azul, que e tudo que o corte de brilho precisa para
	## confundir montanha com mar.
	repintada.fill_rect(Rect2i(0, 0, larg, corte), Color8(170, 160, 120))
	repintada.fill_rect(Rect2i(0, corte, larg, alt - corte), Color8(60, 80, 110))
	var f_repintada := MascaraDoMundo.fracao_de(MascaraDoMundo.derivar(repintada))
	## A RESSALVA DO RIO, que ate hoje era so prosa no `BRILHO_MAXIMO`: "o rio
	## de Valeclaro e vadeavel". Prosa que promete comportamento e prosa que
	## ninguem confere, entao aqui esta a conta que ela significa — a terra
	## aberta e UM pedaco so, e nao dois com o rio no meio.
	##
	## Nao e a mesma coisa que a conectividade das regioes: aquela olha treze
	## sementes, e um pedaco de terra sem regiao nenhuma pode estar ilhado sem
	## ela notar. Esta olha a terra inteira.
	##
	## A TOLERANCIA, que nao e zero e nao e redonda por acaso: hoje, no corte
	## limpo, 118 celulas de 24435 ficam SOLTAS em 24 pedacos (o maior tem 40).
	## Olhadas uma a uma: 47 tem azul dominante e as outras 71 nao tem cor
	## dominante nenhuma — e espuma branca. Sao a arrebentacao, a queda-d'agua
	## e o raso claro da costa, exatamente o que a ressalva do `BRILHO_MAXIMO`
	## diz que fica de fora da mascara. Duas foram conferidas na pintura: uma
	## laje no meio do lago e um raso turquesa encostado na praia. Nenhuma
	## regiao mora nelas, e todas estao cercadas de agua, entao o jogador nunca
	## pisa la. Nao sao terra que ele deveria alcancar: sao a ressalva, visivel.
	##
	## Por isso 99%, e nao 100%: o piso fica abaixo dos 99,4% de hoje e bem
	## acima dos 94,5% do rio fechado. Se um dia subir para 100%, o que vai
	## estar sendo cobrado e a espuma, e nao o rio.
	##
	## RESIDUO DECLARADO: terra num pedaco so e condicao NECESSARIA do rio
	## vadeavel, e nao suficiente — valeria tambem se o rio fechasse e houvesse
	## volta por fora. Matar o residuo pede atravessar o rio ponto a ponto, e
	## isso pede uma coordenada escolhida a dedo na pintura, que e o erro que a
	## propria ressalva conta ter cometido duas vezes num dia. Fica declarado.
	##
	## Os numeros: Valeclaro entrega 99,4% num pedaco so. Medindo com o corte
	## de brilho puxado para pegar a agua clara — 170, 190 e 210 —, o rio fecha
	## e o sudoeste se solta: o maior pedaco cai para 94,3%, 94,5% e 94,7%, e
	## aparece um pedaco de ~1000 celulas em torno de (0,17 0,88). Ou seja, a
	## ressalva nao e so uma opiniao sobre molhar o pe: puxar o limiar ILHA o
	## canto sudoeste do mapa. Verificado plantando os tres cortes.
	_ok(partido.is_empty(), "a terra aberta de cada pintura e um pedaco so, e o rio se vadeia (%s)"
		% [partido if not partido.is_empty() else "todas acima de 99%"])

	## A mesma comparacao do laco, de proposito: o que esta sendo provado aqui e
	## que a derivacao CONSEGUE passar do teto, e que o teto esta embaixo dessa
	## falha e nao em cima dela. Sem esta linha, o teto nao tem um caso sequer.
	_ok(f_repintada > FECHA_DEMAIS,
		"a pintura escurecida de proposito fecha acima do teto (%.1f%% contra %.0f%%)"
			% [f_repintada * 100.0, FECHA_DEMAIS * 100.0])

	## A TERCEIRA REGUA, e a que separou Valeclaro dos Fiordes quando as outras
	## duas nao separaram: corpo de agua longe da borda e lago (um, grande) ou
	## sombra (muitos, pequenos). Valeclaro tem 1, o lago do nordeste; os
	## Fiordes tinham 33, e passavam em conectividade e em fracao fechada.
	##
	## O numero e o CRU — o que sobrou mais o que o corte de tamanho apagou.
	## Contando so o que sobra, esta cobranca aprova os Fiordes: o corte ja tinha
	## limpado as 33 manchas antes de ela olhar, e ela media a limpeza em vez da
	## derivacao. Descoberto plantando, nao lendo.
	_ok(sombrio.is_empty(), "nenhuma pintura tem agua demais longe da borda, que e sombra (%s)"
		% [sombrio if not sombrio.is_empty() else "nenhuma"])

	_ok(biomas.size() >= 1 and exercidas >= 7,
		"exercidas %d pintura(s) com regra e %d regioes; fechado:%s"
			% [biomas.size(), exercidas, fechado])

	## E AGORA O CAMINHO QUE O JOGADOR USA.
	##
	## Tudo acima mede a MASCARA. O defeito que o cliente relatou em 30/09 nao
	## mora na mascara: mora em `andar()`, que ate hoje somava o passo e so
	## aparava na borda da pintura. Cobranca que le a mascara e verde com
	## `andar()` ignorando ela inteira — e foi exatamente assim que a regra de
	## 30/09 foi escrita no `MapaMundo` da demo e nunca chegou na tela do jogo.
	var tela := MundoScreen.new()
	add_child(tela)
	tela.abrir(ProgressoMundo.inicial())
	tela.heroi = MundoMapa.REGIOES["porto_das_velas"]["pos"]
	## Oeste a partir do porto e mar aberto, e muito mar: 240 quadros levariam
	## o grupo para fora da ilha.
	for i in 240:
		tela.andar(Vector2.LEFT, 1.0 / 60.0)
	var parou := tela.heroi
	_ok(MascaraDoMundo.caminhavel("valeclaro", parou),
		"andando para o mar o grupo para em chao firme, em (%.3f, %.3f)"
			% [parou.x, parou.y])

	## O GEMEO. Sem ele, um `andar()` que nao anda NUNCA passa em nenhum dos
	## dois, e a cobranca de cima viraria "o boneco esta parado", que e verde
	## pelo motivo errado.
	## O gêmeo mira o destino, que é o que o jogador faz desde 27/10/2026.
	var antes: Vector2 = MundoMapa.REGIOES["porto_das_velas"]["pos"]
	tela.heroi = antes
	var longe: Vector2 = MundoMapa.REGIOES["campina_do_sol"]["pos"]
	_andar_mirando(tela, longe, 1200)
	_ok(tela.heroi.distance_to(antes) > 0.05,
		"e mirando o destino ele anda mesmo ((%.3f, %.3f) -> (%.3f, %.3f))"
			% [antes.x, antes.y, tela.heroi.x, tela.heroi.y])
	tela.queue_free()


## TODO SIMBOLO DA LISTA DE TRILHA APARECE NO MAPA.
##
## `SIMBOLOS_DE_TRILHA` dizia `["1", "2", "3"]` e o `MAPA` nunca teve um "3" —
## 73 uns, 32 dois, zero tres em 864 celulas. A legenda do cabecalho do arquivo
## Que fatia da terra ABERTA cabe no maior pedaco contiguo (vizinhanca de 4).
##
## Um, se a terra e inteira; menos, se alguma agua cortou o mapa em dois.
func _maior_pedaco_aberto(m: PackedByteArray, L: int, A: int) -> float:
	var visto := {}
	var maior := 0
	var abertas := 0
	for i in m.size():
		if m[i] == 0 or visto.has(i):
			continue
		var n := 0
		var fila: Array[int] = [i]
		visto[i] = true
		while not fila.is_empty():
			var c: int = fila.pop_back()
			n += 1
			var cx := c % L
			var cy := c / L
			for d: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
				var nx := cx + d.x
				var ny := cy + d.y
				if nx < 0 or ny < 0 or nx >= L or ny >= A:
					continue
				var j := ny * L + nx
				if m[j] == 1 and not visto.has(j):
					visto[j] = true
					fila.append(j)
		abertas += n
		maior = maxi(maior, n)
	return 0.0 if abertas == 0 else float(maior) / float(abertas)


## O DESCANSO PAGO DA ESTALAGEM (cliente, 10/10/2026, decisao 5).
##
## O acampamento deixou de curar e o descanso virou servico de vila, cobrado
## pelo TAMANHO DO BURACO: `Descanso.preco()` e
## `Economia.AURES_POR_HEROI` x soma((falta_vida + falta_anima) / 2).
##
## Quatro cobrancas, e nao uma, porque sao quatro consertos independentes:
## a conta do preco, o grupo intacto que nao paga nada, o pagamento cheio que
## limpa tudo, e o PARCIAL — que e o que substitui a porta trancada de "sem
## dinheiro" e e por isso o que mais importa aqui.
##
## Os numeros sao calculados da regra, e nao copiados do resultado: dois herois
## com buracos DIFERENTES, porque uma formula errada que acerta um caso (cobrar
## por heroi em vez de por buraco acerta quem esta zerado) erra o outro.
func _teste_a_estalagem_cobra_pelo_buraco() -> void:
	var p := ProgressoMundo.inicial()
	p.moedas = 1000

	## Nada a pagar, e e o grupo INTACTO: zero aqui nao e "de graca", e sim
	## "nao ha o que comprar".
	_ok(Descanso.preco(p) == 0 and Descanso.descansar(p) == 0,
		"grupo inteiro nao paga nada na estalagem (%d aures)" % Descanso.preco(p))
	_ok(p.moedas == 1000, "e a bolsa nao foi tocada (%d)" % p.moedas)

	## Dois buracos diferentes: um herói no chao das duas barras (1,0 herói) e
	## outro com meia vida e a anima cheia (0,25 herói). Soma 1,25.
	p.desgaste["Lu"] = {"hp": 0.0, "mp": 0.0}
	p.desgaste["Bill"] = {"hp": 0.5, "mp": 1.0}
	var esperado := ceili(1.25 * Economia.AURES_POR_HEROI)
	_ok(absf(Descanso.falta(p) - 1.25) < 0.001,
		"a falta do grupo e 1,25 heroi inteiro (deu %.3f)" % Descanso.falta(p))
	_ok(Descanso.preco(p) == esperado,
		"e a noite custa %d aures, que e %d por heroi (deu %d)" % [
			esperado, Economia.AURES_POR_HEROI, Descanso.preco(p)])

	## PAGAMENTO CHEIO: limpa o desgaste e cobra EXATAMENTE o preco. Conferir so
	## "ficou cheio" deixaria passar uma estalagem que nao cobra.
	var antes := p.moedas
	var gasto := Descanso.descansar(p)
	_ok(gasto == esperado and p.moedas == antes - esperado,
		"pagando inteiro, saem %d aures da bolsa (gasto %d, bolsa %d de %d)" % [
			esperado, gasto, p.moedas, antes])
	_ok(p.desgaste.is_empty(),
		"e o desgaste some em vez de virar {hp: 1, mp: 1} (%s)" % [p.desgaste])

	## PARCIAL: a bolsa paga METADE do preco, entao cada buraco fecha metade.
	## Esta e a cobranca que substitui a recusa — sem dinheiro ninguem fica
	## preso, compra-se o que cabe.
	p.desgaste["Lu"] = {"hp": 0.0, "mp": 0.0}
	p.desgaste["Bill"] = {"hp": 0.5, "mp": 1.0}
	var cheio := Descanso.preco(p)
	p.moedas = cheio / 2
	var pago := Descanso.descansar(p)
	var lu := p.desgaste_de("Lu")
	var bill := p.desgaste_de("Bill")
	_ok(absf(float(lu.get("hp", -1.0)) - 0.5) < 0.02
			and absf(float(lu.get("mp", -1.0)) - 0.5) < 0.02,
		"pagando metade, quem estava no chao sobe para metade (%s)" % [lu])
	_ok(absf(float(bill.get("hp", -1.0)) - 0.75) < 0.02,
		"e quem estava em 0,5 sobe para 0,75 — a MESMA fracao do buraco (%s)" % [bill])
	_ok(absf(float(bill.get("mp", -1.0)) - 1.0) < 0.001,
		"e a barra que ja estava cheia nao passa de cheia (%s)" % [bill])
	_ok(pago <= cheio / 2 and p.moedas >= 0,
		"e o parcial nao cobra mais do que ha na bolsa (pagou %d de %d)" % [pago, cheio / 2])

	## BOLSA VAZIA: nao e recusa com mensagem, e simplesmente nada acontece —
	## e o grupo continua jogavel pelo piso da propria regra do desgaste.
	p.moedas = 0
	var antes_do_nada := p.desgaste.duplicate(true)
	_ok(Descanso.descansar(p) == 0 and p.desgaste == antes_do_nada,
		"sem nenhum aure a estalagem nao cobra nem devolve nada")


## ACOPLAMENTO DECLARADO, para o próximo pré-registro nascer certo: esta
## cobrança e a de "toda região tem de onde tirar bicho" leem o MESMO
## dicionário por lados opostos. Mexer na derivação move as duas ao mesmo
## tempo — com a derivação vazia, o bestiário inteiro vira órfão e este número
## sobe para 42; com a faixa ignorada, ele cai a zero. Verificado plantando os
## dois casos em 10/10/2026, e nos dois eu tinha previsto uma reprovada a
## menos do que veio.
##
## Quantas fichas do bestiário ficam ABAIXO da primeira faixa do jogo.
##
## Não é alvo: é o número de hoje, preso para que mudar o povoamento seja uma
## decisão e não um efeito colateral. Se alguém povoar o trecho 0 com elas, ou
## subir o nível delas, esta linha reprova e a pessoa escreve o novo número.
const FICHAS_SEM_LUGAR := 6


## A FONTE DE ENCONTRO POR REGIÃO (cliente, 10/10/2026, pedido E).
##
## Antes disto, fora das cinco masmorras, TODA batalha do jogo era contra o
## mesmo quinteto escrito no código da cena. A faixa de nível por região
## existia desde 06/10 e nada a ligava à batalha.
##
## Esta cobrança é a INVERSA da que já existe: a antiga pergunta "o que está
## colocado cabe na faixa?"; esta pergunta "a faixa produz alguém?". Uma
## aprova o mundo vazio, a outra aprova o mundo errado — e só as duas juntas
## dizem que o lugar tem gente e que a gente certa.
## O DEGRAU DE CUSTO ZERO (cliente, 12/10/2026): cinco cobranças, e a quinta é a
## que impede o desenho de dar errado do jeito mais provável.
##
## As quatro primeiras são o contrato — um degrau por herói, de graça, que faz
## algo que o soco não faz, e que não cura. A quinta é a INVARIANTE:
##
##     a recarga do degrau é sempre MAIOR que a da habilidade paga de onde ele
##     veio, e nunca menor que o piso.
##
## Ela existe porque cortar o poder pela metade não corta a condição: o degrau do
## Mirim tem 25% do dano e **100% da cegueira**, em área. Sem a invariante, a
## versão de graça seria tão frequente quanto a paga e passaria a ser a ação
## dominante justamente de quem vive do efeito e não do dano. Pagar tem de
## comprar FREQUÊNCIA.
##
## Nada aqui compara contra número escrito à mão: os valores saem da mesma conta
## que o jogo usa, e o que se cobra é que a conta foi APLICADA.
func _teste_o_degrau_nao_domina_nem_cura() -> void:
	print("\n[o degrau de custo zero]")
	var sem: Array[String] = []
	var pago: Array[String] = []
	var igual_ao_soco: Array[String] = []
	var curam: Array[String] = []
	var rapidos: Array[String] = []
	var fracos: Array[String] = []
	for quem: String in NodeCatalog.DEGRAU:
		var d := NodeCatalog.degrau_de(quem)
		if d.is_empty():
			sem.append(quem)
			continue
		var ref := NodeCatalog.referencia_do_degrau(quem)
		if float(d.get("custo_mp", -1.0)) != 0.0:
			pago.append("%s (%.0f)" % [quem, float(d["custo_mp"])])
		if NodeCatalog.difere_do_soco(d).is_empty():
			igual_ao_soco.append(quem)
		if String(d.get("tipo", "")) == "cura":
			curam.append(quem)
		if int(d.get("recarga", 0)) <= int(ref.get("recarga", 0)) \
				or int(d.get("recarga", 0)) < NodeCatalog.DEGRAU_RECARGA_MINIMA:
			rapidos.append("%s (degrau %d, paga %d)" % [
				quem, int(d.get("recarga", 0)), int(ref.get("recarga", 0))])
		## O poder tem de ser o corte da referência, e não um número solto: é o
		## que faz a régua ser a fonte em vez de um valor paralelo que envelhece.
		var esperado := snappedf(float(ref.get("poder", 0.0)) * NodeCatalog.DEGRAU_FRACAO, 0.01)
		if absf(float(d.get("poder", -1.0)) - esperado) > 0.001:
			fracos.append("%s (%.2f, esperado %.2f)" % [quem, float(d.get("poder", -1.0)), esperado])

	_ok(sem.is_empty(), "os %d heróis têm degrau montado (%s)"
		% [NodeCatalog.DEGRAU.size(), sem if not sem.is_empty() else "nenhum sem"])
	_ok(pago.is_empty(), "e nenhum degrau cobra ânima (%s)"
		% [pago if not pago.is_empty() else "todos de graça"])
	_ok(igual_ao_soco.is_empty(),
		"e cada um faz algo que o ataque básico não faz — alcance, elemento, área ou condição (%s)"
			% [igual_ao_soco if not igual_ao_soco.is_empty() else "todos diferem"])
	_ok(curam.is_empty(), "e nenhum CURA, que apagaria o desgaste de vida (%s)"
		% [curam if not curam.is_empty() else "nenhum cura"])
	_ok(rapidos.is_empty(),
		"e todo degrau é mais raro que a habilidade paga de onde veio — pagar compra frequência (%s)"
			% [rapidos if not rapidos.is_empty() else "todos mais lentos"])
	_ok(fracos.is_empty(), "e o poder de cada um é o corte da própria referência (%s)"
		% [fracos if not fracos.is_empty() else "todos derivados"])


func _teste_toda_regiao_tem_de_onde_tirar_bicho() -> void:
	var regioes := Povoamento.regioes()
	_ok(regioes.size() >= 20, "o jogo declara faixa para %d regiões" % regioes.size())

	var vazias: Array[String] = []
	var fora: Array[String] = []
	var derivadas := 0
	## Ficha da lista derivada sem dados: ver a nota no laco abaixo.
	var derivadas_sem_dados: Array[String] = []
	for r: String in regioes:
		var lista := Povoamento.lista_de(r)
		if lista.is_empty():
			vazias.append(r)
			continue
		if Povoamento.tem_mao(r):
			continue
		derivadas += 1
		## Na lista DERIVADA ninguém pode estar fora da faixa: ela sai da
		## faixa. Se isto reprovar, a derivação deixou de ser derivação.
		for id: String in lista:
			var ed := Povoamento.dados(id)
			if ed == null:
				## DESISTENCIA EM CURTO-CIRCUITO, consertada em 06/11/2026.
				## A linha era `if ed != null and not cabe(...)`, e ficha nula
				## nao era conferida NEM registrada: o `and` pulava o caso e a
				## cobranca de baixo ficava verde sobre uma populacao menor.
				## O meu censo das desistencias varreu os 57 `continue` do
				## arquivo e NAO PODIA achar esta, porque aqui a desistencia
				## mora num operador booleano. Achei por acidente, quando a
				## guarda do meu script de injecao recusou uma ancora que
				## aparecia duas vezes -- e a segunda era esta.
				## LICAO: censo por PALAVRA-CHAVE acha uma sintaxe, nao uma
				## classe de defeito. A classe aqui e 'o caso sai da conta sem
				## registro', e ela se escreve de varias formas.
				derivadas_sem_dados.append("%s em %s" % [id, r])
			elif not Escalonamento.cabe(ed, r):
				fora.append("%s em %s (nv %d)" % [id, r, ed.level])

	_ok(vazias.is_empty(), "toda região tem de onde tirar bicho (%s)"
		% [vazias if not vazias.is_empty() else "nenhuma vazia"])
	_ok(derivadas >= 15, "e %d delas derivam da faixa, em vez de lista à mão" % derivadas)
	_ok(derivadas_sem_dados.is_empty(),
		"toda ficha da lista derivada tem dados%s" % (
			"" if derivadas_sem_dados.is_empty()
			else " — sem dados: " + ", ".join(derivadas_sem_dados)))
	_ok(fora.is_empty(), "nenhuma ficha da lista derivada está fora da faixa da região (%s)"
		% [fora if not fora.is_empty() else "nenhuma"])

	## A MÃO MANDA: masmorra com lista escrita não é substituída pela derivada.
	## Sem esta linha, uma derivação "mais completa" engoliria a colocação do
	## projeto sem ninguém notar — as escoltas, as células e as rondas junto.
	var mao := 0
	for r: String in regioes:
		if not Povoamento.tem_mao(r):
			continue
		mao += 1
		var lista := Povoamento.lista_de(r)
		var colocados := {}
		for e: Variant in Vilas.bichos(r):
			for id: String in Escalonamento.lista_de_combate(e as Dictionary):
				colocados[id] = true
		## Compara os IDS, e não o tamanho: a lista derivada desta masmorra tem
		## quase o mesmo número de fichas que a colocada, então contar deixaria
		## a cobrança passar com a derivada no lugar da mão.
		var difere: Array[String] = []
		for id: String in lista:
			if not colocados.has(id):
				difere.append(id)
		for id2: Variant in colocados.keys():
			if not lista.has(String(id2)):
				difere.append(String(id2))
		_ok(difere.is_empty(), "%s usa exatamente a lista à mão (%d fichas%s)" % [
			r, colocados.size(), "" if difere.is_empty() else "; diferem: %s" % [difere]])
	_ok(mao == 5, "as cinco masmorras continuam mandando na própria colocação (%d)" % mao)

	## O QUE SOBRA, e por quê. Chefe fora é regra; ficha abaixo de toda faixa
	## é defeito de conteúdo, e o número fica preso para não crescer calado.
	## OS ENCONTROS COLOCADOS À MÃO, que são a SEGUNDA fonte de bicho no jogo.
	## Sem varrer esta também, "ficha órfã" conta errado — e contou: uma
	## varredura só de `Vilas` deu 54 órfãs onde são 18, porque ignorava a lista
	## derivada. Afirmar ausência pede varrer TODAS as fontes.
	var colocado_a_mao := {}
	for lugar3: String in Vilas.VILAS:
		for b3: Variant in Vilas.bichos(lugar3):
			var d3 := b3 as Dictionary
			for id3: String in Escalonamento.lista_de_combate(d3):
				colocado_a_mao[id3] = true
			if String(d3.get("bicho", "")) != "":
				colocado_a_mao[String(d3["bicho"])] = true

	var chefes := 0
	var sem_lugar: Array[String] = []
	var chefes_em_lugar_nenhum: Array[String] = []
	## Ficha orfa sem dados saia da conta calada, e `chefes` e o DENOMINADOR
	## da mensagem abaixo: subcontar o denominador melhora o placar sem
	## melhorar nada. Contado desde 06/11/2026.
	var sem_dados: Array[String] = []
	for id: String in Povoamento.orfas():
		var ed := Povoamento.dados(id)
		if ed == null:
			sem_dados.append(id)
			continue
		if Bestiario.papel_de(ed) in [Bestiario.CHEFE, Bestiario.MINI_CHEFE]:
			chefes += 1
			if not colocado_a_mao.has(id):
				chefes_em_lugar_nenhum.append("%s (nv %d)" % [id, ed.level])
		else:
			sem_lugar.append("%s (nv %d)" % [id, ed.level])

	## DÍVIDA DE CONTEÚDO MEDIDA — e esta linha era um VERDE QUE AFIRMAVA O
	## FALSO até 27/10/2026.
	##
	## Ela dizia "chefe e mini-chefe ficam fora da lista derivada, POR REGRA" e
	## contava 12. A regra existe porque chefe sai da lista derivada **por ser
	## colocado à mão**. Medido: dos 12, **zero** estavam colocados à mão. A
	## cláusula de isenção cobria doze casos e justificava nenhum — a mesma
	## forma da isenção do `Escalonamento.cabe()`, que desligava a régua de
	## faixa inteira: **a frase ao lado do número diz por que está tudo bem, e
	## ninguém conferiu se a frase vale.**
	##
	## Verde mentiroso é pior que vermelha honesta, porque vermelha alguém lê e
	## verde ninguém abre.
	##
	## SEM LISTA DE EXCEÇÃO, de propósito: congelar os doze nomes seria a
	## isenção voltando com outro nome. A vermelha ENCOLHE sozinha conforme cada
	## um for colocado, e a linha imprime quantos faltam.
	##
	## DATA DE MORTE: no dia em que der zero, esta cobrança se APAGA. Ela não
	## fica verde por inércia — cobrança que passou a comparar nada com nada
	## parece guarda e não é.
	## A AFIRMAÇÃO É VERDADEIRA NOS DOIS ESTADOS; classe, diagnóstico e nomes
	## moram no SUFIXO que só existe quando reprova.
	##
	## A primeira versão desta linha começava com "DÍVIDA DE CONTEÚDO MEDIDA:"
	## dentro da própria afirmação — e `_ok` imprime a mensagem nos DOIS estados.
	## No dia em que os doze forem colocados, ela sairia VERDE anunciando uma
	## dívida que acabou de ser paga, e mentiria justamente no estado em que
	## ninguém lê com atenção. É nome da regra não é a regra, dentro da própria
	## ferramenta que existe para pegar isso.
	_ok(chefes_em_lugar_nenhum.is_empty(),
		"todo chefe fora da lista derivada está colocado à mão (%d de %d)%s"
		% [chefes - chefes_em_lugar_nenhum.size(), chefes,
			"" if chefes_em_lugar_nenhum.is_empty()
			else " — DÍVIDA DE CONTEÚDO MEDIDA, %d em lugar nenhum: %s" % [
				chefes_em_lugar_nenhum.size(), chefes_em_lugar_nenhum]])
	_ok(sem_lugar.size() == FICHAS_SEM_LUGAR,
		"%d fichas estão abaixo da primeira faixa do jogo e não aparecem em lugar nenhum: %s"
			% [sem_lugar.size(), sem_lugar])
	_ok(sem_dados.is_empty(), "toda ficha orfa tem dados%s" % (
		"" if sem_dados.is_empty() else " — sem dados: " + ", ".join(sem_dados)))


## dizia duas, a constante dizia tres, e as duas conviveram porque a diferenca
## nao mudava resultado nenhum.
##
## E uma cobranca de CONCORDANCIA, e nao de valor: ela nao fixa quantos simbolos
## existem, so exige que cada um esteja sendo usado. Simbolo novo no mapa passa;
## simbolo novo so na constante reprova, que e a direcao certa.
func _teste_todo_simbolo_de_trilha_existe_no_mapa() -> void:
	var mapa := "".join(MapaMundo.MAPA)
	var mortos: Array[String] = []
	var contagem := ""
	for s: String in MapaMundo.SIMBOLOS_DE_TRILHA:
		var n := mapa.count(s)
		contagem += " %s=%d" % [s, n]
		if n == 0:
			mortos.append(s)
	_ok(mortos.is_empty(), "nenhum simbolo de trilha morto na constante (%s)"
		% [mortos if not mortos.is_empty() else "nenhum"])
	_ok(MapaMundo.SIMBOLOS_DE_TRILHA.size() >= 2 and mapa.length() == 864,
		"exercidos %d simbolos contra as 864 celulas do mapa;%s"
			% [MapaMundo.SIMBOLOS_DE_TRILHA.size(), contagem])


func _teste_todo_papel_escrito_existe() -> void:
	print("\n[todo papel escrito na ficha existe de verdade]")
	## ESTA COBRANÇA NÃO TAPA UM BURACO: ela troca uma guarda INDIRETA de alcance
	## desconhecido por uma DIRETA de alcance medido. Quem ler isto daqui a seis
	## meses precisa dos números abaixo, senão vai concluir que papel torto
	## passava calado e que esta linha consertou — e as duas coisas são falsas.
	##
	## 30/10/2026, plantio do Diretor (`papel = "bobagem"` no Afogado de Coral):
	## 180 passou / 1 falhou na árvore limpa, 178 / 3 com o defeito. Caíram duas,
	## e NENHUMA DAS DUAS lê o papel:
	##
	##   tests/BalancoTests.gd:309  o papel diz qual MP a ficha devia ter, e
	##                              compara com o `mmp` escrito
	##   tests/BalancoTests.gd:348  o papel diz qual faixa de golpes vale, e
	##                              compara com a ficha
	##
	## Lido como comum, o bicho continua com os NÚMEROS do papel verdadeiro, e são
	## os números que não batem. Eu havia predito suíte verde e errei: meu censo
	## varreu os dez pontos onde o papel é LIDO (todos por `Bestiario.papel_de`,
	## que engole papel desconhecido em "comum") e concluiu que nada podia cair.
	## **Censo de leitura não acha cobrança que cai por CONSEQUÊNCIA.**
	##
	## ## O alcance que esta linha acrescenta, medido
	##
	## `tools/MedeSeparacaoDePapel.gd` perguntou, ficha por ficha, se as duas
	## guardas indiretas separariam o papel verdadeiro do "comum":
	##
	##   rapido      12 fichas: MP pega  1, faixa pega 0  -> 11 ESCAPAM
	##   magico      16 fichas: MP pega 14, faixa pega 0  ->  2 escapam
	##   suporte      5 fichas: MP pega  4, faixa pega 1  ->  1 escapa
	##   tanque 7, raro 3, mini_chefe 12, chefe 10        -> zero escapam
	##
	## **14 de 65.** Nessas quatorze, hoje, escrever o papel torto não reprova
	## nada, e é exatamente isso que esta linha acrescenta.
	##
	## O pior caso é o `rapido`, e a razão é geométrica: a faixa dele é [2,10] e a
	## do comum é [3,10] — o comum está CONTIDO no rápido, então só o caso de dois
	## golpes cai fora. E a geometria que importa é a do DESTINO do erro e não a
	## do papel de origem: `rapido -> raro` não escapa de ninguém, porque a faixa
	## do raro é [1,3]. Todo papel torto cai no comum, e é a vizinhança com o
	## comum que decide.
	##
	## ## O que esta linha NÃO pega, declarado
	##
	## Papel trocado por OUTRO QUE EXISTE: a chave está em `PAPEIS` e esta linha
	## fica verde. Medido: 13 pares de 49 têm ficha que passa calada, 31
	## colocações no total — piores, rapido->comum 11 de 12, rapido->magico 3,
	## tanque->suporte 3, mini_chefe->tanque 2 (Wyrm Ancestral e Wyrm Elite).
	##
	## ## O ENCOLHIMENTO, com a distinção que importa
	##
	## As cobranças POR PAPEL não reprovam quando o papel sai errado: elas
	## **encolhem**. `BalancoTests:129-134` seleciona a população por `papel_de`,
	## então a ficha de papel errado SAI da lista, e a linha 490 ("todo rápido
	## passa da régua de agilidade do nível dele") passa verde sobre onze sujeitos
	## em vez de doze. Não é vermelho e não é cegueira: é um sujeito a menos, com
	## o placar idêntico. A guarda de vacuidade não salva, porque ela só acende no
	## zero e o menor papel tem três fichas.
	##
	## E o encolhimento tem DUAS ORIGENS, e esta linha pega uma delas:
	##
	##   · chave INVÁLIDA: a ficha sai da lista do papel, as cobranças daquele
	##     papel encolhem, e ESTA LINHA FICA VERMELHA nomeando a causa. Coberto.
	##   · chave VÁLIDA e errada: a ficha sai de uma lista e ENTRA em outra, esta
	##     linha fica verde, e só as indiretas podem pegar. Descoberto, e o
	##     tamanho são as 31 colocações acima.
	##
	## Ou seja: o encolhimento não é uma terceira categoria de buraco, é o
	## MECANISMO que explica por que as cobranças do papel não acendem. O terceiro
	## grupo é descoberta sobre COMO a suíte falha, não sobre QUANTO falta.
	##
	## ## Duas escolhas de construção, com o motivo
	##
	## A ficha que OMITE a chave NÃO é defeito: `scripts/resources/EnemyData.gd:46`
	## declara `@export var papel: String = "comum"` e o Godot omite do `.tres`
	## tudo que é igual ao padrão do recurso. São 18 fichas, e omissão quer dizer
	## VALOR PADRÃO, não valor faltando. Eu afirmei o contrário neste mesmo dia,
	## com a contagem certa na mão, por ter ido ao DADO sem ler a DECLARAÇÃO.
	##
	## Por isso se lê o TEXTO e não `ed.papel`: as duas formas pegariam o torto,
	## porque `ed.papel` guarda "bobagem" tal e qual, mas a propriedade NÃO
	## distingue a chave omitida da chave escrita com o valor padrão — e é essa
	## distinção que esta cobrança afirma. Consequência declarada: esta linha é
	## cobrança de ÁRVORE DE FONTE, e num pacote exportado o `.tres` não é mais
	## este texto.
	var tortos: Array[String] = []
	var escritos := 0
	## DESISTENCIA CONTADA, 06/11/2026. Os dois `continue` abaixo tiravam a
	## ficha da conta CALADOS: arquivo que nao abre e linha de `papel` que nao
	## parte em dois saiam da populacao, e a guarda de vacuidade so acende no
	## ZERO. Sessenta e quatro fichas ilegiveis passariam verdes. Achado por
	## censo dos 57 `continue` do arquivo, no mesmo dia em que uma guarda do
	## `TESTAR.bat` se revelou morta havia semanas -- a mesma classe: linha que
	## nao pode acender.
	var ilegiveis: Array[String] = []
	var linhas_tortas: Array[String] = []
	for arquivo: String in DirAccess.get_files_at("res://data/enemies"):
		if not arquivo.ends_with(".tres"):
			continue
		var f := FileAccess.open("res://data/enemies/" + arquivo, FileAccess.READ)
		if f == null:
			ilegiveis.append(arquivo)
			continue
		var aspas := char(34)
		while not f.eof_reached():
			var linha := f.get_line().strip_edges()
			if not linha.begins_with("papel"):
				continue
			var partes := linha.split("=", true, 1)
			if partes.size() != 2:
				linhas_tortas.append("%s: %s" % [arquivo.get_basename(), linha])
				continue
			var valor := partes[1].strip_edges().trim_prefix(aspas).trim_suffix(aspas)
			escritos += 1
			if not Bestiario.PAPEIS.has(valor):
				tortos.append("%s: papel = %s" % [arquivo.get_basename(), valor])
			break
	## A LINHA QUE NOMEIA O DEFEITO VEM PRIMEIRO, antes da guarda de contexto: em
	## 08/10 uma guarda acendeu na frente e a mensagem mandou o leitor caçar o
	## defeito errado.
	_ok(tortos.is_empty(), "todo papel escrito existe em PAPEIS%s" % (
		"" if tortos.is_empty() else " — tortos: " + ", ".join(tortos)))
	_ok(ilegiveis.is_empty(), "toda ficha de bicho foi LIDA%s" % (
		"" if ilegiveis.is_empty() else " — nao abriram: " + ", ".join(ilegiveis)))
	_ok(linhas_tortas.is_empty(), "toda linha de papel parte em chave e valor%s" % (
		"" if linhas_tortas.is_empty() else " — tortas: " + ", ".join(linhas_tortas)))
	## Guarda de vacuidade: se um gerador reescrever as fichas sem a chave, a
	## linha de cima passa por não ter o que conferir. Não duplico a cobrança dos
	## oito papéis (`BalancoTests:192`), que já acende se um papel ficar sem
	## representante; aqui só conto o universo, para ele não sumir calado.
	_ok(escritos > 0,
		"há papel escrito para conferir (%d fichas escrevem a chave)" % escritos)


func _pasta_vazia(dir: String) -> bool:
	## VAZIO E NAO TER NADA: nem arquivo, nem subpasta. `get_files_at`
	## sozinho nao conta diretorio, e foi assim que `res://art/portraits/` —
	## a pasta BASE, com os 80 retratos em duas subpastas — foi dada como
	## vazia na primeira corrida desta cobranca, em 06/11/2026.
	return DirAccess.get_files_at(dir).is_empty() \
			and DirAccess.get_directories_at(dir).is_empty()


func _teste_todo_retrato_declarado_existe() -> void:
	print("\n[todo retrato que o codigo declara existe no disco]")
	## ESTA COBRANCA NAO VERIFICA O CORTE DO PACOTE, e isso vem primeiro para
	## ninguem tratar uma pela outra.
	##
	## 06/11/2026: a campanha Umbraluna trouxe `art/portraits/` com dois
	## conjuntos dos MESMOS 40 retratos, 512 e 1024, conferidos nome por nome.
	## Quatro literais em `scripts/` apontam para o conjunto HD
	## (`SpriteFactory`, `CaixaDeDialogo` em tres pastas, `FalasDaCampanha`) e
	## NENHUM para o de 512. Medido no importado, que e o que o pacote leva:
	## 611 KiB de retrato HD, 488 KiB de 512 redundante e 1.254 KiB de folha de
	## contato que nada carrega — a folha pesa mais que os dois conjuntos
	## somados, e e por isso que o corte certo sao as folhas.
	##
	## ## OS DOIS CORTES FORAM DISPENSADOS PELA CLIENTE. Nao reabrir.
	##
	## 10/11/2026: ela conferiu o beta exportado, aprovou as pinturas de cidade
	## e fechou os dois cortes com as palavras "pode dispensar as duas, fecha
	## como esta". Entao as 17 folhas de contato e o conjunto de 512 **ficam
	## dentro do pacote por decisao, nao por esquecimento.**
	##
	## A razao, que e aritmetica e nao gosto: juntos sao **1,7 MiB** num pacote
	## medido em **493,9 MB** — 0,34%. No mesmo dia, trocar as 112 pinturas de
	## cidade para lossy q90 poupou **208,4 MB**, e foi essa a decisao que
	## mexeu no tamanho. Gastar uma exportacao de oito minutos por 1,7 MiB
	## seria confundir o que se pode medir com o que vale medir.
	##
	## E ESTA NOTA EXISTE POR UM MOTIVO ESPECIFICO: medida sem a decisao ao
	## lado **volta como pendencia**. Quem ler "1.254 KiB que nada carrega" sem
	## este paragrafo conclui que ninguem olhou, e reabre um assunto fechado —
	## que e a mesma forma do Handoff que passou sete semanas a mandar cacar
	## defeito ja resolvido.
	##
	## ## O que esta linha cobre, e o que so o leitor de `.pck` cobre
	##
	## Esta cobranca roda na ARVORE DE FONTE e pega renomeacao, pasta movida,
	## letra trocada e pasta esvaziada. Ela e CEGA ao `exclude_filter` por
	## construcao: o filtro age na exportacao, e aqui o arquivo esta no disco de
	## qualquer jeito. Quem verifica exclusao e `tools/LeOPacote.py` contra um
	## `.pck` exportado, e isso precisa da vez do motor. Dois instrumentos, dois
	## dominios. Tratar esta linha como guarda do corte seria a mesma troca de
	## pergunta que me fez dar numero de DISCO numa frase sobre PACOTE em 06/11.
	##
	## ## Por que varrer o LITERAL e nao ler a constante
	##
	## `SpriteFactory.gd` e `CaixaDeDialogo.gd` estavam modificados por mao
	## desconhecida quando escrevi isto. Cobranca que le constante por NOME
	## (`PASTA_RETRATO_UMBRALUNA_HD`) fica vermelha quando alguem renomeia a
	## constante — vermelho que nao e defeito nenhum. Varrendo o literal
	## `res://art/portraits`, ela sobrevive a renomeacao e segue a pasta.
	## O preco esta declarado: caminho MONTADO em tempo de execucao nao e
	## literal, e esta linha nao o ve.
	##
	## ## Por que retrato que falta nao aparece sozinho
	##
	## Retrato ausente nao derruba o jogo: da quadro vazio na caixa de fala.
	## Nao ha excecao, nao ha log, e a suite fica verde. E defeito que so a
	## captura pegaria, e captura de interface e da cliente, nao nossa — razao
	## para a guarda viver aqui.
	var faltam: Array[String] = []
	var vazias: Array[String] = []
	var literais := 0
	## Script que nao abre saia da varredura calado: o literal dele nunca era
	## conferido e a vacuidade so acende no zero. Contado desde 06/11/2026.
	var ilegiveis: Array[String] = []
	var pendentes: Array[String] = ["res://scripts"]
	while not pendentes.is_empty():
		var pasta: String = pendentes.pop_back()
		for sub: String in DirAccess.get_directories_at(pasta):
			pendentes.append(pasta + "/" + sub)
		for arquivo: String in DirAccess.get_files_at(pasta):
			if not arquivo.ends_with(".gd"):
				continue
			var f := FileAccess.open(pasta + "/" + arquivo, FileAccess.READ)
			if f == null:
				ilegiveis.append(pasta + "/" + arquivo)
				continue
			var texto := f.get_as_text()
			f.close()
			for pedaco: String in texto.split(char(34)):
				if not pedaco.begins_with("res://art/portraits"):
					continue
				literais += 1
				if pedaco.ends_with("/"):
					var dir := pedaco.trim_suffix("/")
					if not DirAccess.dir_exists_absolute(dir):
						faltam.append(pedaco)
					elif _pasta_vazia(dir):
						## Pasta que EXISTE e esta VAZIA da o mesmo quadro vazio
						## que pasta ausente, e passaria calada pela linha de
						## cima. Sem esta perna, esvaziar a pasta fica verde.
						##
						## 06/11/2026, DEFEITO DESTA ASSERCAO, pego em campo pelo
						## Diretor na PRIMEIRA corrida dela: eu perguntava so
						## `get_files_at`, e ele NAO conta diretorio. O
						## `SpriteFactory.gd:20` declara `res://art/portraits/`, que
						## e pasta BASE: nao tem arquivo solto, tem `umbraluna/` e
						## `umbraluna_hd/` com os 80 PNG dentro. Resultado: a pasta
						## MAIS CHEIA da frente de retratos entrou na lista de
						## vazias. A cobranca acendeu, e o defeito era dela.
						vazias.append(pedaco)
				elif not ResourceLoader.exists(pedaco):
					## `ResourceLoader` e nao `FileAccess`: num pacote o `.png`
					## nao existe, existe o `.ctex` remapeado, e `file_exists`
					## responderia FALSO sobre um retrato que carrega bem.
					faltam.append(pedaco)
	## A LINHA QUE NOMEIA O DEFEITO VEM PRIMEIRO, antes das guardas de contexto.
	_ok(faltam.is_empty(), "todo retrato declarado em scripts/ existe%s" % (
		"" if faltam.is_empty() else " - faltam: " + ", ".join(faltam)))
	_ok(vazias.is_empty(), "nenhuma pasta de retrato declarada esta vazia%s" % (
		"" if vazias.is_empty() else " - vazias: " + ", ".join(vazias)))
	## Guarda de vacuidade: se os caminhos virarem montagem em tempo de
	## execucao, as duas linhas de cima passam sobre NADA. Acende so no zero,
	## porque exigir numero fixo reprovaria refatoracao legitima — e os
	## literais de hoje sao justamente o que a frente narrativa esta mexendo.
	##
	## REGUA MENOR QUE A COISA MEDIDA, 06/11/2026: eu pre-registrei "4
	## literais" e a cobranca contou 7. Eu havia censado com o padrao
	## `portraits/umbraluna`, e a cobranca varre `res://art/portraits`. O meu
	## padrao era MAIS ESTREITO que o dela, entao nao podia ver o literal da
	## pasta BASE (`res://art/portraits/`) — que e exactamente o que fez a
	## perna (b) disparar por engano. Censo e cobranca tem de varrer o MESMO
	## conjunto, senao a previsao mede outra coisa que a medida.
	_ok(ilegiveis.is_empty(), "todo script de scripts/ foi LIDO%s" % (
		"" if ilegiveis.is_empty() else " — nao abriram: " + ", ".join(ilegiveis)))
	_ok(literais > 0, "ha caminho de retrato declarado para conferir (%d literais)"
		% literais)


func _teste_nao_ha_plantio_esquecido() -> void:
	print("\n[nao ha plantio de verificacao esquecido na arvore]")
	## PLANTIO QUE SOBREVIVE A MORTE DA SESSAO, e a proteccao de ontem nao
	## protegia nada.
	##
	## 07/11/2026, incidente do HEROIS GIRD: ela deixou seis defeitos plantados
	## na `tests/BalancoTests.gd` por **cerca de 20 horas** — 06/11 18:14 a 07/11
	## 14:19. Ela tinha o restaurar dentro de um `finally`, e disse-me na
	## vespera, com essas palavras, que "o defeito nao sobrevive ao comando".
	## **Falso no caso que importa:** a sessao dela caiu durante a corrida do
	## Godot, o processo foi morto POR FORA (saida 4, log vazio), e **`finally`
	## nao corre quando o processo e morto**. A escrita do defeito acontece
	## ANTES da corrida; o restaurar, depois. Entre os dois ha uma janela, e a
	## janela e do tamanho da vida da sessao.
	##
	## **EU TINHA A MESMA EXPOSICAO E APENAS NAO FUI APANHADO.** Os meus
	## plantios de 06/11 (as 12:50, em `scripts/mundo/CeuDoMundo.gd`, e as
	## injecoes nesta suite) restauravam por copia na mesma cadeia de comandos.
	## Se a minha sessao tivesse morrido no meio, o defeito ficava — e com `diff`
	## vazio relatado em lado nenhum, porque ninguem ficou para o relatar.
	## Proteccao DENTRO do processo nao protege arvore compartilhada.
	##
	## ## A sentinela, e por que ela e um ARQUIVO e nao uma lembranca
	##
	## Antes de injetar qualquer coisa, escreve-se `TESTES/PLANTIO-EM-CURSO.txt`
	## com: setor, hora, arquivos tocados e caminho da copia lateral. Ela e
	## escrita ANTES do defeito e apagada DEPOIS da restauracao conferida, logo
	## sobrevive a morte do processo — **o estado tem de ser recuperavel por quem
	## chega DEPOIS, nao por quem estava a correr.** Formulacao do GIRD.
	##
	## ## E por que esta linha existe, em vez de so a sentinela
	##
	## Sentinela sozinha depende de alguem LEMBRAR de a ler. Esta cobranca tira
	## a lembranca do caminho: qualquer corrida de suite acende vermelho e
	## IMPRIME o conteudo da sentinela. Quem plantou ve; quem chega de fora ve; e
	## quem herda a arvore de uma sessao morta ve na primeira corrida.
	##
	## **A vermelha durante um plantio meu e CORRECTA, nao incomodo.** Ela diz
	## em voz alta "ha defeito plantado agora", que e exactamente o aviso que a
	## regra da arvore compartilhada manda dar aos outros setores. O plantio
	## passa a declarar-se a si mesmo.
	##
	## Limite declarado: isto nao impede o esquecimento, mede-o. Se a sentinela
	## for apagada sem a restauracao, esta linha fica verde sobre uma arvore
	## suja — a sentinela e uma AFIRMACAO de quem planta, e esta cobranca so
	## garante que a afirmacao nao fica calada.
	## UMA COBRANCA QUE EXIGE UM NOME E REGUA MENOR QUE A COISA MEDIDA, e
	## isto falhou EM VOO no mesmo dia em que a linha foi escrita.
	##
	## 07/11/2026: eu escrevi esta cobranca a ler
	## `TESTES/PLANTIO-EM-CURSO.txt`. O GIRD escrevia a sentinela dela em
	## `SENTINELA_PLANTIO.json`, no rascunho dela, FORA da arvore.
	## Construimos cada um metade do mecanismo e as duas metades nao se
	## tocavam: ela tinha seis defeitos plantados naquele momento e esta
	## cobranca estava CEGA a eles. **Duas sentinelas sao zero sentinelas.**
	##
	## Entao a linha deixou de exigir um NOME e passou a varrer um PREFIXO:
	## qualquer `TESTES/PLANTIO*` conta, e TODAS as achadas vao na mensagem.
	## Acordo sobre pasta e prefixo e acoplamento mais fraco que acordo sobre
	## nome exato, e tolera o setor que escolha outro sufixo sem me avisar.
	## Nome exato e ponto unico de combinacao: basta um dos dois lados
	## escrever diferente e o mecanismo inteiro cala -- sem erro, sem
	## vermelha, sem aviso. Foi o que aconteceu.
	var achadas: Array[String] = []
	for nome: String in DirAccess.get_files_at("res://TESTES"):
		if not nome.begins_with("PLANTIO"):
			continue
		var f := FileAccess.open("res://TESTES/" + nome, FileAccess.READ)
		## Sentinela que existe e nao abre tambem e informacao, e nao motivo
		## para passar verde: entra na lista como ILEGIVEL.
		achadas.append("%s:%s" % [nome, " ILEGIVEL" if f == null
			else " " + f.get_as_text().strip_edges().replace("\n", " | ")])
		if f != null:
			f.close()
	_ok(achadas.is_empty(),
		"nao ha plantio de verificacao esquecido na arvore%s" % (
			"" if achadas.is_empty()
			else " — SENTINELA DE PE: " + ", ".join(achadas)))


func _teste_toda_pintura_de_cidade_e_lossy() -> void:
	print("\n[toda pintura de cidade entra no pacote comprimida]")
	## A DECISAO DA CLIENTE FOI APLICADA ARQUIVO POR ARQUIVO. ARQUIVO QUE NASCE
	## DEPOIS NAO A HERDA.
	##
	## 10/11/2026 ela aprovou as 112 pinturas de cidade em lossy q90, depois de
	## olhar um recorte 1:1: **273,2 MiB de textura viraram 74,4 MiB, poupanca
	## medida de 208,4 MB**, e o pacote caiu de 699,9 para 493,9 MB sem perder um
	## pixel de resolucao (continuam 1536x1024).
	##
	## 11/11/2026, um dia depois, entrou a especificacao de **49 pinturas novas**
	## ("Rua continua por cidade"). Elas ainda nao existem como arquivo — conferi,
	## o commit mexeu num documento e em zero `.png`. Mas quando entrarem, vem
	## com o PADRAO do projeto, que e `compress/mode=0`, sem perda. A 2,44 MiB
	## cada em vez de 0,66, sao **~87 MiB** devolvidos ao pacote **em silencio**:
	## 42% da poupanca de ontem, desfeita sem ninguem decidir nada.
	##
	## **Decisao que nao e cobrada por instrumento e desfeita pelo crescimento.**
	## E o modo de falha mais barato de prevenir e o mais caro de descobrir: ele
	## nao reprova nada, nao quebra nada, so faz o pacote crescer de novo — e a
	## proxima pessoa a medir conclui que a compressao "nao funcionou".
	##
	## ## Por que SO `Cidades/`, e nunca o projeto todo
	##
	## Existe um ajuste global de padrao de importacao, e usa-lo aqui seria
	## estrago: as folhas de personagem e os bichos sao PIXEL ART, e lossy num
	## pixel art de 1x destroi a borda dura que e o estilo inteiro do jogo. A
	## decisao da cliente foi sobre PINTURA DE CENARIO, e esta cobranca tem o
	## mesmo alcance que a decisao — nem mais, nem menos.
	##
	## ## O que esta linha NAO cobre, declarado
	##
	## Ela le o `.import`, que e ARVORE DE FONTE. Nao prova que o pacote
	## exportado ficou leve — isso so o `tools/LeOPacote.py` contra um `.pck`
	## responde, e foi assim que se mediu os 493,9 MB. Dois instrumentos, dois
	## dominios, como na guarda dos retratos.
	var sem_perda: Array[String] = []
	var qualidade_torta: Array[String] = []
	var conferidas := 0
	for arquivo: String in DirAccess.get_files_at("res://Cidades"):
		if not arquivo.ends_with(".png.import"):
			continue
		var f := FileAccess.open("res://Cidades/" + arquivo, FileAccess.READ)
		if f == null:
			## Desistencia CONTADA, nao calada: ver a cobranca do papel.
			sem_perda.append(arquivo + " (nao abriu)")
			continue
		var texto := f.get_as_text()
		f.close()
		conferidas += 1
		var nome := arquivo.trim_suffix(".png.import")
		if not texto.contains("compress/mode=1"):
			sem_perda.append(nome)
		elif not texto.contains("compress/lossy_quality=0.9"):
			## Qualidade diferente da aprovada tambem e desvio da decisao: ela
			## olhou q90 e nao outro numero.
			qualidade_torta.append(nome)
	## A LINHA QUE NOMEIA O DEFEITO VEM PRIMEIRO.
	_ok(sem_perda.is_empty(), "toda pintura de Cidades/ esta em lossy (modo 1)%s" % (
		"" if sem_perda.is_empty()
		else " — SEM PERDA, e cada uma devolve ~1,8 MiB ao pacote: "
			+ ", ".join(sem_perda)))
	_ok(qualidade_torta.is_empty(),
		"e na qualidade que a cliente aprovou, 0.9%s" % (
			"" if qualidade_torta.is_empty()
			else " — fora do aprovado: " + ", ".join(qualidade_torta)))
	## Guarda de vacuidade: se a pasta for renomeada ou esvaziada, as duas linhas
	## de cima passam sobre NADA. Acende so no zero, porque exigir numero fixo
	## reprovaria a entrada legitima das 49 novas.
	_ok(conferidas > 0, "ha pintura de cidade para conferir (%d)" % conferidas)
