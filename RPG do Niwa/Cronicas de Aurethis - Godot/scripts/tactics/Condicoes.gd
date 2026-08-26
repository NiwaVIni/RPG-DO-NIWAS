class_name Condicoes
extends RefCounted

## Condições temporárias: veneno, queimadura, e os empurrões de atributo que a
## rede de progressão vai pendurar em habilidade.
##
## Não existia nada disso. O combate sabia tirar vida, curar vida e gastar MP, e
## acabava aí — então metade das habilidades desenhadas em
## `docs/Arvores_BP_Completas.md` não tinha onde encostar: veneno, queimadura,
## buff de ataque, debuff de defesa, marca. A ordem de trabalho registrada era
## **primeiro as mecânicas que faltam no combate, depois os nós que dependem
## delas**, e esta é a mecânica que faltava.
##
## ## Duas famílias, e só duas
##
## `DANO` tira uma fatia no começo do turno de quem carrega. `MODIFICADOR`
## multiplica um atributo enquanto dura. Tudo que as árvores pedem cabe nessas
## duas, e resistir à tentação de uma terceira é o que mantém a coisa legível:
## uma condição que faz algo especial é uma regra que só existe num lugar, e
## regra que só existe num lugar é a que ninguém lembra de conferir.
##
## O que ficou de FORA de propósito, e não por esquecimento: perder o turno
## (paralisia, congelamento). Ela é a única que muda a ordem de jogo em vez do
## resultado de uma conta, e um turno roubado é a coisa mais frustrante que um
## tático pode fazer com quem joga. Se entrar, entra com desenho próprio e com
## uma forma de o jogador ver que vem — não de carona nesta passada.

## --- Como uma condição se comporta -------------------------------------------

const DANO := "dano"
const MODIFICADOR := "modificador"


## Uma condição VIVA, pendurada numa unidade. O catálogo abaixo é a receita;
## isto é a porção servida, com o contador correndo.
class Ativa extends RefCounted:
	var id: String = ""
	var turnos: int = 0
	## Quem aplicou. Guardado porque o dano de veneno escala com o MAT de quem
	## envenenou, e não com o de quem está apodrecendo.
	var poder: float = 0.0

	func _init(_id: String, _turnos: int, _poder: float) -> void:
		id = _id
		turnos = _turnos
		poder = _poder


## --- O catálogo ---------------------------------------------------------------
##
## `familia`   DANO ou MODIFICADOR
## `turnos`    quantos turnos DA VÍTIMA a condição dura
## `elemento`  só para DANO: contra que resistência a fatia bate
## `fatia`     só para DANO: fração do poder de quem aplicou, por turno
## `stat`      só para MODIFICADOR: "atk" | "def" | "mat" | "mdf" | "agi"
## `fator`     só para MODIFICADOR: multiplicador do atributo (1.20 = +20%)
## `bom`       se é bênção ou castigo. Decide a cor e o lado do ícone.
const TABELA := {
	"veneno": {
		"nome": "Veneno", "familia": DANO, "turnos": 3,
		"elemento": Elements.SOMBRA, "fatia": 0.35, "bom": false,
		"cor": Color(0.62, 0.86, 0.40),
		"texto": "Perde vida no começo de cada turno.",
	},
	"queimadura": {
		"nome": "Queimadura", "familia": DANO, "turnos": 2,
		"elemento": Elements.BRASA, "fatia": 0.55, "bom": false,
		"cor": Color(1.00, 0.55, 0.25),
		"texto": "Queima por dois turnos, forte e curto.",
	},
	## Veneno e queimadura são o mesmo mecanismo com números trocados de
	## propósito: um dura mais e dói menos, o outro o contrário. É o que faz
	## escolher entre os dois ser uma decisão em vez de uma preferência.
	"bencao": {
		"nome": "Bênção", "familia": MODIFICADOR, "turnos": 3,
		"stat": "atk", "fator": 1.20, "bom": true,
		"cor": Color(1.00, 0.86, 0.45),
		"texto": "Ataque físico vinte por cento maior.",
	},
	"guarda": {
		"nome": "Guarda", "familia": MODIFICADOR, "turnos": 3,
		"stat": "def", "fator": 1.20, "bom": true,
		"cor": Color(0.45, 0.78, 0.95),
		"texto": "Defesa vinte por cento maior.",
	},
	"fragilidade": {
		"nome": "Fragilidade", "familia": MODIFICADOR, "turnos": 3,
		"stat": "def", "fator": 0.80, "bom": false,
		"cor": Color(0.86, 0.45, 0.45),
		"texto": "Defesa vinte por cento menor.",
	},
	"foco": {
		"nome": "Foco", "familia": MODIFICADOR, "turnos": 3,
		"stat": "mat", "fator": 1.20, "bom": true,
		"cor": Color(0.62, 0.58, 0.98),
		"texto": "Magia vinte por cento maior.",
	},
	## Lentidão mexe no MOVIMENTO, e não na agilidade. Nasceu mexendo em AGI —
	## que é a leitura de RPG de turno — e a simulação mostrou que era conteúdo
	## morto: 733 aplicações em cem batalhas e **17,6 turnos contra 17,6**, sem
	## diferença nenhuma. Nem a 50% de corte mudava.
	##
	## O motivo é estrutural, e vale saber antes de pendurar qualquer condição
	## em AGI: aqui a agilidade só ordena a rodada e entra na chance de acerto a
	## 0,008 por ponto. Ordem é grossa — num campo de quatro, tirar um quinto de
	## AGI quase nunca troca ninguém de lugar — e o resto é pequeno demais para
	## se sentir.
	##
	## Num jogo de GRADE, o que "lento" quer dizer é alcançar menos casas. Isso
	## o jogador vê na tela, no mesmo instante, sem precisar comparar duas
	## rodadas. Piso de uma casa: lentidão que prende no lugar seria perder o
	## turno pela porta dos fundos, que é justamente o que este arquivo se
	## recusa a fazer.
	"lentidao": {
		"nome": "Lentidão", "familia": MODIFICADOR, "turnos": 2,
		"stat": "move_range", "fator": 0.60, "bom": false,
		"cor": Color(0.55, 0.72, 0.90),
		"texto": "Alcança menos casas ao andar.",
	},
}

## Os atributos que uma condição pode empurrar. Fechado de propósito: a regra do
## projeto é que não se inventa atributo, e uma condição que mexesse em algo fora
## desta lista inventaria um pela porta dos fundos.
const STATS := ["atk", "def", "mat", "mdf", "agi", "move_range"]

## Atributos que são CONTAGEM e não número contínuo: arredondam para baixo e
## nunca chegam a zero. Meia casa de movimento não existe, e zero casas seria
## perder o turno com outro nome.
const INTEIROS := {"move_range": 1}


static func existe(id: String) -> bool:
	return TABELA.has(id)


static func receita(id: String) -> Dictionary:
	return TABELA.get(id, {})


static func nome_de(id: String) -> String:
	return String(TABELA.get(id, {}).get("nome", id))


static func cor_de(id: String) -> Color:
	return TABELA.get(id, {}).get("cor", Color(0.8, 0.8, 0.8))


static func eh_boa(id: String) -> bool:
	return bool(TABELA.get(id, {}).get("bom", false))


## O dano que uma condição de DANO tira neste turno, já com a resistência do
## alvo aplicada. Zero para quem é imune ao elemento dela — envenenar quem não
## sente sombra tem de custar o turno e não render nada, do mesmo jeito que
## queimar quem é imune a brasa.
static func fatia_de_dano(a: Ativa, vitima: TacticalUnit) -> float:
	var r := receita(a.id)
	if String(r.get("familia", "")) != DANO:
		return 0.0
	var fator: float = vitima.resistencia_a(String(r.get("elemento", Elements.FISICO)))
	if fator <= 0.01:
		return 0.0
	return maxf(1.0, round(a.poder * float(r.get("fatia", 0.0)) * fator))
