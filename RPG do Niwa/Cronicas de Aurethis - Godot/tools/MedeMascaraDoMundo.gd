extends SceneTree

## Mede a mascara de caminhada das quatro pinturas do mapa-mundi e GRAVA a
## captura de cada uma, com a mascara pintada por cima.
##
##   godot --path . --headless --script res://tools/MedeMascaraDoMundo.gd
##
## A captura sai da MESMA classe que o jogo usa (`MascaraDoMundo`), e nao de uma
## segunda conta feita aqui. Captura tirada por um caminho paralelo prova que o
## caminho paralelo funciona, e e justamente o que nao interessa.
##
## Imprime, por pintura: quanto a mascara fecha, quantas celulas sao DUVIDOSAS
## (trocam de lado se o limiar andar a tolerancia declarada abaixo) e em que
## celula cada regiao caiu.

const TOL_AZUL := 4
const TOL_BRILHO := 15
const SAIDA := "res://capturas/mascara_do_mundo"


func _initialize() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(SAIDA))
	for macro: Dictionary in MundoMapa.MACROBIOMAS:
		var bioma := String(macro["id"])
		var tex := load(String(macro["arte"])) as Texture2D
		var img := tex.get_image().duplicate() as Image
		img.convert(Image.FORMAT_RGBA8)
		img.resize(MascaraDoMundo.LARGURA, MascaraDoMundo.ALTURA, MascaraDoMundo.ENCOLHE)
		var fecha := 0
		var duvida := 0
		for y in MascaraDoMundo.ALTURA:
			for x in MascaraDoMundo.LARGURA:
				var c := img.get_pixel(x, y)
				var r := int(c.r * 255.0)
				var g := int(c.g * 255.0)
				var b := int(c.b * 255.0)
				var azul := b - maxi(r, g)
				var brilho := maxi(r, maxi(g, b))
				var frouxo := azul >= MascaraDoMundo.AZUL_MINIMO - TOL_AZUL \
					and brilho <= MascaraDoMundo.BRILHO_MAXIMO + TOL_BRILHO
				var apertado := azul >= MascaraDoMundo.AZUL_MINIMO + TOL_AZUL \
					and brilho <= MascaraDoMundo.BRILHO_MAXIMO - TOL_BRILHO
				if azul >= MascaraDoMundo.AZUL_MINIMO and brilho <= MascaraDoMundo.BRILHO_MAXIMO:
					fecha += 1
				if frouxo and not apertado:
					duvida += 1
		var n := MascaraDoMundo.LARGURA * MascaraDoMundo.ALTURA
		## DOIS numeros, e eles sao diferentes de proposito:
		##
		## - "cor" e o que o LIMIAR sozinho fecharia, contado aqui. So serve de
		##   companhia para a contagem de duvidosas, que e sobre o limiar.
		## - "mascara" e o que o jogo usa de verdade, PERGUNTADO a classe e nao
		##   recontado aqui — ela ainda apaga as pocas menores que
		##   `MANCHA_MINIMA`, e bioma sem regra conferida devolve zero porque
		##   nao tem mascara nenhuma.
		##
		## Recontar aqui seria uma segunda fonte de verdade sobre o mesmo
		## numero, e e exatamente assim que uma ferramenta de medicao passa a
		## concordar consigo mesma e discordar do jogo.
		## AS TRES COLUNAS RESPONDEM A COISAS DIFERENTES, e desde que a camada
		## pintada existe duas delas falam da DERIVACAO e nao do que o jogo usa:
		##
		##   cor        o que o limiar fecharia — derivacao, contada aqui;
		##   mascara    o que o jogo USA, perguntado a classe (camada, se houver);
		##   duvidosas  a fronteira do LIMIAR, nao a da camada.
		##
		## Por isso a linha diz de onde a mascara veio. Ler "fiordes, duvidosas
		## 23%" como fragilidade da camada e erro: a camada e um PNG preto e
		## branco com corte em 128 e nao tem fronteira nenhuma. O 23% e a
		## fragilidade da RECEITA que gerou o rascunho — se alguem repintar a
		## arte e rodar o gerador de novo, e naquele bioma que o resultado mais
		## se mexe.
		print("%-10s regra=%s (%s)  cor %5.1f%%  mascara %5.1f%%  duvidosas-do-limiar %5.2f%% (%d de %d)"
			% [bioma, "sim" if MascaraDoMundo.tem_regra(bioma) else "NAO",
				"camada" if MascaraDoMundo.tem_camada(bioma) else "derivada",
				100.0 * fecha / n, 100.0 * MascaraDoMundo.fracao_fechada(bioma),
				100.0 * duvida / n, duvida, n])
		_corpos_de_dentro(bioma)
		_capturar(bioma, macro)
	quit(0)


## A pintura inteira com a mascara por cima: MAGENTA onde a mascara barra,
## AMARELO nas celulas duvidosas (as que trocam de lado se o limiar andar a
## tolerancia declarada), e um circulo em cada regiao. O olho tem de poder
## dizer "isto aqui e mar" sem acreditar em nenhum numero.
##
## Para os biomas SEM regra a captura mostra o que a derivacao DIRIA, pedindo
## `MascaraDoMundo.derivar` — e nao a mascara vazia que o jogo usa. Sem isso a
## captura dos tres era a pintura limpa, que nao mostra nem o acerto nem o
## erro: e justamente nesses tres que o cliente precisa ver POR QUE a cor nao
## serve. Em dois deles o que se ve e nada pintado de magenta, e esse nada e o
## achado — a derivacao por cor nao e imprecisa no Ambar e no Veu Rubro, ela e
## inerte.
func _capturar(bioma: String, macro: Dictionary) -> void:
	var tex := load(String(macro["arte"])) as Texture2D
	var img := tex.get_image().duplicate() as Image
	img.convert(Image.FORMAT_RGBA8)
	img.resize(724, 543, Image.INTERPOLATE_LANCZOS)
	var m := MascaraDoMundo.mascara(bioma)
	var tem := MascaraDoMundo.tem_regra(bioma)
	if m.is_empty():
		m = MascaraDoMundo.derivar(tex.get_image())
	var duvidosa := _duvidosas(tex.get_image())
	var L := MascaraDoMundo.LARGURA
	var A := MascaraDoMundo.ALTURA
	for y in 543:
		for x in 724:
			var cx := clampi(int(x * L / 724.0), 0, L - 1)
			var cy := clampi(int(y * A / 543.0), 0, A - 1)
			var i := cy * L + cx
			if m[i] == 0:
				img.set_pixel(x, y, img.get_pixel(x, y).lerp(Color.MAGENTA, 0.7))
			elif duvidosa[i] == 1:
				img.set_pixel(x, y, img.get_pixel(x, y).lerp(Color.YELLOW, 0.5))
	for id: String in MundoMapa.regioes_do_bioma(bioma):
		var p: Vector2 = MundoMapa.REGIOES[id]["pos"]
		var cx := int(p.x * 724.0)
		var cy := int(p.y * 543.0)
		var cor := Color.GREEN if MascaraDoMundo.caminhavel(bioma, p) else Color.RED
		for a in 48:
			var ang := TAU * a / 48.0
			var x := cx + int(cos(ang) * 9.0)
			var y := cy + int(sin(ang) * 9.0)
			if x >= 0 and x < 724 and y >= 0 and y < 543:
				img.set_pixel(x, y, cor)
	var nome := bioma if tem else bioma + "_derivado"
	var caminho := ProjectSettings.globalize_path("%s/%s.png" % [SAIDA, nome])
	img.save_png(caminho)
	print("   captura: %s%s" % [caminho,
		"" if tem else "   (o que a cor DIRIA; o jogo nao usa)"])


## As celulas duvidosas, uma por celula da grade: 1 quando a celula troca de
## lado se o limiar andar a tolerancia declarada no topo.
##
## A conta e a mesma de `_initialize`, e isso e uma fonte de verdade repetida
## dentro da propria ferramenta — fica aqui porque a classe nao expoe duvida,
## e so a ferramenta se interessa por ela. Se um dia a classe expor, as duas
## somem e sobra a dela.
func _duvidosas(pintura: Image) -> PackedByteArray:
	var img := MascaraDoMundo.reduzir(pintura)
	var d := PackedByteArray()
	d.resize(MascaraDoMundo.LARGURA * MascaraDoMundo.ALTURA)
	for y in MascaraDoMundo.ALTURA:
		for x in MascaraDoMundo.LARGURA:
			var c := img.get_pixel(x, y)
			var azul := MascaraDoMundo.dominancia_azul(c)
			var brilho := MascaraDoMundo.brilho(c)
			var frouxo := azul >= MascaraDoMundo.AZUL_MINIMO - TOL_AZUL \
					and brilho <= MascaraDoMundo.BRILHO_MAXIMO + TOL_BRILHO
			var apertado := azul >= MascaraDoMundo.AZUL_MINIMO + TOL_AZUL \
					and brilho <= MascaraDoMundo.BRILHO_MAXIMO - TOL_BRILHO
			d[y * MascaraDoMundo.LARGURA + x] = 1 if frouxo and not apertado else 0
	return d


## Os corpos fechados que NAO encostam na borda da pintura.
##
## O mar encosta; um lago de verdade pode nao encostar; e uma sombra que
## sobreviveu aos dois cortes de tamanho tambem nao encosta. Entao este numero
## nao acusa defeito sozinho — ele diz ONDE OLHAR na captura, que e o que uma
## medicao pode honestamente fazer com uma derivacao por cor.
##
## A varredura e de `MascaraDoMundo.corpos_de_dentro`, e nao refeita aqui: a
## suite cobra o mesmo numero, e numero contado em dois lugares e numero que um
## dia discorda de si mesmo.
func _corpos_de_dentro(bioma: String) -> void:
	var corpos := MascaraDoMundo.corpos_de_dentro(bioma)
	if corpos.is_empty():
		return
	var texto: Array[String] = []
	for c: Array in corpos:
		var i: int = c[1]
		texto.append("%d em (%.2f, %.2f)" % [c[0],
			float(i % MascaraDoMundo.LARGURA) / MascaraDoMundo.LARGURA,
			float(i / MascaraDoMundo.LARGURA) / MascaraDoMundo.ALTURA])
	print("   corpos fechados longe da borda: %d  %s" % [corpos.size(), texto])
