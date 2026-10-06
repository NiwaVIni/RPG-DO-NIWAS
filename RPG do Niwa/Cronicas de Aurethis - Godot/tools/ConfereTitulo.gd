extends SceneTree

## O JOGO ABRE NO TÍTULO, e do título se entra.
##
##   godot --path . --script res://tools/ConfereTitulo.gd -- --foto res://capturas/tres/7_titulo.png
##
## Monta a `TacticsScene` SEM bandeira nenhuma — que e exatamente como o
## executavel abre — e cobra as tres coisas que o jogador vive nos primeiros
## cinco segundos de jogo:
##
##   abre      a primeira tela e o TITULO, e nao o acampamento nem a batalha;
##   escolhe   "Continuar" so aparece quando ha save, e e a opcao ja escolhida;
##   entra     Enter leva ao acampamento, com o titulo saindo de cena.
##
## ## Por que `--foto` e nao `--snap`
##
## `--snap` liga `Snapshot.pedido()`, que liga `_modo_conferencia()`, que faz a
## cena PULAR o titulo e ir direto para o combate. Fotografar com `--snap` seria
## fotografar o caminho que o jogador nao percorre — e o log sairia com um "SNAP
## OK" parecendo a foto certa. E a mesma armadilha que me pegou na tela de
## vitoria em 30/09: a bandeira de captura mudava o que estava sendo capturado.
##
## O Enter e um EVENTO DE ENTRADA de verdade, e nao uma chamada de `_confirmar()`.
## Chamar a funcao provaria que ela existe, que nunca foi a duvida; a duvida e a
## tecla CHEGAR nela.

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


func _apertar(codigo: int) -> void:
	var t := InputEventKey.new()
	t.keycode = codigo
	t.physical_keycode = codigo
	t.pressed = true
	Input.parse_input_event(t)
	await process_frame
	var s := InputEventKey.new()
	s.keycode = codigo
	s.physical_keycode = codigo
	s.pressed = false
	Input.parse_input_event(s)
	await process_frame


func _rodar() -> void:
	create_timer(120.0).timeout.connect(func() -> void:
		_falhas.append("o tempo acabou antes do fim")
		_sair())
	root.size = Vector2i(1280, 720)
	## `--com-save` escreve uma partida DESCARTAVEL e aponta o save ativo para
	## ela, antes de a cena nascer.
	##
	## Sem isto a conferencia so exercita a maquina SEM save — e "Continuar" e
	## justamente o ramo que o jogador vive todo dia depois da primeira sessao.
	## A cobranca comparava com o disco e passava de graca: disco vazio, opcao
	## ausente, verde. Passar comparando duas ausencias nao e cobrar nada.
	##
	## Arquivo descartavel e nao o save de verdade: uma conferencia que grave no
	## save do jogador apaga a partida dele toda vez que roda.
	var caminho_velho := PartyLoadout.caminho_ativo
	if OS.get_cmdline_user_args().has("--com-save"):
		PartyLoadout.caminho_ativo = "user://titulo_conferencia.json"
		PartyLoadout.sugestao().salvar()
	var cena: Node = (load("res://scenes/tactics/TacticsScene.tscn") as PackedScene).instantiate()
	root.add_child(cena)
	await _esperar(60)

	var tela: TelaDeTitulo = cena.get("titulo")
	_ok(tela != null and tela.aberto(), "a primeira tela do jogo e o TITULO")
	if tela == null or not tela.aberto():
		_sair()
		return
	var acamp: CampScreen = cena.get("acampamento")
	_ok(acamp == null or not acamp.visible,
		"e o acampamento ainda NAO esta na tela")

	## As opcoes: "Continuar" so com save. O proprio jogo decide isso olhando o
	## disco, entao a cobranca compara com o disco e nao com um palpite.
	var tem_save := FileAccess.file_exists(PartyLoadout.caminho_ativo)
	var opcoes: Array = tela.get("_opcoes")
	print("  save no disco: %s · opcoes: %s" % [tem_save, opcoes])
	_ok(opcoes.has("continuar") == tem_save,
		"\"Continuar\" aparece exatamente quando ha partida salva")
	_ok(opcoes.has("novo") and opcoes.has("sair"),
		"e \"Novo jogo\" e \"Sair\" estao sempre la")
	if tem_save:
		_ok(int(tela.get("_i")) == opcoes.find("continuar"),
			"com save, continuar e a opcao JA escolhida")

	var foto := Snapshot.arg("--foto", "")
	if foto != "":
		Snapshot.capturar_agora(cena, foto)

	## --- ENTRAR ---
	## Desce ate "Novo jogo" e confirma: e o caminho de quem abre o jogo pela
	## primeira vez, e nao depende de haver save.
	while int(tela.get("_i")) != opcoes.find("novo"):
		await _apertar(KEY_DOWN)
	await _apertar(KEY_ENTER)
	await _esperar(30)
	_ok(not tela.aberto(), "escolher tira o titulo de cena")
	acamp = cena.get("acampamento")
	_ok(acamp != null and acamp.visible, "e o acampamento abre")
	PartyLoadout.caminho_ativo = caminho_velho
	_sair()


func _sair() -> void:
	print("\n%s" % ("TITULO OK" if _falhas.is_empty()
		else "TITULO COM %d FALHA(S)" % _falhas.size()))
	for f in _falhas:
		print("  - " + f)
	quit(0 if _falhas.is_empty() else 1)
