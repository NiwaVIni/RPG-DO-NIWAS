extends SceneTree

## PROVA DO ESCALONAMENTO HÍBRIDO (BALANCEAMENTO, 30/09/2026).
##
## Mede, em batalha de verdade e com semente fixa, o que muda entre:
##
##   FIXO    — o de hoje: o atributo do bicho é o que está no `.tres`, e o
##             nível do grupo não entra na conta.
##   HIBRIDO — a proposta: o atributo do bicho é multiplicado por
##             `1 + TAXA * (nivel_do_grupo - referencia_da_regiao)`, preso
##             entre um PISO e um TETO por região.
##
## A pergunta que o cliente não quer perder de vista é UMA: **quem subiu de
## nível acima do esperado continua sentindo que está mais forte?** É ela que o
## relatório responde com número, e não com opinião.
##
##   godot --headless --path . --script res://scripts/previews/_prova_escalonamento.gd
##
## ## O QUE ESTE INSTRUMENTO NÃO RESPONDE
##
## Ele roda a batalha com a IA nos DOIS lados. Isso mede o equilíbrio das
## fichas, e não a dificuldade que uma pessoa sente: gente usa item na hora
## certa, recua e foca alvo, e a IA faz tudo isso pior. Serve para comparar
## FIXO com HIBRIDO na mesma régua, que é a pergunta; não serve para dizer
## "esta região está difícil".

## A taxa de acompanhamento. Menor que 1 de propósito — ver o relatório.
const TAXA := 0.06
## Teto e piso do multiplicador, por região. Presos para que região fraca
## continue fraca e região forte continue perigosa.
const PISO := 0.85
const TETO := 1.60

## As regiões medidas, com o nível de REFERÊNCIA (topo esperado do grupo).
const CENARIOS := [
	{"regiao": "porto_das_velas", "trecho": "I", "bichos": ["Larva_de_Casca", "Chapeu_Cinzento", "Sopro_de_Mofo"]},
	{"regiao": "necropole_areias", "trecho": "IV", "bichos": ["Ossada_Rasa", "Ossada_Armada", "Ossada_Coroada"]},
	{"regiao": "cidadela_cinza", "trecho": "VII", "bichos": ["Wyrm_Comum", "Espirito_Igneo", "Eco_Elite"]},
]

## Os desvios do nível esperado que interessam: muito abaixo (entrou cedo), no
## roteiro, e acima (fez leveling).
const DESVIOS := [-4, 0, 4, 8]

const GRUPO := ["Lu", "Bill", "Reger", "Mirim", "Kobbin"]
const SEMENTES := [11, 23, 37, 49, 61, 73, 87, 99, 103, 117]

var _batalhas := 0


func _init() -> void:
	print("== PROVA DO ESCALONAMENTO HIBRIDO ==")
	print("taxa %.2f por nivel | piso x%.2f | teto x%.2f" % [TAXA, PISO, TETO])
	print("grupo: %s | %d sementes por caso" % [", ".join(GRUPO), SEMENTES.size()])
	_curva_do_grupo()
	for cen: Dictionary in CENARIOS:
		_um_cenario(cen)
	_varredura_da_taxa()
	_configuracao_recomendada()
	print("")
	print("batalhas rodadas: %d" % _batalhas)
	quit()


## A CONFIGURACAO QUE EU RECOMENDO, medida contra o fixo de hoje.
##
## Duas correcoes sobre a ideia como ela chegou:
##
## 1. O PISO E 1,00, e nunca menos. Piso abaixo de 1 deixa o bicho MAIS FRACO
##    que o `.tres` para quem chegou cedo — o oposto do que o cliente pediu.
##    Medido no trecho I: com piso 0,85, o grupo de nivel 7 saia com 87% de vida
##    onde o fixo deixava 75%. Entrar cedo tinha ficado mais facil.
##    E entrar cedo JA DOI hoje, sem hibrido nenhum: e a propria ficha do bicho.
##
## 2. O TETO E POR REGIAO, e apertado nas primeiras. Teto unico de 1,60 fazia a
##    regiao I de nivel 19 cobrar x1,48 — a regiao fraca deixava de ser passeio,
##    que e justamente o premio que o cliente nao quer perder.
const TETO_POR_TRECHO := {"I": 1.10, "IV": 1.15, "VII": 1.10}
## 0,01, e nao 0,02: medido pela RODADA, 0,02 ja zera o premio no trecho VII, e
## 0,03 zera nos tres. 0,02 e o limite de fora; 0,01 e o que eu recomendo.
const TAXA_RECOMENDADA := 0.01


func _configuracao_recomendada() -> void:
	print("")
	print("== A CONFIGURACAO RECOMENDADA: taxa %.2f, piso 1,00, teto por regiao ==" % TAXA_RECOMENDADA)
	print("  %-22s %-8s %-6s │ %-22s │ %s" % ["trecho", "nivel", "mult",
		"FIXO (hoje)", "HIBRIDO recomendado"])
	for cen: Dictionary in CENARIOS:
		var trecho := String(cen["trecho"])
		var referencia := int(Escalonamento.faixa_do_grupo(String(cen["regiao"]))[1])
		var teto := float(TETO_POR_TRECHO.get(trecho, 1.20))
		for desvio: int in [-4, 0, 8]:
			var nivel := referencia + desvio
			if nivel < 2:
				continue
			## PISO 1,00: o bicho nunca fica mais fraco do que foi desenhado.
			var mult := clampf(1.0 + TAXA_RECOMENDADA * float(desvio), 1.0, teto)
			print("  %-22s %-8s x%-5.2f │ %-22s │ %s" % [
				"%s (teto x%.2f)" % [trecho, teto], "%+d" % desvio, mult,
				_resumo(_rodar(cen, nivel, 1.0)), _resumo(_rodar(cen, nivel, mult))])


## A VARREDURA que escolhe a taxa.
##
## A primeira medicao reprovou 0,06: o grupo com oito niveis a mais saia com
## MENOS vida do que o grupo no roteiro, ou seja, subir de nivel piorava a vida
## do jogador. Aqui a taxa varre de 0 a 0,06 e a pergunta e uma so: a partir de
## que taxa o premio de ter subido oito niveis deixa de existir?
##
## O numero que importa em cada linha e o ULTIMO: quanta vida a mais sobra para
## quem subiu oito niveis, comparado com quem chegou no nivel do roteiro. Ele
## precisa ficar POSITIVO.
func _varredura_da_taxa() -> void:
	print("")
	print("== A TAXA: DE QUE VALOR EM DIANTE O LEVELING DEIXA DE RENDER ==")
	print("  (trecho VII, o pior caso: e onde o bicho ja e mais forte)")
	print("  %-7s │ %-14s │ %-14s │ %s" % ["taxa", "no roteiro", "+8 niveis",
		"premio de subir 8"])
	## Varre as TRES regioes, e nao uma: a primeira leitura desta prova mediu so
	## o trecho VII, achou 0,02 seguro, e a tabela da configuracao recomendada
	## desmentiu isso no trecho IV. Uma regiao nao responde pelas outras — onde a
	## vida que sobra ja esta perto de 100%, nao ha folga para o bicho crescer.
	for cen: Dictionary in CENARIOS:
		var trecho := String(cen["trecho"])
		var referencia := int(Escalonamento.faixa_do_grupo(String(cen["regiao"]))[1])
		var base := _rodar(cen, referencia, 1.0)
		print("  --- trecho %s (no roteiro: %.1f rodadas, vida %.1f%%) ---" % [
			trecho, float(base["rodadas"]), float(base["vida"]) * 100.0])
		for taxa: float in [0.0, 0.01, 0.02, 0.03, 0.04, 0.06]:
			var mult := clampf(1.0 + taxa * 8.0, 1.0, 9.0)
			var alto := _rodar(cen, referencia + 8, mult)
			## A RODADA e a regua principal, e a vida e a secundaria.
			##
			## A vida que sobra SATURA: no roteiro ela ja esta em 95-97%, e nao ha
			## folga para o premio aparecer. Foi assim que o trecho IV apareceu com
			## "leveling morto" na taxa ZERO, que e o jogo de hoje sem hibrido
			## nenhum — o defeito estava na regua, e nao no jogo. A rodada tem
			## folga: no fixo, o trecho IV cai de 5,3 para 4,5 com oito niveis.
			var ganho_rodadas := (float(base["rodadas"]) - float(alto["rodadas"]))
			var premio_vida := (float(alto["vida"]) - float(base["vida"])) * 100.0
			print("  %-7.2f │ x%.2f │ %4.1f rodadas (%+.1f) │ vida %5.1f%% (%+4.1f) │ %s" % [
				taxa, mult, float(alto["rodadas"]), -ganho_rodadas,
				float(alto["vida"]) * 100.0, premio_vida,
				"OK — acaba mais rapido" if ganho_rodadas > 0.15
					else "LEVELING MORTO — nao acaba mais rapido"])


## Primeiro o que o JOGADOR ganha por nível. Sem este número, escolher a taxa do
## bicho e chute: a taxa dele tem de ser MENOR que a do grupo, senao subir de
## nivel nao rende nada.
func _curva_do_grupo() -> void:
	print("")
	print("== O QUE O GRUPO GANHA POR NIVEL (soma de atk+mat+mhp do grupo) ==")
	var anterior := 0.0
	for nivel: int in [12, 16, 20, 24]:
		var soma := 0.0
		for quem: String in GRUPO:
			var u := UnitFactory.do_personagem(quem, nivel)
			soma += u.atk + u.mat + u.max_hp
		var por_nivel := 0.0 if anterior == 0.0 else (soma / anterior - 1.0) / 4.0
		print("  nivel %-3d soma %8.1f   %s" % [nivel, soma,
			"" if anterior == 0.0 else "+%.1f%% por nivel" % (por_nivel * 100.0)])
		anterior = soma


func _multiplicador(nivel_grupo: int, referencia: int) -> float:
	return clampf(1.0 + TAXA * float(nivel_grupo - referencia), PISO, TETO)


func _um_cenario(cen: Dictionary) -> void:
	var regiao := String(cen["regiao"])
	var faixa: Array = Escalonamento.faixa_do_grupo(regiao)
	if faixa.is_empty():
		print("  regiao %s sem faixa" % regiao)
		return
	var referencia := int(faixa[1])
	print("")
	print("== TRECHO %s (%s) — grupo esperado %s, referencia %d ==" % [
		cen["trecho"], regiao, str(faixa), referencia])
	print("  %-8s %-6s │ %-28s │ %-28s │ %s" % [
		"nivel", "mult", "FIXO (hoje)", "HIBRIDO (proposta)", "o grupo sente?"])

	for desvio: int in DESVIOS:
		var nivel := referencia + desvio
		if nivel < 2:
			continue
		var mult := _multiplicador(nivel, referencia)
		var f := _rodar(cen, nivel, 1.0)
		var h := _rodar(cen, nivel, mult)
		print("  %-8s x%-5.2f │ %-28s │ %-28s │ %s" % [
			"%d (%+d)" % [nivel, desvio], mult, _resumo(f), _resumo(h),
			"—"])
	## E a linha que responde a pergunta do cliente: comparada com o grupo NO
	## roteiro, quanto o grupo adiantado sofre menos? Se este numero encostar em
	## zero no hibrido, o leveling perdeu sentido.
	var base_f := _rodar(cen, referencia, 1.0)
	var base_h := _rodar(cen, referencia, _multiplicador(referencia, referencia))
	for desvio: int in [4, 8]:
		var nivel := referencia + desvio
		var f := _rodar(cen, nivel, 1.0)
		var h := _rodar(cen, nivel, _multiplicador(nivel, referencia))
		print("  +%d niveis: vida que sobra FIXO %.0f%% -> %.0f%% | HIBRIDO %.0f%% -> %.0f%%" % [
			desvio, base_f["vida"] * 100.0, f["vida"] * 100.0,
			base_h["vida"] * 100.0, h["vida"] * 100.0])


func _resumo(r: Dictionary) -> String:
	return "vit %2.0f%% · %4.1f rodadas · vida %2.0f%%" % [
		r["vitorias"] * 100.0, r["rodadas"], r["vida"] * 100.0]


## Roda uma batalha por semente e devolve a media.
func _rodar(cen: Dictionary, nivel: int, mult: float) -> Dictionary:
	var vitorias := 0.0
	var rodadas := 0.0
	var vida := 0.0
	for semente: int in SEMENTES:
		var r := _uma_batalha(cen, nivel, mult, semente)
		vitorias += 1.0 if r["vitoria"] else 0.0
		rodadas += float(r["rodadas"])
		vida += float(r["vida"])
	var n := float(SEMENTES.size())
	return {"vitorias": vitorias / n, "rodadas": rodadas / n, "vida": vida / n}


func _uma_batalha(cen: Dictionary, nivel: int, mult: float, semente: int) -> Dictionary:
	_batalhas += 1
	var b := TacticsBattle.new(semente)
	var aliados: Array[TacticalUnit] = []
	for quem: String in GRUPO:
		aliados.append(UnitFactory.do_personagem(quem, nivel))
	var inimigos: Array[TacticalUnit] = []
	for id: String in cen["bichos"]:
		var ed := load("res://data/enemies/%s.tres" % id) as EnemyData
		if ed == null:
			continue
		var u := UnitFactory.do_inimigo(ed)
		_escalar(u, mult)
		inimigos.append(u)
	b.iniciar("vaelthar", aliados, inimigos)

	## O laco de turno, escrito aqui porque o motor nao tem um: quem executa
	## plano de IA hoje e a CENA, e cena nao roda em headless.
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
		## Vida media do grupo INTEIRO: quem caiu entra como zero, senao um
		## grupo que perdeu tres e salvou dois apareceria saudavel.
		"vida": soma / float(maxi(1, b.aliados.size())),
	}


## O multiplicador entra nos atributos, e NAO no nivel.
##
## Este e o achado que decide a proposta: `UnitFactory.do_inimigo` copia
## `atk`, `def`, `mat`, `mdf`, `agi` e `mhp` do `.tres` como numeros ABSOLUTOS,
## e `u.level` e so um rotulo. Entao "o bicho acompanhar o grupo" nao pode ser
## feito mexendo no nivel dele — nao mudaria nada em campo.
func _escalar(u: TacticalUnit, mult: float) -> void:
	if is_equal_approx(mult, 1.0):
		return
	u.max_hp *= mult
	u.hp = u.max_hp
	u.atk *= mult
	u.def *= mult
	u.mat *= mult
	u.mdf *= mult
