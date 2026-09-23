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
## As venezianas de uma rua, uma por predio (ver `montar`). A foto de rua do
## cliente tem as duas coisas lado a lado — madeira escura num predio, azul
## acinzentado no vizinho —, e e essa alternancia que faz uma fileira de
## fachadas iguais ler como predios de gente diferente.
const VENEZIANAS := [Color(0.46, 0.58, 0.64), Color(0.40, 0.28, 0.20), VENEZIANA]
## O cano de agua da fachada: a linha vertical que a foto mostra entre um
## predio e o outro, e que separa fachadas coladas sem precisar de beco.
const CANO := Color(0.42, 0.42, 0.40)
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
static func montar(tipo: String, b: Dictionary, semente := 0) -> Node3D:
	var no := Node3D.new()
	no.name = "Predio_" + tipo
	var andares := 2 if tipo == "casa" else 3
	_corpo(no, b, andares)
	_telhado(no, b, andares)
	_janelas(no, b, andares, VENEZIANAS[absi(semente) % VENEZIANAS.size()])
	_cano(no, andares, semente)
	_porta(no, b, tipo == "loja")
	if tipo == "loja":
		_placa(no, b)
	return no


## --- As matérias, tiradas da paleta do bioma ---------------------------

## --- A fachada de FILEIRA (18/09/2026) ----------------------------------
##
## O predio de uma celula que tem predio dos DOIS lados (ou de um lado, na
## ponta). E o desenho da foto de rua do cliente: uma parede continua de pedra,
## alta, sem telhado a vista — a camera olha a fachada de frente e o beiral sai
## pelo alto do quadro —, com o terreo cheio de coisa (vitrine, porta com placa,
## cartaz) e os andares de cima so com janela e veneziana.
##
## A primeira versao das ruas usava a casa isolada (`montar`) tambem em fileira,
## e a rua saiu como uma prateleira de casinhas: cada uma com o seu telhado, a
## sua quina de cantaria e o seu vao entre vizinhos.
##
## `grupo` junta celulas vizinhas no mesmo PREDIO (tres por predio): o mesmo tom
## de pedra e a mesma veneziana. `borda` diz se esta celula comeca um predio
## novo, e ali desce o cano — e ele que separa um predio do outro na foto.

const ANDARES_FILEIRA := 4
const TERREOS := ["vitrine", "porta", "cartaz"]


static func montar_fileira(b: Dictionary, semente: int, grupo: int,
		borda: bool) -> Node3D:
	var no := Node3D.new()
	no.name = "Fileira"
	## Marca, e nao so nome: irmaos de mesmo nome sao renomeados pelo Godot ao
	## entrar na arvore, e quem conta fachada pelo nome acha uma so.
	no.set_meta("fileira", true)
	var tom := (float(posmod(grupo, 3)) - 1.0) * 0.07
	var pedra := _pedra(b).lightened(tom) if tom > 0.0 else _pedra(b).darkened(-tom)
	var veneziana: Color = VENEZIANAS[posmod(grupo, VENEZIANAS.size())]
	var alto := PE_DIREITO * float(ANDARES_FILEIRA)

	## Um bloco por andar, e nao um so da altura toda: o UV da caixa cobre a face
	## inteira, e numa face de quatro andares a pedra esticava quatro vezes na
	## vertical. Andar a andar, o bloco fica quadrado.
	var corpo := LowPoly.abrir()
	for i: int in range(ANDARES_FILEIRA):
		LowPoly.caixa(corpo, Vector3(0.0, PE_DIREITO * (float(i) + 0.5), 0.0),
			Vector3(1.0, PE_DIREITO, FUNDO), UV, pedra)
	_peca(no, corpo, RetroTexture.material(RetroTexture.cantaria(90, pedra)), "Pedra")

	var friso := LowPoly.abrir()
	var c := _cantaria(b)
	LowPoly.caixa(friso, Vector3(0.0, 0.07, 0.02), Vector3(1.0, 0.14, FUNDO + 0.04), UV,
		pedra.darkened(0.22))
	LowPoly.caixa(friso, Vector3(0.0, PE_DIREITO, 0.03), Vector3(1.0, 0.07, FUNDO + 0.06),
		UV, c)
	LowPoly.caixa(friso, Vector3(0.0, alto + 0.05, 0.06), Vector3(1.0, 0.12, FUNDO + 0.12),
		UV, c.lightened(0.04))
	LowPoly.caixa(friso, Vector3(0.0, alto + 0.20, 0.0), Vector3(1.0, 0.20, FUNDO), UV,
		pedra.darkened(0.08))
	_peca(no, friso, RetroTexture.material(RetroTexture.laje(91, c)), "Frisos")

	var vao := LowPoly.abrir()
	var moldura := LowPoly.abrir()
	var folha := LowPoly.abrir()
	for i2: int in range(1, ANDARES_FILEIRA):
		var y := PE_DIREITO * float(i2) + PE_DIREITO * 0.55
		_uma_janela(vao, moldura, folha, Vector3(0.0, y, FUNDO * 0.5), 0.0, c, veneziana)
	_peca(no, vao, RetroTexture.material(
		RetroTexture.laje(48, Color(0.10, 0.10, 0.12))), "Vidros")
	_peca(no, moldura, RetroTexture.material(RetroTexture.laje(49, c)), "Molduras")
	_peca(no, folha, RetroTexture.material(RetroTexture.tabua(50, veneziana)), "Venezianas")

	_terreo(no, b, String(TERREOS[posmod(semente, TERREOS.size())]), c)
	if borda:
		_cano_na_borda(no, alto)
	return no


## O terreo de uma celula de fileira: vitrine, porta com placa, ou parede com
## cartaz. Tres, e alternados pela semente, porque a foto tem os tres lado a
## lado e e essa mistura que faz o terreo ler como rua de comercio.
static func _terreo(no: Node3D, b: Dictionary, tipo: String, c: Color) -> void:
	var frente := FUNDO * 0.5
	var escuro := LowPoly.abrir()
	var quadro := LowPoly.abrir()
	match tipo:
		"vitrine":
			LowPoly.caixa(escuro, Vector3(0.0, 0.46, frente + 0.005), Vector3(0.66, 0.46, 0.04),
				UV, Color(0.12, 0.13, 0.15))
			LowPoly.caixa(quadro, Vector3(0.0, 0.72, frente + 0.03), Vector3(0.76, 0.06, 0.06),
				UV, _madeira(b).lightened(0.18))
			LowPoly.caixa(quadro, Vector3(0.0, 0.20, frente + 0.04), Vector3(0.76, 0.10, 0.08),
				UV, _madeira(b).lightened(0.18))
			for s: float in [-1.0, 0.0, 1.0]:
				LowPoly.caixa(quadro, Vector3(s * 0.35, 0.46, frente + 0.03),
					Vector3(0.05, 0.50, 0.06), UV, _madeira(b).lightened(0.18))
		"porta":
			LowPoly.caixa(escuro, Vector3(0.0, 0.33, frente + 0.005), Vector3(0.34, 0.62, 0.04),
				UV, _madeira(b))
			for s2: float in [-1.0, 1.0]:
				LowPoly.caixa(quadro, Vector3(s2 * 0.21, 0.34, frente + 0.03),
					Vector3(0.07, 0.66, 0.07), UV, c)
			## A placa da loja em cima da porta, a letra so sugerida: o que se
			## le de longe e o retangulo escuro com borda clara.
			LowPoly.caixa(quadro, Vector3(0.0, 0.76, frente + 0.04), Vector3(0.52, 0.16, 0.05),
				UV, Color(0.16, 0.14, 0.13))
			LowPoly.caixa(quadro, Vector3(0.0, 0.76, frente + 0.07), Vector3(0.38, 0.05, 0.02),
				UV, Color(0.80, 0.76, 0.66))
		_:
			LowPoly.caixa(quadro, Vector3(-0.16, 0.50, frente + 0.02), Vector3(0.30, 0.40, 0.03),
				UV, Color(0.70, 0.66, 0.54))
			LowPoly.caixa(escuro, Vector3(-0.16, 0.50, frente + 0.035), Vector3(0.22, 0.30, 0.02),
				UV, Color(0.42, 0.38, 0.30))
			LowPoly.caixa(escuro, Vector3(0.24, 0.52, frente + 0.005), Vector3(0.22, 0.30, 0.04),
				UV, Color(0.12, 0.13, 0.15))
	_peca(no, escuro, RetroTexture.material(RetroTexture.laje(92, Color(0.14, 0.14, 0.15))),
		"TerreoVao")
	_peca(no, quadro, RetroTexture.material(RetroTexture.laje(93, c)), "TerreoMoldura")


static func _cano_na_borda(no: Node3D, alto: float) -> void:
	var st := LowPoly.abrir()
	var z := FUNDO * 0.5 + 0.05
	LowPoly.caixa(st, Vector3(-0.49, alto * 0.5, z), Vector3(0.06, alto, 0.06), UV, CANO)
	LowPoly.caixa(st, Vector3(-0.49, 0.10, z + 0.05), Vector3(0.07, 0.07, 0.14), UV,
		CANO.darkened(0.10))
	_peca(no, st, RetroTexture.material(RetroTexture.laje(51, CANO)), "CanoDaBorda")


## --- A casa TERREA dos quarteiroes (22/09/2026) --------------------------
##
## O predio do MIOLO da cidade: um andar so e o telhado. O cliente pediu mais
## casas para a vila "parecer mais cidade", e as casas novas moram em
## quarteiroes no meio da praca — entre a camera e o jogador. Predio alto ali
## faria o que a rocha alta fazia no meio da gruta: esconderia quem anda atras
## dele. Terreo, a casa conta como casa e deixa ver a rua de tras; a parede alta
## de quatro andares fica so na borda (ver `montar_fileira`).
## `andares` e 1 ou 2: e o telhado em ALTURAS DIFERENTES que o cliente pediu
## para a cidade densa (22/09/2026). Dois andares ainda ficam abaixo da fachada
## de quatro da borda, e a casa continua `terrea` para sumir quando o grupo
## passa atras dela.
static func montar_terrea(b: Dictionary, semente: int, andares := 1) -> Node3D:
	var no := Node3D.new()
	no.name = "Terrea"
	var alto := PE_DIREITO * float(maxi(1, andares))
	no.set_meta("terrea", true)
	var tom := (float(posmod(semente, 3)) - 1.0) * 0.06
	var pedra := _pedra(b).lightened(tom) if tom > 0.0 else _pedra(b).darkened(-tom)
	var veneziana: Color = VENEZIANAS[posmod(semente, VENEZIANAS.size())]

	var corpo := LowPoly.abrir()
	LowPoly.caixa(corpo, Vector3(0.0, alto * 0.5, 0.0), Vector3(0.96, alto, FUNDO),
		UV, pedra)
	if andares > 1:
		## O friso entre os pavimentos: sem ele a casa de dois andares le como
		## um bloco alto, e nao como duas fileiras de janela.
		LowPoly.caixa(corpo, Vector3(0.0, PE_DIREITO, 0.02), Vector3(0.99, 0.10, FUNDO + 0.04),
			UV, pedra.darkened(0.18))
	_peca(no, corpo, RetroTexture.material(RetroTexture.cantaria(90, pedra)), "Pedra")

	var friso := LowPoly.abrir()
	var c := _cantaria(b)
	LowPoly.caixa(friso, Vector3(0.0, 0.07, 0.02), Vector3(0.98, 0.14, FUNDO + 0.04), UV,
		pedra.darkened(0.22))
	_peca(no, friso, RetroTexture.material(RetroTexture.laje(91, c)), "Frisos")

	## Telhado BAIXO, de meia agua curta, e nao o de quatro aguas da casa solta.
	## Com o telhado alto a captura mostrou o morador da rua de tras sumindo
	## atras do quarteirao — so o chapeu aparecia por cima das telhas.
	var telha := LowPoly.abrir()
	var t := _telha(b)
	LowPoly.caixa(telha, Vector3(0.0, alto + 0.04, 0.02), Vector3(1.02, 0.08, FUNDO + 0.16),
		UV, t.darkened(0.12))
	LowPoly.tronco(telha, Vector3(0.0, alto + 0.16, 0.0), Vector3(1.0, 0.18, FUNDO + 0.10),
		Vector2(0.92, 0.55), UV, t)
	_peca(no, telha, RetroTexture.material(RetroTexture.telha(47, t)), "Telhado")
	_terreo(no, b, String(TERREOS[posmod(semente, TERREOS.size())]), c)

	var vao := LowPoly.abrir()
	var moldura := LowPoly.abrir()
	var folha := LowPoly.abrir()
	## Uma janelinha de sotao no oitao, para a casa baixa nao ler como caixote.
	_uma_janela(vao, moldura, folha, Vector3(0.30, PE_DIREITO * 0.62, FUNDO * 0.5), 0.0, c,
		veneziana)
	if andares > 1:
		for dx: float in [-0.26, 0.26]:
			_uma_janela(vao, moldura, folha,
				Vector3(dx, PE_DIREITO + PE_DIREITO * 0.55, FUNDO * 0.5), 0.0, c, veneziana)
	_peca(no, vao, RetroTexture.material(
		RetroTexture.laje(48, Color(0.10, 0.10, 0.12))), "Vidros")
	_peca(no, moldura, RetroTexture.material(RetroTexture.laje(49, c)), "Molduras")
	_peca(no, folha, RetroTexture.material(RetroTexture.tabua(50, veneziana)), "Venezianas")
	return no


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
static func _janelas(no: Node3D, b: Dictionary, andares: int,
		veneziana := VENEZIANA) -> void:
	var vao := LowPoly.abrir()
	var moldura := LowPoly.abrir()
	var folha := LowPoly.abrir()
	var c := _cantaria(b)

	for i: int in range(andares):
		var y := PE_DIREITO * float(i) + PE_DIREITO * 0.62
		## O térreo da casa tem porta no meio, então a janela dele fica de lado.
		var xs: Array = [0.0] if i > 0 else [-0.28, 0.28]
		for x: float in xs:
			_uma_janela(vao, moldura, folha, Vector3(x, y, FUNDO * 0.5), 0.0, c, veneziana)
		## E uma na lateral, a partir do primeiro andar.
		if i > 0:
			_uma_janela(vao, moldura, folha,
				Vector3(LARGURA * 0.5, y, 0.0), -PI * 0.5, c, veneziana)

	_peca(no, vao, RetroTexture.material(
		RetroTexture.laje(48, Color(0.10, 0.10, 0.12))), "Vidros")
	_peca(no, moldura, RetroTexture.material(RetroTexture.laje(49, c)), "Molduras")
	_peca(no, folha, RetroTexture.material(
		RetroTexture.tabua(50, veneziana)), "Venezianas")


## Uma janela, montada em três malhas ao mesmo tempo. `giro` de zero olha para
## +Z; meia volta negativa vira para +X.
static func _uma_janela(vao: SurfaceTool, moldura: SurfaceTool, folha: SurfaceTool,
		pos: Vector3, giro: float, c: Color, veneziana := VENEZIANA) -> void:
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
			lado, 0.14, 0.32, veneziana.darkened(0.05 if s < 0.0 else 0.0))


## Uma caixa fina orientada por um vetor lateral. Serve para pendurar peças em
## qualquer das quatro faces sem escrever quatro versões de cada uma.
## O cano de agua descendo pela quina da frente, do beiral ao chao, com a
## curva de saida no pe. Muda de quina pela semente, para dois predios vizinhos
## nao terem o cano no mesmo lugar.
static func _cano(no: Node3D, andares: int, semente: int) -> void:
	var st := LowPoly.abrir()
	var alto := PE_DIREITO * float(andares)
	var x := LARGURA * (0.40 if absi(semente) % 2 == 0 else -0.40)
	var z := FUNDO * 0.5 + 0.05
	LowPoly.caixa(st, Vector3(x, alto * 0.5 + 0.08, z), Vector3(0.06, alto - 0.16, 0.06),
		UV, CANO)
	LowPoly.caixa(st, Vector3(x, 0.10, z + 0.05), Vector3(0.07, 0.07, 0.14), UV,
		CANO.darkened(0.10))
	LowPoly.caixa(st, Vector3(x, alto - 0.04, z - 0.02), Vector3(0.12, 0.08, 0.10), UV,
		CANO.darkened(0.08))
	_peca(no, st, RetroTexture.material(RetroTexture.laje(51, CANO)), "Cano")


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
