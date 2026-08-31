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

## --- Meios de travessia -------------------------------------------------
##
## `a_pe` é o único que ninguém precisa ganhar. Os outros três são destravados
## VENCENDO um campo, e a escolha de qual campo é o coração do desenho: se o
## meio que abre uma região só puder ser ganho DENTRO dela, o mundo tranca.
## `CenariosTests` cobra isso — ver o teste da trava.
const MEIOS := {
	"a_pe": {
		"nome": "A pé",
		"ganha_em": "",
		"descricao": "Estrada e trilha. Não custa nada além do tempo.",
	},
	"barca": {
		"nome": "Barca",
		"ganha_em": "porto",
		"descricao": "Casco raso, para água parada e canal de maré.",
	},
	"corda": {
		"nome": "Corda e cravo",
		"ganha_em": "escarpa",
		"descricao": "O que separa uma encosta de um paredão.",
	},
	"tunel": {
		"nome": "Lanterna de mina",
		"ganha_em": "cripta",
		"descricao": "Sem ela, um túnel é um buraco.",
	},
}

## --- Regiões ------------------------------------------------------------
##
## `pos` é a coordenada no desenho do mapa-múndi, em casas de uma grade de
## 12×8. Fica aqui, e não na tela, pelo mesmo motivo que o bioma fica no mapa e
## não no construtor: quem sabe que Kernvalt é ao norte é a geografia, e a tela
## só sabe desenhar pontos e linhas.
##
## `campos` são os ids de `TerrainMaps` que acontecem ali. Uma região com mais
## de um campo é uma região com mais de uma batalha — é assim que o castelo tem
## cinco e a estrada tem um.
##
## `vila` é opcional, e **a maior parte das regiões não tem uma**. Isso é
## desenho e não pendência: um povoado dentro da caldeira de Vurn, ou no
## castelo que é o alvo da campanha, contaria uma história que a descrição da
## própria região desmente. Pôr vila nas doze deixaria o mapa uniforme, e mapa
## uniforme é mapa sem geografia — o que faz Ravena valer a parada é justamente
## não haver outra depois dela.
##
## Onde existe, ela é `{"id", "nome", "porte", "descricao"}`. `porte` é
## "posto" | "vila" | "cidade", e é geografia e não interface: quantas pessoas
## moram ali é o que decide quantos NPCs cabem, e essa conta é da Divisão 4.
##
## A regra dura: **a região de INICIO tem de ter vila.** Sem isso o recurso
## existe e o jogador só descobre horas depois, que é o mesmo que não existir —
## a lição que este projeto já pagou duas vezes.
const REGIOES := {
	"selane": {
		"nome": "Porto de Selane",
		"descricao": "Onde o grupo desembarca, e a única saída é para dentro.",
		"pos": Vector2i(1, 6), "campos": ["porto"],
		"vila": {"id": "selane_docas", "nome": "Docas de Selane", "porte": "cidade",
			"descricao": "O primeiro chão firme. Cheira a maresia e a corda molhada."},
	},
	"ravena": {
		"nome": "Vila de Ravena",
		"descricao": "A última vila com gente antes do interior.",
		"pos": Vector2i(3, 5), "campos": ["vila"],
		"vila": {"id": "ravena_praca", "nome": "Praça de Ravena", "porte": "vila",
			"descricao": "Um poço, uma forja e a última porta que se abre à noite."},
	},
	"marcos": {
		"nome": "Estrada dos Marcos",
		"descricao": "O cruzamento de tudo. Daqui se vai para os dois lados.",
		"pos": Vector2i(5, 5), "campos": ["estrada"],
		"vila": {"id": "marcos_posto", "nome": "Posto dos Marcos", "porte": "posto",
			"descricao": "Três casas e um mapa pregado na parede. Quem passa, passa aqui."},
	},
	"vaelthar": {
		"nome": "Ruínas de Vaelthar",
		"descricao": "O santuário resistiu; o pátio, não.",
		"pos": Vector2i(4, 3), "campos": ["vaelthar"],
	},
	"elden": {
		"nome": "Mata de Elden",
		"descricao": "Fechada o bastante para esconder duas batalhas.",
		"pos": Vector2i(7, 6), "campos": ["mata", "clareira"],
	},
	"mirelh": {
		"nome": "Turfeira de Mirelh",
		"descricao": "O chão respira. Atravessar custa o dobro.",
		"pos": Vector2i(9, 5), "campos": ["turfeira"],
	},
	"mareviva": {
		"nome": "Cisterna de Maréviva",
		"descricao": "A maré subiu por dentro da pedra e nunca mais desceu.",
		"pos": Vector2i(10, 7), "campos": ["mareviva"],
	},
	"ossos": {
		"nome": "Salina de Ossos",
		"descricao": "Branco de horizonte a horizonte.",
		"pos": Vector2i(2, 2), "campos": ["salina"],
	},
	"kernvalt": {
		"nome": "Passo de Kernvalt",
		"descricao": "A porta do norte, e a parede que olha para ela.",
		"pos": Vector2i(5, 1), "campos": ["passo", "escarpa"],
		"vila": {"id": "kernvalt_guarda", "nome": "Guarda de Kernvalt", "porte": "posto",
			"descricao": "Quatro soldados e um fogo que não pode apagar."},
	},
	"corvan": {
		"nome": "Minas de Corvan",
		"descricao": "Cavaram atrás de metal e acharam outra coisa.",
		"pos": Vector2i(8, 2), "campos": ["covil", "mina"],
		"vila": {"id": "corvan_bocamina", "nome": "Boca da Mina", "porte": "vila",
			"descricao": "A vila cresceu na entrada e nunca decidiu se fica ou vai."},
	},
	"aurethis": {
		"nome": "Castelo de Aurethis",
		"descricao": "Cinco campos dentro de um muro só.",
		"pos": Vector2i(7, 0), "campos": ["muralha", "patio", "jardim", "salao", "cripta"],
	},
	"vurn": {
		"nome": "Geleira e Caldeira de Vurn",
		"descricao": "O gelo por cima, o fogo por baixo. O fim da estrada.",
		"pos": Vector2i(10, 1), "campos": ["geleira", "caldeira"],
	},
}

## Onde a campanha começa.
const INICIO := "selane"

## --- Rotas --------------------------------------------------------------
##
## Cada rota é de mão dupla: declarar `selane → ravena` já permite voltar. Foi
## escolha, e a alternativa (rota de mão única) foi descartada porque um mundo
## em que se anda para um lado e não se volta precisa de aviso na tela, e aviso
## na tela é interface que este arquivo não deveria estar decidindo.
##
## `custo` é em PROVISÕES. Ver `ProgressoMundo` para o porquê de a provisão não
## morar no `Inventory`.
const ROTAS := [
	{"de": "selane", "para": "ravena", "meio": "a_pe", "custo": 1,
		"nome": "Caminho da enseada"},
	{"de": "ravena", "para": "marcos", "meio": "a_pe", "custo": 1,
		"nome": "Estrada da vila"},
	{"de": "marcos", "para": "vaelthar", "meio": "a_pe", "custo": 2,
		"nome": "Desvio das ruínas"},
	{"de": "marcos", "para": "elden", "meio": "a_pe", "custo": 2,
		"nome": "Beira da mata"},
	{"de": "vaelthar", "para": "ossos", "meio": "a_pe", "custo": 3,
		"nome": "Trilha do sal"},
	{"de": "ossos", "para": "kernvalt", "meio": "a_pe", "custo": 2,
		"nome": "Subida branca"},
	{"de": "elden", "para": "mirelh", "meio": "a_pe", "custo": 2,
		"nome": "Fundo da mata"},
	## A partir daqui o mundo cobra um meio.
	{"de": "mirelh", "para": "mareviva", "meio": "barca", "custo": 2,
		"nome": "Canal da turfa"},
	{"de": "selane", "para": "mareviva", "meio": "barca", "custo": 3,
		"nome": "Costa de maré"},
	{"de": "kernvalt", "para": "aurethis", "meio": "corda", "custo": 3,
		"nome": "Paredão do castelo"},
	{"de": "aurethis", "para": "corvan", "meio": "tunel", "custo": 2,
		"nome": "Galeria da cripta"},
	{"de": "corvan", "para": "vurn", "meio": "tunel", "custo": 3,
		"nome": "Veio profundo"},
	{"de": "aurethis", "para": "vurn", "meio": "corda", "custo": 4,
		"nome": "Crista da geleira"},
]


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
