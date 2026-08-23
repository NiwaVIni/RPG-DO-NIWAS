class_name SkillDatabase
extends RefCounted

## Elementos de exemplo usados no protótipo (2 por personagem: o ativo básico
## de Tier 2 e a assinatura de Tier 5). Nomes e descrições vêm de
## Descricoes_Habilidades.md; a alocação por nível de grade e a cor elemental
## seguem o modelo Chrono Cross, mapeadas a partir do elemento de cada
## personagem no GDD seção 3.
##
## A árvore de BP completa (20 nós por personagem) entra numa fase futura.

## Conjurar custa a barra inteira de Stamina (o máximo é 7). Quem usa um
## Elemento fica devendo ritmo: a Stamina vai a zero ou abaixo e o personagem
## demora a voltar a agir. Junto com a carga elemental e com o gasto único por
## batalha, é o que impede que Elemento vire a ação padrão.
const CUSTO_STAMINA_ELEMENTO := 7.0

const NIVEL_BASICO := 1
const NIVEL_ASSINATURA := 4

static func _make(id: String, name: String, owner: String, tier: int, nivel: int,
		cor: String, desc: String, target: String,
		phys: float = 0.0, mag: float = 0.0, heal: float = 0.0) -> SkillData:
	var s := SkillData.new()
	s.id = id
	s.skill_name = name
	s.owner_character = owner
	s.tier = tier
	s.element_level = nivel
	s.color = cor
	s.stamina_cost = CUSTO_STAMINA_ELEMENTO
	s.description = desc
	s.target_type = target
	s.physical_power = phys
	s.magical_power = mag
	s.heal_power = heal
	return s

static func build_all() -> Dictionary:
	var B := NIVEL_BASICO
	var A := NIVEL_ASSINATURA
	var list: Array[SkillData] = [
		_make("kael_golpe_fendente", "Golpe Fendente", "Kael", 2, B, "branco", "Dano físico (150%) a um alvo, com chance de atordoar.", "single_enemy", 1.5),
		_make("kael_lamina_guardiao", "Lâmina do Guardião Eterno", "Kael", 5, A, "branco", "Dano físico massivo (300%) a um alvo; cura Kael em 20% do dano causado.", "single_enemy", 3.0),

		_make("brenna_golpe_duplo", "Golpe Duplo", "Brenna", 2, B, "vermelho", "Dois ataques físicos a um alvo (70% de dano cada).", "single_enemy", 1.4),
		_make("brenna_furia_machado_duplo", "Fúria do Machado Duplo", "Brenna", 5, A, "vermelho", "Dois golpes físicos em área, ignorando 30% da Defesa inimiga.", "all_enemies", 2.0),

		_make("sable_corte_rapido", "Corte Rápido", "Sable", 2, B, "preto", "Ataque físico; Sable sempre age primeiro no turno.", "single_enemy", 1.0),
		_make("sable_mil_cortes", "Mil Cortes", "Sable", 5, A, "preto", "5 ataques rápidos a um alvo, cada um podendo aplicar veneno.", "single_enemy", 3.0),

		_make("rook_flecha_certeira", "Flecha Certeira", "Rook", 2, B, "verde", "Ataque à distância com +10% de chance de crítico.", "single_enemy", 1.1),
		_make("rook_flecha_juizo", "Flecha do Juízo", "Rook", 5, A, "verde", "Dano perfurante que ignora esquiva; crítico automático contra alvos com menos de 30% HP.", "single_enemy", 2.5),

		_make("ondina_lanca_gelo", "Lança de Gelo", "Ondina", 2, B, "azul", "Dano de gelo a um alvo.", "single_enemy", 0.0, 1.2),
		_make("ondina_abismo_congelante", "Abismo Congelante", "Ondina", 5, A, "azul", "Dano de gelo em área com alta chance de congelar.", "all_enemies", 0.0, 2.2),

		_make("pyrrhus_bola_fogo", "Bola de Fogo", "Pyrrhus", 2, B, "vermelho", "Dano de fogo a um alvo.", "single_enemy", 0.0, 1.2),
		_make("pyrrhus_supernova", "Supernova", "Pyrrhus", 5, A, "vermelho", "Maior dano de fogo em área do grupo.", "all_enemies", 0.0, 3.0),

		_make("wren_cura", "Cura", "Wren", 2, B, "branco", "Recupera HP de um aliado.", "single_ally", 0.0, 0.0, 1.5),
		_make("wren_luz_restauradora", "Luz Restauradora", "Wren", 5, A, "branco", "Recupera 100% do HP de um aliado e remove todos os status ruins.", "single_ally", 0.0, 0.0, 5.0),

		_make("tobias_cura_concentrada", "Cura Concentrada", "Tobias", 2, B, "branco", "Recupera uma boa quantidade de HP de um único aliado.", "single_ally", 0.0, 0.0, 2.0),
		_make("tobias_julgamento_sagrado", "Julgamento Sagrado", "Tobias", 5, A, "branco", "Dano de luz a todos os inimigos; cura o grupo em 20% do dano causado.", "all_enemies", 0.0, 2.0),

		_make("garrik_provocar", "Provocar", "Garrik", 2, B, "amarelo", "Força os inimigos a atacar Garrik por 1 turno.", "self"),
		_make("garrik_muralha_inabalavel", "Muralha Inabalável", "Garrik", 5, A, "amarelo", "Reduz todo o dano recebido pelo grupo em 50% por 3 turnos.", "all_allies"),

		_make("ymira_golpe_lanca", "Golpe de Lança", "Ymira", 2, B, "amarelo", "Ataque físico básico com alcance estendido.", "single_enemy", 1.0),
		_make("ymira_retribuicao", "Retribuição", "Ymira", 5, A, "amarelo", "Reflete o próximo grande golpe recebido, multiplicado.", "self"),

		_make("fenn_soco_rapido", "Soco Rápido", "Fenn", 2, B, "verde", "Ataque físico rápido; Fenn tende a agir entre os primeiros.", "single_enemy", 1.0),
		_make("fenn_punho_mil_ventos", "Punho dos Mil Ventos", "Fenn", 5, A, "verde", "Combo de 6 golpes; cada acerto aumenta a Agilidade de Fenn.", "single_enemy", 3.0),

		_make("kiri_chicotada", "Chicotada", "Kiri", 2, B, "verde", "Dano físico a um alvo; reduz sua Defesa em 10%.", "single_enemy", 1.0),
		_make("kiri_danca_laminas", "Dança das Lâminas", "Kiri", 5, A, "verde", "Reduz Ataque, Defesa e Agilidade de todos os inimigos em 25%.", "all_enemies"),

		_make("orin_invocar_salamandra", "Invocar Salamandra", "Orin", 2, B, "vermelho", "Invoca um espírito de fogo que ataca automaticamente por 2 turnos.", "single_enemy", 0.0, 1.0),
		_make("orin_convocacao_ancestral", "Convocação Ancestral", "Orin", 5, A, "preto", "Invoca um espírito elemental poderoso que luta por 3 turnos.", "all_enemies", 0.0, 2.5),

		_make("sela_cristal_fogo", "Cristal de Fogo", "Sela", 2, B, "azul", "Invocação passiva: o grupo ganha bônus de Ataque enquanto ativa.", "all_allies"),
		_make("sela_pacto_cristal", "Pacto de Cristal", "Sela", 5, A, "azul", "Aplica ao grupo o bônus do último cristal usado.", "all_allies"),

		_make("vex_cancao_coragem", "Canção de Coragem", "Vex", 2, B, "preto", "Aumenta o Ataque de todo o grupo.", "all_allies"),
		_make("vex_sinfonia_caos", "Sinfonia do Caos", "Vex", 5, A, "preto", "Aplica uma redução forte e aleatória em todos os inimigos.", "all_enemies"),

		_make("nyla_compasso_rapido", "Compasso Rápido", "Nyla", 2, B, "branco", "Aumenta a velocidade de turno de um aliado.", "single_ally"),
		_make("nyla_compasso_acelerado", "Compasso Acelerado", "Nyla", 5, A, "branco", "Concede um turno extra imediato para todo o grupo.", "all_allies"),
	]

	var by_id: Dictionary = {}
	for s in list:
		by_id[s.id] = s
	return by_id
