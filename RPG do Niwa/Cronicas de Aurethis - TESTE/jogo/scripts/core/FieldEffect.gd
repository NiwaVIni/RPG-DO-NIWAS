class_name FieldEffect
extends RefCounted

## Efeito de Campo: guarda as cores dos últimos 3 Elementos usados em batalha.
## Quanto mais slots de uma cor, mais forte fica essa cor e mais fraca a oposta.
## Modelo de sistema do Chrono Cross, com as cores do GDD (System.json já define
## os elementos: Fogo, Água/Gelo, Terra, Vento, Luz, Trevas...).

const SLOTS := 3

const COLORS := {
	"vermelho": {"nome": "Fogo", "cor": Color(0.85, 0.25, 0.20), "oposta": "azul"},
	"azul": {"nome": "Água", "cor": Color(0.25, 0.50, 0.90), "oposta": "vermelho"},
	"verde": {"nome": "Vento", "cor": Color(0.30, 0.75, 0.35), "oposta": "amarelo"},
	"amarelo": {"nome": "Terra", "cor": Color(0.90, 0.75, 0.20), "oposta": "verde"},
	"branco": {"nome": "Luz", "cor": Color(0.92, 0.92, 0.88), "oposta": "preto"},
	"preto": {"nome": "Trevas", "cor": Color(0.35, 0.25, 0.45), "oposta": "branco"},
}

## Cores dos últimos Elementos usados, do mais recente para o mais antigo.
var slots: Array[String] = []

func push(color: String) -> void:
	if not COLORS.has(color):
		return
	slots.push_front(color)
	while slots.size() > SLOTS:
		slots.pop_back()

func count_of(color: String) -> int:
	var n := 0
	for c in slots:
		if c == color:
			n += 1
	return n

## Multiplicador de poder para um Elemento da cor dada.
## Cada slot da mesma cor dá +10%; cada slot da cor oposta dá -10%.
func power_multiplier(color: String) -> float:
	if not COLORS.has(color):
		return 1.0
	var same := count_of(color)
	var opposite := count_of(COLORS[color]["oposta"])
	return 1.0 + 0.10 * float(same) - 0.10 * float(opposite)

func describe() -> String:
	if slots.is_empty():
		return "Campo neutro"
	var nomes: Array[String] = []
	for c in slots:
		nomes.append(String(COLORS[c]["nome"]))
	return "Campo: " + " / ".join(nomes)

func clear() -> void:
	slots.clear()
