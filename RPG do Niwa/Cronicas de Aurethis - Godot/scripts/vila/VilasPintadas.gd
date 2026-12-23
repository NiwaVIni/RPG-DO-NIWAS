class_name VilasPintadas
extends RefCounted

## As vilas que já têm PINTURA ligada ao jogo, além do Porto das Velas.
##
## Entrou em 23/12/2026, no pedido da cliente de fechar a demo: o Passo das
## Caravanas é o Capítulo I e ainda aparecia em blocos 3D, embora as pinturas
## dele estivessem prontas em `Cidades/`. Nenhuma arte nova foi pedida.
##
## ## O que mora aqui e o que continua em `Vilas`
##
## Aqui só mora o que é DA PINTURA: por onde se anda, onde cada um fica, onde
## está a porta. Quem são os moradores, o que vendem e o que dizem continua em
## `Vilas` e `Falas` — a mesma pessoa, com a mesma fala, noutro cenário.
##
## Coordenadas em PIXELS da pintura (1536×1024), com o PÉ do boneco como ponto.
## `piso` é a soma dos polígonos; `buracos` saem dela. `tampas` são pedaços da
## própria pintura que voltam por cima de quem passa ATRÁS deles: `base` é a
## linha do chão do objeto.

const TELAS := {
	"ravena_praca": {
		"inicio": "praca",
		"praca": {
			"imagem": "res://Cidades/ravena_praca_01_escadaria_civica.png",
			"nome": "Escadaria Cívica",
			"entrada": Vector2(1300, 860),
			"piso": [
				[300, 408, 620, 425, 640, 448, 880, 512, 1010, 528, 1100, 545,
				 1215, 552, 1300, 530, 1430, 532, 1335, 625, 1345, 682, 1290, 702,
				 1170, 748, 1050, 780, 880, 850, 780, 868, 755, 945, 700, 960,
				 650, 890, 440, 880, 330, 878, 200, 850, 180, 805, 430, 785,
				 480, 740, 595, 708, 600, 625, 490, 548, 430, 505, 290, 425],
				[1290, 630, 1440, 695, 1420, 760, 1390, 860, 1370, 1010,
				 1225, 1010, 1255, 890, 1305, 790, 1348, 700],
				[655, 430, 875, 495, 880, 400, 925, 320, 930, 262, 1035, 262,
				 1035, 215, 800, 215, 775, 270, 735, 335, 690, 400],
			],
			"saidas": [{"area": Rect2(1200, 975, 220, 60), "para": "mapa"}],
			"portas": [
				{"em": Vector2(330, 425), "para": "ravena_taberna", "nome": "a taberna"},
				{"em": Vector2(205, 825), "para": "ravena_casa_forno", "nome": "a casa do forno"},
			],
			"gente": {
				"ravena_ferreira": Vector2(980, 590),
				"ravena_taberneiro": Vector2(430, 470),
				"ravena_guarda": Vector2(1230, 640),
				"ravena_praca_loja": Vector2(330, 832),
			},
		},
	},
	"marcos_posto": {
		"inicio": "guarita",
		"guarita": {
			"imagem": "res://Cidades/marcos_posto_02_entrada_guarita.png",
			"nome": "Guarita",
			"entrada": Vector2(1000, 940),
			"piso": [
				[775, 350, 955, 350, 960, 460, 985, 520, 960, 590, 930, 640,
				 900, 680, 915, 750, 965, 830, 1040, 890, 1130, 930, 1200, 1015,
				 850, 1015, 780, 930, 740, 860, 700, 790, 640, 720, 600, 640,
				 595, 580, 645, 510, 705, 440, 760, 400],
			],
			"saidas": [
				{"area": Rect2(840, 985, 380, 50), "para": "mapa"},
				{"area": Rect2(760, 335, 210, 36), "para": "praca", "chega": Vector2(905, 930)},
			],
			"portas": [],
			"gente": {},
		},
		"praca": {
			"imagem": "res://Cidades/marcos_posto.png",
			"nome": "Largo das Carroças",
			"entrada": Vector2(905, 930),
			"piso": [
				[700, 5, 850, 5, 870, 120, 905, 215, 960, 300, 1040, 385,
				 1080, 450, 1190, 482, 1320, 492, 1400, 508, 1290, 538, 1262, 582,
				 1180, 592, 1120, 650, 1080, 692, 1035, 735, 1010, 790, 985, 835,
				 980, 1015, 832, 1015, 845, 835, 850, 805, 780, 772, 700, 728,
				 605, 684, 588, 628, 510, 604, 400, 560, 290, 530, 170, 522,
				 165, 477, 330, 474, 335, 530, 430, 535, 560, 522, 620, 488,
				 715, 478, 765, 420, 800, 330, 778, 250, 772, 170, 722, 100],
			],
			"buracos": [
				[638, 640, 700, 612, 800, 612, 850, 640, 848, 684, 780, 738, 700, 714],
			],
			"tampas": [
				{"forma": [640, 640, 648, 575, 700, 535, 760, 533, 822, 570, 846, 620,
					848, 682, 780, 738, 700, 712, 640, 682], "base": 712.0},
			],
			"saidas": [
				{"area": Rect2(820, 985, 180, 50), "para": "guarita", "chega": Vector2(865, 400)},
				{"area": Rect2(690, 0, 180, 30), "para": "mirante", "chega": Vector2(1290, 930)},
			],
			"portas": [
				{"em": Vector2(258, 492), "para": "marcos_abrigo", "nome": "o abrigo"},
				{"em": Vector2(1250, 505), "para": "marcos_casa_muda", "nome": "a casa de muda"},
			],
			"gente": {
				"marcos_cartografo": Vector2(660, 540),
				"marcos_carroceira": Vector2(480, 572),
				"marcos_posto_loja": Vector2(1130, 540),
			},
		},
		"mirante": {
			"imagem": "res://Cidades/marcos_posto_07_mirante_da_estrada.png",
			"nome": "Mirante da Estrada",
			"entrada": Vector2(1290, 930),
			"piso": [
				[235, 405, 400, 355, 500, 345, 640, 365, 700, 445, 880, 492,
				 920, 522, 1010, 562, 1050, 612, 1200, 692, 1280, 722, 1380, 802,
				 1420, 872, 1470, 932, 1460, 1015, 1130, 1015, 1060, 950, 1000, 900,
				 900, 850, 830, 810, 740, 758, 640, 718, 560, 668, 470, 638,
				 385, 580, 335, 500, 255, 482],
			],
			"saidas": [
				{"area": Rect2(1110, 985, 360, 50), "para": "praca", "chega": Vector2(790, 70)},
			],
			"portas": [],
			"gente": {},
		},
	},
}

## Quem só aparece por causa da HISTÓRIA, e enquanto ela pede.
##
## A Carroceira mora no Passo. Na Campina ela é visita: chega com a segunda
## cena da campanha e fica levando o grupo ao Passo.
const VISITAS := {
	"ravena_praca": [
		{"id": "campina_carroceira", "nome": "Carroceira", "morador": "npc_herborista",
			"tela": "praca", "em": Vector2(560, 800), "gesto": "carroca"},
	],
}

## Lugares da pintura que são um GESTO da história, e não uma porta.
const PONTOS := {
	"marcos_posto": [
		{"id": "mirante", "tela": "mirante", "em": Vector2(440, 440),
			"nome": "Olhar a estrada nova"},
	],
}


static func existe(id: String) -> bool:
	return TELAS.has(id)


static func tela(id: String, qual: String) -> Dictionary:
	return (TELAS.get(id, {}) as Dictionary).get(qual, {})


static func inicio(id: String) -> String:
	return String((TELAS.get(id, {}) as Dictionary).get("inicio", ""))


## Lista chata de números -> polígono. A tabela fica curta e o olho lê em pares.
static func poligono(crus: Array) -> PackedVector2Array:
	var saida := PackedVector2Array()
	for i in range(0, crus.size() - 1, 2):
		saida.append(Vector2(float(crus[i]), float(crus[i + 1])))
	return saida


static func pisavel(t: Dictionary, p: Vector2) -> bool:
	for b: Array in t.get("buracos", []):
		if Geometry2D.is_point_in_polygon(p, poligono(b)):
			return false
	for f: Array in t.get("piso", []):
		if Geometry2D.is_point_in_polygon(p, poligono(f)):
			return true
	return false
