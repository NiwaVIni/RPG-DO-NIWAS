class_name TerrainMaps
extends RefCounted

## Os campos de batalha, desenhados como arte ASCII.
##
## Legenda (ver BattleGrid.SIMBOLOS):
##   .  laje rasa      ,  musgo         x  escombro (custa 2)
##   ~  água rasa (custa 3)
##   1 2 3  laje elevada em 1, 2 ou 3 degraus
##   m  musgo elevado    #  coluna baixa (bloqueia)   H  coluna alta (bloqueia)
##   (espaço)  abismo — o piso cedeu, não dá para pisar nem atravessar
##
## Como só se sobe um degrau por passo (BattleGrid.DEGRAU_MAXIMO), as rampas
## precisam ser desenhadas: um 3 encostado num 1 é um paredão, não um atalho.
##
## ## Dimensionamento
##
## A mobilidade do elenco está entre 3 e 5 casas por turno, de propósito. Um
## mapa de 20x20 transformaria as três primeiras rodadas em caminhada, então
## todo campo daqui fica na faixa de 11 a 13 de largura por 7 de altura, com os
## dois lados separados por SEIS fileiras. Seis é o número: com mobilidade 4 o
## contato acontece na segunda rodada, e a primeira rodada ainda é uma escolha
## de rota em vez de um "andar para a frente" automático.
##
## ## O que faz um cenário ser diferente de outro
##
## Não é a cor. É a decisão que o jogador toma no primeiro turno. Cada campo
## daqui responde a uma pergunta diferente:
##
##   vaelthar  — por qual flanco do rasgo eu entro?
##   mareviva  — pago 3 para cortar o canal ou dou a volta pela passarela?
##   passo     — subo três casas para ganhar altura ou chego antes lá embaixo?
##   mata      — que corredor entre as árvores não é uma armadilha?
##   covil     — que garganta eu tomo, sabendo que não dá para trocar depois?
##   geleira   — atravesso o gelo liso a descoberto ou rasteio pela neve funda?
##
## ## Pontos de partida
##
## O elenco tem 16 pessoas e há substituição DURANTE a batalha: quem entra no
## meio da luta precisa de casa onde nascer. Por isso cada campo declara NOVE
## pontos por lado, e não cinco, distribuídos em mais de uma fileira. Nove e
## não dezesseis de propósito: o campo em que dezesseis corpos cabem lado a
## lado é um campo grande demais para mobilidade 3 a 5, e a substituição existe
## para trocar quem está em campo, não para colocar todo mundo ao mesmo tempo.
##
## Os pontos são a PRIMEIRA escolha, não a única: `TacticsBattle._posicionar`
## procura a casa livre mais perto quando o ponto está ocupado. O que os nove
## garantem é que a busca nunca comece longe de onde aquele lado entra.
##
## ## Bioma
##
## `bioma` é lido pelo TerrainBuilder e decide paleta, adorno e clima. Fica no
## mapa, e não no construtor, porque quem sabe que Maréviva é uma cisterna é o
## desenho da cisterna — o construtor só sabe montar caixas.

## --- Ruínas de Vaelthar -------------------------------------------------
## O campo original. Continua sendo o mapa de estreia.

const VAELTHAR := {
	"id": "vaelthar",
	"nome": "Santuário das Raízes",
	"descricao": "O santuário resistiu. O pátio, não.",
	"bioma": "ruina",
	## Norte (y baixo) = santuário elevado e intacto, onde os inimigos esperam.
	## Sul (y alto) = pátio rachado ao nível do chão, por onde o grupo entra.
	## O rasgo no meio obriga a escolher um dos dois flancos.
	"mapa": [
		",,##2222##,,,",
		",,,22333322,,",
		"~,,2233332,,,",
		"~,,x22222x,,,",
		"~,,,11111,,,,",
		"~~,,11 11,,,,",
		"~,,,1   1,,,,",
		",,,,.   ..,,,",
		",,x,..  ..,x,",
		",,,,,,,,,,,,,",
		",,,,,,,,,,,,,",
	],
	## Onde cada lado entra em campo. A ordem casa com a ordem do elenco.
	"aliados": [
		Vector2i(3, 10), Vector2i(5, 10), Vector2i(7, 10),
		Vector2i(9, 10), Vector2i(2, 9), Vector2i(4, 9),
		Vector2i(6, 9), Vector2i(8, 9), Vector2i(10, 9),
	],
	"inimigos": [
		Vector2i(5, 1), Vector2i(7, 1), Vector2i(6, 0),
		Vector2i(4, 0), Vector2i(8, 1), Vector2i(4, 1),
		Vector2i(3, 3), Vector2i(9, 3), Vector2i(6, 2),
	],
	"segredos": {
		## A laje solta no canto do pátio. Quem pisa acha o que caiu na fenda.
		Vector2i(2, 8): "laje_solta",
		## A calha alagada mais funda: água corrente ainda carrega ânima.
		Vector2i(0, 5): "veio_dagua",
	},
}


## --- Cisterna de Maréviva -----------------------------------------------
## A pergunta aqui é o PREÇO DO ATALHO.
##
## O campo é uma cisterna inundada: uma grade de passarelas secas de um degrau
## (custo 1) sobre um tabuleiro de água parada (custo 3). As passarelas ligam
## tudo, mas só em ângulo reto — ir na diagonal pela passarela custa doze
## pontos, cortar a lâmina d'água custa dez. Dez é menos, mas gasta uma rodada
## inteira dentro da água, onde ninguém está apoiado em nada.
##
## É de propósito que a diferença seja de dois pontos e não de dez: atalho que
## é obviamente melhor não é decisão, é caminho único com passos a mais.

const MAREVIVA := {
	"id": "mareviva",
	"nome": "Observatório das Marés Afogadas",
	"descricao": "A maré subiu por dentro da pedra e nunca mais desceu.",
	"bioma": "alagado",
	"mapa": [
		"~~1111111~~",
		"~x1~x~x~1x~",
		"~~1~~1~~1~~",
		"~~1111111~~",
		"~~1~~1~~1~~",
		"~x1~x~x~1x~",
		"~~1111111~~",
	],
	"aliados": [
		Vector2i(4, 6), Vector2i(5, 6), Vector2i(6, 6),
		Vector2i(3, 6), Vector2i(7, 6), Vector2i(2, 6),
		Vector2i(8, 6), Vector2i(2, 5), Vector2i(8, 5),
	],
	"inimigos": [
		Vector2i(3, 0), Vector2i(5, 0), Vector2i(7, 0),
		Vector2i(2, 0), Vector2i(8, 0), Vector2i(4, 0),
		Vector2i(6, 0), Vector2i(2, 1), Vector2i(8, 1),
	],
	"segredos": {
		## O ralo da cisterna, no cruzamento central. Quem para em cima dele
		## sente a corrente ainda viva lá embaixo.
		Vector2i(5, 3): "veio_dagua",
		## Pedra da passarela que range: cede e mostra o nicho por baixo.
		Vector2i(2, 3): "laje_solta",
	},
}


## --- Passo de Kernvalt --------------------------------------------------
## A pergunta aqui é ALTURA CONTRA TEMPO.
##
## Um corredor de fundo de vale com duas sacadas de rocha a três degraus, uma
## de cada lado. As sacadas não encostam no chão do desfiladeiro: quem sobe
## nelas só alcança o inimigo com flecha ou magia, porque o vizinho lateral é
## sempre outra casa de sacada. Isso separa o elenco em dois papéis sem que
## nenhuma regra nova precise existir — quem bate de perto desce, quem bate de
## longe sobe.
##
## A rampa é curta de propósito: TRÊS casas para ganhar TRÊS degraus, e as três
## casas saem do orçamento de movimento de uma rodada inteira. O jogador paga a
## primeira rodada em posição ou paga em iniciativa; não dá para as duas.
##
## A espinha de pedra no meio do vale (as casas de altura 1 na coluna 6) existe
## para o chão não ser plano: quem chegar primeiro nela leva um degrau de
## vantagem sem ter deixado o corredor.

const PASSO := {
	"id": "passo",
	"nome": "Passo das Caravanas",
	"descricao": "Duas paredes, um fundo, e quem estiver em cima decide.",
	"bioma": "desfiladeiro",
	"mapa": [
		"H321,,,,,123H",
		"H33H.,,,.H33H",
		"H33H,.1.,H33H",
		"H33H..1..H33H",
		"H33H,.1.,H33H",
		"H33H.,,,.H33H",
		"H321,,,,,123H",
	],
	"aliados": [
		Vector2i(6, 6), Vector2i(5, 6), Vector2i(7, 6),
		Vector2i(4, 6), Vector2i(8, 6), Vector2i(3, 6),
		Vector2i(9, 6), Vector2i(5, 5), Vector2i(7, 5),
	],
	"inimigos": [
		Vector2i(6, 0), Vector2i(5, 0), Vector2i(7, 0),
		Vector2i(4, 0), Vector2i(8, 0), Vector2i(3, 0),
		Vector2i(9, 0), Vector2i(5, 1), Vector2i(7, 1),
	],
	"segredos": {
		## Fresta na parede oeste, no alto da sacada.
		Vector2i(1, 3): "laje_solta",
		## Onde a espinha de pedra racha e escorre água de degelo.
		Vector2i(6, 3): "veio_dagua",
	},
}


## --- Mata do Orvalho ----------------------------------------------------
## A pergunta aqui é ONDE ESTÁ O CORREDOR.
##
## Nada de altura, nada de custo alto: o chão é musgo raso do começo ao fim. O
## que decide é a floresta em si. Os troncos não formam corredores retos — o
## caminho mais curto entre dois pontos quase nunca é a linha reta, e o alcance
## de movimento sai da varredura como uma mancha torta, não como um losango.
##
## O efeito de jogo é o que a floresta sempre faz num tático: linha de tiro
## curta. Quem depende de distância perde metade do valor aqui, e quem bate de
## perto ganha as esquinas para chegar sem levar o primeiro golpe.
##
## As casas de escombro são troncos caídos: custam 2 e ficam justamente nas
## brechas largas, para as brechas largas também terem um preço.

const MATA := {
	"id": "mata",
	"nome": "Mata do Orvalho",
	"descricao": "A luz chega mastigada. O que vem depois do tronco, ninguém vê.",
	"bioma": "floresta",
	"mapa": [
		",,#,,,,#,,,",
		",#,,#H,,#,,",
		",,,#,,,#,,x",
		"#,x,,#,,x,#",
		",,,#,,,#,,,",
		",#,,#H,,#,,",
		",,#,,,,#,,,",
	],
	"aliados": [
		Vector2i(5, 6), Vector2i(4, 6), Vector2i(6, 6),
		Vector2i(3, 6), Vector2i(8, 6), Vector2i(1, 6),
		Vector2i(0, 6), Vector2i(9, 5), Vector2i(2, 5),
	],
	"inimigos": [
		Vector2i(5, 0), Vector2i(4, 0), Vector2i(6, 0),
		Vector2i(3, 0), Vector2i(8, 0), Vector2i(1, 0),
		Vector2i(0, 0), Vector2i(9, 1), Vector2i(2, 1),
	],
	"segredos": {
		## O tronco oco no meio da mata.
		Vector2i(6, 3): "laje_solta",
		## O orvalho que dá nome ao lugar, no canto leste.
		Vector2i(10, 2): "veio_dagua",
	},
}


## --- Covil de Pedra -----------------------------------------------------
## A pergunta aqui é QUAL GARGANTA, e ela só se responde uma vez.
##
## Duas câmaras ligadas por três gargantas de UMA casa de largura. A rocha
## entre elas é abismo — não é obstáculo que se contorna, é ausência de piso.
## Quem entra numa garganta não troca para outra sem voltar à câmara inteira, e
## voltar custa mais do que a batalha dá de tempo.
##
## A garganta do meio é musgo limpo (custo 1) e é a que todo mundo quer; as
## laterais têm escombro (custo 2) na boca. O resultado é a única coisa que eu
## queria deste mapa: o jogador comprometendo cinco unidades numa escolha feita
## na rodada um, sem informação suficiente, e vivendo com ela.
##
## Uma casa de largura também significa que a unidade da frente é a única que
## troca golpes. Quem for posto na frente importa mais aqui do que em qualquer
## outro campo.

const COVIL := {
	"id": "covil",
	"nome": "Covil de Pedra",
	"descricao": "Três gargantas. Escolha uma; não há como trocar depois.",
	"bioma": "caverna",
	"mapa": [
		" .x.....x. ",
		" ......... ",
		"  .  ,  .  ",
		"  x  ,  .  ",
		"  .  ,  x  ",
		" ......... ",
		" .x.....x. ",
	],
	"aliados": [
		Vector2i(5, 6), Vector2i(4, 6), Vector2i(6, 6),
		Vector2i(3, 6), Vector2i(7, 6), Vector2i(1, 6),
		Vector2i(9, 6), Vector2i(2, 5), Vector2i(8, 5),
	],
	"inimigos": [
		Vector2i(5, 0), Vector2i(4, 0), Vector2i(6, 0),
		Vector2i(3, 0), Vector2i(7, 0), Vector2i(1, 0),
		Vector2i(9, 0), Vector2i(2, 1), Vector2i(8, 1),
	],
	"segredos": {
		## A poça funda no fim da garganta central.
		Vector2i(5, 3): "veio_dagua",
		## Laje de teto caída na boca da garganta oeste.
		Vector2i(2, 3): "laje_solta",
	},
}


## --- Geleira de Ashkval -------------------------------------------------
## A pergunta aqui é A DESCOBERTO OU DEVAGAR.
##
## É o único campo sem UM obstáculo sequer. Nada bloqueia, nada corta linha de
## tiro, e é justamente isso que o torna difícil: a proteção que não existe em
## forma de pedra tem de sair do orçamento de movimento.
##
## O lago congelado do meio é laje lisa (custo 1): quem passa por ali cruza o
## campo numa rodada e chega inteiro à frente de cinco inimigos que o viram
## vindo o caminho todo. Os flancos são neve funda (custo 2) e poça de degelo
## (custo 3): a mesma travessia leva duas rodadas, mas leva por fora, e o
## inimigo tem de decidir se abre a formação para ir atrás.
##
## As duas plataformas de gelo (altura 1) nas bordas norte e sul são as bases
## de partida. Descer delas é de graça; voltar para elas também. Elas existem
## para a primeira e a última rodada terem um degrau de vantagem em jogo, senão
## um campo totalmente plano não teria nenhum.

const GELEIRA := {
	"id": "geleira",
	"nome": "Geleira de Ashkval",
	"descricao": "Nada para se esconder atrás. Só o preço de cada passo.",
	"bioma": "gelo",
	"mapa": [
		"xx~1111111~xx",
		"xxx.......xxx",
		"x~x.......x~x",
		"xx.........xx",
		"x~x.......x~x",
		"xxx.......xxx",
		"xx~1111111~xx",
	],
	"aliados": [
		Vector2i(6, 6), Vector2i(5, 6), Vector2i(7, 6),
		Vector2i(4, 6), Vector2i(8, 6), Vector2i(3, 6),
		Vector2i(9, 6), Vector2i(4, 5), Vector2i(8, 5),
	],
	"inimigos": [
		Vector2i(6, 0), Vector2i(5, 0), Vector2i(7, 0),
		Vector2i(4, 0), Vector2i(8, 0), Vector2i(3, 0),
		Vector2i(9, 0), Vector2i(4, 1), Vector2i(8, 1),
	],
	"segredos": {
		## O buraco de degelo do flanco oeste.
		Vector2i(1, 2): "veio_dagua",
		## O que a geleira empurrou até a superfície, no flanco leste.
		Vector2i(11, 4): "laje_solta",
	},
}


## --- O mundo maior ------------------------------------------------------
##
## Os seis de cima nasceram um por bioma, quando o jogo tinha seis campos.
## Estes catorze nasceram por REGIÃO: o mapa-múndi tem lugares, e um lugar
## costuma render mais de um campo. Por isso três destes são o mesmo castelo e
## dois são a mesma mata — e por isso a regra de "um bioma por campo" saiu do
## teste (ver `CenariosTests`).
##
## O critério de cada um continua o mesmo e não mudou: **que pergunta o jogador
## responde no primeiro turno?** Um campo que não faz pergunta nenhuma é
## decoração, por mais bonito que seja o bioma.
##
## Todos passaram por `tools/confere_campos.py` antes de entrar aqui — é o
## mesmo conjunto de regras da suíte, rodando fora do Godot, e existe porque um
## campo de vinte linhas erra cinco vezes antes de fechar e cada volta pelo
## motor custa quarenta segundos.


## --- Muralha de Aurethis ------------------------------------------------
## SUBO OU ESPERO? O adarve é uma faixa alta atravessando o campo, e a rampa
## para ele é uma só, de três casas, bem no meio. Quem sobe ganha o degrau e
## perde o flanco; quem fica embaixo obriga o inimigo a descer para brigar.
const MURALHA := {
	"id": "muralha",
	"nome": "Muralha da Vigília Verde",
	"descricao": "O adarve ainda é de quem chegar primeiro.",
	"bioma": "castelo",
	"mapa": [
		"2222222222222",
		"2...........2",
		"2222211122222",
		"#...111111..#",
		"#...........#",
		"#....,,,....#",
		",,,,,,,,,,,,,",
		",,,,,,,,,,,,,",
	],
	"aliados": [
		Vector2i(4, 7), Vector2i(5, 7), Vector2i(6, 7),
		Vector2i(7, 7), Vector2i(8, 7), Vector2i(3, 7),
		Vector2i(9, 7), Vector2i(5, 6), Vector2i(7, 6),
	],
	"inimigos": [
		Vector2i(4, 1), Vector2i(5, 1), Vector2i(6, 1),
		Vector2i(7, 1), Vector2i(8, 1), Vector2i(3, 1),
		Vector2i(9, 1), Vector2i(5, 2), Vector2i(7, 2),
	],
	"segredos": {
		## Pedra de guarda solta no pé da rampa.
		Vector2i(6, 3): "laje_solta",
	},
}


## --- Pátio de Armas -----------------------------------------------------
## POR QUAL CORREDOR? As colunas formam uma grade, e cada vão só desemboca num
## lado do pátio. Escolher o corredor é escolher com quem se encontra primeiro.
const PATIO := {
	"id": "patio",
	"nome": "Pátio de Armas",
	"descricao": "Treinaram aqui por trezentos anos. Hoje é só pedra.",
	"bioma": "castelo",
	"mapa": [
		".....x.....",
		".#..###..#.",
		".....#.....",
		"..#.....#..",
		".....#.....",
		".#..###..#.",
		".....x.....",
	],
	"aliados": [
		Vector2i(3, 6), Vector2i(4, 6), Vector2i(5, 6),
		Vector2i(6, 6), Vector2i(7, 6), Vector2i(2, 6),
		Vector2i(8, 6), Vector2i(3, 5), Vector2i(7, 5),
	],
	"inimigos": [
		Vector2i(3, 0), Vector2i(4, 0), Vector2i(5, 0),
		Vector2i(6, 0), Vector2i(7, 0), Vector2i(2, 0),
		Vector2i(8, 0), Vector2i(3, 1), Vector2i(7, 1),
	],
	"segredos": {
		Vector2i(5, 3): "nicho_do_treino",
	},
}


## --- Salão do Trono -----------------------------------------------------
## CORREDOR OU NAVE? O meio do salão é largo e batido, e leva direto ao
## estrado. As naves laterais são fatiadas por colunas: mais seguras, mais
## lentas, e quem as toma chega pelo flanco em vez de pela frente.
const SALAO := {
	"id": "salao",
	"nome": "Salão do Trono",
	"descricao": "O estrado está vazio, e é o que assusta.",
	"bioma": "castelo",
	"mapa": [
		"..222222222..",
		"..211111112..",
		".............",
		"H.H.H...H.H.H",
		".............",
		"H.H.H...H.H.H",
		".............",
		".............",
	],
	"aliados": [
		Vector2i(4, 7), Vector2i(5, 7), Vector2i(6, 7),
		Vector2i(7, 7), Vector2i(8, 7), Vector2i(3, 7),
		Vector2i(9, 7), Vector2i(5, 6), Vector2i(7, 6),
	],
	"inimigos": [
		Vector2i(4, 1), Vector2i(5, 1), Vector2i(6, 1),
		Vector2i(7, 1), Vector2i(8, 1), Vector2i(3, 1),
		Vector2i(9, 1), Vector2i(4, 0), Vector2i(8, 0),
	],
	"segredos": {
		Vector2i(6, 1): "degrau_do_trono",
	},
}


## --- Vila de Ravena -----------------------------------------------------
## MOLHO OS PÉS OU DOU A VOLTA? Uma vala de água corta a vila inteira e só tem
## uma travessia seca, no centro. A água custa 3, e é a diferença entre chegar
## junto e chegar com o grupo partido.
const VILA := {
	"id": "vila",
	"nome": "Oásis de Tamara",
	"descricao": "Ninguém saiu com pressa. Só não voltaram.",
	"bioma": "vila",
	"mapa": [
		",,.##..##.,,",
		",,....,....,",
		",,,,,,,,,,,,",
		",,,,,,,,,,,,",
		"~~~~~.~~~~~~",
		",,,,,,,,,,,,",
		",,,,,,,,,,,,",
		",,....,....,",
		",,.##..##.,,",
	],
	"aliados": [
		Vector2i(3, 7), Vector2i(4, 7), Vector2i(5, 7),
		Vector2i(6, 7), Vector2i(7, 7), Vector2i(2, 7),
		Vector2i(8, 7), Vector2i(3, 6), Vector2i(7, 6),
	],
	"inimigos": [
		Vector2i(3, 1), Vector2i(4, 1), Vector2i(5, 1),
		Vector2i(6, 1), Vector2i(7, 1), Vector2i(2, 1),
		Vector2i(8, 1), Vector2i(3, 2), Vector2i(7, 2),
	],
	"segredos": {
		Vector2i(5, 4): "tabua_da_ponte",
	},
}


## --- Porto de Selane ----------------------------------------------------
## QUAL DOCA? Quatro passarelas paralelas sobre a água, e elas NÃO se
## comunicam no meio. Entrar numa é se comprometer com ela até o outro lado —
## trocar custa atravessar água a 3 por casa.
const PORTO := {
	"id": "porto",
	"nome": "Porto das Velas",
	"descricao": "As amarras continuam atadas a barcos que não existem mais.",
	"bioma": "litoral",
	"mapa": [
		"..1.1.1.1..",
		"..1.1.1.1..",
		"~~1~1~1~1~~",
		"~~1~1~1~1~~",
		"~~1~1~1~1~~",
		"..1.1.1.1..",
		"..1.1.1.1..",
	],
	"aliados": [
		Vector2i(2, 6), Vector2i(4, 6), Vector2i(6, 6),
		Vector2i(8, 6), Vector2i(0, 6), Vector2i(1, 6),
		Vector2i(9, 6), Vector2i(2, 5), Vector2i(8, 5),
	],
	"inimigos": [
		Vector2i(2, 0), Vector2i(4, 0), Vector2i(6, 0),
		Vector2i(8, 0), Vector2i(0, 0), Vector2i(1, 0),
		Vector2i(9, 0), Vector2i(2, 1), Vector2i(8, 1),
	],
	"segredos": {
		Vector2i(4, 3): "argola_de_amarra",
	},
}


## --- Salina de Ossos ----------------------------------------------------
## A LINHA RETA MOLHA. Duas poças de salmoura ocupam justamente o caminho
## direto entre os dois lados. Contorná-las custa casas; atravessá-las custa 3.
const SALINA := {
	"id": "salina",
	"nome": "Salina da Nascente",
	"descricao": "O sal guardou tudo o que caiu aqui.",
	"bioma": "salina",
	"mapa": [
		".............",
		"..~~.....~~..",
		".~~~~...~~~~.",
		"..~~..x..~~..",
		".~~~~...~~~~.",
		"..~~.....~~..",
		".............",
	],
	"aliados": [
		Vector2i(4, 6), Vector2i(5, 6), Vector2i(6, 6),
		Vector2i(7, 6), Vector2i(8, 6), Vector2i(3, 6),
		Vector2i(9, 6), Vector2i(5, 5), Vector2i(7, 5),
	],
	"inimigos": [
		Vector2i(4, 0), Vector2i(5, 0), Vector2i(6, 0),
		Vector2i(7, 0), Vector2i(8, 0), Vector2i(3, 0),
		Vector2i(9, 0), Vector2i(5, 1), Vector2i(7, 1),
	],
	"segredos": {
		Vector2i(6, 3): "crosta_fina",
	},
}


## --- Turfeira de Mirelh ------------------------------------------------
## ONDE PISAR? Não há corredor: há lama por toda parte e um fiapo de terra
## seca que serpenteia. Este é o campo mais LENTO do jogo de propósito — a
## pergunta não é por onde atacar, é quantas rodadas custa chegar.
const TURFEIRA := {
	"id": "turfeira",
	"nome": "Turfeira de Águas de Bruma",
	"descricao": "O chão respira quando alguém pisa.",
	"bioma": "turfeira",
	"mapa": [
		",,,,,,,,,,,",
		",#~~,~~,#~,",
		",~~,,,~~,~,",
		",,,#,,,#,,,",
		",~,~~,,~~~,",
		",#~,~~,#~~,",
		",,,,,,,,,,,",
	],
	"aliados": [
		Vector2i(3, 6), Vector2i(4, 6), Vector2i(5, 6),
		Vector2i(6, 6), Vector2i(7, 6), Vector2i(2, 6),
		Vector2i(8, 6), Vector2i(3, 5), Vector2i(9, 5),
	],
	"inimigos": [
		Vector2i(3, 0), Vector2i(4, 0), Vector2i(5, 0),
		Vector2i(6, 0), Vector2i(7, 0), Vector2i(2, 0),
		Vector2i(8, 0), Vector2i(4, 1), Vector2i(7, 1),
	],
	"segredos": {
		Vector2i(5, 3): "turfa_seca",
	},
}


## --- Mina de Corvan -----------------------------------------------------
## DOIS POÇOS NO MEIO. As galerias se dividem em duas, e entre elas o piso
## cedeu. Não dá para trocar de galeria depois de escolher, e o escombro dentro
## delas cobra 2 por casa a cada tentativa de correr.
const MINA := {
	"id": "mina",
	"nome": "Forja sob a Geleira",
	"descricao": "Cavaram atrás de metal e acharam outra coisa.",
	"bioma": "mina",
	"mapa": [
		"...........",
		".xx.###.xx.",
		"....# #....",
		"#.x.# #.x.#",
		"....# #....",
		".xx.###.xx.",
		"...........",
	],
	"aliados": [
		Vector2i(3, 6), Vector2i(4, 6), Vector2i(5, 6),
		Vector2i(6, 6), Vector2i(7, 6), Vector2i(2, 6),
		Vector2i(8, 6), Vector2i(3, 5), Vector2i(7, 5),
	],
	"inimigos": [
		Vector2i(3, 0), Vector2i(4, 0), Vector2i(5, 0),
		Vector2i(6, 0), Vector2i(7, 0), Vector2i(2, 0),
		Vector2i(8, 0), Vector2i(3, 1), Vector2i(7, 1),
	],
	"segredos": {
		Vector2i(2, 3): "veio_abandonado",
	},
}


## --- Cripta dos Reis ----------------------------------------------------
## NAVE ÚNICA. Duas fileiras de nichos altos estreitam o campo, e o piso do
## centro cedeu. Aqui não há flanco: a pergunta é quem entra na frente.
const CRIPTA := {
	"id": "cripta",
	"nome": "Cripta dos Reis",
	"descricao": "Dezesseis nichos. Quinze ocupados.",
	"bioma": "cripta",
	"mapa": [
		".............",
		".H.H.H.H.H.H.",
		".............",
		"....x   x....",
		".............",
		".H.H.H.H.H.H.",
		".............",
	],
	"aliados": [
		Vector2i(4, 6), Vector2i(5, 6), Vector2i(6, 6),
		Vector2i(7, 6), Vector2i(8, 6), Vector2i(3, 6),
		Vector2i(9, 6), Vector2i(4, 5), Vector2i(8, 5),
	],
	"inimigos": [
		Vector2i(4, 0), Vector2i(5, 0), Vector2i(6, 0),
		Vector2i(7, 0), Vector2i(8, 0), Vector2i(3, 0),
		Vector2i(9, 0), Vector2i(4, 1), Vector2i(8, 1),
	],
	"segredos": {
		Vector2i(4, 3): "nicho_vazio",
	},
}


## --- Caldeira de Vurn ---------------------------------------------------
## AS ILHAS NÃO SE TOCAM. Duas colunas de rocha atravessam o lago, e entre
## elas há lava — que é água de custo 3 com outra cor. Atravessar de uma
## coluna para a outra é o preço de mudar de ideia.
const CALDEIRA := {
	"id": "caldeira",
	"nome": "Caldeira do Véu Rubro",
	"descricao": "A montanha ainda não terminou de queimar.",
	"bioma": "caldeira",
	"mapa": [
		"..1.....1..",
		".111...111.",
		"~~1~~~~~1~~",
		"~~1~~1~~1~~",
		"~~1~~~~~1~~",
		".111...111.",
		"..1.....1..",
	],
	"aliados": [
		Vector2i(2, 6), Vector2i(8, 6), Vector2i(1, 6),
		Vector2i(9, 6), Vector2i(0, 6), Vector2i(10, 6),
		Vector2i(2, 5), Vector2i(8, 5), Vector2i(5, 6),
	],
	"inimigos": [
		Vector2i(2, 0), Vector2i(8, 0), Vector2i(1, 0),
		Vector2i(9, 0), Vector2i(0, 0), Vector2i(10, 0),
		Vector2i(2, 1), Vector2i(8, 1), Vector2i(5, 0),
	],
	"segredos": {
		Vector2i(5, 3): "respiro_de_brasa",
	},
}


## --- Jardim Suspenso ----------------------------------------------------
## TERRAÇO OU CORREDOR? Três faixas cultivadas a um degrau, com sebes que
## fecham as passagens no meio de cada uma. O anel externo é rápido e exposto;
## as faixas são cobertas e cheias de curva.
const JARDIM := {
	"id": "jardim",
	"nome": "Jardim Suspenso",
	"descricao": "Alguém ainda rega isto. Não se sabe quem.",
	"bioma": "jardim",
	"mapa": [
		"HHHHHHHHHHHHH",
		"H...........H",
		"H.111111111.H",
		"H.1#.....#1.H",
		"H.111111111.H",
		"H.1#.....#1.H",
		"H.111111111.H",
		"H...........H",
		"HHHHHHHHHHHHH",
	],
	"aliados": [
		Vector2i(4, 7), Vector2i(5, 7), Vector2i(6, 7),
		Vector2i(7, 7), Vector2i(8, 7), Vector2i(3, 7),
		Vector2i(9, 7), Vector2i(4, 6), Vector2i(8, 6),
	],
	"inimigos": [
		Vector2i(4, 1), Vector2i(5, 1), Vector2i(6, 1),
		Vector2i(7, 1), Vector2i(8, 1), Vector2i(3, 1),
		Vector2i(9, 1), Vector2i(4, 2), Vector2i(8, 2),
	],
	"segredos": {
		Vector2i(6, 4): "canteiro_revirado",
	},
}


## --- Estrada dos Marcos -------------------------------------------------
## O CAMPO MAIS VAZIO, e é a escolha. Não há água, não há obstáculo, não há
## corredor: só uma crista de pedra a um degrau no meio do caminho. Quando o
## cenário não oferece nada, o relevo é a história inteira — e essa é a lição
## que este campo existe para dar, cedo, antes dos campos difíceis.
const ESTRADA := {
	"id": "estrada",
	"nome": "Estrada da Campina",
	"descricao": "Os marcos contam as léguas. Nenhum diz para onde.",
	"bioma": "estepe",
	"mapa": [
		",,,,,,,,,,,,,",
		",,,,,,,,,,,,,",
		",,,1111111,,,",
		",,11111111,,,",
		",,,1111111,,,",
		",,,,,,,,,,,,,",
		",,,,,,,,,,,,,",
	],
	"aliados": [
		Vector2i(4, 6), Vector2i(5, 6), Vector2i(6, 6),
		Vector2i(7, 6), Vector2i(8, 6), Vector2i(3, 6),
		Vector2i(9, 6), Vector2i(4, 5), Vector2i(8, 5),
	],
	"inimigos": [
		Vector2i(4, 0), Vector2i(5, 0), Vector2i(6, 0),
		Vector2i(7, 0), Vector2i(8, 0), Vector2i(3, 0),
		Vector2i(9, 0), Vector2i(4, 1), Vector2i(8, 1),
	],
	"segredos": {
		Vector2i(6, 3): "marco_tombado",
	},
}


## --- Escarpa de Kernvalt ------------------------------------------------
## QUATRO NÍVEIS, UMA SUBIDA. A parede sobe em degraus até o topo, onde o
## inimigo espera, e a única rampa que vence o último lance é a língua de
## pedra do centro. É o irmão duro do Passo: lá a altura era opção, aqui é
## caminho obrigatório.
const ESCARPA := {
	"id": "escarpa",
	"nome": "Escarpa de Pedra Clara",
	"descricao": "O passo é embaixo. Isto aqui é o que olha para ele.",
	"bioma": "desfiladeiro",
	"mapa": [
		"22233333333",
		"22233333333",
		"11122222222",
		"11111111111",
		"...111.....",
		"...........",
		"...........",
	],
	"aliados": [
		Vector2i(4, 6), Vector2i(5, 6), Vector2i(6, 6),
		Vector2i(7, 6), Vector2i(8, 6), Vector2i(3, 6),
		Vector2i(9, 6), Vector2i(4, 5), Vector2i(8, 5),
	],
	"inimigos": [
		Vector2i(4, 0), Vector2i(5, 0), Vector2i(6, 0),
		Vector2i(7, 0), Vector2i(8, 0), Vector2i(3, 0),
		Vector2i(9, 0), Vector2i(4, 1), Vector2i(8, 1),
	],
	"segredos": {
		Vector2i(4, 4): "fenda_na_lingua",
	},
}


## --- Clareira de Elden --------------------------------------------------
## DUAS BOCAS, E UM CENTRO QUE VALE. O anel de árvores tem exatamente duas
## aberturas; dentro dele, um tronco caído forma uma plataforma a um degrau, e
## o regato que a contorna cobra 3 para quem quiser subir por fora.
##
## O centro elevado é o que distingue esta clareira do Pátio de Armas, e a
## distinção não é enfeite: os dois tinham a MESMA assinatura de terreno — a
## mesma proporção de custo e de bloqueio, um nível de altura só — e a suíte
## reprovou o par. Dois campos que se jogam igual não são dois campos.
const CLAREIRA := {
	"id": "clareira",
	"nome": "Clareira de Águas Claras",
	"descricao": "As árvores fizeram uma roda e não deixam ninguém ver dentro.",
	"bioma": "floresta",
	"mapa": [
		",,,,,,,,,,,",
		",,##,,,##,,",
		",#,,mmm,,#,",
		",#,~mmm~,#,",
		",#,,mmm,,#,",
		",,##,,,##,,",
		",,,,,,,,,,,",
	],
	"aliados": [
		Vector2i(3, 6), Vector2i(4, 6), Vector2i(5, 6),
		Vector2i(6, 6), Vector2i(7, 6), Vector2i(2, 6),
		Vector2i(8, 6), Vector2i(5, 5), Vector2i(1, 5),
	],
	"inimigos": [
		Vector2i(3, 0), Vector2i(4, 0), Vector2i(5, 0),
		Vector2i(6, 0), Vector2i(7, 0), Vector2i(2, 0),
		Vector2i(8, 0), Vector2i(5, 1), Vector2i(1, 1),
	],
	"segredos": {
		Vector2i(5, 3): "cerne_do_anel",
	},
}


## --- Docas da Aurora ----------------------------------------------------
## O campo do Porto da Aurora, no fiorde. **Pergunta do primeiro turno: pago 3
## para cortar a água gelada, ou dou a volta pelo passadiço do meio, que é o
## único chão firme entre os dois lados?**
##
## É o mapa mais CARO de atravessar do jogo (10 pontos de movimento contra 4 a
## 6 dos outros), e isso é a identidade dele: no Porto da Aurora a primeira
## rodada inteira é escolher por onde, e quem escolhe errado chega tarde.

const DOCA := {
	"id": "doca",
	"nome": "Docas da Aurora",
	"descricao": "A maré subiu por baixo das tábuas. O passadiço é um só.",
	"bioma": "porto",
	"mapa": [
		",,,.......,,,",
		",,,.......,,,",
		"~#~~#~~~#~~#~",
		"~~.........~~",
		"~#~~#~~~#~~#~",
		",,,.......,,,",
		",,,.......,,,",
	],
	"aliados": [
		Vector2i(3, 6), Vector2i(4, 6), Vector2i(5, 6),
		Vector2i(6, 6), Vector2i(7, 6), Vector2i(8, 6),
		Vector2i(9, 6), Vector2i(4, 5), Vector2i(8, 5),
	],
	"inimigos": [
		Vector2i(3, 0), Vector2i(4, 0), Vector2i(5, 0),
		Vector2i(6, 0), Vector2i(7, 0), Vector2i(8, 0),
		Vector2i(9, 0), Vector2i(4, 1), Vector2i(8, 1),
	],
	"segredos": {
		Vector2i(2, 3): "veio_dagua",
		Vector2i(10, 3): "veio_dagua",
	},
	"textos_de_segredo": {
		"veio_dagua": "Água doce, por baixo da salgada. O degelo ainda desce.",
	},
}

## --- Pinhal Branco ------------------------------------------------------
## O campo do Pinho Branco. **Pergunta do primeiro turno: que corredor entre os
## troncos não é uma armadilha?**
##
## É a MATA com um ingrediente a mais: lá os corredores eram de chão limpo;
## aqui o que separa os troncos é neve funda, que custa 2. Andar pelo corredor
## largo custa o dobro de andar colado nas árvores — e colado nas árvores só
## cabe um de cada vez.

const PINHAL := {
	"id": "pinhal",
	"nome": "Pinhal Branco",
	"descricao": "Troncos demais, e a neve funda esconde onde o chão acaba.",
	"bioma": "floresta",
	"mapa": [
		".....,.,.....",
		"..xx..x..xx..",
		".x#xx#x#xx#x.",
		"..x..x.x..x..",
		".x#xx#x#xx#x.",
		"..xx..x..xx..",
		".....,.,.....",
	],
	"aliados": [
		Vector2i(3, 6), Vector2i(4, 6), Vector2i(5, 6),
		Vector2i(6, 6), Vector2i(7, 6), Vector2i(8, 6),
		Vector2i(9, 6), Vector2i(4, 5), Vector2i(8, 5),
	],
	"inimigos": [
		Vector2i(3, 0), Vector2i(4, 0), Vector2i(5, 0),
		Vector2i(6, 0), Vector2i(7, 0), Vector2i(8, 0),
		Vector2i(9, 0), Vector2i(4, 1), Vector2i(8, 1),
	],
	"segredos": {
		Vector2i(6, 3): "laje_solta",
	},
	"textos_de_segredo": {
		"laje_solta": "Uma pinha caída, cheia de resina. Queima como lenha nova.",
	},
}

## --- Galeria do Veio ----------------------------------------------------
## O campo do Veio de Ferro. **Pergunta do primeiro turno: subo os patamares
## para ganhar altura, ou corro pelo fundo da galeria, que é plano e curto?**
##
## Três patamares em degrau único, como manda a regra: um 3 encostado num 1
## seria paredão. O poço a leste é ABISMO — não se pisa e não se atravessa —, e
## é ele que impede a volta pelo flanco de lá.

const VEIO := {
	"id": "veio",
	"nome": "Galeria do Veio",
	"descricao": "A galeria desce em patamares. O poço do lado leste não tem fundo.",
	"bioma": "mina",
	"mapa": [
		".............",
		".1111111111 .",
		".1222222221 .",
		".12333332 1..",
		".1222222221 .",
		".1111111111 .",
		".............",
	],
	"aliados": [
		Vector2i(3, 6), Vector2i(4, 6), Vector2i(5, 6),
		Vector2i(6, 6), Vector2i(7, 6), Vector2i(8, 6),
		Vector2i(9, 6), Vector2i(4, 5), Vector2i(8, 5),
	],
	"inimigos": [
		Vector2i(3, 0), Vector2i(4, 0), Vector2i(5, 0),
		Vector2i(6, 0), Vector2i(7, 0), Vector2i(8, 0),
		Vector2i(9, 0), Vector2i(4, 1), Vector2i(8, 1),
	],
	"segredos": {
		Vector2i(11, 3): "laje_solta",
	},
	"textos_de_segredo": {
		"laje_solta": "O veio aflora na parede. A pedra ainda guarda calor.",
	},
}

## --- Crosta de Enxofre --------------------------------------------------
## O campo do Enxofre Baixo. **Pergunta do primeiro turno: a crosta
## quebradiça, que custa 2, ou a beira das poças, que custa 3 e é o caminho
## curto?**
##
## O único campo do jogo em que os DOIS caminhos custam caro: não há rota de
## graça, só a escolha de qual preço pagar.

const ENXOFRE := {
	"id": "enxofre",
	"nome": "Crosta de Enxofre",
	"descricao": "A crosta range. Por baixo, a poça ferve devagar.",
	"bioma": "caldeira",
	"mapa": [
		".....,.,.....",
		"..x~~...~~x..",
		".~~~x~.~x~~~.",
		"..x~.....~x..",
		".~~~x~.~x~~~.",
		"..x~~...~~x..",
		".....,.,.....",
	],
	"aliados": [
		Vector2i(3, 6), Vector2i(4, 6), Vector2i(5, 6),
		Vector2i(6, 6), Vector2i(7, 6), Vector2i(8, 6),
		Vector2i(9, 6), Vector2i(4, 5), Vector2i(8, 5),
	],
	"inimigos": [
		Vector2i(3, 0), Vector2i(4, 0), Vector2i(5, 0),
		Vector2i(6, 0), Vector2i(7, 0), Vector2i(8, 0),
		Vector2i(9, 0), Vector2i(4, 1), Vector2i(8, 1),
	],
	"segredos": {
		Vector2i(6, 3): "veio_dagua",
	},
	"textos_de_segredo": {
		"veio_dagua": "Uma poça de água limpa, no meio do enxofre. Fria.",
	},
}

## --- Terraços de Cinza --------------------------------------------------
## O campo dos Terraços Cinza. **Pergunta do primeiro turno: subo os degraus de
## frente, ficando à vista no alto, ou contorno pela beira baixa, que é mais
## longa e coberta?**
##
## É o irmão da ESCARPA — mesma ideia de altura —, com a diferença que importa:
## aqui as bordas estão fechadas por pedra caída, então a volta pela beira
## existe mas é estreita. Na escarpa, o relevo era a única coisa.

const TERRACOS := {
	"id": "terracos",
	"nome": "Terraços de Cinza",
	"descricao": "A cinza assentou em degraus. Cada um é um passo de altura.",
	"bioma": "caldeira",
	"mapa": [
		".....,.,.....",
		".#1111#1111#.",
		".#122222221#.",
		"..123333321..",
		".#122222221#.",
		".#1111#1111#.",
		".....,.,.....",
	],
	"aliados": [
		Vector2i(3, 6), Vector2i(4, 6), Vector2i(5, 6),
		Vector2i(6, 6), Vector2i(7, 6), Vector2i(8, 6),
		Vector2i(9, 6), Vector2i(4, 5), Vector2i(8, 5),
	],
	"inimigos": [
		Vector2i(3, 0), Vector2i(4, 0), Vector2i(5, 0),
		Vector2i(6, 0), Vector2i(7, 0), Vector2i(8, 0),
		Vector2i(9, 0), Vector2i(4, 1), Vector2i(8, 1),
	],
	"segredos": {
		Vector2i(1, 3): "laje_solta",
		Vector2i(11, 3): "veio_dagua",
	},
	"textos_de_segredo": {
		"laje_solta": "Uma laje de cinza cozida, oca por baixo.",
		"veio_dagua": "Água de chuva, presa num degrau. Ainda limpa.",
	},
}

## --- Lago de Vidro ------------------------------------------------------
## O campo do Lago de Vidro. **Pergunta do primeiro turno: nenhuma — e é essa a
## resposta.**
##
## Não há coluna, não há degrau, não há corredor. Os dois lados se veem desde o
## primeiro quadro e a única decisão é a ordem em que se age. Existe de
## propósito: num jogo em que todo campo pergunta alguma coisa, UM campo que
## não pergunta nada é o que deixa o jogador sentir o que os outros cobravam
## dele. As quatro rachaduras com água são o único acidente, e dão a volta
## mais barata em troca de três casas a mais.

const VIDRO := {
	"id": "vidro",
	"nome": "Lago de Vidro",
	"descricao": "Obsidiana lisa até a borda. Não há atrás de quê.",
	"bioma": "caldeira",
	"mapa": [
		".............",
		".............",
		"....~...~....",
		"..~.......~..",
		"....~...~....",
		".............",
		".............",
	],
	"aliados": [
		Vector2i(3, 6), Vector2i(4, 6), Vector2i(5, 6),
		Vector2i(6, 6), Vector2i(7, 6), Vector2i(8, 6),
		Vector2i(9, 6), Vector2i(4, 5), Vector2i(8, 5),
	],
	"inimigos": [
		Vector2i(3, 0), Vector2i(4, 0), Vector2i(5, 0),
		Vector2i(6, 0), Vector2i(7, 0), Vector2i(8, 0),
		Vector2i(9, 0), Vector2i(4, 1), Vector2i(8, 1),
	],
	"segredos": {
		Vector2i(6, 3): "veio_dagua",
	},
	"textos_de_segredo": {
		"veio_dagua": "Uma rachadura funda, com água parada. Gelada.",
	},
}

## --- Base da Sentinela --------------------------------------------------
## O campo da Sentinela Rubra. **Pergunta do primeiro turno: que brecha do muro
## eu tomo, sabendo que não dá para trocar depois?**
##
## É a pergunta do COVIL — comprometer-se com uma garganta — desenhada em
## pedra lavrada em vez de rocha, e com um degrau de altura no muro. As duas
## aberturas vazias no muro são ABISMO: o chão cedeu ali, e não se passa.
##
## O MURO TEM UM DEGRAU, E NÃO DOIS, e isso não é gosto. A primeira versão o
## desenhou com altura 2 e o campo saiu PARTIDO: só se sobe um degrau por
## passo (`BattleGrid.DEGRAU_MAXIMO`), então a faixa do muro ficou inalcançável
## a partir das duas bordas, com 42 de 75 casas alcançáveis e os pontos de
## partida do meio ilhados. A cobrança do mapa pegou; a minha régua de autoria
## não, porque ela conferia bloqueio e não ALTURA. As duas foram consertadas.

const SENTINELA := {
	"id": "sentinela",
	"nome": "Base da Sentinela",
	"descricao": "O muro partiu em três brechas. A torre olha todas as três.",
	"bioma": "castelo",
	"mapa": [
		".....,.,.....",
		"..1111111 1..",
		".H1HH1H1HH1H.",
		"..1..1.1..1..",
		".H1HH1H1HH1H.",
		"..1111111 1..",
		".....,.,.....",
	],
	"aliados": [
		Vector2i(3, 6), Vector2i(4, 6), Vector2i(5, 6),
		Vector2i(6, 6), Vector2i(7, 6), Vector2i(8, 6),
		Vector2i(9, 6), Vector2i(4, 5), Vector2i(8, 5),
	],
	"inimigos": [
		Vector2i(3, 0), Vector2i(4, 0), Vector2i(5, 0),
		Vector2i(6, 0), Vector2i(7, 0), Vector2i(8, 0),
		Vector2i(9, 0), Vector2i(4, 1), Vector2i(8, 1),
	],
	"segredos": {
		Vector2i(6, 3): "laje_solta",
	},
	"textos_de_segredo": {
		"laje_solta": "Uma pedra da sentinela, com a marca de quem a ergueu.",
	},
}

const MAPAS := {
	"vaelthar": VAELTHAR,
	"mareviva": MAREVIVA,
	"passo": PASSO,
	"mata": MATA,
	"covil": COVIL,
	"geleira": GELEIRA,
	"muralha": MURALHA,
	"patio": PATIO,
	"salao": SALAO,
	"vila": VILA,
	"porto": PORTO,
	"salina": SALINA,
	"turfeira": TURFEIRA,
	"mina": MINA,
	"cripta": CRIPTA,
	"caldeira": CALDEIRA,
	"jardim": JARDIM,
	"estrada": ESTRADA,
	"escarpa": ESCARPA,
	"clareira": CLAREIRA,
	## Os sete das sete cidades que nao tinham onde lutar (29/10/2026).
	"doca": DOCA,
	"pinhal": PINHAL,
	"veio": VEIO,
	"enxofre": ENXOFRE,
	"terracos": TERRACOS,
	"vidro": VIDRO,
	"sentinela": SENTINELA,
}

## Ordem estável de apresentação. `MAPAS.keys()` já é estável em GDScript, mas
## depender disso amarra a ordem de exibição à ordem de escrita do dicionário,
## e um dia alguém reordena o dicionário por gosto e a lista de seleção muda
## junto sem ninguém pedir.
## A ordem é a do MUNDO, e não a de escrita: ela segue as regiões do
## `MundoMapa`, de Selane até a Caldeira. Quem abrir a lista de campos vê o
## roteiro na ordem em que ele se atravessa.
const ORDEM := [
	"porto", "vila", "estrada", "vaelthar", "mata", "clareira",
	"turfeira", "mareviva", "salina", "passo", "escarpa", "covil",
	"mina", "muralha", "patio", "jardim", "salao", "cripta",
	"geleira", "caldeira",
	## Os sete campos de 29/10/2026, na ordem do mundo: os tres dos Fiordes e
	## os quatro do Veu Rubro. Sete cidades tinham vila, loja e morador e NAO
	## tinham onde lutar — o trabalho parou no meio do terceiro mapa.
	"doca", "pinhal", "veio",
	"enxofre", "terracos", "vidro", "sentinela",
]

## O último mapa que `obter()` devolveu.
##
## Existe por uma razão específica: quem monta o cenário em 3D é o
## TerrainBuilder, e ele recebe só a BattleGrid — que é feita de Vector2i e não
## sabe em que lugar do mundo ela fica. Sem isto, o construtor não teria como
## saber se está montando uma cisterna ou uma geleira, e a cena que amarra os
## dois é arquivo compartilhado.
##
## A alternativa correta a longo prazo está no relatório: a cena injeta o mapa
## no construtor. Enquanto isso não existe, este campo é a ponte, e ela é
## segura porque `iniciar()` chama `obter()` imediatamente antes de `construir()`.
static var _ativo: Dictionary = VAELTHAR


## Mapas de batalha montados NA HORA, fora da tabela fixa: id -> mapa.
##
## Existe para a batalha de masmorra (cliente, 22/09/2026: "quando eu encontrar
## os inimigos eu nao vou ser teleportado para outra area, a batalha acontece no
## mesmo local"). O mapa e o da propria masmorra, com o grupo onde o jogador
## estava e os inimigos do lado do bicho — ver `VilaCena.mapa_de_batalha`. Ele
## entra por aqui para a batalha continuar lendo mapa pelo mesmo `obter`, sem
## saber de onde ele veio.
static var _extras := {}


static func registrar(id: String, mapa: Dictionary) -> void:
	_extras[id] = mapa


static func obter(id: String) -> Dictionary:
	var escolhido := id
	## Atalho de desenvolvimento: `-- --mapa covil` troca o campo sem editar a
	## cena. É o que permite capturar cada cenário pelo harness enquanto a
	## escolha de mapa ainda estiver fixa no código da cena.
	var forcado := _forcado()
	if forcado != "" and MAPAS.has(forcado):
		escolhido = forcado
	_ativo = MAPAS.get(escolhido, _extras.get(escolhido, VAELTHAR))
	return _ativo


## O mapa que está em campo agora.
## Qual id o jogo deve carregar: o pedido, ou o forçado por linha de comando.
##
## Existe separado de `obter()` porque a CENA precisa saber o id ANTES de
## montar a batalha — ela passa o id adiante, e quem carrega é a batalha.
## Sem isto a cena passaria "vaelthar" e `obter` trocaria por baixo, o que
## funciona mas deixa a cena mentindo sobre o que pediu.
static func id_escolhido(padrao: String) -> String:
	var forcado := _forcado()
	if forcado != "" and MAPAS.has(forcado):
		return forcado
	return padrao if MAPAS.has(padrao) else "vaelthar"


static func ativo() -> Dictionary:
	return _ativo


static func existe(id: String) -> bool:
	return MAPAS.has(id) or _extras.has(id)


static func _forcado() -> String:
	var args := OS.get_cmdline_user_args()
	var i := args.find("--mapa")
	if i >= 0 and i + 1 < args.size() and not String(args[i + 1]).begins_with("--"):
		return String(args[i + 1])
	return ""
