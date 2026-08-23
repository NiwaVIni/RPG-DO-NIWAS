class_name NodeCatalog
extends RefCounted

## A tabela da rede de progressão. **É o único arquivo que se edita para mudar
## nomes, habilidades, custos ou o desenho da rede.** Nada abaixo daqui inventa
## conteúdo: `ProgressionGraph` só lê o que está escrito neste arquivo.
##
## Os nomes de habilidade e de arquétipo são PROVISÓRIOS. Para trocá-los basta
## mexer em `HABILIDADES` e `TRILHAS` — nenhum outro arquivo cita esses textos.
## Os `id` são o que o resto do jogo usa; troque o `nome` à vontade, mas mude o
## `id` só se também mudar o save (`user://loadout.json`).
##
## ## Desenho da rede
##
## Anéis concêntricos, não uma árvore. A diferença importa: numa árvore, escolher
## um ramo fecha os outros para sempre. Aqui os nós de um mesmo anel são vizinhos
## entre si, então dá para dar a volta e entrar no setor de outro arquétipo sem
## desfazer nada. É isso que sustenta a liberdade de misturar estilos — o
## arquétipo diz por onde se COMEÇA, não onde se termina.
##
##   anel 0  núcleo, um nó só, já adquirido
##   anel 1  dois nós por setor    custo 1
##   anel 2  três nós por setor    custo 1
##   anel 3  quatro nós por setor  custo 2
##   anel 4  quatro nós por setor  custo 2
##   anel 5  dois nós por setor    custo 3, é onde ficam os capstones
##
## As posições são calculadas em coordenadas polares a partir do anel e do índice
## dentro do anel. Não há nenhuma coordenada escrita à mão — mexer no número de
## nós de um anel reacomoda tudo sozinho.

## --- Tipos de nó -------------------------------------------------------------

const FISICO := "fisico"
const MAGIA := "magia"
const DEFESA := "defesa"
const SUPORTE := "suporte"
const MOBILIDADE := "mobilidade"
const ESPECIAL := "especial"

## Cor e rótulo por tipo. A cor é a mesma no nó, na linha e no painel lateral —
## é o que deixa o jogador ler a rede sem legenda depois dos primeiros minutos.
const TIPOS := {
	FISICO: {"nome": "Físico", "cor": Color(0.92, 0.42, 0.34)},
	MAGIA: {"nome": "Magia", "cor": Color(0.56, 0.52, 0.94)},
	DEFESA: {"nome": "Defesa", "cor": Color(0.42, 0.74, 0.92)},
	SUPORTE: {"nome": "Suporte", "cor": Color(0.44, 0.86, 0.62)},
	MOBILIDADE: {"nome": "Mobilidade", "cor": Color(0.96, 0.80, 0.34)},
	ESPECIAL: {"nome": "Especial", "cor": Color(0.94, 0.62, 0.86)},
}


## --- Habilidades (nomes provisórios) -----------------------------------------

## Formato de `TacticalSkill.criar`, com um `tipo_no` a mais que só a rede usa.
## Trocar o `nome` aqui troca em toda a interface e em toda a batalha.
const HABILIDADES := {
	"corte_astral": {
		"id": "corte_astral", "nome": "Corte Astral", "tipo_no": FISICO,
		"descricao": "Um talho que continua depois do alcance da lâmina.",
		"custo_mp": 9.0, "alcance_min": 1, "alcance_max": 2,
		"forma": "linha", "tamanho": 2, "alvo": "tile", "tipo": "fisico",
		"poder": 1.05, "recarga": 2, "elemento": Elements.SOMBRA,
		"fx": "arco", "cor": Color(0.72, 0.62, 0.96),
	},
	"pulso_arcano": {
		"id": "pulso_arcano", "nome": "Pulso Arcano", "tipo_no": MAGIA,
		"descricao": "Solta a carga acumulada em anel ao redor do alvo.",
		"custo_mp": 14.0, "alcance_min": 2, "alcance_max": 4,
		"forma": "losango", "tamanho": 1, "alvo": "tile", "tipo": "magico",
		"poder": 1.15, "recarga": 2, "elemento": Elements.ECO,
		"fx": "estouro", "cor": Color(0.58, 0.66, 0.98),
	},
	"guarda_interna": {
		"id": "guarda_interna", "nome": "Guarda Interna", "tipo_no": DEFESA,
		"descricao": "Fecha a postura e devolve fôlego a quem está ao lado.",
		"custo_mp": 10.0, "alcance_min": 0, "alcance_max": 1,
		"forma": "cruz", "tamanho": 1, "alvo": "tile", "tipo": "cura",
		"poder": 0.55, "recarga": 2, "elemento": Elements.TERRA,
		"fx": "aura", "cor": Color(0.52, 0.80, 0.94),
	},
	"passo_veloz": {
		"id": "passo_veloz", "nome": "Passo Veloz", "tipo_no": MOBILIDADE,
		"descricao": "Avança e golpeia antes de o pé assentar.",
		"custo_mp": 7.0, "alcance_min": 1, "alcance_max": 3,
		"forma": "unico", "tamanho": 1, "alvo": "inimigo", "tipo": "fisico",
		"poder": 0.95, "recarga": 1, "elemento": Elements.FISICO,
		"fx": "impacto", "cor": Color(0.98, 0.86, 0.44),
	},
	"lamina_crescente": {
		"id": "lamina_crescente", "nome": "Lâmina Crescente", "tipo_no": FISICO,
		"descricao": "Golpe ascendente que abre a guarda de quem aparar.",
		"custo_mp": 12.0, "alcance_min": 1, "alcance_max": 1,
		"forma": "unico", "tamanho": 1, "alvo": "inimigo", "tipo": "fisico",
		"poder": 1.55, "recarga": 2, "elemento": Elements.FISICO,
		"fx": "arco", "cor": Color(0.96, 0.56, 0.40),
	},
	"foco_vital": {
		"id": "foco_vital", "nome": "Foco Vital", "tipo_no": SUPORTE,
		"descricao": "Concentra a própria ânima e recompõe o corpo.",
		"custo_mp": 11.0, "alcance_min": 0, "alcance_max": 2,
		"forma": "unico", "tamanho": 1, "alvo": "aliado", "tipo": "cura",
		"poder": 0.95, "recarga": 1, "elemento": Elements.LUZ,
		"fx": "aura", "cor": Color(0.56, 0.94, 0.70),
	},
	"chama_runica": {
		"id": "chama_runica", "nome": "Chama Rúnica", "tipo_no": MAGIA,
		"descricao": "Acende a runa gravada no chão sob o alvo.",
		"custo_mp": 13.0, "alcance_min": 2, "alcance_max": 4,
		"forma": "unico", "tamanho": 1, "alvo": "inimigo", "tipo": "magico",
		"poder": 1.45, "recarga": 2, "elemento": Elements.BRASA,
		"fx": "coluna", "cor": Color(0.98, 0.62, 0.30),
	},
	"eco_curativo": {
		"id": "eco_curativo", "nome": "Eco Curativo", "tipo_no": SUPORTE,
		"descricao": "Um refrão curto que alcança todo o grupo por perto.",
		"custo_mp": 18.0, "alcance_min": 0, "alcance_max": 3,
		"forma": "losango", "tamanho": 1, "alvo": "tile", "tipo": "cura",
		"poder": 0.70, "recarga": 3, "elemento": Elements.ECO,
		"fx": "aura", "cor": Color(0.62, 0.92, 0.86),
	},
	"postura_firme": {
		"id": "postura_firme", "nome": "Postura Firme", "tipo_no": DEFESA,
		"descricao": "Planta os dois pés e desconta o próximo baque.",
		"custo_mp": 8.0, "alcance_min": 0, "alcance_max": 0,
		"forma": "unico", "tamanho": 1, "alvo": "aliado", "tipo": "cura",
		"poder": 0.60, "recarga": 2, "elemento": Elements.TERRA,
		"fx": "aura", "cor": Color(0.46, 0.70, 0.94),
	},
	"impacto_etereo": {
		"id": "impacto_etereo", "nome": "Impacto Etéreo", "tipo_no": ESPECIAL,
		"descricao": "Atravessa a guarda como se ela não estivesse ali.",
		"custo_mp": 20.0, "alcance_min": 1, "alcance_max": 3,
		"forma": "cruz", "tamanho": 1, "alvo": "tile", "tipo": "magico",
		"poder": 1.35, "recarga": 3, "elemento": Elements.SOMBRA,
		"fx": "estouro", "cor": Color(0.90, 0.60, 0.94),
	},
}


## --- Arquétipos (nomes provisórios) ------------------------------------------

## Cada trilha ocupa um setor da rede e diz apenas onde o personagem COMEÇA. O
## `angulo` é em graus, medido do topo no sentido horário.
const TRILHAS := {
	"guerreiro_arcano": {
		"nome": "Guerreiro Arcano", "angulo": 270.0,
		"resumo": "Bate e conjura pela mesma mão.",
		"cor": Color(0.86, 0.52, 0.62),
	},
	"guardiao": {
		"nome": "Guardião", "angulo": 30.0,
		"resumo": "Segura a linha e sustenta quem está atrás.",
		"cor": Color(0.44, 0.72, 0.92),
	},
	"errante": {
		"nome": "Errante", "angulo": 150.0,
		"resumo": "Chega antes, corta fundo e sai.",
		"cor": Color(0.92, 0.78, 0.42),
	},
}

const TRILHA_PADRAO := "guerreiro_arcano"


## --- Passivas ----------------------------------------------------------------

## Só existem passivas com efeito REAL e conferível na batalha. Nada de
## "passiva decorativa": se aparece na rede, muda um número que o jogador
## consegue ver na ficha.
const PASSIVAS := {
	"economia": {
		"nome": "Sopro Contido",
		"descricao": "Toda habilidade custa 20% menos MP.",
	},
	"projecao": {
		"nome": "Projeção Longa",
		"descricao": "Todas as suas habilidades alcançam um passo a mais.",
	},
}


## --- A rede ------------------------------------------------------------------

## Custo em pontos por anel.
const CUSTO_POR_ANEL := [0, 1, 1, 2, 2, 3]

## Distância entre anéis, em unidades de desenho. A tela normaliza depois.
const RAIO_ANEL := 92.0

## Quantos nós cada setor tem em cada anel.
const NOS_POR_SETOR := [0, 2, 3, 4, 4, 2]

## O conteúdo, setor por setor e anel por anel.
##
## Cada entrada é `[tipo, atributo, valor]` para nó de atributo, ou
## `["skill", id_da_habilidade]`, ou `["passiva", id_da_passiva]`.
## A ordem dentro do anel é a ordem angular, da borda esquerda do setor para a
## direita.
const SETORES := {
	"guerreiro_arcano": [
		[],
		[[FISICO, "atk", 3], [MAGIA, "mat", 3]],
		[[FISICO, "atk", 4], [MAGIA, "mmp", 8], [MAGIA, "mat", 4]],
		[[FISICO, "atk", 5], ["skill", "lamina_crescente"], [MAGIA, "mat", 5], [MAGIA, "mmp", 10]],
		[[FISICO, "atk", 6], [DEFESA, "mhp", 26], ["skill", "chama_runica"], [MAGIA, "mat", 7]],
		[["skill", "corte_astral"], ["passiva", "economia"]],
	],
	"guardiao": [
		[],
		[[DEFESA, "def", 3], [DEFESA, "mhp", 20]],
		[[DEFESA, "def", 4], [SUPORTE, "mdf", 4], [DEFESA, "mhp", 24]],
		[[DEFESA, "def", 5], ["skill", "postura_firme"], [SUPORTE, "mdf", 5], [SUPORTE, "mmp", 10]],
		[[DEFESA, "mhp", 32], [DEFESA, "def", 6], ["skill", "foco_vital"], [SUPORTE, "mdf", 7]],
		[["skill", "guarda_interna"], ["skill", "eco_curativo"]],
	],
	"errante": [
		[],
		[[MOBILIDADE, "agi", 3], [FISICO, "luk", 3]],
		[[MOBILIDADE, "agi", 4], [MOBILIDADE, "mobilidade", 1], [FISICO, "luk", 4]],
		[[MOBILIDADE, "agi", 5], ["skill", "passo_veloz"], [FISICO, "atk", 4], [FISICO, "luk", 5]],
		[[MOBILIDADE, "agi", 6], [MOBILIDADE, "alcance", 1], [FISICO, "luk", 6], ["skill", "pulso_arcano"]],
		[["passiva", "projecao"], ["skill", "impacto_etereo"]],
	],
}

## Nó do centro. Já vem adquirido para todo mundo: sem um ponto de partida
## comum, o primeiro nó de cada trilha não teria vizinho e nada seria
## desbloqueável.
const NUCLEO := "nucleo"

## Requisito extra dos capstones (anel 5): quantos nós do setor é preciso ter
## antes de encostar neles. Adjacência sozinha deixaria o capstone barato demais
## para quem chegasse pela borda de outro setor.
const EXIGENCIA_CAPSTONE := 5


## --- Rótulos -----------------------------------------------------------------

## Nome curto de cada atributo, para o painel do nó. Fica aqui e não no painel
## porque é texto de conteúdo, e todo texto de conteúdo mora neste arquivo.
const NOMES_DE_ATRIBUTO := {
	"mhp": "Vigor", "mmp": "Ânima", "atk": "Golpe", "def": "Guarda",
	"mat": "Arcano", "mdf": "Resguardo", "agi": "Presteza", "luk": "Sorte",
	"mobilidade": "Movimento", "alcance": "Alcance",
}


static func nome_de_atributo(stat: String) -> String:
	return String(NOMES_DE_ATRIBUTO.get(stat, stat))


static func cor_do_tipo(tipo: String) -> Color:
	var d: Variant = TIPOS.get(tipo, null)
	return Color(0.8, 0.8, 0.85) if d == null else Color(d["cor"])


static func nome_do_tipo(tipo: String) -> String:
	var d: Variant = TIPOS.get(tipo, null)
	return tipo if d == null else String(d["nome"])


static func trilhas() -> Array:
	return TRILHAS.keys()


static func nome_da_trilha(id: String) -> String:
	var d: Variant = TRILHAS.get(id, null)
	return id if d == null else String(d["nome"])


## Pontos que um personagem tem no total, pelo nível. Generoso o bastante para a
## primeira escolha acontecer logo, curto o bastante para ela custar algo.
static func pontos_totais(nivel: int) -> int:
	return 4 + maxi(1, nivel)
