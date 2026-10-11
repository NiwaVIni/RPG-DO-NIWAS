class_name TerrainBuilder
extends Node3D

## Constrói o campo de batalha em 3D a partir da BattleGrid.
##
## É a ponte entre a grade (que só sabe de Vector2i) e o mundo (que só sabe de
## Vector3). Toda conversão célula↔mundo passa por aqui — nenhum outro arquivo
## deve saber quanto vale um tile em metros.
##
## A construção do PISO é por tile, não uma malha só. Fica mais caro que unir
## tudo, mas permite acender, apagar e destacar um tile individual — que é
## metade da linguagem visual de um jogo tático.
##
## ## O que é malha e o que é instância
##
## O manual do Godot 4.7 separa as ferramentas por para que serve cada uma, e
## este arquivo segue a separação à risca:
##
##   - **SurfaceTool** para toda peça de cenário nova (árvore, estalagmite,
##     junco, lasca de gelo). É "um pouco mais lento que ArrayMesh, porém com
##     interface amigável, e gera normal e índice sozinho" — e como cada peça é
##     montada UMA vez por batalha, o custo não aparece em lugar nenhum.
##   - **ImmediateMesh não aparece aqui.** Ele reconstrói a geometria a cada
##     mudança e só se paga quando a malha muda todo quadro. Cenário não muda.
##   - **MultiMesh** para tudo que se repete: o mato do chão, os terraços do
##     vale, as serras do horizonte, o bosque em volta da mata. Milhares de
##     cópias numa chamada de desenho só.
##
## E a limitação do MultiMesh é o que decide COMO ele é usado: **não existe
## culling por instância** — o conjunto inteiro é desenhado ou não é. Por isso
## nada aqui joga o mapa inteiro num MultiMesh só. O tapete de chão é dividido
## em QUADRANTES (`_REGIOES`), de forma que a câmera olhando um canto do campo
## descarta os outros três; e o que é deliberadamente indivisível — as serras
## do horizonte — é indivisível porque essas silhuetas estão sempre todas em
## quadro ao mesmo tempo, e ali dividir só multiplicaria chamada de desenho sem
## descartar nada.

## Lado do tile em unidades de mundo.
const TILE := 1.0
## Altura de um degrau. Baixo de propósito: degrau alto vira parede e esconde
## quem está atrás.
##
## Encolheu de 0,42 quando a câmera deixou de ser isométrica. Medida na
## referência, a parede de um degrau ocupa cerca de um quinto da largura do
## tile; com 0,42 num tile de 1,0 ela ocupava quase metade, e o campo lia como
## uma pilha de caixas em vez de chão acidentado. O degrau continua existindo —
## ele é regra de jogo, não enfeite —, só parou de gritar.
const DEGRAU := 0.26
## Quanto o tile desce abaixo do próprio topo. Fino de propósito: com bloco
## grosso a câmera enxerga o fundo das frestas e o piso vira um monte de cubos
## soltos em vez de chão. A profundidade da borda do mapa quem dá é a
## plataforma de sustentação, não o tile.
const ESPESSURA := 0.55

## Vão entre tiles. É o que desenha a grade sem eu precisar riscar linha —
## estreito, senão a fresta compete com o piso em vez de só separá-lo.
const JUNTA := 0.012

## Em quantas faixas o campo é dividido por eixo para os MultiMesh de chão.
## Dois por eixo dá quatro regiões: o bastante para a câmera descartar três
## quartos do tapete quando fecha num canto, e pouco o bastante para não virar
## uma pilha de MultiMesh de dez instâncias cada.
const _REGIOES := 2

## Teto de VOLUME de qualquer peça em cima do tabuleiro: altura vezes largura.
##
## Este número é a regra de estilo do projeto virada em restrição de geometria.
## A leitura do jogo é SPRITE 2D SOBRE CENÁRIO 3D: quem tem de ser lido é a
## pessoa, e o cenário é o palco. Uma unidade tem cerca de 1,58 de altura, e a
## câmera gira 360° — então toda peça dentro do campo passa por trás de alguém
## em algum ângulo.
##
## É teto de VOLUME e não de altura porque as duas primeiras versões erraram
## justamente aí. Coluna de trinta centímetros de raio com dois metros de altura
## não esconde ninguém: o corpo aparece dos dois lados dela. Copa de árvore com
## um metro e vinte de largura e a MESMA altura esconde uma unidade inteira. O
## que decide não é subir — é ocupar largura enquanto sobe.
##
## Vale para o que fica DENTRO do campo. Fora dele — o bosque em volta, as
## serras, os terraços — não há ninguém para esconder e o teto não se aplica.
const TETO_DENTRO := 2.2

## O TETO DE ARENA DO GUIA, em unidades de mundo.
##
## `02-Conhecimento/Guia-de-Estilo-Cenarios.md` §6, armadilha 2: nenhum
## obstaculo de arena passa de **0,8 H**, e 1 H e 1,31 unidades. Acima disso a
## peca esconde um personagem e o jogador perde a propria unidade atras do
## cenario.
##
## **Ele NAO substitui o `TETO_DENTRO` logo acima, soma-se a ele.** Os dois
## dizem coisas diferentes e as duas sao verdade: o de cima e sobre VOLUME
## (coluna fina e alta nao esconde, copa larga e alta esconde) e nasceu de
## captura; este e um teto liso que o guia fixa e o cliente le. Apagar o
## primeiro para por o segundo jogaria fora o raciocinio que o produziu.
##
## Medido em 09/10/2026, antes deste teto: arvore de **0,90 H** em mata,
## clareira, turfeira e jardim, coluna de **0,82 H** em outros seis campos.
## Nenhum deles passava do teto de volume — por isso ele sozinho nao bastava.
const TETO_ARENA := 0.80 * 1.31

static var _alto_natural := {}

## A peca de bloqueio mais alta que este campo colocou, em unidades de mundo e
## medida DO PISO PARA CIMA — que e a altura que esconde um personagem.
##
## Existe porque ninguem de fora consegue medir isto sem errar. Tentei por
## `MultiMesh.get_instance_transform` numa ferramenta e ela devolveu tudo com
## escala 1: a tabela inteira de alturas que eu tinha era a caixa da MALHA, e
## nao a peca em campo. Quem sabe a altura e quem escolheu a escala, entao e ele
## que responde. Ver `tools/MedeCenarioDeBatalha.gd`.
var _bloqueio_mais_alto := 0.0
var _bloqueio_sem_teto := 0.0
var _bloqueio_largura := 0.0


## A altura da peca de bloqueio mais alta deste campo, em unidades de mundo.
## Zero quando o campo nao tem nenhuma. Divida por `1.31` para ler em H.
func altura_do_bloqueio() -> float:
	return _bloqueio_mais_alto


## A medida da peca mais alta: largura, altura, e a altura que ela TERIA sem o
## `TETO_ARENA`. Os tres juntos porque a pergunta util e a razao entre eles.
##
## Existe por uma leitura que nenhum dos cinco numeros do guia pega: cortar a
## altura sem mexer na largura transforma o cone da arvore num disco, e
## floresta feita de arbusto e um defeito diferente do que o teto conserta.
## Numero nenhum reprova isso; quem viu foi o olho na captura.
func medida_do_bloqueio() -> Dictionary:
	return {
		"largura": _bloqueio_largura,
		"altura": _bloqueio_mais_alto,
		"altura_sem_teto": _bloqueio_sem_teto,
	}

## --- Biomas -------------------------------------------------------------
##
## O que muda de um campo para outro, e por que está aqui e não no mapa: o
## desenho ASCII diz a GEOGRAFIA (o que custa quanto, o que bloqueia, quem está
## em cima de quê) e isso é regra de jogo. O bioma diz a MATÉRIA de que aquela
## geografia é feita, e isso é desenho. Separar os dois é o que deixa redesenhar
## uma cisterna sem escolher a cor da água, e repintar a cisterna sem mexer numa
## casa sequer.
##
## Chaves de cada bioma:
##   piso        "pedra" ou "gelo" — que textura a laje usa
##   laje / escombro / parede / coluna     cor base
##   musgo_a / musgo_b                     pedra e vegetação do musgo
##   agua_a / agua_b                       fundo e brilho da água
##   bloqueio    forma das casas de coluna: coluna, arvore, estalagmite, rocha
##   tapete      adorno de chão: cacos, junco, samambaia, seixo, lasca
##   entorno     o que existe fora da grade: vale, planicie, mata, gruta
##   macico      se verdadeiro, o abismo é ROCHA MACIÇA em vez de buraco
##   ceu         [alto, horizonte, chão no horizonte, chão no fundo]
##   nevoa / nevoa_forca / ambiente        clima
##   anel        cor da rocha do entorno
const BIOMAS := {
	## Vaelthar. A referência: fim de tarde quente sobre pedra fria.
	"ruina": {
		"piso": "pedra",
		"laje": Color(0.52, 0.51, 0.48),
		"musgo_a": Color(0.44, 0.45, 0.41), "musgo_b": Color(0.31, 0.42, 0.24),
		"escombro": Color(0.46, 0.43, 0.40),
		"agua_a": Color(0.16, 0.28, 0.33), "agua_b": Color(0.45, 0.68, 0.72),
		"parede": Color(0.34, 0.33, 0.31), "coluna": Color(0.60, 0.58, 0.53),
		"bloqueio": "coluna", "tapete": "cacos", "entorno": "vale", "macico": false,
		"alto_bloqueio": 1.35,
		"ceu": [Color(0.13, 0.20, 0.44), Color(0.94, 0.68, 0.44),
			Color(0.27, 0.24, 0.27), Color(0.08, 0.08, 0.11)],
		"nevoa": Color(0.62, 0.55, 0.52), "nevoa_forca": 0.011, "ambiente": 0.98,
		"anel": Color(0.36, 0.33, 0.34),
	},
	## Maréviva. Tudo molhado: a luz vem do céu encoberto e volta da água.
	"alagado": {
		"piso": "pedra",
		"laje": Color(0.45, 0.48, 0.47),
		"musgo_a": Color(0.36, 0.42, 0.40), "musgo_b": Color(0.22, 0.40, 0.31),
		"escombro": Color(0.40, 0.43, 0.41),
		"agua_a": Color(0.07, 0.19, 0.23), "agua_b": Color(0.34, 0.62, 0.62),
		"parede": Color(0.26, 0.30, 0.30), "coluna": Color(0.48, 0.52, 0.49),
		"bloqueio": "coluna", "tapete": "junco", "entorno": "vale", "macico": false,
		"alto_bloqueio": 1.35,
		"ceu": [Color(0.10, 0.16, 0.26), Color(0.46, 0.54, 0.53),
			Color(0.15, 0.19, 0.20), Color(0.04, 0.06, 0.07)],
		"nevoa": Color(0.40, 0.49, 0.49), "nevoa_forca": 0.021, "ambiente": 0.86,
		"anel": Color(0.27, 0.31, 0.31),
	},
	## Kernvalt. Rocha seca de meio-dia alto: sombra curta e dura.
	"desfiladeiro": {
		"piso": "pedra",
		"laje": Color(0.58, 0.49, 0.38),
		"musgo_a": Color(0.50, 0.43, 0.33), "musgo_b": Color(0.42, 0.41, 0.25),
		"escombro": Color(0.53, 0.45, 0.36),
		"agua_a": Color(0.19, 0.31, 0.33), "agua_b": Color(0.52, 0.68, 0.68),
		"parede": Color(0.37, 0.29, 0.23), "coluna": Color(0.61, 0.51, 0.40),
		"bloqueio": "rocha", "tapete": "seixo", "entorno": "planicie", "macico": false,
		"alto_bloqueio": 1.25,
		"ceu": [Color(0.20, 0.30, 0.55), Color(0.88, 0.74, 0.53),
			Color(0.33, 0.25, 0.19), Color(0.10, 0.08, 0.08)],
		"nevoa": Color(0.72, 0.61, 0.48), "nevoa_forca": 0.008, "ambiente": 1.06,
		"anel": Color(0.45, 0.36, 0.28),
	},
	## Orvalho. Sub-bosque: verde escuro, névoa espessa, pouca distância.
	"floresta": {
		"piso": "pedra",
		"laje": Color(0.37, 0.34, 0.27),
		"musgo_a": Color(0.30, 0.30, 0.23), "musgo_b": Color(0.19, 0.35, 0.18),
		"escombro": Color(0.35, 0.30, 0.23),
		"agua_a": Color(0.09, 0.18, 0.16), "agua_b": Color(0.30, 0.50, 0.40),
		"parede": Color(0.25, 0.22, 0.17), "coluna": Color(0.31, 0.25, 0.19),
		"bloqueio": "arvore", "tapete": "samambaia", "entorno": "mata", "macico": false,
		"alto_bloqueio": 1.05,
		"ceu": [Color(0.07, 0.13, 0.15), Color(0.33, 0.41, 0.26),
			Color(0.11, 0.14, 0.10), Color(0.03, 0.05, 0.04)],
		"nevoa": Color(0.30, 0.38, 0.30), "nevoa_forca": 0.024, "ambiente": 0.95,
		"anel": Color(0.20, 0.26, 0.18),
	},
	## Covil. Sem céu: a única luz é a que entra pelas fendas do teto.
	"caverna": {
		"piso": "pedra",
		"laje": Color(0.34, 0.33, 0.35),
		"musgo_a": Color(0.30, 0.31, 0.33), "musgo_b": Color(0.21, 0.33, 0.31),
		"escombro": Color(0.37, 0.35, 0.35),
		"agua_a": Color(0.05, 0.12, 0.16), "agua_b": Color(0.26, 0.46, 0.54),
		"parede": Color(0.22, 0.21, 0.23), "coluna": Color(0.41, 0.40, 0.43),
		"bloqueio": "estalagmite", "tapete": "seixo", "entorno": "gruta", "macico": true,
		"alto_bloqueio": 1.30,
		## O céu da caverna não é preto, e a primeira versão dele era — o
		## resultado foi uma tela em que só as unidades apareciam. A luz de
		## ambiente deste projeto vem DO CÉU (`AMBIENT_SOURCE_SKY`): céu preto
		## é ambiente zero, e ambiente zero num campo sem sol direto é breu. O
		## tom aqui é ardósia fria — lê como pedra sem luz e ainda devolve o
		## bastante para o relevo do chão existir.
		"ceu": [Color(0.06, 0.07, 0.11), Color(0.13, 0.14, 0.18),
			Color(0.09, 0.09, 0.11), Color(0.04, 0.04, 0.05)],
		"nevoa": Color(0.13, 0.15, 0.19), "nevoa_forca": 0.030, "ambiente": 0.92,
		"anel": Color(0.18, 0.17, 0.19),
	},
	## --- As grutas das masmorras (17/09/2026) ---------------------------
	##
	## Quatro paletas so de masmorra, e nenhuma mexe na `caverna`, que e a do
	## campo de batalha do covil. Vem da referencia de gruta que o cliente
	## mandou: rocha continua e manchada no chao, na parede e no paredao
	## (`"rocha": true`, ver `_tex_pedra`), luz baixa e nevoa escura comendo as
	## bordas do quadro. A parede e mais CLARA que o chao, como nas fotos — e o
	## contraste entre os dois que diz onde a gruta acaba.
	##
	## A cor de cada uma vem da pintura do bioma dela no mapa-mundi, e nao de
	## gosto: verde-cinza no litoral de Valeclaro, areia nas Escarpas de Ambar,
	## gelo nos Fiordes e cinza avermelhada no Veu Rubro. Quem desce numa
	## masmorra tem de reconhecer a regiao de onde veio.
	## Valeclaro: a gruta das fotos, cinza-esverdeada.
	"gruta_verde": {
		"piso": "pedra", "rocha": true,
		"laje": Color(0.30, 0.34, 0.31),
		"musgo_a": Color(0.28, 0.31, 0.29), "musgo_b": Color(0.26, 0.29, 0.26),
		"escombro": Color(0.32, 0.37, 0.33),
		"agua_a": Color(0.05, 0.12, 0.14), "agua_b": Color(0.24, 0.44, 0.46),
		"parede": Color(0.50, 0.54, 0.50), "coluna": Color(0.56, 0.59, 0.55),
		"bloqueio": "estalagmite", "tapete": "", "entorno": "gruta", "macico": true,
		"alto_bloqueio": 1.45,
		"ceu": [Color(0.05, 0.06, 0.06), Color(0.12, 0.14, 0.13), Color(0.08, 0.09, 0.09), Color(0.03, 0.03, 0.03)],
		"nevoa": Color(0.08, 0.10, 0.09), "nevoa_forca": 0.045, "ambiente": 0.70,
		"anel": Color(0.42, 0.46, 0.42),
	},
	## Ambar: arenito da necropole, rocha cor de areia.
	"gruta_areia": {
		"piso": "pedra", "rocha": true,
		"laje": Color(0.36, 0.32, 0.26),
		"musgo_a": Color(0.33, 0.29, 0.24), "musgo_b": Color(0.31, 0.27, 0.22),
		"escombro": Color(0.39, 0.35, 0.28),
		"agua_a": Color(0.10, 0.10, 0.08), "agua_b": Color(0.36, 0.34, 0.26),
		"parede": Color(0.58, 0.52, 0.42), "coluna": Color(0.62, 0.56, 0.46),
		"bloqueio": "estalagmite", "tapete": "", "entorno": "gruta", "macico": true,
		"alto_bloqueio": 1.45,
		"ceu": [Color(0.07, 0.06, 0.05), Color(0.16, 0.13, 0.10), Color(0.10, 0.08, 0.07), Color(0.03, 0.03, 0.02)],
		"nevoa": Color(0.12, 0.10, 0.08), "nevoa_forca": 0.045, "ambiente": 0.70,
		"anel": Color(0.48, 0.43, 0.35),
	},
	## Fiordes: a forja embaixo da geleira, rocha azulada.
	"gruta_gelo": {
		"piso": "pedra", "rocha": true,
		"laje": Color(0.30, 0.34, 0.38),
		"musgo_a": Color(0.28, 0.31, 0.35), "musgo_b": Color(0.26, 0.29, 0.32),
		"escombro": Color(0.32, 0.37, 0.41),
		"agua_a": Color(0.06, 0.14, 0.22), "agua_b": Color(0.34, 0.54, 0.68),
		"parede": Color(0.54, 0.60, 0.66), "coluna": Color(0.62, 0.68, 0.74),
		"bloqueio": "estalagmite", "tapete": "", "entorno": "gruta", "macico": true,
		"alto_bloqueio": 1.45,
		"ceu": [Color(0.05, 0.06, 0.08), Color(0.12, 0.15, 0.19), Color(0.08, 0.09, 0.11), Color(0.03, 0.03, 0.04)],
		"nevoa": Color(0.09, 0.11, 0.14), "nevoa_forca": 0.045, "ambiente": 0.70,
		"anel": Color(0.44, 0.50, 0.56),
	},
	## Veu Rubro: a cidadela escavada na rocha do vulcao.
	"gruta_rubra": {
		"piso": "pedra", "rocha": true,
		"laje": Color(0.30, 0.25, 0.24),
		"musgo_a": Color(0.28, 0.23, 0.22), "musgo_b": Color(0.26, 0.21, 0.20),
		"escombro": Color(0.32, 0.27, 0.26),
		"agua_a": Color(0.20, 0.06, 0.03), "agua_b": Color(0.70, 0.30, 0.12),
		"parede": Color(0.50, 0.40, 0.37), "coluna": Color(0.56, 0.45, 0.41),
		"bloqueio": "estalagmite", "tapete": "", "entorno": "gruta", "macico": true,
		"alto_bloqueio": 1.45,
		"ceu": [Color(0.07, 0.04, 0.04), Color(0.16, 0.09, 0.08), Color(0.10, 0.06, 0.05), Color(0.03, 0.02, 0.02)],
		"nevoa": Color(0.12, 0.07, 0.06), "nevoa_forca": 0.045, "ambiente": 0.70,
		"anel": Color(0.40, 0.32, 0.30),
	},
	## Ashkval. O oposto do covil: luz demais, vinda de todo lado.
	"gelo": {
		"piso": "gelo",
		"laje": Color(0.74, 0.80, 0.85),
		"musgo_a": Color(0.63, 0.67, 0.71), "musgo_b": Color(0.49, 0.58, 0.62),
		"escombro": Color(0.82, 0.85, 0.89),
		"agua_a": Color(0.09, 0.26, 0.39), "agua_b": Color(0.42, 0.68, 0.82),
		"parede": Color(0.47, 0.54, 0.61), "coluna": Color(0.70, 0.78, 0.84),
		"bloqueio": "rocha", "tapete": "lasca", "entorno": "planicie", "macico": false,
		"alto_bloqueio": 1.15,
		"ceu": [Color(0.30, 0.45, 0.68), Color(0.84, 0.88, 0.93),
			Color(0.56, 0.61, 0.67), Color(0.21, 0.26, 0.33)],
		"nevoa": Color(0.79, 0.84, 0.89), "nevoa_forca": 0.016, "ambiente": 1.26,
		"anel": Color(0.60, 0.66, 0.72),
	},

	## --- As paletas do mundo maior ------------------------------------------
	##
	## As seis de cima nasceram uma por campo, quando havia seis campos. Estas
	## nasceram por REGIÃO, que é outra lógica: dois campos da mesma mata devem
	## parecer a mesma mata, e é por isso que a regra de "um bioma por campo"
	## saiu do teste (ver `CenariosTests`).
	##
	## Nenhuma delas precisou de código de malha novo. O construtor já sabe
	## desenhar quatro formas de bloqueio (coluna, árvore, estalagmite, rocha),
	## cinco adornos de chão e quatro entornos; o que muda daqui para baixo é
	## COR, CÉU e a combinação dos três. Foi decisão consciente: uma paleta nova
	## custa dez linhas e não pode quebrar nada, enquanto uma forma nova mexe em
	## geometria compartilhada por todos os campos.

	## Castelo de Aurethis. Pedra clara lavada, salão alto, luz que entra pelas
	## frestas altas e não aquece nada. O oposto de Vaelthar: lá a pedra está
	## caída e quente, aqui está de pé e fria.
	"castelo": {
		"piso": "pedra",
		"laje": Color(0.62, 0.60, 0.58),
		"musgo_a": Color(0.53, 0.52, 0.50), "musgo_b": Color(0.36, 0.40, 0.30),
		"escombro": Color(0.55, 0.53, 0.50),
		"agua_a": Color(0.12, 0.19, 0.28), "agua_b": Color(0.38, 0.52, 0.66),
		"parede": Color(0.41, 0.40, 0.39), "coluna": Color(0.71, 0.69, 0.65),
		"bloqueio": "coluna", "tapete": "cacos", "entorno": "vale", "macico": true,
		"alto_bloqueio": 1.70,
		## Colunas ALTAS e abismo MACIÇO: dentro de um salão não há buraco no
		## chão nem horizonte — o que não é piso é parede.
		"ceu": [Color(0.10, 0.12, 0.20), Color(0.44, 0.42, 0.46),
			Color(0.22, 0.21, 0.24), Color(0.07, 0.07, 0.10)],
		"nevoa": Color(0.44, 0.43, 0.46), "nevoa_forca": 0.013, "ambiente": 0.86,
		"anel": Color(0.38, 0.37, 0.36),
	},

	## --- Onde MORA gente ------------------------------------------------------
	##
	## As quatro abaixo sao as paletas de POVOADO, e o que as separa das de cima
	## nao e cor: e o bloqueio, que aqui e `casa`. Num campo de batalha o que
	## impede a passagem e ruina, arvore ou pedra — coisa que ninguem pos ali de
	## proposito. Numa vila o que impede a passagem e CASA, e a diferenca conta
	## historia: uma praca cercada de colunas quebradas e um lugar abandonado, e
	## este tem moradores conversando dentro dele.
	##
	## A `vila` ja existia e NUNCA foi usada. `_escolher_bioma` so sabia
	## perguntar a `TerrainMaps`, que e o catalogo dos CAMPOS, e nenhum campo a
	## declara; a cena de vila caia calada no bioma padrao, que e ruina. Era
	## exatamente por isso que as casas da praca sairam como colunas quebradas —
	## o bioma certo estava escrito e ninguem o escolhia. O conserto e
	## `definir_bioma`, mais abaixo.

	## O MAPA-MUNDI. A ilha vista de cima: mar, mata, trilha de terra.
	##
	## Medido no video de referencia e na imagem que o cliente mandou: o mar
	## ocupa quase metade do quadro e e ESCURO e azul-esverdeado; a mata e a
	## massa de valor medio; e a trilha de terra e a unica coisa clara, um risco
	## bege atravessando o verde. E essa trilha que o olho segue — sem ela a
	## ilha e uma mancha, e com ela vira um lugar com caminhos.
	##
	## `piso: "campo"` liga o chao continuo (ver `_chao_continuo`). Num mapa de
	## trinta e seis por vinte e quatro a repeticao por tile seria devastadora:
	## a mesma moita de grama aparecendo oitocentas vezes no mesmo lugar de cada
	## quadrado.
	## O MUNDO. Paleta reescrita contra o video, e a mudanca e uma so: **claro**.
	##
	## Medi as duas imagens do mesmo jeito (agrupamento de cor, com o branco da
	## nuvem servindo de referencia porque o video e foto de monitor):
	##
	##   |            | referencia | o que estava aqui |
	##   | mar        | luma 0,55  | luma 0,15         |
	##   | mata       | luma 0,38  | luma 0,07         |
	##   | campo      | luma 0,71  | luma 0,24         |
	##
	## Uma mata a sete centesimos nao e mata escura: e preto. A ilha lia como
	## uma crosta sobre agua preta, e nenhum detalhe que eu acrescentasse ia
	## aparecer ali dentro — porque o problema nao era falta de detalhe, era que
	## nao havia luz para ele existir. Um mapa-mundi de JRPG e um MAPA PINTADO:
	## claro, de contraste baixo, lido de longe.
	##
	## Os numeros aqui sao os CALIBRADOS contra a captura, nao os medidos: o
	## shader de PS1 do projeto nao devolve o albedo na tela. Mesma advertencia
	## das paletas de povoado logo abaixo.
	"mundo": {
		"piso": "campo",
		## Segunda volta da calibragem. A primeira, claro demais, saiu num azul
		## de desenho animado — mar em luma 0,78 contra 0,55 da referencia — e o
		## verde virou limao. O corte e de trinta por cento no valor e um tanto
		## na saturacao: um mapa pintado e CLARO e SEM COR FORTE, e as duas
		## coisas andam juntas. Sem o corte de saturacao, so escurecer teria
		## trocado o desenho animado por um desenho animado sombrio.
		"laje": Color(0.44, 0.38, 0.28),
		"musgo_a": Color(0.25, 0.30, 0.19), "musgo_b": Color(0.32, 0.38, 0.24),
		"escombro": Color(0.47, 0.44, 0.35),
		"agua_a": Color(0.21, 0.30, 0.35), "agua_b": Color(0.30, 0.40, 0.45),
		"parede": Color(0.44, 0.42, 0.35), "coluna": Color(0.23, 0.26, 0.17),
		"bloqueio": "arvore", "tapete": "samambaia", "entorno": "oceano",
		## A copa VOLTOU a caber na propria celula.
		##
		## O 1,55 foi acertado contra uma lente a quarenta e dois, onde a arvore
		## tinha meia duzia de pixels e a mata so existia se as copas se
		## tocassem. Com a lente a vinte e um a mesma copa virou um brocolis do
		## tamanho de uma casa, e no video as arvores sao MUITAS e PEQUENAS, com
		## grama aparecendo entre elas. O 1,15 e o que fecha a massa de longe
		## sem virar bola de perto.
		"macico": false, "alto_bloqueio": 0.92, "largo_bloqueio": 1.15,
		## So o mapa-mundi tem costa irregular. Ver `_empurrao_da_costa`: num
		## campo de batalha o desenho do chao TEM de bater com a celula, porque
		## e contra ele que o jogador conta passo.
		"costa_irregular": true,
		"ceu": [Color(0.42, 0.58, 0.80), Color(0.78, 0.84, 0.86),
			Color(0.52, 0.58, 0.58), Color(0.30, 0.36, 0.38)],
		"nevoa": Color(0.66, 0.74, 0.78), "nevoa_forca": 0.004, "ambiente": 1.32,
		"anel": Color(0.44, 0.54, 0.58),
	},

	## --- OS POVOADOS -------------------------------------------------------
	##
	## As quatro paletas abaixo foram REESCRITAS com cores medidas no video, e a
	## mudanca e uma so, repetida quatro vezes: **o chao escureceu e a parede
	## clareou**.
	##
	## Medido: rua 0,24 / 0,20 / 0,20 e parede de predio 0,53 / 0,53 / 0,49. A
	## versao anterior tinha laje 0,60 e parede 0,44 — ou seja, a relacao
	## INVERTIDA. Com o chao mais claro que a arquitetura, a casa desaparecia no
	## calcamento e a rua virava o assunto da tela; e por isso que a praca lia
	## como um patio vazio com blocos, por mais detalhe que as casas ganhassem.
	##
	## `piso: "rua"` liga os dois calcamentos: "." vira paralelepipedo e "," vira
	## passeio de laje. Ver `_mat_musgo`.
	##
	## ## As cores aqui NAO sao as medidas; sao as CALIBRADAS
	##
	## A rua da referencia esta em 0,24 e a pedra aqui esta escrita em 0,15. Nao
	## e engano: o shader de PS1 do projeto nao devolve o albedo na tela, e a
	## diferenca e grande — com a pedra escrita em 0,32 a captura media 0,47.
	## Nem o ambiente nem a nevoa nem o ceu mudam isso; o valor de tela e o que
	## se mede, e foi contra ele que estes numeros foram acertados.
	##
	## Escrever a medida do video aqui e confiar que ela chega igual do outro
	## lado seria o mesmo erro de sempre: acreditar no estado em vez de olhar a
	## tela. Quem mexer nestes numeros mede de novo com `--snap`.

	## Ravena. Terra batida e telha de barro: fim de tarde de lugar onde mora
	## gente. E o unico bioma quente do jogo em que a pedra nao esta caida.
	## --- As vilas CLARAS (18/09/2026) ------------------------------------
	##
	## As sete paletas de povoado abaixo foram CLAREADAS pela foto de rua que o
	## cliente mandou, e o numero e medido nela: calcada ~0,46, calcamento ~0,36,
	## fachada de pedra ~0,64, telha de barro ~0,50 (valor HSV). A medida antiga,
	## do video, punha a rua a 0,17 — a cidade saia de noite ao meio-dia. Cada
	## paleta subiu so no VALOR, com o matiz dela: o deserto continua areia, a
	## neve continua fria e a cinza continua cinza, que e o que as pinturas do
	## mapa-mundi mostram de cada regiao.
	"vila": {
		"piso": "rua",
		"laje": Color(0.46, 0.45, 0.42),
		"musgo_a": Color(0.35, 0.35, 0.33), "musgo_b": Color(0.40, 0.50, 0.26),
		"escombro": Color(0.52, 0.44, 0.35),
		"agua_a": Color(0.12, 0.20, 0.21), "agua_b": Color(0.22, 0.33, 0.34),
		"parede": Color(0.66, 0.62, 0.54), "coluna": Color(0.70, 0.66, 0.58),
		"telhado": Color(0.50, 0.35, 0.33),
		"bloqueio": "casa", "tapete": "seixo", "entorno": "planicie", "macico": false,
		"alto_bloqueio": 1.30,
		"ceu": [Color(0.22, 0.32, 0.55), Color(0.96, 0.76, 0.52),
			Color(0.42, 0.36, 0.31), Color(0.14, 0.12, 0.13)],
		"nevoa": Color(0.72, 0.63, 0.52), "nevoa_forca": 0.010, "ambiente": 1.04,
		"anel": Color(0.40, 0.37, 0.33),
	},

	## DENTRO DE CASA. O unico bioma que nao e paisagem.
	##
	## Medido no video, no quadro de 14:29: chao de tabua corrida clara, parede
	## de reboco fosco, moveis de madeira escura, e a luz entrando de UMA
	## janela. O que faz o interior ler como interior nao e o movel — e o
	## fechamento: o `entorno` e "gruta", a unica forma que cerca o tabuleiro em
	## vez de abri-lo para o horizonte. Uma sala com vale ao fundo e um palco.
	##
	## `ambiente` baixo e `nevoa_forca` quase zero, pelo mesmo motivo: neblina
	## dentro de casa nao existe, e sala clara demais perde o contraste da
	## janela, que e a coisa que da hora do dia a um cenario sem ceu.
	"interior": {
		## LAJOTA, e nao mais tabua. E a virada de 30/09/2026, e ela tem conta.
		##
		## A foto de interior do cliente foi MEDIDA pixel a pixel (ver
		## `02-Conhecimento/Especificacao-Interiores.md`): a sala dela tem
		## saturacao mediana de 0,15, e a nossa tinha 0,58 — quatro vezes. O
		## culpado nao era a luz nem o movel: era o assoalho de tabua LARANJA
		## cobrindo metade da tela, com parede e movel na mesma familia de cor.
		## Com tudo marrom, nada dentro do comodo se separa de nada, e a unica
		## coisa que deveria ter cor — a gente — se dissolve no fundo.
		##
		## Lajota tambem apaga a GRADE, que era o segundo defeito. "tabua" e piso
		## de tampa por tile, e tampa por tile repete a mesma textura a cada
		## metro: o olho acha o quadriculado na hora e passa a medir a sala em
		## quadrados em vez de medi-la pela pessoa. Ver `_chao_continuo`.
		"piso": "lajota",
		## MEDIDO na foto do cliente, e nao escolhido: o piso dela fica entre
		## 0,18 e 0,28 de luz com 0,22 de saturacao, e a parede — mais CLARA que
		## o chao — em 0,32 com 0,13. Nenhuma superficie de cenario passa de 0,22
		## de saturacao.
		##
		## O contraste e a peca de design aqui: SO tres familias sao claras num
		## interior — o papel, a louca e a luz da janela. Todo o resto vive entre
		## 0,13 e 0,32. Ver `MoveisInterior`.
		## Estes numeros sao a cor da TEXTURA, e nao a cor que sai na tela. A
		## rodada 1 escreveu aqui exatamente os valores medidos na foto, e a
		## captura saiu quarenta por cento mais escura do que ela: entre a tabela
		## e o quadro ha a luz da cena, e ela cobra. Os valores abaixo sao os da
		## foto CORRIGIDOS pelo que a medicao da captura mostrou — chao em 0,30
		## de textura para dar os 0,26 de tela que a referencia tem.
		"laje": Color(0.26, 0.25, 0.23),
		## As duas cores de "musgo" sao PEDRA aqui, e nao mato.
		##
		## O terreno chamado musgo e o que a soleira usa, e ele existe para dar
		## um material diferente do piso sem precisar de um simbolo novo no mapa
		## ASCII. Fora, isso e mato entre as pedras; dentro, com a cor herdada, a
		## fileira da porta saia VERDE — grama dentro de casa, e a captura pegou
		## na primeira olhada. Aqui ela e a esteira de entrada: paralelepipedo
		## mais escuro e mais fechado que a lajota da sala.
		"musgo_a": Color(0.26, 0.25, 0.23), "musgo_b": Color(0.31, 0.30, 0.27),
		"escombro": Color(0.29, 0.28, 0.25),
		"agua_a": Color(0.14, 0.16, 0.18), "agua_b": Color(0.30, 0.36, 0.38),
		"parede": Color(0.30, 0.29, 0.27), "coluna": Color(0.38, 0.36, 0.32),
		"bloqueio": "movel", "tapete": "lasca", "entorno": "sala", "macico": false,
		"alto_bloqueio": 0.62,
		"ceu": [Color(0.10, 0.09, 0.08), Color(0.30, 0.25, 0.18),
			Color(0.13, 0.11, 0.09), Color(0.05, 0.05, 0.04)],
		"nevoa": Color(0.20, 0.17, 0.14), "nevoa_forca": 0.004,
		## Ambiente BAIXO, e a janela faz o resto.
		##
		## Com ambiente alto o comodo fica chapado: toda face recebe o mesmo
		## tanto e o volume some. A referencia tem uma janela forte de um lado e
		## canto escuro do outro, e e essa diferenca que da hora do dia a um
		## cenario que nao tem ceu. Ver `_montar_deco_parede`.
		##
		## Subiu de 0,44 para 0,62 na rodada 2. Baixo nao quer dizer escuro: a
		## captura da rodada 1 deu mediana de 0,16 contra os 0,26 da foto do
		## cliente, e com o canto oposto ao da janela em 0,09 nao se via quem
		## estava la. O que a foto tem nao e escuridao — e FAIXA ESTREITA: quase
		## tudo entre 0,13 e 0,32, e so quatro por cento do quadro acima de 0,6.
		"ambiente": 0.62,
		## O reboco da parede. Mais claro que o movel e mais dessaturado que o
		## piso: se parede e chao tem o mesmo valor, a quina entre os dois
		## desaparece e o comodo perde o canto — que e a unica coisa que diz ao
		## olho onde a sala acaba.
		##
		## Medida da foto: 0,32 de luz e 0,13 de saturacao. A rodada 2 pos 0,46 de
		## textura para compensar a luz, e a rodada 4 mostrou que a compensacao
		## foi dupla: a parede saiu em 0,46 NA TELA — mais clara que a foto e mais
		## clara que tudo o mais na sala. A parede tem de ser a superficie mais
		## clara, e nao a unica clara.
		"anel": Color(0.36, 0.35, 0.32),
	},
	## O SALAO DE CASTELO: um interior de pedra, e nao de tabua.
	##
	## Existe porque a `interior` inteira e marrom de madeira — piso, parede,
	## movel e ceu — e um salao de trono naquela paleta sai como uma cabana
	## grande. Aqui o chao e pedra, a parede e reboco frio e o pano do trono
	## continua sendo a unica coisa clara, que e a regra que a `interior`
	## estabeleceu e esta vale a pena repetir.
	##
	## `ambiente` sobe um pouco (0,50 contra 0,44): salao e mais fundo que
	## quarto, e a janela sozinha nao chega no fundo dele. O resto da luz vem das
	## tochas de parede, que sao luz de verdade (ver `MoveisInterior._tocha`).
	"salao": {
		## LAJEADO: laje de cantaria, mas em pano continuo.
		##
		## A sala comum virou lajota em 30/09 e o salao ficou para tras, com
		## tampa por tile — e a captura de 02/10 mostrou que ali o defeito e
		## ainda MAIOR que na salinha, porque o salao e largo: onze quadrados de
		## chao em fileira, todos iguais, com a junta preta entre eles. Era a
		## grade que o cliente apontou, desenhada em tamanho de palacio.
		##
		## Nao vira lajota: um palacio tem pedra CORTADA, e nao pedra de rua. O
		## que muda e so a emenda — a laje continua grande, e deixa de se repetir
		## de metro em metro (ver `ESCALA_LAJEADO`).
		"piso": "lajeado",
		"laje": Color(0.40, 0.39, 0.40),
		"musgo_a": Color(0.33, 0.30, 0.28), "musgo_b": Color(0.38, 0.30, 0.24),
		"escombro": Color(0.36, 0.35, 0.35),
		"agua_a": Color(0.12, 0.17, 0.22), "agua_b": Color(0.34, 0.46, 0.56),
		"parede": Color(0.30, 0.29, 0.30), "coluna": Color(0.52, 0.50, 0.49),
		"bloqueio": "movel", "tapete": "lasca", "entorno": "sala", "macico": false,
		"alto_bloqueio": 0.62,
		"ceu": [Color(0.12, 0.12, 0.13), Color(0.32, 0.30, 0.26),
			Color(0.16, 0.16, 0.17), Color(0.06, 0.06, 0.07)],
		"nevoa": Color(0.22, 0.22, 0.24), "nevoa_forca": 0.004,
		"ambiente": 0.50,
		"anel": Color(0.44, 0.43, 0.42),
	},

	## Selane. Porto: madeira lavada de sal, telha escurecida pela mare, e a
	## agua clara porque e a primeira coisa que o jogo mostra do mundo.
	"porto": {
		"piso": "rua",
		"laje": Color(0.46, 0.45, 0.42),
		"musgo_a": Color(0.35, 0.35, 0.33), "musgo_b": Color(0.30, 0.46, 0.38),
		"escombro": Color(0.50, 0.48, 0.44),
		## AGUA ESCURA, medida no canal da foto do cliente (03/10/2026):
		## 0,098 / 0,180 / 0,208 — luz 0,17. A nossa crista estava em 0,41 a
		## 0,69 de luz, e era o objeto mais BERRANTE de toda a cidade: medida
		## sozinha, a faixa d'agua dava 0,64 de saturacao e -0,235 de calor
		## dentro de uma cena que, fora ela, ja estava na faixa da referencia.
		## A saturacao alta da agua da foto so funciona porque o VALOR e baixo;
		## clara, a mesma cor vira neon.
		"agua_a": Color(0.08, 0.16, 0.19), "agua_b": Color(0.16, 0.28, 0.31),
		"parede": Color(0.64, 0.61, 0.55), "coluna": Color(0.69, 0.66, 0.60),
		"telhado": Color(0.50, 0.46, 0.43),
		"bloqueio": "casa", "tapete": "junco", "entorno": "planicie", "macico": false,
		"alto_bloqueio": 1.28,
		"ceu": [Color(0.22, 0.40, 0.62), Color(0.82, 0.86, 0.86),
			Color(0.44, 0.52, 0.54), Color(0.14, 0.19, 0.22)],
		"nevoa": Color(0.68, 0.76, 0.78), "nevoa_forca": 0.014, "ambiente": 1.10,
		"anel": Color(0.40, 0.39, 0.35),
	},

	## Marcos e Kernvalt. Posto de fronteira: pedra seca, telha de ardosia, e
	## nada crescendo em lugar nenhum. Construido para durar um turno de guarda.
	"posto": {
		"piso": "rua",
		"laje": Color(0.46, 0.45, 0.42),
		"musgo_a": Color(0.35, 0.35, 0.33), "musgo_b": Color(0.42, 0.44, 0.30),
		"escombro": Color(0.53, 0.48, 0.41),
		"agua_a": Color(0.19, 0.31, 0.33), "agua_b": Color(0.52, 0.68, 0.68),
		"parede": Color(0.65, 0.60, 0.51), "coluna": Color(0.70, 0.65, 0.56),
		"telhado": Color(0.50, 0.39, 0.33),
		"bloqueio": "casa", "tapete": "seixo", "entorno": "planicie", "macico": false,
		"alto_bloqueio": 1.24,
		"ceu": [Color(0.20, 0.34, 0.58), Color(0.86, 0.80, 0.66),
			Color(0.40, 0.40, 0.36), Color(0.13, 0.15, 0.16)],
		"nevoa": Color(0.74, 0.72, 0.62), "nevoa_forca": 0.011, "ambiente": 1.08,
		"anel": Color(0.40, 0.37, 0.32),
	},

	## Corvan. Boca da mina: po de carvao em tudo, ate no telhado. E a unica
	## paleta de povoado que ESCURECE em vez de aquecer.
	"mineiro": {
		"piso": "rua",
		"laje": Color(0.46, 0.45, 0.42),
		"musgo_a": Color(0.35, 0.35, 0.33), "musgo_b": Color(0.30, 0.36, 0.26),
		"escombro": Color(0.40, 0.38, 0.35),
		"agua_a": Color(0.08, 0.15, 0.18), "agua_b": Color(0.30, 0.48, 0.52),
		"parede": Color(0.64, 0.62, 0.59), "coluna": Color(0.68, 0.66, 0.60),
		"telhado": Color(0.50, 0.38, 0.33),
		"bloqueio": "casa", "tapete": "cacos", "entorno": "vale", "macico": false,
		"alto_bloqueio": 1.32,
		"ceu": [Color(0.14, 0.20, 0.34), Color(0.62, 0.56, 0.48),
			Color(0.30, 0.28, 0.26), Color(0.09, 0.09, 0.10)],
		"nevoa": Color(0.50, 0.48, 0.45), "nevoa_forca": 0.018, "ambiente": 0.94,
		"anel": Color(0.40, 0.37, 0.34),
	},

	## --- Vilas do mundo do Codex (ADR-020) ---------------------------------
	##
	## As três paletas abaixo são as vilas das pinturas do Codex que não são
	## de clima temperado. Seguem a receita das de povoado de cima — piso de rua,
	## bloqueio CASA, entorno aberto — e mudam cor e céu para bater com a
	## pintura de cada região.

	## Escarpas de Âmbar. Adobe claro, telha de barro cozida ao sol, e o céu
	## branco de meio-dia do deserto.
	"vila_deserto": {
		"piso": "rua",
		"laje": Color(0.46, 0.36, 0.25),
		"musgo_a": Color(0.52, 0.41, 0.28), "musgo_b": Color(0.46, 0.50, 0.26),
		"escombro": Color(0.62, 0.50, 0.36),
		"agua_a": Color(0.08, 0.22, 0.21), "agua_b": Color(0.18, 0.36, 0.33),
		"parede": Color(0.66, 0.54, 0.40), "coluna": Color(0.70, 0.58, 0.42),
		"telhado": Color(0.50, 0.30, 0.21),
		"bloqueio": "casa", "tapete": "seixo", "entorno": "planicie", "macico": false,
		"alto_bloqueio": 1.20,
		"ceu": [Color(0.30, 0.50, 0.78), Color(0.98, 0.86, 0.62),
			Color(0.72, 0.56, 0.38), Color(0.30, 0.22, 0.15)],
		"nevoa": Color(0.92, 0.80, 0.60), "nevoa_forca": 0.012, "ambiente": 1.22,
		"anel": Color(0.50, 0.38, 0.26),
	},

	## Coroa dos Fiordes. Madeira escura, telhado com neve, chão batido de gelo
	## e a luz fria e baixa do norte.
	"vila_neve": {
		"piso": "rua",
		"laje": Color(0.56, 0.60, 0.64),
		"musgo_a": Color(0.78, 0.82, 0.86), "musgo_b": Color(0.58, 0.64, 0.66),
		"escombro": Color(0.66, 0.70, 0.74),
		"agua_a": Color(0.07, 0.17, 0.23), "agua_b": Color(0.17, 0.30, 0.37),
		"parede": Color(0.64, 0.53, 0.44), "coluna": Color(0.68, 0.58, 0.49),
		"telhado": Color(0.86, 0.89, 0.92),
		"bloqueio": "casa", "tapete": "lasca", "entorno": "planicie", "macico": false,
		"alto_bloqueio": 1.28,
		"ceu": [Color(0.26, 0.40, 0.62), Color(0.84, 0.88, 0.94),
			Color(0.54, 0.60, 0.66), Color(0.18, 0.22, 0.28)],
		"nevoa": Color(0.80, 0.85, 0.90), "nevoa_forca": 0.016, "ambiente": 1.18,
		"anel": Color(0.50, 0.55, 0.60),
	},

	## Caldeiras do Véu Rubro. Basalto e cinza, telha escura, e o céu tingido
	## pela caldeira. O único povoado em que a luz vem de baixo.
	"vila_cinza": {
		"piso": "rua",
		"laje": Color(0.46, 0.41, 0.39),
		"musgo_a": Color(0.36, 0.31, 0.28), "musgo_b": Color(0.36, 0.30, 0.18),
		"escombro": Color(0.72, 0.62, 0.22),
		"agua_a": Color(0.05, 0.13, 0.15), "agua_b": Color(0.13, 0.26, 0.28),
		"parede": Color(0.64, 0.57, 0.53), "coluna": Color(0.68, 0.58, 0.54),
		"telhado": Color(0.50, 0.26, 0.21),
		"bloqueio": "casa", "tapete": "cacos", "entorno": "vale", "macico": false,
		"alto_bloqueio": 1.26,
		"ceu": [Color(0.18, 0.09, 0.08), Color(0.74, 0.34, 0.14),
			Color(0.34, 0.18, 0.12), Color(0.10, 0.06, 0.05)],
		"nevoa": Color(0.52, 0.30, 0.20), "nevoa_forca": 0.018, "ambiente": 0.98,
		"anel": Color(0.40, 0.32, 0.30),
	},

	## Deserto de Sal. Branco por baixo e branco por cima; o que sobra de cor
	## está no céu. A água aqui é salmoura parada, não maré.
	"salina": {
		"piso": "pedra",
		"laje": Color(0.84, 0.81, 0.74),
		"musgo_a": Color(0.76, 0.72, 0.63), "musgo_b": Color(0.60, 0.62, 0.44),
		"escombro": Color(0.80, 0.76, 0.68),
		"agua_a": Color(0.34, 0.42, 0.44), "agua_b": Color(0.72, 0.80, 0.78),
		"parede": Color(0.62, 0.58, 0.50), "coluna": Color(0.80, 0.76, 0.66),
		"bloqueio": "rocha", "tapete": "seixo", "entorno": "planicie", "macico": false,
		"alto_bloqueio": 1.10,
		"ceu": [Color(0.36, 0.52, 0.76), Color(0.93, 0.88, 0.76),
			Color(0.74, 0.70, 0.60), Color(0.40, 0.37, 0.32)],
		"nevoa": Color(0.88, 0.85, 0.77), "nevoa_forca": 0.014, "ambiente": 1.34,
		"anel": Color(0.70, 0.66, 0.58),
	},

	## Cripta. Abaixo do castelo, e feita da mesma pedra — mas sem fresta
	## nenhuma. Aqui a única luz é a que o grupo trouxe.
	"cripta": {
		"piso": "pedra",
		"laje": Color(0.38, 0.36, 0.38),
		"musgo_a": Color(0.31, 0.31, 0.32), "musgo_b": Color(0.26, 0.34, 0.28),
		"escombro": Color(0.34, 0.32, 0.33),
		"agua_a": Color(0.08, 0.12, 0.15), "agua_b": Color(0.24, 0.36, 0.40),
		"parede": Color(0.24, 0.23, 0.25), "coluna": Color(0.45, 0.43, 0.45),
		"bloqueio": "coluna", "tapete": "cacos", "entorno": "gruta", "macico": true,
		"alto_bloqueio": 1.50,
		"ceu": [Color(0.06, 0.06, 0.09), Color(0.16, 0.15, 0.19),
			Color(0.11, 0.10, 0.12), Color(0.04, 0.04, 0.06)],
		"nevoa": Color(0.20, 0.19, 0.23), "nevoa_forca": 0.024, "ambiente": 0.58,
		"anel": Color(0.22, 0.21, 0.23),
	},

	## Caldeira. Rocha queimada e brasa por baixo; a "água" é lava, e é por isso
	## que ela custa caro e brilha em vez de refletir.
	"caldeira": {
		"piso": "pedra",
		"laje": Color(0.30, 0.25, 0.24),
		"musgo_a": Color(0.26, 0.22, 0.21), "musgo_b": Color(0.34, 0.24, 0.18),
		"escombro": Color(0.36, 0.29, 0.26),
		"agua_a": Color(0.52, 0.14, 0.05), "agua_b": Color(1.00, 0.62, 0.20),
		"parede": Color(0.22, 0.18, 0.18), "coluna": Color(0.40, 0.31, 0.28),
		"bloqueio": "rocha", "tapete": "lasca", "entorno": "gruta", "macico": true,
		"alto_bloqueio": 1.25,
		"ceu": [Color(0.16, 0.07, 0.07), Color(0.68, 0.26, 0.10),
			Color(0.30, 0.14, 0.10), Color(0.09, 0.05, 0.05)],
		"nevoa": Color(0.48, 0.24, 0.16), "nevoa_forca": 0.022, "ambiente": 0.92,
		"anel": Color(0.28, 0.21, 0.19),
	},

	## Litoral. Areia molhada, maré baixa, céu aberto de manhã. A água aqui é
	## rasa e clara — é o bioma em que atravessar parece fácil e custa igual.
	"litoral": {
		"piso": "pedra",
		"laje": Color(0.76, 0.70, 0.58),
		"musgo_a": Color(0.66, 0.62, 0.52), "musgo_b": Color(0.44, 0.56, 0.38),
		"escombro": Color(0.70, 0.65, 0.55),
		"agua_a": Color(0.10, 0.34, 0.42), "agua_b": Color(0.50, 0.82, 0.84),
		"parede": Color(0.54, 0.50, 0.43), "coluna": Color(0.68, 0.63, 0.54),
		"bloqueio": "rocha", "tapete": "junco", "entorno": "planicie", "macico": false,
		"alto_bloqueio": 1.20,
		"ceu": [Color(0.28, 0.50, 0.78), Color(0.86, 0.90, 0.88),
			Color(0.58, 0.62, 0.60), Color(0.24, 0.32, 0.34)],
		"nevoa": Color(0.78, 0.84, 0.84), "nevoa_forca": 0.012, "ambiente": 1.22,
		"anel": Color(0.62, 0.58, 0.50),
	},

	## Turfeira. O pântano de água parada e escura, verde por cima de marrom.
	## Distingue-se do alagado de Maréviva, que é pedra molhada: aqui é LAMA.
	"turfeira": {
		"piso": "pedra",
		"laje": Color(0.38, 0.38, 0.30),
		"musgo_a": Color(0.33, 0.36, 0.26), "musgo_b": Color(0.28, 0.42, 0.24),
		"escombro": Color(0.36, 0.34, 0.27),
		"agua_a": Color(0.10, 0.15, 0.11), "agua_b": Color(0.32, 0.44, 0.28),
		"parede": Color(0.28, 0.28, 0.23), "coluna": Color(0.34, 0.33, 0.26),
		"bloqueio": "arvore", "tapete": "junco", "entorno": "mata", "macico": false,
		"alto_bloqueio": 1.45,
		"ceu": [Color(0.24, 0.28, 0.26), Color(0.52, 0.54, 0.44),
			Color(0.30, 0.32, 0.26), Color(0.12, 0.14, 0.11)],
		"nevoa": Color(0.44, 0.48, 0.40), "nevoa_forca": 0.021, "ambiente": 0.82,
		"anel": Color(0.32, 0.33, 0.27),
	},

	## Estepe. Capim alto e vento, o campo aberto entre uma região e outra. É o
	## bioma mais VAZIO de propósito: quando ele aparece, o relevo é a história.
	"estepe": {
		"piso": "pedra",
		"laje": Color(0.58, 0.56, 0.38),
		"musgo_a": Color(0.52, 0.52, 0.34), "musgo_b": Color(0.46, 0.54, 0.28),
		"escombro": Color(0.54, 0.50, 0.36),
		"agua_a": Color(0.16, 0.26, 0.28), "agua_b": Color(0.46, 0.66, 0.66),
		"parede": Color(0.44, 0.42, 0.30), "coluna": Color(0.52, 0.49, 0.34),
		"bloqueio": "rocha", "tapete": "samambaia", "entorno": "planicie", "macico": false,
		"alto_bloqueio": 1.15,
		"ceu": [Color(0.26, 0.44, 0.72), Color(0.90, 0.86, 0.66),
			Color(0.56, 0.54, 0.38), Color(0.22, 0.22, 0.16)],
		"nevoa": Color(0.76, 0.74, 0.58), "nevoa_forca": 0.009, "ambiente": 1.16,
		"anel": Color(0.50, 0.48, 0.34),
	},

	## Mina. Rocha cortada por mão humana: madeira, ferrugem e poeira suspensa.
	## Separa-se do covil por isso — a caverna é natural, a mina foi feita.
	"mina": {
		"piso": "pedra",
		"laje": Color(0.42, 0.36, 0.31),
		"musgo_a": Color(0.36, 0.32, 0.28), "musgo_b": Color(0.30, 0.34, 0.24),
		"escombro": Color(0.46, 0.38, 0.30),
		"agua_a": Color(0.12, 0.14, 0.13), "agua_b": Color(0.34, 0.40, 0.36),
		"parede": Color(0.28, 0.24, 0.21), "coluna": Color(0.48, 0.39, 0.30),
		"bloqueio": "estalagmite", "tapete": "lasca", "entorno": "gruta", "macico": true,
		"alto_bloqueio": 1.40,
		"ceu": [Color(0.09, 0.08, 0.08), Color(0.30, 0.24, 0.18),
			Color(0.18, 0.15, 0.12), Color(0.06, 0.05, 0.05)],
		"nevoa": Color(0.34, 0.29, 0.24), "nevoa_forca": 0.023, "ambiente": 0.66,
		"anel": Color(0.30, 0.26, 0.22),
	},

	## Jardim suspenso. Verde cultivado sobre pedra lavrada — a única paleta em
	## que planta e cantaria convivem sem uma estar comendo a outra.
	"jardim": {
		"piso": "pedra",
		"laje": Color(0.68, 0.66, 0.60),
		"musgo_a": Color(0.52, 0.58, 0.44), "musgo_b": Color(0.34, 0.56, 0.30),
		"escombro": Color(0.62, 0.60, 0.54),
		"agua_a": Color(0.14, 0.30, 0.34), "agua_b": Color(0.46, 0.74, 0.76),
		"parede": Color(0.50, 0.49, 0.45), "coluna": Color(0.72, 0.70, 0.63),
		"bloqueio": "arvore", "tapete": "samambaia", "entorno": "vale", "macico": false,
		"alto_bloqueio": 1.55,
		"ceu": [Color(0.24, 0.42, 0.70), Color(0.88, 0.84, 0.72),
			Color(0.48, 0.52, 0.42), Color(0.18, 0.20, 0.18)],
		"nevoa": Color(0.74, 0.78, 0.70), "nevoa_forca": 0.010, "ambiente": 1.18,
		"anel": Color(0.54, 0.54, 0.46),
	},
}

const BIOMA_PADRAO := "ruina"

var grid: BattleGrid = null

## cell -> Node3D do tile, para destaque e consulta.
var _tiles: Dictionary = {}
var _raiz_tiles: Node3D = null
var _raiz_cenario: Node3D = null

var _bioma := BIOMA_PADRAO
## Bioma pedido de fora por `definir_bioma`. Vazio = perguntar a `TerrainMaps`,
## que continua sendo o caminho de todo campo de batalha.
var _bioma_pedido := ""
## As casas terreas do miolo, por celula: e o que `ocultar_terreas` apaga.
var _terreas := {}

## As quatro paredes de um interior, na ordem -Z, +X, +Z, -X. Vazio em qualquer
## cenario que nao seja sala.
var _paredes: Array[MeshInstance3D] = []

## O que fica em cada celula bloqueada de um interior: `Vector2i -> tipo`.
##
## Dentro de casa o bloqueio deixa de ser uma forma repetida e passa a ser um
## MOVEL nomeado. Ver `MoveisInterior` para o porque — em resumo: no campo, um
## obstaculo tem de ser reconhecivel num relance e a repeticao ajuda; num comodo,
## a repeticao transforma a sala num deposito.
var _moveis := {}
## O que fica pendurado nas paredes: `[{"lado": 0..3, "u": 0..1, "tipo": ...}]`.
var _deco_parede: Array[Dictionary] = []
## O que fica de pe na rua: `Vector2i -> tipo` (ver `MobiliaRua`).
var _objetos := {}
var _nos_de_objeto := {}


## A mobilia de rua de um povoado. Fica separada do recheio de sala pelo mesmo
## motivo que aquele ficou separado do mapa: sao coisas de naturezas diferentes
## que por acaso moram em celulas. Misturar as duas obrigaria todo leitor a
## filtrar a que interessa a ele.
func definir_objetos(quais: Dictionary) -> void:
	_objetos = quais.duplicate()
## Onde ha tapete. Celula pisavel, entao mora fora do mapa ASCII.
var _tapetes: Array[Vector2i] = []


## O recheio de um interior. Chamado antes de `construir`, como `definir_bioma`.
##
## Fica em tres listas separadas e nao numa so porque as tres tem naturezas
## diferentes: movel OCUPA celula (e o mapa ASCII ja disse quais), decoracao de
## parede nao ocupa nada, e tapete fica numa celula que se PISA. Misturar as tres
## numa lista faria cada leitor filtrar a que interessa a ele.
func definir_recheio(moveis: Dictionary, parede: Array, tapetes: Array) -> void:
	_moveis = moveis.duplicate()
	_deco_parede.clear()
	for d: Dictionary in parede:
		_deco_parede.append(d)
	_tapetes.clear()
	for t: Vector2i in tapetes:
		_tapetes.append(t)

## Altura da parede de sala, e o quanto ela desce abaixo do piso.
##
## Parede que acaba na altura da cabeca le como muro de quintal. Descer 0,66 e o
## que tapa a lateral da plataforma de sustentacao, que aparecia por baixo do
## comodo.
##
## Subiu de 2,4 para 3,6 em 30/09/2026, e o motivo esta na foto do cliente: nela
## a parede sobe ATE FORA do quadro e a sala nunca mostra onde acaba. Com 2,4 o
## alto da parede ficava em 1,74 — trinta centimetros acima da cabeca de quem
## anda —, e a captura mostrava o que ha atras dela: o vazio. O cliente ja
## recusou isso uma vez, na cidade vista de longe, com estas palavras — uma
## plataforma flutuando no escuro. Com 3,6 o alto fica em 2,94, o quadro corta
## antes, e o que fecha a sala passa a ser a borda da TELA.
const ALTURA_PAREDE := 3.6
const ESPESSURA_PAREDE := 0.5
## Quanto a parede desce abaixo do piso.
##
## So o bastante para passar da espessura do tile (0,55) e do forro logo abaixo.
## Comecou em 1,4 — herdado da ideia de tapar a plataforma do campo de batalha,
## que a sala nem constroi — e a captura mostrou o preco: o rodape do lado de ca
## e o mais PERTO da lente, e um rodape de 1,7 de altura colado na camera comia
## o terco de baixo da tela. Cenario perto da lente cobra caro por unidade.
const FUNDO_PAREDE := 0.66
var _b: Dictionary = BIOMAS[BIOMA_PADRAO]
## Milissegundos gastos na última montagem. Geração de geometria é CPU no
## Godot, então este número é o único jeito honesto de dizer se um mapa novo
## cabe no orçamento — e ele é impresso com `-- --tempo-mapa`.
var _ms_montagem := 0.0
## Quantas instâncias de MultiMesh foram emitidas, e em quantos conjuntos.
var _mm_instancias := 0
var _mm_conjuntos := 0


## --- Conversão de coordenadas ---

## Centro do TOPO da célula: é onde uma unidade pisa.
func topo(c: Vector2i) -> Vector3:
	var h := float(grid.altura(c)) * DEGRAU if grid != null else 0.0
	return Vector3(float(c.x) * TILE, h, float(c.y) * TILE)


## Centro geométrico do campo, na altura média. Serve de pivô para a câmera.
func centro() -> Vector3:
	if grid == null:
		return Vector3.ZERO
	return Vector3(
		float(grid.width - 1) * TILE * 0.5,
		DEGRAU * 1.0,
		float(grid.height - 1) * TILE * 0.5)


## Raio que embrulha o campo inteiro. A câmera usa para nunca cortar o cenário.
func raio() -> float:
	if grid == null:
		return 6.0
	var meio_x := float(grid.width) * TILE * 0.5
	var meio_z := float(grid.height) * TILE * 0.5
	return sqrt(meio_x * meio_x + meio_z * meio_z)


func tile_no(c: Vector2i) -> Node3D:
	return _tiles.get(c, null)


## --- O que a montagem custou -------------------------------------------

func bioma() -> String:
	return _bioma


func ms_montagem() -> float:
	return _ms_montagem


## Contagem para relatório: quantas cópias saíram por MultiMesh e em quantos
## conjuntos elas foram divididas.
func multimesh_resumo() -> Dictionary:
	return {"instancias": _mm_instancias, "conjuntos": _mm_conjuntos}


## --- Construção ---

func construir(g: BattleGrid) -> void:
	var comeco := Time.get_ticks_usec()
	grid = g
	for filho in get_children():
		filho.queue_free()
	_tiles.clear()
	_mm_instancias = 0
	_mm_conjuntos = 0

	_escolher_bioma()

	_raiz_tiles = Node3D.new()
	_raiz_tiles.name = "Tiles"
	add_child(_raiz_tiles)

	_raiz_cenario = Node3D.new()
	_raiz_cenario.name = "Cenario"
	add_child(_raiz_cenario)

	var mat_piso := {
		"laje": _mat_laje(),
		"musgo": _mat_musgo(),
		"escombro": RetroTexture.material(RetroTexture.escombro(3, _b["escombro"])),
		"agua": RetroTexture.material(
			RetroTexture.agua(4, _b["agua_a"], _b["agua_b"]), false),
	}
	var mat_parede := RetroTexture.material(_tex_parede(5, _b["parede"]))
	var mat_coluna := _mat_bloqueio()

	## Transformações de bloqueio, por região. Só viram MultiMesh no fim: o
	## laço aqui não pode parar para criar nó nenhum, senão o custo de montagem
	## vira custo de árvore de cena.
	var bloqueios := _novas_regioes()
	var macicos := _novas_regioes()

	for y in range(grid.height):
		for x in range(grid.width):
			var c := Vector2i(x, y)
			var terreno := grid.terreno(c)
			## MAR nao ganha tile, como o abismo nao ganha.
			##
			## Sem esta linha a ilha saia RETANGULAR: as celulas de mar caiam
			## no material padrao — a laje — e o oceano em volta virava terra
			## batida ate a borda da grade. O mapa estava certo, o bioma estava
			## certo, e o que faltava era o construtor saber que ali nao ha chao.
			##
			## Quem desenha a agua e o plano de oceano (ver `_montar_oceano`),
			## que passa por baixo de tudo. O recorte da costa e, entao, o
			## proprio desenho ASCII — e nao uma forma que alguem tenha de
			## manter em dia num segundo lugar.
			if terreno == "abismo" or terreno == "mar":
				if bool(_b["macico"]):
					macicos[_regiao(c)].append(_pose_macico(c))
				continue
			if terreno == "coluna":
				## O pedestal continua sendo tile de verdade: é ele que segura a
				## silhueta do bloqueio na altura certa da grade.
				_montar_tile_bruto(c, float(grid.altura(c)) * DEGRAU, mat_parede)
				## Dentro de casa a celula bloqueada recebe um movel proprio, e
				## nao mais uma copia da forma unica do bioma.
				## Objeto DITO pelo lugar (o bau da masmorra, o barril da rua) vale
				## em qualquer bioma: sem isto a gruta trocava o bau por rocha.
				if _objetos.has(c) and grid.altura(c) == 0 and not _mobiliado():
					_montar_objeto(c)
				elif _mobiliado():
					_montar_movel(c)
				elif _com_fachada():
					_montar_predio(c)
				else:
					bloqueios[_regiao(c)].append(_pose_bloqueio(c))
				continue
			_montar_tile(c, mat_piso.get(terreno, mat_piso["laje"]), mat_parede)

	if not _mobiliado() and not _com_fachada():
		_emitir(_raiz_cenario, "Bloqueio", _malha_bloqueio(), mat_coluna, bloqueios)
	## Segunda camada do bloqueio, quando ele é feito de dois materiais — hoje
	## só a árvore, que é casca embaixo e folha em cima. Duas malhas com as
	## MESMAS poses, e não uma malha só, porque um MultiMeshInstance3D aceita
	## um material — e copa marrom não é copa.
	var copa := {} if (_mobiliado() or _com_fachada()) else _camada_extra()
	if not copa.is_empty():
		_emitir(_raiz_cenario, "Copa", copa["malha"], copa["mat"], bloqueios)
	if bool(_b["macico"]):
		_emitir(_raiz_cenario, "Macico", _malha_macico(), _mat_macico(), macicos)

	if _chao_continuo():
		_montar_chao_rua(mat_piso)
	_montar_tapete()
	_montar_rasteiro()
	_montar_entorno(mat_parede, mat_coluna)
	if _mobiliado():
		_montar_tapetes_da_sala()
		_montar_deco_parede()
	_aplicar_ambiente()

	_ms_montagem = float(Time.get_ticks_usec() - comeco) / 1000.0
	if OS.get_cmdline_user_args().has("--tempo-mapa"):
		print("MAPA %s bioma=%s %dx%d montado em %.1f ms | MultiMesh: %d cópias em %d conjuntos"
			% [String(TerrainMaps.ativo().get("id", "?")), _bioma,
				grid.width, grid.height, _ms_montagem, _mm_instancias, _mm_conjuntos])


## Qual bioma montar.
##
## O construtor recebe só a BattleGrid, e a BattleGrid é feita de Vector2i — ela
## não sabe em que lugar do mundo ela fica, nem deveria. Quem sabe é o mapa, e o
## mapa passou por `TerrainMaps.obter()` um instante antes de a batalha começar.
## Enquanto a cena que amarra os dois não injetar isto explicitamente (está no
## relatório), esta é a leitura menos acoplada possível: uma pergunta ao
## catálogo, sem procurar nó nenhum na árvore.
func _escolher_bioma() -> void:
	if _bioma_pedido != "":
		_bioma = _bioma_pedido
		_b = BIOMAS[_bioma]
		return
	var id := String(TerrainMaps.ativo().get("bioma", BIOMA_PADRAO))
	_bioma = id if BIOMAS.has(id) else BIOMA_PADRAO
	_b = BIOMAS[_bioma]


## Diz qual bioma montar, em vez de deixar o construtor perguntar a
## `TerrainMaps`. Chamada ANTES de `construir`.
##
## Existe porque a pergunta antiga era boa para campo de batalha e cega para
## tudo o mais. `TerrainMaps` e o catalogo dos CAMPOS; a vila nao esta la, e por
## isso a vila caia no bioma padrao — ruina — sem um aviso sequer. Era esse o
## motivo de as casas da praca serem colunas quebradas.
##
## Bioma que nao existe e RECUSADO com aviso, e nao aceito em silencio. O
## silencio e que fez o defeito durar: `_escolher_bioma` ja engolia id
## desconhecido calado, e o comentario do proprio arquivo avisava disso.
func definir_bioma(id: String) -> void:
	if not BIOMAS.has(id):
		push_warning("bioma \"%s\" nao existe; fica o padrao." % id)
		return
	_bioma_pedido = id


## A pedra deste bioma: laje, ou rocha de gruta quando a paleta pede
## `"rocha": true`.
##
## Um so desvio, e nao um `if` em cada material: o construtor tem mais de vinte
## lugares que pintam pedra — chao, pedestal, macico, anel, paredao da gruta — e
## a referencia de caverna pede que TODOS sejam a mesma rocha. Trocar um por um
## deixaria sempre um esquecido, e o esquecido e justamente o que aparece como
## tile quadrado no meio da gruta.
func _tex_pedra(semente: int, cor: Color) -> ImageTexture:
	if bool(_b.get("rocha", false)):
		return RetroTexture.rocha(50 + semente, cor)
	return RetroTexture.laje(semente, cor)


func _tex_parede(semente: int, cor: Color) -> ImageTexture:
	if bool(_b.get("rocha", false)):
		return RetroTexture.rocha(80 + semente, cor)
	return RetroTexture.parede(semente, cor)


func _mat_laje() -> Material:
	## Chao de gruta: a rocha da parede, com metade do contraste. Ver
	## `RetroTexture.rocha`.
	if bool(_b.get("rocha", false)):
		return RetroTexture.material(RetroTexture.rocha(51, _b["laje"], 0.45))
	if String(_b["piso"]) == "gelo":
		return RetroTexture.material(RetroTexture.gelo(20, _b["laje"]), false)
	if String(_b["piso"]) == "tabua":
		return RetroTexture.material(RetroTexture.tabua(24, _b["laje"]))
	if String(_b["piso"]) == "lajota":
		## Pedra irregular de VORONOI, e nao laje assentada.
		##
		## A primeira tentativa usou `passeio`, que e a laje da calcada: dezesseis
		## pixels de lado numa textura de trinta e dois, ou seja DUAS lajes por
		## volta. Com a textura correndo a cada 1,15 unidade, cada laje saiu com
		## meio metro — do tamanho de meia celula — e a captura mostrou o
		## quadriculado de volta, agora desenhado pela propria pedra. Foi o chao
		## continuo devolvendo a grade que ele veio apagar.
		##
		## `paralelo` tem vinte pedras por volta: cada uma sai com uns vinte e
		## cinco centimetros, que e a medida da foto do cliente.
		##
		## Com METADE do contraste, e essa e a rodada 5: com o contraste cheio o
		## chao da sala virava a coisa mais barulhenta do quadro. Dentro de casa
		## o piso e metade da tela e nao ha ceu para dividir a atencao com ele;
		## na foto de referencia ele e a superficie mais quieta da imagem.
		return RetroTexture.material(RetroTexture.paralelo(45, _b["laje"], 0.52))
	if String(_b["piso"]) == "lajeado":
		## A laje grande do salao, em pano continuo. A escala e outra: ver
		## `ESCALA_LAJEADO`.
		return RetroTexture.material(RetroTexture.passeio(47, _b["laje"]))
	if String(_b["piso"]) == "rua":
		## O "." de um mapa de vila e o LARGO — o miolo aberto, de laje
		## assentada. O "," e a rua em volta, de paralelepipedo. Foi ao
		## contrario na primeira tentativa e a praca saiu de cabeca para baixo:
		## pedra irregular so no meio, laje lisa na periferia, que e o desenho
		## de um patio e nao o de um povoado.
		return RetroTexture.material(RetroTexture.passeio(44, _b["laje"]))
	return RetroTexture.material(_tex_pedra(1, _b["laje"]))


## O SEGUNDO piso. Fora, e mato entre as pedras; num povoado, e o PASSEIO.
##
## A referencia tem dois pisos na rua e isso e metade do desenho dela: laje lisa
## junto aos predios, pedra irregular no meio. Os mapas de vila ja escreviam os
## dois simbolos — "." e "," —, entao a divisao ja existia no papel e so nao
## existia na tela: os dois saiam como variacao do mesmo chao.
func _mat_musgo() -> Material:
	## Dentro de casa os dois pisos trocam de papel: a sala e pedra irregular e a
	## SOLEIRA e laje assentada. E o contrario da rua, e de proposito — a fileira
	## da porta tem de ler como esteira posta ali, e laje grande junto de pedra
	## pequena diz isso sem precisar de cor diferente.
	if String(_b["piso"]) == "lajota":
		return RetroTexture.material(RetroTexture.passeio(46, _b["musgo_a"]))
	if String(_b["piso"]) == "rua":
		return RetroTexture.material(RetroTexture.paralelo(43, _b["musgo_a"]))
	return RetroTexture.material(
		RetroTexture.musgo(2, _b["musgo_a"], _b["musgo_b"]))


func _mat_bloqueio() -> Material:
	match String(_b["bloqueio"]):
		"casa":
			## Parede de casa usa a textura de ALVENARIA, e nao a de laje do
			## chao: e o contraste de trama, e nao so de cor, que separa a
			## parede do piso quando as duas pegam a mesma luz de fim de tarde.
			return RetroTexture.material(RetroTexture.parede(5, _b["coluna"]))
		"movel":
			## Movel e madeira aparelhada, e nao tronco: mesma geradora de fibra
			## da arvore, outra semente e outra cor. A diferenca entre os dois na
			## tela e a FORMA, que e o que `_malha_movel` resolve.
			return RetroTexture.material(RetroTexture.casca(25, _b["coluna"]))
		"arvore":
			return RetroTexture.material(RetroTexture.casca(21, _b["coluna"]))
		"estalagmite", "rocha":
			return RetroTexture.material(_tex_pedra(6, _b["coluna"]))
		_:
			return RetroTexture.material(RetroTexture.coluna(6, _b["coluna"]))


## Um tile é um bloco com textura de alvenaria e uma tampa com a textura do
## piso. Dois nós em vez de um porque o BoxMesh só aceita um material, e a
## diferença entre o topo e a lateral é o que faz a altura ser legível.
func _montar_tile(c: Vector2i, mat_topo: Material, mat_lado: Material) -> void:
	var h := float(grid.altura(c)) * DEGRAU
	var lado := TILE - JUNTA

	var bloco := MeshInstance3D.new()
	var caixa := BoxMesh.new()
	caixa.size = Vector3(lado, ESPESSURA, lado)
	bloco.mesh = caixa
	bloco.material_override = mat_lado
	## O topo da caixa encosta na altura da célula.
	bloco.position = Vector3(float(c.x) * TILE, h - ESPESSURA * 0.5, float(c.y) * TILE)
	bloco.name = "Tile_%d_%d" % [c.x, c.y]

	## A TAMPA do tile so existe quando o chao nao e continuo.
	##
	## Num povoado ela e substituida por um pano unico (ver `_montar_chao_rua`),
	## e a diferenca e enorme: com tampa por tile, a mesma textura de 32 pixels
	## se repete casa a casa e o olho acha a grade na hora — cada pedra do
	## calcamento aparecendo de novo, no mesmo lugar, a cada metro. Num campo de
	## batalha isso e desejavel, porque a grade E a regra do jogo. Numa rua e
	## defeito.
	if not _chao_continuo():
		var tampa := MeshInstance3D.new()
		var plano := PlaneMesh.new()
		plano.size = Vector2(lado, lado)
		tampa.mesh = plano
		tampa.material_override = mat_topo
		## Um fio acima da caixa para não brigar por profundidade (z-fighting).
		tampa.position = Vector3(0.0, ESPESSURA * 0.5 + 0.001, 0.0)
		bloco.add_child(tampa)

	_montar_colisao(bloco, lado, c)
	_raiz_tiles.add_child(bloco)
	_tiles[c] = bloco


## Corpo de colisao do tile. Existe para o mouse e o toque acharem a celula
## por raio — sem isso o cursor so responderia a teclado, e o requisito de
## funcionar em celular cairia por terra.
func _montar_colisao(bloco: MeshInstance3D, lado: float, c: Vector2i) -> void:
	var corpo := StaticBody3D.new()
	var forma := CollisionShape3D.new()
	var caixa := BoxShape3D.new()
	caixa.size = Vector3(lado, ESPESSURA, lado)
	forma.shape = caixa
	corpo.add_child(forma)
	## A celula viaja com o corpo: quem recebe o raio le direto daqui.
	corpo.set_meta("celula", c)
	bloco.add_child(corpo)


## Bloco sem tampa, usado como pedestal de bloqueio.
func _montar_tile_bruto(c: Vector2i, h: float, mat: Material) -> void:
	var lado := TILE - JUNTA
	var bloco := MeshInstance3D.new()
	var caixa := BoxMesh.new()
	caixa.size = Vector3(lado, ESPESSURA, lado)
	bloco.mesh = caixa
	bloco.material_override = mat
	bloco.position = Vector3(float(c.x) * TILE, h - ESPESSURA * 0.5, float(c.y) * TILE)
	_raiz_tiles.add_child(bloco)
	_tiles[c] = bloco


## --- Bloqueios ---------------------------------------------------------
##
## Toda casa que bloqueia passagem vira a MESMA malha, girada e escalada. Não é
## economia de trabalho: é o que faz o bloqueio ser reconhecível. Se cada árvore
## tivesse forma própria, o jogador teria de olhar duas vezes para saber se
## aquilo ali é obstáculo ou enfeite, e num tático essa dúvida custa um turno.

## Semente determinística por célula. O mesmo mapa tem sempre o mesmo cenário:
## surpresa aqui só atrapalharia comparar captura com captura.
func _chave(c: Vector2i) -> int:
	return absi((c.x * 73856093) ^ (c.y * 19349663))


func _pose_bloqueio(c: Vector2i) -> Transform3D:
	var base := float(grid.altura(c)) * DEGRAU
	var k := _chave(c)
	var base_alta := float(_b["alto_bloqueio"])
	## Construido: casa e movel. Os dois tem FRENTE e os dois tem tamanho de
	## fabrica; o resto do cenario e caido e nao tem nem um nem outro.
	var casa := ["casa", "movel"].has(String(_b["bloqueio"]))
	## Bloqueio em degrau alto é mais alto: acompanha a arquitetura em vez de
	## repetir o mesmo poste no mapa inteiro.
	##
	## CASA não. Uma ruína encavalada num degrau alto lê como ruína maior; uma
	## casa esticada 40% lê como TORRE, e torre num povoado de doze casas é
	## castelo. Quem mora no alto do morro não constrói mais alto por isso.
	var alta := base_alta * (1.4 if grid.altura(c) >= 2 and not casa else 1.0)
	alta *= 0.86 + float(k % 5) * 0.07
	## `largo_bloqueio` deixa a copa passar da propria celula.
	##
	## Uma arvore que cabe no tile deixa chao a mostra entre ela e a vizinha, e a
	## mata sai como uma fileira de brocolis — foi o que a captura do mapa-mundi
	## mostrou contra a referencia, onde a copa e um tapete FECHADO. Passando de
	## um tile, as copas se tocam e a mata vira massa.
	##
	## Isso e proibido num campo de batalha, e por isso o padrao e um: la a
	## arvore diz onde nao se pisa, e uma copa que invade a celula vizinha mente
	## sobre a regra do jogo. No mapa-mundi nao se luta, e a mata e paisagem.
	var largo := (0.86 + float((k / 5) % 4) * 0.09) \
		* float(_b.get("largo_bloqueio", 1.0))
	## O teto é sobre o VOLUME, não sobre a altura: coluna fina e alta não
	## esconde ninguém, copa larga e alta esconde. A largura entra na conta
	## para as duas coisas caberem na mesma regra.
	alta = minf(alta, TETO_DENTRO / maxf(largo, 0.6))
	## E o teto liso do guia, sobre a altura final da peca montada — tronco MAIS
	## copa, que sao duas malhas nas mesmas poses. Medir so o tronco devolvia
	## 0,53 H para uma arvore de 0,90 H, e foi assim que ela passou despercebida.
	var sem_teto := alta
	## O TETO ENCOLHE A PECA, e nao a achata.
	##
	## A primeira versao cortava so o `alta`. A largura ficava onde estava, e o
	## cone da arvore virava DISCO: medida a razao largura/altura das onze
	## pecas, ela saltou de 0,23-0,77 para 0,59-1,00, e `passo` chegou a 1,00 —
	## tao largo quanto alto. Floresta feita de arbusto e um defeito diferente
	## do que o teto conserta, e **nenhum dos cinco numeros do guia reprova**:
	## quem viu foi o olho na captura, e a razao medida depois confirmou.
	##
	## Multiplicando os tres eixos pelo mesmo fator, a arvore fica pequena e
	## continua arvore.
	var fator := minf(1.0, TETO_ARENA / maxf(alta * _alto_natural_do_bloqueio(), 0.01))
	alta *= fator
	largo *= fator
	var desta := alta * _alto_natural_do_bloqueio()
	if desta >= _bloqueio_mais_alto:
		_bloqueio_mais_alto = desta
		_bloqueio_sem_teto = sem_teto * _alto_natural_do_bloqueio()
		_bloqueio_largura = largo * _largo_natural_do_bloqueio()
	var t := Transform3D(Basis.IDENTITY.scaled(Vector3(largo, alta, largo)),
		Vector3(float(c.x) * TILE, base, float(c.y) * TILE))
	## Casa gira em QUARTOS de volta; o resto do cenário, em vinte e quatro
	## avos. A diferença é o que separa construído de caído: pedra e árvore não
	## têm frente, e uma fileira delas toda no mesmo ângulo lê como carimbo —
	## por isso o passo fino. Casa tem frente, e uma praça de casas tortas em
	## trinta graus não lê como povoado, lê como terremoto.
	var passos := 4.0 if casa else 24.0
	return t.rotated_local(Vector3.UP, float(k % int(passos)) * (TAU / passos))


## A altura da peca de bloqueio deste bioma com escala 1, do pe ao ponto mais
## alto — contando a segunda camada, que e a copa da arvore.
##
## Guardada por bioma porque a malha e a mesma o campo inteiro e montar uma
## malha por celula so para medir custaria mais que o resto da montagem.
func _largo_natural_do_bloqueio() -> float:
	var id := String(_b["bloqueio"]) + "#largo"
	if _alto_natural.has(id):
		return float(_alto_natural[id])
	var largo := 0.0
	var m := _malha_bloqueio()
	if m != null:
		largo = maxf(m.get_aabb().size.x, m.get_aabb().size.z)
	var extra := _camada_extra()
	if not extra.is_empty() and extra["malha"] != null:
		var a := (extra["malha"] as Mesh).get_aabb()
		largo = maxf(largo, maxf(a.size.x, a.size.z))
	_alto_natural[id] = largo
	return largo


func _alto_natural_do_bloqueio() -> float:
	var id := String(_b["bloqueio"])
	if _alto_natural.has(id):
		return float(_alto_natural[id])
	var alto := 0.0
	var m := _malha_bloqueio()
	if m != null:
		alto = m.get_aabb().end.y
	var extra := _camada_extra()
	if not extra.is_empty() and extra["malha"] != null:
		alto = maxf(alto, (extra["malha"] as Mesh).get_aabb().end.y)
	_alto_natural[id] = alto
	return alto


## Rocha maciça no lugar do abismo. Só a caverna usa: lá o vazio não é um poço,
## é a montanha que ninguém escavou.
func _pose_macico(c: Vector2i) -> Transform3D:
	var k := _chave(c)
	var alta := 1.15 + float(k % 4) * 0.14
	## Gruta de masmorra: o macico e PAREDAO, e nao degrau. Nas fotos de
	## referencia a rocha sobe duas a tres vezes a altura de quem anda e fecha o
	## quadro dos lados; com a altura da caverna de batalha (1,15 a 1,57) ela
	## saiu como uma fileira de caixotes, e o jogador via por cima da gruta.
	##
	## Mas SO no contorno. A primeira versao subiu tambem os blocos do meio da
	## sala, e a captura mostrou o problema: a camera olha do sul, e uma rocha
	## de tres unidades no meio da camara esconde tudo o que esta atras dela —
	## inclusive o bicho, que e a razao de a masmorra existir. Nas fotos a
	## rocha alta so fecha os lados; dentro, o que ha e pedra baixa.
	if bool(_b.get("rocha", false)):
		var borda := c.x <= 0 or c.y <= 0 or c.x >= grid.width - 1
		## 22/09/2026: a masmorra virou planta de SALAS e corredores, e a pedra
		## baixa do miolo nao separava sala de sala — a captura mostrou entulho
		## espalhado no lugar de parede. O miolo subiu para uma pessoa e meia:
		## le como parede, e a camera, que olha de cima e do sul, ainda enxerga
		## o grupo do outro lado dela.
		alta = (2.9 + float(k % 5) * 0.28) if borda else (1.55 + float(k % 4) * 0.12)
	var t := Transform3D(Basis.IDENTITY.scaled(Vector3(1.0, alta, 1.0)),
		Vector3(float(c.x) * TILE, -ESPESSURA, float(c.y) * TILE))
	return t.rotated_local(Vector3.UP, float(k % 8) * (TAU / 8.0))


## A malha de um bloqueio, com altura 1 — a escala da instância dá a altura
## final. Montada com SurfaceTool: é o padrão do projeto para malha estática,
## e ela é montada uma vez por batalha.
func _malha_bloqueio() -> Mesh:
	match String(_b["bloqueio"]):
		"casa":
			return _malha_casa()
		"movel":
			return _malha_movel()
		"arvore":
			return _malha_arvore()
		"estalagmite":
			return _malha_estalagmite()
		"rocha":
			return _malha_rocha()
		_:
			return _malha_coluna()


## Coluna quebrada de alvenaria: fuste em oito lados, quebrado no topo.
func _malha_coluna() -> Mesh:
	var st := LowPoly.abrir()
	var r := Rect2(0.02, 0.02, 0.96, 0.96)
	var branco := Color.WHITE
	## Oito lados de propósito: é a silhueta de PS1, e é o que separa "coluna"
	## de "cilindro liso" à distância em que o jogo é visto.
	_prisma(st, 8, 0.36, 0.30, 1.0, r, branco)
	## Coroa quebrada: um bloco torto no alto, para a fileira não parecer
	## estampada.
	LowPoly.caixa(st, Vector3(0.05, 1.02, 0.0), Vector3(0.5, 0.10, 0.44), r, branco)
	return LowPoly.fechar(st)


## Segunda camada de um bloqueio: malha e material próprios, desenhados sobre
## as mesmas poses da primeira. Vazio quando o bloqueio é de um material só.
func _camada_extra() -> Dictionary:
	match String(_b["bloqueio"]):
		"casa":
			## O telhado e camada propria pelo mesmo motivo que a copa da
			## arvore: um `MultiMesh` tem UM material, e casa de uma cor so nao
			## le como casa — le como caixa. A telha e o que da o telhado, e o
			## telhado e o que da a casa.
			return {
				"malha": _malha_telhado(),
				"mat": RetroTexture.material(
					_tex_pedra(23, _b.get("telhado", _b["parede"]))),
			}
		"movel":
			## A TAMPA do movel, em pano. Mesmo motivo do telhado e da copa: um
			## `MultiMesh` tem um material so, e um bau inteiro da cor da madeira
			## le como caixote. O pano por cima e o que diz que ali mora gente.
			return {
				"malha": _malha_pano(),
				"mat": RetroTexture.material(_tex_pedra(26, _b["anel"])),
			}
		"arvore":
			return {
				"malha": _malha_copa(),
				"mat": RetroTexture.material(RetroTexture.folhagem(22, _b["musgo_b"])),
			}
	return {}


## A rocha maciça é mais clara que a parede dos degraus de propósito: é o fundo
## contra o qual a silhueta das unidades tem de se recortar, e fundo do mesmo
## valor que o chão apaga a diferença entre onde se passa e onde não se passa.
func _mat_macico() -> Material:
	## Na gruta a parede e mais CLARA que o chao, como nas fotos: e o contraste
	## entre os dois que desenha onde a gruta acaba. Escurecida (como na caverna
	## de batalha), a parede sumia no chao e a gruta perdia o contorno.
	if bool(_b.get("rocha", false)):
		return RetroTexture.material(RetroTexture.rocha(57, _b["coluna"]))
	return RetroTexture.material(_tex_pedra(7, _b["coluna"].darkened(0.28)))


## Casa, camada de baixo: as PAREDES.
##
## Uma caixa, e de propósito. A tentação aqui é detalhar — porta, janela,
## chaminé — e ela está errada por duas razões que a folha de estilo do projeto
## já responde para todo o resto do cenário: a leitura do jogo é sprite 2D sobre
## cenário 3D, e o que tem de ser lido é a PESSOA; e a casa é desenhada por
## `MultiMesh`, com um material só, então detalhe vira relevo sem cor e some na
## distância em que o jogo é visto. O que separa casa de caixa não é a porta —
## é o telhado, que é a camada de cima.
##
## A parede sobe até 0,62 da altura da instância. O resto é telhado: proporção
## de casa baixa, que é o que a praça pede. Casa mais alta que larga leria como
## torre, e torre num povoado de doze casas é castelo.
func _malha_casa() -> Mesh:
	var st := LowPoly.abrir()
	var r := Rect2(0.02, 0.02, 0.96, 0.96)
	## Um pouco mais estreita que o tile: a parede tem de encostar no chão sem
	## invadir a junta, senão a fileira de casas vira um muro contínuo.
	LowPoly.caixa(st, Vector3(0.0, 0.31, 0.0), Vector3(0.80, 0.62, 0.74),
		r, Color.WHITE)
	## Puxadinho: um segundo volume mais baixo, encostado de lado. É o que
	## impede a fileira de sair estampada — a mesma razão da coroa quebrada da
	## coluna, e a mesma da terceira ponta da estalagmite.
	LowPoly.caixa(st, Vector3(0.30, 0.17, 0.22), Vector3(0.36, 0.34, 0.34),
		r, Color(0.94, 0.94, 0.94))
	return LowPoly.fechar(st)


## Movel, camada de baixo: o CORPO.
##
## Uma arca: caixa baixa, tampa levemente maior que o corpo, e um pe de cada
## lado. Baixa de proposito — 0,52 da altura da instancia, contra 0,62 da casa.
## Movel alto vira armario, armario esconde a pessoa, e esconder a pessoa e o
## que o cenario deste jogo tem proibido desde o primeiro campo.
##
## Nao ha mesa, cadeira e prateleira separadas. O motivo e o mesmo da casa: uma
## forma so, girada e escalada, e o que faz o bloqueio ser RECONHECIVEL — quem
## entra numa sala precisa saber num relance por onde nao passa.
func _malha_movel() -> Mesh:
	var st := LowPoly.abrir()
	var r := Rect2(0.02, 0.02, 0.96, 0.96)
	var branco := Color.WHITE
	## Corpo, recuado das juntas para dois moveis vizinhos nao virarem um banco
	## corrido.
	LowPoly.caixa(st, Vector3(0.0, 0.30, 0.0), Vector3(0.72, 0.44, 0.62), r, branco)
	## Pes: dois blocos curtos nas pontas. Sao eles que levantam o movel do chao
	## um dedo — movel encostado no piso le como buraco no piso.
	LowPoly.caixa(st, Vector3(-0.26, 0.05, 0.0), Vector3(0.12, 0.14, 0.56), r,
		Color(0.86, 0.86, 0.86))
	LowPoly.caixa(st, Vector3(0.26, 0.05, 0.0), Vector3(0.12, 0.14, 0.56), r,
		Color(0.86, 0.86, 0.86))
	return LowPoly.fechar(st)


## Movel, camada de cima: o PANO por cima.
##
## Passa da borda do corpo (0,80 contra 0,72) pelo mesmo motivo que o beiral do
## telhado passa da parede: rente ao prumo le como tampa; sobrando, le como pano
## posto por alguem. E a sobra que faz a sombra que conta essa historia.
func _malha_pano() -> Mesh:
	var st := LowPoly.abrir()
	var r := Rect2(0.02, 0.02, 0.96, 0.96)
	LowPoly.caixa(st, Vector3(0.0, 0.55, 0.0), Vector3(0.80, 0.09, 0.70),
		r, Color.WHITE)
	return LowPoly.fechar(st)


## Casa, camada de cima: o TELHADO de duas águas.
##
## `tronco` com o topo esmagado em X e inteiro em Z dá uma cumeeira ao longo do
## eixo Z — duas águas de verdade, e não uma pirâmide. A pose gira a instância
## em passos de 24 avos de volta, então metade das casas fica com a cumeeira
## atravessada em relação à outra metade, que é o que faz um povoado parecer um
## povoado e não um loteamento.
##
## O beiral passa da parede (0,98 contra 0,80): telhado rente ao prumo lê como
## tampa de caixa. É o beiral que projeta a sombra que diz "isto é um telhado".
func _malha_telhado() -> Mesh:
	var st := LowPoly.abrir()
	var r := Rect2(0.02, 0.02, 0.96, 0.96)
	LowPoly.tronco(st, Vector3(0.0, 0.79, 0.0), Vector3(0.98, 0.34, 0.92),
		Vector2(0.10, 0.94), r, Color.WHITE)
	## Chaminé: um bloco fino atravessando a água do telhado. É o único detalhe
	## que sobrevive à distância, porque quebra a SILHUETA em vez de pedir cor.
	LowPoly.caixa(st, Vector3(-0.24, 1.02, 0.26), Vector3(0.16, 0.30, 0.16),
		r, Color(0.88, 0.88, 0.88))
	## Telhadinho do puxadinho, na mesma direção do de baixo.
	LowPoly.tronco(st, Vector3(0.30, 0.40, 0.22), Vector3(0.50, 0.16, 0.48),
		Vector2(0.14, 0.92), r, Color(0.96, 0.96, 0.96))
	return LowPoly.fechar(st)


## Árvore, camada de baixo: só o tronco.
func _malha_arvore() -> Mesh:
	var st := LowPoly.abrir()
	_prisma(st, 6, 0.17, 0.12, 0.70, Rect2(0.02, 0.02, 0.96, 0.96), Color.WHITE)
	return LowPoly.fechar(st)


## Árvore, camada de cima: três massas de copa, cada uma menor e mais alta.
##
## A copa é deliberadamente BAIXA e LARGA. Copa alta ficaria acima da linha da
## câmera e não apareceria em quadro nenhum — e o que a floresta precisa dar ao
## jogador não é sombra, é a informação "daqui não dá para ver nem passar".
##
## Três massas e não uma: uma só, por melhor escalada que fosse, chegava como
## um cone liso — abajur, não árvore. A silhueta escalonada é o que a época
## fazia, e é o que separa as duas coisas à distância em que o jogo é visto.
func _malha_copa() -> Mesh:
	var st := LowPoly.abrir()
	var r := Rect2(0.02, 0.02, 0.96, 0.96)
	var verde := Color.WHITE
	LowPoly.tronco(st, Vector3(0.0, 0.72, 0.0), Vector3(0.84, 0.26, 0.84),
		Vector2(0.78, 0.78), r, verde)
	LowPoly.tronco(st, Vector3(0.04, 0.93, -0.02), Vector3(0.66, 0.22, 0.66),
		Vector2(0.62, 0.62), r, verde.darkened(0.06))
	LowPoly.tronco(st, Vector3(-0.02, 1.09, 0.03), Vector3(0.44, 0.18, 0.44),
		Vector2(0.28, 0.28), r, verde.darkened(0.12))
	return LowPoly.fechar(st)


## Estalagmite: prisma que afina até quase nada, com uma irmã menor ao lado.
func _malha_estalagmite() -> Mesh:
	var st := LowPoly.abrir()
	var r := Rect2(0.02, 0.02, 0.96, 0.96)
	_prisma(st, 6, 0.40, 0.06, 1.0, r, Color.WHITE)
	_prisma(st, 5, 0.20, 0.04, 0.55, r, Color.WHITE, Vector3(0.30, 0.0, 0.18))
	## Terceira ponta baixa, encostada do outro lado: o grupo de três é o que
	## separa "estalagmite" de "cone".
	_prisma(st, 5, 0.16, 0.03, 0.38, r, Color.WHITE, Vector3(-0.26, 0.0, -0.16))
	return LowPoly.fechar(st)


## Rocha: um bloco largo afinando, com uma lasca encostada. Serve de pedregulho
## no desfiladeiro e de bloco de gelo na geleira — a mesma forma, outra cor.
func _malha_rocha() -> Mesh:
	var st := LowPoly.abrir()
	var r := Rect2(0.02, 0.02, 0.96, 0.96)
	LowPoly.tronco(st, Vector3(0.0, 0.42, 0.0), Vector3(0.88, 0.84, 0.80),
		Vector2(0.55, 0.62), r, Color.WHITE)
	LowPoly.tronco(st, Vector3(0.26, 0.86, 0.10), Vector3(0.46, 0.42, 0.42),
		Vector2(0.30, 0.35), r, Color(0.92, 0.94, 0.98))
	return LowPoly.fechar(st)


## Bloco de rocha maciça para o abismo da caverna, altura 1.
func _malha_macico() -> Mesh:
	var st := LowPoly.abrir()
	var r := Rect2(0.02, 0.02, 0.96, 0.96)
	## Na gruta de masmorra o bloco tem ESCARPA: uma base cheia e um topo
	## menor, deslocado e mais estreito. Como cada instancia gira em oitavos de
	## volta (`_pose_macico`), o topo cai para um lado diferente em cada casa, e
	## a fileira de blocos vira uma crista irregular — que e o contorno da rocha
	## nas fotos. Bloco reto de ponta a ponta leu como muro de tijolo.
	if bool(_b.get("rocha", false)):
		LowPoly.tronco(st, Vector3(0.0, 0.34, 0.0), Vector3(TILE * 1.04, 0.68, TILE * 1.04),
			Vector2(0.94, 0.90), r, Color.WHITE)
		LowPoly.tronco(st, Vector3(0.10, 0.83, 0.06), Vector3(TILE * 0.96, 0.34, TILE * 0.92),
			Vector2(0.58, 0.66), r, Color(0.94, 0.96, 0.95))
		return LowPoly.fechar(st)
	LowPoly.tronco(st, Vector3(0.0, 0.5, 0.0), Vector3(TILE, 1.0, TILE),
		Vector2(0.86, 0.86), r, Color.WHITE)
	return LowPoly.fechar(st)


## Prisma de N lados, de raio variável, apoiado em y=0 e de altura `alta`.
##
## Existe porque `CylinderMesh` não aceita cor de vértice nem entra num
## SurfaceTool: para a peça ganhar volume pelo tom da face (que é o que o
## LowPoly faz no jogo inteiro), a lateral tem de ser escrita à mão.
func _prisma(st: SurfaceTool, lados: int, raio_baixo: float, raio_alto: float,
		alta: float, r: Rect2, cor: Color, desvio := Vector3.ZERO) -> void:
	for i in range(lados):
		var a0 := TAU * float(i) / float(lados)
		var a1 := TAU * float(i + 1) / float(lados)
		var pb0 := desvio + Vector3(cos(a0) * raio_baixo, 0.0, sin(a0) * raio_baixo)
		var pb1 := desvio + Vector3(cos(a1) * raio_baixo, 0.0, sin(a1) * raio_baixo)
		var pa1 := desvio + Vector3(cos(a1) * raio_alto, alta, sin(a1) * raio_alto)
		var pa0 := desvio + Vector3(cos(a0) * raio_alto, alta, sin(a0) * raio_alto)
		var n := Vector3(cos((a0 + a1) * 0.5), 0.0, sin((a0 + a1) * 0.5))
		_quad(st, pb0, pb1, pa1, pa0, n, r, cor)
	## Tampa. Um leque de triângulos; sem ela o prisma fica oco visto de cima,
	## e a câmera tática olha de cima.
	var meio := desvio + Vector3(0.0, alta, 0.0)
	for i in range(lados):
		var a0 := TAU * float(i) / float(lados)
		var a1 := TAU * float(i + 1) / float(lados)
		var p0 := desvio + Vector3(cos(a0) * raio_alto, alta, sin(a0) * raio_alto)
		var p1 := desvio + Vector3(cos(a1) * raio_alto, alta, sin(a1) * raio_alto)
		st.set_normal(Vector3.UP)
		st.set_color(LowPoly.tonalizar(cor, Vector3.UP))
		st.set_uv(r.get_center())
		st.add_vertex(meio)
		st.set_uv(r.position)
		st.add_vertex(p0)
		st.set_uv(r.end)
		st.add_vertex(p1)


## Uma face de quatro cantos, de um lado só.
##
## `LowPoly.chapa` faria o mesmo, mas desenha os DOIS lados — o que é certo para
## uma capa e errado para a lateral de um prisma sólido, onde a face de dentro
## nunca é vista e dobraria a contagem de triângulos à toa.
func _quad(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, d: Vector3,
		n: Vector3, r: Rect2, cor: Color) -> void:
	var tom := LowPoly.tonalizar(cor, n)
	for tri: Array in [[a, b, c], [a, c, d]]:
		for i in range(3):
			st.set_normal(n)
			st.set_color(tom)
			st.set_uv(Vector2(r.position.x if i == 0 else r.end.x,
				r.end.y if i < 2 else r.position.y))
			st.add_vertex(tri[i])


## --- Tapete de chão (MultiMesh) ----------------------------------------
##
## Miudezas em cima do campo. São enfeite, e enfeite num jogo tático obedece a
## duas regras para não atrapalhar: fica BAIXO (nada que esconda uma unidade ou
## o destaque do tile) e fica FORA do centro da célula (o cursor e o realce
## continuam limpos). O que elas resolvem é a monotonia — noventa tampas de
## textura repetida leem como planilha, não como lugar.
##
## Antes cada tufo era um MeshInstance3D. Passaram a ser MultiMesh por região:
## o mesmo desenho, um nó por quadrante em vez de um nó por tufo, e o descarte
## por quadrante continua existindo — que é justamente o que um MultiMesh único
## do mapa inteiro jogaria fora.
## --- Peca rasteira: moita e pedra solta ------------------------------------
##
## O guia (§4) pede **1 objeto a cada 3 celulas** no campo de batalha, e nomeia
## quatro: arvore de copa cheia, moita, pedra solta, tronco caido. Medido em
## 09/10/2026, o construtor so tinha o primeiro — e 18 dos 20 campos ficavam
## fora da conta, oito deles com **zero** objeto. `Tapete` e `Cacos` existem mas
## sao decalque rente ao chao: sujeira do §3, nao objeto do §4.
##
## O guia tambem diz **"nada fica sozinho: peca grande sempre leva uma pequena
## ao pe"**, e nenhuma levava, porque nao havia peca pequena para levar.
##
## ## Por que a peca rasteira NAO BLOQUEIA
##
## O bloqueio sai da grade (`#`/`H`), que e regra de jogo. Encher o campo
## acrescentando celulas bloqueadas mudaria o tabuleiro e o equilibrio das
## lutas, que nao e enfeite e nao e desta frente.
##
## Entao a peca rasteira e CENARIO: nasce em celula onde se PISA. Isso impoe o
## tamanho dela — se ela parecer obstaculo, a tela passa a mentir sobre a regra,
## que e o defeito que este projeto persegue desde a tela de titulo. Dai o teto
## baixo: moita ate 0,35 H, pedra ate 0,25 H. Um terco de pessoa nao se confunde
## com parede.
const RASTEIRO_MOITA := 0.35 * 1.31
const RASTEIRO_PEDRA := 0.25 * 1.31
## O guia: uma peca a cada tres celulas de chao.
const CELULAS_POR_PECA := 3


## Espalha moita e pedra solta pelo chao ate o campo ter uma peca a cada tres
## celulas, garantindo primeiro uma peca ao pe de cada bloqueio.
func _montar_rasteiro() -> void:
	## Rua, sala e povoado tem a propria mobilia e a propria regra de limpeza; o
	## guia conta peca por celula numa linha propria para cada um.
	##
	## `entorno == "sala"` entra na guarda por fora dos outros tres: um comodo
	## pode nao ser mobiliado nem ter fachada — a sala de masmorra e assim — e
	## sem esta linha ele ganharia pedra solta espalhada pelo assoalho. Pedra no
	## chao de uma taberna nao e adorno, e a mesma leitura de LIXO que tirou o
	## caco da rua calcada (ver `_montar_tapete`).
	if _chao_continuo() or _mobiliado() or _com_fachada():
		return
	if String(_b["entorno"]) == "sala":
		return
	var chao: Array[Vector2i] = []
	var bloqueios: Array[Vector2i] = []
	for y in range(grid.height):
		for x in range(grid.width):
			var c := Vector2i(x, y)
			var t := grid.terreno(c)
			if t == "mar" or t == "abismo":
				continue
			if grid.pisavel(c):
				chao.append(c)
			else:
				bloqueios.append(c)
	if chao.is_empty():
		return
	var alvo := int(ceil(float(chao.size()) / float(CELULAS_POR_PECA))) - bloqueios.size()
	if alvo <= 0 and bloqueios.is_empty():
		return

	## PRIMEIRO a companhia: cada bloqueio ganha uma peca ao pe. "Nada fica
	## sozinho" e o item que a densidade sozinha nao cumpre — um campo pode
	## bater a conta com pecas grandes espalhadas e continuar sem nenhuma
	## pequena em lugar nenhum, que e como os onze campos estavam.
	var escolhidas := {}
	for b: Vector2i in bloqueios:
		var k := _chave(b)
		for i in 4:
			var d: Vector2i = [Vector2i(1, 0), Vector2i(0, 1),
				Vector2i(-1, 0), Vector2i(0, -1)][(k + i) % 4]
			var v := b + d
			if grid.dentro(v) and grid.pisavel(v) and not escolhidas.has(v):
				escolhidas[v] = true
				break

	## DEPOIS o resto, por ordem de chave — espalhamento determinista que acerta
	## a contagem na mosca, em vez de um `k % n` que erra o alvo por campo.
	if escolhidas.size() < alvo:
		var sobra := chao.duplicate()
		sobra.sort_custom(func(a: Vector2i, b: Vector2i) -> bool:
			return _chave(a) < _chave(b))
		for c: Vector2i in sobra:
			if escolhidas.size() >= alvo:
				break
			escolhidas[c] = true

	var com_folha := String(_b["bloqueio"]) == "arvore"
	var moitas := _novas_regioes()
	var pedras := _novas_regioes()
	for c: Vector2i in escolhidas:
		var k := _chave(c)
		## Moita so onde a mata e a peca grande do bioma. Arbusto verde numa
		## geleira nao e peca pequena: e peca errada, e o guia pede que o adorno
		## EXPLIQUE o terreno (ver `_alvo_do_tapete`).
		if com_folha and k % 2 == 0:
			moitas[_regiao(c)].append(_pose_rasteira(c, k, RASTEIRO_MOITA, 0.62))
		else:
			pedras[_regiao(c)].append(_pose_rasteira(c, k, RASTEIRO_PEDRA, 0.50))
	_emitir(_raiz_cenario, "Moita", _malha_copa(),
		RetroTexture.material(RetroTexture.folhagem(31, _b["musgo_b"])), moitas)
	_emitir(_raiz_cenario, "Pedra", _malha_rocha(),
		RetroTexture.material(_tex_pedra(32, _b["coluna"])), pedras)


## A pose de uma peca rasteira: encostada na BEIRADA da celula, e nao no meio.
##
## No meio ela fica debaixo do boneco, que e onde o jogador precisa enxergar o
## proprio personagem e a marca de alcance. Na beirada ela some sob o pe de
## ninguem e ainda quebra a linha reta do quadriculado, que e metade do servico.
func _pose_rasteira(c: Vector2i, k: int, alto: float, largo: float) -> Transform3D:
	var natural := maxf(_malha_copa().get_aabb().end.y, 0.01)
	var escala := Vector3(largo, alto / natural, largo)
	var canto := Vector2(0.30, 0.30) * Vector2(
		1.0 if k % 2 == 0 else -1.0, 1.0 if (k / 2) % 2 == 0 else -1.0)
	var pos := Vector3(float(c.x) * TILE + canto.x,
		float(grid.altura(c)) * DEGRAU, float(c.y) * TILE + canto.y)
	var t := Transform3D(Basis.IDENTITY.scaled(escala), pos)
	return t.rotated_local(Vector3.UP, float(k % 24) * (TAU / 24.0))


func _montar_tapete() -> void:
	## Rua nao tem caco no chao.
	##
	## O adorno de chao — seixo, junco, lasca — existe para quebrar a monotonia
	## de um campo de batalha, e faz isso bem. Num povoado ele vira LIXO: a
	## captura mostrou lascas de madeira espalhadas por uma praca calcada, como
	## se ninguem varresse ali ha um ano. A rua da referencia e limpa, e a
	## variacao dela vem da propria pedra.
	if _chao_continuo():
		return
	var tipo := String(_b["tapete"])
	if tipo == "":
		return

	var poses := _novas_regioes()
	var extras := _novas_regioes()
	for y in range(grid.height):
		for x in range(grid.width):
			var c := Vector2i(x, y)
			var terreno := grid.terreno(c)
			var k := _chave(c)
			if k % 3 != 0:
				continue
			var alvo := _alvo_do_tapete(tipo)
			if terreno == alvo:
				poses[_regiao(c)].append(_pose_tapete(c, k, 1.0))
			elif terreno == "escombro" and tipo == "cacos":
				extras[_regiao(c)].append(_pose_tapete(c, k, 0.85))

	_emitir(_raiz_cenario, "Tapete", _malha_tapete(tipo), _mat_tapete(tipo), poses)
	if tipo == "cacos":
		_emitir(_raiz_cenario, "Cacos",
			_malha_tapete("seixo"),
			RetroTexture.material(RetroTexture.escombro(12, _b["escombro"])), extras)


## Em que tipo de piso cada adorno nasce. É o que faz o adorno EXPLICAR o
## terreno em vez de só enfeitá-lo: junco só existe onde a água custa 3, lasca
## de gelo só onde a neve custa 2.
func _alvo_do_tapete(tipo: String) -> String:
	match tipo:
		"junco": return "agua"
		"lasca": return "escombro"
		"seixo": return "laje"
		_: return "musgo"


func _mat_tapete(tipo: String) -> Material:
	match tipo:
		"junco":
			return RetroTexture.material(RetroTexture.musgo(11,
				_b["musgo_b"].darkened(0.2), _b["musgo_b"].lightened(0.15)))
		"samambaia":
			return RetroTexture.material(RetroTexture.folhagem(22, _b["musgo_b"]))
		"lasca":
			return RetroTexture.material(RetroTexture.gelo(23, _b["laje"].lightened(0.12)), false)
		"seixo":
			return RetroTexture.material(_tex_pedra(11, _b["escombro"].darkened(0.12)))
		_:
			return RetroTexture.material(_tex_pedra(11, _b["musgo_b"]))


func _malha_tapete(tipo: String) -> Mesh:
	var st := LowPoly.abrir()
	var r := Rect2(0.02, 0.02, 0.96, 0.96)
	var branco := Color.WHITE
	match tipo:
		"junco":
			## Três hastes de alturas diferentes. Alto o bastante para se ver
			## quebrando a lâmina d'água, baixo o bastante para não passar do
			## joelho de ninguém.
			for i: int in [0, 1, 2]:
				var dx := (float(i) - 1.0) * 0.09
				var h := 0.34 + float(i) * 0.08
				LowPoly.caixa(st, Vector3(dx, h * 0.5, float(i) * 0.05),
					Vector3(0.035, h, 0.035), r, branco)
		"samambaia":
			## Leque de chapas. Aqui a chapa se paga: a samambaia é achatada de
			## verdade, e o LowPoly.chapa já desenha o verso mais escuro, então
			## ela não some ao virar contra a luz.
			for i: int in [0, 1, 2, 3]:
				var ang := TAU * float(i) / 4.0 + 0.4
				var d := Vector3(cos(ang), 0.0, sin(ang)) * 0.20
				LowPoly.chapa(st, Vector3.ZERO, d + Vector3(0.0, 0.05, 0.0),
					d + Vector3(0.0, 0.22, 0.0), Vector3(0.0, 0.14, 0.0), r, branco)
		"lasca":
			LowPoly.ponta(st, Vector3(0.0, 0.0, 0.0), Vector2(0.16, 0.13), 0.26, r, branco)
			LowPoly.ponta(st, Vector3(0.12, 0.0, 0.08), Vector2(0.10, 0.09), 0.15, r, branco)
		"seixo":
			LowPoly.tronco(st, Vector3(0.0, 0.05, 0.0), Vector3(0.20, 0.10, 0.16),
				Vector2(0.6, 0.6), r, branco)
			LowPoly.tronco(st, Vector3(0.13, 0.03, 0.09), Vector3(0.12, 0.06, 0.10),
				Vector2(0.6, 0.6), r, branco)
		_:
			## Tufo de mato: dois blocos baixos, um em cima do outro.
			##
			## Primeiro foram três chapas cruzadas, que é o truque clássico de
			## mato. Não funcionou: os shaders PSX descartam a face de trás e
			## não têm realce, então a chapa vista de lado chegava quase preta.
			## Bloco tem as seis faces iluminadas e sempre lê verde.
			LowPoly.caixa(st, Vector3(0.0, 0.06, 0.0), Vector3(0.24, 0.12, 0.21), r, branco)
			LowPoly.caixa(st, Vector3(0.03, 0.16, 0.02), Vector3(0.15, 0.10, 0.13), r, branco)
	return LowPoly.fechar(st)


func _pose_tapete(c: Vector2i, k: int, escala: float) -> Transform3D:
	var base := topo(c)
	## Fora do centro da célula: o realce do cursor precisa ficar limpo.
	var dx := (float(k % 7) / 7.0 - 0.5) * 0.60
	var dz := (float((k / 7) % 7) / 7.0 - 0.5) * 0.60
	var s := escala * (0.80 + float((k / 49) % 5) * 0.11)
	var t := Transform3D(Basis.IDENTITY.scaled(Vector3(s, s, s)),
		base + Vector3(dx, 0.0, dz))
	return t.rotated_local(Vector3.UP, float(k % 32) * (TAU / 32.0))


## --- Regiões do MultiMesh ----------------------------------------------

func _novas_regioes() -> Array:
	var fora: Array = []
	for i in range(_REGIOES * _REGIOES):
		fora.append([] as Array[Transform3D])
	return fora


func _regiao(c: Vector2i) -> int:
	var fx := mini(int(float(c.x) * float(_REGIOES) / float(maxi(1, grid.width))), _REGIOES - 1)
	var fy := mini(int(float(c.y) * float(_REGIOES) / float(maxi(1, grid.height))), _REGIOES - 1)
	return fy * _REGIOES + fx


## Emite um MultiMeshInstance3D por região não vazia.
##
## Um conjunto por região, e não um só para tudo, é a consequência direta da
## limitação do manual: sem culling por instância, o que estiver junto num
## MultiMesh é desenhado junto. Separado por quadrante, a câmera fechada num
## canto do campo descarta os outros três de uma vez.
func _emitir(pai: Node3D, nome: String, malha: Mesh, mat: Material, regioes: Array) -> void:
	if malha == null:
		return
	for i in range(regioes.size()):
		var poses: Array = regioes[i]
		if poses.is_empty():
			continue
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = malha
		mm.instance_count = poses.size()
		for j in range(poses.size()):
			mm.set_instance_transform(j, poses[j])

		var no := MultiMeshInstance3D.new()
		no.multimesh = mm
		no.material_override = mat
		no.name = "%s_%d" % [nome, i]
		pai.add_child(no)

		_mm_instancias += poses.size()
		_mm_conjuntos += 1


## Emite um conjunto único, sem divisão por região. Usado só para o que está
## SEMPRE inteiro em quadro — o horizonte e o bosque em volta. Dividir esses
## em quadrantes multiplicaria chamada de desenho sem descartar nada.
func _emitir_unico(pai: Node3D, nome: String, malha: Mesh, mat: Material,
		poses: Array) -> void:
	if malha == null or poses.is_empty():
		return
	_emitir(pai, nome, malha, mat, [poses])


## --- Entorno ------------------------------------------------------------

## O que fica FORA da grade. Existe só para a câmera ter para onde olhar quando
## passeia: sem isso, o campo flutua num vazio e o passeio denuncia que o mundo
## acaba na borda do tabuleiro.
func _montar_entorno(mat_pedra: Material, mat_coluna: Material) -> void:
	var meio := centro()
	var entorno := String(_b["entorno"])
	var mat_anel := RetroTexture.material(_tex_pedra(10, _b["anel"]))

	## SALA sai por aqui, antes de tudo o que vem depois.
	##
	## O que vem depois e a maquinaria de um campo de batalha ao ar livre: um
	## chao infinito la no fundo da nevoa, uma plataforma de sustentacao 2,2
	## unidades MAIOR que a grade, e uma tampa escura de fundo de abismo. As
	## tres existem por bons motivos, e nenhum deles vale dentro de casa.
	##
	## A plataforma foi a que estragou a primeira captura: mais larga que o
	## comodo, ela aparecia por fora das paredes como uma borda de madeira em
	## volta da sala, e a taberna lia como uma MESA vista de cima. Sala nao tem
	## beirada; o piso encosta na parede e acaba ali.
	if entorno == "sala":
		_montar_sala(mat_anel)
		return


	## Fundo do poço: uma cor escura no fim da névoa, para nunca haver um
	## buraco por onde se veja o céu por baixo do mundo.
	var chao := MeshInstance3D.new()
	var plano := PlaneMesh.new()
	plano.size = Vector2(260.0, 260.0)
	chao.mesh = plano
	var mat_chao := RetroTexture.material(_tex_pedra(9, _b["anel"].darkened(0.45)))
	chao.mesh.surface_set_material(0, mat_chao)
	chao.material_override = mat_chao
	chao.position = Vector3(meio.x, -26.0, meio.z)
	_raiz_cenario.add_child(chao)

	match entorno:
		"oceano":
			_montar_oceano(mat_anel)
		"gruta":
			_montar_gruta(mat_anel)
		"mata":
			_montar_bosque(mat_coluna)
			_montar_vale(mat_anel, 0.55)
		"planicie":
			_montar_vale(mat_anel, 0.7)
			_montar_horizonte(mat_anel, 1.15)
		_:
			_montar_vale(mat_anel, 1.0)
			_montar_horizonte(mat_anel, 1.0)
			_montar_ruinas_soltas(mat_coluna)

	## Plataforma de sustentação: o "penhasco" em que o campo se apoia.
	var base := MeshInstance3D.new()
	var caixa := BoxMesh.new()
	caixa.size = Vector3(float(grid.width) * TILE + 2.2, 9.0, float(grid.height) * TILE + 2.2)
	base.mesh = caixa
	base.material_override = mat_pedra
	## O topo fica 2,6 abaixo do nível zero, e não rente ao tile mais baixo:
	## rente, a célula de ABISMO — que é desenhada como ausência de tile —
	## mostrava esta tampa quase no mesmo plano do piso, e o buraco lia como um
	## pedaço de chão liso que alguém esqueceu de texturizar.
	base.position = Vector3(meio.x, -2.6 - 4.5, meio.z)
	_raiz_cenario.add_child(base)

	## Fundo do abismo: uma tampa escura logo acima da base. A pedra da base é
	## clara, e clara no fundo de um poço lê como chão, não como profundidade.
	## O que diz "fundo" ao olho é valor baixo.
	var fundo := MeshInstance3D.new()
	var tampa_fundo := PlaneMesh.new()
	tampa_fundo.size = Vector2(float(grid.width) * TILE + 2.0, float(grid.height) * TILE + 2.0)
	fundo.mesh = tampa_fundo
	fundo.material_override = RetroTexture.material(
		_tex_pedra(14, _b["anel"].darkened(0.55)))
	fundo.position = Vector3(meio.x, -2.58, meio.z)
	_raiz_cenario.add_child(fundo)


## O OCEANO: a agua que continua alem da ilha.
##
## Um plano grande e um so, e nao um anel de pecas: mar nao tem silhueta, e o
## que se quer dele e que nao acabe. O truque que faz isso funcionar e a UV
## tirada da posicao — a mesma do calcamento da rua —, entao a textura de agua
## corre continua pelos duzentos metros em vez de repetir o mesmo quadrado.
##
## Ele fica um fio ABAIXO do nivel zero: a orla da ilha e feita de tiles de mar
## na propria grade, e os dois precisam se encontrar sem brigar por
## profundidade. O que se ve na juncao e a lateral do tile de terra, que e
## exatamente a barranca que a referencia mostra na costa.
func _montar_oceano(mat: Material) -> void:
	_montar_raso()
	_montar_espuma()
	var meio := centro()
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var r := 130.0
	var cantos := [
		Vector2(meio.x - r, meio.z - r), Vector2(meio.x + r, meio.z - r),
		Vector2(meio.x + r, meio.z + r), Vector2(meio.x - r, meio.z + r)]
	for i: int in [0, 1, 2, 0, 2, 3]:
		var p: Vector2 = cantos[i]
		## Uma volta da textura a cada 1,1 unidade, e nao a cada 2,6.
		##
		## A textura da agua tem trinta e dois pixels e um zigue-zague dentro. A
		## 2,6 o zigue-zague media dois metros e meio na tela e o oceano lia como
		## papel de parede; a 1,1 o mesmo desenho vira granulado, que e o que o
		## olho aceita como agua vista de cima. E a mesma correcao que a espuma
		## levou, e pelo mesmo motivo.
		st.set_uv(p / 1.1)
		st.set_color(Color.WHITE)
		st.add_vertex(Vector3(p.x, -0.10, p.y))
	st.generate_normals()
	var no := MeshInstance3D.new()
	no.mesh = st.commit()
	no.material_override = RetroTexture.material(
		RetroTexture.agua(62, _b["agua_a"], _b["agua_b"]), false)
	no.name = "Oceano"
	_raiz_cenario.add_child(no)


## A ESPUMA da rebentacao: a faixa clara onde a onda encontra a terra.
##
## Na imagem da referencia ela ocupa a costa inteira e e a segunda coisa mais
## clara do quadro. Nao e enfeite: e o que separa o mar da praia. Sem ela as duas
## se encontram num corte seco, e a ilha parece recortada e colada sobre a agua
## em vez de banhada por ela.
##
## Uma peca por celula de MAR encostada em terra, um fio acima do oceano. Sai da
## propria grade — nao ha lista para manter em dia, e mexer no desenho da ilha
## move a espuma junto.
func _montar_espuma() -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var quantas := 0
	for y in range(grid.height):
		for x in range(grid.width):
			var c := Vector2i(x, y)
			if grid.terreno(c) != "mar":
				continue
			var beira := false
			for d in BattleGrid.CARDEAIS:
				var vz: Vector2i = c + d
				if grid.dentro(vz) and grid.terreno(vz) != "mar":
					beira = true
			if not beira:
				continue
			quantas += 1
			## A peca e ORIENTADA: V=0 aponta para a terra.
			##
			## E o que transforma um quadrado branco numa lingua de onda. A
			## textura tem o degrade escrito em V (ver `RetroTexture.espuma`), e
			## sem girar a peca esse degrade apontaria sempre para o mesmo lado
			## do mapa — a costa norte teria rebentacao e a sul teria uma faixa
			## desbotada virada para o mar aberto.
			var rumo := Vector2.ZERO
			for d2: Vector2i in BattleGrid.CARDEAIS:
				var vz2: Vector2i = c + d2
				if grid.dentro(vz2) and grid.terreno(vz2) != "mar":
					rumo += Vector2(float(d2.x), float(d2.y))
			if rumo == Vector2.ZERO:
				continue
			rumo = rumo.normalized()
			var lado := Vector2(-rumo.y, rumo.x)
			var m := TILE * 0.5
			var meio := Vector2(float(x) * TILE, float(y) * TILE)
			## Um pouco mais larga que o tile na direcao do lado, para duas
			## pecas vizinhas se tocarem em vez de deixarem um dente entre elas.
			var l := m * 1.22
			var cantos := [
				meio - lado * l + rumo * m, meio + lado * l + rumo * m,
				meio + lado * l - rumo * m, meio - lado * l - rumo * m]
			var uvs := [Vector2(0.0, 0.0), Vector2(1.0, 0.0),
				Vector2(1.0, 1.0), Vector2(0.0, 1.0)]
			for i: int in [0, 1, 2, 0, 2, 3]:
				var pp: Vector2 = cantos[i]
				st.set_uv(uvs[i])
				st.set_color(Color.WHITE)
				st.add_vertex(Vector3(pp.x, -0.01, pp.y))
	if quantas == 0:
		return
	st.generate_normals()
	var no := MeshInstance3D.new()
	no.mesh = st.commit()
	## A espuma tem de ser QUASE BRANCA, e nao um azul claro.
	##
	## Estas cores foram acertadas contra o oceano ESCURO de antes, e quando eu
	## clareei a paleta do mundo elas ficaram no mesmo valor da agua: as cento e
	## dezoito celulas continuaram sendo construidas, e nenhuma aparecia. A
	## captura nao me avisou porque nao havia nada de errado na tela — so nao
	## havia espuma, e o que nao existe nao chama atencao.
	##
	## Fica registrado como consequencia de mudanca de paleta: cor calibrada
	## contra um fundo morre quando o fundo muda, sem erro e sem teste vermelho.
	## Transparente, e nao opaca: a espuma e a agua VISTA POR BAIXO de espuma, e
	## o raso tem de continuar aparecendo atraves dela. Opaca, ela recorta a
	## costa numa segunda linha dura logo depois da que ela existe para amaciar.
	no.material_override = PSXMaterial.vidro(RetroTexture.espuma(65))
	no.name = "Espuma"
	_raiz_cenario.add_child(no)


## O RASO: a faixa de agua clara entre a rebentacao e o mar aberto.
##
## Na referencia o oceano tem duas aguas — funda e escura longe, clara junto da
## terra — e e essa diferenca que da FUNDO ao mar. Com um tom so, a ilha parece
## recortada e colada sobre uma cartolina azul; com dois, ela parece assentada
## numa plataforma que afunda.
##
## Duas celulas de distancia da terra, e nao uma: uma so ja e a espuma, e as
## duas juntas ficariam a mesma faixa em dois tons.
func _montar_raso() -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var quantas := 0
	for y in range(grid.height):
		for x in range(grid.width):
			var c := Vector2i(x, y)
			if grid.terreno(c) != "mar":
				continue
			var perto := false
			for dy: int in range(-2, 3):
				for dx: int in range(-2, 3):
					var vz := c + Vector2i(dx, dy)
					if grid.dentro(vz) and grid.terreno(vz) != "mar":
						perto = true
			if not perto:
				continue
			quantas += 1
			var m := TILE * 0.5
			var meio := Vector2(float(x) * TILE, float(y) * TILE)
			var cantos := [
				Vector2(meio.x - m, meio.y - m), Vector2(meio.x + m, meio.y - m),
				Vector2(meio.x + m, meio.y + m), Vector2(meio.x - m, meio.y + m)]
			for i: int in [0, 1, 2, 0, 2, 3]:
				var pp: Vector2 = cantos[i]
				st.set_uv(pp / 1.1)
				st.set_color(Color.WHITE)
				## Abaixo da espuma e acima do mar aberto: as tres aguas em tres
				## alturas, para nenhuma brigar por profundidade com a outra.
				##
				## Os degraus sao de CINCO centimetros, e a primeira versao usou
				## um e meio — o raso simplesmente nao aparecia. Nao era a cor:
				## era precisao de profundidade. O oceano e um quadrado de
				## duzentas e sessenta unidades de lado, e um plano tao grande
				## empurra o plano distante para longe; com a lente a vinte e um,
				## um centimetro e meio cai abaixo do que o buffer distingue e as
				## duas aguas passam a disputar o mesmo pixel. E a terceira vez
				## que este projeto perde tempo com isto, e as tres foram aqui.
				st.add_vertex(Vector3(pp.x, -0.05, pp.y))
	if quantas == 0:
		return
	st.generate_normals()
	var no := MeshInstance3D.new()
	no.mesh = st.commit()
	## Clareado em pouco — e a historia deste numero e um aviso.
	##
	## Subi para 0,26, a captura nao mostrou diferenca nenhuma, e eu escrevi
	## aqui que a culpa era da tinta clara do material da agua. Estava ERRADO.
	## O raso nao aparecia porque estava um centimetro e meio abaixo do oceano
	## e o buffer de profundidade nao separava os dois — a cor nunca tinha sido
	## o problema. Separadas as tres aguas, o mesmo 0,26 puxado para 0,46 saiu
	## BRANCO e cobriu a ilha inteira de um halo leitoso.
	##
	## Fica o registro porque o erro nao foi o numero: foi eu ter explicado uma
	## captura sem diferenca por uma causa que nao medi. Diagnostico por
	## suposicao vira comentario, e comentario errado custa mais caro que
	## codigo errado, porque o proximo confia nele.
	no.material_override = RetroTexture.material(
		RetroTexture.agua(64, Color(_b["agua_a"]).lightened(0.16),
			Color(_b["agua_b"]).lightened(0.14)), false)
	no.name = "Raso"
	_raiz_cenario.add_child(no)


## As paredes de uma SALA: quatro, rentes a borda da grade.
##
## Este entorno existe porque `gruta` nao serve para dentro de casa, e a captura
## mostrou por que em um segundo. A gruta e um anel de rocha a `raio + 18`, uma
## medida pensada para um campo de batalha; numa sala de sete por seis o raio e
## tres e meio, entao o anel ficava a vinte unidades de distancia — um paredao
## bege no horizonte, com a sala flutuando numa plataforma a vista. Fechado, sim.
## Sala, nao.
##
## Aqui a parede encosta no tabuleiro. Ela sobe de abaixo do piso ate acima da
## cabeca, e e ela que esconde a lateral da plataforma — o que fazia o comodo
## parecer uma mesa suspensa no ar.
##
## A parede DA FRENTE fica invisivel, e isso e o recorte da referencia, nao um
## atalho: no video o interior e visto com a parede de ca cortada, senao a
## camera olharia para o lado de fora de uma caixa fechada. Ver
## `parede_da_frente`.
func _montar_sala(mat: Material) -> void:
	var meio := centro()
	var larg := float(grid.width) * TILE
	var alt := float(grid.height) * TILE
	var mat_parede := RetroTexture.material(_tex_parede(27, _b["anel"]))
	## Normais para FORA, na mesma ordem de `parede_da_frente`: -Z, +X, +Z, -X.
	var lados := [
		{"n": Vector3(0.0, 0.0, -1.0), "tam": Vector3(larg + ESPESSURA_PAREDE * 2.0,
			ALTURA_PAREDE, ESPESSURA_PAREDE)},
		{"n": Vector3(1.0, 0.0, 0.0), "tam": Vector3(ESPESSURA_PAREDE, ALTURA_PAREDE,
			alt + ESPESSURA_PAREDE * 2.0)},
		{"n": Vector3(0.0, 0.0, 1.0), "tam": Vector3(larg + ESPESSURA_PAREDE * 2.0,
			ALTURA_PAREDE, ESPESSURA_PAREDE)},
		{"n": Vector3(-1.0, 0.0, 0.0), "tam": Vector3(ESPESSURA_PAREDE, ALTURA_PAREDE,
			alt + ESPESSURA_PAREDE * 2.0)},
	]
	## Uma peca por lado, e a da frente some inteira.
	##
	## Houve uma versao com RODAPE — uma faixa baixa que ficava mesmo no lado da
	## frente, para tapar a espessura do assoalho quando a parede sumia. A ideia
	## estava certa e o resultado estava errado, e so a captura disse por que:
	## o lado da frente e o mais PERTO da lente, e um vulto de um metro colado na
	## camera comia o terco de baixo da tela — mais do que a parede inteira
	## escondia. Cenario perto da lente cobra por unidade, e cobra caro.
	##
	## Sem ele o que aparece na beirada e a espessura do proprio piso, 0,55, com
	## o forro escuro logo abaixo. Isso nao e defeito: assoalho tem espessura, e
	## a sombra debaixo dele e o que diz que o comodo esta apoiado em alguma
	## coisa.
	_paredes.clear()
	for i in range(lados.size()):
		var lado: Dictionary = lados[i]
		var n: Vector3 = lado["n"]
		var parede := MeshInstance3D.new()
		var caixa := BoxMesh.new()
		caixa.size = lado["tam"]
		parede.mesh = caixa
		parede.material_override = mat_parede
		## Meia largura do comodo mais meia espessura da parede: encosta sem
		## atravessar o tile da beirada.
		var fora := Vector3(n.x * (larg * 0.5 + ESPESSURA_PAREDE * 0.5), 0.0,
			n.z * (alt * 0.5 + ESPESSURA_PAREDE * 0.5))
		## Comeca abaixo do piso, para nao sobrar fresta entre a parede e o forro.
		parede.position = Vector3(meio.x,
			ALTURA_PAREDE * 0.5 - FUNDO_PAREDE, meio.z) + fora
		parede.name = "ParedeSala%d" % i
		_raiz_cenario.add_child(parede)
		_paredes.append(parede)

	## O forro embaixo, DENTRO das paredes e mais escuro que tudo.
	##
	## Cada tile e um bloco com 0,55 de espessura e nada por baixo; sem este
	## forro, um degrau ou a soleira que se projeta deixariam ver o vazio por
	## entre as juntas. Escuro de proposito: qualquer fresta que sobre le como
	## sombra sob o assoalho, que e o que ela seria numa casa de verdade.
	var forro := MeshInstance3D.new()
	var chao := PlaneMesh.new()
	chao.size = Vector2(larg, alt)
	forro.mesh = chao
	forro.material_override = RetroTexture.material(
		_tex_pedra(28, _b["anel"].darkened(0.72)))
	forro.position = Vector3(meio.x, -ESPESSURA - 0.05, meio.z)
	_raiz_cenario.add_child(forro)


## Se o chao deste cenario e um pano so em vez de uma tampa por tile.
func _chao_continuo() -> bool:
	return ["rua", "campo", "lajota", "lajeado"].has(String(_b["piso"]))


## Escala do calcamento: quantas unidades de mundo cabem numa volta da textura.
##
## Uma e pouco. A textura tem 32 pixels com umas vinte pedras, entao cada pedra
## sai com um quinto de tile — vinte centimetros de mundo, que e a medida de um
## paralelepipedo de verdade e a que a referencia mostra contra a altura de quem
## anda em cima dele.
##
## Comecou em tres e a captura mostrou o preco: a pedra ficava com sessenta
## centimetros e o calcamento lia como faixas borradas em vez de pedra.
## A que altura o pano de chao continuo corre acima do tile.
##
## Era um 0,012 escrito solto dentro de `_quadrado_de_chao`, e ele e o PISO de
## tudo o que se deita no chao: tapete, sombra de contato, decalque. Duas vezes
## uma peca foi posta exatamente nesta altura e sumiu — o tapete das salas e a
## sombra dos bonecos —, e nas duas o sintoma foi o mesmo: a peca existe na
## arvore, com material e tamanho certos, e nao e desenhada. Com nome, quem
## deita alguma coisa no chao pode comparar contra ele em vez de adivinhar.
const ALTO_DO_CHAO := 0.012

const ESCALA_CALCAMENTO := 1.15

## No MUNDO a mesma textura corre por quatro unidades, e nao por uma.
##
## Numa rua o calcamento tem de ter escala de pedra — cada paralelepipedo com
## uns vinte centimetros. Num mapa-mundi o mesmo tile e um pedaco de campo com
## centenas de metros, e uma textura que se repete a cada tile devolve
## exatamente a grade que o chao continuo veio apagar: a captura mostrou a mata
## quadriculada, um tufo igual no mesmo lugar de cada quadrado.
const ESCALA_CAMPO := 4.0

## No SALAO a laje corre a cada 2,3 unidades, e o numero quebrado e o ponto.
##
## A textura do passeio tem duas lajes por volta. Com a escala do calcamento
## (1,15) cada laje sairia com meia celula e a emenda cairia exatamente na linha
## da grade — o chao continuo devolvendo a grade, que foi o defeito que a rodada
## 1 dos interiores ja pegou uma vez. Com 2,3 a laje fica com 1,15 celula: maior
## que a celula e desalinhada dela, entao a emenda anda pelo chao em vez de
## carimbar o tabuleiro. Laje grande e o que diz "palacio"; emenda desalinhada e
## o que diz "assentada", e nao "quadriculada".
const ESCALA_LAJEADO := 2.3


## O chao de um povoado, emendado num pano so.
##
## Uma malha por MATERIAL — calcamento e passeio —, e nao uma por tile. O que
## torna isso possivel e a UV vir da POSICAO NO MUNDO: dois tiles vizinhos
## recebem trechos consecutivos da textura em vez de duas copias do mesmo
## trecho, e a junta entre eles desaparece. E o mesmo truque que faz o chao da
## referencia parecer calcamento assentado em vez de tabuleiro.
##
## Os degraus continuam existindo: cada quadrado sai na altura da propria
## celula. O que some e a repeticao, nao o relevo.
func _montar_chao_rua(mat_piso: Dictionary) -> void:
	var por_material := {}
	for y in range(grid.height):
		for x in range(grid.width):
			var c := Vector2i(x, y)
			var terreno := grid.terreno(c)
			if terreno == "abismo" or terreno == "mar":
				continue
			if not por_material.has(terreno):
				por_material[terreno] = SurfaceTool.new()
				(por_material[terreno] as SurfaceTool).begin(Mesh.PRIMITIVE_TRIANGLES)
			_quadrado_de_chao(por_material[terreno], c)

	for terreno2: String in por_material:
		var st: SurfaceTool = por_material[terreno2]
		st.generate_normals()
		var no := MeshInstance3D.new()
		no.mesh = st.commit()
		## Celula BLOQUEADA usa o chao do entorno, e nao o padrao.
		##
		## O terreno de um bloqueio chama-se "coluna", e "coluna" nao esta em
		## `mat_piso` — entao ele caia na laje. Num povoado isso passou
		## despercebido porque a laje E o calcamento; no mapa-mundi cada arvore
		## ficou de pe sobre um quadrado de terra batida, e a mata inteira saiu
		## sobre chao marrom em vez de sobre o verde.
		##
		## E o mesmo defeito do mar, na mesma funcao e pelo mesmo motivo: um
		## terreno sem material proprio cai calado no primeiro da lista. Dois em
		## dois dias — o padrao silencioso e a armadilha desta tabela.
		## Dentro de casa a celula do movel usa o piso da SALA, e nao o do
		## entorno: a esteira de entrada e a fileira da porta, e so ela. Com o
		## padrao do mapa-mundi, cada movel encostado na parede ganhava um
		## quadrado de paralelepipedo por baixo — a grade que a lajota veio
		## apagar, de volta, so que agora contornando os moveis.
		var padrao: Material = mat_piso["laje"]
		if terreno2 == "coluna" and String(_b["piso"]) != "lajota":
			padrao = mat_piso["musgo"]
		no.material_override = mat_piso.get(terreno2, padrao)
		no.name = "Chao_" + terreno2
		_raiz_tiles.add_child(no)


## Um quadrado de chao na altura da celula, com a UV tirada do mundo.
## Os quatro cantos de uma celula, em indices de CANTO — que sao um a mais em
## cada direcao que os indices de celula. O canto `(i, j)` e partilhado pelas
## celulas `(i-1, j-1)`, `(i, j-1)`, `(i-1, j)` e `(i, j)`.
const CANTOS_DA_CELULA := [
	Vector2i(0, 0), Vector2i(1, 0), Vector2i(1, 1), Vector2i(0, 1)]

## Quanto um canto de praia se afasta da grade, para a costa deixar de ser uma
## escada.
##
## ## O problema
##
## A ilha e desenhada em arte ASCII de uma celula, e uma celula tem um metro. A
## costa saia com degraus de um metro, todos do mesmo tamanho e todos em angulo
## reto — a ilha parecia recortada com tesoura de papel. Na referencia do
## cliente o corte e fino e curvo, e e a primeira coisa que diz que aquilo e um
## mapa e nao um tabuleiro.
##
## ## Por que isto resolve sem meia grade
##
## O caminho obvio seria dobrar a resolucao da grade so no mapa-mundi, e ele
## custa caro: a grade e a MESMA classe que decide onde se pisa na batalha, e
## meia celula ali e meia celula em tudo. Aqui a grade nao muda — muda so onde o
## VERTICE do chao e desenhado. Quem anda continua andando em celulas inteiras.
##
## Duas regras fazem funcionar:
##
## 1. **O empurrao sai do CANTO, e nao da celula.** Duas celulas vizinhas
##    partilham dois cantos; se cada uma sorteasse o proprio deslocamento, elas
##    se descolariam e o chao abriria fendas por onde se veria o oceano. Sendo
##    funcao pura do canto, as duas chegam ao mesmo numero e a costura fecha.
##
## 2. **So empurra PARA O MAR, nunca para dentro.** Um canto puxado para a terra
##    descobre a tampa do bloco por baixo — a textura de parede aparecendo em
##    faixas claras, que e o defeito que ja me custou quatro medicoes nesta
##    mesma funcao. Empurrado para fora, o chao apenas avanca sobre a agua, que
##    e o que uma praia faz.
##
## Cantos que nao sao de praia nao se mexem, e por isso o miolo da ilha continua
## uma grade honesta: o desalinhamento existe onde ele conta uma coisa.
func _empurrao_da_costa(canto: Vector2i) -> Vector2:
	## Para onde fica o mar, visto deste canto: a soma das direcoes das celulas
	## vizinhas que sao agua. Se nenhuma for, o canto nao e de praia.
	var rumo := Vector2.ZERO
	var terra := 0
	for d: Vector2i in CANTOS_DA_CELULA:
		var vz := canto - Vector2i(1, 1) + d
		if not grid.dentro(vz) or grid.terreno(vz) == "mar":
			rumo += Vector2(float(d.x) - 0.5, float(d.y) - 0.5)
		else:
			terra += 1
	if terra == 0 or rumo == Vector2.ZERO:
		return Vector2.ZERO
	## O quanto, sorteado pelo proprio canto. Entre um decimo e dois quintos do
	## tile: menos que isso nao se ve, e mais que isso a praia invade a celula
	## seguinte e o desenho da ilha deixa de bater com o mapa por onde se anda.
	var n := absi((canto.x * 374761393) ^ (canto.y * 668265263)) % 1000
	var forca := (0.10 + float(n) / 1000.0 * 0.32) * TILE
	return rumo.normalized() * forca


func _quadrado_de_chao(st: SurfaceTool, c: Vector2i) -> void:
	## Um CENTIMETRO acima do bloco, e nao um milimetro.
	##
	## Com 0,001 as duas superficies brigavam por profundidade e o topo do bloco
	## — que tem textura de PAREDE, clara — atravessava o calcamento em faixas.
	## Na captura isso parecia um chao listrado de claro e escuro, e eu passei
	## quatro medicoes achando que era cor de textura ou intensidade de luz: as
	## faixas claras nao eram chao nenhum, eram a tampa do bloco aparecendo.
	var h := float(grid.altura(c)) * DEGRAU + ALTO_DO_CHAO
	var meio := Vector2(float(c.x) * TILE, float(c.y) * TILE)
	## Cobre o TILE INTEIRO, e nao `TILE - JUNTA`: a junta e o risco que desenha
	## a grade, e numa rua ela nao existe. Nas laterais ela continua, e e la que
	## ela ainda serve — separando degraus de altura diferente.
	var m := TILE * 0.5
	var cantos := [
		Vector2(meio.x - m, meio.y - m), Vector2(meio.x + m, meio.y - m),
		Vector2(meio.x + m, meio.y + m), Vector2(meio.x - m, meio.y + m),
	]
	if bool(_b.get("costa_irregular", false)):
		for i: int in range(4):
			cantos[i] = cantos[i] + _empurrao_da_costa(c + CANTOS_DA_CELULA[i])
	## A ORDEM decide para que lado a face olha, e errar isso e invisivel do
	## pior jeito: a malha existe, o material esta certo, e ela simplesmente nao
	## e desenhada — o que aparece e o TOPO DO BLOCO por baixo dela, com a
	## textura de parede. Passei tres medicoes achando que a luz estava errada
	## porque o chao nao reagia a nenhuma mudanca de cor: nao reagia porque nao
	## era o chao. Vista de cima, a face sobe com a ordem horaria em XZ.
	var ordem := [0, 1, 2, 0, 2, 3]
	for i in ordem:
		var p: Vector2 = cantos[i]
		var escala := ESCALA_CALCAMENTO
		if String(_b["piso"]) == "campo":
			escala = ESCALA_CAMPO
		elif String(_b["piso"]) == "lajeado":
			escala = ESCALA_LAJEADO
		st.set_uv(p / escala)
		st.set_color(Color.WHITE)
		st.add_vertex(Vector3(p.x, h, p.y))


## Se o que bloqueia neste cenario e um PREDIO desenhado peca a peca, em vez de
## uma forma repetida por `MultiMesh`.
##
## Vale para os quatro povoados, e a razao esta em `Fachadas`: um `MultiMesh`
## tem um material so, e uma fachada tem cinco matérias a vista — pedra, telha,
## veneziana, ferro e pano. Com um material so, o melhor resultado possivel e um
## bloco de uma cor com relevo, que foi o que o cliente viu e recusou.
func _com_fachada() -> bool:
	return String(_b["bloqueio"]) == "casa"


## O predio de uma celula. O tipo sai da posicao (ver `Fachadas.tipo_de`) e a
## frente dele olha para dentro do povoado — pela mesma conta que vira o movel
## dentro de casa.
##
## A ESCALA nao entra aqui. O bloqueio comum e esticado por `_pose_bloqueio`
## para variar a silhueta da fileira; predio nao: uma fachada esticada 40% em
## altura vira torre, e esticada em largura vira galpao. O que varia entre um
## predio e o vizinho e o TIPO, que muda o numero de pavimentos e o que ha na
## fachada — variacao de arquitetura, e nao de borracha.
func _montar_predio(c: Vector2i) -> void:
	## Celula de altura ZERO com bloqueio e mobilia de rua, e nao predio: e o
	## que o simbolo "o" quer dizer (ver `BattleGrid.SIMBOLOS`). A altura nao e
	## um detalhe de desenho aqui, e a propria distincao entre construcao e
	## coisa posta na rua.
	if grid.altura(c) == 0:
		_montar_objeto(c)
		return
	var no: Node3D = null
	var giro := giro_para_dentro(c, grid.width, grid.height)
	var eixo := _eixo_de_fileira(c)
	var borda := c.x == 0 or c.y == 0 or c.x == grid.width - 1 or c.y == grid.height - 1
	if eixo != Vector2i.ZERO:
		var pos := c.x if eixo.x != 0 else c.y
		no = Fachadas.montar_fileira(_b, _chave(c), int(pos / 3), pos % 3 == 0)
	elif not borda and _com_fachada():
		## Casa do MIOLO: terrea, e de frente para a rua que ela tem ao lado —
		## e nao para o centro da grade, que num quarteirao pode ser a parede da
		## casa vizinha.
		## "H" (altura 2) e a casa de DOIS andares; "#" e a de um. E assim que a
		## cidade densa ganha telhado em alturas diferentes.
		no = Fachadas.montar_terrea(_b, _chave(c), 2 if grid.altura(c) >= 2 else 1)
		giro = _giro_para_a_rua(c, giro)
	else:
		no = Fachadas.montar(Fachadas.tipo_de(c), _b, _chave(c))
	no.position = Vector3(float(c.x) * TILE, float(grid.altura(c)) * DEGRAU,
		float(c.y) * TILE)
	no.rotation.y = giro
	if no.has_meta("terrea"):
		_terreas[c] = no
	_raiz_cenario.add_child(no)


## Uma peca de mobilia de rua. O tipo vem dos dados; celula "o" sem tipo dito
## recebe o marco, que e a peca mais neutra e a que menos chama atencao errada.
## Some com as casas terreas destas celulas e mostra todas as outras.
##
## E a "parede que some" dos interiores, levada para a rua: a camera olha do
## sul, e a casa de quarteirao que fica entre ela e o grupo esconderia o grupo
## inteiro atras do telhado. Quem decide QUAIS somem e a `VilaCena`, que sabe
## onde o grupo esta. Devolve quantas estao escondidas, para o teste conferir.
func ocultar_terreas(celulas: Array) -> int:
	var escondidas := 0
	for c: Vector2i in _terreas:
		var no: Node3D = _terreas[c]
		if no == null or not is_instance_valid(no):
			continue
		no.visible = not celulas.has(c)
		if not no.visible:
			escondidas += 1
	return escondidas


## Para onde vira a casa do miolo: para a rua que ela tem ao lado, na ordem
## sul, leste, oeste, norte. O sul vem primeiro porque e dali que a camera olha:
## num quarteirao de duas fileiras, a de baixo mostra a frente e a de cima vira
## para a rua de cima.
func _giro_para_a_rua(c: Vector2i, padrao: float) -> float:
	for par: Array in [[Vector2i(0, 1), 0.0], [Vector2i(1, 0), PI * 0.5],
			[Vector2i(-1, 0), -PI * 0.5], [Vector2i(0, -1), PI]]:
		var v: Vector2i = c + (par[0] as Vector2i)
		if grid.dentro(v) and grid.pisavel(v):
			return float(par[1])
	return padrao


## O eixo da FILEIRA de predios em que esta celula esta, ou ZERO se ela e
## predio solto. So vale na borda da grade — o fundo da rua e as duas laterais
## —, que e onde a rua tem parede de predio; e so se ha predio vizinho ao longo
## da borda. Ver `Fachadas.montar_fileira`.
func _eixo_de_fileira(c: Vector2i) -> Vector2i:
	var eixo := Vector2i.ZERO
	if c.y == 0 or c.y == grid.height - 1:
		eixo = Vector2i(1, 0)
	elif c.x == 0 or c.x == grid.width - 1:
		eixo = Vector2i(0, 1)
	else:
		return Vector2i.ZERO
	for d: Vector2i in [eixo, -eixo]:
		var v := c + d
		if grid.dentro(v) and grid.terreno(v) == "coluna" and grid.altura(v) > 0:
			return eixo
	return Vector2i.ZERO


func _montar_objeto(c: Vector2i) -> void:
	var no := MobiliaRua.montar(String(_objetos.get(c, "marco")), _b)
	no.position = Vector3(float(c.x) * TILE, 0.0, float(c.y) * TILE)
	## Olha para dentro da rua, como o movel olha para dentro da sala: banco de
	## costas para quem passa e um banco em que ninguem senta, e a placa de rua
	## virada para a parede nao e placa nenhuma.
	no.rotation.y = giro_para_dentro(c, grid.width, grid.height)
	_raiz_cenario.add_child(no)
	_nos_de_objeto[c] = no


## O objeto de rua (ou bau) montado nesta celula, ou null. E por aqui que a
## masmorra abre a tampa do bau.
func objeto_em(c: Vector2i) -> Node3D:
	var no: Node3D = _nos_de_objeto.get(c)
	return no if no != null and is_instance_valid(no) else null


## Se este cenario tem MOVEL no lugar de bloqueio repetido — isto e, se e um
## interior. Sai do bioma e nao de uma bandeira a parte: quem escreve um bioma
## com `bloqueio: "movel"` esta dizendo justamente isso.
func _mobiliado() -> bool:
	return String(_b["bloqueio"]) == "movel"


## O movel de uma celula. O tipo vem dos dados; celula bloqueada sem tipo dito
## recebe a arca, que e o padrao de `MoveisInterior.montar`.
##
## O giro NAO e sorteado. No campo, girar em vinte e quatro avos e o que impede a
## fileira de pedras de sair carimbada; num comodo e o contrario — movel torto le
## como casa saqueada. Ele encara o CENTRO da sala, que e onde a pessoa esta.
func _montar_movel(c: Vector2i) -> void:
	var tipo := String(_moveis.get(c, "arca"))
	var no := MoveisInterior.montar(tipo, _b)
	no.position = Vector3(float(c.x) * TILE, float(grid.altura(c)) * DEGRAU,
		float(c.y) * TILE)
	no.rotation.y = _volta_para_dentro(c)
	_raiz_cenario.add_child(no)


## O giro que faz uma peca encostada na borda olhar para dentro da sala.
##
## Pura e estatica para o teste poder cobrar as quatro bordas sem montar nada. A
## conta e simples e o erro dela nao seria: um armario de costas para a sala
## continua sendo um armario, so que com a louca virada para a parede — e a louca
## e a unica coisa clara dele.
static func giro_para_dentro(c: Vector2i, largura: int, altura: int) -> float:
	var dx := float(c.x) - float(largura - 1) * 0.5
	var dz := float(c.y) - float(altura - 1) * 0.5
	## Encostado num lado, o eixo mais afastado do meio manda. No meio da sala,
	## empate: fica de frente, que e a vista com mais peca desenhada.
	if absf(dz) >= absf(dx):
		if dz < -0.01:
			return 0.0
		if dz > 0.01:
			return PI
	if dx > 0.01:
		return -PI * 0.5
	if dx < -0.01:
		return PI * 0.5
	return 0.0


func _volta_para_dentro(c: Vector2i) -> float:
	return giro_para_dentro(c, grid.width, grid.height)


## Os tapetes. Um plano fino logo acima do piso, com uma borda mais clara.
##
## Existe por uma razao de leitura e nao de decoracao: o chao de um comodo e uma
## superficie so, e uma superficie so nao tem onde o olho parar. O tapete e a
## mancha que diz "a cena acontece aqui" — na referencia ele fica sempre sob a
## mesa ou no meio da sala, nunca num canto.
func _montar_tapetes_da_sala() -> void:
	if _tapetes.is_empty():
		return
	var mat := RetroTexture.material(_tex_pedra(42,
		Color(0.29, 0.26, 0.23)))
	for c: Vector2i in _tapetes:
		if not grid.dentro(c):
			continue
		var no := MeshInstance3D.new()
		var plano := PlaneMesh.new()
		plano.size = Vector2(TILE - JUNTA, TILE - JUNTA)
		no.mesh = plano
		no.material_override = mat
		## Um fio acima do piso: no mesmo plano os dois brigam por profundidade
		## e o tapete pisca conforme a camera anda.
		##
		## Com chao CONTINUO o fio tem de ser mais alto que o dele. O pano do
		## chao corre em 0,012 acima do tile (ver `_quadrado_de_chao`), e com o
		## tapete em 0,004 ele passaria por baixo: o tapete continuaria montado,
		## com o nome certo na arvore, e simplesmente nao apareceria. E o mesmo
		## defeito das faixas claras do calcamento, um andar acima.
		var fio := 0.020 if _chao_continuo() else 0.004
		no.position = Vector3(float(c.x) * TILE,
			float(grid.altura(c)) * DEGRAU + fio, float(c.y) * TILE)
		no.name = "Tapete_%d_%d" % [c.x, c.y]
		_raiz_cenario.add_child(no)


## O que fica pendurado nas paredes, e a LUZ que a janela joga no comodo.
##
## A luz e o motivo pelo qual isto nao e so enfeite. Um interior iluminado so
## pela luz ambiente e chapado: todas as faces recebem o mesmo tanto e o comodo
## perde o volume. A referencia resolve com uma janela forte de um lado e canto
## escuro do outro, e e essa diferenca que da hora do dia a um cenario sem ceu.
func _montar_deco_parede() -> void:
	var larg := float(grid.width) * TILE
	var alt := float(grid.height) * TILE
	var meio := centro()
	for d: Dictionary in _deco_parede:
		var lado := int(d.get("lado", 0))
		var u := clampf(float(d.get("u", 0.5)), 0.0, 1.0)
		var tipo := String(d.get("tipo", "quadro"))
		var no := MoveisInterior.montar_parede(tipo, _b)
		## `lado` segue a mesma ordem das paredes: -Z, +X, +Z, -X. `u` corre ao
		## longo da parede, de 0 a 1.
		var pos := Vector3.ZERO
		var giro := 0.0
		match lado:
			0:
				pos = Vector3(meio.x + (u - 0.5) * larg, 0.0, meio.z - alt * 0.5)
				giro = 0.0
			1:
				pos = Vector3(meio.x + larg * 0.5, 0.0, meio.z + (u - 0.5) * alt)
				giro = -PI * 0.5
			2:
				pos = Vector3(meio.x + (0.5 - u) * larg, 0.0, meio.z + alt * 0.5)
				giro = PI
			_:
				pos = Vector3(meio.x - larg * 0.5, 0.0, meio.z + (0.5 - u) * alt)
				giro = PI * 0.5
		no.position = pos
		no.rotation.y = giro
		_raiz_cenario.add_child(no)

		if tipo == "janela":
			var luz := OmniLight3D.new()
			luz.light_color = Color(1.0, 0.92, 0.74)
			luz.light_energy = 2.6
			## Alcance pouco maior que a diagonal do comodo: menor, o canto
			## oposto fica preto de verdade e o jogador perde quem esta la.
			luz.omni_range = maxf(larg, alt) * 1.35
			luz.omni_attenuation = 1.6
			luz.shadow_enabled = false
			## Um passo PARA DENTRO da parede, senao metade da luz fica do lado
			## de fora da casa iluminando ninguem.
			luz.position = pos + Vector3(-sin(giro), 0.0, -cos(giro)) * -0.55 \
				+ Vector3(0.0, 1.30, 0.0)
			luz.name = "LuzJanela"
			_raiz_cenario.add_child(luz)


## Qual das quatro paredes esta entre a lente e o comodo, para poder sumir.
##
## Pura e estatica para o teste poder cobrar as quatro quinas sem montar cena
## nenhuma — e ha teste, porque errar o SENTIDO aqui e silencioso: a sala
## continua fechada, so que pelo lado errado, e o jogador passa a olhar para o
## avesso de uma parede em vez de para dentro do quarto.
##
## `frente` aponta do comodo PARA a camera, com a mesma conta de
## `TacticsCamera.direcao_de_tela`. A parede a esconder e a de normal mais
## alinhada com ela.
static func parede_da_frente(yaw: float) -> int:
	var ang := deg_to_rad(yaw)
	var frente := Vector2(sin(ang), cos(ang))
	var normais := [Vector2(0.0, -1.0), Vector2(1.0, 0.0),
		Vector2(0.0, 1.0), Vector2(-1.0, 0.0)]
	var melhor := 0
	var maior := -2.0
	for i in range(normais.size()):
		var d: float = (normais[i] as Vector2).dot(frente)
		if d > maior:
			maior = d
			melhor = i
	return melhor


## Esconde a parede que esta na frente da lente e mostra as outras tres. A cena
## chama isto quando o angulo muda; sem camera nao ha o que esconder.
func mostrar_paredes(yaw: float) -> void:
	if _paredes.is_empty():
		return
	var frente := parede_da_frente(yaw)
	for i in range(_paredes.size()):
		(_paredes[i] as MeshInstance3D).visible = i != frente


## Folga entre a órbita da câmera e o primeiro cenário que pode tapar o campo.
##
## Uma unidade e meia, que é mais de um tile. Não é margem de erro de conta: é
## margem para o tremor do impacto e para o `aproximar` do jogador, que mexem na
## distância sem passar pelo enquadramento padrão.
const FOLGA_DA_ORBITA := 1.5


## A distância em que o cenário alto pode começar, para um campo deste raio.
##
## Separada e pura porque é ela que o teste confere. A pergunta que ela responde
## — "isto fica atrás da câmera ou na frente dela?" — não se responde olhando a
## tela num ângulo só: o defeito aparece em UM quarto de volta e some no
## seguinte, e foi assim que ele sobreviveu a todas as capturas até agora.
static func distancia_do_cenario_alto(raio_do_campo: float) -> float:
	return TacticsCamera.raio_maximo_de_orbita(raio_do_campo) + FOLGA_DA_ORBITA


## Ruínas soltas em volta, em anel. Só o bioma de ruína as usa — num campo de
## gelo elas seriam cenografia sem história.
##
## O anel ficava a `r + 3.5`, e esse número nunca soube onde a câmera anda. Em
## Vaelthar dava 12,0 do centro, com colunas de até 4 unidades acima do
## tabuleiro — e a câmera de jogo chega a 13,9. Ou seja: em parte dos ângulos a
## coluna ficava ENTRE a lente e o campo, e o jogador via um pedaço de pedra
## atravessando a tela conforme girava. O cliente filmou e chamou de cenário
## "piscando ou bugado"; é isso, e é geometria, não render.
##
## O vale ao lado já tinha aprendido a mesma lição — o comentário dele diz que
## colado ele "virava uma parede" — mas o conserto de lá foi outro número
## escolhido à mão, e este anel não foi junto. Agora os dois perguntam à câmera.
func _montar_ruinas_soltas(mat: Material) -> void:
	var meio := centro()
	var r := raio()
	var minimo := distancia_do_cenario_alto(r)
	var poses: Array[Transform3D] = []
	for i in range(14):
		var ang := TAU * float(i) / 14.0 + 0.4
		var dist := maxf(r + 3.5, minimo) + float((i * 37) % 7) * 0.9
		var alta := 1.2 + float((i * 53) % 9) * 0.55
		var pos := Vector3(meio.x + cos(ang) * dist,
			## Metade das ruínas afunda um pouco: fileira alinhada parece
			## cenografia, e o que se quer é escombro.
			-1.4 - float(i % 3) * 0.5,
			meio.z + sin(ang) * dist)
		var t := Transform3D(Basis.IDENTITY.scaled(Vector3(1.0, alta, 1.0)), pos)
		poses.append(t.rotated_local(Vector3.FORWARD, deg_to_rad(float((i * 29) % 11) - 5.0)))
	_emitir_unico(_raiz_cenario, "Ruinas", _malha_coluna(), mat, poses)


## Silhuetas grandes e longe, no limite da névoa: mesas de rocha e agulhas.
##
## Servem para uma coisa só, e é a coisa que mais faltava — dar ESCALA. Com o
## campo cercado apenas de peças do tamanho de uma pessoa, não havia nada na
## tela dizendo se aquilo era um pátio ou um continente.
##
## Vão num MultiMesh ÚNICO de propósito, e é o caso em que a limitação do
## manual não custa nada: as dezessete estão sempre todas em quadro juntas, e
## dividi-las em quadrantes só somaria chamada de desenho.
func _montar_horizonte(mat: Material, forca: float) -> void:
	var meio := centro()
	var r := raio()
	var poses: Array[Transform3D] = []
	for i in range(17):
		## Ângulos irregulares. Distribuição perfeitamente igual lê como cerca.
		var ang := TAU * float(i) / 17.0 + float((i * 41) % 13) * 0.06
		## QUARENTA unidades para fora da borda: o que faz massa grande ler como
		## HORIZONTE, e não como obstáculo, é distância — não tamanho.
		var dist := r + 40.0 + float((i * 67) % 11) * 4.6
		var alta := (17.0 + float((i * 31) % 9) * 4.5) * forca
		var larga := 4.0 + float((i * 23) % 7) * 1.6
		## Metade da altura enterrada: a base some no vale e só o topo aparece,
		## que é como serra distante realmente se vê.
		var pos := Vector3(meio.x + cos(ang) * dist, -17.0, meio.z + sin(ang) * dist)
		var t := Transform3D(Basis.IDENTITY.scaled(Vector3(larga, alta, larga)), pos)
		poses.append(t.rotated_local(Vector3.UP, float((i * 17) % 60) * 0.1))
	_emitir_unico(_raiz_cenario, "Horizonte", _malha_mesa(), mat, poses)


## Mesa de rocha: prisma de seis lados, topo bem mais estreito que a base, de
## altura 1 — a instância dá o tamanho.
func _malha_mesa() -> Mesh:
	var st := LowPoly.abrir()
	_prisma(st, 6, 1.0, 0.34, 1.0, Rect2(0.02, 0.02, 0.96, 0.96), Color.WHITE)
	return LowPoly.fechar(st)


## O vale em terraços: anéis de lajes largas descendo em volta do campo.
##
## Resolve o pior defeito que o cenário tinha. Debaixo do tabuleiro havia um
## PLANO LISO, e no ângulo da câmera ele ocupava um terço da tela como uma
## mancha cinza sem forma, sem sombra e sem escala. Um plano infinito não tem
## profundidade porque não tem nada que a mostre.
##
## Três anéis de blocos dão três coisas de uma vez: quinas que pegam a luz e
## viram valor, degraus que o olho conta como distância, e uma borda recortada
## onde a névoa tem em que se apoiar.
##
## Um MultiMesh POR ANEL: cada anel é uma região concêntrica, e a câmera baixa
## que enquadra o anel de perto não paga o de longe.
func _montar_vale(mat: Material, forca: float) -> void:
	var meio := centro()
	var r := raio()
	var malha := _malha_laje_de_vale()

	## [distância do centro, queda, altura do bloco, quantos]
	## O primeiro anel começa a NOVE unidades da borda. Colado, ele subia até a
	## altura do tabuleiro e virava uma parede — o campo parecia estar no fundo
	## de um poço, que é pior do que o plano liso que ele veio substituir.
	var aneis: Array = [[r + 9.0, -7.5, 4.0, 16], [r + 17.0, -13.0, 7.0, 20],
		[r + 27.0, -19.0, 10.0, 24]]
	for indice in range(aneis.size()):
		var anel: Array = aneis[indice]
		var dist: float = anel[0]
		var queda: float = anel[1]
		var alta: float = anel[2] * forca
		var quantos: int = anel[3]
		var poses: Array[Transform3D] = []
		for i in range(quantos):
			var ang := TAU * float(i) / float(quantos)
			var chave := (i * 2654435761) % 1000
			var sorte := float(chave) / 1000.0
			var recuo := dist + sorte * 3.2
			## Largo e baixo: laje de rocha, não pilar. Pilar aqui competiria
			## com os bloqueios do campo e a leitura ficaria confusa.
			var escala := Vector3(4.5 + sorte * 4.0, alta, 4.5 + sorte * 3.0)
			var pos := Vector3(
				meio.x + cos(ang) * recuo,
				queda - alta * 0.5 + sorte * 1.6,
				meio.z + sin(ang) * recuo)
			var t := Transform3D(Basis.IDENTITY.scaled(escala), pos)
			## Giro pequeno em Y. Blocos alinhados com a grade leem como
			## construção; tortos leem como rocha partida.
			poses.append(t.rotated_local(Vector3.UP, sorte * 0.9))
		_emitir_unico(_raiz_cenario, "Vale%d" % indice, malha, mat, poses)


## Caixa unitária centrada na origem. É a laje do vale; a instância dá medida.
func _malha_laje_de_vale() -> Mesh:
	var st := LowPoly.abrir()
	LowPoly.caixa(st, Vector3.ZERO, Vector3.ONE, Rect2(0.02, 0.02, 0.96, 0.96), Color.WHITE)
	return LowPoly.fechar(st)


## O bosque que cerca a Mata do Orvalho.
##
## É o melhor caso de MultiMesh do projeto inteiro: cento e trinta árvores,
## todas fora da área jogável, todas sempre visíveis ao mesmo tempo, e todas a
## mesma malha. Uma chamada de desenho por faixa de distância.
##
## As faixas existem por outra razão que não o culling: as de fora são MAIORES
## e mais altas. Bosque de árvore toda igual lê como papel de parede; com a
## escala crescendo para fora, o olho lê profundidade.
func _montar_bosque(mat: Material) -> void:
	var meio := centro()
	var r := raio()
	var tronco := _malha_arvore()
	var copa := _malha_copa()
	var mat_copa := RetroTexture.material(RetroTexture.folhagem(22, _b["musgo_b"]))
	## [distância, quantas, escala]
	for faixa: Array in [[r + 2.6, 26, 2.4], [r + 6.0, 34, 3.2], [r + 11.5, 42, 4.4],
			[r + 19.0, 30, 6.0]]:
		var dist: float = faixa[0]
		var quantas: int = faixa[1]
		var escala: float = faixa[2]
		var poses: Array[Transform3D] = []
		for i in range(quantas):
			var ang := TAU * float(i) / float(quantas) + float((i * 37) % 11) * 0.05
			var chave := absi(i * 2654435761) % 1000
			var sorte := float(chave) / 1000.0
			var recuo := dist + sorte * 2.8
			var s := escala * (0.78 + sorte * 0.5)
			var pos := Vector3(meio.x + cos(ang) * recuo,
				## Um pouco abaixo do campo: o tronco nasce no vale, não no
				## mesmo plano do tabuleiro, e a mata passa a CERCAR o campo em
				## vez de continuar nele.
				-0.9 - sorte * 1.4,
				meio.z + sin(ang) * recuo)
			var t := Transform3D(Basis.IDENTITY.scaled(Vector3(s * 0.8, s, s * 0.8)), pos)
			poses.append(t.rotated_local(Vector3.UP, sorte * TAU))
		_emitir_unico(_raiz_cenario, "Bosque%d" % int(dist), tronco, mat, poses)
		_emitir_unico(_raiz_cenario, "BosqueCopa%d" % int(dist), copa, mat_copa, poses)


## A gruta em volta do Covil: paredes de rocha próximas e altas, sem horizonte.
##
## A caverna é o único campo em que o entorno não pode ser distância — se
## houvesse serra ao longe, não seria caverna. O que fecha o espaço é um anel de
## rocha começando logo depois da borda do tabuleiro.
##
## Distância: os anéis começam a DEZESSEIS unidades da borda, e a primeira
## versão os punha a duas. Foi o pior erro visual deste trabalho e vale ficar
## escrito: a câmera tática orbita a até `raio * 1.35 * 2.2` do centro, então
## qualquer parede mais perto que isso passa a ficar ENTRE a lente e o campo, e
## metade do quadro vira um paredão preto. O que fecha um espaço não é a parede
## estar perto — é ela ser alta e não ter céu por cima dela.
##
## Altura: as paredes sobem MUITO (treze a dezoito unidades), e podem, porque
## estão fora do campo. O que não pode subir é o que está dentro dele — daí o
## abismo maciço ficar em 1,3 e não em 10.
func _montar_gruta(mat: Material) -> void:
	var meio := centro()
	var r := raio()
	var malha := _malha_mesa()
	for faixa: Array in [[r + 18.0, 22, 11.0], [r + 29.0, 28, 16.0]]:
		var dist: float = faixa[0]
		var quantas: int = faixa[1]
		var alta: float = faixa[2]
		var poses: Array[Transform3D] = []
		for i in range(quantas):
			var ang := TAU * float(i) / float(quantas) + float((i * 29) % 9) * 0.04
			var sorte := float(absi(i * 2654435761) % 1000) / 1000.0
			var recuo := dist + sorte * 2.2
			var larga := 4.2 + sorte * 3.4
			var pos := Vector3(meio.x + cos(ang) * recuo,
				-8.0 - sorte * 2.5, meio.z + sin(ang) * recuo)
			var t := Transform3D(
				Basis.IDENTITY.scaled(Vector3(larga, alta * (0.7 + sorte * 0.6), larga)), pos)
			poses.append(t.rotated_local(Vector3.UP, sorte * TAU))
		_emitir_unico(_raiz_cenario, "Gruta%d" % int(dist), malha, mat, poses)

	## Estalactites penduradas NO ANEL DE FORA, e não sobre o tabuleiro.
	##
	## A primeira versão as pendurava a onze unidades de altura em cima do
	## campo, "bem acima da linha de jogo". Não estavam: a câmera tática fica a
	## `dist * sen(pitch)` ACIMA do pivô, o que dá sete a quinze unidades — ou
	## seja, exatamente na faixa das estalactites. O resultado era uma delas
	## colada na lente enchendo um terço do quadro de preto, e demorei duas
	## capturas para entender que aquele paredão não era parede nenhuma.
	##
	## A lição vale para qualquer peça de cenário deste projeto: "alto demais
	## para atrapalhar" não existe numa câmera que orbita. O que existe é
	## FORA DO RAIO DA ÓRBITA. Penduradas no anel distante, elas fecham o teto
	## na silhueta e nunca cruzam a lente.
	var pingentes: Array[Transform3D] = []
	for i in range(20):
		var ang := TAU * float(i) / 20.0 + 0.2
		var sorte := float(absi(i * 40503) % 997) / 997.0
		var recuo := r + 17.0 + sorte * 9.0
		var alta := 5.0 + sorte * 5.0
		var pos := Vector3(meio.x + cos(ang) * recuo, 9.0 + sorte * 3.0,
			meio.z + sin(ang) * recuo)
		## Meia volta em X aponta a estalactite para baixo sem uma malha nova.
		## Giro, e não escala Y negativa: escala negativa inverteria a ordem
		## dos vértices e a peça seria descartada pelo cull das faces de trás.
		pingentes.append(Transform3D(
			Basis.from_euler(Vector3(PI, 0.0, 0.0)).scaled(
				Vector3(1.6 + sorte * 1.4, alta, 1.6 + sorte * 1.4)), pos))
	_emitir_unico(_raiz_cenario, "Estalactites", _malha_mesa(), mat, pingentes)


## --- Clima --------------------------------------------------------------

## Aplica céu, névoa e ambiente do bioma.
##
## O alvo é o Environment do World3D — que é exatamente o que um nó
## WorldEnvironment escreve. Mexer aqui é mexer no estado de renderização do
## mundo, não em nó de outra frente, e é o que permite a geleira ser branca e a
## caverna ser preta sem tocar na cena que amarra tudo.
##
## Se um dia a cena passar a injetar o clima (está no relatório), esta função
## vira o corpo de `aplicar_ambiente(env)` e some daqui a busca pelo mundo.
func _aplicar_ambiente() -> void:
	if not is_inside_tree():
		return
	var mundo := get_world_3d()
	if mundo == null or mundo.environment == null:
		return
	aplicar_ambiente(mundo.environment)


## Versão injetada: recebe o Environment de fora e não procura nada.
func aplicar_ambiente(env: Environment) -> void:
	if env == null:
		return
	var ceu: Array = _b["ceu"]
	var mat: ProceduralSkyMaterial = null
	if env.sky != null:
		mat = env.sky.sky_material as ProceduralSkyMaterial
	if mat != null:
		mat.sky_top_color = ceu[0]
		mat.sky_horizon_color = ceu[1]
		## A metade de BAIXO do céu também é pintada, e a câmera tática olha
		## para baixo: é ela, e não a névoa, que enche o quadro quando erra.
		mat.ground_horizon_color = ceu[2]
		mat.ground_bottom_color = ceu[3]
	env.ambient_light_energy = float(_b["ambiente"])
	env.fog_enabled = true
	env.fog_light_color = _b["nevoa"]
	env.fog_density = float(_b["nevoa_forca"])
