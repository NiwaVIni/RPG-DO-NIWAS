extends Node

## Testes do núcleo tático, sem cena e sem janela.
##
##   godot --headless --path . res://tests/TacticsTests.tscn
##
## Sai com código 0 se tudo passar, 1 se algo falhar. Tudo aqui usa semente
## fixa: um teste de combate que depende de sorte não é teste, é sintoma.

const SEMENTE := 20260822

var _passou := 0
var _falhou := 0


func _ready() -> void:
	_teste_mapa_carrega()
	_teste_alcance_respeita_terreno()
	_teste_alcance_nao_vaza_do_mapa()
	_teste_caminho_contorna_abismo()
	_teste_movimento_e_cancelamento()
	_teste_alvo_valido_e_invalido()
	_teste_area_de_habilidade()
	_teste_mp_barra_a_habilidade()
	_teste_costas_e_altura_pesam()
	_teste_morte_remove_e_da_exp()
	_teste_ordem_por_agilidade()
	_teste_batalha_inteira_termina()
	_teste_builds_definem_a_funcao()
	_teste_loadout_resiste_a_lixo()
	_teste_segredo_dispara_uma_vez()
	_teste_conjurar_no_vazio_nao_trava()
	_teste_resistencia_elemental()
	_teste_recarga_bloqueia_e_libera()
	_teste_itens_da_bolsa()

	print("\n%d passou, %d falhou" % [_passou, _falhou])
	get_tree().quit(1 if _falhou > 0 else 0)


func _ok(cond: bool, texto: String) -> void:
	if cond:
		_passou += 1
		print("  ok   " + texto)
	else:
		_falhou += 1
		printerr("  FALHA " + texto)


func _quase(a: float, b: float, tol := 0.001) -> bool:
	return absf(a - b) <= tol


## --- Fábrica de cenários de teste ---

## Grade de teste plana e previsível. Uso ela em vez do mapa real sempre que o
## que está sendo verificado é a REGRA, não o desenho — assim redesenhar
## Vaelthar não quebra a suíte inteira.
func _grade(linhas: Array) -> BattleGrid:
	var g := BattleGrid.new()
	g.carregar(linhas)
	return g


func _unidade(nome: String, aliado: bool, celula: Vector2i, mob := 4) -> TacticalUnit:
	var u := TacticalUnit.new()
	u.unit_name = nome
	u.is_ally = aliado
	u.cell = celula
	u.move_range = mob
	u.max_hp = 100.0
	u.hp = 100.0
	u.max_mp = 30.0
	u.mp = 30.0
	u.atk = 30.0
	u.def = 10.0
	u.mat = 30.0
	u.mdf = 10.0
	u.agi = 10.0
	u.luk = 0.0
	return u


func _batalha_simples() -> TacticsBattle:
	var b := TacticsBattle.new(SEMENTE)
	var a := UnitFactory.do_personagem("Brenna", "vanguarda", 8)
	var c := UnitFactory.do_personagem("Tobias", "vigilia", 8)
	var inimigos := UnitFactory.carregar_inimigos(["Eco_Comum", "Eco_Comum"])
	b.iniciar("vaelthar", [a, c], inimigos)
	return b


## --- Testes ---

func _teste_mapa_carrega() -> void:
	print("\n[o mapa vira grade]")
	var m := TerrainMaps.obter("vaelthar")
	var g := _grade(m["mapa"])
	_ok(g.width == 13 and g.height == 11, "Vaelthar tem 13x11 tiles")
	_ok(g.pisavel(Vector2i(6, 10)), "o pátio ao sul é caminhável")
	_ok(not g.pisavel(Vector2i(2, 0)), "a coluna do santuário bloqueia")
	_ok(not g.pisavel(Vector2i(5, 6)), "o rasgo no meio não é piso")
	_ok(g.altura(Vector2i(6, 1)) == 3, "o topo do santuário está 3 degraus acima")
	_ok(g.custo(Vector2i(0, 2)) == 3, "a água alagada custa 3 para atravessar")


func _teste_alcance_respeita_terreno() -> void:
	print("\n[o alcance é recortado pelo custo e pelo degrau]")
	## Linha do meio: laje, escombro, laje. O escombro custa 2.
	var g := _grade(["....", ".x..", "...."])
	var u := _unidade("Sonda", true, Vector2i(0, 0), 2)
	g.colocar(u, u.cell)
	var r := GridPathfinder.varrer(g, u)
	_ok(r.custo_de(Vector2i(2, 0)) == 2, "andando so em laje, 2 pontos levam 2 tiles")
	_ok(not r.alcanca(Vector2i(1, 1)), "o escombro custa 2, entao com 2 pontos nao da para entrar nele vindo de longe")

	## Com um ponto a mais o mesmo tile passa a caber: e o custo que corta, nao a distancia.
	var u3 := _unidade("Sonda", true, Vector2i(0, 0), 3)
	g.remover(u)
	g.colocar(u3, u3.cell)
	var r3 := GridPathfinder.varrer(g, u3)
	_ok(r3.custo_de(Vector2i(1, 1)) == 3, "com 3 pontos ele entra, pagando os 3")

	## Degrau de 2 é parede: só se sobe um por passo.
	var g2 := _grade([".2..", "....", "...."])
	var u2 := _unidade("Sonda", true, Vector2i(0, 0), 4)
	g2.colocar(u2, u2.cell)
	var r2 := GridPathfinder.varrer(g2, u2)
	_ok(not r2.alcanca(Vector2i(1, 0)), "um degrau de 2 não é escalável de uma vez")


func _teste_alcance_nao_vaza_do_mapa() -> void:
	print("\n[os limites do mapa seguram tudo]")
	var g := _grade(["...", "...", "..."])
	for canto in [Vector2i(0, 0), Vector2i(2, 0), Vector2i(0, 2), Vector2i(2, 2)]:
		var u := _unidade("Canto", true, canto, 9)
		g.colocar(u, canto)
		var r := GridPathfinder.varrer(g, u)
		var vazou := false
		for c in r.custos.keys():
			if not g.dentro(c):
				vazou = true
		_ok(not vazou, "partindo de %s nenhum tile alcançado está fora" % str(canto))
		g.remover(u)

	var solto := _unidade("Solto", true, Vector2i(0, 0))
	_ok(GridPathfinder.anel(g, Vector2i(0, 0), 1, 5).size() > 0, "o anel devolve tiles")
	var fora := false
	for c in GridPathfinder.anel(g, Vector2i(0, 0), 1, 5):
		if not g.dentro(c):
			fora = true
	_ok(not fora, "e o anel de ataque também é aparado pela borda")
	_ok(solto != null, "sanidade")


func _teste_caminho_contorna_abismo() -> void:
	print("\n[o caminho contorna o buraco]")
	## Parede de abismo com uma única passagem embaixo.
	var g := _grade(["....", ".  .", "...."])
	var u := _unidade("Sonda", true, Vector2i(0, 1), 8)
	g.colocar(u, u.cell)
	var r := GridPathfinder.varrer(g, u)
	var rota := GridPathfinder.caminho(r, Vector2i(0, 1), Vector2i(3, 1))
	_ok(rota.size() > 0, "existe rota até o outro lado")
	var pisou_no_vazio := false
	for c in rota:
		if not g.pisavel(c):
			pisou_no_vazio = true
	_ok(not pisou_no_vazio, "e ela não atravessa o abismo")
	_ok(rota.size() >= 6, "o desvio é mais longo que a linha reta (%d passos)" % rota.size())


func _teste_movimento_e_cancelamento() -> void:
	print("\n[mover, cancelar, mover de novo]")
	var b := _batalha_simples()
	## Força a vez de um aliado para o teste não depender da ordem de agilidade.
	while b.atual != null and not b.atual.is_ally:
		b.avancar_turno()

	var origem := b.atual.cell
	var facing := b.atual.facing
	var destinos := b.tiles_de_movimento()
	_ok(destinos.size() > 0, "há para onde ir")

	var alvo: Vector2i = origem
	for c in destinos:
		if c != origem:
			alvo = c
			break

	var rota := b.mover_para(alvo)
	_ok(rota.size() >= 2, "o movimento devolveu um caminho")
	_ok(b.atual.cell == alvo, "a unidade está no destino")
	_ok(b.grid.ocupante(origem) == null, "e o tile de origem ficou livre")
	_ok(b.fase == TacticsBattle.Fase.MENU, "e a fase virou MENU")

	_ok(b.cancelar_movimento(origem, facing), "cancelar é aceito antes de agir")
	_ok(b.atual.cell == origem, "a unidade voltou")
	_ok(b.fase == TacticsBattle.Fase.MOVER, "e a fase voltou para MOVER")

	## Destino fora do alcance é recusado sem efeito colateral.
	_ok(b.mover_para(Vector2i(99, 99)).is_empty(), "destino fora do mapa é recusado")
	_ok(b.atual.cell == origem, "e a unidade não saiu do lugar")


func _teste_alvo_valido_e_invalido() -> void:
	print("\n[alvo válido e alvo inválido]")
	var g := _grade(["....."])
	var b := TacticsBattle.new(SEMENTE)
	b.grid = g
	b.mapa = {"segredos": {}}
	var heroi := _unidade("Herói", true, Vector2i(0, 0))
	var vilao := _unidade("Vilão", false, Vector2i(1, 0))
	var amigo := _unidade("Amigo", true, Vector2i(2, 0))
	g.colocar(heroi, heroi.cell)
	g.colocar(vilao, vilao.cell)
	g.colocar(amigo, amigo.cell)
	b.aliados = [heroi, amigo]
	b.inimigos = [vilao]
	b.atual = heroi
	heroi.iniciar_turno()

	_ok(b.atacar(Vector2i(1, 0)) != null, "bater no inimigo colado funciona")

	heroi.acted = false
	_ok(b.atacar(Vector2i(2, 0)) == null, "bater no aliado é recusado")
	_ok(b.atacar(Vector2i(4, 0)) == null, "bater fora do alcance é recusado")
	_ok(b.atacar(Vector2i(3, 0)) == null, "bater em tile vazio é recusado")

	var cura := TacticalSkill.criar(BuildLibrary.BUILDS["vigilia"]["habilidade"])
	_ok(b.alvo_valido(cura, Vector2i(2, 0), heroi), "cura aceita aliado")
	_ok(not b.alvo_valido(cura, Vector2i(1, 0), heroi), "cura recusa inimigo")


func _teste_area_de_habilidade() -> void:
	print("\n[área de efeito]")
	var g := _grade([".....", ".....", "....."])
	var cruz := GridPathfinder.area(g, Vector2i(2, 1), "cruz", 1)
	_ok(cruz.size() == 5, "a cruz de tamanho 1 cobre 5 tiles")
	var losango := GridPathfinder.area(g, Vector2i(2, 1), "losango", 1)
	_ok(losango.size() == 5, "o losango de raio 1 também cobre 5")
	var losango2 := GridPathfinder.area(g, Vector2i(2, 1), "losango", 2)
	_ok(losango2.size() == 11, "o de raio 2 cobre 11 (aparado pela borda)")
	var borda := GridPathfinder.area(g, Vector2i(0, 0), "losango", 2)
	var fora := false
	for c in borda:
		if not g.dentro(c):
			fora = true
	_ok(not fora, "no canto do mapa a área é aparada, não estoura")

	## A habilidade de área acerta os dois inimigos e ignora o aliado no meio.
	var b := TacticsBattle.new(SEMENTE)
	b.grid = g
	b.mapa = {"segredos": {}}
	var mago := _unidade("Mago", true, Vector2i(0, 1))
	mago.mp = 99.0
	mago.max_mp = 99.0
	var v1 := _unidade("V1", false, Vector2i(2, 1))
	var v2 := _unidade("V2", false, Vector2i(3, 1))
	var pj := _unidade("PJ", true, Vector2i(2, 0))
	for u in [mago, v1, v2, pj]:
		g.colocar(u, u.cell)
	b.aliados = [mago, pj]
	b.inimigos = [v1, v2]
	b.atual = mago
	mago.iniciar_turno()

	var bola := TacticalSkill.criar(BuildLibrary.BUILDS["cinza"]["habilidade"])
	var golpes := b.usar_habilidade(bola, Vector2i(2, 1))
	_ok(golpes.size() == 2, "os dois inimigos do losango foram atingidos")
	_ok(_quase(pj.hp, 100.0), "e o aliado dentro da área não tomou nada")


func _teste_mp_barra_a_habilidade() -> void:
	print("\n[MP trava a habilidade]")
	var g := _grade(["...."])
	var b := TacticsBattle.new(SEMENTE)
	b.grid = g
	b.mapa = {"segredos": {}}
	var mago := _unidade("Mago", true, Vector2i(0, 0))
	var vilao := _unidade("Vilão", false, Vector2i(2, 0))
	g.colocar(mago, mago.cell)
	g.colocar(vilao, vilao.cell)
	b.aliados = [mago]
	b.inimigos = [vilao]
	b.atual = mago
	mago.iniciar_turno()

	var bola := TacticalSkill.criar(BuildLibrary.BUILDS["cinza"]["habilidade"])
	mago.mp = bola.custo_mp - 1.0
	_ok(b.usar_habilidade(bola, Vector2i(2, 0)).is_empty(), "sem MP não sai")
	_ok(not mago.acted, "e o turno não foi consumido à toa")

	mago.mp = bola.custo_mp
	var antes := mago.mp
	_ok(b.usar_habilidade(bola, Vector2i(2, 0)).size() == 1, "com MP exato sai")
	_ok(_quase(mago.mp, antes - bola.custo_mp), "e o MP foi debitado certo")


func _teste_costas_e_altura_pesam() -> void:
	print("\n[posição vale tanto quanto atributo]")
	## Alvo olhando para o norte; quem bate vindo do norte pega as costas.
	var g := _grade(["...", "...", "..."])
	var atacante := _unidade("A", true, Vector2i(1, 0))
	var alvo := _unidade("B", false, Vector2i(1, 1))
	alvo.facing = Vector2i(0, -1)
	g.colocar(atacante, atacante.cell)
	g.colocar(alvo, alvo.cell)
	## O alvo olha para o norte. Quem vem do norte está na cara dele.
	_ok(TacticalCombat.orientacao(atacante, alvo) == "frente",
		"vindo do lado para onde o alvo olha, o golpe é de frente")

	atacante.cell = Vector2i(1, 2)
	_ok(TacticalCombat.orientacao(atacante, alvo) == "costas",
		"vindo por trás dele, é golpe pelas costas")
	atacante.cell = Vector2i(0, 1)
	_ok(TacticalCombat.orientacao(atacante, alvo) == "flanco", "pelo lado é flanco")

	var g2 := _grade(["2.."])
	var alto := _unidade("Alto", true, Vector2i(0, 0))
	var baixo := _unidade("Baixo", false, Vector2i(1, 0))
	g2.colocar(alto, alto.cell)
	g2.colocar(baixo, baixo.cell)
	_ok(TacticalCombat.vantagem_altura(g2, alto, baixo) == 2, "dois degraus acima = +2")
	_ok(TacticalCombat.vantagem_altura(g2, baixo, alto) == -2, "e -2 para quem está embaixo")
	_ok(TacticalCombat.chance_acerto(g2, alto, baixo) > TacticalCombat.chance_acerto(g2, baixo, alto),
		"de cima se acerta mais")


func _teste_morte_remove_e_da_exp() -> void:
	print("\n[morte, remoção e EXP]")
	var g := _grade(["..."])
	var b := TacticsBattle.new(SEMENTE)
	b.grid = g
	b.mapa = {"segredos": {}}
	var heroi := _unidade("Herói", true, Vector2i(0, 0))
	heroi.level = 1
	heroi.exp_total = TacticalUnit.exp_para_nivel(1)
	var vilao := _unidade("Vilão", false, Vector2i(1, 0))
	vilao.hp = 1.0
	vilao.exp_reward = 500
	g.colocar(heroi, heroi.cell)
	g.colocar(vilao, vilao.cell)
	b.aliados = [heroi]
	b.inimigos = [vilao]
	b.atual = heroi
	heroi.iniciar_turno()

	## Lambda em GDScript captura por VALOR, entao um bool solto nunca voltaria.
	## O array e capturado por referencia e serve de recipiente.
	var caiu := [false]
	b.unidade_caiu.connect(func(_u): caiu[0] = true)
	var g1 := b.atacar(Vector2i(1, 0))
	_ok(g1 != null and g1.matou, "o golpe derrubou o alvo")
	_ok(not vilao.is_alive(), "o alvo está morto")
	_ok(caiu[0], "o sinal de queda saiu")
	_ok(b.grid.ocupante(Vector2i(1, 0)) == null, "e o tile dele foi liberado")
	_ok(heroi.level > 1, "a EXP da vitória subiu o nível (nível %d)" % heroi.level)
	_ok(heroi.exp_ratio() >= 0.0 and heroi.exp_ratio() <= 1.0, "a barra de EXP fica entre 0 e 1")


func _teste_ordem_por_agilidade() -> void:
	print("\n[ordem de turno e troca de lado]")
	var b := _batalha_simples()
	_ok(b.ordem.size() == 4, "a ordem tem as 4 unidades vivas")
	var ordenada := true
	for i in range(1, b.ordem.size()):
		if b.ordem[i - 1].agi < b.ordem[i].agi:
			ordenada = false
	_ok(ordenada, "e está da maior agilidade para a menor")

	var viu_aliado := false
	var viu_inimigo := false
	for u in b.ordem:
		if u.is_ally:
			viu_aliado = true
		else:
			viu_inimigo = true
	_ok(viu_aliado and viu_inimigo, "os dois lados entram na mesma ordem")

	var rodada_antes := b.rodada
	for i in range(b.ordem.size()):
		b.avancar_turno()
	_ok(b.rodada == rodada_antes + 1 or b.terminou(), "esgotar a ordem abre a rodada seguinte")


func _teste_batalha_inteira_termina() -> void:
	print("\n[a batalha vai até o fim sozinha]")
	var b := _batalha_simples()
	var fim := [false, false]  ## [acabou, venceu] — recipiente para o lambda
	b.batalha_terminou.connect(func(v):
		fim[0] = true
		fim[1] = v)

	## Deixa a IA jogar os dois lados. Se o loop de turno tiver qualquer trava,
	## isso estoura o teto e o teste falha em vez de pendurar.
	var passos := 0
	while not b.terminou() and passos < 400:
		passos += 1
		var u := b.atual
		if u == null:
			break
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
		b.avancar_turno()

	_ok(passos < 400, "terminou em %d turnos, sem loop infinito" % passos)
	_ok(fim[0], "o sinal de fim saiu")
	_ok(b.vivos(b.aliados).is_empty() or b.vivos(b.inimigos).is_empty(),
		"um dos lados foi zerado (vitória=%s)" % str(fim[1]))


func _teste_builds_definem_a_funcao() -> void:
	print("\n[a build é quem manda, não o personagem]")
	## O mesmo personagem, duas builds: tem que sair diferente.
	var tanque := UnitFactory.do_personagem("Brenna", "baluarte", 8)
	var mago := UnitFactory.do_personagem("Brenna", "cinza", 8)
	_ok(tanque.max_hp > mago.max_hp, "de Baluarte ela tem mais HP que de Cinza")
	_ok(mago.mat > tanque.mat, "e de Cinza tem mais poder mágico")
	_ok(mago.max_mp > tanque.max_mp, "e mais MP")
	_ok(tanque.move_range < UnitFactory.do_personagem("Brenna", "lamina", 8).move_range,
		"Baluarte anda menos que Lâmina")

	## Dois personagens DIFERENTES na mesma build: têm que sair idênticos, senão
	## a escolha de build seria falsa.
	var a := UnitFactory.do_personagem("Brenna", "vigilia", 8)
	var c := UnitFactory.do_personagem("Ondina", "vigilia", 8)
	_ok(_quase(a.max_hp, c.max_hp) and _quase(a.atk, c.atk) and _quase(a.mat, c.mat),
		"personagens diferentes na mesma build têm os mesmos números")
	_ok(a.unit_name != c.unit_name, "mas continuam sendo pessoas diferentes")
	_ok(a.skill != null and a.skill.id == "balsamo_de_vaelthar",
		"e a habilidade vem da build")

	var todas_ok := true
	for id in BuildLibrary.ids():
		var u := UnitFactory.do_personagem("Kael", id, 8)
		if u.skill == null or u.max_hp <= 0.0 or u.move_range <= 0:
			todas_ok = false
	_ok(todas_ok, "as %d builds montam uma unidade válida" % BuildLibrary.ids().size())


func _teste_loadout_resiste_a_lixo() -> void:
	print("\n[o loadout aguenta arquivo ruim]")
	var l := PartyLoadout.sugestao()
	_ok(l.ordem.size() == 5, "a sugestão traz 5 personagens")
	_ok(l.build_de("Brenna") == "vanguarda", "com a build gravada")
	_ok(l.build_de("NinguemAqui") == BuildLibrary.PADRAO, "quem não tem build cai no padrão")

	_ok(l.atribuir("Brenna", "cinza"), "atribuir uma build existente é aceito")
	_ok(l.build_de("Brenna") == "cinza", "e a troca vale na hora")
	_ok(not l.atribuir("Brenna", "necromante_do_caos"), "build inexistente é recusada")
	_ok(l.build_de("Brenna") == "cinza", "e não estraga o que já estava lá")

	var antes := l.ordem[0]
	_ok(l.trocar_posicao(0, 1), "dá para trocar a ordem de entrada")
	_ok(l.ordem[1] == antes, "e a troca aconteceu de verdade")
	_ok(not l.trocar_posicao(0, 99), "índice fora da lista é recusado")

	var party := UnitFactory.party_do_loadout(l)
	_ok(party.size() == l.ordem.size(), "o loadout vira uma party do mesmo tamanho")


func _teste_segredo_dispara_uma_vez() -> void:
	print("\n[o tile secreto só entrega uma vez]")
	var b := _batalha_simples()
	while b.atual != null and not b.atual.is_ally:
		b.avancar_turno()

	var alvo := Vector2i(2, 8)
	b.grid.colocar(b.atual, Vector2i(2, 9))
	b.atual.moved = false
	b.fase = TacticsBattle.Fase.MOVER
	b.atual.mp = 0.0
	b._recalcular_alcance()

	_ok(b.segredos_achados() == 0, "começa sem nenhum segredo achado")
	b.mover_para(alvo)
	_ok(b.segredos_achados() == 1, "pisar na laje solta conta como descoberta")
	_ok(b.atual.mp > 0.0, "e devolveu o MP")

	b.atual.mp = 0.0
	b.atual.moved = false
	b.fase = TacticsBattle.Fase.MOVER
	b._recalcular_alcance()
	b.grid.colocar(b.atual, Vector2i(2, 9))
	b.mover_para(alvo)
	_ok(b.segredos_achados() == 1, "pisar de novo não conta outra vez")
	_ok(_quase(b.atual.mp, 0.0), "e não devolve MP de novo")


func _teste_conjurar_no_vazio_nao_trava() -> void:
	print("
[conjurar sem acertar ninguém não cobra nem trava]")
	## Regressão: a versão anterior marcava o turno como gasto e mudava de fase
	## mesmo sem atingir nada. A cena, sem golpe para animar, voltava antes de
	## encerrar o turno — e o jogo congelava de vez, sem erro nenhum no log.
	var g := _grade(["........", "........", "........"])
	var b := TacticsBattle.new(SEMENTE)
	b.grid = g
	b.mapa = {"segredos": {}}
	var mago := _unidade("Mago", true, Vector2i(0, 1))
	## Dentro do alcance da habilidade (max 4), mas fora da area do tile de teste.
	var longe := _unidade("Longe", false, Vector2i(4, 1))
	g.colocar(mago, mago.cell)
	g.colocar(longe, longe.cell)
	b.aliados = [mago]
	b.inimigos = [longe]
	b.atual = mago
	mago.iniciar_turno()

	var bola := TacticalSkill.criar(BuildLibrary.BUILDS["cinza"]["habilidade"])
	mago.max_mp = 99.0
	mago.mp = 99.0
	var mp_antes := mago.mp
	var fase_antes := b.fase

	## Tile dentro do alcance, mas com o inimigo fora da área de efeito.
	## Losango de raio 1 em (2,1) cobre ate (3,1) — o inimigo em (4,1) fica fora.
	var golpes := b.usar_habilidade(bola, Vector2i(2, 1))
	_ok(golpes.is_empty(), "não atinge ninguém")
	_ok(_quase(mago.mp, mp_antes), "não cobra MP")
	_ok(not mago.acted, "não consome a ação")
	_ok(b.fase == fase_antes, "não muda de fase")

	## E continua conseguindo agir de verdade em seguida.
	var bons := b.usar_habilidade(bola, Vector2i(4, 1))
	_ok(bons.size() == 1, "e a mesma unidade ainda consegue conjurar num alvo real")
	_ok(mago.acted, "aí sim a ação é consumida")


func _teste_resistencia_elemental() -> void:
	print("\n[resistencia elemental muda o dano, e nao o acerto]")
	## O desenho e este: magia nunca erra, mas o mesmo feitico rende diferente
	## conforme o alvo. Assim conjurar continua confiavel e ESCOLHER continua
	## importando — sem devolver azar ao jogador.
	var g := _grade(["....."])
	var b := TacticsBattle.new(SEMENTE)
	b.grid = g
	b.mapa = {"segredos": {}}

	var mago := _unidade("Mago", true, Vector2i(0, 0))
	mago.mat = 60.0
	var neutro := _unidade("Neutro", false, Vector2i(1, 0))
	var resistente := _unidade("Resistente", false, Vector2i(2, 0))
	resistente.resistencias = {Elements.BRASA: Elements.FORTE}
	var fragil := _unidade("Fragil", false, Vector2i(3, 0))
	fragil.resistencias = {Elements.BRASA: Elements.FRACO}
	var imune := _unidade("Imune", false, Vector2i(4, 0))
	imune.resistencias = {Elements.BRASA: Elements.IMUNE}
	for u in [mago, neutro, resistente, fragil, imune]:
		g.colocar(u, u.cell)

	var gn := TacticalCombat.resolver(g, mago, neutro, 1.0, true, b.rng, Elements.BRASA)
	var gr := TacticalCombat.resolver(g, mago, resistente, 1.0, true, b.rng, Elements.BRASA)
	var gf := TacticalCombat.resolver(g, mago, fragil, 1.0, true, b.rng, Elements.BRASA)
	var gi := TacticalCombat.resolver(g, mago, imune, 1.0, true, b.rng, Elements.BRASA)

	## O fator vai no resultado, e e por ele que se compara. Comparar UMA rolagem
	## contra outra nao mede nada: critico e variacao abafam a resistencia — foi
	## exatamente assim que a primeira versao deste teste falhou.
	_ok(_quase(gn.fator_elemental, Elements.NEUTRO), "o neutro sai com fator 1")
	_ok(_quase(gr.fator_elemental, Elements.FORTE), "o resistente sai com fator reduzido")
	_ok(_quase(gf.fator_elemental, Elements.FRACO), "o fragil sai com fator aumentado")

	## E o dano medio, sobre muitas rolagens, segue o fator.
	var soma_r := 0.0
	var soma_f := 0.0
	for i in range(300):
		soma_r += TacticalCombat.resolver(g, mago, resistente, 1.0, true, b.rng, Elements.BRASA).dano
		soma_f += TacticalCombat.resolver(g, mago, fragil, 1.0, true, b.rng, Elements.BRASA).dano
	_ok(soma_f > soma_r * 1.5, "na media, o fragil toma bem mais que o resistente (%d vs %d)" % [
		int(soma_f / 300.0), int(soma_r / 300.0)])
	_ok(gi.acertou and _quase(gi.dano, 0.0), "imune toma zero, mas o golpe ainda 'acerta' para poder ser anunciado")
	_ok(_quase(gi.alvo.hp, gi.alvo.max_hp), "e a vida do imune nao muda")

	## Elemento errado nao vira erro de mira: continua acertando.
	_ok(gr.acertou and gf.acertou, "resistencia nunca faz a magia errar")
	_ok(Elements.rotulo(Elements.IMUNE) == "Imune", "o rotulo de imune existe para o HUD")
	_ok(Elements.rotulo(Elements.NEUTRO) == "", "e o neutro nao polui a tela com etiqueta")


func _teste_recarga_bloqueia_e_libera() -> void:
	print("\n[recarga segura a habilidade por alguns turnos]")
	var g := _grade(["...."])
	var b := TacticsBattle.new(SEMENTE)
	b.grid = g
	b.mapa = {"segredos": {}}
	var mago := _unidade("Mago", true, Vector2i(0, 0))
	mago.max_mp = 999.0
	mago.mp = 999.0
	var vilao := _unidade("Vilao", false, Vector2i(2, 0))
	vilao.max_hp = 9999.0
	vilao.hp = 9999.0
	g.colocar(mago, mago.cell)
	g.colocar(vilao, vilao.cell)
	b.aliados = [mago]
	b.inimigos = [vilao]
	b.atual = mago
	mago.iniciar_turno()

	var bola := TacticalSkill.criar(BuildLibrary.BUILDS["cinza"]["habilidade"])
	_ok(bola.recarga > 0, "a habilidade tem recarga declarada (%d)" % bola.recarga)
	_ok(b.pode_usar(mago, bola), "com tudo cheio, da para usar")

	b.usar_habilidade(bola, Vector2i(2, 0))
	_ok(mago.recarga_de(bola.id) == bola.recarga, "usar liga a recarga cheia")
	_ok(not b.pode_usar(mago, bola), "e ela fica travada")
	_ok(b.motivo_bloqueio(mago, bola).begins_with("recarga"), "o menu tem um motivo para mostrar")

	## Cada turno DELA desconta um. Contar em turnos da unidade, e nao em rodadas,
	## e o que casa com a forma como o jogador conta.
	for i in range(bola.recarga):
		mago.iniciar_turno()
	_ok(mago.recarga_de(bola.id) == 0, "depois de %d turnos dela, zerou" % bola.recarga)
	_ok(b.pode_usar(mago, bola), "e voltou a ficar disponivel")

	## MP zerado tambem bloqueia, com outro motivo.
	mago.mp = 0.0
	_ok(not b.pode_usar(mago, bola), "sem MP tambem bloqueia")
	_ok(b.motivo_bloqueio(mago, bola) == "sem MP", "e o motivo e outro")


func _teste_itens_da_bolsa() -> void:
	print("\n[a bolsa e do grupo e o item gasta a acao]")
	var bolsa := Inventory.inicial()
	_ok(not bolsa.vazia(), "a bolsa comeca com coisa dentro")
	_ok(bolsa.quantidade("erva_vaelthar") > 0, "tem erva")
	_ok(not bolsa.tem("item_que_nao_existe"), "item inexistente nao esta la")

	var g := _grade(["....."])
	var b := TacticsBattle.new(SEMENTE)
	b.grid = g
	b.mapa = {"segredos": {}}
	b.inventario = bolsa
	var heroi := _unidade("Heroi", true, Vector2i(0, 0))
	var ferido := _unidade("Ferido", true, Vector2i(1, 0))
	ferido.hp = 20.0
	var vilao := _unidade("Vilao", false, Vector2i(2, 0))
	for u in [heroi, ferido, vilao]:
		g.colocar(u, u.cell)
	b.aliados = [heroi, ferido]
	b.inimigos = [vilao]
	b.atual = heroi
	heroi.iniciar_turno()

	var antes := bolsa.quantidade("erva_vaelthar")
	var golpes := b.usar_item("erva_vaelthar", Vector2i(1, 0))
	_ok(golpes.size() == 1, "a erva alcanca o aliado colado")
	_ok(ferido.hp > 20.0, "e curou (%d de HP)" % int(ferido.hp))
	_ok(bolsa.quantidade("erva_vaelthar") == antes - 1, "gastou uma da bolsa")
	_ok(heroi.acted, "e consumiu a acao do turno")

	## Mirar em quem nao serve nao pode cobrar nada.
	heroi.acted = false
	var antes2 := bolsa.quantidade("pedra_brasa")
	_ok(b.usar_item("pedra_brasa", Vector2i(4, 0)).is_empty(), "pedra em tile vazio nao faz nada")
	_ok(bolsa.quantidade("pedra_brasa") == antes2, "e nao sai da bolsa")
	_ok(not heroi.acted, "nem gasta o turno")

	## A pedra ignora atributo: e valor fixo, para servir a qualquer build.
	var fraco := _unidade("Fraco", true, Vector2i(0, 0))
	fraco.atk = 1.0
	fraco.mat = 1.0
	var gp := TacticalCombat.resolver_fixo(vilao, 70.0, Elements.BRASA, b.rng)
	_ok(gp.dano > 40.0, "a pedra bate forte mesmo na mao de quem nao tem poder (%d)" % int(gp.dano))
	_ok(fraco != null, "sanidade")

	## Essencia devolve MP e nao passa do maximo.
	var seco := _unidade("Seco", true, Vector2i(3, 0))
	seco.max_mp = 30.0
	seco.mp = 25.0
	var gm := TacticalCombat.resolver_mp(seco, 45.0)
	_ok(_quase(gm.mp, 5.0), "so devolve o que cabe (%d)" % int(gm.mp))

	## Esvaziar a bolsa tem que ser detectavel, senao o menu oferece nada.
	var so_um := Inventory.new()
	so_um.guardar("erva_vaelthar", 1)
	_ok(so_um.consumir("erva_vaelthar"), "consumir o ultimo funciona")
	_ok(so_um.vazia(), "e a bolsa fica vazia")
	_ok(not so_um.consumir("erva_vaelthar"), "consumir de bolsa vazia e recusado")
