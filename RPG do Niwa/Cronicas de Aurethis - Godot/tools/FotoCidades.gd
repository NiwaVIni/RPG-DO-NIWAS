extends SceneTree

## Uma foto de CADA cidade do mundo, o MAPA INTEIRO, para o cliente decidir
## nivel e loja comparando as dezesseis (pedido de 23/09/2026).
##
##   godot --path . --script res://tools/FotoCidades.gd -- capturas/cidades_do_mundo
##
## Sem --headless: precisa desenhar. Escreve tambem o `LEIA-ME.txt` com uma
## ficha por cidade e as duas colunas em branco para o cliente preencher.
##
## ## Por que a camera do jogo nao serve aqui
##
## A primeira versao usou `TacticsCamera.enquadrar_mundo`, e a conferencia (o
## DIRETOR abriu as dezesseis) mostrou dois defeitos: a fileira do fundo saia
## cortada na borda de cima e a metade de baixo do quadro era penhasco vazio. A
## lente do jogo e em PERSPECTIVA, mira perto do grupo e tem teto de distancia —
## ela existe para jogar, e nao para medir.
##
## Aqui a foto e um INSTRUMENTO: camera ORTOGRAFICA, quase de cima, com a altura
## calculada pelo tamanho do mapa. Sem perspectiva, duas cidades de tamanhos
## diferentes saem na mesma escala e da para compara-las lado a lado — que e o
## que o cliente vai fazer. A HUD sai da foto (o nome vai no arquivo e no
## LEIA-ME), e a luz sobe: as primeiras estavam escuras demais para comparar
## telhado com rua.
##
## A prova de que nada ficou cortado nao e o olho: as quatro quinas do mapa e o
## alto da fachada mais alta sao PROJETADOS na tela, e a folga medida em pixels.

## Quase de cima, mas nao de cima: uma inclinacao de 62 graus ainda mostra a
## FACHADA das casas (e a fachada e o que diz se a cidade e rica ou pobre),
## enquanto 90 graus mostraria so telhado.
const INCLINACAO := 62.0
## Folga em volta da cidade, em casas.
const FOLGA := 1.6
## O alto do predio mais alto de um povoado (fachada de quatro andares).
const ALTO_DO_PREDIO := 4.6
## Quanto a foto tem de sobrar em volta, em pixels, para a cidade nao encostar.
const MARGEM_MINIMA := 24.0


func _initialize() -> void:
	_rodar.call_deferred()


func _rodar() -> void:
	var pasta := "capturas/cidades_do_mundo"
	var args := OS.get_cmdline_user_args()
	if not args.is_empty():
		pasta = args[0]
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://" + pasta))
	root.size = Vector2i(1080, 1080)
	var lider := UnitFactory.do_personagem("Lu", 8)
	var fichas: Array[String] = []
	var apertadas: Array[String] = []
	for id: String in Vilas.ordem():
		var cena := VilaCena.new()
		root.add_child(cena)
		cena.montar(id, lider)
		var g := Vilas.grade(id)
		## A cena para de andar: sem isto o `_process` dela devolve a camera para
		## o grupo no quadro seguinte, e a foto sai do jeito antigo.
		cena.set_process(false)
		cena.hud.visible = false
		_clarear(cena)
		var camera := _enquadrar(cena, g)
		for i in 20:
			await process_frame
		var folga := _folga_na_tela(camera, g)
		if folga < MARGEM_MINIMA:
			apertadas.append("%s (folga de %d px)" % [id, int(folga)])
		root.get_texture().get_image().save_png("res://%s/%s.png" % [pasta, id])
		fichas.append(_ficha(id, g))
		cena.free()

	var arq := FileAccess.open("res://%s/LEIA-ME.txt" % pasta, FileAccess.WRITE)
	if arq != null:
		arq.store_string(_leia_me(fichas))
		arq.close()
	print("cidades: %d" % fichas.size())
	if apertadas.is_empty():
		print("nenhuma cidade encosta na borda (folga minima de %d px)" % int(MARGEM_MINIMA))
	for a: String in apertadas:
		print("FALHA a cidade encosta na borda: %s" % a)
	quit()


## Camera ortografica, quase de cima, com a altura tirada do tamanho do mapa.
func _enquadrar(cena: VilaCena, g: BattleGrid) -> Camera3D:
	## Camera NOVA, e nao a do jogo: a `TacticsCamera` reescreve a pose da lente
	## dela a cada quadro, entao a primeira tentativa media uma pose e desenhava
	## outra — a conta dizia "cabe" e a imagem mostrava o lado do penhasco. Aqui
	## a camera e desta foto, e a do jogo para de andar.
	cena.cam.set_process(false)
	var camera := Camera3D.new()
	camera.name = "CameraDaFoto"
	cena._mundo.add_child(camera)
	camera.current = true
	var t := TerrainBuilder.TILE
	var larg := (float(g.width - 1) + FOLGA * 2.0) * t
	var fundo := (float(g.height - 1) + FOLGA * 2.0) * t
	var centro := Vector3(float(g.width - 1) * t * 0.5, 0.0, float(g.height - 1) * t * 0.5)
	## O tamanho ortografico e medido na VERTICAL da tela. Deitado pela
	## inclinacao, o fundo do mapa encolhe pelo seno; o predio alto, ao
	## contrario, cresce pelo cosseno. Os dois entram na conta, senao a fachada
	## do fundo sai por cima — que foi exatamente o defeito da primeira versao.
	var inc := deg_to_rad(INCLINACAO)
	var na_tela := fundo * sin(inc) + ALTO_DO_PREDIO * cos(inc)
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.size = maxf(larg, na_tela)
	camera.near = 0.05
	camera.far = 400.0
	var dist := 60.0
	camera.position = centro + Vector3(0.0, sin(inc), cos(inc)) * dist
	camera.look_at(centro, Vector3.UP)
	return camera


## A folha de contato (`TODAS.png`) nao sai daqui: quem monta e
## `tools/monta_folha.py`, rodado depois desta ferramenta. Tentei montar em
## GDScript e o arquivo saiu PRETO — `Image.load_from_file` nao leu os PNG que
## esta mesma execucao havia acabado de gravar, e um arquivo preto de 7 KB e
## pior que arquivo nenhum, porque parece pronto.
##
## A menor folga, em pixels, entre a cidade e a borda da foto. Mede as quatro
## quinas do mapa no chao e as duas de tras no alto do predio: sao esses seis
## pontos que encostam primeiro.
func _folga_na_tela(camera: Camera3D, g: BattleGrid) -> float:
	var t := TerrainBuilder.TILE
	var tela := Vector2(root.size)
	var pontos: Array[Vector3] = []
	for x: int in [0, g.width - 1]:
		for y: int in [0, g.height - 1]:
			pontos.append(Vector3(float(x) * t, 0.0, float(y) * t))
			pontos.append(Vector3(float(x) * t, ALTO_DO_PREDIO, float(y) * t))
	var menor := 1e9
	for p: Vector3 in pontos:
		var s := camera.unproject_position(p)
		menor = minf(menor, minf(minf(s.x, tela.x - s.x), minf(s.y, tela.y - s.y)))
	return menor


## Mais luz, so na foto: o sol do jogo e de fim de tarde e serve a cena, mas
## lado a lado as dezesseis ficavam escuras demais para comparar rua e telhado.
func _clarear(cena: VilaCena) -> void:
	var luz := DirectionalLight3D.new()
	luz.rotation_degrees = Vector3(-62.0, -24.0, 0.0)
	luz.light_energy = 0.75
	cena._mundo.add_child(luz)
	for filho in cena._mundo.get_children():
		if filho is WorldEnvironment:
			var env: Environment = (filho as WorldEnvironment).environment
			env.ambient_light_energy = 0.62
			env.ambient_light_color = Color(0.58, 0.60, 0.68)


func _leia_me(fichas: Array[String]) -> String:
	return """CIDADES DO MUNDO — para o cliente decidir NIVEL e LOJA
Tiradas do jogo em %s, depois da rodada das cidades densas.

Comece pelo `TODAS.png`: as dezesseis em quatro por quatro, na ordem da
campanha, para comparar densidade de uma olhada. Depois, uma imagem por cidade
nesta pasta, com o nome do id, para olhar uma por uma. Todas na MESMA escala e
no mesmo enquadramento: camera ortografica, quase de cima, com o mapa inteiro
e uma folga em volta. Sem HUD de proposito — o nome esta no arquivo e aqui.
Duas cidades podem ser comparadas lado a lado: o que parece maior E maior.

Escreva nas duas ultimas linhas de cada ficha:
  nivel: que nivel de progressao a cidade e (o que o grupo deve ter para chegar)
  loja:  se ela tem loja, e do que (hoje = o que ja existe no jogo)

"Bichos por perto" e o que HOJE mora perto dela: as masmorras do mesmo
macrobioma, com os bichos que ficam a vista dentro delas. Os campos de batalha
da regiao ainda nao tem elenco fixo escrito — eles sorteiam do bestiario —,
entao aparecem so pelo nome.

------------------------------------------------------------------------

%s""" % [Time.get_date_string_from_system(), "\n".join(fichas)]


func _ficha(id: String, g: BattleGrid) -> String:
	var v := Vilas.obter(id)
	var regiao := String(v.get("regiao", ""))
	var nome_regiao := regiao
	var macro := ""
	if MundoMapa.existe(regiao):
		nome_regiao = String(MundoMapa.REGIOES[regiao]["nome"])
		macro = String(MundoMapa.macrobioma(MundoMapa.bioma_de(regiao)).get("nome", ""))
	## O povoado nao guarda nome proprio: quem o nomeia e a vila da REGIAO, e e
	## esse nome que a HUD mostra (ver `VilaCena._montar_hud`). Ler so
	## `Vilas.nome` deixava a ficha com o nome em branco.
	var nome_no_jogo := Vilas.nome(id)
	if nome_no_jogo == "":
		nome_no_jogo = String(MundoMapa.vila_de(regiao).get("nome", id))
	var loja := "nao"
	for n: Dictionary in (v.get("npcs", []) as Array):
		if n.has("loja"):
			var itens: Array[String] = []
			for item: String in (n["loja"] as Array):
				itens.append(Lojas.nome(item))
			loja = "sim — %s (%s)" % [String(n["nome"]), ", ".join(itens)]
	var perto: Array[String] = []
	for m: String in Vilas.masmorras():
		var rm := String(Vilas.obter(m).get("regiao", ""))
		if MundoMapa.bioma_de(rm) != MundoMapa.bioma_de(regiao):
			continue
		var bs: Array[String] = []
		for b: Dictionary in Vilas.bichos(m):
			bs.append(String(b["bicho"]) + (" (chefe)" if bool(b.get("chefe", false)) else ""))
		perto.append("%s: %s" % [Vilas.nome(m), ", ".join(bs)])
	var campos: Array = MundoMapa.REGIOES[regiao]["campos"] if MundoMapa.existe(regiao) else []
	var nomes_campos: Array[String] = []
	for c: String in campos:
		nomes_campos.append(String(TerrainMaps.obter(c)["nome"]))
	var chao := 0
	var predios := 0
	for y in g.height:
		for x in g.width:
			var c2 := Vector2i(x, y)
			if g.pisavel(c2):
				chao += 1
			elif g.terreno(c2) == "coluna" and g.altura(c2) > 0:
				predios += 1
	return """id: %s
nome no jogo: %s      porte de hoje: %s
regiao: %s  (%s)
tamanho do mapa: %d x %d casas — %d de chao, %d de casa
moradores: %d     portas: %d
loja hoje: %s
batalhas da regiao: %s
bichos por perto: %s
nivel: ____
loja: ____
""" % [id, nome_no_jogo,
		String(MundoMapa.vila_de(regiao).get("porte", "—")),
		nome_regiao, macro, g.width, g.height, chao, predios,
		(v.get("npcs", []) as Array).size(), (v.get("portas", []) as Array).size(),
		loja, ", ".join(nomes_campos) if not nomes_campos.is_empty() else "—",
		"; ".join(perto) if not perto.is_empty() else "—"]
