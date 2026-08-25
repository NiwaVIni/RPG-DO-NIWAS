class_name LowPoly
extends RefCounted

## Construção de malha de baixa contagem, na faixa do console de 32 bits.
##
## Por que à mão e não um importador: o projeto não pode carregar asset de
## procedência não confirmada, e um modelo escrito em código é auditável linha a
## linha. Também deixa a paleta de cada build entrar na malha sem passar por
## ferramenta externa.
##
## Orçamento de referência: um personagem inteiro fica entre 180 e 320
## triângulos. Isso não é limitação técnica — é o que dá a silhueta chapada e as
## quinas duras da época. Passar muito disso arredonda o corpo e o visual
## escorrega para "indie moderno com filtro".
##
## Toda face carrega UV apontando para uma região do atlas do personagem e uma
## cor de vértice. A cor multiplica a textura no shader, então dá para reusar a
## mesma região do atlas em duas peças de tom diferente sem gastar espaço.

## Lado do atlas de personagem, em pixels. 64 é generoso para a época e ainda
## rende a textura borrada e chapada que se quer.
const ATLAS := 64.0
## Lado de uma célula do atlas. 16x16 por peça: quatro colunas, quatro linhas.
const CELULA := 16.0

## Direcao da luz de forma, em espaco do MODELO: de cima, da direita e um
## pouco da frente. E a mesma regra que o desenho dos sprites usa, e o motivo
## de estar presa ao corpo e nao ao mundo: o que se quer aqui nao e simular a
## luz da cena — e garantir que toda peca leia como VOLUME, de qualquer
## angulo de camera. A luz da cena entra por cima disso, pelo shader.
##
## Sem isto, uma caixa de cor chapada vista de qualquer lado e uma mancha de
## cor unica, e o boneco inteiro le como papel recortado.
const LUZ := Vector3(0.4197, 0.7995, -0.4297)
## Quanto a face mais escondida escurece e quanto a mais exposta clareia.
## A faixa e larga de proposito: com pouca diferenca a quina some.
const TOM_MIN := 0.58
const TOM_MAX := 1.15


## Escurece ou clareia uma cor de vertice conforme a face olha para a luz.
## O alfa nunca muda: e o que o recorte por alfa usa.
static func tonalizar(cor: Color, n: Vector3) -> Color:
	var t := (n.dot(LUZ) + 1.0) * 0.5
	var f := lerpf(TOM_MIN, TOM_MAX, t * t * (3.0 - 2.0 * t))
	return Color(cor.r * f, cor.g * f, cor.b * f, cor.a)


## Região de UV a partir de coordenadas de célula (coluna, linha).
static func regiao(coluna: int, linha: int, largura := 1, altura := 1) -> Rect2:
	var p := Vector2(float(coluna), float(linha)) * CELULA / ATLAS
	var t := Vector2(float(largura), float(altura)) * CELULA / ATLAS
	## Meio texel para dentro em cada borda. Sem isso o filtro pega a célula
	## vizinha e aparece uma linha de cor errada na quina da peça.
	var margem := Vector2.ONE * (0.5 / ATLAS)
	return Rect2(p + margem, t - margem * 2.0)


## Caixa alinhada aos eixos. `centro` é o meio da peça; `tamanho` é a medida
## total em cada eixo.
##
## `mapa` opcional dá uma região diferente por face. Chaves aceitas: "frente",
## "tras", "esq", "dir", "topo", "baixo". O que faltar cai na `padrao`.
static func caixa(st: SurfaceTool, centro: Vector3, tamanho: Vector3,
		padrao: Rect2, cor: Color, mapa := {}) -> void:
	var h := tamanho * 0.5
	var a := centro - h
	var b := centro + h

	## Oito cantos. Nomenclatura: x menor/maior, y baixo/alto, z frente/trás.
	## Frente é -Z porque é para onde o personagem olha.
	var efb := Vector3(a.x, a.y, a.z)
	var dfb := Vector3(b.x, a.y, a.z)
	var dfa := Vector3(b.x, b.y, a.z)
	var efa := Vector3(a.x, b.y, a.z)
	var etb := Vector3(a.x, a.y, b.z)
	var dtb := Vector3(b.x, a.y, b.z)
	var dta := Vector3(b.x, b.y, b.z)
	var eta := Vector3(a.x, b.y, b.z)

	_face(st, efb, dfb, dfa, efa, Vector3.FORWARD, mapa.get("frente", padrao), cor)
	_face(st, dtb, etb, eta, dta, Vector3.BACK, mapa.get("tras", padrao), cor)
	_face(st, etb, efb, efa, eta, Vector3.LEFT, mapa.get("esq", padrao), cor)
	_face(st, dfb, dtb, dta, dfa, Vector3.RIGHT, mapa.get("dir", padrao), cor)
	_face(st, efa, dfa, dta, eta, Vector3.UP, mapa.get("topo", padrao), cor)
	_face(st, etb, dtb, dfb, efb, Vector3.DOWN, mapa.get("baixo", padrao), cor)


## Caixa que afina (ou engrossa) de baixo para cima. É o que tira o ar de
## "boneco de blocos" sem gastar triângulo: ombro largo com cintura estreita, ou
## bota que alarga no pé.
##
## `escala_topo` multiplica X e Z na face de cima.
static func tronco(st: SurfaceTool, centro: Vector3, tamanho: Vector3,
		escala_topo: Vector2, padrao: Rect2, cor: Color, mapa := {}) -> void:
	var h := tamanho * 0.5
	var hb := Vector2(h.x, h.z)
	var ht := Vector2(h.x * escala_topo.x, h.z * escala_topo.y)
	var y0 := centro.y - h.y
	var y1 := centro.y + h.y
	var cx := centro.x
	var cz := centro.z

	var efb := Vector3(cx - hb.x, y0, cz - hb.y)
	var dfb := Vector3(cx + hb.x, y0, cz - hb.y)
	var dtb := Vector3(cx + hb.x, y0, cz + hb.y)
	var etb := Vector3(cx - hb.x, y0, cz + hb.y)
	var efa := Vector3(cx - ht.x, y1, cz - ht.y)
	var dfa := Vector3(cx + ht.x, y1, cz - ht.y)
	var dta := Vector3(cx + ht.x, y1, cz + ht.y)
	var eta := Vector3(cx - ht.x, y1, cz + ht.y)

	_face(st, efb, dfb, dfa, efa, Vector3.FORWARD, mapa.get("frente", padrao), cor)
	_face(st, dtb, etb, eta, dta, Vector3.BACK, mapa.get("tras", padrao), cor)
	_face(st, etb, efb, efa, eta, Vector3.LEFT, mapa.get("esq", padrao), cor)
	_face(st, dfb, dtb, dta, dfa, Vector3.RIGHT, mapa.get("dir", padrao), cor)
	_face(st, efa, dfa, dta, eta, Vector3.UP, mapa.get("topo", padrao), cor)
	_face(st, etb, dtb, dfb, efb, Vector3.DOWN, mapa.get("baixo", padrao), cor)


## Chapa de dois lados, sem espessura. Serve para capa, aba de chapéu, lâmina e
## pena — coisas que na época eram um polígono só e ficavam bem assim.
static func chapa(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, d: Vector3,
		r: Rect2, cor: Color, verso_escuro := 0.78) -> void:
	var n := (b - a).cross(d - a).normalized()
	_face(st, a, b, c, d, n, r, cor)
	## O verso mais escuro: sem isso a capa some quando vira de costas para a
	## luz e o personagem parece ter um buraco.
	var atras := Color(cor.r * verso_escuro, cor.g * verso_escuro, cor.b * verso_escuro, cor.a)
	_face(st, d, c, b, a, -n, r, atras)


## Pirâmide de base retangular: quatro triângulos convergindo num ápice. Ponta
## de lança, crista de elmo, telhado de torre no cenário.
static func ponta(st: SurfaceTool, base: Vector3, largura: Vector2, altura: float,
		r: Rect2, cor: Color) -> void:
	var h := largura * 0.5
	var topo := base + Vector3(0.0, altura, 0.0)
	var cantos := [
		base + Vector3(-h.x, 0.0, -h.y),
		base + Vector3(h.x, 0.0, -h.y),
		base + Vector3(h.x, 0.0, h.y),
		base + Vector3(-h.x, 0.0, h.y),
	]
	for i in range(4):
		var p: Vector3 = cantos[i]
		var q: Vector3 = cantos[(i + 1) % 4]
		var n := (q - p).cross(topo - p).normalized()
		st.set_normal(n)
		st.set_color(tonalizar(cor, n))
		st.set_uv(Vector2(r.position.x, r.end.y))
		st.add_vertex(p)
		st.set_uv(Vector2(r.end.x, r.end.y))
		st.add_vertex(q)
		st.set_uv(Vector2(r.get_center().x, r.position.y))
		st.add_vertex(topo)


## Uma face de quatro cantos, em ordem anti-horária vista de fora.
static func _face(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, d: Vector3,
		n: Vector3, r: Rect2, cor: Color) -> void:
	## Aqui, e so aqui, o volume entra. Toda peca do jogo passa por esta
	## funcao, entao tonalizar neste ponto cobre corpo, arma, elmo e cenario
	## de uma vez — e nenhum lugar precisa lembrar de fazer isso.
	st.set_color(tonalizar(cor, n))
	st.set_normal(n)

	st.set_uv(Vector2(r.position.x, r.end.y))
	st.add_vertex(a)
	st.set_uv(Vector2(r.end.x, r.end.y))
	st.add_vertex(b)
	st.set_uv(Vector2(r.end.x, r.position.y))
	st.add_vertex(c)

	st.set_uv(Vector2(r.position.x, r.end.y))
	st.add_vertex(a)
	st.set_uv(Vector2(r.end.x, r.position.y))
	st.add_vertex(c)
	st.set_uv(Vector2(r.position.x, r.position.y))
	st.add_vertex(d)


## Abre um SurfaceTool já configurado para o formato que os shaders PSX esperam.
static func abrir() -> SurfaceTool:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	return st


## Fecha e devolve a malha. Não gera normal suave de propósito: a normal por
## face é o que mantém a quina dura.
static func fechar(st: SurfaceTool) -> ArrayMesh:
	return st.commit()
