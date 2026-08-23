class_name TacticalSkillbook
extends RefCounted

## Habilidades dos INIMIGOS, por família do bestiário.
##
## As habilidades dos personagens não estão aqui: elas pertencem à build (ver
## `BuildLibrary`), porque quem decide o que um aliado sabe fazer é o jogador.
## Inimigo é o contrário — a família é o design, e o jogador não mexe nela.
##
## Família sem entrada fica só com o ataque básico. É um estado válido, não uma
## lacuna: nem todo bicho precisa de um truque.

const POR_FAMILIA := {
	"Ecos": {
		"id": "lamento", "elemento": Elements.ECO, "recarga": 2, "nome": "Lamento",
		"descricao": "Um som que não deveria existir aqui.",
		"custo_mp": 8.0, "alcance_min": 1, "alcance_max": 3,
		"forma": "unico", "tamanho": 1, "alvo": "inimigo", "tipo": "magico",
		"poder": 1.10, "fx": "eco", "cor": Color(0.65, 0.70, 0.95),
	},
	"Colossos": {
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
	"Espiritos": {
		"id": "sopro_frio", "elemento": Elements.GELO, "recarga": 2, "nome": "Sopro Frio",
		"descricao": "O ar para de servir para respirar.",
		"custo_mp": 9.0, "alcance_min": 1, "alcance_max": 3,
		"forma": "losango", "tamanho": 1, "alvo": "tile", "tipo": "magico",
		"poder": 0.95, "fx": "gelo", "cor": Color(0.62, 0.86, 0.95),
	},
	"Trapaceiros": {
		"id": "bote_torto", "elemento": Elements.SOMBRA, "recarga": 1, "nome": "Bote Torto",
		"descricao": "Vem de um ângulo que não devia dar para vir.",
		"custo_mp": 5.0, "alcance_min": 1, "alcance_max": 1,
		"forma": "unico", "tamanho": 1, "alvo": "inimigo", "tipo": "fisico",
		"poder": 1.30, "fx": "corte", "cor": Color(0.80, 0.65, 0.40),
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
