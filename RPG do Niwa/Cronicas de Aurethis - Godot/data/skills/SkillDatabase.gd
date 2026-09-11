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
		_make("ronin_golpe_fendente", "Golpe Fendente", "Ronin", 2, B, "branco", "Dano físico (150%) a um alvo, com chance de atordoar.", "single_enemy", 1.5),
		_make("ronin_lamina_guardiao", "Lâmina do Guardião Eterno", "Ronin", 5, A, "branco", "Dano físico massivo (300%) a um alvo; cura Ronin em 20% do dano causado.", "single_enemy", 3.0),

		_make("lu_golpe_duplo", "Golpe Duplo", "Lu", 2, B, "vermelho", "Dois ataques físicos a um alvo (70% de dano cada).", "single_enemy", 1.4),
		_make("lu_furia_machado_duplo", "Fúria do Machado Duplo", "Lu", 5, A, "vermelho", "Dois golpes físicos em área, ignorando 30% da Defesa inimiga.", "all_enemies", 2.0),

		_make("alan_tiro_rapido", "Tiro Rápido", "Alan", 2, B, "preto", "Disparo físico preciso; Alan sempre age primeiro no turno.", "single_enemy", 1.0),
		_make("alan_rajada_tatica", "Rajada Tática", "Alan", 5, A, "preto", "5 disparos rápidos a um alvo, cada um podendo aplicar veneno.", "single_enemy", 3.0),

		_make("thauan_acorde_certeiro", "Acorde Certeiro", "Thauan", 2, B, "verde", "Ataque sonoro à distância com +10% de chance de crítico.", "single_enemy", 0.4, 0.9),
		_make("thauan_ultimo_refrao", "Último Refrão", "Thauan", 5, A, "verde", "Onda sonora que ignora esquiva; crítico automático contra alvos com menos de 30% HP.", "single_enemy", 0.8, 1.7),

		_make("vicent_lanca_gelo", "Lança de Gelo", "Vicent", 2, B, "azul", "Dano de gelo a um alvo.", "single_enemy", 0.0, 1.2),
		_make("vicent_abismo_congelante", "Abismo Congelante", "Vicent", 5, A, "azul", "Dano de gelo em área com alta chance de congelar.", "all_enemies", 0.0, 2.2),

		_make("bradesco_bola_fogo", "Bola de Fogo", "Bradesko", 2, B, "vermelho", "Dano de fogo a um alvo.", "single_enemy", 0.0, 1.2),
		_make("bradesco_supernova", "Supernova", "Bradesko", 5, A, "vermelho", "Maior dano de fogo em área do grupo.", "all_enemies", 0.0, 3.0),

		_make("gabideus_cura", "Cura", "Gabideus", 2, B, "branco", "Recupera HP de um aliado.", "single_ally", 0.0, 0.0, 1.5),
		_make("gabideus_luz_restauradora", "Luz Restauradora", "Gabideus", 5, A, "branco", "Recupera 100% do HP de um aliado e remove todos os status ruins.", "single_ally", 0.0, 0.0, 5.0),

		_make("lucca_cura_concentrada", "Cura Concentrada", "Lucca", 2, B, "branco", "Recupera uma boa quantidade de HP de um único aliado.", "single_ally", 0.0, 0.0, 2.0),
		_make("lucca_julgamento_sagrado", "Julgamento Sagrado", "Lucca", 5, A, "branco", "Dano de luz a todos os inimigos; cura o grupo em 20% do dano causado.", "all_enemies", 0.0, 2.0),

		_make("kobbin_provocar", "Provocar", "Kobbin", 2, B, "amarelo", "Força os inimigos a atacar Kobbin por 1 turno.", "self"),
		_make("kobbin_muralha_inabalavel", "Muralha Inabalável", "Kobbin", 5, A, "amarelo", "Reduz todo o dano recebido pelo grupo em 50% por 3 turnos.", "all_allies"),

		_make("niwa_golpe_lanca", "Golpe de Lança", "Niwa", 2, B, "amarelo", "Ataque físico básico com alcance estendido.", "single_enemy", 1.0),
		_make("niwa_retribuicao", "Retribuição", "Niwa", 5, A, "amarelo", "Reflete o próximo grande golpe recebido, multiplicado.", "self"),

		_make("bill_soco_rapido", "Soco Rápido", "Bill", 2, B, "verde", "Ataque físico rápido; Bill tende a agir entre os primeiros.", "single_enemy", 1.0),
		_make("bill_punho_mil_ventos", "Punho dos Mil Ventos", "Bill", 5, A, "verde", "Combo de 6 golpes; cada acerto aumenta a Agilidade de Bill.", "single_enemy", 3.0),

		_make("reger_chicotada", "Chicotada", "Reger", 2, B, "verde", "Dano físico a um alvo; reduz sua Defesa em 10%.", "single_enemy", 1.0),
		_make("reger_danca_laminas", "Dança das Lâminas", "Reger", 5, A, "verde", "Reduz Ataque, Defesa e Agilidade de todos os inimigos em 25%.", "all_enemies"),

		_make("juka_disparo_incendiario", "Disparo Incendiário", "Juka", 2, B, "vermelho", "Projétil de brasa disparado de uma arma de fogo compacta.", "single_enemy", 0.7, 0.6),
		_make("juka_barragem_ancestral", "Barragem Ancestral", "Juka", 5, A, "preto", "Sequência de tiros rúnicos que varre todos os inimigos.", "all_enemies", 1.4, 1.1),

		_make("mv_cristal_fogo", "Cristal de Fogo", "MV", 2, B, "azul", "Invocação passiva: o grupo ganha bônus de Ataque enquanto ativa.", "all_allies"),
		_make("mv_pacto_cristal", "Pacto de Cristal", "MV", 5, A, "azul", "Aplica ao grupo o bônus do último cristal usado.", "all_allies"),

		_make("leo_cancao_coragem", "Canção de Coragem", "Léo", 2, B, "preto", "Aumenta o Ataque de todo o grupo.", "all_allies"),
		_make("leo_sinfonia_caos", "Sinfonia do Caos", "Léo", 5, A, "preto", "Aplica uma redução forte e aleatória em todos os inimigos.", "all_enemies"),

		_make("tico_compasso_rapido", "Compasso Rápido", "Tico", 2, B, "branco", "Aumenta a velocidade de turno de um aliado.", "single_ally"),
		_make("tico_compasso_acelerado", "Compasso Acelerado", "Tico", 5, A, "branco", "Concede um turno extra imediato para todo o grupo.", "all_allies"),
	]

	var by_id: Dictionary = {}
	for s in list:
		by_id[s.id] = s
	return by_id
