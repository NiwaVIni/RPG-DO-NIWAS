extends SceneTree

## Levantamento das FAIXAS (BALANCEAMENTO, 30/09/2026). Roda
## `Escalonamento.fora_da_faixa()` nas cinco masmorras que o Diretor pediu e
## imprime o que destoa do trecho.
##
##   godot --headless --path . --script res://scripts/previews/_medir_faixas.gd

const MASMORRAS := ["santuario_raizes", "observatorio_mares", "necropole_areias",
	"forja_geleira", "cidadela_cinza"]


func _init() -> void:
	print("== FAIXAS DAS CINCO MASMORRAS ==")
	var total := 0
	for lugar: String in MASMORRAS:
		var d: Dictionary = Vilas.obter(lugar)
		if d.is_empty():
			print("  %-20s NAO EXISTE em Vilas" % lugar)
			continue
		var regiao := String(d.get("regiao", ""))
		var bichos: Array = d.get("bichos", [])
		var fora := Escalonamento.fora_da_faixa(lugar)
		total += fora.size()
		print("  %-20s regiao %-20s trecho %-12s bichos colocados: %d" % [
			lugar, regiao if regiao != "" else "(vazia)",
			Escalonamento.nome_do_trecho(regiao), bichos.size()])
		print("      faixa do grupo %s | faixa dos bichos %s" % [
			str(Escalonamento.faixa_do_grupo(regiao)),
			str(Escalonamento.faixa_dos_bichos(regiao))])
		if bichos.is_empty():
			print("      SEM BICHO COLOCADO — a ferramenta nao tem o que medir")
		elif fora.is_empty():
			print("      dentro da faixa")
		else:
			for linha: String in fora:
				print("      FORA: %s" % linha)
		## E o nivel de cada bicho colocado, para o relatorio ter numero e nao
		## so o veredito.
		for b: Variant in bichos:
			var id := String((b as Dictionary).get("bicho", ""))
			if id == "":
				continue
			var ed := load("res://data/enemies/%s.tres" % id) as EnemyData
			if ed == null:
				print("      (ficha %s nao carrega)" % id)
				continue
			print("        %-28s nivel %-3d papel %s" % [
				ed.enemy_name, ed.level, Bestiario.papel_de(ed)])
	print("  ---")
	print("  bichos fora da faixa, no total: %d" % total)
	quit()
