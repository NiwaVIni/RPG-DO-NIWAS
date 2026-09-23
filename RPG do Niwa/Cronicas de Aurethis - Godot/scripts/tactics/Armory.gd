class_name Armory
extends RefCounted

## O arsenal: catálogo de armas equipáveis e as regras que as separam.
##
## Antes deste arquivo a arma de cada personagem era FIXA, escrita em
## `Identidades`. Lu nascia com lança e morreria com lança. Isso batia com a
## regra de que a identidade não muda, mas custava caro: equipar era a única
## decisão de RPG que o jogo ainda não deixava tomar, e duas builds diferentes
## do mesmo personagem saíam visualmente idênticas no tabuleiro.
##
## A divisão que resolve as duas coisas ao mesmo tempo:
##
##   * **identidade** (`Identidades`) — a arma com que a pessoa CHEGA, e para a
##     qual volta quando o jogador desequipa. Continua sendo dela.
##   * **arsenal** (aqui) — o que o jogador escolheu pôr na mão dela AGORA.
##
## Equipar não tem restrição de personagem, e é de propósito: as classes foram
## abolidas a pedido do cliente, então quem decide o papel é a build, não uma
## tabela dizendo que arqueiro não pega espada. Pôr um martelo na mão da
## curandeira é uma decisão ruim que o jogo permite — e que aparece na cara,
## porque o sprite muda junto.

## --- Orçamento ---------------------------------------------------------------
##
## Toda arma vale um número de PONTOS, e o número sai do grau. Sem isto o
## catálogo vira uma lista de números escolhidos por gosto, e a primeira arma
## que alguém acrescentar depois desequilibra tudo em silêncio.
##
##   grau 1 =  6 pontos    grau 3 = 18 pontos
##   grau 2 = 12 pontos    grau 4 = 20 pontos (rara: paga com defeito real)
##
## A conversão de cada ganho em pontos:
##
##   1 ponto  = +1 em atk, mat, def, mdf, agi ou luk
##   5 pontos = +1 de alcance   (alcance é o atributo mais forte de um jogo
##                               tático: bater sem ser batido não tem preço)
##   4 pontos = +1 de mobilidade
##
## Valor NEGATIVO devolve pontos, e é assim que o martelo pode bater tão forte.
## `_teste_orcamento_das_armas` percorre o catálogo conferindo a conta — se
## alguém acrescentar uma arma torta, a suíte reprova pelo id dela.
const PONTOS_POR_GRAU := {1: 6, 2: 12, 3: 18, 4: 20}
const PESO_ALCANCE := 5
const PESO_MOBILIDADE := 4
## Vida e ânima vêm em números maiores que o resto da ficha, então valem menos
## por unidade: 4 de vida ou 2 de ânima = 1 ponto. Só armadura e acessório
## mexem nelas.
const VIDA_POR_PONTO := 4
const ANIMA_POR_PONTO := 2

## Atributos que um equipamento pode mexer. Nenhum é novo: são os mesmos da
## ficha, mais alcance e mobilidade. Regra do cliente — não inventar atributo.
const CAMPOS := ["mhp", "mmp", "atk", "mat", "def", "mdf", "agi", "luk", "alcance", "mobilidade"]

## Os nomes que o jogador lê. Combinam com os já usados na rede de progressão —
## ninguém deveria ter de aprender que "atk" e "Golpe" são a mesma coisa
## dependendo da tela em que está.
const ROTULOS := {
	"mhp": "Vida", "mmp": "Ânima",
	"atk": "Golpe", "mat": "Dom", "def": "Guarda", "mdf": "Ânimo",
	"agi": "Rapidez", "luk": "Sorte", "alcance": "Alcance", "mobilidade": "Passo",
}


## --- Catálogo ----------------------------------------------------------------
##
## `visual` é a etiqueta da arma na mão (`u.arma`). Até 13/09/2026 ela era o
## nome de um desenho em `SpriteFactory._arma`, e trocar de arma trocava o corpo
## por um boneco gerado. O cliente mandou eliminar os bonecos gerados de gente:
## herói só aparece com a arte desenhada, e a arma equipada muda a ficha e os
## números. Duas armas continuam sem compartilhar visual, porque a etiqueta é o
## que a ficha mostra.
const CATALOGO := {
	## --- Grau 1: o começo -----------------------------------------------------
	"espada_madeira": {
		"nome": "Espada de Madeira", "grau": 1, "tipo": "corte",
		"visual": "espada_madeira", "elemento": Elements.FISICO,
		"descricao": "Treino de pátio, gume lixado. Bate sem cortar, mas bate.",
		"atk": 4, "agi": 2,
	},
	"adaga": {
		"nome": "Adaga", "grau": 1, "tipo": "corte",
		"visual": "adaga", "elemento": Elements.FISICO,
		"descricao": "Curta e rápida. Vive do descuido do outro, não da força.",
		"atk": 2, "agi": 2, "luk": 2,
	},
	"arco_simples": {
		"nome": "Arco Simples", "grau": 1, "tipo": "distancia",
		"visual": "arco_simples", "elemento": Elements.FISICO,
		"descricao": "Vara curvada e corda de tripa. Alcança longe, fere pouco.",
		"atk": -4, "alcance": 2,
	},
	"pistola_sucata": {
		"nome": "Pistola de Sucata", "grau": 1, "tipo": "distancia",
		"visual": "pistola_sucata", "elemento": Elements.FISICO,
		"descricao": "Cano curto, cabo remendado e estampido seco. Alcança mais que lâmina, mas exige mira.",
		"atk": 1, "alcance": 1,
	},
	"cajado_aprendiz": {
		"nome": "Cajado de Aprendiz", "grau": 1, "tipo": "foco",
		"visual": "cajado_aprendiz", "elemento": Elements.ECO,
		"descricao": "Bastão sem pedra. Conduz o que já existe; não cria nada.",
		"mat": 4, "mdf": 2,
	},

	## --- Grau 2: o meio do caminho --------------------------------------------
	"espada_ferro": {
		"nome": "Espada de Ferro", "grau": 2, "tipo": "corte",
		"visual": "espada_ferro", "elemento": Elements.FISICO,
		"descricao": "Ferro batido, guarda em cruz. A arma sem defeito e sem graça.",
		"atk": 10, "def": 2,
	},
	"lanca_curta": {
		"nome": "Lança Curta", "grau": 2, "tipo": "perfuracao",
		"visual": "lanca_curta", "elemento": Elements.FISICO,
		"descricao": "Haste de um braço e meio. Chega a duas casas sem sair do lugar.",
		"atk": 7, "alcance": 1,
	},
	"machado_leve": {
		"nome": "Machado Leve", "grau": 2, "tipo": "corte",
		"visual": "machado_leve", "elemento": Elements.FISICO,
		"descricao": "Cabeça pequena, cabo comprido. Erra ou abre ao meio.",
		"atk": 9, "luk": 3,
	},
	"martelo_simples": {
		"nome": "Martelo Simples", "grau": 2, "tipo": "impacto",
		"visual": "martelo_simples", "elemento": Elements.TERRA,
		"descricao": "Ferramenta virada arma. Bate mais forte que tudo, e chega tarde.",
		"atk": 16, "agi": -4,
	},
	"arco_reforcado": {
		"nome": "Arco Reforçado", "grau": 2, "tipo": "distancia",
		"visual": "arco_reforcado", "elemento": Elements.FISICO,
		"descricao": "Lâminas de chifre coladas na madeira. O mesmo alcance, com peso.",
		"atk": 2, "alcance": 2,
	},
	"carabina_ferro": {
		"nome": "Carabina de Ferro", "grau": 2, "tipo": "distancia",
		"visual": "carabina_ferro", "elemento": Elements.FISICO,
		"descricao": "Arma longa de ferreiro, precisa das duas mãos e recompensa distância.",
		"atk": 5, "luk": 2, "alcance": 1,
	},
	"cajado_runico": {
		"nome": "Cajado Rúnico", "grau": 2, "tipo": "foco",
		"visual": "cajado_runico", "elemento": Elements.LUZ,
		"descricao": "Anéis gravados em volta de uma pedra acesa. Alcança o que se vê.",
		"mat": 7, "alcance": 1,
	},

	## --- Grau 3: a recompensa -------------------------------------------------
	"espada_longa": {
		"nome": "Espada Longa", "grau": 3, "tipo": "corte",
		"visual": "espada_longa", "elemento": Elements.FISICO,
		"descricao": "Duas mãos, um passo de alcance. Quem a carrega anda menos.",
		"atk": 16, "luk": 1, "alcance": 1, "mobilidade": -1,
	},

	## --- Grau 4: a rara do começo ---------------------------------------------
	##
	## Existe cedo de propósito: o cliente pediu "arma rara inicial". O perigo de
	## dar uma arma forte no começo é ela virar a única resposta certa, então esta
	## paga com a MOBILIDADE — num jogo tático, andar uma casa a menos é o custo
	## que mais se sente, e há builds inteiras para as quais ela é um mau negócio.
	## A segunda de grau 4, a Lâmina de Geada, é o oposto dela: não se acha nem
	## se compra — cai do último chefe.
	##
	## SÓ DE CHEFE (cliente, 22/09/2026): a Lâmina de Geada não está à venda em
	## balcão nenhum — cai da Ysbra e de mais ninguém. `so_de_chefe` tira o
	## preço (`Economia.preco` devolve 0) e fecha a porta da loja
	## (`Lojas.pode_vender`). É o que faz o chefe valer a ida.
	"lamina_de_geada": {
		"nome": "Lâmina de Geada", "grau": 4, "tipo": "corte",
		"visual": "lamina_de_geada", "elemento": Elements.GELO,
		"descricao": "Arrancada da boca da wyrm, e ainda fria. Corta fundo e pesa: quem a leva chega depois de todo mundo.",
		"atk": 14, "mat": 6, "agi": -5, "alcance": 1, "so_de_chefe": true,
	},
	"fio_de_aurethis": {
		"nome": "Fio de Aurethis", "grau": 4, "tipo": "corte",
		"visual": "fio_de_aurethis", "elemento": Elements.LUZ,
		"descricao": "Lâmina de vidro de rio, achada inteira. Corta carne e conjura junto — e pesa como se soubesse disso.",
		"atk": 9, "mat": 9, "luk": 6, "mobilidade": -1,
	},
}


## Ordem de exibição: por grau e, dentro do grau, pela ordem do catálogo.
## Posição estável é o que deixa o jogador decorar onde fica a arma que usa.
static func ids() -> Array[String]:
	var saida: Array[String] = []
	for g: int in [1, 2, 3, 4]:
		for id in CATALOGO.keys():
			if int((CATALOGO[id] as Dictionary).get("grau", 1)) == g:
				saida.append(String(id))
	return saida


## Só ARMA. Quem pergunta por arma na mão (`PartyLoadout.arma_de`) não pode
## aceitar uma armadura por engano; para qualquer equipamento, `existe`.
static func tem(id: String) -> bool:
	return CATALOGO.has(id)


## Arma, armadura ou acessório.
static func existe(id: String) -> bool:
	return CATALOGO.has(id) or VESTES.has(id)


static func info(id: String) -> Dictionary:
	if VESTES.has(id):
		return VESTES[id]
	return CATALOGO.get(id, {})


## Em que lugar do corpo isto vai. Vazio quando o id não existe.
static func slot(id: String) -> String:
	if CATALOGO.has(id):
		return ARMA
	if VESTES.has(id):
		return String((VESTES[id] as Dictionary).get("slot", ""))
	return ""


## Os ids de um slot, em ordem de grau. `ids()` continua sendo as armas.
static func ids_do_slot(qual: String) -> Array[String]:
	if qual == ARMA:
		return ids()
	var saida: Array[String] = []
	for g: int in [1, 2, 3, 4]:
		for id in VESTES.keys():
			var d: Dictionary = VESTES[id]
			if String(d.get("slot", "")) == qual and int(d.get("grau", 1)) == g:
				saida.append(String(id))
	return saida


## Todo equipamento, dos três slots.
static func todos() -> Array[String]:
	var saida: Array[String] = []
	for s: String in SLOTS:
		saida.append_array(ids_do_slot(s))
	return saida


static func nome(id: String) -> String:
	return String(info(id).get("nome", ""))


static func descricao(id: String) -> String:
	return String(info(id).get("descricao", ""))


static func grau(id: String) -> int:
	return int(info(id).get("grau", 0))


## O desenho que esta arma usa. Vazio quando o id não existe — e aí quem
## pergunta cai na arma de identidade, que é o comportamento certo para um save
## antigo citando arma que já saiu do catálogo.
static func visual(id: String) -> String:
	return String(info(id).get("visual", ""))


static func elemento(id: String) -> String:
	return String(info(id).get("elemento", Elements.FISICO))


static func modificador(id: String, campo: String) -> int:
	return int(info(id).get(campo, 0))


## Quanto esta arma custa no orçamento do grau dela. A conta vive aqui, e não
## dentro do teste, para haver um lugar só onde ela existe.
static func pontos(id: String) -> int:
	var d := info(id)
	if d.is_empty():
		return 0
	var total := 0
	for campo: String in CAMPOS:
		var v := int(d.get(campo, 0))
		match campo:
			"alcance":
				total += v * PESO_ALCANCE
			"mobilidade":
				total += v * PESO_MOBILIDADE
			"mhp":
				total += v / VIDA_POR_PONTO
			"mmp":
				total += v / ANIMA_POR_PONTO
			_:
				total += v
	return total


## Esta peça só cai de chefe? Então não tem preço e não entra em balcão.
static func so_de_chefe(id: String) -> bool:
	return bool(info(id).get("so_de_chefe", false))


static func orcamento(id: String) -> int:
	return int(PONTOS_POR_GRAU.get(grau(id), 6))


## A linha de ficha da arma, pronta para a tela: "+10 Golpe · +2 Guarda".
##
## Sai daqui e não da tela porque três telas mostram a mesma arma (preparação,
## acampamento e troca em campo) e três traduções da mesma tabela discordam.
static func resumo(id: String) -> String:
	var d := info(id)
	if d.is_empty():
		return ""
	var partes: Array[String] = []
	for campo: String in CAMPOS:
		var v := int(d.get(campo, 0))
		if v == 0:
			continue
		partes.append("%s%d %s" % ["+" if v > 0 else "", v, ROTULOS.get(campo, campo)])
	return " · ".join(partes) if not partes.is_empty() else "sem efeito"


## Como se chama, em palavras, cada desenho de arma PESSOAL.
##
## Existe porque a tela dizia "Arma de Lu · a que ela sempre carregou" —
## duas frases, nenhuma informação. O jogador precisa saber o que ela empunha
## para decidir se troca, e "lança" é exatamente o dado que faltava.
##
## Só as pessoais moram aqui; as equipáveis já têm nome no catálogo.
const NOMES_PESSOAIS := {
	"lanca": "Lança", "espada_curva": "Espada Curva", "martelo": "Martelo Pesado",
	"espada_longa": "Espada Longa", "adagas": "Par de Adagas",
	"cajado_luz": "Cajado de Luz", "tridente": "Tridente", "escudo": "Escudo",
	"machado": "Machado de Guerra", "arco": "Arco", "cajado_brasa": "Cajado de Brasa",
	"pistola": "Pistola", "rifle": "Rifle",
	"harpa": "Harpa", "violao": "Violão", "livro": "Grimório", "foice": "Foice",
	"chicote": "Chicote", "cajado_torto": "Cajado Torto", "punhos": "Punhos",
	"sabre": "Sabre", "rapieira": "Rapieira", "florete": "Florete",
	"lamina_negra": "Lâmina Negra", "espada_ferro": "Espada de Ferro",
	"megafone": "Megafone de Orador",
	"katana": "Katana",
	"frascos": "Frascos de Arremesso",
}


## O nome em palavras de um DESENHO de arma, equipável ou pessoal.
static func nome_do_desenho(desenho: String) -> String:
	if NOMES_PESSOAIS.has(desenho):
		return String(NOMES_PESSOAIS[desenho])
	for id in CATALOGO.keys():
		if visual(String(id)) == desenho:
			return nome(String(id))
	return desenho


## O arsenal com que o jogador começa.
##
## Uma de cada grau 1 em quantidade para todo mundo poder equipar alguém, as de
## grau 2 contadas, e UMA rara. É o suficiente para a decisão existir — dar o
## catálogo inteiro faria cada personagem receber a melhor arma da função dele
## e a escolha desapareceria antes de acontecer.
static func inicial() -> Dictionary:
	return {
		"espada_madeira": 3, "adaga": 2, "arco_simples": 2,
		"pistola_sucata": 2, "cajado_aprendiz": 2,
		"espada_ferro": 2, "lanca_curta": 1, "machado_leve": 1,
		"martelo_simples": 1, "arco_reforcado": 1, "carabina_ferro": 1,
		"cajado_runico": 1,
		"espada_longa": 1,
		"fio_de_aurethis": 1,
		## Armadura e acessório: só o grau 1, e pouco. O resto vem das lojas
		## (`Economia.PRECOS`) — um baú cheio de cota de malha no começo faria
		## a primeira loja não ter o que vender.
		"gibao_de_couro": 2, "tunica_de_linho": 2,
		"anel_de_cobre": 1, "amuleto_de_osso": 1,
	}


## --- Armadura e acessório ----------------------------------------------------
##
## Cliente, 22/09/2026: cada herói tem três lugares — Arma, Armadura e
## Acessório. A arma continua em `CATALOGO` (e `ids()` continua sendo só arma,
## porque só ela tem etiqueta de desenho); armadura e acessório moram aqui, na
## mesma régua de pontos por grau. Armadura segura (Guarda, Ânimo, Vida,
## Ânima); acessório ajeita o que falta (Sorte, Rapidez, Passo, Dom). Nenhum
## muda o sprite, só a ficha — a mesma regra das armas desde 13/09/2026.
const ARMA := "arma"
const ARMADURA := "armadura"
const ACESSORIO := "acessorio"
const SLOTS := [ARMA, ARMADURA, ACESSORIO]
const NOMES_DE_SLOT := {ARMA: "Arma", ARMADURA: "Armadura", ACESSORIO: "Acessório"}

const VESTES := {
	"gibao_de_couro": {
		"nome": "Gibão de Couro", "grau": 1, "slot": ARMADURA,
		"descricao": "Couro cru costurado em camadas. Segura o corte raso e mais nada.",
		"def": 4, "mhp": 8,
	},
	"tunica_de_linho": {
		"nome": "Túnica de Linho", "grau": 1, "slot": ARMADURA,
		"descricao": "Leve, benzida no santuário. Não para lâmina; para o resto.",
		"mdf": 4, "mmp": 4,
	},
	"cota_de_malha": {
		"nome": "Cota de Malha", "grau": 2, "slot": ARMADURA,
		"descricao": "Anéis de ferro trançados. Pesa no ombro e fecha a guarda.",
		"def": 8, "mhp": 16,
	},
	"manto_de_eco": {
		"nome": "Manto de Eco", "grau": 2, "slot": ARMADURA,
		"descricao": "Tecido que devolve o som. A magia alheia chega abafada.",
		"mdf": 8, "mmp": 8,
	},
	"couraca_de_placas": {
		"nome": "Couraça de Placas", "grau": 3, "slot": ARMADURA,
		"descricao": "Placas batidas a frio. Quase nada passa, e quem veste chega por último.",
		"def": 14, "mhp": 24, "agi": -2,
	},
	"anel_de_cobre": {
		"nome": "Anel de Cobre", "grau": 1, "slot": ACESSORIO,
		"descricao": "Achado no cais. Dizem que dá sorte; ao menos não atrapalha a mão.",
		"luk": 3, "agi": 3,
	},
	"amuleto_de_osso": {
		"nome": "Amuleto de Osso", "grau": 1, "slot": ACESSORIO,
		"descricao": "Um dente de fera num cordão. Aguenta um pouco de tudo.",
		"def": 3, "mdf": 3,
	},
	"bota_de_estrada": {
		"nome": "Bota de Estrada", "grau": 2, "slot": ACESSORIO,
		"descricao": "Sola dupla e cano alto. Um passo a mais antes do cansaço.",
		"agi": 8, "mobilidade": 1,
	},
	"coroa_afogada": {
		"nome": "Coroa Afogada", "grau": 3, "slot": ACESSORIO,
		"descricao": "A coroa que a maré levou, na cabeça de quem a trouxe de volta. Pesada de sal e de história.",
		"mdf": 8, "mhp": 24, "luk": 4, "so_de_chefe": true,
	},
	"broche_de_foco": {
		"nome": "Broche de Foco", "grau": 2, "slot": ACESSORIO,
		"descricao": "Uma pedra clara presa no peito. Segura o fôlego de quem conjura.",
		"mat": 6, "mmp": 12,
	},
}
