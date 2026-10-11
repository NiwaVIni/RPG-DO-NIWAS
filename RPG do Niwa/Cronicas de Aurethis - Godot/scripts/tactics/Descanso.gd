class_name Descanso

## O DESCANSO PAGO DA ESTALAGEM (cliente, 10/10/2026, decisão 5).
##
## Até 10/10 quem descansava era o ACAMPAMENTO, de graça, e só por uma das duas
## saídas dele: sair pela batalha curava tudo, sair pelo mapa-múndi não curava
## nada. Medido em `tools/MedeBuracoDoAcampamento.gd` — um ciclo de sair e
## voltar ao jogo devolvia 461 de vida e 176 de ânima num grupo de cinco, sem
## custo nenhum. O cliente fechou as duas portas e mandou o descanso para a
## hospedaria de Águas Claras e a estalagem do Oásis Tâmara, cobrando.
##
## ## O PREÇO NÃO É FIXO: ele é o tamanho do buraco
##
##     custo = AURES_POR_HEROI * soma( falta_vida + falta_anima ) / 2
##
## Um herói com as duas barras no chão custa exatamente `AURES_POR_HEROI`; meia
## barra custa um quarto dele; grupo intacto custa zero. A escolha da FORMA é
## do Diretor e tem três consequências que foram queridas, e não toleradas:
##
## 1. **Não envelhece.** Quando o desgaste ficar mais severo ou o bicho bater
##    mais forte, a falta cresce e o preço cresce junto, sem recalibração.
## 2. **Pagamento parcial sai da mesma regra**, sem porta de escape escrita à
##    parte: quem não tem o preço cheio paga o que tem e cada buraco fecha a
##    mesma fração. Ninguém fica preso por falta de dinheiro.
## 3. **Vida e ânima custam o mesmo por ponto.** DELIBERADO, e não distração:
##    a descida de seis lutas come ~40% da ânima e ~10% da vida (medido em
##    `tools/MedeDescidaReal.gd`), então na prática a estalagem é uma LOJA DE
##    MAGIA. O efeito lateral é bom — quem está quase morrendo paga pouco, e a
##    emergência nunca tranca.
##
## ## O que NÃO se reajusta sozinho
##
## O `AURES_POR_HEROI`. Ele é a única coisa que amarra este preço à economia do
## jogo, e a economia do outro lado é FIXA: vitória paga 25 aures e a descida de
## seis paga 150. A grandeza sob controle não é o 40 — é o **custo do descanso
## típico como fração da renda da descida**, que em 10/10/2026 vale 36% (54 de
## 150). Se o desgaste severo ou o dano novo levarem isso para perto de 70%, o
## número vai ao cliente; não se ajusta aqui.

## Quanto FALTA, somado, em "heróis inteiros". Um herói com as duas barras no
## chão vale 1,0.
##
## Só conta quem tem desgaste guardado: herói sem entrada está cheio, e isso
## faz o preço não depender de quem está escalado — a conta tem uma fonte só,
## que é o dicionário do mundo.
static func falta(mundo: ProgressoMundo) -> float:
	if mundo == null:
		return 0.0
	var soma := 0.0
	for quem: String in mundo.desgaste.keys():
		var d := mundo.desgaste_de(String(quem))
		var fh := clampf(float(d.get("hp", 1.0)), 0.0, 1.0)
		var fm := clampf(float(d.get("mp", 1.0)), 0.0, 1.0)
		soma += ((1.0 - fh) + (1.0 - fm)) / 2.0
	return soma


## O preço cheio, arredondado para cima: buraco pequeno custa 1 aure e não zero.
## Zero é reservado para "não falta nada", que é o grupo intacto.
static func preco(mundo: ProgressoMundo) -> int:
	var f := falta(mundo)
	if f <= 0.0:
		return 0
	return maxi(1, ceili(f * Economia.AURES_POR_HEROI))


## Quanto deste descanso o bolso paga, de 0 a 1.
static func fatia_que_cabe(mundo: ProgressoMundo) -> float:
	var p := preco(mundo)
	if p <= 0:
		return 0.0
	return clampf(float(mundo.moedas) / float(p), 0.0, 1.0)


## Descansa o que o dinheiro cobrir e COBRA. Devolve quanto foi gasto.
##
## Cada buraco fecha a mesma fração `fatia`, e a fração 1,0 limpa a entrada em
## vez de deixar `{"hp": 1.0, "mp": 1.0}` parado no dicionário: desgaste cheio e
## desgaste ausente têm de ser a mesma coisa para quem lê depois.
static func descansar(mundo: ProgressoMundo) -> int:
	if mundo == null:
		return 0
	var cheio := preco(mundo)
	if cheio <= 0:
		return 0
	var fatia := fatia_que_cabe(mundo)
	if fatia <= 0.0:
		return 0
	var gasto := mini(mundo.moedas, cheio if fatia >= 1.0 else int(floorf(fatia * cheio)))
	for quem: String in mundo.desgaste.keys():
		var d := mundo.desgaste_de(String(quem))
		var fh := clampf(float(d.get("hp", 1.0)), 0.0, 1.0)
		var fm := clampf(float(d.get("mp", 1.0)), 0.0, 1.0)
		fh += (1.0 - fh) * fatia
		fm += (1.0 - fm) * fatia
		mundo.desgaste[quem] = {"hp": fh, "mp": fm}
	if fatia >= 1.0:
		mundo.desgaste.clear()
	mundo.moedas = maxi(0, mundo.moedas - gasto)
	return gasto
