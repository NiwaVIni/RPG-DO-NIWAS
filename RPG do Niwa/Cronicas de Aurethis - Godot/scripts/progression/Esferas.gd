class_name Esferas
extends RefCounted

## As esferas que ativam os nós da rede. Cliente, 22/09/2026: a progressão
## passa a seguir o tabuleiro do FFX — a batalha dá AP, o AP vira NÍVEIS DE
## GRID (passos no tabuleiro, ver `CharacterProgress`), e o nó onde o herói
## pisa só acende quando se gasta nele UMA esfera do tipo certo.
##
## Os nomes são os do pedido, e não os da Square (ADR-002): Força, Magia,
## Defesa, Velocidade e Habilidade.
##
## ## De onde vêm
##
## Do fim da batalha (`de_inimigo`: todo bicho derrubado deixa uma), das lojas
## (`Economia.PRECOS`) e do começo da campanha (`inicial`). A bolsa de esferas é
## do GRUPO, como a de itens: quem decide em que roda ela acende é o jogador.
##
## ## Qual esfera cada nó pede
##
## Sai do EFEITO do nó, e não de uma tabela à parte, para um nó novo já nascer
## pedindo a esfera certa:
##
##   Golpe                         -> Força
##   Arcano, Ânima                 -> Magia
##   Guarda, Resguardo, Vigor      -> Defesa
##   Presteza, Sorte, Movimento,
##   Alcance                       -> Velocidade
##   técnica ou passiva            -> Habilidade

const FORCA := "esfera_forca"
const MAGIA := "esfera_magia"
const DEFESA := "esfera_defesa"
const VELOCIDADE := "esfera_velocidade"
const HABILIDADE := "esfera_habilidade"
const TIPOS := [FORCA, MAGIA, DEFESA, VELOCIDADE, HABILIDADE]

const NOMES := {
	FORCA: "Esfera de Força", MAGIA: "Esfera de Magia", DEFESA: "Esfera de Defesa",
	VELOCIDADE: "Esfera de Velocidade", HABILIDADE: "Esfera de Habilidade",
}

const DESCRICOES := {
	FORCA: "Acende um nó de Golpe na rede de quem estiver ao lado dele.",
	MAGIA: "Acende um nó de Arcano ou de Ânima.",
	DEFESA: "Acende um nó de Guarda, de Resguardo ou de Vigor.",
	VELOCIDADE: "Acende um nó de Presteza, Sorte, Movimento ou Alcance.",
	HABILIDADE: "Acende o nó de uma técnica ou de uma passiva.",
}

const POR_ATRIBUTO := {
	"atk": FORCA,
	"mat": MAGIA, "mmp": MAGIA,
	"def": DEFESA, "mdf": DEFESA, "mhp": DEFESA,
	"agi": VELOCIDADE, "luk": VELOCIDADE, "mobilidade": VELOCIDADE, "alcance": VELOCIDADE,
}


## A esfera que o nó pede, pelo efeito dele. Vazio para o núcleo e a entrada,
## que não têm efeito e nascem acesos.
static func do_efeito(efeito: Dictionary) -> String:
	if efeito.has("skill") or efeito.has("passiva"):
		return HABILIDADE
	if efeito.has("stat"):
		return String(POR_ATRIBUTO.get(String(efeito["stat"]), VELOCIDADE))
	return ""


static func nome(tipo: String) -> String:
	return String(NOMES.get(tipo, tipo))


static func descricao(tipo: String) -> String:
	return String(DESCRICOES.get(tipo, ""))


static func eh_esfera(id: String) -> bool:
	return TIPOS.has(id)


static func quantas(bolsa: Dictionary, tipo: String) -> int:
	return int(bolsa.get(tipo, 0))


static func guardar(bolsa: Dictionary, tipo: String, quantas_mais := 1) -> void:
	if not eh_esfera(tipo) or quantas_mais <= 0:
		return
	bolsa[tipo] = mini(TETO, quantas(bolsa, tipo) + quantas_mais)


static func gastar(bolsa: Dictionary, tipo: String) -> bool:
	if quantas(bolsa, tipo) <= 0:
		return false
	bolsa[tipo] = quantas(bolsa, tipo) - 1
	if int(bolsa[tipo]) <= 0:
		bolsa.erase(tipo)
	return true


## Quantas de cada o grupo pode guardar. Teto e não "sem limite" pelo mesmo
## motivo do nível: um save corrompido com um número enorme não pode virar uma
## rede inteira acesa de graça.
const TETO := 999


## Com o que a campanha começa: o bastante para cada um dos cinco em campo
## acender o primeiro nó de atributo e a primeira técnica sem lutar — o
## primeiro passo tem de acontecer antes de o jogador entender o sistema.
static func inicial() -> Dictionary:
	return {FORCA: 3, MAGIA: 3, DEFESA: 3, VELOCIDADE: 3, HABILIDADE: 5}


## Uma bolsa CHEIA. Existe para a ferramenta que percorre a rede inteira e para
## o teste que mede caminho e não escassez — quem cobra a escassez é o teste
## dela. Não é usada pelo jogo.
static func cheia() -> Dictionary:
	var d := {}
	for tipo: String in TIPOS:
		d[tipo] = TETO
	return d


## O que UM inimigo derrubado deixa no fim da batalha.
##
## Uma esfera por bicho, do tipo do atributo mais forte da ficha dele: quem
## bate deixa Força, quem conjura deixa Magia, quem aguenta deixa Defesa, quem
## corre deixa Velocidade. Assim o jogador que precisa de um tipo sabe onde
## caçar — é a leitura do FFX, sem tabela de sorteio.
##
## A de Habilidade é a escassa, e é de propósito: técnica é o nó que muda o
## turno. Sai do raro (1), do mini-chefe (2) e do chefe (3), que também deixa
## uma esfera de atributo.
static func de_inimigo(ed: EnemyData) -> Dictionary:
	var saida := {}
	if ed == null:
		return saida
	var papel := Bestiario.papel_de(ed)
	match papel:
		Bestiario.RARO:
			saida[HABILIDADE] = 1
			return saida
		Bestiario.MINI_CHEFE:
			saida[HABILIDADE] = 2
			return saida
		Bestiario.CHEFE:
			saida[HABILIDADE] = 3
	var tipo := _do_atributo_mais_forte(ed)
	saida[tipo] = int(saida.get(tipo, 0)) + 1
	return saida


static func _do_atributo_mais_forte(ed: EnemyData) -> String:
	var melhor := FORCA
	var valor := ed.atk
	for par: Array in [[MAGIA, ed.mat], [DEFESA, ed.def], [VELOCIDADE, ed.agi]]:
		if float(par[1]) > valor:
			valor = float(par[1])
			melhor = String(par[0])
	return melhor
