extends Node

## Testes da rede de progressão, sem cena e sem janela.
##
##   godot --headless --path . res://tests/ProgressionTests.tscn
##
## Cobrem a metade que dá para verificar por linha de comando: as regras de
## desbloqueio, o salvamento e — a parte que mais importa — o efeito real no
## combate. A metade visual (navegar, ver o pulso, ler o painel) é conferida por
## captura de tela, porque nenhuma asserção sabe dizer se uma tela está bonita.

var _passou := 0
var _falhou := 0


func _ready() -> void:
	## Nunca gravar no save de verdade: um teste que roda sobre
	## `user://loadout.json` apaga a party do jogador a cada execução.
	PartyLoadout.caminho_ativo = "user://loadout_teste.json"
	if FileAccess.file_exists(PartyLoadout.caminho_ativo):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(
			PartyLoadout.caminho_ativo))

	_teste_rede_monta()
	_teste_ninguem_fica_isolado()
	_teste_semente_deixa_algo_alcancavel()
	_teste_desbloqueio_valido()
	_teste_sem_caminho_e_recusado()
	_teste_sem_pontos_e_recusado()
	_teste_capstone_exige_investimento()
	_teste_da_para_atravessar_para_outro_setor()
	_teste_redefinir_devolve_tudo()
	_teste_salvar_e_carregar()
	_teste_atributos_chegam_no_combate()
	_teste_habilidade_chega_no_combate()
	_teste_passivas_mudam_numero()
	_teste_a_pessoa_e_a_identidade()
	_teste_save_com_slots_guarda_o_ativo()
	_teste_ordem_de_entrada_e_editavel()
	_teste_toda_habilidade_e_jogavel()
	_teste_o_no_custa_um_passo_e_uma_esfera()
	_teste_sem_esfera_o_no_nao_acende()
	_teste_o_ap_da_batalha_vira_passo()
	_teste_save_velho_vira_tabuleiro()
	_teste_todo_no_rende_numero_medido()
	_teste_os_quatorze_tem_arvore_funcional()
	_teste_as_quatorze_arvores_pessoais()
	_teste_tico_e_niwa_ficam_para_depois()
	_teste_a_arvore_sai_da_arma()
	_teste_arvore_se_conquista_batalhando()
	_teste_arma_e_no_nao_repetem_o_bonus()
	_teste_toda_habilidade_pessoal_tem_mp()
	_teste_toda_tela_e_alcancavel()
	_teste_os_autoloads_declarados_existem()
	_teste_degrau_chega_na_unidade()
	_teste_party_de_demonstracao()

	print("\n%d passou, %d falhou" % [_passou, _falhou])
	get_tree().quit(1 if _falhou > 0 else 0)


func _ok(cond: bool, texto: String) -> void:
	if cond:
		_passou += 1
		print("  ok   " + texto)
	else:
		_falhou += 1
		printerr("  FALHA " + texto)


## A roda de quem for pedido; sem nome, a generica.
##
## Passou a aceitar nome quando as arvores pessoais foram ligadas: quem tem
## arvore propria compra na roda DELE, e um teste que continuasse comprando a
## generica mediria uma coisa que o jogo nao faz mais.
func _grafo(quem := "") -> ProgressionGraph:
	return ProgressionGraph.obter(quem)


## A cobaia ja com o que a rede pede desde 22/09/2026: AP na medida do "nivel"
## pedido e a bolsa de esferas cheia. Assim os testes de CAMINHO continuam
## falando de caminho — quem cobra a escassez das esferas e o teste dela,
## `_teste_sem_esfera_o_no_nao_acende`.
func _novo(trilha := NodeCatalog.TRILHA_PADRAO, nivel := 8) -> CharacterProgress:
	var p := CharacterProgress.inicial("Cobaia", nivel, trilha)
	p.ap_total = NodeCatalog.ap_para_niveis(maxi(0, nivel))
	p.esferas = Esferas.cheia()
	return p


## Compra o primeiro nó comprável que encontrar. Devolve o id, ou vazio se não
## havia nenhum — usado pelos testes que só precisam de "avance um pouco".
## O retrato numérico de uma unidade, para comparar antes e depois de comprar.
##
## Oito grandezas, e a lista vem das que os nós REALMENTE concedem: varri os
## `efeito.stat` do catálogo e são estas. Acrescentar nó que mexa noutra coisa
## sem acrescentar aqui faz esta cobrança deixar de ver a compra — e foi
## exactamente assim que ela reprovou o Lucca por engano.
func _marca_da_unidade(u: TacticalUnit) -> String:
	## SETE e nao oito: `alcance` NAO e propriedade da `TacticalUnit`. Eu pus
	## oito, a formatacao falhou calada e a marca saiu VAZIA — a cobranca
	## reprovou com "( -> )" nos dois lados, que e a forma mais enganadora de
	## todas, porque parece que nada mudou quando na verdade nada foi medido.
	return "%d/%d/%d/%d/%d/%d/%d" % [u.skills.size(), int(u.atk),
		int(u.max_hp), int(u.mat), int(u.max_mp), int(u.mdf), int(u.luk)]


func _comprar_qualquer(p: CharacterProgress) -> String:
	## A roda DE QUEM esta comprando. Com `_grafo()` sem nome, um teste que usa
	## um heroi de verdade procurava no na roda generica e nao achava nenhum
	## comprável — o teste falhava dizendo "comprou zero nos" e o defeito era
	## dele, nao do jogo.
	var g := _grafo(p.nome)
	for id in g.ordem:
		if g.pode_adquirir(id, p.adquiridos, p.pontos()):
			if p.adquirir(id) == "":
				return id
	return ""


## --- Estrutura ---

func _teste_rede_monta() -> void:
	print("\n[a rede monta com a forma declarada na tabela]")
	var g := _grafo()
	var esperado := 1
	for anel in range(1, NodeCatalog.NOS_POR_SETOR.size()):
		esperado += int(NodeCatalog.NOS_POR_SETOR[anel]) * NodeCatalog.TRILHAS.size()
	_ok(g.ordem.size() == esperado, "tem %d nós, um por linha da tabela" % esperado)
	_ok(g.existe(NodeCatalog.NUCLEO), "o núcleo existe")
	_ok(g.custo(NodeCatalog.NUCLEO) == 0, "e o núcleo é de graça")

	## Cada trilha precisa de uma entrada própria, senão o arquétipo escolhido
	## não teria nenhum efeito.
	var entradas := {}
	for t in NodeCatalog.trilhas():
		entradas[g.entrada_da_trilha(t)] = true
	_ok(entradas.size() == NodeCatalog.trilhas().size(),
		"cada trilha entra por um nó diferente")

	## Toda habilidade da tabela precisa estar em algum nó. Sem isto, dá para
	## escrever uma habilidade e ela nunca aparecer no jogo.
	## A varredura passa pela roda GENÉRICA e pelas DEZESSEIS pessoais.
	##
	## Antes só olhava a genérica, e isso bastava enquanto ela era a única. Com
	## as árvores pessoais o teste passou a reprovar por um motivo falso — as 48
	## habilidades novas estavam em nós, só que em nós de outra roda. Um teste
	## que reprova por não saber onde procurar é pior que teste nenhum: ele
	## treina quem lê a ignorá-lo.
	var achadas := {}
	var rodas: Array[ProgressionGraph] = [g]
	for quem: String in NodeCatalog.ARVORES:
		rodas.append(ProgressionGraph.obter(quem))
	for roda: ProgressionGraph in rodas:
		for id in roda.ordem:
			var e: Dictionary = roda.no(id).get("efeito", {})
			if e.has("skill"):
				achadas[String(e["skill"])] = true
	## Tico e Niwa ainda nao possuem roda ativa, mas o rascunho preservado no
	## catalogo tambem nao pode conter referencias quebradas ou ficar orfao.
	for quem: String in NodeCatalog.PERSONAGENS_ADIADOS:
		for anel: Array in NodeCatalog.ARVORES[quem]:
			for spec: Array in anel:
				if spec.size() >= 2 and String(spec[0]) == "skill":
					achadas[String(spec[1])] = true
	var orfas: Array[String] = []
	for sid: String in NodeCatalog.HABILIDADES:
		if not achadas.has(sid):
			orfas.append(sid)
	_ok(orfas.is_empty(),
		"todas as %d habilidades estão em algum nó%s"
		% [NodeCatalog.HABILIDADES.size(),
			"" if orfas.is_empty() else " — órfãs: " + ", ".join(orfas)])


func _teste_ninguem_fica_isolado() -> void:
	print("\n[nenhum nó fica sem caminho]")
	var g := _grafo()
	var orfaos := 0
	for id in g.ordem:
		if g.vizinhos(id).is_empty():
			orfaos += 1
	_ok(orfaos == 0, "nenhum nó sem vizinho")

	## Busca em largura a partir do núcleo: com pontos infinitos, a rede inteira
	## tem que ser alcançável. Um nó inalcançável é conteúdo morto na tela.
	var vistos := {NodeCatalog.NUCLEO: true}
	var fila: Array[String] = [NodeCatalog.NUCLEO]
	while not fila.is_empty():
		var atual: String = fila.pop_front()
		for v in g.vizinhos(atual):
			if not vistos.has(v):
				vistos[v] = true
				fila.append(v)
	_ok(vistos.size() == g.ordem.size(),
		"a rede inteira é alcançável a pé desde o núcleo (%d de %d)" % [
			vistos.size(), g.ordem.size()])


func _teste_semente_deixa_algo_alcancavel() -> void:
	print("\n[o ponto de partida sempre abre alguma escolha]")
	for t in NodeCatalog.trilhas():
		var p := _novo(t)
		var g := _grafo()
		var abertos := 0
		for id in g.ordem:
			if g.pode_adquirir(id, p.adquiridos, p.pontos()):
				abertos += 1
		_ok(abertos > 0, "%s começa com %d nós compráveis" % [
			NodeCatalog.nome_da_trilha(t), abertos])
		_ok(p.pontos() == p.pontos_totais(),
			"e com os pontos intactos (%d)" % p.pontos())


## --- Regras de compra ---

func _teste_desbloqueio_valido() -> void:
	print("\n[comprar um nó válido tira o ponto e abre o vizinho]")
	var p := _novo()
	var g := _grafo()
	var pontos_antes := p.pontos()

	var id := _comprar_qualquer(p)
	_ok(id != "", "achou um nó comprável")
	_ok(p.tem(id), "o nó entrou na lista")
	_ok(p.pontos() == pontos_antes - g.custo(id),
		"o custo saiu dos pontos (%d -> %d)" % [pontos_antes, p.pontos()])

	## Comprar abre a vizinhança: é a sensação de a rede "crescer".
	var novos := 0
	for v in g.vizinhos(id):
		if g.na_fronteira(v, p.adquiridos):
			novos += 1
	_ok(novos > 0, "e destravou %d vizinhos novos" % novos)

	_ok(p.adquirir(id) == "Já aceso.", "acender de novo é recusado")


func _teste_sem_caminho_e_recusado() -> void:
	print("\n[nó longe da fronteira não pode ser comprado, mesmo com pontos]")
	var p := _novo("guardiao", 99)
	var g := _grafo()
	_ok(p.pontos() > 50, "com pontos de sobra (%d)" % p.pontos())

	## Um nó do anel mais externo do setor oposto: tem dinheiro, não tem caminho.
	var longe := ""
	for id in g.ordem:
		var d := g.no(id)
		if String(d.get("setor", "")) == "errante" \
				and int(d.get("anel", 0)) == NodeCatalog.NOS_POR_SETOR.size() - 1:
			longe = id
			break
	_ok(longe != "", "achou um nó distante para testar")
	_ok(not g.alcancavel(longe, p.adquiridos), "ele não é vizinho de nada adquirido")
	_ok(p.adquirir(longe) == "Sem caminho até aqui.",
		"e a recusa explica o motivo")
	_ok(not p.tem(longe), "nada foi adicionado")
	_ok(p.pontos() == p.pontos_totais(), "e nenhum ponto foi cobrado")


func _teste_sem_pontos_e_recusado() -> void:
	print("\n[sem pontos, o nó alcançável continua bloqueado]")
	## Nível 1: poucos pontos, e gastamos todos.
	var p := _novo(NodeCatalog.TRILHA_PADRAO, 1)
	var g := _grafo()
	while _comprar_qualquer(p) != "":
		pass
	_ok(p.pontos() == 0, "os pontos acabaram")

	var candidato := ""
	for id in g.ordem:
		if g.na_fronteira(id, p.adquiridos):
			candidato = id
			break
	_ok(candidato != "", "ainda há nó na fronteira")
	var motivo := p.adquirir(candidato)
	_ok(motivo.contains("nível de grid"), "a recusa fala do passo que falta: \"%s\"" % motivo)
	_ok(not p.tem(candidato), "e o nó não foi adquirido")


## O SEGUNDO recurso do tabuleiro (cliente, 22/09/2026): o passo é do AP, a
## esfera é do inimigo. Sobrar nível de grid e faltar esfera é o caso normal do
## jogo, e ele tem de recusar dizendo qual esfera falta — senão o jogador
## conclui que a rede travou.
func _teste_sem_esfera_o_no_nao_acende() -> void:
	print("\n[com passo e sem esfera, o nó não acende — mas dá para atravessar]")
	var p := _novo(NodeCatalog.TRILHA_PADRAO, 20)
	p.esferas = {}
	var g := _grafo()
	var candidato := ""
	for id in g.ordem:
		if g.na_fronteira(id, p.pisados()) and g.esfera(id) != "":
			candidato = id
			break
	_ok(candidato != "", "achou um nó na fronteira que pede esfera")
	_ok(p.pontos() > 0, "e há nível de grid de sobra (%d)" % p.pontos())
	var motivo := p.adquirir(candidato)
	_ok(motivo == "Precisa de uma %s." % Esferas.nome(g.esfera(candidato)),
		"a recusa diz qual esfera falta: \"%s\"" % motivo)
	_ok(not p.tem(candidato), "e o nó continua apagado")

	## Sem a esfera ainda dá para ANDAR por cima: é como se atravessa a roda
	## para chegar ao outro lado, e é o que impede a falta de uma esfera de
	## trancar o tabuleiro inteiro.
	var passos_antes := p.pontos()
	_ok(p.andar(candidato) == "" and p.visitados.has(candidato),
		"andar por cima é aceito")
	_ok(p.pontos() == passos_antes - 1, "e custa o passo, não a esfera")
	_ok(p.adquirir(candidato).begins_with("Precisa de uma"),
		"acender ainda pede a esfera")

	## Com a esfera na bolsa, acende — e a esfera SAI da bolsa.
	var qual := g.esfera(candidato)
	Esferas.guardar(p.esferas, qual, 2)
	_ok(p.adquirir(candidato) == "" and p.tem(candidato), "com a esfera, acende")
	_ok(Esferas.quantas(p.esferas, qual) == 1, "e gastou uma (sobrou %d)" % (
		Esferas.quantas(p.esferas, qual)))
	_ok(not p.visitados.has(candidato), "o nó andado virou aceso, e não os dois")
	_ok(p.pontos() == passos_antes - 1, "e não pagou o passo duas vezes")


## O save da versão 8 (BP por nível) tem de atravessar para a versão 9 sem o
## jogador perder nada: os nós comprados continuam acesos, e o BP que sobrava
## vira passo parado. Migração é o lugar onde o estrago é silencioso — o jogo
## abre, ninguém vê erro, e a rede de quem salvou ontem está vazia.
func _teste_save_velho_vira_tabuleiro() -> void:
	print("\n[o save de BP atravessa para o tabuleiro de esferas]")
	## Uma rede da versão 8: três nós comprados e NENHUM campo de AP.
	var velho := CharacterProgress.inicial("Lu", 8)
	velho.ap_total = NodeCatalog.ap_para_niveis(30)
	velho.esferas = Esferas.cheia()
	var comprados: Array[String] = []
	for _i in range(3):
		var id := _comprar_qualquer(velho)
		if id != "":
			comprados.append(id)
	_ok(comprados.size() == 3, "a rede da versão 8 tinha três nós comprados")
	var d := {"nos": comprados.duplicate()}

	var novo := CharacterProgress.de_dicionario("Lu", d, 8)
	var acesos := true
	for id2 in comprados:
		acesos = acesos and novo.tem(id2)
	_ok(acesos, "os três continuam acesos depois da travessia")
	_ok(novo.pontos_gastos() == 3, "e contam como três passos dados")
	## E na conta exata: o que o jogador tinha guardado no nível 8 menos o que
	## os três nós custavam em BP. "Maior que zero" passaria mesmo se a
	## travessia jogasse o BP fora — sobrariam os passos iniciais.
	var gv := _grafo("Lu")
	var bp_livre := NodeCatalog.pontos_totais(8)
	for id_bp in comprados:
		bp_livre -= gv.custo_bp_legado(String(id_bp))
	_ok(novo.pontos() == bp_livre,
		"o BP que sobrava virou passo parado: %d de BP viraram %d passos" % [
			bp_livre, novo.pontos()])

	## Nada de esfera cobrada retroativamente: quem já tinha o nó não paga por
	## ele de novo.
	_ok(novo.esferas.is_empty(),
		"e a travessia não cobrou esfera nenhuma pelo que já estava comprado")

	## O save da versão 9 ida e volta: nós, andados e AP.
	novo.esferas = Esferas.cheia()
	var andado := ""
	var g := _grafo("Lu")
	for id3 in g.ordem:
		if novo.andar(String(id3)) == "":
			andado = String(id3)
			break
	_ok(andado != "", "andou por cima de um nó sem acender")
	var ida_e_volta := CharacterProgress.de_dicionario("Lu", novo.para_dicionario(), 8)
	_ok(ida_e_volta.visitados.has(andado), "o nó andado volta do save")
	_ok(ida_e_volta.ap_total == novo.ap_total, "e o AP volta igual (%d)" % ida_e_volta.ap_total)
	_ok(ida_e_volta.pontos() == novo.pontos(), "com os mesmos passos parados")


## O AP vem do inimigo e vira passo no tabuleiro. É o ciclo inteiro da fonte:
## lutar, andar, acender.
func _teste_o_ap_da_batalha_vira_passo() -> void:
	print("\n[a batalha dá AP, e o AP vira nível de grid]")
	var p := CharacterProgress.inicial("Lu", 8)
	_ok(p.pontos() == NodeCatalog.NIVEIS_DE_GRID_INICIAIS,
		"a rede nova começa com %d níveis de grid" % p.pontos())
	_ok(p.ap_para_o_proximo() == NodeCatalog.AP_DO_PRIMEIRO_NIVEL,
		"e o primeiro nível custa %d AP" % p.ap_para_o_proximo())

	var falta := p.ap_para_o_proximo()
	_ok(p.ganhar_ap(falta - 1) == 0, "quase lá não abre nível nenhum")
	_ok(p.ganhar_ap(1) == 1, "e o último AP abre um")
	_ok(p.ap_para_o_proximo() > NodeCatalog.AP_DO_PRIMEIRO_NIVEL,
		"o próximo já custa mais (%d)" % p.ap_para_o_proximo())

	## E o AP sai do bicho, pela mesma medida do EXP.
	var ed := load("res://data/enemies/Eco_Comum.tres") as EnemyData
	_ok(NodeCatalog.ap_de_inimigo(ed) == Bestiario.exp_de(ed),
		"o AP de um bicho é o peso dele (%d)" % NodeCatalog.ap_de_inimigo(ed))


func _teste_capstone_exige_investimento() -> void:
	print("\n[o capstone exige investimento no setor, não só um vizinho]")
	var g := _grafo()
	var p := _novo("guardiao", 99)

	var capstone := ""
	for id in g.ordem:
		var d := g.no(id)
		if String(d.get("setor", "")) == "guardiao" \
				and int(d.get("anel", 0)) == NodeCatalog.NOS_POR_SETOR.size() - 1:
			capstone = id
			break
	_ok(capstone != "", "achou um capstone do setor")

	## Encosta nele por fora: adquire só o vizinho, sem investir no setor.
	p.adquiridos = [NodeCatalog.NUCLEO, g.vizinhos(capstone)[0]]
	var motivo := g.motivo_bloqueio(capstone, p.adquiridos, 99)
	_ok(motivo.begins_with("Exige"), "recusado por falta de investimento: \"%s\"" % motivo)

	## Agora investe de verdade no setor.
	var postos: Array[String] = [NodeCatalog.NUCLEO]
	for id in g.ordem:
		if String(g.no(id).get("setor", "")) == "guardiao" \
				and postos.size() <= NodeCatalog.EXIGENCIA_CAPSTONE:
			postos.append(id)
	postos.append(g.vizinhos(capstone)[0])
	_ok(g.adquiridos_no_setor("guardiao", postos) >= NodeCatalog.EXIGENCIA_CAPSTONE,
		"com %d nós do setor" % g.adquiridos_no_setor("guardiao", postos))
	_ok(g.motivo_bloqueio(capstone, postos, 99) == "", "agora libera")


func _teste_da_para_atravessar_para_outro_setor() -> void:
	print("\n[a rede não prende: dá para começar numa trilha e chegar na outra]")
	## É a promessa central da liberdade de build. Se este teste falhar, o
	## arquétipo virou uma classe com outro nome.
	var g := _grafo()
	var p := _novo("guardiao", 99)
	var destino := g.entrada_da_trilha("errante")

	## Anda pela circunferência do anel 1 até chegar na entrada do outro setor.
	var passos := 0
	while not p.tem(destino) and passos < 40:
		var melhor := ""
		var menor := 999.0
		for id in g.ordem:
			if p.tem(id) or not g.na_fronteira(id, p.adquiridos):
				continue
			var d := g.posicao(id).distance_to(g.posicao(destino))
			if d < menor:
				menor = d
				melhor = id
		if melhor == "" or p.adquirir(melhor) != "":
			break
		passos += 1

	_ok(p.tem(destino), "chegou na entrada de Errante partindo de Guardião em %d passos" % passos)
	_ok(passos > 0 and passos < 12, "e o caminho é curto o bastante para valer a pena (%d)" % passos)


func _teste_redefinir_devolve_tudo() -> void:
	print("\n[redefinir devolve os pontos sem mexer na trilha]")
	var p := _novo("errante")
	for i in range(4):
		_comprar_qualquer(p)
	var gastou := p.pontos_totais() - p.pontos()
	_ok(gastou > 0, "gastou %d pontos" % gastou)
	p.redefinir()
	_ok(p.pontos() == p.pontos_totais(), "voltaram todos")
	_ok(p.trilha == "errante", "e a trilha continua a mesma")


## --- Persistência ---

func _teste_salvar_e_carregar() -> void:
	print("\n[o que foi construído sobrevive ao arquivo]")
	var l := PartyLoadout.sugestao()
	var p := l.progresso_de("Lu")
	var comprados: Array[String] = []
	for i in range(3):
		var id := _comprar_qualquer(p)
		if id != "":
			comprados.append(id)
	_ok(comprados.size() == 3, "comprou três nós")
	_ok(l.salvar() == OK, "salvou sem erro")

	var lido := PartyLoadout.carregar()
	var p2 := lido.progresso_de("Lu")
	var todos := true
	for id in comprados:
		todos = todos and p2.tem(id)
	_ok(todos, "e os três nós voltaram")
	_ok(p2.pontos() == p.pontos(), "com a mesma contagem de pontos (%d)" % p2.pontos())

	## Save sujo não pode derrubar nada: nó inventado é descartado, o resto fica.
	var sujo := CharacterProgress.de_dicionario("Lu", {
		"trilha": "trilha_inexistente",
		"nos": ["no_que_nao_existe", NodeCatalog.NUCLEO],
	}, 8)
	_ok(sujo.trilha == NodeCatalog.TRILHA_PADRAO, "trilha inválida cai no padrão")
	_ok(not sujo.adquiridos.has("no_que_nao_existe"), "nó inventado é descartado")
	_ok(sujo.tem(NodeCatalog.NUCLEO), "e o núcleo continua lá")


## --- Efeito real no combate ---

func _teste_atributos_chegam_no_combate() -> void:
	print("\n[o nó de atributo muda o número da unidade em campo]")
	var g := _grafo()
	var p := _novo("guerreiro_arcano", 8)
	## A comparação é contra a unidade COM a rede como ela está agora, e não
	## contra uma sem rede nenhuma: o nó de entrada da trilha já é gratuito e já
	## soma atributo. Medir contra o zero absoluto acusaria o bônus da entrada
	## como se fosse do nó comprado.
	var limpo := UnitFactory.do_personagem("Cobaia", 8,p)

	## Escolhe um nó de Golpe e compra tudo até ele.
	var alvo := ""
	for id in g.ordem:
		var e: Dictionary = g.no(id).get("efeito", {})
		if e.has("stat") and String(e["stat"]) == "atk" and g.na_fronteira(id, p.adquiridos):
			alvo = id
			break
	_ok(alvo != "", "achou um nó de Golpe na fronteira")
	var ganho := int(g.no(alvo)["efeito"]["valor"])
	_ok(p.adquirir(alvo) == "", "comprou")

	var com := UnitFactory.do_personagem("Cobaia", 8,p)
	_ok(int(com.atk) == int(limpo.atk) + ganho,
		"o Golpe subiu exatamente %d (%d -> %d)" % [ganho, int(limpo.atk), int(com.atk)])
	_ok(int(com.max_hp) == int(limpo.max_hp), "e nada mais se mexeu")
	_ok(com.hp == com.max_hp, "a unidade entra com a vida cheia nova")


func _teste_habilidade_chega_no_combate() -> void:
	print("\n[o nó de habilidade aparece na lista de ações]")
	var g := _grafo()
	var p := _novo("errante", 99)

	## Caminha até um nó de habilidade qualquer.
	var alvo := ""
	for id in g.ordem:
		var e: Dictionary = g.no(id).get("efeito", {})
		if e.has("skill"):
			alvo = id
			break
	_ok(alvo != "", "a rede tem nó de habilidade")

	var passos := 0
	while not p.tem(alvo) and passos < 60:
		var melhor := ""
		var menor := 99999.0
		for id in g.ordem:
			if p.tem(id) or not g.na_fronteira(id, p.adquiridos):
				continue
			var d := g.posicao(id).distance_to(g.posicao(alvo))
			if d < menor:
				menor = d
				melhor = id
		if melhor == "" or p.adquirir(melhor) != "":
			break
		passos += 1
	_ok(p.tem(alvo), "chegou até ele")

	var sid := String(g.no(alvo)["efeito"]["skill"])
	var limpo := UnitFactory.do_personagem("Cobaia", 8,null)
	var com := UnitFactory.do_personagem("Cobaia", 8,p)
	_ok(com.skills.size() > limpo.skills.size(),
		"a unidade ganhou habilidade (%d -> %d)" % [limpo.skills.size(), com.skills.size()])

	var nomes: Array[String] = []
	for s in com.skills:
		nomes.append(s.id)
	_ok(nomes.has(sid), "e é exatamente a do nó (%s)" % sid)
	_ok(com.skill == com.skills[0], "a principal continua sendo a da build")

	## E a batalha enxerga todas.
	var b := TacticsBattle.new()
	_ok(b.habilidades_de(com).size() == com.skills.size(),
		"a batalha lista as %d" % com.skills.size())


## Percorre `NodeCatalog.PASSIVAS` INTEIRA, e nao uma lista escrita a mao: e
## assim que uma passiva nova sem efeito e reprovada no mesmo dia em que
## alguem a acrescenta. Uma lista fixa aqui envelheceria em silencio.
func _teste_passivas_mudam_numero() -> void:
	print("\n[passiva não é enfeite: muda um número conferível]")

	for pid in NodeCatalog.PASSIVAS.keys():
		## Monta um progresso com o nó da passiva plantado direto — o caminho
		## até ele já é coberto pelos outros testes.
		var no_id := ""
		var dono := "Cobaia"
		var g := _grafo()
		var nomes: Array = ["Cobaia"] + NodeCatalog.PERSONAGENS_COM_GRID
		for candidato: String in nomes:
			var candidato_g := _grafo("" if candidato == "Cobaia" else candidato)
			for id in candidato_g.ordem:
				var e: Dictionary = candidato_g.no(id).get("efeito", {})
				if e.has("passiva") and String(e["passiva"]) == pid:
					no_id = id
					dono = candidato
					g = candidato_g
					break
			if no_id != "":
				break
		_ok(no_id != "", "%s tem nó na rede" % pid)
		if no_id == "":
			continue
		var p := CharacterProgress.inicial(dono, 8)
		p.ap_total = NodeCatalog.ap_para_niveis(40)
		p.esferas = Esferas.cheia()
		p.adquiridos.append(no_id)

		var limpo := UnitFactory.do_personagem(dono, 8,null)
		var com := UnitFactory.do_personagem(dono, 8,p)
		## O que a passiva promete tem de aparecer em ALGUM número. Comparar
		## a ficha inteira contra a cobaia limpa pega qualquer passiva que
		## tenha entrado na tabela sem um ramo em `UnitFactory`.
		var habilidade_mudou := false
		for i in range(mini(com.skills.size(), limpo.skills.size())):
			if com.skills[i].custo_mp != limpo.skills[i].custo_mp \
					or com.skills[i].alcance_max != limpo.skills[i].alcance_max \
					or com.skills[i].recarga != limpo.skills[i].recarga:
				habilidade_mudou = true
		var mudou := (
			com.max_hp != limpo.max_hp
			or com.max_mp != limpo.max_mp
			or com.def != limpo.def
			or com.mat != limpo.mat
			or com.luk != limpo.luk
			or habilidade_mudou)
		_ok(mudou, "%s muda um número da ficha" % String(NodeCatalog.PASSIVAS[pid]["nome"]))

		## E as duas mais antigas continuam com o efeito exato de sempre.
		if pid == "economia":
			_ok(com.skills[0].custo_mp < limpo.skills[0].custo_mp,
				"MP caiu de %d para %d" % [
					int(limpo.skills[0].custo_mp), int(com.skills[0].custo_mp)])
			_ok(com.skills[0].custo_mp >= 1.0, "e nunca fica abaixo de 1")
		elif pid == "projecao":
			_ok(com.skills[0].alcance_max == limpo.skills[0].alcance_max + 1,
				"alcance subiu de %d para %d" % [
					limpo.skills[0].alcance_max, com.skills[0].alcance_max])
		elif pid == "cadencia":
			_ok(com.skills[0].recarga == maxi(0, limpo.skills[0].recarga - 1),
				"recarga caiu de %d para %d" % [
					limpo.skills[0].recarga, com.skills[0].recarga])


## Não há mais build nem slot: quem entra em campo é a IDENTIDADE da pessoa com
## a rede dela (cliente, 13/09/2026, reafirmando a ADR-004). O que se cobra é que
## o grupo montado do loadout saia com a âncora fixa de cada um, a assinatura
## primeiro, e com os nós comprados na única rede que existe.
func _teste_a_pessoa_e_a_identidade() -> void:
	print("\n[quem entra em campo e a identidade com a rede dela]")
	var l := PartyLoadout.sugestao()
	var nome := String(l.ordem[0])
	var antes := UnitFactory.party_do_loadout(l)[0]
	_ok(antes.unit_name == nome, "o primeiro da ordem entra primeiro (%s)" % nome)
	_ok(antes.build_id == Identidades.ancora(nome),
		"com a âncora fixa da pessoa (%s)" % antes.build_id)
	## A PRIMEIRA HABILIDADE DEPENDE DE QUEM É, e isto não é afrouxamento.
	##
	## Até 10/11 esta linha exigia a ASSINATURA em primeiro, sempre. Passava
	## porque o primeiro da ordem era o Lu. A cliente pôs o **Lucca** na frente
	## e ela reprovou — e o Lucca está certo: o `UnitFactory` diz, em
	## comentário, que quem é "só a rede" (o invocador) **não leva assinatura**
	## e chega com a `habilidade_inicial` no lugar dela. A cobrança é que
	## supunha que todo mundo tem assinatura.
	##
	## Varre `ordem[0]` como antes, mas pergunta ao catálogo qual dos dois
	## contratos vale para esta pessoa. Continua a reprovar quem chegar com a
	## habilidade errada em primeiro — só deixou de reprovar o desenho.
	var so_rede := NodeCatalog.so_habilidades_da_rede(nome)
	var esperada := NodeCatalog.habilidade_inicial(nome) if so_rede 		else String(Identidades.assinatura(nome).id)
	_ok(not antes.skills.is_empty() and antes.skills[0].id == esperada,
		"e a habilidade de partida dela em primeiro (%s, %s)" % [
			esperada, "só a rede" if so_rede else "assinatura"])

	var p := l.progresso_de(nome)
	_ok(p == l.progresso_de(nome), "a rede é uma só: pedir duas vezes devolve a mesma")
	for i in range(4):
		_comprar_qualquer(p)
	var depois := UnitFactory.party_do_loadout(l)[0]
	## A MARCA MEDE OITO COISAS, e não quatro.
	##
	## Media `skills/atk/max_hp/mat`, e isso bastava para o Lu, cujo primeiro
	## anel dá ataque. O primeiro anel do **Lucca** dá `mmp`, `mdf`, `alcance` e
	## `luk` — **nenhum dos quatro que a marca olhava**. A cobrança ficava
	## vermelha dizendo "o que se compra não chega em campo" quando o que não
	## chegava era a compra ao campo de visão da régua.
	##
	## Régua menor que a coisa medida, desta vez na minha própria suíte: o que
	## se alarga é o que se mede, não o que se exige.
	var marca_antes := _marca_da_unidade(antes)
	var marca_dep := _marca_da_unidade(depois)
	_ok(p.pontos_gastos() > 0 and marca_antes != marca_dep,
		"e o que se compra nela chega em campo (%s -> %s)" % [marca_antes, marca_dep])
	_ok(depois.build_id == antes.build_id, "sem mexer na âncora")


## Save de antes da saída das builds (versões 3 a 7) tinha dois slots por pessoa.
## Fica a rede do slot que estava ATIVO — a que o jogador levava para a batalha —,
## e a "build" gravada dentro dele é ignorada sem derrubar a leitura.
func _teste_save_com_slots_guarda_o_ativo() -> void:
	print("\n[save com slots vira uma rede so: a do slot ativo]")
	var semente := CharacterProgress.inicial("Alan", 8)
	semente.ap_total = NodeCatalog.ap_para_niveis(8)
	semente.esferas = Esferas.cheia()
	var comprado := _comprar_qualquer(semente)
	_ok(comprado != "", "montou uma rede com um nó comprado")
	var no_ativo := semente.para_dicionario()
	no_ativo["build"] = "cinza"
	var no_guardado := CharacterProgress.inicial("Alan", 8).para_dicionario()
	no_guardado["build"] = "lamina"
	var velho := {
		"versao": 7,
		"ordem": ["Alan", "Lu"],
		"nivel": 8,
		"slots": {"Alan": [no_guardado, no_ativo]},
		"ativos": {"Alan": 1},
	}
	var f := FileAccess.open(PartyLoadout.caminho_ativo, FileAccess.WRITE)
	f.store_string(JSON.stringify(velho))
	f.close()

	var l := PartyLoadout.carregar()
	_ok(l.ordem.size() == 2, "a ordem veio do arquivo velho")
	_ok(l.progresso_de("Alan").tem(comprado),
		"a rede do slot ATIVO (o 2) é a que ficou")
	_ok(l.progresso_de("Alan").pontos_gastos() == semente.pontos_gastos(),
		"com o mesmo investimento (%d BP)" % semente.pontos_gastos())
	_ok(l.progresso_de("Lu").vazio(), "quem não tinha rede salva nasce com a rede intocada")
	## E o formato novo não traz build nenhuma de volta.
	_ok(l.salvar() == OK, "o save migrado grava")
	var texto := FileAccess.get_file_as_string(PartyLoadout.caminho_ativo)
	_ok(not texto.contains("\"build\"") and not texto.contains("\"slots\""),
		"e o arquivo novo não tem mais build nem slots")


func _teste_ordem_de_entrada_e_editavel() -> void:
	print("\n[a ordem de entrada é editável e é salva]")
	var l := PartyLoadout.sugestao()
	var primeiro := l.ordem[0]
	var segundo := l.ordem[1]
	_ok(l.trocar_posicao(0, 1), "trocar duas posições é aceito")
	_ok(l.ordem[0] == segundo and l.ordem[1] == primeiro, "e elas trocaram mesmo")
	_ok(not l.trocar_posicao(0, 99), "posição inexistente é recusada")

	## A ordem é o que decide de que ponto do mapa cada um entra, então tem de
	## chegar na party montada na mesma sequência.
	var party := UnitFactory.party_do_loadout(l)
	_ok(party[0].unit_name == segundo, "a party monta na ordem nova")
	_ok(l.salvar() == OK, "salvou")
	_ok(PartyLoadout.carregar().ordem[0] == segundo, "e a ordem voltou do arquivo")

## Percorre `NodeCatalog.HABILIDADES` inteira e confere que cada campo cai no
## vocabulário que a batalha realmente entende.
##
## Existe porque a rede cresceu de dez para dezoito habilidades escritas à mão, e
## um `"forma": "cone"` — que ninguém implementou — não daria erro nenhum: a
## habilidade simplesmente cairia no ramo padrão e acertaria um tile só, em
## silêncio, para sempre. Este teste transforma esse erro de digitação em falha.
func _teste_toda_habilidade_e_jogavel() -> void:
	print("
[toda habilidade da rede usa mecânica que existe]")
	var formas := ["unico", "cruz", "losango", "linha"]
	var alvos := ["inimigo", "aliado", "tile"]
	var tipos := ["fisico", "magico", "cura", "mp"]
	## Os sabores que `BattleFX.habilidade` trata por nome. Fora desta lista o
	## efeito ainda aparece, mas no ramo genérico — o que é um bug de acabamento,
	## não de regra, e por isso vale conferir junto.
	var efeitos := ["cura", "chama", "gelo", "eco", "terra", "arco"]

	var quantas := 0
	for sid in NodeCatalog.HABILIDADES.keys():
		var d: Dictionary = NodeCatalog.HABILIDADES[sid]
		var nome := String(d["nome"])
		var erro := ""
		if String(d["id"]) != String(sid):
			erro = "o id interno não bate com a chave"
		elif not formas.has(String(d["forma"])):
			erro = "forma '%s' não existe" % String(d["forma"])
		elif not alvos.has(String(d["alvo"])):
			erro = "alvo '%s' não existe" % String(d["alvo"])
		elif not tipos.has(String(d["tipo"])):
			erro = "tipo '%s' não existe" % String(d["tipo"])
		elif not Elements.TODOS.has(String(d["elemento"])):
			erro = "elemento '%s' não existe" % String(d["elemento"])
		elif not efeitos.has(String(d["fx"])):
			erro = "fx '%s' cai no ramo genérico" % String(d["fx"])
		elif int(d["alcance_min"]) > int(d["alcance_max"]):
			erro = "alcance mínimo maior que o máximo"
		elif float(d["poder"]) <= 0.0:
			erro = "poder zerado"
		_ok(erro == "", "%s: %s" % [nome, "ok" if erro == "" else erro])

		## E o objeto de batalha nasce com os campos preenchidos, que é o que
		## prova que a tabela e a classe continuam falando a mesma língua.
		var hab := TacticalSkill.criar(d)
		_ok(hab.nome == nome and hab.poder > 0.0,
			"  vira TacticalSkill (%s)" % hab.resumo())
		quantas += 1

	_ok(quantas >= 15, "a rede tem %d habilidades" % quantas)


## --- A rede vista de cada um dos dezesseis ------------------------------------

## Grade plana e previsível para as contas de golpe. `TacticalCombat.resolver`
## pede uma grade só para ler altura; o mapa de verdade não muda o que estes
## testes medem, e usar um mapa real amarraria a suíte ao desenho dele.
func _grade_plana() -> BattleGrid:
	var g := BattleGrid.new()
	var linhas: Array = []
	for _y in range(8):
		linhas.append("........")
	g.carregar(linhas)
	return g


## Boneco de pancada: números redondos e nenhum traço, para o dano medido vir
## da habilidade e não da identidade de quem apanha.
func _boneco() -> TacticalUnit:
	var u := TacticalUnit.new()
	u.unit_name = "Boneco"
	u.is_ally = false
	u.cell = Vector2i(1, 0)
	u.facing = Vector2i(0, -1)
	u.max_hp = 500.0
	u.hp = 500.0
	u.def = 8.0
	u.mdf = 8.0
	u.agi = 10.0
	return u


## Compra a rede INTEIRA, na marra, até não sobrar nó comprável. Devolve quantos
## nós entraram. Repete até uma passada inteira não comprar nada, porque o
## capstone só libera depois de o setor ter investimento — uma passada só o
## deixaria para trás e o teste acusaria ramo travado onde não há.
func _comprar_tudo(p: CharacterProgress) -> int:
	var g := _grafo(p.nome)
	var comprados := 0
	var andou := true
	while andou:
		andou = false
		for id in g.ordem:
			if p.tem(id):
				continue
			if p.adquirir(id) == "":
				comprados += 1
				andou = true
	return comprados


## Os ids de habilidade que ESTA roda concede.
func _ids_da_roda(g: ProgressionGraph) -> Array[String]:
	var saida: Array[String] = []
	for id in g.ordem:
		var e: Dictionary = g.no(id).get("efeito", {})
		if e.has("skill") and not saida.has(String(e["skill"])):
			saida.append(String(e["skill"]))
	return saida


## O ponto duro da missão, medido: os dezesseis chegam ao fim da rede sem ramo
## travado, e a ficha de cada um sobe de verdade por causa disso.
##
## Percorre `Identidades.HEROIS` e não uma lista escrita aqui: personagem novo
## no elenco entra no teste sozinho, que é o único jeito de este teste não
## envelhecer em silêncio.
func _teste_os_quatorze_tem_arvore_funcional() -> void:
	print("\n[os dezesseis percorrem a rede inteira e a ficha sobe]")
	## Cada um na roda DELE.
	##
	## Era a roda generica para os dezesseis, e isso deixou de descrever o jogo
	## no dia em que as arvores pessoais foram ligadas: quem tem arvore propria
	## compra nela, e a generica passou a ser o caminho de quem nao esta no
	## elenco. Medir contra a generica reprovava os dezesseis por um motivo
	## falso — "62 de 61" — que nao era defeito de ninguem, so o teste olhando
	## para a roda errada.
	var trilhas := NodeCatalog.trilhas()
	var nomes: Array = NodeCatalog.PERSONAGENS_COM_GRID
	_ok(nomes.size() == 16, "o elenco tem %d grids individuais" % nomes.size())

	var falharam: Array[String] = []
	var sem_ganho: Array[String] = []
	for i in range(nomes.size()):
		var nome := String(nomes[i])
		## Cada um entra por uma trilha diferente, em rodízio: assim as três
		## entradas são exercitadas sem multiplicar o teste por três.
		var trilha := String(trilhas[i % trilhas.size()])
		var p := CharacterProgress.inicial(nome, 200, trilha)
		p.ap_total = NodeCatalog.ap_para_niveis(200)
		p.esferas = Esferas.cheia()
		var g := _grafo(nome)
		var custo_total := 0
		for id in g.ordem:
			custo_total += g.custo(id)
		_comprar_tudo(p)
		if p.adquiridos.size() != g.ordem.size():
			falharam.append("%s (%d de %d)" % [
				nome, p.adquiridos.size(), g.ordem.size()])
			continue

		## Conta de passos: o gasto tem de ser a rede inteira menos o núcleo e a
		## entrada, que nascem pisados. Fecha a porta para nó de graça por engano.
		var esperado := custo_total - g.custo(p._entrada()) - g.custo(NodeCatalog.NUCLEO)
		if p.pontos_gastos() != esperado:
			falharam.append("%s gastou %d, esperado %d" % [
				nome, p.pontos_gastos(), esperado])
			continue

		var cru := UnitFactory.do_personagem(nome, 200,null)
		var cheio := UnitFactory.do_personagem(nome, 200,p)

		## Cobra o que ESTA arvore promete, e nao uma lista fixa de oito.
		##
		## Antes exigia que os oito atributos, o passo e o alcance subissem
		## todos. Isso descrevia a roda generica, que tem de tudo — e reprovava
		## toda arvore pessoal, que e FOCADA de proposito: a do Kobbin mexe em
		## def, mhp, mdf e atk, e nao em magia nenhuma. Exigir que a magia dele
		## subisse seria cobrar da arvore o oposto do que ela existe para ser.
		##
		## Entao o teste le da propria roda quais atributos ela concede e cobra
		## esses. Uma arvore que promete cinco coisas e entrega quatro reprova;
		## uma que promete quatro e entrega quatro passa.
		var prometidos := {}
		for id in g.ordem:
			var e: Dictionary = g.no(id).get("efeito", {})
			if e.has("stat"):
				prometidos[String(e["stat"])] = true
		var campo := {
			"atk": [cru.atk, cheio.atk], "def": [cru.def, cheio.def],
			"mat": [cru.mat, cheio.mat], "mdf": [cru.mdf, cheio.mdf],
			"mhp": [cru.max_hp, cheio.max_hp], "mmp": [cru.max_mp, cheio.max_mp],
			"agi": [cru.agi, cheio.agi], "luk": [cru.luk, cheio.luk],
			"move_range": [cru.move_range, cheio.move_range],
			"attack_range": [cru.attack_range, cheio.attack_range],
		}
		var subiu := true
		for stat: String in prometidos:
			if not campo.has(stat):
				continue
			if float(campo[stat][1]) <= float(campo[stat][0]):
				subiu = false
		## E as habilidades DESTA roda chegam todas — comparadas por ID, e não
		## por CONTAGEM.
		##
		## A contagem (`cru + roda`) quebrou em 23/09/2026, quando o Lucca passou
		## a chegar ao campo já com a primeira invocação: aquele id aparece na
		## roda dele também, e a fábrica não o repete. Somar os dois números
		## exigia 17 de quem tem 16 certos. Por id, a pergunta certa é feita: o
		## kit cheio é o do cru MAIS o da roda, sem nada faltando e sem repetido.
		var esperados := {}
		for s_cru: TacticalSkill in cru.skills:
			esperados[s_cru.id] = true
		for id_roda: String in _ids_da_roda(g):
			esperados[id_roda] = true
		var tem := {}
		var repetida := false
		for s_cheio: TacticalSkill in cheio.skills:
			if tem.has(s_cheio.id):
				repetida = true
			tem[s_cheio.id] = true
		if repetida or tem.size() != esperados.size() or cheio.skills.size() != tem.size():
			subiu = false
		for id_esperado: String in esperados:
			if not tem.has(id_esperado):
				subiu = false
		if not subiu:
			sem_ganho.append(nome)

	_ok(falharam.is_empty(), "todos os %d fecham a arvore inteira deles%s" % [
		nomes.size(),
		"" if falharam.is_empty() else " — falharam: " + ", ".join(falharam)])
	_ok(sem_ganho.is_empty(),
		"e tudo que cada arvore promete chega na ficha%s" % [
			"" if sem_ganho.is_empty() else " — sem ganho: " + ", ".join(sem_ganho)])


## Todo nó comprado tem de mover um número. Não confere que o nó existe — mede
## o antes e o depois na unidade montada pelo mesmo caminho que a batalha usa.
func _teste_todo_no_rende_numero_medido() -> void:
	print("\n[cada nó da rede move um número da unidade em campo]")
	var g := _grafo()
	## Cobaia sem traço nenhum: um nome fora de `Identidades` não recebe
	## assinatura nem traço, então o que muda na ficha só pode ser o nó.
	var base := _novo(NodeCatalog.TRILHA_PADRAO, 40)
	var limpo := UnitFactory.do_personagem("Cobaia", 40,base)

	var mudos: Array[String] = []
	var conferidos := 0
	for id in g.ordem:
		if id == NodeCatalog.NUCLEO or base.tem(id):
			continue
		var d := g.no(id)
		var e: Dictionary = d.get("efeito", {})
		var p := _novo(NodeCatalog.TRILHA_PADRAO, 40)
		p.adquiridos.append(id)
		var com := UnitFactory.do_personagem("Cobaia", 40,p)
		conferidos += 1

		if e.has("stat"):
			## Nó de atributo: a diferença tem de ser EXATA, não só diferente.
			var delta := _delta_de_stat(limpo, com, String(e["stat"]))
			if delta != int(e["valor"]):
				mudos.append("%s: %s mudou %d, devia mudar %d" % [
					id, String(e["stat"]), delta, int(e["valor"])])
		elif e.has("skill"):
			var hab: Dictionary = NodeCatalog.habilidade_do_grid(String(e["skill"]))
			if com.skills.size() != limpo.skills.size() + 1:
				mudos.append("%s: a habilidade não entrou na lista" % id)
			elif String(hab["tipo"]) != "cura" \
					and _dano_maximo(com.skills.back(), com) <= 0.0:
				mudos.append("%s: a habilidade não tira vida de ninguém" % id)
			elif String(hab["tipo"]) == "cura" and float(hab["poder"]) <= 0.0:
				mudos.append("%s: a cura não repõe nada" % id)
		elif e.has("passiva"):
			if not _ficha_mudou(limpo, com):
				mudos.append("%s: a passiva não mexe em número nenhum" % id)
		else:
			mudos.append("%s: nó sem efeito declarado" % id)

	_ok(conferidos == g.ordem.size() - 1 - (base.adquiridos.size() - 1),
		"mediu os %d nós compráveis da rede" % conferidos)
	_ok(mudos.is_empty(), "todos rendem número%s" % (
		"" if mudos.is_empty() else " — mudos: " + "; ".join(mudos)))


func _delta_de_stat(antes: TacticalUnit, depois: TacticalUnit, stat: String) -> int:
	match stat:
		"mhp": return int(depois.max_hp) - int(antes.max_hp)
		"mmp": return int(depois.max_mp) - int(antes.max_mp)
		"atk": return int(depois.atk) - int(antes.atk)
		"def": return int(depois.def) - int(antes.def)
		"mat": return int(depois.mat) - int(antes.mat)
		"mdf": return int(depois.mdf) - int(antes.mdf)
		"agi": return int(depois.agi) - int(antes.agi)
		"luk": return int(depois.luk) - int(antes.luk)
		"mobilidade": return depois.move_range - antes.move_range
		"alcance": return depois.attack_range - antes.attack_range
	return 0


func _ficha_mudou(antes: TacticalUnit, depois: TacticalUnit) -> bool:
	if antes.skills.is_empty() or depois.skills.is_empty():
		return true
	return (depois.max_hp != antes.max_hp or depois.max_mp != antes.max_mp
		or depois.atk != antes.atk or depois.def != antes.def
		or depois.mat != antes.mat or depois.mdf != antes.mdf
		or depois.agi != antes.agi or depois.luk != antes.luk
		or depois.move_range != antes.move_range
		or depois.attack_range != antes.attack_range
		or depois.skills[0].custo_mp != antes.skills[0].custo_mp
		or depois.skills[0].alcance_max != antes.skills[0].alcance_max
		or depois.skills[0].recarga != antes.skills[0].recarga)


## Maior dano que a habilidade consegue tirar de um boneco em doze rolagens.
## Doze e não uma porque o golpe físico pode errar, e teste que reprova por azar
## de dado é pior que teste nenhum.
func _dano_maximo(s: TacticalSkill, quem: TacticalUnit) -> float:
	var grade := _grade_plana()
	var alvo := _boneco()
	quem.cell = Vector2i(0, 0)
	quem.facing = Vector2i(1, 0)
	var rng := RandomNumberGenerator.new()
	var maior := 0.0
	for i in range(12):
		rng.seed = 4321 + i
		var golpe := TacticalCombat.resolver(grade, quem, alvo, s.poder,
			s.tipo == "magico", rng, s.elemento)
		maior = maxf(maior, golpe.dano)
	return maior


## O que um nó cobra desde 22/09/2026: UM passo no tabuleiro e UMA esfera do
## tipo do efeito dele. Antes o custo saía do anel, em BP, e crescia para fora;
## agora o que cresce é o AP de cada passo (`NodeCatalog.ap_para_niveis`), e o
## que separa um nó caro de um barato é QUAL esfera ele pede.
func _teste_o_no_custa_um_passo_e_uma_esfera() -> void:
	print("\n[todo nó custa um passo, e a esfera sai do efeito dele]")
	var g := _grafo()
	var fora: Array[String] = []
	var sem_esfera: Array[String] = []
	for id in g.ordem:
		## O núcleo é o único de graça: ninguém anda até ele, todo mundo começa
		## em cima dele.
		if id != NodeCatalog.NUCLEO and g.custo(id) != NodeCatalog.CUSTO_EM_NIVEIS:
			fora.append("%s custa %d" % [id, g.custo(id)])
		var efeito: Dictionary = g.no(id).get("efeito", {})
		var esperada := Esferas.do_efeito(efeito)
		if g.esfera(id) != esperada:
			sem_esfera.append("%s pede %s, devia pedir %s" % [id, g.esfera(id), esperada])
		if not efeito.is_empty() and g.esfera(id) == "":
			sem_esfera.append("%s não pede esfera nenhuma" % id)
	_ok(fora.is_empty(), "todo nó custa um passo%s" % (
		"" if fora.is_empty() else " — fora: " + ", ".join(fora)))
	_ok(sem_esfera.is_empty(), "e a esfera de cada um sai do efeito%s" % (
		"" if sem_esfera.is_empty() else " — " + ", ".join(sem_esfera)))

	## E o mapa de efeito para esfera tem de ser o do pedido do cliente, e não
	## um "tudo é Velocidade" que passaria na conta de cima.
	_ok(Esferas.do_efeito({"skill": "x"}) == Esferas.HABILIDADE
		and Esferas.do_efeito({"passiva": "y"}) == Esferas.HABILIDADE,
		"técnica e passiva pedem Esfera de Habilidade")
	_ok(Esferas.do_efeito({"stat": "atk", "valor": 3}) == Esferas.FORCA
		and Esferas.do_efeito({"stat": "mat", "valor": 3}) == Esferas.MAGIA
		and Esferas.do_efeito({"stat": "def", "valor": 3}) == Esferas.DEFESA
		and Esferas.do_efeito({"stat": "agi", "valor": 3}) == Esferas.VELOCIDADE,
		"Golpe, Arcano, Guarda e Presteza pedem cada um a sua")
	_ok(Esferas.do_efeito({}) == "", "e o núcleo, que não faz nada, não pede nada")

	## O núcleo e a entrada nascem pisados: é o que dá vizinho ao primeiro nó.
	var p := _novo()
	_ok(p.pontos_gastos() == 0 and p.adquiridos.size() == 2,
		"a rede nova tem o núcleo e a entrada, e nenhum passo dado")


## --- As dezesseis arvores pessoais -------------------------------------------

## Nenhuma arvore e igual a outra, e nenhum anel repete atributo.
##
## As duas coisas sao a mesma regra vista de longe e de perto. De longe: se duas
## pessoas tem a mesma arvore, uma delas nao precisava existir. De perto: se um
## anel traz o MESMO atributo duas vezes, aqueles dois nos nao sao escolha — sao
## um no com o preco dobrado, e o jogador que percebe se sente enganado.
##
## O segundo caso ja aconteceu nesta passada. A primeira geracao das arvores
## usava dois atributos principais mais um preenchimento fixo de `mhp`, e em
## Kobbin e Juka, que ja tinham `mhp` como secundario, o anel saiu com `mhp`
## duas vezes. Este teste existe porque o defeito ja nasceu uma vez.
## A roda de cada um sai da ARMA de cada um, e a cura fica com quem parece curar.
##
## Regra do cliente, dita com todas as letras: "faca as habilidades unicas
## baseadas nas armas que carregam", e "os que tem aparencia de curandeiro que
## tenham habilidades unicas de curandeiro". Duas metades, e as duas sao
## testaveis — nao a poesia do nome, mas a forma da coisa.
##
## O que este teste NAO responde, e vale dizer antes de perguntarem: se "Sabre
## de Espuma" soa como sabre. Isso e leitura, e leitura e do cliente. O que ele
## responde e o que a leitura precisa para nem comecar: que a roda entrega cinco
## habilidades, que todas as cinco levem o nome do dono no id, e que a cura de
## forca cheia esteja exatamente com os dois que o desenho marca.
##
## A metade que mais importa e a NEGATIVA. Que Lu e Tico curem, qualquer olhada
## na tela mostra; que mais ninguem cure e o que faz as duas serem uma escolha
## de formacao, e isso nao aparece olhando — aparece quando o decimo primeiro
## personagem ganha uma cura "so para arredondar a arvore dele" e ninguem nota.
func _teste_a_arvore_sai_da_arma() -> void:
	print("
[a roda de cada um sai da arma de cada um]")

	## O id de toda habilidade da roda comeca pelo nome do dono, em minusculas e
	## sem acento. Nao e capricho de nomenclatura: e o que faz uma habilidade
	## trocada de arvore aparecer na leitura do arquivo, em vez de so no jogo.
	var fora_do_dono: Array[String] = []
	var contagem_errada: Array[String] = []
	for quem: String in NodeCatalog.ARVORES:
		var prefixo := _prefixo_de(quem)
		var quantas := 0
		for aneis: Array in NodeCatalog.ARVORES[quem]:
			for spec: Array in aneis:
				if spec.size() < 2 or String(spec[0]) != "skill":
					continue
				quantas += 1
				if not String(spec[1]).begins_with(prefixo + "_"):
					fora_do_dono.append("%s: %s" % [quem, String(spec[1])])
		## Cinco por roda. O Bill tinha sete, e em 16/09/2026 o cliente o trouxe
		## de volta para cinco, como os outros.
		## O Lucca e a excecao declarada: em 12/09/2026 o cliente pediu a lista
		## INTEIRA de invocacoes do Summoner de Tactics, que sao dezesseis, e
		## confirmou em 16/09/2026. A excecao esta escrita como NUMERO e nao como
		## "pula o Lucca" — e ela so fecha porque `HABILIDADES_POR_ANEL` reparte as
		## dezesseis sem esticar anel nenhum.
		var esperado := 5
		if quem == "Lucca":
			esperado = 16
		if quantas != esperado:
			contagem_errada.append("%s tem %d, esperado %d" % [quem, quantas, esperado])
	_ok(contagem_errada.is_empty(),
		"toda roda pessoal entrega cinco habilidades, e o Lucca dezesseis%s" % (
			"" if contagem_errada.is_empty() else " — " + ", ".join(contagem_errada)))
	_ok(fora_do_dono.is_empty(), "e toda uma delas leva o nome do dono%s" % (
		"" if fora_do_dono.is_empty() else " — " + ", ".join(fora_do_dono)))

	## E a cura de forca cheia esta com quem o desenho marca, e so com eles.
	##
	## A ASSINATURA conta também. Esta checagem olhava só as rodas, e as
	## assinaturas passavam por fora: a do Tico curava 1,35 a quatro casas e a da
	## MV 1,00, com o teste dizendo que só o Reger curava.
	##
	## E a regra ficou mais dura por decisão do cliente (12/09/2026): "apenas o
	## Reger terá magia de cura", valendo para todos. Não é mais só a cura de
	## força cheia que fica com os curandeiros — é QUALQUER `tipo: "cura"`. Quem
	## protege sem curar usa `tipo: "mp"` com condição (guarda, bênção).
	var sem_cura: Array[String] = []
	var cura_demais: Array[String] = []
	var qualquer_cura: Array[String] = []
	for quem2: String in NodeCatalog.PERSONAGENS_COM_GRID:
		var curas := 0
		var todas: Array[String] = []
		var fontes: Array[Dictionary] = []
		for aneis2: Array in NodeCatalog.ARVORES[quem2]:
			for spec2: Array in aneis2:
				if spec2.size() < 2 or String(spec2[0]) != "skill":
					continue
				var h: Dictionary = NodeCatalog.habilidade_do_grid(String(spec2[1]))
				h["_origem"] = String(spec2[1])
				fontes.append(h)
		var ass2: Dictionary = (Identidades.HEROIS.get(quem2, {}) as Dictionary).get("assinatura", {})
		if not ass2.is_empty():
			var copia := ass2.duplicate()
			copia["_origem"] = "assinatura " + String(ass2.get("nome", "?"))
			fontes.append(copia)
		for h2: Dictionary in fontes:
			if String(h2.get("tipo", "")) != "cura":
				continue
			todas.append(String(h2["_origem"]))
			if float(h2.get("poder", 0.0)) >= Identidades.CURA_DE_VERDADE:
				curas += 1
		var declarado: bool = Identidades.CURANDEIROS.has(quem2)
		if declarado and curas < 1:
			sem_cura.append(quem2)
		if not declarado and curas > 0:
			cura_demais.append("%s tem %d" % [quem2, curas])
		if not declarado and not todas.is_empty():
			qualquer_cura.append("%s: %s" % [quem2, ", ".join(todas)])
	_ok(sem_cura.is_empty(), "quem se le como curandeiro cura de verdade%s" % (
		"" if sem_cura.is_empty() else " — sem cura: " + ", ".join(sem_cura)))
	_ok(cura_demais.is_empty(), "e mais ninguem carrega cura de forca cheia, na roda ou na assinatura%s" % (
		"" if cura_demais.is_empty() else " — " + ", ".join(cura_demais)))
	_ok(qualquer_cura.is_empty(), "e fora dos curandeiros nao existe cura de forca nenhuma%s" % (
		"" if qualquer_cura.is_empty() else " — " + "; ".join(qualquer_cura)))

	## E os declarados existem mesmo. Um nome escrito errado aqui desligaria as
	## duas checagens de cima em silencio — a lista simplesmente nao casaria com
	## ninguem, e "nenhum curandeiro sem cura" passaria por vacuidade.
	var fantasmas: Array[String] = []
	for quem3: String in Identidades.CURANDEIROS:
		if not NodeCatalog.ARVORES.has(String(quem3)):
			fantasmas.append(String(quem3))
	_ok(fantasmas.is_empty(), "todo curandeiro declarado esta no elenco%s" % (
		"" if fantasmas.is_empty() else " — " + ", ".join(fantasmas)))


## O prefixo de id que a roda de alguem usa: o nome em minusculas, sem acento.
func _prefixo_de(quem: String) -> String:
	## O nome exibido e Bradesko, mas os ids antigos usam `bradesco_`; manter o
	## prefixo evita quebrar saves que ja compraram essas habilidades.
	if quem == "Bradesko":
		return "bradesco"
	var saida := ""
	for i in range(quem.length()):
		var c := quem[i].to_lower()
		saida += _SEM_ACENTO.get(c, c)
	return saida


const _SEM_ACENTO := {
	"á": "a", "à": "a", "â": "a", "ã": "a", "é": "e", "ê": "e", "í": "i",
	"ó": "o", "ô": "o", "õ": "o", "ú": "u", "ç": "c",
}


func _teste_as_quatorze_arvores_pessoais() -> void:
	print("\n[as dezesseis arvores pessoais ativas]")

	var faltando: Array[String] = []
	for quem: String in NodeCatalog.PERSONAGENS_COM_GRID:
		if not NodeCatalog.tem_grid_pessoal(quem):
			faltando.append(quem)
	_ok(faltando.is_empty(), "os dezesseis tem arvore propria%s" % (
		"" if faltando.is_empty() else " — faltam: " + ", ".join(faltando)))

	var papeis_oficiais := {
		"Alan": ["DPS Ranged", "Machinista"], "Bill": ["Healer", "Sage"],
		"Bradesko": ["DPS Mágico", "Aritmético"],
		"Gabideus": ["Tank", "Marauder de Retalhação"],
		"Juka": ["DPS Ranged", "Atirador"], "Kobbin": ["DPS Ranged", "Orador"],
		"Léo": ["Tank", "Paladino Muralha"], "Lu": ["DPS Físico", "Ladino"],
		"Lucca": ["DPS Mágico", "Invocador"],
		"MV": ["DPS Físico", "Cavaleiro Sagrado"],
		"Niwa": ["DPS Físico", "Samurai"], "Reger": ["Healer", "White Mage"],
		"Ronin": ["DPS Físico", "Lancer"],
		"Thauan": ["Suporte", "Bardo de Suporte"],
		"Tico": ["DPS Físico", "Monge"],
		"Mirim": ["Alquimista", "Alquimista"],
	}
	var papel_errado: Array[String] = []
	for quem: String in papeis_oficiais:
		var esperado: Array = papeis_oficiais[quem]
		if NodeCatalog.categoria_do_grid(quem) != String(esperado[0]) \
				or NodeCatalog.classe_do_grid(quem) != String(esperado[1]):
			papel_errado.append(quem)
	_ok(papel_errado.is_empty(), "os 16 papeis oficiais estao no grid%s" % (
		"" if papel_errado.is_empty() else " — errados: " + ", ".join(papel_errado)))

	var sem_ajuste: Array[String] = []
	for quem: String in NodeCatalog.ARVORES:
		for antigo_anel: Array in NodeCatalog.ARVORES[quem]:
			for spec: Array in antigo_anel:
				if spec.size() >= 2 and String(spec[0]) == "skill" \
						and not NodeCatalog.AJUSTES_DE_IDENTIDADE.has(String(spec[1])):
					sem_ajuste.append("%s:%s" % [quem, String(spec[1])])
	_ok(sem_ajuste.is_empty(), "as 80 tecnicas pessoais seguem a identidade oficial%s" % (
		"" if sem_ajuste.is_empty() else " — faltam: " + ", ".join(sem_ajuste)))

	## Assinatura da arvore: o conteudo inteiro, em texto. Duas iguais sao a
	## mesma arvore com outro nome na porta.
	var vistas := {}
	var repetidas: Array[String] = []
	for quem: String in NodeCatalog.PERSONAGENS_COM_GRID:
		var arvore_gerada: Array = []
		for a in range(1, NodeCatalog.ARVORE_ANEIS.size()):
			arvore_gerada.append(NodeCatalog.conteudo_pessoal(quem, a))
		var chave := str(arvore_gerada)
		if vistas.has(chave):
			repetidas.append("%s=%s" % [quem, vistas[chave]])
		vistas[chave] = quem
	_ok(repetidas.is_empty(), "nenhuma arvore e igual a outra%s" % (
		"" if repetidas.is_empty() else " — " + ", ".join(repetidas)))

	var anel_sujo: Array[String] = []
	for quem: String in NodeCatalog.PERSONAGENS_COM_GRID:
		for a in range(1, NodeCatalog.ARVORE_ANEIS.size()):
			var stats := {}
			var conteudo := NodeCatalog.conteudo_pessoal(quem, a)
			if conteudo.size() != int(NodeCatalog.ARVORE_ANEIS[a]):
				anel_sujo.append("%s anel %d: tamanho %d" % [quem, a, conteudo.size()])
			for spec: Array in conteudo:
				if spec.size() < 2 or String(spec[0]) == "skill" \
						or String(spec[0]) == "passiva":
					continue
				var st := String(spec[1])
				if stats.has(st):
					anel_sujo.append("%s anel %d: %s" % [quem, a, st])
				stats[st] = true
	_ok(anel_sujo.is_empty(), "nenhum anel repete o mesmo atributo%s" % (
		"" if anel_sujo.is_empty() else " — " + ", ".join(anel_sujo)))

	var geometrias := {}
	var formatos_repetidos: Array[String] = []
	for quem: String in NodeCatalog.PERSONAGENS_COM_GRID:
		var assinatura: Array = []
		for a in range(1, NodeCatalog.ARVORE_ANEIS.size()):
			for i in range(int(NodeCatalog.ARVORE_ANEIS[a])):
				var p := NodeCatalog.posicao_pessoal(quem, a, i, int(NodeCatalog.ARVORE_ANEIS[a]))
				assinatura.append(Vector2(roundf(p.x * 10.0) / 10.0, roundf(p.y * 10.0) / 10.0))
		var chave := str(assinatura)
		if geometrias.has(chave):
			formatos_repetidos.append("%s=%s" % [quem, geometrias[chave]])
		geometrias[chave] = quem
	_ok(formatos_repetidos.is_empty(), "os dezesseis formatos sao diferentes%s" % (
		"" if formatos_repetidos.is_empty() else " — " + ", ".join(formatos_repetidos)))

	## Habilidade pessoal e de UMA pessoa so.
	var dono := {}
	var compartilhadas: Array[String] = []
	for quem: String in NodeCatalog.PERSONAGENS_COM_GRID:
		for a in range(1, NodeCatalog.ARVORE_ANEIS.size()):
			for spec: Array in NodeCatalog.conteudo_pessoal(quem, a):
				if spec.size() >= 2 and String(spec[0]) == "skill":
					var sid := String(spec[1])
					if dono.has(sid):
						compartilhadas.append("%s: %s e %s" % [sid, dono[sid], quem])
					dono[sid] = quem
	_ok(compartilhadas.is_empty(), "nenhuma habilidade pessoal tem dois donos%s" % (
		"" if compartilhadas.is_empty() else " — " + ", ".join(compartilhadas)))

	## E a roda monta e e CONEXA: da para andar do nucleo a qualquer no.
	var quebradas: Array[String] = []
	for quem: String in NodeCatalog.PERSONAGENS_COM_GRID:
		var g := ProgressionGraph.obter(quem)
		var vistos := {NodeCatalog.NUCLEO: true}
		var fila: Array[String] = [NodeCatalog.NUCLEO]
		while not fila.is_empty():
			for v: String in g.vizinhos(fila.pop_front()):
				if not vistos.has(v):
					vistos[v] = true
					fila.append(v)
		if vistos.size() != g.nos.size():
			quebradas.append("%s (%d de %d)" % [quem, vistos.size(), g.nos.size()])
	_ok(quebradas.is_empty(), "toda arvore e conexa a partir do nucleo%s" % (
		"" if quebradas.is_empty() else " — " + ", ".join(quebradas)))


func _teste_tico_e_niwa_ficam_para_depois() -> void:
	print("\n[Tico e Niwa tambem usam grids individuais]")
	for quem: String in ["Tico", "Niwa"]:
		_ok(NodeCatalog.tem_grid_pessoal(quem), "%s tem grid proprio" % quem)
		_ok(ProgressionGraph.obter(quem) != ProgressionGraph.obter(),
			"%s nao cai na rede generica" % quem)


## A arvore se conquista BATALHANDO, e a conta agora tem duas metades: os
## passos (AP) e as esferas.
##
## Nao "compravel inteira", e a diferenca e o desenho todo: arvore que se
## completa deixa de ser escolha e vira lista de compras. O que se cobra:
##
##   1. a PRIMEIRA tecnica cabe no que o heroi ja tem ao abrir o jogo — a
##      primeira decisao acontece antes da primeira batalha, e e ela que ensina
##      o sistema;
##   2. o REMATE nao cabe: pede batalha, e bastante;
##   3. a arvore INTEIRA nao cabe na bolsa de esferas inicial, senao o segundo
##      recurso nao existiria de verdade.
##
## Ate 19/09/2026 isto era medido em BP por nivel. O cliente trocou a
## progressao pelo tabuleiro do FFX em 22/09, e o teste passou a medir PASSOS e
## AP — a mesma pergunta, na moeda nova.
const BICHOS_POR_BATALHA := 5

func _teste_arvore_se_conquista_batalhando() -> void:
	print("\n[a arvore se conquista batalhando, e cabe na campanha]")
	var inicio := NodeCatalog.NIVEIS_DE_GRID_INICIAIS
	var comum := load("res://data/enemies/Eco_Comum.tres") as EnemyData
	var ap_de_uma_batalha := NodeCatalog.ap_de_inimigo(comum) * BICHOS_POR_BATALHA

	var sem_primeira: Array[String] = []
	var cedo: Array[String] = []
	var batalhas_do_remate := 1 << 30
	for quem: String in NodeCatalog.PERSONAGENS_COM_GRID:
		var g := ProgressionGraph.obter(quem)
		if _custo_ate_tecnica(g) > inicio:
			sem_primeira.append(quem)
		var ate_o_fim := _custo_ate_anel(g, NodeCatalog.ARVORE_ANEIS.size() - 1)
		if ate_o_fim <= inicio:
			cedo.append("%s custa %d" % [quem, ate_o_fim])
		var ap := NodeCatalog.ap_para_niveis(maxi(0, ate_o_fim - inicio))
		batalhas_do_remate = mini(batalhas_do_remate,
			int(ceil(float(ap) / float(ap_de_uma_batalha))))
	_ok(sem_primeira.is_empty(), "a primeira técnica cabe nos %d passos iniciais%s" % [
		inicio, "" if sem_primeira.is_empty() else " — sem: " + ", ".join(sem_primeira)])
	_ok(cedo.is_empty(), "o remate NÃO cabe neles: é preciso batalhar%s" % (
		"" if cedo.is_empty() else " — " + ", ".join(cedo)))
	## Duas batalhas é pouco? É o caminho mais CURTO até a borda, e ele ainda
	## pede cinco nós do setor (`EXIGENCIA_CAPSTONE`) e as esferas de cada um.
	## O peso da rede está na árvore inteira, medida logo abaixo, e não neste
	## único fio até a borda.
	_ok(batalhas_do_remate >= 2,
		"e o remate mais barato ainda pede %d batalhas de abertura" % batalhas_do_remate)

	## A arvore inteira: passos e esferas. Nenhum dos dois pode chegar pronto.
	var bolsa := Esferas.inicial()
	var faltam: Array[String] = []
	var batalhas_da_arvore := 0
	for quem2: String in NodeCatalog.PERSONAGENS_COM_GRID:
		var g2 := ProgressionGraph.obter(quem2)
		var passos := 0
		var pedidas := {}
		for id: String in g2.nos:
			if id == NodeCatalog.NUCLEO:
				continue
			passos += g2.custo(id)
			var qual := g2.esfera(id)
			if qual != "":
				pedidas[qual] = int(pedidas.get(qual, 0)) + 1
		for tipo: String in pedidas:
			if int(pedidas[tipo]) > Esferas.quantas(bolsa, tipo):
				faltam.append(quem2)
				break
		var ap2 := NodeCatalog.ap_para_niveis(maxi(0, passos - inicio))
		batalhas_da_arvore = maxi(batalhas_da_arvore,
			int(ceil(float(ap2) / float(ap_de_uma_batalha))))
	_ok(faltam.size() == NodeCatalog.PERSONAGENS_COM_GRID.size(),
		"nenhuma árvore inteira cabe nas esferas do começo (%d de %d)" % [
			faltam.size(), NodeCatalog.PERSONAGENS_COM_GRID.size()])
	_ok(batalhas_da_arvore >= 20,
		"e a árvore inteira pede %d batalhas de abertura" % batalhas_da_arvore)


## Caminho mais barato do nucleo ate a tecnica mais proxima.
func _custo_ate_tecnica(g: ProgressionGraph) -> int:
	var dist := {NodeCatalog.NUCLEO: 0}
	var fila: Array[String] = [NodeCatalog.NUCLEO]
	var melhor := 1 << 30
	while not fila.is_empty():
		fila.sort_custom(func(a, b): return int(dist[a]) < int(dist[b]))
		var atual: String = fila.pop_front()
		var d: int = dist[atual]
		if (g.no(atual).get("efeito", {}) as Dictionary).has("skill"):
			melhor = mini(melhor, d)
			continue
		for v: String in g.vizinhos(atual):
			var nd: int = d + g.custo(v)
			if nd < int(dist.get(v, 1 << 30)):
				dist[v] = nd
				fila.append(v)
	return melhor


## Caminho mais barato do nucleo ate qualquer no de um anel.
func _custo_ate_anel(g: ProgressionGraph, anel: int) -> int:
	var dist := {NodeCatalog.NUCLEO: 0}
	var fila: Array[String] = [NodeCatalog.NUCLEO]
	var melhor := 1 << 30
	while not fila.is_empty():
		fila.sort_custom(func(a, b): return int(dist[a]) < int(dist[b]))
		var atual: String = fila.pop_front()
		var d: int = dist[atual]
		if int(g.no(atual).get("anel", 0)) == anel:
			melhor = mini(melhor, d)
			continue
		for v: String in g.vizinhos(atual):
			var nd: int = d + g.custo(v)
			if nd < int(dist.get(v, 1 << 30)):
				dist[v] = nd
				fila.append(v)
	return melhor


## Arma e no nao podem dar o mesmo bonus pelo mesmo preco.
##
## Os dois gastam o mesmo recurso do jogador e sao pagos pela mesma economia. Se
## um no do anel 1 (1 BP) da +3 ATK e a arma de grau 1 tambem da +3 ATK sem
## custar BP nenhum, o no deixou de ser escolha: e o que sobra quando nao ha
## arma.
##
## O que se cobra e a coincidencia EXATA no degrau mais barato — mesmo atributo,
## mesmo valor. Arma de grau alto pode e deve dar mais que um no de anel baixo;
## isso e progressao, nao repeticao.
func _teste_arma_e_no_nao_repetem_o_bonus() -> void:
	print("\n[arma e no nao dao o mesmo bonus pelo mesmo preco]")

	var de_arma := {}
	for id: String in Armory.ids():
		var info := Armory.info(id)
		if int(info.get("grau", 1)) != 1:
			continue
		for st: String in ["atk", "def", "mat", "mdf", "agi", "luk", "mhp", "mmp"]:
			if info.has(st):
				de_arma["%s=%d" % [st, int(info[st])]] = String(info.get("nome", id))

	var colisoes: Array[String] = []
	for quem: String in NodeCatalog.PERSONAGENS_COM_GRID:
		for spec: Array in NodeCatalog.conteudo_pessoal(quem, 1):
			if spec.size() < 3 or String(spec[0]) == "skill" \
					or String(spec[0]) == "passiva":
				continue
			var chave := "%s=%d" % [String(spec[1]), int(spec[2])]
			if de_arma.has(chave):
				colisoes.append("%s: %s == %s" % [quem, chave, de_arma[chave]])
	_ok(colisoes.is_empty(),
		"nenhum no de anel 1 repete o bonus de uma arma de grau 1%s" % (
			"" if colisoes.is_empty() else " — " + ", ".join(colisoes)))


## Toda habilidade tem MP, e o DONO consegue pagar.
##
## A primeira metade e a que ja falhou neste projeto: oito familias de inimigo
## entraram no jogo com `mmp = 0` e habilidade declarada — uma jogada que nunca
## acontecia. Custo zero e o outro lado do mesmo defeito: habilidade de graca
## nao e escolha, e usada sempre.
##
## A segunda metade e a que faltava, e e o motivo de este teste existir na
## divisao de Balanco e nao na de Personagens: nao basta a habilidade custar MP,
## o dono precisa TER esse MP. Habilidade que custa mais do que o dono carrega e
## um no comprado que nunca vira jogada — o mesmo estrago, pelo caminho oposto.
func _teste_toda_habilidade_pessoal_tem_mp() -> void:
	print("\n[toda habilidade pessoal tem MP, e o dono paga]")

	var sem_mp: Array[String] = []
	for quem: String in NodeCatalog.PERSONAGENS_COM_GRID:
		for aneis: Array in NodeCatalog.ARVORES[quem]:
			for spec: Array in aneis:
				if spec.size() < 2 or String(spec[0]) != "skill":
					continue
				var h: Dictionary = NodeCatalog.habilidade_do_grid(String(spec[1]))
				if float(h.get("custo_mp", 0.0)) <= 0.0:
					sem_mp.append(String(spec[1]))
	## "DA RODA", e nao "pessoal": esta varredura passeia por
	## `NodeCatalog.ARVORES`, que sao os ANEIS, e nunca toca o NUCLEO. Desde
	## 25/10/2026 o nucleo concede o degrau de custo zero, de modo que a frase
	## "nenhuma habilidade pessoal e de graca" passou a ser FALSA na unidade
	## montada enquanto esta cobranca continuava verde. O escopo agora esta no
	## texto, e o degrau tem cobranca propria logo abaixo.
	_ok(sem_mp.is_empty(), "nenhuma habilidade da RODA e de graca%s" % (
		"" if sem_mp.is_empty() else " — " + ", ".join(sem_mp)))

	var l := PartyLoadout.sugestao()
	var pobres: Array[String] = []
	for quem: String in NodeCatalog.PERSONAGENS_COM_GRID:
		var u := UnitFactory.do_personagem(quem, l.nivel, l.progresso_de(quem))
		var caro := 0.0
		var nome_caro := ""
		for aneis: Array in NodeCatalog.ARVORES[quem]:
			for spec: Array in aneis:
				if spec.size() >= 2 and String(spec[0]) == "skill":
					var h: Dictionary = NodeCatalog.habilidade_do_grid(String(spec[1]))
					if float(h.get("custo_mp", 0.0)) > caro:
						caro = float(h["custo_mp"])
						nome_caro = String(h["nome"])
		if caro > u.max_mp:
			pobres.append("%s tem %d MP e %s custa %d"
				% [quem, int(u.max_mp), nome_caro, int(caro)])
	_ok(pobres.is_empty(), "e todo dono paga a mais cara da propria arvore%s" % (
		"" if pobres.is_empty() else " — " + ", ".join(pobres)))


## Quantas habilidades distintas uma roda entrega.
func _skills_da_roda(g: ProgressionGraph) -> int:
	var vistas := {}
	for id in g.ordem:
		var e: Dictionary = g.no(id).get("efeito", {})
		if e.has("skill"):
			vistas[String(e["skill"])] = true
	return vistas.size()


## --- Toda tela e alcancavel ---------------------------------------------------

## Nenhuma tela do jogo pode existir sem caminho ate ela.
##
## Este projeto ja teve o defeito duas vezes: onze personagens completos que nao
## apareciam em lugar nenhum, e um mapa-mundi inteiro — doze regioes, viagem
## funcionando — que nada chamava. Nos dois casos o trabalho estava certo,
## testado, e invisivel para quem joga.
##
## ## Por que ele DESCOBRE as telas em vez de list-las
##
## A parte que importa nao e a tabela `Navegacao.ROTAS`: e a VARREDURA. O teste
## le o codigo, acha todo `class_name` que estende `CanvasLayer`, e exige que
## cada um achado tenha entrada na tabela. A tabela e a resposta; a varredura e
## a pergunta.
##
## Consequencia, e e o ponto todo: **a proxima tela que alguem escrever quebra
## este teste sozinha.** Ninguem precisa lembrar de acrescenta-la a lista — se
## precisasse lembrar, a lista so olharia para o que ja se sabia, que e
## exatamente como as duas telas orfas passaram.
##
## Uma lista escrita a mao teria passado nas duas vezes.
## OS AUTOLOADS DECLARADOS EXISTEM DE VERDADE.
##
## Parece a cobrança mais boba do projeto e é uma das que mais vale, por um
## defeito medido em 29/10/2026. As `Opcoes` foram declaradas no `[autoload]`
## do `project.godot` com três linhas de nota começando por `##` logo acima. O
## Godot NÃO trata `#` como comentário em `.godot`/`.cfg`: a linha inválida
## leva o RESTO DA SEÇÃO com ela, até o próximo `[cabeçalho]`. O autoload
## simplesmente não existia, o `ProjectSettings` devolvia vazio, e **nenhum
## erro aparecia** — o efeito apareceu três telas adiante, como "a tela de
## opções não abre". Comentário nesses arquivos começa com `;`.
##
## É o mesmo dano que matou o `window/stretch/mode` em 11/09/2026, pela outra
## face: lá o comentário comeu a chave da própria linha; aqui ele comeu o que
## vinha depois.
##
## **Esta cobrança mora AQUI, e não na `OpcoesTests`, de propósito.** Ela nasceu
## lá, e lá ela não reprovava: sem o autoload, aquela suíte não compila e o
## Godot fica pendurado em vez de acusar. Cobrança não pode morar na suíte que o
## defeito impede de carregar.
func _teste_os_autoloads_declarados_existem() -> void:
	print("
[os autoloads do project.godot]")
	## Nome -> por que ele existe. Autoload novo entra aqui, e autoload que sair
	## da lista do projeto reprova com nome e sobrenome.
	var esperados := {
		## O BattleManager saiu da lista em 03/11/2026 junto com o sistema que ele
		## servia. Se ele voltar ao project.godot sem o resto, esta cobranca NAO o
		## pega - ela mede os declarados, e o que ela pegaria e o inverso: a
		## declaracao sem o arquivo. Ver a nota no project.godot.
		"Opcoes": "resolução, volume e teclas (TelaDeOpcoes)",
	}
	for nome: String in esperados:
		var linha := String(ProjectSettings.get_setting("autoload/" + nome, ""))
		_ok(linha != "", "autoload/%s está declarado — %s" % [nome, esperados[nome]])
		_ok(linha.contains(nome + ".gd"),
			"e autoload/%s aponta para o script de mesmo nome (%s)" % [nome, linha])
		_ok(Engine.get_main_loop().root.get_node_or_null(nome) != null,
			"e %s nasceu de verdade na árvore" % nome)
	## A `Controles` é classe estática e NÃO autoload, por um defeito que já
	## custou meia hora: autoload que cita outro autoload na declaração não
	## compila. Se alguém a devolver para a lista, isto reprova.
	_ok(String(ProjectSettings.get_setting("autoload/Controles", "")) == "",
		"a Controles continua fora do autoload, como classe estática")


func _teste_toda_tela_e_alcancavel() -> void:
	print("\n[toda tela do jogo tem caminho ate ela]")

	var achadas := _telas_no_codigo()
	_ok(achadas.size() >= 5, "a varredura achou %d telas no codigo: %s"
		% [achadas.size(), ", ".join(achadas)])

	## 1. Toda tela que existe no codigo esta declarada.
	var sem_rota: Array[String] = []
	for tela: String in achadas:
		if not Navegacao.tem(tela):
			sem_rota.append(tela)
	_ok(sem_rota.is_empty(),
		"toda tela do codigo declara por onde se chega nela%s" % (
			"" if sem_rota.is_empty() else
			" — sem rota: " + ", ".join(sem_rota)))

	## 2. E o contrario: nada declarado que nao exista mais.
	var fantasmas: Array[String] = []
	for tela: String in Navegacao.telas():
		if not achadas.has(tela):
			fantasmas.append(tela)
	_ok(fantasmas.is_empty(),
		"e nenhuma rota aponta para tela que nao existe%s" % (
			"" if fantasmas.is_empty() else " — " + ", ".join(fantasmas)))

	## 3. Exatamente UMA raiz. Duas raizes quer dizer que alguem declarou uma
	## tela como ponto de entrada porque nao sabia de onde ela vinha — que e
	## orfandade com outro nome.
	var raizes: Array[String] = []
	for tela: String in Navegacao.telas():
		if Navegacao.de(tela) == Navegacao.RAIZ:
			raizes.append(tela)
	_ok(raizes.size() == 1, "existe exatamente uma tela raiz (%s)"
		% ("nenhuma" if raizes.is_empty() else ", ".join(raizes)))

	## 4. E o grafo fecha: da raiz se chega a TODAS.
	##
	## Cada rota estar certa nao basta. Declarar que X vem de Y nao prova nada
	## se ninguem chega a Y — e a mesma armadilha que `MundoMapa.regioes_
	## trancadas` pega no mundo, aqui na navegacao.
	var alcancadas := Navegacao.alcancaveis()
	var soltas: Array[String] = []
	for tela: String in Navegacao.telas():
		if not alcancadas.has(tela):
			soltas.append(tela)
	_ok(soltas.is_empty(), "da raiz se chega a todas as %d telas%s" % [
		Navegacao.telas().size(),
		"" if soltas.is_empty() else " — soltas: " + ", ".join(soltas)])

	## 5. A porta declarada tem de EXISTIR no codigo. Sem isto a tabela vira
	## documentacao, e documentacao envelhece sem avisar.
	var portas_falsas: Array[String] = []
	for tela: String in Navegacao.telas():
		var porta := Navegacao.porta(tela)
		if porta == "":
			portas_falsas.append("%s (sem porta)" % tela)
			continue
		var membro := porta.get_slice(".", porta.get_slice_count(".") - 1)
		if not _codigo_contem(membro):
			portas_falsas.append("%s -> %s" % [tela, porta])
	_ok(portas_falsas.is_empty(),
		"toda porta declarada existe no codigo%s" % (
			"" if portas_falsas.is_empty() else " — " + ", ".join(portas_falsas)))


## Varre o codigo atras de telas: `class_name` de quem estende `CanvasLayer`.
func _telas_no_codigo() -> Array[String]:
	var achadas: Array[String] = []
	_varrer_telas("res://scripts", achadas)
	achadas.sort()
	return achadas


## Desce a arvore de pastas inteira em vez de conferir uma lista.
##
## A lista escrita a mao era ["res://scripts/ui", ".../progression",
## ".../tactics3d"], e ela falhou exatamente do jeito previsto: a primeira tela
## a nascer fora dessas tres pastas — a `VilaHUD`, em `res://scripts/vila` —
## ficou invisivel para a varredura. O teste seguiria verde dizendo que toda
## tela tem rota, e o que ele mediria era so que as pastas que ele ja conhecia
## continuavam arrumadas.
##
## E o defeito contra o qual o comentario do proprio `Navegacao` avisa uma
## pasta acima: "o instrumento so acha defeito onde ele olha, e uma lista
## escrita a mao so olha para o que ja se sabia". A lista era a pergunta e
## metade da resposta ao mesmo tempo. Descer a arvore devolve a pergunta ao
## codigo.
func _varrer_telas(pasta: String, achadas: Array[String]) -> void:
	var d := DirAccess.open(pasta)
	if d == null:
		return
	for sub: String in d.get_directories():
		_varrer_telas("%s/%s" % [pasta, sub], achadas)
	for arq: String in d.get_files():
		if not arq.ends_with(".gd"):
			continue
		var f := FileAccess.open("%s/%s" % [pasta, arq], FileAccess.READ)
		if f == null:
			continue
		var texto := f.get_as_text()
		f.close()
		if not texto.contains("extends CanvasLayer"):
			continue
		for linha: String in texto.split("\n"):
			if linha.begins_with("class_name "):
				achadas.append(linha.substr(11).strip_edges())
				break


## O codigo do jogo menciona este nome em algum lugar?
func _codigo_contem(nome: String) -> bool:
	for pasta: String in ["res://scripts/ui", "res://scripts/progression",
			"res://scripts/tactics3d", "res://scenes/tactics"]:
		var d := DirAccess.open(pasta)
		if d == null:
			continue
		for arq: String in d.get_files():
			if not arq.ends_with(".gd"):
				continue
			var f := FileAccess.open("%s/%s" % [pasta, arq], FileAccess.READ)
			if f == null:
				continue
			var texto := f.get_as_text()
			f.close()
			if texto.contains(nome):
				return true
	return false



## A party com que o jogo abre quando alguem de fora esta olhando.
##
## Existe porque a demonstracao tem uma promessa que nenhuma outra parte do
## projeto tem: ela precisa ficar boa sem ninguem ter jogado antes. As tres
## assercoes abaixo sao as tres formas de essa promessa quebrar, e cada uma
## quebra calada — o jogo abre, nao da erro, e quem decepciona e a tela.
## O DEGRAU DE CUSTO ZERO CHEGA A UNIDADE MONTADA (cliente, 12/10/2026).
##
## Esta cobranca mede `UnitFactory.do_personagem()`, e nao a tabela, por um
## motivo medido: a derivacao do degrau estava certa no `NodeCatalog` desde
## 12/10 e NAO CHEGAVA A BATALHA — o nucleo nascia com `efeito` vazio, e
## `tools/MedeDegrau.gd`, que mede a derivacao, dizia "todos tem referencia" o
## tempo todo. Tabela certa e campo vazio ao mesmo tempo.
##
## E tem uma armadilha a mais, que custou uma medicao inteira: com
## `progresso = null` o `UnitFactory` PULA a rede ("if progresso != null"), e
## medir assim devolve zero para sempre. Dai o progresso de verdade abaixo.
func _teste_degrau_chega_na_unidade() -> void:
	print("
[o degrau de custo zero chega na unidade montada]")

	var sem_degrau: Array[String] = []
	var de_graca_alheias: Array[String] = []
	for quem: String in NodeCatalog.DEGRAU:
		var esperado := String((NodeCatalog.DEGRAU[quem] as Dictionary)["id"])
		var u := UnitFactory.do_personagem(quem, 20,
			CharacterProgress.inicial(quem, 20))
		var achou := false
		for h: TacticalSkill in u.skills:
			if h.id == esperado:
				achou = true
				if h.custo_mp > 0.0:
					sem_degrau.append("%s cobra %d" % [quem, int(h.custo_mp)])
			elif h.custo_mp <= 0.0 and not h.eh_item:
				de_graca_alheias.append("%s: %s" % [quem, h.id])
		if not achou:
			sem_degrau.append(quem)
	_ok(sem_degrau.is_empty(),
		"todo heroi entra em campo com o degrau, e de graca (%s)"
		% [sem_degrau if not sem_degrau.is_empty() else "16 de 16"])

	## E O DEGRAU E O UNICO DE GRACA. A regra do cliente e "uma", nao "pelo
	## menos uma": se outra habilidade zerar o custo, a reserva deixa de ser
	## reserva e vira a jogada que se repete sem pensar.
	_ok(de_graca_alheias.is_empty(),
		"e e a UNICA de graca no kit de cada um (%s)"
		% [de_graca_alheias if not de_graca_alheias.is_empty() else "nenhuma outra"])


func _teste_party_de_demonstracao() -> void:
	var l := Demonstracao.loadout()
	var semente := PartyLoadout.sugestao()

	## (1) A arvore nao pode abrir na semente. E o defeito que motivou o
	## arquivo: dezessete nos apagados e dois acesos na melhor tela do jogo.
	var todos_cresceram := true
	var pior := ""
	for nome in l.elenco:
		var quem := String(nome)
		var comprou: int = l.progresso_de(quem).adquiridos.size()
		var antes: int = semente.progresso_de(quem).adquiridos.size()
		if comprou <= antes:
			todos_cresceram = false
			pior = quem
	_ok(todos_cresceram,
		"demonstracao: a rede dos dezesseis abre com nos comprados" +
		("" if todos_cresceram else " (%s nao cresceu)" % pior))

	## (2) Tem de sobrar BP, e nao basta sobrar: tem de sobrar o BASTANTE.
	##
	## O passo 5 do roteiro e comprar um no na frente de quem assiste. Sobrar 1
	## BP numa fronteira que so oferece no de custo 2 e o mesmo que nao sobrar
	## nada — por isso a pergunta aqui e "existe no comprável agora?", e nao
	## "pontos() > 0". As duas perguntas parecem a mesma e nao sao.
	var da_para_comprar := true
	var seco := ""
	for nome in l.elenco:
		var quem := String(nome)
		var p := l.progresso_de(quem)
		var g := ProgressionGraph.obter(quem)
		var achou := false
		for id in g.ordem:
			if not p.tem(String(id)) and g.pode_adquirir(
					String(id), p.adquiridos, p.pontos()):
				achou = true
				break
		if not achou:
			da_para_comprar = false
			seco = quem
	_ok(da_para_comprar,
		"demonstracao: sobra BP para comprar um no ao vivo" +
		("" if da_para_comprar else " (%s nao consegue comprar nada)" % seco))

	## (3) Nada do que foi comprado pode ser invencao. `sanear()` descarta o que
	## a roda daquela pessoa nao reconhece; se ele derrubar alguma coisa, a
	## demonstracao estaria exibindo no que nao existe, e a ficha mentiria
	## calada — o modo de falha que este projeto ja pagou uma vez.
	var tudo_valido := true
	for nome in l.elenco:
		var quem := String(nome)
		var p := l.progresso_de(quem)
		var antes: int = p.adquiridos.size()
		p.sanear()
		if p.adquiridos.size() != antes:
			tudo_valido = false
	_ok(tudo_valido, "demonstracao: todo no comprado existe na roda da pessoa")
