class_name Lojas
extends RefCounted

## O que se compra nas vilas, e por quanto.
##
## A loja mora num MORADOR, e nao numa casa: o lojista e um NPC de `Vilas` com a
## chave `loja`, que lista o que ele vende. Falar com ele abre a conversa e,
## quando ela termina, o balcao. Assim a loja anda pelo mesmo caminho da fala —
## a mesma tecla, a mesma casa da frente — e nao ha um segundo jeito de interagir.
##
## ## O que NAO se vende
##
## Nada que cure HP. So o Reger cura (ADR-018), e uma erva comprada no balcao
## seria um segundo curandeiro no bolso de qualquer grupo. O teste cobra isso em
## toda loja de toda vila.
##
## ## Para onde vai o que se compra
##
## Provisao vai para `ProgressoMundo.provisoes`, que ja existia. Item vai para
## `ProgressoMundo.bolsa`, que e salva junto. A batalha ainda monta a propria
## bolsa (`Inventory.inicial`); ligar a bolsa salva ao combate e o proximo passo,
## e fica com quem cuida de `TacticsBattle`.

const PROVISAO := "provisao"

## Preco em moedas. A provisao e barata de proposito: ficar sem ela trava a
## viagem, e uma loja que deixa o jogador preso no mapa por dinheiro e castigo.
const PRECOS := {
	PROVISAO: 6,
	"essencia_clara": 30,
	"pedra_brasa": 40,
}


static func existe(item: String) -> bool:
	return PRECOS.has(item) and pode_vender(item)


## Se este item pode estar num balcao. Provisao sempre; item de batalha so se
## nao curar HP.
static func pode_vender(item: String) -> bool:
	if item == PROVISAO:
		return true
	if not Inventory.CATALOGO.has(item):
		return false
	return String(Inventory.CATALOGO[item].get("tipo", "")) != "cura"


static func preco(item: String) -> int:
	return int(PRECOS.get(item, 0))


static func nome(item: String) -> String:
	if item == PROVISAO:
		return "Provisão"
	return String(Inventory.CATALOGO.get(item, {}).get("nome", item))


static func descricao(item: String) -> String:
	if item == PROVISAO:
		return "Comida e água para a estrada. Cada trecho de viagem gasta um pouco."
	return String(Inventory.CATALOGO.get(item, {}).get("descricao", ""))


## Quanto o grupo ja tem deste item.
static func quantos(p: ProgressoMundo, item: String) -> int:
	if item == PROVISAO:
		return p.provisoes
	return int(p.bolsa.get(item, 0))


## Compra UM. Devolve "" quando deu certo, ou o motivo escrito para o jogador.
## O motivo e texto e nao codigo porque o unico lugar que o le e o balcao.
static func comprar(p: ProgressoMundo, item: String) -> String:
	if p == null or not existe(item):
		return "Isso não está à venda."
	var custo := preco(item)
	if p.moedas < custo:
		return "Faltam %d moedas." % (custo - p.moedas)
	if item == PROVISAO:
		if p.provisoes >= ProgressoMundo.PROVISAO_MAXIMA:
			return "Não cabe mais provisão."
		p.provisoes += 1
	else:
		if quantos(p, item) >= ProgressoMundo.BOLSA_MAXIMA_POR_ITEM:
			return "A bolsa não leva mais disso."
		p.bolsa[item] = quantos(p, item) + 1
	p.moedas -= custo
	return ""
