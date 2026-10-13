class_name Economia
extends RefCounted

## O dinheiro do jogo: como ele se chama, quanto vale cada coisa e quanto um
## inimigo deixa cair.
##
## ## O NOME DA MOEDA
##
## O cliente batizou a moeda em 30/09/2026: **Aure**, plural **aures**. Ela
## deixou de ser placeholder, e o nome continua vivendo AQUI, em dois lugares só
## — singular e plural —, porque toda tela o lê daqui. Foi essa aposta que fez a
## batizada custar duas linhas em vez de uma caçada por vinte arquivos.
##
## O nome do reino é Aurethis, e a moeda é o pedaço curto dele: quem cunha o
## dinheiro é quem dá nome à terra.
const NOME_DA_MOEDA := "Aure"
const NOME_DA_MOEDA_PLURAL := "aures"


## "6 aures", "1 Aure". A tela chama isto e não formata nada por conta.
static func quanto(n: int) -> String:
	return "%d %s" % [n, NOME_DA_MOEDA if absi(n) == 1 else NOME_DA_MOEDA_PLURAL]


## --- Tabela de preços --------------------------------------------------------
##
## Um lugar só para o preço de tudo que se compra: provisão, item de batalha,
## equipamento e esfera. As lojas das vilas (`Lojas`) podem cobrar DIFERENTE
## disto — é o preço por cidade —, e quando não cobram, valem estes números.
##
## A régua, para um preço novo não sair torto:
##
##   provisão            6   — barata; desde 22/09 ela não trava mais a viagem
##   item de batalha    30–45
##   esfera de atributo 60   — cerca de duas batalhas no começo
##   esfera de habilidade 200 — a escassa; é ela que abre técnica
##   equipamento        pelo grau: 80 / 220 / 500 / 1200
##
## Uma batalha de abertura deixa perto de 28 moedas (ver `moedas_de`), então a
## primeira armadura de grau 1 custa umas três batalhas, e a peça de grau 3
## custa uma região inteira. É a curva que o cliente pediu em 19/09: dá para
## sentir o ganho, e não dá para comprar tudo.
const PRECO_POR_GRAU := {1: 80, 2: 220, 3: 500, 4: 1200}

## O descanso da estalagem, por HEROI INTEIRO recuperado (cliente, 10/10/2026).
##
## Nao e preco de item: entra na conta de `Descanso.preco()`, que cobra pelo
## tamanho do buraco. Um heroi com as duas barras no chao custa este numero;
## meia barra custa um quarto dele.
##
## A CONTA que gerou o 40: a descida de seis lutas rende 150 aures e termina
## com vida em 88% e anima em 58% (`tools/MedeDescidaReal.gd`), o que da um
## buraco de 5 x (0,12 + 0,42) / 2 = 1,35 heroi inteiro. Para o descanso tipico
## custar perto de um terco da renda da descida — a curva "da para sentir, nao
## da para comprar tudo" que esta tabela declara —, 50 / 1,35 = 37, arredondado
## para 40, que cai na faixa da tabela (pedra-brasa 40, po-de-ancora 45).
##
## O ALVO NAO E ESTE NUMERO, e sim os 36% da renda da descida que ele produz
## hoje. A renda e fixa (25 por vitoria) e a falta vai crescer com o desgaste
## severo: se a fracao passar de perto de 70%, o caso vai ao cliente em vez de
## ser ajustado aqui.
const AURES_POR_HEROI := 25

const PRECOS := {
	"provisao": 6,
	"erva_vaelthar": 45,
	"balsamo_de_aurethis": 120,
	"essencia_clara": 30,
	"pedra_brasa": 40,
	"po_de_ancora": 45,
	"esfera_forca": 60,
	"esfera_magia": 60,
	"esfera_defesa": 60,
	"esfera_velocidade": 60,
	"esfera_habilidade": 200,
}


## Quanto custa UMA unidade disto. Zero quer dizer "não tem preço": não está à
## venda em lugar nenhum, e é assim que a erva de cura fica fora do balcão (só
## o Reger cura, ADR-018).
static func preco(item: String) -> int:
	if PRECOS.has(item):
		return int(PRECOS[item])
	if Armory.existe(item):
		## Peça que só cai de chefe não tem preço: é a recompensa que não se
		## compra (cliente, 22/09/2026).
		return 0 if Armory.so_de_chefe(item) else int(PRECO_POR_GRAU.get(Armory.grau(item), 80))
	return 0


## O nome que o balcão mostra, seja item, esfera ou equipamento.
static func nome(item: String) -> String:
	if Esferas.eh_esfera(item):
		return Esferas.nome(item)
	if Armory.existe(item):
		return Armory.nome(item)
	return String(Inventory.info(item).get("nome", item))


static func descricao(item: String) -> String:
	## A provisão tem entrada no catálogo de itens desde 23/09/2026 (ela virou a
	## cura fraca do jogo), então nome e descrição saem de lá como os outros.
	if Esferas.eh_esfera(item):
		return Esferas.descricao(item)
	if Armory.existe(item):
		return Armory.descricao(item)
	return String(Inventory.info(item).get("descricao", ""))


## --- O que o inimigo deixa ---------------------------------------------------
##
## Cliente, 22/09/2026: cada inimigo dá moeda no fim da batalha. Sai da mesma
## medida que já decide o EXP (`Bestiario.exp_de`, que pesa esforço e ameaça) e
## não de um número escrito em cada ficha: ficha a ficha, sessenta inimigos
## acabariam com sessenta números escolhidos por gosto, e um bicho novo nasceria
## valendo o que o autor achou naquele dia.
##
## Metade do EXP. Com isso o encontro de abertura de Vaelthar rende perto de 28
## moedas — quase o que a vitória dava fixo antes (25), agora repartido por
## quem foi derrubado: limpar o campo passa a valer mais que correr para o fim.
const EXP_POR_MOEDA := 2.0

## NÃO há bônus de chefe aqui, e é de propósito: `Bestiario.exp_de` já paga o
## chefe 1,6 vez mais, e essa vantagem atravessa a divisão inteira. Um segundo
## multiplicador neste arquivo passaria em todo teste e não mudaria nenhuma
## resposta — enfeite descrito como mecânica.


static func moedas_de(ed: EnemyData) -> int:
	if ed == null:
		return 0
	## A ficha pode escrever o valor à mão quando o encontro pedir (um bicho de
	## tesouro, por exemplo). `-1` é "use a conta", e é o padrão de todos.
	if ed.moedas >= 0:
		return ed.moedas
	return maxi(1, int(round(float(Bestiario.exp_de(ed)) / EXP_POR_MOEDA)))
