extends Node

## Prova em IMAGEM de que a tela de vitória ESPERA o jogador (cliente,
## 24/09/2026). A tela é montada como o TacticsScene a monta, sobre a batalha de
## verdade, e a foto sai SEIS segundos depois — mais que o dobro dos 2,5 s do
## relógio que saiu. Se ela ainda estiver lá, ficou.
##
##   godot --path . --fixed-fps 60 res://tools/FotoDaVitoria.tscn

const PASTA := "res://capturas/vitoria"
const ESPERA := 6.0

var _cena: Node = null


func _ready() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(PASTA))
	_cena = load("res://scenes/tactics/TacticsScene.tscn").instantiate()
	add_child(_cena)
	var espera := 0
	while espera < 60 * 240:
		await get_tree().process_frame
		espera += 1
		var b = _cena.get("batalha")
		if b != null and b.atual != null and b.atual.is_ally \
				and int(_cena.get("_estado")) == int(_cena.Estado.MOVER):
			break
	print("a vez chegou em %d quadros" % espera)
	await get_tree().create_timer(1.5).timeout

	var b: TacticsBattle = _cena.get("batalha")
	var no: Object = load("res://scripts/tactics3d/AnimacaoVitoria.gd").call(
		"tocar", _cena, b.vivos(b.aliados), 240,
		["Poção", {"nome": "Éter", "qtd": 2}, "Essência de Brasa"])
	print("tela montada; esperando %.0f s" % ESPERA)
	## Temporizador que ignora pausa: a tela de vitoria roda em PROCESS_MODE_ALWAYS
	## justamente porque a cena pode estar pausada, e um temporizador comum
	## esperaria para sempre ali.
	await get_tree().create_timer(ESPERA, true, false, true).timeout
	var viva: bool = is_instance_valid(no) and not bool(no.get("_saindo"))
	get_viewport().get_texture().get_image().save_png(PASTA + "/esperando.png")
	print("%.0f s depois a tela %s" % [ESPERA, "CONTINUA na tela" if viva else "JA SAIU"])
	get_tree().quit(0 if viva else 1)
