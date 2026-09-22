extends SceneTree
## Confere o contrato da AnimacaoVitoria do jeito que o TacticsScene chama:
##   godot --headless --path . -s res://tools/ConfereVitoria.gd
## Sem tela: mede tempo, sinal, pulo e a comemoração dos sprites.

const CAMINHO := "res://scripts/tactics3d/AnimacaoVitoria.gd"


class Placa extends Node:
	var comemorou := 0
	func comemorar() -> void:
		comemorou += 1


class CenaFalsa extends Node:
	var _sprites: Dictionary = {}


var falhas := 0


func _ok(cond: bool, texto: String) -> void:
	print(("OK    " if cond else "FALHA ") + texto)
	if not cond:
		falhas += 1


func _initialize() -> void:
	_rodar.call_deferred()


func _rodar() -> void:
	_ok(ResourceLoader.exists(CAMINHO), "o arquivo existe no caminho do gancho")
	var roteiro: Script = load(CAMINHO)
	_ok(roteiro != null and roteiro.has_method("tocar"), "Script.has_method(\"tocar\") como o gancho pergunta")

	# 1) termina sozinha, uma vez, perto de 2,5 s, e comemora só quem está vivo
	var cena := CenaFalsa.new()
	root.add_child(cena)
	var vivo := RefCounted.new()
	var morto := RefCounted.new()
	var p_vivo := Placa.new()
	var p_morto := Placa.new()
	cena.add_child(p_vivo)
	cena.add_child(p_morto)
	cena._sprites = {vivo: p_vivo, morto: p_morto}
	var inicio := Time.get_ticks_msec()
	var no: Object = roteiro.call("tocar", cena, [vivo], 120, ["Poção", {"nome": "Éter", "qtd": 2}])
	_ok(no != null and no.has_signal("terminou"), "devolve um nó com o sinal terminou")
	var vezes := [0]
	no.terminou.connect(func() -> void: vezes[0] += 1)
	await no.terminou
	var seg := (Time.get_ticks_msec() - inicio) / 1000.0
	_ok(seg > 2.3 and seg < 3.3, "terminou sozinha em %.2f s" % seg)
	await process_frame
	await process_frame
	_ok(vezes[0] == 1, "o sinal saiu uma vez só (%d)" % vezes[0])
	_ok(not is_instance_valid(no), "o nó se apagou depois")
	_ok(p_vivo.comemorou == 1 and p_morto.comemorou == 0, "comemora o vivo e não o caído")

	# 2) Enter no mesmo quadro do fim da batalha NÃO pula; depois da trava, pula
	var no2: Object = roteiro.call("tocar", cena, [], 0, [])
	var enter := InputEventAction.new()
	enter.action = "ui_accept"
	enter.pressed = true
	await process_frame
	Input.parse_input_event(enter)
	await create_timer(0.15).timeout
	_ok(is_instance_valid(no2) and not no2.get("_saindo"), "Enter logo no começo não pula")
	await create_timer(0.3).timeout
	inicio = Time.get_ticks_msec()
	Input.parse_input_event(enter)
	await no2.terminou
	seg = (Time.get_ticks_msec() - inicio) / 1000.0
	_ok(seg < 0.6, "Enter depois da trava encerra em %.2f s" % seg)

	# 3) cena sem _sprites (qualquer Node) não quebra
	var nua := Node.new()
	root.add_child(nua)
	var no3: Object = roteiro.call("tocar", nua, [vivo])
	await no3.terminou
	_ok(true, "roda numa cena sem sprites, com os padrões de exp e espólio")

	print("RESULTADO: %d falha(s)" % falhas)
	quit(1 if falhas > 0 else 0)
