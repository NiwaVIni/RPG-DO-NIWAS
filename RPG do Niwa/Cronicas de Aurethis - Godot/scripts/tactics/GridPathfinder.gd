class_name GridPathfinder
extends RefCounted

## Alcance de movimento, caminho até o destino e formas de área.
##
## O alcance usa Dijkstra e não busca em largura, porque os tiles têm custos
## diferentes (escombro 2, água 3). É isso, somado ao limite de degrau, que faz
## o alcance sair com recorte irregular em vez de um losango de manual.

## Resultado de uma varredura: até onde dá para chegar e por onde se chegou.
class Alcance extends RefCounted:
	## cell -> custo acumulado para chegar nela
	var custos: Dictionary = {}
	## cell -> cell anterior no caminho mais barato
	var veio_de: Dictionary = {}
	## Subconjunto de `custos` onde a unidade pode de fato PARAR: tirando os
	## tiles ocupados por aliados, que dá para atravessar mas não pousar.
	var paradas: Array[Vector2i] = []

	func alcanca(c: Vector2i) -> bool:
		return custos.has(c)

	func custo_de(c: Vector2i) -> int:
		return int(custos.get(c, BattleGrid.CUSTO_BLOQUEADO))


## Varre tudo que `unidade` alcança com o orçamento de movimento dela.
static func varrer(grid: BattleGrid, unidade: TacticalUnit, orcamento: int = -1) -> Alcance:
	var limite := unidade.move_range if orcamento < 0 else orcamento
	var r := Alcance.new()
	r.custos[unidade.cell] = 0

	## Fila de abertos. O tabuleiro tem ~140 tiles e o orçamento é pequeno, então
	## varrer a fila atrás do menor custo sai mais barato que manter um heap.
	var abertos: Array[Vector2i] = [unidade.cell]
	var fechados := {}

	while not abertos.is_empty():
		var melhor := 0
		for i in range(1, abertos.size()):
			if int(r.custos[abertos[i]]) < int(r.custos[abertos[melhor]]):
				melhor = i
		var atual: Vector2i = abertos[melhor]
		abertos.remove_at(melhor)
		if fechados.has(atual):
			continue
		fechados[atual] = true

		var custo_atual := int(r.custos[atual])
		for d in BattleGrid.CARDEAIS:
			var viz: Vector2i = atual + d
			if fechados.has(viz):
				continue
			if not grid.passagem_livre(unidade, atual, viz):
				continue
			## Passo Leve (Bill): todo tile custa um, seja escombro, água ou mato.
			##
			## É o traço que mais muda o desenho do alcance na tela, e não o que
			## mais estica a distância: com quatro de movimento ele continua indo
			## quatro casas, só que por dentro do pântano que trava todo mundo. O
			## limite de degrau continua valendo — ele anda por qualquer piso, não
			## escala paredes.
			var custo_tile := 1 if unidade.tem_traco(Identidades.PASSO_LEVE) else grid.custo(viz)
			var novo := custo_atual + custo_tile
			if novo > limite:
				continue
			if not r.custos.has(viz) or novo < int(r.custos[viz]):
				r.custos[viz] = novo
				r.veio_de[viz] = atual
				abertos.append(viz)

	for c in r.custos.keys():
		if c == unidade.cell or grid.livre(c):
			r.paradas.append(c)
	return r


## Reconstrói o caminho do ponto de partida até `destino`, incluindo os dois.
## Devolve vazio se o destino não foi alcançado.
static func caminho(r: Alcance, origem: Vector2i, destino: Vector2i) -> Array[Vector2i]:
	var saida: Array[Vector2i] = []
	if not r.alcanca(destino):
		return saida
	var atual := destino
	while atual != origem:
		saida.push_front(atual)
		if not r.veio_de.has(atual):
			return [] as Array[Vector2i]
		atual = r.veio_de[atual]
	saida.push_front(origem)
	return saida


## Caminho mais barato de onde a unidade ESTÁ até `destino`, pisando só nas
## casas de `area` — o alcance do COMEÇO do turno.
##
## Existe para o andar livre (13/09/2026): dentro do turno a unidade anda quantas
## vezes quiser pela área azul, e a área não cresce a cada passo. `caminho()` não
## serve para isso porque reconstrói a partir da origem da varredura, e depois do
## primeiro passo a unidade já não está lá.
static func caminho_na_area(grid: BattleGrid, unidade: TacticalUnit, destino: Vector2i,
		area: Alcance) -> Array[Vector2i]:
	var saida: Array[Vector2i] = []
	if area == null or not area.alcanca(destino) or not area.alcanca(unidade.cell):
		return saida
	var custos := {unidade.cell: 0}
	var veio := {}
	var abertos: Array[Vector2i] = [unidade.cell]
	var fechados := {}
	while not abertos.is_empty():
		var melhor := 0
		for i in range(1, abertos.size()):
			if int(custos[abertos[i]]) < int(custos[abertos[melhor]]):
				melhor = i
		var atual: Vector2i = abertos[melhor]
		abertos.remove_at(melhor)
		if fechados.has(atual):
			continue
		fechados[atual] = true
		if atual == destino:
			break
		for d in BattleGrid.CARDEAIS:
			var viz: Vector2i = atual + d
			if fechados.has(viz) or not area.alcanca(viz):
				continue
			if not grid.passagem_livre(unidade, atual, viz):
				continue
			var custo_tile := 1 if unidade.tem_traco(Identidades.PASSO_LEVE) else grid.custo(viz)
			var novo := int(custos[atual]) + custo_tile
			if not custos.has(viz) or novo < int(custos[viz]):
				custos[viz] = novo
				veio[viz] = atual
				abertos.append(viz)
	if not custos.has(destino):
		return saida
	var c := destino
	while c != unidade.cell:
		saida.push_front(c)
		c = veio[c]
	saida.push_front(unidade.cell)
	return saida


## Anel de alcance por distância de Manhattan. Alcance de arma atravessa altura e
## abismo — quem checa se há alguém para acertar é quem chamou.
static func anel(grid: BattleGrid, centro: Vector2i, minimo: int, maximo: int) -> Array[Vector2i]:
	var saida: Array[Vector2i] = []
	for dy in range(-maximo, maximo + 1):
		var folga := maximo - absi(dy)
		for dx in range(-folga, folga + 1):
			var c := centro + Vector2i(dx, dy)
			if not grid.dentro(c):
				continue
			var d := absi(dx) + absi(dy)
			if d < minimo:
				continue
			saida.append(c)
	return saida


## Forma da área de efeito, centrada no tile confirmado.
## As regras do Aritmetico de Tactics, lidas na grade: o NIVEL de quem esta na
## casa, ou a ALTURA da casa. Altura zero nao conta como multiplo — chao plano e
## quase o mapa inteiro, e a conta viraria area sem escolha.
static func cumpre_regra(grid: BattleGrid, c: Vector2i, quem: TacticalUnit, regra: String) -> bool:
	match regra:
		"regra_nivel_primo":
			return _primo(quem.level)
		"regra_nivel_3":
			return quem.level % 3 == 0
		"regra_nivel_4":
			return quem.level % 4 == 0
		"regra_nivel_5":
			return quem.level % 5 == 0
		"regra_altura_3":
			var a := grid.altura(c)
			return a > 0 and a % 3 == 0
	return false


static func _primo(n: int) -> bool:
	if n < 2:
		return false
	for i in range(2, int(sqrt(float(n))) + 1):
		if n % i == 0:
			return false
	return true


static func area(grid: BattleGrid, centro: Vector2i, forma: String, tamanho: int) -> Array[Vector2i]:
	var saida: Array[Vector2i] = []
	match forma:
		"unico":
			saida.append(centro)
		"cruz":
			saida.append(centro)
			for d in BattleGrid.CARDEAIS:
				for i in range(1, tamanho + 1):
					saida.append(centro + d * i)
		"losango":
			saida = anel(grid, centro, 0, tamanho)
		"grupo":
			## TODO MUNDO que está de pé no campo, onde quer que esteja.
			##
			## As invocações de apoio do Lucca deixaram de mirar em 24/09/2026:
			## elas valem no grupo inteiro. A forma devolve os dois times de
			## propósito e não olha para quem conjurou — quem separa amigo de
			## inimigo é `TacticsBattle.usar_habilidade`, que já faz isso para
			## toda habilidade de apoio. Uma forma que escolhesse o lado seria a
			## mesma regra escrita num segundo lugar.
			for y2 in range(grid.height):
				for x2 in range(grid.width):
					var c2 := Vector2i(x2, y2)
					var quem2 := grid.ocupante(c2)
					if quem2 != null and quem2.is_alive():
						saida.append(c2)
		_ when forma.begins_with("regra_"):
			## A conta do Aritmetico: o campo inteiro, e so quem cumpre a regra.
			## O centro nao importa — ela cai onde a regra manda.
			for y in range(grid.height):
				for x in range(grid.width):
					var c := Vector2i(x, y)
					var quem := grid.ocupante(c)
					if quem != null and quem.is_alive() and cumpre_regra(grid, c, quem, forma):
						saida.append(c)
		"linha":
			## Reta para o norte a partir do centro. Quem conjura gira a forma
			## antes de mandar, então aqui basta a versão canônica.
			for i in range(tamanho):
				saida.append(centro + Vector2i(0, -i))
		_:
			saida.append(centro)

	var filtrada: Array[Vector2i] = []
	for c in saida:
		if grid.dentro(c) and not filtrada.has(c):
			filtrada.append(c)
	return filtrada
