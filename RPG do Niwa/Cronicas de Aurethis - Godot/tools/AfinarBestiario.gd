extends Node

## Recalcula EXP e MP de todo o bestiário a partir de `Bestiario`, e grava.
##
## Roda uma vez por afinação, não a cada partida: os `.tres` continuam sendo a
## fonte que o jogo lê, e um teste confere que eles batem com a fórmula. A
## alternativa — calcular em tempo de execução e deixar o `.tres` mentindo — faz
## a ficha do arquivo divergir do que o jogo usa, e nenhuma inspeção pega isso.
##
##   godot --headless --path . res://tools/AfinarBestiario.tscn
##
## Argumentos depois de `--`:
##   --conferir   só mostra o que mudaria, sem gravar

const PASTA := "res://data/enemies/"


func _ready() -> void:
	var so_conferir := "--conferir" in OS.get_cmdline_user_args()
	var dir := DirAccess.open(PASTA)
	if dir == null:
		printerr("Sem pasta de inimigos: ", PASTA)
		get_tree().quit(1)
		return

	var arquivos := dir.get_files()
	arquivos.sort()
	var mudou := 0
	print("%-28s %-12s %5s %6s %6s   %s" % [
		"inimigo", "papel", "golpes", "EXP", "MP", "antes"])
	for arquivo in arquivos:
		if not arquivo.ends_with(".tres"):
			continue
		var ed := load(PASTA + arquivo) as EnemyData
		if ed == null:
			continue
		var exp_novo := Bestiario.exp_de(ed)
		var mp_novo := Bestiario.mp_de(ed)
		var antes := "EXP %d  MP %d" % [ed.exp_reward, int(ed.mmp)]
		print("%-28s %-12s %5d %6d %6d   %s" % [
			arquivo.trim_suffix(".tres"), Bestiario.papel_de(ed),
			Bestiario.golpes_para_cair(ed), exp_novo, int(mp_novo), antes])
		if ed.exp_reward == exp_novo and is_equal_approx(ed.mmp, mp_novo):
			continue
		mudou += 1
		if so_conferir:
			continue
		ed.exp_reward = exp_novo
		ed.mmp = mp_novo
		var erro := ResourceSaver.save(ed, PASTA + arquivo)
		if erro != OK:
			printerr("Nao gravou ", arquivo, ": ", erro)

	print("\n%d fichas %s." % [mudou, "desafinadas" if so_conferir else "regravadas"])
	get_tree().quit(0)
