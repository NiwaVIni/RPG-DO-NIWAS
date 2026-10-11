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
		"================xxxHHHHHHHx=========",
		"==============xxxm#22222HHxx=xxxxx==",
		"========xxxxxxHHnH22HHH22H#xxHHHHHx=",
		"=======xx##m#HHHH22HHHHn21##HHnHHHnx",
		"=====xxx##11122222Hnxxxm#1##22222nHx",
		"====xHHHn21m#HHn~HnHx=xmm1#12nH~~Hnx",
		"===xnHHH22H##mHH~HHx=xx##111#nHH~Hx=",
		"===xHH22222##m##~xx==x##111#mxxx~~==",
		"===xHHHHHH21#m#~~====xx####mxx======",
		"====xHHnHHm11#~mxx====xxm#mxx=======",
		"=====xxxxx#m111mmx=====xxxxx========",
		"=========xx~#1#mxx==================",
		"==========~~#1##x===================",
		"========xx~#m1##xxx=======xxxx~=====",
		"=====xxxxm~#m11###xx===xxxx###~x====",
		"====xx#####~##11###xx=xx#####~~xx===",
		"==xxx##11111111111##xxx##11111mmxx==",
		"=xxm#m11#m##m####11#m###11mm#11#mx==",
		"xxm##11#m###xxx###11mmm11#####11mx==",
		"xm#111##xxxxx=xxx##11111##xxx#~1#x==",
		"xxm###mxx=======xx####m#mxx=xm#1mxx=",
		"=xx###xx=========xxxx#mmxx=xx##1~#xx",
		"==xxxxx=============xxxxx==x#m111##x",
		"===========================xxxxxxxxx",
]

## PROTOTIPO ANTIGO (anterior as pinturas do Codex, ADR-020): so a demo
## `--demo-tela ilha` usa. Doze dos lugares novos ganharam praca aqui para a
## demo continuar abrindo; o mapa do jogo e o `MundoScreen`.
##
## Onde cada regiao fica na ilha. Sai de `pos * ESCALA + 1`, e esta escrito aqui
## em vez de calculado no ato para o teste poder cobrar que as duas contas
## concordam sem ter de repetir a formula.
const CELULA_DA_REGIAO := {
	"porto_das_velas": Vector2i(4, 19),
	"campina_do_sol": Vector2i(10, 16),
	"aguas_claras": Vector2i(16, 16),
	"santuario_raizes": Vector2i(13, 10),
	"pomar_alto": Vector2i(22, 19),
	"passo_caravanas": Vector2i(28, 16),
	"observatorio_mares": Vector2i(31, 22),
	"oasis_tamara": Vector2i(7, 7),
	"pedra_clara": Vector2i(16, 4),
	"veio_de_ferro": Vector2i(25, 7),
	"vigilia_verde": Vector2i(22, 1),
	"sol_de_bronze": Vector2i(31, 4),
}


static func grade() -> BattleGrid:
	var g := BattleGrid.new()
	g.carregar(MAPA)
	return g


## Os simbolos que sao CAMINHO. Sai do desenho, e nao do terreno.
##
## Poderia sair do terreno — na ilha de hoje "1" e "2" sao os unicos simbolos que
## viram `laje`, entao `terreno(c) == "laje"` daria a mesma resposta. Sairia mais
## curto e ficaria errado no dia em que alguem escrevesse um "." no mapa: a
## coincidencia some sem avisar e o grupo volta a andar onde nao devia. O mapa
## ASCII e a fonte, e e dele que a pergunta se responde.
##
## **Esta lista ja teve um "3" que nao existia no mapa.** A legenda la em cima
## diz `"1"/"2" trilha` — duas — e a constante dizia tres. Contados os 864
## simbolos do `MAPA`: 73 uns, 32 dois e NENHUM tres. A legenda estava certa e a
## constante estava errada, e o "3" era so uma terceira altura de laje que a
## ilha nunca teve (ela tem tres niveis: praia 0, terra 1, planalto 2).
##
## O "3" nao fazia mal nenhum — tirar ou deixar da a mesma mascara hoje, e e por
## isso que ele sobreviveu. O mal e de leitura: quem le a constante acredita que
## existe um quarto nivel, e vai procurar onde ele e usado. `CenariosTests`
## agora cobra que todo simbolo daqui APARECA no mapa, que e a cobranca que
## teria pego isto no dia.
const SIMBOLOS_DE_TRILHA := ["1", "2"]

static var _caminhavel := {}


## Por onde o grupo pode ANDAR no mapa-mundi: a trilha, mais a praca de cada
## regiao. Conjunto (`Vector2i -> true`), montado uma vez.
##
## O cliente jogou em 30/09/2026 e o boneco atravessava montanha, mata e lago a
## vontade. A `MundoCena` perguntava so `pisavel()` e `livre()` a grade — e pela
## grade quase tudo e pisavel: a "agua" custa tres mas se atravessa, e morro e
## mata sao `musgo` em altura 1 e 2, que o `DEGRAU_MAXIMO` de um degrau deixa
## subir. So o "mar" barrava. O pedido dele e o contrario: andar SO pelos
## caminhos.
##
## Isto NAO vira regra de terreno em `BattleGrid.TERRENOS`. Agua vadeavel e
## regra de BATALHA e esta certa la — o combate acontece dentro do rio. Se a
## restricao descesse para o terreno, consertar o mapa-mundi tiraria o rio do
## campo de batalha, que e outra cena e outro pedido. A restricao e de ONDE se
## anda no mundo, e mora aqui.
##
## A praca entra explicitamente mesmo estando toda em trilha hoje (conferido: as
## doze estao). Ela e destino, e destino que dependa de coincidencia de desenho e
## destino que um dia some.
static func caminhavel() -> Dictionary:
	if not _caminhavel.is_empty():
		return _caminhavel
	for y in MAPA.size():
		var linha := String(MAPA[y])
		for x in linha.length():
			if SIMBOLOS_DE_TRILHA.has(linha[x]):
				_caminhavel[Vector2i(x, y)] = true
	for id: String in CELULA_DA_REGIAO:
		_caminhavel[Vector2i(CELULA_DA_REGIAO[id])] = true
	return _caminhavel


## A regiao cuja praca e esta celula, ou vazio.
static func regiao_em(c: Vector2i) -> String:
	for id: String in CELULA_DA_REGIAO:
		if Vector2i(CELULA_DA_REGIAO[id]) == c:
			return String(id)
	return ""


## Onde o grupo aparece ao chegar de uma regiao — a praca dela.
## Onde o grupo APARECE ao chegar numa regiao: a celula a oeste do marco.
##
## Era a celula do marco, e o grupo nascia DENTRO da casa que representa o
## povoado — com a lente do mapa olhando de cima, a casa e desenhada depois e o
## lider some atras dela. Quem chegava numa vila via uma casa e nenhum
## personagem, e nao havia como saber que o boneco estava ali.
##
## Oeste, e nao leste ou norte: o gerador da ilha (`tools/gera_ilha.py`) escreve
## trilha em `(cx-1, cy)` e `(cx+1, cy)` junto com a praca, entao os dois lados
## sao pisaveis por construcao — mas o marco fica meio tile ao NORTE, e vir pela
## esquerda deixa a casa inteira a vista em vez de atras do boneco.
static func entrada_de(regiao: String) -> Vector2i:
	return Vector2i(CELULA_DA_REGIAO.get(regiao, Vector2i(1, 1))) + Vector2i(-1, 0)
