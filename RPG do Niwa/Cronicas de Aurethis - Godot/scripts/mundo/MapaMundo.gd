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
##   "=" mar   "x" praia   "~" rio   "m"/"n" campo   "1"/"2" trilha   "#"/"H" mata
##
## A ilha tem TRES niveis, e e deles que sai a falesia. A praia fica no degrau
## zero, a terra no um e o planalto do norte no dois; onde dois niveis se
## encontram, a lateral do tile aparece — e a lateral do tile e, sem mais nada,
## a parede de rocha que a referencia mostra na costa. Nao ha malha de penhasco
## neste arquivo: ha diferenca de altura, que o construtor ja sabia desenhar.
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
		"=================xxHHH2HHHx=========",
		"==============xxxx#Hn222HHx==xxxxx==",
		"=============xHHnHH22222HHx=xHHHHHx=",
		"==========xxxHHH2222HHH2n#xxHHn2HHnx",
		"=====xxxxxx##Hn222Hn##m11###HH222nHx",
		"====xHHHnHmm122n2HnHxxmm1###2222~Hnx",
		"===xnHH2H221#mHH~HHx=xm#11111nHH~Hx=",
		"===xHH222HH##m##~xx==x##111#mmxx~~==",
		"===xHHH2222##m#~~====xx##1#mxxx=====",
		"====xHHnHH1111~mxx====xxm#1#x=======",
		"=====xxxx##m111mmx=====xx#1mxx======",
		"========xx#~111m#x======x#1##x======",
		"=========x~~1m1#mx======x#m1#x======",
		"========xx~11m11mxx=====xx#1#x~=====",
		"=======xxm~1m##1##xx=====x#1##~x====",
		"=====xxx##11##m11##xxx=xxx##1~~xx===",
		"==xxxx##m111111111###xxx###111mmx===",
		"=xxm#m#1111#m###1111m####11111~#x===",
		"xxm#1111m###xxx####1111111###1~mx===",
		"xm#111###xxxx=xxxx#m#111#####11~xx==",
		"xxm#1#mxxx=======xxx##1#mxxx#m1~mxx=",
		"=xx###xx===========xx#mmxx=x##11~#xx",
		"==xxxxx=============xxxxx==x#m111##x",
		"===========================xxxx1xxxx",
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
