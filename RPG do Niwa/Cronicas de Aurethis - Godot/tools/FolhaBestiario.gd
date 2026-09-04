extends Node

## Folha de contato do BESTIÁRIO: os vinte e cinco inimigos, um por linha,
## agrupados por família.
##
## Existe pelo mesmo motivo da `FolhaElenco`, e por um a mais. O motivo comum é
## que julgar arte por captura de jogo não funciona: em campo a criatura tem
## trinta pixels e metade dela está atrás de outra. O motivo a mais é a
## COLUNA DE SILHUETA — a última de cada linha é o sprite achatado em preto
## sobre claro.
##
## Essa coluna é o teste que o bestiário reprovava. Enquanto havia três formas
## para oito famílias, dez inimigos saíam com a MESMA mancha preta e só a
## pintura os separava; e a pintura é a primeira coisa que a distância come.
## Se duas linhas da coluna de silhueta forem indistinguíveis, a família ainda
## não existe visualmente, por mais diferente que esteja a cor ao lado.
##
##   godot --headless --path . res://tools/FolhaBestiario.tscn

const PASTA := "res://data/enemies/"

## Ordem das famílias na folha. Fixa e escrita à mão para as três variantes de
## uma família caírem sempre em linhas vizinhas — comparar Comum com Ancestral
## é metade do que esta folha serve para conferir.
## Vinte e quatro famílias. Quem NÃO estiver aqui cai em -1 no `find` e sobe
## para o topo da folha misturado com os outros de -1 — o agrupamento por
## família some sem nenhum aviso. É o mesmo tipo de silêncio dos outros
## dicionários do bestiário, e por isso a lista é conferida por teste.
const ORDEM_FAMILIA := [
	## As oito antigas.
	"Chefes", "Guardioes de Pedra", "Geleiformes", "Wyrms",
	"Feras da Mare", "Trapaceiros das Sombras", "Espiritos Elementais", "Ecos",
	## As oito de criatura nova. Vizinhas de quem divide o contorno delas, de
	## propósito: é ao lado do vizinho que a coluna de silhueta cobra a
	## diferença, e a folha existe para essa cobrança ser fácil de fazer.
	"Alcateia da Nevoa", "Cardume", "Vespario", "Asas da Falesia",
	"Afogados", "Ossada", "Fungos da Mata", "Salteadores da Enseada",
	## Os oito chefes, na ordem em que o jogo os apresenta.
	"Alcateia de Grahl", "Contramestre", "Rei Vespa", "Boca da Enseada",
	"Mae Esporo", "Coroa Afogada", "Cantor de Pedra", "Wyrm Branca",
]

const COLUNAS_POSE := [
	["parado", SpriteFactory.FRENTE],
	["parado", SpriteFactory.COSTAS],
	["preparo2", SpriteFactory.FRENTE],
	["ataque", SpriteFactory.FRENTE],
	["dano", SpriteFactory.FRENTE],
]
const ZOOM := 2
const MARGEM := 6
const FUNDO := Color(0.20, 0.21, 0.26, 1.0)
## Fundo claro só atrás da silhueta: mancha preta sobre fundo escuro não se lê.
const FUNDO_SILHUETA := Color(0.78, 0.80, 0.86, 1.0)


func _ready() -> void:
	var fichas := _carregar()
	var cel_l := SpriteFactory.L * ZOOM + MARGEM
	var cel_a := SpriteFactory.A * ZOOM + MARGEM
	## Retrato + poses + silhueta.
	var colunas := COLUNAS_POSE.size() + 2
	var folha := Image.create(colunas * cel_l, fichas.size() * cel_a, false,
		Image.FORMAT_RGBA8)
	folha.fill(FUNDO)

	for i in range(fichas.size()):
		var ed: EnemyData = fichas[i]
		var u := UnitFactory.do_inimigo(ed)
		_linha(folha, u, i, cel_l, cel_a, colunas)
		var pal: Dictionary = SpriteFactory.PALETAS_INIMIGO.get(u.palette_key, {})
		print("  %-28s familia %-24s forma %-11s posto %d" % [
			ed.enemy_name, ed.family, String(pal.get("forma", "SEM PALETA")),
			SpriteFactory.posto_de(ed.enemy_name)])

	_tira_de_campo(fichas)
	_medir_custo(fichas)

	var destino := "user://folha_bestiario.png"
	var erro := folha.save_png(destino)
	if erro == OK:
		print("FOLHA OK -> ", ProjectSettings.globalize_path(destino))
	else:
		printerr("FOLHA FALHOU ", erro)
	get_tree().quit(0 if erro == OK else 1)


## Carrega os `.tres` e ordena por família (na ordem escrita acima) e por posto.
func _carregar() -> Array:
	var saida: Array = []
	var dir := DirAccess.open(PASTA)
	if dir == null:
		printerr("sem ", PASTA)
		return saida
	for f in dir.get_files():
		if f.ends_with(".tres"):
			saida.append(load(PASTA + f) as EnemyData)
	saida.sort_custom(func(a: EnemyData, b: EnemyData) -> bool:
		var ia := ORDEM_FAMILIA.find(a.family)
		var ib := ORDEM_FAMILIA.find(b.family)
		if ia != ib:
			return ia < ib
		var pa := SpriteFactory.posto_de(a.enemy_name)
		var pb := SpriteFactory.posto_de(b.enemy_name)
		if pa != pb:
			return pa < pb
		return a.enemy_name < b.enemy_name)
	return saida


func _linha(folha: Image, u: TacticalUnit, linha: int, cel_l: int, cel_a: int,
		colunas: int) -> void:
	var y0 := linha * cel_a + MARGEM / 2
	_colar(folha, SpriteFactory.retrato(u).get_image(), 0, y0, false)
	for i in range(COLUNAS_POSE.size()):
		var col: Array = COLUNAS_POSE[i]
		var img := SpriteFactory.sprite(u, String(col[0]), String(col[1])).get_image()
		_colar(folha, img, (i + 1) * cel_l, y0, false)
	## Última coluna: a mesma pose parada, só que chapada em preto.
	var x_sil := (colunas - 1) * cel_l
	for y in range(cel_a):
		for x in range(cel_l):
			folha.set_pixel(x_sil + x, linha * cel_a + y, FUNDO_SILHUETA)
	var s := SpriteFactory.sprite(u, "parado", SpriteFactory.FRENTE).get_image()
	_colar(folha, s, x_sil, y0, true)


func _colar(folha: Image, img: Image, x0: int, y0: int, chapado: bool) -> void:
	var fonte := img
	if chapado:
		## A silhueta: mesma forma, uma cor só. Feita ANTES de redimensionar, e
		## não depois, senão a média da redução devolveria meio-tom no contorno
		## e a "silhueta" sairia com borda cinza — que é exatamente o que ela
		## existe para não ter.
		fonte = img.duplicate()
		for y in range(fonte.get_height()):
			for x in range(fonte.get_width()):
				var c := fonte.get_pixel(x, y)
				if c.a > 0.004:
					fonte.set_pixel(x, y, Color(0.07, 0.06, 0.10, c.a))
	FolhaComum.colar(folha, fonte, x0, y0,
		SpriteFactory.L * ZOOM, SpriteFactory.A * ZOOM)


## Segunda folha: os vinte e cinco em FILA, no tamanho em que são desenhados e
## de novo reduzidos a 45%.
##
## A folha grande é ampliada três vezes, e ampliação perdoa quase tudo. Esta
## aqui é a prova dura: 45% de 80 linhas é mais ou menos o que o inimigo ocupa
## no alvo do SubViewport num plano geral. Se a família ainda se reconhece nessa
## fileira, ela se reconhece no jogo; se virar borrão igual ao do vizinho, a
## silhueta não estava resolvida — estava só colorida.
func _tira_de_campo(fichas: Array) -> void:
	var l := SpriteFactory.L
	var a := SpriteFactory.A
	var pequeno := 0.45
	var lp := int(float(l) * pequeno)
	var ap := int(float(a) * pequeno)
	var tira := Image.create(fichas.size() * l, a + ap + 8, false, Image.FORMAT_RGBA8)
	tira.fill(FUNDO)
	for i in range(fichas.size()):
		var ed: EnemyData = fichas[i]
		var u := UnitFactory.do_inimigo(ed)
		var img := SpriteFactory.sprite(u, "parado", SpriteFactory.FRENTE).get_image()
		## Normaliza para o quadro da tira ANTES de qualquer conta.
		##
		## A arte desenhada vem a 128×160 e o boneco gerado a 64×80. Sem isto o
		## `blend_rect` abaixo copiaria o retângulo 64×80 do CANTO da imagem
		## grande — ou seja, mostraria o ombro esquerdo do bicho e chamaria
		## aquilo de silhueta. E o pior é que a tira continuaria sendo gerada.
		if img.get_width() != l or img.get_height() != a:
			img = img.duplicate()
			img.resize(l, a, Image.INTERPOLATE_LANCZOS)
		tira.blend_rect(img, Rect2i(0, 0, l, a), Vector2i(i * l, 0))
		var mini := img.duplicate() as Image
		## Bilinear, e não vizinho mais próximo: é o que o mipmap do sprite em
		## campo faz. Reduzir com vizinho mais próximo jogaria fora metade das
		## linhas e mostraria um estrago que o jogo não tem.
		mini.resize(lp, ap, Image.INTERPOLATE_BILINEAR)
		tira.blend_rect(mini, Rect2i(0, 0, lp, ap),
			Vector2i(i * l + (l - lp) / 2, a + 6))
	var destino := "user://folha_bestiario_campo.png"
	if tira.save_png(destino) == OK:
		print("TIRA OK -> ", ProjectSettings.globalize_path(destino))


## O mesmo custo medido na `FolhaElenco`, do lado do bestiário. Aqui interessa
## menos o teto e mais a CHEGADA: reforço inimigo entra no meio da batalha pelo
## mesmo caminho que o aliado substituído.
func _medir_custo(fichas: Array) -> void:
	print("
--- custo de geração (bestiário) ---")
	var vistas := [SpriteFactory.FRENTE, SpriteFactory.COSTAS]
	SpriteFactory.limpar_cache()
	var u0 := UnitFactory.do_inimigo(fichas[0] as EnemyData)
	var t0 := Time.get_ticks_usec()
	for vista: String in vistas:
		SpriteFactory.sprite(u0, "parado", vista)
	SpriteFactory.retrato(u0)
	print("  chegada de 1 inimigo (2 vistas + retrato): %.1f ms" % [
		float(Time.get_ticks_usec() - t0) / 1000.0])

	SpriteFactory.limpar_cache()
	var t1 := Time.get_ticks_usec()
	var n := 0
	for f: EnemyData in fichas:
		var u := UnitFactory.do_inimigo(f)
		SpriteFactory.retrato(u)
		for pose: String in SpriteFactory.POSES.keys():
			for vista: String in vistas:
				SpriteFactory.sprite(u, pose, vista)
				n += 1
	var total := float(Time.get_ticks_usec() - t1) / 1000.0
	print("  pré-aquecimento: %d inimigos, %d desenhos, %.0f ms (%.2f ms cada)" % [
		fichas.size(), n, total, total / maxf(float(n), 1.0)])
	print("  cache: %d entradas, ~%.1f MiB" % [
		SpriteFactory.tamanho_do_cache(), SpriteFactory.memoria_do_cache_kib() / 1024.0])
