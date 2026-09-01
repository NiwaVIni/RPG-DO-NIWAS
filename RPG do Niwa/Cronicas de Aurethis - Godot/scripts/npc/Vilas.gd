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
## Cidade tem quatro, vila tem três, posto tem dois. Não é regra escrita em
## código porque não precisa ser: está nos dados, e o teste confere que bate
## com o `porte` que a região declara. Um posto de fronteira com oito moradores
## contaria uma história que a própria descrição dele desmente.

const VILAS := {
	"selane_docas": {
		"regiao": "selane",
		"bioma": "porto",
		## Cais e armazéns. A água fica à vista dos dois lados porque é a
		## primeira coisa que o jogo mostra do mundo, e o porto tem de parecer
		## um lugar de onde se chega.
		"mapa": [
			"HH..,,,..HH",
			"HH..,,,..HH",
			"...........",
			"...........",
			"..#.....#..",
			"...........",
			"~~~~...~~~~",
			",,,,,.,,,,,",
		],
		"entrada": Vector2i(5, 6),
		"saida": Vector2i(5, 7),
		"npcs": [
			{"id": "selane_mestra", "nome": "Mestra do cais",
				"cell": Vector2i(2, 2), "paleta": "seda",
				"dialogo": "selane_mestra"},
			{"id": "selane_barqueiro", "nome": "Barqueiro",
				"cell": Vector2i(8, 3), "paleta": "linho",
				"dialogo": "selane_barqueiro"},
			{"id": "selane_menina", "nome": "Menina do balde",
				"cell": Vector2i(5, 2), "paleta": "luz",
				"dialogo": "selane_menina"},
			{"id": "selane_velho", "nome": "Velho do armazém",
				"cell": Vector2i(4, 5), "paleta": "terra",
				"dialogo": "selane_velho"},
		],
	},
	"ravena_praca": {
		"regiao": "ravena",
		"bioma": "vila",
		"mapa": [
			",,#####,,,,",
			",,,,,,,,,,,",
			",.......,,,",
			",...#...,,,",
			",.......,,,",
			",,,,,,,,,,,",
			"##,,,,,,,##",
			",,,,,.,,,,,",
		],
		"entrada": Vector2i(5, 6),
		"saida": Vector2i(5, 7),
		"npcs": [
			{"id": "ravena_ferreira", "nome": "Ferreira",
				"cell": Vector2i(2, 3), "paleta": "brasa",
				"dialogo": "ravena_ferreira"},
			{"id": "ravena_taberneiro", "nome": "Taberneiro",
				"cell": Vector2i(6, 2), "paleta": "terra",
				"dialogo": "ravena_taberneiro"},
			{"id": "ravena_guarda", "nome": "Guarda da praça",
				"cell": Vector2i(5, 5), "paleta": "ferro",
				"dialogo": "ravena_guarda"},
		],
	},
	"marcos_posto": {
		"regiao": "marcos",
		"bioma": "posto",
		"mapa": [
			",,#,,,#,,",
			",,,,,,,,,",
			",.......,",
			",.......,",
			",,,,,,,,,",
			"#,,,,,,,#",
			",,,,.,,,,",
		],
		"entrada": Vector2i(4, 5),
		"saida": Vector2i(4, 6),
		"npcs": [
			{"id": "marcos_cartografo", "nome": "Cartógrafo",
				"cell": Vector2i(2, 2), "paleta": "seda",
				"dialogo": "marcos_cartografo"},
			{"id": "marcos_carroceira", "nome": "Carroceira",
				"cell": Vector2i(6, 3), "paleta": "linho",
				"dialogo": "marcos_carroceira"},
		],
	},
	"kernvalt_guarda": {
		"regiao": "kernvalt",
		"bioma": "posto",
		## O posto é elevado um degrau inteiro, e a rampa é a fileira de baixo.
		## Como só se sobe um degrau por passo, isto é subida e não parede.
		"mapa": [
			"111111111",
			"1,,,,,,,1",
			"1,,.#.,,1",
			"1,,...,,1",
			"1,,,,,,,1",
			"11,,,,,11",
			",,,,.,,,,",
		],
		"entrada": Vector2i(4, 5),
		"saida": Vector2i(4, 6),
		"npcs": [
			{"id": "kernvalt_sargento", "nome": "Sargento",
				"cell": Vector2i(3, 3), "paleta": "aco",
				"dialogo": "kernvalt_sargento"},
			{"id": "kernvalt_recruta", "nome": "Recruta",
				"cell": Vector2i(5, 3), "paleta": "ferro",
				"dialogo": "kernvalt_recruta"},
		],
	},
	"corvan_bocamina": {
		"regiao": "corvan",
		"bioma": "mineiro",
		"mapa": [
			"HHH..HHH,,,",
			",,,...,,,,,",
			",,.....,,,,",
			",x.....x,,,",
			",,.....,,,,",
			",,,,,,,,,,,",
			"#,,,,,,,,,#",
			",,,,,.,,,,,",
		],
		"entrada": Vector2i(5, 6),
		"saida": Vector2i(5, 7),
		"npcs": [
			{"id": "corvan_capataz", "nome": "Capataz",
				"cell": Vector2i(3, 2), "paleta": "terra",
				"dialogo": "corvan_capataz"},
			{"id": "corvan_lanterneira", "nome": "Lanterneira",
				"cell": Vector2i(6, 4), "paleta": "luz",
				"dialogo": "corvan_lanterneira"},
			{"id": "corvan_garoto", "nome": "Garoto da carroça",
				"cell": Vector2i(2, 5), "paleta": "linho",
				"dialogo": "corvan_garoto"},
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
const ELENCO_POR_PORTE := {"posto": 2, "vila": 3, "cidade": 4}


static func existe(id: String) -> bool:
	return VILAS.has(id)


static func obter(id: String) -> Dictionary:
	return VILAS.get(id, {})


## Os ids, na ordem em que a campanha os encontra.
static func ordem() -> Array[String]:
	var saida: Array[String] = []
	for id: String in VILAS:
		saida.append(String(id))
	return saida


## A grade pronta desta vila. Devolve `null` para id que não existe, porque
## montar uma grade vazia esconderia o erro atrás de uma vila sem chão.
static func grade(id: String) -> BattleGrid:
	if not existe(id):
		return null
	var g := BattleGrid.new()
	g.carregar(VILAS[id]["mapa"])
	return g


## O NPC que está nesta casa, ou dicionário vazio.
static func npc_em(id: String, c: Vector2i) -> Dictionary:
	for n: Dictionary in obter(id).get("npcs", []):
		if Vector2i(n["cell"]) == c:
			return n
	return {}
