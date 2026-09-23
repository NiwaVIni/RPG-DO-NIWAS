class_name MobiliaRua
extends RefCounted

## O que fica NA rua: luminária em braço, placa em poste, banco de pedra,
## floreira e marco de esquina.
##
## ## Por que isto existe separado dos prédios
##
## Na captura que o cliente mandou, metade do que faz aquela rua parecer
## habitada não é arquitetura: é a placa pendurada, o poste de luz, a lixeira, o
## banco, o arbusto no vaso. Uma rua com prédios bons e nada entre eles ainda lê
## como maquete de arquiteto — o que diz que ali passa gente é o mobiliário que
## a gente pôs.
##
## São peças pequenas e a de menor volume é a que mais rende, que é o contrário
## do que a intuição diz. Um prédio a mais numa fileira de prédios não muda
## nada; um poste sozinho no meio do calçamento muda a leitura inteira, porque
## quebra o vazio e dá ESCALA — é contra ele que o olho mede o tamanho da rua.
##
## ## A altura é o que decide se funciona
##
## Todas ficam abaixo de 1,38, que é a altura de quem anda. Peça mais alta que
## a pessoa esconde a pessoa, e num jogo em que o que se lê é o boneco isso é
## proibido no cenário inteiro — a mesma regra que limita a copa da árvore e a
## altura da casa. A única que passa disso é a luminária, e ela passa pelo alto:
## o poste é fino e a luz fica acima da linha da cabeça, então ela não tapa
## ninguém.

const UV := Rect2(0.02, 0.02, 0.96, 0.96)

const TIPOS := ["poste", "placa", "banco", "floreira", "marco", "arvore",
	"bau", "barril", "caixas", "banca", "lampiao"]

## O ferro de tudo que é forjado na rua: quase preto, e mais frio que a pedra.
const FERRO := Color(0.14, 0.14, 0.15)


static func montar(tipo: String, b: Dictionary) -> Node3D:
	var no := Node3D.new()
	no.name = "Rua_" + tipo
	match tipo:
		"poste": _poste(no, b)
		"placa": _placa(no, b)
		"banco": _banco(no, b)
		"floreira": _floreira(no, b)
		"arvore": _arvore(no, b)
		"bau": _bau(no, b)
		"barril": _barril(no, b)
		"caixas": _caixas(no, b)
		"banca": _banca(no, b)
		"lampiao": _lampiao(no, b)
		_: _marco(no, b)
	return no


static func _peca(no: Node3D, st: SurfaceTool, mat: Material, nome: String) -> void:
	var m := MeshInstance3D.new()
	m.mesh = LowPoly.fechar(st)
	m.material_override = mat
	m.name = nome
	no.add_child(m)


static func _mat_ferro() -> Material:
	return RetroTexture.material(RetroTexture.laje(55, FERRO))


static func _pedra(b: Dictionary) -> Color:
	return Color(b["coluna"]).darkened(0.10)


## Luminária: poste fino, braço curvo e a lanterna, que ACENDE.
##
## A lanterna é material emissivo e não pintado de claro, pela mesma razão que o
## vidro da janela lá dentro: pintada, ela escurece junto com a rua quando a luz
## da cena baixa, e a única fonte de luz visível do cenário apaga com ele.
##
## Ela não ilumina de verdade. Uma luz por poste numa rua de seis postes são seis
## luzes dinâmicas para iluminar um calçamento que o sol já resolve, e o custo
## disso aparece no quadro por segundo antes de aparecer na tela. O que se quer
## aqui é o PONTO CLARO no alto — é ele que o olho lê como lâmpada.
static func _poste(no: Node3D, b: Dictionary) -> void:
	var ferro := LowPoly.abrir()
	## Base alargada: poste que sai do chão sem base parece enfiado na pedra.
	LowPoly.tronco(ferro, Vector3(0.0, 0.06, 0.0), Vector3(0.18, 0.12, 0.18),
		Vector2(0.66, 0.66), UV, FERRO.lightened(0.06))
	LowPoly.caixa(ferro, Vector3(0.0, 0.80, 0.0), Vector3(0.07, 1.48, 0.07), UV, FERRO)
	## O braço, e a curva dele em dois pedaços: reto e depois inclinado. Duas
	## caixas fazem a curva que uma malha própria não pagaria.
	LowPoly.caixa(ferro, Vector3(0.10, 1.52, 0.0), Vector3(0.24, 0.06, 0.06), UV, FERRO)
	LowPoly.caixa(ferro, Vector3(0.22, 1.46, 0.0), Vector3(0.06, 0.14, 0.06), UV, FERRO)
	_peca(no, ferro, _mat_ferro(), "Poste")

	var luz := MeshInstance3D.new()
	var caixa := BoxMesh.new()
	caixa.size = Vector3(0.17, 0.20, 0.17)
	luz.mesh = caixa
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.98, 0.90, 0.68)
	mat.emission_enabled = true
	mat.emission = Color(1.0, 0.88, 0.58)
	mat.emission_energy_multiplier = 1.4
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	luz.material_override = mat
	luz.position = Vector3(0.22, 1.30, 0.0)
	luz.name = "Lanterna"
	no.add_child(luz)


## Placa em poste: a tabuleta de rua.
##
## Fica na altura do olho de quem anda, e não no alto: placa alta é anúncio,
## placa na altura do olho é sinalização. Na referência é assim que a de nome de
## rua aparece, e é o que dá à esquina a cara de lugar que alguém organizou.
static func _placa(no: Node3D, b: Dictionary) -> void:
	var ferro := LowPoly.abrir()
	LowPoly.caixa(ferro, Vector3(0.0, 0.42, 0.0), Vector3(0.06, 0.84, 0.06), UV, FERRO)
	LowPoly.tronco(ferro, Vector3(0.0, 0.05, 0.0), Vector3(0.16, 0.10, 0.16),
		Vector2(0.70, 0.70), UV, FERRO.lightened(0.06))
	_peca(no, ferro, _mat_ferro(), "Haste")

	var tabua := LowPoly.abrir()
	var t := _pedra(b).lightened(0.10)
	LowPoly.caixa(tabua, Vector3(0.0, 0.86, 0.02), Vector3(0.46, 0.24, 0.05), UV, t)
	## Duas barras claras no lugar do texto. Letra em quatro pixels vira sujeira;
	## o que se lê a esta distância é uma mancha clara emoldurada.
	for dy: float in [-0.05, 0.04]:
		LowPoly.caixa(tabua, Vector3(0.0, 0.86 + dy, 0.05),
			Vector3(0.30, 0.04, 0.02), UV, t.lightened(0.34))
	_peca(no, tabua, RetroTexture.material(RetroTexture.laje(56, t)), "Tabua")


## Banco de pedra encostado na parede. É a peça que diz que alguém para nesta
## rua em vez de só atravessá-la.
static func _banco(no: Node3D, b: Dictionary) -> void:
	var st := LowPoly.abrir()
	var p := _pedra(b)
	LowPoly.caixa(st, Vector3(0.0, 0.34, 0.0), Vector3(0.86, 0.10, 0.30), UV,
		p.lightened(0.08))
	for dx: float in [-0.32, 0.32]:
		LowPoly.caixa(st, Vector3(dx, 0.16, 0.0), Vector3(0.14, 0.30, 0.26), UV,
			p.darkened(0.10))
	## Encosto baixo, atrás: sem ele o banco é um degrau comprido.
	LowPoly.caixa(st, Vector3(0.0, 0.50, -0.12), Vector3(0.86, 0.24, 0.07), UV, p)
	_peca(no, st, RetroTexture.material(RetroTexture.laje(57, p)), "Banco")


## Floreira: o vaso de pedra com arbusto. É o único verde da rua, e por isso ele
## carrega sozinho o trabalho de dizer que a cidade não é só pedra.
static func _floreira(no: Node3D, b: Dictionary) -> void:
	var vaso := LowPoly.abrir()
	var p := _pedra(b)
	LowPoly.tronco(vaso, Vector3(0.0, 0.20, 0.0), Vector3(0.46, 0.40, 0.46),
		Vector2(1.18, 1.18), UV, p)
	LowPoly.tronco(vaso, Vector3(0.0, 0.42, 0.0), Vector3(0.58, 0.07, 0.58),
		Vector2(1.0, 1.0), UV, p.lightened(0.10))
	_peca(no, vaso, RetroTexture.material(RetroTexture.laje(58, p)), "Vaso")

	var mato := LowPoly.abrir()
	var v := Color(0.26, 0.38, 0.22)
	## Três volumes desencontrados, e não um. Arbusto é massa irregular; uma
	## bola verde lê como enfeite de maquete de arquiteto — exatamente o que
	## esta peça existe para evitar.
	for i: int in range(3):
		var a := TAU * float(i) / 3.0 + 0.4
		LowPoly.tronco(mato,
			Vector3(cos(a) * 0.12, 0.60 + float(i % 2) * 0.09, sin(a) * 0.12),
			Vector3(0.34, 0.30, 0.34), Vector2(0.55, 0.55), UV,
			v.lightened(0.05 * float(i)))
	_peca(no, mato, RetroTexture.material(RetroTexture.folhagem(59, v)), "Arbusto")


## Marco de esquina: o bloco de pedra baixo que protege a quina do prédio das
## rodas de carroça. Existe em toda cidade velha e quase ninguém repara — que é
## exatamente por isso que ele funciona aqui.
## Arvore de calcada: o canteiro quadrado de pedra, o tronco e a copa de
## pinheiro em quatro camadas.
##
## Vem da foto de rua do cliente (18/09/2026), onde uma arvore no canteiro da
## calcada e a unica coisa VERDE e alta da cena inteira — e e ela que quebra a
## fileira de fachadas. Sobe ate o segundo andar dos predios, como la: arvore
## da altura de uma pessoa leria como vaso.
##
## As camadas da copa diminuem para cima e giram um pouco cada uma. Cone liso
## le como arvore de natal de plastico; camada torta le como galho.
static func _arvore(no: Node3D, b: Dictionary) -> void:
	var canteiro := LowPoly.abrir()
	var p := _pedra(b)
	LowPoly.caixa(canteiro, Vector3(0.0, 0.08, 0.0), Vector3(0.86, 0.16, 0.86), UV, p)
	LowPoly.caixa(canteiro, Vector3(0.0, 0.17, 0.0), Vector3(0.70, 0.04, 0.70), UV,
		Color(0.22, 0.17, 0.12))
	_peca(no, canteiro, RetroTexture.material(RetroTexture.laje(60, p)), "Canteiro")

	var tronco := LowPoly.abrir()
	var casca := Color(0.30, 0.22, 0.16)
	LowPoly.tronco(tronco, Vector3(0.0, 0.52, 0.0), Vector3(0.14, 0.72, 0.14),
		Vector2(0.75, 0.75), UV, casca)
	_peca(no, tronco, RetroTexture.material(RetroTexture.casca(61, casca)), "Tronco")

	var copa := LowPoly.abrir()
	## Verde MEDIO, e nao escuro: na primeira captura a copa saiu quase preta
	## contra a fachada clara, e arvore escura le como sombra recortada.
	var verde := Color(0.27, 0.43, 0.25)
	var camadas := [[0.78, 1.00, 0.62], [1.20, 0.82, 0.56], [1.60, 0.64, 0.52],
		[1.96, 0.42, 0.50]]
	for i: int in range(camadas.size()):
		var c: Array = camadas[i]
		var d := Vector3(0.03 * float(i % 2 * 2 - 1), 0.0, 0.02 * float(i % 3 - 1))
		LowPoly.ponta(copa, Vector3(0.0, float(c[0]), 0.0) + d,
			Vector2(float(c[1]), float(c[1]) * 0.94), float(c[2]), UV,
			verde.lightened(0.05 * float(i)))
	_peca(no, copa, RetroTexture.material(RetroTexture.folhagem(62, verde)), "Copa")


## --- Rua densa e masmorra (22/09/2026) ---------------------------------------
##
## O que o cliente pediu para as cidades "no padrao do Arc the Lad III": barril,
## caixa, banca, lampiao — e o bau das masmorras. Tudo abaixo da altura de quem
## anda, pela mesma regra de cima. O lampiao e a banca levam a mistura da casa:
## pedra e madeira medievais com um cristal que brilha sozinho, a essencia
## magica que o resto do mundo tambem tem.

const MADEIRA := Color(0.42, 0.29, 0.18)
const CRISTAL := Color(0.45, 0.88, 0.95)


static func _mat_madeira(semente: int, cor: Color) -> Material:
	return RetroTexture.material(RetroTexture.tabua(semente, cor))


static func _brilho(no: Node3D, onde: Vector3, tam: Vector3, cor: Color, nome: String) -> void:
	var m := MeshInstance3D.new()
	var caixa := BoxMesh.new()
	caixa.size = tam
	m.mesh = caixa
	var mat := StandardMaterial3D.new()
	mat.albedo_color = cor
	mat.emission_enabled = true
	mat.emission = cor
	mat.emission_energy_multiplier = 1.6
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.material_override = mat
	m.position = onde
	m.name = nome
	no.add_child(m)


## O bau: caixa de madeira com cinta de ferro e uma runa acesa na frente. A
## TAMPA e um no proprio, com o eixo na aresta de tras: `abrir_bau` a gira.
static func _bau(no: Node3D, _b: Dictionary) -> void:
	var corpo := LowPoly.abrir()
	LowPoly.caixa(corpo, Vector3(0.0, 0.20, 0.0), Vector3(0.66, 0.40, 0.44), UV, MADEIRA)
	_peca(no, corpo, _mat_madeira(63, MADEIRA), "Corpo")
	var ferro := LowPoly.abrir()
	for dx: float in [-0.24, 0.24]:
		LowPoly.caixa(ferro, Vector3(dx, 0.21, 0.0), Vector3(0.06, 0.42, 0.46), UV, FERRO)
	_peca(no, ferro, _mat_ferro(), "Cintas")
	_brilho(no, Vector3(0.0, 0.26, 0.23), Vector3(0.10, 0.10, 0.02), CRISTAL, "Runa")

	var tampa := Node3D.new()
	tampa.name = "Tampa"
	tampa.position = Vector3(0.0, 0.40, -0.22)
	no.add_child(tampa)
	var t := LowPoly.abrir()
	LowPoly.caixa(t, Vector3(0.0, 0.07, 0.22), Vector3(0.68, 0.14, 0.46), UV,
		MADEIRA.lightened(0.06))
	LowPoly.caixa(t, Vector3(0.0, 0.08, 0.22), Vector3(0.70, 0.06, 0.10), UV, FERRO)
	_peca(tampa, t, _mat_madeira(64, MADEIRA), "Madeira")


## Gira a tampa do bau para tras. Nada acontece em outro objeto.
static func abrir_bau(no: Node3D) -> void:
	var tampa := no.get_node_or_null("Tampa") as Node3D
	if tampa != null:
		tampa.rotation.x = -1.95
	var runa := no.get_node_or_null("Runa") as Node3D
	if runa != null:
		runa.visible = false


static func bau_aberto(no: Node3D) -> bool:
	var tampa := no.get_node_or_null("Tampa") as Node3D
	return tampa != null and tampa.rotation.x < -1.0


static func _barril(no: Node3D, _b: Dictionary) -> void:
	var st := LowPoly.abrir()
	LowPoly.tronco(st, Vector3(0.0, 0.18, 0.0), Vector3(0.40, 0.36, 0.40),
		Vector2(1.14, 1.14), UV, MADEIRA)
	LowPoly.tronco(st, Vector3(0.0, 0.54, 0.0), Vector3(0.46, 0.36, 0.46),
		Vector2(0.88, 0.88), UV, MADEIRA.lightened(0.04))
	_peca(no, st, _mat_madeira(65, MADEIRA), "Aduelas")
	var aro := LowPoly.abrir()
	for y: float in [0.12, 0.36, 0.62]:
		LowPoly.caixa(aro, Vector3(0.0, y, 0.0), Vector3(0.47, 0.04, 0.47), UV, FERRO)
	_peca(no, aro, _mat_ferro(), "Aros")


## Duas caixas empilhadas, a de cima torta. Caixa alinhada le como bloco.
static func _caixas(no: Node3D, _b: Dictionary) -> void:
	var st := LowPoly.abrir()
	var m := MADEIRA.lightened(0.12)
	LowPoly.caixa(st, Vector3(-0.10, 0.20, 0.04), Vector3(0.46, 0.40, 0.46), UV, m)
	LowPoly.caixa(st, Vector3(0.24, 0.15, -0.14), Vector3(0.32, 0.30, 0.32), UV, m.darkened(0.08))
	_peca(no, st, _mat_madeira(66, m), "Caixas")
	var cima := LowPoly.abrir()
	LowPoly.caixa(cima, Vector3(0.0, 0.0, 0.0), Vector3(0.34, 0.30, 0.34), UV, m.darkened(0.04))
	var p := _peca_solta(cima, _mat_madeira(67, m), "Caixa_de_cima")
	p.position = Vector3(-0.08, 0.55, 0.04)
	p.rotation.y = 0.35
	no.add_child(p)


static func _peca_solta(st: SurfaceTool, mat: Material, nome: String) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	m.mesh = LowPoly.fechar(st)
	m.material_override = mat
	m.name = nome
	return m


## Banca de feira: tampo de madeira, quatro esteios e o toldo listrado, com a
## mercadoria em cima (frutas, frascos e um cristal a venda que brilha).
static func _banca(no: Node3D, _b: Dictionary) -> void:
	var st := LowPoly.abrir()
	LowPoly.caixa(st, Vector3(0.0, 0.46, 0.0), Vector3(0.86, 0.08, 0.50), UV, MADEIRA)
	LowPoly.caixa(st, Vector3(0.0, 0.24, 0.20), Vector3(0.86, 0.40, 0.04), UV, MADEIRA.darkened(0.10))
	for dx: float in [-0.39, 0.39]:
		for dz: float in [-0.21, 0.21]:
			LowPoly.caixa(st, Vector3(dx, 0.62, dz), Vector3(0.05, 1.24, 0.05), UV,
				MADEIRA.darkened(0.14))
	_peca(no, st, _mat_madeira(68, MADEIRA), "Banca")
	var toldo := LowPoly.abrir()
	for i in 6:
		var cor := Color(0.72, 0.22, 0.18) if i % 2 == 0 else Color(0.90, 0.84, 0.70)
		LowPoly.caixa(toldo, Vector3(-0.40 + 0.16 * float(i), 1.26, 0.0),
			Vector3(0.16, 0.05, 0.62), UV, cor)
	_peca(no, toldo, RetroTexture.material(RetroTexture.laje(69, Color(0.8, 0.5, 0.4))), "Toldo")
	var coisas := LowPoly.abrir()
	var cores := [Color(0.85, 0.55, 0.15), Color(0.55, 0.70, 0.25), Color(0.65, 0.20, 0.25)]
	for i in 3:
		LowPoly.caixa(coisas, Vector3(-0.28 + 0.2 * float(i), 0.55, -0.06),
			Vector3(0.12, 0.10, 0.12), UV, cores[i])
	_peca(no, coisas, RetroTexture.material(RetroTexture.laje(70, Color(0.7, 0.5, 0.3))), "Mercadoria")
	_brilho(no, Vector3(0.30, 0.58, 0.06), Vector3(0.08, 0.14, 0.08), CRISTAL, "Cristal")


## Lampiao de cristal: poste de ferro curto com o cristal PRESO no alto por
## tres garras, flutuando. E o poste da rua medieval com o que o mundo tem de
## magico no lugar da chama.
static func _lampiao(no: Node3D, _b: Dictionary) -> void:
	var ferro := LowPoly.abrir()
	LowPoly.tronco(ferro, Vector3(0.0, 0.06, 0.0), Vector3(0.20, 0.12, 0.20),
		Vector2(0.62, 0.62), UV, FERRO.lightened(0.06))
	LowPoly.caixa(ferro, Vector3(0.0, 0.58, 0.0), Vector3(0.06, 1.04, 0.06), UV, FERRO)
	for dx: float in [-0.08, 0.08]:
		LowPoly.caixa(ferro, Vector3(dx, 1.16, 0.0), Vector3(0.03, 0.16, 0.03), UV, FERRO)
	_peca(no, ferro, _mat_ferro(), "Poste")
	_brilho(no, Vector3(0.0, 1.24, 0.0), Vector3(0.12, 0.20, 0.12), CRISTAL, "Cristal")


static func _marco(no: Node3D, b: Dictionary) -> void:
	var st := LowPoly.abrir()
	var p := _pedra(b)
	LowPoly.tronco(st, Vector3(0.0, 0.26, 0.0), Vector3(0.26, 0.52, 0.26),
		Vector2(0.78, 0.78), UV, p)
	LowPoly.tronco(st, Vector3(0.0, 0.55, 0.0), Vector3(0.22, 0.10, 0.22),
		Vector2(0.50, 0.50), UV, p.lightened(0.12))
	_peca(no, st, RetroTexture.material(RetroTexture.laje(60, p)), "Marco")
