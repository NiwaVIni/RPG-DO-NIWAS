class_name Fachadas
extends RefCounted

## Os prédios de um povoado: fachada de dois pavimentos, cantaria, janela com
## veneziana, telha de canudo, toldo, porta e placa em braço de ferro.
##
## ## Por que isto substituiu a casa de `MultiMesh`
##
## A casa antiga era uma caixa com telhado de duas águas, repetida por todas as
## células bloqueadas. Ela resolvia o problema certo — dizer "por aqui não se
## passa" num relance — e falhava no outro: um povoado não é feito de doze
## caixas iguais. O cliente olhou a praça e disse que estava longe do que pediu,
## e estava.
##
## O impedimento era técnico e vale registrar, porque ele volta: um `MultiMesh`
## aceita UM material. Uma casa de verdade tem cinco matérias à vista — pedra,
## telha, madeira de veneziana, ferro do braço, pano do toldo — e nenhuma delas
## é dispensável, porque é justamente o contraste entre elas que faz a fachada
## ler como fachada. Com um material só, o melhor resultado possível era um
## bloco de uma cor com relevo.
##
## A saída é a mesma que os móveis de dentro de casa usaram: cada prédio é um nó
## próprio, com uma malha por matéria. Uma vila tem oito a doze células
## bloqueadas — o custo é irrelevante e a leitura muda por completo.
##
## ## O que foi medido no vídeo
##
## Cores, medianas quadro a quadro: parede de pedra 0,53 / 0,53 / 0,49, telha
## 0,34 / 0,24 / 0,21, e a rua em 0,24 — ou seja, **o prédio é mais claro que o
## chão**, que era o contrário do que este projeto tinha.
##
## Forma: dois pavimentos, com o de cima marcado por uma faixa de cantaria; três
## a quatro janelas por fachada, cada uma com moldura de pedra clara, vidro
## escuro e DUAS venezianas de madeira pintada; beiral que passa da parede;
## telha grossa e arredondada; e, nas lojas, um toldo sobre a porta e uma placa
## presa num braço de ferro projetado sobre a rua.
##
## A veneziana é a peça que mais rende. Na referência ela é azul-esverdeada
## contra pedra bege — o único acento frio de uma paleta quente inteira — e é o
## que impede a parede de ler como um paredão liso.
##
## ## O que NÃO se copia
##
## Da referência saem proporção, arranjo e valor. Nenhuma forma ou textura é
## copiada: tudo aqui é desenhado em código com o mesmo `LowPoly` do resto.

const UV := Rect2(0.02, 0.02, 0.96, 0.96)

## Os tipos de prédio. `sobrado` e `loja` são variações do `casa`, e a escolha
## entre eles sai da célula — ver `tipo_de`.
const TIPOS := ["casa", "sobrado", "loja"]

## A cor da veneziana: o único acento frio da rua.
const VENEZIANA := Color(0.30, 0.44, 0.44)
## O pano do toldo. Vermelho queimado, que é a cor que uma loja usa para ser
## vista de longe — e é a mesma família da telha, para a rua não virar arlequim.
const TOLDO := Color(0.42, 0.22, 0.18)


## Qual prédio nasce nesta célula.
##
## Sai da posição e não de sorteio, pelo mesmo motivo que tudo o mais no cenário
## deste projeto: o mesmo mapa tem de sair igual em duas capturas seguidas,
## senão comparar antes e depois deixa de ser possível.
##
## A proporção é deliberada: metade casa, um terço sobrado, o resto loja. Rua só
## de loja é feira; rua sem nenhuma é dormitório.
static func tipo_de(c: Vector2i) -> String:
	var k := absi((c.x * 73856093) ^ (c.y * 19349663))
	match k % 6:
		0, 1, 2:
			return "casa"
		3, 4:
			return "sobrado"
		_:
			return "loja"


## Um prédio pronto, de pé sobre y = 0, ocupando a célula e subindo para fora
## dela. A largura fica dentro do tile; a ALTURA não, e é assim mesmo — prédio
## que cabe na própria célula é casinha.
static func montar(tipo: String, b: Dictionary) -> Node3D:
	var no := Node3D.new()
	no.name = "Predio_" + tipo
	var andares := 2 if tipo == "casa" else 3
	_corpo(no, b, andares)
	_telhado(no, b, andares)
	_janelas(no, b, andares)
	_porta(no, b, tipo == "loja")
	if tipo == "loja":
		_placa(no, b)
	return no


## --- As matérias, tiradas da paleta do bioma ---------------------------

static func _pedra(b: Dictionary) -> Color:
	return Color(b["parede"])


static func _cantaria(b: Dictionary) -> Color:
	## A pedra aparelhada das quinas e da faixa entre pavimentos: mais clara que
	## o pano da parede. É ela que desenha a estrutura do prédio de longe, quando
	## janela e porta já não se leem.
	return Color(b["coluna"]).lightened(0.06)


static func _telha(b: Dictionary) -> Color:
	return Color(b.get("telhado", b["parede"]))


static func _madeira(b: Dictionary) -> Color:
	return Color(b["parede"]).darkened(0.55)


static func _peca(no: Node3D, st: SurfaceTool, mat: Material, nome: String) -> void:
	var m := MeshInstance3D.new()
	m.mesh = LowPoly.fechar(st)
	m.material_override = mat
	m.name = nome
	no.add_child(m)


## Altura de um pavimento. Dois pavimentos dão 1,84 contra 1,38 de altura de
## pessoa: o prédio fica uma vez e meia mais alto que quem anda na frente dele,
## que é a proporção medida na referência para as casas baixas da rua.
const PE_DIREITO := 0.92
const LARGURA := 0.94
const FUNDO := 0.88


## --- As peças ----------------------------------------------------------

## O corpo: o pano de parede, as quinas de cantaria e a faixa entre pavimentos.
##
## As quinas são duas caixas finas nos cantos da frente, e não um detalhe de
## textura. Textura de quina desaparece assim que o prédio é visto de lado; a
## caixa continua lá, e é ela que dá a espessura da parede quando a câmera gira.
static func _corpo(no: Node3D, b: Dictionary, andares: int) -> void:
	var pedra := LowPoly.abrir()
	var alto := PE_DIREITO * float(andares)
	LowPoly.caixa(pedra, Vector3(0.0, alto * 0.5, 0.0),
		Vector3(LARGURA, alto, FUNDO), UV, _pedra(b))
	_peca(no, pedra, RetroTexture.material(
		RetroTexture.parede(45, _pedra(b))), "Parede")

	var canto := LowPoly.abrir()
	var c := _cantaria(b)
	## Quinas, nos quatro cantos: a fachada pode ser vista de duas quinas ao
	## mesmo tempo quando a casa fica na esquina do mapa.
	for dx: float in [-1.0, 1.0]:
		for dz: float in [-1.0, 1.0]:
			LowPoly.caixa(canto,
				Vector3(dx * LARGURA * 0.47, alto * 0.5, dz * FUNDO * 0.47),
				Vector3(0.12, alto, 0.12), UV, c)
	## Faixa entre pavimentos: a linha horizontal que separa térreo de primeiro
	## andar. É o detalhe mais barato do prédio e o que mais diz "dois andares".
	for i: int in range(1, andares):
		LowPoly.caixa(canto, Vector3(0.0, PE_DIREITO * float(i), 0.0),
			Vector3(LARGURA + 0.04, 0.08, FUNDO + 0.04), UV, c.darkened(0.06))
	## Embasamento: a pedra mais alta do térreo, onde a parede encontra a rua.
	LowPoly.caixa(canto, Vector3(0.0, 0.07, 0.0),
		Vector3(LARGURA + 0.05, 0.14, FUNDO + 0.05), UV, c.darkened(0.16))
	_peca(no, canto, RetroTexture.material(
		RetroTexture.laje(46, c)), "Cantaria")


## O telhado: quatro águas com beiral, em telha grossa.
##
## Quatro águas e não duas. Duas águas é a casa de campo, e a referência usa
## isso nas cabanas; na rua os prédios têm telhado que cai para os quatro lados,
## com a cumeeira curta. A diferença aparece justamente de cima, que é de onde
## este jogo olha.
##
## O beiral passa 0,12 da parede em cada lado. Telhado rente ao prumo lê como
## tampa de caixa; é a sombra do beiral que diz que aquilo cobre alguma coisa.
static func _telhado(no: Node3D, b: Dictionary, andares: int) -> void:
	var st := LowPoly.abrir()
	var t := _telha(b)
	var base := PE_DIREITO * float(andares)
	## Primeiro a lâmina do beiral, plana e fina, que é o que projeta a sombra.
	LowPoly.caixa(st, Vector3(0.0, base + 0.05, 0.0),
		Vector3(LARGURA + 0.24, 0.10, FUNDO + 0.24), UV, t.darkened(0.12))
	## E depois o volume, fechando para uma cumeeira curta.
	LowPoly.tronco(st, Vector3(0.0, base + 0.30, 0.0),
		Vector3(LARGURA + 0.18, 0.42, FUNDO + 0.18),
		Vector2(0.34, 0.16), UV, t)
	_peca(no, st, RetroTexture.material(
		RetroTexture.telha(47, t)), "Telhado")


## As janelas: vão escuro, moldura de pedra, peitoril e duas venezianas.
##
## Uma por pavimento na frente, mais uma na lateral do andar de cima. A lateral
## importa mais do que parece: sem ela o prédio vira um cenário de teatro, com
## uma face trabalhada e três lisas — e a câmera deste jogo gira.
static func _janelas(no: Node3D, b: Dictionary, andares: int) -> void:
	var vao := LowPoly.abrir()
	var moldura := LowPoly.abrir()
	var folha := LowPoly.abrir()
	var c := _cantaria(b)

	for i: int in range(andares):
		var y := PE_DIREITO * float(i) + PE_DIREITO * 0.62
		## O térreo da casa tem porta no meio, então a janela dele fica de lado.
		var xs: Array = [0.0] if i > 0 else [-0.28, 0.28]
		for x: float in xs:
			_uma_janela(vao, moldura, folha, Vector3(x, y, FUNDO * 0.5), 0.0, c)
		## E uma na lateral, a partir do primeiro andar.
		if i > 0:
			_uma_janela(vao, moldura, folha,
				Vector3(LARGURA * 0.5, y, 0.0), -PI * 0.5, c)

	_peca(no, vao, RetroTexture.material(
		RetroTexture.laje(48, Color(0.10, 0.10, 0.12))), "Vidros")
	_peca(no, moldura, RetroTexture.material(RetroTexture.laje(49, c)), "Molduras")
	_peca(no, folha, RetroTexture.material(
		RetroTexture.tabua(50, VENEZIANA)), "Venezianas")


## Uma janela, montada em três malhas ao mesmo tempo. `giro` de zero olha para
## +Z; meia volta negativa vira para +X.
static func _uma_janela(vao: SurfaceTool, moldura: SurfaceTool, folha: SurfaceTool,
		pos: Vector3, giro: float, c: Color) -> void:
	var frente := Vector3(sin(giro + PI), 0.0, cos(giro + PI)) * -1.0
	var lado := Vector3(cos(giro), 0.0, -sin(giro))

	## O vidro fica RECUADO na parede, e não rente.
	##
	## Dois centímetros para dentro, e eles fazem o trabalho todo: janela rente
	## ao prumo é um retângulo pintado, e janela recuada tem sombra em cima e de
	## um lado. É a sombra que diz que a parede tem espessura.
	_placa_de(vao, pos - frente * 0.02, lado, 0.24, 0.30, Color(0.10, 0.10, 0.12))
	## Moldura: verga em cima, peitoril embaixo — o peitoril mais largo e
	## saliente, porque é ele que aparece de cima.
	_placa_de(moldura, pos + frente * 0.015 + Vector3(0.0, 0.19, 0.0),
		lado, 0.34, 0.07, c)
	_placa_de(moldura, pos + frente * 0.035 - Vector3(0.0, 0.19, 0.0),
		lado, 0.38, 0.07, c.lightened(0.05))
	## As duas venezianas, abertas contra a parede.
	for s: float in [-1.0, 1.0]:
		_placa_de(folha, pos + frente * 0.03 + lado * (s * 0.19),
			lado, 0.14, 0.32, VENEZIANA.darkened(0.05 if s < 0.0 else 0.0))


## Uma caixa fina orientada por um vetor lateral. Serve para pendurar peças em
## qualquer das quatro faces sem escrever quatro versões de cada uma.
static func _placa_de(st: SurfaceTool, centro: Vector3, lado: Vector3,
		larg: float, alto: float, cor: Color) -> void:
	var esp := 0.05
	var tam := Vector3(
		absf(lado.x) * larg + absf(lado.z) * esp, alto,
		absf(lado.z) * larg + absf(lado.x) * esp)
	LowPoly.caixa(st, centro, tam, UV, cor)


## A porta, e o toldo de quem vende alguma coisa.
static func _porta(no: Node3D, b: Dictionary, com_toldo: bool) -> void:
	var st := LowPoly.abrir()
	var frente := FUNDO * 0.5
	## Vão escuro, recuado — mesma razão do vidro.
	LowPoly.caixa(st, Vector3(0.0, 0.30, frente - 0.03),
		Vector3(0.30, 0.56, 0.06), UV, _madeira(b))
	## Umbral de pedra em volta, que é o que separa "porta" de "mancha escura".
	LowPoly.caixa(st, Vector3(0.0, 0.60, frente + 0.01),
		Vector3(0.42, 0.08, 0.08), UV, _cantaria(b))
	for s: float in [-1.0, 1.0]:
		LowPoly.caixa(st, Vector3(s * 0.19, 0.30, frente + 0.01),
			Vector3(0.06, 0.60, 0.08), UV, _cantaria(b))
	_peca(no, st, RetroTexture.material(
		RetroTexture.tabua(51, _madeira(b))), "Porta")

	if not com_toldo:
		return
	var pano := LowPoly.abrir()
	## Toldo inclinado sobre a calçada. `tronco` com o topo estreito dá a queda
	## sem uma malha nova.
	LowPoly.tronco(pano, Vector3(0.0, 0.70, frente + 0.14),
		Vector3(0.62, 0.10, 0.30), Vector2(1.0, 0.30), UV, TOLDO)
	LowPoly.caixa(pano, Vector3(0.0, 0.64, frente + 0.28),
		Vector3(0.62, 0.09, 0.05), UV, TOLDO.lightened(0.10))
	_peca(no, pano, RetroTexture.material(
		RetroTexture.laje(52, TOLDO)), "Toldo")


## A placa da loja, pendurada num braço de ferro projetado sobre a rua.
##
## É a peça que mais aparece na referência e a que nenhum bloco de `MultiMesh`
## conseguiria: ela sai da parede para o espaço vazio da rua, em ferro escuro
## contra pedra clara, e é o que faz a fileira de prédios ter frente e verso.
static func _placa(no: Node3D, b: Dictionary) -> void:
	var ferro := LowPoly.abrir()
	var f := Color(0.16, 0.15, 0.14)
	var frente := FUNDO * 0.5
	## Braço: sai da parede na altura do primeiro andar e dobra para baixo.
	LowPoly.caixa(ferro, Vector3(0.30, 1.16, frente + 0.16),
		Vector3(0.05, 0.05, 0.36), UV, f)
	LowPoly.caixa(ferro, Vector3(0.30, 1.10, frente + 0.32),
		Vector3(0.04, 0.16, 0.04), UV, f)
	## Mão-francesa: a diagonal que segura o braço. Sem ela o braço lê como um
	## cano saindo da parede.
	LowPoly.caixa(ferro, Vector3(0.30, 1.06, frente + 0.08),
		Vector3(0.04, 0.22, 0.20), UV, f.lightened(0.06))
	_peca(no, ferro, RetroTexture.material(RetroTexture.laje(53, f)), "Braco")

	var tabua := LowPoly.abrir()
	var t := _cantaria(b).darkened(0.10)
	LowPoly.caixa(tabua, Vector3(0.30, 0.92, frente + 0.32),
		Vector3(0.30, 0.22, 0.04), UV, t)
	## O desenho da placa: duas barras claras. Não é uma tabuleta escrita e não
	## tenta ser — a essa distância o que se lê é uma mancha clara emoldurada,
	## e uma letra desenhada em quatro pixels vira sujeira.
	for dy: float in [-0.04, 0.04]:
		LowPoly.caixa(tabua, Vector3(0.30, 0.92 + dy, frente + 0.35),
			Vector3(0.18, 0.03, 0.02), UV, t.lightened(0.30))
	_peca(no, tabua, RetroTexture.material(
		RetroTexture.tabua(54, t)), "Placa")
