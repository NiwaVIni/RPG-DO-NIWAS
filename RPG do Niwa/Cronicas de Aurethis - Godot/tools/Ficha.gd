extends Node

## A FICHA de quem entra em campo, em números, para uma pessoa ou para os
## dezesseis.
##
## Existe porque discussão de papel — "fulano deixa de ser fonte de dano" —
## costuma acontecer sobre o fator da tabela, e fator não é o que bate. O que
## bate é o atributo depois da curva, do nível e do que a rede comprou. São
## coisas diferentes o bastante para inverter uma conclusão: um fator de 1,05
## sobre uma base alta rende mais que 1,30 sobre uma base baixa.
##
## Uso:
##     godot --headless --path . res://tools/Ficha.tscn -- [--quem <nome>]
##                                                        [--nivel <n>]
func _ready() -> void:
	var quem := ""
	var nivel := 8
	var args := OS.get_cmdline_user_args()
	var i := args.find("--quem")
	if i >= 0 and i + 1 < args.size():
		quem = args[i + 1]
	var j := args.find("--nivel")
	if j >= 0 and j + 1 < args.size():
		nivel = maxi(1, int(args[j + 1]))

	var nomes: Array[String] = []
	if quem == "":
		nomes = Identidades.nomes()
	else:
		nomes.append(quem)

	print("ficha no nível %d" % nivel)
	print("%-10s %-16s %5s %5s %5s %5s %5s %5s %5s %5s  %s" % [
		"nome", "especialidade", "HP", "MP", "ATQ", "DEF", "MAT", "MDF",
		"AGI", "SOR", "âncora"])
	for nome: String in nomes:
		var u := UnitFactory.do_personagem(nome, nivel)
		if u == null:
			print("  %s: não montou" % nome)
			continue
		print("%-10s %-16s %5d %5d %5d %5d %5d %5d %5d %5d  %s" % [
			nome, NodeCatalog.classe_do_grid(nome),
			int(u.max_hp), int(u.max_mp), int(u.atk), int(u.def),
			int(u.mat), int(u.mdf), int(u.agi), int(u.luk),
			Identidades.ancora(nome)])
	get_tree().quit()
