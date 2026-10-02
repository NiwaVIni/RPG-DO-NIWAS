extends SceneTree

## Sonda: quais nos de TRILHA resolvem para `tipo: "cura"`, e com que forca?
## Os cinco `guardiao_*` que o meu conserto do filtro derrubou sao anteparo
## (`tipo: "cura"` de forca BAIXA) ou cura de verdade?

func _init() -> void:
	print("== NOS DE CURA POR TRILHA, COM A FORCA ==")
	print("   (CURA_DE_VERDADE = %.2f; abaixo disso e ANTEPARO)" % Identidades.CURA_DE_VERDADE)
	for trilha: String in NodeCatalog.TRILHAS:
		var achados: Array[String] = []
		for anel in range(1, NodeCatalog.ARVORE_ANEIS.size()):
			for spec: Array in NodeCatalog.conteudo_da_trilha(trilha, anel):
				if spec.size() < 2 or String(spec[0]) != "skill":
					continue
				var sid := String(spec[1])
				var d := NodeCatalog.habilidade_do_grid(sid)
				if d.is_empty():
					continue
				var s := TacticalSkill.criar(d)
				if s.tipo == "cura" or s.enche_vida:
					achados.append("%s (%s) poder %.2f %s" % [s.nome, sid, s.poder,
						"CURA DE VERDADE" if s.poder >= Identidades.CURA_DE_VERDADE
							else "anteparo"])
		if not achados.is_empty():
			print("  trilha %s:" % trilha)
			for a: String in achados:
				print("      %s" % a)
	print("  (fim)")
	quit()
