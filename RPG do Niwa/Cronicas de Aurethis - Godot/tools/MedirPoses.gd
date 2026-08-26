extends Node

## Mede se as poses novas APARECEM em batalha, em vez de afirmar que aparecem.
##
##   godot --headless --path . res://tools/MedirPoses.tscn -- --n 120
##
## ## Por que este instrumento existe
##
## A frente de arte entregou onze poses novas, cada uma amarrada a um evento que
## o combate já resolvia sem imagem: errar o golpe, segurar posição, usar item,
## morrer, correr, subir degrau. Toda a justificativa daquele trabalho é a frase
## "nenhuma é enfeite: cada uma tem um evento com nome no código atrás dela".
##
## **Isso era uma afirmação, não uma medição.** Um evento pode ter nome no
## código, ter teste verde, e mesmo assim nunca acontecer numa partida — e aí a
## pose é conteúdo morto que ninguém vê. A suíte prova que o desenho existe e
## que ele difere do parado; ela não prova, e não pode provar, que o jogo chega
## a pedi-lo.
##
## O vizinho da frente 6 achou exatamente esse defeito no trabalho dele por
## medição: a lentidão cortava AGI, disparava 733 vezes em cem batalhas, e
## deslocava o resultado em ZERO. A pergunta equivalente aqui é: das onze poses,
## quantas um jogador chega a ver?
##
## ## O que este número NÃO diz
##
## Que a pose está bonita, nem que ela lê bem. Isso é olho, e é a `FolhaEventos`.
## Aqui só se mede FREQUÊNCIA — quantas vezes por batalha o jogo pede cada uma.
## Zero é o achado que interessa; o resto é contexto.
##
## ## E a limitação honesta
##
## As batalhas rodam sem cena e sem sprite: quem dispara as animações é o
## `TacticsScene`, e ele não existe aqui. Então isto NÃO percorre o caminho da
## animação — ele reproduz as CONDIÇÕES de disparo lendo os mesmos sinais que a
## cena lê.
##
## É a fraqueza deste instrumento e está dita de propósito, porque o dia inteiro
## foi sobre isso: teste que reproduz o caminho em vez de percorrê-lo prova
## menos do que parece. O que segura aqui é que as condições são de UMA linha e
## saem de sinal público (`golpe_resolvido`, `unidade_moveu`, `unidade_caiu`), e
## que o limiar da corrida é LIDO de `UnitSprite3D.CASAS_PARA_CORRER` em vez de
## copiado. Se alguém mudar o limiar, esta medição acompanha.

const TETO_DE_TURNOS := 400


## Os cenários medidos, e por que são mais de um.
##
## Rodar UM roster e publicar o número dá uma resposta errada com cara de
## resposta certa. A frente 6 mostrou isso no meu próprio instrumento: com
## quatro inimigos contra três aliados a guarda dá ZERO, e com três contra três
## dá mais de uma por batalha. Em desvantagem numérica o tanque passa a batalha
## perseguindo e nunca segura posição — o mesmo jogo, a mesma IA, a mesma pose,
## e a diferença entre "conteúdo morto" e "pose comum" está só em quantos
## inimigos entraram.
##
## Então o instrumento não escolhe um cenário: ele mostra a FAIXA. Uma pose que
## aparece num roster e some noutro é informação sobre o jogo, não ruído a ser
## resolvido tirando a média.
const CENARIOS := [
	{
		"nome": "em desvantagem (3 x 4)",
		"inimigos": "Geleiforme_Comum,Fera_da_Mare_Comum,Eco_Comum,Trapaceiro_Comum",
	},
	{
		"nome": "parelho (3 x 3)",
		"inimigos": "Eco_Comum,Eco_Elite,Trapaceiro_Comum",
	},
]


func _ready() -> void:
	var quantas := int(_arg("--n", "120"))
	var manual := _arg("--inimigos", "")
	var cenarios: Array = CENARIOS
	if manual != "":
		cenarios = [{"nome": "roster da linha de comando", "inimigos": manual}]

	for cen: Dictionary in cenarios:
		## Contadores, um por pose que a frente de arte adicionou.
		var c := {
			"golpes": 0, "erros": 0, "criticos": 0, "quedas": 0,
			"movimentos": 0, "corridas": 0, "passos_de_degrau": 0,
			"turnos_em_guarda": 0, "turnos_de_muralha": 0, "itens": 0,
			"turnos_parado_de_fato": 0,
			"turnos": 0, "batalhas": 0,
		}
		var nomes := PackedStringArray(String(cen["inimigos"]).split(","))
		for i in range(quantas):
			_uma_batalha(1000 + i, nomes, c)
			c["batalhas"] += 1
		_relatorio(String(cen["nome"]), c)

	_notas()
	get_tree().quit(0)


func _uma_batalha(semente: int, nomes: PackedStringArray, c: Dictionary) -> void:
	var b := TacticsBattle.new(semente)
	var l := PartyLoadout.sugestao()
	var grupo: Array[TacticalUnit] = []
	## Garrik entra SEMPRE porque ele é o único com o traço Muralha, e a pose de
	## guarda é a única das onze que depende de um traço e não de um evento
	## comum. Sem ele em campo, aquela linha do relatório mediria a ausência do
	## personagem em vez da frequência da pose.
	for quem in ["Garrik", "Brenna", "Tobias"]:
		grupo.append(UnitFactory.do_personagem(quem, l.build_de(quem), l.nivel,
			l.progresso_de(quem)))
	b.iniciar("vaelthar", grupo, UnitFactory.carregar_inimigos(Array(nomes)))

	b.golpe_resolvido.connect(func(_a, g):
		## Cura e MP passam por aqui e não são golpe; o `acertou` deles é
		## sempre verdadeiro e contá-los inflaria o denominador do erro.
		if g.cura > 0.0 or g.mp > 0.0:
			return
		c["golpes"] += 1
		if not g.acertou:
			c["erros"] += 1
		elif g.critico:
			c["criticos"] += 1)

	b.unidade_caiu.connect(func(_u): c["quedas"] += 1)

	b.unidade_moveu.connect(func(_u, caminho: Array):
		if caminho.size() <= 1:
			return
		c["movimentos"] += 1
		## O limiar é LIDO da constante que o sprite usa, não copiado.
		if caminho.size() - 1 >= UnitSprite3D.CASAS_PARA_CORRER:
			c["corridas"] += 1
		## Degrau: qualquer passo do caminho que GANHE altura. Descer não conta,
		## pela mesma razão que o sprite não escala descendo — quem desce cai.
		for i in range(1, caminho.size()):
			if b.grid.altura(caminho[i]) > b.grid.altura(caminho[i - 1]):
				c["passos_de_degrau"] += 1
				break)

	var passos := 0
	while not b.terminou() and passos < TETO_DE_TURNOS:
		passos += 1
		var u := b.atual
		if u == null:
			break
		var onde_comecou := u.cell
		var plano := TacticsAI.decidir(b, u)
		if plano.destino != u.cell:
			if u.is_ally:
				b.mover_para(plano.destino)
			else:
				b.grid.colocar(u, plano.destino)
				u.moved = true
		match plano.acao:
			"atacar":
				b.atacar(plano.alvo)
			"habilidade":
				b.usar_habilidade(plano.habilidade, plano.alvo)

		## A guarda é avaliada no FIM do turno, que é onde a cena a avalia
		## (`TacticsScene._marcar_guarda`): quem tem Muralha e não andou.
		##
		## `parado_de_fato` faz a MESMA pergunta pela grade, comparando a casa
		## do fim com a do começo. Os dois têm de bater — e o dia em que não
		## bateram foi o dia em que se descobriu o defeito.
		##
		## Com o campo antigo (`moved`) eles davam 29 contra 85: os 56 turnos de
		## diferença eram o Garrik parado ATACANDO, contado como se tivesse
		## andado, e portanto sem o bônus de defesa que o traço promete. Hoje os
		## dois dão o mesmo número, e essa igualdade é a verificação contínua de
		## que o campo lido continua significando "mudou de casa".
		##
		## Por isso as duas linhas ficam no relatório em vez de uma só: elas não
		## medem a pose, medem UMA À OUTRA.
		if u.tem_traco(Identidades.MURALHA):
			c["turnos_de_muralha"] += 1
			## `andou`, e não `moved`.
			##
			## `moved` quer dizer "o movimento desta rodada foi gasto", e ele é
			## gasto por atacar, por conjurar e por AGUARDAR — o comando cujo
			## propósito inteiro é segurar posição. Ler `moved` aqui media
			## "não fez nada no turno", que não é a pergunta da guarda e é uma
			## condição que quase nunca acontece.
			##
			## `andou` só vira verdadeiro em `mover_para`, o único lugar do jogo
			## em que alguém anda por vontade própria. É o campo que a regra do
			## traço passou a ler (`TacticalCombat`) e que a cena lê
			## (`TacticsScene._marcar_guarda`) — então é o que este medidor tem
			## de ler para estar medindo a mesma coisa que o jogo.
			if not u.andou:
				c["turnos_em_guarda"] += 1
			if u.cell == onde_comecou:
				c["turnos_parado_de_fato"] += 1
		b.avancar_turno()

	c["turnos"] += passos


func _relatorio(cenario: String, c: Dictionary) -> void:
	var n := maxf(1.0, float(c["batalhas"]))
	print("\n=== %s ===" % cenario)
	print("  %d batalhas, %d turnos (%.1f por batalha)\n" % [
		c["batalhas"], c["turnos"], float(c["turnos"]) / n])

	_linha("esquiva      (golpe errou)", c["erros"], n,
		"%d golpes resolvidos, %.1f%% erraram" % [
			c["golpes"],
			100.0 * float(c["erros"]) / maxf(1.0, float(c["golpes"]))])
	_linha("golpe esticado (crítico)", c["criticos"], n,
		"%.1f%% dos acertos" % [
			100.0 * float(c["criticos"]) / maxf(1.0, float(c["golpes"]))])
	_linha("derrota      (unidade caiu)", c["quedas"], n, "")
	_linha("corrida      (rota >= %d casas)" % UnitSprite3D.CASAS_PARA_CORRER,
		c["corridas"], n,
		"de %d movimentos, %.1f%% correram" % [
			c["movimentos"],
			100.0 * float(c["corridas"]) / maxf(1.0, float(c["movimentos"]))])
	_linha("escalada     (passo sobe degrau)", c["passos_de_degrau"], n,
		"de %d movimentos" % c["movimentos"])
	_linha("guarda       (Muralha sem `andou`)", c["turnos_em_guarda"], n,
		"de %d turnos de quem tem o traço" % c["turnos_de_muralha"])
	_linha("  ...e a mesma, medida pela POSIÇÃO", c["turnos_parado_de_fato"], n,
		"turnos em que ele não saiu da casa")
	_linha("usar item", c["itens"], n, "a IA não tem ação de item")


func _notas() -> void:
	print("")
	print("  COMO LER ISTO")
	print("")
	print("  · Compare os cenários ANTES de concluir qualquer coisa. A guarda")
	print("    é o exemplo: em desvantagem numérica ela some, porque o tanque")
	print("    passa a batalha perseguindo e nunca segura posição. Mesmo jogo,")
	print("    mesma IA, mesma pose — a diferença entre 'conteúdo morto' e")
	print("    'pose comum' está em quantos inimigos entraram. Um número só,")
	print("    de um roster só, é uma resposta errada com cara de certa.")
	print("")
	print("  · As duas linhas da guarda medem coisas diferentes de propósito.")
	print("    'sem `andou`' é a regra do jogo (o que o traço Muralha lê e o")
	print("    que a cena usa para trocar a pose); 'pela POSIÇÃO' é a mesma")
	print("    pergunta feita pela grade. Elas devem andar JUNTAS. Quando não")
	print("    andam, é sinal de que o campo lido não significa o que se pensa")
	print("    — foi exatamente assim que se descobriu que `moved` queria")
	print("    dizer 'gastou o movimento' (inclusive atacando e AGUARDANDO) e")
	print("    não 'mudou de casa'.")
	print("")
	print("  · `usar item` em zero NÃO é conteúdo morto: a IA não tem ação de")
	print("    item, então este instrumento não consegue medir essa pose. É")
	print("    ponto cego do medidor. Item é ação de menu e quem abre menu é")
	print("    gente; essa linha só se decide jogando de verdade.")
	print("")
	print("  Zero numa linha mensurável, em TODOS os cenários = pose que o")
	print("  jogador não vê.")


func _linha(nome: String, quantas: int, batalhas: float, nota: String) -> void:
	var marca := "  ZERO <<<" if quantas == 0 else ""
	print("  %-34s %6d   %6.2f por batalha  %s%s" % [
		nome, quantas, float(quantas) / batalhas, nota, marca])


func _arg(chave: String, padrao: String) -> String:
	var args := OS.get_cmdline_user_args()
	var i := args.find(chave)
	if i >= 0 and i + 1 < args.size():
		return args[i + 1]
	return padrao
