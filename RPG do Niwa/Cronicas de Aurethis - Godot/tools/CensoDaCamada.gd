extends SceneTree

## CENSO DA CAMADA DE CAMINHADA, pelo leitor do proprio jogo.
##
##   godot --headless --path . --script res://tools/CensoDaCamada.gd
##
## Existe porque o roteiro de Demo/JOGAR.bat afirma ao cliente o que cada mapa
## barra, e afirmacao sem medida e fe. Nao e cobranca: e censo, e por isso nao
## reprova nada - quem reprova colocacao fora da faixa e a suite.
##
## FICA NA ARVORE mesmo tendo nascido para uma pergunta so: instrumento que
## produziu numero PUBLICADO nao se joga fora, senao o numero publicado deixa
## de ter como ser conferido. Mesma razao de _censo_mat_mdf.gd.


func _init() -> void:
	for m: Dictionary in MundoMapa.MACROBIOMAS:
		var id := String(m["id"])
		var c := MascaraDoMundo.conta_das_classes(id)
		var total := 0
		for n in c:
			total += n
		var linha := "%-10s total=%5d  " % [id, total]
		for k in c.size():
			linha += "%s=%d " % [MascaraDoMundo.NOME_DA_CLASSE[k], c[k]]
		print(linha)
		print("   tem_estrada=%s" % str(MascaraDoMundo.tem_estrada(id)))
	quit()
