extends SceneTree

## Sonda de uso único: existe, na RODA de algum não-curandeiro, um nó que
## resolva para `tipo: "cura"` ou `enche_vida`? A resposta decide como o teste do
## filtro pode ser escrito sem virar tautologia.

func _init() -> void:
	print("== NOS DE CURA NA RODA, POR HEROI ==")
	for quem: String in NodeCatalog.PERSONAGENS_COM_GRID:
		var achados: Array[String] = []
		var g := ProgressionGraph.obter(quem)
		for id: String in g.ordem:
			var e: Dictionary = g.no(id).get("efeito", {})
			if not e.has("skill"):
				continue
			var sid := String(e["skill"])
			var d := NodeCatalog.habilidade_do_grid(sid)
			if d.is_empty():
				continue
			var s := TacticalSkill.criar(d)
			if s.tipo == "cura" or s.enche_vida:
				achados.append("%s (%s, poder %.2f)" % [s.nome, sid, s.poder])
		if not achados.is_empty():
			print("  %-10s %-14s %s" % [quem,
				"CURANDEIRO" if Identidades.CURANDEIROS.has(quem) else "nao-curandeiro",
				", ".join(achados)])
	print("  (fim)")
	quit()
