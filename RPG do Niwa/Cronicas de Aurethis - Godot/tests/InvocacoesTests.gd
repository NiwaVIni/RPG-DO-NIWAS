extends Node

## Suíte das INVOCAÇÕES do Lucca: a criatura entra, faz uma coisa, sai, e só
## então o turno dele termina.
##
##   godot --headless --path . res://tests/InvocacoesTests.tscn
##
## Separada de `TacticsTests` porque é uma entrega inteira (arte, tabela,
## encenação e gancho na cena) e porque aquele arquivo é escrito por duas
## sessões ao mesmo tempo.

const MANIFESTO := "res://art/invocacoes_generated/manifesto.json"
const CENA := "res://scenes/tactics/TacticsScene.gd"

var _ok_n := 0
var _falhou := 0


func _ready() -> void:
	_teste_tabela_bate_com_o_manifesto()
	_teste_roda_do_lucca_inteira_invoca()
	_teste_kit_do_lucca_e_so_invocacao()
	_teste_as_quatro_de_apoio_valem_no_grupo()
	_teste_protecao_e_barreira_cortam_metade()
	_teste_o_reflexo_devolve_uma_vez()
	_teste_a_pressa_poe_o_grupo_na_frente()
	_teste_nomes_trocados_pelo_cliente()
	_teste_recortes()
	_teste_placa_assenta_e_espelha()
	await _teste_sequencia_termina_o_turno_depois_da_saida()
	await _teste_sequencia_sem_criatura_mantem_a_ordem()
	_teste_cena_de_batalha_usa_a_sequencia()

	print("\n%d passou, %d falhou" % [_ok_n, _falhou])
	get_tree().quit(1 if _falhou > 0 else 0)


func _ok(cond: bool, texto: String) -> void:
	if cond:
		_ok_n += 1
		print("  ok   " + texto)
	else:
		_falhou += 1
		print("  FALHA " + texto)


## Nomes que o cliente mandou trocar DEPOIS do manifesto, em 13/09/2026: "que
## fiquem originais mas sem perderem a base". O manifesto é a entrega da arte e
## continua dizendo o nome de origem; o jogo mostra o da direita. Cada troca está
## escrita aqui, e não relaxada no teste: nome fora desta tabela ainda tem de
## bater com o manifesto.
const RENOMEADAS := {
	"Shiva": "Morana",
	"Ifrit": "Surt",
	"Odin": "Wotan",
	"Bahamut": "Ladon",
}


## Sem acento e em minúsculas: o manifesto escreve "Carbúnculo" e "Leviatã", o
## catálogo escreve "Carbunculo" e "Leviata". O que se cobra é o NOME, não a
## grafia.
func _normal(s: String) -> String:
	var t := s.to_lower()
	var de := "áàâãéêíóôõúç"
	var para := "aaaaeeiooouc"
	for i in range(de.length()):
		t = t.replace(de[i], para[i])
	return t


func _manifesto() -> Array:
	var f := FileAccess.open(MANIFESTO, FileAccess.READ)
	if f == null:
		return []
	var dados: Variant = JSON.parse_string(f.get_as_text())
	return dados if dados is Array else []


func _teste_tabela_bate_com_o_manifesto() -> void:
	print("\n[a tabela de invocacoes e a do manifesto]")
	var m := _manifesto()
	_ok(m.size() == 16, "o manifesto tem 16 invocacoes (tem %d)" % m.size())
	_ok(Invocacoes.POR_HABILIDADE.size() == 16, "a tabela do jogo tem 16")
	var erradas: Array[String] = []
	var nomes_errados: Array[String] = []
	for item: Dictionary in m:
		var skill := String(item["skill"])
		var arquivo := String(item["file"]).get_file().get_basename()
		var esperada := arquivo.substr(3)
		if Invocacoes.criatura(skill) != esperada:
			erradas.append("%s -> %s (tabela diz %s)" % [skill, esperada, Invocacoes.criatura(skill)])
		var no_jogo := String(NodeCatalog.habilidade_do_grid(skill).get("nome", ""))
		var esperado := String(RENOMEADAS.get(String(item["name"]), item["name"]))
		if _normal(no_jogo) != _normal(esperado):
			nomes_errados.append("%s: jogo '%s', esperado '%s' (manifesto '%s')" % [skill, no_jogo, esperado, item["name"]])
	_ok(erradas.is_empty(), "cada habilidade chama a criatura do manifesto%s" % (
		"" if erradas.is_empty() else " — " + ", ".join(erradas)))
	_ok(nomes_errados.is_empty(), "o nome da habilidade no jogo e o da criatura%s" % (
		"" if nomes_errados.is_empty() else " — " + ", ".join(nomes_errados)))


func _habilidades_da_roda(quem: String) -> Array[String]:
	var ids: Array[String] = []
	for anel: Array in NodeCatalog.ARVORES[quem]:
		for spec: Array in anel:
			if spec.size() >= 2 and String(spec[0]) == "skill":
				ids.append(String(spec[1]))
	return ids


func _teste_roda_do_lucca_inteira_invoca() -> void:
	print("\n[toda habilidade da roda do Lucca chama uma criatura, e so as dele]")
	var roda := _habilidades_da_roda("Lucca")
	var sem: Array[String] = []
	for id in roda:
		if not Invocacoes.tem(id):
			sem.append(id)
	_ok(roda.size() == 16 and sem.is_empty(), "as 16 da roda tem criatura%s" % (
		"" if sem.is_empty() else " — faltam: " + ", ".join(sem)))
	var fora: Array[String] = []
	for id: String in Invocacoes.POR_HABILIDADE:
		if not roda.has(id):
			fora.append(id)
	_ok(fora.is_empty(), "nenhuma criatura presa a habilidade fora da roda do Lucca%s" % (
		"" if fora.is_empty() else " — " + ", ".join(fora)))


func _teste_kit_do_lucca_e_so_invocacao() -> void:
	print("\n[o Lucca entra em campo so com invocacoes, e o Atacar de todo mundo]")
	## Cliente, 22/09/2026: "no kit e na rede dele ficam so as invocacoes e 1
	## ataque basico". A roda ja era so invocacao; o que sobrava era o que a
	## fabrica somava por fora — a assinatura (Pagina Errada) e a habilidade da
	## ancora. Cobrado na unidade montada, que e o que o menu de campo mostra.
	## ATE 23/09/2026 este teste cobrava o CONTRARIO — que de rede intocada ele
	## nao tivesse habilidade nenhuma — e o cliente pegou jogando o que isso
	## queria dizer: o Lucca entrava na batalha so com o Atacar. Todo mundo chega
	## com duas de graca (assinatura e ancora), e a regra de 22/09 tirou as duas
	## dele sem por nada no lugar.
	##
	## Agora ele chega com a primeira invocacao (`NodeCatalog.HABILIDADE_INICIAL`),
	## e o teste e feito pelo CAMINHO DO JOGADOR: `TacticsBattle.habilidades_de`
	## e a lista que o menu da batalha percorre, uma linha por habilidade.
	var novo := UnitFactory.do_personagem("Lucca", 8)
	var campo := TacticsBattle.new(5)
	campo.iniciar("vaelthar", [novo], [UnitFactory.do_inimigo(
		load("res://data/enemies/Eco_Comum.tres") as EnemyData)])
	var no_menu := campo.habilidades_de(novo)
	_ok(no_menu.size() == 1 and Invocacoes.tem(no_menu[0].id),
		"de rede intocada o menu ja tem uma invocacao: %s" % (
			no_menu[0].nome if no_menu.size() > 0 else "nenhuma"))

	var cheio := CharacterProgress.inicial("Lucca", 40)
	cheio.adquiridos.assign(ProgressionGraph.obter("Lucca").ordem)
	var u := UnitFactory.do_personagem("Lucca", 40, cheio)
	var campo_cheio := TacticsBattle.new(5)
	campo_cheio.iniciar("vaelthar", [u], [UnitFactory.do_inimigo(
		load("res://data/enemies/Eco_Comum.tres") as EnemyData)])
	## ## ESTAS DUAS REPROVAM DESDE 25/10/2026, E A REPROVACAO E UMA PERGUNTA
	##
	## O degrau de custo zero entrou no nucleo da rede, e o do Lucca deriva de
	## `lucca_chamado_shiva` — a Morana —, que e uma invocacao. Entao a roda tem
	## 16 invocacoes e existem 17 habilidades de invocacao no kit dele.
	##
	## QUAL DOS DOIS NUMEROS E O CERTO DEPENDE DO DESENHO, e nao do balanco. Os
	## tres numeros ja estao medidos em faixa (nivel 15 contra a faixa [13,16] do
	## santuario_raizes): o degrau NAO poe corpo no tabuleiro (349 unidades antes
	## e depois, em 41 lancamentos), sai 1,37 vezes por luta — 21% dos turnos
	## dele, contra um teto de 25% pela recarga 3 — e entrega 8,2% da vida de um
	## bicho. Nada disso assusta.
	##
## RESPONDIDA PELA CLIENTE EM 05/11/2026: FICA 16, e o degrau e magia sem
	## criatura. Entao o numero das INVOCACOES continua 16 e quem muda e a
	## COBRANCA, que passa a contar so as que desenham criatura.
	##
	## O predicado nao foi inventado para calar o vermelho: e o
	## `Invocacoes.tem()`, a tabela do proprio jogo, chaveada por id de
	## habilidade. `degrau_lucca` nao e chave nela, e e exatamente isso que
	## significa "nao desenha criatura".
	##
	## E A COBRANCA COBRA A PARTICAO, nao uma lista de excecoes. Fossem as 16
	## soltas com `degrau_lucca` perdoado pelo nome, uma SEGUNDA habilidade sem
	## criatura entraria amanha sem reprovar nada. Aqui os dois lados estao
	## presos: 17 no menu, 16 desenham, e a sobra tem de ser o degrau e so ele.
	## Qualquer id novo cai de um dos dois lados e grita.
	##
	## Se a criatura do degrau voltar algum dia, estas duas reprovam de novo — e
	## reprovam dizendo que ela voltou, que e a pergunta certa naquele dia.
	var desenham: Array[String] = []
	var sem_criatura: Array[String] = []
	for s: TacticalSkill in u.skills:
		if Invocacoes.tem(s.id):
			desenham.append(s.id)
		else:
			sem_criatura.append(s.id)
	_ok(campo_cheio.habilidades_de(u).size() == 17,
		("e com a roda inteira o menu mostra 17 — as 16 invocacoes mais o degrau"
		+ " sem criatura (%d)") % campo_cheio.habilidades_de(u).size())
	_ok(desenham.size() == 16 and sem_criatura.size() == 1
			and sem_criatura[0] == "degrau_lucca",
		("desenham criatura exatamente 16 e a unica sem criatura e o degrau"
		+ " (%d desenham; sem criatura: %s)") % [
			desenham.size(),
			"nenhuma" if sem_criatura.is_empty() else ", ".join(sem_criatura)])

	## E a regra e so dele: os outros continuam abrindo o menu pela assinatura.
	var outro := UnitFactory.do_personagem("Niwa", 8)
	_ok(not outro.skills.is_empty() and outro.skills[0].id == Identidades.assinatura("Niwa").id,
		"e a Niwa continua com a assinatura dela na primeira linha")


## --- As quatro de apoio (cliente, 24/09/2026) --------------------------------

## As quatro deixaram de mirar area: valem no GRUPO INTEIRO, por tres turnos.
func _teste_as_quatro_de_apoio_valem_no_grupo() -> void:
	print("\n[as quatro de apoio pegam o grupo inteiro, sem mirar]")
	var esperado := {
		"lucca_ultimo_capitulo": ["protecao", 28.0, 4],
		"lucca_chamado_duende": ["barreira", 26.0, 4],
		"lucca_chamado_carbunculo": ["reflexo", 34.0, 5],
		"lucca_erro_util": ["pressa", 24.0, 4],
	}
	var erradas: Array[String] = []
	for id: String in esperado:
		var s := TacticalSkill.criar(NodeCatalog.habilidade_do_grid(id))
		var quer: Array = esperado[id]
		if s.condicao != String(quer[0]):
			erradas.append("%s pendura %s" % [id, s.condicao])
		if not is_equal_approx(s.custo_mp, float(quer[1])) or s.recarga != int(quer[2]):
			erradas.append("%s custa %d/rec %d" % [id, int(s.custo_mp), s.recarga])
		if s.forma != "grupo" or s.alcance_max != 0:
			erradas.append("%s ainda mira (%s, alc %d)" % [id, s.forma, s.alcance_max])
	_ok(erradas.is_empty(), "as quatro pegam o grupo, com o preco aprovado%s" % (
		"" if erradas.is_empty() else " — " + ", ".join(erradas)))

	## E no campo: conjurada de um canto, a condicao cai em TODO aliado, por
	## longe que ele esteja — e em nenhum inimigo.
	var b := TacticsBattle.new(21)
	var lucca := UnitFactory.do_personagem("Lucca", 20, _rede_cheia("Lucca"))
	var longe := UnitFactory.do_personagem("Leo", 20)
	var bicho := UnitFactory.do_inimigo(
		load("res://data/enemies/Eco_Comum.tres") as EnemyData)
	b.iniciar("vaelthar", [lucca, longe], [bicho])
	b.grid.colocar(lucca, Vector2i(1, 1))
	b.grid.colocar(longe, Vector2i(9, 7))
	b.grid.colocar(bicho, Vector2i(5, 5))
	b.atual = lucca
	lucca.iniciar_turno()
	lucca.mp = lucca.max_mp
	b.fase = TacticsBattle.Fase.MENU
	var golem := TacticalSkill.criar(NodeCatalog.habilidade_do_grid("lucca_ultimo_capitulo"))
	b.usar_habilidade(golem, lucca.cell)
	_ok(lucca.tem_condicao("protecao") and longe.tem_condicao("protecao"),
		"o Golem protege quem conjurou e quem estava no outro canto")
	_ok(not bicho.tem_condicao("protecao"), "e nao protege o inimigo")


## Protecao e Barreira cortam METADE do dano, de verdade — e cada uma so corta
## a metade dela.
func _teste_protecao_e_barreira_cortam_metade() -> void:
	print("\n[Protecao corta o fisico pela metade; Barreira, o magico]")
	var b := TacticsBattle.new(7)
	var alvo := UnitFactory.do_personagem("Leo", 16)
	var bruto := UnitFactory.do_inimigo(
		load("res://data/enemies/Colosso_Elite.tres") as EnemyData)
	b.iniciar("vaelthar", [alvo], [bruto])
	b.grid.colocar(alvo, Vector2i(4, 4))
	b.grid.colocar(bruto, Vector2i(4, 5))

	var fis_antes := TacticalCombat.dano_esperado(b.grid, bruto, alvo, 1.0, false)
	var mag_antes := TacticalCombat.dano_esperado(b.grid, bruto, alvo, 1.0, true)
	alvo.aplicar_condicao("protecao", 0.0)
	var fis_prot := TacticalCombat.dano_esperado(b.grid, bruto, alvo, 1.0, false)
	var mag_prot := TacticalCombat.dano_esperado(b.grid, bruto, alvo, 1.0, true)
	## Um ponto de folga: o dano e arredondado no fim da conta, entao a metade de
	## um numero impar cai meio ponto acima. Exigir igualdade exata aqui seria
	## reprovar a aritmetica, e nao o efeito.
	_ok(absf(fis_prot - fis_antes * 0.5) <= 1.0,
		"com Protecao o dano fisico cai a metade (%d -> %d)" % [int(fis_antes), int(fis_prot)])
	_ok(is_equal_approx(mag_prot, mag_antes),
		"e o magico nao muda (%d -> %d)" % [int(mag_antes), int(mag_prot)])

	alvo.limpar_condicoes(false)
	alvo.aplicar_condicao("barreira", 0.0)
	_ok(absf(TacticalCombat.dano_esperado(b.grid, bruto, alvo, 1.0, true)
		- mag_antes * 0.5) <= 1.0, "com Barreira o magico cai a metade")
	_ok(is_equal_approx(TacticalCombat.dano_esperado(b.grid, bruto, alvo, 1.0, false),
		fis_antes), "e o fisico nao muda")

	## E AGORA A CONTA DE VERDADE, que e o que o jogador sente.
	##
	## As assercoes acima usam `dano_esperado`, que e a PREVIA — a conta que a IA
	## consulta. Elas passavam inteiras mesmo com a reducao arrancada de
	## `resolver`, o golpe de verdade: o efeito podia estar morto em batalha e o
	## teste dizia que estava tudo bem. Com a mesma semente, o sorteio e o mesmo
	## dos dois lados, entao o que sobra na diferenca e a reducao.
	alvo.limpar_condicoes(false)
	var semente := RandomNumberGenerator.new()
	semente.seed = 4242
	var cheio_real := TacticalCombat.resolver(b.grid, bruto, alvo, 1.0, false, semente).dano
	alvo.aplicar_condicao("protecao", 0.0)
	semente.seed = 4242
	var meio_real := TacticalCombat.resolver(b.grid, bruto, alvo, 1.0, false, semente).dano
	_ok(cheio_real > 2.0 and absf(meio_real - cheio_real * 0.5) <= 1.0,
		"e no golpe DE VERDADE tambem: %d vira %d" % [int(cheio_real), int(meio_real)])
	alvo.limpar_condicoes(false)

	## A metade tem de valer contra QUALQUER inimigo — foi por isso que ela nao
	## pode ser um bonus de Guarda: medido, a Guarda que corta 50% varia de x2,20
	## a x5,15 conforme quem bate.
	var fora: Array[String] = []
	for id: String in ["Eco_Comum", "Capanga_de_Porao", "Ysbra_a_Wyrm_Branca"]:
		var outro := UnitFactory.do_inimigo(
			load("res://data/enemies/%s.tres" % id) as EnemyData)
		b.grid.colocar(outro, Vector2i(3, 4))
		alvo.limpar_condicoes(false)
		var cheio := TacticalCombat.dano_esperado(b.grid, outro, alvo, 1.0, true)
		alvo.aplicar_condicao("barreira", 0.0)
		var meio := TacticalCombat.dano_esperado(b.grid, outro, alvo, 1.0, true)
		## Quem ja bate no PISO de dano nao tem metade para cortar: metade de um
		## e um. Medir isso seria medir o piso, e nao a reducao.
		if cheio <= TacticalCombat.DANO_MINIMO + 1.0:
			b.grid.remover(outro)
			continue
		if absf(meio - cheio * 0.5) > 1.0:
			fora.append("%s: %d de %d" % [id, int(meio), int(cheio)])
		b.grid.remover(outro)
	_ok(fora.is_empty(), "e e sempre metade, contra qualquer um%s" % (
		"" if fora.is_empty() else " — " + ", ".join(fora)))


## O reflexo devolve a magia a quem lancou, uma vez so, e o protegido nao sofre.
func _teste_o_reflexo_devolve_uma_vez() -> void:
	print("\n[o reflexo devolve a magia, e o protegido nao sofre nada]")
	var b := TacticsBattle.new(9)
	var heroi := UnitFactory.do_personagem("Leo", 16)
	var outro := UnitFactory.do_personagem("Lu", 16)
	var mago := UnitFactory.do_inimigo(
		load("res://data/enemies/Eco_Elite.tres") as EnemyData)
	b.iniciar("vaelthar", [heroi, outro], [mago])
	b.grid.colocar(heroi, Vector2i(4, 4))
	b.grid.colocar(outro, Vector2i(5, 4))
	b.grid.colocar(mago, Vector2i(4, 6))
	heroi.aplicar_condicao("reflexo", 0.0)
	outro.aplicar_condicao("reflexo", 0.0)

	var magia: TacticalSkill = null
	for s: TacticalSkill in Bestiario.habilidades_de(mago.source as EnemyData):
		if s.tipo == "magico" and s.area_ativa():
			magia = s
	if magia == null:
		magia = TacticalSkill.criar(TacticalSkillbook.MAGIAS["estouro_arcano"])
	b.atual = mago
	mago.iniciar_turno()
	mago.mp = mago.max_mp
	b.fase = TacticsBattle.Fase.MENU
	var vida_heroi := heroi.hp
	var vida_outro := outro.hp
	var vida_mago := mago.hp
	b.usar_habilidade(magia, heroi.cell)

	_ok(is_equal_approx(heroi.hp, vida_heroi) and is_equal_approx(outro.hp, vida_outro),
		"nenhum dos dois protegidos perdeu vida")
	_ok(mago.hp < vida_mago, "e quem lancou levou o proprio golpe (%d -> %d)" % [
		int(vida_mago), int(mago.hp)])
	_ok(not mago.tem_condicao("reflexo"), "a devolucao nao pendura reflexo em ninguem")

	## Reflexo contra reflexo NAO pode virar laco: quem lancou tambem esta
	## espelhado, e a magia devolvida para nao voltar de novo.
	mago.aplicar_condicao("reflexo", 0.0)
	## A magia entrou em recarga no primeiro lancamento: gira o relogio ate ela
	## voltar, senao o que este teste mediria era a recarga, e nao o reflexo.
	for _volta in range(8):
		mago.iniciar_turno()
	mago.mp = mago.max_mp
	b.fase = TacticsBattle.Fase.MENU
	var antes := mago.hp
	b.usar_habilidade(magia, heroi.cell)
	_ok(mago.hp < antes, "com os dois lados espelhados, a magia volta UMA vez e para")

	## E a IA enxerga: lancar magia em quem espelha e bater em si mesmo.
	_ok(TacticsAI._nota_golpe(b, mago, heroi, 1.0, true) < 0.0,
		"a IA da nota negativa a magia em quem tem reflexo")
	_ok(TacticsAI._nota_golpe(b, mago, heroi, 1.0, false) >= 0.0,
		"e continua batendo nele no fisico, que o reflexo nao pega")


## A pressa poe o grupo inteiro na frente da fila, por UMA rodada.
func _teste_a_pressa_poe_o_grupo_na_frente() -> void:
	print("\n[com Pressa, o grupo age antes de todos os inimigos]")
	var b := TacticsBattle.new(3)
	var lento := UnitFactory.do_personagem("Leo", 10)
	var bicho := UnitFactory.do_inimigo(
		load("res://data/enemies/Trapaceiro_Elite.tres") as EnemyData)
	b.iniciar("vaelthar", [lento], [bicho])
	_ok(bicho.agi > lento.agi, "o bicho e mais rapido que o heroi (%d contra %d)" % [
		int(bicho.agi), int(lento.agi)])
	_ok(b.ordem[0] == bicho, "entao ele abre a rodada")

	lento.aplicar_condicao("pressa", 0.0)
	b._nova_rodada()
	_ok(b.ordem[0] == lento, "com Pressa, o heroi lento passa na frente do bicho")

	## E vale UMA rodada: a marca cai quando ele age.
	lento.girar_condicoes()
	_ok(not lento.tem_condicao("pressa"), "a marca dura um turno so")
	b._nova_rodada()
	_ok(b.ordem[0] == bicho, "e na rodada seguinte a Presteza volta a mandar")


## Uma rede com tudo aceso, para o heroi entrar com o kit inteiro.
func _rede_cheia(quem: String) -> CharacterProgress:
	var p := CharacterProgress.inicial(quem, 20)
	p.adquiridos.assign(ProgressionGraph.obter(quem).ordem)
	return p


func _teste_nomes_trocados_pelo_cliente() -> void:
	print("\n[Duende, Perun e Aion, e nao os nomes da Square]")
	var por_nome := {}
	for id: String in Invocacoes.POR_HABILIDADE:
		por_nome[_normal(String(NodeCatalog.habilidade_do_grid(id).get("nome", "")))] = id
	_ok(por_nome.has("duende") and por_nome.has("perun") and por_nome.has("aion"),
		"Duende, Perun e Aion estao no kit")
	_ok(por_nome.has("morana") and por_nome.has("surt") and por_nome.has("wotan")
			and por_nome.has("ladon"), "e Morana, Surt, Wotan e Ladon tambem")
	var proibidos := ["moogle", "ramuh", "zodiark", "zodiac"]
	## O id da criatura (e o nome do PNG) continua "shiva", "ifrit", "odin" e
	## "bahamut": e interno, o jogador nao ve. So o NOME EXIBIDO e cobrado.
	var proibidos_no_nome := proibidos + ["shiva", "ifrit", "odin", "bahamut"]
	var achados: Array[String] = []
	for n: String in por_nome:
		for p: String in proibidos_no_nome:
			if n.contains(p):
				achados.append(n)
	for criatura: String in Invocacoes.POR_HABILIDADE.values():
		for p: String in proibidos:
			if criatura.contains(p):
				achados.append(criatura)
	_ok(achados.is_empty(), "nenhum Moogle, Ramuh, Zodiark, Shiva, Ifrit, Odin ou Bahamut no nome exibido%s" % (
		"" if achados.is_empty() else " — " + ", ".join(achados)))


## Lê o PNG do disco, e não a textura importada: a importação pode comprimir, e o
## que se confere aqui é o recorte que o recortador gravou.
func _imagem(criatura: String, pose: int) -> Image:
	var p := ProjectSettings.globalize_path(Invocacoes.caminho(criatura, pose))
	return Image.load_from_file(p)


func _teste_recortes() -> void:
	print("\n[tres poses por criatura, do mesmo tamanho, distintas e com alfa firme]")
	var faltam: Array[String] = []
	var tamanho_torto: Array[String] = []
	var repetidas: Array[String] = []
	var alfa_mole: Array[String] = []
	var chao_fora: Array[String] = []
	var sem_textura: Array[String] = []
	for criatura: String in Invocacoes.POR_HABILIDADE.values():
		var md := Invocacoes.medidas(criatura)
		var imgs: Array[Image] = []
		for i in range(Invocacoes.POSES):
			var img := _imagem(criatura, i)
			if img == null or img.is_empty():
				faltam.append("%s_%d" % [criatura, i])
				continue
			imgs.append(img)
			if Invocacoes.textura(criatura, i) == null:
				sem_textura.append("%s_%d" % [criatura, i])
		if imgs.size() != Invocacoes.POSES:
			continue
		for img in imgs:
			if img.get_width() != int(md.get("largura", -1)) or img.get_height() != int(md.get("altura", -1)):
				tamanho_torto.append(criatura)
				break
		## Cobrar que a imagem EXISTA nao prova que a animacao acontece: tres
		## arquivos com o mesmo desenho passariam. Por isso as poses sao
		## comparadas entre si.
		var d := [imgs[0].get_data(), imgs[1].get_data(), imgs[2].get_data()]
		if d[0] == d[1] or d[1] == d[2] or d[0] == d[2]:
			repetidas.append(criatura)
		var mole := false
		for img in imgs:
			for y in range(0, img.get_height(), 3):
				for x in range(0, img.get_width(), 3):
					var a := img.get_pixel(x, y).a8
					if a != 0 and a != 255:
						mole = true
						break
				if mole:
					break
		if mole:
			alfa_mole.append(criatura)
		var chao := int(md.get("chao", -1))
		if chao < 0 or chao >= int(md.get("altura", 0)) / 2:
			chao_fora.append("%s (%d)" % [criatura, chao])
	_ok(faltam.is_empty(), "os 48 recortes existem%s" % ("" if faltam.is_empty() else " — faltam: " + ", ".join(faltam)))
	_ok(sem_textura.is_empty(), "os 48 foram importados pelo Godot%s" % (
		"" if sem_textura.is_empty() else " — sem importacao: " + ", ".join(sem_textura)))
	_ok(tamanho_torto.is_empty(), "as tres poses tem o tamanho das medidas geradas%s" % (
		"" if tamanho_torto.is_empty() else " — " + ", ".join(tamanho_torto)))
	_ok(repetidas.is_empty(), "as tres poses sao desenhos diferentes%s" % (
		"" if repetidas.is_empty() else " — repetidas: " + ", ".join(repetidas)))
	_ok(alfa_mole.is_empty(), "alfa binarizado (a placa some com borda esfumada)%s" % (
		"" if alfa_mole.is_empty() else " — " + ", ".join(alfa_mole)))
	_ok(chao_fora.is_empty(), "a linha do chao fica na metade de baixo do recorte%s" % (
		"" if chao_fora.is_empty() else " — " + ", ".join(chao_fora)))
	## O porte tem de aparecer no tamanho: um colosso menor que um pequeno e
	## recorte com a escala trocada.
	var alt := func(c: String) -> int: return int(Invocacoes.medidas(c).get("altura", 0))
	_ok(alt.call("bahamut") > alt.call("shiva") and alt.call("shiva") > alt.call("carbunculo"),
		"colosso maior que medio, medio maior que pequeno (Bahamut > Shiva > Carbunculo)")


func _teste_placa_assenta_e_espelha() -> void:
	print("\n[a placa nasce com o pe no tile e espelha so quem sopra para um lado]")
	var raiz := Node3D.new()
	add_child(raiz)
	var sal := InvocacaoCena.criar(raiz, "lucca_chamado_salamandra", Vector3(1, 2, 3), Color.ORANGE, true)
	var sal_dir := InvocacaoCena.criar(raiz, "lucca_chamado_salamandra", Vector3.ZERO, Color.ORANGE, false)
	var shiva := InvocacaoCena.criar(raiz, "lucca_chamado_shiva", Vector3.ZERO, Color.CYAN, true)
	_ok(sal != null and sal_dir != null and shiva != null, "as criaturas montam")
	if sal == null or sal_dir == null or shiva == null:
		raiz.queue_free()
		return
	_ok(sal.placa().flip_h and not sal_dir.placa().flip_h,
		"a Salamandra espelha quando o alvo esta a esquerda, e so entao")
	_ok(not shiva.placa().flip_h, "a Shiva, que conjura de frente, nunca espelha")
	var md := Invocacoes.medidas("salamandra")
	_ok(is_equal_approx(sal.placa().offset.y, float(md["altura"]) * 0.5 - float(md["chao"])),
		"o offset poe a linha do chao na origem da placa")
	_ok(sal.global_position.is_equal_approx(Vector3(1, 2, 3)), "a criatura fica onde a cena mandou")
	_ok(sal.placa().modulate.a == 0.0 and sal.pose == InvocacaoCena.Pose.MANIFESTACAO,
		"ela nasce invisivel e na pose de manifestacao")
	_ok(InvocacaoCena.criar(raiz, "reger_punhalada", Vector3.ZERO, Color.WHITE) == null,
		"habilidade que nao e invocacao nao cria criatura")
	raiz.queue_free()


## O coracao do pedido: entrada -> habilidade/efeito -> saida -> fim do turno.
##
## PERCORRE `InvocacaoCena.encenar`, que e a mesma funcao que `TacticsScene`
## chama. O registro guarda, em cada passo, a pose em que a criatura estava e se
## ela ainda estava na arvore; e no instante do FIM ela ja tem de ter saido.
func _teste_sequencia_termina_o_turno_depois_da_saida() -> void:
	print("\n[a invocacao entra, age, sai, e so depois o turno termina]")
	var raiz := Node3D.new()
	add_child(raiz)
	var inv := InvocacaoCena.criar(raiz, "lucca_pagina_marcada", Vector3.ZERO, Color.ORANGE)
	_ok(inv != null, "o Ifrit monta")
	if inv == null:
		raiz.queue_free()
		return
	var ordem: Array[String] = []
	var no_fim := {"na_arvore": true, "visivel": 1.0}
	inv.surgiu.connect(func() -> void: ordem.append("surgiu"))
	inv.usou.connect(func() -> void: ordem.append("usou"))
	inv.saiu.connect(func() -> void: ordem.append("saiu"))
	var efeito := func() -> void:
		ordem.append("efeito:pose%d:alfa%d" % [inv.pose, roundi(inv.placa().modulate.a)])
		## o efeito leva tempo de verdade (numeros subindo): a criatura espera
		await get_tree().create_timer(0.25).timeout
		ordem.append("efeito_acabou:ainda_na_arvore=%s" % inv.is_inside_tree())
	var fim := func() -> void:
		ordem.append("fim_do_turno")
		no_fim["na_arvore"] = is_instance_valid(inv) and inv.is_inside_tree()
	var poses_na_saida: Array[int] = []
	inv.saiu.connect(func() -> void: poses_na_saida.append(inv.pose))
	await InvocacaoCena.encenar(inv, efeito, fim)
	var esperada: Array[String] = ["surgiu", "usou", "efeito:pose1:alfa1",
		"efeito_acabou:ainda_na_arvore=true", "saiu", "fim_do_turno"]
	_ok(ordem == esperada, "ordem: entrada, poder, efeito, saida, fim%s" % (
		"" if ordem == esperada else " — veio: " + ", ".join(ordem)))
	_ok(not bool(no_fim["na_arvore"]), "no fim do turno a criatura ja saiu do campo")
	## As tres poses tocam, na ordem: manifestacao na entrada, poder durante o
	## efeito (cobrado acima), e recuperacao na saida. Nao se mede relogio de
	## parede aqui: os tempos correm no relogio do JOGO, e no headless os dois
	## divergem (1,41 s de parede para 1,55 s de jogo na primeira rodada).
	var so_recuperacao: Array[int] = [InvocacaoCena.Pose.RECUPERACAO]
	_ok(poses_na_saida == so_recuperacao, "ela sai na pose de recuperacao")
	raiz.queue_free()


func _teste_sequencia_sem_criatura_mantem_a_ordem() -> void:
	print("\n[sem recorte, o turno nao trava e a ordem fica]")
	var ordem: Array[String] = []
	var efeito := func() -> void:
		ordem.append("efeito")
		await get_tree().create_timer(0.05).timeout
	var fim := func() -> void: ordem.append("fim")
	await InvocacaoCena.encenar(null, efeito, fim)
	var esperada: Array[String] = ["efeito", "fim"]
	_ok(ordem == esperada, "efeito e depois fim, sem criatura")


## Ligacao: a tabela e a sequencia podem estar certas e a cena nao chamar nenhuma
## das duas. Os dois caminhos de habilidade (jogador e IA) tem de passar por
## `encenar`, e o turno do jogador so pode fechar la dentro.
func _teste_cena_de_batalha_usa_a_sequencia() -> void:
	print("\n[a cena de batalha passa as invocacoes pela sequencia]")
	var f := FileAccess.open(CENA, FileAccess.READ)
	var texto := f.get_as_text() if f != null else ""
	_ok(texto.contains("await InvocacaoCena.encenar("), "a cena espera a sequencia inteira")
	## definicao + chamada do jogador + chamada da IA
	_ok(texto.count("await _encenar_invocacao(") >= 2,
		"jogador e IA passam pela invocacao (%d chamadas)" % texto.count("await _encenar_invocacao("))
	_ok(texto.count("if Invocacoes.tem(s.id):") >= 2, "os dois caminhos perguntam a tabela")
	## Achado por log de demonstracao, e nao por esta suite: a cena desenha o
	## campo num SubViewport, e `get_viewport().get_camera_3d()` na cena devolve
	## nulo. Com ele a criatura caia sempre no centro do alvo e nunca espelhava,
	## e todas as outras assercoes daqui continuavam verdes.
	_ok(not texto.contains("= get_viewport().get_camera_3d()"),
		"a cena pede a camera do CAMPO (a do viewport dela e nula)")
