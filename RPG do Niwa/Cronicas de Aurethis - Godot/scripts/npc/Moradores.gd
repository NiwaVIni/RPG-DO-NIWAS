class_name Moradores
extends RefCounted

## Os moradores das vilas: gente comum, não aventureiros.
##
## ## Só existe morador DESENHADO
##
## Até 12/09/2026 os moradores saíam do gerador procedural do `SpriteFactory`,
## em 64x80, marcados como provisórios. Em 13/09/2026 o cliente decidiu que
## herói e morador só aparecem com arte desenhada, e mandou eliminar os bonecos
## gerados de gente. Os vinte abaixo são as folhas de caminhada que ele enviou
## (`art/npcs_generated/npc-XX-<nome>-caminhada.png`), recortadas por
## `tools/recorta_npcs.py` para `art/importado/<id>_<célula>.png`.
##
## O `id` é o próprio ARQUÉTIPO da arte: `ArteImportada.arquetipo_de` reconhece
## o morador por ele. Não há recuo para outro desenho — um morador sem célula é
## erro, e `CenariosTests` cobra que todos tenham.
##
## A lista antiga (comerciante, ferreira, carroceira...) foi substituída por
## decisão do cliente, e não casada nome a nome: os desenhos são outras pessoas.
## Cada lugar de `Vilas` escolheu o desenho mais próximo em sexo, idade e ofício,
## e manteve o nome e a fala que já tinha.
##
## `idade` decide a altura do recorte: adulto e idoso com a altura do elenco,
## criança com 90 px de corpo.

## Ordem estável: é a das folhas numeradas que o cliente enviou.
const LISTA: Array[Dictionary] = [
	{"id": "npc_mercador", "nome": "Mercador", "sexo": "homem", "idade": "adulto"},
	{"id": "npc_ferreiro", "nome": "Ferreiro", "sexo": "homem", "idade": "adulto"},
	{"id": "npc_moradora", "nome": "Moradora", "sexo": "mulher", "idade": "adulto"},
	{"id": "npc_menina_aldeia", "nome": "Menina da aldeia", "sexo": "mulher", "idade": "crianca"},
	{"id": "npc_herborista", "nome": "Herborista", "sexo": "mulher", "idade": "adulto"},
	{"id": "npc_menino_aldeia", "nome": "Menino da aldeia", "sexo": "homem", "idade": "crianca"},
	{"id": "npc_guarda", "nome": "Guarda da vila", "sexo": "mulher", "idade": "adulto"},
	{"id": "npc_padeiro", "nome": "Padeiro", "sexo": "homem", "idade": "adulto"},
	{"id": "npc_ancia", "nome": "Anciã da vila", "sexo": "mulher", "idade": "idoso"},
	{"id": "npc_pescador", "nome": "Pescador", "sexo": "homem", "idade": "adulto"},
	{"id": "npc_menina_viajante", "nome": "Menina viajante", "sexo": "mulher", "idade": "crianca"},
	{"id": "npc_estalajadeira", "nome": "Estalajadeira", "sexo": "mulher", "idade": "adulto"},
	{"id": "npc_agricultor", "nome": "Agricultor", "sexo": "homem", "idade": "adulto"},
	{"id": "npc_arquivista", "nome": "Arquivista", "sexo": "mulher", "idade": "adulto"},
	{"id": "npc_menino_mensageiro", "nome": "Menino mensageiro", "sexo": "homem", "idade": "crianca"},
	{"id": "npc_anciao", "nome": "Ancião da praça", "sexo": "homem", "idade": "idoso"},
	{"id": "npc_costureira", "nome": "Costureira", "sexo": "mulher", "idade": "adulto"},
	{"id": "npc_mineiro", "nome": "Mineiro", "sexo": "homem", "idade": "adulto"},
	{"id": "npc_oleira", "nome": "Oleira", "sexo": "mulher", "idade": "adulto"},
	{"id": "npc_carpinteiro", "nome": "Carpinteiro", "sexo": "homem", "idade": "adulto"},
]


static func quantos() -> int:
	return LISTA.size()


static func de(indice: int) -> Dictionary:
	if indice < 0 or indice >= LISTA.size():
		return {}
	return LISTA[indice]


static func por_id(id: String) -> Dictionary:
	for m in LISTA:
		if String(m["id"]) == id:
			return m
	return {}


## Monta a unidade de um morador.
##
## O arquétipo vai em `palette_key`, e não em `unit_name`, porque a vila troca o
## nome pelo da pessoa daquele lugar ("Mestra do cais"). É por `palette_key`
## que `ArteImportada` acha a folha.
##
## `is_ally` verdadeiro não quer dizer "do grupo": quer dizer "gente, e não
## bicho". Morador não é inimigo de ninguém.
static func unidade(id: String) -> TacticalUnit:
	var m := por_id(id)
	if m.is_empty():
		return null
	var u := TacticalUnit.new()
	u.unit_name = id
	u.palette_key = id
	u.role_name = String(m["nome"])
	u.is_ally = true
	u.level = 1
	return u
