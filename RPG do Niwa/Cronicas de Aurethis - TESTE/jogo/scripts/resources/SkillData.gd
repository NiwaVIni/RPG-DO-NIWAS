class_name SkillData
extends Resource

## Um Elemento (habilidade) da grade de um personagem.
## Fonte dos nomes/descrições: Descricoes_Habilidades.md / Arvores_BP_Completas.md
## Estrutura de grade por nível e cor elemental: modelo Chrono Cross.

@export var id: String = ""
@export var skill_name: String = ""
@export var owner_character: String = ""
@export var tier: int = 1
@export var description: String = ""

## Nível da grade em que o Elemento é alocado (1 a 8).
## Elementos de nível alto só entram nos slots altos da grade.
@export var element_level: int = 1

## Cor elemental — define o Efeito de Campo. Uma das chaves de FieldEffect.COLORS.
@export var color: String = "branco"

## Custo em Stamina (no Chrono Cross, Elementos custam 1 de Stamina).
@export var stamina_cost: float = 1.0

## Tipo de alvo: "single_enemy", "all_enemies", "single_ally", "all_allies", "self"
@export var target_type: String = "single_enemy"

## Multiplicador de dano físico sobre (atk - def), 0 se não for dano físico
@export var physical_power: float = 0.0

## Multiplicador de dano mágico sobre (mat - mdf), 0 se não for dano mágico
@export var magical_power: float = 0.0

## Cura fixa somada a mat * fator, 0 se não curar
@export var heal_power: float = 0.0
