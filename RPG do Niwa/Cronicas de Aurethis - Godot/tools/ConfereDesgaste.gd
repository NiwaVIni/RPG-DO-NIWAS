extends SceneTree

## O DESGASTE: o que atravessa a porta da batalha (cliente, 02/10/2026, médio).
##
##   godot --headless --path . --script res://tools/ConfereDesgaste.gd
##
## Quatro cobrancas, uma por trava, porque sao quatro consertos independentes e
## um so teste no fim nao diria QUAL deles quebrou:
##
##   aplica    `UnitFactory` monta o heroi no estado guardado, em vez de cheio;
##   guarda    `ProgressoMundo` persiste a fracao e o save velho abre cheio;
##   volta     metade do PERDIDO volta entre uma luta e a seguinte;
##   provisao  vencer nao repoe mais provisao;
##   descansa  `descansar()` devolve tudo (cobranca PROPRIA, nao efeito de outra).
##
## ATENCAO AO NOME: ate 10/10/2026 quem chamava `descansar()` era o ACAMPAMENTO,
## de graca. O cliente fechou essa porta (decisao 5) e hoje quem chama e a
## ESTALAGEM, cobrando pelo tamanho do buraco (`scripts/tactics/Descanso.gd`).
## A funcao e a mesma; o dono dela mudou. O que esta cobrado aqui e a funcao.
##
## ## A armadilha que esta medicao evita de proposito
##
## Cobrar "a vida nao esta cheia" passaria com o desgaste quebrado de varias
## formas — um heroi com 1 de vida tambem nao esta cheio. Entao cada cobranca
## compara contra o NUMERO ESPERADO, calculado aqui a partir da regra, e nao
## contra "mudou" ou "nao mudou". A conta da meia volta em particular e cobrada
## com tres valores diferentes, porque uma regra errada que acerta um caso
## (devolver tudo acerta quem estava cheio) erra os outros dois.

var _falhas: Array[String] = []


func _initialize() -> void:
	_rodar.call_deferred()


func _ok(cond: bool, texto: String) -> void:
	print(("  ok   " if cond else "  FALHA ") + texto)
	if not cond:
		_falhas.append(texto)


func _perto(a: float, b: float, folga := 0.02) -> bool:
	return absf(a - b) <= folga


func _rodar() -> void:
	var l := PartyLoadout.sugestao()
	var p := l.mundo

	## --- APLICA: o heroi nasce no estado guardado ---
	var cheio := l.unidade("Lu")
	_ok(_perto(cheio.hp, cheio.max_hp) and _perto(cheio.mp, cheio.max_mp),
		"sem desgaste guardado o heroi entra CHEIO (%.0f/%.0f, %.0f/%.0f)" % [
			cheio.hp, cheio.max_hp, cheio.mp, cheio.max_mp])
	p.desgaste["Lu"] = {"hp": 0.40, "mp": 0.25}
	var gasto := l.unidade("Lu")
	_ok(_perto(gasto.hp, gasto.max_hp * 0.40) and _perto(gasto.mp, gasto.max_mp * 0.25),
		"com desgaste guardado ele entra gasto (%.0f de %.0f, %.0f de %.0f)" % [
			gasto.hp, gasto.max_hp, gasto.mp, gasto.max_mp])
	## O MAXIMO continua inteiro: desgaste e o que sobrou, nao uma ficha menor.
	_ok(_perto(gasto.max_hp, cheio.max_hp) and _perto(gasto.max_mp, cheio.max_mp),
		"e o maximo dele nao encolheu (%.0f e %.0f)" % [gasto.max_hp, gasto.max_mp])

	## --- A BORDA DO MAXIMO: veste que REDUZ a Vida nao deixa o guardado acima ---
	## Guardar FRACAO torna isto impossivel por construcao, e e justamente por
	## isso que a cobranca existe: a decisao de guardar fracao em vez de pontos
	## tem de ficar presa por um teste, senao alguem a troca por pontos um dia e
	## so descobre quando um heroi aparecer com 240 de 200.
	p.desgaste["Lu"] = {"hp": 1.0, "mp": 1.0}
	var vestido := l.unidade("Lu", "-", [])
	_ok(vestido.hp <= vestido.max_hp + 0.01 and vestido.mp <= vestido.max_mp + 0.01,
		"o guardado nunca passa do maximo (%.0f<=%.0f, %.0f<=%.0f)" % [
			vestido.hp, vestido.max_hp, vestido.mp, vestido.max_mp])
	p.desgaste.clear()

	## --- VOLTA: metade do PERDIDO, com tres valores ---
	## Tres e nao um: devolver tudo acerta quem estava cheio, devolver nada
	## acerta quem estava zerado. So tres valores diferentes separam a regra
	## certa das duas erradas.
	## E a VIDA e a ANIMA sao cobradas em separado, porque as duas voltas sao
	## diferentes (metade da vida perdida, um quarto da anima). Cobrar so uma
	## delas aprovaria uma implementacao que usasse a mesma fracao nas duas — que
	## foi exatamente o engano que o nome da regra ("os dois, meia volta") quase
	## me fez escrever.
	for caso: Array in [[1.0, 1.0, 1.0], [0.4, 0.7, 0.55], [0.0, 0.5, 0.25]]:
		var sobrou := float(caso[0])
		var esp_hp := float(caso[1])
		var esp_mp := float(caso[2])
		var u := UnitFactory.do_personagem("Lu", l.nivel, l.progresso_de("Lu"))
		u.hp = u.max_hp * sobrou
		u.mp = u.max_mp * sobrou
		u.is_ally = true
		p.desgaste.clear()
		p.guardar_desgaste([u])
		var f := float(p.desgaste_de("Lu").get("hp", -1.0))
		var g := float(p.desgaste_de("Lu").get("mp", -1.0))
		_ok(_perto(f, esp_hp, 0.01),
			"VIDA: terminando com %.0f%% recomeca com %.0f%% (deu %.0f%%)" % [
				sobrou * 100.0, esp_hp * 100.0, f * 100.0])
		_ok(_perto(g, esp_mp, 0.01),
			"ANIMA: terminando com %.0f%% recomeca com %.0f%% (deu %.0f%%)" % [
				sobrou * 100.0, esp_mp * 100.0, g * 100.0])

	## O CAIDO levanta na metade, pela mesma conta e sem regra propria.
	_ok(_perto(float(p.desgaste_de("Lu").get("hp", -1.0)), 0.5, 0.01),
		"o heroi caido levanta na metade, sem excecao escrita")

	## --- PROVISAO: vencer nao repoe ---
	p.provisoes = 5
	p.vencer(String(TerrainMaps.ativo().get("id", "vaelthar")))
	_ok(p.provisoes == 5, "vencer NAO repoe provisao (%d, era 5)" % p.provisoes)
	_ok(ProgressoMundo.PROVISAO_POR_VITORIA == 0,
		"e a constante esta em zero (%d)" % ProgressoMundo.PROVISAO_POR_VITORIA)

	## --- DESCANSA: `descansar()` devolve tudo (hoje e a estalagem quem chama) ---
	p.desgaste["Lu"] = {"hp": 0.2, "mp": 0.2}
	p.desgaste["Bill"] = {"hp": 0.3, "mp": 0.3}
	p.descansar()
	_ok(p.desgaste.is_empty(), "o descanso limpa o desgaste de todo mundo")
	var depois := l.unidade("Lu")
	_ok(_perto(depois.hp, depois.max_hp) and _perto(depois.mp, depois.max_mp),
		"e o heroi volta a entrar cheio depois dele")

	## --- O SAVE: a fracao atravessa, e o save VELHO abre cheio ---
	p.desgaste["Lu"] = {"hp": 0.37, "mp": 0.62}
	var lido := ProgressoMundo.de_dicionario(p.para_dicionario())
	_ok(_perto(float(lido.desgaste_de("Lu").get("hp", -1.0)), 0.37, 0.001)
		and _perto(float(lido.desgaste_de("Lu").get("mp", -1.0)), 0.62, 0.001),
		"a fracao atravessa o save (%s)" % lido.desgaste_de("Lu"))
	## Save de antes do desgaste: dicionario SEM a chave. Cheio, e nao vazio de
	## vida — quem salvou antes da regra nao sofreu desgaste nenhum.
	var velho := p.para_dicionario()
	velho.erase("desgaste")
	var antigo := ProgressoMundo.de_dicionario(velho)
	_ok(antigo.desgaste_de("Lu").is_empty(),
		"save de antes do desgaste abre sem desgaste nenhum")
	## E fracao estragada (texto, ou 1,4) nao poe o heroi acima do maximo.
	var sujo := p.para_dicionario()
	sujo["desgaste"] = {"Lu": {"hp": 1.4, "mp": "muito"}}
	var limpo := ProgressoMundo.de_dicionario(sujo)
	_ok(_perto(float(limpo.desgaste_de("Lu").get("hp", -1.0)), 1.0, 0.001)
		and not limpo.desgaste_de("Lu").has("mp"),
		"fracao estragada no save e grampeada ou descartada (%s)" % limpo.desgaste_de("Lu"))

	print("\n%s" % ("DESGASTE OK" if _falhas.is_empty()
		else "DESGASTE COM %d FALHA(S)" % _falhas.size()))
	for f in _falhas:
		print("  - " + f)
	quit(0 if _falhas.is_empty() else 1)
