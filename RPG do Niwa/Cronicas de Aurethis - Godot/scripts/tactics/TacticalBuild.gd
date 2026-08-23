class_name TacticalBuild
extends RefCounted

## Uma BUILD: o papel tático que o jogador atribui a um personagem.
##
## Substitui a classe. A diferença é de autoria: classe era uma propriedade do
## personagem, decidida no dado; build é uma decisão do jogador, trocável a
## qualquer momento. Nenhum personagem "é" alguma coisa — ele está equipado de
## um jeito nesta batalha.
##
## Por consequência, TODOS os atributos de todos os personagens saem da mesma
## curva base (ver `BuildLibrary.BASE`), e é a build que os deforma. Sem isso a
## escolha seria falsa: adiantaria pouco pôr a build de Vigília em quem nasceu
## com curva de tanque.

var id: String = ""
var nome: String = ""
var papel: String = ""
var descricao: String = ""

## Multiplicadores sobre a curva base. 1.0 = neutro.
var mhp: float = 1.0
var mmp: float = 1.0
var atk: float = 1.0
var def: float = 1.0
var mat: float = 1.0
var mdf: float = 1.0
var agi: float = 1.0
var luk: float = 1.0

## Quantos passos de custo de movimento a unidade gasta por turno.
var mobilidade: int = 4
## Alcance do ataque básico, em passos de Manhattan.
var alcance: int = 1

## Habilidade que a build concede. Dicionário no formato de `TacticalSkill.criar`.
var habilidade: Dictionary = {}

## Chave de paleta do sprite e da barra do HUD.
var paleta: String = "aco"


static func criar(d: Dictionary) -> TacticalBuild:
	var b := TacticalBuild.new()
	for chave in d.keys():
		if chave in b:
			b.set(chave, d[chave])
	return b


func skill() -> TacticalSkill:
	if habilidade.is_empty():
		return null
	return TacticalSkill.criar(habilidade)


## Multiplicador de um atributo pelo nome usado na curva base.
func fator(stat: String) -> float:
	if stat in self:
		return float(get(stat))
	return 1.0
