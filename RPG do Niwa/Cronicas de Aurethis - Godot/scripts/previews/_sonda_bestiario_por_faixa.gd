extends SceneTree

## Sonda para montar a LISTA DE TROCA das masmorras fora da faixa: para cada
## faixa de nível, quem existe no bestiário, por papel. Sem isto a troca seria
## chute — e a frente das masmorras aplicaria o chute.

const FAIXAS := {
	"santuario_raizes  (III)": [12, 15],
	"observatorio_mares (II)": [9, 13],
	"necropole_areias   (IV)": [15, 18],
	"forja_geleira     (VII)": [22, 24],
	"cidadela_cinza    (VII)": [22, 24],
}


func _init() -> void:
	var fichas: Array[EnemyData] = []
	var dir := DirAccess.open("res://data/enemies/")
	var arquivos := dir.get_files()
	arquivos.sort()
	for a: String in arquivos:
		if not a.ends_with(".tres"):
			continue
		var ed := load("res://data/enemies/%s" % a) as EnemyData
		if ed != null:
			fichas.append(ed)
	print("== BESTIARIO: %d fichas ==" % fichas.size())

	## O TETO POR PAPEL: e a pergunta que decide se a lista de troca e possivel.
	print("")
	print("== TETO E PISO DE NIVEL, POR PAPEL ==")
	var por_papel_todo := {}
	for ed: EnemyData in fichas:
		var papel := Bestiario.papel_de(ed)
		if not por_papel_todo.has(papel):
			por_papel_todo[papel] = []
		(por_papel_todo[papel] as Array).append(ed)
	for papel: String in por_papel_todo:
		var lista: Array = por_papel_todo[papel]
		var menor := 999
		var maior := 0
		var nome_maior := ""
		for ed: EnemyData in lista:
			menor = mini(menor, ed.level)
			if ed.level > maior:
				maior = ed.level
				nome_maior = ed.enemy_name
		print("  %-12s %2d fichas, nivel %2d a %2d   (o mais alto: %s)" % [
			papel, lista.size(), menor, maior, nome_maior])

	for lugar: String in FAIXAS:
		var f: Array = FAIXAS[lugar]
		print("")
		print("== %s — faixa %d a %d ==" % [lugar, f[0], f[1]])
		var por_papel := {}
		for ed: EnemyData in fichas:
			if ed.level < int(f[0]) or ed.level > int(f[1]):
				continue
			var papel := Bestiario.papel_de(ed)
			if not por_papel.has(papel):
				por_papel[papel] = []
			(por_papel[papel] as Array).append("%s (nv %d)" % [ed.enemy_name, ed.level])
		if por_papel.is_empty():
			print("  NADA no bestiario cabe nesta faixa")
		for papel: String in por_papel:
			print("  %-12s %s" % [papel, ", ".join(por_papel[papel])])
	quit()
