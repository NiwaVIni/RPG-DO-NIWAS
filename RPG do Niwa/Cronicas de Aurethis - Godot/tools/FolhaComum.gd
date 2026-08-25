class_name FolhaComum
extends RefCounted

## O que as cinco folhas de conferência têm em comum: colar um sprite na folha.
##
## As cinco (`FolhaElenco`, `FolhaGolpe`, `FolhaArmas`, `FolhaBestiario`,
## `FolhaSprites`) tinham a mesma função `_colar` copiada cinco vezes, e ela
## carregava a mesma suposição nas cinco: **todo sprite tem 64×80**, então
## ampliar por `ZOOM` inteiro dá a célula da folha.
##
## Isso deixou de valer quando o recorte passou a gravar a arte desenhada a
## 128×160 (ver `tools/corta_folhas.py`). Com a suposição errada as folhas não
## quebraram — quebrar seria melhor. Elas continuaram desenhando, com cada
## sprite ocupando o dobro da célula dele, e o resultado foi um mosaico onde
## cada linha invadia a de baixo e ninguém dava para conferir.
##
## Aqui a célula manda: o desenho é levado ao tamanho dela seja qual for o
## tamanho de origem. É o único jeito de uma folha de conferência continuar
## servindo para conferir quando as fontes têm resoluções diferentes — e é
## justamente numa folha dessas que se quer ver os dois lado a lado.


## Cola `img` num quadro de `cel_l × cel_a` com canto em (x0, y0).
##
## A ampliação é por VIZINHO MAIS PRÓXIMO e a redução por LANCZOS, pelo mesmo
## motivo de sempre: ampliar arte de pixel interpolando lava a aresta, e reduzir
## sem média come linha sim, linha não.
static func colar(folha: Image, img: Image, x0: int, y0: int,
		cel_l: int, cel_a: int) -> void:
	if img == null or folha == null:
		return
	var fonte := img
	if img.get_width() != cel_l or img.get_height() != cel_a:
		fonte = img.duplicate()
		fonte.resize(cel_l, cel_a,
			Image.INTERPOLATE_NEAREST if cel_l >= img.get_width()
			else Image.INTERPOLATE_LANCZOS)
	for y in range(fonte.get_height()):
		var py := y0 + y
		if py < 0 or py >= folha.get_height():
			continue
		for x in range(fonte.get_width()):
			var px := x0 + x
			if px < 0 or px >= folha.get_width():
				continue
			var c := fonte.get_pixel(x, y)
			if c.a <= 0.004:
				continue
			folha.set_pixel(px, py, folha.get_pixel(px, py).lerp(c, c.a))
