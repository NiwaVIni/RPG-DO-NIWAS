extends SceneTree

## O MAPA-MUNDI ANDADO: so pelos caminhos, e ainda assim inteiro.
##
##   godot --headless --path . --script res://tools/ConfereMundoAndado.gd
##
## Cobra as duas metades do pedido do cliente de 30/09/2026 — "o boneco atravessa
## montanha, mata e lago a vontade; quero andar SO pelos caminhos" — porque
## qualquer uma das duas sozinha se satisfaz com um jogo quebrado:
##
##   nao sai    de nenhuma casa de trilha se sai da trilha por nenhuma das quatro
##              setas. E a restricao pedida;
##   chega      as doze pracas continuam alcancaveis A PE, so pela trilha, pelo
##              `_pode_pisar` DE VERDADE. E o que impede o conserto de virar uma
##              ilha trancada — restringir e facil, restringir sem prender e que
##              e o trabalho;
##   anda       e o grupo ainda da passo. Uma regra que recuse tudo passaria nas
##              duas de cima.
##
## Anda pela `MundoCena` de verdade, pela `andar_para` publica — a porta da seta
## do jogador. Uma conferencia que olhasse a tabela de simbolos provaria que o
## mapa tem trilha, e nao que o boneco fica nela.

var _falhas: Array[String] = []


func _initialize() -> void:
	_rodar.call_deferred()


func _ok(cond: bool, texto: String) -> void:
	print(("  ok   " if cond else "  FALHA ") + texto)
	if not cond:
		_falhas.append(texto)


## Poe o grupo numa casa sem passar pelo passo — e o unico jeito de cobrar TODAS
## as fronteiras da trilha sem ter de caminhar ate cada uma.
func _por_em(cena: MundoCena, c: Vector2i) -> void:
	var u: TacticalUnit = cena.get("_unidade")
	cena.grade.remover(u)
	u.cell = c
	cena.grade.colocar(u, c)


func _rodar() -> void:
	var cena := MundoCena.new()
	root.add_child(cena)
	cena.montar("porto_das_velas", UnitFactory.do_personagem(Identidades.nomes()[0], 8))
	await process_frame

	var trilha := MapaMundo.caminhavel()
	print("  casas de caminho: %d" % trilha.size())

	## --- NAO SAI ---
	## Toda fronteira da trilha, e nao uma amostra: o defeito antigo era uma
	## fronteira especifica (mata em altura 1 ao lado de trilha em altura 1), e
	## amostra e exatamente o que deixa passar o caso especifico.
	var fugas: Array[String] = []
	var fronteiras := 0
	for c: Vector2i in trilha:
		for d: Vector2i in BattleGrid.CARDEAIS:
			var fora: Vector2i = c + d
			if trilha.has(fora) or not cena.grade.dentro(fora):
				continue
			fronteiras += 1
			_por_em(cena, c)
			cena.andar_para(d)
			if cena.celula_do_grupo() != c:
				fugas.append("%s -> %s (%s)" % [c, fora, cena.grade.terreno(fora)])
	_ok(fugas.is_empty(), "nenhuma das %d fronteiras da trilha deixa sair (%d fuga(s)%s)" % [
		fronteiras, fugas.size(), "" if fugas.is_empty() else ": " + ", ".join(fugas.slice(0, 6))])

	## --- CHEGA ---
	## Varredura pelo `_pode_pisar` da propria cena, e nao por uma copia da regra
	## escrita aqui. Regra copiada para dentro do teste concorda consigo mesma
	## para sempre, inclusive quando a do jogo muda.
	var origem: Vector2i = MapaMundo.entrada_de("porto_das_velas")
	var vistas := {origem: true}
	var fila: Array[Vector2i] = [origem]
	while not fila.is_empty():
		var a: Vector2i = fila.pop_front()
		_por_em(cena, a)
		for d: Vector2i in BattleGrid.CARDEAIS:
			var b: Vector2i = a + d
			if vistas.has(b):
				continue
			if bool(cena.call("_pode_pisar", b)):
				vistas[b] = true
				fila.append(b)
	var longe: Array[String] = []
	for id: String in MapaMundo.CELULA_DA_REGIAO:
		if not vistas.has(Vector2i(MapaMundo.CELULA_DA_REGIAO[id])):
			longe.append(id)
	_ok(longe.is_empty(), "as 12 pracas continuam alcancaveis a pe (%d casas andadas%s)" % [
		vistas.size(), "" if longe.is_empty() else "; presas: " + ", ".join(longe)])

	## --- ANDA ---
	_por_em(cena, origem)
	var andou := false
	for d: Vector2i in BattleGrid.CARDEAIS:
		_por_em(cena, origem)
		cena.andar_para(d)
		if cena.celula_do_grupo() != origem:
			andou = true
			break
	_ok(andou, "e o grupo ainda anda a partir da praca de Porto das Velas")

	print("\n%s" % ("MUNDO ANDADO OK" if _falhas.is_empty()
		else "MUNDO ANDADO COM %d FALHA(S)" % _falhas.size()))
	quit(0 if _falhas.is_empty() else 1)
