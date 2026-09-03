class_name MapaMundo
extends RefCounted

## A ILHA por onde se anda, e a ponte entre ela e `MundoMapa`.
##
## ## Por que o mundo virou um lugar
##
## Ate agora o mapa-mundi era uma TELA: doze nomes numa lista, com um desenho ao
## lado e um botao por destino. Funcionava — viajava-se, entrava-se em campo e em
## vila —, e era o unico lugar do jogo que o jogador nao habitava. O cliente
## mandou uma imagem do que queria e a diferenca esta na primeira olhada: la ha
## costa, mata, penhasco e uma trilha de terra, e o personagem esta ANDANDO nela.
##
## Um mapa em lista responde "para onde eu posso ir". Um mapa por onde se anda
## responde "onde eu estou", que e outra pergunta e a mais importante das duas.
##
## ## O desenho e GERADO das regioes, e nao desenhado a mao
##
## As doze regioes ja tinham posicao em `MundoMapa.REGIOES` — uma grade de doze
## por oito que a tela antiga usava para pintar os pontos. Aqui essa mesma grade
## e ampliada tres vezes, vira ilha em volta de cada regiao, e as ligacoes entre
## vizinhas viram istmo e trilha.
##
## Isso importa mais do que parece: se um dia uma regiao mudar de lugar no mapa
## do mundo, a ilha muda junto. Um desenho feito a mao teria de ser corrigido por
## alguem que lembrasse de fazer isso — e a lembranca e o que sempre falta.
##
## A legenda e a de `BattleGrid.SIMBOLOS`, como todo cenario deste projeto:
##   "=" mar (nao se pisa)   "x" praia   "," mata rasteira   "." trilha   "#" arvore
##
## A PRAIA e a faixa de areia entre a terra e o mar, e ela e desenhada ANTES da
## trilha e da mata — toda celula de terra encostada na agua vira areia, mesmo na
## diagonal. Sem ela a ilha acaba num corte reto de grama contra oceano, que e o
## que a primeira captura mostrou: uma toalha verde boiando. Costa e transicao, e
## a areia e a transicao mais barata que existe.

const LARGURA := 36
const ALTURA := 24

## Quantas celulas de ilha cabem numa casa da grade de `MundoMapa`.
const ESCALA := 3

const MAPA := [
		"=================xxxxx.xxxx=========",
		"==============xxxx,,,...,#x==xxxxx==",
		"=============xx,,,,.....,#x=xx##,xx=",
		"==========xxxx,,....,,,.,,xxx,,.,#xx",
		"=====xxxxxx,,,,...,,,#,..,#,,,...,#x",
		"====xx#,,,,,...,.,,xxx,,.,,,....,#xx",
		"===xx,,.,...,,,,,#xx=x,,.....,,,,xx=",
		"===x##...,,,,,##xxx==x#,...,,,xxxx==",
		"===xx#,....,,,#,x====xx#,.,,xxx=====",
		"====xx#,,,....,,xx====xx,,.,x=======",
		"=====xxxx,,,...,,x=====xx,.,xx======",
		"========xx,,...,#x======x,.,,x======",
		"=========x,,.,.,,x======x,,.,x======",
		"========xx,..,..,xx=====xx,.,xx=====",
		"=======xx,,.,,,.,,xx=====x,.,,xx====",
		"=====xxx,,..,,,..,,xxx=xxx,,.,,xx===",
		"==xxxx,,,.........,,,xxx,,,...,,x===",
		"=xx,,,,....,,,,,....,,,,,.....,#x===",
		"xx,,....,,,#xxx#,,,.......,,,.,,x===",
		"x,#...,,,xxxx=xxxx,,,...,,,,,..,xx==",
		"xx,,.,,xxx=======xxx,,.,,xxx,,.,,xx=",
		"=xx#,#xx===========xx#,,xx=x#,..,#xx",
		"==xxxxx=============xxxxx==x#,...#,x",
		"===========================xxxx.xxxx",
]

## Onde cada regiao fica na ilha. Sai de `pos * ESCALA + 1`, e esta escrito aqui
## em vez de calculado no ato para o teste poder cobrar que as duas contas
## concordam sem ter de repetir a formula.
const CELULA_DA_REGIAO := {
	"selane": Vector2i(4, 19),
	"ravena": Vector2i(10, 16),
	"marcos": Vector2i(16, 16),
	"vaelthar": Vector2i(13, 10),
	"elden": Vector2i(22, 19),
	"mirelh": Vector2i(28, 16),
	"mareviva": Vector2i(31, 22),
	"ossos": Vector2i(7, 7),
	"kernvalt": Vector2i(16, 4),
	"corvan": Vector2i(25, 7),
	"aurethis": Vector2i(22, 1),
	"vurn": Vector2i(31, 4),
}


static func grade() -> BattleGrid:
	var g := BattleGrid.new()
	g.carregar(MAPA)
	return g


## A regiao cuja praca e esta celula, ou vazio.
static func regiao_em(c: Vector2i) -> String:
	for id: String in CELULA_DA_REGIAO:
		if Vector2i(CELULA_DA_REGIAO[id]) == c:
			return String(id)
	return ""


## Onde o grupo aparece ao chegar de uma regiao — a praca dela.
static func entrada_de(regiao: String) -> Vector2i:
	return Vector2i(CELULA_DA_REGIAO.get(regiao, Vector2i(1, 1)))
