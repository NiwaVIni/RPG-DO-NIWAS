extends SceneTree

## O ÍCONE E A TELA DE ABERTURA, desenhados por código.
##
##   godot --headless --path . --script res://tools/DesenhaMarca.gd
##
## Como o resto da arte gerada deste projeto, a marca sai de código e não de
## pincel: assim ela se refaz quando a paleta mudar, e a razão de cada forma
## fica escrita ao lado dela.
##
## ## O que a marca mostra, e por que estas formas
##
## O jogo é um RPG tático cuja assinatura é ANDAR PELO MUNDO PINTADO: o mapa-
## múndi é arte pintada por onde o boneco caminha. Então a marca é uma
## paisagem — sol, serra e estrada — e não um monograma ou uma espada, que
## serviriam a qualquer RPG.
##
## A ESTRADA é a forma que mais importa: foi a decisão do cliente de 26/10/2026
## sobre ela ("deixe eu passar por cima dela livremente") que deu ao mundo a sua
## regra de hoje.
##
## ## O tamanho que manda é 16 pixels, não 256
##
## Ícone é lido na barra de tarefas. Tudo aqui é dimensionado para sobreviver à
## redução: o sol é um disco grande e sólido, a serra são dois triângulos
## cheios, a estrada é uma faixa de 6% da largura. Nada de linha fina, nada de
## detalhe interno — a 16 px isso vira sujeira cinzenta.
##
## A paleta é a do jogo (`scripts/ui/TelaEstilo.gd`), não uma nova.

const FUNDO := Color(0.043, 0.050, 0.078, 1.0)
const OURO := Color(0.98, 0.86, 0.42, 1.0)
const BORDA := Color(0.72, 0.76, 0.86, 0.85)
const SERRA := Color(0.10, 0.12, 0.17, 1.0)
const SERRA_CLARA := Color(0.16, 0.18, 0.25, 1.0)

const PASTA := "res://art/marca"
const LADO_ICONE := 256
const SPLASH_L := 1280
const SPLASH_A := 720
## O lado da marca dentro da abertura: metade da altura, para sobrar respiro.
const LADO_MARCA := 360


func _initialize() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(PASTA))
	var icone := _desenhar(LADO_ICONE, LADO_ICONE, true)
	icone.save_png(ProjectSettings.globalize_path(PASTA + "/icone_256.png"))
	## As reduções ficam gravadas para poderem ser OLHADAS. Ícone que só se
	## confere em 256 é ícone conferido no tamanho em que ninguém o vê.
	for lado in [128, 64, 48, 32, 16]:
		var menor := icone.duplicate() as Image
		menor.resize(lado, lado, Image.INTERPOLATE_LANCZOS)
		menor.save_png(ProjectSettings.globalize_path(
			"%s/icone_%d.png" % [PASTA, lado]))
	## A ABERTURA É A MARCA CENTRADA, e não a paisagem esticada.
	##
	## Desenhar a mesma composição em 16:9 ficou ruim e a captura mostrou por
	## quê: a faixa do chão virou uma COSTURA atravessando a tela inteira, as
	## bases da serra viraram cunhas finas até as bordas, e a estrada saiu
	## cortada e torta. Paisagem não se estica; marca se centra.
	var marca := _desenhar(LADO_MARCA, LADO_MARCA, false)
	var splash := Image.create(SPLASH_L, SPLASH_A, false, Image.FORMAT_RGBA8)
	splash.fill(FUNDO)
	splash.blit_rect(marca, Rect2i(0, 0, LADO_MARCA, LADO_MARCA),
		Vector2i((SPLASH_L - LADO_MARCA) / 2, (SPLASH_A - LADO_MARCA) / 2))
	splash.save_png(ProjectSettings.globalize_path(PASTA + "/abertura.png"))
	print("marca gravada em %s (icone 256/128/64/48/32/16 e abertura %dx%d)"
		% [PASTA, SPLASH_L, SPLASH_A])
	quit(0)


## A paisagem. `moldura` só no ícone: na abertura ela viraria uma borda estranha
## no meio da tela.
##
## ## A PRIMEIRA VERSÃO FALHOU, E FALHOU NO TAMANHO QUE IMPORTA
##
## Ela tinha sol pequeno, duas serras escuras e uma estrada. A 256 px parecia
## uma paisagem; a **32 px a serra sumia** — o cinza dela (0,10/0,12/0,17) é
## quase o fundo (0,043/0,050/0,078) — e sobrava "um ponto e um risco amarelos".
## Desenho de ícone se julga reduzido, e por isso as reduções são gravadas.
##
## Esta versão tem DUAS formas e um contraste só: um disco de ouro grande, e a
## serra MORDENDO o disco em quase-preto. O que sobrevive a 16 px é silhueta
## contra cor cheia, e não tom contra tom. A estrada continua, agora como um
## corte ESCURO descendo da serra — ela é a decisão do cliente de 26/10 e merece
## estar na marca, mas como recorte do ouro, que é o que se enxerga pequeno.
func _desenhar(L: int, A: int, moldura: bool) -> Image:
	## O CHAO E DA COR DO FUNDO quando nao ha moldura. No icone o chao mais
	## claro fecha o quadro; na abertura ele vira uma CAIXA visivel flutuando
	## sobre a tela — a captura mostrou o retangulo. Sem moldura, sem caixa.
	var cor_do_chao := SERRA if moldura else FUNDO
	var img := Image.create(L, A, false, Image.FORMAT_RGBA8)
	img.fill(FUNDO)
	var u := float(mini(L, A))

	## O DISCO DE OURO, grande e centrado: é a única coisa que precisa
	## sobreviver inteira à redução.
	var centro := Vector2(L * 0.5, A * 0.46)
	var raio := u * 0.33
	for y in A:
		for x in L:
			if Vector2(x, y).distance_to(centro) <= raio:
				img.set_pixel(x, y, OURO)

	## A SERRA, em quase-preto, mordendo o disco por baixo. Dois picos de
	## alturas diferentes para não virar um triângulo só.
	var horizonte := int(A * 0.70)
	_triangulo(img, Vector2(L * 0.60, A * 0.40), L * 0.30, horizonte, SERRA)
	_triangulo(img, Vector2(L * 0.38, A * 0.30), L * 0.34, horizonte, SERRA_CLARA)

	## Abaixo do horizonte, chão escuro: corta o disco numa linha reta e dá a
	## base em que a estrada se apoia.
	for y in range(horizonte, A):
		for x in L:
			img.set_pixel(x, y, cor_do_chao)

	## A ESTRADA: recorte de OURO descendo do pé da serra até a base, alargando.
	## Sobre o chão escuro ela é a segunda forma clara, e é o que diz que este
	## mundo se atravessa a pé.
	for y in range(horizonte, A):
		var t := float(y - horizonte) / float(maxi(1, A - horizonte))
		var meio := lerpf(L * 0.47, L * 0.50, t)
		var meia := lerpf(u * 0.035, u * 0.16, t) * 0.5
		for x in range(int(meio - meia), int(meio + meia) + 1):
			if x >= 0 and x < L:
				img.set_pixel(x, y, OURO)

	if moldura:
		var e := maxi(2, int(u * 0.035))
		for y in A:
			for x in L:
				if x < e or y < e or x >= L - e or y >= A - e:
					img.set_pixel(x, y, BORDA)
	return img


## Triângulo cheio com o ápice em `topo` e a base em `base_y`.
func _triangulo(img: Image, topo: Vector2, meia_base: float, base_y: int,
		cor: Color) -> void:
	var altura := float(base_y) - topo.y
	if altura <= 0.0:
		return
	for y in range(int(topo.y), base_y):
		var t := (float(y) - topo.y) / altura
		var meia := meia_base * t
		for x in range(int(topo.x - meia), int(topo.x + meia) + 1):
			if x >= 0 and x < img.get_width() and y >= 0 and y < img.get_height():
				img.set_pixel(x, y, cor)
