class_name Lojas
extends RefCounted

## O que se compra nas vilas, e por quanto.
##
## A loja mora num MORADOR, e nao numa casa: o lojista e um NPC de `Vilas` com a
## chave `loja`, que lista o que ele vende. Falar com ele abre a conversa e,
## quando ela termina, o balcao. Assim a loja anda pelo mesmo caminho da fala —
## a mesma tecla, a mesma casa da frente — e nao ha um segundo jeito de interagir.
##
## ## O que se vende, e o que mudou em 23/09/2026
##
## Ate aqui o balcao nao vendia NADA que curasse HP: so o Reger curava (ADR-018).
## O cliente reabriu isso (ADR-024): item pode curar, desde que cure sempre menos
## que a magia do mesmo nivel de acesso — a regua vive em `Inventory` e a suite a
## cobra. Entao a Erva de Vaelthar voltou ao balcao, agora curando 28 em vez de
## 90. O que continua fora e o que nao tem preco (`Economia.preco` igual a zero)
## e a peca que so cai de chefe (`Armory.so_de_chefe`).
##
## ## Para onde vai o que se compra
##
## Provisao vai para `ProgressoMundo.provisoes`, que ja existia. Item vai para
## `ProgressoMundo.bolsa`, que e salva junto. E a bolsa salva CHEGA A BATALHA:
## `TacticsScene._montar_batalha` monta o inventario com
## `ProgressoMundo.bolsa_de_batalha()` (a `Inventory.inicial` mais o comprado, e
## a provisao virando frasco), e `_ao_fim` devolve o que sobrou com
## `acertar_bolsa()`. Medido de ponta a ponta em
## `tools/ConfereBolsaNaBatalha.gd`: comprar, entrar, gastar e voltar.
##
## Ate 02/10/2026 este paragrafo dizia que a batalha montava a propria bolsa e
## que ligar as duas coisas "era o proximo passo" — e isso ja tinha sido feito ha
## tempo. O comentario velho sobreviveu ao codigo que ele descrevia e foi lido
## como se fosse verdade: um diretor escreveu, com base nele, uma tarefa de
## conserto no briefing de um setor inteiro, para religar o que ja estava ligado.
## Comentario que mente custa mais caro que comentario nenhum, porque ninguem
## desconfia dele; fica registrado aqui para o proximo entender por que este
## trecho agora cita a funcao e a medicao, e nao uma intencao.

const PROVISAO := "provisao"

## O preco mora em `Economia`, num lugar so para o jogo inteiro (cliente,
## 22/09/2026). Aqui ficou so a regra de quem pode estar num balcao.
static func existe(item: String) -> bool:
	return Economia.preco(item) > 0 and pode_vender(item)


## Se este item pode estar num balcao. Provisao e esfera sempre; equipamento
## sempre; item de batalha so se nao curar HP.
static func pode_vender(item: String) -> bool:
	if item == PROVISAO or Esferas.eh_esfera(item):
		return true
	if Armory.existe(item):
		return not Armory.so_de_chefe(item)
	## Item de cura voltou a poder ser vendido em 23/09/2026 (ADR-024). Quem
	## cobra o equilibrio agora nao e esta porta, e sim a regua de
	## `Inventory.FRACAO_DA_MAGIA`.
	return Inventory.CATALOGO.has(item)


static func preco(item: String) -> int:
	return Economia.preco(item)


static func nome(item: String) -> String:
	return Economia.nome(item)


static func descricao(item: String) -> String:
	return Economia.descricao(item)


## Quanto o grupo ja tem deste item.
static func quantos(p: ProgressoMundo, item: String) -> int:
	if item == PROVISAO:
		return p.provisoes
	if Esferas.eh_esfera(item):
		return Esferas.quantas(p.esferas_compradas, item)
	if Armory.existe(item):
		return int(p.compras_de_equipamento.get(item, 0))
	return int(p.bolsa.get(item, 0))


## Compra UM. Devolve "" quando deu certo, ou o motivo escrito para o jogador.
## O motivo e texto e nao codigo porque o unico lugar que o le e o balcao.
static func comprar(p: ProgressoMundo, item: String) -> String:
	if p == null or not existe(item):
		return "Isso não está à venda."
	var custo := preco(item)
	if p.moedas < custo:
		return "Faltam %s." % Economia.quanto(custo - p.moedas)
	var motivo := _guardar(p, item)
	if motivo != "":
		return motivo
	p.moedas -= custo
	return ""


## Poe o que foi comprado onde ele mora. Devolve o motivo da recusa, ou "".
##
## Cada coisa vai para um lugar diferente, e e de proposito: provisao e do
## mapa, item e da bolsa de batalha, esfera e da rede e equipamento e do bau.
## Misturar os quatro num dicionario so faria a esfera aparecer no menu de item
## no meio do combate.
static func _guardar(p: ProgressoMundo, item: String) -> String:
	if item == PROVISAO:
		if p.provisoes >= ProgressoMundo.PROVISAO_MAXIMA:
			return "Não cabe mais provisão."
		p.provisoes += 1
		return ""
	if Esferas.eh_esfera(item):
		Esferas.guardar(p.esferas_compradas, item)
		return ""
	if Armory.existe(item):
		p.compras_de_equipamento[item] = int(p.compras_de_equipamento.get(item, 0)) + 1
		return ""
	if quantos(p, item) >= ProgressoMundo.BOLSA_MAXIMA_POR_ITEM:
		return "A bolsa não leva mais disso."
	p.bolsa[item] = quantos(p, item) + 1
	return ""


## --- A loja de cada cidade ---------------------------------------------------
##
## Cliente, 22/09/2026: as lojas são POR CIDADE, com estoque e preço
## configuráveis. A tabela abaixo é esse lugar configurável, e cada linha é uma
## cidade de `Vilas.VILAS`.
##
##   nivel    — EM BRANCO de propósito (`NIVEL_A_DEFINIR`). O cliente ainda vai
##              dizer qual cidade é de começo e qual é de fim de jogo, e
##              escrever um palpite aqui seria decidir por ele o roteiro
##              inteiro: o balanço dos inimigos de uma região sai desse número.
##              Enquanto estiver em branco, TODA cidade vende o mesmo sortimento
##              de fundo (`ESTOQUE_COMUM`) — uniforme, que é o único jeito de
##              não escolher.
##   estoque  — item -> quantas há para vender. `ILIMITADO` (-1) é a prateleira
##              que nunca acaba (provisão e item de batalha); número fechado é
##              peça contada, e o que o grupo leva não volta (fica gravado em
##              `ProgressoMundo.comprados`).
##   precos   — preço só DESTA cidade. Vazio quer dizer "o da tabela geral",
##              que é `Economia.preco`.
const NIVEL_A_DEFINIR := -1
const ILIMITADO := -1

## O que todo balcão tem enquanto os níveis não existem: as esferas de atributo
## e o equipamento de grau 1. A esfera de habilidade NÃO está aqui — ela sai de
## chefe e de bicho raro, e pô-la no balcão de todas as cidades deixaria a
## técnica a uma ida à loja de distância.
const ESTOQUE_COMUM := {
	"erva_vaelthar": ILIMITADO,
	Esferas.FORCA: 5, Esferas.MAGIA: 5, Esferas.DEFESA: 5, Esferas.VELOCIDADE: 5,
	"gibao_de_couro": 2, "tunica_de_linho": 2,
	"anel_de_cobre": 2, "amuleto_de_osso": 2,
}

const POR_CIDADE := {
	"selane_docas": {"nivel": NIVEL_A_DEFINIR, "estoque": {"provisao": ILIMITADO, "essencia_clara": ILIMITADO, "pedra_brasa": ILIMITADO}, "precos": {}},
	"ravena_praca": {"nivel": NIVEL_A_DEFINIR, "estoque": {"provisao": ILIMITADO, "essencia_clara": ILIMITADO}, "precos": {}},
	"marcos_posto": {"nivel": NIVEL_A_DEFINIR, "estoque": {"provisao": ILIMITADO}, "precos": {}},
	"kernvalt_guarda": {"nivel": NIVEL_A_DEFINIR, "estoque": {"provisao": ILIMITADO, "pedra_brasa": ILIMITADO}, "precos": {}},
	"corvan_bocamina": {"nivel": NIVEL_A_DEFINIR, "estoque": {"provisao": ILIMITADO, "pedra_brasa": ILIMITADO}, "precos": {}},
	"pomar_alto": {"nivel": NIVEL_A_DEFINIR, "estoque": {"provisao": ILIMITADO, "essencia_clara": ILIMITADO}, "precos": {}},
	"aguas_claras": {"nivel": NIVEL_A_DEFINIR, "estoque": {"provisao": ILIMITADO, "essencia_clara": ILIMITADO}, "precos": {}},
	"oasis_tamara": {"nivel": NIVEL_A_DEFINIR, "estoque": {"provisao": ILIMITADO, "essencia_clara": ILIMITADO, "pedra_brasa": ILIMITADO}, "precos": {}},
	"pedra_clara": {"nivel": NIVEL_A_DEFINIR, "estoque": {"provisao": ILIMITADO}, "precos": {}},
	"terracos_nascente": {"nivel": NIVEL_A_DEFINIR, "estoque": {"provisao": ILIMITADO, "essencia_clara": ILIMITADO}, "precos": {}},
	"porto_aurora": {"nivel": NIVEL_A_DEFINIR, "estoque": {"provisao": ILIMITADO, "pedra_brasa": ILIMITADO}, "precos": {}},
	"pinho_branco": {"nivel": NIVEL_A_DEFINIR, "estoque": {"provisao": ILIMITADO}, "precos": {}},
	"aguas_bruma": {"nivel": NIVEL_A_DEFINIR, "estoque": {"provisao": ILIMITADO, "essencia_clara": ILIMITADO}, "precos": {}},
	"enxofre_baixo": {"nivel": NIVEL_A_DEFINIR, "estoque": {"essencia_clara": ILIMITADO, "pedra_brasa": ILIMITADO}, "precos": {}},
	"terracos_cinza": {"nivel": NIVEL_A_DEFINIR, "estoque": {"provisao": ILIMITADO, "pedra_brasa": ILIMITADO}, "precos": {}},
	"lago_de_vidro": {"nivel": NIVEL_A_DEFINIR, "estoque": {"provisao": ILIMITADO, "essencia_clara": ILIMITADO}, "precos": {}},
}


static func da_cidade(cidade: String) -> Dictionary:
	return POR_CIDADE.get(cidade, {})


## O nível da cidade, ou `NIVEL_A_DEFINIR` enquanto o cliente não disser.
static func nivel_da_cidade(cidade: String) -> int:
	return int(da_cidade(cidade).get("nivel", NIVEL_A_DEFINIR))


## O que esta cidade põe no balcão: o estoque dela mais o sortimento de fundo.
## Cidade que não está na tabela devolve vazio, e aí quem chama usa a lista do
## lojista (`Vilas`), que é como as lojas funcionavam antes desta tabela.
static func itens_da_cidade(cidade: String) -> Array[String]:
	var saida: Array[String] = []
	var d := da_cidade(cidade)
	if d.is_empty():
		return saida
	for item: String in (d.get("estoque", {}) as Dictionary):
		if pode_vender(item) and not saida.has(item):
			saida.append(item)
	for item2: String in ESTOQUE_COMUM:
		if pode_vender(item2) and not saida.has(item2):
			saida.append(item2)
	return saida


## Quantas unidades esta cidade ainda tem deste item. `ILIMITADO` é sem fim.
static func estoque(cidade: String, item: String) -> int:
	var d := da_cidade(cidade)
	var est: Dictionary = d.get("estoque", {})
	if est.has(item):
		return int(est[item])
	return int(ESTOQUE_COMUM.get(item, 0))


## Quantas ainda dá para comprar AGORA: o estoque menos o que já foi levado
## desta cidade.
static func restam(p: ProgressoMundo, cidade: String, item: String) -> int:
	var total := estoque(cidade, item)
	if total == ILIMITADO:
		return ILIMITADO
	return maxi(0, total - p.ja_comprou(cidade, item))


static func preco_em(cidade: String, item: String) -> int:
	var d := da_cidade(cidade)
	var precos: Dictionary = d.get("precos", {})
	if precos.has(item):
		return int(precos[item])
	return preco(item)


## Compra UM nesta cidade. Devolve "" quando deu certo, ou o motivo escrito
## para o jogador — o mesmo contrato de `comprar`, com estoque e preço da
## cidade por cima.
static func comprar_em(p: ProgressoMundo, cidade: String, item: String) -> String:
	if p == null or not existe(item):
		return "Isso não está à venda."
	if restam(p, cidade, item) == 0:
		return "Acabou por aqui."
	var custo := preco_em(cidade, item)
	if p.moedas < custo:
		return "Faltam %s." % Economia.quanto(custo - p.moedas)
	var motivo := _guardar(p, item)
	if motivo != "":
		return motivo
	p.moedas -= custo
	p.anotar_compra(cidade, item)
	return ""
