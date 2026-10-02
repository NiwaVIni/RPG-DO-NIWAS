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
