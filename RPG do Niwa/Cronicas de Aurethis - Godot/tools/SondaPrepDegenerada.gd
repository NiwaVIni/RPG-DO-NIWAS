extends SceneTree

## A `BattlePrepScreen` cai com viewport degenerado, como o bau caia?
##
##   godot --headless --path . --script res://tools/SondaPrepDegenerada.gd
##   godot --headless --path . --script res://tools/SondaPrepDegenerada.gd -- --janela
##
## MEDIR em vez de consertar por analogia. A `BattlePrepScreen` tem o mesmo
## ingrediente que derrubou o bau: cinco rotulos que QUEBRAM linha
## (`TelaEstilo.rotulo` com `quebrar` no padrao, linhas 386, 389, 391, 397 e 399)
## dentro de `_conteudo`, que por sua vez mora num `ScrollContainer` com rolagem
## horizontal desligada. No bau, um rotulo desses numa coluna que encolheu
## quebrou cem letras em oitenta e uma linhas e estourou a fila de mensagens.
##
## Mesmo ingrediente nao e mesmo defeito. Se cair, conserta-se igual, com o teto
## saindo da largura medida. Se nao cair, escreve-se POR QUE nao cai e deixa-se a
## linha quieta — conserto por analogia que nao reprova desfeito e exatamente o
## que esta casa nao aceita.
##
## `--janela` roda com o tamanho do jogo, para comparar as duas pontas.

func _initialize() -> void:
	_rodar.call_deferred()


func _rodar() -> void:
	var com_janela := OS.get_cmdline_user_args().has("--janela")
	if com_janela:
		root.size = Vector2i(1280, 720)
		await process_frame
	print("### viewport: %s" % root.get_visible_rect().size)

	var l := PartyLoadout.sugestao()
	var prep := BattlePrepScreen.new()
	root.add_child(prep)
	prep.abrir(l)
	print("### abriu")
	for i in 20:
		await process_frame
	## Mexe na lista, que e o que redesenha `_conteudo` — no bau a queda so vinha
	## depois de a ficha ser remontada com conteudo de verdade.
	for passo in 4:
		prep._atualizar()
		await process_frame
	print("### redesenhou quatro vezes")
	for i in 20:
		await process_frame

	## A LARGURA e a conta que decide: foi ela que colapsou no bau (4 px) e fez a
	## descricao quebrar em dezenas de linhas.
	var largos: Array[String] = []
	for c: Node in prep._conteudo.get_children():
		if c is Label:
			var lb := c as Label
			if lb.autowrap_mode != TextServer.AUTOWRAP_OFF:
				largos.append("%.0fpx/%d linha(s)" % [lb.size.x, lb.get_line_count()])
	print("### rotulos que quebram em _conteudo: %d  %s" % [largos.size(), largos])
	print("### sobrevivi")
	quit(0)
