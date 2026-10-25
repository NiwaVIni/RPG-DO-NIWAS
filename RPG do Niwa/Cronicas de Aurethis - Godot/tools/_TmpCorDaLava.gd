extends SceneTree

func _initialize() -> void:
	for macro: Dictionary in MundoMapa.MACROBIOMAS:
		var bioma := String(macro["id"])
		if bioma != "veu_rubro" and bioma != "ambar":
			continue
		var img := (load(String(macro["arte"])) as Texture2D).get_image().duplicate() as Image
		img.convert(Image.FORMAT_RGBA8)
		var hist := {}
		var tot := 0
		for y in range(0, img.get_height(), 2):
			for x in range(0, img.get_width(), 2):
				var c := img.get_pixel(x, y)
				var r := int(c.r * 255.0)
				var b := int(c.b * 255.0)
				tot += 1
				for k in [60, 90, 120, 150]:
					if r - b >= k and r >= 170:
						hist[k] = int(hist.get(k, 0)) + 1
		var linha := ""
		for k in [60, 90, 120, 150]:
			linha += "  r-b>=%d e r>=170: %.2f%%" % [k, 100.0 * float(hist.get(k, 0)) / tot]
		print("%-11s%s" % [bioma, linha])
	quit(0)
