class_name StatFormulas
extends RefCounted

## Fórmulas do GDD_Projeto_RPG.md, seções 4.1 e 6.

## XP necessário para o nível N = 20 * N^2.5
static func xp_required(level: int) -> int:
	return int(round(20.0 * pow(float(level), 2.5)))

## BP ganho por batalha = 5 + (nível médio dos inimigos * 2)
static func bp_reward(enemy_avg_level: float) -> int:
	return int(round(5.0 + enemy_avg_level * 2.0))

## Atributo do inimigo = base * (1 + fator * (nivel_medio_grupo - nivel_referencia_area))
## fator = 0.12 para inimigos comuns/elite, 0.18 para chefes.
static func scale_enemy_stat(base: float, group_avg_level: float, area_ref_level: float, is_boss: bool = false) -> float:
	var factor := 0.18 if is_boss else 0.12
	return base * (1.0 + factor * (group_avg_level - area_ref_level))

## Constante de mitigação. Quanto maior, menos a Defesa protege.
## Com K=60 e Defesa 40 (Tanque no nível 5), passam 60% do dano; com Defesa
## 394 (Tanque no nível 99), passam 13%. Nunca chega a zero.
const K_MITIGACAO := 60.0

## Mitigação proporcional em vez de subtração. A fórmula antiga
## (`ataque × poder − defesa`) zerava contra Defesa alta: o Tanque ficava
## imune aos inimigos comuns e levava sempre o mínimo de 1 de dano, e isso
## piorava a cada nível porque a Defesa dele cresce +3,8 por nível.
static func _mitigar(bruto: float, defesa: float) -> int:
	var passou := bruto * (K_MITIGACAO / (K_MITIGACAO + maxf(0.0, defesa)))
	return int(round(maxf(1.0, passou)))

static func physical_damage(attacker_atk: float, defender_def: float, power: float) -> int:
	return _mitigar(attacker_atk * power, defender_def)

## A Defesa Mágica pesa menos que a física, mantendo a magia como a via
## que atravessa inimigos blindados.
static func magical_damage(attacker_mat: float, defender_mdf: float, power: float) -> int:
	return _mitigar(attacker_mat * power, defender_mdf * 0.6)

static func heal_amount(caster_mat: float, power: float) -> int:
	return int(round(20.0 + caster_mat * power))
