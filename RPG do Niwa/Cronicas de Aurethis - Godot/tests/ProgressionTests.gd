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
	_teste_trocar_trilha_devolve_pontos()
	_teste_redefinir_devolve_tudo()
	_teste_salvar_e_carregar()
	_teste_atributos_chegam_no_combate()
	_teste_habilidade_chega_no_combate()
	_teste_passivas_mudam_numero()
	_teste_trocar_build_muda_o_combate()
	_teste_cada_um_tem_dois_slots()
	_teste_slot_guardado_nao_entra_em_campo()
	_teste_slots_sobrevivem_ao_arquivo()
	_teste_save_antigo_vira_slot_1()
	_teste_ordem_de_entrada_e_editavel()
	_teste_toda_habilidade_e_jogavel()
	_teste_custo_de_bp_e_coerente()
	_teste_todo_no_rende_numero_medido()
	_teste_os_quatorze_tem_arvore_funcional()
	_teste_fluxo_dos_dois_slots_ponta_a_ponta()
	_teste_as_quatorze_arvores_pessoais()
	_teste_tico_e_niwa_ficam_para_depois()
	_teste_a_arvore_sai_da_arma()
	_teste_arvore_cabe_no_bp()
	_teste_arma_e_no_nao_repetem_o_bonus()
	_teste_toda_habilidade_pessoal_tem_mp()
	_teste_toda_tela_e_alcancavel()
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


func _novo(trilha := NodeCatalog.TRILHA_PADRAO, nivel := 8) -> CharacterProgress:
	return CharacterProgress.inicial("Cobaia", trilha, nivel)


## Compra o primeiro nó comprável que encontrar. Devolve o id, ou vazio se não
## havia nenhum — usado pelos testes que só precisam de "avance um pouco".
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

	_ok(p.adquirir(id) == "Já adquirido.", "comprar de novo é recusado")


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
	_ok(motivo.begins_with("Custa"), "a recusa fala do custo: \"%s\"" % motivo)
	_ok(not p.tem(candidato), "e o nó não foi adquirido")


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


func _teste_trocar_trilha_devolve_pontos() -> void:
	print("\n[trocar de trilha zera a rede e devolve tudo]")
	var p := _novo("guardiao")
	for i in range(3):
		_comprar_qualquer(p)
	_ok(p.pontos() < p.pontos_totais(), "gastou alguma coisa")

	var antes := p.adquiridos.size()
	_ok(p.definir_trilha("errante"), "a troca é aceita")
	_ok(p.trilha == "errante", "a trilha mudou")
	_ok(p.pontos() == p.pontos_totais(), "todos os pontos voltaram")
	_ok(p.adquiridos.size() == 2 and p.adquiridos.size() < antes,
		"e sobrou só o núcleo mais a entrada nova")
	_ok(p.tem(_grafo().entrada_da_trilha("errante")), "a entrada nova veio de graça")
	_ok(not p.definir_trilha("trilha_que_nao_existe"), "trilha inexistente é recusada")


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
	p.definir_trilha("errante")
	var comprados: Array[String] = []
	for i in range(3):
		var id := _comprar_qualquer(p)
		if id != "":
			comprados.append(id)
	_ok(comprados.size() == 3, "comprou três nós")
	l.atribuir("Lu", "lamina")
	_ok(l.salvar() == OK, "salvou sem erro")

	var lido := PartyLoadout.carregar()
	var p2 := lido.progresso_de("Lu")
	_ok(p2.trilha == "errante", "a trilha voltou do arquivo")
	_ok(lido.build_de("Lu") == "lamina", "a build também")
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
	var limpo := UnitFactory.do_personagem("Cobaia", "vanguarda", 8, p)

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

	var com := UnitFactory.do_personagem("Cobaia", "vanguarda", 8, p)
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
	var limpo := UnitFactory.do_personagem("Cobaia", "vanguarda", 8, null)
	var com := UnitFactory.do_personagem("Cobaia", "vanguarda", 8, p)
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
		var p := CharacterProgress.inicial(dono, NodeCatalog.TRILHA_PADRAO, 8)
		p.adquiridos.append(no_id)

		var limpo := UnitFactory.do_personagem(dono, "cinza", 8, null)
		var com := UnitFactory.do_personagem(dono, "cinza", 8, p)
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


func _teste_trocar_build_muda_o_combate() -> void:
	print("\n[trocar build muda a unidade que entra em campo]")
	var l := PartyLoadout.sugestao()
	l.atribuir("Lu", "vanguarda")
	var a := UnitFactory.party_do_loadout(l)[0]
	l.atribuir("Lu", "baluarte")
	var b := UnitFactory.party_do_loadout(l)[0]

	_ok(a.unit_name == b.unit_name, "é a mesma pessoa")
	_ok(b.max_hp > a.max_hp, "Baluarte tem mais vida (%d > %d)" % [
		int(b.max_hp), int(a.max_hp)])
	_ok(b.atk < a.atk, "e bate menos (%d < %d)" % [int(b.atk), int(a.atk)])
	_ok(b.move_range < a.move_range, "e anda menos (%d < %d)" % [
		b.move_range, a.move_range])
	_ok(a.palette_key != b.palette_key, "a aparência muda junto")
	## A assinatura da pessoa NÃO muda com a build — esse é o contrato de
	## `Identidades`. O que muda é a habilidade da BUILD, que vem logo
	## depois. O teste antigo comparava `skills[0]` e por isso passou a
	## cobrar exatamente o oposto do desenho novo.
	_ok(a.skills[0].id == b.skills[0].id,
		"a assinatura dela sobrevive à troca de build (%s)" % a.skills[0].id)
	_ok(a.skills[1].id != b.skills[1].id,
		"e a habilidade da build muda (%s -> %s)" % [a.skills[1].id, b.skills[1].id])

	## A rede sobrevive à troca de build: são camadas independentes.
	var p := l.progresso_de("Lu")
	var antes := p.adquiridos.size()
	l.atribuir("Lu", "vigilia")
	_ok(l.progresso_de("Lu").adquiridos.size() == antes,
		"trocar build não mexe nos nós adquiridos")


## --- Slots de build ---

func _teste_cada_um_tem_dois_slots() -> void:
	print("\n[cada personagem nasce com dois slots independentes]")
	var l := PartyLoadout.sugestao()
	_ok(l.slots_de("Lu").size() == PartyLoadout.SLOTS,
		"são %d slots" % PartyLoadout.SLOTS)
	_ok(l.slot_ativo("Lu") == 0, "o slot 1 é o que entra em campo")
	_ok(l.slot_de("Lu", 0) != l.slot_de("Lu", 1),
		"e são objetos diferentes, não o mesmo apontado duas vezes")

	## O ponto de ter dois: mexer num não pode respingar no outro.
	var comprado := _comprar_qualquer(l.slot_de("Lu", 1))
	_ok(comprado != "", "comprou um nó no slot 2")
	_ok(not l.slot_de("Lu", 0).tem(comprado),
		"e o slot 1 não ficou com ele")
	_ok(l.slot_de("Lu", 1).build == l.slot_de("Lu", 0).build,
		"a build começa igual nos dois")
	l.slot_de("Lu", 1).definir_build("cinza")
	_ok(l.slot_de("Lu", 0).build != "cinza",
		"e trocar a build do slot 2 não muda a do slot 1")


func _teste_slot_guardado_nao_entra_em_campo() -> void:
	print("\n[editar o slot guardado não muda quem entra em campo]")
	var l := PartyLoadout.sugestao()
	var antes := UnitFactory.do_personagem("Lu", l.build_de("Lu"),
		l.nivel, l.progresso_de("Lu"))

	## Investe pesado no slot 2 e troca a build dele.
	var guardado := l.slot_de("Lu", 1)
	guardado.definir_build("baluarte")
	for i in range(4):
		_comprar_qualquer(guardado)

	var depois := UnitFactory.party_do_loadout(l)[0]
	_ok(depois.unit_name == "Lu", "o primeiro da fila continua sendo Lu")
	_ok(is_equal_approx(depois.atk, antes.atk),
		"o Golpe não mudou (%d)" % int(depois.atk))
	_ok(depois.build_id == antes.build_id,
		"e a build em campo continua sendo a do slot 1 (%s)" % depois.build_id)

	## Agora sim: escolher o slot 2 muda a unidade que entra.
	_ok(l.definir_slot_ativo("Lu", 1), "trocar o slot ativo é aceito")
	var trocada := UnitFactory.party_do_loadout(l)[0]
	_ok(trocada.build_id == "baluarte", "agora entra como Baluarte")
	_ok(trocada.max_hp > antes.max_hp,
		"com mais vida (%d > %d)" % [int(trocada.max_hp), int(antes.max_hp)])
	_ok(not l.definir_slot_ativo("Lu", 9), "slot inexistente é recusado")
	_ok(l.slot_ativo("Lu") == 1, "e o slot ativo não se estraga")


func _teste_slots_sobrevivem_ao_arquivo() -> void:
	print("\n[os dois slots sobrevivem ao arquivo]")
	var l := PartyLoadout.sugestao()
	l.slot_de("Alan", 0).definir_build("lamina")
	var g := l.slot_de("Alan", 1)
	g.definir_build("cinza")
	g.definir_trilha("guardiao")
	var comprado := _comprar_qualquer(g)
	l.definir_slot_ativo("Alan", 1)
	_ok(l.salvar() == OK, "salvou sem erro")

	var lido := PartyLoadout.carregar()
	_ok(lido.slot_ativo("Alan") == 1, "o slot ativo voltou do arquivo")
	_ok(lido.slot_de("Alan", 0).build == "lamina", "a build do slot 1 voltou")
	_ok(lido.slot_de("Alan", 1).build == "cinza", "a build do slot 2 também")
	_ok(lido.slot_de("Alan", 1).trilha == "guardiao", "e a trilha do slot 2")
	_ok(lido.slot_de("Alan", 1).tem(comprado), "com o nó que foi comprado nele")
	_ok(not lido.slot_de("Alan", 0).tem(comprado),
		"e o slot 1 continua sem esse nó")


func _teste_save_antigo_vira_slot_1() -> void:
	print("\n[save anterior aos slots não é perdido]")
	## Escreve à mão um arquivo no formato velho: build fora da progressão e uma
	## rede só. É exatamente o que existia no disco do jogador antes.
	var velho := {
		"ordem": ["Lu", "Thauan"],
		"nivel": 8,
		"builds": {"Lu": "cinza", "Thauan": "baluarte"},
		"progressao": {
			"Lu": {"trilha": "errante", "nos": [NodeCatalog.NUCLEO]},
		},
	}
	var f := FileAccess.open(PartyLoadout.caminho_ativo, FileAccess.WRITE)
	f.store_string(JSON.stringify(velho))
	f.close()

	var l := PartyLoadout.carregar()
	_ok(l.ordem.size() == 2, "a ordem veio do arquivo velho")
	_ok(l.build_de("Lu") == "cinza", "a build de Lu sobreviveu")
	_ok(l.slot_de("Lu", 0).trilha == "errante", "a trilha também")
	_ok(l.slot_ativo("Lu") == 0, "o que existia virou o slot 1")
	_ok(l.slot_de("Lu", 1).build == "cinza",
		"e o slot 2 nasceu como cópia, não vazio")
	_ok(l.build_de("Thauan") == "baluarte",
		"quem não tinha progressão salva também manteve a build")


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
	var tipos := ["fisico", "magico", "cura"]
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
		var p := CharacterProgress.inicial(nome, trilha, 200)
		var g := _grafo(nome)
		var custo_total := 0
		for id in g.ordem:
			custo_total += g.custo(id)
		_comprar_tudo(p)
		if p.adquiridos.size() != g.ordem.size():
			falharam.append("%s (%d de %d)" % [
				nome, p.adquiridos.size(), g.ordem.size()])
			continue

		## Conta de BP: o gasto tem de ser a rede inteira menos a entrada
		## gratuita da trilha. Fecha a porta para nó de graça por engano.
		var esperado := custo_total - g.custo(p._entrada())
		if p.pontos_gastos() != esperado:
			falharam.append("%s gastou %d, esperado %d" % [
				nome, p.pontos_gastos(), esperado])
			continue

		var cru := UnitFactory.do_personagem(nome, "vanguarda", 200, null)
		var cheio := UnitFactory.do_personagem(nome, "vanguarda", 200, p)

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
		## E as habilidades DESTA roda chegam todas.
		if cheio.skills.size() != cru.skills.size() + _skills_da_roda(g):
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
	var limpo := UnitFactory.do_personagem("Cobaia", "cinza", 40, base)

	var mudos: Array[String] = []
	var conferidos := 0
	for id in g.ordem:
		if id == NodeCatalog.NUCLEO or base.tem(id):
			continue
		var d := g.no(id)
		var e: Dictionary = d.get("efeito", {})
		var p := _novo(NodeCatalog.TRILHA_PADRAO, 40)
		p.adquiridos.append(id)
		var com := UnitFactory.do_personagem("Cobaia", "cinza", 40, p)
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


## O custo de BP tem de ser legível: sai do anel e de mais nada, cresce para
## fora, e a rede inteira é maior do que os pontos que o jogo dá. Rede que se
## completa no nível de campanha deixa de ser escolha e vira lista de compras.
func _teste_custo_de_bp_e_coerente() -> void:
	print("\n[o custo de BP é coerente com o anel]")
	var g := _grafo()
	var fora_da_tabela: Array[String] = []
	for id in g.ordem:
		var anel := int(g.no(id).get("anel", 0))
		if g.custo(id) != int(NodeCatalog.CUSTO_POR_ANEL[anel]):
			fora_da_tabela.append(id)
	_ok(fora_da_tabela.is_empty(), "todo nó custa o do seu anel%s" % (
		"" if fora_da_tabela.is_empty() else " — fora: " + ", ".join(fora_da_tabela)))

	var anterior := -1
	var cresce := true
	for anel in range(NodeCatalog.CUSTO_POR_ANEL.size()):
		var c := int(NodeCatalog.CUSTO_POR_ANEL[anel])
		if c < anterior:
			cresce = false
		anterior = c
	_ok(cresce, "e o custo nunca cai indo para fora")

	## Um setor inteiro, para comparar com o que o jogo dá de BP.
	var por_setor := {}
	for id in g.ordem:
		var s := String(g.no(id).get("setor", ""))
		if s != "":
			por_setor[s] = int(por_setor.get(s, 0)) + g.custo(id)
	var valores: Array = por_setor.values()
	var iguais := true
	for v in valores:
		if int(v) != int(valores[0]):
			iguais = false
	_ok(iguais, "os %d setores custam a mesma coisa (%d BP cada)" % [
		valores.size(), int(valores[0])])
	_ok(NodeCatalog.pontos_totais(8) < int(valores[0]),
		"no nível 8 há %d BP e um setor custa %d: escolher dói" % [
			NodeCatalog.pontos_totais(8), int(valores[0])])


## O fluxo dos dois slots, ponta a ponta e sem tela: monta o slot 1, redefine,
## monta OUTRA coisa no slot 2, e a preparação só ESCOLHE qual entra — sem
## gastar um ponto na hora da batalha.
func _teste_fluxo_dos_dois_slots_ponta_a_ponta() -> void:
	print("\n[monta slot 1, redefine, monta slot 2, e a preparação só escolhe]")
	var l := PartyLoadout.sugestao()
	var nome := "Vicent"

	## Slot 1: artilharia, com investimento próprio.
	var s1 := l.slot_de(nome, 0)
	s1.definir_build("cinza")
	s1.definir_trilha("guerreiro_arcano")
	for i in range(3):
		_comprar_qualquer(s1)
	_ok(s1.pontos_gastos() > 0, "o slot 1 tem %d BP investidos" % s1.pontos_gastos())

	## Redefinir devolve tudo — é a válvula que o jogador usa antes de tentar
	## outra coisa, e sem ela o slot vira uma escolha irreversível.
	s1.redefinir()
	_ok(s1.pontos() == s1.pontos_totais(),
		"redefinir devolveu os %d BP" % s1.pontos_totais())
	for i in range(3):
		_comprar_qualquer(s1)
	_ok(s1.pontos_gastos() > 0, "e dá para montar de novo por cima")

	## Slot 2: outra build, outra trilha, outro investimento.
	var s2 := l.slot_de(nome, 1)
	s2.definir_build("vigilia")
	s2.definir_trilha("guardiao")
	for i in range(4):
		_comprar_qualquer(s2)
	_ok(s2.build != s1.build and s2.trilha != s1.trilha,
		"o slot 2 é outra coisa (%s/%s contra %s/%s)" % [
			s2.build, s2.trilha, s1.build, s1.trilha])

	## A preparação: escolher o slot NÃO cobra BP de ninguém.
	var antes_1 := s1.pontos()
	var antes_2 := s2.pontos()
	var u_antes := UnitFactory.do_personagem(nome, l.build_de(nome), l.nivel,
		l.progresso_de(nome))
	_ok(u_antes.build_id == "cinza", "em campo entra o slot 1 (%s)" % u_antes.build_id)

	_ok(l.definir_slot_ativo(nome, 1), "a preparação troca para o slot 2")
	var u_depois := UnitFactory.do_personagem(nome, l.build_de(nome), l.nivel,
		l.progresso_de(nome))
	_ok(u_depois.build_id == "vigilia", "e agora entra o slot 2 (%s)" % u_depois.build_id)
	_ok(u_depois.mat != u_antes.mat or u_depois.max_hp != u_antes.max_hp,
		"a unidade que entra é medidamente outra (Arcano %d -> %d)" % [
			int(u_antes.mat), int(u_depois.mat)])
	_ok(s1.pontos() == antes_1 and s2.pontos() == antes_2,
		"e nenhum BP foi cobrado pela troca (%d e %d intactos)" % [
			antes_1, antes_2])

	## Voltar para o slot 1 devolve exatamente a unidade de antes: o slot
	## guardado não se degrada por ter ficado fora de campo.
	_ok(l.definir_slot_ativo(nome, 0), "e dá para voltar")
	var u_volta := UnitFactory.do_personagem(nome, l.build_de(nome), l.nivel,
		l.progresso_de(nome))
	_ok(is_equal_approx(u_volta.mat, u_antes.mat)
		and is_equal_approx(u_volta.max_hp, u_antes.max_hp),
		"com a mesma ficha de antes (Arcano %d)" % int(u_volta.mat))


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
		if quantas != 5:
			contagem_errada.append("%s tem %d" % [quem, quantas])
	_ok(contagem_errada.is_empty(),
		"toda roda pessoal entrega CINCO habilidades%s" % (
			"" if contagem_errada.is_empty() else " — " + ", ".join(contagem_errada)))
	_ok(fora_do_dono.is_empty(), "e toda uma delas leva o nome do dono%s" % (
		"" if fora_do_dono.is_empty() else " — " + ", ".join(fora_do_dono)))

	## E a cura de forca cheia esta com quem o desenho marca, e so com eles.
	var sem_cura: Array[String] = []
	var cura_demais: Array[String] = []
	for quem2: String in NodeCatalog.PERSONAGENS_COM_GRID:
		var curas := 0
		for aneis2: Array in NodeCatalog.ARVORES[quem2]:
			for spec2: Array in aneis2:
				if spec2.size() < 2 or String(spec2[0]) != "skill":
					continue
				var h: Dictionary = NodeCatalog.habilidade_do_grid(String(spec2[1]))
				if String(h.get("tipo", "")) != "cura":
					continue
				if float(h.get("poder", 0.0)) >= Identidades.CURA_DE_VERDADE:
					curas += 1
		var declarado: bool = Identidades.CURANDEIROS.has(quem2)
		if declarado and curas < 1:
			sem_cura.append(quem2)
		if not declarado and curas > 0:
			cura_demais.append("%s tem %d" % [quem2, curas])
	_ok(sem_cura.is_empty(), "quem se le como curandeiro cura de verdade%s" % (
		"" if sem_cura.is_empty() else " — sem cura: " + ", ".join(sem_cura)))
	_ok(cura_demais.is_empty(), "e mais ninguem carrega cura de forca cheia%s" % (
		"" if cura_demais.is_empty() else " — " + ", ".join(cura_demais)))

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
		"Juka": ["DPS Ranged", "Ranger"], "Kobbin": ["DPS Ranged", "Orador"],
		"Léo": ["Tank", "Paladino Muralha"], "Lu": ["DPS Físico", "Ladino"],
		"Lucca": ["DPS Mágico", "Invocador"],
		"MV": ["DPS Físico", "Cavaleiro Sagrado"],
		"Niwa": ["DPS Físico", "Samurai"], "Reger": ["Healer", "White Mage"],
		"Ronin": ["DPS Físico", "Lancer"],
		"Thauan": ["Healer", "Bardo de Suporte"],
		"Tico": ["DPS Físico", "Monge"],
		"Vicent": ["Tank", "Dark Knight Ofensivo"],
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


## Toda arvore e ALCANCAVEL com o BP que o jogo entrega.
##
## Nao "compravel inteira", e a diferenca e o desenho todo: arvore que se
## completa deixa de ser escolha e vira lista de compras. O que se cobra e que
## o REMATE — o no mais fundo — esteja ao alcance de quem jogou o ritmo normal.
## Se o caminho mais curto ate ele custar mais BP do que o jogo da, aquele no
## nao e recompensa: e decoracao.
##
## `pontos_totais` da `4 + nivel`. O teste mede o caminho mais barato do nucleo
## ate o ultimo anel, por Dijkstra sobre o custo dos nos.
func _teste_arvore_cabe_no_bp() -> void:
	print("\n[a arvore cabe no BP que o jogo entrega]")

	var teto := NodeCatalog.pontos_totais(8)
	var caros: Array[String] = []
	var pior := 0
	for quem: String in NodeCatalog.PERSONAGENS_COM_GRID:
		var g := ProgressionGraph.obter(quem)
		var custo := _custo_ate_anel(g, NodeCatalog.ARVORE_ANEIS.size() - 1)
		pior = maxi(pior, custo)
		if custo > teto:
			caros.append("%s custa %d" % [quem, custo])
	_ok(caros.is_empty(),
		"o remate de toda arvore cabe no BP do nivel 8 (pior: %d de %d)%s"
		% [pior, teto, "" if caros.is_empty() else " — " + ", ".join(caros)])

	## E a arvore INTEIRA nao pode caber: se couber, nao ha escolha nenhuma.
	var baratas: Array[String] = []
	for quem: String in NodeCatalog.PERSONAGENS_COM_GRID:
		var g := ProgressionGraph.obter(quem)
		var total := 0
		for id: String in g.nos:
			total += g.custo(id)
		if total <= teto:
			baratas.append("%s soma %d" % [quem, total])
	_ok(baratas.is_empty(), "e nenhuma arvore inteira cabe no BP do nivel 8%s" % (
		"" if baratas.is_empty() else " — " + ", ".join(baratas)))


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
	_ok(sem_mp.is_empty(), "nenhuma habilidade pessoal e de graca%s" % (
		"" if sem_mp.is_empty() else " — " + ", ".join(sem_mp)))

	var l := PartyLoadout.sugestao()
	var pobres: Array[String] = []
	for quem: String in NodeCatalog.PERSONAGENS_COM_GRID:
		var u := UnitFactory.do_personagem(quem, l.build_de(quem), l.nivel,
			l.progresso_de(quem))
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
		for linha: String in texto.split("
"):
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
func _teste_party_de_demonstracao() -> void:
	var l := Demonstracao.loadout()
	var semente := PartyLoadout.sugestao()

	## (1) A arvore nao pode abrir na semente. E o defeito que motivou o
	## arquivo: dezessete nos apagados e dois acesos na melhor tela do jogo.
	var todos_cresceram := true
	var pior := ""
	for nome in l.elenco:
		var quem := String(nome)
		for i in range(PartyLoadout.SLOTS):
			var comprou: int = l.slot_de(quem, i).adquiridos.size()
			var antes: int = semente.slot_de(quem, i).adquiridos.size()
			if comprou <= antes:
				todos_cresceram = false
				pior = "%s slot %d" % [quem, i + 1]
	_ok(todos_cresceram,
		"demonstracao: os dois slots dos dezesseis abrem com nos comprados" +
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
		for i in range(PartyLoadout.SLOTS):
			var p := l.slot_de(quem, i)
			var antes: int = p.adquiridos.size()
			p.sanear()
			if p.adquiridos.size() != antes:
				tudo_valido = false
	_ok(tudo_valido, "demonstracao: todo no comprado existe na roda da pessoa")
