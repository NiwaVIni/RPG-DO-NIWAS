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
	"trono", "mesa_comprida",
	## O kit da loja, de 30/09/2026. Ver a seção deles mais abaixo.
	"estante_alta", "caixotes", "balcao", "tonel", "sacaria",
	## As PEÇAS DE OFÍCIO, de 06/10/2026. Ver a seção delas mais abaixo.
	"tear", "rede", "bigorna", "forno", "alambique", "mo", "bancada", "tina",
	"ervas", "armas", "sino", "poco"]

## As peças de OFÍCIO: as que dizem o que se faz naquele cômodo.
##
## Elas existem por uma conta, e a conta é feia. Em 03/10/2026 eu contei o que
## havia nas 38 salas depois de adensá-las: 22 tipos de peça, **seis deles
## presentes em TODAS as 38** (arca, barril, caixote, saco, janela, aviso), 18
## vocabulários distintos para 38 salas — e **uma única sala, em 38, com um
## objeto que só ela tem**. Era o Armazém, e o objeto era o balcão: justamente
## a sala que eu escrevi à mão antes de o gerador assumir as outras trinta e
## sete.
##
## O Diretor tinha lido isso com o olho, nas nove miniaturas lado a lado, antes
## de eu contar — "se eu apagasse as legendas, não saberia dizer qual é a
## taberna e qual é a botica". A contagem só deu nome ao que ele já via.
##
## A causa foi minha e é simples: o adensamento preenchia por três listas de
## tema — comércio, casa, oficina — e as três compartilhavam quase todas as
## entradas. "Tema" acabou não separando nada. A taberna não tinha caneca, a
## botica não tinha frasco e a serraria não tinha tora porque **nenhuma dessas
## peças existia no kit**.
##
## O conserto não é redesenhar sala nenhuma: é dar a cada ofício uma peça de
## SILHUETA própria — que se reconheça de longe, no tamanho em que o jogo é
## visto — e cobrar por teste que toda sala leve ao menos uma.
const OFICIOS := ["tear", "rede", "bigorna", "forno", "alambique", "mo",
	"bancada", "tina", "ervas", "armas", "sino", "poco", "balcao"]

## As peças ALTAS: as que passam da cabeça de quem anda.
##
## Existe para uma regra de composição poder ser cobrada por teste: **uma alta
## por sala**. Duas peças que chegam ao alto do quadro brigam, e o cômodo perde
## o assunto — a captura da sala-modelo mostrou isso com a estante e o armário
## nas duas pontas da mesma parede.
const ALTAS := ["armario", "estante_alta", "trono"]

## Os tipos que ficam na PAREDE, e não numa célula.
const TIPOS_PAREDE := ["janela", "quadro", "prateleira", "roupas", "tocha", "estandarte",
	"avisos"]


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
		"estante_alta": _estante_alta(no, b)
		"caixotes": _caixotes(no, b)
		"balcao": _balcao(no, b)
		"tonel": _tonel(no, b)
		"sacaria": _sacaria(no, b)
		"tear": _tear(no, b)
		"rede": _rede(no, b)
		"bigorna": _bigorna(no, b)
		"forno": _forno(no, b)
		"alambique": _alambique(no, b)
		"mo": _mo(no, b)
		"bancada": _bancada(no, b)
		"tina": _tina(no, b)
		"ervas": _ervas(no, b)
		"armas": _armas(no, b)
		"sino": _sino(no, b)
		"poco": _poco(no, b)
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
		"avisos": _avisos(no, b)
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
	##
	## E PUXA PARA O QUENTE, de propósito. A paleta do cômodo ficou neutra na
	## virada de 30/09 — era isso que a medição pedia —, e com ela a madeira
	## passou a sair cinza: na captura das salas refeitas, banco e mesa liam como
	## blocos de concreto. A madeira da foto de referência tem 0,25 de saturação
	## contra 0,13 da parede em que ela encosta, e é essa diferença de MATIZ, e
	## não de valor, que diz qual das duas superfícies é madeira.
	var base := Color(b["parede"]).lightened(0.16)
	return Color(minf(base.r * 1.08, 1.0), base.g * 0.99, base.b * 0.82, base.a)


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


## O material da LOUÇA e da mercadoria: o único do cômodo que não apaga junto
## com ele.
##
## A medição de 30/09/2026 é a razão de ele existir. A foto de referência tem
## 4,1 % do quadro acima de 0,6 de luz — a louça, o papel e a janela — e a nossa
## sala tinha 0,8 %. A mercadoria estava lá, com a cor certa escrita no código, e
## saía em 0,19 na tela: ela mora dentro de um vão ESCURO de propósito, e vão
## escuro escurece o que está dentro dele.
##
## Uma emissão fraca resolve sem mentir. Não é `UNSHADED` como o vidro da janela
## — isso achataria a peça e tiraria o volume que a tonalização por face dá —, é
## um piso de luz que impede a peça de cair abaixo do valor em que ela foi
## desenhada. É o mesmo que a louça de verdade faz num cômodo escuro: ela é a
## única coisa que ainda reflete.
static func _mat_louca() -> Material:
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(0.86, 0.84, 0.76)
	## A cor de vértice é quem carrega a variação peça a peça — sem isto todas as
	## jarras saem do mesmo tom e a prateleira lê como uma barra clara.
	m.vertex_color_use_as_albedo = true
	m.emission_enabled = true
	m.emission = Color(0.92, 0.89, 0.79)
	m.emission_energy_multiplier = 0.34
	m.roughness = 1.0
	m.specular_mode = BaseMaterial3D.SPECULAR_DISABLED
	return m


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
	_peca(no, louca, _mat_louca(), "Louca")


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
	## 0,40 e nao 0,18. Medido na captura da rodada 1, o barril saia em 0,09 de
	## luz na tela — silhueta preta encostada numa parede escura —, e na rodada 4,
	## ja com 0,28 escrito aqui, ainda saia em 0,13. Na foto do cliente ele esta
	## em 0,24, ou seja, no mesmo valor do CHAO. Movel que fica muito abaixo do
	## piso em valor nao le como movel: le como buraco.
	##
	## A distancia entre o numero escrito e o numero da tela e a luz da cena mais
	## a tonalizacao por face do `LowPoly`, que sozinha ja tira ate 42 % na face
	## mais escondida — e num barril quase toda face e escondida.
	var m := Color(0.40, 0.38, 0.34)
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
	## A fruta era 0,52 / 0,16 / 0,14 — 0,73 de saturação num cômodo que inteiro
	## vive em 0,15. Com o cesto espalhado por trinta e sete salas, ela virou a
	## coisa mais colorida de quase todas elas, e a regra da referência é uma só:
	## a única coisa colorida na tela é a gente. Aqui ela continua vermelha o
	## bastante para ler como fruta, e não mais que isso.
	var f := Color(0.40, 0.25, 0.20)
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


## --- O kit da loja: as peças de 30/09/2026 ------------------------------
##
## As cinco abaixo saíram da especificação escrita da foto do cliente (ver
## `02-Conhecimento/Especificacao-Interiores.md`). O que elas resolvem não é
## variedade de forma — disso o cômodo já tinha —, é DENSIDADE e ALTURA.
##
## A conta que mudou tudo: na foto de referência há dezoito coisas à vista, uma
## a cada 0,6 célula, e a mais alta passa da cabeça de quem anda por mais de uma
## cabeça inteira. A nossa sala tinha seis peças, nenhuma mais alta que 1,6, e
## por isso lia como depósito com quatro caixas encostadas na parede — não como
## um lugar onde alguém trabalha.
##
## A medida de tudo aqui é H, a altura do boneco: 1,31 unidade de mundo.

## Estante alta de mercadoria: a peça que dá altura ao cômodo. 2,1 H.
##
## Ela é a razão de a parede da sala ter subido. Com a parede antiga, de 1,74
## acima do piso, esta estante não caberia — e uma loja em que a estante cabe
## folgada sob o teto é uma loja de brinquedo.
##
## O vão é ESCURECIDO e a mercadoria fica à frente da face do vão. Foi o que o
## armário já ensinou e a foto confirma: o fundo preto da prateleira é o que faz
## a louça clara existir. Sem ele são duas dúzias de blocos cinzentos sobre
## madeira cinzenta.
static func _estante_alta(no: Node3D, b: Dictionary) -> void:
	var madeira := LowPoly.abrir()
	var m := _madeira(b)
	## Laterais e fundo. O corpo é recuado: estante nasce na parede.
	for dx: float in [-0.44, 0.44]:
		LowPoly.caixa(madeira, Vector3(dx, 1.36, -0.24), Vector3(0.10, 2.72, 0.42),
			UV, m.darkened(0.10))
	LowPoly.caixa(madeira, Vector3(0.0, 1.36, -0.43), Vector3(0.98, 2.72, 0.06), UV,
		m.darkened(0.55))
	## Cimalha e pé, que é o que separa "estante" de "tapume".
	LowPoly.caixa(madeira, Vector3(0.0, 2.74, -0.22), Vector3(1.04, 0.10, 0.48), UV,
		m.lightened(0.12))
	LowPoly.caixa(madeira, Vector3(0.0, 0.06, -0.24), Vector3(1.00, 0.12, 0.44), UV,
		m.darkened(0.28))
	## As quatro prateleiras e os quatro vãos escuros.
	for k: float in [0.56, 1.16, 1.76, 2.36]:
		LowPoly.caixa(madeira, Vector3(0.0, k - 0.05, -0.24), Vector3(0.90, 0.07, 0.42),
			UV, m)
		LowPoly.caixa(madeira, Vector3(0.0, k + 0.24, -0.30), Vector3(0.84, 0.50, 0.06),
			UV, m.darkened(0.72))
	_peca(no, madeira, _mat_madeira(b), "Corpo")

	var louca := LowPoly.abrir()
	## A mercadoria é a coisa CLARA do cômodo, e por isso clareia o pano.
	##
	## Na rodada 1 ela ficou em 0,15 de luz na tela — invisível dentro do vão
	## escuro, que é onde ela precisa estar. A foto do cliente tem a louça em
	## 0,53 contra 0,08 do fundo da estante: é a maior diferença de valor da
	## imagem inteira, e é ela que faz a estante ler como mercadoria e não como
	## móvel fechado.
	var p := _pano(b).lightened(0.18)
	## A mercadoria, quatro peças por prateleira, de alturas diferentes.
	##
	## A altura desigual é o ponto. Fileira de blocos iguais lê como parede
	## listrada; na foto do cliente cada prateleira tem pote alto ao lado de
	## frasco baixo, e é essa serrilha que diz que ali há COISAS e não um padrão.
	var alturas := [0.30, 0.20, 0.34, 0.24]
	var prateleiras := [0.56, 1.16, 1.76, 2.36]
	for n: int in range(prateleiras.size()):
		var k2: float = prateleiras[n]
		for i: int in range(4):
			var alto: float = alturas[(i + n) % 4]
			LowPoly.caixa(louca, Vector3(-0.33 + float(i) * 0.22, k2 + alto * 0.5, -0.22),
				Vector3(0.15, alto, 0.16), UV, p.darkened(0.06 * float(i % 3)))
		## As etiquetas na borda: pequenas, claras, repetidas. Custam duas caixas
		## e são o detalhe que diz "isto está à venda".
		for j: int in range(2):
			LowPoly.caixa(louca, Vector3(-0.24 + float(j) * 0.44, k2 + 0.02, -0.05),
				Vector3(0.12, 0.03, 0.04), UV, p.lightened(0.18))
	_peca(no, louca, _mat_louca(), "Mercadoria")


## Pilha de caixotes de ripa. Três, e cada um TORTO.
##
## O torto é a peça de design, e ele tem limite: até vinte graus, e só em canto.
## Móvel encostado na parede torto lê como casa saqueada; caixote empilhado reto
## lê como armazém de catálogo. A foto do cliente tem os três desencontrados, e
## é disso que vem a sensação de que alguém os pôs ali às pressas.
static func _caixotes(no: Node3D, b: Dictionary) -> void:
	var st := LowPoly.abrir()
	## CLAREIA a madeira, e nao escurece. Medido na rodada 2: a pilha saia em
	## 0,14 de luz contra os 0,31 do caixote da foto. A culpa nao era da cor
	## escrita, era do somatorio — um caixote e feito de ripa com VAO entre elas,
	## e o vao mostra o escuro de dentro; a media da peca cai sozinha, e cada
	## `darkened` empilhado por cima disso cobra de novo.
	var m := _madeira(b).lightened(0.40)
	var pilha := [
		{"y": 0.00, "lado": 0.66, "alto": 0.56, "giro": 0.10, "dx": 0.00, "dz": 0.02},
		{"y": 0.56, "lado": 0.58, "alto": 0.48, "giro": -0.22, "dx": 0.06, "dz": -0.05},
		{"y": 1.04, "lado": 0.46, "alto": 0.38, "giro": 0.30, "dx": -0.08, "dz": 0.06},
	]
	for i: int in range(pilha.size()):
		_caixote(st, pilha[i], m.darkened(0.03 * float(i)))
	_peca(no, st, _mat_madeira(b), "Pilha")


## Um caixote da pilha: quadro de ripas com vão de verdade entre elas.
##
## As ripas são caixas separadas, e não linha desenhada na textura. Custa umas
## dezesseis caixas por peça e é o que sobrevive ao rebaixamento de resolução:
## textura some no `stretch_shrink`, silhueta não.
static func _caixote(st: SurfaceTool, cx: Dictionary, m: Color) -> void:
	var lado := float(cx["lado"])
	var alto := float(cx["alto"])
	var giro := float(cx["giro"])
	var base := Vector3(float(cx["dx"]), float(cx["y"]), float(cx["dz"]))
	var meia := lado * 0.5
	var eixo_x := Vector3(cos(giro), 0.0, sin(giro))
	var eixo_z := Vector3(-sin(giro), 0.0, cos(giro))
	## Quatro montantes de canto.
	for sx: float in [-1.0, 1.0]:
		for sz: float in [-1.0, 1.0]:
			var canto := base + eixo_x * (meia * sx) + eixo_z * (meia * sz)
			LowPoly.caixa(st, canto + Vector3(0.0, alto * 0.5, 0.0),
				Vector3(0.08, alto, 0.08), UV, m.lightened(0.08))
	## Três ripas em cada uma das quatro faces. A ripa é uma caixa FINA no
	## sentido da face e comprida no outro; girada, ela deixa de ser paralela aos
	## eixos, e por isso a medida sai do vetor e não de um número escrito.
	for k: int in range(3):
		var y := alto * (0.20 + 0.30 * float(k))
		var cor := m.darkened(0.05 * float(k))
		for s: float in [-1.0, 1.0]:
			var mx := base + eixo_x * (meia * s) + Vector3(0.0, y, 0.0)
			LowPoly.caixa(st, mx, Vector3(absf(eixo_z.x) * lado + 0.06, 0.09,
				absf(eixo_z.z) * lado + 0.06), UV, cor)
			var mz := base + eixo_z * (meia * s) + Vector3(0.0, y, 0.0)
			LowPoly.caixa(st, mz, Vector3(absf(eixo_x.x) * lado + 0.06, 0.09,
				absf(eixo_x.z) * lado + 0.06), UV, cor.darkened(0.10))
	## Tampo, para a pilha ter onde apoiar e para a lente alta ver madeira e não
	## um buraco.
	LowPoly.caixa(st, base + Vector3(0.0, alto, 0.0), Vector3(lado, 0.07, lado), UV,
		m.lightened(0.04))


## Balcão de atendimento: 0,55 H, tampo na cintura, com caixa e papelada.
##
## É a peça que diz o que a sala É. Uma sala com estante e barril é um depósito;
## a mesma sala com um balcão entre a porta e a estante é uma loja, porque o
## balcão é onde a troca acontece.
static func _balcao(no: Node3D, b: Dictionary) -> void:
	var madeira := LowPoly.abrir()
	var m := _madeira(b)
	LowPoly.caixa(madeira, Vector3(0.0, 0.66, 0.0), Vector3(1.02, 0.09, 0.56), UV,
		m.lightened(0.10))
	LowPoly.caixa(madeira, Vector3(0.0, 0.32, -0.04), Vector3(0.88, 0.62, 0.42), UV,
		m.darkened(0.12))
	## Régua de frente e pé recuado: o mesmo truque do armário, e pelo mesmo
	## motivo — a sombra por baixo é o que apoia a peça no chão.
	LowPoly.caixa(madeira, Vector3(0.0, 0.58, 0.24), Vector3(0.94, 0.10, 0.06), UV,
		m.lightened(0.04))
	LowPoly.caixa(madeira, Vector3(0.0, 0.04, -0.04), Vector3(0.80, 0.08, 0.38), UV,
		m.darkened(0.34))
	LowPoly.caixa(madeira, Vector3(0.30, 0.78, -0.06), Vector3(0.34, 0.18, 0.26), UV,
		m.darkened(0.30))
	_peca(no, madeira, _mat_madeira(b), "Corpo")

	var papel := LowPoly.abrir()
	var p := _pano(b)
	## Papelada e um livro largados no tampo: as manchas claras que a foto tem e
	## que dizem que aquele balcão está em uso.
	LowPoly.caixa(papel, Vector3(-0.22, 0.72, 0.04), Vector3(0.30, 0.02, 0.22), UV, p)
	LowPoly.caixa(papel, Vector3(-0.16, 0.74, -0.10), Vector3(0.24, 0.03, 0.18), UV,
		p.darkened(0.10))
	LowPoly.caixa(papel, Vector3(0.10, 0.75, 0.06), Vector3(0.20, 0.07, 0.16), UV,
		p.lightened(0.06))
	_peca(no, papel, _mat_pano(b), "Papelada")


## Tonel: o barril grande, 0,75 H — tampo na altura do ombro.
##
## O `barril` que já existia tem 0,72 de altura e some atrás de quem passa. Na
## foto do cliente o barril encostado na parede chega ao ombro, e é ele que dá a
## escala do fundo da sala. São peças diferentes, e as duas ficam.
static func _tonel(no: Node3D, b: Dictionary) -> void:
	var st := LowPoly.abrir()
	var m := Color(0.42, 0.40, 0.36)
	LowPoly.tronco(st, Vector3(0.0, 0.26, 0.0), Vector3(0.58, 0.52, 0.58),
		Vector2(1.14, 1.14), UV, m)
	LowPoly.tronco(st, Vector3(0.0, 0.76, 0.0), Vector3(0.66, 0.48, 0.66),
		Vector2(0.86, 0.86), UV, m.lightened(0.06))
	LowPoly.caixa(st, Vector3(0.0, 0.98, 0.0), Vector3(0.52, 0.05, 0.52), UV,
		m.lightened(0.16))
	_peca(no, st, RetroTexture.material(RetroTexture.casca(35, m)), "Aduelas")

	var ferro := LowPoly.abrir()
	var f := _metal(b)
	for y: float in [0.18, 0.56, 0.90]:
		LowPoly.tronco(ferro, Vector3(0.0, y, 0.0), Vector3(0.68, 0.06, 0.68),
			Vector2(1.0, 1.0), UV, f)
	_peca(no, ferro, RetroTexture.material(RetroTexture.laje(36, f)), "Arcos")


## Sacaria: três sacos de pano no chão, 0,30 H.
##
## É a peça pequena do kit, e a regra dela é não aparecer sozinha. O que ela
## conserta é o pé das outras: barril isolado numa parede lisa lê como objeto
## posto numa grade. Com dois sacos caídos ao lado, o mesmo barril lê como carga
## que alguém descarregou ali.
static func _sacaria(no: Node3D, b: Dictionary) -> void:
	var st := LowPoly.abrir()
	## A cor da peça E a cor do material dela, e isso não é detalhe.
	##
	## A primeira versão pintava o vértice de 0,32 e deixava o material no
	## `_mat_pano`, que é feito do pano CLARO de 0,55. Nas trinta e sete salas
	## refeitas o resultado apareceu de uma vez: os sacos saíram pálidos e
	## angulosos, lendo como lascas de pedra encostadas na parede — e, repetidos
	## quatro vezes por cômodo, viraram o defeito mais visível do lote.
	var c := _pano(b).darkened(0.46)
	var sacos := [
		{"p": Vector3(-0.16, 0.00, 0.06), "t": Vector3(0.44, 0.34, 0.36)},
		{"p": Vector3(0.20, 0.00, -0.08), "t": Vector3(0.38, 0.30, 0.32)},
		{"p": Vector3(0.02, 0.28, -0.02), "t": Vector3(0.34, 0.26, 0.28)},
	]
	for i: int in range(sacos.size()):
		var s: Dictionary = sacos[i]
		var p: Vector3 = s["p"]
		var t: Vector3 = s["t"]
		## Corpo mais largo embaixo e boca amarrada em cima: é o afunilamento que
		## separa saco de caixa.
		## Barriga: um tronco que ABRE e outro que fecha, como o do barril. Com um
		## tronco só o saco saía como uma cunha, e cunha encostada na parede lê
		## como pedra.
		LowPoly.tronco(st, p + Vector3(0.0, t.y * 0.32, 0.0),
			Vector3(t.x * 0.78, t.y * 0.64, t.z * 0.78), Vector2(1.22, 1.22), UV,
			c.darkened(0.05 * float(i)))
		LowPoly.tronco(st, p + Vector3(0.0, t.y * 0.82, 0.0),
			Vector3(t.x, t.y * 0.36, t.z), Vector2(0.44, 0.44), UV,
			c.lightened(0.04))
		LowPoly.caixa(st, p + Vector3(0.0, t.y + 0.03, 0.0),
			Vector3(t.x * 0.26, 0.08, t.z * 0.26), UV, c.lightened(0.14))
	_peca(no, st, RetroTexture.material(RetroTexture.laje(39, c)), "Sacos")


## --- As peças de ofício: 06/10/2026 -------------------------------------
##
## Doze peças, uma família de silhuetas. O que cada uma tem de resolver não é
## "parecer um tear" de perto: é **não ser confundida com um caixote** a quinze
## metros, que é a distância em que o jogo é visto. Por isso cada uma foi
## desenhada contra uma pergunta só — o que esta peça tem que nenhuma outra do
## kit tem?
##
##   tear      um quadro ALTO e VAZADO, com fio no meio
##   rede      pano que PENDURA e cai em curva
##   bigorna   massa pequena e pesada em cima de um cepo
##   forno     cúpula com uma BOCA preta
##   alambique pança redonda com PESCOÇO torto
##   mo        disco grande DEITADO, de pedra
##   bancada   tampo com ferramenta PENDURADA por cima
##   tina      bacia larga e RASA, com água
##   ervas     maços pendurados de cabeça para baixo numa vara
##   armas     hastes VERTICAIS em feixe
##   sino      um corpo pendurado dentro de um pórtico
##   poco      anel de pedra com arco e balde
##
## Nenhuma delas é alta (ver `ALTAS`): a regra de uma peça alta por sala já tem
## dono, e o ofício não vem competir com ela pelo alto do quadro — vem ocupar a
## altura do meio, que estava vazia.

## Tear: um quadro alto e vazado, com a teia esticada no meio.
##
## O vão é a peça. Um tear cheio seria um armário; o que o olho reconhece é a
## moldura com luz atravessando e as linhas verticais dentro dela.
static func _tear(no: Node3D, b: Dictionary) -> void:
	var madeira := LowPoly.abrir()
	var m := _madeira(b)
	for dx: float in [-0.38, 0.38]:
		LowPoly.caixa(madeira, Vector3(dx, 0.62, -0.18), Vector3(0.10, 1.24, 0.12),
			UV, m)
	for y: float in [0.18, 1.18]:
		LowPoly.caixa(madeira, Vector3(0.0, y, -0.18), Vector3(0.86, 0.11, 0.14),
			UV, m.lightened(0.08))
	## O pedal e o banquinho de quem tece: sem eles o quadro lê como portal.
	LowPoly.caixa(madeira, Vector3(0.0, 0.10, 0.16), Vector3(0.52, 0.07, 0.18),
		UV, m.darkened(0.18))
	_peca(no, madeira, _mat_madeira(b), "Quadro")

	var fio := LowPoly.abrir()
	var p := _pano(b)
	## A teia: fios finos e paralelos, e uma faixa de pano já tecido embaixo.
	for i: int in range(7):
		LowPoly.caixa(fio, Vector3(-0.30 + float(i) * 0.10, 0.70, -0.17),
			Vector3(0.025, 0.86, 0.02), UV, p.darkened(0.04 * float(i % 3)))
	LowPoly.caixa(fio, Vector3(0.0, 0.33, -0.15), Vector3(0.74, 0.26, 0.05), UV,
		p.lightened(0.06))
	_peca(no, fio, _mat_louca(), "Teia")


## Rede de pesca pendurada: pano que cai em curva, e nada mais no kit cai.
static func _rede(no: Node3D, b: Dictionary) -> void:
	var vara := LowPoly.abrir()
	var m := _madeira(b)
	LowPoly.caixa(vara, Vector3(0.0, 1.06, -0.20), Vector3(0.96, 0.09, 0.09), UV, m)
	for dx: float in [-0.42, 0.42]:
		LowPoly.caixa(vara, Vector3(dx, 0.54, -0.20), Vector3(0.09, 1.08, 0.09),
			UV, m.darkened(0.12))
	_peca(no, vara, _mat_madeira(b), "Vara")

	var malha := LowPoly.abrir()
	var c := _pano(b).darkened(0.30)
	## A CURVA sai de cinco painéis de larguras diferentes, cada um mais baixo
	## que o anterior no meio: com um painel só a rede lê como lençol pregado.
	var quedas := [0.30, 0.46, 0.56, 0.44, 0.28]
	for i: int in range(quedas.size()):
		var q: float = quedas[i]
		var x := -0.36 + float(i) * 0.18
		LowPoly.caixa(malha, Vector3(x, 1.00 - q * 0.5, -0.17),
			Vector3(0.19, q, 0.03), UV, c.darkened(0.05 * float(i % 2)))
	## Boias: as manchas claras que dizem que aquilo é rede e não cortina.
	for i2: int in range(4):
		LowPoly.caixa(malha, Vector3(-0.28 + float(i2) * 0.19, 0.64, -0.14),
			Vector3(0.09, 0.09, 0.06), UV, _pano(b).lightened(0.10))
	_peca(no, malha, _mat_pano(b), "Malha")


## Bigorna no cepo: massa pequena e pesada, baixa, com o martelo encostado.
static func _bigorna(no: Node3D, b: Dictionary) -> void:
	var cepo := LowPoly.abrir()
	var m := _madeira(b).darkened(0.20)
	## Tronco de verdade, com a casca: o cepo é uma tora cortada, não uma caixa.
	LowPoly.tronco(cepo, Vector3(0.0, 0.26, 0.0), Vector3(0.50, 0.52, 0.50),
		Vector2(0.90, 0.90), UV, m)
	_peca(no, cepo, RetroTexture.material(RetroTexture.casca(40, m)), "Cepo")

	var ferro := LowPoly.abrir()
	var f := _metal(b).lightened(0.10)
	## O corpo, o pé e o CHIFRE — é o chifre que faz a silhueta ser bigorna.
	LowPoly.caixa(ferro, Vector3(0.0, 0.62, 0.0), Vector3(0.46, 0.14, 0.22), UV, f)
	LowPoly.caixa(ferro, Vector3(0.0, 0.54, 0.0), Vector3(0.22, 0.10, 0.16), UV,
		f.darkened(0.14))
	LowPoly.tronco(ferro, Vector3(0.30, 0.63, 0.0), Vector3(0.22, 0.11, 0.18),
		Vector2(0.30, 0.45), UV, f.lightened(0.06))
	## Martelo caído sobre o cepo.
	LowPoly.caixa(ferro, Vector3(-0.14, 0.72, 0.12), Vector3(0.16, 0.09, 0.09), UV,
		f.darkened(0.10))
	_peca(no, ferro, RetroTexture.material(RetroTexture.laje(41, f)), "Ferro")


## Forno de cúpula: a BOCA preta é a peça. Pão, vidro, defumação.
static func _forno(no: Node3D, b: Dictionary) -> void:
	var pedra := LowPoly.abrir()
	var c := Color(0.34, 0.31, 0.28)
	LowPoly.caixa(pedra, Vector3(0.0, 0.20, -0.06), Vector3(0.92, 0.40, 0.76), UV, c)
	## A cúpula: dois troncos que fecham, e não uma meia-esfera.
	LowPoly.tronco(pedra, Vector3(0.0, 0.56, -0.06), Vector3(0.84, 0.32, 0.70),
		Vector2(0.78, 0.78), UV, c.lightened(0.05))
	LowPoly.tronco(pedra, Vector3(0.0, 0.80, -0.06), Vector3(0.66, 0.18, 0.55),
		Vector2(0.44, 0.44), UV, c.lightened(0.09))
	## Chaminé curta, para a silhueta não acabar numa curva lisa.
	LowPoly.caixa(pedra, Vector3(0.22, 0.98, -0.20), Vector3(0.18, 0.22, 0.18), UV,
		c.darkened(0.10))
	_peca(no, pedra, RetroTexture.material(_tex_pedra_movel(42, c)), "Cupula")

	var boca := LowPoly.abrir()
	## O buraco: quase preto, e é ele que se vê de longe.
	LowPoly.caixa(boca, Vector3(0.0, 0.40, 0.33), Vector3(0.44, 0.34, 0.06), UV,
		Color(0.07, 0.06, 0.06))
	## A brasa, única coisa quente do cômodo.
	LowPoly.caixa(boca, Vector3(0.0, 0.28, 0.31), Vector3(0.34, 0.07, 0.05), UV,
		Color(0.52, 0.26, 0.12))
	_peca(no, boca, _mat_louca(), "Boca")


## Alambique: pança redonda com PESCOÇO torto, e os frascos ao lado.
static func _alambique(no: Node3D, b: Dictionary) -> void:
	var cobre := LowPoly.abrir()
	var c := Color(0.42, 0.33, 0.24)
	LowPoly.caixa(cobre, Vector3(0.0, 0.14, 0.0), Vector3(0.52, 0.28, 0.46), UV,
		c.darkened(0.30))
	LowPoly.tronco(cobre, Vector3(0.0, 0.42, 0.0), Vector3(0.46, 0.30, 0.42),
		Vector2(1.26, 1.26), UV, c)
	LowPoly.tronco(cobre, Vector3(0.0, 0.70, 0.0), Vector3(0.58, 0.26, 0.52),
		Vector2(0.42, 0.42), UV, c.lightened(0.06))
	## O pescoço: três caixas em degrau fazem a curva com meia dúzia de faces.
	LowPoly.caixa(cobre, Vector3(0.10, 0.88, 0.0), Vector3(0.14, 0.18, 0.14), UV,
		c.lightened(0.10))
	LowPoly.caixa(cobre, Vector3(0.24, 0.84, 0.0), Vector3(0.22, 0.12, 0.12), UV,
		c.lightened(0.08))
	LowPoly.caixa(cobre, Vector3(0.36, 0.72, 0.0), Vector3(0.11, 0.22, 0.11), UV,
		c.lightened(0.04))
	_peca(no, cobre, RetroTexture.material(RetroTexture.laje(43, c)), "Panca")

	var vidro := LowPoly.abrir()
	var p := _pano(b).lightened(0.14)
	for i: int in range(4):
		var alto := 0.14 + 0.06 * float(i % 3)
		LowPoly.caixa(vidro, Vector3(-0.34 + float(i) * 0.13, 0.28 + alto * 0.5, 0.28),
			Vector3(0.10, alto, 0.10), UV, p.darkened(0.05 * float(i % 2)))
	_peca(no, vidro, _mat_louca(), "Frascos")


## Mó: um disco grande DEITADO. Nada mais no kit é redondo e horizontal.
static func _mo(no: Node3D, b: Dictionary) -> void:
	var pedra := LowPoly.abrir()
	var c := Color(0.37, 0.36, 0.33)
	LowPoly.caixa(pedra, Vector3(0.0, 0.12, 0.0), Vector3(0.62, 0.24, 0.62), UV,
		c.darkened(0.26))
	## O disco: largo e baixo, com a borda chanfrada pelos dois troncos.
	LowPoly.tronco(pedra, Vector3(0.0, 0.30, 0.0), Vector3(0.88, 0.10, 0.88),
		Vector2(1.08, 1.08), UV, c)
	LowPoly.tronco(pedra, Vector3(0.0, 0.42, 0.0), Vector3(0.95, 0.14, 0.95),
		Vector2(0.90, 0.90), UV, c.lightened(0.07))
	## O olho do meio e a cavilha: é o que diz que a pedra GIRA.
	LowPoly.caixa(pedra, Vector3(0.0, 0.50, 0.0), Vector3(0.16, 0.06, 0.16), UV,
		c.darkened(0.55))
	_peca(no, pedra, RetroTexture.material(_tex_pedra_movel(44, c)), "Pedra")

	var pau := LowPoly.abrir()
	var m := _madeira(b)
	LowPoly.caixa(pau, Vector3(0.0, 0.66, 0.0), Vector3(0.09, 0.34, 0.09), UV, m)
	LowPoly.caixa(pau, Vector3(0.16, 0.80, 0.0), Vector3(0.40, 0.08, 0.08), UV,
		m.lightened(0.08))
	_peca(no, pau, _mat_madeira(b), "Cabo")

	## A FARINHA, e ela nao e enfeite: e o ACENTO CLARO.
	##
	## Medido no piloto de 06/10. A mo centrada na sala, pedra cinzenta sobre
	## chao de pedra, lia como uma laje com um toco. O alambique, na MESMA
	## posicao e na mesma sala, lia na hora, e a diferenca entre os dois eram os
	## frascos de louca: a unica coisa clara do comodo, onde o olho vai antes de
	## identificar a peca. Pedra sobre pedra nao le, por mais certa que esteja a
	## silhueta.
	var farinha := LowPoly.abrir()
	var cf := Color(0.86, 0.83, 0.74)
	## O monte sobre a pedra, onde o grao sai moido.
	LowPoly.tronco(farinha, Vector3(0.0, 0.54, 0.0), Vector3(0.44, 0.10, 0.44),
		Vector2(0.42, 0.42), UV, cf)
	## E dois sacos no pe, EM PE e com volume: farinha derramada seria pano rente
	## ao piso, que e a familia que ja comeu o tapete e a sombra de contato.
	for dx: float in [-0.30, 0.26]:
		LowPoly.caixa(farinha, Vector3(dx, 0.15, 0.34), Vector3(0.24, 0.30, 0.22),
			UV, cf.darkened(0.08))
	_peca(no, farinha, _mat_louca(), "Farinha")


## Bancada de trabalho: tampo largo com ferramenta PENDURADA por cima.
##
## O que separa a bancada da mesa é o que está no ar: um painel de parede com
## ferramentas. Sem ele são duas tábuas e quatro pernas.
static func _bancada(no: Node3D, b: Dictionary) -> void:
	var madeira := LowPoly.abrir()
	var m := _madeira(b)
	LowPoly.caixa(madeira, Vector3(0.0, 0.58, 0.02), Vector3(0.98, 0.10, 0.52), UV,
		m.lightened(0.06))
	for dx: float in [-0.40, 0.40]:
		LowPoly.caixa(madeira, Vector3(dx, 0.28, 0.02), Vector3(0.10, 0.56, 0.44),
			UV, m.darkened(0.16))
	LowPoly.caixa(madeira, Vector3(0.0, 0.22, 0.02), Vector3(0.80, 0.08, 0.30), UV,
		m.darkened(0.26))
	## O painel, encostado na parede da célula.
	LowPoly.caixa(madeira, Vector3(0.0, 0.98, -0.28), Vector3(0.94, 0.70, 0.06), UV,
		m.darkened(0.40))
	_peca(no, madeira, _mat_madeira(b), "Bancada")

	var ferro := LowPoly.abrir()
	var f := _metal(b).lightened(0.14)
	## Seis ferramentas de comprimentos diferentes: a serrilha de baixo é o que
	## se lê, e não a forma de cada uma.
	var alturas := [0.34, 0.22, 0.40, 0.26, 0.36, 0.20]
	for i: int in range(alturas.size()):
		var a: float = alturas[i]
		LowPoly.caixa(ferro, Vector3(-0.36 + float(i) * 0.145, 1.20 - a * 0.5, -0.23),
			Vector3(0.07, a, 0.05), UV, f.darkened(0.06 * float(i % 3)))
	## Torno na quina do tampo.
	LowPoly.caixa(ferro, Vector3(0.34, 0.70, 0.14), Vector3(0.18, 0.14, 0.14), UV,
		f.darkened(0.20))
	_peca(no, ferro, RetroTexture.material(RetroTexture.laje(45, f)), "Ferramenta")


## Tina: bacia larga e RASA com água. Banho, tinta, salga.
static func _tina(no: Node3D, b: Dictionary) -> void:
	var madeira := LowPoly.abrir()
	var m := _madeira(b).darkened(0.10)
	## Aduelas abrindo para cima, baixas: tina é mais larga que alta, e é isso
	## que a separa do tonel.
	LowPoly.tronco(madeira, Vector3(0.0, 0.20, 0.0), Vector3(0.74, 0.40, 0.74),
		Vector2(1.18, 1.18), UV, m)
	_peca(no, madeira, RetroTexture.material(RetroTexture.casca(46, m)), "Aduelas")

	var ferro := LowPoly.abrir()
	var f := _metal(b)
	for y: float in [0.10, 0.34]:
		LowPoly.tronco(ferro, Vector3(0.0, y, 0.0), Vector3(0.80, 0.05, 0.80),
			Vector2(1.0, 1.0), UV, f)
	_peca(no, ferro, RetroTexture.material(RetroTexture.laje(47, f)), "Arcos")

	var agua := LowPoly.abrir()
	## Escura, como a água do canal da referência: clara, vira neon.
	LowPoly.caixa(agua, Vector3(0.0, 0.37, 0.0), Vector3(0.78, 0.03, 0.78), UV,
		Color(0.12, 0.20, 0.22))
	_peca(no, agua, RetroTexture.material(RetroTexture.laje(48,
		Color(0.12, 0.20, 0.22))), "Agua")


## Ervas penduradas de cabeça para baixo numa vara. Estufa, muda, defumadouro.
static func _ervas(no: Node3D, b: Dictionary) -> void:
	var vara := LowPoly.abrir()
	var m := _madeira(b)
	LowPoly.caixa(vara, Vector3(0.0, 1.14, -0.10), Vector3(0.98, 0.08, 0.08), UV, m)
	for dx: float in [-0.44, 0.44]:
		LowPoly.caixa(vara, Vector3(dx, 0.58, -0.10), Vector3(0.08, 1.16, 0.08),
			UV, m.darkened(0.14))
	_peca(no, vara, _mat_madeira(b), "Vara")

	var mato := LowPoly.abrir()
	var v := Color(0.30, 0.33, 0.20)
	## Maços de comprimentos diferentes, afunilando para BAIXO: é o afunilamento
	## invertido que diz "pendurado para secar".
	var quedas := [0.42, 0.30, 0.50, 0.36, 0.26]
	for i: int in range(quedas.size()):
		var q: float = quedas[i]
		var x := -0.36 + float(i) * 0.18
		LowPoly.tronco(mato, Vector3(x, 1.08 - q * 0.5, -0.09),
			Vector3(0.17, q, 0.15), Vector2(0.34, 0.34), UV,
			v.lightened(0.05 * float(i % 3)))
	_peca(no, mato, RetroTexture.material(RetroTexture.folhagem(49, v)), "Macos")


## Armeiro: hastes VERTICAIS em feixe. Corpo da guarda, fortaleza, solar.
static func _armas(no: Node3D, b: Dictionary) -> void:
	var madeira := LowPoly.abrir()
	var m := _madeira(b)
	LowPoly.caixa(madeira, Vector3(0.0, 0.08, -0.14), Vector3(0.94, 0.16, 0.34),
		UV, m.darkened(0.20))
	LowPoly.caixa(madeira, Vector3(0.0, 0.92, -0.22), Vector3(0.94, 0.10, 0.12),
		UV, m)
	for dx: float in [-0.44, 0.44]:
		LowPoly.caixa(madeira, Vector3(dx, 0.50, -0.22), Vector3(0.09, 0.94, 0.10),
			UV, m.darkened(0.10))
	_peca(no, madeira, _mat_madeira(b), "Suporte")

	var aco := LowPoly.abrir()
	var f := _metal(b).lightened(0.16)
	## Cinco hastes, uma delas mais curta: fileira perfeita lê como cerca.
	var alturas := [1.18, 1.26, 1.10, 1.26, 0.92]
	for i: int in range(alturas.size()):
		var a: float = alturas[i]
		var x := -0.34 + float(i) * 0.17
		LowPoly.caixa(aco, Vector3(x, a * 0.5, -0.16), Vector3(0.045, a, 0.045),
			UV, f.darkened(0.05 * float(i % 3)))
		## A ponta, mais larga que a haste.
		LowPoly.caixa(aco, Vector3(x, a - 0.06, -0.16), Vector3(0.10, 0.18, 0.05),
			UV, f.lightened(0.08))
	_peca(no, aco, RetroTexture.material(RetroTexture.laje(50, f)), "Hastes")


## Sino num pórtico: um corpo pendurado DENTRO de uma moldura.
static func _sino(no: Node3D, b: Dictionary) -> void:
	var madeira := LowPoly.abrir()
	var m := _madeira(b)
	for dx: float in [-0.36, 0.36]:
		LowPoly.caixa(madeira, Vector3(dx, 0.58, 0.0), Vector3(0.12, 1.16, 0.14),
			UV, m)
	LowPoly.caixa(madeira, Vector3(0.0, 1.20, 0.0), Vector3(0.92, 0.12, 0.18), UV,
		m.lightened(0.10))
	_peca(no, madeira, _mat_madeira(b), "Portico")

	var bronze := LowPoly.abrir()
	var c := Color(0.44, 0.36, 0.22)
	## Dois troncos ABRINDO para baixo: é o perfil de sino, e ele não se repete
	## em nenhuma outra peça do kit.
	LowPoly.tronco(bronze, Vector3(0.0, 0.94, 0.0), Vector3(0.22, 0.18, 0.22),
		Vector2(1.60, 1.60), UV, c)
	LowPoly.tronco(bronze, Vector3(0.0, 0.70, 0.0), Vector3(0.36, 0.30, 0.36),
		Vector2(1.22, 1.22), UV, c.lightened(0.06))
	LowPoly.caixa(bronze, Vector3(0.0, 0.52, 0.0), Vector3(0.10, 0.12, 0.10), UV,
		c.darkened(0.30))
	_peca(no, bronze, RetroTexture.material(RetroTexture.laje(51, c)), "Sino")


## Poço: anel de pedra, arco e balde.
static func _poco(no: Node3D, b: Dictionary) -> void:
	var pedra := LowPoly.abrir()
	var c := Color(0.36, 0.35, 0.32)
	LowPoly.tronco(pedra, Vector3(0.0, 0.22, 0.0), Vector3(0.78, 0.44, 0.78),
		Vector2(0.94, 0.94), UV, c)
	## A boca escura: sem ela o anel lê como pedestal.
	LowPoly.caixa(pedra, Vector3(0.0, 0.43, 0.0), Vector3(0.50, 0.03, 0.50), UV,
		Color(0.06, 0.06, 0.07))
	_peca(no, pedra, RetroTexture.material(_tex_pedra_movel(52, c)), "Anel")

	var madeira := LowPoly.abrir()
	var m := _madeira(b)
	for dx: float in [-0.30, 0.30]:
		LowPoly.caixa(madeira, Vector3(dx, 0.76, 0.0), Vector3(0.09, 0.66, 0.09),
			UV, m)
	LowPoly.caixa(madeira, Vector3(0.0, 1.10, 0.0), Vector3(0.70, 0.10, 0.12), UV,
		m.lightened(0.08))
	## O balde, pendurado curto, fora do eixo.
	LowPoly.caixa(madeira, Vector3(-0.08, 0.98, 0.0), Vector3(0.03, 0.14, 0.03),
		UV, m.darkened(0.30))
	LowPoly.tronco(madeira, Vector3(-0.08, 0.84, 0.0), Vector3(0.22, 0.20, 0.22),
		Vector2(1.14, 1.14), UV, m.darkened(0.14))
	_peca(no, madeira, _mat_madeira(b), "Arco")


## A pedra de um MÓVEL, e não a do cenário.
##
## `_tex_pedra` mora no `TerrainBuilder` e é privada dele; aqui a pedra precisa
## ser mais fina — um forno e uma mó têm o grão menor que um paredão, e usar a
## textura de parede fazia a cúpula sair com pedregulho de meio metro.
static func _tex_pedra_movel(semente: int, base: Color) -> ImageTexture:
	return RetroTexture.rocha(semente, base, 0.30)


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


## Avisos pregados na parede: cinco papéis e uma placa de madeira escrita.
##
## É a peça mais barata do kit e a que mais muda a conta. A foto de referência
## tem 4,1 % do quadro acima de 0,6 de luz, e nós tínhamos 0,9 %: faltava a
## família CLARA, e na foto ela é feita de três coisas — a louça, a luz da
## janela e o papel. Louça e janela nós já tínhamos; o papel não existia.
##
## Eles são tortos e desalinhados de propósito. Papel pregado reto, em fileira,
## lê como painel de sinalização; a foto tem folha por cima de folha, cada uma
## num ângulo, e é o desalinho que diz que alguém prega aquilo ali há anos.
static func _avisos(no: Node3D, b: Dictionary) -> void:
	var papel := LowPoly.abrir()
	var p := _pano(b).lightened(0.16)
	var folhas := [
		{"p": Vector3(-0.30, 1.72, 0.05), "t": Vector3(0.30, 0.38, 0.02), "g": 0.06},
		{"p": Vector3(0.02, 1.80, 0.05), "t": Vector3(0.26, 0.32, 0.02), "g": -0.09},
		{"p": Vector3(0.30, 1.66, 0.05), "t": Vector3(0.24, 0.30, 0.02), "g": 0.12},
		{"p": Vector3(-0.16, 1.36, 0.05), "t": Vector3(0.22, 0.26, 0.02), "g": -0.05},
		{"p": Vector3(0.22, 1.30, 0.05), "t": Vector3(0.28, 0.22, 0.02), "g": 0.08},
	]
	for i: int in range(folhas.size()):
		var f: Dictionary = folhas[i]
		var t: Vector3 = f["t"]
		var g := float(f["g"])
		## O "torto" sai da largura: uma caixa alinhada aos eixos não gira, mas
		## uma caixa mais larga em cima que embaixo dá a mesma leitura por um
		## décimo do custo. A essa distância o que se vê é a mancha clara.
		LowPoly.caixa(papel, f["p"], t, UV, p.darkened(0.04 * float(i)))
		LowPoly.caixa(papel, Vector3(f["p"]) + Vector3(g * 0.2, t.y * 0.5, 0.005),
			Vector3(t.x * 0.9, 0.03, t.z), UV, p.lightened(0.10))
	_peca(no, papel, _mat_louca(), "Papeis")

	var placa := LowPoly.abrir()
	var m := _madeira(b).lightened(0.10)
	LowPoly.caixa(placa, Vector3(0.0, 2.10, 0.05), Vector3(0.58, 0.26, 0.04), UV, m)
	LowPoly.caixa(placa, Vector3(0.0, 2.10, 0.08), Vector3(0.48, 0.16, 0.02), UV,
		m.darkened(0.42))
	_peca(no, placa, _mat_madeira(b), "Placa")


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
