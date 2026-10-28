extends SceneTree

## O BONECO FICA AGARRADO? E QUANTO CUSTA UM QUADRO DE CAMINHADA?
##
##   godot --headless --path . --script res://tools/MedeCidadeAgarra.gd
##
## Queixa do cliente, 26/10/2026: *"ao tentar andar no mapa eu fico agarrado na
## cidade"*. Antes de consertar, o número — conserto antes do número é chute.
##
## ## Por que esta bancada não procura caminho
##
## A cobrança que existe (`_andar_pela_estrada`, em `tests/CenariosTests.gd`) faz
## BUSCA a cada quadro: ela acha o próximo passo que leva ao destino. O jogador
## não faz busca nenhuma — ele SEGURA UMA DIREÇÃO. É por isso que a suíte está
## verde com ele preso: banco que procura caminho não faz o que a cena faz.
##
## Aqui se segura cada uma das oito direções por um segundo, a 60 quadros, por
## `MundoScreen.andar()` — a função do jogador, não cópia da regra.
##
## ## E o custo, que é a outra metade
##
## `MascaraDoMundo.na_estrada()` chama `tem_estrada()` em TODA chamada, e
## `tem_estrada()` varre a camada. Ela SAI CEDO no primeiro terreno que acha, de
## modo que "24.435 células por chamada" é TETO e não custo — a diferença entre
## os dois é o que esta bancada mede. `_ate_onde_da()` chama `_caminhavel()` até
## três vezes por quadro, então o número que interessa é µs por `andar()`.

const QUADRO := 1.0 / 60.0
const SEGUNDOS := 60
const PARADO := 0.0005

const DIRECOES := {
	"N": Vector2(0, -1), "S": Vector2(0, 1), "L": Vector2(1, 0), "O": Vector2(-1, 0),
	"NE": Vector2(1, -1), "NO": Vector2(-1, -1), "SE": Vector2(1, 1), "SO": Vector2(-1, 1),
}


## `_rodar` deferido com `await process_frame`: em script de `SceneTree` o
## `_ready` da tela nao corre antes do primeiro quadro, e `MundoScreen.andar()`
## escreve na dica — `_dica` nulo derruba a bancada na primeira chamada. Padrao
## copiado de `tools/ConfereMundoAndado.gd`, que anda pela cena de verdade.
func _initialize() -> void:
	_rodar.call_deferred()


func _rodar() -> void:
	print("== O BONECO ANDA, SAINDO DE CIMA DE CADA REGIAO? ==")
	print("segura cada direcao por 1s a 60 quadros, por MundoScreen.andar()\n")
	print("%-26s %-10s %-9s %5s  %s" % [
		"regiao", "bioma", "a celula", "anda", "direcoes que NAO andam"])

	var tela := MundoScreen.new()
	get_root().add_child(tela)
	await process_frame
	var presas: Array[String] = []
	var chamadas := 0
	var inicio := Time.get_ticks_usec()

	for regiao: String in MundoMapa.REGIOES:
		var bioma := MundoMapa.bioma_de(regiao)
		var p := ProgressoMundo.inicial()
		p.regiao = regiao
		tela.livre = true
		tela.abrir(p)
		var onde: Vector2 = MundoMapa.REGIOES[regiao]["pos"]

		## O QUE A CAMADA DIZ DA CASA DA CIDADE. Se ela nao e estrada, ou e
		## celula fechada, o conserto e um; se e estrada e ele ainda nao anda, e
		## estreiteza da fita e o conserto e outro.
		var fechada := not MascaraDoMundo.caminhavel(bioma, onde)
		var na_fita := MascaraDoMundo.na_estrada(bioma, onde)
		var celula := "FECHADA" if fechada else ("estrada" if na_fita else "terreno")

		var travadas: Array[String] = []
		for nome: String in DIRECOES:
			tela.heroi = onde
			for _q in range(SEGUNDOS):
				tela.andar(DIRECOES[nome], QUADRO)
				chamadas += 1
			if (tela.heroi - onde).length() < PARADO:
				travadas.append(nome)
		if travadas.size() == DIRECOES.size():
			presas.append(regiao)
		print("%-26s %-10s %-9s %d/8  %s" % [regiao, bioma, celula,
			DIRECOES.size() - travadas.size(),
			travadas if not travadas.is_empty() else "nenhuma"])

	var gasto := Time.get_ticks_usec() - inicio
	print("\nREGIOES PRESAS (nenhuma das 8 direcoes anda): %d de %d%s" % [
		presas.size(), (MundoMapa.REGIOES as Dictionary).size(),
		"" if presas.is_empty() else " -> %s" % [presas]])
	print("CUSTO: %d chamadas de andar() em %.2f s = %.1f us por chamada" % [
		chamadas, gasto / 1000000.0, float(gasto) / maxf(1.0, float(chamadas))])
	print("  (um quadro de 60 fps tem 16.667 us; isto NAO inclui desenhar a pintura)")
	quit(0)
