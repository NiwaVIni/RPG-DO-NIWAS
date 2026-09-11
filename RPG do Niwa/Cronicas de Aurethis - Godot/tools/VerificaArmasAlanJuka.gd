extends Node

## Verificação rápida para a troca pedida: Alan e Juka devem entrar como
## atiradores, com alcance básico de arma de fogo e armas equipáveis no baú.
##
##   godot --headless --path . --scene res://tools/VerificaArmasAlanJuka.tscn


func _ready() -> void:
	var falhas: Array[String] = []
	var loadout := PartyLoadout.sugestao()
	var alan := UnitFactory.do_personagem("Alan", loadout.build_de("Alan"),
		loadout.nivel, loadout.progresso_de("Alan"))
	var juka := UnitFactory.do_personagem("Juka", loadout.build_de("Juka"),
		loadout.nivel, loadout.progresso_de("Juka"))

	if alan.arma != "pistola":
		falhas.append("Alan deveria usar pistola, mas veio com %s." % alan.arma)
	if alan.attack_range < 3:
		falhas.append("Alan deveria ter alcance mínimo 3, mas veio com %d." % alan.attack_range)
	if juka.arma != "rifle":
		falhas.append("Juka deveria usar rifle, mas veio com %s." % juka.arma)
	if juka.attack_range < 4:
		falhas.append("Juka deveria ter alcance mínimo 4, mas veio com %d." % juka.attack_range)
	if not Armory.tem("pistola_sucata"):
		falhas.append("Pistola de Sucata não está no baú.")
	if not Armory.tem("carabina_ferro"):
		falhas.append("Carabina de Ferro não está no baú.")

	if falhas.is_empty():
		var alan_skills: Array[String] = []
		for s in alan.skills:
			alan_skills.append(s.nome)
		var juka_skills: Array[String] = []
		for s in juka.skills:
			juka_skills.append(s.nome)
		print("OK Alan: %s, alcance %d, skills %s" % [
			alan.arma, alan.attack_range, ", ".join(alan_skills)])
		print("OK Juka: %s, alcance %d, skills %s" % [
			juka.arma, juka.attack_range, ", ".join(juka_skills)])
		get_tree().quit(0)
	else:
		for f in falhas:
			printerr(f)
		get_tree().quit(1)
