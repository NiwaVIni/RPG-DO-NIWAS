class_name ClassData
extends Resource

## Curva de atributo: valor(nivel) = base + growth * (nivel - 1)
## Fonte: Sistemas_Detalhados_e_Conteudo.md, seção 1

@export var role_name: String = ""

@export var mhp_base: float = 0.0
@export var mhp_growth: float = 0.0
@export var mmp_base: float = 0.0
@export var mmp_growth: float = 0.0
@export var atk_base: float = 0.0
@export var atk_growth: float = 0.0
@export var def_base: float = 0.0
@export var def_growth: float = 0.0
@export var mat_base: float = 0.0
@export var mat_growth: float = 0.0
@export var mdf_base: float = 0.0
@export var mdf_growth: float = 0.0
@export var agi_base: float = 0.0
@export var agi_growth: float = 0.0
@export var luk_base: float = 0.0
@export var luk_growth: float = 0.0

func stat_at_level(base: float, growth: float, level: int) -> float:
	return base + growth * float(level - 1)

func mhp(level: int) -> float: return stat_at_level(mhp_base, mhp_growth, level)
func mmp(level: int) -> float: return stat_at_level(mmp_base, mmp_growth, level)
func atk(level: int) -> float: return stat_at_level(atk_base, atk_growth, level)
func def(level: int) -> float: return stat_at_level(def_base, def_growth, level)
func mat(level: int) -> float: return stat_at_level(mat_base, mat_growth, level)
func mdf(level: int) -> float: return stat_at_level(mdf_base, mdf_growth, level)
func agi(level: int) -> float: return stat_at_level(agi_base, agi_growth, level)
func luk(level: int) -> float: return stat_at_level(luk_base, luk_growth, level)
