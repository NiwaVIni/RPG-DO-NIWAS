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

## Moedas que este bicho deixa (cliente, 22/09/2026). `-1` é o normal: quem
## decide é a conta de `Economia.moedas_de`, a mesma para o bestiário inteiro.
## O campo existe para o encontro que precisar fugir da conta — um bicho de
## tesouro, um chefe de roteiro — sem abrir exceção no código.
@export var moedas: int = -1

## Este bicho USA ITEM? "sim" ou "nao" — e vazio quer dizer NAO RESPONDIDO, que
## a suite reprova (cliente, 23/09/2026).
##
## A resposta e por CORPO, e mora na ficha em vez de numa lista dentro da IA:
## lista em codigo e o lugar onde o bicho novo nasce sem resposta e ninguem
## percebe. O criterio do cliente: "golem de pedra nao usa item; mago inimigo
## usa" — quem tem mao e cabeca usa; pedra, gelatina, espirito, fera, inseto,
## peixe, ave, fungo e dragao, nao.
@export var usa_item: String = ""

## A FUNÇÃO do bicho em campo: comum, rapido, tanque, magico, suporte, raro,
## mini_chefe ou chefe (ver `Bestiario.PAPEIS`).
##
## Não é decoração nem sinônimo de família. É uma promessa que a suíte de balanço
## COBRA: quem se diz tanque tem de aguentar o dobro de golpes do comum da mesma
## leva, quem se diz rápido tem de chegar antes. Sem o campo, "está balanceado"
## é opinião; com ele, é um teste que passa ou falha.
@export var papel: String = "comum"
