extends SceneTree

## A TELA DE VITORIA, no jogo de verdade, nas DUAS batalhas.
##
##   godot --path . --script res://tools/ConfereVitoria.gd -- --demo-ocioso
##   godot --path . --script res://tools/ConfereVitoria.gd -- --demo-tela vila --demo-vila santuario_raizes
##
## Cobra tres coisas que so existem juntas:
##
##   aparece   vencer monta a `AnimacaoVitoria` — em batalha NORMAL tambem, e nao
##             so na que veio de masmorra;
##   fecha     Enter tira ela da tela e o sinal `terminou` sai;
##   volta     vindo de masmorra, o jogo volta para a masmorra DEPOIS disso.
##
## Existe por causa de 30/09/2026, quando o cliente jogou e disse que a batalha
## acabava sem animacao nenhuma. `_animacao_de_vitoria()` estava dentro do
## `if not _volta_masmorra.is_empty()`, e `_volta_masmorra` so e preenchido por
## encontro de masmorra: batalha normal e batalha do mapa-mundi nunca chegavam
## na tela, e as dezesseis comemoracoes ficavam invisiveis no jogo normal.
##
## Por que o Enter e apertado aqui: desde 24/09/2026 a tela FICA ate o jogador
## fechar. Uma conferencia que nao aperte nada fica pendurada nela e reprova a
## volta para a masmorra sem que a volta tenha defeito nenhum — foi exatamente
## a unica FALHA que a `ConfereEncontro` acusava.

var _falhas: Array[String] = []


func _initialize() -> void:
	_rodar.call_deferred()


func _ok(cond: bool, texto: String) -> void:
	print(("  ok   " if cond else "  FALHA ") + texto)
	if not cond:
		_falhas.append(texto)


func _esperar(n: int) -> void:
	for i in n:
		await process_frame


## A tela de vitoria entre os filhos da cena. Achada pelo SINAL, e nao pelo nome
## do no nem pela classe: o contrato combinado com o DIRETOR e `await no.terminou`,
## entao o sinal e a unica coisa que a cena promete.
func _tela_de_vitoria(cena: Node) -> Node:
	for f: Node in cena.get_children():
		if f is CanvasLayer and f.has_signal("terminou"):
			return f
	return null


## Enter pelo caminho do jogador: evento de entrada de verdade, para passar pelo
## `_unhandled_input` da tela. Chamar `_sair()` na mao provaria que a funcao
## existe, e nao que a tecla chega nela — e o travamento e justamente a tecla
## nao chegando.
func _apertar_enter() -> void:
	var t := InputEventKey.new()
	t.keycode = KEY_ENTER
	t.physical_keycode = KEY_ENTER
	t.pressed = true
	Input.parse_input_event(t)
	await process_frame
	var s := InputEventKey.new()
	s.keycode = KEY_ENTER
	s.physical_keycode = KEY_ENTER
	s.pressed = false
	Input.parse_input_event(s)


func _rodar() -> void:
	create_timer(150.0).timeout.connect(func() -> void:
		_falhas.append("o tempo acabou antes do fim")
		_sair())
	root.size = Vector2i(1280, 720)
	var cena: Node = (load("res://scenes/tactics/TacticsScene.tscn") as PackedScene).instantiate()
	root.add_child(cena)
	await _esperar(40)

	var de_masmorra := Snapshot.arg("--demo-tela", "") == "vila"
	var id := ""
	if de_masmorra:
		for i in 600:
			if cena.get("_vila") != null:
				break
			await process_frame
		var vila: VilaCena = cena.get("_vila")
		if vila == null:
			_ok(false, "a vila pedida nunca apareceu")
			_sair()
			return
		id = vila.id
		print("  vindo da masmorra: %s" % id)
		## Encosta no bicho pelo caminho do jogador e confirma a preparacao.
		for k: String in vila._ronda:
			(vila._ronda[k] as Dictionary)["espera"] = 999.0
		var bicho: Dictionary = (Vilas.bichos(id) as Array)[0]
		var onde: Vector2i = vila.celulas_dos_bichos().get(
			String(bicho["id"]), Vector2i(bicho["cell"]))
		var ao_lado := onde + Vector2i(0, 1)
		for d: Vector2i in BattleGrid.CARDEAIS:
			if vila.grade.pisavel(onde + d):
				ao_lado = onde + d
				break
		vila._repor_na_casa(ao_lado)
		await _esperar(2)
		vila.andar_para(onde - ao_lado)
		await _esperar(20)
		cena.call("_ao_confirmar_preparacao")
		await _esperar(60)
	else:
		print("  batalha NORMAL")
	## As bandeiras de demonstracao saem: com `--demo-auto` e captura pedida o
	## `_ao_fim` sai pela porta da foto e nunca chega na tela.
	cena.set("_demo_ocioso", false)
	cena.set("_demo_tela", "")
	var batalha: TacticsBattle = cena.get("batalha")
	for i in 600:
		if batalha != null:
			break
		var prep: CanvasLayer = cena.get("prep")
		if prep != null and prep.visible:
			cena.call("_ao_confirmar_preparacao")
		await process_frame
		batalha = cena.get("batalha")
	if batalha == null:
		_ok(false, "nao ha batalha montada")
		_sair()
		return

	## VENCE. Pela mesma porta que a `ConfereEncontro` usa: o fim da batalha e
	## um so, e chegar nele matando bicho por bicho mediria a IA, nao a tela.
	cena.call("_ao_fim", true)
	var tela: Node = null
	for i in 900:
		await process_frame
		tela = _tela_de_vitoria(cena)
		if tela != null:
			break
	_ok(tela != null, "vencer monta a tela de vitoria (%s)" % (
		"batalha de masmorra" if de_masmorra else "batalha NORMAL"))
	if tela == null:
		_sair()
		return

	## FECHA no Enter. A trava de 0,3 s da propria tela e respeitada aqui: sem
	## esperar por ela, o Enter chega cedo demais, e um "nao fechou" que so quer
	## dizer "apertei antes da hora" e uma falha mentirosa.
	await _esperar(90)
	## A FOTO, antes do Enter: a tela so existe enquanto o jogador nao fechou, e
	## depois do Enter nao ha o que fotografar. Pede janela — em headless o
	## viewport nao tem textura e o PNG sai nulo.
	##
	## Bandeira PROPRIA (`--foto`), e nao o `--snap` do jogo. `--snap` arma o
	## cronometro de `_rodar_demo_se_pedida`, que fotografa o que estiver na tela
	## dois segundos e meio depois de abrir e ENCERRA o processo. Fotografava o
	## campo de batalha e matava a conferencia antes de ela chegar na vitoria —
	## com um "SNAP OK" no log que parecia a foto certa.
	var foto := Snapshot.arg("--foto", "")
	if foto != "":
		Snapshot.capturar_agora(cena, foto)
	await _apertar_enter()
	var fechou := false
	for i in 300:
		await process_frame
		if not is_instance_valid(tela) or _tela_de_vitoria(cena) == null:
			fechou = true
			break
	_ok(fechou, "e o Enter do jogador fecha ela")

	if de_masmorra:
		var voltou := false
		for i in 600:
			await process_frame
			var v: VilaCena = cena.get("_vila")
			if v != null and v.id == id:
				voltou = true
				break
		_ok(voltou, "e so entao o jogo volta para a masmorra")
	_sair()


func _sair() -> void:
	print("\n%s" % ("VITORIA OK" if _falhas.is_empty()
		else "VITORIA COM %d FALHA(S)" % _falhas.size()))
	for f in _falhas:
		print("  - " + f)
	quit(0 if _falhas.is_empty() else 1)
