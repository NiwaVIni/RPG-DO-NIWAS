extends Node

## Folha de contato dos sprites: todas as builds em todas as poses, num PNG so.
##
## Existe porque julgar arte pela captura do jogo nao funciona — o personagem
## aparece com 40 pixels de altura, de longe e parcialmente coberto. Aqui cada
## sprite sai no tamanho real, ampliado, com legenda.
##
##   godot --headless --path . res://tools/FolhaSprites.tscn

const POSES := ["parado", "parado2", "andar_a", "ataque", "magia", "dano"]
const ZOOM := 3
const MARGEM := 6

func _ready() -> void:
	var builds: Array = BuildLibrary.ids()
	var linhas := builds.size() + 3
	var colunas := POSES.size() + 1

	var cel_l := SpriteFactory.L * ZOOM + MARGEM
	var cel_a := SpriteFactory.A * ZOOM + MARGEM
	var folha := Image.create(colunas * cel_l, linhas * cel_a, false, Image.FORMAT_RGBA8)
	folha.fill(Color(0.20, 0.21, 0.26, 1.0))

	var y := 0
	for id in builds:
		var u := UnitFactory.do_personagem("Kael", String(id), 8)
		_linha(folha, u, y, cel_l, cel_a)
		y += 1

	for fam in ["Ecos", "Colossos", "Trapaceiros"]:
		var e := EnemyData.new()
		e.enemy_name = fam
		e.family = fam
		e.mhp = 10.0
		var u := UnitFactory.do_inimigo(e)
		_linha(folha, u, y, cel_l, cel_a)
		y += 1

	var destino := "user://folha_sprites.png"
	var erro := folha.save_png(destino)
	if erro == OK:
		print("FOLHA OK -> ", ProjectSettings.globalize_path(destino))
	else:
		printerr("FOLHA FALHOU ", erro)
	get_tree().quit(0 if erro == OK else 1)


func _linha(folha: Image, u: TacticalUnit, linha: int, cel_l: int, cel_a: int) -> void:
	## Coluna 0: o retrato do HUD, para conferir se combina com o boneco.
	var ret := SpriteFactory.retrato(u).get_image()
	_colar(folha, ret, 0, linha * cel_a + MARGEM / 2, cel_l)

	for i in range(POSES.size()):
		var img := SpriteFactory.sprite(u, POSES[i], false).get_image()
		_colar(folha, img, (i + 1) * cel_l, linha * cel_a + MARGEM / 2, 0)


## Cola ampliado com vizinho mais proximo. Ampliar aqui, e nao no visualizador,
## garante que eu veja exatamente os pixels que o jogo desenha.
func _colar(folha: Image, img: Image, x0: int, y0: int, _pad: int) -> void:
	for y in range(img.get_height()):
		for x in range(img.get_width()):
			var c := img.get_pixel(x, y)
			if c.a <= 0.0:
				continue
			for jy in range(ZOOM):
				for jx in range(ZOOM):
					var px := x0 + x * ZOOM + jx
					var py := y0 + y * ZOOM + jy
					if px >= 0 and py >= 0 and px < folha.get_width() and py < folha.get_height():
						folha.set_pixel(px, py, c)
