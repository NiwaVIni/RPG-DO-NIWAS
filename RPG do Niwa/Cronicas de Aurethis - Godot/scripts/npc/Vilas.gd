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
		"portas": [{"cell": Vector2i(2, 5), "para": "selane_armazem",
			"nome": "o armazém"}],
		"npcs": [
			{"id": "selane_mestra", "nome": "Mestra do cais",
				"cell": Vector2i(2, 2), "paleta": "seda", "morador": "npc_comerciante",
				"dialogo": "selane_mestra"},
			{"id": "selane_barqueiro", "nome": "Barqueiro",
				"cell": Vector2i(8, 3), "paleta": "linho", "morador": "npc_marinheiro",
				"dialogo": "selane_barqueiro"},
			{"id": "selane_menina", "nome": "Menina do balde",
				"cell": Vector2i(5, 2), "paleta": "luz", "morador": "npc_crianca",
				"dialogo": "selane_menina"},
			{"id": "selane_velho", "nome": "Velho do armazém",
				"cell": Vector2i(4, 5), "paleta": "terra", "morador": "npc_taberneiro",
				"dialogo": "selane_velho"},
		],
	},
	"ravena_praca": {
		"regiao": "ravena",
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
			"#,,,,,,,,,#",
			"#o.......o#",
			"#,.......,,",
			",,.......,#",
			"#,.......o#",
			"#o.......,#",
			"#,,,,,,,,o#",
			",,,,,.,,,,,",
		],
		"entrada": Vector2i(5, 6),
		"saida": Vector2i(5, 7),
		"portas": [{"cell": Vector2i(1, 2), "para": "ravena_taberna",
			"nome": "a taberna"}],
		## A mobilia da rua. Sao cinco pecas em onze por oito, e e pouco de
		## proposito: rua entulhada e rua por onde nao se anda, e o calcamento
		## vazio entre elas e o que da tamanho a cidade.
		"objetos": {
			Vector2i(1, 1): "poste", Vector2i(9, 1): "placa",
			Vector2i(1, 5): "banco", Vector2i(9, 4): "floreira",
			Vector2i(9, 6): "marco",
		},
		"npcs": [
			{"id": "ravena_ferreira", "nome": "Ferreira",
				"cell": Vector2i(2, 3), "paleta": "brasa", "morador": "npc_ferreira",
				"dialogo": "ravena_ferreira"},
			{"id": "ravena_taberneiro", "nome": "Taberneiro",
				"cell": Vector2i(6, 2), "paleta": "terra", "morador": "npc_taberneiro",
				"dialogo": "ravena_taberneiro"},
			{"id": "ravena_guarda", "nome": "Guarda da praça",
				"cell": Vector2i(5, 5), "paleta": "ferro", "morador": "npc_guarda",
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
		"portas": [{"cell": Vector2i(2, 1), "para": "marcos_abrigo",
			"nome": "o abrigo"}],
		"npcs": [
			{"id": "marcos_cartografo", "nome": "Cartógrafo",
				"cell": Vector2i(2, 2), "paleta": "seda", "morador": "npc_comerciante",
				"dialogo": "marcos_cartografo"},
			{"id": "marcos_carroceira", "nome": "Carroceira",
				"cell": Vector2i(6, 3), "paleta": "linho", "morador": "npc_carroceira",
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
		"portas": [{"cell": Vector2i(4, 3), "para": "kernvalt_corpo",
			"nome": "o corpo da guarda"}],
		"npcs": [
			{"id": "kernvalt_sargento", "nome": "Sargento",
				"cell": Vector2i(3, 3), "paleta": "aco", "morador": "npc_guarda",
				"dialogo": "kernvalt_sargento"},
			{"id": "kernvalt_recruta", "nome": "Recruta",
				"cell": Vector2i(5, 3), "paleta": "ferro", "morador": "npc_guarda",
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
		"portas": [{"cell": Vector2i(5, 1), "para": "corvan_casa",
			"nome": "a casa do capataz"}],
		"npcs": [
			{"id": "corvan_capataz", "nome": "Capataz",
				"cell": Vector2i(3, 2), "paleta": "terra", "morador": "npc_mineiro",
				"dialogo": "corvan_capataz"},
			{"id": "corvan_lanterneira", "nome": "Lanterneira",
				"cell": Vector2i(6, 4), "paleta": "luz", "morador": "npc_mineiro",
				"dialogo": "corvan_lanterneira"},
			{"id": "corvan_garoto", "nome": "Garoto da carroça",
				"cell": Vector2i(2, 5), "paleta": "linho", "morador": "npc_crianca",
				"dialogo": "corvan_garoto"},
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
				"cell": Vector2i(3, 2), "paleta": "linho", "morador": "npc_comerciante",
				"dialogo": "selane_armazenista"},
		],
	},
	"ravena_taberna": {
		"dentro": true,
		"bioma": "interior",
		"nome": "Taberna de Ravena",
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
				"cell": Vector2i(2, 2), "paleta": "linho", "morador": "npc_serva",
				"dialogo": "ravena_serva"},
			{"id": "ravena_hospede", "nome": "Hóspede",
				"cell": Vector2i(4, 1), "paleta": "seda", "morador": "npc_velha",
				"dialogo": "ravena_hospede"},
		],
	},
	"marcos_abrigo": {
		"dentro": true,
		"bioma": "interior",
		"nome": "Abrigo dos Marcos",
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
				"cell": Vector2i(2, 2), "paleta": "terra", "morador": "npc_carroceira",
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
				"cell": Vector2i(3, 1), "paleta": "aco", "morador": "npc_ferreira",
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
				"cell": Vector2i(4, 2), "paleta": "luz", "morador": "npc_velha",
				"dialogo": "corvan_mae"},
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
