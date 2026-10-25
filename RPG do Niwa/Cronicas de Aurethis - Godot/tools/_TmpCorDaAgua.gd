extends SceneTree

func _initialize() -> void:
	for macro: Dictionary in MundoMapa.MACROBIOMAS:
		var bioma := String(macro["id"])
		var tex := load(String(macro["arte"])) as Texture2D
		var img := tex.get_image().duplicate() as Image
		img.convert(Image.FORMAT_RGBA8)
		var hist := {}
		var melhor := Color.BLACK
		var melhor_d := -999
		for y in range(0, img.get_height(), 2):
			for x in range(0, img.get_width(), 2):
				var c := img.get_pixel(x, y)
				var r := int(c.r * 255.0)
				var g := int(c.g * 255.0)
				var b := int(c.b * 255.0)
				var d := b - r
				if d > melhor_d:
					melhor_d = d
					melhor = c
				for k in [10, 20, 30, 40, 60]:
					if d >= k:
						hist[k] = int(hist.get(k, 0)) + 1
		var tot := (img.get_height() / 2) * (img.get_width() / 2)
		var linha := ""
		for k in [10, 20, 30, 40, 60]:
			linha += "  b-r>=%d: %.2f%%" % [k, 100.0 * float(hist.get(k, 0)) / tot]
		print("%-11s mais azul rgb(%d,%d,%d) d=%d%s" % [bioma,
			int(melhor.r * 255), int(melhor.g * 255), int(melhor.b * 255), melhor_d, linha])
	quit(0)
