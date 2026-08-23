class_name Combatant
extends RefCounted

## Instância de batalha de um personagem ou inimigo.
## Além de HP e atributos, carrega a Stamina e a grade de Elementos —
## no lugar de MP, cada Elemento é alocado num nível da grade e se esgota
## ao ser usado, recarregando só ao fim da batalha (modelo Chrono Cross).

const STAMINA_MAX := 7.0
const STAMINA_INICIAL := 7.0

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

## Stamina: pode agir enquanto estiver >= 1. Fica negativa ao usar um golpe
## caro, e nesse caso demora mais para voltar a agir.
var stamina: float = STAMINA_INICIAL

## Bônus de precisão acumulado por acertos — zera quando a Stamina se esgota.
var hit_bonus: int = 0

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
	stamina = minf(STAMINA_MAX, stamina + amount)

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
	used_elements.clear()
