class_name SpriteFactory
extends RefCounted

## Desenha os personagens: sprite de campo em várias poses, versão de costas e
## retrato do HUD.
##
## Continua sendo arte gerada, mas não é mais rascunho. O que mudou em relação à
## primeira versão: rampa de cinco tons por material com luz vinda sempre da
## mesma direção, brilho de borda, sombra de contato, e uma pose desenhada por
## momento do combate em vez de uma figura só que era empurrada de um lado para
## o outro. Cada build ganhou também um adereço de cabeça e um manto próprios,
## porque num sprite deste tamanho quem identifica a função à distância é a
## SILHUETA, não a cor da roupa.
##
## Arte encomendada continua tendo prioridade: um PNG em `res://art/units/`
## com o nome do personagem (`Brenna.png`) ou da build (`vanguarda.png`)
## substitui o desenho gerado sem exigir mudança nenhuma de código.

const PASTA_ARTE := "res://art/units/"
const PASTA_RETRATO := "res://art/portraits/"

## Tela do sprite de campo. Maior que a primeira versão (era 32x40): abaixo
## disso não cabia adereço de cabeça legível junto com arma legível.
const L := 48
const A := 56
## Linha em que os pés encostam.
const CHAO := 52

const RL := 48
const RA := 48

static var _cache: Dictionary = {}


## As poses. Cada uma é um conjunto de deslocamentos aplicados às mesmas peças —
## é assim que o personagem continua sendo o mesmo em todas elas.
const POSES := {
	"parado":  {"corpo": 0, "cabeca": 0, "inclina": 0.0, "braco_f": 0, "braco_t": 0,
				"perna_a": 0, "perna_b": 0, "arma": 0.0, "arma_y": 0, "lado": 0.0},
	"parado2": {"corpo": -1, "cabeca": 0, "inclina": 0.0, "braco_f": -1, "braco_t": -1,
				"perna_a": 0, "perna_b": 0, "arma": -4.0, "arma_y": -1, "lado": 0.0},
	## Caminhada: alem das pernas, o corpo inteiro balanca de lado. Metade do
	## elenco usa manto comprido e as pernas mal aparecem — sem o balanco lateral
	## a caminhada deles seria invisivel.
	"andar_a": {"corpo": -2, "cabeca": 0, "inclina": 2.0, "braco_f": -4, "braco_t": 4,
				"perna_a": -4, "perna_b": 4, "arma": 10.0, "arma_y": -1, "lado": -1.0},
	"andar_b": {"corpo": 0, "cabeca": 1, "inclina": -2.0, "braco_f": 4, "braco_t": -4,
				"perna_a": 4, "perna_b": -4, "arma": -10.0, "arma_y": 1, "lado": 1.0},
	## Ataque: peso todo a frente, arma ja descendo por cima.
	"ataque":  {"corpo": 0, "cabeca": 2, "inclina": 7.0, "braco_f": -11, "braco_t": 5,
				"perna_a": -5, "perna_b": 5, "arma": -72.0, "arma_y": -6, "lado": 2.0},
	## Conjurar: corpo aberto para tras, bracos e arma no alto.
	"magia":   {"corpo": -3, "cabeca": -3, "inclina": -3.0, "braco_f": -14, "braco_t": -12,
				"perna_a": -1, "perna_b": 1, "arma": 26.0, "arma_y": -14, "lado": 0.0},
	## Apanhar: tronco jogado para tras, bracos soltos, cabeca caida.
	"dano":    {"corpo": 2, "cabeca": 3, "inclina": -8.0, "braco_f": 6, "braco_t": 7,
				"perna_a": 2, "perna_b": -2, "arma": 40.0, "arma_y": 4, "lado": -2.0},
}

## Paleta e adereços por build. `chapeu` e `manto` são o que dá silhueta;
## `arma` é o segundo sinal de leitura, a alguma distância.
const PALETAS := {
	"aco": {
		"pele": Color(0.86, 0.68, 0.53), "cabelo": Color(0.36, 0.20, 0.12),
		"roupa": Color(0.66, 0.22, 0.20), "acento": Color(0.90, 0.72, 0.30),
		"couro": Color(0.42, 0.27, 0.18), "metal": Color(0.74, 0.77, 0.82),
		"manto": Color(0.52, 0.16, 0.16),
		"chapeu": "elmo_crista", "arma": "machado", "capa": true,
	},
	"ferro": {
		"pele": Color(0.80, 0.62, 0.48), "cabelo": Color(0.24, 0.20, 0.18),
		"roupa": Color(0.33, 0.39, 0.50), "acento": Color(0.72, 0.75, 0.80),
		"couro": Color(0.32, 0.28, 0.26), "metal": Color(0.62, 0.66, 0.72),
		"manto": Color(0.24, 0.30, 0.42),
		"chapeu": "elmo_fechado", "arma": "escudo", "capa": false,
	},
	"sombra": {
		"pele": Color(0.78, 0.61, 0.50), "cabelo": Color(0.15, 0.13, 0.20),
		"roupa": Color(0.24, 0.21, 0.33), "acento": Color(0.56, 0.42, 0.78),
		"couro": Color(0.30, 0.24, 0.28), "metal": Color(0.80, 0.83, 0.90),
		"manto": Color(0.18, 0.15, 0.26),
		"chapeu": "capuz", "arma": "adagas", "capa": true,
	},
	"linho": {
		"pele": Color(0.84, 0.65, 0.49), "cabelo": Color(0.18, 0.15, 0.13),
		"roupa": Color(0.88, 0.85, 0.76), "acento": Color(0.82, 0.44, 0.22),
		"couro": Color(0.55, 0.36, 0.22), "metal": Color(0.80, 0.78, 0.72),
		"manto": Color(0.80, 0.40, 0.20),
		"chapeu": "faixa", "arma": "punhos", "capa": false,
	},
	"brasa": {
		"pele": Color(0.87, 0.70, 0.57), "cabelo": Color(0.64, 0.26, 0.15),
		"roupa": Color(0.55, 0.20, 0.20), "acento": Color(0.97, 0.62, 0.24),
		"couro": Color(0.38, 0.22, 0.18), "metal": Color(0.90, 0.74, 0.40),
		"manto": Color(0.42, 0.15, 0.16),
		"chapeu": "chapeu_aba", "arma": "cajado_brasa", "capa": true,
	},
	"luz": {
		"pele": Color(0.89, 0.73, 0.60), "cabelo": Color(0.82, 0.71, 0.44),
		"roupa": Color(0.92, 0.90, 0.84), "acento": Color(0.50, 0.78, 0.70),
		"couro": Color(0.66, 0.58, 0.40), "metal": Color(0.90, 0.82, 0.52),
		"manto": Color(0.72, 0.86, 0.82),
		"chapeu": "diadema", "arma": "cajado_luz", "capa": true,
	},
	"terra": {
		"pele": Color(0.76, 0.59, 0.44), "cabelo": Color(0.30, 0.23, 0.15),
		"roupa": Color(0.44, 0.42, 0.28), "acento": Color(0.68, 0.55, 0.28),
		"couro": Color(0.36, 0.28, 0.18), "metal": Color(0.60, 0.56, 0.44),
		"manto": Color(0.32, 0.34, 0.22),
		"chapeu": "galhada", "arma": "cajado_torto", "capa": true,
	},
	"seda": {
		"pele": Color(0.86, 0.69, 0.56), "cabelo": Color(0.48, 0.30, 0.17),
		"roupa": Color(0.28, 0.44, 0.62), "acento": Color(0.86, 0.82, 0.90),
		"couro": Color(0.44, 0.30, 0.20), "metal": Color(0.84, 0.80, 0.66),
		"manto": Color(0.22, 0.36, 0.54),
		"chapeu": "chapeu_pena", "arma": "harpa", "capa": true,
	},
}

## Criaturas. A silhueta é o que separa os dois lados antes de qualquer cor.
const PALETAS_INIMIGO := {
	"inimigo_ecos":               {"corpo": Color(0.40, 0.45, 0.74), "borda": Color(0.70, 0.78, 0.98), "forma": "espectro", "olho": Color(0.96, 0.98, 1.00)},
	"inimigo_espiritos":          {"corpo": Color(0.36, 0.60, 0.70), "borda": Color(0.72, 0.92, 0.98), "forma": "espectro", "olho": Color(0.90, 1.00, 1.00)},
	"inimigo_geleiformes":        {"corpo": Color(0.44, 0.68, 0.78), "borda": Color(0.82, 0.96, 1.00), "forma": "espectro", "olho": Color(1.00, 1.00, 1.00)},
	"inimigo_colossos":           {"corpo": Color(0.46, 0.40, 0.32), "borda": Color(0.70, 0.62, 0.46), "forma": "bruto", "olho": Color(0.99, 0.82, 0.32)},
	"inimigo_guardioes_de_pedra": {"corpo": Color(0.50, 0.49, 0.45), "borda": Color(0.72, 0.70, 0.63), "forma": "bruto", "olho": Color(0.70, 0.95, 0.85)},
	"inimigo_trapaceiros":        {"corpo": Color(0.56, 0.42, 0.24), "borda": Color(0.84, 0.68, 0.36), "forma": "bicho", "olho": Color(0.99, 0.76, 0.28)},
	"inimigo_wyrms":              {"corpo": Color(0.54, 0.25, 0.22), "borda": Color(0.90, 0.50, 0.28), "forma": "bicho", "olho": Color(1.00, 0.86, 0.36)},
	"inimigo_feras_da_mare":      {"corpo": Color(0.28, 0.52, 0.50), "borda": Color(0.60, 0.88, 0.80), "forma": "bicho", "olho": Color(0.86, 1.00, 0.92)},
}


## --- Entrada ---

static func sprite(u: TacticalUnit, pose := "parado", costas := false) -> Texture2D:
	var chave := "s_%s_%s_%s_%s" % [u.unit_name, u.palette_key, pose, str(costas)]
	if _cache.has(chave):
		return _cache[chave]

	## Arte pronta substitui só a pose parada; poses geradas continuam valendo
	## até haver uma folha de sprites de verdade para ler.
	if pose == "parado":
		var externo := _procurar_png(PASTA_ARTE, u.unit_name, u.palette_key)
		if externo != null:
			_cache[chave] = externo
			return externo

	var img := Image.create(L, A, false, Image.FORMAT_RGBA8)
	img.fill(Pixel.TRANSPARENTE)
	if u.is_ally:
		_pessoa(img, u, POSES.get(pose, POSES["parado"]), costas)
	else:
		_criatura(img, u, POSES.get(pose, POSES["parado"]), costas)

	Pixel.contornar(img)
	Pixel.realce(img, 0.28)
	Pixel.assentar(img, 4, 0.26)
	var t := ImageTexture.create_from_image(img)
	_cache[chave] = t
	return t


static func retrato(u: TacticalUnit) -> Texture2D:
	var chave := "r_%s_%s" % [u.unit_name, u.palette_key]
	if _cache.has(chave):
		return _cache[chave]
	var externo := _procurar_png(PASTA_RETRATO, u.unit_name, u.palette_key)
	if externo != null:
		_cache[chave] = externo
		return externo

	var img := Image.create(RL, RA, false, Image.FORMAT_RGBA8)
	img.fill(Pixel.TRANSPARENTE)
	if u.is_ally:
		_busto(img, u)
	else:
		_busto_criatura(img, u)
	Pixel.contornar(img)
	Pixel.realce(img, 0.4)
	var t := ImageTexture.create_from_image(img)
	_cache[chave] = t
	return t


static func _procurar_png(pasta: String, nome: String, build: String) -> Texture2D:
	for candidato: String in [nome, build]:
		var caminho := pasta + candidato + ".png"
		if ResourceLoader.exists(caminho):
			return load(caminho) as Texture2D
	return null


## --- Pessoa ---

## Ordem de desenho: o que está atrás primeiro. Manto, braço de trás, pernas,
## tronco, braço da frente, cabeça, adereço. Trocar essa ordem é o jeito mais
## rápido de fazer um sprite parecer recortado.
static func _pessoa(img: Image, u: TacticalUnit, pose: Dictionary, costas: bool) -> void:
	var p: Dictionary = PALETAS.get(u.palette_key, PALETAS["aco"])
	var v := u.visual_seed
	var cx := 24.0

	## Variação por pessoa: tom de pele e de cabelo. Pequena de propósito — a
	## build é que precisa ser reconhecível, não o indivíduo.
	var pele: Color = (p["pele"] as Color).lightened(((v % 5) - 2) * 0.045)
	var cabelo: Color = (p["cabelo"] as Color).lightened(float((v / 5) % 4) * 0.05)
	var roupa: Color = p["roupa"]
	var acento: Color = p["acento"]
	var couro: Color = p["couro"]
	var metal: Color = p["metal"]

	var dy := int(pose["corpo"])
	var inclina: float = pose["inclina"]
	## Balanco lateral do corpo inteiro, somado ao centro.
	cx += float(pose.get("lado", 0.0))

	## Manto por trás, quando a build tem. É ele que engrossa a silhueta e faz o
	## personagem ocupar espaço em campo.
	if bool(p.get("capa", false)):
		_manto(img, cx + inclina * 0.5, 28 + dy, p["manto"], costas, int(pose["braco_t"]))

	## Braço de trás
	var ombro_y := 31 + dy
	_braco(img, cx - 9.0 + inclina, ombro_y, int(pose["braco_t"]), roupa, pele, costas)

	## Pernas
	var perna_topo := 41 + dy
	Pixel.tubo(img, int(cx) - 7, perna_topo + int(pose["perna_a"]), 5, CHAO - perna_topo - int(pose["perna_a"]), couro)
	Pixel.tubo(img, int(cx) + 2, perna_topo + int(pose["perna_b"]), 5, CHAO - perna_topo - int(pose["perna_b"]), couro)
	## Botas
	Pixel.tubo(img, int(cx) - 8, CHAO - 3 + int(pose["perna_a"]), 7, 4, couro.darkened(0.35))
	Pixel.tubo(img, int(cx) + 1, CHAO - 3 + int(pose["perna_b"]), 7, 4, couro.darkened(0.35))

	## Tronco
	Pixel.tronco(img, cx + inclina * 0.5, 29 + dy, 43 + dy, 7.5, 9.0, roupa, inclina * 0.06)
	## Cinta de acento na altura da cintura: o toque de cor que identifica a
	## build mesmo quando o personagem está de costas.
	Pixel.ret(img, int(cx) - 9, 39 + dy, 18, 3, acento.darkened(0.12))
	Pixel.ret(img, int(cx) - 9, 39 + dy, 18, 1, acento.lightened(0.25))

	if not costas:
		## Peitoral: uma faixa vertical clara dá centro ao tronco.
		Pixel.ret(img, int(cx) - 2, 30 + dy, 4, 9, roupa.lightened(0.18))

	## Ombreiras
	Pixel.esfera(img, cx - 9.0 + inclina, ombro_y - 1.0, 4.6, 4.0, metal if p["chapeu"] in ["elmo_crista", "elmo_fechado"] else roupa.lightened(0.10))
	Pixel.esfera(img, cx + 9.0 + inclina, ombro_y - 1.0, 4.6, 4.0, metal if p["chapeu"] in ["elmo_crista", "elmo_fechado"] else roupa.lightened(0.10))

	## Cabeça
	var cab_x := cx + inclina
	var cab_y := 18.0 + float(dy + int(pose["cabeca"]))
	_cabeca(img, cab_x, cab_y, pele, cabelo, costas)
	_adereco(img, cab_x, cab_y, String(p["chapeu"]), p, costas)

	## Braço da frente e arma, por último: são o que passa por cima de tudo.
	_braco(img, cx + 9.0 + inclina, ombro_y, int(pose["braco_f"]), roupa, pele, costas)
	_arma(img, String(p["arma"]), cx + 11.0 + inclina, float(ombro_y + 4 + int(pose["arma_y"])),
		float(pose["arma"]), metal, couro, acento)


static func _cabeca(img: Image, cx: float, cy: float, pele: Color, cabelo: Color, costas: bool) -> void:
	Pixel.esfera(img, cx, cy, 10.0, 10.5, pele)
	## Orelhas
	Pixel.esfera(img, cx - 10.0, cy + 1.0, 2.0, 2.6, pele.darkened(0.06))
	Pixel.esfera(img, cx + 10.0, cy + 1.0, 2.0, 2.6, pele.lightened(0.05))

	if costas:
		## De costas, o cabelo cobre quase tudo. É a diferença mais barata e
		## mais eficaz entre as duas vistas — sem rosto, a direção fica óbvia.
		Pixel.esfera(img, cx, cy - 0.5, 10.2, 10.0, cabelo)
		Pixel.esfera(img, cx, cy + 4.0, 8.0, 6.0, cabelo.darkened(0.10))
		return

	## Calota de cabelo com franja irregular.
	Pixel.esfera(img, cx, cy - 3.5, 10.2, 7.5, cabelo)
	Pixel.ret(img, int(cx) - 10, int(cy) - 4, 4, 6, cabelo.darkened(0.08))
	Pixel.ret(img, int(cx) + 6, int(cy) - 4, 4, 4, cabelo.darkened(0.04))

	## Olhos: branco, íris e um pixel de brilho. Três pixels por olho é o
	## máximo que esta escala aguenta sem virar borrão.
	Pixel.ret(img, int(cx) - 6, int(cy) + 1, 4, 4, Color(0.98, 0.98, 1.0))
	Pixel.ret(img, int(cx) + 2, int(cy) + 1, 4, 4, Color(0.98, 0.98, 1.0))
	Pixel.ret(img, int(cx) - 5, int(cy) + 2, 2, 3, Pixel.CONTORNO)
	Pixel.ret(img, int(cx) + 3, int(cy) + 2, 2, 3, Pixel.CONTORNO)
	Pixel.px(img, int(cx) - 5, int(cy) + 2, Color(0.85, 0.92, 1.0))
	Pixel.px(img, int(cx) + 3, int(cy) + 2, Color(0.85, 0.92, 1.0))
	## Sobrancelhas: um pixel de altura muda a expressão inteira.
	Pixel.ret(img, int(cx) - 6, int(cy) - 1, 4, 1, cabelo.darkened(0.25))
	Pixel.ret(img, int(cx) + 2, int(cy) - 1, 4, 1, cabelo.darkened(0.25))
	## Boca
	Pixel.ret(img, int(cx) - 1, int(cy) + 7, 3, 1, pele.darkened(0.35))


## Adereço de cabeça. É a peça que dá silhueta — o que se reconhece de longe.
static func _adereco(img: Image, cx: float, cy: float, tipo: String, p: Dictionary, costas: bool) -> void:
	var metal: Color = p["metal"]
	var acento: Color = p["acento"]
	var manto: Color = p["manto"]
	match tipo:
		"elmo_crista":
			## Elmo ABERTO: calota alta e protetores laterais, com o rosto a
			## mostra. Fechado, os olhos sumiam — e a Vanguarda e o personagem
			## que mais aparece em campo; precisa haver alguem ali dentro.
			Pixel.esfera(img, cx, cy - 6.5, 10.4, 5.6, metal)
			Pixel.ret(img, int(cx) - 11, int(cy) - 5, 22, 2, metal.darkened(0.22))
			Pixel.chapa(img, cx - 9.5, cy + 1.0, 2.6, 5.0, metal.darkened(0.10))
			Pixel.chapa(img, cx + 9.5, cy + 1.0, 2.6, 5.0, metal.lightened(0.04))
			## Crista: a linha vertical que cresce a silhueta para cima.
			for i in range(9):
				var h := 7 - absi(i - 4)
				Pixel.ret(img, int(cx) - 4 + i, int(cy) - 13 - h, 1, h + 3, acento)
		"elmo_fechado":
			Pixel.esfera(img, cx, cy - 1.0, 10.4, 9.5, metal)
			if not costas:
				## Visor: duas fendas escuras. Sem rosto, o Baluarte lê como
				## parede — que é exatamente a função dele.
				Pixel.ret(img, int(cx) - 7, int(cy) + 1, 5, 2, Pixel.CONTORNO)
				Pixel.ret(img, int(cx) + 2, int(cy) + 1, 5, 2, Pixel.CONTORNO)
				Pixel.ret(img, int(cx) - 1, int(cy) - 2, 2, 8, metal.darkened(0.28))
		"capuz":
			Pixel.esfera(img, cx, cy - 2.5, 11.6, 10.0, manto)
			if not costas:
				## O capuz projeta sombra e come a testa: só a parte de baixo do
				## rosto aparece. É a leitura de "encapuzado".
				## Sombra do capuz so ate a altura da testa. Descendo mais, ela
				## apagava os olhos e a Lamina virava um vulto sem leitura.
				Pixel.esfera(img, cx, cy - 6.0, 9.4, 4.6, manto.darkened(0.30))
			Pixel.chapa(img, cx - 9.0, cy + 7.0, 4.0, 5.0, manto.darkened(0.12))
			Pixel.chapa(img, cx + 9.0, cy + 7.0, 4.0, 5.0, manto.darkened(0.05))
		"faixa":
			Pixel.ret(img, int(cx) - 11, int(cy) - 4, 22, 3, acento)
			Pixel.ret(img, int(cx) - 11, int(cy) - 4, 22, 1, acento.lightened(0.3))
			## Pontas da faixa esvoaçando atrás.
			Pixel.linha(img, Vector2(cx - 11, cy - 3), Vector2(cx - 17, cy + 3), 2.0, acento.darkened(0.12))
			Pixel.linha(img, Vector2(cx - 11, cy - 3), Vector2(cx - 16, cy + 7), 2.0, acento.darkened(0.2))
		"chapeu_aba":
			## Aba larga: a silhueta mais reconhecível da lista, de qualquer ângulo.
			Pixel.chapa(img, cx, cy - 4.0, 17.0, 4.2, manto)
			Pixel.esfera(img, cx, cy - 9.0, 7.5, 7.0, manto.lightened(0.06))
			Pixel.ret(img, int(cx) - 8, int(cy) - 6, 16, 2, acento)
			if not costas:
				Pixel.esfera(img, cx, cy - 2.0, 9.6, 3.4, manto.darkened(0.40))
		"diadema":
			Pixel.ret(img, int(cx) - 9, int(cy) - 6, 18, 2, p["metal"])
			Pixel.esfera(img, cx, cy - 7.5, 2.6, 2.6, acento)
			## Véu caindo dos lados.
			Pixel.chapa(img, cx - 10.0, cy + 6.0, 3.6, 7.0, manto)
			Pixel.chapa(img, cx + 10.0, cy + 6.0, 3.6, 7.0, manto.lightened(0.06))
		"galhada":
			## Galhada: silhueta irregular que ninguém confunde com chapéu.
			Pixel.esfera(img, cx, cy - 4.0, 10.4, 6.4, manto.darkened(0.10))
			for lado in [-1.0, 1.0]:
				var base := Vector2(cx + 7.0 * lado, cy - 8.0)
				Pixel.linha(img, base, base + Vector2(5.0 * lado, -8.0), 2.0, p["couro"].lightened(0.25))
				Pixel.linha(img, base + Vector2(2.5 * lado, -4.0), base + Vector2(8.0 * lado, -4.0), 2.0, p["couro"].lightened(0.15))
				Pixel.linha(img, base + Vector2(4.0 * lado, -6.5), base + Vector2(9.0 * lado, -9.0), 2.0, p["couro"].lightened(0.2))
		"chapeu_pena":
			Pixel.chapa(img, cx, cy - 5.0, 11.5, 3.4, manto)
			Pixel.esfera(img, cx, cy - 8.0, 8.0, 5.0, manto.lightened(0.08))
			Pixel.ret(img, int(cx) - 8, int(cy) - 7, 16, 2, acento)
			## Pena longa inclinada para trás.
			Pixel.linha(img, Vector2(cx + 7, cy - 9), Vector2(cx + 16, cy - 20), 2.0, acento)
			Pixel.linha(img, Vector2(cx + 10, cy - 13), Vector2(cx + 14, cy - 18), 3.0, acento.lightened(0.2))
		_:
			Pixel.esfera(img, cx, cy - 4.0, 10.2, 7.0, p["cabelo"])


static func _braco(img: Image, x: float, y: int, dy: int, roupa: Color, pele: Color, _costas: bool) -> void:
	Pixel.tubo(img, int(x) - 2, y + maxi(dy, -6), 5, 9, roupa.darkened(0.10))
	## Mão, na ponta do braço.
	Pixel.esfera(img, x, float(y + maxi(dy, -6) + 10), 3.0, 3.0, pele)


## Manto atrás do corpo, com barra irregular. A irregularidade é o que impede
## que ele leia como retângulo de pano.
static func _manto(img: Image, cx: float, topo: int, cor: Color, costas: bool, balanco: int) -> void:
	var largura := 13.0 if costas else 11.0
	Pixel.tronco(img, cx, topo, CHAO - 2, largura * 0.62, largura, cor, -0.25)
	## Barra recortada
	for i in range(6):
		var x := int(cx - largura) + i * int(largura * 2.0 / 6.0)
		var h := 2 + ((i * 5 + balanco + 7) % 4)
		Pixel.ret(img, x, CHAO - 2, int(largura * 2.0 / 6.0) + 1, h, cor.darkened(0.18))


static func _arma(img: Image, tipo: String, x: float, y: float, ang: float,
		metal: Color, couro: Color, acento: Color) -> void:
	var r := deg_to_rad(ang)
	## Eixo do cabo, girado pela pose. Uma arma que não acompanha o corpo é o
	## detalhe que mais denuncia sprite montado em pedaços.
	var dir := Vector2(sin(r), -cos(r))
	var punho := Vector2(x, y)

	match tipo:
		"machado":
			var topo := punho + dir * 20.0
			Pixel.linha(img, punho - dir * 5.0, topo, 3.0, couro)
			## Cabeca em cunha: duas chapas encostadas, a de fora maior. A versao
			## anterior abria um vazio no meio da lamina e o resultado lia como
			## gancho de acougue.
			var lamina := punho + dir * 17.0
			var lado := Vector2(dir.y, -dir.x)
			Pixel.chapa(img, lamina.x + lado.x * 2.5, lamina.y + lado.y * 2.5, 4.0, 6.5, metal.darkened(0.10), 0.1)
			Pixel.chapa(img, lamina.x + lado.x * 5.5, lamina.y + lado.y * 5.5, 3.2, 7.5, metal, 0.35)
			Pixel.linha(img, lamina + lado * 7.5 - dir * 5.0, lamina + lado * 7.5 + dir * 5.0, 2.0, metal.lightened(0.30))
			Pixel.esfera(img, punho.x, punho.y, 2.4, 2.4, acento)
		"escudo":
			Pixel.esfera(img, x + 3.0, y + 5.0, 8.0, 10.0, metal)
			Pixel.esfera(img, x + 3.0, y + 5.0, 5.0, 6.6, metal.darkened(0.14))
			Pixel.esfera(img, x + 3.0, y + 5.0, 2.6, 2.6, acento)
		"adagas":
			## Guarda cruzada e pomo. Sem esses dois detalhes a lamina fina lia
			## como vela acesa, que foi o que aconteceu na primeira versao.
			var lado_d := Vector2(dir.y, -dir.x)
			var ponta := punho + dir * 12.0
			Pixel.linha(img, punho + dir * 2.0, ponta, 2.0, metal)
			Pixel.linha(img, ponta - dir * 3.0, ponta, 1.0, metal.lightened(0.4))
			Pixel.linha(img, punho + dir * 2.0 - lado_d * 3.0, punho + dir * 2.0 + lado_d * 3.0, 2.0, acento)
			Pixel.esfera(img, punho.x, punho.y, 2.0, 2.0, acento.darkened(0.15))
			## A segunda adaga, na outra mao, apontando para baixo.
			var p2 := punho + Vector2(-21.0, 3.0)
			Pixel.linha(img, p2, p2 + Vector2(0.0, 10.0), 2.0, metal.darkened(0.08))
			Pixel.linha(img, p2 - Vector2(3.0, 0.0), p2 + Vector2(3.0, 0.0), 2.0, acento)
		"punhos":
			## Sem arma: ataduras nas mãos. A ausência também é leitura.
			Pixel.esfera(img, x - 1.0, y + 8.0, 4.0, 4.0, acento)
			Pixel.ret(img, int(x) - 4, int(y) + 5, 8, 2, acento.lightened(0.2))
		"cajado_brasa", "cajado_luz", "cajado_torto":
			var alto := punho + dir * 24.0
			if tipo == "cajado_torto":
				## Nó no meio: o cajado do Raiz é galho, não bastão torneado.
				var meio := punho + dir * 12.0
				Pixel.linha(img, punho - dir * 6.0, meio, 3.0, couro)
				Pixel.linha(img, meio, alto + Vector2(2.0, 0.0), 3.0, couro.lightened(0.08))
				Pixel.esfera(img, meio.x + 2.0, meio.y, 2.4, 2.4, couro.darkened(0.2))
			else:
				Pixel.linha(img, punho - dir * 6.0, alto, 3.0, couro)
			## Pomo: a fonte de luz da build.
			Pixel.esfera(img, alto.x, alto.y, 4.2, 4.2, acento)
			Pixel.esfera(img, alto.x + 1.0, alto.y - 1.0, 2.0, 2.0, acento.lightened(0.45))
		"harpa":
			## Coluna reta mais moldura em arco: e o arco que faz reconhecer o
			## instrumento. Retangulo com riscas dentro lia como grade.
			var topo_h := punho + dir * 15.0
			Pixel.linha(img, punho, topo_h, 3.0, couro)
			for i in range(9):
				var t := float(i) / 8.0
				var arco: Vector2 = punho.lerp(topo_h, t) + Vector2(sin(t * PI) * 8.0, 0.0)
				Pixel.esfera(img, arco.x, arco.y, 1.6, 1.6, couro.lightened(0.14))
			for i in range(4):
				var t2 := 0.25 + float(i) * 0.16
				var de: Vector2 = punho.lerp(topo_h, t2)
				Pixel.linha(img, de, de + Vector2(sin(t2 * PI) * 7.0, 0.0), 1.0, acento)
		_:
			pass


## --- Criaturas ---

static func _criatura(img: Image, u: TacticalUnit, pose: Dictionary, costas: bool) -> void:
	var p: Dictionary = PALETAS_INIMIGO.get(u.palette_key, PALETAS_INIMIGO["inimigo_ecos"])
	var corpo: Color = p["corpo"]
	var borda: Color = p["borda"]
	var olho: Color = p["olho"]
	var v := u.visual_seed
	var cx := 24.0
	var dy := float(pose["corpo"])
	var inc: float = pose["inclina"]

	match String(p["forma"]):
		"espectro":
			## Sem pernas: o corpo termina em franjas. Flutua.
			for i in range(6):
				var fx := 10 + i * 5
				var h := 10 + ((v / (i + 2)) % 8)
				Pixel.tubo(img, fx, int(34 + dy), 4, h, corpo.darkened(0.16 + float(i % 3) * 0.05))
			Pixel.esfera(img, cx + inc, 24.0 + dy, 13.0, 14.0, corpo)
			Pixel.esfera(img, cx + inc, 18.0 + dy, 9.5, 8.0, borda.darkened(0.06))
			## Nucleo por dentro: o Eco e um som preso, nao uma bolha lisa.
			Pixel.esfera(img, cx + inc, 27.0 + dy, 5.0, 6.0, borda.lightened(0.18))
			Pixel.esfera(img, cx + inc, 27.0 + dy, 2.4, 3.2, Color(0.96, 0.98, 1.0))
			if not costas:
				Pixel.esfera(img, cx - 5.0 + inc, 21.0 + dy, 2.8, 3.4, olho)
				Pixel.esfera(img, cx + 5.0 + inc, 21.0 + dy, 2.8, 3.4, olho)
				Pixel.px(img, int(cx - 5 + inc), int(22 + dy), Pixel.CONTORNO)
				Pixel.px(img, int(cx + 5 + inc), int(22 + dy), Pixel.CONTORNO)
		"bruto":
			## Ombros largos, pernas curtas e grossas: peso.
			Pixel.tubo(img, 12, int(42 + dy), 8, 10, corpo.darkened(0.28))
			Pixel.tubo(img, 28, int(42 + dy), 8, 10, corpo.darkened(0.28))
			Pixel.tronco(img, cx + inc, int(20 + dy), int(45 + dy), 13.0, 10.0, corpo)
			Pixel.esfera(img, cx - 14.0 + inc, 24.0 + dy, 6.0, 7.0, borda.darkened(0.18))
			Pixel.esfera(img, cx + 14.0 + inc, 24.0 + dy, 6.0, 7.0, borda.darkened(0.10))
			Pixel.esfera(img, cx + inc, 17.0 + dy, 8.5, 7.5, borda)
			if not costas:
				Pixel.ret(img, int(cx - 6 + inc), int(15 + dy), 4, 3, olho)
				Pixel.ret(img, int(cx + 2 + inc), int(15 + dy), 4, 3, olho)
				## Boca de fenda: uma linha escura larga basta.
				Pixel.ret(img, int(cx - 5 + inc), int(21 + dy), 10, 2, Pixel.CONTORNO)
		_:
			## Bicho: corpo baixo e comprido, cabeça adiantada, cauda.
			for i in range(7):
				var t := float(i) / 6.0
				Pixel.esfera(img, 8.0 - t * 3.0, 32.0 + dy + t * 6.0, 3.5 - t * 2.2, 3.0 - t * 1.8, corpo.darkened(0.12 + t * 0.2))
			Pixel.esfera(img, cx - 1.0, 34.0 + dy, 13.0, 8.5, corpo)
			Pixel.tubo(img, 14, int(40 + dy), 5, 10, corpo.darkened(0.26))
			Pixel.tubo(img, 28, int(40 + dy), 5, 10, corpo.darkened(0.26))
			Pixel.esfera(img, cx + 9.0 + inc, 25.0 + dy, 9.0, 8.0, corpo.lightened(0.07))
			## Chifres
			Pixel.linha(img, Vector2(cx + 4, 19 + dy), Vector2(cx + 1, 10 + dy), 2.5, borda)
			Pixel.linha(img, Vector2(cx + 14, 19 + dy), Vector2(cx + 18, 11 + dy), 2.5, borda)
			if not costas:
				Pixel.ret(img, int(cx + 5 + inc), int(24 + dy), 3, 3, olho)
				Pixel.ret(img, int(cx + 12 + inc), int(24 + dy), 3, 3, olho)
				for i in range(3):
					Pixel.ret(img, int(cx + 5 + i * 4), int(30 + dy), 2, 3, Color(0.96, 0.96, 0.92))


## --- Retratos ---

static func _busto(img: Image, u: TacticalUnit) -> void:
	var p: Dictionary = PALETAS.get(u.palette_key, PALETAS["aco"])
	var v := u.visual_seed
	var pele: Color = (p["pele"] as Color).lightened(((v % 5) - 2) * 0.045)
	var cabelo: Color = (p["cabelo"] as Color).lightened(float((v / 5) % 4) * 0.05)
	var cx := 24.0

	## Ombros e gola primeiro; a cabeça entra por cima.
	if bool(p.get("capa", false)):
		Pixel.tronco(img, cx, 32, 47, 15.0, 22.0, p["manto"], -0.2)
	Pixel.tronco(img, cx, 34, 47, 11.0, 17.0, p["roupa"])
	Pixel.ret(img, 6, 38, 36, 3, p["acento"])
	Pixel.ret(img, 6, 38, 36, 1, (p["acento"] as Color).lightened(0.3))

	## Rosto em escala de retrato: os mesmos traços do campo, com espaço para
	## expressão. Manter a mesma anatomia é o que faz o retrato e o boneco
	## parecerem a mesma pessoa.
	Pixel.esfera(img, cx, 22.0, 13.5, 14.5, pele)
	Pixel.esfera(img, cx - 13.5, 23.0, 2.6, 3.4, pele.darkened(0.06))
	Pixel.esfera(img, cx + 13.5, 23.0, 2.6, 3.4, pele.lightened(0.05))
	Pixel.esfera(img, cx, 16.5, 13.8, 10.5, cabelo)
	Pixel.ret(img, 10, 17, 5, 9, cabelo.darkened(0.08))
	Pixel.ret(img, 33, 17, 5, 7, cabelo.darkened(0.04))

	Pixel.ret(img, 15, 23, 6, 5, Color(0.98, 0.98, 1.0))
	Pixel.ret(img, 27, 23, 6, 5, Color(0.98, 0.98, 1.0))
	Pixel.ret(img, 17, 24, 3, 4, Pixel.CONTORNO)
	Pixel.ret(img, 29, 24, 3, 4, Pixel.CONTORNO)
	Pixel.px(img, 17, 24, Color(0.86, 0.93, 1.0))
	Pixel.px(img, 29, 24, Color(0.86, 0.93, 1.0))
	Pixel.ret(img, 15, 20, 6, 2, cabelo.darkened(0.25))
	Pixel.ret(img, 27, 20, 6, 2, cabelo.darkened(0.25))
	Pixel.ret(img, 22, 32, 4, 1, pele.darkened(0.32))

	_adereco_retrato(img, cx, String(p["chapeu"]), p)


static func _adereco_retrato(img: Image, cx: float, tipo: String, p: Dictionary) -> void:
	var metal: Color = p["metal"]
	var acento: Color = p["acento"]
	var manto: Color = p["manto"]
	match tipo:
		"elmo_crista":
			Pixel.esfera(img, cx, 15.0, 14.0, 9.5, metal)
			Pixel.ret(img, 9, 17, 30, 2, metal.darkened(0.22))
			for i in range(11):
				var h := 9 - absi(i - 5)
				Pixel.ret(img, int(cx) - 5 + i, 5 - h + 1, 1, h + 3, acento)
		"elmo_fechado":
			Pixel.esfera(img, cx, 20.0, 14.0, 13.5, metal)
			Pixel.ret(img, 11, 23, 8, 3, Pixel.CONTORNO)
			Pixel.ret(img, 29, 23, 8, 3, Pixel.CONTORNO)
			## Brilho dos olhos dentro do visor. Sem isso o retrato do Baluarte
			## era so um capacete, e o jogador nao lembrava de ninguem.
			Pixel.ret(img, 13, 24, 3, 2, Color(0.72, 0.88, 0.98))
			Pixel.ret(img, 32, 24, 3, 2, Color(0.72, 0.88, 0.98))
			Pixel.ret(img, 22, 18, 4, 12, metal.darkened(0.28))
		"capuz":
			Pixel.esfera(img, cx, 19.0, 16.0, 14.5, manto)
			Pixel.esfera(img, cx, 13.0, 13.0, 7.0, manto.darkened(0.35))
			## Dois pontos de luz sob o capuz: mesmo escondido, ha um olhar.
			Pixel.esfera(img, cx - 6.0, 24.0, 2.4, 2.0, (p["acento"] as Color).lightened(0.35))
			Pixel.esfera(img, cx + 6.0, 24.0, 2.4, 2.0, (p["acento"] as Color).lightened(0.35))
		"faixa":
			Pixel.ret(img, 9, 15, 30, 4, acento)
			Pixel.ret(img, 9, 15, 30, 1, acento.lightened(0.3))
		"chapeu_aba":
			Pixel.chapa(img, cx, 14.0, 23.0, 5.0, manto)
			Pixel.esfera(img, cx, 7.0, 10.0, 8.0, manto.lightened(0.06))
			Pixel.ret(img, 13, 11, 22, 3, acento)
		"diadema":
			Pixel.ret(img, 12, 13, 24, 3, metal)
			Pixel.esfera(img, cx, 10.0, 3.4, 3.4, acento)
		"galhada":
			Pixel.esfera(img, cx, 15.0, 13.8, 9.0, manto.darkened(0.10))
			for lado in [-1.0, 1.0]:
				var base := Vector2(cx + 9.0 * lado, 9.0)
				Pixel.linha(img, base, base + Vector2(6.0 * lado, -8.0), 2.5, (p["couro"] as Color).lightened(0.25))
				Pixel.linha(img, base + Vector2(3.0 * lado, -4.0), base + Vector2(10.0 * lado, -4.0), 2.5, (p["couro"] as Color).lightened(0.15))
		"chapeu_pena":
			Pixel.chapa(img, cx, 13.0, 16.0, 4.4, manto)
			Pixel.esfera(img, cx, 7.0, 10.5, 6.5, manto.lightened(0.08))
			Pixel.ret(img, 13, 9, 22, 3, acento)
			Pixel.linha(img, Vector2(cx + 9, 6), Vector2(cx + 19, -4), 3.0, acento)
		_:
			pass


static func _busto_criatura(img: Image, u: TacticalUnit) -> void:
	var p: Dictionary = PALETAS_INIMIGO.get(u.palette_key, PALETAS_INIMIGO["inimigo_ecos"])
	var corpo: Color = p["corpo"]
	var borda: Color = p["borda"]
	var olho: Color = p["olho"]
	Pixel.esfera(img, 24.0, 28.0, 18.0, 18.0, corpo)
	Pixel.esfera(img, 24.0, 20.0, 14.0, 11.0, borda.darkened(0.06))
	Pixel.esfera(img, 17.0, 24.0, 4.0, 4.6, olho)
	Pixel.esfera(img, 31.0, 24.0, 4.0, 4.6, olho)
	Pixel.px(img, 17, 25, Pixel.CONTORNO)
	Pixel.px(img, 31, 25, Pixel.CONTORNO)
	for i in range(4):
		Pixel.ret(img, 14 + i * 6, 34, 3, 5, Color(0.96, 0.96, 0.92))


## Material de billboard. `unshaded` é obrigatório: com iluminação, o sprite
## escurece quando a câmera passa pelo lado oposto do campo — problema que já
## custou caro numa versão anterior deste projeto.
static func material_sprite(tex: Texture2D) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_texture = tex
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
	m.alpha_scissor_threshold = 0.5
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	m.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	m.billboard_keep_scale = true
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	return m


static func limpar_cache() -> void:
	_cache.clear()
