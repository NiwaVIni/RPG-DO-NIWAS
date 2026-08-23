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

	print("\n%d passou, %d falhou" % [_passou, _falhou])
	get_tree().quit(1 if _falhou > 0 else 0)


func _ok(cond: bool, texto: String) -> void:
	if cond:
		_passou += 1
		print("  ok   " + texto)
	else:
		_falhou += 1
		printerr("  FALHA " + texto)


func _grafo() -> ProgressionGraph:
	return ProgressionGraph.obter()


func _novo(trilha := NodeCatalog.TRILHA_PADRAO, nivel := 8) -> CharacterProgress:
	return CharacterProgress.inicial("Cobaia", trilha, nivel)


## Compra o primeiro nó comprável que encontrar. Devolve o id, ou vazio se não
## havia nenhum — usado pelos testes que só precisam de "avance um pouco".
func _comprar_qualquer(p: CharacterProgress) -> String:
	var g := _grafo()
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
	var achadas := {}
	for id in g.ordem:
		var e: Dictionary = g.no(id).get("efeito", {})
		if e.has("skill"):
			achadas[String(e["skill"])] = true
	_ok(achadas.size() == NodeCatalog.HABILIDADES.size(),
		"todas as %d habilidades estão em algum nó" % NodeCatalog.HABILIDADES.size())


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
	var p := l.progresso_de("Brenna")
	p.definir_trilha("errante")
	var comprados: Array[String] = []
	for i in range(3):
		var id := _comprar_qualquer(p)
		if id != "":
			comprados.append(id)
	_ok(comprados.size() == 3, "comprou três nós")
	l.atribuir("Brenna", "lamina")
	_ok(l.salvar() == OK, "salvou sem erro")

	var lido := PartyLoadout.carregar()
	var p2 := lido.progresso_de("Brenna")
	_ok(p2.trilha == "errante", "a trilha voltou do arquivo")
	_ok(lido.build_de("Brenna") == "lamina", "a build também")
	var todos := true
	for id in comprados:
		todos = todos and p2.tem(id)
	_ok(todos, "e os três nós voltaram")
	_ok(p2.pontos() == p.pontos(), "com a mesma contagem de pontos (%d)" % p2.pontos())

	## Save sujo não pode derrubar nada: nó inventado é descartado, o resto fica.
	var sujo := CharacterProgress.de_dicionario("Brenna", {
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


func _teste_passivas_mudam_numero() -> void:
	print("\n[passiva não é enfeite: muda um número conferível]")
	var g := _grafo()
	var limpo := UnitFactory.do_personagem("Cobaia", "cinza", 8, null)

	for pid in ["economia", "projecao"]:
		## Monta um progresso com o nó da passiva plantado direto — o caminho
		## até ele já é coberto pelos outros testes.
		var p := _novo()
		var no_id := ""
		for id in g.ordem:
			var e: Dictionary = g.no(id).get("efeito", {})
			if e.has("passiva") and String(e["passiva"]) == pid:
				no_id = id
				break
		_ok(no_id != "", "achou o nó de %s" % pid)
		p.adquiridos.append(no_id)
		_ok(p.tem_passiva(pid), "a passiva está ativa")

		var com := UnitFactory.do_personagem("Cobaia", "cinza", 8, p)
		if pid == "economia":
			_ok(com.skills[0].custo_mp < limpo.skills[0].custo_mp,
				"MP caiu de %d para %d" % [
					int(limpo.skills[0].custo_mp), int(com.skills[0].custo_mp)])
			_ok(com.skills[0].custo_mp >= 1.0, "e nunca fica abaixo de 1")
		else:
			_ok(com.skills[0].alcance_max == limpo.skills[0].alcance_max + 1,
				"alcance subiu de %d para %d" % [
					limpo.skills[0].alcance_max, com.skills[0].alcance_max])


func _teste_trocar_build_muda_o_combate() -> void:
	print("\n[trocar build muda a unidade que entra em campo]")
	var l := PartyLoadout.sugestao()
	l.atribuir("Brenna", "vanguarda")
	var a := UnitFactory.party_do_loadout(l)[0]
	l.atribuir("Brenna", "baluarte")
	var b := UnitFactory.party_do_loadout(l)[0]

	_ok(a.unit_name == b.unit_name, "é a mesma pessoa")
	_ok(b.max_hp > a.max_hp, "Baluarte tem mais vida (%d > %d)" % [
		int(b.max_hp), int(a.max_hp)])
	_ok(b.atk < a.atk, "e bate menos (%d < %d)" % [int(b.atk), int(a.atk)])
	_ok(b.move_range < a.move_range, "e anda menos (%d < %d)" % [
		b.move_range, a.move_range])
	_ok(a.palette_key != b.palette_key, "a aparência muda junto")
	_ok(a.skills[0].id != b.skills[0].id, "e a habilidade principal também")

	## A rede sobrevive à troca de build: são camadas independentes.
	var p := l.progresso_de("Brenna")
	var antes := p.adquiridos.size()
	l.atribuir("Brenna", "vigilia")
	_ok(l.progresso_de("Brenna").adquiridos.size() == antes,
		"trocar build não mexe nos nós adquiridos")


## --- Slots de build ---

func _teste_cada_um_tem_dois_slots() -> void:
	print("\n[cada personagem nasce com dois slots independentes]")
	var l := PartyLoadout.sugestao()
	_ok(l.slots_de("Brenna").size() == PartyLoadout.SLOTS,
		"são %d slots" % PartyLoadout.SLOTS)
	_ok(l.slot_ativo("Brenna") == 0, "o slot 1 é o que entra em campo")
	_ok(l.slot_de("Brenna", 0) != l.slot_de("Brenna", 1),
		"e são objetos diferentes, não o mesmo apontado duas vezes")

	## O ponto de ter dois: mexer num não pode respingar no outro.
	var comprado := _comprar_qualquer(l.slot_de("Brenna", 1))
	_ok(comprado != "", "comprou um nó no slot 2")
	_ok(not l.slot_de("Brenna", 0).tem(comprado),
		"e o slot 1 não ficou com ele")
	_ok(l.slot_de("Brenna", 1).build == l.slot_de("Brenna", 0).build,
		"a build começa igual nos dois")
	l.slot_de("Brenna", 1).definir_build("cinza")
	_ok(l.slot_de("Brenna", 0).build != "cinza",
		"e trocar a build do slot 2 não muda a do slot 1")


func _teste_slot_guardado_nao_entra_em_campo() -> void:
	print("\n[editar o slot guardado não muda quem entra em campo]")
	var l := PartyLoadout.sugestao()
	var antes := UnitFactory.do_personagem("Brenna", l.build_de("Brenna"),
		l.nivel, l.progresso_de("Brenna"))

	## Investe pesado no slot 2 e troca a build dele.
	var guardado := l.slot_de("Brenna", 1)
	guardado.definir_build("baluarte")
	for i in range(4):
		_comprar_qualquer(guardado)

	var depois := UnitFactory.party_do_loadout(l)[0]
	_ok(depois.unit_name == "Brenna", "o primeiro da fila continua sendo Brenna")
	_ok(is_equal_approx(depois.atk, antes.atk),
		"o Golpe não mudou (%d)" % int(depois.atk))
	_ok(depois.build_id == antes.build_id,
		"e a build em campo continua sendo a do slot 1 (%s)" % depois.build_id)

	## Agora sim: escolher o slot 2 muda a unidade que entra.
	_ok(l.definir_slot_ativo("Brenna", 1), "trocar o slot ativo é aceito")
	var trocada := UnitFactory.party_do_loadout(l)[0]
	_ok(trocada.build_id == "baluarte", "agora entra como Baluarte")
	_ok(trocada.max_hp > antes.max_hp,
		"com mais vida (%d > %d)" % [int(trocada.max_hp), int(antes.max_hp)])
	_ok(not l.definir_slot_ativo("Brenna", 9), "slot inexistente é recusado")
	_ok(l.slot_ativo("Brenna") == 1, "e o slot ativo não se estraga")


func _teste_slots_sobrevivem_ao_arquivo() -> void:
	print("\n[os dois slots sobrevivem ao arquivo]")
	var l := PartyLoadout.sugestao()
	l.slot_de("Sable", 0).definir_build("lamina")
	var g := l.slot_de("Sable", 1)
	g.definir_build("cinza")
	g.definir_trilha("guardiao")
	var comprado := _comprar_qualquer(g)
	l.definir_slot_ativo("Sable", 1)
	_ok(l.salvar() == OK, "salvou sem erro")

	var lido := PartyLoadout.carregar()
	_ok(lido.slot_ativo("Sable") == 1, "o slot ativo voltou do arquivo")
	_ok(lido.slot_de("Sable", 0).build == "lamina", "a build do slot 1 voltou")
	_ok(lido.slot_de("Sable", 1).build == "cinza", "a build do slot 2 também")
	_ok(lido.slot_de("Sable", 1).trilha == "guardiao", "e a trilha do slot 2")
	_ok(lido.slot_de("Sable", 1).tem(comprado), "com o nó que foi comprado nele")
	_ok(not lido.slot_de("Sable", 0).tem(comprado),
		"e o slot 1 continua sem esse nó")


func _teste_save_antigo_vira_slot_1() -> void:
	print("\n[save anterior aos slots não é perdido]")
	## Escreve à mão um arquivo no formato velho: build fora da progressão e uma
	## rede só. É exatamente o que existia no disco do jogador antes.
	var velho := {
		"ordem": ["Brenna", "Rook"],
		"nivel": 8,
		"builds": {"Brenna": "cinza", "Rook": "baluarte"},
		"progressao": {
			"Brenna": {"trilha": "errante", "nos": [NodeCatalog.NUCLEO]},
		},
	}
	var f := FileAccess.open(PartyLoadout.caminho_ativo, FileAccess.WRITE)
	f.store_string(JSON.stringify(velho))
	f.close()

	var l := PartyLoadout.carregar()
	_ok(l.ordem.size() == 2, "a ordem veio do arquivo velho")
	_ok(l.build_de("Brenna") == "cinza", "a build de Brenna sobreviveu")
	_ok(l.slot_de("Brenna", 0).trilha == "errante", "a trilha também")
	_ok(l.slot_ativo("Brenna") == 0, "o que existia virou o slot 1")
	_ok(l.slot_de("Brenna", 1).build == "cinza",
		"e o slot 2 nasceu como cópia, não vazio")
	_ok(l.build_de("Rook") == "baluarte",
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
