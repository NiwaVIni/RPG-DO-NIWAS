extends Node
## Conferência do motor de caminhada de 22/09/2026 (ciclo de oito quadros).
##
##   godot --headless --path . --fixed-fps 60 res://tools/ConfereCaminhada.tscn
##   ... -- --so Niwa          (um nome só, herói ou inimigo)
##   ... -- --filme capturas/caminhada/filme.json   (grava quadro a quadro)
##
## Cada unidade anda DE VERDADE num trecho plano de Vaelthar, três casas (rota
## de caminhada) e oito (rota de corrida), e o que se cobra é o que o jogador vê:
##
##   ritmo      no trecho do meio, todo quadro do ciclo dura o MESMO número de
##              quadros de tela (folga de 1) — era 1:2 antes;
##   passada    o corpo anda `passada/4` entre um quadro e o seguinte (folga de
##              6%), que é o que prende o pé de apoio no chão;
##   ordem      rota de corrida: andar → correr → andar → freio → parado;
##   corrida    quem tem a folha de correr usa desenhos que NÃO são os de andar;
##   oito       quem tem a folha de oito mostra oito desenhos por ciclo;
##   toque      TOCANDO a seta casa a casa — que e como o jogador anda — o pe
##              ALTERNA de um toque para o outro, o ritmo continua igual dentro
##              do toque, e o quadro de freio troca o desenho.
##
## O "toque" existe porque em 23/09/2026 o cliente jogou e relatou "as pernas
## nao se mexem", com esta conferencia em 76 unidades e zero falha. Ela andava
## 3 e 8 casas numa CHAMADA SO (`andar(rota)`), e a vila e a batalha andam uma
## casa por chamada (`andar([a, b], true)`) — outro caminho, e era o caminho do
## jogador que estava quebrado. Medir o que o motor faz nao e medir o que o
## jogador ve, se a medicao usa uma porta que o jogador nao usa.
##
## `--fixed-fps 60` é obrigatório: sem ele o delta é o relógio de parede e a
## contagem de quadros sai da amostragem, não do motor.

const CASAS_ANDAR := 3
const CASAS_CORRER := 8

var _g: BattleGrid
var _terreno: TerrainBuilder
var _inicio := Vector2i(-1, -1)
var _falhas: Array[String] = []
var _filme := {}
var _so := ""
var _destino_filme := ""


func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	var i := args.find("--so")
	if i >= 0 and i + 1 < args.size():
		_so = args[i + 1]
	i = args.find("--filme")
	if i >= 0 and i + 1 < args.size():
		_destino_filme = args[i + 1]

	_g = BattleGrid.new()
	_g.carregar(TerrainMaps.obter("vaelthar")["mapa"])
	_terreno = TerrainBuilder.new()
	add_child(_terreno)
	_terreno.construir(_g)
	_inicio = _trecho_plano(CASAS_CORRER + 1)
	if _inicio.x < 0:
		print("SEM TRECHO PLANO em vaelthar")
		get_tree().quit(1)
		return

	var unidades: Array = []
	for nome: String in Identidades.nomes():
		unidades.append([nome, UnitFactory.do_personagem(nome, 8)])
	var arquivos := Array(DirAccess.get_files_at("res://data/enemies/"))
	arquivos.sort()
	for arq: String in arquivos:
		if not arq.ends_with(".tres"):
			continue
		var ed := load("res://data/enemies/" + arq) as EnemyData
		if ed != null:
			unidades.append([ed.enemy_name, UnitFactory.do_inimigo(ed)])

	var medidos := 0
	for par: Array in unidades:
		if _so != "" and String(par[0]) != _so:
			continue
		await _conferir(String(par[0]), par[1])
		medidos += 1

	if _destino_filme != "":
		var f := FileAccess.open(_destino_filme, FileAccess.WRITE)
		f.store_string(JSON.stringify(_filme))
		f.close()
	for linha in _falhas:
		print("FALHA ", linha)
	print("RESULTADO: %d unidades, %d falha(s)" % [medidos, _falhas.size()])
	get_tree().quit(1 if _falhas.size() > 0 else 0)


func _trecho_plano(n: int) -> Vector2i:
	for y in range(_g.height):
		for x in range(_g.width - n + 1):
			var h := _g.altura(Vector2i(x, y))
			var ok := true
			for k in range(n):
				var c := Vector2i(x + k, y)
				if not _g.pisavel(c) or _g.altura(c) != h:
					ok = false
					break
			if ok:
				return Vector2i(x, y)
	return Vector2i(-1, -1)


func _conferir(nome: String, u: TacticalUnit) -> void:
	if u == null:
		_falhas.append("%s: não monta" % nome)
		return
	var s := UnitSprite3D.new()
	add_child(s)
	u.cell = _inicio
	u.facing = Vector2i(1, 0)
	s.montar(u, _terreno)
	await get_tree().process_frame
	var arq := ArteImportada.arquetipo_de(u)
	var oito := ArteImportada.tem_ciclo(arq, false)
	var corre_propria := ArteImportada.tem_ciclo(arq, true)
	var passada := ArteImportada.passada_em_casas(arq)

	var andando := await _andar(s, u, CASAS_ANDAR)
	var correndo := await _andar(s, u, CASAS_CORRER)
	var toques := await _tocar(s, u, TOQUES)
	s.queue_free()
	if _destino_filme != "":
		_filme[nome] = {"arquetipo": arq, "passada": passada,
			"andar": andando, "correr": correndo}

	var rotulo := "%s (%s)" % [nome, arq]
	_cobrar_ritmo(rotulo, andando, passada, false)
	_cobrar_ritmo(rotulo, correndo, passada * UnitSprite3D.CORRIDA_PASSADA, true)
	_cobrar_ordem(rotulo, correndo, oito, corre_propria)
	_cobrar_toques(rotulo, toques, passada, oito)
	if oito:
		var desenhos_andar := _desenhos(andando, "passo_")
		if desenhos_andar.size() < 8:
			_falhas.append("%s: a caminhada mostrou %d dos 8 desenhos" % [rotulo, desenhos_andar.size()])
		if corre_propria:
			var desenhos_correr := _desenhos(correndo, "corre_")
			if desenhos_correr.size() < 8:
				_falhas.append("%s: a corrida mostrou %d dos 8 desenhos" % [rotulo, desenhos_correr.size()])
			for p in desenhos_correr:
				if desenhos_andar.has(p.replace("corre_", "passo_")) \
						and _mesma_textura(u, p, p.replace("corre_", "passo_")):
					_falhas.append("%s: %s é o mesmo desenho da caminhada" % [rotulo, p])
					break


## Anda `casas` para a direita e volta ao início, gravando cada quadro de tela:
## [pose, quadro do ciclo, correndo?, x andado em casas, y do corpo, andando?].
func _andar(s: UnitSprite3D, u: TacticalUnit, casas: int) -> Array:
	u.cell = _inicio
	s.ir_para(_inicio, true)
	await get_tree().process_frame
	var rota: Array = []
	for k in range(casas + 1):
		rota.append(_inicio + Vector2i(k, 0))
	var x0 := s.position.x
	var quadros: Array = []
	s.andar(rota)
	var limite := 60 * 8
	while limite > 0:
		await get_tree().process_frame
		limite -= 1
		quadros.append([s.pose_atual(), s.quadro_do_ciclo(), s._ciclo_corre,
			s._base.x - x0, s.position.y - s._base.y, s.andando()])
		if not s.andando() and s.pose_atual().begins_with("parado"):
			break
	u.cell = rota[rota.size() - 1]
	return quadros


## No trecho do MEIO (fora da primeira e da última casa, que aceleram e
## freiam de propósito), cada quadro do ciclo dura o mesmo tanto e anda o mesmo
## tanto: passada/4.
func _cobrar_ritmo(rotulo: String, quadros: Array, passo: float, corrida: bool) -> void:
	## Só o trecho do MEIO conta: a primeira e a última casa aceleram e freiam de
	## propósito, e a virada de andar para correr troca o comprimento do passo.
	var dentro: Array = []
	var total := float(quadros[quadros.size() - 1][3]) if not quadros.is_empty() else 0.0
	for q: Array in quadros:
		var x := float(q[3])
		if x > 1.0 and x < total - 1.0 and bool(q[2]) == corrida:
			dentro.append(q)
	if dentro.size() < 8:
		if corrida or total > 3.01:
			_falhas.append("%s: trecho do meio curto demais para medir (%s)" % [
				rotulo, "corrida" if corrida else "caminhada"])
		return

	## Um "grupo" é o tempo em que o MESMO desenho fica na tela. É o que o olho
	## lê como ritmo: com o ciclo antigo, contato durava um grupo e passagem
	## durava dois, e era isso que dava o tranco.
	var grupos: Array = []
	var atual := ""
	for q: Array in dentro:
		if String(q[0]) != atual:
			atual = String(q[0])
			grupos.append({"pose": atual, "telas": 0, "x": float(q[3])})
		(grupos[grupos.size() - 1] as Dictionary)["telas"] = \
			int((grupos[grupos.size() - 1] as Dictionary)["telas"]) + 1
	## Os DOIS primeiros grupos e o último saem da conta. O último e o primeiro
	## entram cortados pela borda da janela; o segundo entra cortado pela virada
	## de andar para correr, que encaixa a fase na fronteira do quadro seguinte
	## e com isso encurta o quadro que estava no ar. Medido no Bill: 1, 3, 7, 6,
	## 6, 6, 6, 6, 6, 6, 3 telas — o regime é 6, e as pontas são as costuras.
	if grupos.size() < 6:
		return
	grupos = grupos.slice(2, grupos.size() - 1)

	var menor := 999
	var maior := 0
	for g: Dictionary in grupos:
		menor = mini(menor, int(g["telas"]))
		maior = maxi(maior, int(g["telas"]))
	if maior - menor > 1:
		_falhas.append("%s: %s com desenhos de %d a %d telas (ritmo desigual)" % [
			rotulo, "corrida" if corrida else "caminhada", menor, maior])

	## A passada mede-se por CICLO INTEIRO — do quadro 0 ao quadro 0 seguinte —,
	## e não por desenho: a folha de quatro repete a passagem duas vezes no
	## ciclo, então "distância por desenho" dependeria de quantos desenhos a
	## folha tem. O ciclo são dois passos, e é isso que prende o pé no chão.
	##
	## E mede do PRIMEIRO ao ÚLTIMO ciclo: a 60 telas por segundo, meia tela de
	## erro em cada volta vira 8% numa volta só, e nada ao longo de dez.
	var voltas: Array[float] = []
	var anterior := -1
	for q: Array in dentro:
		var n := int(q[1])
		if anterior >= 0 and n < anterior:
			voltas.append(float(q[3]))
		anterior = n
	if voltas.size() >= 2:
		var por_ciclo := (voltas[voltas.size() - 1] - voltas[0]) / float(voltas.size() - 1)
		var alvo := passo * 2.0
		if absf(por_ciclo - alvo) > alvo * 0.06:
			_falhas.append("%s: %s anda %.3f casa por ciclo, a passada pede %.3f (o pé desliza)" % [
				rotulo, "corrida" if corrida else "caminhada", por_ciclo, alvo])


func _cobrar_ordem(rotulo: String, quadros: Array, oito: bool, _corre_propria: bool) -> void:
	## Sequência de modos, sem repetição: a = andar, c = correr, f = freio, p = parado.
	var modos := ""
	for q: Array in quadros:
		var pose := String(q[0])
		var m := ""
		if pose.begins_with("parado"):
			m = "p"
		elif not bool(q[5]):
			## Já chegou e ainda não está parado: é o quadro de freio.
			m = "f"
			if oito and pose != "freio":
				_falhas.append("%s: chegou em %s, e não no quadro de freio" % [rotulo, pose])
		elif bool(q[2]):
			m = "c"
		else:
			m = "a"
		if modos.is_empty() or modos[modos.length() - 1] != m:
			modos += m
	if modos != "acafp":
		_falhas.append("%s: a rota de corrida fez %s (o pedido é andar→correr→andar→freio→parado = acafp)" % [rotulo, modos])


func _desenhos(quadros: Array, prefixo: String) -> Dictionary:
	var vistos := {}
	for q: Array in quadros:
		if String(q[0]).begins_with(prefixo):
			vistos[String(q[0])] = true
	return vistos


func _mesma_textura(u: TacticalUnit, a: String, b: String) -> bool:
	var ta: Texture2D = ArteImportada.textura(u, a, "perfil")
	var tb: Texture2D = ArteImportada.textura(u, b, "perfil")
	if ta == null or tb == null:
		return false
	return ta.get_image().get_data() == tb.get_image().get_data()


## --- O caminho do JOGADOR: a seta tocada, uma casa por chamada ----------------

## Quantos toques de seta a conferencia da.
const TOQUES := 4
## Telas de espera entre um toque e o seguinte. E o ritmo de quem anda casa a
## casa numa batalha tatica, e fica DENTRO de `UnitSprite3D.CICLO_VIVO`: e
## exatamente o intervalo em que o ciclo tem de continuar de onde parou.
const TELAS_ENTRE_TOQUES := 18


## Toca a seta `quantos` vezes, uma casa por vez, e devolve um registro por
## toque: os desenhos que passaram na tela enquanto o corpo andava (com quantas
## telas cada um durou) e o desenho que ficou depois que ele parou.
func _tocar(s: UnitSprite3D, u: TacticalUnit, quantos: int) -> Array:
	u.cell = _inicio
	s.ir_para(_inicio, true)
	await get_tree().process_frame
	var saida: Array = []
	for k in range(quantos):
		var de := _inicio + Vector2i(k, 0)
		s.andar([de, de + Vector2i(1, 0)], true)
		var grupos: Array = []
		var limite := 60 * 4
		while s.andando() and limite > 0:
			await get_tree().process_frame
			limite -= 1
			var p := s.pose_atual()
			if grupos.is_empty() or String((grupos[grupos.size() - 1] as Dictionary)["pose"]) != p:
				grupos.append({"pose": p, "telas": 0})
			var g: Dictionary = grupos[grupos.size() - 1]
			g["telas"] = int(g["telas"]) + 1
		## O jogador TOCA: solta a seta e aperta de novo um instante depois.
		var ultimo := String((grupos[grupos.size() - 1] as Dictionary)["pose"]) if not grupos.is_empty() else ""
		## O quadro de FREIO e o primeiro desenho de CAMINHADA depois que o corpo
		## para — o repouso nao conta. Aceitar `parado` aqui aceitaria qualquer
		## coisa: o repouso sempre vem, entao a cobranca nao cobraria nada. Foi
		## o que aconteceu na primeira versao desta medida, e a reversao do
		## conserto do freio passou verde.
		var freio := ""
		for _i in range(TELAS_ENTRE_TOQUES):
			await get_tree().process_frame
			var p2 := s.pose_atual()
			if freio == "" and p2 != ultimo and not p2.begins_with("parado"):
				freio = p2
		u.cell = de + Vector2i(1, 0)
		saida.append({"grupos": grupos, "freio": freio, "ultimo": ultimo})
	return saida


func _cobrar_toques(rotulo: String, toques: Array, passada: float, oito: bool) -> void:
	if toques.size() < 2:
		return
	## Quantas telas CADA DESENHO deve durar, pela conta e nao por tolerancia:
	## a casa leva `60 / VEL_PASSO` telas em velocidade constante, o ciclo tem
	## `4 / passada` quadros por casa, e na folha de quatro cada desenho ocupa
	## DOIS quadros do ciclo. No Niwa da 6 telas; era 13 no primeiro desenho
	## antes do conserto de 23/09/2026, e 1 no ultimo.
	var esperado := (60.0 / UnitSprite3D.VEL_PASSO) / (4.0 / passada) * (1.0 if oito else 2.0)
	var teto := int(ceilf(esperado)) + 1

	var conjuntos: Array = []
	for i in range(toques.size()):
		var t: Dictionary = toques[i]
		var grupos: Array = t["grupos"]
		if grupos.size() < 2:
			_falhas.append("%s: o toque %d mostrou %d desenho(s) — a casa inteira num quadro so" % [
				rotulo, i + 1, grupos.size()])
			return
		## A cobranca e de UM LADO SO: nenhum desenho pode durar mais que o
		## esperado. Cobrar tambem o piso seria cobrar as pontas, e as pontas de
		## um toque entram cortadas pela borda da casa — o primeiro grupo e o
		## rabo do desenho do toque anterior e o ultimo e o comeco do proximo.
		## Desenho CURTO demais nao e o defeito; desenho SEGURADO e.
		var maior := 0
		var pior := ""
		for g: Dictionary in grupos:
			if int(g["telas"]) > maior:
				maior = int(g["telas"])
				pior = String(g["pose"])
		if maior > teto:
			_falhas.append("%s: no toque %d o desenho %s fica %d telas, e a passada pede %d (a perna trava)" % [
				rotulo, i + 1, pior, maior, teto])
		var vistos := {}
		for g: Dictionary in grupos:
			vistos[String(g["pose"])] = true
		conjuntos.append(vistos)
		## Parar tem de TROCAR o desenho: senao o quadro que ja estava na tela
		## fica segurado a emenda MAIS o freio — quase um quarto de segundo de
		## perna congelada no fim de cada casa.
		if String(t["freio"]) == "":
			_falhas.append("%s: no toque %d o desenho nao muda ao parar (%s segurado)" % [
				rotulo, i + 1, String(t["ultimo"])])

	## E o PE ALTERNA: dois toques seguidos nao podem mostrar o mesmo conjunto de
	## desenhos. Era isto que estava quebrado — cada toque recomecava o ciclo no
	## primeiro contato, e o boneco andava a batalha inteira com o mesmo pe.
	for i in range(1, conjuntos.size()):
		var a: Dictionary = conjuntos[i - 1]
		var b: Dictionary = conjuntos[i]
		if a.keys() == b.keys():
			_falhas.append("%s: os toques %d e %d mostram os mesmos desenhos (%s) — o pe nao alterna" % [
				rotulo, i, i + 1, ", ".join(PackedStringArray(a.keys()))])
			break

