extends SceneTree

## O encontro de masmorra de PONTA A PONTA, no jogo de verdade.
##
##   godot --path . --script res://tools/ConfereEncontro.gd -- --demo-tela vila --demo-vila santuario_raizes
##
## Monta a `TacticsScene` inteira (a mesma do JOGAR.bat), deixa ela entrar na
## masmorra pelo atalho de demonstracao, encosta o grupo no primeiro bicho e
## confere as tres passagens: a masmorra sai de cena e a PREPARACAO abre; a
## preparacao confirmada monta a batalha no campo da masmorra; e os inimigos em
## campo sao o grupo daquele bicho. Salva uma foto de cada etapa.
##
## Existe porque o teste de cena (`CenariosTests._teste_as_masmorras`) prova o
## sinal, e nao o jogo: ele monta a `VilaCena` sozinha, sem ninguem escutando.
## Quem liga o sinal a batalha e a `TacticsScene`, e so isto passa por ela.
##
## ## Por que esta conferencia APERTA ENTER
##
## Desde 24/09/2026 a tela de vitoria FICA ate o jogador fechar (`AnimacaoVitoria`
## espera Enter ou clique). Esta conferencia vencia a batalha e esperava a
## masmorra voltar — e a masmorra nunca voltava, porque o jogo estava certo e
## parado esperando uma tecla que ninguem apertava. Ela acusou por dias uma
## FALHA que era dela mesma, e ferramenta que mente reprovando custa tao caro
## quanto a que mente passando: um defeito inventado manda procurar onde nao ha
## nada.
##
## O Enter e um EVENTO DE ENTRADA de verdade (`Input.parse_input_event`), e nao
## uma chamada do `_sair()` da tela. Chamar a funcao na mao provaria que a funcao
## existe, que nunca foi a duvida; a duvida e a tecla CHEGAR nela — e justamente
## quem nao trata a entrada e que fica preso.

var _falhas: Array[String] = []


func _initialize() -> void:
	_rodar.call_deferred()


func _ok(cond: bool, texto: String) -> void:
	print(("  ok   " if cond else "  FALHA ") + texto)
	if not cond:
		_falhas.append(texto)


func _foto(nome: String) -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://capturas/encontro"))
	root.get_texture().get_image().save_png("res://capturas/encontro/%s.png" % nome)


func _esperar(n: int) -> void:
	for i in n:
		await process_frame


## A tela de vitoria entre os filhos da cena. Achada pelo SINAL, e nao pelo nome
## do no nem pela classe: o contrato com a `TacticsScene` e `await no.terminou`,
## entao o sinal e a unica coisa que ela promete.
func _tela_de_vitoria(cena: Node) -> Node:
	for f: Node in cena.get_children():
		if f is CanvasLayer and f.has_signal("terminou"):
			return f
	return null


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
	## Relogio de seguranca: se alguma etapa travar, a conferencia sai sozinha e
	## diz onde parou, em vez de deixar uma janela aberta para sempre.
	create_timer(90.0).timeout.connect(func() -> void:
		print("  FALHA o tempo acabou antes do fim")
		_falhas.append("o tempo acabou antes do fim")
		_sair())
	root.size = Vector2i(1280, 720)
	var cena: Node = (load("res://scenes/tactics/TacticsScene.tscn") as PackedScene).instantiate()
	root.add_child(cena)
	await _esperar(40)

	var vila: VilaCena = cena.get("_vila")
	_ok(vila != null and Vilas.e_masmorra(vila.id), "o jogo entrou numa masmorra")
	if vila == null:
		_sair()
		return
	var id := vila.id
	print("  masmorra: %s" % id)
	_foto("1_masmorra")

	var bicho: Dictionary = (Vilas.bichos(id) as Array)[0]
	## Onde o bicho ESTA, e nao onde nasceu: a ronda ja comecou enquanto a cena
	## carregava, e mirar a casa de nascimento pos o grupo numa casa vazia na
	## Necropole — a conferencia reprovava um encontro que estava certo.
	var onde: Vector2i = vila.celulas_dos_bichos().get(String(bicho["id"]), Vector2i(bicho["cell"]))
	## A ronda PARA (espera longa) para o bicho nao sair da casa entre a mira e
	## o passo. Parar pela espera, e nao apagando a ronda: a ronda e estado do
	## jogo, e a conferencia nao pode desmontar o que ela esta conferindo.
	for k: String in vila._ronda:
		(vila._ronda[k] as Dictionary)["espera"] = 999.0
	## O grupo vai para a casa ao lado do bicho e da UM passo para cima dele. E
	## o caminho do jogador — andar_para —, e nao a chamada do sinal.
	var ao_lado := onde + Vector2i(0, 1)
	for d: Vector2i in BattleGrid.CARDEAIS:
		if vila.grade.pisavel(onde + d):
			ao_lado = onde + d
			break
	vila._repor_na_casa(ao_lado)
	await _esperar(2)
	vila.andar_para(onde - ao_lado)
	var vila_celula := vila.celula_do_grupo()
	await _esperar(20)

	var prep: CanvasLayer = cena.get("prep")
	_ok(cena.get("_vila") == null, "encostar no bicho tira a masmorra de cena")
	_ok(prep != null and prep.visible, "e abre a tela de PREPARACAO da batalha")
	_ok(String(cena.get("_mapa_id")) == "masmorra_" + id,
		"no mapa da propria masmorra, e nao no campo fixo da regiao (%s)" % String(cena.get("_mapa_id")))
	_foto("2_preparacao")

	cena.call("_ao_confirmar_preparacao")
	await _esperar(60)
	var batalha: TacticsBattle = cena.get("batalha")
	_ok(batalha != null, "confirmar a preparacao comeca a batalha")
	if batalha != null:
		var esperados: Array[String] = []
		for q: Variant in bicho["grupo"]:
			var ed := load("res://data/enemies/%s.tres" % String(q)) as EnemyData
			esperados.append(ed.enemy_name)
		var em_campo: Array[String] = []
		for u: TacticalUnit in batalha.inimigos:
			em_campo.append(u.unit_name)
		esperados.sort()
		em_campo.sort()
		_ok(em_campo == esperados, "contra o grupo do bicho: %s" % [em_campo])
	_foto("3_batalha")

	## NO LUGAR do encontro (cliente, 22/09/2026): a batalha usa o mapa e a
	## paleta da propria masmorra, e ninguem comeca colado em ninguem.
	var ativo := TerrainMaps.ativo()
	_ok(String(ativo.get("id", "")) == "masmorra_" + id,
		"a batalha e no mapa da propria masmorra (%s)" % String(ativo.get("id", "")))
	var terr: TerrainBuilder = cena.get("terreno")
	_ok(terr != null and terr.bioma() == Vilas.bioma(id),
		"com a paleta da masmorra (%s)" % (terr.bioma() if terr != null else "?"))
	var casa_do_grupo := vila_celula
	var colados := 0
	if batalha != null:
		for a: TacticalUnit in batalha.aliados:
			for e: TacticalUnit in batalha.inimigos:
				if maxi(absi(a.cell.x - e.cell.x), absi(a.cell.y - e.cell.y)) < 2:
					colados += 1
	_ok(colados == 0, "e ninguem comeca colado no inimigo (%d pares)" % colados)

	## A VOLTA: vence, FECHA a tela de vitoria, e so entao reaparece na masmorra,
	## na mesma casa, sem o bicho. Ver "Por que esta conferencia APERTA ENTER".
	cena.call("_ao_fim", true)
	for i in 900:
		await process_frame
		if _tela_de_vitoria(cena) != null:
			break
	if _tela_de_vitoria(cena) != null:
		## A trava de 0,3 s da propria tela e respeitada: o Enter que chega cedo
		## demais nao fecha nada, e o "nao voltou" que sairia dai seria mentira.
		await _esperar(40)
		await _apertar_enter()
	for i in 600:
		await process_frame
		if cena.get("_vila") != null:
			break
	await _esperar(20)
	var de_volta: VilaCena = cena.get("_vila")
	_ok(de_volta != null and de_volta.id == id, "vencer devolve o jogo para a masmorra")
	if de_volta != null:
		_ok(de_volta.celula_do_grupo() == casa_do_grupo,
			"na casa em que o grupo estava (%s)" % de_volta.celula_do_grupo())
		_ok(not de_volta.celulas_dos_bichos().has(String(bicho["id"])),
			"e o bicho vencido nao esta mais la")
	_foto("4_volta")
	_sair()


func _sair() -> void:
	print("\n%s" % ("ENCONTRO OK" if _falhas.is_empty() else "ENCONTRO COM %d FALHA(S)" % _falhas.size()))
	quit(0 if _falhas.is_empty() else 1)
