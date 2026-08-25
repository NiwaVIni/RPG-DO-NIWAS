class_name TacticalSkillbook
extends RefCounted

## Habilidades dos INIMIGOS, por família do bestiário.
##
## As habilidades dos personagens não estão aqui: elas pertencem à build (ver
## `BuildLibrary`), porque quem decide o que um aliado sabe fazer é o jogador.
## Inimigo é o contrário — a família é o design, e o jogador não mexe nela.
##
## Toda família do bestiario TEM de ter entrada aqui, e a chave é a string
## `family` do .tres, LITERAL.
##
## O comentário anterior dizia que família sem entrada é um estado válido.
## Era uma desculpa escrita em cima de um defeito: duas famílias inteiras
## — seis inimigos — entravam em campo só com o ataque básico, e outras
## três ficavam de fora por o nome aqui estar abreviado. `Dictionary.get`
## devolve nulo calado, então nada disso aparecia como erro. Se um dia um
## bicho realmente não precisar de truque, isso tem de estar DITO aqui, e
## não ser a ausência de uma linha.

## Habilidade por PAPEL, quando o papel manda mais que a família.
##
## Só o suporte precisa disto hoje, e por uma razão de desenho: um Eco que
## cura não pode ter o mesmo truque de um Eco que fere, senão o papel é só uma
## etiqueta na ficha. A chave é a string literal do papel (`Bestiario.PAPEIS`),
## escrita à mão para não criar referência circular entre os dois arquivos —
## `Bestiario` já pergunta a habilidade a este aqui.
const POR_PAPEL := {
	"suporte": {
		"id": "remendo", "elemento": Elements.LUZ, "recarga": 2, "nome": "Remendo",
		"descricao": "Costura de volta o que ainda dá para costurar.",
		"custo_mp": 12.0, "alcance_min": 0, "alcance_max": 3,
		"forma": "losango", "tamanho": 1, "alvo": "aliado", "tipo": "cura",
		"poder": 1.10, "fx": "cura", "cor": Color(0.72, 0.95, 0.80),
	},
}


## A habilidade do papel, ou nulo se aquele papel não tem uma própria.
static func do_papel(papel: String) -> TacticalSkill:
	var d: Variant = POR_PAPEL.get(papel, null)
	if d == null:
		return null
	return TacticalSkill.criar(d)


const POR_FAMILIA := {
	"Ecos": {
		"id": "lamento", "elemento": Elements.ECO, "recarga": 2, "nome": "Lamento",
		"descricao": "Um som que não deveria existir aqui.",
		"custo_mp": 8.0, "alcance_min": 1, "alcance_max": 3,
		"forma": "unico", "tamanho": 1, "alvo": "inimigo", "tipo": "magico",
		"poder": 1.10, "fx": "eco", "cor": Color(0.65, 0.70, 0.95),
	},
	"Chefes": {
		"id": "pisada", "elemento": Elements.TERRA, "recarga": 2, "nome": "Pisada",
		"descricao": "O peso desce e a laje racha em volta.",
		"custo_mp": 10.0, "alcance_min": 0, "alcance_max": 0,
		"forma": "losango", "tamanho": 1, "alvo": "tile", "tipo": "fisico",
		"poder": 0.90, "fx": "terra", "cor": Color(0.70, 0.60, 0.45),
	},
	"Guardioes de Pedra": {
		"id": "lasca", "elemento": Elements.FISICO, "recarga": 1, "nome": "Lasca",
		"descricao": "Arranca um naco do próprio corpo e arremessa.",
		"custo_mp": 6.0, "alcance_min": 2, "alcance_max": 3,
		"forma": "unico", "tamanho": 1, "alvo": "inimigo", "tipo": "fisico",
		"poder": 1.05, "fx": "terra", "cor": Color(0.66, 0.62, 0.55),
	},
	"Espiritos Elementais": {
		"id": "sopro_frio", "elemento": Elements.GELO, "recarga": 2, "nome": "Sopro Frio",
		"descricao": "O ar para de servir para respirar.",
		"custo_mp": 9.0, "alcance_min": 1, "alcance_max": 3,
		"forma": "losango", "tamanho": 1, "alvo": "tile", "tipo": "magico",
		"poder": 0.95, "fx": "gelo", "cor": Color(0.62, 0.86, 0.95),
	},
	"Trapaceiros das Sombras": {
		"id": "bote_torto", "elemento": Elements.SOMBRA, "recarga": 1, "nome": "Bote Torto",
		"descricao": "Vem de um ângulo que não devia dar para vir.",
		"custo_mp": 5.0, "alcance_min": 1, "alcance_max": 1,
		"forma": "unico", "tamanho": 1, "alvo": "inimigo", "tipo": "fisico",
		"poder": 1.30, "fx": "corte", "cor": Color(0.80, 0.65, 0.40),
	},
	## Geleiformes: o corpo se derrama e castiga quem está colado. Cobre a
	## cruz inteira em volta — é o único do bestiario que pune formação
	## apertada, e existe para isso.
	"Geleiformes": {
		"id": "derrame", "elemento": Elements.GELO, "recarga": 2, "nome": "Derrame",
		"descricao": "O corpo se espalha e o chão em volta congela junto.",
		"custo_mp": 9.0, "alcance_min": 0, "alcance_max": 0,
		"forma": "cruz", "tamanho": 1, "alvo": "tile", "tipo": "magico",
		"poder": 0.85, "fx": "gelo", "cor": Color(0.70, 0.92, 1.00),
	},
	## Feras da Maré: correm e mordem. Alcance curto de propósito — a
	## ameaça delas já é o passo 5, o maior do bestiario; dar alcance longo
	## por cima faria um bicho que não tem contrapartida nenhuma.
	"Feras da Mare": {
		"id": "arranco", "elemento": Elements.FISICO, "recarga": 1, "nome": "Arranco",
		"descricao": "Fecha a distância num salto só e morde no caminho.",
		"custo_mp": 6.0, "alcance_min": 1, "alcance_max": 2,
		"forma": "unico", "tamanho": 1, "alvo": "inimigo", "tipo": "fisico",
		"poder": 1.25, "fx": "corte", "cor": Color(0.62, 0.90, 0.84),
	},
	"Wyrms": {
		"id": "bafo", "elemento": Elements.BRASA, "recarga": 3, "nome": "Bafo",
		"descricao": "Uma linha de calor que atravessa a formação inteira.",
		"custo_mp": 14.0, "alcance_min": 1, "alcance_max": 2,
		"forma": "losango", "tamanho": 1, "alvo": "tile", "tipo": "magico",
		"poder": 1.20, "fx": "chama", "cor": Color(1.00, 0.48, 0.30),
	},
}


static func da_familia(family: String) -> TacticalSkill:
	var d: Variant = POR_FAMILIA.get(family, null)
	if d == null:
		return null
	return TacticalSkill.criar(d)
