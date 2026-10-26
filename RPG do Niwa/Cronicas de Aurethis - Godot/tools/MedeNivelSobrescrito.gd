extends SceneTree

## `l.nivel = N` RECONSTRÓI A FICHA, OU SÓ TROCA O RÓTULO?
##
##   godot --headless --path . --script res://tools/MedeNivelSobrescrito.gd
##
## Pergunta do Diretor, 25/10/2026. `tools/MedeDescidaReal.gd` chama
## `PartyLoadout.sugestao()` e na linha seguinte escreve `l.nivel = 13`. Se o
## campo for só etiqueta, a descida que esta casa reportou como "nível 13" rodou
## com fichas de nível 8 — e o "3 de 18" não é descida perigosa, é massacre.
##
## É a armadilha que o caderno já registra: ficha montada não é o `.tres`, e
## atributo que entra por fora engana a régua. A conferência é direta: o mesmo
## herói pelos dois caminhos, atributo por atributo.

const NIVEL := 13
const QUEM: Array[String] = ["Lucca", "Kobbin", "Juka", "Lu", "Reger"]
const CAMPOS: Array[String] = ["max_hp", "max_mp", "atk", "def", "mag", "res", "spd"]


func _initialize() -> void:
	var l := PartyLoadout.sugestao()
	print("== NIVEL SOBRESCRITO X NIVEL DE NASCENCA ==")
	print("sugestao nasce no nivel %d; sobrescrevendo para %d\n" % [l.nivel, NIVEL])
	l.nivel = NIVEL

	var divergentes: Array[String] = []
	print("%-9s %-8s %10s %10s" % ["heroi", "campo", "pela sugestao", "montado no 13"])
	for quem: String in QUEM:
		var pela_sugestao := l.unidade(quem)
		## O CAMINHO DE CONTROLE: o mesmo herói pedido direto no nível, com o
		## mesmo progresso que o loadout entrega — se o progresso fosse outro, a
		## diferença mediria o progresso e não o nível.
		var direto := UnitFactory.do_personagem(quem, NIVEL, l.progresso_de(quem))
		for campo: String in CAMPOS:
			if not (campo in pela_sugestao) or not (campo in direto):
				continue
			var a := float(pela_sugestao.get(campo))
			var b := float(direto.get(campo))
			if absf(a - b) > 0.01:
				divergentes.append("%s.%s %.0f x %.0f" % [quem, campo, a, b])
			print("%-9s %-8s %10.0f %10.0f%s" % [
				quem, campo, a, b, "   <-- DIFERE" if absf(a - b) > 0.01 else ""])

	print("")
	## O TESTE QUE PODIA DISCORDAR, e e ele que vale.
	##
	## A comparacao de cima e quase tautologica: `PartyLoadout.unidade()` passa
	## `nivel` para `do_personagem()` na hora da chamada (PartyLoadout.gd:420),
	## e o controle chama a mesma funcao com o mesmo nivel — "iguais" estava
	## garantido por construcao. O que prova que o campo e VIVO e exigir que a
	## ficha MUDE quando o nivel muda. Se nao mudar, e rotulo.
	print("")
	var mexeu := 0
	var parado: Array[String] = []
	for quem: String in QUEM:
		l.nivel = 8
		var baixo := l.unidade(quem)
		l.nivel = NIVEL
		var alto := l.unidade(quem)
		if absf(baixo.max_hp - alto.max_hp) > 0.01:
			mexeu += 1
		else:
			parado.append(quem)
		print("%-9s hp no 8: %.0f   hp no %d: %.0f" % [quem, baixo.max_hp,
			NIVEL, alto.max_hp])
	print("mudaram de ficha ao mudar o nivel: %d de %d%s" % [mexeu, QUEM.size(),
		"" if parado.is_empty() else " — PARADOS: %s" % [parado]])
	if divergentes.is_empty():
		print("IGUAIS em tudo: `l.nivel = N` RECONSTROI a ficha.")
		print("-> o '3 de 18' da descida esta de pe.")
	else:
		print("DIFEREM em %d campos: `l.nivel = N` e SO ROTULO." % divergentes.size())
		print("   %s" % [divergentes])
		print("-> a descida rodou com fichas da sugestao carregando etiqueta %d." % NIVEL)
	quit(0)
