class_name CharacterData
extends Resource

## Ficha estática de um dos 16 personagens jogáveis.
## Fonte: GDD_Projeto_RPG.md seção 3, Sistemas_Detalhados_e_Conteudo.md seção "Como diferenciar os dois personagens da mesma classe"

@export var character_name: String = ""
@export var role_name: String = ""
@export var weapon: String = ""
@export var element: String = ""
@export var class_data: ClassData

## "ofensivo" = +8% ATK/MAT, -8% DEF/MDF · "estavel" = +8% DEF/MDF, -8% ATK/MAT
@export var subtype: String = "estavel"

@export var skill_ids: Array[String] = []

func _modifier(base: float, positive: bool) -> float:
	return base * (1.08 if positive else 0.92)

func mhp(level: int) -> float: return class_data.mhp(level)
func mmp(level: int) -> float: return class_data.mmp(level)

func atk(level: int) -> float:
	return _modifier(class_data.atk(level), subtype == "ofensivo")

func mat(level: int) -> float:
	return _modifier(class_data.mat(level), subtype == "ofensivo")

func def(level: int) -> float:
	return _modifier(class_data.def(level), subtype == "estavel")

func mdf(level: int) -> float:
	return _modifier(class_data.mdf(level), subtype == "estavel")

func agi(level: int) -> float: return class_data.agi(level)
func luk(level: int) -> float: return class_data.luk(level)
