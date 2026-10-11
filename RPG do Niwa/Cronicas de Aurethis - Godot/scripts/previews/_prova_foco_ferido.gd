extends SceneTree

## PROVA DO FOCO COM O GRUPO JÁ FERIDO (BALANCEAMENTO, 08/10/2026).
##
## Por que este arquivo existe, e por que é um arquivo NOVO:
##
## O banco de `_prova_escalonamento.gd` só roda lutas que o grupo ganha sem
## apanhar — 0% de vitória inimiga em 810 batalhas, combate acabando com 91-97%
## da vida. Os comportamentos de IA que estou escrevendo existem para a luta em
## que SE APANHA: o foco mede alvo ferido, o item dispara abaixo de 35% de vida.
## Num grupo que termina a 91%, os três são inertes por construção — e isso é
## recorte do banco, não defeito dele.
##
## Então eu não mexo naquele banco. Os números dele são lidos por outro
## trabalho, e mexer num banco é mexer na régua de todo mundo. Este mede outra
## coisa, com as mesmas três regiões, as mesmas dez sementes e o mesmo grupo,
## variando UMA coisa: a vida com que o grupo entra.
##
##   godot --headless --path . --script res://scripts/previews/_prova_foco_ferido.gd
##
## ## O QUE ELE NÃO RESPONDE
##
## A IA joga os dois lados, igual ao outro banco: isto não é a dificuldade que
## uma pessoa sente. E a semente dá reprodutibilidade, não emparelhamento — ao
## mudar um peso, a primeira decisão muda e dali em diante as corridas divergem.
## Comparar "média de N por perna", nunca "a mesma batalha com e sem o peso".
##
## ## A RÉGUA PRINCIPAL AQUI É QUEDA, NÃO VIDA QUE SOBRA
##
## Vida que sobra satura perto de 100% e foi assim que o trecho IV já apareceu
## com "leveling morto" na taxa zero no outro banco. Concentrar fogo não serve
## para tirar vida: serve para CONVERTER dano em queda, batendo em quem já está
## perto de cair em vez de espalhar. Então a coluna que o comportamento 1 tem de
## mover é `quedas`, e a vida é secundária.

## Copiado de `_prova_escalonamento.gd` de propósito, e a cópia tem um preço:
## se o motor mudar como um plano de IA se executa, OS DOIS arquivos mudam ou os
## números deixam de ser comparáveis entre si. Está escrito aqui para quem
## encostar num deles saber do outro.
const GRUPO := ["Lu", "Bill", "Reger", "Mirim", "Kobbin"]
const SEMENTES := [11, 23, 37, 49, 61, 73, 87, 99, 103, 117]
const CENARIOS := [
	{"regiao": "porto_das_velas", "trecho": "I", "bichos": ["Larva_de_Casca", "Chapeu_Cinzento", "Sopro_de_Mofo"]},
	{"regiao": "necropole_areias", "trecho": "IV", "bichos": ["Ossada_Rasa", "Ossada_Armada", "Ossada_Coroada"]},
	{"regiao": "cidadela_cinza", "trecho": "VII", "bichos": ["Wyrm_Comum", "Espirito_Igneo", "Eco_Elite"]},
]

## As condições de entrada. A primeira é o controle — é o banco de hoje.
##
## A terceira não é número redondo inventado: é o desgaste que o jogo já tem.
## `ProgressoMundo` guarda FRAÇÃO, e com 40% sobrando a volta devolve
## 0,40 + 0,60*0,50 = 70% de vida e 0,40 + 0,60*0,25 = 55% de ânima. Ou seja,
## um grupo que já atravessou masmorra entra numa luta assim — e o banco de hoje
## nunca mediu essa entrada.
const CONDICOES := [
	{"nome": "cheio (controle)", "vida": 1.00, "anima": 1.00},
	{"nome": "meia vida", "vida": 0.50, "anima": 1.00},
	{"nome": "desgaste 40%", "vida": 0.70, "anima": 0.55},
	{"nome": "meia vida, anima curta", "vida": 0.50, "anima": 0.40},
	## A varredura que a primeira corrida obrigou: com meia vida o grupo TERMINOU
	## com MAIS vida do que entrou (63% saindo de 50%), ou seja a cura do grupo
	## rende mais que o dano do bicho e a condicao de ferido se desfaz sozinha
	## dentro da luta. Entao a pergunta deixa de ser "e com meia vida?" e passa a
	## ser "com quanta vida de entrada o grupo comeca a CAIR?".
	{"nome": "um quarto de vida", "vida": 0.25, "anima": 1.00},
	{"nome": "um decimo de vida", "vida": 0.10, "anima": 1.00},
	{"nome": "um decimo, anima curta", "vida": 0.10, "anima": 0.25},
]

var _batalhas := 0
## Liga o rastro turno a turno de UMA batalha. Existe porque duas celulas da
## regua nao fechavam com a formula e nenhuma das minhas duas suspeitas se
## sustentou na medicao: media contra extremo foi descartada (promessa 1,8 no
## alvo mais mole contra 24,4 medidos). Quando a conta nao fecha e as hipoteses
## acabam, o jeito e olhar o que aconteceu, turno por turno.
var _rastro := false


func _init() -> void:
	print("== PROVA DO FOCO COM O GRUPO FERIDO ==")
	print("PESO_FOCO na arvore: %.1f | PESO_PROVOCADO %.1f | PESO_MATAR %.1f" % [
		TacticsAI.PESO_FOCO, TacticsAI.PESO_PROVOCADO, TacticsAI.PESO_MATAR])
	print("grupo: %s | %d sementes por celula" % [", ".join(GRUPO), SEMENTES.size()])
	print("")
	_rastro = true
	print("== RASTRO DE UMA BATALHA (trecho I, semente 11, grupo cheio) ==")
	_uma_batalha(CENARIOS[0], 11, {"nome": "cheio", "vida": 1.0, "anima": 1.0}, 11)
	_rastro = false
	print("")
	for cen: Dictionary in CENARIOS:
		_um_cenario(cen)
	print("")
	print("batalhas rodadas: %d" % _batalhas)
	quit()


func _um_cenario(cen: Dictionary) -> void:
	var regiao := String(cen["regiao"])
	var faixa: Array = Escalonamento.faixa_do_grupo(regiao)
	if faixa.is_empty():
		print("  regiao %s sem faixa" % regiao)
		return
	var nivel := int(faixa[1])
	print("== TRECHO %s (%s) — grupo no roteiro, nivel %d ==" % [
		cen["trecho"], regiao, nivel])
	_fichas(cen, nivel)
	print("  %-24s │ %s" % ["entrada", "resultado"])
	var guardados := {}
	for cond: Dictionary in CONDICOES:
		var r := _rodar(cen, nivel, cond)
		guardados[cond["nome"]] = r
		print("  %-24s │ %s" % [cond["nome"], _resumo(r)])
	_razao(guardados)
	_quem_age(cen, nivel)
	_quem_entrega(cen, nivel)
	_o_basico_basta(cen, nivel)
	_piso_de_ruido(cen, nivel)
	print("")


## "QUERER FARMAR HABILIDADES" exige que o ataque basico NAO baste, e isto e a
## medida que eu proponho para esse pedido: a mesma luta, com o lado do grupo
## proibido de usar habilidade. Se a taxa de vitoria nao se mexer, a rede de
## esferas e museu — o jogador nao farma o que nao precisa.
##
## Vem de par com "estar abaixo do nivel tem de doer": as mesmas celulas sao
## rodadas no nivel do roteiro e quatro abaixo.
func _o_basico_basta(cen: Dictionary, nivel: int) -> void:
	print("  ---- o basico basta? (grupo cheio, lado do grupo com freio) ----")
	print("  %-10s %-14s │ %s" % ["nivel", "freio", "resultado"])
	for desvio: int in [0, -4]:
		var n := maxi(2, nivel + desvio)
		for freio: String in ["kit", "sem_ofensiva", "so_basico"]:
			var cond := {"nome": freio, "vida": 1.00, "anima": 1.00, "freio": freio}
			var r := _rodar(cen, n, cond)
			print("  %-10s %-14s │ %s" % ["%d (%+d)" % [n, desvio], freio, _resumo(r)])


## OS DOIS NUMEROS DA RAZAO: cura do grupo por rodada contra dano do bando por
## rodada. Se o dano for MENOR que a cura, o combate e inganhavel pelo inimigo
## por aritmetica, e nao por comportamento — nenhum peso de IA alcanca isso.
##
## Lido na condicao de MEIA VIDA e nao na cheia, de proposito: no grupo cheio a
## cura nao tem onde entrar, entao o numero medido ali diz quanto foi usado e
## nao quanto existe. Com metade da vida faltando, a cura tem folga para mostrar
## o que ela rende.
func _razao(guardados: Dictionary) -> void:
	print("  ---- o mecanismo: cura por rodada contra dano por rodada ----")
	print("  %-24s │ %-13s │ %-13s │ %s" % ["entrada", "cura/rodada",
		"dano/rodada", "razao"])
	for nome: String in ["meia vida", "um quarto de vida", "um decimo de vida"]:
		if not guardados.has(nome):
			continue
		var r: Dictionary = guardados[nome]
		var cura := float(r["cura_rodada"])
		var dano := float(r["dano_rodada"])
		var maxima := maxf(1.0, float(r["vida_maxima"]))
		var razao := cura / maxf(0.01, dano)
		print("  %-24s │ %6.1f (%4.1f%%) │ %6.1f (%4.1f%%) │ x%5.2f │ %5.1f por turno inimigo (%4.1f turnos) │ %s" % [
			nome, cura, cura / maxima * 100.0, dano, dano / maxima * 100.0, razao,
			float(r["dano_por_turno"]), float(r["turnos_inimigos"]),
			"cura ganha" if razao >= 1.0 else "dano ganha"])


## O PISO DE RUIDO desta regua, e ele nao se mede rodando duas vezes.
##
## A semente e fixa: a mesma perna rodada de novo da numero IDENTICO, o que
## mediria zero e nao mediria nada. A variacao desta bancada e entre SEMENTES.
## Entao o piso e: mesmo peso, mesma condicao, outras dez sementes. O que isso
## mover e o que um A/B precisa superar para significar alguma coisa.
const SEMENTES_B := [5, 19, 29, 43, 59, 67, 83, 97, 109, 127]


func _piso_de_ruido(cen: Dictionary, nivel: int) -> void:
	var cond := {"nome": "um decimo de vida", "vida": 0.10, "anima": 1.00}
	var a := _rodar(cen, nivel, cond)
	var antes := SEMENTES.duplicate()
	var r_b := _com_sementes(SEMENTES_B, cen, nivel, cond)
	print("  ---- piso de ruido (mesmo peso, outras 10 sementes, 10%% de vida) ----")
	print("  sementes A │ %s" % _resumo(a))
	print("  sementes B │ %s" % _resumo(r_b))
	print("  variacao da propria regua: quedas %+.2f · rodadas %+.1f · vida %+.0f pp" % [
		float(r_b["quedas"]) - float(a["quedas"]),
		float(r_b["rodadas"]) - float(a["rodadas"]),
		(float(r_b["vida"]) - float(a["vida"])) * 100.0])
	assert(antes == SEMENTES)


func _com_sementes(sementes: Array, cen: Dictionary, nivel: int, cond: Dictionary) -> Dictionary:
	var vitorias := 0.0
	var rodadas := 0.0
	var vida := 0.0
	var quedas := 0.0
	for semente: int in sementes:
		var r := _uma_batalha(cen, nivel, cond, semente)
		vitorias += 1.0 if r["vitoria"] else 0.0
		rodadas += float(r["rodadas"])
		vida += float(r["vida"])
		quedas += float(r["quedas"])
	var n := float(sementes.size())
	return {"vitorias": vitorias / n, "rodadas": rodadas / n,
		"vida": vida / n, "quedas": quedas / n}


func _resumo(r: Dictionary) -> String:
	return "vit %3.0f%% · %4.1f rodadas · vida %3.0f%% · quedas %.2f de %d" % [
		r["vitorias"] * 100.0, r["rodadas"], r["vida"] * 100.0,
		r["quedas"], GRUPO.size()]


func _rodar(cen: Dictionary, nivel: int, cond: Dictionary) -> Dictionary:
	var vitorias := 0.0
	var rodadas := 0.0
	var vida := 0.0
	var quedas := 0.0
	var dano := 0.0
	var cura := 0.0
	var maxima := 0.0
	var por_turno := 0.0
	var turnos := 0.0
	for semente: int in SEMENTES:
		var r := _uma_batalha(cen, nivel, cond, semente)
		vitorias += 1.0 if r["vitoria"] else 0.0
		rodadas += float(r["rodadas"])
		vida += float(r["vida"])
		quedas += float(r["quedas"])
		dano += float(r["dano_rodada"])
		cura += float(r["cura_rodada"])
		maxima += float(r["vida_maxima"])
		por_turno += float(r["dano_por_turno"])
		turnos += float(r["turnos_inimigos"])
	var n := float(SEMENTES.size())
	return {"vitorias": vitorias / n, "rodadas": rodadas / n,
		"vida": vida / n, "quedas": quedas / n,
		"dano_rodada": dano / n, "cura_rodada": cura / n,
		"vida_maxima": maxima / n,
		"dano_por_turno": por_turno / n, "turnos_inimigos": turnos / n}


func _uma_batalha(cen: Dictionary, nivel: int, cond: Dictionary, semente: int) -> Dictionary:
	## O FREIO DE KIT, e ele vive no banco e nao na IA.
	##
	## "kit" e o jogo de hoje. "sem_ofensiva" proibe habilidade de ataque do lado
	## do grupo e deixa a cura. "so_basico" proibe todas. A troca e feita DEPOIS
	## que a IA decidiu, interceptando o plano — nao existe bandeira de restricao
	## no motor e eu nao vou inventar uma para medir.
	##
	## O PRECO DISSO, declarado: a perna restrita e um PISO e nao o retrato de um
	## jogador que so bate. A IA escolheu o destino contando com o feitico, e com
	## cura proibida o turno dela as vezes vira so andar. Serve para uma coisa so:
	## se o grupo AINDA ganha 100% restrito, "o basico nao basta" esta morto
	## apesar do piso. Se ele passa a perder, a ressalva volta a pesar.
	var freio := String(cond.get("freio", "kit"))
	_batalhas += 1
	var b := TacticsBattle.new(semente)
	var aliados: Array[TacticalUnit] = []
	for quem: String in GRUPO:
		var u := UnitFactory.do_personagem(quem, nivel)
		## A vida entra DEPOIS da ficha montada, porque é estado de entrada e
		## não atributo: mexer no nível para "simular ferido" mediria outro jogo.
		## O piso de 1 é para ninguém entrar morto num cenário de ferido.
		u.hp = maxf(1.0, u.max_hp * float(cond["vida"]))
		u.mp = u.max_mp * float(cond["anima"])
		aliados.append(u)
	var inimigos: Array[TacticalUnit] = []
	for id: String in cen["bichos"]:
		var ed := load("res://data/enemies/%s.tres" % id) as EnemyData
		if ed == null:
			continue
		inimigos.append(UnitFactory.do_inimigo(ed))
	b.iniciar("vaelthar", aliados, inimigos)

	## A CONTABILIDADE DO MECANISMO, e ela e medida em jogo e nao por formula.
	##
	## Eu poderia somar `poder * mat` da cura e o dano esperado do bando, mas isso
	## duplicaria conta que vive em `TacticalCombat` — arquivo que nao e meu e que
	## esta mudando. Entao a medida e a diferenca de vida do grupo a cada turno,
	## do jeito que o motor de fato resolveu: o que desceu e dano, o que subiu e
	## cura. Pega item, magia, area e veneno sem eu saber de nenhum deles.
	var dano := 0.0
	var cura := 0.0
	## Turnos em que um INIMIGO de fato agiu. Sem este contador, `dano/rodada`
	## mede dano ENTREGUE e nao capacidade: bando que morre na segunda rodada
	## deixa as outras vazias e a media despenca sem a ficha ter nada de errado.
	## Era a minha propria hipotese a descartar antes das quatro do Diretor.
	var turnos_inimigos := 0.0
	## Dano ATRIBUIDO, bicho por bicho. Da para atribuir porque a diferenca de
	## vida e medida em volta do turno de UMA unidade: quem estava agindo e quem
	## entregou. E a rodada em que cada bicho caiu, que e a outra metade da
	## pergunta — ficha que bate forte e morre na rodada 1 nao bate em nada.
	var por_bicho := {}
	var caiu_na_rodada := {}
	## Quantas vezes cada bicho AGIU. Separa as duas causas possiveis de um dano
	## zero, que pedem consertos opostos: bater por nada (numero) ou nunca chegar
	## a bater (alcance, mapa, andar). Sem isto, "atk 44 entregou 0,0" nao diz
	## qual dos dois e, e eu ia propor conserto para o que nao esta quebrado.
	var acoes := {}
	var tipos := {}
	var agiram := {}
	var paradas := {}
	var vazias := {}
	var usos := {}
	var recusas := {}
	var nao_andou := {}
	var sem_rota := {}
	var porta := {}
	var limite := 400
	while b.fase != TacticsBattle.Fase.FIM and limite > 0:
		limite -= 1
		var antes := _vida_total(b)
		var agiu_agora := false
		var o_que_usou := ""
		var u := b.atual
		if u == null or not u.is_alive():
			b.avancar_turno()
			var vazio := _vida_total(b) - antes
			if vazio < 0.0:
				dano += -vazio
			else:
				cura += vazio
			continue
		## A TAXA DA PORTA do `PESO_AGLOMERAR`: quantas decisoes de bicho acontecem
		## com area pronta do outro lado. Sem ela, um A/B de zero nao distingue
		## "o peso e pequeno" de "a porta nunca abriu" — dois zeros diferentes.
		if not u.is_ally:
			porta["decisoes"] = int(porta.get("decisoes", 0)) + 1
			if TacticsAI._o_outro_lado_tem_area(b, u):
				porta["abertas"] = int(porta.get("abertas", 0)) + 1
		var plano := TacticsAI.decidir(b, u)
		if _rastro and plano != null:
			print("      r%-2d %-18s %-11s %s" % [b.rodada, u.unit_name,
				String(plano.acao),
				plano.habilidade.nome if plano.habilidade != null else ""])
		if plano != null:
			if plano.destino != u.cell:
				## COMO A CENA FAZ, e nao como o jogador faz.
				##
				## Eu chamava `b.mover_para(plano.destino)` aqui, e ela e a via do
				## JOGADOR: exige `pode_mover()` e que o destino esteja em
				## `alcance.paradas` daquele instante, e **recusa** no turno da
				## IA. Resultado: ninguem andava, nem bicho nem heroi. Quem nao
				## comecava no alcance nunca encostava, a magia saia de longe e o
				## motor devolvia lista de golpes vazia — e eu medi isso como
				## "o bicho e inofensivo" e como "dois herois nao agem".
				##
				## `scenes/tactics/TacticsScene.gd:2426-2442` faz outra coisa:
				## varre, acha a rota e **`grid.colocar(u, destino)`** direto. A
				## animacao e enfeite; o que move a unidade e aquela linha. Copio
				## o contrato dela, que e o do jogo.
				## Ver `TacticsAI.mover_pela_ia`: anda E tira a Muralha. A
				## contagem de rota falha continua aqui, porque ela e desta
				## bancada — o helper devolve rota vazia quando nao havia caminho.
				if TacticsAI.mover_pela_ia(b, u, plano.destino).is_empty():
					sem_rota[u.unit_name] = int(sem_rota.get(u.unit_name, 0)) + 1
				u.moved = true
			var acao := String(plano.acao)
			var hab: TacticalSkill = plano.habilidade
			## Conta o turno de TODO MUNDO, nao so do bicho. O rastro mostrou
			## Kobbin e Bill em `aguardar` a batalha inteira, e se dois dos cinco
			## nunca agem, a medida "kit contra so basico" nao esta medindo o kit
			## — esta medindo uma IA que nao joga. Numero que eu levei adiante
			## precisa de conferencia antes de virar decisao.
			if acao == "atacar" or (acao == "habilidade" and hab != null):
				agiu_agora = true
				o_que_usou = hab.nome if hab != null else "golpe basico"
				agiram[u.unit_name] = int(agiram.get(u.unit_name, 0)) + 1
			else:
				paradas[u.unit_name] = int(paradas.get(u.unit_name, 0)) + 1
			if u.is_ally and freio != "kit" and acao == "habilidade" and hab != null:
				var apoio := hab.eh_apoio()
				var proibida := freio == "so_basico" or (freio == "sem_ofensiva" and not apoio)
				if proibida:
					## Habilidade de ataque mira o outro time, entao o alvo serve
					## para o golpe basico. Cura mira o proprio: nao da para virar
					## golpe, e o turno fica so com o andar.
					acao = "aguardar" if apoio else "atacar"
			if acao == "habilidade" and hab != null:
				## O RETORNO, e nao so a chamada. A leitura da IA diz que
				## habilidade que nao pega ninguem tem nota ZERO e e recusada
				## (`if nota_s > 0.0`), e o centro da area e o proprio alvo, que
				## ja esta no alcance — logo a nota nunca e zero e o lancamento
				## vazio NAO esta vindo da pontuacao. Entao a pergunta vira: a
				## chamada esta sendo RECUSADA pelo motor? `usar_habilidade`
				## devolve lista de golpes; lista vazia e recusa.
				var golpes: Array = b.usar_habilidade(hab, plano.alvo)
				if not u.is_ally:
					if golpes.is_empty():
						recusas["%s · %s" % [u.unit_name, o_que_usou]] = int(
							recusas.get("%s · %s" % [u.unit_name, o_que_usou], 0)) + 1
					if u.cell != plano.destino:
						nao_andou[u.unit_name] = int(nao_andou.get(u.unit_name, 0)) + 1
				if not u.is_ally:
					turnos_inimigos += 1.0
					acoes[u.unit_name] = int(acoes.get(u.unit_name, 0)) + 1
					## Habilidade de APOIO do bando nao e tentativa de dano: e
					## turno gasto no proprio time. Sem separar, "agiu e entregou
					## zero" confunde quem bate e nao fura com quem nem bate.
					var chave := "%s|%s" % [u.unit_name,
						"apoio" if hab.eh_apoio() else "habil"]
					tipos[chave] = int(tipos.get(chave, 0)) + 1
			elif acao == "atacar":
				b.atacar(plano.alvo)
				if not u.is_ally:
					turnos_inimigos += 1.0
					acoes[u.unit_name] = int(acoes.get(u.unit_name, 0)) + 1
					var chave_b := "%s|basico" % u.unit_name
					tipos[chave_b] = int(tipos.get(chave_b, 0)) + 1
		b.avancar_turno()
		var delta := _vida_total(b) - antes
		if _rastro and not is_zero_approx(delta):
			print("         vida do grupo %+.1f" % delta)
		## ACAO VAZIA: o bicho agiu e a vida do grupo nao mexeu nada. Para golpe
		## de alvo unico isso so pode ser ERRO, porque o piso de dano e 1 — e e
		## assim que eu meco a taxa de acerto sem instrumentar o motor.
		if not u.is_ally and agiu_agora:
			## A chave carrega a HABILIDADE, porque e ela que separa as tres
			## causas de delta zero, e as tres pedem conserto diferente:
			##   habilidade que da zero SEMPRE -> ela nao faz dano (condicao)
			##   habilidade que da zero AS VEZES -> erro de acerto ou area vazia
			## Sem separar por habilidade, uma taxa de erro inventada come o
			## `Zumbido`, que nunca teve dano para errar.
			var k := "%s · %s" % [u.unit_name, o_que_usou]
			usos[k] = int(usos.get(k, 0)) + 1
			if is_zero_approx(delta):
				vazias[k] = int(vazias.get(k, 0)) + 1
			## Por RODADA tambem, porque `Estouro Arcano` e magia e magia nao
			## erra: 90% vazio no trecho IV e 0% no VII nao pode ser acerto nem
			## ficha. Se as vazias se concentrarem nas primeiras rodadas, a causa
			## e distancia — area lancada em chao vazio enquanto os lados ainda
			## nao se encontraram.
			var kr := "r%d" % mini(int(b.rodada), 6)
			usos[kr] = int(usos.get(kr, 0)) + 1
			if is_zero_approx(delta):
				vazias[kr] = int(vazias.get(kr, 0)) + 1
		if delta < 0.0:
			dano += -delta
			if not u.is_ally:
				por_bicho[u.unit_name] = float(por_bicho.get(u.unit_name, 0.0)) + -delta
		else:
			cura += delta
		for e: TacticalUnit in b.inimigos:
			if not e.is_alive() and not caiu_na_rodada.has(e.unit_name):
				caiu_na_rodada[e.unit_name] = b.rodada

	var vivos := 0
	var soma := 0.0
	for u: TacticalUnit in b.aliados:
		if u.is_alive():
			vivos += 1
			soma += u.hp / u.max_hp
	var inimigo_vivo := false
	for u: TacticalUnit in b.inimigos:
		inimigo_vivo = inimigo_vivo or u.is_alive()
	return {
		"vitoria": not inimigo_vivo and vivos > 0,
		"rodadas": b.rodada,
		"vida": soma / float(maxi(1, b.aliados.size())),
		"quedas": float(b.aliados.size() - vivos),
		"dano_rodada": dano / maxf(1.0, float(b.rodada)),
		"cura_rodada": cura / maxf(1.0, float(b.rodada)),
		"vida_maxima": _vida_maxima(b),
		"dano_por_turno": dano / maxf(1.0, turnos_inimigos),
		"turnos_inimigos": turnos_inimigos,
		"por_bicho": por_bicho,
		"caiu": caiu_na_rodada,
		"acoes": acoes,
		"tipos": tipos,
		"vazias": vazias,
		"usos": usos,
		"recusas": recusas,
		"nao_andou": nao_andou,
		"sem_rota": sem_rota,
		"porta": porta,
		"agiram": agiram,
		"paradas": paradas,
	}


func _vida_total(b: TacticsBattle) -> float:
	var t := 0.0
	for u: TacticalUnit in b.aliados:
		t += maxf(0.0, u.hp)
	return t


func _vida_maxima(b: TacticsBattle) -> float:
	var t := 0.0
	for u: TacticalUnit in b.aliados:
		t += u.max_hp
	return t


## A FICHA CRUA DOS DOIS LADOS, para separar "a ficha bate pouco" de "o bando
## morreu antes de bater". Sem esta tabela, qualquer explicacao do dano baixo e
## narrativa: o `.tres` guarda atributo ABSOLUTO e o nivel do bicho e so rotulo.
func _fichas(cen: Dictionary, nivel: int) -> void:
	var soma_def := 0.0
	var soma_mdf := 0.0
	var soma_hp := 0.0
	for quem: String in GRUPO:
		var u := UnitFactory.do_personagem(quem, nivel)
		soma_def += u.def
		soma_mdf += u.mdf
		soma_hp += u.max_hp
	var n := float(GRUPO.size())
	print("  grupo nv %d: def media %.1f · mdf media %.1f · vida total %.0f" % [
		nivel, soma_def / n, soma_mdf / n, soma_hp])
	## A DEFESA HEROI POR HEROI, porque a media foi o meu erro: duas celulas da
	## regua nao fechavam com a formula e o suspeito e este — eu prometia contra
	## a media e o jogo escolhe UM alvo. Magia procura a menor mdf; e o Kobbin
	## com Muralha vale def x1,40 enquanto nao andar, o que leva o golpe fisico
	## ao piso de dano. Media onde o jogo usa extremo e janela escolhida errada.
	var linha := ""
	for quem: String in GRUPO:
		var u := UnitFactory.do_personagem(quem, nivel)
		linha += "%s def %.0f/mdf %.0f  " % [quem, u.def, u.mdf]
	print("    %s" % linha)
	for id: String in cen["bichos"]:
		var ed := load("res://data/enemies/%s.tres" % id) as EnemyData
		if ed == null:
			continue
		print("    %-22s nv %-3d atk %5.1f · mat %5.1f · vida %6.1f · agi %4.1f · %s" % [
			ed.enemy_name, ed.level, ed.atk, ed.mat, ed.mhp, ed.agi, ed.papel])
		## A HABILIDADE QUE ELE DE FATO USA, e o que ela promete.
		##
		## Isto existe porque a tabela acima e a medida discordaram: `atk 50`
		## contra `def 44,8` promete 23 por golpe e o bicho entregou 2,4. E os
		## contadores mostraram por que: ele nao da o golpe basico quase nunca.
		## Entao o que importa nao e o `atk` dele, e o que a habilidade promete.
		var hab := Bestiario.habilidade_de(ed)
		if hab == null:
			print("      sem habilidade")
			continue
		## A conta e feita AQUI e a mao, com o nucleo da formula do motor
		## (`ofensa * poder - defesa * PESO_DEFESA`, TacticalCombat:190), e nao
		## chamando `dano_esperado`: a primeira versao disto chamou a funcao com
		## grid nulo, ela quebrou em `grid.altura` e AINDA IMPRIMIU numero. Erro
		## que grita e imprime e pior que erro que para, porque o numero parece
		## medida. Sem altura, costas e critico — e esses so aumentam.
		var magica := hab.tipo != "fisico"
		var ofensa: float = ed.mat if magica else ed.atk
		var defesa := 0.0
		for quem: String in GRUPO:
			var a2 := UnitFactory.do_personagem(quem, nivel)
			defesa += a2.mdf if magica else a2.def
		defesa /= float(GRUPO.size())
		var promete := maxf(1.0, ofensa * hab.poder - defesa * TacticalCombat.PESO_DEFESA)
		var basico := maxf(1.0, ed.atk * 1.0 - defesa * TacticalCombat.PESO_DEFESA)
		## Contra o MELHOR e o PIOR alvo, e nao contra a media.
		var melhor := 0.0
		var pior := 9e9
		for quem: String in GRUPO:
			var a3 := UnitFactory.do_personagem(quem, nivel)
			var d: float = a3.mdf if magica else a3.def
			melhor = maxf(melhor, maxf(1.0, ofensa * hab.poder - d * TacticalCombat.PESO_DEFESA))
			pior = minf(pior, maxf(1.0, ofensa * hab.poder - d * TacticalCombat.PESO_DEFESA))
		print("      usa '%s' (%s, poder %.2f, forma %s tam %d, alcance %s) → le %s %.0f" % [
			hab.nome, hab.tipo, hab.poder,
			str(hab.forma) if "forma" in hab else "?",
			int(hab.tamanho) if "tamanho" in hab else -1,
			str(hab.alcance_max) if "alcance_max" in hab else "?",
			"mat" if magica else "atk", ofensa])
		print("        promete: media %.1f │ no alvo mais mole %.1f │ no mais duro %.1f │ (golpe basico pela media %.1f)" % [
			promete, melhor, pior, basico])


## QUEM DO BANDO ENTREGA O DANO, e em que rodada cada um cai.
##
## A ficha crua dizia que a Necropole bate MAIS que o Porto (atk 50 contra def
## 44,8, mat 92 contra mdf 57,6) e o medido disse o contrario, 4,2 contra 28,1
## por turno inimigo. Quando a ficha e a medida discordam, nenhuma explicacao
## vale sem saber QUAL bicho entregou e por quanto tempo ele viveu.
func _quem_entrega(cen: Dictionary, nivel: int) -> void:
	var cond := {"nome": "cheio", "vida": 1.00, "anima": 1.00}
	var soma := {}
	var caiu := {}
	var vivo_ate_o_fim := {}
	var agiu := {}
	var tipos := {}
	var vazias := {}
	var usos := {}
	var recusas := {}
	var nao_andou := {}
	var sem_rota := {}
	var porta := {}
	for semente: int in SEMENTES:
		var r := _uma_batalha(cen, nivel, cond, semente)
		for nome: String in r["por_bicho"]:
			soma[nome] = float(soma.get(nome, 0.0)) + float(r["por_bicho"][nome])
		for nome: String in r["caiu"]:
			caiu[nome] = float(caiu.get(nome, 0.0)) + float(r["caiu"][nome])
			vivo_ate_o_fim[nome] = int(vivo_ate_o_fim.get(nome, 0)) + 1
		for nome: String in r["acoes"]:
			agiu[nome] = float(agiu.get(nome, 0.0)) + float(r["acoes"][nome])
		for chave: String in r["vazias"]:
			vazias[chave] = float(vazias.get(chave, 0.0)) + float(r["vazias"][chave])
		for chave: String in r["usos"]:
			usos[chave] = float(usos.get(chave, 0.0)) + float(r["usos"][chave])
		for chave: String in r["recusas"]:
			recusas[chave] = float(recusas.get(chave, 0.0)) + float(r["recusas"][chave])
		for chave: String in r["nao_andou"]:
			nao_andou[chave] = float(nao_andou.get(chave, 0.0)) + float(r["nao_andou"][chave])
		for chave: String in r["sem_rota"]:
			sem_rota[chave] = float(sem_rota.get(chave, 0.0)) + float(r["sem_rota"][chave])
		for chave: String in r["porta"]:
			porta[chave] = float(porta.get(chave, 0.0)) + float(r["porta"][chave])
		for chave: String in r["tipos"]:
			tipos[chave] = float(tipos.get(chave, 0.0)) + float(r["tipos"][chave])
	var n := float(SEMENTES.size())
	print("  ---- quem entrega o dano (grupo cheio, media de %d batalhas) ----" % SEMENTES.size())
	for id: String in cen["bichos"]:
		var ed := load("res://data/enemies/%s.tres" % id) as EnemyData
		if ed == null:
			continue
		var nome := ed.enemy_name
		var vezes := int(vivo_ate_o_fim.get(nome, 0))
		var rodada_media := 0.0 if vezes == 0 else float(caiu.get(nome, 0.0)) / float(vezes)
		var vezes_agiu := float(agiu.get(nome, 0.0)) / n
		var entregue := float(soma.get(nome, 0.0)) / n
		print("    %-22s dano %7.1f em %4.1f acoes (%5.1f por acao) │ basico %4.1f · habil %4.1f · apoio %4.1f │ caiu na rodada %s" % [
			nome, entregue, vezes_agiu,
			entregue / maxf(0.01, vezes_agiu),
			float(tipos.get("%s|basico" % nome, 0.0)) / n,
			float(tipos.get("%s|habil" % nome, 0.0)) / n,
			float(tipos.get("%s|apoio" % nome, 0.0)) / n,
			"%.1f (em %d de %d)" % [rodada_media, vezes, SEMENTES.size()] if vezes > 0
				else "nao caiu"])
		soma.erase(nome)
	## GUARDA CONTRA ZERO CALADO: se a chave do nome nao for a mesma dos dois
	## lados, a tabela acima sai inteira com 0,0 e parece um achado. O que sobrou
	## aqui e dano que eu medi e nao consegui atribuir a nenhum bicho da lista.
	if not soma.is_empty():
		print("    !! dano nao atribuido, nome que nao casou: %s" % str(soma))
	print("    ---- recusa do motor (lista de golpes vazia) e plano que nao andou ----")
	print("      recusas: %s" % ("nenhuma" if recusas.is_empty() else str(recusas)))
	print("      nao chegou ao destino: %s" % ("nunca" if nao_andou.is_empty() else str(nao_andou)))
	print("      plano sem rota: %s" % ("nenhum" if sem_rota.is_empty() else str(sem_rota)))
	var dec := float(porta.get("decisoes", 0.0))
	print("      porta do PESO_AGLOMERAR: %.0f de %.0f decisoes de bicho com area pronta do outro lado (%.0f%%)" % [
		float(porta.get("abertas", 0.0)), dec,
		float(porta.get("abertas", 0.0)) / maxf(1.0, dec) * 100.0])
	print("    ---- cada habilidade: usos e quantos nao mexeram em vida ----")
	for k: String in usos:
		var u_total := float(usos[k])
		var v := float(vazias.get(k, 0.0))
		print("      %-42s %4.0f usos · %4.0f sem dano (%3.0f%%) %s" % [
			k, u_total, v, v / maxf(1.0, u_total) * 100.0,
			"← nunca faz dano" if is_equal_approx(v, u_total)
				else ("← erra ou pega ninguem" if v > 0.0 else "")])


## QUEM DO GRUPO AGE, e quem fica parado a luta inteira.
func _quem_age(cen: Dictionary, nivel: int) -> void:
	var cond := {"nome": "cheio", "vida": 1.00, "anima": 1.00}
	var ag := {}
	var pa := {}
	for semente: int in SEMENTES:
		var r := _uma_batalha(cen, nivel, cond, semente)
		for nome: String in r["agiram"]:
			ag[nome] = float(ag.get(nome, 0.0)) + float(r["agiram"][nome])
		for nome: String in r["paradas"]:
			pa[nome] = float(pa.get(nome, 0.0)) + float(r["paradas"][nome])
	var n := float(SEMENTES.size())
	print("  ---- quem do grupo age (media por batalha) ----")
	var linha := ""
	for quem: String in GRUPO:
		linha += "%s %.1f agiu / %.1f parado   " % [quem,
			float(ag.get(quem, 0.0)) / n, float(pa.get(quem, 0.0)) / n]
	print("    %s" % linha)
