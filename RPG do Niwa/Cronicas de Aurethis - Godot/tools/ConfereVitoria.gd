extends SceneTree
## Confere o contrato da AnimacaoVitoria do jeito que o TacticsScene chama:
##   godot --headless --path . -s res://tools/ConfereVitoria.gd
## Sem tela: mede que ela ESPERA o jogador, o sinal, a trava e a comemoração.
##
## Desde 24/09/2026 a tela não fecha sozinha (pedido do cliente): o que se cobra
## aqui é o contrário do que se cobrava antes — ela tem de continuar na tela
## depois de vários segundos, e só sair no Enter.

const CAMINHO := "res://scripts/tactics3d/AnimacaoVitoria.gd"


class Placa extends Node:
	var comemorou := 0
	## Assinatura igual a do UnitSprite3D, com o no dos efeitos. Sem o parametro
	## a chamada nao casa, o Godot nao reclama alto e o teste acusa "nao
	## comemorou" — foi o que aconteceu em 24/09/2026 quando a comemoracao
	## passou a receber onde nascem os efeitos.
	func comemorar(_fx_pai: Node3D = null) -> void:
		comemorou += 1


class CenaFalsa extends Node:
	var _sprites: Dictionary = {}


var falhas := 0


func _ok(cond: bool, texto: String) -> void:
	print(("OK    " if cond else "FALHA ") + texto)
	if not cond:
		falhas += 1


## Se algum Label debaixo de `raiz` contém este texto. A dica não pode ser uma
## regra de código sem letra na tela: o cliente pediu que ela esteja ESCRITA.
func _tem_texto(raiz: Node, trecho: String) -> bool:
	if raiz is Label and String((raiz as Label).text).contains(trecho):
		return true
	for f in raiz.get_children():
		if _tem_texto(f, trecho):
			return true
	return false


func _initialize() -> void:
	_rodar.call_deferred()


func _rodar() -> void:
	_ok(ResourceLoader.exists(CAMINHO), "o arquivo existe no caminho do gancho")
	var roteiro: Script = load(CAMINHO)
	_ok(roteiro != null and roteiro.has_method("tocar"), "Script.has_method(\"tocar\") como o gancho pergunta")

	# 1) NÃO termina sozinha; sai no Enter, uma vez; comemora só quem está vivo
	var cena := CenaFalsa.new()
	root.add_child(cena)
	var vivo := RefCounted.new()
	var morto := RefCounted.new()
	var p_vivo := Placa.new()
	var p_morto := Placa.new()
	cena.add_child(p_vivo)
	cena.add_child(p_morto)
	cena._sprites = {vivo: p_vivo, morto: p_morto}
	var no: Object = roteiro.call("tocar", cena, [vivo], 120, ["Poção", {"nome": "Éter", "qtd": 2}])
	_ok(no != null and no.has_signal("terminou"), "devolve um nó com o sinal terminou")
	var vezes := [0]
	no.terminou.connect(func() -> void: vezes[0] += 1)
	## ESPERA. Quatro segundos é mais que os 2,5 do relógio que saiu — se ele
	## tivesse ficado, esta linha o pegaria.
	await create_timer(4.0).timeout
	_ok(is_instance_valid(no) and not no.get("_saindo") and vezes[0] == 0,
		"passados 4 s a tela continua aberta, esperando o jogador")
	_ok(_tem_texto(no as Node, "Enter"), "e a dica de fechar está escrita nela")
	var enter0 := InputEventAction.new()
	enter0.action = "ui_accept"
	enter0.pressed = true
	var inicio := Time.get_ticks_msec()
	Input.parse_input_event(enter0)
	await no.terminou
	var seg := (Time.get_ticks_msec() - inicio) / 1000.0
	_ok(seg < 0.6, "e sai no Enter, em %.2f s" % seg)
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
	await create_timer(0.4).timeout
	Input.parse_input_event(enter)
	await no3.terminou
	_ok(true, "roda numa cena sem sprites, com os padrões de exp e espólio")

	print("RESULTADO: %d falha(s)" % falhas)
	quit(1 if falhas > 0 else 0)
