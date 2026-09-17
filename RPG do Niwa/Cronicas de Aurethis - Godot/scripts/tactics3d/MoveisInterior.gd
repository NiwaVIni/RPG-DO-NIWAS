class_name MoveisInterior
extends RefCounted

## Os móveis de dentro de casa: armário, mesa, barril, vaso, cesto, banco, cama,
## arca — e as peças que ficam na parede, janela, quadro, prateleira e roupa
## pendurada.
##
## ## Por que este arquivo existe
##
## O cenário do jogo é montado com `MultiMesh`: uma forma só, girada e escalada,
## repetida pelas células. Isso é certo para campo de batalha — o que bloqueia
## passagem tem de ser RECONHECÍVEL num relance, e vinte pedras diferentes fazem
## o jogador olhar duas vezes para saber por onde não passa.
##
## Dentro de casa a regra se inverte. Um cômodo em que todo obstáculo tem a
## mesma forma não é um cômodo: é um depósito. A primeira versão desta sala era
## exatamente isso — quatro arcas iguais numa caixa de madeira — e o cliente
## disse, com razão, que estava longe. O que faz um interior ler como lugar onde
## alguém mora é a VARIEDADE das peças e o fato de elas encostarem nas paredes.
##
## Aqui, então, cada móvel é um nó próprio com a própria malha e o próprio
## material. São cinco a oito por sala; o custo é irrelevante e a leitura muda
## por completo.
##
## ## As medidas saíram do vídeo, não do gosto
##
## Cores medianas medidas quadro a quadro na referência, em `Color` linear:
##
##   chão                 0.26, 0.21, 0.15
##   móvel escuro         0.15, 0.13, 0.08
##   barril               0.18, 0.15, 0.14
##   pano da mesa         0.55, 0.53, 0.44
##   luz da janela        0.61, 0.58, 0.57
##
## O que essa tabela diz é mais importante que os números: **o cômodo é escuro,
## e só três coisas são claras** — o pano da mesa, a louça e a janela. É esse
## contraste que dá a hora do dia a um cenário sem céu. A primeira versão tinha
## o chão com o dobro do brilho do da referência, e por isso nada dentro dela
## conseguia se destacar.
##
## ## O que NÃO se copia
##
## Da referência saem proporção, arranjo e valor de luz. Nenhuma forma, textura
## ou objeto é copiado: cada peça abaixo é desenhada aqui, em código, com as
## mesmas ferramentas de `LowPoly` que fazem o resto do jogo. É a mesma regra
## que vale para o elenco e para o campo.

## O quadro de UV que todas as peças usam: a textura inteira, meio texel para
## dentro. Móvel não tem atlas — cada peça leva a textura dela.
const UV := Rect2(0.02, 0.02, 0.96, 0.96)

## Os tipos que `montar` conhece. Quem pede um tipo fora desta lista recebe a
## arca, e um aviso: móvel que não existe vira buraco no cômodo, e buraco no
## cômodo é uma célula bloqueada sem nada em cima.
const TIPOS := ["armario", "mesa", "barril", "vaso", "cesto", "banco", "cama", "arca",
	"trono", "mesa_comprida"]

## Os tipos que ficam na PAREDE, e não numa célula.
const TIPOS_PAREDE := ["janela", "quadro", "prateleira", "roupas", "tocha", "estandarte"]


## Um móvel pronto, de pé sobre y = 0 e cabendo numa célula.
##
## Devolve `Node3D` e não `Mesh` porque quase toda peça tem duas matérias — a
## madeira e o pano, a cerâmica e a folha — e um `MeshInstance3D` só aceita um
## material. Dois filhos custam menos que um atlas que ninguém mais usa.
static func montar(tipo: String, b: Dictionary) -> Node3D:
	var no := Node3D.new()
	no.name = "Movel_" + tipo
	match tipo:
		"armario": _armario(no, b)
		"mesa": _mesa(no, b)
		"barril": _barril(no, b)
		"vaso": _vaso(no, b)
		"cesto": _cesto(no, b)
		"banco": _banco(no, b)
		"cama": _cama(no, b)
		"trono": _trono(no, b)
		"mesa_comprida": _mesa_comprida(no, b)
		_: _arca(no, b)
	return no


## Uma peça de parede, montada no plano XY com o zero no pé dela e a frente
## apontando para +Z. Quem chama gira e encosta na parede certa.
static func montar_parede(tipo: String, b: Dictionary) -> Node3D:
	var no := Node3D.new()
	no.name = "Parede_" + tipo
	match tipo:
		"janela": _janela(no, b)
		"quadro": _quadro(no, b)
		"prateleira": _prateleira(no, b)
		"tocha": _tocha(no, b)
		"estandarte": _estandarte(no, b)
		_: _roupas(no, b)
	return no


## --- As cores da sala, derivadas da paleta do bioma ---------------------
##
## Saem do bioma e não de constantes soltas: o dia em que houver uma segunda
## casa — uma cabana de mineiro, um posto de fronteira — ela troca a paleta e a
## mobília acompanha sozinha. Constante solta aqui obrigaria a repetir o móvel
## inteiro para mudar o tom da madeira.

static func _madeira(b: Dictionary) -> Color:
	## CLAREIA em relação à parede, e não escurece.
	##
	## Foi o contrário na primeira versão, e o armário saiu como um retângulo
	## preto encostado numa parede quase preta. Móvel mais escuro que a parede em
	## que ele encosta perde a silhueta — e num cômodo dominado por marrom, a
	## silhueta é tudo o que separa uma peça da outra.
	return Color(b["parede"]).lightened(0.16)


static func _madeira_clara(b: Dictionary) -> Color:
	return Color(b["laje"]).lightened(0.06)


static func _pano(b: Dictionary) -> Color:
	## O pano é a coisa mais clara do cômodo depois da janela, e é de propósito:
	## medido na referência ele está em 0,55 contra 0,26 do chão. Num cômodo
	## escuro, o tecido é o que guia o olho até onde a cena acontece.
	return Color(0.55, 0.53, 0.44)


static func _metal(b: Dictionary) -> Color:
	return Color(0.30, 0.29, 0.27)


static func _mat_madeira(b: Dictionary) -> Material:
	return RetroTexture.material(RetroTexture.tabua(31, _madeira(b)))


static func _mat_pano(b: Dictionary) -> Material:
	return RetroTexture.material(RetroTexture.laje(32, _pano(b)))


static func _peca(no: Node3D, st: SurfaceTool, mat: Material, nome: String) -> void:
	var m := MeshInstance3D.new()
	m.mesh = LowPoly.fechar(st)
	m.material_override = mat
	m.name = nome
	no.add_child(m)


## --- Os móveis ----------------------------------------------------------

## Armário de louça: o móvel mais alto do cômodo, e o que encosta na parede.
##
## A louça é o motivo dele existir. Um armário fechado é uma caixa alta; o que
## conta a história é a prateleira aberta com pratos claros contra o fundo
## escuro, que na referência é a segunda coisa mais clara da sala. Por isso o
## vão é ESCURECIDO e os pratos ficam em material de pano — sem esse contraste
## a louça desaparece dentro da própria estante.
static func _armario(no: Node3D, b: Dictionary) -> void:
	var madeira := LowPoly.abrir()
	var m := _madeira(b)
	## Corpo, recuado para o fundo da célula: armário no meio da sala é
	## guarda-roupa de loja de móveis.
	LowPoly.caixa(madeira, Vector3(0.0, 0.76, -0.22), Vector3(0.84, 1.52, 0.36), UV, m)
	## Cornija: a saliência no alto. São dois centímetros de altura e é o que
	## separa "armário" de "porta encostada na parede".
	LowPoly.caixa(madeira, Vector3(0.0, 1.55, -0.20), Vector3(0.92, 0.08, 0.42), UV,
		m.lightened(0.10))
	## Pé corrido embaixo, pela mesma razão do rodapé de um móvel de verdade:
	## levanta a peça do chão e a sombra por baixo diz que ela está apoiada.
	LowPoly.caixa(madeira, Vector3(0.0, 0.05, -0.22), Vector3(0.88, 0.10, 0.40), UV,
		m.darkened(0.25))
	## Os três vãos, escurecidos. Ficam um fio à frente do corpo para não
	## brigarem por profundidade com ele.
	##
	## O corpo vai de z = -0,40 a -0,04; o vão fica em -0,05, ou seja, com a face
	## dianteira em -0,02. Esse número decide onde a louça pode ficar, e a
	## primeira versão errou: com os pratos em -0,06 eles ficavam ATRÁS da face
	## do vão e o armário saía como um bloco preto. A louça é a única coisa clara
	## desta peça — escondê-la é perder a peça inteira.
	for k: float in [0.44, 0.86, 1.26]:
		LowPoly.caixa(madeira, Vector3(0.0, k, -0.05), Vector3(0.70, 0.30, 0.06), UV,
			m.darkened(0.62))
	_peca(no, madeira, _mat_madeira(b), "Corpo")

	var louca := LowPoly.abrir()
	var p := _pano(b)
	## Pratos e canecas: blocos pequenos, três por prateleira. Não são pratos
	## desenhados, e não precisam ser — a 1,5 unidade de distância o que se lê é
	## uma fileira de manchas claras, que é exatamente o que a referência mostra.
	for k2: float in [0.44, 0.86, 1.26]:
		for i: int in range(3):
			var x := -0.22 + float(i) * 0.22
			## z = 0,0: à FRENTE da face do vão (-0,02), não dentro dele.
			LowPoly.caixa(louca, Vector3(x, k2 - 0.05, 0.0),
				Vector3(0.13, 0.16, 0.05), UV, p.lightened(0.04 * float(i)))
	_peca(no, louca, _mat_pano(b), "Louca")


## Mesa com toalha. A toalha é a peça, não o enfeite.
##
## Uma mesa de madeira nua num cômodo de madeira escura some. Na referência a
## toalha clara é o centro visual do interior inteiro — é sobre ela que a cena
## acontece. A saia dela desce 0,16 e passa da borda do tampo: pano rente ao
## tampo lê como tinta, pano sobrando lê como tecido.
static func _mesa(no: Node3D, b: Dictionary) -> void:
	var madeira := LowPoly.abrir()
	var m := _madeira(b)
	LowPoly.caixa(madeira, Vector3(0.0, 0.52, 0.0), Vector3(0.86, 0.06, 0.62), UV, m)
	for dx: float in [-0.36, 0.36]:
		for dz: float in [-0.24, 0.24]:
			LowPoly.caixa(madeira, Vector3(dx, 0.25, dz),
				Vector3(0.07, 0.50, 0.07), UV, m.darkened(0.15))
	_peca(no, madeira, _mat_madeira(b), "Tampo")

	var pano := LowPoly.abrir()
	var p := _pano(b)
	LowPoly.caixa(pano, Vector3(0.0, 0.56, 0.0), Vector3(0.92, 0.04, 0.70), UV, p)
	## A saia, quatro abas. Caixas finas e não uma só maior: assim as quinas
	## laterais do pano aparecem, e é a quina que diz que ele está pendurado.
	LowPoly.caixa(pano, Vector3(0.0, 0.47, 0.35), Vector3(0.92, 0.16, 0.04), UV,
		p.darkened(0.12))
	LowPoly.caixa(pano, Vector3(0.0, 0.47, -0.35), Vector3(0.92, 0.16, 0.04), UV,
		p.darkened(0.20))
	LowPoly.caixa(pano, Vector3(0.46, 0.47, 0.0), Vector3(0.04, 0.16, 0.70), UV,
		p.darkened(0.14))
	LowPoly.caixa(pano, Vector3(-0.46, 0.47, 0.0), Vector3(0.04, 0.16, 0.70), UV,
		p.darkened(0.18))
	_peca(no, pano, _mat_pano(b), "Toalha")


## Barril: dois troncos opostos fazem a barriga, e os arcos de ferro fazem o
## resto. Sem os arcos é um pote; com eles é um barril, e custam duas caixas.
static func _barril(no: Node3D, b: Dictionary) -> void:
	var st := LowPoly.abrir()
	var m := Color(0.18, 0.15, 0.14)
	## Metade de baixo abre para cima, metade de cima fecha: a barriga sai da
	## junta entre as duas, sem uma malha curva.
	LowPoly.tronco(st, Vector3(0.0, 0.18, 0.0), Vector3(0.52, 0.36, 0.52),
		Vector2(1.16, 1.16), UV, m)
	LowPoly.tronco(st, Vector3(0.0, 0.54, 0.0), Vector3(0.60, 0.36, 0.60),
		Vector2(0.86, 0.86), UV, m.lightened(0.05))
	## Tampo, um fio abaixo da boca.
	LowPoly.caixa(st, Vector3(0.0, 0.70, 0.0), Vector3(0.46, 0.04, 0.46), UV,
		m.lightened(0.14))
	_peca(no, st, RetroTexture.material(RetroTexture.casca(33, m)), "Aduelas")

	var ferro := LowPoly.abrir()
	var f := _metal(b)
	for y: float in [0.14, 0.60]:
		LowPoly.tronco(ferro, Vector3(0.0, y, 0.0), Vector3(0.60, 0.06, 0.60),
			Vector2(1.0, 1.0), UV, f)
	_peca(no, ferro, RetroTexture.material(RetroTexture.laje(34, f)), "Arcos")


## Vaso com planta. O verde é a única cor viva de um cômodo inteiro em marrom, e
## por isso ele aparece em quase todo interior da referência.
static func _vaso(no: Node3D, b: Dictionary) -> void:
	var barro := LowPoly.abrir()
	var c := Color(0.34, 0.22, 0.16)
	## Boca mais larga que o fundo: é o que faz um vaso de barro parecer vaso e
	## não copo.
	LowPoly.tronco(barro, Vector3(0.0, 0.17, 0.0), Vector3(0.34, 0.34, 0.34),
		Vector2(1.34, 1.34), UV, c)
	LowPoly.tronco(barro, Vector3(0.0, 0.36, 0.0), Vector3(0.46, 0.06, 0.46),
		Vector2(1.0, 1.0), UV, c.lightened(0.12))
	_peca(no, barro, RetroTexture.material(RetroTexture.laje(35, c)), "Vaso")

	var folha := LowPoly.abrir()
	## O verde é escrito aqui e não herdado da paleta.
	##
	## Ele vinha de `musgo_b`, que num cenário aberto é mato — mas o interior
	## precisou que `musgo` virasse marrom (é o material da soleira), e a planta
	## foi junto: folha marrom. Cor de planta é cor de PLANTA, e não a cor do que
	## o bioma chama de mato.
	var v := Color(0.30, 0.44, 0.26)
	## Cinco lâminas abrindo em leque. Lâmina e não copa: planta de dentro de
	## casa tem folha comprida e separada, e uma copa fechada aqui leria como
	## arbusto de jardim.
	for i: int in range(5):
		var a := TAU * float(i) / 5.0 + 0.3
		var base := Vector3(cos(a) * 0.10, 0.36, sin(a) * 0.10)
		LowPoly.ponta(folha, base, Vector2(0.13, 0.13), 0.42 + float(i % 3) * 0.09,
			UV, v.darkened(0.06 * float(i % 3)))
	_peca(no, folha, RetroTexture.material(RetroTexture.folhagem(36, v)), "Folhas")


## Cesto de fruta. Pequeno e no chão, e é a peça que diz que a casa é habitada
## em vez de mobiliada.
static func _cesto(no: Node3D, b: Dictionary) -> void:
	var vime := LowPoly.abrir()
	var c := Color(0.44, 0.34, 0.20)
	LowPoly.tronco(vime, Vector3(0.0, 0.15, 0.0), Vector3(0.34, 0.30, 0.34),
		Vector2(1.28, 1.28), UV, c)
	_peca(no, vime, RetroTexture.material(RetroTexture.casca(37, c)), "Vime")

	var fruta := LowPoly.abrir()
	var f := Color(0.52, 0.16, 0.14)
	for i: int in range(6):
		var a := TAU * float(i) / 6.0
		LowPoly.caixa(fruta, Vector3(cos(a) * 0.11, 0.33, sin(a) * 0.11),
			Vector3(0.11, 0.11, 0.11), UV, f.lightened(0.05 * float(i % 3)))
	LowPoly.caixa(fruta, Vector3(0.0, 0.35, 0.0), Vector3(0.12, 0.12, 0.12), UV,
		f.lightened(0.12))
	_peca(no, fruta, RetroTexture.material(RetroTexture.laje(38, f)), "Fruta")


## Banco de três pernas. É o móvel mais baixo, e existe para quebrar a altura:
## uma sala em que tudo tem a mesma altura lê como maquete.
static func _banco(no: Node3D, b: Dictionary) -> void:
	var st := LowPoly.abrir()
	var m := _madeira(b).lightened(0.08)
	LowPoly.tronco(st, Vector3(0.0, 0.40, 0.0), Vector3(0.40, 0.07, 0.40),
		Vector2(1.0, 1.0), UV, m)
	for i: int in range(3):
		var a := TAU * float(i) / 3.0 + 0.5
		LowPoly.caixa(st, Vector3(cos(a) * 0.13, 0.19, sin(a) * 0.13),
			Vector3(0.06, 0.38, 0.06), UV, m.darkened(0.18))
	_peca(no, st, _mat_madeira(b), "Banco")


## Cama. Baixa e larga, com travesseiro claro: é o travesseiro que diz o que ela
## é — sem ele, uma cama vista de cima é um caixote comprido.
static func _cama(no: Node3D, b: Dictionary) -> void:
	var madeira := LowPoly.abrir()
	var m := _madeira(b)
	LowPoly.caixa(madeira, Vector3(0.0, 0.14, 0.0), Vector3(0.80, 0.28, 0.64), UV, m)
	## Cabeceira, no fundo da célula.
	LowPoly.caixa(madeira, Vector3(0.0, 0.40, -0.30), Vector3(0.84, 0.52, 0.08), UV,
		m.lightened(0.08))
	_peca(no, madeira, _mat_madeira(b), "Estrado")

	var roupa := LowPoly.abrir()
	var p := _pano(b).darkened(0.18)
	LowPoly.caixa(roupa, Vector3(0.0, 0.32, 0.04), Vector3(0.78, 0.10, 0.56), UV, p)
	LowPoly.caixa(roupa, Vector3(0.0, 0.40, -0.20), Vector3(0.50, 0.10, 0.18), UV,
		_pano(b).lightened(0.10))
	_peca(no, roupa, _mat_pano(b), "Colcha")


## Arca. A peça que já existia, e a que sobra quando ninguém disse qual móvel
## fica na célula — ver `montar`.
static func _arca(no: Node3D, b: Dictionary) -> void:
	var st := LowPoly.abrir()
	var m := _madeira(b)
	LowPoly.caixa(st, Vector3(0.0, 0.26, 0.0), Vector3(0.66, 0.40, 0.50), UV, m)
	for dx: float in [-0.24, 0.24]:
		LowPoly.caixa(st, Vector3(dx, 0.05, 0.0), Vector3(0.10, 0.12, 0.46), UV,
			m.darkened(0.22))
	_peca(no, st, _mat_madeira(b), "Caixa")

	var tampa := LowPoly.abrir()
	LowPoly.tronco(tampa, Vector3(0.0, 0.51, 0.0), Vector3(0.70, 0.12, 0.54),
		Vector2(0.82, 0.82), UV, _madeira_clara(b))
	LowPoly.caixa(tampa, Vector3(0.0, 0.46, 0.26), Vector3(0.16, 0.10, 0.05), UV,
		_metal(b).lightened(0.10))
	_peca(no, tampa, RetroTexture.material(
		RetroTexture.tabua(39, _madeira_clara(b))), "Tampa")


## Trono: dois degraus, o assento e o respaldo alto com o pano da casa.
##
## O respaldo é o que faz a peça. Assento sozinho é banco; o que diz "trono" é a
## altura das costas contra a parede do salão, e é por isso que ele sobe 2,1 —
## mais alto que qualquer móvel de casa, que para em 1,52 no armário.
static func _trono(no: Node3D, b: Dictionary) -> void:
	var pedra := LowPoly.abrir()
	var p := Color(b["coluna"])
	## Os degraus: o de baixo passa da largura do de cima. Degrau do mesmo
	## tamanho lê como bloco, e o trono perde o pedestal.
	LowPoly.caixa(pedra, Vector3(0.0, 0.07, 0.0), Vector3(0.94, 0.14, 0.86), UV, p)
	LowPoly.caixa(pedra, Vector3(0.0, 0.21, -0.06), Vector3(0.76, 0.14, 0.72), UV,
		p.lightened(0.06))
	## Assento e braços, em pedra: madeira aqui brigaria com a mesa comprida,
	## que é a peça de madeira do salão.
	LowPoly.caixa(pedra, Vector3(0.0, 0.46, -0.06), Vector3(0.68, 0.36, 0.64), UV,
		p.darkened(0.10))
	for dx: float in [-0.30, 0.30]:
		LowPoly.caixa(pedra, Vector3(dx, 0.74, -0.06), Vector3(0.12, 0.28, 0.60), UV,
			p.darkened(0.04))
	LowPoly.caixa(pedra, Vector3(0.0, 1.32, -0.32), Vector3(0.72, 1.44, 0.16), UV, p)
	## A ponta do respaldo, que é a silhueta vista de longe.
	LowPoly.ponta(pedra, Vector3(0.0, 2.04, -0.32), Vector2(0.72, 0.16), 0.30,
		UV, p.lightened(0.10))
	_peca(no, pedra, RetroTexture.material(RetroTexture.laje(41, p)), "Pedra")

	var pano := LowPoly.abrir()
	## O pano do respaldo e a almofada: são as duas coisas claras da peça, pelo
	## mesmo motivo que a toalha na mesa de casa.
	var c := _pano(b)
	LowPoly.caixa(pano, Vector3(0.0, 1.30, -0.22), Vector3(0.54, 1.20, 0.05), UV,
		c.darkened(0.06))
	LowPoly.caixa(pano, Vector3(0.0, 0.66, -0.06), Vector3(0.60, 0.10, 0.58), UV, c)
	_peca(no, pano, _mat_pano(b), "Pano")


## Mesa comprida de salão: o tampo atravessa a célula inteira, com toalha
## corrida e dois bancos encostados.
##
## É a mesa de casa esticada, e a diferença não é só tamanho: aqui a toalha
## corre de ponta a ponta e sobra nas duas cabeceiras, que é o que diz "mesa
## posta para muita gente" sem precisar de louça desenhada.
static func _mesa_comprida(no: Node3D, b: Dictionary) -> void:
	var madeira := LowPoly.abrir()
	var m := _madeira(b)
	LowPoly.caixa(madeira, Vector3(0.0, 0.72, 0.0), Vector3(0.94, 0.10, 0.62), UV, m)
	for dz: float in [-0.22, 0.22]:
		for dx: float in [-0.38, 0.38]:
			LowPoly.caixa(madeira, Vector3(dx, 0.34, dz), Vector3(0.10, 0.68, 0.10),
				UV, m.darkened(0.24))
	## Travessa embaixo: é o que impede a mesa de ler como quatro palitos com
	## uma tábua em cima.
	LowPoly.caixa(madeira, Vector3(0.0, 0.26, 0.0), Vector3(0.80, 0.08, 0.10), UV,
		m.darkened(0.30))
	for dz2: float in [-0.44, 0.44]:
		LowPoly.caixa(madeira, Vector3(0.0, 0.40, dz2), Vector3(0.88, 0.10, 0.22), UV,
			m.darkened(0.16))
	_peca(no, madeira, _mat_madeira(b), "Madeira")

	var pano := LowPoly.abrir()
	var c := _pano(b)
	LowPoly.caixa(pano, Vector3(0.0, 0.78, 0.0), Vector3(0.98, 0.06, 0.68), UV, c)
	for dx2: float in [-0.49, 0.49]:
		LowPoly.caixa(pano, Vector3(dx2, 0.66, 0.0), Vector3(0.05, 0.22, 0.66), UV,
			c.darkened(0.08))
	_peca(no, pano, _mat_pano(b), "Toalha")


## --- As peças de parede -------------------------------------------------

## Janela: o caixilho, o vidro que ACENDE e duas cortinas.
##
## É a peça mais importante do cômodo, e não pela forma. Um interior sem fonte
## de luz visível é um cenário sem hora do dia — a referência tem janela em
## quase todo quarto, e é dela que vem a única área clara da imagem. O vidro
## aqui é material EMISSIVO, não pintado de branco: pintado, ele escurece junto
## com o resto quando a luz da cena baixa, e a janela apaga com o quarto.
static func _janela(no: Node3D, b: Dictionary) -> void:
	var vidro := MeshInstance3D.new()
	var q := BoxMesh.new()
	q.size = Vector3(0.82, 0.86, 0.06)
	vidro.mesh = q
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.61, 0.58, 0.57)
	mat.emission_enabled = true
	mat.emission = Color(0.98, 0.94, 0.80)
	mat.emission_energy_multiplier = 1.5
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	vidro.material_override = mat
	vidro.position = Vector3(0.0, 1.30, 0.0)
	vidro.name = "Vidro"
	no.add_child(vidro)

	var caix := LowPoly.abrir()
	var m := _madeira(b)
	## Caixilho: quatro barras em volta, mais os dois montantes que dividem o
	## vidro em quadros. Sao os montantes que fazem a luz virar JANELA em vez de
	## retangulo aceso.
	LowPoly.caixa(caix, Vector3(0.0, 1.78, 0.02), Vector3(0.96, 0.10, 0.10), UV, m)
	LowPoly.caixa(caix, Vector3(0.0, 0.82, 0.02), Vector3(0.96, 0.10, 0.10), UV, m)
	LowPoly.caixa(caix, Vector3(-0.46, 1.30, 0.02), Vector3(0.10, 1.06, 0.10), UV, m)
	LowPoly.caixa(caix, Vector3(0.46, 1.30, 0.02), Vector3(0.10, 1.06, 0.10), UV, m)
	LowPoly.caixa(caix, Vector3(0.0, 1.30, 0.03), Vector3(0.05, 0.96, 0.06), UV,
		m.darkened(0.10))
	LowPoly.caixa(caix, Vector3(0.0, 1.30, 0.03), Vector3(0.90, 0.05, 0.06), UV,
		m.darkened(0.10))
	_peca(no, caix, _mat_madeira(b), "Caixilho")

	var cortina := LowPoly.abrir()
	## Amarelas, e essa cor está medida: na referência as cortinas são o amarelo
	## mais forte da tela. Num quarto marrom, tecido colorido é o que impede a
	## janela de virar um buraco branco na parede.
	var amarelo := Color(0.78, 0.64, 0.24)
	for lado: float in [-1.0, 1.0]:
		LowPoly.caixa(cortina, Vector3(lado * 0.40, 1.34, 0.10),
			Vector3(0.20, 1.00, 0.05), UV, amarelo.darkened(0.06))
		LowPoly.caixa(cortina, Vector3(lado * 0.34, 1.74, 0.10),
			Vector3(0.34, 0.16, 0.05), UV, amarelo.lightened(0.08))
	_peca(no, cortina, RetroTexture.material(RetroTexture.laje(40, amarelo)),
		"Cortinas")


## Tocha de parede: o braço de ferro, a lenha e a CHAMA, que é luz de verdade.
##
## É a peça que faz um salão de pedra ter hora do dia. A janela resolve isso num
## quarto de casa; num salão fundo ela ilumina só a fileira da frente, e o resto
## do cômodo fica sem nada. A chama é emissiva e solta uma `OmniLight3D` de
## alcance curto — sem a luz, ela é um borrão laranja pintado na parede.
static func _tocha(no: Node3D, b: Dictionary) -> void:
	var ferro := LowPoly.abrir()
	var f := _metal(b).lightened(0.06)
	## A ALTURA E MEDIDA NA CAPTURA, e desceu meia unidade depois da primeira.
	## Com a chama em 1,94 a tocha ficava acima da faixa de parede que a lente
	## enquadra num salao de onze casas: na tela sobrava o braco de ferro e o
	## fogo ficava de fora. Altura de arandela de verdade, 1,2 a 1,4, e o que
	## cabe no quadro e ainda le como tocha de parede.
	LowPoly.caixa(ferro, Vector3(0.0, 0.88, 0.04), Vector3(0.14, 0.34, 0.08), UV, f)
	LowPoly.caixa(ferro, Vector3(0.0, 1.08, 0.14), Vector3(0.10, 0.08, 0.24), UV, f)
	LowPoly.tronco(ferro, Vector3(0.0, 1.20, 0.22), Vector3(0.22, 0.20, 0.22),
		Vector2(1.30, 1.30), UV, f.darkened(0.10))
	_peca(no, ferro, RetroTexture.material(RetroTexture.laje(42, f)), "Ferro")

	var chama := MeshInstance3D.new()
	var bico := BoxMesh.new()
	bico.size = Vector3(0.20, 0.30, 0.20)
	chama.mesh = bico
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.98, 0.72, 0.34)
	mat.emission_enabled = true
	mat.emission = Color(1.0, 0.72, 0.32)
	mat.emission_energy_multiplier = 2.2
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	chama.material_override = mat
	chama.position = Vector3(0.0, 1.44, 0.22)
	chama.name = "Chama"
	no.add_child(chama)

	var luz := OmniLight3D.new()
	luz.name = "Luz"
	luz.position = Vector3(0.0, 1.46, 0.34)
	luz.light_color = Color(1.0, 0.78, 0.48)
	luz.light_energy = 1.6
	luz.omni_range = 4.2
	## Sem sombra: cada tocha projetando sombra de mapa inteiro custa caro e
	## rende pouco num cômodo que já tem a sombra do sol da cena.
	luz.shadow_enabled = false
	no.add_child(luz)


## Estandarte: o pano comprido da casa, pendurado na barra.
##
## Serve ao salão o que o quadro serve à sala de casa — parede vazia lê como
## cenário inacabado. Desce 1,6 porque pano curto em parede alta lê como
## toalha pendurada.
static func _estandarte(no: Node3D, b: Dictionary) -> void:
	var barra := LowPoly.abrir()
	var f := _metal(b)
	LowPoly.caixa(barra, Vector3(0.0, 1.90, 0.06), Vector3(0.88, 0.08, 0.08), UV,
		f.lightened(0.10))
	_peca(no, barra, RetroTexture.material(RetroTexture.laje(43, f)), "Barra")

	var pano := LowPoly.abrir()
	## Vermelho queimado, o mesmo do toldo de loja em `Fachadas`: é a cor que o
	## jogo já usa para dizer "isto foi feito por gente", e repeti-la aqui liga o
	## salão à rua em vez de inventar uma segunda paleta de tecido.
	var vermelho := Color(0.46, 0.16, 0.14)
	LowPoly.caixa(pano, Vector3(0.0, 1.12, 0.04), Vector3(0.72, 1.48, 0.05), UV,
		vermelho)
	## A barra de baixo é recortada em duas pontas, e o recorte é feito com dois
	## blocos e não com `LowPoly.ponta`: ponta de altura negativa inverte a face
	## e o pano fica visível só por trás.
	for dx: float in [-0.18, 0.18]:
		LowPoly.caixa(pano, Vector3(dx, 0.30, 0.04), Vector3(0.30, 0.22, 0.05), UV,
			vermelho.darkened(0.12))
	## A faixa clara no meio, que é o que se vê de longe.
	LowPoly.caixa(pano, Vector3(0.0, 1.18, 0.07), Vector3(0.22, 0.90, 0.04), UV,
		_pano(b).darkened(0.10))
	_peca(no, pano, RetroTexture.material(RetroTexture.laje(44, vermelho)), "Pano")


## Quadro na parede: moldura e tela. Peça pequena e barata que faz um serviço
## grande — parede vazia lê como cenário inacabado, e basta UMA coisa pendurada
## para ela virar parede de alguém.
static func _quadro(no: Node3D, b: Dictionary) -> void:
	var st := LowPoly.abrir()
	var m := _madeira(b).lightened(0.14)
	LowPoly.caixa(st, Vector3(0.0, 1.40, 0.03), Vector3(0.62, 0.48, 0.06), UV, m)
	_peca(no, st, _mat_madeira(b), "Moldura")

	var tela := LowPoly.abrir()
	## Um campo e um céu, em duas faixas. Não é um quadro pintado e não tenta
	## ser: a essa distância o que se lê é uma mancha clara emoldurada.
	LowPoly.caixa(tela, Vector3(0.0, 1.48, 0.06), Vector3(0.50, 0.22, 0.03), UV,
		Color(0.42, 0.52, 0.60))
	LowPoly.caixa(tela, Vector3(0.0, 1.31, 0.06), Vector3(0.50, 0.14, 0.03), UV,
		Color(0.36, 0.40, 0.26))
	_peca(no, tela, RetroTexture.material(RetroTexture.laje(41, Color(0.42, 0.48, 0.48))),
		"Tela")


## Prateleira de parede com louça. Mesma ideia do armário, em peça rasa: serve
## para vestir a parede que não comporta um móvel de chão inteiro.
static func _prateleira(no: Node3D, b: Dictionary) -> void:
	var st := LowPoly.abrir()
	var m := _madeira(b)
	LowPoly.caixa(st, Vector3(0.0, 1.20, 0.10), Vector3(0.92, 0.06, 0.24), UV, m)
	for dx: float in [-0.36, 0.36]:
		LowPoly.caixa(st, Vector3(dx, 1.10, 0.06), Vector3(0.06, 0.16, 0.16), UV,
			m.darkened(0.20))
	_peca(no, st, _mat_madeira(b), "Tabua")

	var louca := LowPoly.abrir()
	var p := _pano(b)
	for i: int in range(4):
		LowPoly.caixa(louca, Vector3(-0.30 + float(i) * 0.20, 1.32, 0.10),
			Vector3(0.14, 0.18, 0.12), UV, p.lightened(0.03 * float(i)))
	_peca(no, louca, _mat_pano(b), "Louca")


## Roupa pendurada. Duas peças, uma verde e uma clara.
##
## É o detalhe mais barato do arquivo e um dos que mais rendem: pano pendurado
## num prego é a marca de que aquele cômodo pertence a alguém. Na referência ele
## aparece logo na primeira parede da primeira casa.
static func _roupas(no: Node3D, b: Dictionary) -> void:
	var st := LowPoly.abrir()
	var cores := [Color(0.34, 0.46, 0.30), Color(0.52, 0.50, 0.42)]
	for i: int in range(2):
		var x := -0.20 + float(i) * 0.40
		var c: Color = cores[i]
		## Ombro estreito abrindo para a barra: `tronco` com o topo menor faz a
		## silhueta de roupa pendurada sem uma malha nova.
		LowPoly.tronco(st, Vector3(x, 1.34, 0.07), Vector3(0.30, 0.52, 0.10),
			Vector2(0.52, 1.0), UV, c)
		LowPoly.caixa(st, Vector3(x, 1.62, 0.07), Vector3(0.06, 0.06, 0.06), UV,
			_metal(b))
	_peca(no, st, _mat_pano(b), "Roupas")
