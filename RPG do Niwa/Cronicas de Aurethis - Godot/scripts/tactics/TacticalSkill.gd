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

## Quantos DISPAROS a habilidade solta de uma vez. O `poder` continua sendo o
## total: cada disparo tira `poder / golpes`, e a soma dos quatro e o dano da
## habilidade. Um golpe so, que e o caso de todo mundo, e `golpes = 1`.
##
## Nao e enfeite de animacao, e muda a estatistica: cada disparo rola o PROPRIO
## acerto e o proprio critico. Com quatro rolagens, errar tudo fica raro e
## acertar tudo tambem — a habilidade troca variancia por previsibilidade, que e
## exatamente o que a fonte do Atirador descreve ("quatro ataques, meio dano
## cada"). E, de quebra, quadruplica as chances de um critico aparecer.
var golpes: int = 1

## Rouba do alvo ao acertar. O que ele carrega e assunto de `Espolio`; aqui so
## existe a marca de que ESTA habilidade rouba.
var rouba: bool = false

## Quantos turnos de PROVOCACAO a habilidade dá a quem a usa. Zero = nenhuma.
##
## Existe porque o cliente disse, em 12/09/2026, que o Léo "segura os danos e
## chama atenção para si" — e chamar atenção era a metade que o motor não tinha.
## A IA escolhia alvo só pelo dano esperado, então um muro era exatamente a
## pessoa que ninguém atacava: bater nele rende pouco, e a IA sempre passava por
## cima dele para chegar em quem cai fácil. Um tanque que não puxa golpe não é
## um tanque, é um espectador com muito HP.
var provoca: int = 0

## Se a habilidade LIMPA as condicoes ruins de quem ela alcanca. So vale no
## ramo de apoio (cura e mp): num golpe, limpar o inimigo seria presente.
##
## Existe por causa do Thauan, cuja fonte (o Bardo de XIV) tem uma cancao que
## tira o mal de um aliado. A regra ja estava escrita: `TacticalUnit.limpar_condicoes`
## existia e ninguem a chamava. Este campo e so o gatilho dela.
var limpa: bool = false

## Dano que tira uma FRACAO da vida atual do alvo, em vez de sair de atributo.
## Zero = golpe comum. Existe pela Lich do Summoner de Tactics, que tira metade
## da vida de quem ela alcanca: por ser fracao do que resta, nunca mata sozinha.
var fracao_da_vida: float = 0.0

## Cura que ENCHE a vida do alvo, em vez de sair do arcano. Existe pela
## Benediction do White Mage de XIV — e so o Reger cura, entao so ele a tem.
var enche_vida: bool = false

## Se o golpe acerta TAMBEM o proprio time. Existe pelo Aritmetico de Tactics:
## a conta cai em todo mundo que cumpre a regra, amigo ou inimigo, e e isso que
## faz dela uma aposta e nao um botao.
var fogo_amigo: bool = false


static func criar(d: Dictionary) -> TacticalSkill:
	var s := TacticalSkill.new()
	for chave in d.keys():
		if chave in s:
			s.set(chave, d[chave])
	return s


## Se a habilidade e de APOIO: pega o proprio time e nao o outro.
##
## Existe porque o jogo tem dois tipos de apoio e a cena so conhecia um. Desde
## 12/09/2026 so o Reger cura, e as cancoes, posturas e anteparos dos outros
## quinze passaram a `tipo: "mp"` — que `TacticsBattle` ja tratava como apoio,
## mas `TacticsScene` nao: a Balada de Coragem saia na mira pintada de vermelho
## de ataque e tremia a camera como um golpe. Uma pergunta so, num lugar so, para
## o proximo tipo de apoio nao reabrir o mesmo buraco em quatro linhas.
func eh_apoio() -> bool:
	return tipo == "cura" or tipo == "mp" or tipo == "apoio"


func area_ativa() -> bool:
	return forma != "unico"


## Texto curto para a caixa de descrição. Montado aqui para o HUD não precisar
## conhecer as regras.
func resumo() -> String:
	var partes: Array[String] = []
	if not eh_item and custo_mp > 0.0:
		partes.append("MP %d" % int(custo_mp))
	partes.append("Alcance %d" % alcance_max)
	if forma.begins_with("regra_"):
		partes.append("Todo o campo")
	elif area_ativa():
		partes.append("Área %s %d" % [forma, tamanho])
	## Sem elemento: o cliente tirou o elemento do menu em 13/09/2026. O dado
	## continua na habilidade (as invocações do Lucca ainda o usam); a tela é que
	## não fala mais dele.
	if recarga > 0:
		partes.append("Recarga %d" % recarga)
	if provoca > 0:
		partes.append("Provoca %d" % provoca)
	if limpa:
		partes.append("Limpa")
	return " · ".join(partes)
