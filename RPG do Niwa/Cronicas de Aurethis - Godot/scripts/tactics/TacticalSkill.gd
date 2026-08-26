class_name TacticalSkill
extends RefCounted

## Uma habilidade da batalha tática.
##
## Não reaproveita o `SkillData` antigo de propósito: aquele foi modelado para a
## grade de Elementos (nível 1-8, custo em Stamina, cor de Efeito de Campo) e não
## tem os campos que uma grade tática exige — alcance, forma de área e custo em
## MP. Os NOMES e a identidade continuam sendo do projeto.

var id: String = ""
var nome: String = ""
var descricao: String = ""
var custo_mp: float = 0.0

## Alcance de lançamento, em passos de Manhattan a partir de quem conjura.
var alcance_min: int = 1
var alcance_max: int = 1

## Forma da área centrada no tile confirmado: "unico", "cruz", "losango", "linha".
var forma: String = "unico"
var tamanho: int = 1

## Quem pode ser escolhido: "inimigo", "aliado", "tile".
var alvo: String = "inimigo"
## Como resolve: "fisico", "magico", "cura".
var tipo: String = "fisico"
var poder: float = 1.0

## Cor do efeito e qual rotina de FX tocar.
var cor: Color = Color(0.85, 0.85, 0.9)
var fx: String = "impacto"

## Elemento do dano. Decide contra que resistencia a habilidade bate — e e a
## metade estrategica de conjurar, ja que magia nao erra.
var elemento: String = Elements.FISICO

## Condição que a habilidade pendura em quem ela atinge, ou "" para nenhuma.
## Ver `Condicoes.TABELA`. Habilidade de apoio pendura no próprio time; de dano,
## em quem apanhou — o lado é decidido pelo `tipo`, e não por um campo à parte,
## para não existir a combinação "cura que envenena o aliado" por descuido.
var condicao: String = ""
## Duração em turnos, ou -1 para usar a da tabela.
var condicao_turnos: int = -1

## Turnos de espera depois de usar. A outra metade: uma habilidade forte que
## pudesse ser repetida todo turno tornaria o ataque basico decorativo.
var recarga: int = 0

## Itens reaproveitam esta classe. O sinalizador evita que a batalha cobre MP
## ou aplique recarga em algo que na verdade saiu da bolsa.
var eh_item: bool = false


static func criar(d: Dictionary) -> TacticalSkill:
	var s := TacticalSkill.new()
	for chave in d.keys():
		if chave in s:
			s.set(chave, d[chave])
	return s


func area_ativa() -> bool:
	return forma != "unico"


## Texto curto para a caixa de descrição. Montado aqui para o HUD não precisar
## conhecer as regras.
func resumo() -> String:
	var partes: Array[String] = []
	if not eh_item and custo_mp > 0.0:
		partes.append("MP %d" % int(custo_mp))
	partes.append("Alcance %d" % alcance_max)
	if area_ativa():
		partes.append("Área %s %d" % [forma, tamanho])
	if elemento != Elements.FISICO:
		partes.append(Elements.nome(elemento))
	if recarga > 0:
		partes.append("Recarga %d" % recarga)
	return " · ".join(partes)
