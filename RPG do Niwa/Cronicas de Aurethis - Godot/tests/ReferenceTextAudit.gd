extends SceneTree

## Captures the public catalog, including Bill, without opening or writing saves.
func _initialize() -> void:
	var state: Dictionary = {}
	for hero: String in NodeCatalog.PERSONAGENS_COM_GRID:
		var graph := ProgressionGraph.obter(hero)
		var skills: Dictionary = {}
		for node_id: String in graph.ordem:
			var effect: Dictionary = graph.no(node_id)["efeito"]
			if effect.has("skill"):
				var id := String(effect["skill"])
				skills[id] = NodeCatalog.habilidade_do_grid(id)
		state[hero] = {"nodes": graph.nos, "edges": graph.arestas(), "skills": skills}
	# Legacy Sage ids are still used by old saves.
	for id: String in NodeCatalog.HABILIDADES:
		if id.begins_with("bill_"):
			state["Bill"]["skills"][id] = NodeCatalog.habilidade_do_grid(id)
	print("CATALOG_AUDIT=" + JSON.stringify(state))
	quit()
