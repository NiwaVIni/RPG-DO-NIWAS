extends SceneTree

## Prepara a arte da tela de titulo que o cliente entregou em 06/10/2026.
##
##   godot --path . --headless --script res://tools/ImportaArteDoTitulo.gd
##
## ## Por que a arte precisa ser MEXIDA antes de entrar
##
## A imagem veio com o MENU DESENHADO DENTRO dela: "NOVO JOGO", "CONTINUAR",
## "OPCOES" pintados na pedra do canto de baixo, com o losango de selecao ao lado
## do primeiro. E uma maquete: mostra como o menu deve parecer.
##
## Menu pintado nao e menu. Ele nao desce quando o jogador aperta a seta, nao
## acende quando esta escolhido, e — o pior — mostra "CONTINUAR" mesmo quando
## nao existe partida salva. Foi exatamente a mentira que a `TelaDeTitulo` evita
## ao NAO desenhar o botao de continuar sem save: botao apagado diz que ha save
## quando nao ha, e botao PINTADO diz isso mais alto ainda, porque nem apagado
## fica.
##
## Entao o menu desenhado sai da arte, e o menu de verdade entra por cima, no
## mesmo canto e com a mesma cara. Quem olha a tela ve a maquete; quem aperta a
## seta ve ela responder.
##
## ## Como sai
##
## Nao da para recortar: o texto esta em cima da pedra, nao sobre um fundo liso.
## Entao a regiao e BORRADA e ESCURECIDA com uma bainha suave — o dourado do
## texto vira sombra, e o canto, que ja era o mais escuro do quadro, fica
## parecendo sombra de propria. A bainha e o que separa "sombra" de "remendo":
## corte duro deixaria um retangulo visivel.
##
## O arquivo de origem fica guardado ao lado (`titulo_origem.webp`). Apagar o
## original de uma entrega do cliente para ficar so com a versao mexida tira a
## unica copia de onde se pode refazer isto.

const ORIGEM := "art/telas/titulo_origem.webp"
const DESTINO := "art/telas/titulo.png"

## A moldura do menu pintado, em fracoes do quadro — e nao em pixels, para a
## conta valer se o cliente mandar a mesma arte em outro tamanho.
##
## Ela ENCOSTA na beirada esquerda e na de baixo de proposito. A primeira
## tentativa deixava uma folga nos quatro lados, e o resultado foi uma mancha
## escura BOIANDO no meio da pedra, com cara de remendo. Sombra que nasce no
## canto e some para dentro do quadro se le como sombra; sombra solta no meio
## de uma superficie iluminada nao se le como nada.
const DE_X := 0.000
const ATE_X := 0.400
const DE_Y := 0.580
const ATE_Y := 1.000

## Onde a bainha comeca, nos dois lados que ficam DENTRO do quadro. Os outros
## dois nao tem bainha: terminam na beirada da imagem.
##
## Sao dois numeros porque o fantasma do "NOVO JOGO" nao vinha do borrao, e sim
## DAQUI. Com 0,62 em cima, a linha de texto mais alta caia dentro da bainha e
## 11% do dourado original voltava — 11% de um pixel claro sobre um fundo quase
## preto e muito mais visivel do que 11% parece. A bainha de cima agora comeca
## ACIMA da primeira letra; a do lado continua curta, para a sombra nao invadir
## a pedra iluminada da direita.
const BAINHA_ALTO := 0.80
const BAINHA_LADO := 0.60

## Quanto sobra do brilho no miolo.
##
## A 0,30 o "NOVO JOGO" dourado ainda aparecia de fantasma por tras — e texto
## fantasma e pior que remendo, porque o menu de verdade ia cair em cima de uma
## copia apagada de si mesmo. A 0,15 ele some e a pedra ainda e pedra.
const ESCURO := 0.15

## De quanto a regiao encolhe antes de voltar ao tamanho. E o borrao.
##
## A primeira versao fazia borrao de caixa em GDScript, pixel por pixel, e nao
## adiantou: com raio 18 as letras do "NOVO JOGO" continuavam formando uma faixa
## clara, porque borrao de caixa de raio menor que a letra so engorda a letra.
## Raio grande o bastante custaria dezenas de milhoes de contas em GDScript.
##
## Encolher e voltar faz o mesmo servico no C++ do motor, em milissegundos, e
## apaga a ESTRUTURA e nao so o contraste: a 1/20 do tamanho nao sobra pixel
## suficiente para uma letra existir.
const ENCOLHE := 20


func _initialize() -> void:
	var im := Image.new()
	var caminho := ProjectSettings.globalize_path("res://" + ORIGEM)
	if im.load(caminho) != OK:
		push_error("nao achei a arte de origem em " + caminho)
		quit(1)
		return
	im.convert(Image.FORMAT_RGBA8)
	var l := im.get_width()
	var a := im.get_height()
	print("arte de origem: %dx%d" % [l, a])

	var x0 := int(DE_X * l)
	var x1 := int(ATE_X * l)
	var y0 := int(DE_Y * a)
	var y1 := int(ATE_Y * a)

	var borrado := im.get_region(Rect2i(x0, y0, x1 - x0, y1 - y0))
	## METADE DE CADA VEZ, e nao de uma vez so.
	##
	## Encolher 20x num passo com interpolacao bilinear nao faz media: ela
	## AMOSTRA, e amostrar texto de alto contraste devolve o texto serrilhado.
	## Foi o que apareceu na captura — "NOVO JOGO" legivel depois de um borrao
	## que deveria te-lo dissolvido. Cada divisao por dois, em troca, mistura de
	## verdade os quatro pixels que viram um, e cinco delas nao deixam letra.
	while borrado.get_width() > (x1 - x0) / ENCOLHE and borrado.get_width() > 2:
		borrado.resize(maxi(1, borrado.get_width() / 2),
			maxi(1, borrado.get_height() / 2), Image.INTERPOLATE_BILINEAR)
	borrado.resize(x1 - x0, y1 - y0, Image.INTERPOLATE_BILINEAR)

	var lx := float(x1 - x0)
	var ly := float(y1 - y0)
	for y in range(y0, y1):
		for x in range(x0, x1):
			## A bainha e por LADO, e nao a partir do centro. So a direita e o
			## alto voltam ao original; a esquerda e o rodape chegam escuros ate
			## a beirada do quadro, que e o que faz a mancha virar canto.
			var f := maxf(
				smoothstep(BAINHA_LADO, 1.0, float(x - x0) / lx),
				smoothstep(BAINHA_ALTO, 1.0, float(y1 - y) / ly))
			var c := borrado.get_pixel(x - x0, y - y0)
			var apagado := Color(c.r * ESCURO, c.g * ESCURO, c.b * ESCURO)
			var antes := im.get_pixel(x, y)
			im.set_pixel(x, y, apagado.lerp(antes, f))

	var saida := ProjectSettings.globalize_path("res://" + DESTINO)
	DirAccess.make_dir_recursive_absolute(saida.get_base_dir())
	if im.save_png(saida) != OK:
		push_error("nao consegui gravar " + saida)
		quit(1)
		return
	print("gravei %s (apaguei o menu pintado em x %d-%d, y %d-%d)"
		% [DESTINO, x0, x1, y0, y1])
	quit(0)
