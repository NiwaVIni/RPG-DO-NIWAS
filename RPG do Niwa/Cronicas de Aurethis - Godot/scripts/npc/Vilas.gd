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
			"HH...,,,,,...HH",
			"HH...,,,,,...HH",
			"...............",
			"...............",
			"...............",
			"...............",
			"..##.......##..",
			"...............",
			"...............",
			"~~~~~.....~~~~~",
			",,,,,,,.,,,,,,,",
		],
		"entrada": Vector2i(7, 9),
		"saida": Vector2i(7, 10),
		"portas": [{"cell": Vector2i(2, 7), "para": "selane_armazem",
			"nome": "o armazém"}],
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
			"#,,,,,,,,,,,,,#",
			"#o...........o#",
			"#,...........,,",
			"#,...........,,",
			",,...........,#",
			"#,...........o#",
			"#,...........,#",
			"#o...........,#",
			"#,...........,#",
			"#,,,,,,,,,,,,o#",
			",,,,,,,.,,,,,,,",
		],
		"entrada": Vector2i(7, 9),
		"saida": Vector2i(7, 10),
		"portas": [{"cell": Vector2i(1, 2), "para": "ravena_taberna",
			"nome": "a taberna"}],
		## A mobilia da rua. Sao cinco pecas em onze por oito, e e pouco de
		## proposito: rua entulhada e rua por onde nao se anda, e o calcamento
		## vazio entre elas e o que da tamanho a cidade.
		"objetos": {
			Vector2i(1, 1): "poste", Vector2i(13, 1): "placa",
			Vector2i(1, 7): "banco", Vector2i(13, 5): "floreira",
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
			",,,#,,,,,#,,,",
			",,,,,,,,,,,,,",
			",,,,,,,,,,,,,",
			",...........,",
			",...........,",
			",...........,",
			",,,,,,,,,,,,,",
			",,,,,,,,,,,,,",
			"#,,,,,,,,,,,#",
			",,,,,,.,,,,,,",
		],
		"entrada": Vector2i(6, 8),
		"saida": Vector2i(6, 9),
		"portas": [{"cell": Vector2i(3, 1), "para": "marcos_abrigo",
			"nome": "o abrigo"}],
		"npcs": [
			{"id": "marcos_cartografo", "nome": "Cartógrafo",
				"cell": Vector2i(3, 3), "morador": "npc_agricultor",
				"dialogo": "marcos_cartografo"},
			{"id": "marcos_carroceira", "nome": "Carroceira",
				"cell": Vector2i(9, 4), "morador": "npc_herborista",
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
			"1,,,,,,,,,,,1",
			"1,,,,,,,,,,,1",
			"1,,,..#..,,,1",
			"1,,,.....,,,1",
			"1,,,.....,,,1",
			"1,,,,,,,,,,,1",
			"1,,,,,,,,,,,1",
			"11,,,,,,,,,11",
			",,,,,,.,,,,,,",
		],
		"entrada": Vector2i(6, 8),
		"saida": Vector2i(6, 9),
		"portas": [{"cell": Vector2i(6, 4), "para": "kernvalt_corpo",
			"nome": "o corpo da guarda"}],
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
			"HHHH...HHHH,,,,",
			",,,,....,,,,,,,",
			",,,,....,,,,,,,",
			",,........,,,,,",
			",,........,,,,,",
			",x........x,,,,",
			",,........,,,,,",
			",,........,,,,,",
			",,,,,,,,,,,,,,,",
			"#,,,,,,,,,,,,,#",
			",,,,,,,.,,,,,,,",
		],
		"entrada": Vector2i(7, 9),
		"saida": Vector2i(7, 10),
		"portas": [{"cell": Vector2i(7, 1), "para": "corvan_casa",
			"nome": "a casa do capataz"}],
		"npcs": [
			{"id": "corvan_capataz", "nome": "Capataz",
				"cell": Vector2i(4, 3), "morador": "npc_mineiro",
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
			",#,,,,,,,,,,,#,",
			",,,,,.....,,,,,",
			",,,,,.....,,,,,",
			",o,,.......,,o,",
			",,,,.......,,,,",
			"#,,,.......,,,#",
			",,,,.......,,,,",
			",,,,.......,,,,",
			",o,,,,,.,,,,,o,",
			",,,,,,,.,,,,,,,",
			",,,,,,,.,,,,,,,",
		],
		"entrada": Vector2i(7, 9),
		"saida": Vector2i(7, 10),
		"portas": [{"cell": Vector2i(1, 1), "para": "pomar_alto_celeiro",
			"nome": "o celeiro"}],
		"objetos": {
			Vector2i(1, 3): "floreira", Vector2i(13, 3): "floreira", Vector2i(1, 8): "banco", Vector2i(13, 8): "poste",
		},
		"npcs": [
			{"id": "pomar_alto_1", "nome": "Colhedor",
				"cell": Vector2i(5, 3), "morador": "npc_agricultor",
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
			"#,,,,,,,,,,,,,#",
			",,,..,,,,,..,,,",
			",,,..,,,,,..,,,",
			"~~~~~.....~~~~~",
			",,,,,.....,,,,,",
			",,,,,.....,,,,,",
			",##,.......,##,",
			",,,o.......o,,,",
			",,,,.......,,,,",
			",,,,,,,.,,,,,,,",
			",,,,,,,.,,,,,,,",
		],
		"entrada": Vector2i(7, 9),
		"saida": Vector2i(7, 10),
		"portas": [{"cell": Vector2i(1, 7), "para": "aguas_claras_moinho",
			"nome": "o moinho"}],
		"objetos": {
			Vector2i(3, 7): "poste", Vector2i(11, 7): "placa",
		},
		"npcs": [
			{"id": "aguas_claras_1", "nome": "Moleiro",
				"cell": Vector2i(4, 1), "morador": "npc_ferreiro",
				"dialogo": "aguas_claras_1"},
			{"id": "aguas_claras_2", "nome": "Pescador do rio",
				"cell": Vector2i(10, 1), "morador": "npc_pescador",
				"dialogo": "aguas_claras_2"},
			{"id": "aguas_claras_3", "nome": "Dona da hospedaria",
				"cell": Vector2i(7, 6), "morador": "npc_estalajadeira",
				"dialogo": "aguas_claras_3"},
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
			"#,,,,,,,,,,,,,#",
			",,...........,,",
			",,...........,,",
			",.,,~~~~~~~,,.,",
			",.,,~~~~~~~,,.,",
			",o...........o,",
			",,...........,,",
			"#.............#",
			"#.............#",
			",,,,,,,.,,,,,,,",
			",,,,,,,.,,,,,,,",
		],
		"entrada": Vector2i(7, 9),
		"saida": Vector2i(7, 10),
		"portas": [{"cell": Vector2i(0, 1), "para": "oasis_tamara_estalagem",
			"nome": "a estalagem"}],
		"objetos": {
			Vector2i(1, 5): "banco", Vector2i(13, 5): "floreira",
		},
		"npcs": [
			{"id": "oasis_tamara_1", "nome": "Dona do poço",
				"cell": Vector2i(7, 1), "morador": "npc_estalajadeira",
				"dialogo": "oasis_tamara_1"},
			{"id": "oasis_tamara_2", "nome": "Guia mirim",
				"cell": Vector2i(2, 4), "morador": "npc_menina_viajante",
				"dialogo": "oasis_tamara_2"},
			{"id": "oasis_tamara_3", "nome": "Mercador de água",
				"cell": Vector2i(11, 7), "morador": "npc_mercador",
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
			"1,,,,,,,,,,,1",
			"1,,,,,,,,,,,1",
			",,.........,,",
			",,.........,,",
			",o.........o,",
			",,.........,,",
			",,.........,,",
			"#,,,,,,,,,,,#",
			",,,,,,.,,,,,,",
		],
		"entrada": Vector2i(6, 8),
		"saida": Vector2i(6, 9),
		"portas": [{"cell": Vector2i(6, 1), "para": "pedra_clara_oficina",
			"nome": "a oficina"}],
		"objetos": {
			Vector2i(1, 5): "marco", Vector2i(11, 5): "placa",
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
			"mmmm~~~.~~~mmmm",
			",,,,,.....,,,,,",
			",,,,,.....,,,,,",
			",o,,.......,,o,",
			",,,,.......,,,,",
			"#,,,.......,,,#",
			"#,,,.......,,,#",
			",,,,,,,.,,,,,,,",
			",,,,,,,.,,,,,,,",
		],
		"entrada": Vector2i(7, 9),
		"saida": Vector2i(7, 10),
		"portas": [{"cell": Vector2i(1, 1), "para": "terracos_nascente_casa",
			"nome": "a casa das comportas"}],
		"objetos": {
			Vector2i(1, 5): "floreira", Vector2i(13, 5): "marco",
		},
		"npcs": [
			{"id": "terracos_nascente_1", "nome": "Hortelão",
				"cell": Vector2i(4, 1), "morador": "npc_agricultor",
				"dialogo": "terracos_nascente_1"},
			{"id": "terracos_nascente_2", "nome": "Anciã dos canais",
				"cell": Vector2i(10, 3), "morador": "npc_ancia",
				"dialogo": "terracos_nascente_2"},
			{"id": "terracos_nascente_3", "nome": "Menino do canal",
				"cell": Vector2i(4, 5), "morador": "npc_menino_aldeia",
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
			"#,,,,##,,,,##,,",
			",,,,,,,,,,,,,,,",
			",,,,,,,,,,,,,,,",
			",o...........o,",
			",,...........,,",
			",,...........,,",
			",,...........,,",
			"~~~~~.....~~~~~",
			"~~~~~.....~~~~~",
			"~~~~~,,.,,~~~~~",
			",,,,,,,.,,,,,,,",
		],
		"entrada": Vector2i(7, 9),
		"saida": Vector2i(7, 10),
		"portas": [{"cell": Vector2i(5, 1), "para": "porto_aurora_defumadouro",
			"nome": "o defumadouro"}],
		"objetos": {
			Vector2i(1, 3): "poste", Vector2i(13, 3): "marco",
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
			"#,,,,,,,,,,,#",
			",,,,,,,,,,,,,",
			",,,,,,,,,,,,,",
			",o.........o,",
			",,.........,,",
			",,.........,,",
			"#,.........,#",
			"#,.........,#",
			",,,,,,,,,,,,,",
			",,,,,,.,,,,,,",
		],
		"entrada": Vector2i(6, 8),
		"saida": Vector2i(6, 9),
		"portas": [{"cell": Vector2i(0, 1), "para": "pinho_branco_serraria",
			"nome": "a serraria"}],
		"objetos": {
			Vector2i(1, 3): "banco", Vector2i(11, 3): "poste",
		},
		"npcs": [
			{"id": "pinho_branco_1", "nome": "Lenhador",
				"cell": Vector2i(4, 4), "morador": "npc_carpinteiro",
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
			"#,,,,,,#,,,,,,#",
			",,,,,,,,,,,,,,,",
			",,,,,,,,,,,,,,,",
			",o..~~~~~~~..o,",
			",,..~~~~~~~..,,",
			",,...........,,",
			",,...........,,",
			"#,...........,#",
			"#,...........,#",
			",,,,,,,.,,,,,,,",
			",,,,,,,.,,,,,,,",
		],
		"entrada": Vector2i(7, 9),
		"saida": Vector2i(7, 10),
		"portas": [{"cell": Vector2i(7, 1), "para": "aguas_bruma_pavilhao",
			"nome": "o pavilhão"}],
		"objetos": {
			Vector2i(1, 3): "banco", Vector2i(13, 3): "floreira",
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
			"H,,,,##,,,,,,,H",
			",,,,,,,,,,,,,,,",
			",,,,,,,,,,,,,,,",
			",x,,.......,,x,",
			",x,,.......,,x,",
			",x,,.......,,x,",
			",o,,.......,,o,",
			"#,,,.......,,,#",
			"#,,,.......,,,#",
			",,,,,,,.,,,,,,,",
			",,,,,,,.,,,,,,,",
		],
		"entrada": Vector2i(7, 9),
		"saida": Vector2i(7, 10),
		"portas": [{"cell": Vector2i(5, 1), "para": "enxofre_baixo_botica",
			"nome": "a botica"}],
		"objetos": {
			Vector2i(1, 6): "marco", Vector2i(13, 6): "placa",
		},
		"npcs": [
			{"id": "enxofre_baixo_1", "nome": "Mineiro do enxofre",
				"cell": Vector2i(4, 3), "morador": "npc_mineiro",
				"dialogo": "enxofre_baixo_1"},
			{"id": "enxofre_baixo_2", "nome": "Coletora de reagentes",
				"cell": Vector2i(10, 4), "morador": "npc_oleira",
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
			",,,,,,,,,,,,,",
			",,,,,,,,,,,,,",
			",o.........o,",
			",,.........,,",
			",,.........,,",
			",,.........,,",
			"#,,,,,,,,,,,#",
			",,,,,,.,,,,,,",
		],
		"entrada": Vector2i(6, 8),
		"saida": Vector2i(6, 9),
		"portas": [{"cell": Vector2i(2, 1), "para": "terracos_cinza_silo",
			"nome": "o silo"}],
		"objetos": {
			Vector2i(1, 4): "floreira", Vector2i(11, 4): "marco",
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
			"#,,,,,,#,,,,,,#",
			",,,,,,,,,,,,,,,",
			",,,,,,,,,,,,,,,",
			",~~~~~~,...,,o,",
			",~~~~~~,......,",
			",,,,,,,.......,",
			",,,,,,,.......,",
			"#o,,..........#",
			"#,,,..........#",
			",,,,,,,.,,,,,,,",
			",,,,,,,.,,,,,,,",
		],
		"entrada": Vector2i(7, 9),
		"saida": Vector2i(7, 10),
		"portas": [{"cell": Vector2i(7, 1), "para": "lago_de_vidro_forno",
			"nome": "o forno"}],
		"objetos": {
			Vector2i(13, 3): "poste", Vector2i(1, 7): "banco",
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

	"selane_armazem": {
		"dentro": true,
		"bioma": "interior",
		"nome": "Armazém do cais",
		"mapa": [
			".#...#.",
			".......",
			"#....#.",
			".......",
			"#.....#",
			",,,,,,,",
		],
		"entrada": Vector2i(3, 4),
		"saida": Vector2i(3, 5),
		"moveis": {
			Vector2i(1, 0): "armario", Vector2i(5, 0): "barril",
			Vector2i(0, 2): "barril", Vector2i(5, 2): "arca",
			Vector2i(0, 4): "cesto", Vector2i(6, 4): "barril",
		},
		"parede": [
			{"lado": 0, "u": 0.52, "tipo": "janela"},
			{"lado": 0, "u": 0.14, "tipo": "prateleira"},
			{"lado": 1, "u": 0.30, "tipo": "roupas"},
		],
		"tapetes": [Vector2i(3, 2), Vector2i(3, 3)],
		"npcs": [
			{"id": "selane_armazenista", "nome": "Armazenista",
				"cell": Vector2i(3, 2), "morador": "npc_padeiro",
				"dialogo": "selane_armazenista"},
		],
	},
	"ravena_taberna": {
		"dentro": true,
		"bioma": "interior",
		"nome": "Taberna da Campina",
		"mapa": [
			".#...#.",
			".......",
			"#....#.",
			".......",
			"#.....#",
			",,,,,,,",
		],
		"entrada": Vector2i(3, 4),
		"saida": Vector2i(3, 5),
		"moveis": {
			Vector2i(1, 0): "armario", Vector2i(5, 0): "barril",
			Vector2i(0, 2): "vaso", Vector2i(5, 2): "mesa",
			Vector2i(0, 4): "cesto", Vector2i(6, 4): "barril",
		},
		"parede": [
			{"lado": 0, "u": 0.50, "tipo": "janela"},
			{"lado": 3, "u": 0.32, "tipo": "quadro"},
			{"lado": 1, "u": 0.26, "tipo": "roupas"},
			{"lado": 0, "u": 0.86, "tipo": "prateleira"},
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
			".#...#.",
			".......",
			"#....#.",
			".......",
			"#.....#",
			",,,,,,,",
		],
		"entrada": Vector2i(3, 4),
		"saida": Vector2i(3, 5),
		"moveis": {
			Vector2i(1, 0): "cama", Vector2i(5, 0): "arca",
			Vector2i(0, 2): "barril", Vector2i(5, 2): "banco",
			Vector2i(0, 4): "cesto", Vector2i(6, 4): "arca",
		},
		"parede": [
			{"lado": 0, "u": 0.50, "tipo": "janela"},
			{"lado": 1, "u": 0.30, "tipo": "roupas"},
		],
		"tapetes": [Vector2i(3, 3)],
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
			".#...#.",
			".......",
			"#....#.",
			".......",
			"#.....#",
			",,,,,,,",
		],
		"entrada": Vector2i(3, 4),
		"saida": Vector2i(3, 5),
		"moveis": {
			Vector2i(1, 0): "armario", Vector2i(5, 0): "arca",
			Vector2i(0, 2): "barril", Vector2i(5, 2): "mesa",
			Vector2i(0, 4): "banco", Vector2i(6, 4): "arca",
		},
		"parede": [
			{"lado": 0, "u": 0.50, "tipo": "janela"},
			{"lado": 3, "u": 0.30, "tipo": "quadro"},
			{"lado": 0, "u": 0.86, "tipo": "prateleira"},
		],
		"tapetes": [Vector2i(3, 2)],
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
			".#...#.",
			".......",
			"#....#.",
			".......",
			"#.....#",
			",,,,,,,",
		],
		"entrada": Vector2i(3, 4),
		"saida": Vector2i(3, 5),
		"moveis": {
			Vector2i(1, 0): "cama", Vector2i(5, 0): "armario",
			Vector2i(0, 2): "vaso", Vector2i(5, 2): "mesa",
			Vector2i(0, 4): "cesto", Vector2i(6, 4): "barril",
		},
		"parede": [
			{"lado": 0, "u": 0.50, "tipo": "janela"},
			{"lado": 3, "u": 0.34, "tipo": "quadro"},
			{"lado": 1, "u": 0.28, "tipo": "roupas"},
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
			"#.#.#.#",
			".......",
			"#.....#",
			".......",
			".......",
			",,,,,,,",
		],
		"entrada": Vector2i(3, 4),
		"saida": Vector2i(3, 5),
		"moveis": {
			Vector2i(0, 0): "cesto", Vector2i(2, 0): "barril", Vector2i(4, 0): "arca", Vector2i(6, 0): "cesto", Vector2i(0, 2): "mesa", Vector2i(6, 2): "barril",
		},
		"parede": [
			{"lado": 0, "u": 0.52, "tipo": "janela"},
			{"lado": 1, "u": 0.40, "tipo": "prateleira"},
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
			"#..#..#",
			".......",
			"#.....#",
			".......",
			"#.....#",
			",,,,,,,",
		],
		"entrada": Vector2i(3, 4),
		"saida": Vector2i(3, 5),
		"moveis": {
			Vector2i(0, 0): "barril", Vector2i(3, 0): "armario", Vector2i(6, 0): "cesto", Vector2i(0, 2): "arca", Vector2i(6, 2): "mesa", Vector2i(0, 4): "barril", Vector2i(6, 4): "cesto",
		},
		"parede": [
			{"lado": 0, "u": 0.52, "tipo": "janela"},
			{"lado": 1, "u": 0.40, "tipo": "prateleira"},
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
			"#.#.#.#",
			".......",
			"#.....#",
			".......",
			".......",
			",,,,,,,",
		],
		"entrada": Vector2i(3, 4),
		"saida": Vector2i(3, 5),
		"moveis": {
			Vector2i(0, 0): "armario", Vector2i(2, 0): "barril", Vector2i(4, 0): "vaso", Vector2i(6, 0): "barril", Vector2i(0, 2): "mesa", Vector2i(6, 2): "cesto",
		},
		"parede": [
			{"lado": 0, "u": 0.52, "tipo": "janela"},
			{"lado": 1, "u": 0.40, "tipo": "prateleira"},
		],
		"tapetes": [Vector2i(3, 2), Vector2i(3, 3)],
		"npcs": [
			{"id": "oasis_tamara_estalagem_dono", "nome": "Contratadora de guias",
				"cell": Vector2i(3, 1), "morador": "npc_arquivista",
				"dialogo": "oasis_tamara_estalagem_dono"},
		],
	},
	"pedra_clara_oficina": {
		"dentro": true,
		"bioma": "interior",
		"nome": "Oficina do canteiro",
		"mapa": [
			"#..#..#",
			".......",
			"#.....#",
			".......",
			"#.....#",
			",,,,,,,",
		],
		"entrada": Vector2i(3, 4),
		"saida": Vector2i(3, 5),
		"moveis": {
			Vector2i(0, 0): "armario", Vector2i(3, 0): "arca", Vector2i(6, 0): "barril", Vector2i(0, 2): "mesa", Vector2i(6, 2): "cesto", Vector2i(0, 4): "barril", Vector2i(6, 4): "arca",
		},
		"parede": [
			{"lado": 0, "u": 0.52, "tipo": "janela"},
			{"lado": 1, "u": 0.40, "tipo": "prateleira"},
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
			"#.#.#.#",
			".......",
			"#.....#",
			".......",
			".......",
			",,,,,,,",
		],
		"entrada": Vector2i(3, 4),
		"saida": Vector2i(3, 5),
		"moveis": {
			Vector2i(0, 0): "armario", Vector2i(2, 0): "barril", Vector2i(4, 0): "arca", Vector2i(6, 0): "barril", Vector2i(0, 2): "mesa", Vector2i(6, 2): "cesto",
		},
		"parede": [
			{"lado": 0, "u": 0.52, "tipo": "janela"},
			{"lado": 1, "u": 0.40, "tipo": "prateleira"},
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
			"#..#..#",
			".......",
			"#.....#",
			".......",
			"#.....#",
			",,,,,,,",
		],
		"entrada": Vector2i(3, 4),
		"saida": Vector2i(3, 5),
		"moveis": {
			Vector2i(0, 0): "barril", Vector2i(3, 0): "armario", Vector2i(6, 0): "barril", Vector2i(0, 2): "cesto", Vector2i(6, 2): "arca", Vector2i(0, 4): "cesto", Vector2i(6, 4): "barril",
		},
		"parede": [
			{"lado": 0, "u": 0.52, "tipo": "janela"},
			{"lado": 1, "u": 0.40, "tipo": "prateleira"},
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
			"#.#.#.#",
			".......",
			"#.....#",
			".......",
			".......",
			",,,,,,,",
		],
		"entrada": Vector2i(3, 4),
		"saida": Vector2i(3, 5),
		"moveis": {
			Vector2i(0, 0): "arca", Vector2i(2, 0): "barril", Vector2i(4, 0): "armario", Vector2i(6, 0): "cesto", Vector2i(0, 2): "mesa", Vector2i(6, 2): "barril",
		},
		"parede": [
			{"lado": 0, "u": 0.52, "tipo": "janela"},
			{"lado": 1, "u": 0.40, "tipo": "prateleira"},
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
			"#..#..#",
			".......",
			"#.....#",
			".......",
			"#.....#",
			",,,,,,,",
		],
		"entrada": Vector2i(3, 4),
		"saida": Vector2i(3, 5),
		"moveis": {
			Vector2i(0, 0): "armario", Vector2i(3, 0): "vaso", Vector2i(6, 0): "armario", Vector2i(0, 2): "banco", Vector2i(6, 2): "banco", Vector2i(0, 4): "cesto", Vector2i(6, 4): "vaso",
		},
		"parede": [
			{"lado": 0, "u": 0.52, "tipo": "janela"},
			{"lado": 1, "u": 0.40, "tipo": "prateleira"},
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
			"#.#.#.#",
			".......",
			"#.....#",
			".......",
			".......",
			",,,,,,,",
		],
		"entrada": Vector2i(3, 4),
		"saida": Vector2i(3, 5),
		"moveis": {
			Vector2i(0, 0): "armario", Vector2i(2, 0): "vaso", Vector2i(4, 0): "armario", Vector2i(6, 0): "vaso", Vector2i(0, 2): "mesa", Vector2i(6, 2): "arca",
		},
		"parede": [
			{"lado": 0, "u": 0.52, "tipo": "janela"},
			{"lado": 1, "u": 0.40, "tipo": "prateleira"},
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
			"#..#..#",
			".......",
			"#.....#",
			".......",
			"#.....#",
			",,,,,,,",
		],
		"entrada": Vector2i(3, 4),
		"saida": Vector2i(3, 5),
		"moveis": {
			Vector2i(0, 0): "barril", Vector2i(3, 0): "arca", Vector2i(6, 0): "barril", Vector2i(0, 2): "cesto", Vector2i(6, 2): "cesto", Vector2i(0, 4): "barril", Vector2i(6, 4): "arca",
		},
		"parede": [
			{"lado": 0, "u": 0.52, "tipo": "janela"},
			{"lado": 1, "u": 0.40, "tipo": "prateleira"},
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
			"#.#.#.#",
			".......",
			"#.....#",
			".......",
			".......",
			",,,,,,,",
		],
		"entrada": Vector2i(3, 4),
		"saida": Vector2i(3, 5),
		"moveis": {
			Vector2i(0, 0): "armario", Vector2i(2, 0): "vaso", Vector2i(4, 0): "barril", Vector2i(6, 0): "vaso", Vector2i(0, 2): "mesa", Vector2i(6, 2): "arca",
		},
		"parede": [
			{"lado": 0, "u": 0.52, "tipo": "janela"},
			{"lado": 1, "u": 0.40, "tipo": "prateleira"},
		],
		"tapetes": [Vector2i(3, 2), Vector2i(3, 3)],
		"npcs": [
			{"id": "lago_de_vidro_forno_dono", "nome": "Mestre vidreiro",
				"cell": Vector2i(3, 1), "morador": "npc_carpinteiro",
				"dialogo": "lago_de_vidro_forno_dono"},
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
## Interior nao entra. Um interior nao tem regiao no mapa-mundi, nao tem porte e
## nao e um destino de viagem — quem trata os dois na mesma lista acaba cobrando
## de uma sala de sete por cinco que ela tenha tres moradores e uma vaga no mapa.
static func ordem() -> Array[String]:
	var saida: Array[String] = []
	for id: String in VILAS:
		if not bool(VILAS[id].get("dentro", false)):
			saida.append(String(id))
	return saida


## Os interiores, na mesma ordem da tabela.
static func interiores() -> Array[String]:
	var saida: Array[String] = []
	for id: String in VILAS:
		if bool(VILAS[id].get("dentro", false)):
			saida.append(String(id))
	return saida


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
