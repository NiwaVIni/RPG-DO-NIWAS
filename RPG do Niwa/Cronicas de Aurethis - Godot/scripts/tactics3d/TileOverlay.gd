class_name TileOverlay
extends Node3D

## Os tiles pintados por cima do terreno: alcance de movimento, alcance de
## ataque, área de efeito e o cursor.
##
## É a camada que carrega quase toda a informação tática. Regra que vale para
## tudo aqui: nada pode ficar opaco a ponto de esconder o piso. O jogador
## precisa continuar vendo que aquele tile é escombro DEPOIS de pintado de azul,
## senão o custo de movimento vira armadilha.

## Altura do decalque acima do topo do tile.
##
## Subiu de 0.018 para 0.045. Com o fio antigo, o quadrado pintado e a
## tampa do tile ficavam perto demais em profundidade: nas células longe da
## câmera a precisão do buffer já não separava os dois e o azul piscava
## dentro e fora conforme a câmera andava. 0.045 continua invisível como
## altura — é um vigésimo do degrau — e resolve.
const ALTURA := 0.045

const CORES := {
	## Azul-índigo, escuro, e não o azul claro que era. "Para onde dá para ir"
	## é a informação que o jogador mais consulta na batalha inteira.
	##
	## A cor saiu medida da referência, e a mudança é de FAMÍLIA: o azul claro
	## de antes CLAREAVA a grama, e sobre pedra clara ele quase sumia; o índigo
	## escurece, e escurecer funciona igual sobre grama, pedra e areia porque
	## nenhum piso do jogo é mais escuro que ele. Alfa mais alto pela mesma
	## razão — o que muda a leitura é o tom, não a força.
	"movimento": Color(0.20, 0.24, 0.68, 0.55),
	## Vermelho quente: onde a arma alcança.
	"ataque":    Color(1.00, 0.30, 0.24, 0.48),
	## A área que a habilidade vai cobrir: CONTORNO BRANCO, e não âmbar cheio.
	##
	## Assim é no vídeo de referência que o cliente mandou, e a razão fica clara
	## no quadro em que a mira de `Knife Rain` está aberta: por baixo da mira já
	## existe o alcance pintado, e a mira precisa dizer "estas cinco células, e
	## não aquelas doze" SEM apagar o que está embaixo. Contorno faz isso;
	## preenchimento âmbar sobre azul dava uma terceira cor que não era nenhuma
	## das duas — o mesmo defeito que a prévia de inimigo já tinha tido aqui.
	##
	## E branco, e não uma cor com significado. Todas as outras camadas desta
	## tabela usam cor de família — azul é caminho, vermelho é golpe, verde é
	## apoio. A mira não é uma família: ela é a pergunta do instante, e o branco
	## é a única coisa da paleta que não compete com resposta nenhuma.
	"area":      Color(1.00, 1.00, 1.00, 0.92),
	## Verde: alcance de habilidade de suporte.
	"apoio":     Color(0.34, 0.96, 0.62, 0.42),
	## Marca discreta sob quem já agiu.
	"gasto":     Color(0.15, 0.15, 0.18, 0.40),
	## --- Prévia ---
	##
	## Alcance de QUEM NÃO ESTÁ JOGANDO, mostrado ao passar o cursor por
	## cima de alguém. Precisa de cor própria e mais apagada: se usasse o
	## mesmo azul do movimento, o jogador leria “dá para andar aí” e o tile
	## seria do inimigo. Aqui a informação é outra — “até onde ELE chega”.
	## Âmbar, e não um azul mais claro. Essa foi a primeira tentativa e
	## estava errada: onde o passo do inimigo cruzava o meu, as duas
	## transparências somavam e o MEU azul virava roxo. O tile mais
	## importante da tela — o que eu posso pisar e ele também — era
	## justamente o que perdia a cor. Cor de família diferente resolve:
	## âmbar sobre azul continua lendo como azul com marca por cima.
	"previa":       Color(1.00, 0.72, 0.26, 0.24),
	## E a ameaça não pinta NADA: só contorna. Ver o alcance de golpe do
	## inimigo é útil, mas ele cobre meio tabuleiro — preenchido, apagava a
	## tela inteira de vermelho e nenhuma das outras camadas sobrevivia.
	"previa_golpe": Color(1.00, 0.42, 0.34, 0.62),
}

## Ordem de desenho. A prévia fica SOB tudo que é acionável: quando o
## alcance de um inimigo cruza o meu, quem tem de vencer o pixel é o meu,
## que é o que eu posso usar agora.
const PRIORIDADE := {
	"previa": 0, "gasto": 0,
	## A ameaça é contorno e vai POR CIMA: sendo só borda, ela não esconde
	## o que está embaixo, e por baixo ela desapareceria sob o preenchimento.
	"previa_golpe": 4,
	## Ordem TOTAL, e não empate. Movimento, ataque e apoio estavam os três com
	## prioridade 1: entre eles o motor voltava a ordenar por distância, que é
	## justamente o que muda quando a câmera gira — e a cor do tile que está em
	## duas camadas ao mesmo tempo trocava sozinha no meio do giro. Movimento
	## fica por cima dos outros dois porque "para onde dá para ir" é o que mais
	## se consulta; a mira de área fica acima de tudo que é alcance, porque ela
	## só existe no instante em que o jogador está escolhendo o alvo.
	"ataque": 1, "apoio": 1, "movimento": 2, "area": 3,
}

## Quais camadas são só CONTORNO, sem miolo pintado.
##
## Era uma comparação solta com `"previa_golpe"` dentro do laço de montagem, e
## uma comparação de texto escondida no meio de outra coisa é onde se esquece de
## acrescentar a próxima — que foi exatamente o que quase aconteceu quando a
## mira de área virou contorno. Numa tabela ao lado das cores e das prioridades,
## quem for mexer numa das três vê as três.
##
## As duas que estão aqui têm o mesmo motivo: as duas se desenham POR CIMA de
## outra camada que já pintou aquele chão, e a de baixo é a que importa.
const VAZADAS := ["previa_golpe", "area"]

## O cursor vem DEPOIS de todas as camadas.
##
## Estar mais alto no espaço não bastava: o motor ordena transparente por
## `render_priority` antes de olhar distância, e o cursor ficava com a
## prioridade padrão, zero. Resultado: a mira de área (2) e o contorno de ameaça
## (3) eram desenhados por cima dos cantos brancos, e justo na hora de escolher
## o alvo — o único momento em que essas duas camadas existem — o jogador perdia
## de vista onde o cursor estava.
const PRIORIDADE_CURSOR := 5

var terreno: TerrainBuilder = null

## Uma raiz por camada, para limpar uma sem tocar nas outras.
var _camadas: Dictionary = {}
var _materiais: Dictionary = {}
var _cursor: Node3D = null
var _cursor_celula := Vector2i.ZERO
var _fase := 0.0


func montar(terra: TerrainBuilder) -> void:
	terreno = terra
	for chave in CORES.keys():
		var raiz := Node3D.new()
		raiz.name = "Camada_" + chave
		add_child(raiz)
		_camadas[chave] = raiz
		_materiais[chave] = _material(CORES[chave], int(PRIORIDADE.get(chave, 1)),
			VAZADAS.has(chave))
	_montar_cursor()


## Material de decalque: transparente, sem luz e sem escrever profundidade — se
## escrevesse, dois tiles vizinhos brigariam pela mesma borda e piscariam.
##
## Sobre a ordenação de transparente, que o manual avisa que quebra quando dois
## planos se sobrepõem: aqui NÃO se usa Alpha Cut nem Opaque Pre-Pass, e por
## motivo. Alpha Cut decide cada pixel entre opaco e invisível, e o que estes
## decalques são é justamente meio-tom — cortar apagaria o azul de movimento
## inteiro, que é o dado mais consultado da batalha. Opaque Pre-Pass volta a
## ESCREVER profundidade, e escrever profundidade num plano encostado na tampa
## do tile é a receita do z-fighting que fazia o azul piscar de longe. O que
## resolve para decalque coplanar é o par que está aqui: profundidade desligada
## mais `render_priority` fixo por camada, que tira a ordem das mãos da câmera.
## (Alpha Cut continua sendo a saída certa para `Sprite3D`/`Label3D` de unidade,
## que são planos separados no espaço — mas isso é de outra frente.)
func _material(cor: Color, prioridade := 1, vazado := false) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = cor
	m.albedo_texture = _textura_vazada() if vazado else _textura_tile(cor)
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	## Linear COM mipmap, e não vizinho mais próximo.
	##
	## Este era o outro motivo do piscar. A borda do decalque tem um pixel
	## de largura na textura; num tile longe, esse pixel cai entre duas
	## amostras e o vizinho mais próximo ora pega a borda, ora pega o miolo
	## — a cada quadro, conforme a câmera se mexe. O resultado é um
	## formigamento que o olho lê como pisca-pisca. Mipmap resolve porque a
	## redução passa a ser média em vez de sorteio.
	##
	## O sprite do personagem continua em vizinho mais próximo: lá o pixel
	## duro é o estilo. Aqui não é estilo, é uma moldura.
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	m.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	## Ordem de desenho fixa entre as camadas. Sem isto o motor ordena os
	## transparentes por distância, e um tile que está em duas camadas ao
	## mesmo tempo trocava de ordem conforme a câmera girava — a cor dele
	## mudava sozinha no meio do giro.
	m.render_priority = prioridade
	return m


## O tile pintado tem a borda mais forte que o miolo. Assim vinte tiles juntos
## continuam se lendo como vinte quadrados, e não como uma mancha só — que é o
## erro clássico que faz o jogador contar passo errado.
static func _textura_tile(cor: Color) -> ImageTexture:
	## 32 e não 16: a moldura passou a ter três texels de espessura, que é o
	## mínimo para ela sobreviver à redução do mipmap sem sumir.
	var n := 32
	var img := Image.create(n, n, false, Image.FORMAT_RGBA8)
	for y in range(n):
		for x in range(n):
			var borda := mini(mini(x, y), mini(n - 1 - x, n - 1 - y))
			## Miolo mais cheio do que antes (0.55): o azul precisa dizer
			## “dá para andar aqui” de longe, não só sugerir.
			var a := 0.62
			if borda <= 1:
				a = 1.0
			elif borda == 2:
				a = 0.88
			img.set_pixel(x, y, Color(1, 1, 1, a))
	img.generate_mipmaps()
	return ImageTexture.create_from_image(img)


## Tile só de contorno: miolo transparente, moldura cheia.
##
## Serve para informação que precisa aparecer SEM tomar conta do tile,
## porque outra camada já está dizendo algo ali. É o caso da ameaça do
## inimigo, que se sobrepõe ao meu alcance de movimento quase inteiro.
static func _textura_vazada() -> ImageTexture:
	var n := 32
	var img := Image.create(n, n, false, Image.FORMAT_RGBA8)
	for y in range(n):
		for x in range(n):
			var borda := mini(mini(x, y), mini(n - 1 - x, n - 1 - y))
			## Três texels, como a moldura cheia: menos que isso some no
			## mipmap e o contorno volta a formigar de longe.
			var a := 0.0
			if borda <= 1:
				a = 1.0
			elif borda == 2:
				a = 0.55
			img.set_pixel(x, y, Color(1, 1, 1, a))
	img.generate_mipmaps()
	return ImageTexture.create_from_image(img)


## Pinta uma camada. Substitui o conteúdo anterior dela por inteiro.
##
## REAPROVEITA os quadrados em vez de destruir e recriar, e este é o
## terceiro motivo do piscar — o mais bobo e o mais visível. `queue_free`
## só apaga no FIM do quadro. Quem chamava `limpar` e `pintar` em seguida,
## como a mira de área faz a cada passo do cursor, tinha por um quadro os
## quadrados velhos E os novos desenhados no mesmo lugar: dois decalques
## transparentes somados, ou seja, um lampejo de cor dobrada a cada tecla.
func pintar(camada: String, celulas: Array) -> void:
	var raiz: Node3D = _camadas.get(camada, null)
	if raiz == null:
		return

	## As células que sobrevivem ao filtro, resolvidas antes de mexer nos
	## nós: assim a quantidade final já é conhecida.
	var boas: Array[Vector3] = []
	for c in celulas:
		if terreno.grid.pisavel(c):
			boas.append(terreno.topo(c) + Vector3(0.0, ALTURA, 0.0))

	## Cria só o que falta.
	while raiz.get_child_count() < boas.size():
		var m := MeshInstance3D.new()
		var quad := QuadMesh.new()
		quad.size = Vector2(TerrainBuilder.TILE - TerrainBuilder.JUNTA,
			TerrainBuilder.TILE - TerrainBuilder.JUNTA)
		m.mesh = quad
		m.material_override = _materiais[camada]
		m.rotation_degrees.x = -90.0
		raiz.add_child(m)

	## Reposiciona os que existem e esconde a sobra. Esconder, e não
	## apagar: o alcance de movimento tem sempre mais ou menos o mesmo
	## tamanho, então guardar os nós evita alocar dezenas de malhas a cada
	## turno pelo resto da batalha.
	for i in range(raiz.get_child_count()):
		var no := raiz.get_child(i) as MeshInstance3D
		if i < boas.size():
			no.position = boas[i]
			no.visible = true
		else:
			no.visible = false


func limpar(camada: String) -> void:
	pintar(camada, [])


func limpar_tudo() -> void:
	for chave in _camadas.keys():
		limpar(chave)


## --- Cursor ---

## Moldura branca de quatro cantos. Cantos em vez de quadrado inteiro porque o
## quadrado competiria com os tiles pintados; o canto lê como "seleção" mesmo
## por cima de azul.
func _montar_cursor() -> void:
	_cursor = Node3D.new()
	_cursor.name = "Cursor"
	add_child(_cursor)

	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(1, 1, 1, 1)
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	mat.render_priority = PRIORIDADE_CURSOR

	var meio := (TerrainBuilder.TILE - TerrainBuilder.JUNTA) * 0.5
	var comprimento := 0.30
	var espessura := 0.055
	## `for sx in [...]` deixa `sx` SEM tipo e a inferência falha adiante, em
	## silêncio, derrubando o arquivo inteiro. O tipo é escrito à mão de
	## propósito.
	for sx: float in [-1.0, 1.0]:
		for sz: float in [-1.0, 1.0]:
			for eixo in range(2):
				var m := MeshInstance3D.new()
				var quad := QuadMesh.new()
				if eixo == 0:
					quad.size = Vector2(comprimento, espessura)
					m.position = Vector3(sx * (meio - comprimento * 0.5), 0.0, sz * meio)
				else:
					quad.size = Vector2(espessura, comprimento)
					m.position = Vector3(sx * meio, 0.0, sz * (meio - comprimento * 0.5))
				m.mesh = quad
				m.material_override = mat
				m.rotation_degrees.x = -90.0
				_cursor.add_child(m)


func mover_cursor(c: Vector2i) -> void:
	_cursor_celula = c
	if _cursor and terreno != null:
		_cursor.position = terreno.topo(c) + Vector3(0.0, ALTURA * 2.0, 0.0)


func mostrar_cursor(v: bool) -> void:
	if _cursor:
		_cursor.visible = v


func celula_do_cursor() -> Vector2i:
	return _cursor_celula


func _process(delta: float) -> void:
	_fase += delta
	if _cursor == null or not _cursor.visible:
		return
	## Pulsa de leve. É o único elemento animado da camada, e é o que o olho
	## procura primeiro quando volta para a tela.
	var p := 1.0 + sin(_fase * 5.0) * 0.06
	_cursor.scale = Vector3(p, 1.0, p)
