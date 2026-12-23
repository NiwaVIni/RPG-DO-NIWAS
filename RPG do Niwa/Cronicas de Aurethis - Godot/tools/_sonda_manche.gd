extends SceneTree

## SONDA: evento sintetico de manche move o estado interno do motor?
##
## Existe porque NAO HA CONTROLE NESTA MAQUINA e a verificacao inteira do manche
## depende da resposta. Se `Input.parse_input_event` com um `InputEventJoypadMotion`
## fizer `Input.get_joy_axis` passar a devolver o valor, entao a zona morta, a
## histerese e a borda sao todas conferiveis sem hardware. Se nao fizer, nenhuma
## cobranca que eu escrever sobre `manche_aceso` mede coisa alguma — ela passaria
## verde sobre um eixo eternamente em zero, que e o pior resultado possivel:
## cobranca que nao pode reprovar.
##
## Isto e sonda, nao cobranca: roda a mao, imprime, e nao entra na marca.


func _init() -> void:
	## O motor precisa de um quadro para assentar o estado de entrada.
	await process_frame
	await process_frame

	print("\n[sonda do manche: evento sintetico move o eixo?]")
	print("  eixo em repouso: %.3f" % Input.get_joy_axis(0, JOY_AXIS_LEFT_X))

	var m := InputEventJoypadMotion.new()
	m.device = 0
	m.axis = JOY_AXIS_LEFT_X
	m.axis_value = 0.8
	Input.parse_input_event(m)
	await process_frame

	var lido := Input.get_joy_axis(0, JOY_AXIS_LEFT_X)
	print("  depois de injetar 0,8: %.3f" % lido)
	print("  SERVE PARA CONFERIR: %s" % ("sim" if lido > 0.5 else "NAO"))

	## E a pergunta seguinte, que e a que interessa de verdade: o tradutor ve?
	var saida := Controles.traduzir(m)
	var virou := saida is InputEventKey and (saida as InputEventKey).keycode == KEY_RIGHT
	print("  traduzir devolveu a tecla canonica de 'direita': %s" % ("sim" if virou else "nao"))
	print("  manche_aceso('direita'): %s" % Controles.manche_aceso("direita"))
	print("  segurado('direita'): %s" % Controles.segurado("direita"))

	quit()
