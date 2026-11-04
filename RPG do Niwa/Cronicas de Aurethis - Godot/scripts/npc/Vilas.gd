class_name Vilas
extends RefCounted

## As vilas por dentro: o desenho do chão, quem mora ali e por onde se sai.
##
## `MundoMapa` diz QUE regiões têm povoado e como ele se chama; este arquivo diz
## como o povoado é. A divisão é a mesma de sempre — geografia do mundo lá,
## conteúdo do lugar aqui — e ela paga sozinha no dia em que uma vila mudar de
## tamanho sem que o mapa-múndi precise saber.
##
## ## O desenho é o MESMO de `TerrainMaps`
##
## Arte ASCII, mesma legenda, mesmas alturas (ver `BattleGrid.SIMBOLOS`). Não é
## economia de código: é o que faz a vila ser montada pelo `TerrainBuilder` que
## já existe, pisada pelo mesmo `BattleGrid` e andada pelo mesmo
## `GridPathfinder`. Um segundo formato de cenário significaria um segundo
## construtor, um segundo caminhador e uma segunda safra dos mesmos defeitos.
##
## O que muda em relação a um campo de batalha é o TAMANHO e o motivo. Campo é
## dimensionado para as seis fileiras que separam os dois lados; vila não tem
## dois lados. Aqui o que dimensiona é a distância entre a entrada e a pessoa
## mais longe — poucos passos, porque atravessar uma praça não é conteúdo.
##
## ## `entrada` e `saida`
##
## `entrada` é onde o grupo aparece. `saida` é a casa que devolve ao mapa-múndi,
## e ela é OBRIGATÓRIA: uma vila sem saída é a armadilha mais barata que um jogo
## pode ter, porque nada nela dá erro — o jogador simplesmente não sai mais.
## O teste cobra que exista, que seja pisável e que dê para chegar nela a pé.
##
## ## `porte` decide quanta gente, e o porte vem do `MundoMapa`
##
## Cidade tem cinco, vila tem quatro, posto tem três — contando o lojista. Não é regra escrita em
## código porque não precisa ser: está nos dados, e o teste confere que bate
## com o `porte` que a região declara. Um posto de fronteira com oito moradores
## contaria uma história que a própria descrição dele desmente.

const VILAS := {
	"selane_docas": {
		"regiao": "porto_das_velas",
		"bioma": "porto",
		## Cais e armazéns. A água fica à vista dos dois lados porque é a
		## primeira coisa que o jogo mostra do mundo, e o porto tem de parecer
		## um lugar de onde se chega.
		"mapa": [
			"HH.#########.HH",
			"HH..##...##..HH",
			"....##.,.##.##.",
			"....HH.,.#...#.",
			".##oHH.,.#.,.#.",
			".##HHo.,.H...#.",
			"..##..,,.H.###.",
			",....,,,.......",
			",,,,,,,,,,,,,,,",
			"~~~~~,,,,,~~~~~",
			",,,,,,,.,,,,,,,",
		],
		"objetos": {
			Vector2i(3, 4): "lampiao",
			Vector2i(5, 5): "banca",
		},
		"entrada": Vector2i(7, 9),
		"saida": Vector2i(7, 10),
		"portas": [{"cell": Vector2i(2, 7), "para": "selane_armazem",
			"nome": "o armazém"},
			{"cell": Vector2i(12, 0), "para": "selane_casa_rede",
			"nome": "a casa das redes"},
			{"cell": Vector2i(2, 0), "para": "selane_paco_salao",
			"nome": "o paço do porto"}],
		"npcs": [
			{"id": "selane_mestra", "nome": "Mestra do cais",
				"cell": Vector2i(2, 2), "morador": "npc_estalajadeira",
				"dialogo": "selane_mestra"},
			{"id": "selane_barqueiro", "nome": "Barqueiro",
				"cell": Vector2i(11, 4), "morador": "npc_pescador",
				"dialogo": "selane_barqueiro"},
			{"id": "selane_menina", "nome": "Menina do balde",
				"cell": Vector2i(7, 2), "morador": "npc_menina_aldeia",
				"dialogo": "selane_menina"},
			{"id": "selane_velho", "nome": "Velho do armazém",
				"cell": Vector2i(5, 7), "morador": "npc_anciao",
				"dialogo": "selane_velho"},
			{"id": "selane_docas_loja", "nome": "Vendedora do cais",
				"cell": Vector2i(11, 7), "morador": "npc_costureira",
				"dialogo": "selane_docas_loja", "loja": ["provisao", "essencia_clara", "pedra_brasa"]},
		],
	},
	"ravena_praca": {
		"regiao": "campina_do_sol",
		"bioma": "vila",
		## O traçado é de RUA, e não de praça, e essa foi a última coisa a mudar.
		##
		## Antes os prédios ficavam espalhados — inclusive um no meio do largo —
		## e o resultado era um pátio com blocos, por melhor que a fachada
		## ficasse. A referência do cliente é uma rua: construção prensando os
		## dois lados, calçamento correndo entre elas, e passeio de laje colado
		## em cada fileira. Prédio no meio do caminho não existe lá, e não
		## existe porque uma rua é justamente o vazio ENTRE as construções.
		##
		## As duas falhas na fileira (linha 2 à direita, linha 3 à esquerda) são
		## as entradas de beco. Fileira sem falha lê como muralha.
		"mapa": [
			"###############",
			"#o.###....##Ho#",
			"#..###.,..##Ho.",
			"#..###.,.###...",
			"...###.,.###..#",
			"#...HH.,.###.o#",
			"#o.oHH.,.###.##",
			"#o.###.,.###.##",
			"#..###.,.###.o#",
			"#......,.....o#",
			",,,,,,,.,,,,,,,",
		],
		"entrada": Vector2i(7, 9),
		"saida": Vector2i(7, 10),
		"portas": [{"cell": Vector2i(1, 2), "para": "ravena_taberna",
			"nome": "a taberna"},
			{"cell": Vector2i(1, 8), "para": "ravena_casa_forno",
			"nome": "a casa do forno"}],
		## A mobilia da rua. Sao cinco pecas em onze por oito, e e pouco de
		## proposito: rua entulhada e rua por onde nao se anda, e o calcamento
		## vazio entre elas e o que da tamanho a cidade.
		"objetos": {
			Vector2i(1, 1): "poste",
			Vector2i(1, 6): "caixas",
			Vector2i(1, 7): "banco",
			Vector2i(3, 6): "lampiao",
			Vector2i(13, 1): "placa",
			Vector2i(13, 2): "banca",
			Vector2i(13, 5): "arvore",
			Vector2i(13, 8): "placa",
			Vector2i(13, 9): "marco",
		},
		"npcs": [
			{"id": "ravena_ferreira", "nome": "Ferreira",
				"cell": Vector2i(2, 4), "morador": "npc_oleira",
				"dialogo": "ravena_ferreira"},
			{"id": "ravena_taberneiro", "nome": "Taberneiro",
				"cell": Vector2i(8, 2), "morador": "npc_mercador",
				"dialogo": "ravena_taberneiro"},
			{"id": "ravena_guarda", "nome": "Guarda da praça",
				"cell": Vector2i(7, 7), "morador": "npc_guarda",
				"dialogo": "ravena_guarda"},
			{"id": "ravena_praca_loja", "nome": "Merceeiro",
				"cell": Vector2i(13, 4), "morador": "npc_mercador",
				"dialogo": "ravena_praca_loja", "loja": ["provisao", "essencia_clara"]},
		],
	},
	"marcos_posto": {
		"regiao": "passo_caravanas",
		"bioma": "posto",
		"mapa": [
			"#############",
			".............",
			",.....,....#.",
			",.###.,.####.",
			".o###.,.###o.",
			".HH##.,...##.",
			"...##.,...##.",
			"...##.,.##HH.",
			"#.....,.....#",
			",,,,,,.,,,,,,",
		],
		"objetos": {
			Vector2i(1, 4): "arvore",
			Vector2i(11, 4): "barril",
		},
		"entrada": Vector2i(6, 8),
		"saida": Vector2i(6, 9),
		"portas": [{"cell": Vector2i(3, 1), "para": "marcos_abrigo",
			"nome": "o abrigo"},
			## (2,7) e nao (1,7): a porta tem de ENCOSTAR na casa.
			##
			## A planta numerada de 02/10/2026 pegou isto, e captura nenhuma teria
			## pegado: em (1,7) a porta ficava a duas celulas do quarteirao, no meio
			## do passeio. O jogador andava ate um ponto de calcada vazia e entrava
			## numa casa que estava longe dali — e o mapa, o teste e a tela nao
			## tinham o que reclamar, porque porta nao precisa de parede para
			## FUNCIONAR. Precisa para fazer sentido.
			{"cell": Vector2i(2, 7), "para": "marcos_casa_muda",
			"nome": "a casa de muda"}],
		"npcs": [
			{"id": "marcos_cartografo", "nome": "Cartógrafo",
				"cell": Vector2i(2, 2), "morador": "npc_agricultor",
				"dialogo": "marcos_cartografo"},
			{"id": "marcos_carroceira", "nome": "Carroceira",
				"cell": Vector2i(8, 5), "morador": "npc_herborista",
				"dialogo": "marcos_carroceira"},
			{"id": "marcos_posto_loja", "nome": "Tropeiro",
				"cell": Vector2i(9, 1), "morador": "npc_mercador",
				"dialogo": "marcos_posto_loja", "loja": ["provisao"]},
		],
	},
	"kernvalt_guarda": {
		"regiao": "sentinela_rubra",
		"bioma": "posto",
		## O posto é elevado um degrau inteiro, e a rampa é a fileira de baixo.
		## Como só se sobe um degrau por passo, isto é subida e não parede.
		"mapa": [
			"1111111111111",
			"1,.##.,.##.,1",
			"1,.##...##..1",
			"1o....#..##.1",
			"1HH.,.......1",
			"1HH...,....,1",
			"1####.,.HH..1",
			"1####.,.HH##1",
			"11....,....11",
			",,,,,,.,,,,,,",
		],
		"objetos": {
			Vector2i(1, 3): "barril",
		},
		"entrada": Vector2i(6, 8),
		"saida": Vector2i(6, 9),
		"portas": [{"cell": Vector2i(6, 4), "para": "kernvalt_corpo",
			"nome": "o corpo da guarda"},
			## Encostada na casa desde 02/10/2026 — ver a nota em
			## `marcos_posto`, que e onde a planta numerada pegou o defeito.
			{"cell": Vector2i(10, 1), "para": "kernvalt_casa_arreio",
			"nome": "a casa de arreios"},
			{"cell": Vector2i(2, 1), "para": "kernvalt_fortaleza_salao",
			"nome": "a fortaleza"}],
		"npcs": [
			{"id": "kernvalt_sargento", "nome": "Sargento",
				"cell": Vector2i(4, 4), "morador": "npc_guarda",
				"dialogo": "kernvalt_sargento"},
			{"id": "kernvalt_recruta", "nome": "Recruta",
				"cell": Vector2i(7, 4), "morador": "npc_menino_mensageiro",
				"dialogo": "kernvalt_recruta"},
			{"id": "kernvalt_guarda_loja", "nome": "Intendente",
				"cell": Vector2i(11, 5), "morador": "npc_guarda",
				"dialogo": "kernvalt_guarda_loja", "loja": ["provisao", "pedra_brasa"]},
		],
	},
	"corvan_bocamina": {
		"regiao": "veio_de_ferro",
		"bioma": "mineiro",
		"mapa": [
			"HHHH.##HHHH####",
			".#..........##.",
			".#.....,....##.",
			".#..##.,.##HHH.",
			".#####.,.##HHH.",
			".x####.,..xHH#.",
			".##o##.,,.oHH#.",
			"....##.,,.##HH.",
			"..,.##.,,.##o..",
			"#.,....,,.....#",
			",,,,,,,.,,,,,,,",
		],
		"objetos": {
			Vector2i(3, 6): "barril",
			Vector2i(10, 6): "caixas",
			Vector2i(12, 8): "lampiao",
		},
		"entrada": Vector2i(7, 9),
		"saida": Vector2i(7, 10),
		"portas": [{"cell": Vector2i(7, 1), "para": "corvan_casa",
			"nome": "a casa do capataz"},
			{"cell": Vector2i(4, 0), "para": "corvan_casa_lampiao",
			"nome": "a casa dos lampiões"}],
		"npcs": [
			{"id": "corvan_capataz", "nome": "Capataz",
				"cell": Vector2i(3, 2), "morador": "npc_mineiro",
				"dialogo": "corvan_capataz"},
			{"id": "corvan_lanterneira", "nome": "Lanterneira",
				"cell": Vector2i(8, 6), "morador": "npc_costureira",
				"dialogo": "corvan_lanterneira"},
			{"id": "corvan_garoto", "nome": "Garoto da carroça",
				"cell": Vector2i(2, 8), "morador": "npc_menino_aldeia",
				"dialogo": "corvan_garoto"},
			{"id": "corvan_bocamina_loja", "nome": "Vendeiro da mina",
				"cell": Vector2i(10, 1), "morador": "npc_ferreiro",
				"dialogo": "corvan_bocamina_loja", "loja": ["provisao", "pedra_brasa"]},
		],
	},

	"pomar_alto": {
		"regiao": "pomar_alto",
		"bioma": "vila",
		## Pomar entre a mata: mais grama que calçamento, e as casas nas quinas.
		"mapa": [
			"###############",
			".........###...",
			",,.....,.###..,",
			",oo###.,.####o,",
			"...###.,.####..",
			"#......,......#",
			".......,....##.",
			".HH###.,.#####.",
			".oo###.,.###oo.",
			",,.....,.....,,",
			",,,,,,,.,,,,,,,",
		],
		"entrada": Vector2i(7, 9),
		"saida": Vector2i(7, 10),
		"portas": [{"cell": Vector2i(1, 1), "para": "pomar_alto_celeiro",
			"nome": "o celeiro"},
			{"cell": Vector2i(1, 5), "para": "pomar_alto_casa_estufa",
			"nome": "a estufa"}],
		"objetos": {
			Vector2i(1, 3): "floreira",
			Vector2i(1, 8): "banco",
			Vector2i(2, 3): "banca",
			Vector2i(2, 8): "placa",
			Vector2i(12, 8): "arvore",
			Vector2i(13, 3): "arvore",
			Vector2i(13, 8): "poste",
		},
		"npcs": [
			{"id": "pomar_alto_1", "nome": "Colhedor",
				"cell": Vector2i(4, 2), "morador": "npc_agricultor",
				"dialogo": "pomar_alto_1"},
			{"id": "pomar_alto_2", "nome": "Herborista",
				"cell": Vector2i(10, 5), "morador": "npc_herborista",
				"dialogo": "pomar_alto_2"},
			{"id": "pomar_alto_3", "nome": "Menina do pomar",
				"cell": Vector2i(4, 6), "morador": "npc_menina_aldeia",
				"dialogo": "pomar_alto_3"},
			{"id": "pomar_alto_loja", "nome": "Quitandeira",
				"cell": Vector2i(13, 1), "morador": "npc_moradora",
				"dialogo": "pomar_alto_loja", "loja": ["provisao", "essencia_clara"]},
		],
	},
	"aguas_claras": {
		"regiao": "aguas_claras",
		"bioma": "vila",
		## O rio corta a vila e a ponte é o meio dela: quem mora aqui mora dos dois lados da água.
		"mapa": [
			"#.#############",
			"............##.",
			".##....,,,,....",
			"~~~~~#.,.o~~~~~",
			".#####.,.HH.,,,",
			".####H.,.HH....",
			".##HHH.,.##.##.",
			"...o##.,.##oHH.",
			",,,o##.,.##oHH.",
			",,,....,.......",
			",,,,,,,.,,,,,,,",
		],
		"entrada": Vector2i(7, 9),
		"saida": Vector2i(7, 10),
		"portas": [{"cell": Vector2i(1, 7), "para": "aguas_claras_moinho",
			"nome": "o moinho"},
			{"cell": Vector2i(1, 0), "para": "aguas_claras_casa_calha",
			"nome": "a casa da calha"}],
		"objetos": {
			Vector2i(3, 7): "poste",
			Vector2i(3, 8): "banca",
			Vector2i(9, 3): "placa",
			Vector2i(11, 7): "placa",
			Vector2i(11, 8): "arvore",
		},
		"npcs": [
			{"id": "aguas_claras_1", "nome": "Moleiro",
				"cell": Vector2i(4, 1), "morador": "npc_ferreiro",
				"dialogo": "aguas_claras_1"},
			{"id": "aguas_claras_2", "nome": "Pescador do rio",
				"cell": Vector2i(10, 1), "morador": "npc_pescador",
				"dialogo": "aguas_claras_2"},
			## ESTALAGEM: descanso pago (cliente, 10/10/2026, decisao 5). O
			## acampamento deixou de curar e o descanso mudou para ca; o preco
			## sai do tamanho do buraco do grupo, em `Descanso`.
			{"id": "aguas_claras_3", "nome": "Dona da hospedaria",
				"cell": Vector2i(7, 6), "morador": "npc_estalajadeira",
				"dialogo": "aguas_claras_3", "estalagem": true},
			{"id": "aguas_claras_loja", "nome": "Aguadeiro",
				"cell": Vector2i(12, 5), "morador": "npc_padeiro",
				"dialogo": "aguas_claras_loja", "loja": ["provisao", "essencia_clara"]},
		],
	},
	"oasis_tamara": {
		"regiao": "oasis_tamara",
		"bioma": "vila_deserto",
		## A lagoa no meio e as casas baixas em volta: aqui a água é a praça.
		"mapa": [
			"#############.#",
			"..####.........",
			",.####.,.HHHHH.",
			",...~~~~~~~HHH.",
			",,,.~~~~~~~o...",
			",o..##.,,,,..o.",
			"..####.,....##.",
			"#..###.,.######",
			"#..###.,.######",
			".......,.......",
			",,,,,,,.,,,,,,,",
		],
		"entrada": Vector2i(7, 9),
		"saida": Vector2i(7, 10),
		"portas": [{"cell": Vector2i(0, 1), "para": "oasis_tamara_estalagem",
			"nome": "a estalagem"},
			{"cell": Vector2i(13, 0), "para": "oasis_tamara_casa_tenda",
			"nome": "a tenda de tecidos"}],
		"objetos": {
			Vector2i(1, 5): "banco",
			Vector2i(11, 4): "barril",
			Vector2i(13, 5): "floreira",
		},
		"npcs": [
			{"id": "oasis_tamara_1", "nome": "Dona do poço",
				"cell": Vector2i(7, 1), "morador": "npc_estalajadeira",
				"dialogo": "oasis_tamara_1"},
			{"id": "oasis_tamara_2", "nome": "Guia mirim",
				"cell": Vector2i(2, 4), "morador": "npc_menina_viajante",
				"dialogo": "oasis_tamara_2"},
			{"id": "oasis_tamara_3", "nome": "Mercador de água",
				"cell": Vector2i(10, 6), "morador": "npc_mercador",
				"dialogo": "oasis_tamara_3"},
			{"id": "oasis_tamara_loja", "nome": "Mascate das dunas",
				"cell": Vector2i(1, 8), "morador": "npc_mercador",
				"dialogo": "oasis_tamara_loja", "loja": ["provisao", "essencia_clara", "pedra_brasa"]},
		],
	},
	"pedra_clara": {
		"regiao": "pedra_clara",
		"bioma": "vila_deserto",
		## A pedreira é um degrau acima da rua: o posto vive no pé da rampa.
		"mapa": [
			"111111#111111",
			"1##HH...,,,,1",
			"1...o.,.....1",
			",,.##.,.####.",
			",..##.,.####.",
			",o###.,....o.",
			",...#.,,,,,,,",
			"..,...,,,,,..",
			"#.,,,,,,,,,.#",
			",,,,,,.,,,,,,",
		],
		"entrada": Vector2i(6, 8),
		"saida": Vector2i(6, 9),
		"portas": [{"cell": Vector2i(6, 1), "para": "pedra_clara_oficina",
			"nome": "a oficina"},
			## Encostada na casa desde 02/10/2026 — ver a nota em
			## `marcos_posto`, que e onde a planta numerada pegou o defeito.
			{"cell": Vector2i(10, 2), "para": "pedra_clara_casa_poco",
			"nome": "a casa do poço"}],
		"objetos": {
			Vector2i(1, 5): "marco",
			Vector2i(4, 2): "caixas",
			Vector2i(11, 5): "placa",
		},
		"npcs": [
			{"id": "pedra_clara_1", "nome": "Canteiro",
				"cell": Vector2i(2, 3), "morador": "npc_carpinteiro",
				"dialogo": "pedra_clara_1"},
			{"id": "pedra_clara_2", "nome": "Construtora",
				"cell": Vector2i(9, 6), "morador": "npc_oleira",
				"dialogo": "pedra_clara_2"},
			{"id": "pedra_clara_loja", "nome": "Vendedora de sal",
				"cell": Vector2i(2, 7), "morador": "npc_oleira",
				"dialogo": "pedra_clara_loja", "loja": ["provisao"]},
		],
	},
	"terracos_nascente": {
		"regiao": "terracos_nascente",
		"bioma": "vila_deserto",
		## Dois patamares de horta acima do canal: sobe-se um degrau por vez.
		"mapa": [
			"2#22222222222#2",
			"111111111111111",
			"mmmm~~~,~~~mmmm",
			",,,,,,,,,,,,,,,",
			",,.....,.....,,",
			",o.HH#.,.###.o,",
			"...###.,.###...",
			"#......,......#",
			"#.,,,,,,,,,,,.#",
			"..,,,,,,,,,,,..",
			",,,,,,,.,,,,,,,",
		],
		"entrada": Vector2i(7, 9),
		"saida": Vector2i(7, 10),
		"portas": [{"cell": Vector2i(1, 1), "para": "terracos_nascente_casa",
			"nome": "a casa das comportas"},
			{"cell": Vector2i(1, 7), "para": "terracos_nascente_casa_banho",
			"nome": "a casa de banho"},
			## Encostada na casa desde 02/10/2026 — ver a nota em
			## `marcos_posto`, que e onde a planta numerada pegou o defeito.
			{"cell": Vector2i(11, 4), "para": "terracos_solar_salao",
			"nome": "o solar"}],
		"objetos": {
			Vector2i(1, 5): "arvore",
			Vector2i(13, 5): "marco",
		},
		"npcs": [
			{"id": "terracos_nascente_1", "nome": "Hortelão",
				"cell": Vector2i(2, 3), "morador": "npc_agricultor",
				"dialogo": "terracos_nascente_1"},
			{"id": "terracos_nascente_2", "nome": "Anciã dos canais",
				"cell": Vector2i(10, 3), "morador": "npc_ancia",
				"dialogo": "terracos_nascente_2"},
			{"id": "terracos_nascente_3", "nome": "Menino do canal",
				"cell": Vector2i(3, 4), "morador": "npc_menino_aldeia",
				"dialogo": "terracos_nascente_3"},
			{"id": "terracos_nascente_loja", "nome": "Feirante dos terraços",
				"cell": Vector2i(13, 7), "morador": "npc_herborista",
				"dialogo": "terracos_nascente_loja", "loja": ["provisao", "essencia_clara"]},
		],
	},
	"porto_aurora": {
		"regiao": "porto_aurora",
		"bioma": "vila_neve",
		## Cais sobre a água gelada, e a vila espremida entre o fiorde e a encosta.
		"mapa": [
			"#.#############",
			"...............",
			".##o..,,.....,,",
			".o###.,,.###oo.",
			".o###.,,.#####.",
			".##...,,..HH##.",
			".##....,..HH##.",
			"~~~~~H.,.#~~~~~",
			"~~~~~H.,.#~~~~~",
			"~~~~~..,..~~~~~",
			",,,,,,,.,,,,,,,",
		],
		"entrada": Vector2i(7, 9),
		"saida": Vector2i(7, 10),
		"portas": [{"cell": Vector2i(5, 1), "para": "porto_aurora_defumadouro",
			"nome": "o defumadouro"},
			{"cell": Vector2i(1, 0), "para": "porto_aurora_casa_lenha",
			"nome": "a casa da lenha"}],
		"objetos": {
			Vector2i(1, 3): "poste",
			Vector2i(1, 4): "caixas",
			Vector2i(3, 2): "lampiao",
			Vector2i(12, 3): "banca",
			Vector2i(13, 3): "marco",
		},
		"npcs": [
			{"id": "porto_aurora_1", "nome": "Pescador do fiorde",
				"cell": Vector2i(4, 5), "morador": "npc_pescador",
				"dialogo": "porto_aurora_1"},
			{"id": "porto_aurora_2", "nome": "Remendeira de redes",
				"cell": Vector2i(10, 1), "morador": "npc_costureira",
				"dialogo": "porto_aurora_2"},
			{"id": "porto_aurora_3", "nome": "Garoto do cais",
				"cell": Vector2i(8, 5), "morador": "npc_menino_mensageiro",
				"dialogo": "porto_aurora_3"},
			{"id": "porto_aurora_loja", "nome": "Peleiro",
				"cell": Vector2i(12, 1), "morador": "npc_pescador",
				"dialogo": "porto_aurora_loja", "loja": ["provisao", "pedra_brasa"]},
		],
	},
	"pinho_branco": {
		"regiao": "pinho_branco",
		"bioma": "vila_neve",
		## Clareira de lenhadores: duas casas, a pilha de toras e a estrada que sobe.
		"mapa": [
			"#############",
			"..##o......#.",
			",.##..,....#.",
			",o###.,.##oo.",
			",o###.,.####.",
			"...##.,.HH...",
			"#..##.,.HH..#",
			"#..##.,.HH..#",
			"......,......",
			",,,,,,.,,,,,,",
		],
		"entrada": Vector2i(6, 8),
		"saida": Vector2i(6, 9),
		"portas": [{"cell": Vector2i(0, 1), "para": "pinho_branco_serraria",
			"nome": "a serraria"},
			{"cell": Vector2i(1, 6), "para": "pinho_branco_casa_resina",
			"nome": "a casa da resina"}],
		"objetos": {
			Vector2i(1, 3): "banco",
			Vector2i(1, 4): "barril",
			Vector2i(4, 1): "caixas",
			Vector2i(10, 3): "lampiao",
			Vector2i(11, 3): "poste",
		},
		"npcs": [
			{"id": "pinho_branco_1", "nome": "Lenhador",
				"cell": Vector2i(5, 3), "morador": "npc_carpinteiro",
				"dialogo": "pinho_branco_1"},
			{"id": "pinho_branco_2", "nome": "Tratadora de trenós",
				"cell": Vector2i(9, 1), "morador": "npc_moradora",
				"dialogo": "pinho_branco_2"},
			{"id": "pinho_branco_loja", "nome": "Lenhadora",
				"cell": Vector2i(11, 6), "morador": "npc_moradora",
				"dialogo": "pinho_branco_loja", "loja": ["provisao"]},
		],
	},
	"aguas_bruma": {
		"regiao": "aguas_bruma",
		"bioma": "vila_neve",
		## A fonte quente no meio da neve: vapor em cima da água e gente em volta dela.
		"mapa": [
			"#.#############",
			".........#####.",
			",oHH.,,,.#####.",
			",oHH~~~~~~~HHo.",
			",...~~~~~~~..#.",
			",,,.##.,,,,,.#.",
			"....##.,.......",
			"#..###.,.######",
			"#..###.,.######",
			".......,.......",
			",,,,,,,.,,,,,,,",
		],
		"entrada": Vector2i(7, 9),
		"saida": Vector2i(7, 10),
		"portas": [{"cell": Vector2i(7, 1), "para": "aguas_bruma_pavilhao",
			"nome": "o pavilhão"},
			{"cell": Vector2i(1, 0), "para": "aguas_bruma_casa_sino",
			"nome": "a casa do sino"}],
		"objetos": {
			Vector2i(1, 2): "caixas",
			Vector2i(1, 3): "banco",
			Vector2i(13, 3): "floreira",
		},
		"npcs": [
			{"id": "aguas_bruma_1", "nome": "Zeladora das termas",
				"cell": Vector2i(2, 5), "morador": "npc_herborista",
				"dialogo": "aguas_bruma_1"},
			{"id": "aguas_bruma_2", "nome": "Velho do banho",
				"cell": Vector2i(11, 5), "morador": "npc_anciao",
				"dialogo": "aguas_bruma_2"},
			{"id": "aguas_bruma_3", "nome": "Viajante",
				"cell": Vector2i(5, 1), "morador": "npc_menina_viajante",
				"dialogo": "aguas_bruma_3"},
			{"id": "aguas_bruma_loja", "nome": "Vendedor da bruma",
				"cell": Vector2i(1, 8), "morador": "npc_arquivista",
				"dialogo": "aguas_bruma_loja", "loja": ["provisao", "essencia_clara"]},
		],
	},
	"enxofre_baixo": {
		"regiao": "enxofre_baixo",
		"bioma": "vila_cinza",
		## Montes de enxofre dos dois lados da rua, e a mina logo acima das casas.
		"mapa": [
			"H############.H",
			".o.......HHo...",
			",,,....,....,,,",
			",x..##.,.##.,x,",
			",x####.,.##..x,",
			",x####.,.HH##x,",
			".o.###.,.HH##o.",
			"#..###.,.######",
			"#..o##.,.######",
			"..,....,.......",
			",,,,,,,.,,,,,,,",
		],
		"entrada": Vector2i(7, 9),
		"saida": Vector2i(7, 10),
		"portas": [{"cell": Vector2i(5, 1), "para": "enxofre_baixo_botica",
			"nome": "a botica"},
			{"cell": Vector2i(13, 0), "para": "enxofre_baixo_casa_mascara",
			"nome": "a casa das máscaras"}],
		"objetos": {
			Vector2i(1, 1): "caixas",
			Vector2i(1, 6): "marco",
			Vector2i(3, 8): "lampiao",
			Vector2i(11, 1): "banca",
			Vector2i(13, 6): "placa",
		},
		"npcs": [
			{"id": "enxofre_baixo_1", "nome": "Mineiro do enxofre",
				"cell": Vector2i(3, 2), "morador": "npc_mineiro",
				"dialogo": "enxofre_baixo_1"},
			{"id": "enxofre_baixo_2", "nome": "Coletora de reagentes",
				"cell": Vector2i(11, 3), "morador": "npc_oleira",
				"dialogo": "enxofre_baixo_2"},
			{"id": "enxofre_baixo_3", "nome": "Menino de lenço",
				"cell": Vector2i(7, 6), "morador": "npc_menino_aldeia",
				"dialogo": "enxofre_baixo_3"},
			{"id": "enxofre_baixo_loja", "nome": "Boticária do enxofre",
				"cell": Vector2i(1, 7), "morador": "npc_herborista",
				"dialogo": "enxofre_baixo_loja", "loja": ["essencia_clara", "pedra_brasa"]},
		],
	},
	"terracos_cinza": {
		"regiao": "terracos_cinza",
		"bioma": "vila_cinza",
		## Dois patamares de roça sobre a cinza: pouca gente e muita pedra.
		"mapa": [
			"22##22222##22",
			"1111111111111",
			"....,,,,,.##.",
			".HH...,...##.",
			".oo##.,.###o.",
			",,.##.,.####.",
			",,.##.,....#.",
			"...##.,,,,...",
			"#.....,,,,,.#",
			",,,,,,.,,,,,,",
		],
		"entrada": Vector2i(6, 8),
		"saida": Vector2i(6, 9),
		"portas": [{"cell": Vector2i(2, 1), "para": "terracos_cinza_silo",
			"nome": "o silo"},
			## Encostada na casa desde 02/10/2026 — ver a nota em
			## `marcos_posto`, que e onde a planta numerada pegou o defeito.
			{"cell": Vector2i(2, 6), "para": "terracos_cinza_casa_peneira",
			"nome": "a casa da peneira"}],
		"objetos": {
			Vector2i(1, 4): "arvore",
			Vector2i(2, 4): "banca",
			Vector2i(11, 4): "marco",
		},
		"npcs": [
			{"id": "terracos_cinza_1", "nome": "Lavrador da cinza",
				"cell": Vector2i(4, 2), "morador": "npc_agricultor",
				"dialogo": "terracos_cinza_1"},
			{"id": "terracos_cinza_2", "nome": "Anciã dos terraços",
				"cell": Vector2i(9, 6), "morador": "npc_ancia",
				"dialogo": "terracos_cinza_2"},
			{"id": "terracos_cinza_loja", "nome": "Trocador de cinza",
				"cell": Vector2i(8, 2), "morador": "npc_anciao",
				"dialogo": "terracos_cinza_loja", "loja": ["provisao", "pedra_brasa"]},
		],
	},
	"lago_de_vidro": {
		"regiao": "lago_de_vidro",
		"bioma": "vila_cinza",
		## A cratera alagada de um lado e os fornos do outro: a vila vive do calor que sobrou.
		"mapa": [
			"#.#############",
			"...###...o##HH.",
			".#####.,..##HH.",
			".~~~~~~,.###oo.",
			".~~~~~~,.###.#.",
			".HH.,,,,.....#.",
			".......,.......",
			"#o.###.,.######",
			"#..###.,.######",
			".......,.......",
			",,,,,,,.,,,,,,,",
		],
		"entrada": Vector2i(7, 9),
		"saida": Vector2i(7, 10),
		"portas": [{"cell": Vector2i(7, 1), "para": "lago_de_vidro_forno",
			"nome": "o forno"},
			{"cell": Vector2i(1, 0), "para": "lago_de_vidro_casa_lapida",
			"nome": "a casa do lapidário"}],
		"objetos": {
			Vector2i(1, 7): "banco",
			Vector2i(9, 1): "barril",
			Vector2i(12, 3): "caixas",
			Vector2i(13, 3): "poste",
		},
		"npcs": [
			{"id": "lago_de_vidro_1", "nome": "Vidreiro",
				"cell": Vector2i(8, 3), "morador": "npc_ferreiro",
				"dialogo": "lago_de_vidro_1"},
			{"id": "lago_de_vidro_2", "nome": "Polidora de lentes",
				"cell": Vector2i(4, 5), "morador": "npc_costureira",
				"dialogo": "lago_de_vidro_2"},
			{"id": "lago_de_vidro_3", "nome": "Aprendiz",
				"cell": Vector2i(11, 5), "morador": "npc_menino_mensageiro",
				"dialogo": "lago_de_vidro_3"},
			{"id": "lago_de_vidro_loja", "nome": "Vidreira do balcão",
				"cell": Vector2i(1, 8), "morador": "npc_costureira",
				"dialogo": "lago_de_vidro_loja", "loja": ["provisao", "essencia_clara"]},
		],
	},

	## --- DENTRO DE CASA ---------------------------------------------------
	##
	## Um interior e uma vila minuscula. Mesma tabela, mesmo construtor, mesma
	## grade, mesma caixa de fala; o que muda e o bioma, o tamanho e o `dentro`.
	##
	## Isso e escolha, e a alternativa era pior. Uma "cena de interior" separada
	## teria a propria camera, o proprio boneco e a propria colisao, e o corte
	## entre a rua e a casa — que e o momento em que o jogador esta MAIS atento —
	## seria o corte entre dois jogos. Do jeito que esta, atravessar a porta nao
	## troca nada alem do cenario.
	##
	## Sao pequenos de proposito. Na referencia o interior tem uma sala, dois ou
	## tres moveis e alguem para conversar; andar dentro de casa nao e conteudo,
	## e o que importa e a pessoa que esta la dentro. Sete por cinco da tres
	## passos de qualquer canto ate qualquer outro.
	##
	## `saida` aqui NAO devolve ao mapa-mundi: devolve a rua. Quem sabe disso e
	## `VilaCena`, que empilha de onde veio (ver `entrar_em`).
	##
	## A fileira de baixo e a SOLEIRA, e ela e chao inteiro — nao um vao com uma
	## casa pisavel no meio. O vao foi a primeira tentativa, e a captura mostrou
	## por que nao serve: celula de abismo nao ganha tile, entao a fileira ficava
	## sem assoalho e abria uma faixa preta entre o piso e o rodape. Chao inteiro
	## com outro material le como esteira de entrada, que e o que ela e.

	## O ARMAZEM DO CAIS e a sala-modelo do padrao de 30/09/2026.
	##
	## As outras dezenove salas ainda sao a planta antiga — seis moveis
	## encostados nas paredes e o meio vazio. Esta e a primeira refeita contra a
	## foto de referencia do cliente, e a especificacao escrita esta em
	## `02-Conhecimento/Especificacao-Interiores.md`. Quando o cliente aprovar o
	## resultado, as outras seguem esta.
	##
	## O que mudou, e por que:
	##
	## **Quinze pecas, e nao seis.** A foto tem uma coisa a cada 0,6 celula. Com
	## seis, o meio da sala e uma praca vazia e o comodo le como deposito. Aqui
	## toda celula encostada na parede tem alguma coisa, menos dois vaos de
	## proposito: o da janela, onde a luz precisa de chao para cair, e o do canto
	## de cima.
	##
	## **Uma peca ALTA.** A estante no meio da parede do fundo tem 2,1 alturas de
	## boneco. Ela e a unica alta da sala: duas brigam, e a regra e do kit.
	##
	## **Nada sozinho.** Tonel chama tonel; caixote chama sacaria; o balcao tem
	## armario de um lado e caixote do outro. Peca isolada numa parede lisa le
	## como objeto posto numa grade, que era exatamente o defeito.
	##
	## **O caminho fica.** Da soleira ate quem atende ha passagem livre pelo meio,
	## e todas as celulas pisaveis se alcancam.
	##
	## **Sem tapete.** O chao agora e pano continuo de lajota; um quadrado de
	## material diferente no meio dele devolveria justamente a grade que a lajota
	## veio apagar. A mancha que centra a cena passa a ser a luz da janela.
	"selane_armazem": {
		"dentro": true,
		"bioma": "interior",
		"nome": "Armazém do cais",
		"mapa": [
			"##.#.##",
			"#.....#",
			"#.....#",
			"#.....#",
			"##...##",
			",,,,,,,",
		],
		"entrada": Vector2i(3, 4),
		"saida": Vector2i(3, 5),
		"moveis": {
			Vector2i(0, 0): "tonel", Vector2i(1, 0): "tonel",
			Vector2i(3, 0): "estante_alta",
			Vector2i(5, 0): "caixotes", Vector2i(6, 0): "sacaria",
			## Arca, e nao armario: a regra do kit e UMA peca alta por sala, e a
			## alta desta e a estante. Com armario tambem, as duas brigavam pelo
			## alto do quadro e nenhuma das duas ficava sendo o assunto.
			Vector2i(0, 1): "arca", Vector2i(6, 1): "barril",
			Vector2i(0, 2): "balcao", Vector2i(6, 2): "barril",
			Vector2i(0, 3): "caixotes", Vector2i(6, 3): "sacaria",
			Vector2i(0, 4): "cesto", Vector2i(1, 4): "sacaria",
			Vector2i(5, 4): "vaso", Vector2i(6, 4): "arca",
		},
		"parede": [
			## A janela fica sobre a celula livre do fundo, e nao no meio da
			## parede: a luz dela precisa de chao para cair, e no meio ela
			## bateria nas costas da estante.
			{"lado": 0, "u": 0.32, "tipo": "janela"},
			## Os avisos sao a familia CLARA da parede, e e por isso que ha dois:
			## com um so, a unica mancha clara do comodo ficava dentro da estante
			## e a parede continuava um pano de cor unica.
			{"lado": 0, "u": 0.62, "tipo": "avisos"},
			{"lado": 1, "u": 0.30, "tipo": "roupas"},
			{"lado": 3, "u": 0.44, "tipo": "avisos"},
			{"lado": 3, "u": 0.78, "tipo": "prateleira"},
		],
		"tapetes": [],
		"npcs": [
			## Ao lado do balcao, e nao no meio da sala: quem atende fica onde a
			## troca acontece.
			{"id": "selane_armazenista", "nome": "Armazenista",
				"cell": Vector2i(1, 2), "morador": "npc_padeiro",
				"dialogo": "selane_armazenista"},
		],
	},
	"ravena_taberna": {
		"dentro": true,
		"bioma": "interior",
		"nome": "Taberna da Campina",
		"mapa": [
			"##..###",
			"#.....#",
			"##...##",
			"#.....#",
			"##...##",
			",,,,,,,",
		],
		"entrada": Vector2i(3, 4),
		"saida": Vector2i(3, 5),
		"moveis": {
			Vector2i(0, 0): "tonel", Vector2i(1, 0): "armario",
			Vector2i(4, 0): "sacaria", Vector2i(5, 0): "barril",
			Vector2i(6, 0): "caixotes", Vector2i(0, 1): "sacaria",
			Vector2i(6, 1): "sacaria", Vector2i(0, 2): "vaso",
			Vector2i(1, 2): "arca", Vector2i(5, 2): "mesa",
			Vector2i(6, 2): "sacaria", Vector2i(0, 3): "sacaria",
			Vector2i(6, 3): "barril", Vector2i(0, 4): "alambique",
			Vector2i(1, 4): "cesto", Vector2i(5, 4): "tonel",
			Vector2i(6, 4): "barril",
		},
		"parede": [
			{"lado": 0, "u": 0.50, "tipo": "janela"},
			{"lado": 3, "u": 0.32, "tipo": "quadro"},
			{"lado": 1, "u": 0.26, "tipo": "roupas"},
			{"lado": 0, "u": 0.86, "tipo": "prateleira"},
			{"lado": 3, "u": 0.42, "tipo": "avisos"},
		],
		"tapetes": [Vector2i(4, 2), Vector2i(4, 3)],
		"npcs": [
			{"id": "ravena_serva", "nome": "Serva da taberna",
				"cell": Vector2i(2, 2), "morador": "npc_moradora",
				"dialogo": "ravena_serva"},
			{"id": "ravena_hospede", "nome": "Hóspede",
				"cell": Vector2i(4, 1), "morador": "npc_ancia",
				"dialogo": "ravena_hospede"},
		],
	},
	"marcos_abrigo": {
		"dentro": true,
		"bioma": "interior",
		"nome": "Abrigo das Caravanas",
		"mapa": [
			"##..###",
			"#.....#",
			"##...##",
			"#.....#",
			"##...##",
			",,,,,,,",
		],
		"entrada": Vector2i(3, 4),
		"saida": Vector2i(3, 5),
		"moveis": {
			Vector2i(0, 0): "tonel", Vector2i(1, 0): "cama",
			Vector2i(4, 0): "estante_alta", Vector2i(5, 0): "arca",
			Vector2i(6, 0): "sacaria", Vector2i(0, 1): "sacaria",
			Vector2i(6, 1): "sacaria", Vector2i(0, 2): "barril",
			Vector2i(1, 2): "tonel", Vector2i(5, 2): "banco",
			Vector2i(6, 2): "arca", Vector2i(0, 3): "caixotes",
			Vector2i(6, 3): "sacaria", Vector2i(0, 4): "bancada",
			Vector2i(1, 4): "barril", Vector2i(5, 4): "cesto",
			Vector2i(6, 4): "arca",
		},
		"parede": [
			{"lado": 0, "u": 0.50, "tipo": "janela"},
			{"lado": 1, "u": 0.30, "tipo": "roupas"},
			{"lado": 3, "u": 0.42, "tipo": "avisos"},
		],
		"tapetes": [],
		"npcs": [
			{"id": "marcos_viajante", "nome": "Viajante",
				"cell": Vector2i(2, 2), "morador": "npc_arquivista",
				"dialogo": "marcos_viajante"},
		],
	},
	"kernvalt_corpo": {
		"dentro": true,
		"bioma": "interior",
		"nome": "Corpo da guarda",
		"mapa": [
			"##..###",
			"#.....#",
			"##...##",
			"#.....#",
			"##...##",
			",,,,,,,",
		],
		"entrada": Vector2i(3, 4),
		"saida": Vector2i(3, 5),
		"moveis": {
			Vector2i(0, 0): "caixotes", Vector2i(1, 0): "armario",
			Vector2i(4, 0): "armas", Vector2i(5, 0): "arca",
			Vector2i(6, 0): "tonel", Vector2i(0, 1): "arca",
			Vector2i(6, 1): "barril", Vector2i(0, 2): "barril",
			Vector2i(1, 2): "banco", Vector2i(5, 2): "mesa",
			Vector2i(6, 2): "sacaria", Vector2i(0, 3): "sacaria",
			Vector2i(6, 3): "arca", Vector2i(0, 4): "banco",
			Vector2i(1, 4): "tonel", Vector2i(5, 4): "barril",
			Vector2i(6, 4): "arca",
		},
		"parede": [
			{"lado": 0, "u": 0.50, "tipo": "janela"},
			{"lado": 3, "u": 0.30, "tipo": "quadro"},
			{"lado": 0, "u": 0.86, "tipo": "prateleira"},
			{"lado": 3, "u": 0.42, "tipo": "avisos"},
		],
		"tapetes": [],
		"npcs": [
			{"id": "kernvalt_armeiro", "nome": "Armeiro",
				"cell": Vector2i(3, 1), "morador": "npc_ferreiro",
				"dialogo": "kernvalt_armeiro"},
		],
	},
	"corvan_casa": {
		"dentro": true,
		"bioma": "interior",
		"nome": "Casa do capataz",
		"mapa": [
			"##..###",
			"#.....#",
			"##...##",
			"#.....#",
			"##...##",
			",,,,,,,",
		],
		"entrada": Vector2i(3, 4),
		"saida": Vector2i(3, 5),
		"moveis": {
			Vector2i(0, 0): "arca", Vector2i(1, 0): "cama",
			Vector2i(4, 0): "bancada", Vector2i(5, 0): "armario",
			Vector2i(6, 0): "barril", Vector2i(0, 1): "sacaria",
			Vector2i(6, 1): "banco", Vector2i(0, 2): "vaso",
			Vector2i(1, 2): "vaso", Vector2i(5, 2): "mesa",
			Vector2i(6, 2): "arca", Vector2i(0, 3): "cesto",
			Vector2i(6, 3): "caixotes", Vector2i(0, 4): "cesto",
			Vector2i(1, 4): "sacaria", Vector2i(5, 4): "barril",
			Vector2i(6, 4): "barril",
		},
		"parede": [
			{"lado": 0, "u": 0.50, "tipo": "janela"},
			{"lado": 3, "u": 0.34, "tipo": "quadro"},
			{"lado": 1, "u": 0.28, "tipo": "roupas"},
			{"lado": 3, "u": 0.42, "tipo": "avisos"},
		],
		"tapetes": [Vector2i(3, 3), Vector2i(4, 3)],
		"npcs": [
			{"id": "corvan_mae", "nome": "Mãe do garoto",
				"cell": Vector2i(4, 2), "morador": "npc_moradora",
				"dialogo": "corvan_mae"},
		],
	},
	"pomar_alto_celeiro": {
		"dentro": true,
		"bioma": "interior",
		"nome": "Celeiro do pomar",
		"mapa": [
			"#.#.###",
			"#.....#",
			"##...##",
			"#.....#",
			"##...##",
			",,,,,,,",
		],
		"entrada": Vector2i(3, 4),
		"saida": Vector2i(3, 5),
		"moveis": {
			Vector2i(0, 0): "mo", Vector2i(2, 0): "barril",
			Vector2i(4, 0): "arca", Vector2i(5, 0): "estante_alta",
			Vector2i(6, 0): "cesto", Vector2i(0, 1): "tonel",
			Vector2i(6, 1): "sacaria", Vector2i(0, 2): "mesa",
			Vector2i(1, 2): "caixotes", Vector2i(5, 2): "sacaria",
			Vector2i(6, 2): "barril", Vector2i(0, 3): "tonel",
			Vector2i(6, 3): "arca", Vector2i(0, 4): "sacaria",
			Vector2i(1, 4): "sacaria", Vector2i(5, 4): "barril",
			Vector2i(6, 4): "cesto",
		},
		"parede": [
			{"lado": 0, "u": 0.52, "tipo": "janela"},
			{"lado": 1, "u": 0.40, "tipo": "prateleira"},
			{"lado": 3, "u": 0.42, "tipo": "avisos"},
		],
		"tapetes": [Vector2i(3, 2), Vector2i(3, 3)],
		"npcs": [
			{"id": "pomar_alto_celeiro_dono", "nome": "Doceiro de frutas",
				"cell": Vector2i(3, 1), "morador": "npc_padeiro",
				"dialogo": "pomar_alto_celeiro_dono"},
		],
	},
	"aguas_claras_moinho": {
		"dentro": true,
		"bioma": "interior",
		"nome": "Moinho",
		"mapa": [
			"##.#.##",
			"#.....#",
			"##...##",
			"#.....#",
			"##...##",
			",,,,,,,",
		],
		"entrada": Vector2i(3, 4),
		"saida": Vector2i(3, 5),
		"moveis": {
			Vector2i(0, 0): "barril", Vector2i(1, 0): "caixotes",
			Vector2i(3, 0): "armario", Vector2i(5, 0): "sacaria",
			Vector2i(6, 0): "mo", Vector2i(0, 1): "tonel",
			Vector2i(6, 1): "arca", Vector2i(0, 2): "arca",
			Vector2i(1, 2): "barril", Vector2i(5, 2): "banco",
			Vector2i(6, 2): "mesa", Vector2i(0, 3): "caixotes",
			Vector2i(6, 3): "sacaria", Vector2i(0, 4): "barril",
			Vector2i(1, 4): "arca", Vector2i(5, 4): "tonel",
			Vector2i(6, 4): "cesto",
		},
		"parede": [
			{"lado": 0, "u": 0.36, "tipo": "janela"},
			{"lado": 1, "u": 0.40, "tipo": "prateleira"},
			{"lado": 3, "u": 0.42, "tipo": "avisos"},
		],
		"tapetes": [Vector2i(3, 2), Vector2i(3, 3)],
		"npcs": [
			{"id": "aguas_claras_moinho_dono", "nome": "Filha do moleiro",
				"cell": Vector2i(3, 1), "morador": "npc_moradora",
				"dialogo": "aguas_claras_moinho_dono"},
		],
	},
	"oasis_tamara_estalagem": {
		"dentro": true,
		"bioma": "interior",
		"nome": "Estalagem do oásis",
		"mapa": [
			"#.#.###",
			"#.....#",
			"##...##",
			"#.....#",
			"##...##",
			",,,,,,,",
		],
		"entrada": Vector2i(3, 4),
		"saida": Vector2i(3, 5),
		"moveis": {
			Vector2i(0, 0): "armario", Vector2i(2, 0): "barril",
			Vector2i(4, 0): "vaso", Vector2i(5, 0): "tonel",
			Vector2i(6, 0): "barril", Vector2i(0, 1): "sacaria",
			Vector2i(6, 1): "caixotes", Vector2i(0, 2): "mesa",
			Vector2i(1, 2): "sacaria", Vector2i(5, 2): "tonel",
			Vector2i(6, 2): "alambique", Vector2i(0, 3): "arca",
			Vector2i(6, 3): "caixotes", Vector2i(0, 4): "sacaria",
			Vector2i(1, 4): "barril", Vector2i(5, 4): "cesto",
			Vector2i(6, 4): "tonel",
		},
		"parede": [
			{"lado": 0, "u": 0.52, "tipo": "janela"},
			{"lado": 1, "u": 0.40, "tipo": "prateleira"},
			{"lado": 3, "u": 0.42, "tipo": "avisos"},
		],
		"tapetes": [Vector2i(3, 2), Vector2i(3, 3)],
		"npcs": [
			## A segunda estalagem. O NOME DELA NAO BATE com o servico — ela e
			## "Contratadora de guias" e a sala e que se chama estalagem —, e
			## isso fica anotado em vez de renomeado: nome de morador e arte e
			## texto do cliente, nao decisao de quem liga o botao.
			{"id": "oasis_tamara_estalagem_dono", "nome": "Contratadora de guias",
				"cell": Vector2i(3, 1), "morador": "npc_arquivista",
				"dialogo": "oasis_tamara_estalagem_dono", "estalagem": true},
		],
	},
	"pedra_clara_oficina": {
		"dentro": true,
		"bioma": "interior",
		"nome": "Oficina do canteiro",
		"mapa": [
			"##.#.##",
			"#.....#",
			"##...##",
			"#.....#",
			"##...##",
			",,,,,,,",
		],
		"entrada": Vector2i(3, 4),
		"saida": Vector2i(3, 5),
		"moveis": {
			Vector2i(0, 0): "armario", Vector2i(1, 0): "caixotes",
			Vector2i(3, 0): "arca", Vector2i(5, 0): "sacaria",
			Vector2i(6, 0): "barril", Vector2i(0, 1): "tonel",
			Vector2i(6, 1): "arca", Vector2i(0, 2): "mesa",
			Vector2i(1, 2): "barril", Vector2i(5, 2): "banco",
			Vector2i(6, 2): "bigorna", Vector2i(0, 3): "caixotes",
			Vector2i(6, 3): "sacaria", Vector2i(0, 4): "barril",
			Vector2i(1, 4): "arca", Vector2i(5, 4): "tonel",
			Vector2i(6, 4): "arca",
		},
		"parede": [
			{"lado": 0, "u": 0.36, "tipo": "janela"},
			{"lado": 1, "u": 0.40, "tipo": "prateleira"},
			{"lado": 3, "u": 0.42, "tipo": "avisos"},
		],
		"tapetes": [Vector2i(3, 2), Vector2i(3, 3)],
		"npcs": [
			{"id": "pedra_clara_oficina_dono", "nome": "Afiador",
				"cell": Vector2i(3, 1), "morador": "npc_ferreiro",
				"dialogo": "pedra_clara_oficina_dono"},
		],
	},
	"terracos_nascente_casa": {
		"dentro": true,
		"bioma": "interior",
		"nome": "Casa das comportas",
		"mapa": [
			"#.#.###",
			"#.....#",
			"##...##",
			"#.....#",
			"##...##",
			",,,,,,,",
		],
		"entrada": Vector2i(3, 4),
		"saida": Vector2i(3, 5),
		"moveis": {
			Vector2i(0, 0): "armario", Vector2i(2, 0): "barril",
			Vector2i(4, 0): "arca", Vector2i(5, 0): "arca",
			Vector2i(6, 0): "barril", Vector2i(0, 1): "tina",
			Vector2i(6, 1): "barril", Vector2i(0, 2): "mesa",
			Vector2i(1, 2): "sacaria", Vector2i(5, 2): "banco",
			Vector2i(6, 2): "cesto", Vector2i(0, 3): "vaso",
			Vector2i(6, 3): "arca", Vector2i(0, 4): "cesto",
			Vector2i(1, 4): "caixotes", Vector2i(5, 4): "sacaria",
			Vector2i(6, 4): "barril",
		},
		"parede": [
			{"lado": 0, "u": 0.52, "tipo": "janela"},
			{"lado": 1, "u": 0.40, "tipo": "prateleira"},
			{"lado": 3, "u": 0.42, "tipo": "avisos"},
		],
		"tapetes": [Vector2i(3, 2), Vector2i(3, 3)],
		"npcs": [
			{"id": "terracos_nascente_casa_dono", "nome": "Guardiã das comportas",
				"cell": Vector2i(3, 1), "morador": "npc_moradora",
				"dialogo": "terracos_nascente_casa_dono"},
		],
	},
	"porto_aurora_defumadouro": {
		"dentro": true,
		"bioma": "interior",
		"nome": "Defumadouro",
		"mapa": [
			"##.#.##",
			"#.....#",
			"##...##",
			"#.....#",
			"##...##",
			",,,,,,,",
		],
		"entrada": Vector2i(3, 4),
		"saida": Vector2i(3, 5),
		"moveis": {
			Vector2i(0, 0): "barril", Vector2i(1, 0): "tonel",
			Vector2i(3, 0): "armario", Vector2i(5, 0): "sacaria",
			Vector2i(6, 0): "barril", Vector2i(0, 1): "caixotes",
			Vector2i(6, 1): "sacaria", Vector2i(0, 2): "ervas",
			Vector2i(1, 2): "tonel", Vector2i(5, 2): "arca",
			Vector2i(6, 2): "arca", Vector2i(0, 3): "caixotes",
			Vector2i(6, 3): "sacaria", Vector2i(0, 4): "cesto",
			Vector2i(1, 4): "barril", Vector2i(5, 4): "cesto",
			Vector2i(6, 4): "barril",
		},
		"parede": [
			{"lado": 0, "u": 0.36, "tipo": "janela"},
			{"lado": 1, "u": 0.40, "tipo": "prateleira"},
			{"lado": 3, "u": 0.42, "tipo": "avisos"},
		],
		"tapetes": [Vector2i(3, 2), Vector2i(3, 3)],
		"npcs": [
			{"id": "porto_aurora_defumadouro_dono", "nome": "Defumador",
				"cell": Vector2i(3, 1), "morador": "npc_padeiro",
				"dialogo": "porto_aurora_defumadouro_dono"},
		],
	},
	"pinho_branco_serraria": {
		"dentro": true,
		"bioma": "interior",
		"nome": "Serraria",
		"mapa": [
			"#.#.###",
			"#.....#",
			"##...##",
			"#.....#",
			"##...##",
			",,,,,,,",
		],
		"entrada": Vector2i(3, 4),
		"saida": Vector2i(3, 5),
		"moveis": {
			Vector2i(0, 0): "arca", Vector2i(2, 0): "barril",
			Vector2i(4, 0): "armario", Vector2i(5, 0): "caixotes",
			Vector2i(6, 0): "bancada", Vector2i(0, 1): "sacaria",
			Vector2i(6, 1): "tonel", Vector2i(0, 2): "mesa",
			Vector2i(1, 2): "arca", Vector2i(5, 2): "barril",
			Vector2i(6, 2): "barril", Vector2i(0, 3): "banco",
			Vector2i(6, 3): "caixotes", Vector2i(0, 4): "sacaria",
			Vector2i(1, 4): "arca", Vector2i(5, 4): "tonel",
			Vector2i(6, 4): "sacaria",
		},
		"parede": [
			{"lado": 0, "u": 0.52, "tipo": "janela"},
			{"lado": 1, "u": 0.40, "tipo": "prateleira"},
			{"lado": 3, "u": 0.42, "tipo": "avisos"},
		],
		"tapetes": [Vector2i(3, 2), Vector2i(3, 3)],
		"npcs": [
			{"id": "pinho_branco_serraria_dono", "nome": "Serrador",
				"cell": Vector2i(3, 1), "morador": "npc_agricultor",
				"dialogo": "pinho_branco_serraria_dono"},
		],
	},
	"aguas_bruma_pavilhao": {
		"dentro": true,
		"bioma": "interior",
		"nome": "Pavilhão de banho",
		"mapa": [
			"##.#.##",
			"#.....#",
			"##...##",
			"#.....#",
			"##...##",
			",,,,,,,",
		],
		"entrada": Vector2i(3, 4),
		"saida": Vector2i(3, 5),
		"moveis": {
			Vector2i(0, 0): "armario", Vector2i(1, 0): "tonel",
			Vector2i(3, 0): "vaso", Vector2i(5, 0): "sacaria",
			Vector2i(6, 0): "arca", Vector2i(0, 1): "caixotes",
			Vector2i(6, 1): "sacaria", Vector2i(0, 2): "banco",
			Vector2i(1, 2): "tonel", Vector2i(5, 2): "arca",
			Vector2i(6, 2): "banco", Vector2i(0, 3): "caixotes",
			Vector2i(6, 3): "sacaria", Vector2i(0, 4): "tina",
			Vector2i(1, 4): "barril", Vector2i(5, 4): "cesto",
			Vector2i(6, 4): "vaso",
		},
		"parede": [
			{"lado": 0, "u": 0.36, "tipo": "janela"},
			{"lado": 1, "u": 0.40, "tipo": "prateleira"},
			{"lado": 3, "u": 0.42, "tipo": "avisos"},
		],
		"tapetes": [Vector2i(3, 2), Vector2i(3, 3)],
		"npcs": [
			{"id": "aguas_bruma_pavilhao_dono", "nome": "Dona do pavilhão",
				"cell": Vector2i(3, 1), "morador": "npc_estalajadeira",
				"dialogo": "aguas_bruma_pavilhao_dono"},
		],
	},
	"enxofre_baixo_botica": {
		"dentro": true,
		"bioma": "interior",
		"nome": "Botica de reagentes",
		"mapa": [
			"#.#.###",
			"#.....#",
			"##...##",
			"#.....#",
			"##...##",
			",,,,,,,",
		],
		"entrada": Vector2i(3, 4),
		"saida": Vector2i(3, 5),
		"moveis": {
			Vector2i(0, 0): "arca", Vector2i(2, 0): "vaso",
			Vector2i(4, 0): "armario", Vector2i(5, 0): "tonel",
			Vector2i(6, 0): "vaso", Vector2i(0, 1): "sacaria",
			Vector2i(6, 1): "caixotes", Vector2i(0, 2): "mesa",
			Vector2i(1, 2): "sacaria", Vector2i(5, 2): "tonel",
			Vector2i(6, 2): "arca", Vector2i(0, 3): "arca",
			Vector2i(6, 3): "caixotes", Vector2i(0, 4): "sacaria",
			Vector2i(1, 4): "barril", Vector2i(5, 4): "alambique",
			Vector2i(6, 4): "tonel",
		},
		"parede": [
			{"lado": 0, "u": 0.52, "tipo": "janela"},
			{"lado": 1, "u": 0.40, "tipo": "prateleira"},
			{"lado": 3, "u": 0.42, "tipo": "avisos"},
		],
		"tapetes": [Vector2i(3, 2), Vector2i(3, 3)],
		"npcs": [
			{"id": "enxofre_baixo_botica_dono", "nome": "Boticária",
				"cell": Vector2i(3, 1), "morador": "npc_herborista",
				"dialogo": "enxofre_baixo_botica_dono"},
		],
	},
	"terracos_cinza_silo": {
		"dentro": true,
		"bioma": "interior",
		"nome": "Silo de grãos",
		"mapa": [
			"##.#.##",
			"#.....#",
			"##...##",
			"#.....#",
			"##...##",
			",,,,,,,",
		],
		"entrada": Vector2i(3, 4),
		"saida": Vector2i(3, 5),
		"moveis": {
			Vector2i(0, 0): "barril", Vector2i(1, 0): "estante_alta",
			Vector2i(3, 0): "arca", Vector2i(5, 0): "tonel",
			Vector2i(6, 0): "barril", Vector2i(0, 1): "sacaria",
			Vector2i(6, 1): "caixotes", Vector2i(0, 2): "mo",
			Vector2i(1, 2): "sacaria", Vector2i(5, 2): "tonel",
			Vector2i(6, 2): "cesto", Vector2i(0, 3): "arca",
			Vector2i(6, 3): "caixotes", Vector2i(0, 4): "barril",
			Vector2i(1, 4): "sacaria", Vector2i(5, 4): "barril",
			Vector2i(6, 4): "arca",
		},
		"parede": [
			{"lado": 0, "u": 0.36, "tipo": "janela"},
			{"lado": 1, "u": 0.40, "tipo": "prateleira"},
			{"lado": 3, "u": 0.42, "tipo": "avisos"},
		],
		"tapetes": [Vector2i(3, 2), Vector2i(3, 3)],
		"npcs": [
			{"id": "terracos_cinza_silo_dono", "nome": "Menino do silo",
				"cell": Vector2i(3, 1), "morador": "npc_menino_aldeia",
				"dialogo": "terracos_cinza_silo_dono"},
		],
	},
	"lago_de_vidro_forno": {
		"dentro": true,
		"bioma": "interior",
		"nome": "Forno de vidro",
		"mapa": [
			"#.#.###",
			"#.....#",
			"##...##",
			"#.....#",
			"##...##",
			",,,,,,,",
		],
		"entrada": Vector2i(3, 4),
		"saida": Vector2i(3, 5),
		"moveis": {
			Vector2i(0, 0): "armario", Vector2i(2, 0): "vaso",
			Vector2i(4, 0): "barril", Vector2i(5, 0): "caixotes",
			Vector2i(6, 0): "vaso", Vector2i(0, 1): "forno",
			Vector2i(6, 1): "tonel", Vector2i(0, 2): "mesa",
			Vector2i(1, 2): "arca", Vector2i(5, 2): "barril",
			Vector2i(6, 2): "arca", Vector2i(0, 3): "banco",
			Vector2i(6, 3): "caixotes", Vector2i(0, 4): "sacaria",
			Vector2i(1, 4): "arca", Vector2i(5, 4): "tonel",
			Vector2i(6, 4): "sacaria",
		},
		"parede": [
			{"lado": 0, "u": 0.52, "tipo": "janela"},
			{"lado": 1, "u": 0.40, "tipo": "prateleira"},
			{"lado": 3, "u": 0.42, "tipo": "avisos"},
		],
		"tapetes": [Vector2i(3, 2), Vector2i(3, 3)],
		"npcs": [
			{"id": "lago_de_vidro_forno_dono", "nome": "Mestre vidreiro",
				"cell": Vector2i(3, 1), "morador": "npc_carpinteiro",
				"dialogo": "lago_de_vidro_forno_dono"},
		],
	},
	"selane_casa_rede": {
		"dentro": true,
		"bioma": "interior",
		"nome": "Casa das redes",
		"mapa": [
			"##.#.####",
			"#.......#",
			"##...#.##",
			"#.......#",
			"##.....##",
			"###...###",
			",,,,,,,,,",
		],
		"entrada": Vector2i(4, 5),
		"saida": Vector2i(4, 6),
		"moveis": {
			Vector2i(0, 0): "barril", Vector2i(1, 0): "caixotes",
			Vector2i(3, 0): "armario", Vector2i(5, 0): "arca",
			Vector2i(6, 0): "sacaria", Vector2i(7, 0): "tonel",
			Vector2i(8, 0): "barril", Vector2i(0, 1): "arca",
			Vector2i(8, 1): "barril", Vector2i(0, 2): "banco",
			Vector2i(1, 2): "mesa", Vector2i(5, 2): "mesa",
			Vector2i(7, 2): "arca", Vector2i(8, 2): "sacaria",
			Vector2i(0, 3): "sacaria", Vector2i(8, 3): "arca",
			Vector2i(0, 4): "rede", Vector2i(1, 4): "tonel",
			Vector2i(7, 4): "barril", Vector2i(8, 4): "vaso",
			Vector2i(0, 5): "cesto", Vector2i(1, 5): "caixotes",
			Vector2i(2, 5): "sacaria", Vector2i(6, 5): "tonel",
			Vector2i(7, 5): "arca", Vector2i(8, 5): "caixotes",
		},
		"parede": [
			{"lado": 0, "u": 0.28, "tipo": "janela"},
			{"lado": 1, "u": 0.36, "tipo": "roupas"},
			{"lado": 3, "u": 0.62, "tipo": "prateleira"},
			{"lado": 3, "u": 0.42, "tipo": "avisos"},
		],
		"tapetes": [Vector2i(4, 3), Vector2i(5, 3)],
		"npcs": [
			{"id": "selane_casa_rede_morador", "nome": "Remendadeira",
				"cell": Vector2i(4, 2), "morador": "npc_costureira",
				"dialogo": "selane_casa_rede_morador"},
		],
	},
	"selane_paco_salao": {
		"dentro": true,
		"bioma": "salao",
		"nome": "Paço do Porto",
		"mapa": [
			"##.#.###.##",
			"#.........#",
			"##....##.##",
			"#.........#",
			"##.......##",
			"##.......##",
			"###.....###",
			",,,,,,,,,,,",
		],
		"entrada": Vector2i(5, 6),
		"saida": Vector2i(5, 7),
		"portas": [{"cell": Vector2i(2, 2), "para": "selane_paco_guarda",
			"nome": "a sala da guarda"}],
		"moveis": {
			Vector2i(0, 0): "arca", Vector2i(1, 0): "armario",
			Vector2i(3, 0): "arca", Vector2i(5, 0): "trono",
			Vector2i(6, 0): "tonel", Vector2i(7, 0): "sacaria",
			Vector2i(9, 0): "arca", Vector2i(10, 0): "arca",
			Vector2i(0, 1): "barril", Vector2i(10, 1): "barril",
			Vector2i(0, 2): "sacaria", Vector2i(1, 2): "banco",
			Vector2i(6, 2): "mesa_comprida", Vector2i(7, 2): "banco",
			Vector2i(9, 2): "arca", Vector2i(10, 2): "barril",
			Vector2i(0, 3): "mesa_comprida", Vector2i(10, 3): "mesa_comprida",
			Vector2i(0, 4): "sino", Vector2i(1, 4): "tonel",
			Vector2i(9, 4): "caixotes", Vector2i(10, 4): "sacaria",
			Vector2i(0, 5): "banco", Vector2i(1, 5): "banco",
			Vector2i(9, 5): "arca", Vector2i(10, 5): "cesto",
			Vector2i(0, 6): "barril", Vector2i(1, 6): "cesto",
			Vector2i(2, 6): "tonel", Vector2i(8, 6): "arca",
			Vector2i(9, 6): "tonel", Vector2i(10, 6): "caixotes",
		},
		## Tudo no lado 0, que e a parede de FUNDO, e nao nas laterais.
		##
		## A primeira versao pos quatro tochas nos lados 1 e 3, e a captura
		## mostrou o salao sem tocha nenhuma: com onze casas de largura, a lente
		## enquadra o fundo e as duas paredes de lado saem do quadro. Peca de
		## parede lateral em sala larga e trabalho que nao aparece. Ficou uma de
		## cada lado, pela luz que elas jogam no canto.
		"parede": [
			{"lado": 0, "u": 0.23, "tipo": "janela"},
			{"lado": 0, "u": 0.77, "tipo": "janela"},
			{"lado": 0, "u": 0.36, "tipo": "tocha"},
			{"lado": 0, "u": 0.64, "tipo": "tocha"},
			{"lado": 0, "u": 0.24, "tipo": "estandarte"},
			{"lado": 0, "u": 0.76, "tipo": "estandarte"},
			{"lado": 1, "u": 0.50, "tipo": "tocha"},
			{"lado": 3, "u": 0.50, "tipo": "tocha"},
			{"lado": 1, "u": 0.42, "tipo": "avisos"},
		],
		"tapetes": [Vector2i(5, 2), Vector2i(5, 3), Vector2i(5, 4)],
		"npcs": [
			{"id": "selane_paco_dono", "nome": "Camareira do paço",
				"cell": Vector2i(3, 2), "morador": "npc_estalajadeira",
				"dialogo": "selane_paco_dono"},
			{"id": "selane_paco_escriba", "nome": "Escrivã do paço",
				"cell": Vector2i(7, 3), "morador": "npc_arquivista",
				"dialogo": "selane_paco_escriba"},
		],
	},
	"selane_paco_guarda": {
		"dentro": true,
		"bioma": "salao",
		"nome": "Paço do Porto - guarda",
		"mapa": [
			"###..####",
			"#.......#",
			"##.....##",
			"#.......#",
			"###...#.#",
			"###...###",
			",,,,,,,,,",
		],
		"entrada": Vector2i(4, 5),
		"saida": Vector2i(4, 6),
		"moveis": {
			Vector2i(0, 0): "armario", Vector2i(1, 0): "caixotes",
			Vector2i(2, 0): "arca", Vector2i(5, 0): "sacaria",
			Vector2i(6, 0): "arca", Vector2i(7, 0): "tonel",
			Vector2i(8, 0): "arca", Vector2i(0, 1): "arca",
			Vector2i(8, 1): "barril", Vector2i(0, 2): "mesa_comprida",
			Vector2i(1, 2): "banco", Vector2i(7, 2): "caixotes",
			Vector2i(8, 2): "barril", Vector2i(0, 3): "sacaria",
			Vector2i(8, 3): "arca", Vector2i(0, 4): "banco",
			Vector2i(1, 4): "tonel", Vector2i(2, 4): "cama",
			Vector2i(6, 4): "cama", Vector2i(8, 4): "armas",
			Vector2i(0, 5): "barril", Vector2i(1, 5): "cesto",
			Vector2i(2, 5): "caixotes", Vector2i(6, 5): "sacaria",
			Vector2i(7, 5): "tonel", Vector2i(8, 5): "arca",
		},
		"parede": [
			{"lado": 0, "u": 0.50, "tipo": "janela"},
			{"lado": 1, "u": 0.35, "tipo": "tocha"},
			{"lado": 3, "u": 0.65, "tipo": "tocha"},
			{"lado": 3, "u": 0.30, "tipo": "estandarte"},
			{"lado": 1, "u": 0.42, "tipo": "avisos"},
		],
		"tapetes": [],
		"npcs": [
			{"id": "selane_paco_sentinela", "nome": "Guarda do portão",
				"cell": Vector2i(4, 3), "morador": "npc_guarda",
				"dialogo": "selane_paco_sentinela"},
		],
	},
	"ravena_casa_forno": {
		"dentro": true,
		"bioma": "interior",
		"nome": "Casa do forno",
		"mapa": [
			"##.#.####",
			"#.......#",
			"##...#.##",
			"#.......#",
			"##.....##",
			"###...###",
			",,,,,,,,,",
		],
		"entrada": Vector2i(4, 5),
		"saida": Vector2i(4, 6),
		"moveis": {
			Vector2i(0, 0): "barril", Vector2i(1, 0): "caixotes",
			Vector2i(3, 0): "armario", Vector2i(5, 0): "arca",
			Vector2i(6, 0): "sacaria", Vector2i(7, 0): "tonel",
			Vector2i(8, 0): "barril", Vector2i(0, 1): "arca",
			Vector2i(8, 1): "barril", Vector2i(0, 2): "banco",
			Vector2i(1, 2): "mesa", Vector2i(5, 2): "mesa",
			Vector2i(7, 2): "arca", Vector2i(8, 2): "sacaria",
			Vector2i(0, 3): "sacaria", Vector2i(8, 3): "arca",
			Vector2i(0, 4): "forno", Vector2i(1, 4): "tonel",
			Vector2i(7, 4): "barril", Vector2i(8, 4): "vaso",
			Vector2i(0, 5): "cesto", Vector2i(1, 5): "caixotes",
			Vector2i(2, 5): "sacaria", Vector2i(6, 5): "tonel",
			Vector2i(7, 5): "arca", Vector2i(8, 5): "caixotes",
		},
		"parede": [
			{"lado": 0, "u": 0.28, "tipo": "janela"},
			{"lado": 1, "u": 0.36, "tipo": "roupas"},
			{"lado": 3, "u": 0.62, "tipo": "prateleira"},
			{"lado": 3, "u": 0.42, "tipo": "avisos"},
		],
		"tapetes": [Vector2i(4, 3), Vector2i(5, 3)],
		"npcs": [
			{"id": "ravena_casa_forno_morador", "nome": "Padeiro da rua",
				"cell": Vector2i(4, 2), "morador": "npc_padeiro",
				"dialogo": "ravena_casa_forno_morador"},
		],
	},
	"marcos_casa_muda": {
		"dentro": true,
		"bioma": "interior",
		"nome": "Casa de muda",
		"mapa": [
			"###..####",
			"#.......#",
			"##...#.##",
			"#.......#",
			"##.....##",
			"###...###",
			",,,,,,,,,",
		],
		"entrada": Vector2i(4, 5),
		"saida": Vector2i(4, 6),
		"moveis": {
			Vector2i(0, 0): "caixotes", Vector2i(1, 0): "armario",
			Vector2i(2, 0): "sacaria", Vector2i(5, 0): "tonel",
			Vector2i(6, 0): "arca", Vector2i(7, 0): "arca",
			Vector2i(8, 0): "sacaria", Vector2i(0, 1): "banco",
			Vector2i(8, 1): "caixotes", Vector2i(0, 2): "mesa",
			Vector2i(1, 2): "sacaria", Vector2i(5, 2): "mesa",
			Vector2i(7, 2): "arca", Vector2i(8, 2): "barril",
			Vector2i(0, 3): "tonel", Vector2i(8, 3): "barril",
			Vector2i(0, 4): "ervas", Vector2i(1, 4): "cesto",
			Vector2i(7, 4): "banco", Vector2i(8, 4): "sacaria",
			Vector2i(0, 5): "sacaria", Vector2i(1, 5): "tonel",
			Vector2i(2, 5): "arca", Vector2i(6, 5): "caixotes",
			Vector2i(7, 5): "sacaria", Vector2i(8, 5): "tonel",
		},
		"parede": [
			{"lado": 0, "u": 0.50, "tipo": "janela"},
			{"lado": 3, "u": 0.35, "tipo": "quadro"},
			{"lado": 1, "u": 0.30, "tipo": "prateleira"},
			{"lado": 3, "u": 0.42, "tipo": "avisos"},
		],
		"tapetes": [Vector2i(4, 2), Vector2i(4, 3)],
		"npcs": [
			{"id": "marcos_casa_muda_morador", "nome": "Tratadora",
				"cell": Vector2i(4, 2), "morador": "npc_moradora",
				"dialogo": "marcos_casa_muda_morador"},
		],
	},
	"kernvalt_casa_arreio": {
		"dentro": true,
		"bioma": "interior",
		"nome": "Casa de arreios",
		"mapa": [
			"###..####",
			"#.......#",
			"##...#.##",
			"#.......#",
			"##.....##",
			"###...###",
			",,,,,,,,,",
		],
		"entrada": Vector2i(4, 5),
		"saida": Vector2i(4, 6),
		"moveis": {
			Vector2i(0, 0): "caixotes", Vector2i(1, 0): "armario",
			Vector2i(2, 0): "sacaria", Vector2i(5, 0): "tonel",
			Vector2i(6, 0): "arca", Vector2i(7, 0): "arca",
			Vector2i(8, 0): "sacaria", Vector2i(0, 1): "banco",
			Vector2i(8, 1): "caixotes", Vector2i(0, 2): "mesa",
			Vector2i(1, 2): "sacaria", Vector2i(5, 2): "mesa",
			Vector2i(7, 2): "arca", Vector2i(8, 2): "barril",
			Vector2i(0, 3): "tonel", Vector2i(8, 3): "barril",
			Vector2i(0, 4): "tina", Vector2i(1, 4): "cesto",
			Vector2i(7, 4): "banco", Vector2i(8, 4): "sacaria",
			Vector2i(0, 5): "sacaria", Vector2i(1, 5): "tonel",
			Vector2i(2, 5): "arca", Vector2i(6, 5): "caixotes",
			Vector2i(7, 5): "sacaria", Vector2i(8, 5): "tonel",
		},
		"parede": [
			{"lado": 0, "u": 0.50, "tipo": "janela"},
			{"lado": 3, "u": 0.35, "tipo": "quadro"},
			{"lado": 1, "u": 0.30, "tipo": "prateleira"},
			{"lado": 3, "u": 0.42, "tipo": "avisos"},
		],
		"tapetes": [Vector2i(4, 2), Vector2i(4, 3)],
		"npcs": [
			{"id": "kernvalt_casa_arreio_morador", "nome": "Seleira",
				"cell": Vector2i(4, 2), "morador": "npc_costureira",
				"dialogo": "kernvalt_casa_arreio_morador"},
		],
	},
	"kernvalt_fortaleza_salao": {
		"dentro": true,
		"bioma": "salao",
		"nome": "Fortaleza Rubra",
		"mapa": [
			"##.#.###.##",
			"#.........#",
			"##....##.##",
			"#.........#",
			"##.......##",
			"##.......##",
			"###.....###",
			",,,,,,,,,,,",
		],
		"entrada": Vector2i(5, 6),
		"saida": Vector2i(5, 7),
		"portas": [{"cell": Vector2i(2, 2), "para": "kernvalt_fortaleza_guarda",
			"nome": "a sala da guarda"}],
		"moveis": {
			Vector2i(0, 0): "arca", Vector2i(1, 0): "armario",
			Vector2i(3, 0): "arca", Vector2i(5, 0): "trono",
			Vector2i(6, 0): "tonel", Vector2i(7, 0): "sacaria",
			Vector2i(9, 0): "arca", Vector2i(10, 0): "arca",
			Vector2i(0, 1): "barril", Vector2i(10, 1): "barril",
			Vector2i(0, 2): "sacaria", Vector2i(1, 2): "banco",
			Vector2i(6, 2): "mesa_comprida", Vector2i(7, 2): "banco",
			Vector2i(9, 2): "arca", Vector2i(10, 2): "barril",
			Vector2i(0, 3): "mesa_comprida", Vector2i(10, 3): "mesa_comprida",
			Vector2i(0, 4): "sino", Vector2i(1, 4): "tonel",
			Vector2i(9, 4): "caixotes", Vector2i(10, 4): "sacaria",
			Vector2i(0, 5): "banco", Vector2i(1, 5): "banco",
			Vector2i(9, 5): "arca", Vector2i(10, 5): "cesto",
			Vector2i(0, 6): "barril", Vector2i(1, 6): "cesto",
			Vector2i(2, 6): "tonel", Vector2i(8, 6): "arca",
			Vector2i(9, 6): "tonel", Vector2i(10, 6): "caixotes",
		},
		## Tudo no lado 0, que e a parede de FUNDO, e nao nas laterais.
		##
		## A primeira versao pos quatro tochas nos lados 1 e 3, e a captura
		## mostrou o salao sem tocha nenhuma: com onze casas de largura, a lente
		## enquadra o fundo e as duas paredes de lado saem do quadro. Peca de
		## parede lateral em sala larga e trabalho que nao aparece. Ficou uma de
		## cada lado, pela luz que elas jogam no canto.
		"parede": [
			{"lado": 0, "u": 0.23, "tipo": "janela"},
			{"lado": 0, "u": 0.77, "tipo": "janela"},
			{"lado": 0, "u": 0.36, "tipo": "tocha"},
			{"lado": 0, "u": 0.64, "tipo": "tocha"},
			{"lado": 0, "u": 0.24, "tipo": "estandarte"},
			{"lado": 0, "u": 0.76, "tipo": "estandarte"},
			{"lado": 1, "u": 0.50, "tipo": "tocha"},
			{"lado": 3, "u": 0.50, "tipo": "tocha"},
			{"lado": 1, "u": 0.42, "tipo": "avisos"},
		],
		"tapetes": [Vector2i(5, 2), Vector2i(5, 3), Vector2i(5, 4)],
		"npcs": [
			{"id": "kernvalt_fortaleza_dono", "nome": "Comandante rubra",
				"cell": Vector2i(3, 2), "morador": "npc_guarda",
				"dialogo": "kernvalt_fortaleza_dono"},
			{"id": "kernvalt_fortaleza_escriba", "nome": "Ferreiro da fortaleza",
				"cell": Vector2i(7, 3), "morador": "npc_ferreiro",
				"dialogo": "kernvalt_fortaleza_escriba"},
		],
	},
	"kernvalt_fortaleza_guarda": {
		"dentro": true,
		"bioma": "salao",
		"nome": "Fortaleza Rubra - guarda",
		"mapa": [
			"###..####",
			"#.......#",
			"##.....##",
			"#.......#",
			"###...#.#",
			"###...###",
			",,,,,,,,,",
		],
		"entrada": Vector2i(4, 5),
		"saida": Vector2i(4, 6),
		"moveis": {
			Vector2i(0, 0): "armario", Vector2i(1, 0): "caixotes",
			Vector2i(2, 0): "arca", Vector2i(5, 0): "sacaria",
			Vector2i(6, 0): "arca", Vector2i(7, 0): "tonel",
			Vector2i(8, 0): "arca", Vector2i(0, 1): "arca",
			Vector2i(8, 1): "barril", Vector2i(0, 2): "mesa_comprida",
			Vector2i(1, 2): "banco", Vector2i(7, 2): "caixotes",
			Vector2i(8, 2): "barril", Vector2i(0, 3): "sacaria",
			Vector2i(8, 3): "arca", Vector2i(0, 4): "banco",
			Vector2i(1, 4): "tonel", Vector2i(2, 4): "cama",
			Vector2i(6, 4): "cama", Vector2i(8, 4): "armas",
			Vector2i(0, 5): "barril", Vector2i(1, 5): "cesto",
			Vector2i(2, 5): "caixotes", Vector2i(6, 5): "sacaria",
			Vector2i(7, 5): "tonel", Vector2i(8, 5): "arca",
		},
		"parede": [
			{"lado": 0, "u": 0.50, "tipo": "janela"},
			{"lado": 1, "u": 0.35, "tipo": "tocha"},
			{"lado": 3, "u": 0.65, "tipo": "tocha"},
			{"lado": 3, "u": 0.30, "tipo": "estandarte"},
			{"lado": 1, "u": 0.42, "tipo": "avisos"},
		],
		"tapetes": [],
		"npcs": [
			{"id": "kernvalt_fortaleza_sentinela", "nome": "Recruta de guarda",
				"cell": Vector2i(4, 3), "morador": "npc_menino_mensageiro",
				"dialogo": "kernvalt_fortaleza_sentinela"},
		],
	},
	"corvan_casa_lampiao": {
		"dentro": true,
		"bioma": "interior",
		"nome": "Casa dos lampiões",
		"mapa": [
			"##.#.####",
			"#.......#",
			"##...#.##",
			"#.......#",
			"##.....##",
			"###...###",
			",,,,,,,,,",
		],
		"entrada": Vector2i(4, 5),
		"saida": Vector2i(4, 6),
		"moveis": {
			Vector2i(0, 0): "barril", Vector2i(1, 0): "caixotes",
			Vector2i(3, 0): "armario", Vector2i(5, 0): "arca",
			Vector2i(6, 0): "sacaria", Vector2i(7, 0): "tonel",
			Vector2i(8, 0): "barril", Vector2i(0, 1): "arca",
			Vector2i(8, 1): "barril", Vector2i(0, 2): "banco",
			Vector2i(1, 2): "mesa", Vector2i(5, 2): "mesa",
			Vector2i(7, 2): "arca", Vector2i(8, 2): "sacaria",
			Vector2i(0, 3): "sacaria", Vector2i(8, 3): "arca",
			Vector2i(0, 4): "forno", Vector2i(1, 4): "tonel",
			Vector2i(7, 4): "barril", Vector2i(8, 4): "vaso",
			Vector2i(0, 5): "cesto", Vector2i(1, 5): "caixotes",
			Vector2i(2, 5): "sacaria", Vector2i(6, 5): "tonel",
			Vector2i(7, 5): "arca", Vector2i(8, 5): "caixotes",
		},
		"parede": [
			{"lado": 0, "u": 0.28, "tipo": "janela"},
			{"lado": 1, "u": 0.36, "tipo": "roupas"},
			{"lado": 3, "u": 0.62, "tipo": "prateleira"},
			{"lado": 3, "u": 0.42, "tipo": "avisos"},
		],
		"tapetes": [Vector2i(4, 3), Vector2i(5, 3)],
		"npcs": [
			{"id": "corvan_casa_lampiao_morador", "nome": "Lampioneiro",
				"cell": Vector2i(4, 2), "morador": "npc_mineiro",
				"dialogo": "corvan_casa_lampiao_morador"},
		],
	},
	"pomar_alto_casa_estufa": {
		"dentro": true,
		"bioma": "interior",
		"nome": "Casa da estufa",
		"mapa": [
			"###..####",
			"#.......#",
			"###...###",
			"#.......#",
			"##......#",
			"###...###",
			",,,,,,,,,",
		],
		"entrada": Vector2i(4, 5),
		"saida": Vector2i(4, 6),
		"moveis": {
			Vector2i(0, 0): "caixotes", Vector2i(1, 0): "cama",
			Vector2i(2, 0): "sacaria", Vector2i(5, 0): "tonel",
			Vector2i(6, 0): "arca", Vector2i(7, 0): "cama",
			Vector2i(8, 0): "barril", Vector2i(0, 1): "banco",
			Vector2i(8, 1): "sacaria", Vector2i(0, 2): "armario",
			Vector2i(1, 2): "sacaria", Vector2i(2, 2): "arca",
			Vector2i(6, 2): "vaso", Vector2i(7, 2): "arca",
			Vector2i(8, 2): "ervas", Vector2i(0, 3): "tonel",
			Vector2i(8, 3): "barril", Vector2i(0, 4): "cesto",
			Vector2i(1, 4): "caixotes", Vector2i(8, 4): "sacaria",
			Vector2i(0, 5): "tonel", Vector2i(1, 5): "arca",
			Vector2i(2, 5): "banco", Vector2i(6, 5): "mesa",
			Vector2i(7, 5): "caixotes", Vector2i(8, 5): "sacaria",
		},
		"parede": [
			{"lado": 0, "u": 0.50, "tipo": "janela"},
			{"lado": 1, "u": 0.42, "tipo": "roupas"},
			{"lado": 3, "u": 0.58, "tipo": "quadro"},
			{"lado": 3, "u": 0.42, "tipo": "avisos"},
		],
		"tapetes": [],
		"npcs": [
			{"id": "pomar_alto_casa_estufa_morador", "nome": "Enxertadeira",
				"cell": Vector2i(4, 2), "morador": "npc_herborista",
				"dialogo": "pomar_alto_casa_estufa_morador"},
		],
	},
	"aguas_claras_casa_calha": {
		"dentro": true,
		"bioma": "interior",
		"nome": "Casa da calha",
		"mapa": [
			"###..####",
			"#.......#",
			"##...#.##",
			"#.......#",
			"##.....##",
			"###...###",
			",,,,,,,,,",
		],
		"entrada": Vector2i(4, 5),
		"saida": Vector2i(4, 6),
		"moveis": {
			Vector2i(0, 0): "caixotes", Vector2i(1, 0): "armario",
			Vector2i(2, 0): "sacaria", Vector2i(5, 0): "tonel",
			Vector2i(6, 0): "arca", Vector2i(7, 0): "arca",
			Vector2i(8, 0): "sacaria", Vector2i(0, 1): "banco",
			Vector2i(8, 1): "caixotes", Vector2i(0, 2): "mesa",
			Vector2i(1, 2): "sacaria", Vector2i(5, 2): "mesa",
			Vector2i(7, 2): "arca", Vector2i(8, 2): "barril",
			Vector2i(0, 3): "tonel", Vector2i(8, 3): "barril",
			Vector2i(0, 4): "poco", Vector2i(1, 4): "cesto",
			Vector2i(7, 4): "banco", Vector2i(8, 4): "sacaria",
			Vector2i(0, 5): "sacaria", Vector2i(1, 5): "tonel",
			Vector2i(2, 5): "arca", Vector2i(6, 5): "caixotes",
			Vector2i(7, 5): "sacaria", Vector2i(8, 5): "tonel",
		},
		"parede": [
			{"lado": 0, "u": 0.50, "tipo": "janela"},
			{"lado": 3, "u": 0.35, "tipo": "quadro"},
			{"lado": 1, "u": 0.30, "tipo": "prateleira"},
			{"lado": 3, "u": 0.42, "tipo": "avisos"},
		],
		"tapetes": [Vector2i(4, 2), Vector2i(4, 3)],
		"npcs": [
			{"id": "aguas_claras_casa_calha_morador", "nome": "Calheiro",
				"cell": Vector2i(4, 2), "morador": "npc_carpinteiro",
				"dialogo": "aguas_claras_casa_calha_morador"},
		],
	},
	"oasis_tamara_casa_tenda": {
		"dentro": true,
		"bioma": "interior",
		"nome": "Tenda de tecidos",
		"mapa": [
			"###..####",
			"#.......#",
			"###...###",
			"#.......#",
			"##......#",
			"###...###",
			",,,,,,,,,",
		],
		"entrada": Vector2i(4, 5),
		"saida": Vector2i(4, 6),
		"moveis": {
			Vector2i(0, 0): "tonel", Vector2i(1, 0): "cama",
			Vector2i(2, 0): "sacaria", Vector2i(5, 0): "caixotes",
			Vector2i(6, 0): "sacaria", Vector2i(7, 0): "cama",
			Vector2i(8, 0): "tonel", Vector2i(0, 1): "arca",
			Vector2i(8, 1): "sacaria", Vector2i(0, 2): "armario",
			Vector2i(1, 2): "sacaria", Vector2i(2, 2): "arca",
			Vector2i(6, 2): "vaso", Vector2i(7, 2): "barril",
			Vector2i(8, 2): "tear", Vector2i(0, 3): "cesto",
			Vector2i(8, 3): "tonel", Vector2i(0, 4): "arca",
			Vector2i(1, 4): "caixotes", Vector2i(8, 4): "sacaria",
			Vector2i(0, 5): "barril", Vector2i(1, 5): "arca",
			Vector2i(2, 5): "banco", Vector2i(6, 5): "mesa",
			Vector2i(7, 5): "tonel", Vector2i(8, 5): "sacaria",
		},
		"parede": [
			{"lado": 0, "u": 0.50, "tipo": "janela"},
			{"lado": 1, "u": 0.42, "tipo": "roupas"},
			{"lado": 3, "u": 0.58, "tipo": "quadro"},
			{"lado": 3, "u": 0.42, "tipo": "avisos"},
		],
		"tapetes": [],
		"npcs": [
			{"id": "oasis_tamara_casa_tenda_morador", "nome": "Tecelã do oásis",
				"cell": Vector2i(4, 2), "morador": "npc_oleira",
				"dialogo": "oasis_tamara_casa_tenda_morador"},
		],
	},
	"pedra_clara_casa_poco": {
		"dentro": true,
		"bioma": "interior",
		"nome": "Casa do poço",
		"mapa": [
			"###..####",
			"#.......#",
			"##...#.##",
			"#.......#",
			"##.....##",
			"###...###",
			",,,,,,,,,",
		],
		"entrada": Vector2i(4, 5),
		"saida": Vector2i(4, 6),
		"moveis": {
			Vector2i(0, 0): "caixotes", Vector2i(1, 0): "armario",
			Vector2i(2, 0): "sacaria", Vector2i(5, 0): "tonel",
			Vector2i(6, 0): "arca", Vector2i(7, 0): "arca",
			Vector2i(8, 0): "sacaria", Vector2i(0, 1): "banco",
			Vector2i(8, 1): "caixotes", Vector2i(0, 2): "mesa",
			Vector2i(1, 2): "sacaria", Vector2i(5, 2): "mesa",
			Vector2i(7, 2): "arca", Vector2i(8, 2): "barril",
			Vector2i(0, 3): "tonel", Vector2i(8, 3): "barril",
			Vector2i(0, 4): "poco", Vector2i(1, 4): "cesto",
			Vector2i(7, 4): "banco", Vector2i(8, 4): "sacaria",
			Vector2i(0, 5): "sacaria", Vector2i(1, 5): "tonel",
			Vector2i(2, 5): "arca", Vector2i(6, 5): "caixotes",
			Vector2i(7, 5): "sacaria", Vector2i(8, 5): "tonel",
		},
		"parede": [
			{"lado": 0, "u": 0.50, "tipo": "janela"},
			{"lado": 3, "u": 0.35, "tipo": "quadro"},
			{"lado": 1, "u": 0.30, "tipo": "prateleira"},
			{"lado": 3, "u": 0.42, "tipo": "avisos"},
		],
		"tapetes": [Vector2i(4, 2), Vector2i(4, 3)],
		"npcs": [
			{"id": "pedra_clara_casa_poco_morador", "nome": "Poceira",
				"cell": Vector2i(4, 2), "morador": "npc_ancia",
				"dialogo": "pedra_clara_casa_poco_morador"},
		],
	},
	"terracos_nascente_casa_banho": {
		"dentro": true,
		"bioma": "interior",
		"nome": "Casa de banho",
		"mapa": [
			"###..####",
			"#.......#",
			"###...###",
			"#.......#",
			"##......#",
			"###...###",
			",,,,,,,,,",
		],
		"entrada": Vector2i(4, 5),
		"saida": Vector2i(4, 6),
		"moveis": {
			Vector2i(0, 0): "caixotes", Vector2i(1, 0): "cama",
			Vector2i(2, 0): "sacaria", Vector2i(5, 0): "tonel",
			Vector2i(6, 0): "arca", Vector2i(7, 0): "cama",
			Vector2i(8, 0): "barril", Vector2i(0, 1): "banco",
			Vector2i(8, 1): "sacaria", Vector2i(0, 2): "armario",
			Vector2i(1, 2): "sacaria", Vector2i(2, 2): "arca",
			Vector2i(6, 2): "vaso", Vector2i(7, 2): "arca",
			Vector2i(8, 2): "tina", Vector2i(0, 3): "tonel",
			Vector2i(8, 3): "barril", Vector2i(0, 4): "cesto",
			Vector2i(1, 4): "caixotes", Vector2i(8, 4): "sacaria",
			Vector2i(0, 5): "tonel", Vector2i(1, 5): "arca",
			Vector2i(2, 5): "banco", Vector2i(6, 5): "mesa",
			Vector2i(7, 5): "caixotes", Vector2i(8, 5): "sacaria",
		},
		"parede": [
			{"lado": 0, "u": 0.50, "tipo": "janela"},
			{"lado": 1, "u": 0.42, "tipo": "roupas"},
			{"lado": 3, "u": 0.58, "tipo": "quadro"},
			{"lado": 3, "u": 0.42, "tipo": "avisos"},
		],
		"tapetes": [],
		"npcs": [
			{"id": "terracos_nascente_casa_banho_morador", "nome": "Banhista",
				"cell": Vector2i(4, 2), "morador": "npc_moradora",
				"dialogo": "terracos_nascente_casa_banho_morador"},
		],
	},
	"terracos_solar_salao": {
		"dentro": true,
		"bioma": "salao",
		"nome": "Solar da Nascente",
		"mapa": [
			"##.#.###.##",
			"#.........#",
			"##....##.##",
			"#.........#",
			"##.......##",
			"##.......##",
			"###.....###",
			",,,,,,,,,,,",
		],
		"entrada": Vector2i(5, 6),
		"saida": Vector2i(5, 7),
		"portas": [{"cell": Vector2i(2, 2), "para": "terracos_solar_guarda",
			"nome": "a sala da guarda"}],
		"moveis": {
			Vector2i(0, 0): "arca", Vector2i(1, 0): "armario",
			Vector2i(3, 0): "arca", Vector2i(5, 0): "trono",
			Vector2i(6, 0): "tonel", Vector2i(7, 0): "sacaria",
			Vector2i(9, 0): "arca", Vector2i(10, 0): "arca",
			Vector2i(0, 1): "barril", Vector2i(10, 1): "barril",
			Vector2i(0, 2): "sacaria", Vector2i(1, 2): "banco",
			Vector2i(6, 2): "mesa_comprida", Vector2i(7, 2): "banco",
			Vector2i(9, 2): "arca", Vector2i(10, 2): "barril",
			Vector2i(0, 3): "mesa_comprida", Vector2i(10, 3): "mesa_comprida",
			Vector2i(0, 4): "sino", Vector2i(1, 4): "tonel",
			Vector2i(9, 4): "caixotes", Vector2i(10, 4): "sacaria",
			Vector2i(0, 5): "banco", Vector2i(1, 5): "banco",
			Vector2i(9, 5): "arca", Vector2i(10, 5): "cesto",
			Vector2i(0, 6): "barril", Vector2i(1, 6): "cesto",
			Vector2i(2, 6): "tonel", Vector2i(8, 6): "arca",
			Vector2i(9, 6): "tonel", Vector2i(10, 6): "caixotes",
		},
		## Tudo no lado 0, que e a parede de FUNDO, e nao nas laterais.
		##
		## A primeira versao pos quatro tochas nos lados 1 e 3, e a captura
		## mostrou o salao sem tocha nenhuma: com onze casas de largura, a lente
		## enquadra o fundo e as duas paredes de lado saem do quadro. Peca de
		## parede lateral em sala larga e trabalho que nao aparece. Ficou uma de
		## cada lado, pela luz que elas jogam no canto.
		"parede": [
			{"lado": 0, "u": 0.23, "tipo": "janela"},
			{"lado": 0, "u": 0.77, "tipo": "janela"},
			{"lado": 0, "u": 0.36, "tipo": "tocha"},
			{"lado": 0, "u": 0.64, "tipo": "tocha"},
			{"lado": 0, "u": 0.24, "tipo": "estandarte"},
			{"lado": 0, "u": 0.76, "tipo": "estandarte"},
			{"lado": 1, "u": 0.50, "tipo": "tocha"},
			{"lado": 3, "u": 0.50, "tipo": "tocha"},
			{"lado": 1, "u": 0.42, "tipo": "avisos"},
		],
		"tapetes": [Vector2i(5, 2), Vector2i(5, 3), Vector2i(5, 4)],
		"npcs": [
			{"id": "terracos_solar_dono", "nome": "Senhora do solar",
				"cell": Vector2i(3, 2), "morador": "npc_ancia",
				"dialogo": "terracos_solar_dono"},
			{"id": "terracos_solar_escriba", "nome": "Copeiro do solar",
				"cell": Vector2i(7, 3), "morador": "npc_padeiro",
				"dialogo": "terracos_solar_escriba"},
		],
	},
	"terracos_solar_guarda": {
		"dentro": true,
		"bioma": "salao",
		"nome": "Solar da Nascente - guarda",
		"mapa": [
			"###..####",
			"#.......#",
			"##.....##",
			"#.......#",
			"###...#.#",
			"###...###",
			",,,,,,,,,",
		],
		"entrada": Vector2i(4, 5),
		"saida": Vector2i(4, 6),
		"moveis": {
			Vector2i(0, 0): "armario", Vector2i(1, 0): "caixotes",
			Vector2i(2, 0): "arca", Vector2i(5, 0): "sacaria",
			Vector2i(6, 0): "arca", Vector2i(7, 0): "tonel",
			Vector2i(8, 0): "arca", Vector2i(0, 1): "arca",
			Vector2i(8, 1): "barril", Vector2i(0, 2): "mesa_comprida",
			Vector2i(1, 2): "banco", Vector2i(7, 2): "caixotes",
			Vector2i(8, 2): "barril", Vector2i(0, 3): "sacaria",
			Vector2i(8, 3): "arca", Vector2i(0, 4): "banco",
			Vector2i(1, 4): "tonel", Vector2i(2, 4): "cama",
			Vector2i(6, 4): "cama", Vector2i(8, 4): "armas",
			Vector2i(0, 5): "barril", Vector2i(1, 5): "cesto",
			Vector2i(2, 5): "caixotes", Vector2i(6, 5): "sacaria",
			Vector2i(7, 5): "tonel", Vector2i(8, 5): "arca",
		},
		"parede": [
			{"lado": 0, "u": 0.50, "tipo": "janela"},
			{"lado": 1, "u": 0.35, "tipo": "tocha"},
			{"lado": 3, "u": 0.65, "tipo": "tocha"},
			{"lado": 3, "u": 0.30, "tipo": "estandarte"},
			{"lado": 1, "u": 0.42, "tipo": "avisos"},
		],
		"tapetes": [],
		"npcs": [
			{"id": "terracos_solar_sentinela", "nome": "Guarda do solar",
				"cell": Vector2i(4, 3), "morador": "npc_guarda",
				"dialogo": "terracos_solar_sentinela"},
		],
	},
	"porto_aurora_casa_lenha": {
		"dentro": true,
		"bioma": "interior",
		"nome": "Casa da lenha",
		"mapa": [
			"##.#.####",
			"#.......#",
			"##...#.##",
			"#.......#",
			"##.....##",
			"###...###",
			",,,,,,,,,",
		],
		"entrada": Vector2i(4, 5),
		"saida": Vector2i(4, 6),
		"moveis": {
			Vector2i(0, 0): "barril", Vector2i(1, 0): "caixotes",
			Vector2i(3, 0): "armario", Vector2i(5, 0): "arca",
			Vector2i(6, 0): "sacaria", Vector2i(7, 0): "tonel",
			Vector2i(8, 0): "barril", Vector2i(0, 1): "arca",
			Vector2i(8, 1): "barril", Vector2i(0, 2): "banco",
			Vector2i(1, 2): "mesa", Vector2i(5, 2): "mesa",
			Vector2i(7, 2): "arca", Vector2i(8, 2): "sacaria",
			Vector2i(0, 3): "sacaria", Vector2i(8, 3): "arca",
			Vector2i(0, 4): "forno", Vector2i(1, 4): "tonel",
			Vector2i(7, 4): "barril", Vector2i(8, 4): "vaso",
			Vector2i(0, 5): "cesto", Vector2i(1, 5): "caixotes",
			Vector2i(2, 5): "sacaria", Vector2i(6, 5): "tonel",
			Vector2i(7, 5): "arca", Vector2i(8, 5): "caixotes",
		},
		"parede": [
			{"lado": 0, "u": 0.28, "tipo": "janela"},
			{"lado": 1, "u": 0.36, "tipo": "roupas"},
			{"lado": 3, "u": 0.62, "tipo": "prateleira"},
			{"lado": 3, "u": 0.42, "tipo": "avisos"},
		],
		"tapetes": [Vector2i(4, 3), Vector2i(5, 3)],
		"npcs": [
			{"id": "porto_aurora_casa_lenha_morador", "nome": "Lenheira do porto",
				"cell": Vector2i(4, 2), "morador": "npc_moradora",
				"dialogo": "porto_aurora_casa_lenha_morador"},
		],
	},
	"pinho_branco_casa_resina": {
		"dentro": true,
		"bioma": "interior",
		"nome": "Casa da resina",
		"mapa": [
			"###..####",
			"#.......#",
			"##...#.##",
			"#.......#",
			"##.....##",
			"###...###",
			",,,,,,,,,",
		],
		"entrada": Vector2i(4, 5),
		"saida": Vector2i(4, 6),
		"moveis": {
			Vector2i(0, 0): "caixotes", Vector2i(1, 0): "armario",
			Vector2i(2, 0): "sacaria", Vector2i(5, 0): "tonel",
			Vector2i(6, 0): "arca", Vector2i(7, 0): "arca",
			Vector2i(8, 0): "sacaria", Vector2i(0, 1): "banco",
			Vector2i(8, 1): "caixotes", Vector2i(0, 2): "mesa",
			Vector2i(1, 2): "sacaria", Vector2i(5, 2): "alambique",
			Vector2i(7, 2): "arca", Vector2i(8, 2): "barril",
			Vector2i(0, 3): "tonel", Vector2i(8, 3): "barril",
			Vector2i(0, 4): "mesa", Vector2i(1, 4): "cesto",
			Vector2i(7, 4): "banco", Vector2i(8, 4): "sacaria",
			Vector2i(0, 5): "sacaria", Vector2i(1, 5): "tonel",
			Vector2i(2, 5): "arca", Vector2i(6, 5): "caixotes",
			Vector2i(7, 5): "sacaria", Vector2i(8, 5): "tonel",
		},
		"parede": [
			{"lado": 0, "u": 0.50, "tipo": "janela"},
			{"lado": 3, "u": 0.35, "tipo": "quadro"},
			{"lado": 1, "u": 0.30, "tipo": "prateleira"},
			{"lado": 3, "u": 0.42, "tipo": "avisos"},
		],
		"tapetes": [Vector2i(4, 2), Vector2i(4, 3)],
		"npcs": [
			{"id": "pinho_branco_casa_resina_morador", "nome": "Resineiro",
				"cell": Vector2i(4, 2), "morador": "npc_agricultor",
				"dialogo": "pinho_branco_casa_resina_morador"},
		],
	},
	"aguas_bruma_casa_sino": {
		"dentro": true,
		"bioma": "interior",
		"nome": "Casa do sino",
		"mapa": [
			"###..####",
			"#.......#",
			"##...#.##",
			"#.......#",
			"##.....##",
			"###...###",
			",,,,,,,,,",
		],
		"entrada": Vector2i(4, 5),
		"saida": Vector2i(4, 6),
		"moveis": {
			Vector2i(0, 0): "caixotes", Vector2i(1, 0): "armario",
			Vector2i(2, 0): "sacaria", Vector2i(5, 0): "tonel",
			Vector2i(6, 0): "arca", Vector2i(7, 0): "arca",
			Vector2i(8, 0): "sacaria", Vector2i(0, 1): "banco",
			Vector2i(8, 1): "caixotes", Vector2i(0, 2): "mesa",
			Vector2i(1, 2): "sacaria", Vector2i(5, 2): "mesa",
			Vector2i(7, 2): "arca", Vector2i(8, 2): "barril",
			Vector2i(0, 3): "tonel", Vector2i(8, 3): "barril",
			Vector2i(0, 4): "sino", Vector2i(1, 4): "cesto",
			Vector2i(7, 4): "banco", Vector2i(8, 4): "sacaria",
			Vector2i(0, 5): "sacaria", Vector2i(1, 5): "tonel",
			Vector2i(2, 5): "arca", Vector2i(6, 5): "caixotes",
			Vector2i(7, 5): "sacaria", Vector2i(8, 5): "tonel",
		},
		"parede": [
			{"lado": 0, "u": 0.50, "tipo": "janela"},
			{"lado": 3, "u": 0.35, "tipo": "quadro"},
			{"lado": 1, "u": 0.30, "tipo": "prateleira"},
			{"lado": 3, "u": 0.42, "tipo": "avisos"},
		],
		"tapetes": [Vector2i(4, 2), Vector2i(4, 3)],
		"npcs": [
			{"id": "aguas_bruma_casa_sino_morador", "nome": "Sineiro",
				"cell": Vector2i(4, 2), "morador": "npc_anciao",
				"dialogo": "aguas_bruma_casa_sino_morador"},
		],
	},
	"enxofre_baixo_casa_mascara": {
		"dentro": true,
		"bioma": "interior",
		"nome": "Casa das máscaras",
		"mapa": [
			"##.#.####",
			"#.......#",
			"##...#.##",
			"#.......#",
			"##.....##",
			"###...###",
			",,,,,,,,,",
		],
		"entrada": Vector2i(4, 5),
		"saida": Vector2i(4, 6),
		"moveis": {
			Vector2i(0, 0): "barril", Vector2i(1, 0): "caixotes",
			Vector2i(3, 0): "armario", Vector2i(5, 0): "arca",
			Vector2i(6, 0): "sacaria", Vector2i(7, 0): "tonel",
			Vector2i(8, 0): "barril", Vector2i(0, 1): "arca",
			Vector2i(8, 1): "barril", Vector2i(0, 2): "banco",
			Vector2i(1, 2): "mesa", Vector2i(5, 2): "mesa",
			Vector2i(7, 2): "arca", Vector2i(8, 2): "sacaria",
			Vector2i(0, 3): "sacaria", Vector2i(8, 3): "arca",
			Vector2i(0, 4): "tear", Vector2i(1, 4): "tonel",
			Vector2i(7, 4): "barril", Vector2i(8, 4): "vaso",
			Vector2i(0, 5): "cesto", Vector2i(1, 5): "caixotes",
			Vector2i(2, 5): "sacaria", Vector2i(6, 5): "tonel",
			Vector2i(7, 5): "arca", Vector2i(8, 5): "caixotes",
		},
		"parede": [
			{"lado": 0, "u": 0.28, "tipo": "janela"},
			{"lado": 1, "u": 0.36, "tipo": "roupas"},
			{"lado": 3, "u": 0.62, "tipo": "prateleira"},
			{"lado": 3, "u": 0.42, "tipo": "avisos"},
		],
		"tapetes": [Vector2i(4, 3), Vector2i(5, 3)],
		"npcs": [
			{"id": "enxofre_baixo_casa_mascara_morador", "nome": "Mascareira",
				"cell": Vector2i(4, 2), "morador": "npc_costureira",
				"dialogo": "enxofre_baixo_casa_mascara_morador"},
		],
	},
	"terracos_cinza_casa_peneira": {
		"dentro": true,
		"bioma": "interior",
		"nome": "Casa da peneira",
		"mapa": [
			"###..####",
			"#.......#",
			"##...#.##",
			"#.......#",
			"##.....##",
			"###...###",
			",,,,,,,,,",
		],
		"entrada": Vector2i(4, 5),
		"saida": Vector2i(4, 6),
		"moveis": {
			Vector2i(0, 0): "caixotes", Vector2i(1, 0): "armario",
			Vector2i(2, 0): "sacaria", Vector2i(5, 0): "tonel",
			Vector2i(6, 0): "arca", Vector2i(7, 0): "arca",
			Vector2i(8, 0): "sacaria", Vector2i(0, 1): "banco",
			Vector2i(8, 1): "caixotes", Vector2i(0, 2): "mesa",
			Vector2i(1, 2): "sacaria", Vector2i(5, 2): "mo",
			Vector2i(7, 2): "arca", Vector2i(8, 2): "barril",
			Vector2i(0, 3): "tonel", Vector2i(8, 3): "barril",
			Vector2i(0, 4): "mesa", Vector2i(1, 4): "cesto",
			Vector2i(7, 4): "banco", Vector2i(8, 4): "sacaria",
			Vector2i(0, 5): "sacaria", Vector2i(1, 5): "tonel",
			Vector2i(2, 5): "arca", Vector2i(6, 5): "caixotes",
			Vector2i(7, 5): "sacaria", Vector2i(8, 5): "tonel",
		},
		"parede": [
			{"lado": 0, "u": 0.50, "tipo": "janela"},
			{"lado": 3, "u": 0.35, "tipo": "quadro"},
			{"lado": 1, "u": 0.30, "tipo": "prateleira"},
			{"lado": 3, "u": 0.42, "tipo": "avisos"},
		],
		"tapetes": [Vector2i(4, 2), Vector2i(4, 3)],
		"npcs": [
			{"id": "terracos_cinza_casa_peneira_morador", "nome": "Peneireira",
				"cell": Vector2i(4, 2), "morador": "npc_oleira",
				"dialogo": "terracos_cinza_casa_peneira_morador"},
		],
	},
	"lago_de_vidro_casa_lapida": {
		"dentro": true,
		"bioma": "interior",
		"nome": "Casa do lapidário",
		"mapa": [
			"###..####",
			"#.......#",
			"###...###",
			"#.......#",
			"##......#",
			"###...###",
			",,,,,,,,,",
		],
		"entrada": Vector2i(4, 5),
		"saida": Vector2i(4, 6),
		"moveis": {
			Vector2i(0, 0): "caixotes", Vector2i(1, 0): "cama",
			Vector2i(2, 0): "sacaria", Vector2i(5, 0): "tonel",
			Vector2i(6, 0): "arca", Vector2i(7, 0): "cama",
			Vector2i(8, 0): "barril", Vector2i(0, 1): "banco",
			Vector2i(8, 1): "sacaria", Vector2i(0, 2): "armario",
			Vector2i(1, 2): "sacaria", Vector2i(2, 2): "arca",
			Vector2i(6, 2): "vaso", Vector2i(7, 2): "arca",
			Vector2i(8, 2): "bancada", Vector2i(0, 3): "tonel",
			Vector2i(8, 3): "barril", Vector2i(0, 4): "cesto",
			Vector2i(1, 4): "caixotes", Vector2i(8, 4): "sacaria",
			Vector2i(0, 5): "tonel", Vector2i(1, 5): "arca",
			Vector2i(2, 5): "banco", Vector2i(6, 5): "mesa",
			Vector2i(7, 5): "caixotes", Vector2i(8, 5): "sacaria",
		},
		"parede": [
			{"lado": 0, "u": 0.50, "tipo": "janela"},
			{"lado": 1, "u": 0.42, "tipo": "roupas"},
			{"lado": 3, "u": 0.58, "tipo": "quadro"},
			{"lado": 3, "u": 0.42, "tipo": "avisos"},
		],
		"tapetes": [],
		"npcs": [
			{"id": "lago_de_vidro_casa_lapida_morador", "nome": "Lapidário",
				"cell": Vector2i(4, 2), "morador": "npc_carpinteiro",
				"dialogo": "lago_de_vidro_casa_lapida_morador"},
		],
	},
	## Santuário das Raízes.
	##
	## Ruína aberta em volta da árvore: o mato tomou as fileiras de coluna, e o que
	## era pátio agora é clareira com pedra caída.
	"santuario_raizes": {
		"masmorra": true,
		"regiao": "santuario_raizes",
		"bioma": "gruta_verde",
		"nome": "Santuário das Raízes",
		"campo": "vaelthar",
		"mapa": [
			"                         ",
			"        ........o        ",
			" o....  .,.,,.,,.  ....o ",
			" .,.,.  ..,,.,,..  .,.,. ",
			" ..,,.  .,,.,,.,.  ..,,. ",
			" .....  .........  ..... ",
			"  ..       ...       ..  ",
			"  ..       ...       ..  ",
			"  .. ............... ..  ",
			"  ....., .,,.,,. ,.....  ",
			"  ....,,.,,.,,.,,.,....  ",
			"     .,. ,.,,.,, ,,.     ",
			" o.. ...............     ",
			" ...       ...           ",
			" .,.       ...           ",
			" .....................   ",
			"   .,.,,.,,.,,.,,.,,..   ",
			"   ...................   ",
			"           ...           ",
			"           ...           ",
			"            .            ",
		],
		"entrada": Vector2i(12, 19),
		"saida": Vector2i(12, 20),
		"objetos": {
			Vector2i(1, 2): "bau",
			Vector2i(23, 2): "bau",
			Vector2i(1, 12): "bau",
			Vector2i(16, 1): "bau",
		},
		"baus": [
			{"id": "santuario_raizes_bau1", "cell": Vector2i(1, 2), "moedas": 40},
			{"id": "santuario_raizes_bau2", "cell": Vector2i(23, 2), "item": "essencia_clara", "qtd": 1},
			{"id": "santuario_raizes_bau3", "cell": Vector2i(1, 12), "item": "provisao", "qtd": 3},
			{"id": "santuario_raizes_bau4", "cell": Vector2i(16, 1), "item": "pedra_brasa", "qtd": 1, "moedas": 80},
		],
		"bichos": [
			{"id": "raizes_mofo", "bicho": "Trombeta_Surda", "cell": Vector2i(4, 16),
				"grupo": ["Trombeta_Surda", "Coifa_Parda", "Orelha_de_Pau"],
				"modo": "ronda", "rota": [Vector2i(4, 16), Vector2i(7, 16)]},
			{"id": "raizes_larva", "bicho": "Coifa_Parda", "cell": Vector2i(20, 16),
				"grupo": ["Coifa_Parda", "Coifa_Parda", "Trombeta_Surda"],
				"modo": "ronda", "rota": [Vector2i(20, 16), Vector2i(17, 16)]},
			{"id": "raizes_mae", "bicho": "Mae_Esporo", "cell": Vector2i(12, 13),
				"grupo": ["Mae_Esporo", "Trombeta_Surda", "Coifa_Parda"],
				"modo": "parado"},
			{"id": "raizes_chapeu", "bicho": "Orelha_de_Pau", "cell": Vector2i(6, 10),
				"grupo": ["Orelha_de_Pau", "Coifa_Parda", "Coifa_Parda"],
				"modo": "ronda", "rota": [Vector2i(6, 10), Vector2i(18, 10)]},
			{"id": "raizes_sentinela", "bicho": "Guardiao_de_Pedra_Elite", "cell": Vector2i(21, 7),
				"grupo": ["Guardiao_de_Pedra_Elite", "Coifa_Parda", "Trombeta_Surda"],
				"modo": "parado"},
			{"id": "raizes_chefe", "bicho": "A_Mae_Esporo_Antiga", "cell": Vector2i(12, 2),
				"grupo": ["A_Mae_Esporo_Antiga", "Mae_Esporo", "Orelha_de_Pau", "Trombeta_Surda"],
				"modo": "parado", "chefe": true},

			## OS CHEFES QUE NAO ESTAVAM EM LUGAR NENHUM (cliente, 29/10/2026).
			##
			## Doze fichas de chefe e mini-chefe existiam prontas e o jogador
			## nao encontrava NENHUMA delas: a lista derivada do `Povoamento`
			## deixa chefe de fora de proposito, porque "chefe se coloca a mao",
			## e a mao nunca tinha colocado. A unica colocacao a mao do jogo e
			## esta aqui, a lista de bichos de masmorra — entao chefe sem
			## masmorra e chefe que ninguem ve.
			##
			## Os que seguem foram escolhidos pela FAIXA da regiao medida em
			## `tools/OndeCabeOChefe.gd`, e nenhum nivel foi mexido. Ver a nota
			## de cada um.
			##
			## QUATRO CHEFES DE FAIXA [12,15], todos dentro da faixa desta
			## regiao, sem isencao nenhuma: Colosso Elite (12), Alfa de Nevoa
			## (12), a corte das vespas (13) e o Wyrm Elite (14).
			{"id": "raizes_colosso", "bicho": "Colosso_Elite", "cell": Vector2i(19, 2),
				"grupo": ["Colosso_Elite", "Guardiao_de_Pedra_Elite"],
				"modo": "parado"},
			## A RAINHA E O REI NUM ENCONTRO SO, e nao em dois.
			##
			## Sao duas fichas de chefe e as duas ficam colocadas — a cobranca
			## conta quem aparece em QUALQUER `grupo`. Separa-los daria dois
			## encontros de vespa a dez passos um do outro, que le como engano
			## de copia; juntos, leem como a corte que o nome deles promete.
			{"id": "raizes_corte_vespa", "bicho": "Vhorn_o_Rei_Vespa", "cell": Vector2i(5, 3),
				"grupo": ["Vhorn_o_Rei_Vespa", "Vespa_Rainha", "Coifa_Parda"],
				"modo": "parado"},
			{"id": "raizes_wyrm", "bicho": "Wyrm_Elite", "cell": Vector2i(15, 4),
				"grupo": ["Wyrm_Elite", "Mae_Esporo"],
				"modo": "parado"},
			## GRAHL ENTRA NA MATILHA DELE, decisao da cliente em 03/11/2026, e e a
			## ultima ficha de chefe que estava sem lugar nenhum no jogo.
			##
			## Ele vem junto do `Alfa_de_Nevoa` comum porque a alcateia e dele — a
			## familia da ficha se chama "Alcateia de Grahl". Mesmo encontro e nao
			## um ao lado do outro, pela razao que a corte das vespas acima ja
			## registra: dois encontros a dez passos leem como engano de copia.
			##
			## O `bicho` CONTINUA sendo o Alfa comum, e isso e escolha e nao
			## descuido: `bicho` e quem anda pela masmorra e puxa a briga, e trocar
			## para o Grahl mudaria o boneco que o jogador ve rondando. A colocacao
			## nao depende disso — a cobranca conta quem aparece em QUALQUER
			## `grupo`, como a nota das vespas diz. Se a cliente quiser o Grahl
			## visivel na ronda, e uma linha.
			##
			## E O NIVEL DELE SUBIU DE 8 PARA 12, o que NAO e neutro: 12 esta
			## DENTRO da janela ativa da rampa (9 a 15), entao a ofensa foi de
			## 1,0000 para 1,0514 — **+5,1% em ataque E magia** (atk 76,0 -> 79,9;
			## mat 30,0 -> 31,5). Vida, defesa, mdf, agilidade e sorte ficam onde
			## estavam, porque o `level` nao as governa NO MOTOR.
			##
			## MAS NA SUITE O `level` E GABARITO, e isso quebrou cinco cobrancas em
			## 03/11: `Bestiario.gd` deriva dele `atk_ref`, `mat_ref`, `def_ref` e
			## `agi_ref`, e por elas a EXP, os golpes que o bicho aguenta e a regua
			## de agilidade. Subir o nivel SOBE A EXPECTATIVA contra a qual a ficha
			## e julgada, sem mexer na ficha — ela fica MAIS incoerente, nao menos.
			##
			## As cinco vermelhas NAO foram caladas de proposito: casar exp, vida e
			## agilidade com o nivel novo e reescrever a ficha, e isso e conteudo e
			## e decisao da cliente. Ver 4.2 do
			## `01-Planejamento/Falta-Para-o-Beta.md`.
			{"id": "raizes_alfa", "bicho": "Alfa_de_Nevoa", "cell": Vector2i(9, 4),
				"grupo": ["Grahl_o_Alfa_de_Nevoa", "Alfa_de_Nevoa", "Orelha_de_Pau"],
				"modo": "parado"},
		],
	},
	## Observatório das Marés Afogadas.
	##
	## As poças são o desenho: a água entrou e ficou, e o caminho seco é o que
	## sobrou entre elas.
	"observatorio_mares": {
		"masmorra": true,
		"regiao": "observatorio_mares",
		"bioma": "gruta_verde",
		"nome": "Observatório das Marés Afogadas",
		"campo": "mareviva",
		"mapa": [
			"                         ",
			"        o........        ",
			" o....  .,.,,.,,.  ....o ",
			" .,.,.  ..,,.,,..  .,.,. ",
			" ..,,.  .,,.,,.,.  ..,,. ",
			" .....  .........  ..... ",
			"  ..       ...       ..  ",
			"  ..       ...       ..  ",
			"  .. ............... ..  ",
			"  .....,~~,,.,,~~,.....  ",
			"  ....,,.,,.,,.,,.,....  ",
			"     .,.~~.,,.,~~,,.     ",
			"     ............... ..o ",
			"           ...       .,. ",
			"           ...       ... ",
			"   ..................... ",
			"   .,.,,.,,.,,.,,.,,..   ",
			"   ...................   ",
			"           ...           ",
			"           ...           ",
			"            .            ",
		],
		"entrada": Vector2i(12, 19),
		"saida": Vector2i(12, 20),
		"objetos": {
			Vector2i(23, 2): "bau",
			Vector2i(1, 2): "bau",
			Vector2i(23, 12): "bau",
			Vector2i(8, 1): "bau",
		},
		"baus": [
			{"id": "observatorio_mares_bau1", "cell": Vector2i(23, 2), "moedas": 50},
			{"id": "observatorio_mares_bau2", "cell": Vector2i(1, 2), "item": "provisao", "qtd": 3},
			{"id": "observatorio_mares_bau3", "cell": Vector2i(23, 12), "item": "essencia_clara", "qtd": 1},
			{"id": "observatorio_mares_bau4", "cell": Vector2i(8, 1), "item": "essencia_clara", "qtd": 1, "moedas": 90},
		],
		"bichos": [
			{"id": "mares_afogado", "bicho": "Fera_da_Mare_Elite", "cell": Vector2i(20, 16),
				"grupo": ["Fera_da_Mare_Elite"],
				"modo": "ronda", "rota": [Vector2i(20, 16), Vector2i(17, 16)]},
			{"id": "mares_peixe", "bicho": "Peixe_Lanterna", "cell": Vector2i(4, 16),
				"grupo": ["Peixe_Lanterna"],
				"modo": "ronda", "rota": [Vector2i(4, 16), Vector2i(7, 16)]},
			{"id": "mares_coral", "bicho": "Afogado_de_Coral", "cell": Vector2i(12, 13),
				"grupo": ["Afogado_de_Coral"],
				"modo": "parado"},
			{"id": "mares_eco", "bicho": "Eco_Coral", "cell": Vector2i(18, 10),
				"grupo": ["Eco_Coral"],
				"modo": "ronda", "rota": [Vector2i(18, 10), Vector2i(6, 10)]},
			{"id": "mares_timoneiro", "bicho": "Timoneiro_Afogado", "cell": Vector2i(3, 7),
				"grupo": ["Timoneiro_Afogado", "Fera_da_Mare_Elite", "Peixe_Lanterna"],
				"modo": "parado"},
			{"id": "mares_chefe", "bicho": "A_Coroa_Afogada", "cell": Vector2i(12, 2),
				"grupo": ["A_Coroa_Afogada", "Afogado_de_Coral", "Eco_Coral", "Fera_da_Mare_Elite"],
				"modo": "parado", "chefe": true},

			## OS CHEFES QUE NAO ESTAVAM EM LUGAR NENHUM (cliente, 29/10/2026).
			##
			## Doze fichas de chefe e mini-chefe existiam prontas e o jogador
			## nao encontrava NENHUMA delas: a lista derivada do `Povoamento`
			## deixa chefe de fora de proposito, porque "chefe se coloca a mao",
			## e a mao nunca tinha colocado. A unica colocacao a mao do jogo e
			## esta aqui, a lista de bichos de masmorra — entao chefe sem
			## masmorra e chefe que ninguem ve.
			##
			## Os que seguem foram escolhidos pela FAIXA da regiao medida em
			## `tools/OndeCabeOChefe.gd`, e nenhum nivel foi mexido. Ver a nota
			## de cada um.
			##
			## AQUI ENTRAM OS QUATRO NOMES DE MAR, e o lugar e o unico do jogo
			## que tem mar e masmorra ao mesmo tempo. Tres deles batem acima da
			## faixa [9,13] desta regiao, e isso NAO e colocacao fora de faixa:
			## a regua isenta chefe para cima de proposito, e esta masmorra ja
			## hospedava a Coroa Afogada (nivel 16) e o Timoneiro (15) por essa
			## mesma isencao, desde antes.
			##
			## O CLIENTE MANDOU BAIXAR O NIVEL DE DOIS DELES, e eu nao baixei —
			## com o motivo medido, para ele reverter numa palavra se quiser.
			## O pedido era fazer nome e lugar combinarem: "A Boca da Enseada" e
			## "Rompe-Cais" sao nomes de mar e as faixas que contem 14 e 16 sao
			## pomar, castelo e deserto. Trazer os dois para a masmorra do mar
			## resolve isso sem tocar em numero nenhum.
			##
			## E baixar o nivel NAO os deixaria mais fracos: a ficha do inimigo
			## e absoluta no `.tres`, e o `level` so muda o ROTULO e a
			## `ofensa_da_campanha`. O Rompe-Cais continuaria com 560 de vida e
			## 118 de ataque dizendo "nivel 12" — o numero que se le e o bicho
			## que se enfrenta viram duas afirmacoes diferentes, e so uma e
			## verificada. Medido ao lado: o Timoneiro Afogado, que ja mora
			## aqui, tem 520 de vida e 104 de ataque. Eles cabem como estao.
			{"id": "mares_contramestre", "bicho": "Kaelor_o_Contramestre", "cell": Vector2i(19, 2),
				"grupo": ["Kaelor_o_Contramestre", "Timoneiro_Afogado", "Afogado_de_Coral"],
				"modo": "parado"},
			{"id": "mares_enseada", "bicho": "A_Boca_da_Enseada", "cell": Vector2i(5, 3),
				"grupo": ["A_Boca_da_Enseada", "Peixe_Lanterna", "Eco_Coral"],
				"modo": "parado"},
			{"id": "mares_rompe_cais", "bicho": "Rompe_Cais", "cell": Vector2i(16, 4),
				"grupo": ["Rompe_Cais", "Timoneiro_Afogado"],
				"modo": "parado"},
			## A Ancestral e a forma velha da Fera da Mare Elite, que ja ronda
			## esta masmorra. Mesma criatura, idade diferente, mesmo lugar.
			{"id": "mares_mare_antiga", "bicho": "Fera_da_Mare_Ancestral", "cell": Vector2i(9, 4),
				"grupo": ["Fera_da_Mare_Ancestral", "Fera_da_Mare_Elite"],
				"modo": "parado"},
		],
	},
	## Necrópole das Areias Cantantes.
	##
	## Câmaras pequenas emendadas: o traçado é de gaveta, e é de propósito — quem
	## entra não vê o fim do corredor seguinte.
	"necropole_areias": {
		"masmorra": true,
		"regiao": "necropole_areias",
		"bioma": "gruta_areia",
		"nome": "Necrópole das Areias Cantantes",
		"campo": "cripta",
		"mapa": [
			"                         ",
			"       o.......          ",
			"       .,,.,,........... ",
			"       .,.,,.,.....,,.,. ",
			"       ..,,.,,.  .,,.,,. ",
			" o.... ........  .,.,,.. ",
			" .,.,.           ..,,.,. ",
			" ..,,.           .,,.,,. ",
			" .,,..   ....o   ......o ",
			" .....   .,,..     ..    ",
			"    ..   .....     ..    ",
			"    ..    ...      ..    ",
			"    ..    ...      ..    ",
			"    ..    ...      ..    ",
			"    .................    ",
			"    .,.,,.,,.,,.,,.,.    ",
			"    ..,, ,,.,,., .,,.    ",
			"    .................    ",
			"           ...           ",
			"           ...           ",
			"            .            ",
		],
		"entrada": Vector2i(12, 19),
		"saida": Vector2i(12, 20),
		"objetos": {
			Vector2i(1, 5): "bau",
			Vector2i(13, 8): "bau",
			Vector2i(23, 8): "bau",
			Vector2i(7, 1): "bau",
		},
		"baus": [
			{"id": "necropole_areias_bau1", "cell": Vector2i(1, 5), "moedas": 60},
			{"id": "necropole_areias_bau2", "cell": Vector2i(13, 8), "item": "pedra_brasa", "qtd": 1},
			{"id": "necropole_areias_bau3", "cell": Vector2i(23, 8), "item": "provisao", "qtd": 4},
			{"id": "necropole_areias_bau4", "cell": Vector2i(7, 1), "item": "essencia_clara", "qtd": 2, "moedas": 120},
		],
		"bichos": [
			{"id": "areias_ossada", "bicho": "Ossada_Lacrada", "cell": Vector2i(5, 15),
				"grupo": ["Ossada_Lacrada"],
				"modo": "ronda", "rota": [Vector2i(5, 15), Vector2i(7, 15)]},
			{"id": "areias_armada", "bicho": "Manto_de_Areia", "cell": Vector2i(20, 15),
				"grupo": ["Manto_de_Areia"],
				"modo": "ronda", "rota": [Vector2i(20, 15), Vector2i(17, 15)]},
			{"id": "areias_eco", "bicho": "Garganta_de_Duna", "cell": Vector2i(4, 11),
				"grupo": ["Garganta_de_Duna"],
				"modo": "parado"},
			{"id": "areias_coroada", "bicho": "Dorso_de_Gesso", "cell": Vector2i(18, 3),
				"grupo": ["Dorso_de_Gesso"],
				"modo": "ronda", "rota": [Vector2i(18, 3), Vector2i(22, 3), Vector2i(22, 7), Vector2i(18, 7)]},
			{"id": "areias_trapaceiro", "bicho": "Trapaceiro_Ancestral", "cell": Vector2i(11, 9),
				"grupo": ["Trapaceiro_Ancestral", "Ossada_Lacrada", "Serpe_de_Areia"],
				"modo": "parado"},
			{"id": "areias_chefe", "bicho": "Eco_Ancestral", "cell": Vector2i(10, 3),
				"grupo": ["Eco_Ancestral", "Dorso_de_Gesso", "Garganta_de_Duna", "Manto_de_Areia"],
				"modo": "parado", "chefe": true},

			## OS CHEFES QUE NAO ESTAVAM EM LUGAR NENHUM (cliente, 29/10/2026).
			##
			## Doze fichas de chefe e mini-chefe existiam prontas e o jogador
			## nao encontrava NENHUMA delas: a lista derivada do `Povoamento`
			## deixa chefe de fora de proposito, porque "chefe se coloca a mao",
			## e a mao nunca tinha colocado. A unica colocacao a mao do jogo e
			## esta aqui, a lista de bichos de masmorra — entao chefe sem
			## masmorra e chefe que ninguem ve.
			##
			## Os que seguem foram escolhidos pela FAIXA da regiao medida em
			## `tools/OndeCabeOChefe.gd`, e nenhum nivel foi mexido. Ver a nota
			## de cada um.
			##
			## O Cantor de Pedra (18) fecha a faixa [15,18] desta regiao, e o
			## nome dele e o lugar sao a mesma pedra.
			{"id": "areias_cantor", "bicho": "O_Cantor_de_Pedra", "cell": Vector2i(13, 1),
				"grupo": ["O_Cantor_de_Pedra", "Dorso_de_Gesso"],
				"modo": "parado"},
		],
	},
	## Forja sob a Geleira.
	##
	## Os dois patamares de pedra são as bancadas da forja, e o degrau entre eles é
	## o que se sobe andando.
	"forja_geleira": {
		"masmorra": true,
		"regiao": "forja_geleira",
		"bioma": "gruta_gelo",
		"nome": "Forja sob a Geleira",
		"campo": "mina",
		"mapa": [
			"                         ",
			"          .......o       ",
			" ..........,,.,,..       ",
			" .,.,,.....,.,,.,.       ",
			" ..,,.,.  ..,,.,,.       ",
			" .,,.,,.  ........ ....o ",
			" .,.,,..           .,.,. ",
			" ..,,.,.           ..,,. ",
			" o......   o....   .,,.. ",
			"    ..     ..,,.   ..... ",
			"    ..     .....   ..    ",
			"    ..      ...    ..    ",
			"    ..      ...    ..    ",
			"    ..      ...    ..    ",
			"    .................    ",
			"    .,.,,.,,.,,.,,.,.    ",
			"    ..,, ,,.,,., .,,.    ",
			"    .................    ",
			"           ...           ",
			"           ...           ",
			"            .            ",
		],
		"entrada": Vector2i(12, 19),
		"saida": Vector2i(12, 20),
		"objetos": {
			Vector2i(23, 5): "bau",
			Vector2i(11, 8): "bau",
			Vector2i(1, 8): "bau",
			Vector2i(17, 1): "bau",
		},
		"baus": [
			{"id": "forja_geleira_bau1", "cell": Vector2i(23, 5), "moedas": 70},
			{"id": "forja_geleira_bau2", "cell": Vector2i(11, 8), "item": "essencia_clara", "qtd": 1},
			{"id": "forja_geleira_bau3", "cell": Vector2i(1, 8), "item": "provisao", "qtd": 4},
			{"id": "forja_geleira_bau4", "cell": Vector2i(17, 1), "item": "pedra_brasa", "qtd": 2, "moedas": 140},
		],
		"bichos": [
			{"id": "forja_geleiforme", "bicho": "Geleiforme_Nutriz", "cell": Vector2i(19, 15),
				"grupo": ["Geleiforme_Nutriz"],
				"modo": "ronda", "rota": [Vector2i(19, 15), Vector2i(17, 15)]},
			{"id": "forja_espirito", "bicho": "Boca_de_Fornalha", "cell": Vector2i(4, 15),
				"grupo": ["Boca_de_Fornalha"],
				"modo": "ronda", "rota": [Vector2i(4, 15), Vector2i(7, 15)]},
			{"id": "forja_guardiao", "bicho": "Bigorna_Cega", "cell": Vector2i(20, 11),
				"grupo": ["Bigorna_Cega"],
				"modo": "parado"},
			{"id": "forja_telurico", "bicho": "Borralho_Andante", "cell": Vector2i(6, 3),
				"grupo": ["Borralho_Andante"],
				"modo": "ronda", "rota": [Vector2i(6, 3), Vector2i(2, 3), Vector2i(2, 7), Vector2i(6, 7)]},
			{"id": "forja_geleiforme_velho", "bicho": "Geleiforme_Ancestral", "cell": Vector2i(13, 9),
				"grupo": ["Geleiforme_Ancestral", "Boca_de_Fornalha", "Geleiforme_Nutriz"],
				"modo": "parado"},
			{"id": "forja_chefe", "bicho": "Guardiao_de_Pedra_Ancestral", "cell": Vector2i(14, 3),
				"grupo": ["Guardiao_de_Pedra_Ancestral", "Bigorna_Cega", "Boca_de_Fornalha", "Borralho_Andante"],
				"modo": "parado", "chefe": true},

			## OS CHEFES QUE NAO ESTAVAM EM LUGAR NENHUM (cliente, 29/10/2026).
			##
			## Doze fichas de chefe e mini-chefe existiam prontas e o jogador
			## nao encontrava NENHUMA delas: a lista derivada do `Povoamento`
			## deixa chefe de fora de proposito, porque "chefe se coloca a mao",
			## e a mao nunca tinha colocado. A unica colocacao a mao do jogo e
			## esta aqui, a lista de bichos de masmorra — entao chefe sem
			## masmorra e chefe que ninguem ve.
			##
			## Os que seguem foram escolhidos pela FAIXA da regiao medida em
			## `tools/OndeCabeOChefe.gd`, e nenhum nivel foi mexido. Ver a nota
			## de cada um.
			##
			## YSBRA, A WYRM BRANCA (22) numa geleira, dentro da faixa [22,24].
			## Ela e mais forte que o chefe desta masmorra (1150 de vida contra
			## o Guardiao Ancestral), e isso e de proposito: e encontro
			## OPCIONAL, parado num canto, para quem quiser procurar.
			{"id": "geleira_ysbra", "bicho": "Ysbra_a_Wyrm_Branca", "cell": Vector2i(10, 3),
				"grupo": ["Ysbra_a_Wyrm_Branca", "Geleiforme_Nutriz", "Bigorna_Cega"],
				"modo": "parado"},
		],
	},
	## Cidadela do Coração de Cinza.
	##
	## A fileira de pedra no meio parte a cidadela em duas, e se passa pelos dois
	## cantos — nunca pelo centro.
	"cidadela_cinza": {
		"masmorra": true,
		"regiao": "cidadela_cinza",
		## Paleta de CASTELO, e nao de caldeira: a regiao e descrita como
		## "quarteis, prisao e sala de comando atras do portao negro". Caldeira
		## e a paleta do vulcao aberto, e punha a cidadela como cratera.
		"bioma": "gruta_rubra",
		"nome": "Cidadela do Coração de Cinza",
		## O campo e o que o `MundoMapa` diz que acontece ali, e nao o que o nome
		## sugere. Escrevi "caldeira" de cabeca e o teste pegou: a regiao tem
		## "covil". Encontro que abre um campo de outra regiao seria uma masmorra
		## que teleporta.
		"campo": "covil",
		"mapa": [
			"                         ",
			"        ........o        ",
			" o....  .,.,,.,,.  ....o ",
			" .,.,.  ..,,.,,..  .,.,. ",
			" ..,,.  .,,.,,.,.  ..,,. ",
			" .....  .........  ..... ",
			"  ..       ...       ..  ",
			"  ..       ...       ..  ",
			"  .. ............... ..  ",
			"  ....., .,,.,,. ,.....  ",
			"  ....,,.,,.,,.,,.,....  ",
			"     .,. ,.,,.,, ,,.     ",
			" o.. ...............     ",
			" ...       ...           ",
			" .,.       ...           ",
			" .....................   ",
			"   .,.,,.,,.,,.,,.,,..   ",
			"   ...................   ",
			"           ...           ",
			"           ...           ",
			"            .            ",
		],
		"entrada": Vector2i(12, 19),
		"saida": Vector2i(12, 20),
		"objetos": {
			Vector2i(1, 2): "bau",
			Vector2i(23, 2): "bau",
			Vector2i(1, 12): "bau",
			Vector2i(16, 1): "bau",
		},
		"baus": [
			{"id": "cidadela_cinza_bau1", "cell": Vector2i(1, 2), "moedas": 80},
			{"id": "cidadela_cinza_bau2", "cell": Vector2i(23, 2), "item": "pedra_brasa", "qtd": 2},
			{"id": "cidadela_cinza_bau3", "cell": Vector2i(1, 12), "item": "provisao", "qtd": 5},
			{"id": "cidadela_cinza_bau4", "cell": Vector2i(16, 1), "item": "essencia_clara", "qtd": 2, "moedas": 160},
		],
		"bichos": [
			{"id": "cinza_igneo", "bicho": "Boca_de_Fornalha", "cell": Vector2i(4, 16),
				"grupo": ["Boca_de_Fornalha"],
				"modo": "ronda", "rota": [Vector2i(4, 16), Vector2i(7, 16)]},
			{"id": "cinza_wyrm", "bicho": "Borralho_Andante", "cell": Vector2i(20, 16),
				"grupo": ["Borralho_Andante"],
				"modo": "ronda", "rota": [Vector2i(20, 16), Vector2i(17, 16)]},
			{"id": "cinza_colosso", "bicho": "Colosso_Comum", "cell": Vector2i(12, 13),
				"grupo": ["Colosso_Comum"],
				"modo": "parado"},
			{"id": "cinza_eco", "bicho": "Fagulha_Tecida", "cell": Vector2i(6, 10),
				"grupo": ["Fagulha_Tecida"],
				"modo": "ronda", "rota": [Vector2i(6, 10), Vector2i(18, 10)]},
			{"id": "cinza_wyrm_velho", "bicho": "Wyrm_Ancestral", "cell": Vector2i(21, 7),
				"grupo": ["Wyrm_Ancestral", "Boca_de_Fornalha", "Fagulha_Tecida"],
				"modo": "parado"},
			{"id": "cinza_chefe", "bicho": "Colosso_Ancestral", "cell": Vector2i(12, 2),
				"grupo": ["Colosso_Ancestral", "Colosso_Comum", "Boca_de_Fornalha", "Borralho_Andante"],
				"modo": "parado", "chefe": true},
		],
	},
}

## O bioma padrao de um povoado sem `bioma` declarado.
##
## E "vila" e nao o padrao do construtor porque o padrao do construtor e RUINA,
## e ruina num lugar onde mora gente foi exatamente o defeito que a captura
## pegou: as casas da praca sairam como colunas quebradas. Um povoado novo
## escrito sem pensar no assunto tem de sair errado para o lado de "casa de
## vila", nunca para o lado de "escombro".
const BIOMA_PADRAO := "vila"


## Qual paleta de cenario este povoado monta. Ver `TerrainBuilder.BIOMAS`.
static func bioma(id: String) -> String:
	return String(obter(id).get("bioma", BIOMA_PADRAO))


## Quantos moradores cada porte comporta. Confere com o `porte` do `MundoMapa`.
const ELENCO_POR_PORTE := {"posto": 3, "vila": 4, "cidade": 5}


static func existe(id: String) -> bool:
	return VILAS.has(id)


static func obter(id: String) -> Dictionary:
	return VILAS.get(id, {})


## Os POVOADOS, na ordem em que a campanha os encontra.
##
## Masmorra tambem nao entra, pelo mesmo motivo que interior nao entra: ela nao
## tem porte, nao tem elenco e nao tem loja, e quem tratasse as duas na mesma
## lista cobraria de uma caverna que ela tenha quatro moradores e um lojista.
##
## Interior nao entra. Um interior nao tem regiao no mapa-mundi, nao tem porte e
## nao e um destino de viagem — quem trata os dois na mesma lista acaba cobrando
## de uma sala de sete por cinco que ela tenha tres moradores e uma vaga no mapa.
static func ordem() -> Array[String]:
	var saida: Array[String] = []
	for id: String in VILAS:
		if not bool(VILAS[id].get("dentro", false)) \
				and not bool(VILAS[id].get("masmorra", false)):
			saida.append(String(id))
	return saida


## Os interiores, na mesma ordem da tabela.
static func interiores() -> Array[String]:
	var saida: Array[String] = []
	for id: String in VILAS:
		if bool(VILAS[id].get("dentro", false)):
			saida.append(String(id))
	return saida


## As masmorras, na ordem da tabela. Uma masmorra e um lugar de ANDAR, como um
## povoado: mesmo mapa ASCII, mesma cena, mesma caminhada. O que ela tem de
## diferente e quem mora nela — bicho em vez de gente (ver `bichos`) — e que
## tocar num bicho comeca a batalha.
static func masmorras() -> Array[String]:
	var saida: Array[String] = []
	for id: String in VILAS:
		if bool(VILAS[id].get("masmorra", false)):
			saida.append(String(id))
	return saida


static func e_masmorra(id: String) -> bool:
	return bool(obter(id).get("masmorra", false))


## Os bichos a vista nesta masmorra. Vazio em qualquer outro lugar — e e por
## isso que a cena nao precisa saber onde esta: ela pergunta e recebe nada.
static func bichos(id: String) -> Array:
	return obter(id).get("bichos", [])


## Os baus da masmorra: `{id, cell, item?, qtd?, moedas?}`. A celula e um `o`
## do mapa (bloqueia, como movel) com `"bau"` em `objetos`.
static func baus(id: String) -> Array:
	return obter(id).get("baus", [])


static func bau_em(id: String, c: Vector2i) -> Dictionary:
	for b: Dictionary in baus(id):
		if Vector2i(b["cell"]) == c:
			return b
	return {}


## O campo de batalha que um encontro aqui abre (id de `TerrainMaps`).
static func campo_de(id: String) -> String:
	return String(obter(id).get("campo", ""))


## O bicho deste id, ou dicionario vazio. Mesma forma de `npc_por_id`.
static func bicho_por_id(id: String, quem: String) -> Dictionary:
	for b: Dictionary in bichos(id):
		if String(b["id"]) == quem:
			return b
	return {}


## O bicho que esta nesta casa, ou dicionario vazio. Mesma forma de `npc_em`.
static func bicho_em(id: String, c: Vector2i) -> Dictionary:
	for b: Dictionary in bichos(id):
		if Vector2i(b["cell"]) == c:
			return b
	return {}


## Se este id e uma sala, e nao um povoado. Muda duas coisas em `VilaCena`: a
## saida devolve a rua em vez do mapa-mundi, e o nome no alto vem daqui em vez
## de vir do `MundoMapa`, que nao conhece interior nenhum.
static func e_dentro(id: String) -> bool:
	return bool(obter(id).get("dentro", false))


## O nome escrito deste lugar. Povoado nao guarda nome — quem tem o nome dele e
## o `MundoMapa`, e e la que ele fica, porque o nome aparece na lista de viagem
## antes de o lugar existir. Sala guarda, porque nenhum mapa a conhece.
static func nome(id: String) -> String:
	return String(obter(id).get("nome", ""))


## A mobilia de rua deste povoado: `Vector2i -> tipo`. Vazio para uma sala.
static func objetos(id: String) -> Dictionary:
	return obter(id).get("objetos", {})


## O recheio de uma sala: que movel fica em cada celula bloqueada, o que ha nas
## paredes e onde ha tapete. Vazio para um povoado, que nao tem nada disso.
static func moveis(id: String) -> Dictionary:
	return obter(id).get("moveis", {})


static func deco_parede(id: String) -> Array:
	return obter(id).get("parede", [])


static func tapetes(id: String) -> Array:
	return obter(id).get("tapetes", [])


## A porta que ha nesta casa, ou dicionario vazio. Mesma forma de `npc_em`, e
## pelo mesmo motivo: quem anda pergunta "o que ha aqui?" uma vez por passo.
static func porta_em(id: String, c: Vector2i) -> Dictionary:
	for p: Dictionary in obter(id).get("portas", []):
		if Vector2i(p["cell"]) == c:
			return p
	return {}


## A grade pronta desta vila. Devolve `null` para id que não existe, porque
## montar uma grade vazia esconderia o erro atrás de uma vila sem chão.
static func grade(id: String) -> BattleGrid:
	if not existe(id):
		return null
	var g := BattleGrid.new()
	g.carregar(VILAS[id]["mapa"])
	return g


## O NPC de um id, ou dicionario vazio.
static func npc_por_id(id: String, quem: String) -> Dictionary:
	for n: Dictionary in obter(id).get("npcs", []):
		if String(n["id"]) == quem:
			return n
	return {}


## O NPC que está nesta casa, ou dicionário vazio.
static func npc_em(id: String, c: Vector2i) -> Dictionary:
	for n: Dictionary in obter(id).get("npcs", []):
		if Vector2i(n["cell"]) == c:
			return n
	return {}
