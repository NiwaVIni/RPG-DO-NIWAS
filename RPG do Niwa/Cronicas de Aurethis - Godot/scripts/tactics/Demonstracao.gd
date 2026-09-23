class_name Demonstracao
extends RefCounted

## O save com que o jogo abre quando alguém de fora está olhando.
##
## Existe por um motivo concreto: `PartyLoadout.sugestao()` monta a party com a
## rede na SEMENTE — núcleo mais o nó de entrada, e nada mais. Quem abre o jogo
## assim e vai ver a árvore de progressão encontra a tela mais bonita do projeto
## praticamente vazia, com dezessete nós apagados e dois acesos. A primeira
## impressão da melhor tela vira a pior.
##
## Então a demonstração parte de uma party que já JOGOU: pontos gastos, nós
## acesos, habilidades compradas aparecendo na ficha e no menu de combate.
##
## ## Por que sobra ponto de propósito
##
## Não gasta tudo. `RESERVA` é o que fica na mão de cada personagem, e fica
## porque comprar um nó na frente de quem assiste é a coisa que explica a rede
## em cinco segundos — melhor do que qualquer frase sobre ela. Uma árvore
## fechada, sem BP, não tem o que demonstrar: só o que admirar.
##
## ## Por que é determinística
##
## Mesma party, mesmos nós, mesma ficha, toda vez. Uma demonstração que sorteia
## é uma demonstração que às vezes sai ruim, e quem está mostrando descobre
## isso na frente das visitas. `ProgressionGraph.ordem` é estável, e percorrer
## sempre nessa ordem é o que garante a repetição.
##
## ## O que este arquivo NÃO faz
##
## Não decide onde o save é gravado. Quem redireciona `PartyLoadout.caminho_ativo`
## é a cena, no `_ready`, antes de qualquer leitura — e é lá que está escrito por
## que o save do jogador nunca é tocado.

## Quanto BP fica sobrando em cada personagem, para haver compra ao vivo.
##
## Três: o suficiente para o nó de anel 3 mais caro (custo 2) ou dois nós de
## anel 1, ou seja, dá para comprar mesmo que a fronteira daquele personagem só
## ofereça nó caro. Um seria uma reserva que às vezes não compra nada.
const RESERVA := 3

## Teto de voltas na compra. Cada volta compra no máximo um nó, e a rede pessoal
## tem dezessete — quarenta é folga larga e ainda assim é um número, e não um
## `while` que depende de a condição de parada estar certa.
const VOLTAS := 40


## A party como ela abre numa demonstração.
static func loadout() -> PartyLoadout:
	var l := PartyLoadout.sugestao()
	## A demonstração não teve batalhas: o AP e as esferas que ela não ganhou
	## são dados de graça AQUI, e só aqui. É o mesmo espírito do arquivo — a
	## vitrine precisa parecer um jogo jogado, sem mentir sobre a economia de
	## quem realmente joga (cliente, 22/09/2026).
	l.esferas = Esferas.cheia()
	for nome in l.elenco:
		l.progresso_de(String(nome)).ap_total = NodeCatalog.ap_para_niveis(12)
	for nome in l.elenco:
		var quem := String(nome)
		gastar(l.progresso_de(quem), RESERVA)
	return l


## Compra na fronteira até sobrar `reserva` pontos, e devolve quantos nós comprou.
##
## A varredura é a mesma que a sonda de ciclo de build já fazia dentro da cena
## (`TacticsScene._comprar_ate_travar`): percorre `ordem`, pega o primeiro nó
## que a rede aceita, compra, e recomeça — porque comprar um nó muda quem está
## na fronteira, e uma passada só compraria bem menos do que dá.
##
## `pode_adquirir` é quem decide, e não uma regra escrita aqui: se a rede mudar
## de opinião sobre pré-requisito ou custo, esta função muda junto, sozinha.
static func gastar(p: CharacterProgress, reserva: int) -> int:
	var g := ProgressionGraph.obter(p.nome)
	var n := 0
	for _volta in range(VOLTAS):
		if p.pontos() <= reserva:
			break
		var achou := false
		for id in g.ordem:
			var qual := String(id)
			if p.tem(qual):
				continue
			## O custo entra na condição junto com a reserva: sem isto, um
			## personagem com 4 níveis compraria o nó de custo 3 e ficaria com 1,
			## abaixo da reserva que este arquivo promete manter.
			if p.pontos() - g.custo(qual) < reserva:
				continue
			## Quem decide é a rede, com as duas contas: o passo e a esfera.
			if p.motivo(qual) != "":
				continue
			if p.adquirir(qual) == "":
				n += 1
				achou = true
				break
		if not achou:
			break
	return n
