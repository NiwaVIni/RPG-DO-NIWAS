class_name EnemyData
extends Resource

## Ficha estática de um inimigo do bestiário original.
## Fonte: GDD_Projeto_RPG.md, seção 7. Números de exemplo para o protótipo
## (o GDD define os arquétipos, não valores exatos — a fase de bestiário
## completo vai detalhar as 3 variações por família com a fórmula de escala).

@export var enemy_name: String = ""
@export var family: String = ""
@export var level: int = 1
@export var mhp: float = 0.0
@export var mmp: float = 0.0
@export var atk: float = 0.0
@export var def: float = 0.0
@export var mat: float = 0.0
@export var mdf: float = 0.0
@export var agi: float = 0.0
@export var luk: float = 0.0
@export var exp_reward: int = 0
@export var is_boss: bool = false

## A FUNÇÃO do bicho em campo: comum, rapido, tanque, magico, suporte, raro,
## mini_chefe ou chefe (ver `Bestiario.PAPEIS`).
##
## Não é decoração nem sinônimo de família. É uma promessa que a suíte de balanço
## COBRA: quem se diz tanque tem de aguentar o dobro de golpes do comum da mesma
## leva, quem se diz rápido tem de chegar antes. Sem o campo, "está balanceado"
## é opinião; com ele, é um teste que passa ou falha.
@export var papel: String = "comum"
