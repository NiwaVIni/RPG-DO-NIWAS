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
## --- A RÉGUA DO ITEM DE CURA (cliente, 23/09/2026 — ADR-024) ------------------
##
## O item pode curar HP de novo, e a regra que o cliente deu é uma só:
##
## > O item é SEMPRE menos eficiente que a magia de cura do mesmo nível de
## > acesso. Ele é o último recurso, não a rotina.
##
## Em número: o item cura no máximo **55% do que a magia do Reger devolve no
## nível em que o item passa a existir**. A fração e os níveis de acesso moram
## AQUI, num lugar só, e `BalancoTests` percorre o catálogo cobrando os dois —
## item de cura novo que passe da conta reprova a suíte pelo id dele.
##
## Medido antes de escolher (Reger, magia Cura, poder 1,20): nível 8 devolve 51,
## nível 16 devolve 84. Daí 28 para a erva, 25 para a provisão e 45 para o
## bálsamo. A Erva de Vaelthar curava 90 FIXO — quase o dobro da magia do começo,
## exatamente o atalho que a régua existe para fechar.
##
## E o número não é a única coisa que faz o item ser pior: todo item de cura tem
## ALCANCE 0–1 contra 1–4 da magia. Para usar o frasco é preciso estar ao lado de
## quem caiu; o Reger cura do outro lado do campo.
const FRACAO_DA_MAGIA := 0.55
const NIVEL_DE_ACESSO := {
	"provisao": 8,
	"erva_vaelthar": 8,
	"balsamo_de_aurethis": 16,
	## O Pó de Âncora é o quarto item de cura, e é o mais antigo: já existia
	## quando a cura por item era proibida. Ele cura em ÁREA, então o número
	## dele pesa mais do que diz — dois aliados colados recebem os dois. Por
	## isso ele entra tarde (16) e curando MENOS que o bálsamo, que pega um só.
	"po_de_ancora": 16,
}

const CATALOGO := {
	"provisao": {
		"id": "provisao", "nome": "Provisão",
		"descricao": "Comida e água para a estrada. Come-se no meio da luta, e resolve pouco — mas resolve.",
		"alvo": "aliado", "tipo": "cura", "poder": 25.0,
		"alcance_min": 0, "alcance_max": 1, "forma": "unico", "tamanho": 1,
		"elemento": Elements.TERRA, "fx": "cura", "cor": Color(0.86, 0.78, 0.54),
	},
	"erva_vaelthar": {
		"id": "erva_vaelthar", "nome": "Erva de Vaelthar",
		"descricao": "Folha amarga que cresce nas frestas do santuário. Fecha ferida, e não fecha bem.",
		"alvo": "aliado", "tipo": "cura", "poder": 28.0,
		"alcance_min": 0, "alcance_max": 1, "forma": "unico", "tamanho": 1,
		"elemento": Elements.LUZ, "fx": "cura", "cor": Color(0.62, 0.95, 0.70),
	},
	"balsamo_de_aurethis": {
		"id": "balsamo_de_aurethis", "nome": "Bálsamo de Aurethis",
		"descricao": "Resina de rio fervida com sal. O melhor frasco que o dinheiro compra — e ainda assim menos que a mão do Reger.",
		"alvo": "aliado", "tipo": "cura", "poder": 45.0,
		"alcance_min": 0, "alcance_max": 1, "forma": "unico", "tamanho": 1,
		"elemento": Elements.LUZ, "fx": "cura", "cor": Color(0.74, 0.96, 0.86),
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
		"alvo": "tile", "tipo": "cura", "poder": 40.0,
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
