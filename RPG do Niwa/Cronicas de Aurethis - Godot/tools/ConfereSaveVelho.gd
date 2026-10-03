extends SceneTree

## O SAVE DE ANTES DO DESGASTE ABRE, e abre CHEIO.
##
##   godot --path . --script res://tools/ConfereSaveVelho.gd -- --foto res://capturas/tres/6_save_velho.png
##
## O desgaste levou o save a versao 10 (02/10/2026). Esta conferencia escreve um
## save da versao 9 — o de ontem, sem a chave `desgaste` — e confere que ele
## abre, que a party esta la, e que os herois entram com vida e anima CHEIAS.
##
## Cheio e nao vazio, e e esta a parte que importa: quem salvou antes da regra
## jogou um jogo em que o recurso nao atravessava a porta da batalha. Abrir o
## save dele nao pode cobrar um desgaste que ele nunca sofreu, nem deixa-lo com
## os herois pela metade por causa de uma chave que nao existia. A migracao aqui
## nao converte nada — ela so NAO INVENTA.
##
## Escreve num arquivo descartavel: uma conferencia que grave no save de verdade
## apaga a party do jogador toda vez que roda.

const ARQUIVO := "user://save_velho_conferencia.json"

var _falhas: Array[String] = []


func _initialize() -> void:
	_rodar.call_deferred()


func _ok(cond: bool, texto: String) -> void:
	print(("  ok   " if cond else "  FALHA ") + texto)
	if not cond:
		_falhas.append(texto)


func _rodar() -> void:
	root.size = Vector2i(1280, 720)
	await process_frame

	## --- Escreve o save DE ONTEM ---
	## Parte de um loadout de verdade e rebaixa: versao 9 e o mundo SEM a chave
	## `desgaste`. Inventar o JSON a mao conferiria o meu palpite do que era um
	## save v9, e nao um save v9.
	var original := PartyLoadout.sugestao()
	original.mundo.provisoes = 7
	original.mundo.moedas = 123
	var mundo_velho := original.mundo.para_dicionario()
	mundo_velho.erase("desgaste")
	var dados := {
		"versao": 9, "ordem": original.ordem, "elenco": original.elenco,
		"nivel": original.nivel, "exp_total": original.exp_total,
		"redes": {}, "arsenal": original.arsenal, "armas": original.armas,
		"vestes": original.vestes, "esferas": original.esferas,
		"mundo": mundo_velho,
	}
	var f := FileAccess.open(ARQUIVO, FileAccess.WRITE)
	f.store_string(JSON.stringify(dados, "  "))
	f.close()
	print("  save v9 escrito em %s (sem a chave 'desgaste')" % ARQUIVO)

	## --- Abre ---
	var caminho_velho := PartyLoadout.caminho_ativo
	PartyLoadout.caminho_ativo = ARQUIVO
	var lido := PartyLoadout.carregar()
	PartyLoadout.caminho_ativo = caminho_velho

	_ok(not lido.ordem.is_empty(), "o save de ontem ABRE (party de %d)" % lido.ordem.size())
	_ok(lido.mundo.provisoes == 7 and lido.mundo.moedas == 123,
		"com o que ele guardava intacto (%d provisoes, %d aures)" % [
			lido.mundo.provisoes, lido.mundo.moedas])
	_ok(lido.mundo.desgaste.is_empty(),
		"e sem desgaste nenhum (quem nunca desgastou nao e punido pela migracao)")

	var gastos: Array[String] = []
	for nome: String in lido.ordem:
		var u := lido.unidade(nome)
		if u.hp < u.max_hp - 0.01 or u.mp < u.max_mp - 0.01:
			gastos.append("%s %.0f/%.0f %.0f/%.0f" % [nome, u.hp, u.max_hp, u.mp, u.max_mp])
	_ok(gastos.is_empty(), "e os herois entram CHEIOS%s" % (
		"" if gastos.is_empty() else ": " + ", ".join(gastos)))

	## --- A FOTO, com o acampamento aberto neste save ---
	## A foto e da PREPARACAO, e nao do acampamento. O acampamento mostra nome,
	## arma e classe — abrindo nele, a captura provaria que o save abre e nada
	## sobre o que esta conferencia existe para mostrar. A preparacao mostra a
	## FICHA de quem entra em campo, e e nela que da para ver com o olho que a
	## vida e a anima estao cheias.
	var foto := Snapshot.arg("--foto", "")
	if foto != "":
		var tela := BattlePrepScreen.new()
		root.add_child(tela)
		tela.abrir(lido)
		for i in 20:
			await process_frame
		Snapshot.capturar_agora(tela, foto)

	print("\n%s" % ("SAVE VELHO OK" if _falhas.is_empty()
		else "SAVE VELHO COM %d FALHA(S)" % _falhas.size()))
	for x in _falhas:
		print("  - " + x)
	quit(0 if _falhas.is_empty() else 1)
