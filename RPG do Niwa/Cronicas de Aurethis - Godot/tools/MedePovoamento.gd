extends SceneTree

## QUEM PODE APARECER EM CADA REGIÃO, e o que sobra de fora.
##
##   godot --headless --path . --script res://tools/MedePovoamento.gd
##
## Pergunta tudo a `Povoamento`, que é a classe que o jogo usa — nada é
## recontado aqui. Régua que refaz a conta por fora concorda consigo mesma e
## discorda do jogo.
##
## Imprime três blocos:
##
##   1. por REGIÃO: trecho, faixa, de onde sai a lista e quantas fichas;
##   2. as ÓRFÃS, separadas por motivo — chefe (é regra) e faixa sem lugar;
##   3. as cinco MASMORRAS contra a faixa que elas mesmas declaram.


func _initialize() -> void:
	var regioes := Povoamento.regioes()
	print("== POVOAMENTO POR REGIÃO ==")
	print("%d regiões declaram faixa; o bestiário tem %d fichas.\n"
		% [regioes.size(), Povoamento.fichas().size()])
	var vazias: Array[String] = []
	for r: String in regioes:
		var lista := Povoamento.lista_de(r)
		var f := Escalonamento.faixa_dos_bichos(r)
		if lista.is_empty():
			vazias.append(r)
		print("%-22s trecho %d  faixa %2d-%2d  %-8s %2d fichas" % [
			r, Escalonamento.trecho_de(r), int(f[0]), int(f[1]),
			"a mao" if Povoamento.tem_mao(r) else "derivada", lista.size()])
	if not vazias.is_empty():
		print("\n   REGIÕES SEM NINGUÉM: %s" % [vazias])

	## --- As órfãs, separadas por motivo ---
	var chefes: Array[String] = []
	var sem_lugar: Array[String] = []
	for id: String in Povoamento.orfas():
		var ed := Povoamento.dados(id)
		if ed == null:
			continue
		if Bestiario.papel_de(ed) in [Bestiario.CHEFE, Bestiario.MINI_CHEFE]:
			chefes.append("%s (nv %d)" % [id, ed.level])
		else:
			sem_lugar.append("%s (nv %d)" % [id, ed.level])
	print("\n== FICHAS QUE NÃO ENTRAM EM LISTA NENHUMA ==")
	print("   chefe ou mini-chefe, por REGRA (colocam-se à mão): %d" % chefes.size())
	print("   nível fora de toda faixa, e isto é DEFEITO: %d" % sem_lugar.size())
	for s: String in sem_lugar:
		print("      %s" % s)

	## --- As cinco masmorras contra a própria faixa ---
	print("\n== MASMORRAS: A MÃO CONTRA A FAIXA QUE ELAS DECLARAM ==")
	for r: String in regioes:
		if not Povoamento.tem_mao(r):
			continue
		var lista := Povoamento.lista_de(r)
		var fora := Povoamento.fora_da_faixa(r)
		var f := Escalonamento.faixa_dos_bichos(r)
		print("%-22s faixa %2d-%2d  colocadas %2d  dentro %2d  FORA %d" % [
			r, int(f[0]), int(f[1]), lista.size(), lista.size() - fora.size(), fora.size()])
		## O CRU ao lado: a isenção de chefe faz "0 fora" esconder um nível 5
		## no último lugar do jogo. Dois números, e eles respondem perguntas
		## diferentes — um sobre a regra, outro sobre o conteúdo.
		var cru := Povoamento.fora_da_faixa_cru(r)
		if not cru.is_empty():
			print("      sem a isenção de chefe, ficam FORA %d:" % cru.size())
			for c2: Array in cru:
				var ed2 := Povoamento.dados(String(c2[0]))
				var papel2 := Bestiario.papel_de(ed2) if ed2 != null else "?"
				print("         %-24s nv %2d   [%s]" % [c2[0], int(c2[1]), papel2])
		for c: Array in fora:
			var ed := Povoamento.dados(String(c[0]))
			var papel := Bestiario.papel_de(ed) if ed != null else "?"
			var dist: int = int(c[2]) - int(c[1]) if int(c[1]) < int(c[2]) else int(c[1]) - int(c[3])
			print("      %-24s nv %2d, %d fora da faixa   [%s]" % [c[0], int(c[1]), dist, papel])
	quit(0)
