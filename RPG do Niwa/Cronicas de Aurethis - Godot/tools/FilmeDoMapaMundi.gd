extends SceneTree

## A PERNA do boneco no mapa-mundi, em imagem (cliente, 02/10/2026: "o boneco
## desliza com a perna parada").
##
##   godot --path . --script res://tools/FilmeDoMapaMundi.gd
##
## Sem `--headless`: precisa desenhar. E sem `--fixed-fps` de propósito — este
## filme NÃO depende do relógio da máquina. O passo entra em `andar()` com o
## delta escrito à mão (1/60), então o que a tira mostra é função só da
## distância andada, e sai igual numa máquina rápida e numa lenta. É o
## contrário do filme da caminhada em 3D, que fotografa o motor rodando sozinho
## e por isso precisa da trava.
##
## Três tiras, e cada recorte sai numa TROCA de desenho — repetir o mesmo
## quadro seis vezes só gasta papel:
##   1. andando para a DIREITA;
##   2. andando para a ESQUERDA, que usa as mesmas células espelhadas (é onde
##      se vê se o pé troca de lado no meio da passada);
##   3. andando DE LEVE, com a direção em 8% — se o desenho piscasse entre
##      passagem e contato, é aqui que apareceria.

const PASTA := "res://capturas/mundo"
const QUADROS := 420
## Recorte apertado em volta do boneco e AMPLIADO: a 1x ele tem 94 px de
## altura na tela de 720, e perna de 94 px nao se olha com olho.
const RECORTE := Vector2i(150, 190)
const AMPLIA := 3
const POR_TIRA := 8
const FAIXA := 26
const TELA := Vector2i(1280, 720)

var _tela: MundoScreen = null


func _initialize() -> void:
	_rodar.call_deferred()


func _rodar() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(PASTA))
	root.size = TELA
	_tela = MundoScreen.new()
	root.add_child(_tela)
	_tela.abrir(ProgressoMundo.inicial())
	_tela.arte_do_heroi = "thauan_final"
	## Desliga o `_process` da tela: ele lê o teclado e, sem tecla apertada,
	## manda PARAR. Quem anda aqui é a ferramenta, chamando `andar()` com o
	## delta na mão — com o `_process` ligado, a tela parava entre o passo e o
	## desenho e todo painel sairia no quadro de parado.
	_tela.set_process(false)

	var tiras: Array[Image] = []
	tiras.append(await _tira(Vector2.RIGHT, "direita — a passada inteira"))
	tiras.append(await _tira(Vector2.LEFT, "esquerda — as mesmas células, espelhadas"))
	tiras.append(await _tira(Vector2(0.08, 0.0), "de leve — o desenho avança, não pisca"))

	var larg := 0
	var alt := 0
	for t: Image in tiras:
		larg = maxi(larg, t.get_width())
		alt += t.get_height()
	var folha := Image.create(larg, alt, false, Image.FORMAT_RGBA8)
	folha.fill(Color(0.055, 0.055, 0.07))
	var y := 0
	for t: Image in tiras:
		folha.blit_rect(t, Rect2i(Vector2i.ZERO, t.get_size()), Vector2i(0, y))
		y += t.get_height()
	var saida := PASTA + "/perna_no_mapa.png"
	folha.save_png(saida)
	print("tira do mapa-mundi: %s" % saida)
	quit()


## Anda numa direção e recorta UM quadro por troca de desenho.
func _tira(dir: Vector2, rotulo: String) -> Image:
	_tela.heroi = Vector2(0.5, 0.5)
	_tela.andar(dir, 1.0 / 60.0)
	var recortes: Array[Image] = []
	var quais: Array[int] = []
	var anterior := -1
	for i in QUADROS:
		if recortes.size() >= POR_TIRA:
			break
		_tela.andar(dir, 1.0 / 60.0)
		var q := _tela.quadro_do_heroi()
		if q == anterior:
			continue
		anterior = q
		quais.append(q)
		recortes.append(await _recorte())
	print("%-46s %s" % [rotulo, quais])

	var passo := RECORTE * AMPLIA
	var tira := Image.create(passo.x * POR_TIRA, passo.y + FAIXA, false, Image.FORMAT_RGBA8)
	tira.fill(Color(0.055, 0.055, 0.07))
	for i in recortes.size():
		var g := recortes[i]
		g.resize(passo.x, passo.y, Image.INTERPOLATE_NEAREST)
		tira.blit_rect(g, Rect2i(Vector2i.ZERO, passo), Vector2i(i * passo.x, FAIXA))
	return tira


## Um recorte em volta do boneco. A pintura é centrada nele, então o pé está no
## meio da tela — menos nas bordas do mapa, e por isso o boneco começa sempre
## no meio da pintura.
func _recorte() -> Image:
	_tela._mapa.queue_redraw()
	await process_frame
	await process_frame
	var img := root.get_texture().get_image()
	## A textura do viewport não vem no mesmo formato da folha, e `blit_rect`
	## recusa formatos diferentes sem dizer qual é qual.
	img.convert(Image.FORMAT_RGBA8)
	var area := _tela.vista_da_arte(Vector2(root.size))
	var pe := area.position + area.size * _tela.heroi
	var canto := Vector2i(
		clampi(int(pe.x) - RECORTE.x / 2, 0, img.get_width() - RECORTE.x),
		clampi(int(pe.y) - int(RECORTE.y * 0.80), 0, img.get_height() - RECORTE.y))
	return img.get_region(Rect2i(canto, RECORTE))
