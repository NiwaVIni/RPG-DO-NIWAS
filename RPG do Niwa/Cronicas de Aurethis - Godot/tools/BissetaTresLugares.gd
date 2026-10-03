extends SceneTree

## O `_teste_tres_lugares_do_corpo` REPLICADO em passos, para achar a linha que
## derruba o motor.
##
##   godot --headless --path . --script res://tools/BissetaTresLugares.gd -- --passos 17
##
## `--passos N` executa os N primeiros passos e para. Rodando N de 1 ate o fim,
## o primeiro N que sair com 139 e a linha culpada.
##
## Por que replicar em vez de bissecar o arquivo: `tests/TacticsTests.gd` e o
## instrumento de medicao de todas as sessoes, e nao e meu. Uma copia dos passos
## aqui responde a mesma pergunta sem mexer nele.
##
## A replica segue o teste linha a linha de proposito, INCLUSIVE no que parece
## irrelevante — a troca de `PartyLoadout.caminho_ativo`, o `tela._i` posto a mao
## antes do `_atualizar`. Foi justamente um desses detalhes que meu primeiro
## banco de prova deixou de fora: ali eu chamei `_atualizar()` sem escolher a
## linha do gibao, e a tela nao caiu. Replica que "limpa" o teste nao mede o
## teste.

var _hospedeiro: Node = null
var _l: PartyLoadout = null
var _tela: ArmoryScreen = null


func _initialize() -> void:
	_rodar.call_deferred()


## `--pular 4,5,6` tira passos do meio sem mexer na ordem dos outros. E com isto
## que se descobre QUAIS passos anteriores o culpado precisa para cair: o passo
## 13 sozinho nao derruba nada, e so derruba depois de algum dos de cima.
var _pular: Array[String] = []


func _passo(n: int, ate: int, texto: String) -> bool:
	if n > ate or _pular.has(str(n)):
		return false
	print("### passo %d: %s" % [n, texto])
	return true


func _rodar() -> void:
	var ate := int(Snapshot.arg("--passos", "99"))
	var crus := Snapshot.arg("--pular", "")
	if crus != "":
		_pular.assign(Array(crus.split(",", false)))
	## O hospedeiro faz o papel do no da suite: no teste a tela entra com
	## `add_child(tela)` NELE, e nao na raiz.
	_hospedeiro = Node.new()
	root.add_child(_hospedeiro)

	## `--so-oferecidos` corta a tela fora: equipa a armadura e pergunta a LISTA
	## direto ao loadout. Se cair assim, o assunto e dado e nao interface — e
	## isso muda de quem e o defeito.
	if OS.get_cmdline_user_args().has("--so-oferecidos"):
		var li := PartyLoadout.sugestao()
		li.equipar("Lu", "gibao_de_couro")
		var of := li.oferecidos("Lu", Armory.ARMADURA)
		print("### oferecidos sem tela: %d itens" % of.size())
		for i in 10:
			await process_frame
		print("### sobrevivi a dez quadros")
		quit(0)
		return

	## `--sonda` desce um nivel: monta A UNIDADE vestida e pede o SPRITE dela,
	## que e o que a ficha faz no `_boneco`. Separa "a tela cai" de "quem cai e
	## o desenho da unidade vestida".
	if OS.get_cmdline_user_args().has("--sonda"):
		var lp := PartyLoadout.sugestao()
		lp.equipar("Lu", "gibao_de_couro")
		print("### A: unidade vestida")
		var u := lp.unidade("Lu", "-", ["gibao_de_couro"])
		print("###    ok, %s def=%.0f" % [u.unit_name, u.def])
		print("### B: sprite da unidade vestida")
		var tex := SpriteFactory.sprite(u, "parado", SpriteFactory.FRENTE)
		print("###    ok, textura %s" % ("nula" if tex == null else str(tex.get_size())))
		print("### C: retrato da unidade vestida")
		var ret := TelaEstilo.retrato(u, 52.0)
		print("###    ok, %s" % ("nulo" if ret == null else "montado"))
		for i in 10:
			await process_frame
		print("### sobrevivi a dez quadros")
		quit(0)
		return

	## `--dentro <etapa>` abre a tela, troca o lugar A MAO e chama UMA etapa do
	## `_trocar_lugar` por vez: `itens`, `ajustar`, `ficha`, `lista`, `seguir`.
	## E a bisseccao dentro da funcao, ja que ela chama quatro coisas em fila.
	## `--pela-tela` e a pergunta que decide a GRAVIDADE: o jogador faz isto com
	## o dedo, no bau do acampamento. Loadout limpo (a sugestao nao veste
	## armadura), abre a tela, troca para a ARMADURA, anda ate uma peca e aperta
	## Enter — `_equipar()`, que e o que a tecla chama. Se cair aqui, o jogo
	## trava no bau em dois toques e a alpha 0.1 esta na mao de amigos.
	if OS.get_cmdline_user_args().has("--pela-tela"):
		## `--janela` da ao viewport o tamanho que o jogo tem de verdade. Sem
		## isto o viewport fica no tamanho degenerado do headless, e um rotulo
		## que quebra linha dentro de uma coluna de largura quase zero explode em
		## dezenas de linhas. Medir sem janela pode estar medindo o headless, e
		## nao o jogo — e disso depende se o jogador corre risco ou nao.
		if OS.get_cmdline_user_args().has("--janela"):
			root.size = Vector2i(1280, 720)
			await process_frame
		var lj := PartyLoadout.sugestao()
		print("### armadura antes: '%s'" % lj.equipado("Lu", Armory.ARMADURA))
		var tj := ArmoryScreen.new()
		_hospedeiro.add_child(tj)
		## `--sem-rolagem` anula `_rolagem`, e com isso o `_seguir_selecao` sai
		## no primeiro `if` e nunca chega no `await`. Se a queda sumir assim, o
		## motor do estouro e ele.
		if OS.get_cmdline_user_args().has("--sem-rolagem"):
			tj._rolagem = null
		## `--sem-size-changed` desliga `get_viewport().size_changed -> _ajustar`
		## (ArmoryScreen.gd:53). `_ajustar` mexe em tamanho de fonte, que muda o
		## tamanho minimo dos controles; se isso realimentar o `size_changed`, o
		## laco enche a fila de mensagens — e "Message queue out of memory" foi
		## exatamente o que o log mostrou antes da queda.
		if OS.get_cmdline_user_args().has("--sem-size-changed"):
			tj.get_viewport().size_changed.disconnect(tj._ajustar)
		## `--sem-quebra` desliga a quebra de linha do rotulo de DESCRICAO, que e
		## o unico da tela que quebra (`TelaEstilo.rotulo` com `quebrar` padrao
		## true; os da lista usam `rotulo_linha`, que nao quebra). Rotulo que
		## quebra tem altura minima dependente da largura, e largura dependente
		## do container — e dentro de um `ScrollContainer` isso e a receita
		## classica de leiaute que nunca assenta.
		if OS.get_cmdline_user_args().has("--sem-quebra"):
			tj._detalhe.autowrap_mode = TextServer.AUTOWRAP_OFF
		## Candidatos a conserto que MANTEM a quebra (o texto continua legivel) e
		## so tiram a realimentacao de altura.
		if OS.get_cmdline_user_args().has("--fix-altura"):
			(tj._detalhe.get_parent() as Control).custom_minimum_size.y = 56.0
		if OS.get_cmdline_user_args().has("--fix-fixa"):
			tj._detalhe.custom_minimum_size.y = 46.0
			tj._detalhe.size_flags_vertical = Control.SIZE_FILL
		if OS.get_cmdline_user_args().has("--fix-linhas"):
			tj._detalhe.max_lines_visible = int(Snapshot.arg("--linhas", "3"))
			tj._detalhe.custom_minimum_size.y = float(Snapshot.arg("--alturamin", "46"))
		tj.abrir(lj, "Lu")
		tj._trocar_lugar(1)
		print("### no lugar ARMADURA, %d itens" % tj._itens.size())
		for i in 10:
			await process_frame
		## Anda ate a primeira peca de verdade (a linha 0 e "Nada").
		while tj._i < tj._itens.size() - 1 and String(tj._itens[tj._i].get("id", "")) == "":
			tj._mover(1)
		print("### cursor em '%s'; apertando Enter" % String(tj._itens[tj._i].get("nome", "")))
		tj._equipar()
		print("### equipou; armadura agora: '%s'" % lj.equipado("Lu", Armory.ARMADURA))
		for i in 20:
			await process_frame
		## Quantas linhas a descricao MAIS LONGA do catalogo ocupa de verdade
		## nesta largura. E o que diz se um limite de linhas corta texto ou nao —
		## escolher o numero de cabeça seria consertar a queda escondendo o texto,
		## que e a armadilha que o Diretor avisou.
		var maior := ""
		for idq: String in Armory.ids_do_slot(Armory.ARMADURA) + Armory.ids_do_slot(Armory.ARMA):
			var d := Armory.descricao(idq)
			if d.length() > maior.length():
				maior = d
		tj._detalhe.text = maior
		await process_frame
		await process_frame
		print("### descricao mais longa (%d letras) ocupa %d linha(s); largura %.0f" % [
			maior.length(), tj._detalhe.get_line_count(), tj._detalhe.size.x])
		## A FOTO, com a armadura ja equipada e o cursor nela. Processo saindo
		## com zero nao prova que a lista desenhou: daria zero tambem se o
		## conserto tivesse apagado a lista. Isto e para o olho conferir.
		##
		## Antes dela, a descricao volta a ser a da peca sob o cursor — a medicao
		## acima trocou o texto pelo mais longo do catalogo, e fotografar aquilo
		## mostraria uma tela que o jogo nunca monta.
		## `--medir-altura` diz QUEM nao cabe em 720. O rodape de comandos sai
		## cortado pela borda de baixo, e a conta tem de apontar o culpado em vez
		## de eu encolher o primeiro candidato que me ocorrer.
		if OS.get_cmdline_user_args().has("--medir-altura"):
			tj._atualizar()
			await process_frame
			await process_frame
			var alvos := {
				"_coluna": tj._coluna, "_ficha": tj._ficha,
				"_rolagem": tj._rolagem, "_detalhe": tj._detalhe, "_dica": tj._dica,
			}
			print("### viewport: %s" % tj.get_viewport().get_visible_rect().size)
			for k: String in alvos:
				var c: Control = alvos[k]
				if c == null:
					continue
				print("###   %-10s y=%.0f  alt=%.0f  (fim em %.0f)  minimo=%.0f" % [
					k, c.global_position.y, c.size.y,
					c.global_position.y + c.size.y, c.get_combined_minimum_size().y])
			## O boneco e o suspeito natural: ele reserva altura FIXA.
			for c: Node in tj._ficha.get_children():
				print("###   filho da ficha: %s alt=%.0f minimo=%.0f" % [
					c.get_class(), (c as Control).size.y,
					(c as Control).get_combined_minimum_size().y])

		var foto := Snapshot.arg("--foto", "")
		if foto != "":
			tj._atualizar()
			await process_frame
			await process_frame
			print("### linhas na lista: %d  |  itens: %d" % [
				tj._linhas.size(), tj._itens.size()])
			Snapshot.capturar_agora(tj, foto)
		print("### sobrevivi a vinte quadros")
		quit(0)
		return

	var dentro := Snapshot.arg("--dentro", "")
	if dentro != "":
		var lx := PartyLoadout.sugestao()
		lx.equipar("Lu", "gibao_de_couro")
		var tx := ArmoryScreen.new()
		_hospedeiro.add_child(tx)
		tx.abrir(lx, "Lu")
		print("### abriu na arma; agora so a etapa '%s' do lugar ARMADURA" % dentro)
		tx._lugar = Armory.ARMADURA
		if dentro in ["itens", "ajustar", "ficha", "lista", "seguir"]:
			tx._itens = lx.oferecidos("Lu", Armory.ARMADURA)
			tx._i = 0
			for k in range(tx._itens.size()):
				if bool(tx._itens[k].get("equipada", false)):
					tx._i = k
					break
			print("###   itens=%d  _i=%d" % [tx._itens.size(), tx._i])
		if dentro in ["ajustar", "ficha", "lista", "seguir"]:
			tx._ajustar()
			print("###   ajustar ok")
		if dentro in ["ficha", "lista", "seguir"]:
			tx._montar_ficha()
			print("###   ficha ok")
		if dentro in ["lista", "seguir"]:
			tx._montar_lista()
			print("###   lista ok")
		for i in 10:
			await process_frame
		print("### sobrevivi a dez quadros")
		quit(0)
		return

	if _passo(1, ate, "ler Armory.SLOTS"):
		var _a := Armory.SLOTS.size()
	if _passo(2, ate, "percorrer Armory.VESTES (pontos x orcamento)"):
		for id: String in Armory.VESTES:
			var _b := Armory.pontos(id) - Armory.orcamento(id)
	if _passo(3, ate, "PartyLoadout.sugestao() e unidade(Lu)"):
		_l = PartyLoadout.sugestao()
		var _nu := _l.unidade("Lu")
		var _no_bau := _l.estoque("gibao_de_couro")
	if _passo(4, ate, "equipar o gibao"):
		_l.equipar("Lu", "gibao_de_couro")
	if _passo(5, ate, "montar a unidade vestida"):
		var _v := _l.unidade("Lu")
	if _passo(6, ate, "equipar o anel"):
		_l.equipar("Lu", "anel_de_cobre")
	if _passo(7, ate, "trocar para a tunica"):
		_l.equipar("Lu", "tunica_de_linho")
	if _passo(8, ate, "tentar a cota que nao esta no bau"):
		_l.equipar("Lu", "cota_de_malha")
	if _passo(9, ate, "salvar e recarregar trocando caminho_ativo"):
		var velho := PartyLoadout.caminho_ativo
		PartyLoadout.caminho_ativo = "user://teste_vestes_bisseta.json"
		_l.salvar()
		var _lido := PartyLoadout.carregar()
		PartyLoadout.caminho_ativo = velho
	if _passo(10, ate, "desequipar o acessorio"):
		_l.desequipar("Lu", Armory.ACESSORIO)
	if _passo(11, ate, "ArmoryScreen.new() e add_child no hospedeiro"):
		_tela = ArmoryScreen.new()
		_hospedeiro.add_child(_tela)
	if _passo(12, ate, "tela.abrir(l, Lu)"):
		_tela.abrir(_l, "Lu")
	if _passo(13, ate, "tela._trocar_lugar(1)"):
		_tela._trocar_lugar(1)
	if _passo(14, ate, "escolher a linha do gibao (tela._i)"):
		for k in range(_tela._itens.size()):
			if String(_tela._itens[k].get("id", "")) == "gibao_de_couro":
				_tela._i = k
	if _passo(15, ate, "tela._atualizar()"):
		_tela._atualizar()
	if _passo(16, ate, "ler os rotulos com a seta"):
		var setas := 0
		for c: Node in _tela._ficha.find_children("*", "Label", true, false):
			if (c as Label).text.contains("→"):
				setas += 1
		print("###   setas: %d" % setas)
	if _passo(17, ate, "tela.queue_free()"):
		_tela.queue_free()

	print("### rodou ate o passo %d" % ate)
	for i in 10:
		await process_frame
	print("### sobrevivi a dez quadros")
	quit(0)
