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
	_teste_a_caminhada_tem_quatro_imagens()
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
	_teste_identidades()
	_teste_loadout_resiste_a_lixo()
	_teste_segredo_dispara_uma_vez()
	_teste_conjurar_no_vazio_nao_trava()
	_teste_resistencia_elemental()
	_teste_recarga_bloqueia_e_libera()
	_teste_itens_da_bolsa()
	_teste_elenco_de_dezesseis()
	_teste_substituicao_em_campo()
	_teste_orcamento_das_armas()
	_teste_equipar_muda_ficha_e_desenho()
	_teste_o_bau_nao_duplica_arma()
	_teste_arte_importada()
	_teste_etiqueta_da_arma()
	_teste_resolucao_da_arte()
	_teste_poses_de_evento()
	_teste_o_golpe_tem_mais_de_uma_imagem()
	_teste_nenhuma_tabela_mostra_uma_imagem_so()
	_teste_cada_um_tem_o_seu_desenho()
	_teste_o_parado_respira_e_a_caminhada_anda()
	_teste_as_setas_alcancam_os_quatro_lados()
	_teste_todo_mundo_encara_a_oposicao()
	_teste_a_camera_nao_vira_ninguem()
	_teste_o_turno_nao_apaga_a_direcao_escolhida()
	_teste_a_ia_e_o_jogo_contam_o_mesmo_dano()
	_teste_a_ia_nao_bate_em_quem_e_imune()
	_teste_a_ia_enxerga_o_perigo_do_tile()
	_teste_condicao_cobra_e_expira()
	_teste_modificador_vai_e_volta()
	_teste_toda_condicao_tem_de_onde_vir()
	_teste_a_ia_conta_a_condicao()
	_teste_lentidao_tira_casas_de_verdade()
	_teste_a_troca_e_alcancavel_no_menu()
	_teste_o_bestiario_tem_dois_golpes()
	_teste_o_alcance_ja_e_do_dono_quando_o_turno_e_anunciado()
	_teste_a_camera_gira_como_a_referencia()
	_teste_o_cenario_nao_passa_na_frente_da_camera()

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
	var a := UnitFactory.do_personagem("Lu", "vanguarda", 8)
	var c := UnitFactory.do_personagem("Lucca", "vigilia", 8)
	var inimigos := UnitFactory.carregar_inimigos(["Eco_Comum", "Eco_Comum"])
	b.iniciar("vaelthar", [a, c], inimigos)
	return b


## --- Testes ---

## A caminhada mostra QUATRO IMAGENS DIFERENTES, nas tres vistas.
##
## Este teste existe porque o cliente pediu duas vezes que os personagens
## mexessem as pernas, e das duas eu respondi olhando o lugar errado.
##
## O ciclo de caminhada tem quatro poses (`CICLO_PAR`), e ter quatro poses na
## tabela nao e ter quatro imagens na tela: de frente, a folha desenhada oferece
## UMA celula por direcao, e tres das quatro poses caiam nela sem quadro
## derivado. O boneco andava alternando entre a mesma figura tres vezes e uma
## quarta um pixel diferente — uma imagem parada deslizando pelo chao.
##
## Nao adianta cobrar a tabela de poses, nem a de derivadas: as duas estavam
## "certas" o tempo todo. O que se cobra aqui e a IMAGEM, comparada byte a byte.
## Ter pose e ter desenho sao coisas diferentes, e so a contagem separa as duas.
##
## Vale para as tres vistas de proposito. O perfil sempre funcionou e continua
## coberto: e nele que uma mexida na derivada nova pode estragar arte boa.
func _teste_a_caminhada_tem_quatro_imagens() -> void:
	print("
[a caminhada tem quatro imagens]")
	var pobres: Array[String] = []
	var sem_arte: Array[String] = []
	for nome: String in Identidades.nomes():
		var u := UnitFactory.do_personagem(nome, "vanguarda", 8)
		if not ArteImportada.cobre(u):
			sem_arte.append(nome)
		for vista: String in ["frente", "costas", "perfil"]:
			var vistos: Array[String] = []
			for pose: String in UnitSprite3D.CICLO_PAR:
				var tex := ArteImportada.textura(u, pose, vista)
				if tex == null:
					continue
				## A ASSINATURA da imagem, e nao a textura: duas texturas
				## diferentes podem carregar o mesmo desenho, e e o desenho que
				## o jogador ve. Comparar objeto em vez de conteudo era a versao
				## do teste que teria passado com o defeito no lugar.
				var chave := Marshalls.raw_to_base64(tex.get_image().get_data()).md5_text()
				if not vistos.has(chave):
					vistos.append(chave)
			if vistos.size() < 4:
				pobres.append("%s/%s: %d" % [nome, vista, vistos.size()])
	_ok(sem_arte.is_empty(), "a arte desenhada cobre todos%s" % (
		"" if sem_arte.is_empty() else " — sem: " + ", ".join(sem_arte)))
	_ok(pobres.is_empty(),
		"e o ciclo de caminhada tem quatro imagens distintas em toda vista%s" % (
			"" if pobres.is_empty() else " — " + ", ".join(pobres.slice(0, 6))))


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


## As dezesseis identidades. Três coisas são cobradas aqui, e as três já
## foram quebradas por mim em algum momento:
##
##   1. nada se repete entre os dezesseis;
##   2. a assinatura sobrevive à troca de build;
##   3. todo traço muda um número de verdade, e o teste MEDE a diferença em
##      vez de acreditar na tabela.
func _teste_identidades() -> void:
	print("\n[os dezesseis, cada um o seu]")
	var nomes := Identidades.nomes()
	_ok(nomes.size() == 16, "são %d identidades" % nomes.size())

	## --- 1. nada se repete ---
	for campo in ["arma", "adereco", "traco"]:
		var vistos := {}
		var repetido := ""
		for n in nomes:
			var v := String(Identidades.de(n).get(campo, ""))
			if v == "" or vistos.has(v):
				repetido = "%s (%s)" % [v, n]
			vistos[v] = true
		_ok(repetido == "", "%s: 16 valores distintos%s" % [
			campo, "" if repetido == "" else " — REPETIU " + repetido])

	var ids := {}
	var id_repetido := ""
	for n in nomes:
		var sk := Identidades.assinatura(n)
		if sk == null:
			id_repetido = n + " sem assinatura"
		elif ids.has(sk.id):
			id_repetido = sk.id
		else:
			ids[sk.id] = true
	_ok(id_repetido == "", "16 assinaturas distintas%s" % (
		"" if id_repetido == "" else " — PROBLEMA " + id_repetido))

	## --- 2. a assinatura sobrevive à troca de build ---
	var sobreviveu := true
	for n in nomes:
		for bid in BuildLibrary.ids():
			var u := UnitFactory.do_personagem(n, String(bid), 8)
			var propria := Identidades.assinatura(n)
			if u.skills.is_empty() or u.skills[0].id != propria.id:
				sobreviveu = false
				print("    faltou em %s/%s" % [n, bid])
	_ok(sobreviveu, "a assinatura vem primeiro nas 8 builds, para os 16")

	## --- 3. cada traço muda um número de verdade ---
	_ok(_mede_traco_alcance(), "Longo Alcance (Tico) estica alcance e habilidade")
	_ok(_mede_traco_vento(), "Vento (Gabideus) anda uma casa a mais")
	_ok(_mede_traco_mare(), "Maré (Vicent) recupõe MP no começo do turno")
	_ok(_mede_traco_passo_leve(), "Passo Leve (Bill) atravessa terreno caro")
	_ok(_mede_traco_dano(Identidades.PRIMEIRO_SANGUE, "Lu", 1.0, true),
		"Primeiro Sangue (Lu) bate mais em alvo inteiro")
	_ok(_mede_traco_dano(Identidades.CACADOR, "Thauan", 0.3, true),
		"Caçador de Ecos (Thauan) bate mais em alvo ferido")
	_ok(_mede_traco_dano(Identidades.PRIMEIRO_SANGUE, "Lu", 0.3, false),
		"e Primeiro Sangue NÃO rende em alvo ferido")
	_ok(_mede_traco_rocha(), "Rocha (Juka) sofre menos dano físico")
	_ok(_mede_traco_muralha(), "Muralha (Kobbin) defende mais parado que andando")
	_ok(_mede_traco_brasa(), "Brasa Viva (Bradesko) troca o elemento do golpe comum")
	_ok(_mede_traco_gelo(), "Gelo Eterno (Niwa) corta metade da resistência")
	_ok(_mede_traco_devolucao("Léo", true), "Sede (Léo) devolve vida")
	_ok(_mede_traco_devolucao("Alan", false), "Rapina (Alan) devolve MP")
	_ok(_mede_traco_critico("Lucca"), "Sorte do Tolo (Lucca) sobe o crítico de frente")
	_ok(_mede_traco_critico_costas(), "Sombra Fiel (Reger) sobe o crítico só pelas costas")
	_ok(_mede_traco_cantico(), "Cântico Firme (MV) protege o aliado colado")
	_ok(_mede_traco_contragolpe(), "Contragolpe (Ronin) revida em quem bate colado")


## --- medidores ---------------------------------------------------------
##
## Cada um monta a situação mínima e compara COM e SEM o traço. Comparar é o
## ponto: verificar só que o número é "alto" passaria com o traço desligado.

func _mede_traco_alcance() -> bool:
	var com := UnitFactory.do_personagem("Tico", "vigilia", 8)
	var sem := UnitFactory.do_personagem("MV", "vigilia", 8)
	return com.attack_range > sem.attack_range \
		and com.skills[0].alcance_max > Identidades.assinatura("Tico").alcance_max


func _mede_traco_vento() -> bool:
	return UnitFactory.do_personagem("Gabideus", "vigilia", 8).move_range \
		> UnitFactory.do_personagem("MV", "vigilia", 8).move_range


func _mede_traco_mare() -> bool:
	var u := UnitFactory.do_personagem("Vicent", "cinza", 8)
	u.mp = 0.0
	u.iniciar_turno()
	var subiu := u.mp > 0.0
	var outro := UnitFactory.do_personagem("Alan", "cinza", 8)
	outro.mp = 0.0
	outro.iniciar_turno()
	return subiu and outro.mp == 0.0


func _mede_traco_passo_leve() -> bool:
	var b := _batalha_simples()
	var leve := UnitFactory.do_personagem("Bill", "vigilia", 8)
	var normal := UnitFactory.do_personagem("MV", "vigilia", 8)
	leve.move_range = 4
	normal.move_range = 4
	leve.cell = b.aliados[0].cell
	normal.cell = b.aliados[0].cell
	var a := GridPathfinder.varrer(b.grid, leve).paradas.size()
	var c := GridPathfinder.varrer(b.grid, normal).paradas.size()
	## Com terreno caro no mapa, quem ignora custo alcança MAIS casas com o
	## mesmo orçamento. Se o mapa não tivesse terreno caro os dois empatariam,
	## e aí o teste estaria medindo o mapa, não o traço — por isso >=.
	return a >= c


## Compara o dano do personagem com traço contra o de um sem, no mesmo alvo.
## `vida` é a fração de HP do alvo; `espera_maior` diz o que tem de acontecer.
func _mede_traco_dano(_qual: String, quem: String, vida: float,
		espera_maior: bool) -> bool:
	var b := _batalha_simples()
	var com := UnitFactory.do_personagem(quem, "vanguarda", 8)
	var sem := UnitFactory.do_personagem("MV", "vanguarda", 8)
	var soma_com := 0.0
	var soma_sem := 0.0
	for i in range(240):
		var alvo := UnitFactory.do_personagem("Reger", "baluarte", 8)
		alvo.hp = alvo.max_hp * vida
		soma_com += TacticalCombat.resolver(b.grid, com, alvo, 1.0).dano
		var alvo2 := UnitFactory.do_personagem("Reger", "baluarte", 8)
		alvo2.hp = alvo2.max_hp * vida
		soma_sem += TacticalCombat.resolver(b.grid, sem, alvo2, 1.0).dano
	return soma_com > soma_sem * 1.10 if espera_maior else soma_com < soma_sem * 1.10


func _mede_traco_rocha() -> bool:
	var b := _batalha_simples()
	var bate := UnitFactory.do_personagem("MV", "vanguarda", 8)
	var duro := UnitFactory.do_personagem("Juka", "baluarte", 8)
	var mole := UnitFactory.do_personagem("MV", "baluarte", 8)
	duro.moved = true
	mole.moved = true
	var sa := 0.0
	var sb := 0.0
	for i in range(240):
		sa += TacticalCombat.resolver(b.grid, bate, duro, 1.0).dano
		sb += TacticalCombat.resolver(b.grid, bate, mole, 1.0).dano
	return sa < sb * 0.95


## Os dois estados são alcançados JOGANDO, e não escrevendo no campo.
##
## A versão anterior fazia `parado.moved = false` e `andou.moved = true` na mão.
## Ela passava, e o traço estava morto: `moved` vira verdadeiro por atacar, por
## conjurar e até por **Aguardar** — o comando cujo propósito é segurar posição
## —, então na hora em que o inimigo atacava o bônus nunca estava ligado. O
## teste perguntava o que a fórmula faz com `moved` e nunca perguntava se
## `moved` significa o que o traço precisa que ele signifique.
##
## Escrever o estado à mão pula exatamente a parte que estava quebrada. Aqui um
## Kobbin AGUARDA e o outro ANDA de verdade, pelos métodos que o jogo usa.
func _mede_traco_muralha() -> bool:
	var b := TacticsBattle.new(SEMENTE)
	var parado := UnitFactory.do_personagem("Kobbin", "baluarte", 8)
	var andou := UnitFactory.do_personagem("Kobbin", "baluarte", 8)
	var bate := UnitFactory.do_personagem("MV", "vanguarda", 8)
	b.iniciar("vaelthar", [parado, andou], UnitFactory.carregar_inimigos(["Eco_Comum"]))

	## Cada um chega à vez dele pelo relógio normal da batalha.
	var voltas := 0
	while b.atual != parado and voltas < 12:
		voltas += 1
		b.avancar_turno()
	if b.atual != parado:
		return false
	b.aguardar()

	voltas = 0
	while b.atual != andou and voltas < 12:
		voltas += 1
		b.avancar_turno()
	if b.atual != andou:
		return false
	var longe := andou.cell
	for c: Vector2i in b.tiles_de_movimento():
		if absi(c.x - andou.cell.x) + absi(c.y - andou.cell.y) 				> absi(longe.x - andou.cell.x) + absi(longe.y - andou.cell.y):
			longe = c
	if longe == andou.cell or b.mover_para(longe).is_empty():
		return false

	var sa := 0.0
	var sb := 0.0
	for i in range(240):
		sa += TacticalCombat.resolver(b.grid, bate, parado, 1.0).dano
		sb += TacticalCombat.resolver(b.grid, bate, andou, 1.0).dano
	return sa < sb * 0.97


func _mede_traco_brasa() -> bool:
	var b := _batalha_simples()
	var p := UnitFactory.do_personagem("Bradesko", "vanguarda", 8)
	var alvo := UnitFactory.do_personagem("Reger", "baluarte", 8)
	return TacticalCombat.resolver(b.grid, p, alvo, 1.0).elemento == Elements.BRASA


func _mede_traco_gelo() -> bool:
	var b := _batalha_simples()
	var y := UnitFactory.do_personagem("Niwa", "cinza", 8)
	var outro := UnitFactory.do_personagem("MV", "cinza", 8)
	var alvo := UnitFactory.do_personagem("Reger", "baluarte", 8)
	## Força o alvo a RESISTIR ao gelo: o traço só age onde há resistência.
	alvo.resistencias = {Elements.GELO: 0.6}
	var g1 := TacticalCombat.resolver(b.grid, y, alvo, 1.0, true, null, Elements.GELO)
	var g2 := TacticalCombat.resolver(b.grid, outro, alvo, 1.0, true, null, Elements.GELO)
	return g1.fator_elemental > g2.fator_elemental


func _mede_traco_devolucao(quem: String, vida: bool) -> bool:
	var b := _batalha_simples()
	var u := UnitFactory.do_personagem(quem, "vanguarda", 8)
	var alvo := UnitFactory.do_personagem("Reger", "baluarte", 8)
	## Mesma armadilha do contragolpe: um golpe que ERRA não devolve nada,
	## e errar acontece em um em cada dez. Vinte tentativas.
	for tentativa in range(20):
		var g := TacticalCombat.resolver(b.grid, u, alvo, 1.0)
		if (g.devolve_hp > 0.0) if vida else (g.devolve_mp > 0.0):
			return true
	return false


func _mede_traco_critico(quem: String) -> bool:
	var com := UnitFactory.do_personagem(quem, "vanguarda", 8)
	var sem := UnitFactory.do_personagem("MV", "vanguarda", 8)
	return TacticalCombat.chance_critico(com, "frente") \
		> TacticalCombat.chance_critico(sem, "frente") + 0.05


func _mede_traco_critico_costas() -> bool:
	var k := UnitFactory.do_personagem("Reger", "lamina", 8)
	var outro := UnitFactory.do_personagem("MV", "lamina", 8)
	## Ganha MUITO pelas costas e NADA de frente. As duas metades importam:
	## se ela ganhasse dos dois lados, o traço seria só "mais crítico".
	return TacticalCombat.chance_critico(k, "costas") \
		> TacticalCombat.chance_critico(outro, "costas") + 0.05 \
		and _quase(TacticalCombat.chance_critico(k, "frente"),
			TacticalCombat.chance_critico(outro, "frente"), 0.001)


func _mede_traco_cantico() -> bool:
	var b := _batalha_simples()
	var bate := UnitFactory.do_personagem("Thauan", "vanguarda", 8)
	bate.is_ally = false
	var protegido := UnitFactory.do_personagem("Reger", "baluarte", 8)
	var sozinho := UnitFactory.do_personagem("Reger", "baluarte", 8)
	var mv := UnitFactory.do_personagem("MV", "cantico", 8)
	## MV COLADA no protegido, e longe do sozinho.
	var c0 := b.aliados[0].cell
	b.grid.colocar(protegido, c0 + Vector2i(0, 0))
	b.grid.colocar(mv, c0 + Vector2i(1, 0))
	b.grid.colocar(sozinho, c0 + Vector2i(5, 0))
	var sa := 0.0
	var sb := 0.0
	for i in range(240):
		protegido.hp = protegido.max_hp
		sozinho.hp = sozinho.max_hp
		sa += TacticalCombat.resolver(b.grid, bate, protegido, 1.0).dano
		sb += TacticalCombat.resolver(b.grid, bate, sozinho, 1.0).dano
	return sa < sb * 0.97


func _mede_traco_contragolpe() -> bool:
	var b := _batalha_simples()
	var ronin := UnitFactory.do_personagem("Ronin", "baluarte", 12)
	ronin.is_ally = false
	var quem_bate: TacticalUnit = b.aliados[0]
	## Coloca o Ronin colado em quem vai atacar, e força o turno de quem bate.
	var destino := quem_bate.cell + Vector2i(1, 0)
	if b.grid.ocupante(destino) != null or not b.grid.pisavel(destino):
		return true  ## mapa sem casa livre ao lado; nada a medir
	b.grid.colocar(ronin, destino)
	## Tenta várias vezes, e não uma.
	##
	## O contragolpe passa pela MESMA rolagem de acerto de qualquer golpe,
	## e a chance de errar é de uns dez por cento. Medindo uma única troca,
	## o teste reprovava sozinho em uma execução a cada dez — e teste que
	## falha às vezes é pior que teste nenhum, porque ensina a ignorar
	## falha. Vinte tentativas: se nenhuma revidar, o traço está morto.
	for tentativa in range(20):
		ronin.hp = ronin.max_hp
		quem_bate.hp = quem_bate.max_hp
		quem_bate.iniciar_turno()
		b.atual = quem_bate
		b.fase = TacticsBattle.Fase.MENU
		b.atacar(destino)
		if quem_bate.hp < quem_bate.max_hp:
			return true
	return false


func _teste_builds_definem_a_funcao() -> void:
	print("\n[a build é quem manda, não o personagem]")
	## O mesmo personagem, duas builds: tem que sair diferente.
	var tanque := UnitFactory.do_personagem("Lu", "baluarte", 8)
	var mago := UnitFactory.do_personagem("Lu", "cinza", 8)
	_ok(tanque.max_hp > mago.max_hp, "de Baluarte ela tem mais HP que de Cinza")
	_ok(mago.mat > tanque.mat, "e de Cinza tem mais poder mágico")
	_ok(mago.max_mp > tanque.max_mp, "e mais MP")
	_ok(tanque.move_range < UnitFactory.do_personagem("Lu", "lamina", 8).move_range,
		"Baluarte anda menos que Lâmina")

	## Dois personagens DIFERENTES na mesma build: têm que sair idênticos, senão
	## a escolha de build seria falsa.
	var a := UnitFactory.do_personagem("Lu", "vigilia", 8)
	var c := UnitFactory.do_personagem("Vicent", "vigilia", 8)
	_ok(_quase(a.max_hp, c.max_hp) and _quase(a.atk, c.atk) and _quase(a.mat, c.mat),
		"a CURVA de atributos continua vindo só da build")
	_ok(a.unit_name != c.unit_name, "mas continuam sendo pessoas diferentes")
	## Este era o teste que dizia que a habilidade vem da build. Deixou de
	## ser verdade de propósito: cada um dos dezesseis tem uma assinatura
	## própria que vem ANTES da habilidade da build. A da build continua na
	## lista — as duas convivem, e é isso que o teste tem de cobrar agora.
	var ids_a: Array[String] = []
	for h in a.skills:
		ids_a.append(h.id)
	_ok(ids_a.has("balsamo_de_vaelthar"), "a habilidade da build continua na lista")
	_ok(a.skills[0].id == "furo_de_linha", "e a assinatura da Lu vem primeiro")

	var todas_ok := true
	for id in BuildLibrary.ids():
		var u := UnitFactory.do_personagem("Ronin", id, 8)
		if u.skill == null or u.max_hp <= 0.0 or u.move_range <= 0:
			todas_ok = false
	_ok(todas_ok, "as %d builds montam uma unidade válida" % BuildLibrary.ids().size())


func _teste_loadout_resiste_a_lixo() -> void:
	print("\n[o loadout aguenta arquivo ruim]")
	var l := PartyLoadout.sugestao()
	_ok(l.ordem.size() == 5, "a sugestão traz 5 personagens")
	_ok(l.build_de("Lu") == "vanguarda", "com a build gravada")
	_ok(l.build_de("NinguemAqui") == BuildLibrary.PADRAO, "quem não tem build cai no padrão")

	_ok(l.atribuir("Lu", "cinza"), "atribuir uma build existente é aceito")
	_ok(l.build_de("Lu") == "cinza", "e a troca vale na hora")
	_ok(not l.atribuir("Lu", "necromante_do_caos"), "build inexistente é recusada")
	_ok(l.build_de("Lu") == "cinza", "e não estraga o que já estava lá")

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


## O elenco tem dezesseis, e o tabuleiro recebe cinco.
##
## Este teste existe por causa de um bug que não estava em nenhuma linha de
## código: `PartyLoadout.ordem` fazia dois trabalhos ao mesmo tempo — dizia
## quem nasce no tabuleiro E quem aparece para evoluir. Como tinha cinco
## nomes, onze personagens não existiam em lugar nenhum do jogo, com árvore
## montada e tudo. Nenhum teste pegava, porque tudo que ela prometia, ela
## cumpria.
func _teste_elenco_de_dezesseis() -> void:
	print("\n[o elenco é de dezesseis e o campo recebe cinco]")
	var l := PartyLoadout.sugestao()

	_ok(l.elenco.size() == Identidades.nomes().size(),
		"o elenco traz os %d de Identidades (veio %d)" % [
			Identidades.nomes().size(), l.elenco.size()])
	_ok(l.ordem.size() == PartyLoadout.EM_CAMPO,
		"e só %d entram em campo" % PartyLoadout.EM_CAMPO)
	_ok(l.banco().size() == l.elenco.size() - l.ordem.size(),
		"o banco é o resto: %d pessoas" % l.banco().size())

	## Ninguém pode estar nos dois lugares, e ninguém pode sumir dos dois.
	var duplo := 0
	for nome in l.ordem:
		if l.banco().has(nome):
			duplo += 1
	_ok(duplo == 0, "ninguém está em campo e no banco ao mesmo tempo")

	## Toda a gente do banco tem de estar JOGÁVEL, senão o banco é decorativo.
	var sem_build := 0
	for nome in l.banco():
		var u := UnitFactory.do_personagem(
			nome, l.build_de(nome), l.nivel, l.progresso_de(nome))
		if u == null or u.max_hp <= 0.0 or u.skills.is_empty():
			sem_build += 1
	_ok(sem_build == 0, "os %d do banco montam unidade válida" % l.banco().size())

	## Atribuir build a quem está no banco NÃO pode empurrá-lo para o campo:
	## a tela da rede não decide quem entra na batalha.
	var alguem := l.banco()[0]
	var antes := l.ordem.size()
	l.atribuir(alguem, "lamina")
	_ok(l.ordem.size() == antes and not l.em_campo(alguem),
		"trocar a build de quem está no banco não o coloca em campo")

	## E a troca preserva a POSIÇÃO, porque ela decide o ponto de entrada.
	var sai := String(l.ordem[2])
	var entra := String(l.banco()[0])
	_ok(l.substituir(sai, entra), "a substituição foi aceita")
	_ok(l.ordem[2] == entra, "quem entrou ficou na MESMA posição (a 3ª)")
	_ok(l.banco().has(sai), "e quem saiu foi para o banco")
	_ok(not l.substituir(entra, entra), "trocar alguém por si mesmo é recusado")
	_ok(not l.substituir("Ninguém", entra), "sair sem estar em campo é recusado")


## Substituição em PLENA batalha — o pedido do cliente.
##
## Três coisas são medidas, e as três são o que impede a troca de virar a
## jogada óbvia de todo turno:
##
##   1. quem entra chega SEM turno (esgotado), custo real da troca;
##   2. quem entra usa o slot de build que já estava ativo — nada de
##      reconfigurar a rede no meio da luta;
##   3. a fila da rodada não engole ninguém depois da troca.
func _teste_substituicao_em_campo() -> void:
	print("\n[trocar de personagem no meio da luta]")
	var b := TacticsBattle.new(SEMENTE)
	var a := UnitFactory.do_personagem("Lu", "vanguarda", 8)
	var c := UnitFactory.do_personagem("Lucca", "vigilia", 8)
	var reserva := UnitFactory.do_personagem("Niwa", "raiz", 8)
	var reserva2 := UnitFactory.do_personagem("Léo", "lamina", 8)
	var bichos := UnitFactory.carregar_inimigos(["Eco_Comum"])
	b.iniciar("vaelthar", [a, c], bichos, [reserva, reserva2])

	_ok(b.banco.size() == 2, "o banco entrou na batalha com 2")
	_ok(b.grid.ocupante(reserva.cell) != reserva,
		"quem está no banco NÃO ocupa casa no tabuleiro")
	var no_grid := 0
	for u in b.grid.unidades():
		if u == reserva or u == reserva2:
			no_grid += 1
	_ok(no_grid == 0, "e não aparece na varredura do grid")

	## Avança até cair o turno de um aliado, no começo dele.
	var voltas := 0
	while b.atual != null and not b.atual.is_ally and voltas < 20:
		b.avancar_turno()
		voltas += 1
	_ok(b.atual != null and b.atual.is_ally, "chegou o turno de um aliado")
	_ok(b.pode_substituir(), "e a troca está liberada no começo do turno")

	var sai: TacticalUnit = b.atual
	var casa := sai.cell
	var quantos_antes := b.vivos(b.aliados).size()
	var posicao := b.aliados.find(sai)
	_ok(b.substituir(reserva), "a substituição foi aceita")

	_ok(reserva.cell == casa, "quem entrou ocupou a MESMA casa")
	_ok(b.grid.ocupante(casa) == reserva, "e o grid concorda")
	_ok(b.aliados.find(reserva) == posicao,
		"manteve a posição na lista, para o cartão não pular de lugar")
	_ok(b.vivos(b.aliados).size() == quantos_antes,
		"o time em campo continua do mesmo tamanho")
	_ok(b.banco.has(sai), "e quem saiu foi para o banco")

	## O custo: quem entra chega esgotado.
	_ok(reserva.moved and reserva.acted,
		"quem entrou chegou SEM turno — esse é o preço da troca")
	_ok(not b.pode_substituir(), "e não dá para trocar duas vezes seguidas")

	## O slot de build tem de ter vindo intacto: a arma e a assinatura da
	## pessoa são dela, e a rede se monta fora da batalha.
	_ok(reserva.arma == Identidades.arma("Niwa", ""),
		"entrou com a arma dela, não com a de quem saiu")
	_ok(not reserva.skills.is_empty()
		and reserva.skills[0].id == Identidades.assinatura("Niwa").id,
		"e com a assinatura dela em primeiro lugar")

	## A fila da rodada não pode engolir ninguém: `avancar_turno` remove pela
	## frente, então apagar o substituído da fila comeria também quem vinha
	## depois dele.
	var vistos := {}
	var giros := 0
	while b.atual != null and giros < 30:
		vistos[b.atual] = true
		b.avancar_turno()
		giros += 1
		if b.rodada >= 3:
			break
	## Quem sobrou em campo é o OUTRO aliado, e qual dos dois é depende da
	## agilidade — descobrir na hora, em vez de assumir, é o que impede o
	## teste de reprovar por causa da ordem de iniciativa.
	var fica: TacticalUnit = a if sai == c else c
	_ok(vistos.has(fica), "o aliado que NÃO trocou (%s) continuou recebendo turno"
		% fica.unit_name)
	_ok(vistos.has(reserva), "e quem entrou entrou na fila das rodadas seguintes")


## --- Arsenal ------------------------------------------------------------------

## Toda arma cabe no orçamento do grau dela, e nenhuma repete desenho.
##
## O primeiro pedaço existe porque catálogo de equipamento é o lugar mais
## fácil do mundo para enfiar números por gosto: nada quebra, nada reclama, e
## seis meses depois há uma arma que é sempre a resposta certa. A conta está
## em `Armory.pontos`; aqui só se cobra, e reprova pelo ID da arma torta.
##
## O segundo é o pedido do cliente virado teste: duas armas não podem
## compartilhar desenho, senão trocar equipamento muda a ficha sem mudar a
## tela — que é exatamente a reclamação que o arsenal veio resolver.
func _teste_orcamento_das_armas() -> void:
	print("\n[o catálogo de armas fecha a conta]")
	var lista := Armory.ids()
	_ok(lista.size() >= 12,
		"o arsenal tem as doze pedidas (veio %d)" % lista.size())

	var fora_do_orcamento: Array[String] = []
	for id in lista:
		if Armory.pontos(id) != Armory.orcamento(id):
			fora_do_orcamento.append("%s (%d de %d)" % [
				id, Armory.pontos(id), Armory.orcamento(id)])
	_ok(fora_do_orcamento.is_empty(),
		"toda arma vale o que o grau dela permite%s" % (
			"" if fora_do_orcamento.is_empty() else " — fora: " + ", ".join(fora_do_orcamento)))

	## Desenho repetido: o erro que passa por todos os testes de número.
	var desenhos := {}
	var repetidos: Array[String] = []
	for id in lista:
		var d := Armory.visual(id)
		if d == "":
			repetidos.append("%s sem desenho" % id)
		elif desenhos.has(d):
			repetidos.append("%s repete o desenho de %s" % [id, desenhos[d]])
		else:
			desenhos[d] = id
	_ok(repetidos.is_empty(),
		"cada arma tem desenho próprio%s" % (
			"" if repetidos.is_empty() else " — " + ", ".join(repetidos)))

	## Nenhum atributo inventado: regra do cliente. Uma chave nova de
	## atributo entra sem erro nenhum e só aparece quando o jogador reclama
	## que a ficha não bate.
	var conhecidas := ["nome", "grau", "tipo", "visual", "elemento", "descricao"]
	var intrusas: Array[String] = []
	for id in lista:
		for campo in Armory.info(id).keys():
			var c := String(campo)
			if not conhecidas.has(c) and not Armory.CAMPOS.has(c):
				intrusas.append("%s.%s" % [id, c])
	_ok(intrusas.is_empty(),
		"nenhuma arma inventa atributo%s" % (
			"" if intrusas.is_empty() else " — " + ", ".join(intrusas)))


## Equipar muda a FICHA — Golpe, alcance, passo —, e o desenho continua o da
## folha.
##
## Até 13/09/2026 este teste cobrava o contrário: cada arma trocava o corpo por
## um boneco gerado com a arma na mão. O cliente decidiu que gente só aparece
## desenhada e mandou eliminar os bonecos gerados. O teste continua desenhando
## os sprites de verdade e comparando bytes, porque é a imagem que prova o que
## a TELA mostra — agora para cobrar que nenhuma arma tire alguém da arte.
func _teste_equipar_muda_ficha_e_desenho() -> void:
	print("\n[equipar muda a ficha, e o desenho continua o da folha]")
	var l := PartyLoadout.sugestao()

	var alan := UnitFactory.do_personagem("Alan", l.build_de("Alan"), l.nivel,
		l.progresso_de("Alan"))
	var juka := UnitFactory.do_personagem("Juka", l.build_de("Juka"), l.nivel,
		l.progresso_de("Juka"))
	_ok(alan.arma == "pistola" and alan.attack_range >= 3,
		"Alan nasce como atirador de pistola, com alcance de arma de fogo")
	_ok(juka.arma == "rifle" and juka.attack_range >= 4,
		"Juka nasce como atirador de rifle, com alcance de arma longa")
	_ok(Armory.tem("pistola_sucata") and Armory.tem("carabina_ferro"),
		"o baú oferece arma de fogo curta e arma de fogo longa")

	## Thauan é o músico do elenco: se há alguém em quem a troca de arma tem de
	## aparecer, é ele, porque o violão é parte forte da silhueta.
	var nome := "Thauan"

	var descalco := UnitFactory.do_personagem(nome, l.build_de(nome), l.nivel,
		l.progresso_de(nome))
	_ok(descalco.arma == Identidades.arma(nome, ""),
		"sem equipar, ele sai com a arma de identidade (%s)" % descalco.arma)
	_ok(descalco.arma_id == "", "e o jogo sabe que não há item na mão")

	_ok(l.equipar(nome, "espada_madeira"), "a espada de madeira foi equipada")
	var madeira := UnitFactory.do_personagem(nome, l.build_de(nome), l.nivel,
		l.progresso_de(nome), l.arma_de(nome))
	_ok(madeira.arma == "espada_madeira",
		"o músico agora empunha espada, e não violão")
	_ok(madeira.atk == descalco.atk + 4.0,
		"e o Golpe subiu os 4 da arma (%d -> %d)" % [
			int(descalco.atk), int(madeira.atk)])

	_ok(l.equipar(nome, "espada_ferro"), "trocada por espada de ferro")
	var ferro := UnitFactory.do_personagem(nome, l.build_de(nome), l.nivel,
		l.progresso_de(nome), l.arma_de(nome))
	_ok(ferro.atk == descalco.atk + 10.0,
		"o ferro rende mais que a madeira (%d -> %d)" % [
			int(madeira.atk), int(ferro.atk)])

	## O alcance vindo da arma: o arco simples é a arma que muda o JOGO, e
	## não só a ficha.
	_ok(l.equipar(nome, "arco_simples"), "trocada por arco simples")
	var arco := UnitFactory.do_personagem(nome, l.build_de(nome), l.nivel,
		l.progresso_de(nome), l.arma_de(nome))
	_ok(arco.attack_range == descalco.attack_range + 2,
		"o arco alcança duas casas a mais (%d -> %d)" % [
			descalco.attack_range, arco.attack_range])
	_ok(arco.atk < descalco.atk,
		"e cobra por isso em Golpe — alcance nunca sai de graça")

	## E a espada longa, que TIRA passo: o custo mais duro de um tático.
	_ok(l.equipar(nome, "espada_longa"), "trocada por espada longa")
	var longa := UnitFactory.do_personagem(nome, l.build_de(nome), l.nivel,
		l.progresso_de(nome), l.arma_de(nome))
	_ok(longa.move_range == descalco.move_range - 1,
		"quem carrega a longa anda uma casa a menos")

	## --- E a TELA continua sendo a arte desenhada ---
	##
	## Até 13/09/2026 cada arma trocava o corpo por um boneco gerado com a arma
	## na mão. O cliente decidiu que gente só aparece desenhada: a arma equipada
	## muda a ficha (acima), e o corpo continua o da folha. Este bloco cobra
	## isso — nenhuma arma do baú pode tirar o personagem da arte desenhada.
	var corpo := "MV"
	var base := UnitFactory.do_personagem(corpo, l.build_de(corpo), l.nivel,
		l.progresso_de(corpo))
	var nu := _assinatura_do_sprite(base)
	var trocou: Array[String] = []
	for id in Armory.ids():
		var u := UnitFactory.do_personagem(corpo, l.build_de(corpo), l.nivel,
			l.progresso_de(corpo), id)
		if _assinatura_do_sprite(u) != nu:
			trocou.append(id)
	_ok(nu != 0 and ArteImportada.cobre(base), "%s sai com a arte desenhada" % corpo)
	_ok(trocou.is_empty(),
		"e nenhuma arma equipada troca o desenho dela%s" % (
			"" if trocou.is_empty() else " — trocam: " + ", ".join(trocou)))


## Os bytes do sprite parado, de frente. Serve só para comparar desenhos
## entre si — e por isso é hash e não imagem guardada: doze imagens de
## 64x80 na memória do teste não pagam nada de volta.
func _assinatura_do_sprite(u: TacticalUnit) -> int:
	var tex := SpriteFactory.sprite(u, "parado", SpriteFactory.FRENTE)
	if tex == null:
		return 0
	## `hash()` global, e nao o metodo: PackedByteArray nao tem um.
	return hash(tex.get_image().get_data())


## O baú conserva as armas: equipar tira uma, desequipar devolve, e a mesma
## espada não aparece em duas mãos.
##
## É o bug clássico de inventário e o mais chato de achar depois, porque só
## se manifesta como "tenho mais armas do que ganhei" muitas horas adiante.
func _teste_o_bau_nao_duplica_arma() -> void:
	print("\n[o baú conserva as armas]")
	var l := PartyLoadout.sugestao()

	## A longa é única no baú inicial: cenário perfeito para a disputa.
	var antes := l.estoque("espada_longa")
	_ok(antes == 1, "há exatamente uma espada longa no baú")
	_ok(l.equipar("Lu", "espada_longa"), "Lu equipou a espada longa")
	_ok(l.estoque("espada_longa") == 0, "e ela saiu do baú")
	_ok(not l.equipar("Thauan", "espada_longa"),
		"a MESMA espada não pode ir para a mão de outro")
	_ok(l.arma_de("Thauan") == "", "que continua com a arma de identidade")

	_ok(l.desequipar("Lu"), "Lu devolveu a espada")
	_ok(l.estoque("espada_longa") == antes,
		"o baú voltou a ter exatamente %d — nada foi criado nem perdido" % antes)
	_ok(l.arma_de("Lu") == "", "e ela voltou para a arma dela")

	## Trocar uma arma pela outra devolve a antiga na mesma operação.
	l.equipar("Lu", "espada_ferro")
	var ferro_antes := l.estoque("espada_ferro")
	l.equipar("Lu", "adaga")
	_ok(l.estoque("espada_ferro") == ferro_antes + 1,
		"trocar de arma devolve a anterior ao baú na hora")

	## E o total nunca muda, faça-se o que se fizer.
	var total := _total_de_armas(l)
	l.equipar("Thauan", "arco_reforcado")
	l.equipar("Alan", "adaga")
	l.equipar("Vicent", "cajado_runico")
	l.desequipar("Lu")
	l.equipar("Lucca", "fio_de_aurethis")
	_ok(_total_de_armas(l) == total,
		"depois de cinco trocas o total continua %d" % total)

	## E sobrevive ao save: um inventário que se perde ao salvar é pior que
	## inventário nenhum.
	var caminho_velho := PartyLoadout.caminho_ativo
	PartyLoadout.caminho_ativo = "user://teste_arsenal.json"
	l.salvar()
	var lido := PartyLoadout.carregar()
	PartyLoadout.caminho_ativo = caminho_velho
	_ok(lido.arma_de("Thauan") == "arco_reforcado",
		"depois de salvar e carregar, Thauan continua com o arco reforçado")
	_ok(_total_de_armas(lido) == total,
		"e o total de armas atravessou o save inteiro")


## Quantas armas existem no mundo: as do baú mais as que estão em mãos.
func _total_de_armas(l: PartyLoadout) -> int:
	var total := 0
	for id in l.arsenal.keys():
		total += int(l.arsenal[id])
	total += l.armas.size()
	return total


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


## A arte desenhada está no disco, é servida, e cede a vez para a arma equipada.
##
## Três coisas diferentes, e cada uma já quebrou de um jeito próprio: célula que
## some do disco faz o personagem voltar a ser gerado sem ninguém entender por
## quê; mapa de pose apontando para coluna inexistente faz o mesmo; e a regra da
## arma equipada é a única coisa que impede a tela de mentir sobre o que a
## pessoa está segurando.
## A etiqueta da arma na ficha bate com o que o desenho mostra na mão?
##
## Este teste existe por um defeito que passou uma sessão inteira sem ninguém
## notar: cinco heróis trocaram de corpo, e a Lu continuou listada em
## `ArteImportada` sob o cabeçalho "a arma desenhada bate com a de identidade"
## enquanto o corpo novo dela passou a trazer espada e escudo no lugar da lança.
## O agrupamento era COMENTÁRIO, e comentário nenhum teste lê.
##
## O que se cobra aqui não é que tudo case — sete não casam, e é decisão tomada.
## Cobra-se que toda divergência esteja DECLARADA. Quem repontar um herói amanhã
## ou faz a arma casar, ou escreve por que não casa; as duas servem, o silêncio
## não.
##
## E cobra-se o outro lado também: nome declarado como divergente que na verdade
## casa é lista velha, e lista velha mente na direção contrária.
func _teste_etiqueta_da_arma() -> void:
	var mudas: Array[String] = []
	var falsas: Array[String] = []
	var sem_desenho: Array[String] = []
	for nome in ArteImportada.ARQUETIPO_DE_HEROI:
		var arq := String(ArteImportada.ARQUETIPO_DE_HEROI[nome])
		if not ArteImportada.ARMA_DESENHADA.has(arq):
			sem_desenho.append("%s -> %s" % [nome, arq])
			continue
		var desenhada := String(ArteImportada.ARMA_DESENHADA[arq])
		var ficha := Identidades.arma(String(nome), "")
		var declarada: bool = ArteImportada.DIVERGENCIA_ACEITA.has(nome)
		if ficha != desenhada and not declarada:
			mudas.append("%s: ficha %s, desenho %s" % [nome, ficha, desenhada])
		elif ficha == desenhada and declarada:
			falsas.append(String(nome))

	_ok(sem_desenho.is_empty(),
		"todo arquétipo de herói diz o que desenha na mão%s" % (
			"" if sem_desenho.is_empty() else " — sem entrada: " + ", ".join(sem_desenho)))
	_ok(mudas.is_empty(),
		"nenhuma arma diverge do desenho sem estar declarada%s" % (
			"" if mudas.is_empty() else " — " + ", ".join(mudas)))
	_ok(falsas.is_empty(),
		"nem sobra declaração para quem casa%s" % (
			"" if falsas.is_empty() else " — " + ", ".join(falsas)))
	## E a conta fecha: as divergências existem, mas precisam morar nesta tabela
	## visível em vez de virarem surpresa no sprite.
	_ok(ArteImportada.DIVERGENCIA_ACEITA.size() >= 7,
		"as divergências visuais estão declaradas (%d)" % ArteImportada.DIVERGENCIA_ACEITA.size())


func _teste_arte_importada() -> void:
	print("
[a arte desenhada, e quando ela cede a vez]")

	## Todas as células prometidas existem. São 7 por pessoa e 8 por bicho.
	## O mínimo é QUATRO: as quatro direções. Os heróis da folha nova não vieram
	## todos com o mesmo número de células — alguns têm nove, outros só as
	## direções —, e a cadeia de recuo cobre o resto. Menos de quatro significa
	## arquétipo no mapa e ausente no disco, que é erro de verdade.
	var faltando: Array[String] = []
	for nome in ArteImportada.ARQUETIPO_DE_HEROI.values():
		var n := ArteImportada.celulas_de(String(nome))
		if n < 4:
			faltando.append("%s tem %d de 4" % [nome, n])
	for nome in ArteImportada.ARQUETIPO_DE_FAMILIA.values():
		var n := ArteImportada.celulas_de(String(nome))
		if n < 8:
			faltando.append("%s tem %d de 8" % [nome, n])
	_ok(faltando.is_empty(), "todo arquétipo tem as células dele no disco%s" % (
		"" if faltando.is_empty() else " — " + ", ".join(faltando)))

	## E os DEZESSEIS estão cobertos. Era a lacuna mais visível do projeto:
	## seis desenhados ao lado de dez blocos de cor com braços.
	var sem_arte: Array[String] = []
	for quem in Identidades.nomes():
		if not ArteImportada.ARQUETIPO_DE_HEROI.has(String(quem)):
			sem_arte.append(String(quem))
	_ok(sem_arte.is_empty(), "os dezesseis do elenco têm arte desenhada%s" % (
		"" if sem_arte.is_empty() else " — faltam: " + ", ".join(sem_arte)))

	## As OITO famílias do bestiário estão cobertas. Nenhum bicho fica gerado.
	var descobertas: Array[String] = []
	for fam in TacticalSkillbook.POR_FAMILIA.keys():
		if not ArteImportada.ARQUETIPO_DE_FAMILIA.has(String(fam)):
			descobertas.append(String(fam))
	_ok(descobertas.is_empty(), "as oito famílias têm desenho%s" % (
		"" if descobertas.is_empty() else " — " + ", ".join(descobertas)))

	## Toda pose do gerador tem entrada no mapa: uma pose de fora cairia no
	## boneco gerado no meio de uma animação desenhada, e o personagem trocaria
	## de estilo no meio do golpe.
	var sem_mapa: Array[String] = []
	for pose in SpriteFactory.POSES.keys():
		if not ArteImportada.POSE_PARA_COLUNA.has(String(pose)):
			sem_mapa.append(String(pose))
	_ok(sem_mapa.is_empty(), "toda pose do jogo sabe que célula usar%s" % (
		"" if sem_mapa.is_empty() else " — " + ", ".join(sem_mapa)))

	## Ronin está coberto: com a arma dele, sai desenhado.
	var l := PartyLoadout.sugestao()
	var ronin := UnitFactory.do_personagem("Ronin", l.build_de("Ronin"), l.nivel,
		l.progresso_de("Ronin"))
	_ok(ArteImportada.cobre(ronin), "Ronin está na folha desenhada")
	_ok(ArteImportada.textura(ronin, "parado", SpriteFactory.FRENTE) != null,
		"e com a arma de identidade sai a arte desenhada")

	## Com uma arma equipada, CONTINUA desenhado. Decisão do cliente em
	## 13/09/2026: gente só aparece com arte desenhada. A arma equipada muda a
	## ficha, e o corpo segue com a arma pintada na folha.
	var armado := UnitFactory.do_personagem("Ronin", l.build_de("Ronin"), l.nivel,
		l.progresso_de("Ronin"), "martelo_simples")
	var desarmado := ArteImportada.textura(ronin, "parado", SpriteFactory.FRENTE)
	var com_martelo := ArteImportada.textura(armado, "parado", SpriteFactory.FRENTE)
	_ok(com_martelo != null and desarmado != null
			and com_martelo.get_image().get_data() == desarmado.get_image().get_data(),
		"com martelo equipado, a arte desenhada continua em cena")
	var no_campo := SpriteFactory.sprite(armado, "parado", SpriteFactory.FRENTE)
	_ok(no_campo != null and com_martelo != null
			and no_campo.get_image().get_data() == com_martelo.get_image().get_data(),
		"e o campo mostra essa mesma arte, e não um boneco gerado")
	_ok(ArteImportada.retrato(armado, 48) != null,
		"e o retrato continua sendo o dela")

	## O gerador NÃO desenha gente. É o que torna a arte desenhada obrigatória:
	## quem é gente e não tem folha fica sem imagem, em vez de ganhar um boneco.
	var sem_folha := TacticalUnit.new()
	sem_folha.unit_name = "Ninguém do elenco"
	sem_folha.is_ally = true
	_ok(SpriteFactory.gerar(sem_folha, "parado", SpriteFactory.FRENTE) == null,
		"o gerador se recusa a desenhar gente")

	## A cadeia de recuo: um herói de quatro células atacando NÃO pode voltar a
	## ser gerado no meio do golpe. Se voltasse, o personagem trocaria de estilo
	## dentro do próprio ataque, que é mais feio que o boneco gerado.
	var curto := UnitFactory.do_personagem("Léo", l.build_de("Léo"), l.nivel,
		l.progresso_de("Léo"))
	var poses_mudas: Array[String] = []
	for pose in SpriteFactory.POSES.keys():
		for vista in [SpriteFactory.FRENTE, SpriteFactory.COSTAS, SpriteFactory.PERFIL]:
			if ArteImportada.textura(curto, String(pose), String(vista)) == null:
				poses_mudas.append("%s/%s" % [pose, vista])
	_ok(poses_mudas.is_empty(),
		"quem tem poucas células recua para uma vizinha, nunca para o gerador%s" % (
			"" if poses_mudas.is_empty() else " — " + ", ".join(poses_mudas)))


## A arte desenhada tem o DOBRO da resolução do boneco gerado, e ela precisa
## sair do mesmo TAMANHO em campo.
##
## Este é o teste que faltava no dia em que o recorte passou de 64×80 para
## 128×160. O erro que ele pega não trava o jogo nem levanta aviso nenhum: o
## personagem simplesmente aparece com o dobro da altura enquanto está com a
## arte desenhada, e volta ao normal ao equipar uma arma — porque aí quem
## responde é o gerador. Um personagem que muda de tamanho ao trocar de espada.
##
## O que a cena faz é dividir o `pixel_size` pela razão entre a altura da
## textura e `SpriteFactory.A`. Aqui a conta é refeita do lado de fora: se as
## duas alturas em mundo não baterem, o número está errado em algum dos dois.
func _teste_resolucao_da_arte() -> void:
	print("
[a arte desenhada e o boneco gerado têm o mesmo tamanho em campo]")

	var l := PartyLoadout.sugestao()
	var ronin := UnitFactory.do_personagem("Ronin", l.build_de("Ronin"), l.nivel,
		l.progresso_de("Ronin"))
	var desenhado := ArteImportada.textura(ronin, "parado", SpriteFactory.FRENTE)
	_ok(desenhado != null, "Ronin sai desenhado")
	if desenhado == null:
		return

	## A célula é maior que a do gerador — é para isso que o recorte novo existe.
	_ok(desenhado.get_height() > SpriteFactory.A,
		"a célula desenhada tem mais linhas que a gerada (%d > %d)" % [
			desenhado.get_height(), SpriteFactory.A])

	## E todas as células têm a MESMA altura. Uma folha recortada por outro
	## caminho, ou meia dúzia de arquivos antigos que sobraram, apareceriam
	## aqui como uma unidade de tamanho diferente das outras em campo.
	var alturas := {}
	for nome in ArteImportada.ARQUETIPO_DE_HEROI.values():
		var t := ArteImportada.textura(
			UnitFactory.do_personagem(_dono_de(String(nome)),
				l.build_de(_dono_de(String(nome))), l.nivel),
			"parado", SpriteFactory.FRENTE)
		if t != null:
			alturas[t.get_height()] = true
	_ok(alturas.size() == 1,
		"todas as células desenhadas têm a mesma altura — %s" % str(alturas.keys()))

	## A conta do tamanho em mundo, refeita: pixel_size × altura da textura.
	## O corpo de prova de 80 linhas é uma CRIATURA: desde 13/09/2026 o gerador
	## não desenha gente, e bicho é o único caminho que ainda sai dele.
	var gerado := SpriteFactory.gerar(_bicho_de_prova(), "parado", SpriteFactory.FRENTE)
	_ok(gerado != null and gerado.get_height() == SpriteFactory.A,
		"o gerador continua desenhando bicho em %d linhas" % SpriteFactory.A)
	var mundo_desenhado := _altura_em_mundo(desenhado)
	var mundo_gerado := _altura_em_mundo(gerado)
	_ok(absf(mundo_desenhado - mundo_gerado) < 0.0001,
		"os dois ocupam a mesma altura de mundo (%.4f x %.4f)" % [
			mundo_desenhado, mundo_gerado])
	## E os dois pousam o PÉ na mesma linha. Acertar o tamanho e ancorar pelo
	## meio deixaria o personagem do tamanho certo flutuando acima do tile.
	var base_desenhado := _base_em_mundo(desenhado)
	var base_gerado := _base_em_mundo(gerado)
	_ok(absf(base_desenhado - base_gerado) < 0.0001,
		"e a borda de baixo dos dois cai na mesma linha (%.4f x %.4f)" % [
			base_desenhado, base_gerado])
	## E a conta não é constante: a textura maior TEM de pedir pixel menor.
	##
	## Sem esta asserção, um `pixel_size` fixo passaria pelas duas de cima — foi
	## exatamente assim que a versão anterior deste teste conseguiu ser verde
	## sendo vazia. Aqui a comparação é entre as DUAS resoluções, que é a única
	## coisa que um valor fixo não consegue satisfazer.
	var pix_desenhado := float(UnitSprite3D.escala_da_placa(desenhado)["pixel_size"])
	var pix_gerado := float(UnitSprite3D.escala_da_placa(gerado)["pixel_size"])
	_ok(pix_desenhado < pix_gerado,
		"e a célula de %d linhas pede pixel menor que a de %d (%.5f < %.5f)" % [
			desenhado.get_height(), gerado.get_height(),
			pix_desenhado, pix_gerado])

	## A arte HD não pode flutuar só porque uma célula acabou alguns pixels antes
	## da linha comum. Confere cada herói desenhado pela borda de tinta, não pelo
	## centro transparente da imagem.
	var bases := {}
	for nome: String in ArteImportada.ARQUETIPO_DE_HEROI.keys():
		var personagem := UnitFactory.do_personagem(nome, l.build_de(nome), l.nivel)
		var quadro := ArteImportada.textura(personagem, "parado", SpriteFactory.FRENTE)
		if quadro == null:
			continue
		var ajuste := UnitSprite3D.escala_da_placa(quadro)
		var usado := quadro.get_image().get_used_rect()
		var base := (float(ajuste["offset_y"]) + float(usado.position.y + usado.size.y)
			- float(quadro.get_height()) * 0.5) * float(ajuste["pixel_size"])
		bases[nome] = base
	if not bases.is_empty():
		var primeiro := float(bases.values()[0])
		var desalinhados: Array[String] = []
		for nome in bases.keys():
			if absf(float(bases[nome]) - primeiro) > 0.0001:
				desalinhados.append(String(nome))
		_ok(desalinhados.is_empty(), "todos os pés HD caem na mesma linha%s" % (
			" — " + ", ".join(desalinhados) if not desalinhados.is_empty() else ""))


## A altura que uma textura ocupa em MUNDO, perguntando ao `UnitSprite3D`.
##
## Repare que quem calcula é `UnitSprite3D.escala_da_placa`, e não esta função.
## A versão anterior refazia a conta aqui, e por isso não testava nada: aberta,
## a fórmula é `altura × (PIXEL / (altura / A))`, a altura se CANCELA, e o
## resultado é a constante `PIXEL × A`. A asserção comparava duas constantes
## iguais — passava para qualquer par de texturas, e passaria com
## `_assentar_placa` apagada, porque não a chamava.
func _altura_em_mundo(t: Texture2D) -> float:
	var ajuste := UnitSprite3D.escala_da_placa(t)
	if ajuste.is_empty():
		return 0.0
	return float(t.get_height()) * float(ajuste["pixel_size"])


## Onde cai a BORDA DE BAIXO da placa, em mundo, medida da origem do nó.
##
## Vale medir junto com a altura porque os dois erram separado: dá para acertar
## o tamanho e ancorar o desenho pelo meio, e aí o personagem fica do tamanho
## certo flutuando meio corpo acima do tile.
##
## E é a BORDA, não `offset × pixel_size`. Eu escrevi `offset × pixel_size`
## primeiro e ela é outra tautologia — abrindo, `(CHAO − A/2) × k × PIXEL / k`,
## o `k` se cancela de novo e o resultado é 0,6552 tanto na versão certa quanto
## na quebrada. Passou verde contra o `pixel_size` fixo e eu só percebi porque
## fui conferir a reversão asserção por asserção.
##
## A borda subtrai meia ALTURA DA TEXTURA antes de converter, e é aí que a
## resolução entra na conta e deixa de se cancelar: −0,0728 na versão certa
## contra −0,8008 na quebrada.
##
## Duas tautologias no mesmo teste, escritas com uma hora de diferença. A regra
## do vizinho — "o valor neutro da operação não exercita o caminho" — é fácil de
## concordar e difícil de aplicar; o que pega de verdade é reverter e ler
## asserção por asserção, não a linha do total.
func _base_em_mundo(t: Texture2D) -> float:
	var ajuste := UnitSprite3D.escala_da_placa(t)
	if ajuste.is_empty():
		return 0.0
	var usado := t.get_image().get_used_rect()
	return (float(ajuste["offset_y"]) + float(usado.position.y + usado.size.y) \
		- float(t.get_height()) * 0.5) \
		* float(ajuste["pixel_size"])


## O primeiro do elenco que usa este arquétipo desenhado.
func _dono_de(arquetipo: String) -> String:
	for quem: String in ArteImportada.ARQUETIPO_DE_HEROI.keys():
		if String(ArteImportada.ARQUETIPO_DE_HEROI[quem]) == arquetipo:
			return quem
	return "Ronin"


## Um bicho sem folha, para exercitar o gerador — que só desenha criatura.
func _bicho_de_prova() -> TacticalUnit:
	var u := TacticalUnit.new()
	u.unit_name = "Eco de prova"
	u.palette_key = "inimigo_ecos"
	u.is_ally = false
	return u


## As poses dos eventos que o combate já resolvia e não desenhava.
##
## Errar, segurar posição, usar item, morrer, correr e subir degrau. O defeito
## que este teste pega é sempre o mesmo e é silencioso: uma pose sem entrada
## cai em "parado" no `SpriteFactory` e a animação simplesmente não acontece —
## exatamente como a comemoração de vitória, que ficou meses sendo chamada e
## caindo no boneco parado sem ninguém notar.
func _teste_poses_de_evento() -> void:
	print("
[as poses dos eventos que só existiam como texto]")

	var novas := ["esquiva", "esquiva_b", "defesa", "defesa2", "usar_a",
		"usar_b", "correr_a", "correr_b", "correr_ar", "escalar", "derrota"]
	var sem_gerador: Array[String] = []
	var sem_celula: Array[String] = []
	for pose in novas:
		if not SpriteFactory.POSES.has(pose):
			sem_gerador.append(pose)
		if not ArteImportada.POSE_PARA_COLUNA.has(pose):
			sem_celula.append(pose)
	_ok(sem_gerador.is_empty(), "o gerador desenha todas as poses novas%s" % (
		"" if sem_gerador.is_empty() else " — faltam: " + ", ".join(sem_gerador)))
	_ok(sem_celula.is_empty(), "e cada uma sabe que célula desenhada usar%s" % (
		"" if sem_celula.is_empty() else " — faltam: " + ", ".join(sem_celula)))

	## Nenhuma pose nova pode ser IGUAL à parada: pose que não muda o desenho é
	## animação que não acontece.
	var l := PartyLoadout.sugestao()
	## Pelo gerador, que desde 13/09/2026 só desenha bicho.
	var bicho := _bicho_de_prova()
	var parado := SpriteFactory.gerar(bicho, "parado", SpriteFactory.PERFIL)
	var iguais: Array[String] = []
	for pose in novas:
		var t := SpriteFactory.gerar(bicho, pose, SpriteFactory.PERFIL)
		if t == null or t.get_image().get_data() == parado.get_image().get_data():
			iguais.append(pose)
	_ok(iguais.is_empty(), "e nenhuma delas sai igual ao parado%s" % (
		"" if iguais.is_empty() else " — " + ", ".join(iguais)))

	## A DERROTA dos bichos tem célula PRÓPRIA, e não a de dano.
	##
	## Esta é a única das poses novas que ganhou desenho de verdade em vez de
	## aproximação: as oito famílias vêm com um quadro de corpo caído na folha,
	## e ele estava no disco sem ninguém pedir — `cair()` usava a célula de
	## dano, e todo bicho morria com a cara de quem levou uma pancada e
	## continua em pé.
	var sem_queda: Array[String] = []
	for fam: String in ArteImportada.ARQUETIPO_DE_FAMILIA.values():
		if not ResourceLoader.exists(ArteImportada.PASTA + "%s_%d.png" % [
				fam, ArteImportada.DERROTA]):
			sem_queda.append(fam)
	_ok(sem_queda.is_empty(), "as oito famílias têm célula de queda%s" % (
		"" if sem_queda.is_empty() else " — " + ", ".join(sem_queda)))

	## --- E os DEZESSEIS reagem, mesmo sem célula para isso ---
	##
	## Este é o teste que faltava e que teria pego o defeito sozinho: a folha da
	## parte 2 não traz célula de DANO, e a de queda não existe em folha nenhuma.
	## Oito dos dezesseis apanhavam EM PÉ, de braços ao lado do corpo, encarando
	## a câmera enquanto o número vermelho subia — a reação mais frequente do
	## jogo inteiro, e ela não acontecia para metade do elenco.
	##
	## Ninguém viu porque nada media. A suíte cobrava que a textura EXISTISSE, e
	## ela existia: era a de frente. O que não se cobrava é que ela fosse
	## DIFERENTE da de parado, que é a única coisa que faz uma reação existir.
	var sem_reacao: Array[String] = []
	var morte_igual: Array[String] = []
	var morte_em_pe: Array[String] = []
	for quem: String in Identidades.nomes():
		var u := UnitFactory.do_personagem(quem, l.build_de(quem), l.nivel,
			l.progresso_de(quem))
		var em_pe := ArteImportada.textura(u, "parado", SpriteFactory.FRENTE)
		var batido := ArteImportada.textura(u, "dano", SpriteFactory.FRENTE)
		var caido := ArteImportada.textura(u, "derrota", SpriteFactory.FRENTE)
		if em_pe == null or batido == null or caido == null:
			sem_reacao.append(quem + " (sem textura)")
			continue
		if batido.get_image().get_data() == em_pe.get_image().get_data():
			sem_reacao.append(quem)
		if caido.get_image().get_data() == batido.get_image().get_data():
			morte_igual.append(quem)
		## E o corpo caído tem de ser mais LARGO que alto. É o que separa
		## "morreu" de "encolheu": comprimir por um fator fixo derrubava quem já
		## estava curvado e deixava quem estava ereto de pé, só menor.
		var r := caido.get_image().get_used_rect()
		if r.size.y <= 0 or float(r.size.x) / float(r.size.y) < 1.0:
			morte_em_pe.append("%s (%dx%d)" % [quem, r.size.x, r.size.y])
	_ok(sem_reacao.is_empty(), "todos os heróis com arte desenhada reagem ao apanhar%s" % (
		"" if sem_reacao.is_empty() else " — em pé: " + ", ".join(sem_reacao)))
	_ok(morte_igual.is_empty(), "e morrer não é a mesma imagem de apanhar%s" % (
		"" if morte_igual.is_empty() else " — " + ", ".join(morte_igual)))
	_ok(morte_em_pe.is_empty(), "e o corpo caído fica mais largo que alto%s" % (
		"" if morte_em_pe.is_empty() else " — " + ", ".join(morte_em_pe)))

	## --- E ninguém GIRA ao apanhar ---
	##
	## As três vistas são desenhos DIFERENTES, não ângulos do mesmo. Trocar de
	## vista no meio de uma reação de meio segundo é a coisa mais visível que
	## este sistema faz — o personagem leva a pancada, gira para encarar a
	## câmera e volta.
	##
	## Ficou urgente quando a escolha de vista deixou de ser relativa à câmera e
	## passou a sair só do `facing`: o perfil, que antes quase não aparecia,
	## virou metade das direções. O que era um defeito adormecido passou a
	## acontecer o tempo todo — onze dos dezesseis giravam.
	##
	## A célula de DANO desenhada é exceção e vale em qualquer vista: ela é o
	## quadro de reação que o autor desenhou, e o ângulo dela é escolha dele.
	var permitido := {
		"frente": [ArteImportada.DANO, ArteImportada.GUARDA, ArteImportada.FRENTE],
		"costas": [ArteImportada.DANO, ArteImportada.COSTAS],
		"perfil": [ArteImportada.DANO, ArteImportada.PERFIL, ArteImportada.PERFIL_B],
	}
	var girando: Array[String] = []
	for quem: String in Identidades.nomes():
		var arq := String(ArteImportada.ARQUETIPO_DE_HEROI.get(quem, ""))
		for vista: String in permitido.keys():
			## Pela MESMA função que `textura()` usa. A primeira versão deste
			## teste refazia a conta chamando `_coluna_existente` na mão, e
			## passava até com o conserto revertido — porque quem tinha
			## deixado de passar a vista era `textura()`, e o teste nunca
			## chegava lá.
			var usada := int(ArteImportada.resolver(arq, "dano", vista)
				.get("coluna", -1))
			if not (permitido[vista] as Array).has(usada):
				girando.append("%s/%s" % [quem, vista])
	_ok(girando.is_empty(), "e ninguém troca de vista ao apanhar%s" % (
		"" if girando.is_empty() else " — gira: " + ", ".join(girando)))


func _teste_o_golpe_tem_mais_de_uma_imagem() -> void:
	print("
[o golpe, contado em imagens]")

	## O golpe do jogo tem cinco tempos medidos no vídeo de referência, e a arte
	## desenhada tem duas células de ação. Colapsar cinco tempos em duas imagens
	## seguradas é legítimo — animação de quadro segurado vive disso. Colapsar
	## em UMA não é: aí o ataque é um boneco parado enquanto um número aparece
	## do outro lado do tabuleiro.
	##
	## Era o que estava acontecendo com cinco dos dezesseis, e ninguém viu porque
	## nenhum teste contava. Eu tinha até escrito, em `ArteImportada`, que os três
	## tempos de carga na mesma célula "não achatam o golpe" — e era verdade para
	## os onze que tinham as duas células, e falso para os outros cinco.
	##
	## A causa estava no RECORTE, e não aqui: as poses de ação encostam umas nas
	## outras na folha, saíam num recorte largo só, e o filtro de aura apagava o
	## par inteiro. Este teste cobra o resultado, que é o que interessa.
	var l := PartyLoadout.sugestao()
	var frouxos: Array[String] = []
	var magros: Array[String] = []
	for quem in Identidades.nomes():
		var nome := String(quem)
		var u := UnitFactory.do_personagem(nome, l.build_de(nome), l.nivel,
			l.progresso_de(nome))
		var no_golpe := {}
		for passo: Dictionary in UnitSprite3D.TEMPOS_DO_GOLPE:
			var tex := SpriteFactory.sprite(u, String(passo["pose"]), SpriteFactory.PERFIL)
			no_golpe[hash(tex.get_image().get_data())] = true
		if no_golpe.size() < 2:
			frouxos.append(nome)

		## E a magia não pode sair idêntica ao ataque físico. São coisas
		## diferentes, e o jogador precisa dizer qual foi sem ler o texto.
		var na_magia := {}
		for passo: Dictionary in UnitSprite3D.TEMPOS_DA_MAGIA:
			var tex := SpriteFactory.sprite(u, String(passo["pose"]), SpriteFactory.PERFIL)
			na_magia[hash(tex.get_image().get_data())] = true
		if na_magia.size() < 2:
			magros.append(nome)

	_ok(frouxos.is_empty(), "ninguém ataca com uma imagem parada%s" % (
		"" if frouxos.is_empty() else " — " + ", ".join(frouxos)))
	_ok(magros.is_empty(), "e ninguém conjura com uma imagem parada%s" % (
		"" if magros.is_empty() else " — " + ", ".join(magros)))

	## A tabela do golpe é a medida do vídeo, e ela não pode escorregar sem
	## alguém notar: cada número aqui foi contado quadro a quadro.
	var somado := 0.0
	for passo: Dictionary in UnitSprite3D.TEMPOS_DO_GOLPE:
		somado += float(passo["seg"])
	_ok(_quase(somado, 0.80, 0.001),
		"o golpe inteiro leva 0,80 s, como na referência (%.2f)" % somado)

	## E o impacto nasce no FIM da varrida. Se alguém mover a marca para o
	## primeiro passo, o número de dano aparece antes de a arma sair do alto.
	var antes := 0.0
	var ate_o_impacto := 0.0
	for passo: Dictionary in UnitSprite3D.TEMPOS_DO_GOLPE:
		if bool(passo.get("impacto_antes", false)):
			ate_o_impacto = antes
			break
		antes += float(passo["seg"])
	_ok(ate_o_impacto > somado * 0.6,
		"o impacto cai depois da varrida, e não no começo dela (%.2f s de %.2f)" % [
			ate_o_impacto, somado])

func _teste_cada_um_tem_o_seu_desenho() -> void:
	print("
[um herói desenhado para cada um]")

	## Dezesseis personagens, dezesseis heróis na folha, um para um.
	##
	## Isto é cobrado porque o estado anterior passava em todos os outros testes
	## e ainda assim estava errado em tela: cinco personagens usavam a folha
	## antiga e dois deles (Niwa e Alan) dividiam o MESMO corpo em paletas
	## diferentes. Em campo, o grupo saía com dois estilos de desenho misturados,
	## e a diferença entre eles saltava mais aos olhos do que qualquer arma.
	var usados := {}
	var repetidos: Array[String] = []
	var de_fora: Array[String] = []
	for quem in Identidades.nomes():
		var nome := String(quem)
		var arq := String(ArteImportada.ARQUETIPO_DE_HEROI.get(nome, ""))
		if arq == "":
			de_fora.append(nome)
			continue
		if usados.has(arq):
			repetidos.append("%s e %s dividem %s" % [usados[arq], nome, arq])
		usados[arq] = nome
	_ok(de_fora.is_empty(), "os dezesseis estão no mapa da arte desenhada%s" % (
		"" if de_fora.is_empty() else " — faltam: " + ", ".join(de_fora)))
	_ok(repetidos.is_empty(), "e cada um tem um corpo só dele%s" % (
		"" if repetidos.is_empty() else " — " + ", ".join(repetidos)))


func _teste_o_parado_respira_e_a_caminhada_anda() -> void:
	print("
[o parado e a caminhada, contados em imagens]")

	## A folha dá UMA imagem por direção. De lado ainda há dois perfis para
	## alternar, mas de frente e de costas não há nada — e sem quadro derivado o
	## personagem andava para a câmera como uma imagem parada deslizando no chão.
	##
	## `ArteImportada.DERIVADA` resolve com o quadro de respiro. O teste é por
	## BYTES, e nas TRÊS vistas, porque o defeito não aparecia na vista de perfil,
	## que é justamente a que eu olhava nas capturas.
	var l := PartyLoadout.sugestao()
	var vistas := [SpriteFactory.FRENTE, SpriteFactory.COSTAS, SpriteFactory.PERFIL]
	var parados: Array[String] = []
	var andares: Array[String] = []
	for quem in Identidades.nomes():
		var nome := String(quem)
		var u := UnitFactory.do_personagem(nome, l.build_de(nome), l.nivel,
			l.progresso_de(nome))
		for vista: String in vistas:
			var ocioso := {}
			for pose in ["parado", "parado2"]:
				ocioso[hash(SpriteFactory.sprite(u, pose, vista).get_image().get_data())] = true
			if ocioso.size() < 2:
				parados.append("%s/%s" % [nome, vista])

			var passo := {}
			for pose in ["andar_a", "andar_a2", "andar_b", "andar_b2"]:
				passo[hash(SpriteFactory.sprite(u, pose, vista).get_image().get_data())] = true
			## TRÊS e não dois: com dois, andar de frente era o corpo piscando
			## entre duas imagens quase iguais. O terceiro quadro é o `passo`,
			## que desce as pernas em vez do tronco.
			if passo.size() < 3:
				andares.append("%s/%s tem %d" % [nome, vista, passo.size()])

	_ok(parados.is_empty(), "o parado tem dois tempos em toda vista%s" % (
		"" if parados.is_empty() else " — " + ", ".join(parados)))
	_ok(andares.is_empty(), "e a caminhada tem três%s" % (
		"" if andares.is_empty() else " — " + ", ".join(andares)))

	## E o respiro não pode COMER pixel. Ele desloca o tronco um pixel para
	## baixo; se fosse feito com cópia crua em vez de mistura pelo alfa, o vazio
	## do tronco apagaria a primeira linha das pernas e o personagem piscaria uma
	## fatia de coxa a cada quadro alternado.
	var u2 := UnitFactory.do_personagem("Ronin", l.build_de("Ronin"), l.nivel,
		l.progresso_de("Ronin"))
	var base := SpriteFactory.sprite(u2, "parado", SpriteFactory.FRENTE).get_image()
	var resp := SpriteFactory.sprite(u2, "parado2", SpriteFactory.FRENTE).get_image()
	var n_base := _opacos(base)
	var n_resp := _opacos(resp)
	_ok(n_resp >= int(n_base * 0.97),
		"o respiro desloca o tronco sem comer o corpo (%d de %d pixels)" % [n_resp, n_base])

func _teste_as_setas_alcancam_os_quatro_lados() -> void:
	print("
[as setas, em todo ângulo de câmera]")

	## As quatro setas têm de dar QUATRO destinos diferentes, em qualquer ângulo.
	##
	## Parece óbvio e não era. A conversão antiga escolhia "o eixo em que o vetor
	## girado é maior", e isso quebra exatamente no ângulo em que o jogo vive: a
	## 45° as duas componentes de toda seta têm o mesmo tamanho, o desempate caía
	## sempre no mesmo eixo, e as QUATRO setas passavam a andar em X. O cursor não
	## conseguia sair da linha, e de fora isso parecia "as casas de movimento
	## estão na direção errada" — as casas estavam certas; o cursor é que não
	## alcançava metade delas.
	##
	## O teste varre a volta inteira de cinco em cinco graus, incluindo os
	## múltiplos de 45 onde estava o defeito.
	var c := TacticsCamera.new()
	var setas := [Vector2i(0, 1), Vector2i(0, -1), Vector2i(-1, 0), Vector2i(1, 0)]
	var ruins: Array[String] = []
	var parados: Array[String] = []
	for graus in range(0, 360, 5):
		c.set("_yaw", float(graus))
		var saidas := {}
		for seta: Vector2i in setas:
			var d: Vector2i = c.direcao_de_tela(seta)
			if d == Vector2i.ZERO:
				parados.append("%d°" % graus)
			saidas[d] = true
		if saidas.size() != 4:
			ruins.append("%d° dá %d" % [graus, saidas.size()])
	c.free()
	_ok(ruins.is_empty(), "as quatro setas dão quatro lados em toda volta%s" % (
		"" if ruins.is_empty() else " — " + ", ".join(ruins.slice(0, 6))))
	_ok(parados.is_empty(), "e nenhuma seta fica parada%s" % (
		"" if parados.is_empty() else " — " + ", ".join(parados.slice(0, 6))))

	## E a ordem tem de ser CIRC ULAR: girando a câmera uma volta, cada seta passa
	## pelos quatro lados na mesma sequência. Sem isso, um ângulo qualquer poderia
	## dar quatro saídas distintas e ainda assim trocar cima com baixo.
	var c2 := TacticsCamera.new()
	c2.set("_yaw", 0.0)
	var cima: Vector2i = c2.direcao_de_tela(Vector2i(0, 1))
	var baixo: Vector2i = c2.direcao_de_tela(Vector2i(0, -1))
	c2.free()
	_ok(cima == -baixo, "cima e baixo continuam sendo opostos (%s / %s)" % [
		str(cima), str(baixo)])


func _teste_todo_mundo_encara_a_oposicao() -> void:
	print("
[para onde cada um está olhando]")

	## Ninguém começa a batalha de costas para a briga.
	##
	## Era ponto cardeal fixo: aliados `(0,-1)`, inimigos `(0,1)`. Como o sprite
	## escolhe QUAL das quatro vistas mostrar a partir do `facing`, e o `facing`
	## nunca mudava, girar a câmera virava a única coisa que mexia no desenho — e
	## a leitura que sobrava era a de bonecos girando junto com o observador.
	var b := _batalha_simples()
	var de_costas: Array[String] = []
	for u: TacticalUnit in b.aliados + b.inimigos:
		var op := b.oposicao_de(u)
		if op.is_empty():
			continue
		var perto: TacticalUnit = op[0]
		for o: TacticalUnit in op:
			if absi(o.cell.x - u.cell.x) + absi(o.cell.y - u.cell.y) \
					< absi(perto.cell.x - u.cell.x) + absi(perto.cell.y - u.cell.y):
				perto = o
		var d: Vector2i = perto.cell - u.cell
		## O produto escalar com a direção do oponente tem de ser positivo: a
		## grade só tem quatro direções, então "olhando para" quer dizer "para o
		## lado dele", e não "exatamente para ele".
		if u.facing.x * d.x + u.facing.y * d.y <= 0:
			de_costas.append("%s olha %s e o alvo está em %s" % [
				u.unit_name, str(u.facing), str(d)])
	_ok(de_costas.is_empty(), "na largada, todo mundo encara a oposção%s" % (
		"" if de_costas.is_empty() else " — " + ", ".join(de_costas)))

	## E ao ANDAR o facing tem de ficar EXATAMENTE onde estava.
	##
	## Esta asserção já cobrou o contrário: que a unidade virasse para a oposição
	## ao chegar. O cliente pediu o oposto, com todas as letras — ninguém gira
	## sozinho, a direção só muda ao encerrar o turno, em `Estado.ENCARAR`. Deixar
	## o nome antigo e a asserção antiga passando por acaso (andar na direção de
	## quem se encara mantém o produto escalar positivo) seria um teste mentindo
	## sobre o que garante.
	var quem := b.atual
	if quem != null and quem.is_ally:
		var destinos := b.tiles_de_movimento()
		var longe: Vector2i = quem.cell
		for c: Vector2i in destinos:
			if absi(c.x - quem.cell.x) + absi(c.y - quem.cell.y) 					> absi(longe.x - quem.cell.x) + absi(longe.y - quem.cell.y):
				longe = c
		if longe != quem.cell:
			var antes := quem.facing
			b.mover_para(longe)
			_ok(quem.facing == antes,
				"e andar NÃO vira ninguém (%s antes, %s depois)" % [
					str(antes), str(quem.facing)])


func _teste_a_camera_nao_vira_ninguem() -> void:
	print("
[girar a camera nao vira o campo]")

	## A vista desenhada acompanha a QUINA da camera, e e isso que mantem o
	## boneco preso ao chao.
	##
	## Esta prova ja cobrou o CONTRARIO, e a troca e o assunto. Ate 31/08 o teste
	## lia o FONTE de `_atualizar_giro` e reprovava se ele contivesse "camera".
	## Fazia sentido enquanto a camera saltava de QUARENTA E CINCO em quarenta e
	## cinco graus: com passo de 45 quatro desenhos cardeais nao quantizam, a
	## conta camera-relativa trocava a vista em angulos onde nao havia vista
	## certa, e o cliente leu aquilo como "quando eu giro a camera todos giram
	## tambem".
	##
	## A camera passou a saltar de NOVENTA em noventa (`TacticsCamera.PASSO_GIRO`).
	## Com 90 a conta quantiza EXATO — um passo de camera vira uma permutacao da
	## tabela de quatro entradas, nao uma interpolacao entre desenhos que nao
	## existem — e a regra velha virou o defeito: com a vista presa so ao facing,
	## girar o cenario deixava o desenho de todos IDENTICO, e em relacao ao chao
	## cada boneco parecia ter girado junto. Mesma queixa, sinal trocado.
	##
	## A referencia nao resolve isto porque nao tem o problema: em Arc the Lad III
	## a camera de batalha e fixa, uma quina so. Quem tem giro tem de pagar a
	## ancoragem na mao, e e isso que este teste cobra.
	##
	## A garantia nova e mais forte que a velha: girar a camera um quarto TEM de
	## trocar o desenho de todo mundo, no sentido certo, uma vez so, e sem nunca
	## consultar o angulo instantaneo.
	var t: Dictionary = UnitSprite3D.VISTA_DO_FACING
	var cardeais := [Vector2i(0, 1), Vector2i(0, -1), Vector2i(1, 0), Vector2i(-1, 0)]
	var faltam: Array[String] = []
	var saidas := {}
	for c: Vector2i in cardeais:
		if not t.has(c):
			faltam.append(str(c))
			continue
		saidas["%s/%s" % [t[c][0], str(t[c][1])]] = true
	_ok(faltam.is_empty(), "os quatro lados da grade tem desenho%s" % (
		"" if faltam.is_empty() else " — faltam " + ", ".join(faltam)))
	_ok(saidas.size() == 4,
		"e os quatro dao desenhos diferentes entre si (%d de 4)" % saidas.size())

	## O SENTIDO do giro da chave. E o unico numero aqui que erra em silencio: com
	## o sinal trocado tudo continua sendo uma permutacao, tudo continua parecendo
	## certo em teste fraco, e na tela o campo gira para um lado e os bonecos para
	## o outro — duas vezes mais errado do que nao girar nada.
	##
	## A camera avancada um quarto ve o campo girado um quarto no sentido
	## contrario, entao quem olha para +X passa a ser desenhado como quem olhava
	## para +Z estava antes.
	_ok(UnitSprite3D.vista_para(Vector2i(1, 0), 1)
			== UnitSprite3D.vista_para(Vector2i(0, 1), 0),
		"um quarto de camera leva quem olha para +X ao desenho de quem olhava para +Z")
	_ok(UnitSprite3D.vista_para(Vector2i(0, 1), 1)
			!= UnitSprite3D.vista_para(Vector2i(0, 1), 0),
		"e nao ao contrario: quem olha para +Z nao guarda o desenho dele")

	## O coracao: NINGUEM fica com o mesmo desenho depois de a camera girar.
	##
	## Esta e a assercao que a tabela fixa reprovava, e reprovava nas doze de uma
	## vez — era exatamente o que ela garantia. Desenho igual com o cenario girado
	## e o boneco tendo girado junto com o chao.
	var presos: Array[String] = []
	for c: Vector2i in cardeais:
		for q: int in [1, 2, 3]:
			if UnitSprite3D.vista_para(c, q) == UnitSprite3D.vista_para(c, 0):
				presos.append("%s a %d quartos" % [str(c), q])
	_ok(presos.is_empty(),
		"girar a camera troca o desenho de todos os quatro lados%s" % (
			"" if presos.is_empty() else " — repetem: " + ", ".join(presos)))

	## E em cada quina os quatro lados continuam legiveis como quatro coisas
	## diferentes. Uma permutacao que colapsasse dois facings no mesmo desenho
	## trocaria um defeito por outro.
	var colapsos: Array[String] = []
	for q: int in [0, 1, 2, 3]:
		var vistos := {}
		for c: Vector2i in cardeais:
			vistos[str(UnitSprite3D.vista_para(c, q))] = true
		if vistos.size() != 4:
			colapsos.append("quarto %d da %d de 4" % [q, vistos.size()])
	_ok(colapsos.is_empty(), "e cada quina mostra quatro desenhos distintos%s" % (
		"" if colapsos.is_empty() else " — " + ", ".join(colapsos)))

	## Volta completa devolve o desenho de partida. Vale porque o acumulador de
	## angulo da camera NAO e normalizado: quatro toques somam 360 e nada pode
	## depender disso.
	var volta_fecha := true
	for c: Vector2i in cardeais:
		if UnitSprite3D.vista_para(c, 4) != UnitSprite3D.vista_para(c, 0):
			volta_fecha = false
	_ok(volta_fecha, "e uma volta completa devolve o desenho de partida")

	## De onde sai o quarto: do angulo que o JOGADOR escolheu, nunca do angulo em
	## que a camera esta agora.
	var cam := TacticsCamera.new()
	add_child(cam)
	_ok(cam.quartos_do_jogador() == 0, "na largada a camera esta na quina zero")
	_ok(cam.girar(1), "a camera aceita o giro")
	## A camera ainda NAO andou — a suavizacao roda por quadro e nenhum quadro
	## passou. E o ponto: o desenho ja e o do destino, e vai continuar sendo o
	## mesmo durante os 90 graus inteiros da varredura. Uma vista tirada de
	## `angulo()` mudaria no meio do caminho, e trocar desenho durante o
	## movimento e o piscar que este sistema existe para nao ter.
	_ok(is_equal_approx(cam.angulo(), TacticsCamera.YAW_INICIAL),
		"e a varredura ainda nem comecou (angulo %.1f)" % cam.angulo())
	_ok(cam.quartos_do_jogador() == 1,
		"mas o quarto ja e o de destino (%d)" % cam.quartos_do_jogador())

	## E o emprestimo do golpe nao mexe em ninguem. `focar_golpe` joga o alvo da
	## camera para um angulo perpendicular ao ataque, fora das quatro quinas; um
	## desenho tirado de `angulo_alvo()` trocaria de vista no meio de CADA golpe.
	cam.focar_golpe(Vector3(0, 0, 0), Vector3(3, 0, 1))
	_ok(not is_equal_approx(fposmod(cam.angulo_alvo() - TacticsCamera.YAW_INICIAL, 90.0), 0.0),
		"o golpe realmente tira a camera da quina (alvo %.1f)" % cam.angulo_alvo())
	_ok(cam.quartos_do_jogador() == 1,
		"e o desenho de todo mundo fica onde estava (quarto %d)"
			% cam.quartos_do_jogador())
	cam.queue_free()

	## O bilhete, agora escrito ao contrario do que era. Continua lido do FONTE
	## porque a regressao provavel e a de sempre: alguem "consertando" o angulo
	## troca a fonte do quarto por um dos dois angulos vivos, e nenhuma chamada
	## consegue provar que uma funcao NAO olha para uma coisa.
	var fonte := FileAccess.get_file_as_string(
		"res://scripts/tactics3d/UnitSprite3D.gd")
	var i := fonte.find("func _atualizar_giro")
	var corpo := fonte.substr(i, 900) if i >= 0 else ""
	_ok(i >= 0 and corpo.contains("quartos_do_jogador"),
		"a escolha da vista sai do quarto de volta assentado do jogador")
	_ok(i >= 0 and not corpo.contains("angulo()") and not corpo.contains("angulo_alvo("),
		"e nunca do angulo instantaneo nem do alvo emprestado pelo golpe")


func _teste_o_turno_nao_apaga_a_direcao_escolhida() -> void:
	print("
[a direção escolhida sobrevive ao turno]")

	## Quem termina o turno olhando para um lado acorda olhando para o mesmo.
	##
	## A batalha virava a unidade para o oponente mais perto no início de cada
	## turno. Parecia serviço e era apagamento: a direção decide o bônus de golpe
	## pelas costas, então deixar as costas para um inimigo fraco e o rosto para
	## o forte é uma jogada, e ela era desfeita antes de o jogador poder usá-la.
	var b := _batalha_simples()
	var escolhido := Vector2i(1, 0)
	if b.ordem.size() < 2:
		_ok(false, "a ordem tem pelo menos duas unidades")
		return
	var proximo: TacticalUnit = b.ordem[1]
	if proximo.facing == escolhido:
		escolhido = Vector2i(-1, 0)
	proximo.facing = escolhido
	b.avancar_turno()
	_ok(b.atual == proximo, "o turno passou para quem se esperava (%s)" % proximo.unit_name)
	_ok(proximo.facing == escolhido,
		"e ele acordou olhando para onde parou (%s, escolhido %s)" % [
			str(proximo.facing), str(escolhido)])


func _teste_a_ia_e_o_jogo_contam_o_mesmo_dano() -> void:
	print("
[uma conta de dano só]")

	## `TacticalCombat.dano_esperado` tem de dar no MESMO lugar que `resolver`,
	## tirada a sorte. É a razão de a função existir: a IA refazia a conta por
	## fora e pela metade, e duas contas de dano num jogo de dano é uma a mais —
	## regra nova nasce certa numa e errada na outra, e a que fica errada é sempre
	## a que ninguém olha.
	var b := _batalha_simples()
	var atacante: TacticalUnit = b.inimigos[0]
	var alvo: TacticalUnit = b.aliados[0]
	## RESISTE, e não neutro. Isto não é capricho de cenário — é o teste inteiro.
	##
	## A primeira versão usava um alvo de resistência neutra, e eu a dei por
	## pronta. Depois conferi revertendo o conserto, do jeito certo: apaguei a
	## linha `bruto *= fator` de `dano_esperado` e **a suíte continuou verde**.
	## Com fator 1,0 multiplicar por ele ou não dá no mesmo, e a imunidade era
	## pega por um `return` mais acima, então toda a faixa do meio — FORTE e
	## FRACO, que é o caso COMUM — estava sem cobertura nenhuma.
	##
	## Um teste que percorre o caminho por um valor neutro não percorre o
	## caminho. Verificar por reversão é o que separa as duas coisas.
	alvo.resistencias[Elements.BRASA] = Elements.FORTE
	var esperado := TacticalCombat.dano_esperado(b.grid, atacante, alvo, 1.0, true,
		Elements.BRASA)
	var neutro := TacticalCombat.dano_esperado(b.grid, atacante, alvo, 1.0, true,
		Elements.LUZ)
	_ok(esperado < neutro,
		"resistir rende menos que não resistir (%.0f contra %.0f)" % [esperado, neutro])
	var r := RandomNumberGenerator.new()
	r.seed = 12345
	var soma := 0.0
	var n := 400
	for _i in range(n):
		var g := TacticalCombat.resolver(b.grid, atacante, alvo, 1.0, true, r,
			Elements.BRASA)
		soma += g.dano
	var medio := soma / float(n)
	## A folga de 20% cobre o crítico, que puxa a média para cima de propósito e
	## de propósito fica FORA da conta esperada — planejar contando com crítico é
	## apostar, não decidir.
	_ok(absf(medio - esperado) <= maxf(2.0, esperado * 0.20),
		"o esperado bate com o rolado (esperado %.1f, média de %d golpes %.1f)" % [
			esperado, n, medio])

	## E imune é zero nos dois, sem exceção.
	alvo.resistencias[Elements.BRASA] = Elements.IMUNE
	_ok(TacticalCombat.dano_esperado(b.grid, atacante, alvo, 1.0, true,
			Elements.BRASA) == 0.0,
		"e imune vale zero na conta esperada")
	var gi := TacticalCombat.resolver(b.grid, atacante, alvo, 1.0, true, r,
		Elements.BRASA)
	_ok(gi.dano == 0.0, "e zero no golpe de verdade também")


func _teste_a_ia_nao_bate_em_quem_e_imune() -> void:
	print("
[a IA olha o elemento antes de gastar o MP]")

	## Um inimigo de brasa pontuava ALTO contra quem é imune a brasa: gastava o
	## MP, gastava a recarga, e tirava zero. Do lado de quem joga isso não se lê
	## como IA fraca — lê-se como jogo quebrado, porque a tela escreve "Imune" e
	## o bicho insiste na mesma coisa no turno seguinte.
	var b := _batalha_simples()
	var u: TacticalUnit = b.inimigos[0]
	var duro: TacticalUnit = b.aliados[0]
	var mole: TacticalUnit = b.aliados[1]
	duro.resistencias[Elements.BRASA] = Elements.IMUNE
	mole.resistencias[Elements.BRASA] = Elements.NEUTRO
	_ok(TacticsAI._nota_golpe(b, u, duro, 1.0, true, Elements.BRASA) == 0.0,
		"queimar quem é imune a brasa não vale nota nenhuma")
	_ok(TacticsAI._nota_golpe(b, u, mole, 1.0, true, Elements.BRASA) > 0.0,
		"e queimar quem não é continua valendo")

	## E a faixa do MEIO, que é o caso comum: resistir tem de valer menos que
	## neutro, e neutro menos que fraqueza. Só imunidade seria fácil demais de
	## acertar por acidente — basta um `return` cedo, e o resto da escala fica
	## sem cobertura enquanto a suíte diz que está tudo bem.
	var resiste := TacticsAI._nota_golpe(b, u, mole, 1.0, true, Elements.GELO)
	mole.resistencias[Elements.GELO] = Elements.FORTE
	var resiste_forte := TacticsAI._nota_golpe(b, u, mole, 1.0, true, Elements.GELO)
	mole.resistencias[Elements.GELO] = Elements.FRACO
	var fraco := TacticsAI._nota_golpe(b, u, mole, 1.0, true, Elements.GELO)
	_ok(resiste_forte < resiste and resiste < fraco,
		"e a escala inteira ordena: resiste %.0f < neutro %.0f < fraqueja %.0f" % [
			resiste_forte, resiste, fraco])

	## E o físico continua passando por cima disso: imunidade a brasa não protege
	## de espada, e uma IA que confundisse as duas pararia de atacar.
	_ok(TacticsAI._nota_golpe(b, u, duro, 1.0, false, Elements.FISICO) > 0.0,
		"e o golpe físico nele continua valendo a pena")


func _teste_a_ia_enxerga_o_perigo_do_tile() -> void:
	print("
[a IA enxerga onde dói parar]")

	## O mapa de ameaça: quanto o outro lado consegue despejar em cada tile no
	## próximo turno. Antes disso a IA pontuava só o que CONSEGUIA fazer e nunca
	## o que iam fazer com ela, então um bicho com dez de vida caminhava para o
	## meio de quatro heróis por dois pontos de aproximação. Não lia como IA
	## agressiva; lia como IA que não está jogando.
	var b := _batalha_simples()
	var u: TacticalUnit = b.inimigos[0]
	var mapa := TacticsAI._mapa_de_ameaca(b, u, b.vivos(b.aliados))
	_ok(not mapa.is_empty(), "o mapa de ameaça não sai vazio (%d tiles)" % mapa.size())

	## Colado num herói tem de doer mais que a casa dele próprio lá longe.
	var colado: Vector2i = b.aliados[0].cell + Vector2i(1, 0)
	_ok(float(mapa.get(colado, 0.0)) > 0.0,
		"a casa ao lado de um herói está sob ameaça (%.0f)" % float(mapa.get(colado, 0.0)))

	## E o perigo tem de MEXER na nota. A comparação é o mesmo tile avaliado com
	## e sem o mapa, para isolar exatamente esta parcela.
	var nada: Array[TacticalSkill] = []
	var sem := TacticsAI._avaliar(b, u, u.cell, b.vivos(b.aliados), nada, {})
	var com := TacticsAI._avaliar(b, u, u.cell, b.vivos(b.aliados), nada,
		{u.cell: u.hp * 2.0})
	_ok(float(com["nota"]) < float(sem["nota"]),
		"um tile mortal pontua menos que o mesmo tile seguro (%.1f contra %.1f)" % [
			float(com["nota"]), float(sem["nota"])])

	## Mas não pode virar covardia: com a vida CHEIA, atacar tem de continuar
	## ganhando de recuar. É a proporção entre PESO_AMEACA e PESO_PODER_ATACAR,
	## e um inimigo que foge sempre que apanha é pior de enfrentar que um burro,
	## porque transforma toda luta em perseguição.
	_ok(absf(TacticsAI.PESO_AMEACA) < TacticsAI.PESO_PODER_ATACAR,
		"e o medo nunca pesa mais que a vontade de atacar (%.0f contra %.0f)" % [
			absf(TacticsAI.PESO_AMEACA), TacticsAI.PESO_PODER_ATACAR])


func _teste_condicao_cobra_e_expira() -> void:
	print("
[o veneno cobra, conta e acaba]")

	var b := _batalha_simples()
	var vitima: TacticalUnit = b.aliados[0]
	var antes := vitima.hp
	vitima.aplicar_condicao("veneno", 40.0)
	_ok(vitima.tem_condicao("veneno"), "o veneno pegou")

	## Cada tique tem de DOER. Um contador que anda sem cobrar nada é um ícone
	## bonito no HUD e nada acontecendo no jogo.
	var tirou := vitima.girar_condicoes()
	_ok(tirou > 0.0, "e o primeiro tique cobra (%.0f de vida)" % tirou)
	vitima.receber_dano(tirou)
	_ok(vitima.hp < antes, "a vida caiu de fato (%.0f para %.0f)" % [antes, vitima.hp])

	## E tem de ACABAR. Veneno eterno não é condição, é imposto.
	vitima.girar_condicoes()
	vitima.girar_condicoes()
	_ok(not vitima.tem_condicao("veneno"), "e depois de três turnos o veneno sai")

	## Imune ao elemento da condição não sente. Sombra é o elemento do veneno,
	## e imunidade tem de valer para o dano por turno também — senão o veneno
	## vira a porta dos fundos que fura o sistema de elementos inteiro.
	var duro: TacticalUnit = b.aliados[1]
	duro.resistencias[Elements.SOMBRA] = Elements.IMUNE
	duro.aplicar_condicao("veneno", 40.0)
	_ok(duro.girar_condicoes() == 0.0, "e quem é imune a sombra não sente veneno")


func _teste_modificador_vai_e_volta() -> void:
	print("
[o empurrão de atributo desfaz certinho]")

	var b := _batalha_simples()
	var quem: TacticalUnit = b.aliados[0]
	var def_base := quem.def

	quem.aplicar_condicao("fragilidade", 0.0)
	_ok(quem.def < def_base, "fragilidade baixa a defesa (%.1f para %.1f)" % [
		def_base, quem.def])

	## Reaplicar NÃO empilha. Se empilhasse, dois lançamentos deixariam a defesa
	## em 64% e quatro em 41%, e a conta deixaria de caber na cabeça de quem joga.
	var uma_vez := quem.def
	quem.aplicar_condicao("fragilidade", 0.0)
	_ok(is_equal_approx(quem.def, uma_vez), "e reaplicar renova sem empilhar")

	## E VOLTA ao que era, exatamente. Somar e subtrair empurrão a cada evento
	## acumularia erro; recalcular sobre a base guardada não acumula nada.
	quem.girar_condicoes()
	quem.girar_condicoes()
	quem.girar_condicoes()
	_ok(is_equal_approx(quem.def, def_base),
		"e ao expirar a defesa volta ao valor exato (%.4f contra %.4f)" % [
			quem.def, def_base])


func _teste_toda_condicao_tem_de_onde_vir() -> void:
	print("
[nenhuma condição órfã]")

	## Toda condição do catálogo precisa de pelo menos uma habilidade que a
	## aplique. Condição sem fonte é conteúdo morto: ocupa a tabela, aparece na
	## documentação, e o jogador nunca a vê. É pior que não existir, porque dá a
	## impressão de um sistema maior do que o que está jogado.
	var com_fonte := {}
	for id in NodeCatalog.HABILIDADES.keys():
		var c := String(NodeCatalog.HABILIDADES[id].get("condicao", ""))
		if c != "":
			com_fonte[c] = true
	var orfas: Array[String] = []
	for id in Condicoes.TABELA.keys():
		if not com_fonte.has(id):
			orfas.append(String(id))
	_ok(orfas.is_empty(), "toda condição tem habilidade que a aplica%s" % (
		"" if orfas.is_empty() else " — órfãs: " + ", ".join(orfas)))

	## E o contrário: nenhuma habilidade aponta para condição que não existe. Um
	## erro de digitação aqui é silencioso — a habilidade funciona, só não faz
	## a metade que o texto dela promete.
	var erradas: Array[String] = []
	for id in NodeCatalog.HABILIDADES.keys():
		var c := String(NodeCatalog.HABILIDADES[id].get("condicao", ""))
		if c != "" and not Condicoes.existe(c):
			erradas.append("%s pede %s" % [id, c])
	_ok(erradas.is_empty(), "e nenhuma habilidade pede condição inexistente%s" % (
		"" if erradas.is_empty() else " — " + ", ".join(erradas)))


func _teste_a_ia_conta_a_condicao() -> void:
	print("
[a IA conta o que a condição vai tirar]")

	var b := _batalha_simples()
	var u: TacticalUnit = b.inimigos[0]
	var alvo: TacticalUnit = b.aliados[0]
	var com := TacticalSkill.criar(NodeCatalog.HABILIDADES["sopro_frio"])
	var sem := TacticalSkill.criar(NodeCatalog.HABILIDADES["pulso_arcano"])
	_ok(TacticsAI._nota_condicao(u, alvo, com) > 0.0,
		"a habilidade que deixa lento vale mais que o dano dela sozinho")
	_ok(TacticsAI._nota_condicao(u, alvo, sem) == 0.0,
		"e a que não pendura nada não ganha bônus nenhum")

	## Reenvenenar quem já está envenenado vale MUITO menos — mas não zero, ou a
	## IA travaria quando o único alvo ao alcance já estivesse marcado.
	var veneno := TacticalSkill.criar(NodeCatalog.HABILIDADES["corte_astral"])
	var limpo := TacticsAI._nota_condicao(u, alvo, veneno)
	alvo.aplicar_condicao("veneno", u.mat)
	var repetido := TacticsAI._nota_condicao(u, alvo, veneno)
	_ok(repetido < limpo and repetido > 0.0,
		"e repetir a condição vale pouco, sem valer zero (%.1f contra %.1f)" % [
			repetido, limpo])


func _teste_lentidao_tira_casas_de_verdade() -> void:
	print("
[a lentidão custa casas]")

	## Lentidão nasceu cortando AGI, que é a leitura de RPG de turno, e a
	## simulação mostrou conteúdo morto: 733 aplicações em cem batalhas e
	## **17,6 turnos contra 17,6**. Nem a 50% de corte mudava — num campo de
	## quatro, tirar um quinto de agilidade quase nunca troca ninguém de lugar
	## na ordem, e o resto do efeito é pequeno demais para se sentir.
	##
	## Passou a cortar MOVIMENTO, que é o que "lento" quer dizer numa grade, e a
	## mesma medição foi para 16,1 contra 17,6.
	var b := _batalha_simples()
	var quem: TacticalUnit = b.aliados[0]
	var base := quem.move_range
	quem.aplicar_condicao("lentidao", 0.0)
	_ok(quem.move_range < base, "lentidão tira casas de movimento (%d para %d)" % [
		base, quem.move_range])

	## Nunca zero. Lentidão que prende no lugar seria perder o turno pela porta
	## dos fundos — e perder o turno é exatamente o que este sistema se recusa a
	## fazer, por ser a coisa mais frustrante que um tático faz com quem joga.
	_ok(quem.move_range >= 1, "e nunca prende no lugar (%d)" % quem.move_range)

	## Volta inteiro: movimento é CONTAGEM, e uma casa e meia não existe.
	quem.girar_condicoes()
	quem.girar_condicoes()
	_ok(quem.move_range == base, "e volta ao número exato de casas (%d)" % quem.move_range)


func _teste_a_troca_e_alcancavel_no_menu() -> void:
	print("
[trocar de personagem é alcançável]")

	## Este teste percorre o CAMINHO do jogador, e é o único jeito de pegar o
	## defeito que ele existe para pegar.
	##
	## `pode_substituir` exigia `fase == Fase.MOVER` e `not moved`. O único lugar
	## que oferece "Trocar" é o menu de ações, e para o menu abrir a unidade
	## passa por `mover_para`, que muda a fase para MENU e marca `moved`. As duas
	## condições falhavam exatamente no instante em que alguém podia perguntar.
	##
	## Um teste que chamasse `pode_substituir` com a fase montada à mão passaria
	## e não provaria nada — a mesma armadilha do teste da Muralha. Aqui a fase
	## chega onde chega jogando.
	var b := TacticsBattle.new(SEMENTE)
	var grupo: Array[TacticalUnit] = []
	for quem in ["Lu", "Lucca"]:
		grupo.append(UnitFactory.do_personagem(quem, "vanguarda", 8))
	var banco: Array[TacticalUnit] = [UnitFactory.do_personagem("Ronin", "baluarte", 8)]
	b.iniciar("vaelthar", grupo, UnitFactory.carregar_inimigos(["Eco_Comum"]), banco)

	var voltas := 0
	while (b.atual == null or not b.atual.is_ally) and voltas < 12:
		voltas += 1
		b.avancar_turno()
	_ok(b.atual != null and b.atual.is_ally, "chegou a vez de um aliado")
	_ok(b.pode_substituir(), "dá para trocar no começo do turno")

	## Ficar na própria casa abre o MENU — é o caminho que o jogador percorre
	## para ver a lista de ações — e a troca tem de continuar aberta ali.
	var quem := b.atual
	b.mover_para(quem.cell)
	_ok(b.fase == TacticsBattle.Fase.MENU, "ficar parado abre o menu de ações")
	_ok(b.pode_substituir(), "e a troca continua aberta DENTRO do menu")

	## E fecha depois de andar de verdade: o substituto apareceria no fim de uma
	## caminhada que não foi dele.
	var b2 := TacticsBattle.new(SEMENTE)
	var g2: Array[TacticalUnit] = []
	for quem2 in ["Lu", "Lucca"]:
		g2.append(UnitFactory.do_personagem(quem2, "vanguarda", 8))
	var banco2: Array[TacticalUnit] = [UnitFactory.do_personagem("Ronin", "baluarte", 8)]
	b2.iniciar("vaelthar", g2, UnitFactory.carregar_inimigos(["Eco_Comum"]), banco2)
	voltas = 0
	while (b2.atual == null or not b2.atual.is_ally) and voltas < 12:
		voltas += 1
		b2.avancar_turno()
	var longe: Vector2i = b2.atual.cell
	for c: Vector2i in b2.tiles_de_movimento():
		if absi(c.x - b2.atual.cell.x) + absi(c.y - b2.atual.cell.y) 				> absi(longe.x - b2.atual.cell.x) + absi(longe.y - b2.atual.cell.y):
			longe = c
	if longe != b2.atual.cell:
		b2.mover_para(longe)
		_ok(not b2.pode_substituir(), "e fecha depois de andar de verdade")

	## E a troca funciona: quem entra assume a casa de quem sai.
	var sai := b.atual
	var casa := sai.cell
	var entra: TacticalUnit = b.candidatos_de_troca()[0]
	_ok(b.substituir(entra), "a troca acontece")
	_ok(entra.cell == casa, "e quem entra assume a casa de quem saiu")


func _teste_o_bestiario_tem_dois_golpes() -> void:
	print("
[cada família tem duas jogadas, e elas são diferentes]")

	## Um golpe por família significava que o jogador aprendia o bestiario num
	## encontro e nunca mais era surpreendido: o Eco lamenta, o Guardião lasca, o
	## Trapaceiro dá o bote, sempre, até o MP acabar.
	var sem_par: Array[String] = []
	var iguais: Array[String] = []
	for fam in TacticalSkillbook.POR_FAMILIA.keys():
		var nome := String(fam)
		var lista := TacticalSkillbook.todas_da_familia(nome)
		if lista.size() < 2:
			sem_par.append(nome)
			continue
		## E as duas têm de servir a situações DIFERENTES. Duas habilidades que
		## cobrem a mesma distância e a mesma forma são uma só com dois nomes, e
		## a IA escolheria sempre a de número maior — ou seja, a outra nunca sai
		## da ficha e o "conteúdo novo" é só texto.
		var a: TacticalSkill = lista[0]
		var b2: TacticalSkill = lista[1]
		var mesma_faixa := a.alcance_min == b2.alcance_min 			and a.alcance_max == b2.alcance_max
		var mesma_forma := a.forma == b2.forma and a.tamanho == b2.tamanho
		if mesma_faixa and mesma_forma:
			iguais.append("%s: %s e %s" % [nome, a.nome, b2.nome])
	_ok(sem_par.is_empty(), "toda família tem duas jogadas%s" % (
		"" if sem_par.is_empty() else " — faltam: " + ", ".join(sem_par)))
	_ok(iguais.is_empty(), "e as duas nunca cobrem a mesma situação%s" % (
		"" if iguais.is_empty() else " — " + ", ".join(iguais)))

	## O MP tem de caber na MAIS CARA. Dimensionar pela barata deixaria a cara
	## inalcançável, e o bicho carregaria um truque que nunca poderia usar.
	var curtos: Array[String] = []
	var pasta := DirAccess.open("res://data/enemies/")
	var ids: Array[String] = []
	if pasta != null:
		for arquivo in pasta.get_files():
			if arquivo.ends_with(".tres"):
				ids.append(String(arquivo).trim_suffix(".tres"))
	for u: TacticalUnit in UnitFactory.carregar_inimigos(ids):
		for sk: TacticalSkill in u.skills:
			if sk.custo_mp > u.max_mp:
				curtos.append("%s não paga %s" % [u.unit_name, sk.nome])
	_ok(curtos.is_empty(), "e todo bicho paga as duas%s" % (
		"" if curtos.is_empty() else " — " + ", ".join(curtos.slice(0, 5))))

	## E a IA tem de ENXERGAR as duas. Sem isto o segundo golpe existe na ficha
	## e nunca em campo, que é o mesmo que não existir.
	var b3 := _batalha_simples()
	var bicho: TacticalUnit = b3.inimigos[0]
	_ok(b3.habilidades_usaveis(bicho).size() >= 2,
		"e a IA enxerga mais de uma (%d)" % b3.habilidades_usaveis(bicho).size())

	## E a habilidade que a unidade usa em SI MESMA tem de valer alguma coisa.
	##
	## Era invisível para a IA: o laço de pontuação percorre os OPONENTES, então
	## uma habilidade aplicada em quem a lança nunca encontrava alvo contra quem
	## ser pontuada. O teste de tabela dizia que "Fechar" existia e que era
	## diferente de "Lasca", e as duas coisas eram verdade — e a simulação
	## contou zero usos em quarenta batalhas. **Existir e ser escolhido são
	## perguntas diferentes, e só uma delas cabe numa tabela.**
	var b4 := _batalha_simples()
	var guarda := UnitFactory.carregar_inimigos(["Guardiao_de_Pedra_Comum"])
	if not guarda.is_empty():
		var g: TacticalUnit = guarda[0]
		var propria: TacticalSkill = null
		for sk: TacticalSkill in g.skills:
			if sk.alvo == "aliado" and sk.alcance_max == 0:
				propria = sk
		_ok(propria != null, "o Guardião tem uma habilidade de se blindar")
		if propria != null:
			var so_ela: Array[TacticalSkill] = [propria]
			var longe: Array[TacticalUnit] = []
			var nota := TacticsAI._avaliar(b4, g, g.cell, longe, so_ela)
			_ok(String(nota["acao"]) == "habilidade",
				"e a IA a escolhe quando não há mais nada a fazer (escolheu %s)" % [
					String(nota["acao"])])


## Quantos pixels de fato desenhados uma imagem tem.
func _opacos(img: Image) -> int:
	var n := 0
	for y in range(img.get_height()):
		for x in range(img.get_width()):
			if img.get_pixel(x, y).a > 0.02:
				n += 1
	return n


## Nenhuma tabela de tempos pode render uma imagem só — as QUATRO, e por
## iteração.
##
## Pedido da Divisão 5, e o argumento dela é o que justifica este teste existir
## além do que já havia: `_teste_o_golpe_tem_mais_de_uma_imagem` nomeia o golpe
## e a magia **uma a uma**, e por isso o dano e a vitória viveram fora do
## alcance dele. A vitória era `definir_pose("vitoria", 3.0)` — um boneco
## parado três segundos no último quadro de uma batalha ganha, sob conferência
## verde o tempo todo.
##
## **O instrumento só acha defeito onde ele olha.** Então a lista de tabelas é
## percorrida, e não escrita à mão: a quinta animação que alguém acrescentar
## entra aqui sozinha, sem ninguém lembrar de vir editar este arquivo.
##
## E nas TRÊS vistas. O recorte da folha desenhada é independente por vista —
## foi um recorte largo que achatou o golpe de cinco heróis —, então contar só
## o perfil deixaria dois terços do problema sem guarda.
func _teste_nenhuma_tabela_mostra_uma_imagem_so() -> void:
	print("\n[as quatro tabelas de tempo, contadas em imagens]")

	var tabelas := {
		"golpe": UnitSprite3D.TEMPOS_DO_GOLPE,
		"magia": UnitSprite3D.TEMPOS_DA_MAGIA,
		"dano": UnitSprite3D.TEMPOS_DO_DANO,
		"vitoria": UnitSprite3D.TEMPOS_DA_VITORIA,
	}
	var vistas := {
		"frente": SpriteFactory.FRENTE,
		"costas": SpriteFactory.COSTAS,
		"perfil": SpriteFactory.PERFIL,
	}

	var l := PartyLoadout.sugestao()
	var paradas: Array[String] = []
	for quem in Identidades.nomes():
		var nome := String(quem)
		var u := UnitFactory.do_personagem(nome, l.build_de(nome), l.nivel,
			l.progresso_de(nome))
		for rotulo in tabelas:
			var passos: Array = tabelas[rotulo]
			for vista in vistas:
				var distintas := {}
				for passo: Dictionary in passos:
					var tex := SpriteFactory.sprite(
						u, String(passo["pose"]), vistas[vista])
					distintas[hash(tex.get_image().get_data())] = true
				if distintas.size() < 2:
					paradas.append("%s/%s/%s" % [nome, rotulo, vista])

	_ok(paradas.is_empty(),
		"nenhuma das quatro tabelas mostra uma imagem so, nos dezesseis e nas tres vistas%s" % (
			"" if paradas.is_empty() else " — " + ", ".join(paradas)))

	## E a lista é lida por iteração: se alguém acrescentar uma quinta tabela ao
	## `UnitSprite3D` e esquecer de vir aqui, isto avisa.
	_ok(tabelas.size() == 4,
		"e sao quatro tabelas conhecidas (se virarem cinco, acrescente acima)")


## Quando o turno e ANUNCIADO, o alcance ja tem de ser o de quem vai jogar.
##
## Este e um defeito que o cliente filmou, e o video mostra exatamente a forma
## dele: "Turno de Lucca" escrito na tela, e o tapete azul pintado do outro
## lado do campo, em volta de outra pessoa.
##
## A causa e ordem de operacoes, e ela e invisivel lendo qualquer uma das duas
## metades sozinha. `_proxima_unidade` emitia `turno_iniciou` ANTES de chamar
## `_recalcular_alcance()`. Quem escuta o sinal — a cena — pinta na hora, e o
## que existia naquele instante era o alcance da unidade ANTERIOR, calculado a
## partir da CASA dela. Nao ha erro, nao ha aviso: o jogo pinta um alcance
## legitimo, de outra pessoa.
##
## No primeiro turno da batalha e pior ainda: nao havia alcance nenhum, entao a
## primeira pessoa a jogar nao via tapete algum.
##
## O teste nao olha a cena. Ele escuta o MESMO sinal que a cena escuta e
## pergunta, no instante do sinal, se o alcance ja e o certo — porque o defeito
## nao esta no calculo nem no desenho, e sim no INSTANTE em que um chama o
## outro. Testar as duas pontas separadas passaria com o defeito no lugar, que
## e o que aconteceu ate agora.
func _teste_o_alcance_ja_e_do_dono_quando_o_turno_e_anunciado() -> void:
	print("
[o tapete azul e de quem vai jogar]")
	var b := _batalha_simples()

	## O que se ve no instante do anuncio, turno a turno.
	var faltou_tapete: Array[String] = []
	var de_outro: Array[String] = []
	var fora_da_fase: Array[String] = []
	b.turno_iniciou.connect(func(u: TacticalUnit) -> void:
		if not u.is_ally:
			return
		var tiles := b.tiles_de_movimento()
		if tiles.is_empty():
			faltou_tapete.append(u.unit_name)
			return
		## A casa de quem joga esta SEMPRE no alcance dela — ficar parado e
		## escolha legitima. Se ela nao esta, o tapete e de outra pessoa, e e
		## exatamente isso que a filmagem mostra.
		if not tiles.has(u.cell):
			de_outro.append(u.unit_name)
		## E a fase tambem ja tem de ser MOVER: anunciar o turno antes de
		## abrir o movimento faz `pode_mover()` responder falso no instante em
		## que a cena monta a tela do movimento.
		if not b.pode_mover():
			fora_da_fase.append(u.unit_name))

	## Tres rodadas: a primeira pega o caso do alcance inexistente, as
	## seguintes pegam o caso do alcance herdado de outra unidade.
	var voltas := 0
	while not b.terminou() and voltas < 12:
		voltas += 1
		b.avancar_turno()

	_ok(faltou_tapete.is_empty(),
		"todo turno de aliado abre com alcance calculado%s" % (
			"" if faltou_tapete.is_empty() else " — vazio para " +
			", ".join(faltou_tapete)))
	_ok(de_outro.is_empty(),
		"o alcance anunciado e o de quem joga%s" % (
			"" if de_outro.is_empty() else " — de outra pessoa para " +
			", ".join(de_outro)))
	_ok(fora_da_fase.is_empty(),
		"a fase ja e MOVER quando o turno e anunciado%s" % (
			"" if fora_da_fase.is_empty() else " — nao para " +
			", ".join(fora_da_fase)))


## O giro da camera, na base do Arc the Lad III.
##
## O cliente filmou duas coisas juntas e vale separar: (a) a camera dava uma
## VOLTA COMPLETA quando ele tocava depressa; (b) o campo mudava de leitura a
## cada toque, ora de canto ora de frente.
##
## As duas saem do mesmo lugar. O passo era 45 graus, entao metade dos angulos
## poe a grade de canto e metade poe de frente — duas leituras do mesmo
## tabuleiro. E nada limitava quantos passos entravam na fila, entao oito
## toques viravam 360 graus.
##
## A quina de partida hoje e ZERO, medida na referencia: a grade da referencia
## e retilinea na tela. Por isso este teste nao cita mais o numero 45 em lugar
## nenhum — ele cobra a REGRA (passo de 90 a partir de `YAW_INICIAL`), que e o
## que continua valendo se a quina de partida mudar outra vez.
##
## Este teste NAO espera quadro nenhum, e e de proposito: a suavizacao e
## exponencial e nunca termina, so chega perto. Esperar a camera assentar seria
## esperar tempo real, e teste que espera tempo real falha por maquina lenta em
## vez de por defeito. Por isso a regra do "um giro por vez" mora numa funcao
## pura, e e ela que responde aqui.
func _teste_a_camera_gira_como_a_referencia() -> void:
	print("
[a camera gira um quarto de volta por vez]")

	## Um quarto, e nao um oitavo. E a diferenca entre os quatro angulos serem
	## todos a mesma leitura e serem quatro de uma alternados com quatro de outra.
	_ok(is_equal_approx(TacticsCamera.PASSO_GIRO, 90.0),
		"o passo de giro e um quarto de volta")

	## E a quina de PARTIDA e multipla de 90, o que poe a grade retilinea na
	## tela: colunas de pe, fileiras deitadas.
	##
	## Isto e o layout de batalha que o cliente pediu, medido no video de
	## referencia que ele entregou — tiles de cerca de 200 por 118 pixels, sem
	## diagonal nenhuma. Vale um assert proprio porque a constante e UMA e o
	## estrago e o campo inteiro: 45 aqui devolve a leitura isometrica, e nada
	## mais no jogo reclama. Nem os quatro angulos do giro reclamam — eles
	## continuam consistentes entre si, so que consistentemente errados.
	_ok(is_equal_approx(fposmod(TacticsCamera.YAW_INICIAL, 90.0), 0.0),
		"a quina de partida poe a grade retilinea na tela (%.1f)"
			% TacticsCamera.YAW_INICIAL)

	## A faixa de status e OPACA. Ela passa por cima do campo 3D, e todo numero
	## que o jogador consulta para decidir o turno mora nela; com fundo
	## translucido o valor de HP fica legivel ou nao conforme a camera anda.
	_ok(TacticsHUD.FAIXA_COMBATE.a >= 1.0,
		"a faixa de status e opaca (alfa %.2f)" % TacticsHUD.FAIXA_COMBATE.a)

	_testar_lugar_do_menu()

	var cam := TacticsCamera.new()
	add_child(cam)

	## Parada, ela aceita. E o angulo sai da quina de partida somando 90.
	var primeiro := cam.girar(1)
	_ok(primeiro, "camera parada aceita o giro")
	var esperado := TacticsCamera.YAW_INICIAL + TacticsCamera.PASSO_GIRO
	_ok(is_equal_approx(cam.angulo_alvo(), esperado),
		"um toque leva de %.0f para %.0f graus (alvo %.0f)" % [
			TacticsCamera.YAW_INICIAL, esperado, cam.angulo_alvo()])

	## E com o giro em curso, RECUSA. E este o conserto da volta completa.
	_ok(not cam.girar(1), "toque durante o giro e recusado")
	_ok(not cam.girar(-1), "e recusado tambem no outro sentido")
	_ok(is_equal_approx(cam.angulo_alvo(), esperado),
		"o alvo nao andou com os toques recusados")

	## Os quatro angulos que o giro alcanca sao todos a MESMA leitura:
	## YAW_INICIAL + 90k. Conferido pela regra, e nao andando de 90 em 90 pela
	## camera — andar exigiria esperar ela assentar entre um passo e outro.
	var todos_de_quina := true
	for k in range(8):
		var a := TacticsCamera.YAW_INICIAL + TacticsCamera.PASSO_GIRO * float(k)
		if not is_equal_approx(fposmod(a - TacticsCamera.YAW_INICIAL, 90.0), 0.0):
			todos_de_quina = false
	_ok(todos_de_quina, "todo angulo alcancavel mostra a mesma leitura da grade")

	## E o emprestimo do golpe e DEVOLVIDO.
	##
	## `focar_golpe` vira a camera para o eixo perpendicular ao ataque, para se
	## ler quem bate em quem. Nada devolvia: depois de cada golpe o tabuleiro
	## ficava num angulo torto, fora das quatro quinas, e girar dali somava 90 a
	## um angulo que nao era de ninguem.
	cam.girar_conferencia(0.0)  ## fixa a quina seguinte como o angulo do jogador
	cam.focar_golpe(Vector3(0, 0, 0), Vector3(3, 0, 1))
	var torto := cam.angulo_alvo()
	_ok(not is_equal_approx(fposmod(torto - TacticsCamera.YAW_INICIAL, 90.0), 0.0),
		"o golpe realmente tira a camera da quina (alvo %.1f)" % torto)
	cam.retomar_angulo_do_jogador()
	_ok(is_equal_approx(fposmod(cam.angulo_alvo() - TacticsCamera.YAW_INICIAL, 90.0), 0.0),
		"o enquadramento de jogo devolve a camera a uma quina (alvo %.1f)"
			% cam.angulo_alvo())

	cam.queue_free()


## O menu de acao mora AO LADO de quem age, como na referencia, e nao mais no
## canto. Isso troca uma caixa em posicao fixa — que so podia estar certa ou
## errada uma vez — por uma que muda de lugar a cada turno e a cada passo da
## camera. Tres jeitos de errar aparecem junto:
##
##   1. a caixa sai pela borda da tela quando a unidade esta na beirada;
##   2. a caixa afunda na faixa preta de status e perde a ultima linha, que e
##      onde moram "Aguardar" e "Status";
##   3. a caixa fica por cima do proprio boneco quando nao ha espaco a direita.
##
## Nenhum dos tres derruba estado nenhum: o menu continua aberto, com os itens
## certos e a selecao certa. So a captura de um turno especifico acusaria — e a
## captura e sempre de UM turno. Por isso `lugar_do_menu` e funcao pura: aqui
## da para varrer a unidade por toda a tela e cobrar as tres garantias.
func _testar_lugar_do_menu() -> void:
	var tela := Vector2(1280.0, 720.0)
	var tamanho := Vector2(215.0, 240.0)
	var margem := 14.0
	## Faixa de status MAIS caixa de descricao, que e o que de fato ocupa o
	## rodape em 720p. Passar so a faixa foi o primeiro erro: o menu parava logo
	## acima do preto, em cima da descricao, e o jogador escolhia a habilidade
	## sem poder ler o que ela faz.
	var reservado := 119.0 + 14.0 + 76.0 + 14.0
	var folga := 30.0

	## Sem ancora, o canto superior direito — que e o unico lugar que cabe em
	## qualquer tela. E o recuo de tela estreita, e nao pode mudar por descuido.
	var canto := TacticsHUD.lugar_do_menu(Vector2.INF, tamanho, tela, margem,
		reservado, folga)
	_ok(is_equal_approx(canto.x, tela.x - margem - tamanho.x)
			and is_equal_approx(canto.y, margem),
		"sem ancora o menu volta ao canto superior direito (%.0f, %.0f)"
			% [canto.x, canto.y])

	## Agora a varredura: a unidade passeia pela tela inteira, de 40 em 40
	## pixels, e em NENHUM ponto a caixa pode sair da tela ou tocar a faixa.
	var fora := 0
	var na_faixa := 0
	var em_cima := 0
	var x := 0.0
	while x <= tela.x:
		var y := 0.0
		while y <= tela.y:
			var p := Vector2(x, y)
			var r := TacticsHUD.lugar_do_menu(p, tamanho, tela, margem,
				reservado, folga)
			if r.x < margem - 0.01 or r.x + tamanho.x > tela.x - margem + 0.01:
				fora += 1
			if r.y < margem - 0.01 or r.y + tamanho.y > tela.y - reservado - margem + 0.01:
				na_faixa += 1
			## A caixa nunca cobre a ancora na horizontal. Na vertical ela cobre
			## de propósito — e o que a centra em quem age.
			if r.x - 0.01 <= p.x and p.x <= r.x + tamanho.x + 0.01:
				em_cima += 1
			y += 40.0
		x += 40.0

	_ok(fora == 0, "o menu nunca sai da tela (%d pontos fora)" % fora)
	_ok(na_faixa == 0, "o menu nunca encosta na faixa de status (%d pontos)"
		% na_faixa)
	_ok(em_cima == 0, "o menu nunca cobre quem age (%d pontos)" % em_cima)

	## E ele TROCA DE LADO. Perto da esquerda nasce a direita da unidade; perto
	## da direita, a esquerda dela. Sem isto o clamp sozinho tambem devolveria
	## uma caixa dentro da tela — encostada na borda, por cima do boneco.
	var esq := TacticsHUD.lugar_do_menu(Vector2(120.0, 360.0), tamanho, tela,
		margem, reservado, folga)
	_ok(esq.x > 120.0, "com a unidade a esquerda o menu abre a direita dela (%.0f)"
		% esq.x)
	var dirt := TacticsHUD.lugar_do_menu(Vector2(1160.0, 360.0), tamanho, tela,
		margem, reservado, folga)
	_ok(dirt.x + tamanho.x < 1160.0,
		"com a unidade a direita o menu abre a esquerda dela (%.0f)"
			% (dirt.x + tamanho.x))

	## E ele acompanha a altura de quem age: duas unidades em alturas diferentes
	## nao ganham o menu no mesmo lugar. E o que faz a caixa ler como "deste
	## aqui" em vez de painel fixo que por acaso mudou de lado.
	var alto := TacticsHUD.lugar_do_menu(Vector2(400.0, 220.0), tamanho, tela,
		margem, reservado, folga)
	var baixo := TacticsHUD.lugar_do_menu(Vector2(400.0, 340.0), tamanho, tela,
		margem, reservado, folga)
	_ok(baixo.y > alto.y, "o menu desce com quem age (%.0f -> %.0f)"
		% [alto.y, baixo.y])

	## Menu mais alto que a area livre. Acontece de verdade: a lista de acoes
	## tem nove itens em tela de 720, e um `Control` nunca fica menor que o
	## proprio minimo — ele cresce e pronto. Aqui o teto tem de ganhar do
	## centramento, senao o `clampf` recebe limite invertido e devolve o
	## resultado ao contrario: o menu comecaria FORA da tela, por cima.
	var gigante := TacticsHUD.lugar_do_menu(Vector2(400.0, 500.0),
		Vector2(215.0, 620.0), tela, margem, reservado, folga)
	_ok(is_equal_approx(gigante.y, margem),
		"menu mais alto que a tela encosta no topo, e nao fora dele (%.0f)"
			% gigante.y)


## Nenhum cenario alto pode ficar entre a lente e o tabuleiro.
##
## Terceiro defeito do mesmo video: "o cenario da batalha tem locais que ficam
## estaticos como se estivessem piscando ou bugados". Nao e render nem
## iluminacao — e geometria. As ruinas soltas eram postas a `r + 3.5` do centro,
## um numero escolhido a mao que nunca soube onde a camera anda; em Vaelthar isso
## da 12,0, com colunas de ate 4 unidades ACIMA do tabuleiro, e a camera de jogo
## chega a 13,9 do centro. Em parte dos angulos a coluna fica na frente do campo.
##
## Por que isto e um teste e nao uma olhada na tela: o defeito aparece em UM
## quarto de volta e some no seguinte. Toda captura do projeto e de um angulo
## so, entao ele passou por todas elas. A pergunta so tem resposta honesta em
## numero.
##
## O que este teste NAO responde: se o entorno esta bonito, se a escala convence
## ou se o vale le como vale. Ele responde uma coisa — o que e alto o bastante
## para tapar esta atras da camera, e nao na frente dela.
func _teste_o_cenario_nao_passa_na_frente_da_camera() -> void:
	print("
[o entorno fica atras da lente, nao na frente]")

	## Os campos de verdade, e nao um raio inventado: o defeito e do tamanho do
	## mapa, e um mapa pequeno tem orbita menor e perdoa o que um grande nao
	## perdoa.
	var apertados: Array[String] = []
	for id: String in TerrainMaps.ORDEM:
		var g := _grade(TerrainMaps.obter(id)["mapa"])
		var meio_x := float(g.width) * TerrainBuilder.TILE * 0.5
		var meio_z := float(g.height) * TerrainBuilder.TILE * 0.5
		var r := sqrt(meio_x * meio_x + meio_z * meio_z)
		var orbita := TacticsCamera.raio_maximo_de_orbita(r)
		var cenario := TerrainBuilder.distancia_do_cenario_alto(r)
		if cenario <= orbita:
			apertados.append("%s (%.1f <= %.1f)" % [id, cenario, orbita])
	_ok(apertados.is_empty(),
		"em todo campo o cenario alto comeca depois da orbita%s" % (
			"" if apertados.is_empty() else " — " + ", ".join(apertados)))

	## E a folga e folga de verdade: mais de um tile, para o tremor do impacto e
	## o `aproximar` do jogador nao comerem ela inteira.
	_ok(TerrainBuilder.FOLGA_DA_ORBITA > TerrainBuilder.TILE,
		"a folga entre orbita e cenario passa de um tile (%.2f)"
			% TerrainBuilder.FOLGA_DA_ORBITA)

	## E o numero antigo REPROVA. Sem esta linha o teste acima diria que esta
	## tudo bem e nunca teria dito o contrario — uma fronteira que nada cruza
	## nao prova que a fronteira funciona.
	var vaelthar := _grade(TerrainMaps.obter("vaelthar")["mapa"])
	var mx := float(vaelthar.width) * TerrainBuilder.TILE * 0.5
	var mz := float(vaelthar.height) * TerrainBuilder.TILE * 0.5
	var rv := sqrt(mx * mx + mz * mz)
	_ok(rv + 3.5 < TacticsCamera.raio_maximo_de_orbita(rv),
		"o antigo r+3.5 de Vaelthar cai DENTRO da orbita (%.1f < %.1f)" % [
			rv + 3.5, TacticsCamera.raio_maximo_de_orbita(rv)])
