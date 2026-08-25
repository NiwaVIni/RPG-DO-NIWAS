class_name RetroTexture
extends RefCounted

## Fábrica de texturas desenhadas em código.
##
## Tudo aqui é gerado, nada é carregado de arquivo. Duas razões: o projeto não
## pode reaproveitar asset de procedência duvidosa, e textura pequena com ruído
## é exatamente a estética de PS1 que a gente quer — 32x32 com granulação, vista
## com filtro nearest, dá o grão certo sem precisar simular sujeira depois.
##
## As texturas são cacheadas por chave: o terreno tem 143 tiles e seria
## desperdício gerar a mesma laje 60 vezes.

const TAM := 32

static var _cache: Dictionary = {}


## Ruído determinístico de 2 dimensões. Não uso FastNoiseLite porque preciso de
## granulação por PIXEL, sem interpolação — é o grão que faz parecer PS1, e um
## ruído suave entregaria o oposto.
static func _grao(x: int, y: int, semente: int) -> float:
	var n := (x * 374761393 + y * 668265263 + semente * 1274126177) & 0x7FFFFFFF
	n = (n ^ (n >> 13)) * 1274126177
	n = n & 0x7FFFFFFF
	return float(n % 1000) / 1000.0


## Ruído em blocos maiores, para manchas em vez de chiado. `escala` = lado do
## bloco em pixels.
static func _mancha(x: int, y: int, semente: int, escala: int) -> float:
	return _grao(int(x / escala), int(y / escala), semente)


static func _finalizar(img: Image, chave: String) -> ImageTexture:
	var t := ImageTexture.create_from_image(img)
	_cache[chave] = t
	return t


## Piso de pedra: base fria, variação de bloco, veios claros e cantos gastos.
static func laje(semente: int = 1, base := Color(0.52, 0.51, 0.48)) -> ImageTexture:
	var chave := "laje_%d_%s" % [semente, base.to_html(false)]
	if _cache.has(chave):
		return _cache[chave]

	var img := Image.create(TAM, TAM, false, Image.FORMAT_RGB8)
	for y in range(TAM):
		for x in range(TAM):
			var c := base
			## Manchas largas de tonalidade — a pedra não é uniforme.
			c = c.lightened((_mancha(x, y, semente, 8) - 0.5) * 0.16)
			## Grão fino por cima, o "ruído de textura comprimida".
			c = c.lightened((_grao(x, y, semente) - 0.5) * 0.10)
			## Veio claro ocasional, cortando na diagonal.
			if _grao(x + y, y, semente + 7) > 0.972:
				c = c.lightened(0.14)
			## Borda gasta: escurece o perímetro do tile para a grade se ler
			## sozinha, sem precisar de linha desenhada por cima.
			var borda := mini(mini(x, y), mini(TAM - 1 - x, TAM - 1 - y))
			if borda < 2:
				c = c.darkened(0.22 - borda * 0.08)
			img.set_pixel(x, y, c)
	return _finalizar(img, chave)


## Musgo: pedra por baixo, tufos verdes por cima, com bordas irregulares.
##
## As duas cores entram por parametro porque este mesmo desenho serve de chao
## de mata (verde sobre terra), de neve suja (branco sobre pedra) e de limo de
## cisterna (verde-azulado sobre laje molhada). E o mesmo ALGORITMO — manchas
## de uma cor invadindo outra — e trocar o par de cores basta para mudar o
## lugar. Gerar uma funcao nova por bioma seria copiar o mesmo laco cinco vezes.
static func musgo(semente: int = 2, pedra := Color(0.44, 0.45, 0.41),
		verde := Color(0.31, 0.42, 0.24)) -> ImageTexture:
	var chave := "musgo_%d_%s_%s" % [semente, pedra.to_html(false), verde.to_html(false)]
	if _cache.has(chave):
		return _cache[chave]

	var img := Image.create(TAM, TAM, false, Image.FORMAT_RGB8)
	for y in range(TAM):
		for x in range(TAM):
			var densidade := _mancha(x, y, semente, 6) * 0.6 + _grao(x, y, semente + 3) * 0.4
			var c: Color = pedra.lerp(verde, clampf(densidade * 1.5 - 0.25, 0.0, 1.0))
			c = c.lightened((_grao(x, y, semente + 11) - 0.5) * 0.12)
			var borda := mini(mini(x, y), mini(TAM - 1 - x, TAM - 1 - y))
			if borda < 2:
				c = c.darkened(0.20 - borda * 0.07)
			img.set_pixel(x, y, c)
	return _finalizar(img, chave)


## Escombro: cacos claros e sombras fundas entre eles. Lê como "custa mais".
static func escombro(semente: int = 3, base := Color(0.46, 0.43, 0.40)) -> ImageTexture:
	var chave := "escombro_%d_%s" % [semente, base.to_html(false)]
	if _cache.has(chave):
		return _cache[chave]

	var img := Image.create(TAM, TAM, false, Image.FORMAT_RGB8)
	for y in range(TAM):
		for x in range(TAM):
			## Blocos de 4px com brilho próprio simulam cacos de tamanhos vários.
			var caco := _mancha(x, y, semente, 4)
			var c := base.lightened((caco - 0.5) * 0.45)
			## Fresta escura entre cacos.
			if _mancha(x, y, semente + 5, 4) > 0.82:
				c = c.darkened(0.40)
			c = c.lightened((_grao(x, y, semente + 2) - 0.5) * 0.12)
			img.set_pixel(x, y, c)
	return _finalizar(img, chave)


## Água rasa: azul esverdeado com faixas claras horizontais.
static func agua(semente: int = 4, fundo := Color(0.16, 0.28, 0.33),
		brilho := Color(0.45, 0.68, 0.72)) -> ImageTexture:
	var chave := "agua_%d_%s_%s" % [semente, fundo.to_html(false), brilho.to_html(false)]
	if _cache.has(chave):
		return _cache[chave]

	var img := Image.create(TAM, TAM, false, Image.FORMAT_RGB8)
	for y in range(TAM):
		for x in range(TAM):
			## Onda em faixas: o suficiente para ler como líquido parado.
			var onda := sin(float(y) * 0.55 + sin(float(x) * 0.3) * 1.4) * 0.5 + 0.5
			var c: Color = fundo.lerp(brilho, pow(onda, 3.0) * 0.55)
			c = c.lightened((_grao(x, y, semente) - 0.5) * 0.08)
			img.set_pixel(x, y, c)
	return _finalizar(img, chave)


## Lateral dos degraus: mais escura e listrada, para a altura ficar legível de
## qualquer ângulo da câmera.
static func parede(semente: int = 5, base := Color(0.34, 0.33, 0.31)) -> ImageTexture:
	var chave := "parede_%d_%s" % [semente, base.to_html(false)]
	if _cache.has(chave):
		return _cache[chave]

	var img := Image.create(TAM, TAM, false, Image.FORMAT_RGB8)
	for y in range(TAM):
		for x in range(TAM):
			var c := base.lightened((_mancha(x, y, semente, 8) - 0.5) * 0.14)
			## Fiadas horizontais: a junta entre blocos de alvenaria.
			if y % 8 == 0:
				c = c.darkened(0.30)
			## Junta vertical alternada, para não virar listra de código de barras.
			var deslocamento := 4 if int(y / 8) % 2 == 0 else 0
			if (x + deslocamento) % 8 == 0:
				c = c.darkened(0.18)
			c = c.lightened((_grao(x, y, semente + 1) - 0.5) * 0.08)
			img.set_pixel(x, y, c)
	return _finalizar(img, chave)


## Coluna quebrada: pedra clara, canelada na vertical.
static func coluna(semente: int = 6, base := Color(0.60, 0.58, 0.53)) -> ImageTexture:
	var chave := "coluna_%d_%s" % [semente, base.to_html(false)]
	if _cache.has(chave):
		return _cache[chave]

	var img := Image.create(TAM, TAM, false, Image.FORMAT_RGB8)
	for y in range(TAM):
		for x in range(TAM):
			## Canelura: sombra que segue o cilindro.
			var canal := sin(float(x) * PI / 4.0) * 0.5 + 0.5
			var c := base.lightened((canal - 0.5) * 0.22)
			c = c.lightened((_grao(x, y, semente) - 0.5) * 0.10)
			if _mancha(x, y, semente + 9, 6) > 0.90:
				c = c.darkened(0.25)
			img.set_pixel(x, y, c)
	return _finalizar(img, chave)


## Gelo de lago congelado: quase branco, com rachaduras finas e ramificadas.
##
## Não é a laje com outra cor: o que diz "gelo" ao olho não é o tom, é a TRINCA
## — linhas longas, finas e retas cortando uma superfície quase sem grão. A
## laje faz o oposto (manchas largas, grão em tudo), e por isso nenhum ajuste
## de paleta em cima dela chegaria aqui.
static func gelo(semente: int = 20, base := Color(0.74, 0.80, 0.85)) -> ImageTexture:
	var chave := "gelo_%d_%s" % [semente, base.to_html(false)]
	if _cache.has(chave):
		return _cache[chave]

	var img := Image.create(TAM, TAM, false, Image.FORMAT_RGB8)
	for y in range(TAM):
		for x in range(TAM):
			## Fundo quase liso: só o suficiente para não virar cor chapada.
			var c := base.lightened((_mancha(x, y, semente, 11) - 0.5) * 0.12)
			c = c.lightened((_grao(x, y, semente + 4) - 0.5) * 0.05)
			## Trincas: três famílias de retas em ângulos diferentes. Somadas,
			## dão o padrão irregular do gelo sem precisar de um traçador.
			for k: int in [0, 1, 2]:
				var u := x * (2 + k) + y * (3 - k) + k * 7
				if absi(u % (13 + k * 5)) < 1 and _mancha(x, y, semente + k, 6) > 0.30:
					c = c.darkened(0.16 + float(k) * 0.05)
			## Bolha de ar presa.
			if _grao(x, y, semente + 17) > 0.985:
				c = c.lightened(0.22)
			var borda := mini(mini(x, y), mini(TAM - 1 - x, TAM - 1 - y))
			if borda < 2:
				c = c.darkened(0.14 - borda * 0.05)
			img.set_pixel(x, y, c)
	return _finalizar(img, chave)


## Casca de árvore: fibra vertical grossa, sem junta horizontal.
##
## A parede de alvenaria tem fiada; casca não tem. É a ausência da linha
## horizontal que separa uma da outra à distância em que o jogo é visto.
static func casca(semente: int = 21, base := Color(0.30, 0.24, 0.19)) -> ImageTexture:
	var chave := "casca_%d_%s" % [semente, base.to_html(false)]
	if _cache.has(chave):
		return _cache[chave]

	var img := Image.create(TAM, TAM, false, Image.FORMAT_RGB8)
	for y in range(TAM):
		for x in range(TAM):
			## A fibra ondula um pouco em y, senão vira código de barras.
			var deriva := int(sin(float(y) * 0.22 + float(semente)) * 2.0)
			var faixa := _grao((x + deriva) / 2, 0, semente)
			var c := base.lightened((faixa - 0.5) * 0.34)
			c = c.darkened(_mancha(x, y, semente + 6, 5) * 0.16)
			c = c.lightened((_grao(x, y, semente + 2) - 0.5) * 0.10)
			img.set_pixel(x, y, c)
	return _finalizar(img, chave)


## Folhagem: massa de verdes, sem forma de folha nenhuma.
##
## Desenhar folha individual em 32px é desperdício — a essa distância a copa é
## uma mancha, e o que ela precisa é de VARIAÇÃO DE VALOR para não ler como
## papel verde recortado.
static func folhagem(semente: int = 22, base := Color(0.24, 0.38, 0.22)) -> ImageTexture:
	var chave := "folhagem_%d_%s" % [semente, base.to_html(false)]
	if _cache.has(chave):
		return _cache[chave]

	var img := Image.create(TAM, TAM, false, Image.FORMAT_RGB8)
	for y in range(TAM):
		for x in range(TAM):
			var massa := _mancha(x, y, semente, 5) * 0.7 + _mancha(x, y, semente + 3, 2) * 0.3
			var c := base.lightened((massa - 0.5) * 0.52)
			## Buraco escuro por onde se vê o galho.
			if _mancha(x, y, semente + 8, 3) > 0.90:
				c = c.darkened(0.42)
			img.set_pixel(x, y, c)
	return _finalizar(img, chave)


## Material padrão de cenário: sem brilho especular e com filtro nearest, que é
## o que segura a leitura retrô. Sem isso a textura de 32px vira borrão.
## O cenário usa o MESMO shader dos personagens (ver PSXMaterial). Deixar o
## boneco tremendo em cima de um chão liso denunciaria na hora que são dois
## sistemas diferentes: o tremor de vértice e o escorregar da textura precisam
## valer para o mundo inteiro para o estilo fechar.
##
## `aspero` sobrou da versão anterior, quando havia brilho especular para
## regular. O shader não tem specular nenhum, então o parâmetro só decide um
## leve escurecimento — a água fica um tom acima do resto e ainda se destaca.
static func material(tex: Texture2D, aspero := true) -> ShaderMaterial:
	var tinta := Color(1, 1, 1) if aspero else Color(1.06, 1.08, 1.12)
	return PSXMaterial.opaco(tex, tinta)


static func limpar_cache() -> void:
	_cache.clear()
