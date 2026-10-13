extends SceneTree

## QUANTOS GRUPOS SAEM REPETIDOS, se o sorteio por regiao tirar com reposicao.
##
##   godot --headless --path . --script res://tools/MedeRepeticaoNoSorteio.gd
##
## Pedido do cliente em 11/10/2026, depois de eu levantar a ressalva: sortear
## cinco bichos com `pick_random()` cinco vezes pode devolver cinco iguais, e
## cinco iguais lem como o quinteto fixo de antes — que e exatamente a queixa
## que a fonte por regiao existe para resolver.
##
## A lista de cada regiao vem de `Povoamento`, que e a do jogo. O tamanho do
## grupo e CINCO porque e o tamanho do encontro padrao (`ENCONTRO_DE_VAELTHAR`
## tem cinco fichas); se a cena passar a sortear outro numero, esta medida
## muda junto e e preciso rodar de novo.
##
## ## PRE-REGISTRO, escrito antes de rodar
##
## Pela conta de aniversario, a chance de os cinco sairem TODOS DIFERENTES e
## n!/(n-5)!/n^5, entao eu espero "pelo menos um repetido" em torno de:
##
##   lista de  6 fichas (trecho VI)  ->  91%
##   lista de  8 fichas (trecho IV)  ->  80%
##   lista de 10 fichas (trecho V)   ->  70%
##   lista de 13 fichas (trecho III) ->  58%
##   lista de 19-20 (trechos 0 e I)  ->  42-44%
##
## Para "tres ou mais iguais" eu nao tenho conta de cabeca e chuto 3% a 5% na
## lista de 6. Para "cinco iguais" espero algo em torno de 1 em 1300 na lista
## de 6 (1/6^4), ou seja raro mas visivel numa sessao longa.

const SORTEIOS := 20000
const NO_GRUPO := 5


func _initialize() -> void:
	print("== REPETICAO NO SORTEIO POR REGIAO ==")
	print("%d sorteios por regiao, grupos de %d, listas de `Povoamento`.\n"
		% [SORTEIOS, NO_GRUPO])
	print("%-22s %5s  %8s  %8s  %8s  %7s" % [
		"regiao", "lista", "1+ igual", "3+ iguais", "5 iguais", "medios"])
	var rng := RandomNumberGenerator.new()
	rng.seed = 20261011
	for r: String in Povoamento.regioes():
		var lista := Povoamento.lista_de(r)
		if lista.is_empty():
			continue
		var com_repeticao := 0
		var com_tres := 0
		var todos := 0
		var soma_distintos := 0
		for _s in SORTEIOS:
			var conta := {}
			for _i in NO_GRUPO:
				var id: String = lista[rng.randi_range(0, lista.size() - 1)]
				conta[id] = int(conta.get(id, 0)) + 1
			var maior := 0
			for k: Variant in conta.keys():
				maior = maxi(maior, int(conta[k]))
			soma_distintos += conta.size()
			if maior >= 2:
				com_repeticao += 1
			if maior >= 3:
				com_tres += 1
			if maior >= NO_GRUPO:
				todos += 1
		print("%-22s %5d  %7.1f%%  %8.1f%%  %8.2f%%  %7.2f" % [
			r, lista.size(),
			100.0 * com_repeticao / SORTEIOS,
			100.0 * com_tres / SORTEIOS,
			100.0 * todos / SORTEIOS,
			float(soma_distintos) / SORTEIOS])
	quit(0)
