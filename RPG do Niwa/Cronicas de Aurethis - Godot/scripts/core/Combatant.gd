class_name Combatant
extends RefCounted

## Instância de batalha de um personagem ou inimigo.
## Além de HP e atributos, carrega a Stamina e a grade de Elementos —
## no lugar de MP, cada Elemento é alocado num nível da grade e se esgota
## ao ser usado, recarregando só ao fim da batalha (modelo Chrono Cross).

const STAMINA_MAX := 7.0
const STAMINA_INICIAL := 7.0

## Carga elemental: nunca cai abaixo de 1 (o nível 1 da grade está sempre
## disponível) e nunca passa de 8 (o topo da grade).
const ELEMENT_POWER_MIN := 1
const ELEMENT_POWER_MAX := 8

var display_name: String = ""
var is_enemy: bool = false
var level: int = 1

var max_hp: int = 1
var hp: int = 1

var atk: float = 0.0
var def: float = 0.0
var mat: float = 0.0
var mdf: float = 0.0
var agi: float = 0.0
var luk: float = 0.0

## Cor elemental do combatente — chave de FieldEffect.COLORS. É a afinidade
## que decide como o Efeito de Campo trata este combatente.
var element_color: String = "branco"

## Stamina: pode agir enquanto estiver >= 1. Fica negativa ao usar um golpe
## caro, e nesse caso demora mais para voltar a agir.
var stamina: float = STAMINA_INICIAL

## Bônus de precisão acumulado por acertos — zera quando a Stamina se esgota.
var hit_bonus: int = 0

## Ritmo com que este combatente recupera Stamina quando os outros agem.
## 1.0 é o padrão; acima disso volta a agir mais cedo. Multiplica TODA
## recuperação, então é o botão único de balanceamento de ritmo.
var stamina_recovery: float = 1.0

## Carga elemental acumulada acertando golpes físicos (Fraco +1, Forte +2,
## Feroz +3). É ela que libera a grade: um Elemento de nível 4 só sai com
## carga >= 4, e conjurar gasta a carga de volta. O ciclo é bater para conjurar.
var element_power: int = ELEMENT_POWER_MIN

## Elementos equipados na grade: nível (int) -> Array[SkillData]
var element_grid: Dictionary = {}

## Ids dos Elementos já gastos nesta batalha.
var used_elements: Dictionary = {}

var character_data: CharacterData
var enemy_data: EnemyData

static func from_character(data: CharacterData, at_level: int, all_skills: Dictionary) -> Combatant:
	var c := Combatant.new()
	c.display_name = data.character_name
	c.is_enemy = false
	c.level = at_level
	c.character_data = data
	c.max_hp = int(round(data.mhp(at_level)))
	c.hp = c.max_hp
	c.atk = data.atk(at_level)
	c.def = data.def(at_level)
	c.mat = data.mat(at_level)
	c.mdf = data.mdf(at_level)
	c.agi = data.agi(at_level)
	c.luk = data.luk(at_level)
	for id in data.skill_ids:
		if all_skills.has(id):
			var skill: SkillData = all_skills[id]
			if not c.element_grid.has(skill.element_level):
				c.element_grid[skill.element_level] = []
			c.element_grid[skill.element_level].append(skill)
	c.element_color = _cor_dominante(c.element_grid)
	return c

## `nivel_medio_grupo` aplica a escala do GDD (seção 6): só elites e chefes
## acompanham o nível do grupo — inimigo comum fica fraco no backtracking,
## que é justamente a intenção do documento. Passe -1 para não escalar.
static func from_enemy(data: EnemyData, nivel_medio_grupo: float = -1.0) -> Combatant:
	var c := Combatant.new()
	c.display_name = data.enemy_name
	c.is_enemy = true
	c.level = data.level
	c.enemy_data = data

	var escala := func(valor: float) -> float:
		if nivel_medio_grupo < 0.0 or not data.is_boss:
			return valor
		return StatFormulas.scale_enemy_stat(valor, nivel_medio_grupo, float(data.level), true)

	c.max_hp = int(escala.call(data.mhp))
	c.hp = c.max_hp
	c.atk = escala.call(data.atk)
	c.def = escala.call(data.def)
	c.mat = escala.call(data.mat)
	c.mdf = escala.call(data.mdf)
	c.agi = data.agi
	c.luk = data.luk
	return c

## Cor dominante entre os Elementos que o personagem carrega. O campo
## `element` do CharacterData é texto solto ("Físico", "Luz/Cura"), então a
## afinidade real vem da grade, que é dado estruturado.
static func _cor_dominante(grade: Dictionary) -> String:
	var contagem := {}
	for nivel in grade.keys():
		for skill in grade[nivel]:
			contagem[skill.color] = int(contagem.get(skill.color, 0)) + 1
	var melhor := ""
	for cor in contagem.keys():
		if melhor == "" or contagem[cor] > contagem[melhor]:
			melhor = cor
	return melhor if melhor != "" else "branco"

func is_alive() -> bool:
	return hp > 0

func take_damage(amount: int) -> void:
	hp = clamp(hp - amount, 0, max_hp)

func heal(amount: int) -> void:
	hp = clamp(hp + amount, 0, max_hp)

func hp_ratio() -> float:
	return float(hp) / float(max_hp) if max_hp > 0 else 0.0

func stamina_ratio() -> float:
	return clampf(stamina / STAMINA_MAX, 0.0, 1.0)

## Pode agir? No Chrono Cross basta ter 1 ponto de Stamina.
func can_act() -> bool:
	return is_alive() and stamina >= 1.0

func spend_stamina(amount: float) -> void:
	stamina -= amount
	if stamina < 1.0:
		hit_bonus = 0

## Recupera Stamina quando outros agem. Nunca passa do máximo.
func recover_stamina(amount: float) -> void:
	stamina = minf(STAMINA_MAX, stamina + amount * stamina_recovery)

## Acertar um golpe físico carrega o Elemento.
func ganhar_element_power(amount: int) -> void:
	element_power = clampi(element_power + amount, ELEMENT_POWER_MIN, ELEMENT_POWER_MAX)

## Conjurar descarrega. Não zera de vez: o nível 1 nunca é trancado, senão um
## personagem sem carga ficaria sem nenhuma ação mágica até bater de novo.
func gastar_element_power(amount: int) -> void:
	element_power = clampi(element_power - amount, ELEMENT_POWER_MIN, ELEMENT_POWER_MAX)

func element_power_ratio() -> float:
	return float(element_power) / float(ELEMENT_POWER_MAX)

func niveis_da_grade() -> Array:
	var niveis := element_grid.keys()
	niveis.sort()
	return niveis

func elemento_disponivel(skill: SkillData) -> bool:
	return not used_elements.has(skill.id)

func consumir_elemento(skill: SkillData) -> void:
	used_elements[skill.id] = true

func reset_para_nova_batalha() -> void:
	stamina = STAMINA_INICIAL
	hit_bonus = 0
	element_power = ELEMENT_POWER_MIN
	used_elements.clear()
