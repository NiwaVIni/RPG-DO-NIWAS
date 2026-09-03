class_name BattleGrid
extends RefCounted

## A grade tática: que tiles existem, quanto custa pisar em cada um, que altura
## eles têm e quem está em cima.
##
## O mapa é escrito como ARTE ASCII (ver `TerrainMaps.gd`). É de propósito:
## redesenhar as Ruínas de Vaelthar vira editar um bloco de texto, sem tocar em
## código nem abrir o editor da engine. Cada caractere é um tile.

## Um tile intransponível de custo alto. Não uso INF porque o Dijkstra soma
## custos e INF contamina comparações.
const CUSTO_BLOQUEADO := 9999

## Degrau máximo que uma unidade sobe andando. Acima disso o caminho é cortado —
## é isso que dá o recorte irregular ao alcance de movimento, em vez do losango
## perfeito que sai de uma grade plana.
const DEGRAU_MAXIMO := 1

const CARDEAIS := [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]

## Cada tipo de piso: custo para entrar, se dá para pisar, e a chave visual que
## o construtor de cenário usa para escolher textura e cor.
const TERRENOS := {
	"laje":     {"custo": 1, "pisavel": true,  "visual": "laje"},
	"musgo":    {"custo": 1, "pisavel": true,  "visual": "musgo"},
	"escombro": {"custo": 2, "pisavel": true,  "visual": "escombro"},
	"agua":     {"custo": 3, "pisavel": true,  "visual": "agua"},
	## "mar" e agua que NAO se atravessa, e existe so para o mapa-mundi.
	##
	## A "agua" comum e vadeavel: custa tres para entrar e o combate acontece
	## dentro dela. No mapa-mundi isso seria o grupo caminhando pelo oceano. Sao
	## dois conceitos com a mesma cor, e por isso sao dois terrenos — dar-lhes o
	## mesmo nome obrigaria a cena a perguntar "que mapa e este?" para saber se
	## pode pisar, e essa pergunta e justamente a que a grade existe para nao
	## precisar ser feita.
	"mar":      {"custo": CUSTO_BLOQUEADO, "pisavel": false, "visual": "agua"},
	"coluna":   {"custo": CUSTO_BLOQUEADO, "pisavel": false, "visual": "coluna"},
	"abismo":   {"custo": CUSTO_BLOQUEADO, "pisavel": false, "visual": "abismo"},
}

## Tradução do desenho ASCII. Altura é em degraus inteiros.
const SIMBOLOS := {
	".": {"terreno": "laje",     "altura": 0},
	",": {"terreno": "musgo",    "altura": 0},
	"x": {"terreno": "escombro", "altura": 0},
	"~": {"terreno": "agua",     "altura": 0},
	## "=" e o mar, e nao "m": "m" ja era musgo alto desde sempre. Colisao de
	## simbolo num mapa ASCII nao da erro de dado — da uma ilha inteira coberta
	## de mato onde devia haver oceano, e so o parser reclamou porque a chave
	## repetia no mesmo dicionario. Num arquivo de mapa teria passado calado.
	"=": {"terreno": "mar",      "altura": 0},
	"1": {"terreno": "laje",     "altura": 1},
	"2": {"terreno": "laje",     "altura": 2},
	"3": {"terreno": "laje",     "altura": 3},
	"m": {"terreno": "musgo",    "altura": 1},
	"n": {"terreno": "musgo",    "altura": 2},
	"#": {"terreno": "coluna",   "altura": 1},
	## "o" bloqueia como o "#", mas na altura ZERO.
	##
	## E o que a mobilia de rua precisa: poste, banco e floreira ficam de pe no
	## calcamento, e o "#" os poria em cima de um degrau — um poste de luz num
	## pedestal de meio metro. A diferenca entre os dois nao e visual, e de
	## geografia: "#" e construcao, "o" e coisa POSTA na rua.
	"o": {"terreno": "coluna",   "altura": 0},
	"H": {"terreno": "coluna",   "altura": 2},
	" ": {"terreno": "abismo",   "altura": 0},
}

var width: int = 0
var height: int = 0

## Indexados por Vector2i. Guardo dicionários paralelos em vez de um objeto por
## tile porque o Dijkstra roda a cada movimento do cursor e isso é caminho quente.
var _terreno: Dictionary = {}
var _altura: Dictionary = {}
## cell -> TacticalUnit. Só ocupação; a unidade não sabe quem é o vizinho.
var _ocupantes: Dictionary = {}


## Monta a grade a partir das linhas de arte ASCII. Linhas curtas são
## completadas com abismo, então o desenho não precisa ser um retângulo exato.
func carregar(linhas: Array) -> void:
	_terreno.clear()
	_altura.clear()
	_ocupantes.clear()
	height = linhas.size()
	width = 0
	for linha in linhas:
		width = maxi(width, String(linha).length())

	for y in range(height):
		var linha := String(linhas[y])
		for x in range(width):
			var ch := linha.substr(x, 1) if x < linha.length() else " "
			var def_tile: Dictionary = SIMBOLOS.get(ch, SIMBOLOS[" "])
			var c := Vector2i(x, y)
			_terreno[c] = def_tile["terreno"]
			_altura[c] = int(def_tile["altura"])


func dentro(c: Vector2i) -> bool:
	return c.x >= 0 and c.y >= 0 and c.x < width and c.y < height


func terreno(c: Vector2i) -> String:
	return String(_terreno.get(c, "abismo"))


func visual(c: Vector2i) -> String:
	return String(TERRENOS[terreno(c)]["visual"])


func altura(c: Vector2i) -> int:
	return int(_altura.get(c, 0))


func custo(c: Vector2i) -> int:
	return int(TERRENOS[terreno(c)]["custo"])


## Piso existe e não é coluna nem abismo. Não diz nada sobre ocupação.
func pisavel(c: Vector2i) -> bool:
	return dentro(c) and bool(TERRENOS[terreno(c)]["pisavel"])


## --- Ocupação ---

func ocupante(c: Vector2i) -> TacticalUnit:
	return _ocupantes.get(c, null) as TacticalUnit


func livre(c: Vector2i) -> bool:
	return pisavel(c) and ocupante(c) == null


func colocar(u: TacticalUnit, c: Vector2i) -> void:
	if _ocupantes.get(u.cell, null) == u:
		_ocupantes.erase(u.cell)
	u.cell = c
	_ocupantes[c] = u


func remover(u: TacticalUnit) -> void:
	if _ocupantes.get(u.cell, null) == u:
		_ocupantes.erase(u.cell)


func unidades() -> Array:
	return _ocupantes.values()


## --- Regras de passagem ---

## Se `quem` pode entrar em `destino` vindo de `origem`. Três coisas cortam:
## piso inexistente, degrau alto demais, e corpo no caminho. Aliado não bloqueia
## passagem (dá para atravessar), mas bloqueia parada — quem checa isso é o
## pathfinder, que trata os dois casos separados.
func passagem_livre(quem: TacticalUnit, origem: Vector2i, destino: Vector2i) -> bool:
	if not pisavel(destino):
		return false
	if absi(altura(destino) - altura(origem)) > DEGRAU_MAXIMO:
		return false
	var quem_esta_la := ocupante(destino)
	if quem_esta_la != null and quem_esta_la.is_ally != quem.is_ally:
		return false
	return true


## Distância de Manhattan. É a métrica de alcance da grade — sem diagonal.
static func distancia(a: Vector2i, b: Vector2i) -> int:
	return absi(a.x - b.x) + absi(a.y - b.y)
