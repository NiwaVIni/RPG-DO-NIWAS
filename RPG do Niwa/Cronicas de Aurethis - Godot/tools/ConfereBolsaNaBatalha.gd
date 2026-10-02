extends SceneTree

## A BOLSA COMPRADA NA LOJA, ate dentro da batalha e de volta.
##
##   godot --path . --script res://tools/ConfereBolsaNaBatalha.gd -- --demo-tela vila --demo-vila santuario_raizes
##
## Quatro cobrancas, na ordem em que o jogador as vive:
##
##   compra    comprar tira moeda e poe o item na bolsa do mundo;
##   entra     a batalha seguinte comeca com esse item NA MAO — a mais do que a
##             bolsa inicial tinha;
##   volta     vencida a batalha, o item continua na bolsa salva;
##   gasta     e o que foi usado em campo sai do contador do mundo.
##
## Por que existe: o comentario de `Lojas.gd` dizia que "ligar a bolsa salva ao
## combate e o proximo passo", e isso ja tinha sido feito —
## `TacticsScene._montar_batalha` monta com `bolsa_de_batalha()` e `_ao_fim`
## devolve com `acertar_bolsa()`. O comentario velho fez o Diretor escrever a
## tarefa errada no briefing de um setor inteiro. Comentario que mente e pior que
## comentario ausente, e a unica coisa que impede o proximo de voltar a acreditar
## nele e uma MEDICAO que diga o que o codigo faz hoje.
##
## A compra entra por `Lojas.comprar_em`, que e a funcao que o balcao chama
## (`LojaPainel.comprar_selecionado`). O que fica de fora e so o desenho do
## balcao — a regra de compra, o preco, o estoque e o teto da bolsa sao os do
## jogo.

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
	create_timer(180.0).timeout.connect(func() -> void:
		_falhas.append("o tempo acabou antes do fim")
		_sair())
	root.size = Vector2i(1280, 720)
	var cena: Node = (load("res://scenes/tactics/TacticsScene.tscn") as PackedScene).instantiate()
	root.add_child(cena)
	await _esperar(40)
	for i in 600:
		if cena.get("_vila") != null:
			break
		await process_frame
	var vila: VilaCena = cena.get("_vila")
	if vila == null:
		_ok(false, "a vila pedida nunca apareceu")
		_sair()
		return

	var id_da_masmorra := vila.id
	var loadout: Variant = cena.get("_loadout")
	var p: ProgressoMundo = loadout.mundo

	## UM item que esta mesmo no balcao de alguma cidade, e que nao seja provisao
	## — a provisao tem contador proprio e entraria na batalha de qualquer jeito,
	## entao ela nao prova nada sobre a bolsa.
	var item := ""
	var cidade := ""
	for c: String in Vilas.ordem():
		for q: String in Lojas.itens_da_cidade(c):
			if q != Lojas.PROVISAO and Lojas.preco_em(c, q) > 0:
				item = q
				cidade = c
				break
		if item != "":
			break
	if item == "":
		_ok(false, "nenhuma cidade vende item que nao seja provisao")
		_sair()
		return

	## --- COMPRA ---
	p.moedas = 9999
	var antes_bolsa := int(p.bolsa.get(item, 0))
	var moedas_antes := p.moedas
	var motivo := Lojas.comprar_em(p, cidade, item)
	_ok(motivo.is_empty(), "comprar \"%s\" em %s e aceito (%s)" % [
		Lojas.nome(item), cidade, "ok" if motivo.is_empty() else motivo])
	var comprados := int(p.bolsa.get(item, 0)) - antes_bolsa
	_ok(comprados > 0, "e o item entra na bolsa do mundo (%d -> %d)" % [
		antes_bolsa, int(p.bolsa.get(item, 0))])
	_ok(p.moedas < moedas_antes, "pagando por ele (%d -> %d aures)" % [moedas_antes, p.moedas])

	## --- ENTRA NA BATALHA ---
	## A conta e contra a bolsa INICIAL, e nao contra zero: o item comprado pode
	## ser um que a bolsa de sempre ja traz, e ai "tem o item" passaria mesmo com
	## a compra perdida no caminho. O que se cobra e a DIFERENCA.
	var inicial := Inventory.inicial().quantidade(item)
	for k: String in vila._ronda:
		(vila._ronda[k] as Dictionary)["espera"] = 999.0
	var bicho: Dictionary = (Vilas.bichos(vila.id) as Array)[0]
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
	var batalha: TacticsBattle = cena.get("batalha")
	if batalha == null or batalha.inventario == null:
		_ok(false, "a batalha nao montou com inventario")
		_sair()
		return
	var em_campo := batalha.inventario.quantidade(item)
	_ok(em_campo >= inicial + comprados,
		"a batalha comeca com o item comprado: %d em campo (inicial %d + comprado %d)" % [
			em_campo, inicial, comprados])

	## --- GASTA EM CAMPO ---
	## Gasta TUDO, e nao uma unidade.
	##
	## Com um uso so esta cobranca passava sozinha e nao provava nada: a regra e
	## que o comprado so diminui depois que a batalha gastou mais do que a bolsa
	## inicial trazia (tres). Tirando um, sobravam dois de graca, o comprado nem
	## era tocado, e "a bolsa nao encolheu" lia como acerto quando era so o
	## gasto nao ter chegado nele. Zerando o item em campo, o contador do mundo
	## TEM de ir a zero — e ai a cobranca tem como reprovar.
	var guardado := int(p.bolsa.get(item, 0))
	var gastos := 0
	while batalha.inventario.tem(item):
		batalha.inventario.consumir(item)
		gastos += 1
	print("  gastou %d em campo (bolsa do mundo tinha %d)" % [gastos, guardado])
	await _esperar(5)

	## --- VOLTA ---
	cena.call("_ao_fim", true)
	for i in 900:
		await process_frame
		if _tela_de_vitoria(cena) != null:
			break
	if _tela_de_vitoria(cena) != null:
		await _esperar(40)
		await _apertar_enter()
	for i in 900:
		await process_frame
		if cena.get("_vila") != null:
			break
	await _esperar(20)
	var depois := int(p.bolsa.get(item, 0))
	_ok(depois == 0, "gasto ate o fim em campo, o item sai da bolsa salva (%d -> %d)" % [
		guardado, depois])
	## E a volta da masmorra aconteceu mesmo — senao o zero acima seria o zero de
	## uma bolsa que nunca foi acertada.
	## O `id` foi guardado como TEXTO la em cima: a `VilaCena` de ida e liberada
	## quando a batalha monta, e perguntar o id a ela aqui e ler objeto morto.
	var v: VilaCena = cena.get("_vila")
	_ok(v != null and v.id == id_da_masmorra, "e o jogo voltou para a masmorra")
	_sair()


func _sair() -> void:
	print("\n%s" % ("BOLSA OK" if _falhas.is_empty()
		else "BOLSA COM %d FALHA(S)" % _falhas.size()))
	for f in _falhas:
		print("  - " + f)
	quit(0 if _falhas.is_empty() else 1)
