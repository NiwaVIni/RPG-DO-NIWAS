extends SceneTree

## O AZUL E A SETA TEM DE CONCORDAR.
##
##   godot --headless --path . --script res://tools/ConfereAzulEPasso.gd -- --demo-ocioso
##   godot --headless --path . --script res://tools/ConfereAzulEPasso.gd -- --demo-tela vila --demo-vila santuario_raizes
##
## Uma cobranca so, e ela vale para todo heroi da fila:
##
##   PARA TODA CASA AZUL EXISTE UMA SEQUENCIA DE SETAS QUE CHEGA NELA.
##
## O defeito de 30/09/2026 nao estava no azul nem no passo: estava nos dois
## discordando. A area azul sai de `passagem_livre`, que deixa ATRAVESSAR aliado;
## o passo pela seta exigia a casa vizinha LIVRE. Na masmorra o Lu saiu em (4,16)
## com as quatro vizinhas ocupadas por aliados e vinte casas azuis pintadas na
## tela — vinte destinos que nenhuma sequencia de setas alcancava. O jogador
## apertava a seta e o heroi ficava respirando.
##
## Por isso a cobranca compara os dois CONJUNTOS, em vez de conferir um passo.
## Um teste de passo aprova "daqui para ali funciona" e nao ve a contradicao;
## e a contradicao que volta, porque toda regra nova de movimento e uma chance
## de as duas contas se desencontrarem outra vez.
##
## A varredura pergunta a `TacticsScene.casa_da_seta()` — a funcao que o jogo usa
## para andar —, e nao a uma copia da regra escrita aqui. Regra copiada para
## dentro do teste concorda consigo mesma para sempre, inclusive quando a do jogo
## muda.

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


## Todas as casas que uma sequencia de setas alcanca, a partir de onde o heroi
## esta. Nao move ninguem: so pergunta onde cada seta poria.
func _alcancadas_pela_seta(cena: Node, u: TacticalUnit) -> Dictionary:
	var vistas := {u.cell: true}
	var fila: Array[Vector2i] = [u.cell]
	while not fila.is_empty():
		var a: Vector2i = fila.pop_front()
		for d: Vector2i in BattleGrid.CARDEAIS:
			var b: Vector2i = cena.call("casa_da_seta", u, a, d)
			if b != a and not vistas.has(b):
				vistas[b] = true
				fila.append(b)
	return vistas


func _rodar() -> void:
	create_timer(180.0).timeout.connect(func() -> void:
		_falhas.append("o tempo acabou antes do fim")
		_sair())
	root.size = Vector2i(1280, 720)
	var cena: Node = (load("res://scenes/tactics/TacticsScene.tscn") as PackedScene).instantiate()
	root.add_child(cena)
	await _esperar(40)

	var onde := "batalha normal"
	if Snapshot.arg("--demo-tela", "") == "vila":
		for i in 600:
			if cena.get("_vila") != null:
				break
			await process_frame
		var vila: VilaCena = cena.get("_vila")
		if vila == null:
			_ok(false, "a vila pedida nunca apareceu")
			_sair()
			return
		onde = "batalha de masmorra (%s)" % vila.id
		for k: String in vila._ronda:
			(vila._ronda[k] as Dictionary)["espera"] = 999.0
		var bicho: Dictionary = (Vilas.bichos(vila.id) as Array)[0]
		var ondeb: Vector2i = vila.celulas_dos_bichos().get(
			String(bicho["id"]), Vector2i(bicho["cell"]))
		var ao_lado := ondeb + Vector2i(0, 1)
		for d: Vector2i in BattleGrid.CARDEAIS:
			if vila.grade.pisavel(ondeb + d):
				ao_lado = ondeb + d
				break
		vila._repor_na_casa(ao_lado)
		await _esperar(2)
		vila.andar_para(ondeb - ao_lado)
		await _esperar(20)
	## As bandeiras de demonstracao saem: com elas ligadas o turno do aliado cai
	## no menu com `moved = true`, e o estado nunca fica MOVER.
	cena.set("_demo_ocioso", false)
	cena.set("_demo_menu", false)
	cena.set("_demo_tela", "")
	if Snapshot.arg("--demo-tela", "") == "vila":
		cena.call("_ao_confirmar_preparacao")
	await _esperar(60)
	print("  %s" % onde)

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
		_ok(false, "%s: nao ha batalha montada" % onde)
		_sair()
		return

	## Percorre a FILA inteira: o defeito aparecia num heroi so — o que nascia
	## no meio do grupo —, e conferir so o primeiro da vez era exatamente o jeito
	## de nao ve-lo.
	var conferidos := 0
	for tentativa in 8:
		var pronto := false
		for i in 900:
			await process_frame
			var q: TacticalUnit = batalha.atual
			if q != null and q.is_ally and int(cena.get("_estado")) == 1 and not q.moved:
				pronto = true
				break
		var u: TacticalUnit = batalha.atual
		if not pronto or u == null:
			break
		var azul := batalha.tiles_de_movimento()
		var pela_seta := _alcancadas_pela_seta(cena, u)
		var orfas: Array[String] = []
		for c: Vector2i in azul:
			if not pela_seta.has(c):
				orfas.append(str(c))
		_ok(orfas.is_empty(), "%s — %s em %s: as %d casas azuis tem caminho de seta%s" % [
			onde, u.unit_name, u.cell, azul.size(),
			"" if orfas.is_empty() else "; %d sem: %s" % [
				orfas.size(), ", ".join(orfas.slice(0, 8))]])
		## E o contrario tambem: a seta nao pode inventar destino fora do azul,
		## senao o conserto teria virado movimento de graca.
		var fora: Array[String] = []
		for c: Vector2i in pela_seta:
			if c != u.cell and not azul.has(c):
				fora.append(str(c))
		_ok(fora.is_empty(), "%s — %s: e a seta nao leva para fora do azul%s" % [
			onde, u.unit_name, "" if fora.is_empty() else " (%s)" % ", ".join(fora.slice(0, 8))])
		conferidos += 1
		cena.call("_encerrar_turno", false)
		await _esperar(30)
	_ok(conferidos > 0, "%s: pelo menos um aliado chegou a vez (%d conferido(s))" % [
		onde, conferidos])
	_sair()


func _sair() -> void:
	print("\n%s" % ("AZUL E SETA DE ACORDO" if _falhas.is_empty()
		else "AZUL E SETA: %d FALHA(S)" % _falhas.size()))
	for f in _falhas:
		print("  - " + f)
	quit(0 if _falhas.is_empty() else 1)
