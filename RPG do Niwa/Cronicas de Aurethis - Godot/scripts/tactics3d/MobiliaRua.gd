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

const TIPOS := ["poste", "placa", "banco", "floreira", "marco", "arvore"]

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


static func _marco(no: Node3D, b: Dictionary) -> void:
	var st := LowPoly.abrir()
	var p := _pedra(b)
	LowPoly.tronco(st, Vector3(0.0, 0.26, 0.0), Vector3(0.26, 0.52, 0.26),
		Vector2(0.78, 0.78), UV, p)
	LowPoly.tronco(st, Vector3(0.0, 0.55, 0.0), Vector3(0.22, 0.10, 0.22),
		Vector2(0.50, 0.50), UV, p.lightened(0.12))
	_peca(no, st, RetroTexture.material(RetroTexture.laje(60, p)), "Marco")
