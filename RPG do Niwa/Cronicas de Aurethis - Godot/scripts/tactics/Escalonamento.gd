class_name Escalonamento
extends RefCounted

## Quanto vale cada região, e por que o inimigo NÃO copia o nível do jogador.
##
## Cliente, 22/09/2026, aprovando a proposta:
##
## > O inimigo escala pela progressão **esperada**, nunca por uma cópia do nível
## > do jogador. Quem upou acima do esperado tem de sentir que está mais forte.
##
## Em uma linha de código é a diferença entre `nivel_do_bicho = f(regiao)` e
## `nivel_do_bicho = party.nivel + k`. A segunda forma apaga a recompensa de
## jogar bem: cem batalhas depois o jogador encontra exatamente os mesmos
## inimigos, com números maiores. A primeira deixa a região ser um LUGAR —
## entrar cedo dói, voltar depois é passeio, e o passeio é o prêmio.
##
## O mundo é ABERTO (decisão do cliente na mesma rodada): nada trava rota por
## nível. O jogador pode entrar cedo numa região e apanhar, e isso é uma escolha
## dele, não um bug.
##
## ## Como ler a tabela
##
##   trecho — em que altura da campanha aquela região fica (I a VII).
##   grupo  — o nível ESPERADO do grupo ao chegar ali.
##   bichos — o nível dos inimigos comuns daquela região.
##
## Os bichos ficam de um a três níveis ABAIXO do topo esperado do grupo, e isso
## é regra cobrada por teste (`MARGEM_ABAIXO_DO_TOPO`): quem seguiu o roteiro
## ganha as batalhas comuns com folga e apanha do chefe. É o chefe que cobra o
## nível cheio.
##
## ## O que esta tabela ainda NÃO faz
##
## Ela não move bicho nenhum: a colocação de inimigos nos lugares vive em
## `Vilas.VILAS[...]["bichos"]`, da frente das masmorras e das vilas. Quem quiser
## conferir uma masmorra contra a faixa chama `fora_da_faixa`, que devolve os
## que destoam. Ligar as duas coisas é o passo seguinte, e é dela.

const TRECHOS := ["I — Costa", "II — Enseada", "III — Raízes", "IV — Areias",
	"V — Bronze", "VI — Geleira", "VII — Fim"]

## Quantos níveis abaixo do TOPO esperado do grupo o bicho comum fica.
const MARGEM_ABAIXO_DO_TOPO := [1, 3]

const POR_REGIAO := {
	## Trecho I — a costa por onde a campanha começa.
	"porto_das_velas": {"trecho": 0, "grupo": [8, 11], "bichos": [5, 9]},
	"campina_do_sol": {"trecho": 0, "grupo": [8, 11], "bichos": [5, 9]},

	## Trecho II — a enseada e o que a maré afogou.
	"aguas_claras": {"trecho": 1, "grupo": [11, 14], "bichos": [9, 13]},
	"observatorio_mares": {"trecho": 1, "grupo": [11, 14], "bichos": [9, 13]},

	## Trecho III — as raízes, o pomar e o castelo verde.
	"pomar_alto": {"trecho": 2, "grupo": [13, 16], "bichos": [12, 15]},
	"santuario_raizes": {"trecho": 2, "grupo": [13, 16], "bichos": [12, 15]},
	"vigilia_verde": {"trecho": 2, "grupo": [13, 16], "bichos": [12, 15]},

	## Trecho IV — as areias.
	"oasis_tamara": {"trecho": 3, "grupo": [16, 19], "bichos": [15, 18]},
	"pedra_clara": {"trecho": 3, "grupo": [16, 19], "bichos": [15, 18]},
	"passo_caravanas": {"trecho": 3, "grupo": [16, 19], "bichos": [15, 18]},
	"necropole_areias": {"trecho": 3, "grupo": [16, 19], "bichos": [15, 18]},

	## Trecho V — o bronze.
	"sol_de_bronze": {"trecho": 4, "grupo": [18, 21], "bichos": [17, 20]},
	"terracos_nascente": {"trecho": 4, "grupo": [18, 21], "bichos": [17, 20]},
	"enxofre_baixo": {"trecho": 4, "grupo": [18, 21], "bichos": [17, 20]},
	"sentinela_rubra": {"trecho": 4, "grupo": [18, 21], "bichos": [17, 20]},

	## Trecho VI — o norte de gelo.
	"porto_aurora": {"trecho": 5, "grupo": [20, 23], "bichos": [19, 22]},
	"pinho_branco": {"trecho": 5, "grupo": [20, 23], "bichos": [19, 22]},
	"aguas_bruma": {"trecho": 5, "grupo": [20, 23], "bichos": [19, 22]},
	"veio_de_ferro": {"trecho": 5, "grupo": [20, 23], "bichos": [19, 22]},
	"terracos_cinza": {"trecho": 5, "grupo": [20, 23], "bichos": [19, 22]},

	## Trecho VII — o fim, que o cliente ainda vai fechar.
	"mosteiro_aurora": {"trecho": 6, "grupo": [22, 25], "bichos": [22, 24]},
	## A FAIXA DE BICHO DESTAS DUAS COMECA EM 20, e nao em 22 (cliente,
	## 11/11/2026). As outras tres do trecho VII continuam em [22, 24].
	##
	## Porque: os quatro Ancestrais colocados aqui e na Cidadela sao de nivel
	## 20, e eram a UNICA falha da marca - "nenhum bicho fora da faixa nas 88
	## colocacoes". A cliente escolheu baixar a faixa em vez de trocar os
	## bichos, e a razao e medida: **subir o nivel deles nao mudaria nada**. A
	## rampa de ofensa SATURA em 16, e vida, def, mdf, agi e sorte nunca foram
	## governadas pelo `level`. Levar os quatro de 20 para 22 seria conserto de
	## rotulo - o bicho ficaria identico em campo e a cobranca ficaria verde.
	##
	## O QUE ISSO CUSTA, e esta escrito para ninguem descobrir depois: as duas
	## masmorras passam a aceitar bicho dois niveis mais fraco do que estava
	## declarado. Como a ofensa ja satura, a luta nao muda; o que muda e a
	## PROMESSA. A faixa do GRUPO continua [22, 25] - quem desce ali continua a
	## ser esperado no nivel 22.
	"forja_geleira": {"trecho": 6, "grupo": [22, 25], "bichos": [20, 24]},
	"lago_de_vidro": {"trecho": 6, "grupo": [22, 25], "bichos": [22, 24]},
	"bastiao_fornalhas": {"trecho": 6, "grupo": [22, 25], "bichos": [22, 24]},
	## Mesma decisao de 11/11 que a `forja_geleira`, pelo mesmo motivo: dois
	## dos quatro Ancestrais de nivel 20 estao aqui.
	"cidadela_cinza": {"trecho": 6, "grupo": [22, 25], "bichos": [20, 24]},
}


static func tem(regiao: String) -> bool:
	return POR_REGIAO.has(regiao)


static func trecho_de(regiao: String) -> int:
	return int((POR_REGIAO.get(regiao, {}) as Dictionary).get("trecho", -1))


static func nome_do_trecho(regiao: String) -> String:
	var i := trecho_de(regiao)
	return String(TRECHOS[i]) if i >= 0 and i < TRECHOS.size() else ""


## [mínimo, máximo] do nível esperado do GRUPO nesta região.
static func faixa_do_grupo(regiao: String) -> Array:
	return (POR_REGIAO.get(regiao, {}) as Dictionary).get("grupo", [])


## [mínimo, máximo] do nível dos BICHOS comuns desta região.
static func faixa_dos_bichos(regiao: String) -> Array:
	return (POR_REGIAO.get(regiao, {}) as Dictionary).get("bichos", [])


## Este bicho cabe na faixa desta região?
##
## Chefe e mini-chefe têm o direito de passar do TETO — eles são o teto do
## trecho. **Só do teto.** Até 27/10/2026 esta função os isentava de QUALQUER
## nível, e a diferença entre o que ela dizia e o que ela fazia desligou a
## régua inteira sem ninguém notar:
##
##   · `fora_da_faixa()` devolvia ZERO para as 25 regiões — mundo limpo;
##   · censo das colocações: 50 MEDIDAS pela faixa, 11 ISENTAS por papel;
##   · **10 das 11 isentas reprovariam se medidas**. 91% da população isenta
##     estava fora da faixa, e isso não é tolerância: é a régua desligada com
##     outro nome.
##
## Quatro delas estavam ABAIXO do piso, que é o caso que nenhuma leitura da
## intenção quer: `cidadela_cinza/Colosso_Comum` nível **5** contra faixa
## [22,24], mais Ancestrais de 20 em regiões de 22. **Mini-chefe mais fraco que
## o bicho comum da região não é mini-chefe.**
##
## O conserto não escolhe número novo: ele faz o CÓDIGO dizer o que o
## COMENTÁRIO já dizia. Teto é para cima.
static func cabe(ed: EnemyData, regiao: String) -> bool:
	if ed == null or not tem(regiao):
		return true
	var f := faixa_dos_bichos(regiao)
	if f.size() < 2:
		return true
	## SÓ PARA CIMA: acima do teto é direito do papel; abaixo do piso é defeito
	## de colocação, e vale para todo mundo.
	if ed.level < int(f[0]):
		return false
	if Bestiario.papel_de(ed) in [Bestiario.CHEFE, Bestiario.MINI_CHEFE]:
		return true
	return ed.level <= int(f[1])


## QUEM ENTRA EM CAMPO neste encontro, pelos ids, sem repetir.
##
## A chave que vale é `grupo`: é dela que `VilaCena._comecar_encontro` monta a
## batalha. `bicho` é só o boneco que anda pela masmorra e puxa a briga — até
## 06/10/2026 a régua de faixa media esse boneco e mais nada, e os escoltas
## entravam em campo sem nunca terem passado por medida nenhuma.
##
## Existe separada e pública de propósito: enquanto a conta viver dentro do
## relatório, a única maneira de cobrá-la é ter colocação errada no mundo para
## ela achar. Quando a frente das masmorras consertar as colocações, essa
## cobrança passaria a comparar zero com zero e a régua poderia voltar a ler só
## o líder sem ninguém perceber. Aqui ela é cobrável com o mundo limpo.
static func lista_de_combate(encontro: Dictionary) -> Array[String]:
	var saida: Array[String] = []
	var lista: Array = encontro.get("grupo", [])
	if lista.is_empty():
		lista = [String(encontro.get("bicho", ""))]
	for nome: Variant in lista:
		var id := String(nome)
		## Dois bichos iguais no mesmo encontro são uma colocação só: é a mesma
		## ficha no mesmo lugar, e é ficha e lugar que se conserta.
		if id != "" and not saida.has(id):
			saida.append(id)
	return saida


## Os bichos COLOCADOS num lugar que destoam da faixa da região dele. Devolve
## uma lista escrita, pronta para relatório — é a ferramenta que a frente das
## masmorras usa para acertar as colocações, e é por isso que ela devolve texto
## e não um booleano.
static func fora_da_faixa(lugar: String) -> Array[String]:
	var saida: Array[String] = []
	var d: Dictionary = Vilas.obter(lugar)
	if d.is_empty():
		return saida
	var regiao := String(d.get("regiao", ""))
	if not tem(regiao):
		return saida
	for b: Variant in d.get("bichos", []):
		var e := b as Dictionary
		var lider := String(e.get("bicho", ""))
		## A LISTA DE COMBATE, e não o líder.
		##
		## Até 06/10/2026 isto lia só a chave `bicho` — um id por encontro. Mas
		## quem nasce no campo sai da chave `grupo`: é ela que
		## `VilaCena._comecar_encontro` passa adiante, com até quatro bichos. A
		## régua media o primeiro e os escoltas não passavam por nada.
		##
		## Media 15 colocações num mundo que tem 41. As 26 invisíveis não eram
		## relatório incompleto: o balanço do trecho foi decidido sobre elas.
		## Uma linha por par (encontro, bicho): o mesmo bicho em dois encontros
		## são duas, porque são duas COLOCAÇÕES, e colocação é o que a frente das
		## masmorras conserta.
		for id: String in lista_de_combate(e):
			var ed := load("res://data/enemies/%s.tres" % id) as EnemyData
			if ed == null or cabe(ed, regiao):
				continue
			## Quem escolta aparece dizendo QUEM escolta: contar quantos destoam
			## não ajuda quem vai consertar se o texto não diz onde procurar.
			var onde := "em %s" % regiao
			if id != lider and lider != "":
				var puxa := load("res://data/enemies/%s.tres" % lider) as EnemyData
				onde = "escoltando %s em %s" % [
					puxa.enemy_name if puxa != null else lider, regiao]
			saida.append("%s (nível %d) %s, faixa %s" % [ed.enemy_name, ed.level,
				onde, str(faixa_dos_bichos(regiao))])
	return saida
