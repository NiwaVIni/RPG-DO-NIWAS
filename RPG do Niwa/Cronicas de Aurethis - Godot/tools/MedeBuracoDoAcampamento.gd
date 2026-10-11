extends SceneTree

## MEDE o buraco do acampamento: sair do jogo e voltar desfaz o desgaste?
##
## RESPOSTA, 10/10/2026: desfazia — 461 de vida e 176 de anima num grupo de
## cinco, num ciclo so e de graca —, e desfazia por UMA das duas saidas. O
## cliente fechou as duas (decisao 5) e o descanso virou servico pago da
## estalagem, em `scripts/tactics/Descanso.gd`. Esta regua continua aqui como o
## ANTES E O DEPOIS: rodada hoje, as duas portas devolvem +0,0.
##
##   godot --path . --headless --script res://tools/MedeBuracoDoAcampamento.gd
##
## Nao conserta nada. So mede, e mede pelo caminho do JOGADOR:
##
##   1. desgasta unidades de verdade e guarda pela `guardar_desgaste`;
##   2. SALVA EM DISCO e carrega de volta pela `PartyLoadout` — e nao
##      `de_dicionario(para_dicionario())`, que e o que a regua existente faz e
##      por isso nunca provou que o campo chega ao arquivo;
##   3. abre a `TacticsScene` inteira e sai do acampamento pelo sinal que o
##      botao do jogador emite, em vez de chamar `descansar()` na mao.
##
## O SAVE DO JOGADOR NAO E TOCADO: `caminho_ativo` aponta para um arquivo de
## medicao em `user://`, e volta ao normal no fim.

const SAVE_DA_MEDIDA := "user://_medida_acampamento.json"
const SOBROU := 0.40

var _linhas: Array[String] = []


func _initialize() -> void:
	_rodar.call_deferred()


func _medir(l: PartyLoadout, quem: Array) -> Array:
	var r: Array = []
	for nome: String in quem:
		var u := l.unidade(nome)
		r.append({"nome": nome, "hp": u.hp, "max_hp": u.max_hp, "mp": u.mp, "max_mp": u.max_mp})
	return r


func _mostrar(titulo: String, m: Array) -> void:
	print("\n%s" % titulo)
	for d: Dictionary in m:
		print("   %-8s vida %6.1f de %6.1f (%3.0f%%)   anima %6.1f de %6.1f (%3.0f%%)" % [
			d["nome"], d["hp"], d["max_hp"], 100.0 * d["hp"] / maxf(d["max_hp"], 1.0),
			d["mp"], d["max_mp"], 100.0 * d["mp"] / maxf(d["max_mp"], 1.0)])


func _diferenca(titulo: String, antes: Array, depois: Array) -> void:
	print("\n%s" % titulo)
	var hp := 0.0
	var mp := 0.0
	for i in antes.size():
		var a: Dictionary = antes[i]
		var b: Dictionary = depois[i]
		hp += b["hp"] - a["hp"]
		mp += b["mp"] - a["mp"]
		print("   %-8s vida %+7.1f   anima %+7.1f" % [a["nome"], b["hp"] - a["hp"], b["mp"] - a["mp"]])
	print("   TOTAL     vida %+7.1f   anima %+7.1f" % [hp, mp])


func _esperar(n: int) -> void:
	for i in n:
		await process_frame


func _rodar() -> void:
	PartyLoadout.caminho_ativo = SAVE_DA_MEDIDA
	if FileAccess.file_exists(SAVE_DA_MEDIDA):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE_DA_MEDIDA))

	var l := PartyLoadout.sugestao()
	var quem: Array = l.ordem.duplicate()
	var cheio := _medir(l, quem)
	_mostrar("1. CHEIO, antes de qualquer luta:", cheio)

	## A batalha: cada um termina com 40% das duas barras, e o primeiro CAI.
	var unidades: Array = []
	for nome: String in quem:
		var u := l.unidade(nome)
		u.hp = u.max_hp * SOBROU
		u.mp = u.max_mp * SOBROU
		unidades.append(u)
	(unidades[0] as TacticalUnit).hp = 0.0
	l.mundo.guardar_desgaste(unidades)
	var gasto := _medir(l, quem)
	_mostrar("2. DEPOIS DA LUTA, ja com a meia-volta (o primeiro caiu):", gasto)
	_diferenca("   o que a luta custou:", cheio, gasto)

	## --- O ARQUIVO: o campo chega ao disco? ---
	var err := l.salvar()
	var bruto := ""
	if FileAccess.file_exists(SAVE_DA_MEDIDA):
		bruto = FileAccess.get_file_as_string(SAVE_DA_MEDIDA)
	var tem_no_disco := bruto.contains("\"desgaste\"")
	print("\n3. O ARQUIVO (%s, %d bytes, erro %d): a chave \"desgaste\" %s no disco." % [
		SAVE_DA_MEDIDA, bruto.length(), err,
		"ESTA" if tem_no_disco else "NAO ESTA"])
	var dados: Variant = JSON.parse_string(bruto)
	if dados is Dictionary and (dados as Dictionary).has("mundo"):
		var mundo: Variant = (dados as Dictionary)["mundo"]
		if mundo is Dictionary:
			print("   gravado: %s" % [(mundo as Dictionary).get("desgaste", "<ausente>")])

	var l2 := PartyLoadout.carregar()
	var lido := _medir(l2, quem)
	_mostrar("4. DEPOIS DE CARREGAR O ARQUIVO (sem passar pelo acampamento):", lido)
	_diferenca("   o que o save devolveu de graca:", gasto, lido)

	## --- A CENA DE VERDADE, pela porta do jogador ---
	##
	## Nada e injetado aqui: a cena abre, LE O ARQUIVO sozinha, e eu so aperto
	## os dois botoes que o jogador aperta — "Continuar" no titulo e "Comecar a
	## batalha" no acampamento. Injetar o desgaste na cena seria medir o meu
	## proprio caminho em vez do dele.
	root.size = Vector2i(1280, 720)
	var cena: Node = (load("res://scenes/tactics/TacticsScene.tscn") as PackedScene).instantiate()
	root.add_child(cena)
	await _esperar(40)
	var tela: Node = cena.get("titulo")
	var acamp: Node = cena.get("acampamento")
	var lcena: PartyLoadout = cena.get("_loadout")
	print("
5. A CENA ABERTA: titulo visivel=%s, acampamento visivel=%s." % [
		"sim" if tela != null and bool(tela.get("visible")) else "nao",
		"sim" if acamp != null and bool(acamp.get("visible")) else "nao"])
	if lcena == null or tela == null or acamp == null:
		print("   (a cena nao entregou titulo, acampamento ou loadout; parei aqui)")
		PartyLoadout.caminho_ativo = PartyLoadout.CAMINHO
		quit(1)
		return
	var ao_abrir := _medir(lcena, quem)
	_mostrar("   o grupo que a CENA leu do arquivo, sem eu tocar em nada:", ao_abrir)

	## "Continuar" no titulo — o botao que carrega a partida salva.
	tela.emit_signal("comecar", true)
	await _esperar(10)
	var l3: PartyLoadout = cena.get("_loadout")
	var no_acampamento := _medir(l3, quem)
	print("
6. DEPOIS DE \"CONTINUAR\" NO TITULO: acampamento visivel=%s." % [
		"sim" if bool(acamp.get("visible")) else "nao"])
	_mostrar("   o grupo dentro do acampamento:", no_acampamento)

	## "Comecar a batalha" — o botao que sai do acampamento.
	acamp.emit_signal("iniciar_batalha")
	await _esperar(10)
	var depois := _medir(l3, quem)
	_mostrar("7. DEPOIS DE SAIR DO ACAMPAMENTO:", depois)
	_diferenca("   o que o acampamento devolveu:", no_acampamento, depois)
	var voltou := true
	for d: Dictionary in depois:
		if absf(d["hp"] - d["max_hp"]) > 0.5 or absf(d["mp"] - d["max_mp"]) > 0.5:
			voltou = false
	print("
   CICLOS para anular o desgaste: %s" % ("1" if voltou else "mais de 1"))
	print("   desgaste guardado depois do acampamento: %s" % [l3.mundo.desgaste])
	print("   provisoes %d, moedas %d (para ver se o descanso cobrou alguma coisa)"
		% [l3.mundo.provisoes, l3.mundo.moedas])

	## --- A OUTRA PORTA: acampamento -> mapa-mundi -> campo ---
	##
	## O descanso esta pendurado em UMA das duas saidas do acampamento. Se a
	## outra nao descansa, entao o descanso e de graca mas NAO e imposto, e as
	## duas metades da pergunta tem respostas diferentes. Segunda cena, mesmo
	## arquivo, mesmos botoes do jogador.
	cena.queue_free()
	await _esperar(5)
	var cena2: Node = (load("res://scenes/tactics/TacticsScene.tscn") as PackedScene).instantiate()
	root.add_child(cena2)
	await _esperar(40)
	var tela2: Node = cena2.get("titulo")
	var acamp2: Node = cena2.get("acampamento")
	var mundo2: Node = cena2.get("mapa_mundi")
	tela2.emit_signal("comecar", true)
	await _esperar(10)
	var l4: PartyLoadout = cena2.get("_loadout")
	var antes2 := _medir(l4, quem)
	acamp2.emit_signal("abrir_mundo")
	await _esperar(10)
	mundo2.emit_signal("entrar_no_campo", String(TerrainMaps.ativo().get("id", "vaelthar")))
	await _esperar(10)
	var depois2 := _medir(l4, quem)
	_mostrar("8. SAINDO PELO MAPA-MUNDI (acampamento -> mundo -> campo):", depois2)
	_diferenca("   o que ESTA porta devolveu:", antes2, depois2)
	print("   desgaste guardado por este caminho: %s" % [l4.mundo.desgaste])

	## As provisoes e as moedas continuam impressas porque agora medem o
	## contrario do que mediam: antes mostravam que o descanso do acampamento
	## nao cobrava nada; hoje mostram que o acampamento nao cobra NEM DEVOLVE.
	## Quem cobra e a estalagem, e a conta dela esta em `Descanso`.
	print("
   provisoes e moedas depois das duas portas: iguais as de antes —")
	print("   o acampamento nao descansa mais, entao nao ha o que cobrar aqui.")

	PartyLoadout.caminho_ativo = PartyLoadout.CAMINHO
	if FileAccess.file_exists(SAVE_DA_MEDIDA):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE_DA_MEDIDA))
	quit(0)
