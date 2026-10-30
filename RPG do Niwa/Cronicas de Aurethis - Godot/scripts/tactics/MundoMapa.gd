class_name MundoMapa
extends RefCounted

## O mapa-múndi: as regiões de Aurethis e as rotas entre elas.
##
## Até aqui os vinte campos de `TerrainMaps` eram avulsos — o jogo escolhia um
## por id e pronto. Isto é o que os põe num lugar: cada campo pertence a uma
## REGIÃO, e cada região se liga às vizinhas por ROTAS que custam e que às vezes
## exigem um meio de travessia que o grupo ainda não tem.
##
## ## De onde veio o desenho
##
## Das duas referências que o cliente deu, e de cada uma veio uma metade:
##
##   **Arc the Lad III** — não se anda livre pelo mundo. Escolhe-se um DESTINO,
##   paga-se a viagem, e as regiões abrem por progresso e não por exploração.
##   É de lá que vem a rota com custo, e é o que casa com um tático: um jogo em
##   que cada passo do combate é contado não deveria ter caminhada livre fora
##   dele.
##
##   **Final Fantasy VII** — o mundo não abre por permissão, abre por
##   CAPACIDADE: a pé só se chega a certos lugares, e cada meio novo (buggy,
##   barco, aeronave) transforma o mesmo mapa num mapa maior. É de lá que vem o
##   `meio` das rotas.
##
## A diferença para o FF7 é deliberada: lá o meio é um veículo que se ganha na
## história; aqui ele é ganho VENCENDO UM CAMPO específico. Assim a progressão
## do mundo é a mesma coisa que a progressão do jogo, em vez de um sistema
## paralelo — e não existe estado "eu tenho o barco mas não lutei nada".
##
## ## O que este arquivo NÃO faz
##
## Não desenha nada e não guarda nada. É tabela e função pura: quem guarda o
## progresso é `ProgressoMundo`, e quem desenha é a tela. Foi separado assim
## porque as regras de alcance precisam ser testáveis sem abrir janela — e é o
## teste de TRAVA que justifica isso sozinho (ver `alcancaveis`).

## --- Macrobiomas ----------------------------------------------------------
##
## O mundo é o que o Codex pintou (art/world_maps_conceitos/v1): quatro regiões,
## cada uma com quatro vilas e uma construção principal, e cinco dungeons.
## Decisão do cliente de 16/09/2026 (ADR-020): os nomes são os do Codex e os
## antigos (Selane, Ravena, Kernvalt...) saíram do jogo.
##
## A ORDEM do array é a ordem da campanha. Cada macrobioma abre quando o
## castelo do anterior cai — regra escolhida pelo cliente (ADR-008 deixava a
## trava para ele). "Cair" é vencer o campo `trono` do castelo; o meio de
## travessia que abre a fronteira é ganho ali (ver MEIOS).
const MACROBIOMAS := [
	{"id": "valeclaro", "nome": "Costa de Valeclaro",
		"arte": "res://art/world_maps_conceitos/v1/01-costa-de-valeclaro.png",
		"castelo": "vigilia_verde"},
	{"id": "ambar", "nome": "Escarpas de Âmbar",
		"arte": "res://art/world_maps_conceitos/v1/02-escarpas-de-ambar.png",
		"castelo": "sol_de_bronze"},
	{"id": "fiordes", "nome": "Coroa dos Fiordes",
		"arte": "res://art/world_maps_conceitos/v1/03-coroa-dos-fiordes.png",
		"castelo": "mosteiro_aurora"},
	{"id": "veu_rubro", "nome": "Caldeiras do Véu Rubro",
		"arte": "res://art/world_maps_conceitos/v1/04-caldeiras-do-veu-rubro.png",
		"castelo": "bastiao_fornalhas"},
]

## --- Meios de travessia -------------------------------------------------
##
## `a_pe` é o único que ninguém precisa ganhar. Os outros são destravados
## VENCENDO um campo, e a escolha de qual campo é o coração do desenho: se o
## meio que abre uma região só puder ser ganho DENTRO dela, o mundo tranca.
## `CenariosTests` cobra isso — ver o teste da trava.
##
## As três passagens são as fronteiras entre macrobiomas: cada uma se ganha no
## trono do castelo da região anterior.
const MEIOS := {
	"a_pe": {
		"nome": "A pé",
		"ganha_em": "",
		"descricao": "Estrada e trilha. Não custa nada além do tempo.",
	},
	"barca": {
		"nome": "Barca",
		"ganha_em": "porto",
		"descricao": "Casco raso, para costa e caverna de maré.",
	},
	"passagem_ambar": {
		"nome": "Salvo-conduto da Vigília Verde",
		"ganha_em": "patio",
		"descricao": "Com o castelo caído, a estrada para o deserto abre.",
	},
	"passagem_fiordes": {
		"nome": "Selo do Sol de Bronze",
		"ganha_em": "salao",
		"descricao": "O palácio vencido libera a rota das caravanas para o norte.",
	},
	"passagem_caldeiras": {
		"nome": "Chave do Mosteiro da Aurora",
		"ganha_em": "geleira",
		"descricao": "O mosteiro guardava a única descida para as caldeiras.",
	},
}

## --- Regiões ------------------------------------------------------------
##
## Cada lugar marcado numa das quatro pinturas. `bioma` diz em qual; `pos` é a
## posição na PINTURA, de 0 a 1 em cada eixo (a arte é 1448×1086), medida
## olhando o desenho: o ponto cai em cima da vila, do castelo ou da entrada.
## `tipo` é "vila", "castelo" ou "dungeon" e só muda o marcador.
##
## `campos` são os ids de `TerrainMaps` que acontecem ali. Os vinte campos que
## já existiam foram distribuídos pelo que cada um é: o porto no porto, a
## cripta na necrópole, a mina na forja sob a geleira.
##
## `vila` é o povoado por onde se anda (ver `Vilas`). Desde 16/09/2026 as 16 vilas
## pintadas têm o seu; castelo e dungeon não têm, e o teste cobra as duas coisas.
##
## A regra dura continua: **a região de INICIO tem de ter vila.**
const REGIOES := {
	## Costa de Valeclaro
	"porto_das_velas": {
		"nome": "Porto das Velas", "bioma": "valeclaro", "tipo": "vila",
		"descricao": "Onde o grupo desembarca: píeres, barcos e o farol no promontório.",
		"pos": Vector2(0.20, 0.72), "campos": ["porto"],
		"vila": {"id": "selane_docas", "nome": "Porto das Velas", "porte": "cidade",
			"descricao": "O primeiro chão firme. Cheira a maresia e a corda molhada."},
	},
	"campina_do_sol": {
		"nome": "Campina do Sol", "bioma": "valeclaro", "tipo": "vila",
		"descricao": "Vila agrícola entre plantações e cercas, no meio da estrada.",
		"pos": Vector2(0.57, 0.70), "campos": ["estrada"],
		"vila": {"id": "ravena_praca", "nome": "Campina do Sol", "porte": "vila",
			"descricao": "Um poço, uma forja e a última porta que se abre à noite."},
	},
	"pomar_alto": {
		"nome": "Pomar Alto", "bioma": "valeclaro", "tipo": "vila",
		"descricao": "Casas entre pomares, no terraço que a floresta protege.",
		"pos": Vector2(0.30, 0.29), "campos": ["mata"],
		"vila": {"id": "pomar_alto", "nome": "Pomar Alto", "porte": "vila",
			"descricao": "Casas entre as árvores de fruta, no terraço que a floresta protege."},
	},
	"aguas_claras": {
		"nome": "Águas Claras", "bioma": "valeclaro", "tipo": "vila",
		"descricao": "O moinho na beira do rio, junto da ponte.",
		"pos": Vector2(0.84, 0.48), "campos": ["clareira"],
		"vila": {"id": "aguas_claras", "nome": "Águas Claras", "porte": "vila",
			"descricao": "O moinho na beira do rio, junto da ponte."},
	},
	"vigilia_verde": {
		"nome": "Castelo da Vigília Verde", "bioma": "valeclaro", "tipo": "castelo",
		"descricao": "Muralhas curvas no patamar mais alto. Cai, e o deserto abre.",
		"pos": Vector2(0.55, 0.15), "campos": ["muralha", "patio"],
	},
	"santuario_raizes": {
		"nome": "Santuário das Raízes", "bioma": "valeclaro", "tipo": "dungeon",
		"descricao": "Ruínas abertas em volta de uma árvore e das nascentes.",
		"pos": Vector2(0.19, 0.07), "campos": ["vaelthar"],
	},
	"observatorio_mares": {
		"nome": "Observatório das Marés Afogadas", "bioma": "valeclaro", "tipo": "dungeon",
		"descricao": "Área opcional. Só se chega de barca, pela caverna do mar.",
		"pos": Vector2(0.90, 0.80), "campos": ["mareviva"],
	},

	## Escarpas de Âmbar
	"oasis_tamara": {
		"nome": "Oásis de Tamara", "bioma": "ambar", "tipo": "vila",
		"descricao": "Casas baixas em volta da lagoa. A parada mais acolhedora da travessia.",
		"pos": Vector2(0.14, 0.64), "campos": ["vila"],
		"vila": {"id": "oasis_tamara", "nome": "Oásis de Tamara", "porte": "vila",
			"descricao": "Casas baixas em volta da lagoa. A parada mais acolhedora da travessia."},
	},
	"pedra_clara": {
		"nome": "Pedra Clara", "bioma": "ambar", "tipo": "vila",
		"descricao": "A vila da pedreira, com o guindaste e as rampas de trabalho.",
		"pos": Vector2(0.14, 0.18), "campos": ["escarpa"],
		"vila": {"id": "pedra_clara", "nome": "Pedra Clara", "porte": "posto",
			"descricao": "A vila da pedreira, com o guindaste e as rampas de trabalho."},
	},
	"terracos_nascente": {
		"nome": "Terraços da Nascente", "bioma": "ambar", "tipo": "vila",
		"descricao": "Hortas em patamares; quem controla a água controla a vila.",
		"pos": Vector2(0.54, 0.76), "campos": ["salina"],
		"vila": {"id": "terracos_nascente", "nome": "Terraços da Nascente", "porte": "vila",
			"descricao": "Hortas em patamares; quem controla a água controla a vila."},
	},
	"passo_caravanas": {
		"nome": "Passo das Caravanas", "bioma": "ambar", "tipo": "vila",
		"descricao": "Currais e comércio junto da ponte. Toda notícia passa aqui.",
		"pos": Vector2(0.88, 0.50), "campos": ["passo"],
		"vila": {"id": "marcos_posto", "nome": "Passo das Caravanas", "porte": "posto",
			"descricao": "Três casas e um mapa pregado na parede. Quem passa, passa aqui."},
	},
	"sol_de_bronze": {
		"nome": "Palácio do Sol de Bronze", "bioma": "ambar", "tipo": "castelo",
		"descricao": "Cúpulas de metal no platô. Cai, e a rota do norte abre.",
		"pos": Vector2(0.52, 0.14), "campos": ["jardim", "salao"],
	},
	"necropole_areias": {
		"nome": "Necrópole das Areias Cantantes", "bioma": "ambar", "tipo": "dungeon",
		"descricao": "Criptas, arquivo e um mecanismo solar escavados no cânion.",
		"pos": Vector2(0.89, 0.09), "campos": ["cripta"],
	},

	## Coroa dos Fiordes
	"porto_aurora": {
		"nome": "Porto da Aurora", "bioma": "fiordes", "tipo": "vila",
		"descricao": "Pescadores nas margens do fiorde que o degelo abriu.",
		"pos": Vector2(0.18, 0.70), "campos": ["doca"],
		"vila": {"id": "porto_aurora", "nome": "Porto da Aurora", "porte": "vila",
			"descricao": "Pescadores nas margens do fiorde que o degelo abriu."},
	},
	"pinho_branco": {
		"nome": "Pinho Branco", "bioma": "fiordes", "tipo": "vila",
		"descricao": "Casas de madeira entre coníferas e toras empilhadas.",
		"pos": Vector2(0.15, 0.13), "campos": ["pinhal"],
		"vila": {"id": "pinho_branco", "nome": "Pinho Branco", "porte": "posto",
			"descricao": "Casas de madeira entre coníferas e toras empilhadas."},
	},
	"aguas_bruma": {
		"nome": "Águas de Bruma", "bioma": "fiordes", "tipo": "vila",
		"descricao": "Pavilhões de banho em volta da fonte quente.",
		"pos": Vector2(0.60, 0.78), "campos": ["turfeira"],
		"vila": {"id": "aguas_bruma", "nome": "Águas de Bruma", "porte": "vila",
			"descricao": "Pavilhões de banho em volta da fonte quente."},
	},
	"veio_de_ferro": {
		"nome": "Veio de Ferro", "bioma": "fiordes", "tipo": "vila",
		"descricao": "Vila mineira sob o paredão, com a boca da mina aberta.",
		"pos": Vector2(0.84, 0.49), "campos": ["veio"],
		"vila": {"id": "corvan_bocamina", "nome": "Veio de Ferro", "porte": "vila",
			"descricao": "A vila cresceu na entrada e nunca decidiu se fica ou vai."},
	},
	"mosteiro_aurora": {
		"nome": "Mosteiro-Fortaleza da Aurora", "bioma": "fiordes", "tipo": "castelo",
		"descricao": "Torres de pedra sobre o gelo. Cai, e a descida às caldeiras abre.",
		"pos": Vector2(0.53, 0.18), "campos": ["geleira"],
	},
	"forja_geleira": {
		"nome": "Forja sob a Geleira", "bioma": "fiordes", "tipo": "dungeon",
		"descricao": "Plataformas, roda-d'água e fornalhas escondidas na montanha.",
		"pos": Vector2(0.92, 0.10), "campos": ["mina"],
	},

	## Caldeiras do Véu Rubro
	"enxofre_baixo": {
		"nome": "Enxofre Baixo", "bioma": "veu_rubro", "tipo": "vila",
		"descricao": "Comunidade mineira entre depósitos amarelos.",
		"pos": Vector2(0.20, 0.64), "campos": ["enxofre"],
		"vila": {"id": "enxofre_baixo", "nome": "Enxofre Baixo", "porte": "vila",
			"descricao": "Comunidade mineira entre depósitos amarelos."},
	},
	"terracos_cinza": {
		"nome": "Terraços da Cinza", "bioma": "veu_rubro", "tipo": "vila",
		"descricao": "Plantações em solo vulcânico, protegidas pelos patamares.",
		"pos": Vector2(0.51, 0.10), "campos": ["terracos"],
		"vila": {"id": "terracos_cinza", "nome": "Terraços da Cinza", "porte": "posto",
			"descricao": "Plantações em solo vulcânico, protegidas pelos patamares."},
	},
	"lago_de_vidro": {
		"nome": "Lago de Vidro", "bioma": "veu_rubro", "tipo": "vila",
		"descricao": "Vidreiros na beira da cratera de água escura.",
		"pos": Vector2(0.57, 0.80), "campos": ["vidro"],
		"vila": {"id": "lago_de_vidro", "nome": "Lago de Vidro", "porte": "vila",
			"descricao": "Vidreiros na beira da cratera de água escura."},
	},
	"sentinela_rubra": {
		"nome": "Sentinela Rubra", "bioma": "veu_rubro", "tipo": "vila",
		"descricao": "A torre no cume que vigia a caldeira e os caminhos.",
		"pos": Vector2(0.90, 0.07), "campos": ["sentinela"],
		"vila": {"id": "kernvalt_guarda", "nome": "Sentinela Rubra", "porte": "posto",
			"descricao": "Quatro soldados e um fogo que não pode apagar."},
	},
	"bastiao_fornalhas": {
		"nome": "Bastião das Fornalhas", "bioma": "veu_rubro", "tipo": "castelo",
		"descricao": "Chaminés e cobre sobre o basalto. O fim da estrada.",
		"pos": Vector2(0.83, 0.38), "campos": ["caldeira"],
	},
	"cidadela_cinza": {
		"nome": "Cidadela do Coração de Cinza", "bioma": "veu_rubro", "tipo": "dungeon",
		"descricao": "Quartéis, prisão e sala de comando atrás do portão negro.",
		"pos": Vector2(0.23, 0.33), "campos": ["covil"],
	},
}

## Onde a campanha começa.
const INICIO := "porto_das_velas"

## --- Rotas --------------------------------------------------------------
##
## Cada rota é de mão dupla: declarar `a → b` já permite voltar. Dentro de um
## macrobioma as rotas seguem as estradas pintadas; entre macrobiomas há uma
## rota só, do castelo de um para a primeira vila do outro, e ela pede a
## passagem ganha naquele castelo.
##
## `custo` é em PROVISÕES. Ver `ProgressoMundo` para o porquê de a provisão não
## morar no `Inventory`.
const ROTAS := [
	## Costa de Valeclaro
	{"de": "porto_das_velas", "para": "campina_do_sol", "meio": "a_pe", "custo": 1,
		"nome": "Caminho da enseada"},
	{"de": "campina_do_sol", "para": "aguas_claras", "meio": "a_pe", "custo": 1,
		"nome": "Ponte do moinho"},
	{"de": "campina_do_sol", "para": "pomar_alto", "meio": "a_pe", "custo": 2,
		"nome": "Ponte velha"},
	{"de": "pomar_alto", "para": "santuario_raizes", "meio": "a_pe", "custo": 2,
		"nome": "Escadaria das raízes"},
	{"de": "pomar_alto", "para": "vigilia_verde", "meio": "a_pe", "custo": 2,
		"nome": "Subida do castelo"},
	{"de": "aguas_claras", "para": "vigilia_verde", "meio": "a_pe", "custo": 2,
		"nome": "Trilha da cachoeira"},
	{"de": "porto_das_velas", "para": "observatorio_mares", "meio": "barca", "custo": 3,
		"nome": "Costa de maré"},
	## Fronteira: Valeclaro → Âmbar
	{"de": "vigilia_verde", "para": "oasis_tamara", "meio": "passagem_ambar", "custo": 3,
		"nome": "Estrada das dunas"},
	## Escarpas de Âmbar
	{"de": "oasis_tamara", "para": "pedra_clara", "meio": "a_pe", "custo": 2,
		"nome": "Trilha da pedreira"},
	{"de": "oasis_tamara", "para": "terracos_nascente", "meio": "a_pe", "custo": 2,
		"nome": "Descida dos canais"},
	{"de": "pedra_clara", "para": "sol_de_bronze", "meio": "a_pe", "custo": 2,
		"nome": "Escadaria do platô"},
	{"de": "terracos_nascente", "para": "passo_caravanas", "meio": "a_pe", "custo": 2,
		"nome": "Aqueduto"},
	{"de": "passo_caravanas", "para": "sol_de_bronze", "meio": "a_pe", "custo": 2,
		"nome": "Ponte das caravanas"},
	{"de": "passo_caravanas", "para": "necropole_areias", "meio": "a_pe", "custo": 3,
		"nome": "Fenda do cânion"},
	## Fronteira: Âmbar → Fiordes
	{"de": "sol_de_bronze", "para": "porto_aurora", "meio": "passagem_fiordes", "custo": 3,
		"nome": "Rota do norte"},
	## Coroa dos Fiordes
	{"de": "porto_aurora", "para": "aguas_bruma", "meio": "a_pe", "custo": 1,
		"nome": "Ponte do fiorde"},
	{"de": "aguas_bruma", "para": "pinho_branco", "meio": "a_pe", "custo": 2,
		"nome": "Estrada dos pinhos"},
	{"de": "aguas_bruma", "para": "veio_de_ferro", "meio": "a_pe", "custo": 2,
		"nome": "Trilha da mina"},
	{"de": "pinho_branco", "para": "mosteiro_aurora", "meio": "a_pe", "custo": 2,
		"nome": "Ponte de pedra"},
	{"de": "veio_de_ferro", "para": "mosteiro_aurora", "meio": "a_pe", "custo": 2,
		"nome": "Escadaria do mosteiro"},
	{"de": "veio_de_ferro", "para": "forja_geleira", "meio": "a_pe", "custo": 2,
		"nome": "Trilha do paredão"},
	## Fronteira: Fiordes → Véu Rubro
	{"de": "mosteiro_aurora", "para": "enxofre_baixo", "meio": "passagem_caldeiras", "custo": 3,
		"nome": "Descida das cinzas"},
	## Caldeiras do Véu Rubro
	{"de": "enxofre_baixo", "para": "cidadela_cinza", "meio": "a_pe", "custo": 2,
		"nome": "Portão negro"},
	{"de": "enxofre_baixo", "para": "lago_de_vidro", "meio": "a_pe", "custo": 2,
		"nome": "Ponte da lava"},
	{"de": "cidadela_cinza", "para": "terracos_cinza", "meio": "a_pe", "custo": 2,
		"nome": "Ponte do vulcão"},
	{"de": "lago_de_vidro", "para": "bastiao_fornalhas", "meio": "a_pe", "custo": 2,
		"nome": "Rampa das fornalhas"},
	{"de": "terracos_cinza", "para": "sentinela_rubra", "meio": "a_pe", "custo": 2,
		"nome": "Crista da torre"},
	{"de": "sentinela_rubra", "para": "bastiao_fornalhas", "meio": "a_pe", "custo": 2,
		"nome": "Caminho do cume"},
]


## --- Macrobiomas: consultas ----------------------------------------------

## O macrobioma de uma região, ou "" se ela não existir.
static func bioma_de(regiao: String) -> String:
	return String(REGIOES.get(regiao, {}).get("bioma", ""))


## O dicionário do macrobioma, ou vazio.
static func macrobioma(id: String) -> Dictionary:
	for m: Dictionary in MACROBIOMAS:
		if String(m["id"]) == id:
			return m
	return {}


## As regiões de um macrobioma, na ordem da tabela.
static func regioes_do_bioma(id: String) -> Array[String]:
	var saida: Array[String] = []
	for r: String in REGIOES:
		if String(REGIOES[r].get("bioma", "")) == id:
			saida.append(r)
	return saida


## --- Consultas ----------------------------------------------------------

static func existe(regiao: String) -> bool:
	return REGIOES.has(regiao)


static func regiao_do_campo(campo: String) -> String:
	for id: String in REGIOES:
		if (REGIOES[id]["campos"] as Array).has(campo):
			return id
	return ""


## --- Vilas ----------------------------------------------------------------

## Esta região tem povoado?
static func tem_vila(regiao: String) -> bool:
	return REGIOES.get(regiao, {}).has("vila")


## A vila desta região, ou dicionário vazio. Nunca devolve `null`: quem
## pergunta é a tela, e uma tela que precisa checar `null` antes de ler um nome
## é uma tela que um dia esquece de checar.
static func vila_de(regiao: String) -> Dictionary:
	return REGIOES.get(regiao, {}).get("vila", {})


## A região a que uma vila pertence, pelo id dela. "" se não existir.
##
## Existe porque o caminho de volta é o que a cena precisa: a vila sabe o
## próprio id, e sair dela é voltar para a região — sem isto cada tela guardaria
## de onde veio, e duas cópias da mesma informação acabam discordando.
static func regiao_da_vila(id_vila: String) -> String:
	for id: String in REGIOES:
		if String(vila_de(id).get("id", "")) == id_vila:
			return id
	return ""


## Todos os ids de vila, na ordem da tabela.
static func vilas() -> Array[String]:
	var saida: Array[String] = []
	for id: String in REGIOES:
		if tem_vila(id):
			saida.append(String(REGIOES[id]["vila"]["id"]))
	return saida


## As rotas que saem desta região, nos dois sentidos.
static func rotas_de(regiao: String) -> Array:
	var saida: Array = []
	for r: Dictionary in ROTAS:
		if r["de"] == regiao:
			saida.append({"para": r["para"], "meio": r["meio"],
				"custo": r["custo"], "nome": r["nome"]})
		elif r["para"] == regiao:
			saida.append({"para": r["de"], "meio": r["meio"],
				"custo": r["custo"], "nome": r["nome"]})
	return saida


## Que meios um grupo tem, dada a lista de campos que ele venceu.
static func meios_de(campos_vencidos: Array) -> Array[String]:
	var meios: Array[String] = ["a_pe"]
	for id: String in MEIOS:
		var exige := String(MEIOS[id]["ganha_em"])
		if exige != "" and campos_vencidos.has(exige):
			meios.append(id)
	return meios


## Todas as regiões que dá para alcançar a partir do INÍCIO, com estes meios.
##
## É a função que o teste da trava usa, e ela existe por isto: um mundo em que
## o meio que abre uma região só se ganha DENTRO dela está trancado, e trancado
## em silêncio — o jogo roda, a região existe, e ninguém nunca chega lá. Não há
## como perceber isso lendo a tabela de rotas; só percorrendo o grafo.
static func alcancaveis(campos_vencidos: Array, de := INICIO) -> Array[String]:
	var meios := meios_de(campos_vencidos)
	var vistas: Array[String] = [de]
	var fila: Array[String] = [de]
	while not fila.is_empty():
		var atual: String = fila.pop_front()
		for r: Dictionary in rotas_de(atual):
			if not meios.has(String(r["meio"])):
				continue
			var proxima := String(r["para"])
			if not vistas.has(proxima):
				vistas.append(proxima)
				fila.append(proxima)
	return vistas


## O mundo inteiro abre se o grupo vencer tudo que puder, repetidamente?
##
## Simula a campanha inteira: alcança o que dá, vence tudo que alcançou, e vê se
## isso abre mais. Para quando não abrir mais nada. Se sobrar região, há trava.
##
## Devolve as regiões que ficaram INALCANÇÁVEIS — vazio quer dizer mundo aberto.
static func regioes_trancadas() -> Array[String]:
	var vencidos: Array[String] = []
	var alcance: Array[String] = []
	while true:
		var agora := alcancaveis(vencidos)
		if agora.size() == alcance.size():
			break
		alcance = agora
		vencidos = []
		for regiao: String in alcance:
			for campo: String in REGIOES[regiao]["campos"]:
				vencidos.append(campo)
	var trancadas: Array[String] = []
	for id: String in REGIOES:
		if not alcance.has(id):
			trancadas.append(id)
	return trancadas
