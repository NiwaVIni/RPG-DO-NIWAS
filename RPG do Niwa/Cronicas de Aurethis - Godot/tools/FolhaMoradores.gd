extends Node

## Folha de contato dos MORADORES: os dez, nas três vistas, sobre o chão da rua.
##
## Existe pela mesma razão da folha dos heróis — arte não se julga pela captura
## do jogo — e responde a uma pergunta específica que o cenário fez: **dá para
## ver a pessoa contra o calçamento escuro?** Por isso o fundo desta folha não é
## neutro: é 0,235, o valor medido da rua da vila. Uma folha de fundo claro
## aprovaria roupa que some em jogo.
##
##   godot --headless --path . res://tools/FolhaMoradores.tscn

const Moradores := preload("res://scripts/npc/Moradores.gd")

const FUNDO_DA_RUA := Color(0.235, 0.235, 0.235, 1.0)
const ESC := 2
const MARGEM := 6

func _ready() -> void:
	var vistas := [SpriteFactory.FRENTE, SpriteFactory.COSTAS, SpriteFactory.PERFIL]
	var linhas: Array[Image] = []
	var faltando: Array[String] = []
	for i in Moradores.quantos():
		var m := Moradores.de(i)
		var u := Moradores.unidade(String(m["id"]))
		if u == null:
			faltando.append(String(m["id"]))
			continue
		var partes: Array[Image] = []
		for v in vistas:
			var t := SpriteFactory.sprite(u, "parado", v)
			if t == null:
				faltando.append("%s/vista%d" % [m["id"], v])
				continue
			partes.append(t.get_image())
		if partes.is_empty():
			continue
		var larg := 0
		for im in partes:
			larg += im.get_width() + MARGEM
		var junta := Image.create(larg, partes[0].get_height(), false, Image.FORMAT_RGBA8)
		junta.fill(Color(0, 0, 0, 0))
		var x := 0
		for im in partes:
			junta.blit_rect(im, Rect2i(Vector2i.ZERO, im.get_size()), Vector2i(x, 0))
			x += im.get_width() + MARGEM
		linhas.append(junta)
		print("  %2d  %-16s %-8s %s" % [i, m["id"], m["sexo"], m["traje"]])

	if linhas.is_empty():
		print("NADA GERADO")
		get_tree().quit(1)
		return
	var W := 0
	var H := 0
	for im in linhas:
		W = maxi(W, im.get_width())
		H += im.get_height() + MARGEM
	var folha := Image.create(W * ESC, H * ESC, false, Image.FORMAT_RGBA8)
	folha.fill(FUNDO_DA_RUA)
	var y := 0
	for im in linhas:
		var g := im.duplicate() as Image
		g.resize(im.get_width() * ESC, im.get_height() * ESC, Image.INTERPOLATE_NEAREST)
		folha.blit_rect_mask(g, g, Rect2i(Vector2i.ZERO, g.get_size()), Vector2i(0, y * ESC))
		y += im.get_height() + MARGEM
	if not faltando.is_empty():
		print("FALTOU: %s" % ", ".join(faltando))
	var destino := "user://folha_moradores.png"
	folha.save_png(destino)
	print("FOLHA OK -> %s  (%dx%d)" % [ProjectSettings.globalize_path(destino),
		folha.get_width(), folha.get_height()])
	get_tree().quit()
