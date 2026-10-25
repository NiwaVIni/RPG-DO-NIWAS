extends SceneTree

## A BOLSA AO LONGO DA CAMPANHA: ela cresce ou encolhe?
##
##   godot --headless --path . --script res://tools/MedeBolsaNaCampanha.gd
##
## Encadeia seis descidas de seis lutas, com a MESMA bolsa e o MESMO desgaste
## atravessando de uma para a outra, e paga a estalagem no fim de cada. Imprime
## quanto entrou, quanto saiu e com quanto o grupo ficou.
##
## ## A renda é a de VERDADE, e isto é o motivo de a ferramenta existir
##
## Até 17/10/2026 as medidas desta casa dividiam o preço da noite por "seis
## vitórias × `MOEDAS_POR_VITORIA` (25) = 150 aures". Fui ver quem chama
## `ProgressoMundo.vencer()`, que é onde essa constante é usada: **nenhum
## arquivo de `scenes/` ou `scripts/`**. Só ferramenta e teste. A constante é
## código morto, e toda fração "% da renda" saiu contra um denominador que o
## jogo não paga.
##
## A renda real entra por outra porta: `TacticsBattle.espolio_da_vitoria()` soma
## `Economia.moedas_de()` **por inimigo morto**, e `PartyLoadout.receber_espolio`
## credita. Aqui se usa essa porta, a mesma do jogo — então a renda depende de
## QUAIS bichos a região coloca, e não de um número fixo por luta.
##
## ## O que a curva decide
##
## Se a bolsa cresce, a pergunta é a VELOCIDADE: sobra da ordem de uma peça de
## grau 1 (80 aures) por descida é pressão; da ordem de uma esfera (60) ou menos
## é decoração — e aí o preço da estalagem é tão inerte no longo prazo quanto a
## rampa de ofensa já se mostrou. Número que se compara com o que dá para
## comprar significa alguma coisa; fração da renda, não.

const DESCIDA := preload("res://tools/MedeDescidaReal.gd")

const DESCIDAS := 6
## Três sementes, e não uma: a quase-quebra da segunda descida na primeira
## corrida é o tipo de número que vira recomendação, e amostra de um não
## distingue forma de azar. A média vai com o MENOR e o MAIOR ao lado — é a
## dispersão que diz se a quebra é regra ou sorte.
const SEMENTES := [11, 23, 37]


func _init() -> void:
	var grupo: Array = DESCIDA.COM_REGER
	print("== A BOLSA AO LONGO DA CAMPANHA ==")
	print("%d descidas de %d lutas, grupo %s, nivel %d" % [
		DESCIDAS, DESCIDA.LUTAS, grupo, DESCIDA.NIVEL])
	print("encontros colocados em %s; renda pelo espolio real\n" % DESCIDA.MASMORRA)

	var grupos := _grupos_da_masmorra()
	var soma := {}
	for descida in DESCIDAS:
		soma[descida] = {"entrou": 0, "noite": 0, "bolsa": [], "vit": 0}

	for semente: int in SEMENTES:
		_uma_campanha(grupo, grupos, semente, soma)

	var n := float(SEMENTES.size())
	print("%-8s %7s %7s %7s %9s %6s   %s" % [
		"descida", "entrou", "noite", "sobrou", "bolsa", "vit", "o que a sobra compra"])
	for descida in DESCIDAS:
		var d: Dictionary = soma[descida]
		var entrou := int(roundf(float(d["entrou"]) / n))
		var noite := int(roundf(float(d["noite"]) / n))
		var bolsas: Array = d["bolsa"]
		bolsas.sort()
		var media_bolsa := 0
		for v: int in bolsas:
			media_bolsa += v
		print("%-8d %7d %7d %7d %4d (%d-%d) %6.1f   %s" % [
			descida + 1, entrou, noite, entrou - noite,
			int(roundf(float(media_bolsa) / n)), bolsas[0], bolsas[bolsas.size() - 1],
			float(d["vit"]) / n, _o_que_compra(entrou - noite)])

	print("\nreferencia de preco: provisao 6 · item 30-45 · esfera 60 · equipamento grau 1 = 80")
	quit(0)


## Uma campanha inteira com uma semente, somando no acumulador.
func _uma_campanha(grupo: Array, grupos: Array, semente: int, soma: Dictionary) -> void:
	var l := PartyLoadout.sugestao()
	l.nivel = DESCIDA.NIVEL
	l.ordem.assign(grupo)
	l.mundo.descansar()
	for descida in DESCIDAS:
		var antes_bolsa := l.mundo.moedas
		var vitorias := 0
		for luta in range(DESCIDA.LUTAS):
			var b := TacticsBattle.new(semente + descida * 101 + luta * 7)
			var aliados: Array[TacticalUnit] = []
			for quem: String in grupo:
				aliados.append(l.unidade(quem))
			var inimigos: Array[TacticalUnit] = []
			var deste: Array = grupos[luta % grupos.size()] if not grupos.is_empty() else []
			for id: String in deste:
				var ed := load("res://data/enemies/%s.tres" % id) as EnemyData
				if ed != null:
					inimigos.append(UnitFactory.do_inimigo(ed))
			b.iniciar("vaelthar", aliados, inimigos)
			_rodar_batalha(b)
			if b.vivos(b.inimigos).is_empty():
				vitorias += 1
				## A MESMA PORTA DO JOGO: espólio montado pela batalha, creditado
				## pelo loadout. Somar `Economia.moedas_de` por fora daria o
				## mesmo número por outro caminho, e caminho paralelo é o que a
				## gente passou a semana consertando.
				l.receber_espolio(b.espolio_da_vitoria(), grupo)
			l.mundo.guardar_desgaste(b.aliados)

		var entrou := l.mundo.moedas - antes_bolsa
		var noite := Descanso.descansar(l.mundo)
		var d: Dictionary = soma[descida]
		d["entrou"] = int(d["entrou"]) + entrou
		d["noite"] = int(d["noite"]) + noite
		d["vit"] = int(d["vit"]) + vitorias
		(d["bolsa"] as Array).append(l.mundo.moedas)


## O que a sobra de uma descida compra, para o número significar alguma coisa.
func _o_que_compra(sobra: int) -> String:
	if sobra <= 0:
		return "nada — a descida nao se paga"
	if sobra < 30:
		return "nem um item de batalha"
	if sobra < 60:
		return "um item de batalha"
	if sobra < 80:
		return "uma esfera de atributo"
	return "uma peca de grau 1 ou mais"


func _grupos_da_masmorra() -> Array:
	var fora: Array = []
	for b: Variant in Vilas.bichos(DESCIDA.MASMORRA):
		var d := b as Dictionary
		var g: Array = d.get("grupo", [d.get("bicho", "")])
		if not g.is_empty():
			fora.append(g)
	return fora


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
				b.mover_para(plano.destino)
			if plano.acao == "habilidade" and plano.habilidade != null:
				b.usar_habilidade(plano.habilidade, plano.alvo)
			elif plano.acao == "atacar":
				b.atacar(plano.alvo)
		b.avancar_turno()
