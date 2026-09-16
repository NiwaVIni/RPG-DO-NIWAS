extends RefCounted

## O Porto das Velas em regra pura: piso, rota, portas, câmera, passo e efeitos.
##
## Sem `class_name`: quem usa faz `preload`, como `AnimacoesHabilidade.gd`. Script
## novo não depende de `--import` para existir.
##
## Tradução de `art/areas_conectadas/porto_v2/porto-core.js`, a prévia HTML do
## Codex, com uma diferença de propósito: lá existe UM andante, aqui existem
## quantos a cena quiser — o herói e os vinte moradores andam pelas mesmas
## regras. Sem nó e sem desenho, para `tests/porto_continuo_test.gd` cobrar tudo
## sem abrir janela.
##
## As coordenadas são as do `cidade.json`: 0..1 na pintura da área. Distância e
## velocidade são em pixel da pintura, como na prévia.

const RAIZ := "res://art/areas_conectadas/porto_v2/"
const CIDADE := RAIZ + "cidade.json"
## A oclusão é da cena Godot, não da prévia: fica fora da entrega do Codex.
const OCLUSAO := "res://scripts/previews/porto_oclusao.json"

const VEL_RUA := 180.0
const VEL_SALA := 230.0
const RAIO_PORTAL := 36.0
const DT_MAX := 0.04
const INDICE_NA_ROTA := {"cais": 0, "mercado": 3, "lares": 9}

## A célula de 128x160 tem o pé na linha 152 e o adulto mede 112 px de corpo.
## A prévia desenha esses 112 px com `sprite_height` da altura da pintura; a
## criança (90 px) sai menor na mesma escala, sem regra à parte.
const CELULA := Vector2(128.0, 160.0)
const PE_NA_CELULA := 152.0
const CORPO_ADULTO := 112.0
## Oito quadros do ciclo par + ímpar = uma passada inteira (dois passos).
const QUADROS_POR_SEGUNDO := 9.0

## Trecho de rua de cada morador de fora (faixas de x do Cais, do Mercado e dos
## Lares). Passeando só pelos nós da rota, os doze se amontoavam no Mercado.
const TRECHOS := [Vector2(0.06, 0.33), Vector2(0.36, 0.64), Vector2(0.67, 0.93)]
## Morador anda mais devagar que o herói, e a perna acompanha o ritmo.
const RITMO_DO_MORADOR := 0.6

## Onde cada morador do cadastro vive no porto. Quem não está aqui anda na rua.
const LUGAR_DOS_MORADORES := {
	"npc_estalajadeira": "estalagem", "npc_mineiro": "estalagem",
	"npc_carpinteiro": "oficina", "npc_ferreiro": "oficina",
	"npc_herborista": "botica", "npc_arquivista": "botica",
	"npc_ancia": "casa", "npc_menina_aldeia": "casa",
}


class Ator extends RefCounted:
	var nome := ""
	var unidade: TacticalUnit
	var arquetipo := ""
	var npc := false
	var p := Vector2.ZERO
	var sala := ""
	var camera := 1
	## [{"pos": Vector2}] ou [{"acao": "sair"}] / [{"acao": "entrar", "id": ...}]
	var fila: Array = []
	var facing := "down"
	var andando := false
	var t_andar := 0.0
	var erro := ""
	var espera := 0.0
	var ritmo := 1.0
	var trecho := -1
	## Pixels da pintura andados no último passo (0 na troca de área).
	var ultimo_passo := 0.0


var dados: Dictionary
var _oclusao: Dictionary = {}
var _pisos := {}
var _grafo := {}


static func carregar(caminho := CIDADE) -> RefCounted:
	var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(caminho))
	if not (d is Dictionary):
		return null
	var m = load("res://scripts/previews/PortoModelo.gd").new(d)
	if FileAccess.file_exists(OCLUSAO):
		var o: Variant = JSON.parse_string(FileAccess.get_file_as_string(OCLUSAO))
		if o is Dictionary:
			m._oclusao = o
	return m


func _init(d: Dictionary) -> void:
	dados = d


static func vetor(a: Array) -> Vector2:
	return Vector2(float(a[0]), float(a[1]))


static func em_px(pontos: Array, tam: Vector2) -> PackedVector2Array:
	var r := PackedVector2Array()
	for q: Array in pontos:
		r.append(vetor(q) * tam)
	return r


# --- Áreas e piso -------------------------------------------------------------

func area(sala: String) -> Dictionary:
	return dados.rooms[sala] if sala != "" else dados.exterior


func tamanho(sala: String) -> Vector2:
	return vetor(area(sala).size)


func destinos() -> Array[String]:
	var r: Array[String] = ["cais", "mercado", "lares"]
	for k: String in dados.rooms.keys():
		r.append(k)
	return r


func pisos(sala: String) -> Array:
	if not _pisos.has(sala):
		var a := area(sala)
		var lista: Array = []
		var formas: Array = [a.walk_polygon]
		formas.append_array(a.get("walk_corridors", []))
		for forma: Array in formas:
			var pv := PackedVector2Array()
			for q: Array in forma:
				pv.append(vetor(q))
			lista.append(pv)
		_pisos[sala] = lista
	return _pisos[sala]


func valido(p: Vector2, sala: String) -> bool:
	for pv: PackedVector2Array in pisos(sala):
		if Geometry2D.is_point_in_polygon(p, pv):
			return true
	return false


func distancia(a: Vector2, b: Vector2, sala: String) -> float:
	return ((a - b) * tamanho(sala)).length()


func visivel(a: Vector2, b: Vector2, sala: String) -> bool:
	var passos := maxi(2, ceili(distancia(a, b, sala) / 3.0))
	for i in passos + 1:
		if not valido(a.lerp(b, float(i) / passos), sala):
			return false
	return true


func nos(sala: String) -> Array[Vector2]:
	var r: Array[Vector2] = []
	if sala != "":
		for q: Array in area(sala).nodes:
			r.append(vetor(q))
	else:
		for q: Array in dados.exterior.route:
			r.append(vetor(q))
		for po: Dictionary in dados.portals:
			for q: Array in po.branch:
				r.append(vetor(q))
	return r


## Onde um morador pode ir passear: nós da área, sem soleira nem porta.
func nos_de_passeio(sala: String) -> Array[Vector2]:
	var r: Array[Vector2] = []
	if sala != "":
		var a := area(sala)
		for q: Array in a.nodes:
			var v := vetor(q)
			if distancia(v, vetor(a.door), sala) > float(a.door_radius):
				r.append(v)
	else:
		var rota: Array = dados.exterior.route
		for i in rota.size() - 1:
			r.append(vetor(rota[i]))
	return r


## Visibilidade entre os nós fixos, calculada uma vez por área: é o que deixa
## vinte moradores traçarem rota sem travar o quadro.
func _grafo_de(sala: String) -> Dictionary:
	if not _grafo.has(sala):
		var ns := nos(sala)
		var vis: Array = []
		for i in ns.size():
			var linha: Array[bool] = []
			for j in ns.size():
				if i == j:
					linha.append(true)
				elif j < i:
					linha.append(vis[j][i])
				else:
					linha.append(visivel(ns[i], ns[j], sala))
			vis.append(linha)
		_grafo[sala] = {"nos": ns, "vis": vis}
	return _grafo[sala]


## Dijkstra entre início e fim passando pelos nós da área, só por pares que se
## enxergam — o mesmo algoritmo da prévia. Vazio quando não há caminho.
func caminho(inicio: Vector2, fim: Vector2, sala: String) -> Array[Vector2]:
	var g := _grafo_de(sala)
	var pontos: Array[Vector2] = [inicio, fim]
	pontos.append_array(g.nos)
	var n := pontos.size()
	var dist: Array[float] = []
	dist.resize(n)
	dist.fill(INF)
	var prev: Array[int] = []
	prev.resize(n)
	prev.fill(-1)
	var visto: Array[bool] = []
	visto.resize(n)
	visto.fill(false)
	var memo := {}
	dist[0] = 0.0
	for _passe in n:
		var i := -1
		for k in n:
			if not visto[k] and (i < 0 or dist[k] < dist[i]):
				i = k
		if i < 0 or is_inf(dist[i]) or i == 1:
			break
		visto[i] = true
		for k in n:
			if k == i or visto[k]:
				continue
			var custo := dist[i] + distancia(pontos[i], pontos[k], sala)
			if custo >= dist[k]:
				continue
			var ve: bool
			if i >= 2 and k >= 2:
				ve = g.vis[i - 2][k - 2]
			else:
				var chave := mini(i, k) * 1000 + maxi(i, k)
				if not memo.has(chave):
					memo[chave] = visivel(pontos[i], pontos[k], sala)
				ve = memo[chave]
			if ve:
				dist[k] = custo
				prev[k] = i
	var rota: Array[Vector2] = []
	if is_inf(dist[1]):
		return rota
	var j := 1
	while j != 0:
		rota.push_front(pontos[j])
		j = prev[j]
		if j < 0:
			rota.clear()
			return rota
	return rota


# --- Portas, destinos e câmera --------------------------------------------------

func portal(id: String) -> Dictionary:
	for po: Dictionary in dados.portals:
		if String(po.id) == id:
			return po
	return {}


func perto(ator: Ator) -> String:
	if ator.sala != "":
		var a := area(ator.sala)
		var d := distancia(ator.p, vetor(a.door), ator.sala)
		return ator.sala if d <= float(a.door_radius) else ""
	for po: Dictionary in dados.portals:
		if distancia(ator.p, vetor(po.position), "") <= RAIO_PORTAL:
			return String(po.id)
	return ""


func entrar(ator: Ator, id: String) -> void:
	ator.sala = id
	ator.p = vetor(area(id).entry)
	ator.facing = "up"


func sair(ator: Ator) -> void:
	var po := portal(ator.sala)
	ator.sala = ""
	ator.p = vetor(po.return_position)
	ator.camera = int(po.camera)
	ator.facing = "down"


func interagir(ator: Ator) -> bool:
	var id := perto(ator)
	if id == "":
		return false
	ator.fila.clear()
	if ator.sala != "":
		sair(ator)
	else:
		entrar(ator, id)
	return true


func ir(ator: Ator, id: String) -> bool:
	ator.erro = ""
	if id == ator.sala:
		ator.fila.clear()
		return true
	var plano: Array = []
	var p := ator.p
	if ator.sala != "":
		var r := caminho(p, vetor(area(ator.sala).door), ator.sala)
		if r.is_empty():
			return _falha(ator, "Não há caminho livre até o destino.")
		for q in r:
			plano.append({"pos": q})
		plano.append({"acao": "sair"})
		p = vetor(portal(ator.sala).return_position)
	var po := portal(id)
	var alvo: Vector2
	if not po.is_empty():
		alvo = vetor(po.position)
	elif INDICE_NA_ROTA.has(id):
		alvo = vetor(dados.exterior.route[INDICE_NA_ROTA[id]])
	else:
		return _falha(ator, "Destino desconhecido")
	var r2 := caminho(p, alvo, "")
	if r2.is_empty():
		return _falha(ator, "Não há caminho livre até o destino.")
	for q in r2:
		plano.append({"pos": q})
	if not po.is_empty():
		plano.append({"acao": "entrar", "id": id})
	ator.fila = plano
	return true


func _falha(ator: Ator, texto: String) -> bool:
	ator.erro = texto
	ator.fila.clear()
	return false


static func camera_seguinte(camera: int, x: float) -> int:
	if camera == 0 and x > 0.37:
		return 1
	if camera == 1 and x < 0.34:
		return 0
	if camera == 1 and x > 0.66:
		return 2
	if camera == 2 and x < 0.63:
		return 1
	return camera


## O pedaço da pintura que a tela mostra, em pixel da pintura.
func enquadramento(ator: Ator) -> Rect2:
	var tam := tamanho(ator.sala)
	if ator.sala != "":
		return Rect2(Vector2.ZERO, tam)
	var ex: Dictionary = dados.exterior
	return Rect2(float(ex.cameras[ator.camera].x), 0.0, float(ex.camera_size[0]), tam.y)


# --- Passo ----------------------------------------------------------------------

func passo(ator: Ator, dt: float, direcao := Vector2.ZERO) -> void:
	dt = minf(dt, DT_MAX)
	var antes := ator.p
	var sala_antes := ator.sala
	var vel := (VEL_SALA if ator.sala != "" else VEL_RUA) * ator.ritmo
	if not ator.fila.is_empty():
		var prox: Dictionary = ator.fila[0]
		if prox.has("acao"):
			ator.fila.pop_front()
			if String(prox.acao) == "sair":
				sair(ator)
			else:
				entrar(ator, String(prox.id))
		else:
			var alvo: Vector2 = prox.pos
			var d := distancia(ator.p, alvo, ator.sala)
			if d <= vel * dt:
				ator.p = alvo
				ator.fila.pop_front()
			else:
				var q := ator.p + (alvo - ator.p) * vel * dt / d
				if valido(q, ator.sala):
					ator.p = q
				else:
					ator.fila.clear()
					ator.erro = "Passagem bloqueada"
	elif direcao != Vector2.ZERO:
		var u := direcao.normalized()
		var tam := tamanho(ator.sala)
		for eixo in 2:
			var q := ator.p
			q[eixo] += u[eixo] * vel * dt / tam[eixo]
			if valido(q, ator.sala):
				ator.p = q
	var delta := (ator.p - antes) * tamanho(ator.sala)
	var mesma := sala_antes == ator.sala
	ator.andando = mesma and delta.length() > 0.001
	ator.ultimo_passo = delta.length() if mesma else 0.0
	if ator.andando:
		ator.t_andar += dt * ator.ritmo
		if absf(delta.x) > absf(delta.y):
			ator.facing = "right" if delta.x > 0.0 else "left"
		else:
			ator.facing = "down" if delta.y > 0.0 else "up"
	if ator.sala == "":
		ator.camera = camera_seguinte(ator.camera, ator.p.x)


## O morador: sorteia um ponto do piso no próprio trecho, anda até ele, espera
## e repete.
func vaguear(ator: Ator, dt: float, rng: RandomNumberGenerator, outros: Array = []) -> void:
	if ator.fila.is_empty():
		ator.espera -= dt
		if ator.espera <= 0.0:
			for q in caminho(ator.p, ponto_de_passeio(ator, rng, outros), ator.sala):
				ator.fila.append({"pos": q})
			ator.espera = rng.randf_range(1.5, 4.0)
	passo(ator, dt)


## Um ponto de piso para passear: dentro do trecho do morador, fora da soleira
## das portas (ninguém fica parado tapando entrada) e o mais longe possível de
## onde os outros estão e para onde estão indo.
##
## Sorteio puro espalhava pouco: com quatro moradores por trecho, a medida do
## teste deu 1,80 pares colados por instante (4,93 passeando pelos nós da rota).
func ponto_de_passeio(ator: Ator, rng: RandomNumberGenerator, outros: Array = []) -> Vector2:
	var faixa: Vector2 = TRECHOS[ator.trecho] if ator.sala == "" and ator.trecho >= 0 else Vector2(0.0, 1.0)
	var ocupados: Array[Vector2] = []
	for o: Ator in outros:
		if o != ator and o.sala == ator.sala:
			ocupados.append(o.p)
			if not o.fila.is_empty() and o.fila.back().has("pos"):
				ocupados.append(o.fila.back().pos)
	var melhor := Vector2.INF
	var folga := -1.0
	var achados := 0
	for _i in 60:
		var q := Vector2(rng.randf_range(faixa.x, faixa.y), rng.randf_range(0.35, 1.0))
		if not valido(q, ator.sala) or na_soleira(q, ator.sala):
			continue
		var d := INF
		for o in ocupados:
			d = minf(d, distancia(q, o, ator.sala))
		if d > folga:
			folga = d
			melhor = q
		achados += 1
		if achados >= 8:
			break
	if melhor != Vector2.INF:
		return melhor
	var nos := nos_de_passeio(ator.sala)
	return nos[rng.randi() % nos.size()] if not nos.is_empty() else ator.p


func na_soleira(q: Vector2, sala: String) -> bool:
	if sala != "":
		var a := area(sala)
		return distancia(q, vetor(a.door), sala) <= float(a.door_radius) * 1.5
	for po: Dictionary in dados.portals:
		if distancia(q, vetor(po.position), "") <= RAIO_PORTAL * 1.5:
			return true
	return false


# --- Elenco e desenho do boneco -------------------------------------------------

static func herois_do_cadastro() -> Array[String]:
	var r: Array[String] = []
	for k: String in Identidades.HEROIS.keys():
		r.append(k)
	return r


static func ator_de_heroi(nome: String) -> Ator:
	return _ator(nome, UnitFactory.do_personagem(nome, 1), false)


static func ator_de_morador(id: String) -> Ator:
	return _ator(id, Moradores.unidade(id), true)


static func _ator(nome: String, u: TacticalUnit, npc: bool) -> Ator:
	var a := Ator.new()
	a.nome = nome
	a.unidade = u
	a.arquetipo = ArteImportada.arquetipo_de(u) if u != null else ""
	a.npc = npc
	return a


func povoar(rng: RandomNumberGenerator) -> Array:
	var r: Array = []
	var contagem := {}
	for m: Dictionary in Moradores.LISTA:
		var id := String(m.id)
		var a := ator_de_morador(id)
		a.sala = String(LUGAR_DOS_MORADORES.get(id, ""))
		var k := int(contagem.get(a.sala, 0))
		contagem[a.sala] = k + 1
		a.ritmo = RITMO_DO_MORADOR
		a.trecho = k % TRECHOS.size() if a.sala == "" else -1
		a.p = ponto_de_passeio(a, rng, r)
		a.espera = rng.randf_range(0.0, 3.0)
		a.facing = ["down", "left", "right", "up"][k % 4]
		r.append(a)
	return r


static func ciclo() -> Array:
	return UnitSprite3D.CICLO_PAR + UnitSprite3D.CICLO_IMPAR


static func pose_do_ator(ator: Ator) -> String:
	if not ator.andando:
		return "parado"
	var c := ciclo()
	return c[int(ator.t_andar * QUADROS_POR_SEGUNDO) % c.size()]


## `[vista, espelhado]`: o perfil desenhado olha para a direita.
static func vista_do_ator(ator: Ator) -> Array:
	match ator.facing:
		"up":
			return ["costas", false]
		"right":
			return ["perfil", false]
		"left":
			return ["perfil", true]
	return ["frente", false]


## Pixel da pintura por pixel da célula.
func escala_do_boneco(sala: String) -> float:
	return float(area(sala).sprite_height) * tamanho(sala).y / CORPO_ADULTO


## Onde a célula inteira vai na pintura: a linha `pe` da célula cai no ponto do
## ator. A célula vai no tamanho dela — há quadro mais largo que 128.
func retangulo_do_boneco(ator: Ator, pe := PE_NA_CELULA, celula := CELULA) -> Rect2:
	## Célula HD (320 linhas) tem o dobro de pixels para a mesma altura.
	var k := escala_do_boneco(ator.sala) * CELULA.y / celula.y
	var p := ator.p * tamanho(ator.sala)
	return Rect2(p.x - celula.x * 0.5 * k, p.y - pe * k, celula.x * k, celula.y * k)


## A linha do pé de UM quadro: logo abaixo da última linha com desenho.
##
## Assentar todo quadro pelo 152 fixo fazia o boneco subir e afundar andando: a
## folha de caminhada veio com o pé 2 a 4 px fora da linha em quadros soltos
## (Reger e Léo de costas, Thauan e Lucca de perfil), e o parado do Ronin tem a
## sombra pintada, que é o chão dele.
##
## Não é a faixa do meio da célula: no parado de pernas abertas (Kobbin, Tico) o
## pé fica fora dela. Nos 36 do cadastro o desenho mais baixo é pé ou sombra
## pintada — nenhuma arma passa do pé; o teste do porto cobra isso.
static func pe_da_imagem(img: Image) -> int:
	return img.get_used_rect().end.y


# --- Oclusão e ordem de desenho ------------------------------------------------

func oclusores(sala: String) -> Array:
	return _oclusao.get("exterior" if sala == "" else sala, [])


func formas_em_px(oclusor: Dictionary, sala: String) -> Array[PackedVector2Array]:
	var r: Array[PackedVector2Array] = []
	for forma: Array in oclusor.formas:
		r.append(em_px(forma, tamanho(sala)))
	return r


## Pintor: quem tem o pé mais acima (mais longe) sai primeiro. O oclusor entra
## na fila pela linha onde toca o chão; empate fica com o oclusor atrás.
func ordem_de_desenho(atores: Array, sala: String) -> Array:
	var itens: Array = []
	for a: Ator in atores:
		if a.sala == sala:
			itens.append({"tipo": "ator", "y": a.p.y, "ator": a})
	for o: Dictionary in oclusores(sala):
		itens.append({"tipo": "oclusor", "y": float(o.base), "oclusor": o})
	itens.sort_custom(func(x: Dictionary, y: Dictionary) -> bool:
		if x.y != y.y:
			return x.y < y.y
		return x.tipo == "oclusor" and y.tipo == "ator")
	return itens


# --- Efeitos (as mesmas contas da porto-view.js) -------------------------------

static func vao_na_linha(poly: PackedVector2Array, y: float) -> Vector2:
	var x0 := INF
	var x1 := -INF
	for i in poly.size():
		var a := poly[i]
		var b := poly[(i + 1) % poly.size()]
		if (a.y > y) != (b.y > y):
			var x := a.x + (y - a.y) * (b.x - a.x) / (b.y - a.y)
			x0 = minf(x0, x)
			x1 = maxf(x1, x)
	return Vector2(x0, x1)


## A água ondula redesenhando faixas de 2 px da própria pintura com a amostra
## deslocada. O DESTINO fica sempre dentro do polígono da água: a ondulação
## nunca empurra água por cima do cais.
func faixas_da_agua(sala: String, t: float) -> Array:
	var r: Array = []
	var a := area(sala)
	if not a.has("water_polygon"):
		return r
	var tam := tamanho(sala)
	var poly := em_px(a.water_polygon, tam)
	var y := floorf(tam.y * 0.91)
	while y < tam.y:
		var alt := minf(2.0, tam.y - y)
		var vao := vao_na_linha(poly, y + alt * 0.5)
		var x0 := maxf(vao.x, 8.0)
		var x1 := minf(vao.y, tam.x - 8.0)
		if x1 > x0:
			var desvio := sin(y * 0.13 + t * 2.3) * 3.7 + sin(y * 0.05 - t) * 1.8
			r.append({"src": Rect2(x0 - desvio, y, x1 - x0, alt), "dst": Rect2(x0, y, x1 - x0, alt)})
		y += 2.0
	return r


static func _quadratica(a: Vector2, c: Vector2, b: Vector2, pontos := 6) -> PackedVector2Array:
	var r := PackedVector2Array()
	for i in pontos + 1:
		var s := float(i) / pontos
		r.append(a.lerp(c, s).lerp(c.lerp(b, s), s))
	return r


func ondinhas(sala: String, t: float) -> Array:
	var r: Array = []
	var a := area(sala)
	if not a.has("water_polygon"):
		return r
	var tam := tamanho(sala)
	var poly := em_px(a.water_polygon, tam)
	for i in 44:
		var x := fposmod(i * 173.0 + t * 13.0, tam.x * 0.86) + tam.x * 0.15
		var y := tam.y * (0.926 + (i % 8) * 0.012)
		if not (Geometry2D.is_point_in_polygon(Vector2(x, y), poly) and Geometry2D.is_point_in_polygon(Vector2(x + 29.0, y), poly)):
			continue
		var alfa := 0.10 + sin(t * 1.8 + i) * 0.065
		r.append({"pts": _quadratica(Vector2(x, y), Vector2(x + 14.0, y + sin(t + i) * 2.0), Vector2(x + 29.0, y)),
			"cor": Color(170 / 255.0, 220 / 255.0, 225 / 255.0, alfa)})
	return r


func brilhos(sala: String, t: float) -> Array:
	var r: Array = []
	var tam := tamanho(sala)
	var luzes: Array = area(sala).get("lights", [])
	for i in luzes.size():
		var alfa := 0.13 + 0.045 * sin(t * 5.0 + i * 2.0) + 0.025 * sin(t * 13.0 + i)
		r.append({"c": vetor(luzes[i]) * tam, "r": tam.y * 0.027, "a": alfa})
	return r


func chamas(sala: String, t: float) -> Array:
	var r: Array = []
	var a := area(sala)
	if not a.has("fire"):
		return r
	var tam := tamanho(sala)
	var f := vetor(a.fire) * tam
	for i in 6:
		var dx := (i - 2.5) * tam.y * 0.006
		var fh := tam.y * (0.015 + 0.01 * (1.0 + sin(t * 8.0 + i * 1.3)))
		var pts := _quadratica(Vector2(f.x + dx - 5, f.y + 8), Vector2(f.x + dx - 9, f.y - fh * 0.6),
			Vector2(f.x + dx + sin(t * 7.0 + i) * 5.0, f.y - fh))
		pts.append_array(_quadratica(Vector2(f.x + dx + sin(t * 7.0 + i) * 5.0, f.y - fh),
			Vector2(f.x + dx + 10, f.y - fh * 0.5), Vector2(f.x + dx + 6, f.y + 8)))
		var cor := Color(1.0, 178 / 255.0, 32 / 255.0, 0.45) if i % 2 else Color(1.0, 103 / 255.0, 10 / 255.0, 0.35)
		r.append({"pts": pts, "cor": cor})
	return r


func vapor(sala: String, t: float) -> Array:
	var r: Array = []
	var a := area(sala)
	if not a.has("steam"):
		return r
	var tam := tamanho(sala)
	var s := vetor(a.steam) * tam
	for i in 7:
		var fase := fposmod(t * 0.28 + i / 7.0, 1.0)
		var c := Vector2(s.x + sin(t * 1.1 + i) * 6.0, s.y - fase * tam.y * 0.055)
		var raio := Vector2(3.0 + fase * 6.0, 5.0 + fase * 9.0)
		var pts := PackedVector2Array()
		for k in 16:
			var ang := TAU * k / 16.0
			pts.append(c + Vector2(cos(ang) * raio.x, sin(ang) * raio.y))
		r.append({"pts": pts, "cor": Color(220 / 255.0, 226 / 255.0, 214 / 255.0, 0.12 * (1.0 - fase))})
	return r


func poeira(sala: String, t: float) -> Array:
	var r: Array = []
	var tam := tamanho(sala)
	for i in 9:
		var x := (0.23 + 0.53 * fposmod(i * 0.137 + t * 0.003, 1.0)) * tam.x
		var y := (0.30 + 0.37 * fposmod(i * 0.239 - t * 0.009 + 100.0, 1.0)) * tam.y
		r.append({"rect": Rect2(x, y, 1.5, 1.5), "cor": Color(244 / 255.0, 220 / 255.0, 156 / 255.0, 0.08 + 0.08 * pow(sin(t + i), 2))})
	return r
