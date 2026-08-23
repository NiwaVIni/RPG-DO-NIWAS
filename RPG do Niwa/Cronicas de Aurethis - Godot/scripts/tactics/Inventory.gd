class_name Inventory
extends RefCounted

## A bolsa do grupo e o catálogo de itens.
##
## A bolsa é COMPARTILHADA, não uma mochila por personagem. É uma escolha de
## design: bolsa individual obriga a lembrar quem carrega o quê antes de mover,
## e num jogo tático a decisão interessante é "quem vai até lá", não "quem está
## com a erva". O limite continua existindo — a quantidade é do grupo inteiro.
##
## Item é ação, não movimento: usar um consome a ação do turno, e quem já andou
## ainda pode usar. Isso mantém o item como saída de emergência, que é o papel
## dele.

signal mudou()

## Catálogo. Um item é quase uma habilidade sem custo de MP e sem recarga —
## por isso reaproveita os mesmos campos de alcance, forma e alvo, e a batalha
## consegue tratar os dois pelo mesmo caminho.
const CATALOGO := {
	"erva_vaelthar": {
		"id": "erva_vaelthar", "nome": "Erva de Vaelthar",
		"descricao": "Folha amarga que cresce nas frestas do santuário. Fecha ferida.",
		"alvo": "aliado", "tipo": "cura", "poder": 90.0,
		"alcance_min": 0, "alcance_max": 1, "forma": "unico", "tamanho": 1,
		"elemento": Elements.LUZ, "fx": "cura", "cor": Color(0.62, 0.95, 0.70),
	},
	"essencia_clara": {
		"id": "essencia_clara", "nome": "Essência Clara",
		"descricao": "Água da calha, decantada. Devolve o fôlego para conjurar.",
		"alvo": "aliado", "tipo": "mp", "poder": 45.0,
		"alcance_min": 0, "alcance_max": 1, "forma": "unico", "tamanho": 1,
		"elemento": Elements.ECO, "fx": "cura", "cor": Color(0.52, 0.80, 0.98),
	},
	"pedra_brasa": {
		"id": "pedra_brasa", "nome": "Pedra de Brasa",
		"descricao": "Estilhaço quente. Estoura onde bate, sem precisar de dom.",
		"alvo": "inimigo", "tipo": "dano", "poder": 70.0,
		"alcance_min": 1, "alcance_max": 3, "forma": "unico", "tamanho": 1,
		"elemento": Elements.BRASA, "fx": "chama", "cor": Color(1.00, 0.56, 0.26),
	},
	"po_de_ancora": {
		"id": "po_de_ancora", "nome": "Pó de Âncora",
		"descricao": "Assenta a poeira e a dor de quem estiver por perto.",
		"alvo": "tile", "tipo": "cura", "poder": 48.0,
		"alcance_min": 0, "alcance_max": 2, "forma": "losango", "tamanho": 1,
		"elemento": Elements.TERRA, "fx": "terra", "cor": Color(0.80, 0.70, 0.46),
	},
}

## id -> quantidade
var itens: Dictionary = {}


## Bolsa inicial de uma batalha. Poucos e fortes: item raro é decisão, item
## abundante é botão que se aperta sem pensar.
static func inicial() -> Inventory:
	var b := Inventory.new()
	b.itens = {
		"erva_vaelthar": 4,
		"essencia_clara": 3,
		"pedra_brasa": 2,
		"po_de_ancora": 2,
	}
	return b


func quantidade(id: String) -> int:
	return int(itens.get(id, 0))


func tem(id: String) -> bool:
	return quantidade(id) > 0


func consumir(id: String) -> bool:
	if not tem(id):
		return false
	itens[id] = quantidade(id) - 1
	if itens[id] <= 0:
		itens.erase(id)
	mudou.emit()
	return true


func guardar(id: String, quantos := 1) -> void:
	if not CATALOGO.has(id):
		return
	itens[id] = quantidade(id) + quantos
	mudou.emit()


## Ids em ordem fixa de catálogo, para o menu não dançar entre aberturas —
## posição estável é o que permite decorar o comando.
func disponiveis() -> Array:
	var saida: Array = []
	for id in CATALOGO.keys():
		if tem(String(id)):
			saida.append(String(id))
	return saida


func vazia() -> bool:
	return disponiveis().is_empty()


## Constrói o item como uma habilidade, para a batalha resolver item e magia
## pelo mesmo caminho em vez de manter dois fluxos quase iguais.
static func como_habilidade(id: String) -> TacticalSkill:
	var d: Variant = CATALOGO.get(id, null)
	if d == null:
		return null
	var s := TacticalSkill.criar(d)
	## Item não custa MP nem entra em recarga: o custo dele é a própria unidade
	## sumir da bolsa.
	s.custo_mp = 0.0
	s.recarga = 0
	s.eh_item = true
	return s


static func info(id: String) -> Dictionary:
	return CATALOGO.get(id, {})
