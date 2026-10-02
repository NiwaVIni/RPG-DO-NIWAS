extends SceneTree

## O MECANISMO da queda, isolado em doze linhas, e o remedio.
##
##   godot --headless --path . --script res://tools/ProvaDoAwaitPendurado.gd -- --jeito await
##   godot --headless --path . --script res://tools/ProvaDoAwaitPendurado.gd -- --jeito deferred
##
## Reproduz, sem a suite e sem nenhum arquivo de tela, o que a caçada achou:
## um no que entra na arvore, dispara uma funcao com `await get_tree().process_frame`
## SEM esperar por ela, e e `queue_free()` no mesmo quadro. No quadro seguinte a
## corrotina tenta continuar num objeto que ja foi embora.
##
## `--jeito await` deve CAIR. `--jeito deferred` faz a mesma coisa por
## `call_deferred`, que nao cria corrotina nenhuma — chamada adiada em objeto
## liberado o motor simplesmente descarta — e deve sair com zero.
##
## Existe para a recomendacao nao ser palpite: a diferenca entre os dois codigos
## de saida e a prova de que o remedio proposto e o remedio certo. Banco de prova
## proprio tambem porque os arquivos onde o padrao mora (`ArmoryScreen`,
## `BattlePrepScreen`, `CampScreen`) nao sao meus, e diagnostico nao edita.

class Cobaia:
	extends Control

	var _arvore: SceneTree = null

	func seguir_com_await() -> void:
		await _arvore.process_frame
		## Depois daqui o objeto pode nao existir mais. As guardas que o codigo
		## real tem olham os FILHOS (`is_instance_valid(_linhas[_i])`), e nao a
		## si mesmo — e quem foi liberado foi ele.
		size = Vector2(1, 1)

	func seguir_com_deferred() -> void:
		_aplicar.call_deferred()

	func _aplicar() -> void:
		size = Vector2(1, 1)


func _initialize() -> void:
	_rodar.call_deferred()


func _rodar() -> void:
	var jeito := Snapshot.arg("--jeito", "await")
	var c := Cobaia.new()
	c._arvore = self
	root.add_child(c)
	if jeito == "await":
		c.seguir_com_await()
	else:
		c.seguir_com_deferred()
	c.queue_free()
	print("### jeito=%s, o no foi liberado com a chamada em voo" % jeito)
	for i in 10:
		await process_frame
	print("### sobrevivi a dez quadros")
	quit(0)
