class_name CharacterModel3D
extends Node3D

## Modelo 3D articulado de uma unidade, montado em código.
##
## Substitui o billboard 2D que existia antes. A troca resolve dois problemas de
## uma vez: a direção que a unidade encara passa a ser mostrada pela rotação do
## corpo (e não por trocar de desenho), e as poses podem ser INTERPOLADAS, o que
## dá continuidade de movimento que sprite de dois quadros não dá.
##
## Estrutura: uma corrente de Node3D fazendo de esqueleto. Cada osso tem o pivô
## na junta e a geometria descendo em -Y, então girar o osso balança a peça como
## um membro de verdade. As malhas são filhas dos ossos e nunca giram sozinhas.
##
##     quadril
##       torso
##         pescoco -> cabeca -> (elmo, capuz, galhada...)
##         ombro_e -> cotovelo_e -> mao_e -> (arma secundária)
##         ombro_d -> cotovelo_d -> mao_d -> (arma principal)
##         capa
##       coxa_e -> joelho_e
##       coxa_d -> joelho_d
##
## Orçamento: entre 190 e 300 triângulos por personagem, arma incluída. É a
## faixa do console de 32 bits e é ela que produz a silhueta angulosa. Não é
## economia — é o estilo.

## Altura total em unidades de mundo. O tile tem 1.0, então a pessoa é uma vez e
## meia o tile: lê como gente sem esconder quem está atrás.
const ALTURA := 1.58

## Quantas cabeças cabem na altura total. É a medida que decide se o boneco
## lê como herói realista (7 ou 8) ou como personagem de RPG tático clássico
## (5). A referência de arte do projeto fica em torno de 5, com a cabeça quase
## tão larga quanto os ombros — é o que mantém o rosto legível quando a
## unidade ocupa quarenta pixels na tela.
##
## Não é usada em conta nenhuma: as medidas abaixo foram ajustadas à mão até
## baterem nela, e a folha de contato é onde se confere. Está escrita aqui
## para quem for mexer saber qual era o alvo.
const CABECAS_ALVO := 5.0

## A cabeça cresceu; os capacetes e chapéus foram desenhados para a cabeça
## antiga. Em vez de reescrever oito peças de geometria à mão — e errar em
## alguma —, todas são penduradas com esta escala. O número é a razão entre a
## largura nova da cabeça (0.255) e a antiga (0.205): escalando em volta da
## origem do osso, o topo do chapéu cai exatamente no topo do crânio novo.
const ESCALA_CHAPEU := 1.24

## Velocidade de interpolação das juntas. Alto o bastante para o golpe ser seco,
## baixo o bastante para o parado respirar.
const VEL_JUNTA := 13.0

var unidade: TacticalUnit = null

var _ossos := {}
var _malhas: Array[MeshInstance3D] = []
var _material: ShaderMaterial = null
var _alvo := {}
var _pose := "parado"


## `com_sombra` desliga o octogono do chao. Em campo quem desenha a sombra e o
## `UnitSprite3D`, que a mantem colada no terreno enquanto o corpo balanca; duas
## sombras empilhadas ficavam com o dobro da opacidade e denunciavam o truque.
func montar(u: TacticalUnit, com_sombra := true) -> void:
	unidade = u
	var inimigo := not u.is_ally
	var p: Dictionary = (SpriteFactory.PALETAS_INIMIGO.get(u.palette_key,
		SpriteFactory.PALETAS_INIMIGO["inimigo_ecos"]) if inimigo
		else SpriteFactory.PALETAS.get(u.palette_key, SpriteFactory.PALETAS["aco"]))

	var tex: Texture2D = (CharacterAtlas.desenhar_inimigo(p, u.visual_seed) if inimigo
		else CharacterAtlas.desenhar(p, u.visual_seed))
	_material = PSXMaterial.opaco(tex)

	## `esqueleto` é a chave do inimigo desde que o bestiário passou a ter oito
	## silhuetas: `forma` agora nomeia a FAMÍLIA (oito valores) e este modelo só
	## sabe montar três arquétipos de osso. Ler `forma` aqui daria "humano"
	## calado para toda criatura — o padrão silencioso de sempre.
	var forma: String = String(p.get("esqueleto", "humano"))
	_construir_esqueleto(forma)
	if inimigo:
		_vestir_inimigo(forma, p)
	else:
		_vestir_aliado(p)

	if com_sombra:
		_sombra(forma)
	definir_pose("parado")
	## Primeira pose aplicada de uma vez: interpolar a partir do zero faria o
	## elenco inteiro "se montar" no primeiro quadro da batalha.
	for nome in _alvo:
		_ossos[nome].rotation = _alvo[nome]


## Sombra projetada: um disco escuro chato colado no chão, embaixo do
## boneco. Não é sombra de luz — é a marca que ANCORA a unidade no tile.
## Sem ela o modelo parece flutuar sobre o terreno, que é o defeito mais
## visível de personagem em campo isométrico.
##
## Octógono e não círculo suave, e opacidade chapada e não degradê: a
## referência resolve assim, e borda dura combina com o resto do estilo.
## Fica fora do esqueleto, presa na raiz, para não girar nem balançar
## junto com o quadril.
func _sombra(forma: String) -> void:
	var raio := 0.30
	if forma == "bruto":
		raio = 0.40
	elif forma == "bicho":
		raio = 0.36

	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var lados := 8
	for i in range(lados):
		var a := TAU * float(i) / float(lados)
		var b := TAU * float(i + 1) / float(lados)
		## Ordem anti-horária vista de cima, senão a face aponta para o
		## chão e o disco fica invisível.
		st.set_uv(Vector2(0.5, 0.5))
		st.add_vertex(Vector3.ZERO)
		st.set_uv(Vector2(0.5, 0.5))
		st.add_vertex(Vector3(sin(b) * raio, 0.0, cos(b) * raio))
		st.set_uv(Vector2(0.5, 0.5))
		st.add_vertex(Vector3(sin(a) * raio, 0.0, cos(a) * raio))
	st.generate_normals()

	var m := MeshInstance3D.new()
	m.name = "Sombra"
	m.mesh = st.commit()
	## Levemente acima do chão para não brigar com o topo do tile pelo
	## mesmo plano de profundidade e piscar.
	m.position = Vector3(0.0, 0.012, 0.0)
	m.material_override = _material_de_sombra()
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(m)


static var _mat_sombra: StandardMaterial3D = null


## Um material só para todas as sombras do elenco: são dezenas de unidades e
## nenhuma delas precisa de sombra diferente.
func _material_de_sombra() -> StandardMaterial3D:
	if _mat_sombra == null:
		_mat_sombra = StandardMaterial3D.new()
		_mat_sombra.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		_mat_sombra.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		_mat_sombra.albedo_color = Color(0.03, 0.04, 0.07, 0.42)
		_mat_sombra.cull_mode = BaseMaterial3D.CULL_DISABLED
	return _mat_sombra


## --- esqueleto ---

func _construir_esqueleto(forma: String) -> void:
	## Proporções por forma. O espectro não tem perna (a saia cobre), o bruto é
	## baixo e largo, o bicho é curvado para a frente.
	var alto := 1.0
	var largo := 1.0
	match forma:
		"bruto":
			alto = 0.94
			largo = 1.34
		"bicho":
			alto = 0.82
			largo = 1.16
		"espectro":
			alto = 1.06
			largo = 0.92

	## Quadril mais baixo e pescoço mais curto: a cabeça cresceu, e sem
	## encurtar o resto o boneco só ficaria mais alto em vez de mudar de
	## proporção.
	var quadril := _osso("quadril", self, Vector3(0.0, 0.645 * alto, 0.0))
	var torso := _osso("torso", quadril, Vector3(0.0, 0.085 * alto, 0.0))
	var pescoco := _osso("pescoco", torso, Vector3(0.0, 0.345 * alto, 0.0))
	_osso("cabeca", pescoco, Vector3(0.0, 0.03 * alto, 0.0))

	## O ombro precisa cair FORA do torso, e não em cima da borda dele. Na
	## primeira montagem o braço nascia dentro do peito: de frente sumia, e as
	## mãos apareciam soltas embaixo, como se estivessem penduradas no ar.
	## Meia largura do torso no topo mais meia largura do braço.
	var lx := 0.185 * largo
	var ombro_e := _osso("ombro_e", torso, Vector3(-lx, 0.305 * alto, 0.0))
	_osso("cotovelo_e", ombro_e, Vector3(0.0, -0.205 * alto, 0.0))
	var ombro_d := _osso("ombro_d", torso, Vector3(lx, 0.305 * alto, 0.0))
	_osso("cotovelo_d", ombro_d, Vector3(0.0, -0.205 * alto, 0.0))

	_osso("mao_e", _ossos["cotovelo_e"], Vector3(0.0, -0.185 * alto, 0.0))
	_osso("mao_d", _ossos["cotovelo_d"], Vector3(0.0, -0.185 * alto, 0.0))

	var px := 0.082 * largo
	var coxa_e := _osso("coxa_e", quadril, Vector3(-px, -0.055 * alto, 0.0))
	_osso("joelho_e", coxa_e, Vector3(0.0, -0.265 * alto, 0.0))
	var coxa_d := _osso("coxa_d", quadril, Vector3(px, -0.055 * alto, 0.0))
	_osso("joelho_d", coxa_d, Vector3(0.0, -0.265 * alto, 0.0))

	set_meta("alto", alto)
	set_meta("largo", largo)
	set_meta("forma", forma)


func _osso(nome: String, pai: Node3D, deslocamento: Vector3) -> Node3D:
	var n := Node3D.new()
	n.name = nome
	n.position = deslocamento
	pai.add_child(n)
	_ossos[nome] = n
	return n


## --- carne ---

func _vestir_aliado(p: Dictionary) -> void:
	var alto: float = get_meta("alto")
	var largo: float = get_meta("largo")
	var branco := Color.WHITE
	## Quem anda de elmo ganha peça de metal onde os outros levam couro:
	## joelheira, braçadeira e aba de ombreira. É assim que a build aparece
	## no corpo inteiro e não só na cabeça.
	var blindado: bool = String(p.get("chapeu", "faixa")) in ["elmo_crista", "elmo_fechado"]
	var correia := LowPoly.regiao(2, 3)
	var metal := LowPoly.regiao(3, 1)
	var acento := LowPoly.regiao(2, 2)
	var arreio: Rect2 = metal if blindado else correia

	## Cabeça. A face vai na frente, o cabelo em todo o resto — é o mesmo truque
	## de mapeamento que a época usava para gastar uma célula de atlas só.
	var st := LowPoly.abrir()
	## Cabeça quase tão larga quanto os ombros. É o que separa a proporção de
	## RPG tático da de boneco realista, e é o que mantém o rosto visível
	## quando a unidade ocupa poucos pixels.
	LowPoly.caixa(st, Vector3(0.0, 0.128 * alto, 0.0),
		Vector3(0.255, 0.268, 0.245) * alto, LowPoly.regiao(1, 0), branco,
		{"frente": LowPoly.regiao(0, 0)})
	_pendurar("cabeca", st)

	## Torso: afina para a cintura. É o que separa o boneco de blocos de uma
	## pessoa, e custa zero triângulo a mais que uma caixa.
	st = LowPoly.abrir()
	LowPoly.tronco(st, Vector3(0.0, 0.175 * alto, 0.0),
		Vector3(0.30 * largo, 0.36, 0.185) * alto, Vector2(1.18, 1.08),
		LowPoly.regiao(2, 0), branco,
		{"tras": LowPoly.regiao(3, 0), "esq": LowPoly.regiao(3, 1), "dir": LowPoly.regiao(3, 1)})
	## Pescoço. Some quase por completo sob o queixo, mas sem ele a cabeça fica
	## apoiada direto no peito e o boneco perde a articulação toda.
	LowPoly.caixa(st, Vector3(0.0, 0.352 * alto, 0.0),
		Vector3(0.105, 0.05, 0.105) * alto, LowPoly.regiao(0, 0), branco)
	## Gola alta fechando o pescoço. Peça pequena, mas é ela que impede a
	## cabeça de parecer pousada no peito. Quem tem capa já ganha a gola
	## dela em `_capa`, e duas empilhadas viravam um colarinho gordo.
	if not bool(p.get("capa", false)):
		LowPoly.tronco(st, Vector3(0.0, 0.342 * alto, 0.0),
			Vector3(0.20 * largo, 0.075, 0.175) * alto, Vector2(1.14, 1.14),
			arreio, branco)

	## Bandoleira: a correia que atravessa o peito na diagonal. É o detalhe
	## que mais tira o torso do estado de caixa de cor única — a mesma
	## razão de existir no sprite.
	##
	## Feita de blocos em escada, e não de uma chapa inclinada. Chapa saiu
	## primeiro e ficava quase preta: a face visível dela acabava com a
	## normal apontando para dentro do peito, e a luz por vértice só lhe
	## dava o ambiente. Bloco tem as seis faces com normal certa, ganha o
	## sombreado de forma como qualquer outra peça — e diagonal em degrau
	## é exatamente como pixel art desenha diagonal.
	## `zf` tem de cair FORA da face do peito (que está em -0.0925 * alto),
	## senão os blocos afundam no torso e só as quinas aparecem.
	var zf := -0.101 * alto
	var lb := 0.30 * largo * alto
	## Os blocos têm de se sobrepor: com passo maior que o próprio bloco a
	## correia sai picada, lendo como bolsos soltos no peito.
	var passos := 7
	for i in range(passos):
		var t := float(i) / float(passos - 1)
		LowPoly.caixa(st,
			Vector3(lerpf(-lb * 0.40, lb * 0.40, t), lerpf(0.310, 0.062, t) * alto, zf),
			Vector3(0.118 * largo, 0.072, 0.024) * alto, correia, branco)
	## Fecho de metal no meio da correia.
	LowPoly.caixa(st, Vector3(-lb * 0.06, 0.194 * alto, zf - 0.012 * alto),
		Vector3(0.062, 0.062, 0.020) * alto, acento, branco)
	_pendurar("torso", st)

	## Quadril: peça curta em couro, ligando torso e pernas.
	st = LowPoly.abrir()
	LowPoly.caixa(st, Vector3(0.0, 0.015 * alto, 0.0),
		Vector3(0.28 * largo, 0.14, 0.185) * alto, LowPoly.regiao(1, 1), branco)
	## Cinto, com fivela na frente e bolsa no quadril esquerdo. O cinto é a
	## peça que separa tronco de pernas; sem ele os dois viram um bloco só.
	LowPoly.caixa(st, Vector3(0.0, 0.062 * alto, 0.0),
		Vector3(0.30 * largo, 0.058, 0.20) * alto, correia, branco)
	LowPoly.caixa(st, Vector3(0.0, 0.062 * alto, -0.104 * alto),
		Vector3(0.078, 0.052, 0.022) * alto, metal, branco)
	LowPoly.caixa(st, Vector3(-0.16 * largo * alto, 0.0, -0.03 * alto),
		Vector3(0.075, 0.10, 0.062) * alto, LowPoly.regiao(1, 1), branco)
	_pendurar("quadril", st)

	for lado in ["e", "d"]:
		st = LowPoly.abrir()
		## Ombreira: um bloco a mais em cima do braço. É a peça que dá porte à
		## silhueta de longe, e é onde a build fica mais fácil de reconhecer.
		## Ombreira encostada no torso e inclinada para baixo. Grande e reta ela
		## virava uma asa horizontal, com um vão claro entre ela e o peito.
		LowPoly.tronco(st, Vector3(0.0, -0.035 * alto, 0.0),
			Vector3(0.13 * largo, 0.10, 0.15) * alto, Vector2(1.06, 1.06),
			LowPoly.regiao(3, 1), branco)
		## Aba da ombreira: chapa fina por cima do bloco. É a quina dela que
		## desenha o ombro contra o céu — sem aba, a ombreira lê como uma
		## almofada e a silhueta perde o porte.
		LowPoly.caixa(st, Vector3(0.0, 0.018 * alto, 0.0),
			Vector3(0.152 * largo, 0.032, 0.168) * alto, arreio, branco)
		LowPoly.tronco(st, Vector3(0.0, -0.125 * alto, 0.0),
			Vector3(0.118, 0.20, 0.118) * alto, Vector2(0.88, 0.88),
			LowPoly.regiao(0, 1), branco)
		_pendurar("ombro_" + lado, st)

		st = LowPoly.abrir()
		LowPoly.tronco(st, Vector3(0.0, -0.092 * alto, 0.0),
			Vector3(0.102, 0.185, 0.102) * alto, Vector2(0.92, 0.92),
			LowPoly.regiao(0, 1), branco)
		## Braçadeira no punho. Fecha o antebraço e diz onde a manga termina;
		## sem ela a mão nascia direto do tecido.
		LowPoly.caixa(st, Vector3(0.0, -0.156 * alto, 0.0),
			Vector3(0.118, 0.055, 0.118) * alto, arreio, branco)
		_pendurar("cotovelo_" + lado, st)

		## Mão: um cubinho na cor da pele, encaixado no fim do antebraço. O
		## centro em zero é o que fecha a emenda — deslocado, sobrava um vão e a
		## mão parecia solta.
		st = LowPoly.abrir()
		LowPoly.caixa(st, Vector3(0.0, -0.05 * alto, 0.0),
			Vector3(0.118, 0.115, 0.118) * alto, LowPoly.regiao(1, 3), branco)
		_pendurar("mao_" + lado, st)

		st = LowPoly.abrir()
		LowPoly.tronco(st, Vector3(0.0, -0.132 * alto, 0.0),
			Vector3(0.142, 0.265, 0.15) * alto, Vector2(0.86, 0.86),
			LowPoly.regiao(1, 1), branco)
		_pendurar("coxa_" + lado, st)

		## Canela mais a bota. A bota alarga na base: apoio visual, e some o
		## efeito de perna terminando no ar.
		st = LowPoly.abrir()
		LowPoly.tronco(st, Vector3(0.0, -0.112 * alto, 0.0),
			Vector3(0.118, 0.20, 0.122) * alto, Vector2(0.94, 0.94),
			LowPoly.regiao(1, 1), branco)
		## Bota encorpada. Na referência o pé é a peça mais pesada do boneco:
		## é ela que dá a sensação de peso plantado no chão em vez de perna
		## terminando no ar.
		## A bota usava a célula LISO, que é pintada com a cor da ROUPA: o pé
		## saía vermelho debaixo de uma calça marrom e lia como um pedestal
		## sob o boneco. Célula de perna, escurecida por cor de vértice.
		LowPoly.caixa(st, Vector3(0.0, -0.248 * alto, -0.028 * alto),
			Vector3(0.158, 0.098, 0.215) * alto, LowPoly.regiao(1, 1),
			Color(0.62, 0.60, 0.62))
		## Cano da bota: a aba larga onde o couro dobra. É o que faz a perna
		## terminar numa BOTA em vez de terminar num tubo.
		LowPoly.caixa(st, Vector3(0.0, -0.196 * alto, 0.0),
			Vector3(0.142, 0.058, 0.146) * alto, correia, branco)
		if blindado:
			## Joelheira: só em quem é blindado.
			LowPoly.caixa(st, Vector3(0.0, -0.018 * alto, -0.042 * alto),
				Vector3(0.132, 0.088, 0.062) * alto, metal, branco)
		_pendurar("joelho_" + lado, st)

	if bool(p.get("capa", false)):
		_capa(alto, largo)
	_cabeca_equipada(String(p.get("chapeu", "faixa")), alto, largo)
	_arma(String(p.get("arma", "machado")), alto)


## Capa: duas chapas sem espessura, uma por metade das costas, levemente
## abertas. Chapa e não caixa porque capa com volume fica pesada e a época
## resolvia exatamente assim.
func _capa(alto: float, largo: float) -> void:
	var st := LowPoly.abrir()
	var r := LowPoly.regiao(2, 1)
	var z := 0.115 * alto
	var topo := 0.38 * alto
	## A capa parava em -0.30 e, vista de frente, a barra passava por trás
	## dos pés e lia como um pedestal debaixo do boneco. Encurtada, ela para
	## na altura da panturrilha, que é onde capa de personagem em campo
	## isométrico tem de parar para não comer a sombra.
	var base := -0.16 * alto
	var meio := 0.17 * largo * alto
	var abre := 0.30 * largo * alto
	LowPoly.chapa(st,
		Vector3(-meio, base, z + 0.06 * alto),
		Vector3(0.0, base, z + 0.03 * alto),
		Vector3(0.0, topo, z),
		Vector3(-meio * 0.62, topo, z), r, Color.WHITE)
	LowPoly.chapa(st,
		Vector3(0.0, base, z + 0.03 * alto),
		Vector3(meio, base, z + 0.06 * alto),
		Vector3(meio * 0.62, topo, z),
		Vector3(0.0, topo, z), r, Color.WHITE)
	## Gola: a peça que segura a capa no pescoço e fecha a leitura.
	LowPoly.caixa(st, Vector3(0.0, topo, z * 0.5),
		Vector3(abre, 0.06 * alto, 0.10 * alto), LowPoly.regiao(3, 1), Color.WHITE)
	_pendurar("torso", st)


func _cabeca_equipada(tipo: String, alto: float, largo: float) -> void:
	var st := LowPoly.abrir()
	var metal := LowPoly.regiao(3, 1)
	var pano := LowPoly.regiao(2, 1)
	var acento := LowPoly.regiao(2, 2)
	var couro := LowPoly.regiao(1, 1)
	var branco := Color.WHITE
	var y := 0.115 * alto

	match tipo:
		"elmo_crista":
			## Elmo aberto: a testeira desce até a sobrancelha e as laterais
			## descem pela bochecha, mas o rosto fica à mostra. Elmo que cobre a
			## cara apaga o personagem, e foi esse o erro da versão anterior.
			LowPoly.caixa(st, Vector3(0.0, y + 0.10 * alto, 0.0),
				Vector3(0.245, 0.10, 0.235) * alto, metal, branco)
			LowPoly.caixa(st, Vector3(0.0, y + 0.045 * alto, -0.11 * alto),
				Vector3(0.245, 0.045, 0.03) * alto, metal, branco)
			for s: float in [-1.0, 1.0]:
				LowPoly.caixa(st, Vector3(0.112 * alto * s, y - 0.01 * alto, 0.0),
					Vector3(0.03, 0.14, 0.235) * alto, metal, branco)
			## Crista: chapa alta no eixo do crânio.
			LowPoly.chapa(st,
				Vector3(0.0, y + 0.14 * alto, 0.11 * alto),
				Vector3(0.0, y + 0.14 * alto, -0.10 * alto),
				Vector3(0.0, y + 0.245 * alto, -0.04 * alto),
				Vector3(0.0, y + 0.225 * alto, 0.10 * alto), acento, branco)
		"elmo_fechado":
			LowPoly.caixa(st, Vector3(0.0, y + 0.055 * alto, 0.0),
				Vector3(0.25, 0.21, 0.24) * alto, metal, branco)
			## Visor: fenda escura escavada na frente, com brilho de olho dentro.
			LowPoly.caixa(st, Vector3(0.0, y + 0.035 * alto, -0.125 * alto),
				Vector3(0.19, 0.048, 0.015) * alto, LowPoly.regiao(3, 1),
				Color(0.16, 0.16, 0.21))
			## Fio de luz dentro da fenda: sem ele o elmo fechado é uma caixa
			## com um risco preto e o personagem perde o olhar por completo.
			LowPoly.caixa(st, Vector3(0.0, y + 0.035 * alto, -0.129 * alto),
				Vector3(0.15, 0.016, 0.008) * alto, acento, branco)
			LowPoly.ponta(st, Vector3(0.0, y + 0.16 * alto, 0.0),
				Vector2(0.18, 0.18) * alto, 0.09 * alto, acento, branco)
		"capuz":
			## Capuz: cone de pano recuado da testa, para o rosto não sumir.
			LowPoly.tronco(st, Vector3(0.0, y + 0.09 * alto, 0.015 * alto),
				Vector3(0.27, 0.20, 0.26) * alto, Vector2(0.44, 0.44), pano, branco)
			LowPoly.caixa(st, Vector3(0.0, y + 0.085 * alto, -0.10 * alto),
				Vector3(0.26, 0.05, 0.07) * alto, pano, branco)
			for s: float in [-1.0, 1.0]:
				LowPoly.caixa(st, Vector3(0.125 * alto * s, y + 0.02 * alto, 0.02 * alto),
					Vector3(0.035, 0.17, 0.24) * alto, pano, branco)
		"faixa":
			LowPoly.caixa(st, Vector3(0.0, y + 0.075 * alto, 0.0),
				Vector3(0.245, 0.05, 0.23) * alto, acento, branco)
			## Ponta da faixa esvoaçando atrás: movimento sem custo.
			LowPoly.chapa(st,
				Vector3(-0.02 * alto, y + 0.06 * alto, 0.11 * alto),
				Vector3(0.02 * alto, y + 0.06 * alto, 0.11 * alto),
				Vector3(0.05 * alto, y - 0.10 * alto, 0.26 * alto),
				Vector3(-0.01 * alto, y - 0.08 * alto, 0.26 * alto), acento, branco)
		"chapeu_aba":
			LowPoly.caixa(st, Vector3(0.0, y + 0.085 * alto, 0.0),
				Vector3(0.40 * largo, 0.035, 0.38 * largo) * alto, pano, branco)
			LowPoly.tronco(st, Vector3(0.0, y + 0.175 * alto, 0.0),
				Vector3(0.20, 0.18, 0.20) * alto, Vector2(0.62, 0.62), pano, branco)
			LowPoly.caixa(st, Vector3(0.0, y + 0.10 * alto, 0.0),
				Vector3(0.21, 0.04, 0.21) * alto, acento, branco)
		"diadema":
			LowPoly.caixa(st, Vector3(0.0, y + 0.075 * alto, 0.0),
				Vector3(0.25, 0.03, 0.24) * alto, LowPoly.regiao(3, 1), branco)
			LowPoly.ponta(st, Vector3(0.0, y + 0.09 * alto, -0.10 * alto),
				Vector2(0.06, 0.04) * alto, 0.10 * alto, acento, branco)
		"galhada":
			LowPoly.caixa(st, Vector3(0.0, y + 0.08 * alto, 0.01 * alto),
				Vector3(0.24, 0.05, 0.24) * alto, couro, branco)
			for s: float in [-1.0, 1.0]:
				## Galho em duas chapas cruzadas: de qualquer ângulo sobra
				## silhueta, que é o problema de chapa única.
				var base := Vector3(0.09 * alto * s, y + 0.09 * alto, 0.0)
				var pt := base + Vector3(0.09 * alto * s, 0.22 * alto, 0.03 * alto)
				LowPoly.chapa(st, base + Vector3(0.0, 0.0, -0.02 * alto),
					base + Vector3(0.0, 0.0, 0.02 * alto),
					pt + Vector3(0.0, 0.0, 0.02 * alto),
					pt + Vector3(0.0, 0.0, -0.02 * alto), couro, branco)
				LowPoly.chapa(st, base + Vector3(-0.02 * alto, 0.0, 0.0),
					base + Vector3(0.02 * alto, 0.0, 0.0),
					pt + Vector3(0.02 * alto, 0.0, 0.0),
					pt + Vector3(-0.02 * alto, 0.0, 0.0), couro, branco)
		"chapeu_pena":
			LowPoly.tronco(st, Vector3(0.0, y + 0.12 * alto, 0.0),
				Vector3(0.24, 0.14, 0.24) * alto, Vector2(0.82, 0.82), pano, branco)
			LowPoly.caixa(st, Vector3(0.0, y + 0.06 * alto, -0.06 * alto),
				Vector3(0.30 * largo, 0.03, 0.30 * largo) * alto, pano, branco)
			LowPoly.chapa(st,
				Vector3(0.08 * alto, y + 0.15 * alto, 0.04 * alto),
				Vector3(0.10 * alto, y + 0.15 * alto, 0.04 * alto),
				Vector3(0.26 * alto, y + 0.30 * alto, 0.14 * alto),
				Vector3(0.20 * alto, y + 0.31 * alto, 0.14 * alto), acento, branco)
		_:
			LowPoly.caixa(st, Vector3(0.0, y + 0.075 * alto, 0.0),
				Vector3(0.245, 0.045, 0.23) * alto, couro, branco)

	_pendurar("cabeca", st, Vector3.ZERO, ESCALA_CHAPEU)


func _arma(tipo: String, alto: float) -> void:
	var st := LowPoly.abrir()
	var metal := LowPoly.regiao(0, 2)
	var cabo := LowPoly.regiao(1, 2)
	var gema := LowPoly.regiao(2, 2)
	var branco := Color.WHITE
	var mao := "mao_d"

	## Regra de espessura: nada com menos de 0,06 de lado. Abaixo disso a peça
	## ocupa dois ou três pixels na tela do jogo e lê como arame, não como arma.
	## Foi o erro da primeira montagem — os cabos tinham 0,042 e sumiam.
	match tipo:
		"machado":
			## Cabo atravessando a mão e a lâmina como cunha SÓLIDA. Com recorte no
			## meio a peça lia como gancho de açougue: de longe a forma tem que
			## fechar num bloco só.
			LowPoly.caixa(st, Vector3(0.0, -0.13 * alto, 0.0),
				Vector3(0.07, 0.66, 0.07) * alto, cabo, branco)
			LowPoly.caixa(st, Vector3(0.0, 0.155 * alto, 0.0),
				Vector3(0.10, 0.09, 0.10) * alto, metal, branco)
			## Lâmina virada para a FRENTE do personagem (-Z), não para o lado: de
			## costas ou de frente a silhueta tem que mostrar o gume.
			## Lâmina para FORA do corpo (+X é o lado da mão direita). Apontada
			## para a frente ela ficava de topo para a câmera e encolhia num
			## quadradinho; de lado, a cunha inteira aparece.
			LowPoly.tronco(st, Vector3(0.14 * alto, 0.15 * alto, 0.0),
				Vector3(0.26, 0.26, 0.075) * alto, Vector2(0.34, 1.0), metal, branco)
			LowPoly.caixa(st, Vector3(0.0, -0.45 * alto, 0.0),
				Vector3(0.085, 0.07, 0.085) * alto, gema, branco)
		"escudo":
			## Escudo na mão esquerda, espada curta na direita: a build de defesa
			## tem que ser reconhecida antes de o jogador abrir a ficha.
			mao = "mao_e"
			## Face larga para a FRENTE. Na primeira versão o eixo fino era o X e o
			## escudo aparecia de perfil, como uma tábua.
			LowPoly.tronco(st, Vector3(0.0, -0.11 * alto, -0.10 * alto),
				Vector3(0.34, 0.46, 0.07) * alto, Vector2(0.62, 1.0), metal, branco)
			LowPoly.caixa(st, Vector3(0.0, -0.11 * alto, -0.15 * alto),
				Vector3(0.13, 0.13, 0.04) * alto, gema, branco)
			var s2 := LowPoly.abrir()
			LowPoly.caixa(s2, Vector3(0.0, -0.07 * alto, 0.0),
				Vector3(0.065, 0.18, 0.065) * alto, cabo, branco)
			LowPoly.caixa(s2, Vector3(0.0, -0.165 * alto, 0.0),
				Vector3(0.17, 0.04, 0.07) * alto, metal, branco)
			LowPoly.tronco(s2, Vector3(0.0, -0.35 * alto, 0.0),
				Vector3(0.085, 0.34, 0.035) * alto, Vector2(0.30, 1.0), metal, branco)
			_pendurar("mao_d", s2)
		"adagas":
			## Lâmina curta com guarda cruzada e pomo. Sem a guarda a peça lia como
			## vela; a barra transversal é o que diz "isto é uma arma".
			for m in ["mao_e", "mao_d"]:
				var s3 := LowPoly.abrir()
				LowPoly.caixa(s3, Vector3(0.0, -0.06 * alto, 0.0),
					Vector3(0.06, 0.15, 0.06) * alto, cabo, branco)
				LowPoly.caixa(s3, Vector3(0.0, -0.14 * alto, 0.0),
					Vector3(0.17, 0.035, 0.075) * alto, metal, branco)
				LowPoly.tronco(s3, Vector3(0.0, -0.31 * alto, 0.0),
					Vector3(0.08, 0.32, 0.035) * alto, Vector2(0.22, 1.0), metal, branco)
				LowPoly.caixa(s3, Vector3(0.0, 0.03 * alto, 0.0),
					Vector3(0.075, 0.06, 0.075) * alto, gema, branco)
				_pendurar(m, s3)
			return
		"punhos":
			## Sem arma: manopla de couro nas duas mãos. A build de punho precisa de
			## ALGUMA coisa nas mãos, senão parece que esqueceram de equipar.
			for m in ["mao_e", "mao_d"]:
				var s4 := LowPoly.abrir()
				LowPoly.caixa(s4, Vector3(0.0, -0.05 * alto, 0.0),
					Vector3(0.14, 0.15, 0.14) * alto, cabo, branco)
				LowPoly.caixa(s4, Vector3(0.0, -0.05 * alto, -0.075 * alto),
					Vector3(0.125, 0.07, 0.035) * alto, gema, branco)
				## Faixa enrolada subindo pelo antebraço: dá comprimento à peça e
				## fecha a leitura de lutador.
				var s5 := LowPoly.abrir()
				LowPoly.caixa(s5, Vector3(0.0, -0.155 * alto, 0.0),
					Vector3(0.105, 0.09, 0.105) * alto, LowPoly.regiao(2, 1), branco)
				_pendurar(m.replace("mao", "cotovelo"), s5)
				_pendurar(m, s4)
			return
		"cajado_brasa", "cajado_luz", "cajado_torto":
			## `haste` é fração da altura do modelo, não medida de mundo — o `* alto`
			## entra uma vez só, no tamanho da peça.
			var haste := 0.86
			LowPoly.caixa(st, Vector3(0.0, -0.08 * alto, 0.0),
				Vector3(0.068, haste, 0.068) * alto, cabo, branco)
			var topo := Vector3(0.0, (-0.08 + haste * 0.5) * alto, 0.0)
			## Anel de couro logo abaixo da ponta: separa cabo de cabeça e é o que
			## faz o cajado ler como cajado, e não como vara.
			LowPoly.caixa(st, topo - Vector3(0.0, 0.075 * alto, 0.0),
				Vector3(0.10, 0.05, 0.10) * alto, LowPoly.regiao(3, 1), branco)
			if tipo == "cajado_torto":
				## Torto: o galho verga para a frente antes da ponta.
				LowPoly.caixa(st, topo + Vector3(0.0, 0.02 * alto, -0.06 * alto),
					Vector3(0.062, 0.062, 0.17) * alto, cabo, branco)
				topo += Vector3(0.0, 0.045 * alto, -0.12 * alto)
			if tipo == "cajado_luz":
				## Anel aberto em volta da gema: quatro barras, oito faces.
				for a in range(4):
					var ang := float(a) * PI * 0.5
					LowPoly.caixa(st, topo + Vector3(sin(ang) * 0.085 * alto,
						0.025 * alto, cos(ang) * 0.085 * alto),
						Vector3(0.038, 0.17, 0.038) * alto, metal, branco)
			LowPoly.caixa(st, topo + Vector3(0.0, 0.025 * alto, 0.0),
				Vector3(0.125, 0.125, 0.125) * alto, gema, branco)
			LowPoly.ponta(st, topo + Vector3(0.0, 0.088 * alto, 0.0),
				Vector2(0.115, 0.115) * alto, 0.11 * alto, gema, branco)
		"harpa":
			## Moldura em arco, feita de segmentos retos, com as cordas por dentro.
			## A versão anterior era uma grade listrada e não lia como instrumento.
			mao = "mao_e"
			var alturas := [-0.32, -0.17, -0.02, 0.11, 0.20]
			var frentes := [0.03, -0.10, -0.18, -0.22, -0.19]
			LowPoly.caixa(st, Vector3(0.0, -0.11 * alto, 0.035 * alto),
				Vector3(0.075, 0.56, 0.075) * alto, cabo, branco)
			for i in range(alturas.size() - 1):
				var a := Vector3(0.0, float(alturas[i]) * alto, float(frentes[i]) * alto)
				var b := Vector3(0.0, float(alturas[i + 1]) * alto, float(frentes[i + 1]) * alto)
				var d := b - a
				LowPoly.caixa(st, (a + b) * 0.5,
					Vector3(0.07 * alto, d.length(), 0.075 * alto), cabo, branco)
			## Cordas: chapas finas, tingidas pela gema.
			for i in range(4):
				var t := 0.2 + float(i) * 0.2
				var y0 := -0.32 * alto
				var y1 := lerpf(-0.29, 0.18, t) * alto
				var z1 := lerpf(0.0, -0.19, t) * alto
				LowPoly.chapa(st, Vector3(-0.008 * alto, y0, 0.02 * alto),
					Vector3(0.008 * alto, y0, 0.02 * alto),
					Vector3(0.008 * alto, y1, z1),
					Vector3(-0.008 * alto, y1, z1), gema, branco, 0.9)
			var s6 := LowPoly.abrir()
			LowPoly.caixa(s6, Vector3(0.0, -0.06 * alto, 0.0),
				Vector3(0.11, 0.11, 0.11) * alto, cabo, branco)
			_pendurar("mao_d", s6)

	## Inclinação por tipo. Cajado e machado precisam sair de trás do braço;
	## escudo e harpa já ficam de frente e não levam giro.
	var giro := Vector3.ZERO
	match tipo:
		"machado":
			giro = Vector3(0.0, 0.0, 12.0)
		"cajado_brasa", "cajado_luz", "cajado_torto":
			giro = Vector3(7.0, 0.0, 15.0)
	_pendurar(mao, st, giro)


## --- inimigos ---

## Traço de silhueta por família. A `forma` só dá o esqueleto — sem isto,
## Colossos e Guardiões saíam com o mesmo boneco de cor diferente, e no campo
## de batalha não dava para saber contra o que se estava lutando sem clicar.
func _marca_de(chave: String) -> String:
	return chave.replace("inimigo_", "")


func _vestir_inimigo(forma: String, p: Dictionary) -> void:
	var alto: float = get_meta("alto")
	var largo: float = get_meta("largo")
	var branco := Color.WHITE
	var casca := LowPoly.regiao(2, 0)
	var st := LowPoly.abrir()

	LowPoly.caixa(st, Vector3(0.0, 0.115 * alto, 0.0),
		Vector3(0.26, 0.24, 0.24) * alto * largo, LowPoly.regiao(1, 0), branco,
		{"frente": LowPoly.regiao(0, 0)})
	match forma:
		"bruto":
			## Chifres largos: a leitura de "isto bate forte" tem que vir da
			## silhueta, antes de qualquer número no HUD.
			for s: float in [-1.0, 1.0]:
				LowPoly.caixa(st, Vector3(0.16 * alto * largo * s, 0.19 * alto, 0.0),
					Vector3(0.14, 0.05, 0.06) * alto, LowPoly.regiao(3, 1), branco)
		"bicho":
			LowPoly.ponta(st, Vector3(0.0, 0.10 * alto, -0.12 * alto),
				Vector2(0.12, 0.10) * alto, 0.16 * alto, LowPoly.regiao(3, 1), branco)
		"espectro":
			LowPoly.ponta(st, Vector3(0.0, 0.22 * alto, 0.0),
				Vector2(0.16, 0.16) * alto, 0.18 * alto, LowPoly.regiao(2, 2), branco)
	_pendurar("cabeca", st)
	_marca_inimiga(_marca_de(unidade.palette_key), alto, largo)

	st = LowPoly.abrir()
	var escala_topo := Vector2(1.3, 1.2) if forma == "bruto" else Vector2(1.05, 1.05)
	LowPoly.tronco(st, Vector3(0.0, 0.19 * alto, 0.0),
		Vector3(0.40 * largo, 0.42, 0.26) * alto, escala_topo, casca, branco,
		{"tras": LowPoly.regiao(3, 0)})
	_pendurar("torso", st)

	for lado in ["e", "d"]:
		st = LowPoly.abrir()
		LowPoly.tronco(st, Vector3(0.0, -0.13 * alto, 0.0),
			Vector3(0.15 * largo, 0.26, 0.15) * alto, Vector2(0.8, 0.8),
			LowPoly.regiao(0, 1), branco)
		_pendurar("ombro_" + lado, st)
		st = LowPoly.abrir()
		LowPoly.tronco(st, Vector3(0.0, -0.12 * alto, 0.0),
			Vector3(0.13 * largo, 0.24, 0.13) * alto, Vector2(1.15, 1.15),
			LowPoly.regiao(0, 1), branco)
		## Garra: três pontas em vez de mão.
		for i in range(3):
			LowPoly.ponta(st, Vector3((float(i) - 1.0) * 0.05 * alto, -0.24 * alto, 0.0),
				Vector2(0.04, 0.04) * alto, -0.10 * alto, LowPoly.regiao(3, 1), branco)
		_pendurar("cotovelo_" + lado, st)

	if forma == "espectro":
		## Sem perna: uma saia cônica que termina em ponta. É o que faz o
		## espectro flutuar sem precisar de nenhuma animação a mais.
		st = LowPoly.abrir()
		LowPoly.tronco(st, Vector3(0.0, -0.22 * alto, 0.0),
			Vector3(0.40 * largo, 0.50, 0.34) * alto, Vector2(0.16, 0.16),
			LowPoly.regiao(2, 1), branco)
		_pendurar("quadril", st)
		for lado in ["e", "d"]:
			_ossos["coxa_" + lado].visible = false
		return

	st = LowPoly.abrir()
	LowPoly.caixa(st, Vector3(0.0, 0.0, 0.0),
		Vector3(0.36 * largo, 0.16, 0.26) * alto, LowPoly.regiao(2, 1), branco)
	_pendurar("quadril", st)

	for lado in ["e", "d"]:
		st = LowPoly.abrir()
		LowPoly.tronco(st, Vector3(0.0, -0.16 * alto, 0.0),
			Vector3(0.17 * largo, 0.32, 0.18) * alto, Vector2(0.82, 0.82),
			LowPoly.regiao(1, 1), branco)
		_pendurar("coxa_" + lado, st)
		st = LowPoly.abrir()
		LowPoly.tronco(st, Vector3(0.0, -0.14 * alto, 0.0),
			Vector3(0.15 * largo, 0.28, 0.16) * alto, Vector2(1.0, 1.0),
			LowPoly.regiao(1, 1), branco)
		## Pé em garra, virado para a frente.
		for i in range(3):
			LowPoly.ponta(st, Vector3((float(i) - 1.0) * 0.055 * alto,
				-0.28 * alto, -0.09 * alto),
				Vector2(0.05, 0.05) * alto, -0.09 * alto, LowPoly.regiao(3, 1), branco)
		_pendurar("joelho_" + lado, st)


## Peças que só a família tem. Cada uma resolve uma pergunta diferente que o
## jogador faz de longe: isto bate forte? isto voa? isto é feito de pedra?
func _marca_inimiga(marca: String, alto: float, largo: float) -> void:
	var branco := Color.WHITE
	var pedra := LowPoly.regiao(2, 0)
	var casco := LowPoly.regiao(3, 1)
	var brilho := LowPoly.regiao(2, 2)
	var couro := LowPoly.regiao(1, 1)

	match marca:
		"colossos":
			## Blocos de rocha nos ombros e mandíbula pesada. A leitura é massa.
			for lado in ["e", "d"]:
				var st := LowPoly.abrir()
				LowPoly.tronco(st, Vector3(0.0, 0.02 * alto, 0.0),
					Vector3(0.26 * largo, 0.20, 0.24) * alto, Vector2(0.72, 0.72),
					pedra, branco)
				_pendurar("ombro_" + lado, st)
			var sq := LowPoly.abrir()
			LowPoly.caixa(sq, Vector3(0.0, 0.015 * alto, -0.06 * alto),
				Vector3(0.24, 0.08, 0.14) * alto, pedra, branco)
			_pendurar("cabeca", sq)
		"guardioes_de_pedra":
			## Placa no peito com um cristal aceso e uma coroa de lascas. Lê como
			## coisa construída, não nascida — que é o oposto do Colosso.
			var sp := LowPoly.abrir()
			LowPoly.caixa(sp, Vector3(0.0, 0.20 * alto, -0.14 * alto),
				Vector3(0.30 * largo, 0.30, 0.05) * alto, casco, branco)
			LowPoly.caixa(sp, Vector3(0.0, 0.21 * alto, -0.18 * alto),
				Vector3(0.11, 0.11, 0.05) * alto, brilho, branco)
			_pendurar("torso", sp)
			var sc := LowPoly.abrir()
			for i in range(3):
				LowPoly.ponta(sc, Vector3((float(i) - 1.0) * 0.075 * alto,
					0.21 * alto, 0.0), Vector2(0.06, 0.06) * alto,
					0.13 * alto, brilho, branco)
			_pendurar("cabeca", sc)
		"trapaceiros":
			## Corcunda, orelhas compridas e focinho. Silhueta baixa e torta: a
			## leitura é bicho esperto, não bicho forte.
			var sh := LowPoly.abrir()
			LowPoly.tronco(sh, Vector3(0.0, 0.34 * alto, 0.10 * alto),
				Vector3(0.30 * largo, 0.18, 0.22) * alto, Vector2(0.7, 0.7),
				couro, branco)
			_pendurar("torso", sh)
			var so := LowPoly.abrir()
			for lado2 in [-1.0, 1.0]:
				LowPoly.chapa(so,
					Vector3(0.10 * alto * lado2, 0.17 * alto, 0.02 * alto),
					Vector3(0.13 * alto * lado2, 0.17 * alto, 0.02 * alto),
					Vector3(0.26 * alto * lado2, 0.36 * alto, 0.09 * alto),
					Vector3(0.20 * alto * lado2, 0.37 * alto, 0.09 * alto),
					couro, branco)
			LowPoly.caixa(so, Vector3(0.0, 0.06 * alto, -0.15 * alto),
				Vector3(0.10, 0.08, 0.12) * alto, couro, branco)
			_pendurar("cabeca", so)
		"wyrms":
			## Asas nas costas, chifres para a frente e cauda. É a única família
			## que ocupa espaço para os lados: de longe já se sabe qual é.
			var sa := LowPoly.abrir()
			for lado3 in [-1.0, 1.0]:
				var raiz := Vector3(0.12 * alto * lado3, 0.30 * alto, 0.11 * alto)
				LowPoly.chapa(sa, raiz,
					raiz + Vector3(0.30 * alto * lado3, 0.16 * alto, 0.10 * alto),
					raiz + Vector3(0.40 * alto * lado3, -0.14 * alto, 0.20 * alto),
					raiz + Vector3(0.06 * alto * lado3, -0.22 * alto, 0.08 * alto),
					casco, branco, 0.66)
			_pendurar("torso", sa)
			var sch := LowPoly.abrir()
			for lado4 in [-1.0, 1.0]:
				LowPoly.ponta(sch, Vector3(0.09 * alto * lado4, 0.17 * alto, -0.04 * alto),
					Vector2(0.06, 0.06) * alto, 0.17 * alto, casco, branco)
			LowPoly.caixa(sch, Vector3(0.0, 0.05 * alto, -0.16 * alto),
				Vector3(0.12, 0.10, 0.14) * alto, casco, branco)
			_pendurar("cabeca", sch)
			var sr := LowPoly.abrir()
			LowPoly.tronco(sr, Vector3(0.0, -0.02 * alto, 0.30 * alto),
				Vector3(0.12, 0.12, 0.56) * alto, Vector2(0.2, 0.2), casco, branco)
			_pendurar("quadril", sr)
		"ecos", "espiritos", "geleiformes":
			## Coroa flutuante acima da cabeça, sem tocar nela. É o sinal de que
			## a coisa não tem corpo — e é o que separa espectro de armadura.
			var se := LowPoly.abrir()
			for i in range(4):
				var ang := float(i) * PI * 0.5 + PI * 0.25
				LowPoly.caixa(se, Vector3(sin(ang) * 0.13 * alto,
					0.30 * alto, cos(ang) * 0.13 * alto),
					Vector3(0.05, 0.11, 0.05) * alto, brilho, branco)
			_pendurar("cabeca", se)
		"feras_da_mare":
			var sf := LowPoly.abrir()
			LowPoly.chapa(sf,
				Vector3(0.0, 0.06 * alto, 0.12 * alto),
				Vector3(0.0, 0.06 * alto, 0.16 * alto),
				Vector3(0.0, 0.42 * alto, 0.20 * alto),
				Vector3(0.0, 0.40 * alto, 0.10 * alto), casco, branco, 0.7)
			_pendurar("torso", sf)


## `giro` inclina a peça dentro do osso. Serve para arma comprida: pendurada
## reta, a haste fica exatamente atrás do braço e some da silhueta de frente —
## o cajado virava um risco de dois pixels. Inclinada para fora, ela aparece.
func _pendurar(osso: String, st: SurfaceTool, giro := Vector3.ZERO,
		escala := 1.0) -> void:
	var mi := MeshInstance3D.new()
	mi.rotation_degrees = giro
	mi.scale = Vector3.ONE * escala
	mi.mesh = LowPoly.fechar(st)
	mi.material_override = _material
	## Sem sombra projetada: a época não tinha, e o disco no chão já resolve o
	## contato do pé com o tile. Sombra de verdade em modelo desse tamanho vira
	## uma mancha nervosa.
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_ossos[osso].add_child(mi)
	_malhas.append(mi)


## --- poses ---

## Cada pose é um mapa de osso para rotação em graus. O que não estiver listado
## volta para zero — foi de propósito: obriga a pose a ser descrita inteira e
## impede que sobra de uma pose anterior vaze para a seguinte.
const POSES := {
	"parado": {
		"ombro_e": Vector3(0, 0, -7), "ombro_d": Vector3(0, 0, 7),
		"cotovelo_e": Vector3(6, 0, 0), "cotovelo_d": Vector3(6, 0, 0),
	},
	"parado2": {
		"torso": Vector3(-2, 0, 0), "cabeca": Vector3(2, 0, 0),
		"ombro_e": Vector3(-3, 0, -10), "ombro_d": Vector3(-3, 0, 10),
		"cotovelo_e": Vector3(10, 0, 0), "cotovelo_d": Vector3(10, 0, 0),
		"quadril": Vector3(0, 0, 0),
	},
	"andar_a": {
		"torso": Vector3(6, 0, 0), "cabeca": Vector3(-4, 0, 0),
		"coxa_d": Vector3(28, 0, 0), "joelho_d": Vector3(-12, 0, 0),
		"coxa_e": Vector3(-22, 0, 0), "joelho_e": Vector3(26, 0, 0),
		"ombro_d": Vector3(-26, 0, 6), "ombro_e": Vector3(26, 0, -6),
		"cotovelo_d": Vector3(14, 0, 0), "cotovelo_e": Vector3(22, 0, 0),
	},
	"andar_b": {
		"torso": Vector3(6, 0, 0), "cabeca": Vector3(-4, 0, 0),
		"coxa_e": Vector3(28, 0, 0), "joelho_e": Vector3(-12, 0, 0),
		"coxa_d": Vector3(-22, 0, 0), "joelho_d": Vector3(26, 0, 0),
		"ombro_e": Vector3(-26, 0, -6), "ombro_d": Vector3(26, 0, 6),
		"cotovelo_e": Vector3(14, 0, 0), "cotovelo_d": Vector3(22, 0, 0),
	},
	## Ataque: o corpo TORCE. É a torção, e não o braço, que dá peso ao golpe —
	## braço batendo com o tronco parado lê como aceno.
	"ataque": {
		## A torção é o tempero, não o prato. Na primeira versão o tronco girava
		## 26° e o quadril mais 14°: somados, o personagem acabava de perfil e a
		## pose lia como "virando de costas" em vez de golpe. Metade disso, com o
		## braço fazendo mais trabalho, resolve.
		"torso": Vector3(21, 13, 0), "cabeca": Vector3(4, -9, 0),
		"ombro_d": Vector3(80, 0, 16), "cotovelo_d": Vector3(-34, 0, 0),
		"ombro_e": Vector3(-34, 0, -20), "cotovelo_e": Vector3(26, 0, 0),
		"coxa_d": Vector3(24, 0, 0), "joelho_d": Vector3(-12, 0, 0),
		"coxa_e": Vector3(-18, 0, 0), "joelho_e": Vector3(20, 0, 0),
		"quadril": Vector3(0, 7, 0),
	},
	## Conjurar: peito aberto, braços erguidos, olhar para cima.
	"magia": {
		## Braço ERGUIDO, não aberto. O eixo Z gira o membro a partir de -Y, então
		## 74° deixa o braço na horizontal — a pose saía em cruz, que é o gesto
		## errado e ainda por cima o mais feio que existe num boneco articulado.
		## Perto de 150° o braço aponta para cima, ainda inclinado para fora.
		"torso": Vector3(-13, 0, 0), "cabeca": Vector3(-18, 0, 0),
		"ombro_d": Vector3(-14, 0, 152), "cotovelo_d": Vector3(-22, 0, 0),
		"ombro_e": Vector3(-14, 0, -152), "cotovelo_e": Vector3(-22, 0, 0),
		"coxa_d": Vector3(7, 0, 0), "coxa_e": Vector3(-7, 0, 0),
		"joelho_d": Vector3(-5, 0, 0), "joelho_e": Vector3(5, 0, 0),
	},
	## Dano: recua o tronco, cabeça vai junto, joelhos cedem.
	"dano": {
		## Encolher, não abrir. Com os braços afastados do corpo a pose lia como
		## cruz — e, pior, o gesto ficava igual ao de conjurar. Ombro quase
		## colado e cotovelo dobrado para a frente dá o reflexo de proteger o
		## rosto, que é o que se quer ver quando alguém apanha.
		"torso": Vector3(-24, -9, 0), "cabeca": Vector3(-18, 9, 0),
		"ombro_d": Vector3(-46, 0, 9), "ombro_e": Vector3(-46, 0, -9),
		"cotovelo_d": Vector3(72, 0, 0), "cotovelo_e": Vector3(72, 0, 0),
		"coxa_d": Vector3(-14, 0, 0), "joelho_d": Vector3(28, 0, 0),
		"coxa_e": Vector3(-8, 0, 0), "joelho_e": Vector3(22, 0, 0),
		"quadril": Vector3(-6, 0, 0),
	},
	## Vitória: peso numa perna, arma levantada.
	"vitoria": {
		"torso": Vector3(-6, -10, 0), "cabeca": Vector3(-8, 6, 0),
		"ombro_d": Vector3(-16, 0, 143), "cotovelo_d": Vector3(-18, 0, 0),
		"ombro_e": Vector3(8, 0, -14),
		"coxa_e": Vector3(0, 0, -8), "coxa_d": Vector3(-8, 0, 6),
	},
}


func definir_pose(nome: String) -> void:
	_pose = nome if POSES.has(nome) else "parado"
	_alvo.clear()
	var dados: Dictionary = POSES[_pose]
	for osso in _ossos:
		var graus: Vector3 = dados.get(osso, Vector3.ZERO)
		_alvo[osso] = Vector3(deg_to_rad(graus.x), deg_to_rad(graus.y), deg_to_rad(graus.z))


func pose_atual() -> String:
	return _pose


## Interpolação exponencial, independente de taxa de quadros: com `delta` no
## expoente o resultado é o mesmo a 30 ou a 144 fps. Multiplicar direto por
## delta faria a animação mudar de velocidade conforme a máquina.
func _process(delta: float) -> void:
	var t := 1.0 - exp(-VEL_JUNTA * delta)
	for osso in _alvo:
		var n: Node3D = _ossos[osso]
		n.rotation = n.rotation.lerp(_alvo[osso], t)


## Tinta do modelo inteiro. A cena usa isto para o clarão branco de dano e para
## o desbotar da queda — um parâmetro só, um material só.
func tingir(c: Color) -> void:
	if _material != null:
		_material.set_shader_parameter("modulate_color", c)


## Altura útil para ancorar número de dano e efeito. Não é a altura da cabeça:
## um pouco acima dela, para o número não sair de dentro do elmo.
func altura_efeito() -> float:
	return ALTURA * 1.05


func total_de_triangulos() -> int:
	var n := 0
	for m in _malhas:
		if m.mesh != null:
			for s in range(m.mesh.get_surface_count()):
				n += m.mesh.surface_get_array_len(s) / 3
	return n
