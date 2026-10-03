extends SceneTree

## AS TELAS CABEM NA TELA — nenhuma linha nasce fora da borda de baixo.
##
##   godot --path . --script res://tools/ConfereTelasCabem.gd
##   godot --path . --script res://tools/ConfereTelasCabem.gd -- --altura 720
##
## Cobra uma coisa so, e ela nao aparece em suite nenhuma: a moldura de cada tela
## termina DENTRO do viewport. Suite verde nao pega isto — a `TacticsTests` saiu
## com 503 cobrancas e zero falha no mesmo dia em que o rodape do bau estava
## cortado pela borda de baixo, e so a captura olhada mostrou.
##
## O defeito que deu origem a isto (02/10/2026): no bau a 1280x720, o boneco da
## ficha reservava 320 px fixos (ampliacao de quatro), a coluna pedia 717 e,
## comecando em y=16, terminava em 733 — treze px abaixo da borda. Quem caia fora
## era a ULTIMA linha, o rodape "↑↓ escolher · ←→ Arma / Armadura / Acessorio ·
## Enter equipar · Esc voltar". O jogador perdia a linha que diz que trocar de
## lugar existe, numa tela em que ←→ e metade do que se faz.
##
## Mede a MOLDURA (`_coluna`), e nao a dica: a dica e so quem paga a conta hoje.
## Amanha alguem poe outra coisa por ultimo, e a cobranca tem de continuar
## valendo. O que nao pode e a coluna passar da borda.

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


func _rodar() -> void:
	var altura := int(Snapshot.arg("--altura", "720"))
	root.size = Vector2i(int(Snapshot.arg("--largura", "1280")), altura)
	await _esperar(2)
	var l := PartyLoadout.sugestao()
	## COM UMA PECA VESTIDA: a ficha so mostra as duas colunas de comparacao
	## quando ha o que comparar, e e com ela cheia que a altura aperta.
	l.equipar("Lu", "gibao_de_couro")

	var bau := ArmoryScreen.new()
	root.add_child(bau)
	bau.abrir(l, "Lu")
	bau._trocar_lugar(1)
	await _esperar(6)
	var col: Control = bau._coluna
	var fim := col.global_position.y + col.size.y
	_ok(fim <= float(altura),
		"o bau cabe em %dx%d: a moldura termina em %.0f" % [
			int(root.size.x), altura, fim])
	## E a ultima linha esta INTEIRA na tela, e nao so comecada.
	var dica: Control = bau._dica
	var fim_dica := dica.global_position.y + dica.size.y
	_ok(fim_dica <= float(altura),
		"e a linha de comandos aparece inteira (termina em %.0f)" % fim_dica)

	print("\n%s" % ("TELAS CABEM" if _falhas.is_empty()
		else "TELAS QUE NAO CABEM: %d" % _falhas.size()))
	for f in _falhas:
		print("  - " + f)
	quit(0 if _falhas.is_empty() else 1)
