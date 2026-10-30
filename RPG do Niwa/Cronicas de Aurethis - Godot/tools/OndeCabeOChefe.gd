extends SceneTree

## ONDE CABE CADA CHEFE QUE NAO ESTA EM LUGAR NENHUM.
##
## Nao decide nada e nao coloca ninguem: lista, para cada chefe sem colocacao,
## as regioes cuja FAIXA contem o nivel dele, e separa isso do que a regua
## apenas PERMITE. A escolha e do cliente — cinco dos doze tem nome proprio, e
## nome proprio e historia, nao numero.
##
##   godot --headless --path . --script res://tools/OndeCabeOChefe.gd
##
## ## As duas listas, e a diferenca entre elas e o recado desta ferramenta
##
## "aceita" e o que `Escalonamento.cabe` permite, e ela e permissiva PARA CIMA
## com chefe e mini-chefe, de proposito: chefe pode bater acima da faixa da
## regiao. Por isso a Ysbra, de nivel 22, "cabe" no Porto das Velas, que e a
## praia inicial do jogo.
##
## "NA FAIXA" e o que a faixa da regiao CONTEM. E essa a lista que serve para
## escolher. Permissao nao e recomendacao, e ler a primeira como se fosse a
## segunda poria um chefe de nivel 22 na primeira hora de jogo.
##
## ## De onde sai "quem e chefe" e "quem esta solto"
##
## Das MESMAS fontes da cobranca que acusa os doze (`CenariosTests`):
## `Povoamento.orfas()` diz quem esta fora da lista derivada e
## `Bestiario.papel_de` diz quem e chefe. Reescrever qualquer uma das duas aqui
## daria uma segunda regra, que envelheceria sozinha e um dia concordaria com
## ela mesma enquanto discordasse do jogo.

func _init() -> void:
	var colocados: Dictionary = {}
	for lugar: String in Vilas.VILAS:
		for b: Variant in Vilas.bichos(lugar):
			var e := b as Dictionary
			for nome: Variant in e.get("grupo", [String(e.get("bicho", ""))]):
				colocados[String(nome)] = lugar

	var sem_lugar: Array[String] = []
	for id: String in Povoamento.orfas():
		var ed := Povoamento.dados(id)
		if ed == null:
			continue
		if Bestiario.papel_de(ed) in [Bestiario.CHEFE, Bestiario.MINI_CHEFE] \
				and not colocados.has(id):
			sem_lugar.append(id)
	sem_lugar.sort()

	print("\n=== %d chefes sem colocacao ===" % sem_lugar.size())
	for nome: String in sem_lugar:
		var ed := Povoamento.dados(nome)
		var aceita := 0
		var na_faixa: Array[String] = []
		for r: String in MundoMapa.REGIOES:
			if not Escalonamento.tem(r):
				continue
			if Escalonamento.cabe(ed, r):
				aceita += 1
			var faixa: Array = Escalonamento.faixa_dos_bichos(r)
			if faixa.size() < 2:
				continue
			if int(ed.level) >= int(faixa[0]) and int(ed.level) <= int(faixa[1]):
				na_faixa.append(r + _marca(r))
		print("\n%s  nivel %d" % [ed.enemy_name, int(ed.level)])
		print("   NA FAIXA: %s" % ("nenhuma regiao do jogo tem faixa que o contenha"
			if na_faixa.is_empty() else ", ".join(na_faixa)))
		print("   (a regua ACEITA %d regioes, e aceitar nao e recomendar)" % aceita)
	quit()


func _marca(r: String) -> String:
	if Vilas.e_masmorra(r):
		return " [masmorra]"
	var campos: Array = MundoMapa.REGIOES[r]["campos"]
	return " [%d campos]" % campos.size() if not campos.is_empty() else " [sem campo]"
