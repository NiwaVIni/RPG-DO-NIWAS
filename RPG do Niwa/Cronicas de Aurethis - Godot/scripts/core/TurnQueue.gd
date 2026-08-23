class_name TurnQueue
extends RefCounted

## Ordem de turno simples por Agilidade (maior AGI age primeiro).
## Reconstruída a cada rodada com os combatentes vivos.

var order: Array[Combatant] = []
var index: int = 0

func build(combatants: Array[Combatant]) -> void:
	order = combatants.filter(func(c): return c.is_alive())
	order.sort_custom(func(a, b): return a.agi > b.agi)
	index = 0

func current() -> Combatant:
	if index < order.size():
		return order[index]
	return null

func advance() -> void:
	index += 1

func round_finished() -> bool:
	return index >= order.size()

## Substitui um combatente na fila mantendo a posição, para que uma troca de
## personagem não deixe quem saiu agir nesta rodada nem dê um turno extra a quem entrou.
func replace(outgoing: Combatant, incoming: Combatant) -> void:
	var pos := order.find(outgoing)
	if pos != -1:
		order[pos] = incoming
