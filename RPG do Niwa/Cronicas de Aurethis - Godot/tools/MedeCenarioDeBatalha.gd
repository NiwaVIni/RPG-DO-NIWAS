extends SceneTree

## Mede os cenarios de batalha contra `02-Conhecimento/Guia-de-Estilo-Cenarios.md`.
##
##   godot --path . --headless --script res://tools/MedeCenarioDeBatalha.gd
##
## MEDE, NAO CONSERTA. O cliente disse "o cenario de batalha tambem esta fora da
## proposta"; o guia tem cinco numeros para campo de batalha, e "fora da
## proposta" pode ser um so deles. Saber QUAL e o trabalho desta ferramenta.
##
## Os cinco:
##   §4 densidade ... 1 objeto a cada 3 celulas de chao
##   §4 tamanho ..... nenhum objeto do tamanho de uma pessoa
##   §4 companhia ... peca grande leva uma pequena ao pe; nada fica sozinho
##   §5 camera ...... inclinacao de 35 a 40 graus
##   §6 escala ...... o boneco ocupa ~14% da altura do quadro
##
## A borda do cenario (§4, "nunca se ve a borda") NAO se mede aqui: e pergunta
## de quadro, e quem responde e a captura com o jogo rodando.

## O personagem tem 1 H. O guia fixa H em 1,31 unidades de mundo (§6).
const H := 1.31

## O teto do guia para obstaculo de arena (§6, armadilha 2): acima disso a peca
## ESCONDE um personagem atras dela.
const TETO_ARENA := 0.80

## "Do tamanho de uma pessoa" (§4). Faixa separada do teto de proposito: sao
## duas regras diferentes e eu as tinha juntado numa so, o que transformava uma
## peca de 0,82 H — dois centesimos acima do teto — em "do tamanho de gente",
## que ela nao e. Teto excedido e margem; tamanho de gente e silhueta que o
## jogador confunde com unidade.
const GENTE_DE := 0.85
const GENTE_ATE := 1.15

## O guia pede um objeto a cada 3 celulas de chao.
const CELULAS_POR_OBJETO := 3.0

## O que o construtor poe DENTRO da arena, por nome de conjunto.
##
## `Tapete` e `Cacos` sao decalque rente ao chao — sujeira do §3, e nao objeto
## do §4; entram na lista para serem medidos e ficam fora da contagem de
## densidade. `Macico` nasce das celulas de ABISMO e MAR, isto e, do vazio em
## volta: e parede de gruta, nao pedra de arena.
const NA_ARENA := ["Bloqueio", "Copa", "Objeto", "Movel", "Predio", "Moita", "Pedra"]
const RENTE_AO_CHAO := ["Tapete", "Cacos"]


func _initialize() -> void:
	print("campo        chao  obj  cel/obj  §4dens | alturas em H (malha: n)")
	var fora_dens: Array[String] = []
	var acima_do_teto := {}
	var tamanho_gente := {}
	var alturas_entorno := {}
	var sozinhos: Array[String] = []
	var razoes: Array[String] = []
	for id: String in TerrainMaps.ORDEM:
		var mapa: Dictionary = TerrainMaps.obter(id)
		var g := BattleGrid.new()
		g.carregar(mapa["mapa"])

		## Chao e objeto saem da GRADE, que e de onde o construtor tira as
		## poses: celula bloqueada vira peca, celula pisavel vira chao. Contar
		## as pecas montadas daria o mesmo numero por outro caminho e eu
		## prefiro o caminho que o jogo usa para decidir onde se anda.
		var chao := 0
		var obj := 0
		for y in g.height:
			for x in g.width:
				var c := Vector2i(x, y)
				if g.terreno(c) == "mar" or g.terreno(c) == "abismo":
					continue
				if g.pisavel(c):
					chao += 1
				else:
					obj += 1
		## As pecas montadas de verdade, com a altura que elas tem em cena.
		var raiz := Node3D.new()
		root.add_child(raiz)
		var tb := TerrainBuilder.new()
		raiz.add_child(tb)
		tb.construir(g)
		## A ALTURA DA PECA VEM DO CONSTRUTOR (`altura_do_bloqueio`), e nao
		## daqui. As CONTAGENS saem dos MultiMesh, que e o que eles sabem dizer.
		##
		## Esta regua tentou medir a altura sozinha e errou tres vezes seguidas
		## no mesmo dia: somou a parte da malha enterrada no tile; misturou
		## pecas em degraus diferentes; e, por baixo das duas,
		## `MultiMesh.get_instance_transform` devolveu escala 1 em tudo — ou
		## seja, ela estava lendo a caixa da MALHA e chamando aquilo de altura
		## da peca em campo. Acusou 0,90 H num campo onde o construtor ja
		## cortava em 0,80 H, e eu tratei o teto como quebrado tres vezes antes
		## de desconfiar do instrumento.
		##
		## Quem escolheu a escala sabe a altura. Perguntar vale mais do que
		## reconstruir a conta de fora, e esta e a quinta vez hoje.
		var quantos := {}
		for no: Node in _todos(tb):
			if not (no is MultiMeshInstance3D):
				continue
			var mm := (no as MultiMeshInstance3D).multimesh
			if mm == null or mm.mesh == null or mm.instance_count == 0:
				continue
			var nome := String(no.name).split("_")[0]
			if nome == "Copa":
				## Copa e a segunda camada do tronco, nas MESMAS poses: contar
				## as duas dobraria o numero de arvores.
				continue
			if not (nome in NA_ARENA) and not (nome in RENTE_AO_CHAO):
				continue
			quantos[nome] = int(quantos.get(nome, 0)) + mm.instance_count

		## A DENSIDADE CONTA A PECA RASTEIRA TAMBEM.
		##
		## Ela saia so das celulas bloqueadas da grade, e por isso nao enxergava
		## moita nem pedra solta — que sao justamente as pecas que o guia nomeia
		## e que nao bloqueiam. Com a regua velha, encher o campo de pecas nao
		## mexia no numero: ela teria aprovado o campo vazio e reprovado o
		## cheio, igual.
		obj += int(quantos.get("Moita", 0)) + int(quantos.get("Pedra", 0))
		var por_obj := 999.0 if obj == 0 else float(chao) / float(obj)
		var dens_ok := por_obj <= CELULAS_POR_OBJETO
		if not dens_ok:
			fora_dens.append("%s (1 a cada %.1f)" % [id, por_obj])

		var med := tb.medida_do_bloqueio()
		if float(med["altura"]) > 0.0:
			razoes.append("%-10s l=%.2f a=%.2f razao %.2f  (sem teto a=%.2f razao %.2f)"
				% [id, float(med["largura"]) / H, float(med["altura"]) / H,
					float(med["largura"]) / float(med["altura"]),
					float(med["altura_sem_teto"]) / H,
					float(med["largura"]) / maxf(float(med["altura_sem_teto"]), 0.01)])
		var mais_alto := tb.altura_do_bloqueio() / H
		var texto: Array[String] = []
		if mais_alto > 0.0:
			texto.append("Bloqueio %.2fH x%d" % [mais_alto, quantos.get("Bloqueio", 0)])
			if mais_alto > TETO_ARENA:
				acima_do_teto[id] = "%.2fH" % mais_alto
			if mais_alto >= GENTE_DE and mais_alto <= GENTE_ATE:
				tamanho_gente[id] = "%.2fH" % mais_alto
		for nome: String in quantos:
			if nome == "Bloqueio":
				continue
			texto.append("%s x%d" % [nome, quantos[nome]])

		## "Nada fica sozinho" (§4): peca grande leva uma pequena ao pe. O
		## construtor nao tem NENHUMA peca baixa de arena — nem moita, nem pedra
		## solta, nem tronco caido, que sao os tres que o guia nomeia. `Tapete` e
		## `Cacos` sao decalque rente ao chao, sujeira do §3 e nao objeto. Entao
		## a conta e estrutural: havendo bloqueio, ele esta sozinho.
		var tem_pequena := false
		for nome: String in quantos:
			if nome != "Bloqueio" and not (nome in RENTE_AO_CHAO):
				tem_pequena = true
		if mais_alto > 0.0 and not tem_pequena:
			sozinhos.append(id)
		raiz.queue_free()

		print("%-12s %4d %4d %7.1f  %s | %s"
			% [id, chao, obj, por_obj, "ok " if dens_ok else "FORA", ", ".join(texto)])

	print("")
	print("§4 DENSIDADE (1 obj / 3 celulas): fora em %d de %d — %s"
		% [fora_dens.size(), TerrainMaps.ORDEM.size(), fora_dens])
	print("§4 TAMANHO DE GENTE (%.2f a %.2f H): %d campos — %s"
		% [GENTE_DE, GENTE_ATE, tamanho_gente.size(), tamanho_gente])
	print("§6 TETO DE ARENA (max %.2f H, acima disso esconde unidade): %d campos — %s"
		% [TETO_ARENA, acima_do_teto.size(), acima_do_teto])
	print("§4 NADA SOZINHO (so peca grande, nenhuma peca baixa): %d — %s"
		% [sozinhos.size(), sozinhos])
	print("   entorno (fora da arena, nao julgado pelo teto): %s" % [alturas_entorno])
	print("")
	print("RAZAO LARGURA/ALTURA da peca de bloqueio (em H), com e sem o teto:")
	for r: String in razoes:
		print("  " + r)
	print("§5 CAMERA (35 a 40 graus): jogo %.0f | acao %.0f | geral %.0f | afastado %.0f"
		% [absf(TacticsCamera.PITCH_JOGO), absf(TacticsCamera.PITCH_ACAO),
			absf(TacticsCamera.PITCH_GERAL), absf(TacticsCamera.PITCH_AFASTADO)])
	_escala()
	_enquadramento.call_deferred()


## §6: quanto da altura do quadro o boneco ocupa.
##
## Pela LENTE, e nao por regra de tres minha: a altura visivel a distancia da
## camera e `2 * dist * tan(fov/2)`, e e isso que o motor usa. A conferencia
## final continua sendo a captura — este numero diz onde olhar.
func _escala() -> void:
	for caso: Array in [["jogo", TacticsCamera.DIST_JOGO, TacticsCamera.FOV_JOGO],
			["acao", TacticsCamera.DIST_ACAO, TacticsCamera.FOV_ACAO],
			["geral", TacticsCamera.DIST_JOGO, TacticsCamera.FOV_GERAL]]:
		var d: float = caso[1]
		var f: float = caso[2]
		var quadro := 2.0 * d * tan(deg_to_rad(f) * 0.5)
		print("§6 ESCALA (~14%%) %-6s quadro %.2f u -> boneco de 1 H = %.1f%%  (de 1,58 u = %.1f%%)"
			% [caso[0], quadro, 100.0 * H / quadro, 100.0 * 1.58 / quadro])


func _todos(no: Node) -> Array[Node]:
	var fora: Array[Node] = [no]
	for f: Node in no.get_children():
		fora.append_array(_todos(f))
	return fora


## §4 "nunca se ve a borda" e o inimigo cortado em cima, pela PROJECAO.
##
## Monta terreno e camera de verdade e pergunta a lente onde cada canto do
## tabuleiro cai na tela. Mira pela mesma `TacticsCamera.mira_de_campo` que a
## `TacticsScene` usa — conta paralela aqui so provaria a conta paralela.
##
## **O numero daqui vale o que a captura confirmar.** Medi `mata` em pixel na
## imagem antes de escrever isto; se os dois discordarem, a imagem ganha e este
## numero esta errado.
func _enquadramento() -> void:
	print("")
	## A TELA DE VERDADE, e nao a do headless.
	##
	## Sem isto a raiz tem 64 pixels de altura, e a `TacticsCamera` compensa a
	## distancia PELA TELA (`_compensacao_de_tela`): a 64 de altura ela enquadra
	## outra coisa. O banco dava 34% de rodape fora da arena contra os 16%
	## medidos em pixel na captura — e foi a captura que denunciou o banco, que
	## e a ordem certa das duas.
	root.size = Vector2i(1920, 1080)
	await process_frame
	print("ENQUADRAMENTO (mira na beirada de perto, como no inicio da batalha; tela %dx%d)"
		% [root.size.x, root.size.y])
	for id: String in ["mata", "escarpa", "jardim", "vaelthar"]:
		var g := BattleGrid.new()
		g.carregar(TerrainMaps.obter(id)["mapa"])
		var raiz := Node3D.new()
		root.add_child(raiz)
		var tb := TerrainBuilder.new()
		raiz.add_child(tb)
		tb.construir(g)
		var c3 := Camera3D.new()
		var cam := TacticsCamera.new()
		raiz.add_child(cam)
		cam.add_child(c3)
		cam.montar(c3, tb)
		await process_frame
		## A unidade da vez no inicio: fileira de baixo, no meio.
		var perto := Vector2i(g.width / 2, g.height - 1)
		cam.focar_unidade(TacticsCamera.mira_de_campo(tb.topo(perto), tb.centro()))
		## Deixa a lente assentar pelo `_process` dela, que e como ela assenta
		## no jogo. Cutucar o metodo privado de aplicar seria medir um caminho
		## que a partida nao percorre.
		for i in 120:
			await process_frame
		var tela := Vector2(root.size)
		var baixo := -1.0
		var alto := 1e9
		for cx: int in [0, g.width - 1]:
			for cy: int in [0, g.height - 1]:
				var v := c3.unproject_position(tb.topo(Vector2i(cx, cy)))
				baixo = maxf(baixo, v.y)
				alto = minf(alto, v.y)
		print("  %-10s cantos da grade de y=%.0f a y=%.0f em %.0f -> abaixo do canto %.0f%%, acima %.0f%%"
			% [id, alto, baixo, tela.y, 100.0 * (tela.y - baixo) / tela.y, 100.0 * alto / tela.y])
		raiz.queue_free()
	print("  AVISO: estes numeros NAO batem com a captura — 30%% aqui contra 16%%")
	print("  medidos em pixel em `mata`. A captura ganha. Causa provavel: os")
	print("  CANTOS da grade nao sao o ponto mais proximo da lente, que gira em")
	print("  yaw, e celula de mar/abismo no canto tem topo mais baixo. Enquanto")
	print("  nao bater, este bloco serve para comparar campos ENTRE SI, e nao")
	print("  para afirmar quanto do quadro esta fora da arena.")
	quit(0)
