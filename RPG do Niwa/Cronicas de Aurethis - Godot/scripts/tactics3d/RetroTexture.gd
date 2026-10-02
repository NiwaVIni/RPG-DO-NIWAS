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


## Ruido de valor SUAVE e emendavel: interpolado entre os cantos de uma grade
## de `escala` pixels, com a grade dando a volta no tamanho do tile.
##
## Existe para a rocha. `_mancha` devolve blocos, e bloco de 16 px num tile de
## 32 saiu como camuflagem quadrada na gruta — que nas fotos e marmore sujo, de
## contorno mole. E a grade da a volta (`posmod` pelo periodo) para a mancha que
## sai por um lado do tile entrar pelo outro: sem isso cada casa vira um
## quadrado com costura, e a rocha deixa de correr de uma casa para a outra.
static func _suave(x: int, y: int, semente: int, escala: int) -> float:
	var periodo := maxi(1, TAM / escala)
	var gx := float(x) / float(escala)
	var gy := float(y) / float(escala)
	var x0 := int(floor(gx))
	var y0 := int(floor(gy))
	var fx := gx - float(x0)
	var fy := gy - float(y0)
	fx = fx * fx * (3.0 - 2.0 * fx)
	fy = fy * fy * (3.0 - 2.0 * fy)
	var a := _grao(posmod(x0, periodo), posmod(y0, periodo), semente)
	var b := _grao(posmod(x0 + 1, periodo), posmod(y0, periodo), semente)
	var c := _grao(posmod(x0, periodo), posmod(y0 + 1, periodo), semente)
	var d := _grao(posmod(x0 + 1, periodo), posmod(y0 + 1, periodo), semente)
	return lerpf(lerpf(a, b, fx), lerpf(c, d, fx), fy)


## Rocha de caverna: manchas grandes claras e escuras, sem junta de laje.
##
## E a pedra da referencia de gruta que o cliente mandou (17/09/2026): parede e
## chao da MESMA rocha, manchada como marmore sujo — claro de liquen por cima,
## veio escuro por baixo — e nenhuma borda de tile. A `laje` escurece o
## perimetro de cada tile para a grade se ler sozinha; numa gruta isso faz o
## chao virar piso de cozinha, e foi exatamente a diferenca que as fotos
## mostraram: la a rocha corre continua de uma casa para a outra.
##
## As manchas nao sao quadradas. `_mancha` sozinha da blocos, e bloco de 8 px
## le como camuflagem de videogame; aqui a coordenada e ENTORTADA por um segundo
## ruido antes de consultar a mancha, e o contorno sai organico. Continua sendo
## grao por pixel, sem interpolacao — o aspecto PS1 vem dai.
## `contraste` abaixo de 1 e o CHAO. Nas fotos o chao da gruta e a mesma rocha
## da parede, mas gasta: mancha larga e baixa, sem o salpicado fino. Com o mesmo
## contraste da parede, o chao saiu camuflado — cada casa um mosaico — e brigava
## com os bonecos por atencao, que e a unica briga que o chao nao pode ganhar.
static func rocha(semente: int = 50, base := Color(0.40, 0.43, 0.41),
		contraste := 1.0) -> ImageTexture:
	var chave := "rocha_%d_%s_%.2f" % [semente, base.to_html(false), contraste]
	if _cache.has(chave):
		return _cache[chave]

	var img := Image.create(TAM, TAM, false, Image.FORMAT_RGB8)
	for y in range(TAM):
		for x in range(TAM):
			## Entorta a coordenada: e o que tira o quadrado das manchas.
			var wx := posmod(x + int((_suave(x, y, semente + 11, 8) - 0.5) * 8.0), TAM)
			var wy := posmod(y + int((_suave(y, x, semente + 13, 8) - 0.5) * 8.0), TAM)
			## Chao: manchas do DOBRO do tamanho. Com 8 px num tile de 32 cabiam
			## quatro por casa, e a gruta virou mosaico; com 16, a mancha passa
			## de uma casa para a outra, que e como a rocha corre nas fotos.
			var largo := 8 if contraste >= 1.0 else 16
			var fino := 0.15 * contraste
			var v := _suave(wx, wy, semente, largo) * (0.70 - fino) \
				+ _suave(wx, wy, semente + 3, largo / 2) * 0.30 \
				+ _suave(wx, wy, semente + 5, 4) * fino
			## Puxa para o meio conforme o contraste cai: o liquen e a fenda
			## continuam la, mas em menos pixels e mais apagados.
			v = 0.5 + (v - 0.5) * (0.55 + 0.45 * contraste)
			var c := base
			## O CHAO nao tem limiar: e a mancha continua, clara e escura em
			## rampa. Com os mesmos limiares da parede, cada casa ganhava a mesma
			## virgula escura no mesmo lugar, e o chao inteiro virou papel de
			## parede — a repeticao do tile ficou a coisa mais visivel da gruta.
			if contraste < 1.0:
				c = c.lightened((v - 0.5) * 0.50)
				c = c.lightened((_grao(x, y, semente) - 0.5) * 0.08)
				img.set_pixel(x, y, c)
				continue
			if v > 0.64:
				## Liquen claro, puxando para o verde-acinzentado da foto.
				c = c.lightened(0.20 + (v - 0.64) * 0.9)
				c = c.lerp(Color(0.62, 0.68, 0.62), 0.18)
			elif v < 0.36:
				## Veio e fenda: e o escuro que da volume a rocha.
				c = c.darkened(0.30 + (0.36 - v) * 1.1)
			else:
				c = c.lightened((v - 0.5) * 0.30)
			c = c.lightened((_grao(x, y, semente) - 0.5) * 0.12 * contraste)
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


## Cantaria: pedra de FACHADA em bloco grande, cada bloco com o seu tom.
##
## E a parede da foto de rua do cliente (18/09/2026): blocos largos de arenito,
## dois por tile na largura e quatro na altura, a junta fina e um pouco mais
## CLARA que a pedra (argamassa de cal), e cada bloco levemente diferente do
## vizinho. A `parede` antiga tem bloco de 8 px e junta escura — e degrau, e
## numa fachada de quatro andares virou azulejo.
static func cantaria(semente: int = 90, base := Color(0.64, 0.61, 0.54)) -> ImageTexture:
	var chave := "cantaria_%d_%s" % [semente, base.to_html(false)]
	if _cache.has(chave):
		return _cache[chave]

	var img := Image.create(TAM, TAM, false, Image.FORMAT_RGB8)
	for y in range(TAM):
		for x in range(TAM):
			var fiada := int(y / 8)
			var desloc := 8 if fiada % 2 == 1 else 0
			var bx := int(posmod(x + desloc, TAM) / 16)
			## O tom do bloco inteiro: e o que faz a parede ler como pedras
			## assentadas uma a uma, e nao como papel de parede listrado.
			var c := base.lightened((_grao(bx, fiada, semente) - 0.5) * 0.16)
			c = c.lightened((_suave(x, y, semente + 2, 8) - 0.5) * 0.10)
			c = c.lightened((_grao(x, y, semente + 1) - 0.5) * 0.07)
			if y % 8 == 0 or posmod(x + desloc, 16) == 0:
				c = c.lerp(Color(0.80, 0.78, 0.72), 0.35).darkened(0.08)
			elif y % 8 == 7:
				## A sombra embaixo de cada fiada: o bloco tem espessura.
				c = c.darkened(0.12)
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


## Telha de canudo: o telhado de um predio de rua.
##
## A telha da referencia e GROSSA e ARREDONDADA — meias canas assentadas lado a
## lado, com sombra funda entre uma e outra. Isso e o que separa telhado de
## "tampa vermelha": a listra de sombra corre no sentido da queda da agua, e e
## ela que da escala ao telhado quando a casa e vista de cima, que e sempre.
##
## Seis canas por ladrilho. Menos, e a telha fica do tamanho de uma pessoa;
## mais, e a listra some na distancia em que o jogo e visto.
static func telha(semente: int = 47, base := Color(0.34, 0.23, 0.21)) -> ImageTexture:
	const CANA := 6
	var chave := "telha_%d_%s" % [semente, base.to_html(false)]
	if _cache.has(chave):
		return _cache[chave]

	var img := Image.create(TAM, TAM, false, Image.FORMAT_RGB8)
	for y in range(TAM):
		for x in range(TAM):
			var t := float(x % CANA) / float(CANA - 1)
			## A curva da meia cana: clara no alto do dorso, escura no vale.
			var forma := sin(t * PI)
			var c := base.lightened((forma - 0.45) * 0.38)
			if t < 0.12 or t > 0.92:
				c = c.darkened(0.30)
			## Fiadas: a emenda horizontal a cada meia altura de ladrilho.
			if y % (TAM / 2) == 0:
				c = c.darkened(0.22)
			c = c.darkened(_mancha(x, y, semente + 4, 5) * 0.14)
			c = c.lightened((_grao(x, y, semente) - 0.5) * 0.08)
			img.set_pixel(x, y, c)
	return _finalizar(img, chave)


## Paralelepipedo: a rua de uma cidade.
##
## Medido no video: a calcada da referencia fica em 0,24 / 0,20 / 0,20 — cinza
## puxando para o roxo, ESCURA. E a descoberta que mais mudou esta rodada, e ela
## e sobre contraste e nao sobre cor: **na referencia a rua e escura e os
## predios sao claros** (0,53 na parede), e a minha vila tinha exatamente o
## contrario — chao claro e casa escura. Com a relacao invertida, a arquitetura
## desaparecia no chao e a rua virava o assunto da tela.
##
## A pedra e feita por VORONOI e nao por grade. Grade da paralelepipedo de
## catalogo — fileiras alinhadas, junta reta —, e o da referencia e assentado a
## mao: pedras de tamanhos diferentes, juntas que se encontram em Y. Vinte
## sementes numa textura de 32 dao pedras de uns sete pixels, que e a escala
## medida na tela.
##
## As sementes se REPETEM nos nove ladrilhos vizinhos para a distancia mais curta
## atravessar a borda. Sem isso, a junta do ladrilho vira uma linha reta no chao
## a cada tile, e o olho acha essa linha na hora.
## `contraste` abaixo de 1 aperta a faixa de valor da pedra sem mudar o desenho
## dela. Existe por causa do INTERIOR: a mesma pedra que numa rua ao ar livre le
## como calcamento, dentro de casa vira a coisa mais barulhenta do quadro — o
## piso ocupa metade da tela e passa a competir com quem anda em cima dele. Na
## foto de referencia do cliente o chao e a superficie mais QUIETA da imagem, e
## quieto ali quer dizer junta fraca, e nao pedra menor.
static func paralelo(semente: int = 43, base := Color(0.24, 0.20, 0.20),
		contraste := 1.0) -> ImageTexture:
	const PEDRAS := 20
	var chave := "paralelo_%d_%s_%.2f" % [semente, base.to_html(false), contraste]
	if _cache.has(chave):
		return _cache[chave]

	var centros: Array[Vector2] = []
	var tons: Array[float] = []
	for i in range(PEDRAS):
		centros.append(Vector2(
			_grao(i, 0, semente) * float(TAM),
			_grao(0, i, semente + 11) * float(TAM)))
		tons.append(_grao(i, i, semente + 23))

	var img := Image.create(TAM, TAM, false, Image.FORMAT_RGB8)
	for y in range(TAM):
		for x in range(TAM):
			var p := Vector2(float(x), float(y))
			var d1 := 1.0e9
			var d2 := 1.0e9
			var dono := 0
			for i in range(PEDRAS):
				for ox: float in [-float(TAM), 0.0, float(TAM)]:
					for oy: float in [-float(TAM), 0.0, float(TAM)]:
						var d: float = p.distance_squared_to(centros[i] + Vector2(ox, oy))
						if d < d1:
							d2 = d1
							d1 = d
							dono = i
						elif d < d2:
							d2 = d
			## A JUNTA sai da diferenca entre a pedra mais perto e a segunda:
			## onde as duas empatam, e borda. E a maneira barata de achar a
			## fronteira de um Voronoi sem construir o diagrama.
			var borda := sqrt(d2) - sqrt(d1)
			var c := base.lightened((tons[dono] - 0.5) * 0.30 * contraste)
			if borda < 1.3:
				## Argamassa: escura e um fio mais fria que a pedra.
				c = c.darkened((0.40 - borda * 0.18) * contraste)
			else:
				## O miolo da pedra e abaulado — clareia para o centro. E o que
				## faz cada uma ler como uma PEDRA e nao como um retalho de cor.
				c = c.lightened(minf(borda - 1.3, 2.0) * 0.045 * contraste)
			c = c.darkened(_grao(x, y, semente + 5) * 0.10 * contraste)
			img.set_pixel(x, y, c)
	return _finalizar(img, chave)


## Passeio: a laje grande da calcada, ao lado do paralelepipedo.
##
## A referencia tem DOIS pisos na rua, e essa e metade do desenho dela: a faixa
## lisa junto aos predios e a pedra irregular no meio. Um piso so, por melhor
## que seja, faz a rua ler como um patio — e o que diz "isto e uma rua" e a
## divisao entre por onde se anda e por onde passavam as carrocas.
##
## Quatro lajes por ladrilho, com junta reta: laje ASSENTADA, em oposicao a
## pedra assentada a mao. O contraste entre as duas juntas — reta aqui, em Y ali
## — e mais legivel de longe que o contraste de cor.
static func passeio(semente: int = 44, base := Color(0.31, 0.27, 0.25)) -> ImageTexture:
	const LADO := 16
	var chave := "passeio_%d_%s" % [semente, base.to_html(false)]
	if _cache.has(chave):
		return _cache[chave]

	var img := Image.create(TAM, TAM, false, Image.FORMAT_RGB8)
	for y in range(TAM):
		for x in range(TAM):
			## As fileiras se deslocam meia laje, como assentamento de verdade.
			var linha := int(y / LADO)
			var xd := (x + (LADO / 2) * (linha % 2)) % TAM
			var laje := Vector2i(int(xd / LADO), linha)
			var c := base.lightened((_grao(laje.x, laje.y, semente) - 0.5) * 0.16)
			c = c.darkened(_mancha(x, y, semente + 3, 4) * 0.12)
			c = c.darkened(_grao(x, y, semente + 7) * 0.07)
			if xd % LADO == 0 or y % LADO == 0:
				c = c.darkened(0.34)
			img.set_pixel(x, y, c)
	return _finalizar(img, chave)


## Tabua corrida: piso de madeira aparelhada.
##
## Nasceu porque a primeira tentativa reusou `casca`, que e fibra de TRONCO, e o
## chao da taberna saiu com veios de trinta centimetros de largura — parecia
## tabua de acougue vista de perto, e nao assoalho. A diferenca entre os dois
## nao e a cor: e a JUNTA. Tronco nao tem junta; assoalho e feito de pecas, e a
## linha entre elas e a unica coisa que da escala ao chao.
##
## Quatro tabuas por tile (`LARGURA`), que a 32 pixels da oito pixels de largura
## cada. Menos que isso e o olho perde a junta na distancia em que o jogo e
## visto; mais e o chao vira grade.
static func tabua(semente: int = 24, base := Color(0.52, 0.39, 0.26)) -> ImageTexture:
	const LARGURA := 8
	var chave := "tabua_%d_%s" % [semente, base.to_html(false)]
	if _cache.has(chave):
		return _cache[chave]

	var img := Image.create(TAM, TAM, false, Image.FORMAT_RGB8)
	for y in range(TAM):
		for x in range(TAM):
			var peca := int(x / LARGURA)
			## Cada peca tem o proprio tom: madeira serrada de arvores
			## diferentes nunca sai igual, e assoalho de tom unico le como
			## papel de parede deitado.
			## Um décimo, e não um quinto. Cada tábua ter tom próprio é o que
			## impede o assoalho de virar papel de parede — mas com 0,22 de
			## variação o piso saía LISTRADO, faixas claras e escuras alternando
			## e brigando com tudo que estivesse em cima. Num cômodo cujo assunto
			## é o contraste entre o escuro e as três coisas claras, o chão é
			## justamente quem não pode ter contraste próprio.
			var c := base.lightened((_grao(peca, 0, semente) - 0.5) * 0.10)
			## A fibra corre no comprimento da peca, com deriva pequena para
			## nao virar codigo de barras.
			var fibra := _grao(x, int(y / 3) + peca * 7, semente + 3)
			c = c.lightened((fibra - 0.5) * 0.13)
			c = c.darkened(_mancha(x, y, semente + 6, 6) * 0.10)
			## A JUNTA: a linha escura entre duas pecas, e o degrau de luz do
			## lado de dentro dela. Sem o degrau a junta le como risco pintado.
			var dentro := x % LARGURA
			if dentro == 0:
				c = c.darkened(0.42)
			elif dentro == 1:
				c = c.lightened(0.08)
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


## NUVEM: mancha branca com borda desfiada e ALFA — a unica textura daqui que
## nao e opaca.
##
## Cinco discos sobrepostos, e nao um. Um disco unico da uma bola, e bola lida de
## cima nao e nuvem: e uma pastilha. O que faz a silhueta ser de nuvem e o
## contorno IRREGULAR, e cinco circulos desencontrados dao isso de graca.
##
## A borda desfia por ruido e nao por degrade liso. Um degrade limpo num alfa de
## trinta e dois pixels denuncia o tamanho da textura — aparece o anel — e aqui a
## granulacao esconde a resolucao, que e o mesmo servico que o grao presta ao
## resto do arquivo.
static func nuvem(semente: int = 70) -> ImageTexture:
	var chave := "nuvem_%d" % semente
	if _cache.has(chave):
		return _cache[chave]

	var img := Image.create(TAM, TAM, false, Image.FORMAT_RGBA8)
	## Os cinco centros, em fracao do lado. O de baixo e o maior: nuvem vista de
	## cima tem a barriga larga e o topo esfarrapado.
	var bolas := [
		Vector3(0.42, 0.56, 0.26), Vector3(0.62, 0.50, 0.21),
		Vector3(0.30, 0.44, 0.17), Vector3(0.54, 0.36, 0.15),
		Vector3(0.72, 0.60, 0.14)]
	for y in range(TAM):
		for x in range(TAM):
			var u := float(x) / float(TAM)
			var w := float(y) / float(TAM)
			## `dentro` = o quanto o ponto entra na bola mais generosa dali.
			var dentro := 0.0
			for b: Vector3 in bolas:
				dentro = maxf(dentro, 1.0 - Vector2(u - b.x, w - b.y).length() / b.z)
			## O ruido come a borda: some onde a nuvem ja e fraca, e nao no meio.
			##
			## Comia demais na primeira versao (0,30 de grao fino), e o resultado
			## na tela foi um respingo de tinta branca de beirada dura: a textura
			## tem trinta e dois pixels esticados por tres unidades e meia, entao
			## cada texel sai GRANDE, e ruido por texel vira serrilha visivel em
			## vez de desfiado. O grao fino caiu para um terco e a mancha larga
			## ficou, que e a que da silhueta.
			dentro -= _grao(x, y, semente) * 0.10 + _mancha(x, y, semente + 5, 5) * 0.26
			## Rampa LARGA de alfa: a nuvem nao tem borda, tem beirada que se
			## desfaz por meio corpo. A rampa curta de antes desenhava um
			## contorno, e nuvem com contorno e adesivo.
			##
			## E o teto de opacidade e 0,62, nao 1: no video a terra se ve por
			## baixo da nuvem. Nuvem opaca nao passa por cima do mapa — ela FURA
			## o mapa, e um buraco branco chama mais atencao que o personagem.
			var a := clampf(dentro * 1.35, 0.0, 1.0) * 0.62
			## Sombra propria: a metade de baixo puxa para o cinza-azulado. Sem
			## ela a nuvem e um recorte de papel — e ela ja e chapada por ser
			## desenho de PS1, entao um so tom de sombra basta.
			var t := 1.0 - clampf((w - 0.46) * 1.6, 0.0, 0.30)
			img.set_pixel(x, y, Color(t, t * 0.995, minf(1.0, t * 1.02), a))
	return _finalizar(img, chave)


## ESPUMA de rebentacao: branca e opaca junto da terra, e some para o mar.
##
## A primeira versao era a textura de agua pintada de branco no tile inteiro, e
## o resultado na captura foi uma fileira de RETANGULOS BRANCOS ao longo da
## costa — pareciam blocos de gelo a deriva, nao rebentacao. O erro nao era a
## cor: era a forma. Espuma nao ocupa uma celula, ela ocupa a BEIRA de uma
## celula, e o que a define e o degrade.
##
## Entao o alfa desce ao longo de V: cheio em V=0, que a peca orienta para a
## terra, e zero antes de V=0,8. A borda e comida por ruido pelo mesmo motivo
## da nuvem — degrade limpo em trinta e dois pixels denuncia a resolucao, e
## rebentacao com borda reta e a unica coisa pior que rebentacao quadrada.
static func espuma(semente: int = 65) -> ImageTexture:
	var chave := "espuma_%d" % semente
	if _cache.has(chave):
		return _cache[chave]

	var img := Image.create(TAM, TAM, false, Image.FORMAT_RGBA8)
	for y in range(TAM):
		for x in range(TAM):
			var w := float(y) / float(TAM)
			## A rampa. O joelho em 0,18 deixa uma faixa cheia encostada na
			## areia: sem ele a espuma comeca a sumir onde ela devia ser solida,
			## e a linha de agua fica lavada.
			var a := 1.0 - clampf((w - 0.18) / 0.60, 0.0, 1.0)
			## A LINGUA de onda: o ruido largo faz a espuma avancar mais em
			## alguns pontos que noutros, que e como a onda de fato quebra.
			a -= _mancha(x, y, semente, 6) * 0.42 + _grao(x, y, semente + 3) * 0.16
			var claro := 0.94 + _grao(x, y, semente + 9) * 0.06
			img.set_pixel(x, y, Color(claro, claro, minf(1.0, claro * 1.01),
				clampf(a, 0.0, 1.0) * 0.92))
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
