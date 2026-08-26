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
		"condicao": "lentidao",
	},
	"Trapaceiros das Sombras": {
		"id": "bote_torto", "elemento": Elements.SOMBRA, "recarga": 1, "nome": "Bote Torto",
		"descricao": "Vem de um ângulo que não devia dar para vir.",
		"custo_mp": 5.0, "alcance_min": 1, "alcance_max": 1,
		"forma": "unico", "tamanho": 1, "alvo": "inimigo", "tipo": "fisico",
		"poder": 1.30, "fx": "corte", "cor": Color(0.80, 0.65, 0.40),
		"condicao": "veneno",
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
		"condicao": "fragilidade",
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
		"condicao": "queimadura",
	},
}


## O SEGUNDO golpe de cada família.
##
## Até aqui cada família tinha um truque só, e todo bicho dela usava aquele
## truque a batalha inteira. O jogador aprendia o bestiario num encontro e
## nunca mais era surpreendido: o Eco lamenta, o Guardião lasca, o Trapaceiro
## dá o bote, sempre, na mesma ordem, até o MP acabar.
##
## Dois não são "mais conteúdo": são uma ESCOLHA para a IA fazer, e ela já sabe
## fazer escolha — pontua as duas e usa a que rende mais naquele tabuleiro. O
## par de cada família foi montado para que a escolha exista de verdade, e não
## para haver dois botões: **um de perto e um de longe**, ou **um em alvo único
## e um em área**. Duas habilidades que servem à mesma situação são uma só com
## dois nomes.
const SEGUNDO := {
	## O Eco lamenta de longe; de perto, ele CALA — queima o ânimo de quem está
	## colado. É a única coisa do bestiario que ataca MP, e existe para o jogador
	## ter um motivo para não encostar num Eco só porque ele é frágil.
	"Ecos": {
		"id": "silencio", "elemento": Elements.SOMBRA, "recarga": 3, "nome": "Silêncio",
		"descricao": "O som some, e leva junto a vontade de conjurar.",
		"custo_mp": 10.0, "alcance_min": 1, "alcance_max": 1,
		"forma": "unico", "tamanho": 1, "alvo": "inimigo", "tipo": "magico",
		"poder": 0.70, "fx": "eco", "cor": Color(0.58, 0.52, 0.86),
		"condicao": "fragilidade",
	},
	## O chefe pisa em volta; de longe, ele ARREMESSA. Sem isto, sair de perto
	## dele era imunidade total, e um chefe que se resolve andando para trás é
	## um chefe que não é um.
	"Chefes": {
		"id": "arremesso", "elemento": Elements.TERRA, "recarga": 3, "nome": "Arremesso",
		"descricao": "Levanta a laje que rachou e devolve para quem fugiu.",
		"custo_mp": 12.0, "alcance_min": 2, "alcance_max": 4,
		"forma": "unico", "tamanho": 1, "alvo": "inimigo", "tipo": "fisico",
		"poder": 1.35, "fx": "terra", "cor": Color(0.74, 0.58, 0.42),
	},
	## O Guardião lasca de longe; parado, ele se FECHA. É o único do bestiario
	## que se protege, e casa com o papel de tanque — um tanque que só bate é
	## um comum com mais vida.
	"Guardioes de Pedra": {
		"id": "fechar_pedra", "elemento": Elements.TERRA, "recarga": 3, "nome": "Fechar",
		"descricao": "As placas encaixam e o vão entre elas desaparece.",
		"custo_mp": 8.0, "alcance_min": 0, "alcance_max": 0,
		"forma": "unico", "tamanho": 1, "alvo": "aliado", "tipo": "cura",
		"poder": 0.25, "fx": "terra", "cor": Color(0.72, 0.68, 0.60),
		"condicao": "guarda",
	},
	## O Espírito congela a área; num alvo só, ele PERFURA. Alvo único contra
	## área é a escolha, e o de alvo único bate bem mais forte.
	"Espiritos Elementais": {
		"id": "estilhaco", "elemento": Elements.GELO, "recarga": 2, "nome": "Estilhaço",
		"descricao": "Uma agulha de gelo que encontra a junta da armadura.",
		"custo_mp": 8.0, "alcance_min": 2, "alcance_max": 4,
		"forma": "unico", "tamanho": 1, "alvo": "inimigo", "tipo": "magico",
		"poder": 1.30, "fx": "gelo", "cor": Color(0.70, 0.92, 1.00),
	},
	## O Trapaceiro dá o bote colado; de longe, ele CEGA. O par dele é o mais
	## claro do bestiario: um só funciona grudado, o outro só funciona longe.
	"Trapaceiros das Sombras": {
		"id": "po_nos_olhos", "elemento": Elements.SOMBRA, "recarga": 2, "nome": "Pó nos Olhos",
		"descricao": "Um punhado de nada, jogado no lugar certo.",
		"custo_mp": 7.0, "alcance_min": 2, "alcance_max": 3,
		"forma": "unico", "tamanho": 1, "alvo": "inimigo", "tipo": "magico",
		"poder": 0.55, "fx": "eco", "cor": Color(0.72, 0.62, 0.50),
		"condicao": "lentidao",
	},
	## O Geleiforme derrama em volta; de longe, ele CUSPE. Curto e longo.
	"Geleiformes": {
		"id": "cuspe_gelado", "elemento": Elements.GELO, "recarga": 2, "nome": "Cuspe Gelado",
		"descricao": "Solta um pedaço do próprio corpo e ele viaja.",
		"custo_mp": 7.0, "alcance_min": 2, "alcance_max": 4,
		"forma": "unico", "tamanho": 1, "alvo": "inimigo", "tipo": "magico",
		"poder": 1.05, "fx": "gelo", "cor": Color(0.74, 0.94, 1.00),
	},
	## A Fera arranca num alvo; cercada, ela RODOPIA. Único contra área, e a de
	## área é mais fraca por alvo — cercar a fera passa a ter preço.
	"Feras da Mare": {
		"id": "rodopio", "elemento": Elements.FISICO, "recarga": 3, "nome": "Rodopio",
		"descricao": "Gira inteira e pega tudo que estiver ao alcance da cauda.",
		"custo_mp": 10.0, "alcance_min": 0, "alcance_max": 0,
		"forma": "cruz", "tamanho": 1, "alvo": "tile", "tipo": "fisico",
		"poder": 0.80, "fx": "corte", "cor": Color(0.66, 0.92, 0.86),
	},
	## O Wyrm baforada em área; de perto, ele MORDE. A mordida não tem elemento
	## de fogo de propósito: quem se prepara para brasa contra Wyrm continua
	## precisando aguentar uma dentada física.
	"Wyrms": {
		"id": "dentada", "elemento": Elements.FISICO, "recarga": 1, "nome": "Dentada",
		"descricao": "Fecha a boca no que estiver mais perto.",
		"custo_mp": 6.0, "alcance_min": 1, "alcance_max": 1,
		"forma": "unico", "tamanho": 1, "alvo": "inimigo", "tipo": "fisico",
		"poder": 1.45, "fx": "corte", "cor": Color(0.92, 0.62, 0.44),
	},
}


static func da_familia(family: String) -> TacticalSkill:
	var d: Variant = POR_FAMILIA.get(family, null)
	if d == null:
		return null
	return TacticalSkill.criar(d)


## As duas habilidades da família, na ordem em que a ficha as mostra.
static func todas_da_familia(family: String) -> Array[TacticalSkill]:
	var saida: Array[TacticalSkill] = []
	var a := da_familia(family)
	if a != null:
		saida.append(a)
	var d: Variant = SEGUNDO.get(family, null)
	if d != null:
		saida.append(TacticalSkill.criar(d))
	return saida
