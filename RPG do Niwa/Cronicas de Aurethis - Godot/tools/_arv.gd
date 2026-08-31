extends SceneTree
func _initialize() -> void:
	var falhas := 0
	for quem in Identidades.nomes():
		var g := ProgressionGraph.obter(quem)
		var n := g.nos.size()
		var conexo := true
		# Alcance a partir do nucleo, so por vizinhanca.
		var vis := {NodeCatalog.NUCLEO: true}
		var fila := [NodeCatalog.NUCLEO]
		while not fila.is_empty():
			for v in g.vizinhos(fila.pop_front()):
				if not vis.has(v):
					vis[v] = true; fila.append(v)
		conexo = vis.size() == n
		# Custo do caminho mais curto ate um no do ultimo anel.
		var caro := 0
		for id in g.nos.keys():
			caro = maxi(caro, g.custo(id))
		print("  %-8s nos=%2d conexo=%s  custo_max=%d" % [quem, n, conexo, caro])
		if not conexo:
			falhas += 1
	print("FALHAS: %d" % falhas)
	quit()
