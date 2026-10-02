extends SceneTree

## A `ArmoryScreen` sozinha: ela derruba o motor, ou nao?
##
##   godot --headless --path . --script res://tools/ProvaDaArmoryScreen.gd
##   godot --headless --path . --script res://tools/ProvaDaArmoryScreen.gd -- --sem-liberar
##   godot --headless --path . --script res://tools/ProvaDaArmoryScreen.gd -- --sem-atualizar
##
## A caçada isolou `_teste_tres_lugares_do_corpo` como o unico teste que, sozinho
## e dentro da arvore, faz o processo cair. Aquele teste faz muita coisa; a unica
## tela que ele monta e esta. Isto repete so o pedaco da tela, para separar
## "a queda e da ArmoryScreen" de "a queda e de outra coisa daquele teste".
##
## As tres pernas respondem perguntas diferentes:
##   (padrao)         monta, mexe e libera — e o que o teste faz;
##   --sem-liberar    monta e mexe, e NAO libera: se parar de cair, o que mata e
##                    a liberacao com a chamada em voo;
##   --sem-atualizar  monta e libera sem mexer: se parar de cair, o que mata e o
##                    `_atualizar`, que e quem dispara `_seguir_selecao`.
##
## Um banco de prova meu, sem editar `ArmoryScreen.gd`, que nao e meu arquivo.

func _initialize() -> void:
	_rodar.call_deferred()


func _rodar() -> void:
	var args := OS.get_cmdline_user_args()
	## `--sob-pai` poe a tela sob um no intermediario, como o teste faz
	## (`add_child(tela)` no proprio no da suite), em vez de pendurar na raiz.
	## Pai que tambem vai embora e outra situacao de desligamento.
	var pai: Node = root
	if args.has("--sob-pai"):
		pai = Node.new()
		root.add_child(pai)
	var tela := ArmoryScreen.new()
	pai.add_child(tela)
	var l := PartyLoadout.sugestao()
	tela.abrir(l, "Lu")
	if not args.has("--sem-atualizar"):
		tela._trocar_lugar(1)
		tela._atualizar()
	if not args.has("--sem-liberar"):
		tela.queue_free()
	print("### montou%s%s" % [
		"" if not args.has("--sem-atualizar") else " (sem atualizar)",
		"" if not args.has("--sem-liberar") else " (sem liberar)"])
	for i in 10:
		await process_frame
	print("### sobrevivi a dez quadros")
	quit(0)
