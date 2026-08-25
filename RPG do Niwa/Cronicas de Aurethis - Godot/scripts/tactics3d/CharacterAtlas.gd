class_name CharacterAtlas
extends RefCounted

## Atlas de textura de um personagem: 64x64, dividido em células de 16x16.
##
## Por que atlas e não uma textura por peça: era exatamente assim que se fazia
## na época — um único mapa pequeno para o boneco inteiro, uma troca de textura
## por personagem. Além de fiel, é o que mantém o desenho barato o bastante para
## gerar oito builds e três famílias de inimigo em tempo de carga.
##
## Grade de células (coluna, linha), com (0,0) no canto superior esquerdo:
##
##     rosto    nuca     peito    costas
##     braco    perna    pano     metal
##     armaA    armaB    detalhe  liso
##     olho     -        -        -
##
## O desenho aqui é de baixa frequência de propósito. Detalhe fino vira ruído
## quando o polígono é do tamanho de um dedo na tela e a textura ainda escorrega
## pelo mapeamento afim. O que precisa ler à distância é a mancha de cor.

const LADO := 64
const C := 16

## Coordenadas de célula, para o construtor de malha pedir por nome.
const ROSTO := Vector2i(0, 0)
const NUCA := Vector2i(1, 0)
const PEITO := Vector2i(2, 0)
const COSTAS := Vector2i(3, 0)
const BRACO := Vector2i(0, 1)
const PERNA := Vector2i(1, 1)
const PANO := Vector2i(2, 1)
const METAL := Vector2i(3, 1)
const ARMA_A := Vector2i(0, 2)
const ARMA_B := Vector2i(1, 2)
const DETALHE := Vector2i(2, 2)
const LISO := Vector2i(3, 2)
## Pele sem rosto. Existe porque a mao usava a celula ROSTO e saia com os
## olhos pintados nas costas do punho — da para ver a olho nu na folha de
## contato, e era o defeito mais visivel do modelo.
const MAO := Vector2i(1, 3)
## Couro escuro de cinto, correia e cano de bota.
const CORREIA := Vector2i(2, 3)


## Desenha o atlas inteiro de uma paleta de build.
static func desenhar(p: Dictionary, semente: int) -> ImageTexture:
	var img := Image.create(LADO, LADO, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	var rng := RandomNumberGenerator.new()
	rng.seed = semente

	_rosto(img, p, rng)
	_nuca(img, p)
	_peito(img, p, rng)
	_costas(img, p)
	_liso(img, BRACO, p["roupa"])
	_liso(img, PERNA, p["couro"])
	_tecido(img, PANO, p["manto"], rng)
	_placa(img, METAL, p["metal"])
	_liso(img, ARMA_A, p["metal"])
	_liso(img, ARMA_B, p["couro"])
	_detalhe(img, p)
	_liso(img, LISO, p["roupa"])
	_mao(img, p)
	_correia(img, p["couro"])
	return ImageTexture.create_from_image(img)


## Atlas de inimigo: mesmas células, desenho mais simples e mais uniforme. A
## leitura que interessa aqui é "isto não é do meu time", e cor chapada resolve
## isso melhor que detalhe.
static func desenhar_inimigo(p: Dictionary, semente: int) -> ImageTexture:
	var img := Image.create(LADO, LADO, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	var rng := RandomNumberGenerator.new()
	rng.seed = semente

	var corpo: Color = p["corpo"]
	var borda: Color = p["borda"]
	var olho: Color = p.get("olho", Color(1, 1, 1))

	_face_inimiga(img, corpo, borda, olho)
	_casca(img, NUCA, corpo, borda, rng)
	_casca(img, PEITO, corpo, borda, rng)
	_casca(img, COSTAS, corpo, borda, rng)
	_casca(img, BRACO, corpo.darkened(0.12), borda, rng)
	_casca(img, PERNA, corpo.darkened(0.22), borda, rng)
	_tecido(img, PANO, corpo.darkened(0.3), rng)
	_placa(img, METAL, borda)
	_liso(img, ARMA_A, borda)
	_liso(img, ARMA_B, corpo.darkened(0.35))
	_liso(img, DETALHE, olho)
	_liso(img, LISO, corpo)
	_liso(img, MAO, corpo.darkened(0.18))
	_correia(img, borda.darkened(0.20))
	return ImageTexture.create_from_image(img)


## --- células ---

## Rosto. Fica pequeno na tela quase sempre, então o que tem que funcionar é:
## dois olhos escuros, uma boca insinuada e a sombra da testa. Nariz e detalhe
## de olho viram sujeira nesse tamanho.
static func _rosto(img: Image, p: Dictionary, rng: RandomNumberGenerator) -> void:
	var o := ROSTO * C
	var pele: Color = p["pele"]
	var r := Pixel.rampa(pele)
	_celula(img, ROSTO, pele)

	## Sombra da testa e do queixo: dá volume sem custar geometria.
	for x in range(C):
		Pixel.px(img, o.x + x, o.y + 0, Pixel.tom(r, 0.30))
		Pixel.px(img, o.x + x, o.y + 1, Pixel.tom(r, 0.42))
		Pixel.px(img, o.x + x, o.y + 15, Pixel.tom(r, 0.34))

	## Olhos. Dois blocos de 2x2 bem separados: à distância isso lê como olhar,
	## e um pixel só sumiria no primeiro nível de mipmap.
	var escuro := Pixel.CONTORNO
	for dx in range(2):
		for dy in range(2):
			Pixel.px(img, o.x + 4 + dx, o.y + 7 + dy, escuro)
			Pixel.px(img, o.x + 10 + dx, o.y + 7 + dy, escuro)
	## Brilho no canto do olho: um pixel claro que faz o olhar parecer vivo.
	Pixel.px(img, o.x + 5, o.y + 7, Color(0.95, 0.96, 1.0))
	Pixel.px(img, o.x + 11, o.y + 7, Color(0.95, 0.96, 1.0))

	## Sobrancelha, na cor do cabelo. É o traço que dá expressão.
	var cabelo: Color = p["cabelo"]
	for dx in range(3):
		Pixel.px(img, o.x + 4 + dx, o.y + 5, cabelo)
		Pixel.px(img, o.x + 9 + dx, o.y + 5, cabelo)

	## Boca: uma linha curta e discreta.
	for dx in range(4):
		Pixel.px(img, o.x + 6 + dx, o.y + 11, Pixel.tom(r, 0.28))

	## Manchinha de textura de pele, para a face não ficar plástica.
	for i in range(6):
		var x := o.x + rng.randi_range(1, 14)
		var y := o.y + rng.randi_range(12, 14)
		Pixel.px(img, x, y, Pixel.tom(r, 0.6))


## Nuca e laterais da cabeça: cabelo.
static func _nuca(img: Image, p: Dictionary) -> void:
	var cabelo: Color = p["cabelo"]
	_celula(img, NUCA, cabelo)
	var r := Pixel.rampa(cabelo)
	var o := NUCA * C
	## Mechas verticais. Poucas e largas — mecha fina vira chuvisco.
	for i in range(4):
		var x := o.x + 1 + i * 4
		for y in range(C):
			Pixel.px(img, x, o.y + y, Pixel.tom(r, 0.78))
			Pixel.px(img, x + 1, o.y + y, Pixel.tom(r, 0.36))


## Peito: a peça que mais define quem é o personagem de longe. Leva o acento da
## build em faixa diagonal.
static func _peito(img: Image, p: Dictionary, rng: RandomNumberGenerator) -> void:
	var roupa: Color = p["roupa"]
	_celula(img, PEITO, roupa)
	var o := PEITO * C
	var r := Pixel.rampa(roupa)
	var acento: Color = p["acento"]
	var couro: Color = p["couro"]

	## Sombra sob o ombro e nas costelas.
	for x in range(C):
		Pixel.px(img, o.x + x, o.y + 0, Pixel.tom(r, 0.75))
		Pixel.px(img, o.x + x, o.y + 15, Pixel.tom(r, 0.30))

	## A bandoleira virou GEOMETRIA (ver `_vestir_aliado`). O que fica aqui é
	## só a costura do peitoral: duas linhas verticais de sombra marcando o
	## painel central. Manter a correia pintada TAMBÉM dava duas correias
	## cruzadas em ângulos diferentes, uma delas escorregando com o
	## mapeamento afim.
	for y in range(2, 14):
		Pixel.px(img, o.x + 4, o.y + y, Pixel.tom(r, 0.52))
		Pixel.px(img, o.x + 11, o.y + y, Pixel.tom(r, 0.52))
	## Presilha de acento no alto do painel: o ponto de cor da build.
	for dx in range(4):
		for dy in range(2):
			Pixel.px(img, o.x + 6 + dx, o.y + 4 + dy, acento)

	## Vinco de tecido.
	for i in range(3):
		var x := o.x + rng.randi_range(2, 13)
		for y in range(4, 12):
			Pixel.px(img, x, o.y + y, Pixel.tom(r, 0.62))


## Costas: mesma roupa, sem a correia, com a sombra invertida.
static func _costas(img: Image, p: Dictionary) -> void:
	var roupa: Color = p["roupa"]
	_celula(img, COSTAS, roupa.darkened(0.10))
	var o := COSTAS * C
	var r := Pixel.rampa(roupa)
	for x in range(C):
		Pixel.px(img, o.x + x, o.y + 0, Pixel.tom(r, 0.68))
		Pixel.px(img, o.x + x, o.y + 15, Pixel.tom(r, 0.26))
	## Costura central.
	for y in range(2, 14):
		Pixel.px(img, o.x + 8, o.y + y, Pixel.tom(r, 0.40))


## Tecido de capa/manto: dobras verticais largas.
static func _tecido(img: Image, celula: Vector2i, base: Color, rng: RandomNumberGenerator) -> void:
	_celula(img, celula, base)
	var o := celula * C
	var r := Pixel.rampa(base)
	var x := 0
	while x < C:
		var largura := rng.randi_range(2, 4)
		var t := Pixel.tom(r, rng.randf_range(0.35, 0.85))
		for dx in range(largura):
			if x + dx >= C:
				break
			for y in range(C):
				Pixel.px(img, o.x + x + dx, o.y + y, t)
		x += largura


## Placa de metal: chanfro claro em cima, escuro embaixo, rebite nos cantos.
static func _placa(img: Image, celula: Vector2i, base: Color) -> void:
	_celula(img, celula, base)
	var o := celula * C
	var r := Pixel.rampa(base)
	for x in range(C):
		Pixel.px(img, o.x + x, o.y + 0, Pixel.tom(r, 1.0))
		Pixel.px(img, o.x + x, o.y + 1, Pixel.tom(r, 0.88))
		Pixel.px(img, o.x + x, o.y + 14, Pixel.tom(r, 0.32))
		Pixel.px(img, o.x + x, o.y + 15, Pixel.tom(r, 0.22))
	for y in range(C):
		Pixel.px(img, o.x + 0, o.y + y, Pixel.tom(r, 0.40))
		Pixel.px(img, o.x + 15, o.y + y, Pixel.tom(r, 0.40))
	for c in [Vector2i(2, 2), Vector2i(13, 2), Vector2i(2, 13), Vector2i(13, 13)]:
		Pixel.px(img, o.x + c.x, o.y + c.y, Pixel.tom(r, 0.15))
		Pixel.px(img, o.x + c.x, o.y + c.y - 1, Pixel.tom(r, 1.0))


## Detalhe: a célula que carrega o brilho elemental da build. É ela que vai nas
## gemas, no fio da lâmina e na ponta do cajado.
static func _detalhe(img: Image, p: Dictionary) -> void:
	var acento: Color = p["acento"]
	_celula(img, DETALHE, acento)
	var o := DETALHE * C
	## Núcleo claro no meio, escurecendo para a borda: lê como coisa que brilha.
	for y in range(C):
		for x in range(C):
			var d := Vector2(float(x) - 7.5, float(y) - 7.5).length() / 10.0
			var c := acento.lerp(Color(1, 1, 1), clampf(1.0 - d * 1.4, 0.0, 1.0) * 0.8)
			Pixel.px(img, o.x + x, o.y + y, c.darkened(clampf(d - 0.5, 0.0, 0.5)))


## Mao: pele com os nos dos dedos marcados e a luva insinuada no punho. Nada
## de dedo separado — nessa escala o que le e a mancha, e dedo desenhado
## vira sujeira.
static func _mao(img: Image, p: Dictionary) -> void:
	var pele: Color = p["pele"]
	var couro: Color = p["couro"]
	_liso(img, MAO, pele)
	var o := MAO * C
	var r := Pixel.rampa(pele)
	## Punho da luva, na cor do couro, ocupando o terco de cima.
	Pixel.ret(img, o.x, o.y, C, 5, couro)
	Pixel.ret(img, o.x, o.y, C, 1, couro.lightened(0.22))
	Pixel.ret(img, o.x, o.y + 4, C, 1, couro.darkened(0.34))
	## Nos dos dedos: tres tracinhos escuros.
	for i in range(3):
		Pixel.ret(img, o.x + 3 + i * 4, o.y + 9, 2, 4, Pixel.tom(r, 0.34))


## Correia: couro escuro com uma linha de luz em cima e costura pontilhada.
## Serve para cinto, bandoleira, bracadeira e cano de bota — todas as pecas
## novas que amarram o corpo.
static func _correia(img: Image, couro: Color) -> void:
	## Couro de correia, so um degrau abaixo do couro da calca. Escurecer
	## demais fazia a bandoleira virar uma tira preta colada no peito.
	var base := couro.darkened(0.08)
	_liso(img, CORREIA, base)
	var o := CORREIA * C
	Pixel.ret(img, o.x, o.y, C, 2, couro.lightened(0.16))
	Pixel.ret(img, o.x, o.y + 14, C, 2, base.darkened(0.30))
	for i in range(4):
		Pixel.ret(img, o.x + 2 + i * 4, o.y + 7, 2, 1, base.lightened(0.28))


## Rosto de inimigo: sem boca, com olhos maiores e mais brilhantes. A diferença
## de tratamento é intencional — o time inimigo tem que ler como outra coisa,
## não como um aliado de outra cor.
static func _face_inimiga(img: Image, corpo: Color, borda: Color, olho: Color) -> void:
	_celula(img, ROSTO, corpo.darkened(0.15))
	var o := ROSTO * C
	for x in range(C):
		Pixel.px(img, o.x + x, o.y + 0, borda)
		Pixel.px(img, o.x + x, o.y + 15, corpo.darkened(0.45))
	for dx in range(3):
		for dy in range(3):
			Pixel.px(img, o.x + 3 + dx, o.y + 6 + dy, olho)
			Pixel.px(img, o.x + 10 + dx, o.y + 6 + dy, olho)
	## Fenda escura entre os olhos: é o que dá a cara de máscara.
	for y in range(5, 12):
		Pixel.px(img, o.x + 8, o.y + y, Pixel.CONTORNO)


## Casca de inimigo: manchas irregulares. Serve para pedra, casco e névoa.
static func _casca(img: Image, celula: Vector2i, base: Color, borda: Color,
		rng: RandomNumberGenerator) -> void:
	_celula(img, celula, base)
	var o := celula * C
	var r := Pixel.rampa(base)
	for i in range(10):
		var x := rng.randi_range(0, 13)
		var y := rng.randi_range(0, 13)
		var w := rng.randi_range(2, 4)
		var h := rng.randi_range(2, 4)
		Pixel.ret(img, o.x + x, o.y + y, mini(w, C - x), mini(h, C - y),
			Pixel.tom(r, rng.randf_range(0.4, 0.95)))
	for x in range(C):
		Pixel.px(img, o.x + x, o.y + 0, borda)


static func _liso(img: Image, celula: Vector2i, base: Color) -> void:
	_celula(img, celula, base)
	var o := celula * C
	var r := Pixel.rampa(base)
	## Mesmo a célula "lisa" leva gradiente vertical. Cor completamente chapada
	## some contra o fundo quando a iluminação por vértice bate de frente.
	for y in range(C):
		var t := 0.92 - float(y) / float(C) * 0.5
		for x in range(C):
			Pixel.px(img, o.x + x, o.y + y, Pixel.tom(r, t))


static func _celula(img: Image, celula: Vector2i, cor: Color) -> void:
	var o := celula * C
	Pixel.ret(img, o.x, o.y, C, C, cor)
