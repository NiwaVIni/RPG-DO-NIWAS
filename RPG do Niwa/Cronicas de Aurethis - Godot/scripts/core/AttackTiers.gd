class_name AttackTiers
extends RefCounted

## Os três níveis de ataque físico: quanto mais forte, mais Stamina custa
## e menor a precisão base. Acertar sobe a precisão dos golpes seguintes
## no mesmo turno — o incentivo é encadear Fraco → Forte → Feroz.
## Modelo de sistema do Chrono Cross.

const FRACO := 0
const FORTE := 1
const FEROZ := 2

const DATA := [
	{"nome": "Fraco", "stamina": 1.0, "precisao": 0.95, "poder": 0.55, "ganho_elemento": 1},
	{"nome": "Forte", "stamina": 2.0, "precisao": 0.75, "poder": 1.05, "ganho_elemento": 2},
	{"nome": "Feroz", "stamina": 3.0, "precisao": 0.55, "poder": 1.70, "ganho_elemento": 3},
]

static func nome(tier: int) -> String:
	return String(DATA[tier]["nome"])

static func custo_stamina(tier: int) -> float:
	return float(DATA[tier]["stamina"])

static func poder(tier: int) -> float:
	return float(DATA[tier]["poder"])

static func ganho_elemento(tier: int) -> int:
	return int(DATA[tier]["ganho_elemento"])

## Precisão efetiva: base do nível + bônus acumulado por acertos neste turno.
## O bônus é somado em pontos percentuais e limitado a 100%.
static func precisao(tier: int, bonus_acumulado: int) -> float:
	var base := float(DATA[tier]["precisao"])
	return minf(1.0, base + 0.06 * float(bonus_acumulado))
