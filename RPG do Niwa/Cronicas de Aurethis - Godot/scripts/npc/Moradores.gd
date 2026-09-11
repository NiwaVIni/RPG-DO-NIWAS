class_name Moradores
extends RefCounted

## Os moradores das vilas: gente comum, não aventureiros.
##
## ## ISTO É PROVISÓRIO, e o aviso é a parte importante deste arquivo
##
## Estes dez saem do `SpriteFactory`, o gerador procedural — não são arte
## desenhada. Consequências, medidas e não estimadas:
##
##   - a célula sai em 64x80, METADE da resolução da arte dos dezesseis;
##   - o traço é visivelmente mais tosco ao lado deles.
##
## O cliente já rejeitou essa mistura uma vez, quando cinco heróis estavam no
## boneco gerado e onze na arte desenhada (ver `ArteImportada`). Aqui ela é
## aceita de propósito e por prazo: a vila precisa de gente para o cenário andar
## enquanto a folha desenhada não chega. O pedido dessa folha está em
## `Processo-Estilo-Visual/Pedido-de-Arte.md`.
##
## Quando a arte chegar: corta-se a folha com o prefixo `npc_`, aponta-se cada
## morador para o arquétipo dela e apaga-se `PROVISORIO` — as descrições, a
## ordem e os índices desta tabela continuam valendo.
const PROVISORIO := true

## O que faz um morador ser VISTO, e não é obra minha: veio medido do cenário.
##
## A rua da vila ficou escura (calçamento em 0,235 na tela) e os prédios claros.
## Roupa de valor médio some no calçamento. O que separa a pessoa do chão é o
## contraste do TORSO — por isso a `roupa` das dez paletas em `SpriteFactory` é
## sempre clara ou saturada, mesmo onde o personagem seria mais sóbrio.
const CONTRASTE_DO_PEITO := "roupa clara ou saturada; a rua é escura"

## Ordem estável. O índice é o contrato com quem distribui os moradores pelas
## vilas: mudar a ordem depois muda quem está em que esquina.
const LISTA: Array[Dictionary] = [
	{"id": "npc_comerciante", "nome": "Comerciante de rua", "sexo": "homem",
		"traje": "avental sobre túnica", "adereco": "chapeu_aba"},
	{"id": "npc_ferreira", "nome": "Ferreira", "sexo": "mulher",
		"traje": "avental de couro, braços à mostra", "adereco": "faixa"},
	{"id": "npc_taberneiro", "nome": "Taberneiro", "sexo": "homem",
		"traje": "corpulento, pano no ombro", "adereco": ""},
	{"id": "npc_guarda", "nome": "Guarda de cidade", "sexo": "mulher",
		"traje": "gibão acolchoado e lança curta", "adereco": "elmo_de_barra"},
	{"id": "npc_crianca", "nome": "Criança", "sexo": "menino",
		"traje": "roupa remendada", "adereco": ""},
	{"id": "npc_velha", "nome": "Velha do mercado", "sexo": "mulher",
		"traje": "xale e cesta", "adereco": "veu_longo"},
	{"id": "npc_carroceira", "nome": "Carroceira", "sexo": "mulher",
		"traje": "calção e botas altas", "adereco": "chapeu_aba"},
	{"id": "npc_marinheiro", "nome": "Marinheiro", "sexo": "homem",
		"traje": "gorro e corda no braço", "adereco": "faixa"},
	{"id": "npc_serva", "nome": "Serva de taberna", "sexo": "mulher",
		"traje": "saia e bandeja", "adereco": ""},
	{"id": "npc_mineiro", "nome": "Mineiro", "sexo": "homem",
		"traje": "capacete de lanterna e casaco de pó", "adereco": "elmo_de_barra"},
	## --- segunda leva: o que as cinco vilas ainda pediam ---------------------
	##
	## Escolhidos pela sessão do cenário para cobrir lugar, e não profissão: o
	## cais de Selane, a praça de Ravena, o posto dos Marcos, o passo de
	## Kernvalt e a boca da mina de Corvan.
	##
	## Duas ausências são deliberadas e vieram de lá: nada de mago, nada de
	## mercenário. Aventureiro parado numa esquina promete uma missão que não
	## existe.
	{"id": "npc_pescador", "nome": "Pescador", "sexo": "homem",
		"traje": "rede dobrada no ombro", "adereco": "capuz"},
	{"id": "npc_estivadora", "nome": "Estivadora", "sexo": "mulher",
		"traje": "faixa na testa e fardo", "adereco": "faixa"},
	{"id": "npc_lavadeira", "nome": "Lavadeira", "sexo": "mulher",
		"traje": "trouxa de roupa", "adereco": ""},
	{"id": "npc_carpinteiro", "nome": "Carpinteiro", "sexo": "homem",
		"traje": "serrote e avental de serragem", "adereco": "chapeu_aba"},
	{"id": "npc_padeira", "nome": "Padeira", "sexo": "mulher",
		"traje": "cesto de pães ao quadril", "adereco": ""},
	{"id": "npc_escriba", "nome": "Escriba", "sexo": "homem",
		"traje": "tábua de notas e manga de tinta", "adereco": "oculos_redondos"},
	{"id": "npc_batedor", "nome": "Batedora", "sexo": "mulher",
		"traje": "capa curta de estrada e mapa", "adereco": "capuz_de_pele"},
	{"id": "npc_cabo", "nome": "Cabo de guarda", "sexo": "homem",
		"traje": "mais velho que o recruta", "adereco": "elmo_alado"},
	{"id": "npc_peneiradora", "nome": "Peneiradora", "sexo": "mulher",
		"traje": "joelhos sujos e bateia", "adereco": "faixa"},
	{"id": "npc_velho_da_mina", "nome": "Velho da mina", "sexo": "homem",
		"traje": "bengala e casaco de pó", "adereco": ""},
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


## Monta a unidade que o `SpriteFactory` sabe desenhar.
##
## O NOME é o que decide o caminho: `ArteImportada` intercepta quem está no
## elenco dos dezesseis, e morador não está — então cai no gerador, que é o
## desejado aqui. Nove dos dez levam `SEM_ARMA`; a guarda leva lança curta.
static func unidade(id: String) -> TacticalUnit:
	var m := por_id(id)
	if m.is_empty():
		return null
	var u := TacticalUnit.new()
	u.unit_name = id
	u.palette_key = id
	u.role_name = String(m["nome"])
	## true nao quer dizer "do grupo": e o que manda o gerador ler PALETAS em
	## vez de PALETAS_INIMIGO. Morador nao e inimigo de ninguem.
	u.is_ally = true
	u.level = 1
	u.adereco = String(m["adereco"])
	var p: Dictionary = SpriteFactory.PALETAS.get(id, {})
	u.arma = String(p.get("arma", SpriteFactory.SEM_ARMA))
	return u
