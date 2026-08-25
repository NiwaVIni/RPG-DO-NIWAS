class_name BuildLibrary
extends RefCounted

## A curva base de atributos e as builds disponíveis.
##
## TODO personagem usa a curva BASE. Nenhum nasce mais forte ou mais frágil que
## outro — o que os separa em campo é a build que o jogador pendurou neles. Isso
## é o ponto: a pergunta "quem é o meu curandeiro?" tem que ser uma decisão, não
## uma consulta à ficha.
##
## Quer criar uma build sua? Copie um bloco de BUILDS, troque o `id` e os
## multiplicadores. O jogo lê este dicionário direto, não há registro separado.

## valor(nivel) = base + crescimento * (nivel - 1)
const BASE := {
	"mhp": {"base": 130.0, "cresc": 22.0},
	"mmp": {"base": 40.0,  "cresc": 5.0},
	"atk": {"base": 16.0,  "cresc": 2.8},
	"def": {"base": 14.0,  "cresc": 2.2},
	"mat": {"base": 16.0,  "cresc": 2.8},
	"mdf": {"base": 14.0,  "cresc": 2.2},
	"agi": {"base": 12.0,  "cresc": 1.3},
	"luk": {"base": 10.0,  "cresc": 1.2},
}

## Os multiplicadores são deliberadamente extremos. Build morna não é escolha —
## se todas dessem conta de tudo, atribuir papéis não teria peso nenhum.
## MOBILIDADE: a faixa inteira do elenco vive entre 3 e 5, e isso é
## proposital.
##
## Movimento é o recurso mais caro de um jogo tático, porque é ele que
## decide quem alcança quem neste turno. Com o máximo em 6 e o mínimo em 3,
## a Lâmina atravessava metade do tabuleiro numa vez e o tabuleiro deixava
## de ter geografia: não havia posição ruim, porque no turno seguinte ela
## estaria em qualquer outra. Encolher o teto para 5 devolve valor a
## chegar primeiro — e mantém a Lâmina duas casas à frente do Baluarte,
## que é a diferença que o jogador realmente sente.
##
## O terreno conta junto: escombro custa 2 e água custa 3, então 4 de
## mobilidade são quatro casas no plano e menos de duas atravessando lama.
## É por isso que o número parece baixo e não é.
const BUILDS := {
	"vanguarda": {
		"id": "vanguarda", "nome": "Vanguarda", "papel": "Linha de frente",
		"descricao": "Entra primeiro e abre espaço batendo em tudo ao redor.",
		"mhp": 1.10, "mmp": 0.60, "atk": 1.25, "def": 1.05,
		"mat": 0.65, "mdf": 0.85, "agi": 0.95, "luk": 1.00,
		"mobilidade": 4, "alcance": 1, "paleta": "aco",
		"habilidade": {
			"id": "corte_em_arco", "elemento": Elements.FISICO, "recarga": 1, "nome": "Corte em Arco",
			"descricao": "Gira a arma e alcança tudo que estiver colado.",
			"custo_mp": 6.0, "alcance_min": 0, "alcance_max": 0,
			"forma": "cruz", "tamanho": 1, "alvo": "tile", "tipo": "fisico",
			"poder": 0.85, "fx": "arco", "cor": Color(0.95, 0.72, 0.35),
		},
	},
	"baluarte": {
		"id": "baluarte", "nome": "Baluarte", "papel": "Segura posição",
		"descricao": "Difícil de mover e difícil de derrubar. Anda pouco.",
		"mhp": 1.35, "mmp": 0.60, "atk": 0.90, "def": 1.35,
		"mat": 0.60, "mdf": 1.15, "agi": 0.75, "luk": 0.95,
		"mobilidade": 3, "alcance": 1, "paleta": "ferro",
		"habilidade": {
			"id": "baque_de_escudo", "elemento": Elements.FISICO, "recarga": 1, "nome": "Baque de Escudo",
			"descricao": "Empurra o peso inteiro do escudo contra quem está colado.",
			"custo_mp": 5.0, "alcance_min": 1, "alcance_max": 1,
			"forma": "unico", "tamanho": 1, "alvo": "inimigo", "tipo": "fisico",
			"poder": 1.25, "fx": "impacto", "cor": Color(0.78, 0.80, 0.86),
		},
	},
	"lamina": {
		"id": "lamina", "nome": "Lâmina", "papel": "Flanqueia",
		"descricao": "Anda longe e cobra caro pelas costas. Frágil se for pega.",
		"mhp": 0.85, "mmp": 0.70, "atk": 1.15, "def": 0.80,
		"mat": 0.65, "mdf": 0.85, "agi": 1.40, "luk": 1.35,
		"mobilidade": 5, "alcance": 1, "paleta": "sombra",
		"habilidade": {
			"id": "estocada_sombria", "elemento": Elements.SOMBRA, "recarga": 1, "nome": "Estocada Sombria",
			"descricao": "Entrada rápida por baixo da guarda. Cruel pelas costas.",
			"custo_mp": 6.0, "alcance_min": 1, "alcance_max": 1,
			"forma": "unico", "tamanho": 1, "alvo": "inimigo", "tipo": "fisico",
			"poder": 1.35, "fx": "corte", "cor": Color(0.60, 0.45, 0.80),
		},
	},
	"punho": {
		"id": "punho", "nome": "Punho", "papel": "Perseguidor",
		"descricao": "Chega onde os outros não chegam e bate forte quando chega.",
		"mhp": 1.05, "mmp": 0.70, "atk": 1.20, "def": 0.95,
		"mat": 0.70, "mdf": 0.90, "agi": 1.15, "luk": 1.05,
		"mobilidade": 4, "alcance": 1, "paleta": "linho",
		"habilidade": {
			"id": "palma_ascendente", "elemento": Elements.FISICO, "recarga": 1, "nome": "Palma Ascendente",
			"descricao": "Um golpe seco de baixo para cima, com o corpo inteiro.",
			"custo_mp": 5.0, "alcance_min": 1, "alcance_max": 1,
			"forma": "unico", "tamanho": 1, "alvo": "inimigo", "tipo": "fisico",
			"poder": 1.30, "fx": "impacto", "cor": Color(0.95, 0.85, 0.55),
		},
	},
	"cinza": {
		"id": "cinza", "nome": "Cinza", "papel": "Artilharia",
		"descricao": "Estoura um grupo inteiro de longe. Não aguenta um golpe.",
		"mhp": 0.75, "mmp": 1.50, "atk": 0.60, "def": 0.70,
		"mat": 1.40, "mdf": 1.10, "agi": 0.90, "luk": 1.00,
		"mobilidade": 3, "alcance": 2, "paleta": "brasa",
		"habilidade": {
			"id": "lanca_de_cinzas", "elemento": Elements.BRASA, "recarga": 2, "nome": "Lança de Cinzas",
			"descricao": "Brasa comprimida que estoura ao tocar o chão.",
			"custo_mp": 10.0, "alcance_min": 2, "alcance_max": 4,
			"forma": "losango", "tamanho": 1, "alvo": "tile", "tipo": "magico",
			"poder": 1.15, "fx": "chama", "cor": Color(1.00, 0.55, 0.25),
		},
	},
	"vigilia": {
		"id": "vigilia", "nome": "Vigília", "papel": "Sustenta",
		"descricao": "Mantém a linha de pé. Sozinha, não resolve nada.",
		"mhp": 0.85, "mmp": 1.60, "atk": 0.65, "def": 0.90,
		"mat": 1.15, "mdf": 1.25, "agi": 1.00, "luk": 1.05,
		"mobilidade": 3, "alcance": 1, "paleta": "luz",
		"habilidade": {
			"id": "balsamo_de_vaelthar", "elemento": Elements.LUZ, "recarga": 1, "nome": "Bálsamo de Vaelthar",
			"descricao": "A luz velha do santuário ainda fecha ferida.",
			"custo_mp": 8.0, "alcance_min": 0, "alcance_max": 3,
			"forma": "unico", "tamanho": 1, "alvo": "aliado", "tipo": "cura",
			"poder": 1.50, "fx": "cura", "cor": Color(0.70, 0.95, 0.80),
		},
	},
	"raiz": {
		"id": "raiz", "nome": "Raiz", "papel": "Controle de área",
		"descricao": "Trabalha o terreno. Acerta grupos parados de perto.",
		"mhp": 0.90, "mmp": 1.50, "atk": 0.65, "def": 0.85,
		"mat": 1.30, "mdf": 1.15, "agi": 0.85, "luk": 1.00,
		"mobilidade": 3, "alcance": 2, "paleta": "terra",
		"habilidade": {
			"id": "chamado_telurico", "elemento": Elements.TERRA, "recarga": 2, "nome": "Chamado Telúrico",
			"descricao": "Chama o que dorme sob a laje. O chão responde.",
			"custo_mp": 12.0, "alcance_min": 1, "alcance_max": 3,
			"forma": "losango", "tamanho": 1, "alvo": "tile", "tipo": "magico",
			"poder": 1.05, "fx": "terra", "cor": Color(0.72, 0.58, 0.36),
		},
	},
	"cantico": {
		"id": "cantico", "nome": "Cântico", "papel": "Cura em grupo",
		"descricao": "Levanta vários de uma vez, se estiverem juntos.",
		"mhp": 0.90, "mmp": 1.40, "atk": 0.70, "def": 0.85,
		"mat": 1.10, "mdf": 1.10, "agi": 1.15, "luk": 1.10,
		"mobilidade": 4, "alcance": 1, "paleta": "seda",
		"habilidade": {
			"id": "refrao_de_vigilia", "elemento": Elements.ECO, "recarga": 2, "nome": "Refrão de Vigília",
			"descricao": "Uma nota sustentada que reanima quem está por perto.",
			"custo_mp": 9.0, "alcance_min": 0, "alcance_max": 2,
			"forma": "losango", "tamanho": 1, "alvo": "tile", "tipo": "cura",
			"poder": 0.90, "fx": "cura", "cor": Color(0.75, 0.88, 1.00),
		},
	},
}

## Usada quando um personagem entra em campo sem build atribuída. Deliberadamente
## a mais genérica: entrar sem escolher deveria parecer uma escolha não feita.
const PADRAO := "vanguarda"


static func ids() -> Array:
	return BUILDS.keys()


static func obter(id: String) -> TacticalBuild:
	var d: Variant = BUILDS.get(id, BUILDS[PADRAO])
	return TacticalBuild.criar(d)


## Valor bruto de um atributo no nível, antes do multiplicador da build.
static func base_de(stat: String, nivel: int) -> float:
	var c: Variant = BASE.get(stat, null)
	if c == null:
		return 0.0
	return float(c["base"]) + float(c["cresc"]) * float(maxi(1, nivel) - 1)
