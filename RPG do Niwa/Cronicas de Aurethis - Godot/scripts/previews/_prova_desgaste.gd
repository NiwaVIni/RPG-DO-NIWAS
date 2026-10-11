extends SceneTree

## PROVA DO DESGASTE (BALANCEAMENTO, 30/09/2026).
##
## O cliente escolheu DESGASTE: a batalha comum raramente mata, mas COBRA
## RECURSO. Chegar ao chefe com o grupo inteiro e a ânima cheia tem de ser
## conquista, e não o padrão.
##
## Hoje isso é IMPOSSÍVEL POR CONSTRUÇÃO: `UnitFactory` faz `u.hp = u.max_hp` e
## `u.mp = u.max_mp` em toda montagem (seis pontos), e `ProgressoMundo` guarda
## provisão e moeda — nunca HP nem MP. Toda batalha começa cheia.
##
## Este instrumento mede uma DESCIDA DE MASMORRA: batalhas em sequência, com o
## recurso atravessando a porta segundo uma REGRA DE CARREGAR. Ele não implementa
## nada no jogo — só calcula o que cada regra cobraria.
##
##   godot --headless --path . --script res://scripts/previews/_prova_desgaste.gd
##
## ## A RÉGUA
##
## Nunca "vida que sobra" como medida principal: ela SATURA em 91-97% e mente
## (ver `PROPOSTA_ESCALONAMENTO_HIBRIDO.md`). Aqui se mede:
##   - RODADAS por batalha;
##   - FRAÇÃO DO POTE DE MP gasta, que é o recurso que o desgaste quer cobrar;
##   - quantas batalhas o grupo aguenta antes de parar.
##
## ## O QUE ESTE INSTRUMENTO NÃO RESPONDE
##
## A IA joga os dois lados. Gente usa item na hora certa, recua e foca alvo — a
## IA faz tudo isso pior, e em particular ela gasta MP de forma mais burra do que
## uma pessoa. Serve para COMPARAR regras na mesma régua; não serve para dizer
## "esta masmorra está difícil".

const GRUPO := ["Lu", "Bill", "Reger", "Mirim", "Kobbin"]
const SEM_CURANDEIRO := ["Lu", "Bill", "Mirim", "Kobbin", "Juka"]
const SEMENTES := [11, 23, 37, 49, 61]
## Uma descida de masmorra: seis lutas comuns e o chefe no fim.
const LUTAS_DA_DESCIDA := 6

## As regras de carregar que o cliente vai escolher entre.
##
## `hp` e `mp` são a FRAÇÃO do que foi perdido que o grupo recupera ao passar
## para a luta seguinte. 1,0 = recupera tudo (o jogo de hoje). 0,0 = não recupera
## nada. O meio é o aperto.
const REGRAS := [
	{"nome": "HOJE (tudo cheio)", "hp": 1.0, "mp": 1.0},
	{"nome": "brando (MP atravessa)", "hp": 1.0, "mp": 0.5},
	{"nome": "medio (os dois, meia volta)", "hp": 0.5, "mp": 0.25},
	{"nome": "severo (nada volta)", "hp": 0.0, "mp": 0.0},
]

## DOIS CENARIOS, e o segundo e o que vale.
##
## O primeiro e a necropole COMO ESTA: bichos de nivel 3, 8 e 5 contra um grupo
## de 19. Ele existe para mostrar o estado de hoje, e NAO serve para escolher
## regra — contra bicho desses nada desgasta, e a primeira leitura desta prova me
## levou a concluir "o desgaste tem de ser de HP" com base nele, o que era chute
## disfarcado de medida.
##
## O segundo e uma luta DENTRO DA FAIXA: trecho III (12-15), grupo no nivel
## esperado e os melhores bichos que o bestiario tem nessa faixa. E a unica
## medicao honesta de desgaste que o jogo permitia quando esta prova foi escrita.
##
## **A FRASE QUE ESTAVA AQUI VENCEU, e ela errava por dez niveis.** Ela dizia que
## "acima do nivel 14 nao existe bicho nao-chefe", e era verdade na data. Hoje
## existe bicho nao-chefe ate o **24**: Vidro Chorado 24, Geleiforme Nutriz e
## Boca de Fornalha 23, Bigorna Cega, Fagulha Tecida e Borralho Andante 22.
##
## E o custo dessa frase nao foi um numero errado: foi o motivo ESCRITO de nunca
## se medir desgaste no fim do jogo. Comentario que justifica um limite vira o
## limite — ninguem reconfere a razao de nao fazer uma coisa. Por isso a secao do
## fim deste arquivo mede trecho VII, que esta frase dizia ser impossivel.
const CENARIOS := [
	{"nome": "necropole COMO ESTA (fora da faixa)", "nivel": 19,
		"bichos": ["Ossada_Rasa", "Ossada_Armada", "Eco_Comum"]},
	{"nome": "trecho III DENTRO da faixa", "nivel": 13,
		"bichos": ["Geleiforme_Elite", "Ossada_Coroada", "Mae_Esporo"]},
]


func _init() -> void:
	print("== PROVA DO DESGASTE ==")
	print("descida de %d lutas comuns, grupo nivel 19, %d sementes" % [
		LUTAS_DA_DESCIDA, SEMENTES.size()])
	print("")
	print("RESSALVA: os bichos abaixo sao os que estao COLOCADOS na necropole")
	print("hoje (niveis 3, 8 e 5), e eles estao FORA da faixa 15-18 do trecho IV.")
	print("A troca vem antes por decisao do cliente. Estes numeros medem a")
	print("mecanica de carregar, e nao a dificuldade final da masmorra.")
	for cen: Dictionary in CENARIOS:
		print("")
		print("######## %s ########" % cen["nome"])
		_uma_tabela(GRUPO, "com o Reger", cen)
		_uma_tabela(SEM_CURANDEIRO, "SEM curandeiro", cen)
	_teto_do_jogador()
	_a_severa_contra_o_nivel()
	_a_severa_num_trecho_TARDIO()
	quit()


## O TETO QUE UMA PESSOA GASTARIA, e por que ele é obrigatório aqui.
##
## A IA mede o PISO: ela ataca de graça quase sempre e só usa habilidade quando a
## nota compensa, então 2% do pote por luta é o gasto de quem joga mal. Concluir
## "não dá para desgastar por MP" a partir disso seria o erro de medir a prévia e
## achar que mediu o golpe.
##
## Então aqui vai o outro extremo, e ele é aritmético, sem IA no meio: se cada
## herói usasse a habilidade MAIS CARA que tem, em todos os turnos de uma luta de
## quatro rodadas, quanto do pote iria embora? O gasto de uma pessoa fica entre os
## dois números, e é a FAIXA que o cliente precisa ver — não uma ponta só.
func _teto_do_jogador() -> void:
	print("")
	print("== O TETO: SE CADA UM USASSE A MAIS CARA EM TODO TURNO (4 rodadas) ==")
	print("  (a IA mede o piso; uma pessoa gasta entre os dois)")
	for grupo: Array in [GRUPO, SEM_CURANDEIRO]:
		var pote := 0.0
		var gasto := 0.0
		var detalhe: Array[String] = []
		for quem: String in grupo:
			var p := CharacterProgress.inicial(quem, 19)
			p.adquiridos.assign(ProgressionGraph.obter(quem).ordem)
			var u := UnitFactory.do_personagem(quem, 19, p)
			var mais_cara := 0.0
			for s: TacticalSkill in u.skills:
				## Recarga conta: uma habilidade de recarga 4 não sai em todo
				## turno, e cobrar como se saísse inventaria gasto que o motor
				## não permite.
				var por_turno := s.custo_mp / float(maxi(1, s.recarga + 1))
				mais_cara = maxf(mais_cara, por_turno)
			pote += u.max_mp
			gasto += mais_cara * 4.0
			detalhe.append("%s %.0f/%.0f" % [quem, mais_cara * 4.0, u.max_mp])
		print("  %-16s pote %5.0f, gasto no teto %5.0f = %.0f%% do pote" % [
			"com Reger" if grupo == GRUPO else "sem curandeiro",
			pote, gasto, gasto / maxf(1.0, pote) * 100.0])
		print("      %s" % ", ".join(detalhe))


func _uma_tabela(grupo: Array, rotulo: String, cen: Dictionary) -> void:
	print("")
	print("== %s ==" % rotulo)
	print("  %-28s │ %-7s │ %-13s │ %-10s │ %-10s │ %s" % [
		"regra de carregar", "rodadas", "MP gasto/luta", "MP no fim",
		"HP no fim", "aguenta?"])
	for regra: Dictionary in REGRAS:
		var r := _uma_descida(grupo, regra, cen)
		print("  %-28s │ %5.1f   │ %10.0f%%  │ %7.0f%%  │ %7.0f%%  │ %s" % [
			regra["nome"], r["rodadas"], r["mp_por_luta"] * 100.0,
			r["mp_no_fim"] * 100.0, r["hp_no_fim"] * 100.0, r["veredito"]])


## Uma descida inteira, media nas sementes.
func _uma_descida(grupo: Array, regra: Dictionary, cen: Dictionary,
		sementes: Array = SEMENTES) -> Dictionary:
	var rodadas := 0.0
	var mp_por_luta := 0.0
	var mp_no_fim := 0.0
	var hp_no_fim := 0.0
	var lutas_ate_secar := 0.0
	for semente: int in sementes:
		var r := _descida_com_semente(grupo, regra, semente, cen)
		rodadas += float(r["rodadas"])
		mp_por_luta += float(r["mp_por_luta"])
		mp_no_fim += float(r["mp_no_fim"])
		hp_no_fim += float(r["hp_no_fim"])
		lutas_ate_secar += float(r["lutas_ate_secar"])
	var n := float(sementes.size())
	var secou := lutas_ate_secar / n
	var veredito := "chega ao chefe de pe"
	if secou < LUTAS_DA_DESCIDA:
		veredito = "PARA na luta %.1f de %d" % [secou, LUTAS_DA_DESCIDA]
	return {
		"rodadas": rodadas / n,
		"mp_por_luta": mp_por_luta / n,
		"mp_no_fim": mp_no_fim / n,
		"hp_no_fim": hp_no_fim / n,
		"lutas_ate_secar": secou,
		"veredito": veredito,
	}


func _descida_com_semente(grupo: Array, regra: Dictionary, semente: int,
		cen: Dictionary) -> Dictionary:
	## O estado que ATRAVESSA a porta: por nome, a fracao de HP e de MP.
	var levado := {}
	for quem: String in grupo:
		levado[quem] = {"hp": 1.0, "mp": 1.0}

	var rodadas_total := 0.0
	var mp_gasto_total := 0.0
	var lutas_feitas := 0
	var secou_em := float(LUTAS_DA_DESCIDA)
	var mp_final := 1.0
	var hp_final := 1.0

	for luta in range(LUTAS_DA_DESCIDA):
		var b := TacticsBattle.new(semente + luta * 7)
		var aliados: Array[TacticalUnit] = []
		for quem: String in grupo:
			var u := UnitFactory.do_personagem(quem, int(cen["nivel"]))
			## AQUI o desgaste entra: a unidade nasce cheia (seis pontos em
			## `UnitFactory` garantem isso), e a regra de carregar a corta de novo.
			u.hp = maxf(1.0, u.max_hp * float(levado[quem]["hp"]))
			u.mp = u.max_mp * float(levado[quem]["mp"])
			aliados.append(u)
		var inimigos: Array[TacticalUnit] = []
		for id: String in cen["bichos"]:
			var ed := load("res://data/enemies/%s.tres" % id) as EnemyData
			if ed != null:
				inimigos.append(UnitFactory.do_inimigo(ed))
		b.iniciar("vaelthar", aliados, inimigos)

		var mp_antes := 0.0
		var pote := 0.0
		for u: TacticalUnit in b.aliados:
			mp_antes += u.mp
			pote += u.max_mp
		_rodar_batalha(b)
		var mp_depois := 0.0
		for u: TacticalUnit in b.aliados:
			mp_depois += u.mp
		rodadas_total += float(b.rodada)
		mp_gasto_total += maxf(0.0, (mp_antes - mp_depois)) / maxf(1.0, pote)
		lutas_feitas += 1

		## Passa pela porta: o que sobrou, mais a volta que a regra concede.
		var alguem_de_pe := false
		for u: TacticalUnit in b.aliados:
			var f_hp := u.hp / u.max_hp if u.is_alive() else 0.0
			var f_mp := u.mp / maxf(1.0, u.max_mp)
			f_hp = f_hp + (1.0 - f_hp) * float(regra["hp"])
			f_mp = f_mp + (1.0 - f_mp) * float(regra["mp"])
			levado[u.unit_name] = {"hp": f_hp, "mp": f_mp}
			alguem_de_pe = alguem_de_pe or u.is_alive()
		mp_final = 0.0
		hp_final = 0.0
		for quem: String in grupo:
			mp_final += float(levado[quem]["mp"])
			hp_final += float(levado[quem]["hp"])
		mp_final /= float(grupo.size())
		hp_final /= float(grupo.size())

		## "Secou" = o grupo nao chega ao CHEFE em condicao de lutar.
		##
		## O limiar de HP e 0,25, e nao a morte: chegar ao chefe com um quarto da
		## vida e chegar morto, so com um passo a mais. A primeira versao disto
		## olhava SO o MP e dizia "aguenta a descida inteira" com o grupo a 13% de
		## vida — veredito que mentia por medir o recurso errado.
		if ((mp_final < 0.10 or hp_final < 0.25 or not alguem_de_pe)
				and secou_em >= LUTAS_DA_DESCIDA):
			secou_em = float(luta + 1)

	return {
		"rodadas": rodadas_total / float(maxi(1, lutas_feitas)),
		"mp_por_luta": mp_gasto_total / float(maxi(1, lutas_feitas)),
		"mp_no_fim": mp_final,
		"hp_no_fim": hp_final,
		"lutas_ate_secar": secou_em,
	}


func _rodar_batalha(b: TacticsBattle) -> void:
	var limite := 400
	while b.fase != TacticsBattle.Fase.FIM and limite > 0:
		limite -= 1
		var u := b.atual
		if u == null or not u.is_alive():
			b.avancar_turno()
			continue
		var plano := TacticsAI.decidir(b, u)
		if plano != null:
			if plano.destino != u.cell:
				## COMO A CENA MOVE, e nao como o jogador move. CONSERTO 09/10/2026.
				##
				## Aqui estava `b.mover_para(plano.destino)`, que e a via do
				## JOGADOR: exige `pode_mover()` e que o destino esteja em
				## `alcance.paradas` daquele instante, e **recusa calada** no turno
				## da IA — devolve lista vazia e a unidade fica onde estava.
				## Resultado: NINGUEM ANDAVA nesta bancada, nem bicho nem heroi.
				## Quem nao comecava dentro do alcance nunca encostava, a magia
				## saia de longe e `usar_habilidade` devolvia lista vazia.
				##
				## O que isso fez com os numeros deste arquivo: medido na bancada
				## irma (`_prova_foco_ferido.gd`), o dano por turno inimigo do
				## trecho IV passou de 4,2 para 33,1 — oito vezes — e a razao
				## cura/dano caiu de x15,4 para x2,19. A "inversao" em que o jogo
				## ficava menos perigoso conforme avanca era ISTO, e nao o jogo.
				## **Todo numero deste arquivo anterior a esta data saiu de um
				## mundo em que ninguem anda.**
				##
				## O contrato de verdade e `scenes/tactics/TacticsScene.gd:2426-2442`:
				## varrer, achar a rota, e `grid.colocar` direto. A animacao e
				## enfeite; o que move a unidade e aquela linha.
				##
				## DIVIDA REGISTRADA, nao consertada: tres bancadas reimplementam
				## o laco de turno da cena, e a cena e a unica certa. Enquanto for
				## copia, havera uma quarta divergencia. A saida e a cena e as
				## bancadas chamarem a MESMA funcao, e isso mexe em arquivo que
				## nao e desta frente — entao e proposta, nao conserto.
				## Ver `TacticsAI.mover_pela_ia`: anda E tira a Muralha.
				TacticsAI.mover_pela_ia(b, u, plano.destino)
				u.moved = true
			if plano.acao == "habilidade" and plano.habilidade != null:
				b.usar_habilidade(plano.habilidade, plano.alvo)
			elif plano.acao == "atacar":
				b.atacar(plano.alvo)
		b.avancar_turno()


## ----------------------------------------------------------------------------
## A SEVERA E ALAVANCA DE PROGRESSAO OU E PAREDE? (09/10/2026)
##
## Secao ACRESCENTADA, e as linhas de cima nao mudaram: outra frente le aquelas
## tabelas e mexer nelas e mexer na regua de todo mundo.
##
## A pergunta, e ela e do balanco e nao do desgaste: a regra severa quebra o
## grupo no nivel do roteiro — HP no fim 0%, parando na luta 4,6 de 6. **Ela
## continua quebrando com o grupo dois ou tres niveis acima?**
##
## Por que isso decide a escolha do cliente: o desgaste devolve PORCENTAGEM do
## maximo e o dano do bicho e ABSOLUTO. Subir nivel aumenta o maximo e dilui o
## dano, entao em tese a severa deixa de quebrar sozinha com o progresso. Se for
## verdade, ela e **alavanca de farmar**: a parede existe e subir nivel a derruba,
## que e exatamente o que o cliente pediu. Se ela quebrar igual com o grupo mais
## forte, ela e **parede** e nao responde o pedido dele.
##
## *Alavanca de dificuldade so vira alavanca de progressao se o progresso mexer
## nela.*
##
## Os bichos NAO mudam: e o trio do trecho III, o mesmo da tabela de cima. So o
## nivel do grupo varia. E o piso de ruido vem junto, com outras cinco sementes,
## porque com cinco sementes uma luta que vira decide um decimo da media.
const SEMENTES_B := [5, 19, 29, 43, 59]


func _a_severa_contra_o_nivel() -> void:
	var severa: Dictionary = REGRAS[REGRAS.size() - 1]
	var trio: Dictionary = CENARIOS[1]
	print("")
	print("######## A SEVERA CONTRA O NIVEL DO GRUPO (trecho III, mesmo trio) ########")
	print("regra medida: %s | bichos: %s" % [severa["nome"], ", ".join(trio["bichos"])])
	print("  %-16s │ %-10s │ %-10s │ %s" % [
		"nivel do grupo", "MP no fim", "HP no fim", "aguenta as 6 lutas?"])
	for nivel: int in [13, 14, 15, 16, 17, 19]:
		var cen := {"nome": "trecho III nv %d" % nivel, "nivel": nivel,
			"bichos": trio["bichos"]}
		var r := _uma_descida(GRUPO, severa, cen)
		print("  %-16s │ %7.0f%%  │ %7.0f%%  │ %s" % [
			"%d%s" % [nivel, " (roteiro)" if nivel == 13 else " (%+d)" % (nivel - 13)],
			r["mp_no_fim"] * 100.0, r["hp_no_fim"] * 100.0, r["veredito"]])

	## O PISO DE RUIDO: mesma regra, mesmo nivel do roteiro, outras cinco
	## sementes. Semente fixa da saida identica se eu rodar duas vezes, entao
	## rodar duas vezes mediria zero sem medir nada — a variacao desta bancada e
	## ENTRE sementes. O que isto mover e o que a tabela acima precisa superar.
	var cen_ref := {"nome": "piso", "nivel": 13, "bichos": trio["bichos"]}
	var a := _uma_descida(GRUPO, severa, cen_ref)
	var b2 := _uma_descida(GRUPO, severa, cen_ref, SEMENTES_B)
	print("  ---- piso de ruido (nivel 13, outras 5 sementes) ----")
	print("  sementes A │ HP no fim %3.0f%% · para na luta %.1f" % [
		a["hp_no_fim"] * 100.0, a["lutas_ate_secar"]])
	print("  sementes B │ HP no fim %3.0f%% · para na luta %.1f" % [
		b2["hp_no_fim"] * 100.0, b2["lutas_ate_secar"]])
	print("  variacao da propria regua: HP %+.0f pp · luta %+.1f" % [
		(float(b2["hp_no_fim"]) - float(a["hp_no_fim"])) * 100.0,
		float(b2["lutas_ate_secar"]) - float(a["lutas_ate_secar"])])


## O "+2" SE MANTEM NO FIM DO JOGO, OU CRESCE? (09/10/2026)
##
## Se no trecho VII a severa exigir +5 em vez de +2, o jogo passa a pedir farm
## crescente e a alavanca muda de natureza no meio da campanha sem ninguem ter
## decidido isso — e farm exigido que cresce com o trecho e o mesmo que dizer que
## o escalonamento do bicho corre a frente do grupo.
##
## O TRIO FOI ESCOLHIDO ANTES DE RODAR, e pelo mesmo desenho do trecho III
## (tanque / magico / suporte), tudo dentro da faixa [22,24] e nenhum chefe nem
## mini-chefe. Escolher o trio depois de ver o numero seria escolher a janela
## onde eu quero acertar.
const TRIO_TARDIO := ["Bigorna_Cega", "Boca_de_Fornalha", "Geleiforme_Nutriz"]


func _a_severa_num_trecho_TARDIO() -> void:
	var severa: Dictionary = REGRAS[REGRAS.size() - 1]
	print("")
	print("######## A SEVERA NO TRECHO VII (faixa 22-24), mesma forma ########")
	print("trio: %s | regra: %s" % [", ".join(TRIO_TARDIO), severa["nome"]])
	print("  %-16s │ %-10s │ %-10s │ %s" % [
		"nivel do grupo", "MP no fim", "HP no fim", "aguenta as 6 lutas?"])
	for nivel: int in [24, 25, 26, 27, 28, 30]:
		var cen := {"nome": "trecho VII nv %d" % nivel, "nivel": nivel,
			"bichos": TRIO_TARDIO}
		var r := _uma_descida(GRUPO, severa, cen)
		print("  %-16s │ %7.0f%%  │ %7.0f%%  │ %s" % [
			"%d%s" % [nivel, " (roteiro)" if nivel == 24 else " (%+d)" % (nivel - 24)],
			r["mp_no_fim"] * 100.0, r["hp_no_fim"] * 100.0, r["veredito"]])

	var cen_ref := {"nome": "piso", "nivel": 24, "bichos": TRIO_TARDIO}
	var a := _uma_descida(GRUPO, severa, cen_ref)
	var b2 := _uma_descida(GRUPO, severa, cen_ref, SEMENTES_B)
	print("  ---- piso de ruido (nivel 24, outras 5 sementes) ----")
	print("  sementes A │ HP no fim %3.0f%% · para na luta %.1f" % [
		a["hp_no_fim"] * 100.0, a["lutas_ate_secar"]])
	print("  sementes B │ HP no fim %3.0f%% · para na luta %.1f" % [
		b2["hp_no_fim"] * 100.0, b2["lutas_ate_secar"]])
	print("  variacao da propria regua: HP %+.0f pp · luta %+.1f" % [
		(float(b2["hp_no_fim"]) - float(a["hp_no_fim"])) * 100.0,
		float(b2["lutas_ate_secar"]) - float(a["lutas_ate_secar"])])
