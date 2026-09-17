extends Node3D

## O DESFILE: o elenco inteiro andando AO MESMO TEMPO no campo de batalha.
##
## Cada herói dá voltas num quadrado — direita, frente, esquerda, costas —, então
## as quatro vistas aparecem sem ninguém girar a câmera. É a mesma placa, o mesmo
## `UnitSprite3D.andar()`, o mesmo terreno e a mesma câmera da batalha; só não há
## turno. Dois heróis dividem cada quadrado, começando em cantos opostos.
##
##   godot --path . res://tools/DesfileCaminhada.tscn                    (olhar)
##   godot --path . res://tools/DesfileCaminhada.tscn -- --foto 6        (fotografa e sai)
##   godot --headless --path . --fixed-fps 60 res://tools/DesfileCaminhada.tscn -- --medir
##
## Com `--medir` cada herói dá UMA volta e sai, por herói e por lado, quantos
## desenhos distintos passaram na placa e quanto as PERNAS mudaram entre um
## desenho e o seguinte. `--fixed-fps 60` pelo mesmo motivo da
## `AuditoriaMovimento`: sem ele o headless corre e a amostragem pula quadros.
## Grava `capturas/_desfile/folha_desfile.png`, uma linha por herói (na ordem do
## relatório) com os desenhos da volta na ordem em que apareceram.
##
## Na janela: F12 fotografa em `capturas/_desfile/desfile.png`; Esc sai.

## Os lados do quadrado, na ordem da volta.
const VOLTA := [Vector2i(1, 0), Vector2i(0, 1), Vector2i(-1, 0), Vector2i(0, -1)]
const NOME_DO_LADO := {
	Vector2i(1, 0): "direita", Vector2i(0, 1): "frente",
	Vector2i(-1, 0): "esquerda", Vector2i(0, -1): "costas",
}
## Tamanho do lado e degrau tolerado, do melhor para o que ainda serve. Nenhum
## mapa de batalha tem oito quadrados planos de três casas: o campo é feito de
## relevo. Um nível de degrau entra (e a escalada aparece junto); lado de duas
## casas ainda dá a passada inteira, que cabe em duas.
const ARRANJOS := [[3, 0], [3, 1], [2, 0], [2, 1]]
const QUADROS_DE_PAUSA := 20
## Menos de três desenhos num lado é o boneco deslizando.
const MIN_IMAGENS := 3
## Pixels da metade de baixo que trocam entre dois desenhos seguidos. A régua de
## `TacticsTests.PERNAS_MINIMO`: menos que isto é menos que um pé.
const PERNAS_MINIMO := 40
const PASTA := "res://capturas/_desfile/"
const ALTURA_TIRA := 160

var _lado := 3
var _degrau := 0
var _g: BattleGrid
var _terreno: TerrainBuilder
var _cam: TacticsCamera
var _medir := false
var _hash_de := {}
## Um por herói: nome, unidade, sprite, perímetro, lado atual e a medida do lado.
var _tropa: Array[Dictionary] = []
## nome -> {lado -> medida}
var _medidas := {}


func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	_medir = args.has("--medir")
	var foto := -1.0
	var i_foto := args.find("--foto")
	if i_foto >= 0 and i_foto + 1 < args.size():
		foto = float(args[i_foto + 1])

	## `--so A,B`: só estes heróis (a câmera enquadra só os quadrados deles).
	var nomes := Identidades.nomes()
	var i_so := args.find("--so")
	if i_so >= 0 and i_so + 1 < args.size():
		var pedidos := args[i_so + 1].split(",")
		nomes = nomes.filter(func(n: String) -> bool: return pedidos.has(n))
	## `--arco X`: escala do pulinho de cada casa, só para comparar.
	var i_arco := args.find("--arco")
	if i_arco >= 0 and i_arco + 1 < args.size():
		UnitSprite3D.escala_arco = float(args[i_arco + 1])
	var filme := -1.0
	var i_filme := args.find("--filme")
	if i_filme >= 0 and i_filme + 1 < args.size():
		filme = float(args[i_filme + 1])
	var precisa := ceili(nomes.size() / 2.0)
	var mapa_id := _escolher_mapa(precisa)
	if mapa_id == "":
		print("DESFILE: nenhum mapa tem %d quadrados para andar" % precisa)
		get_tree().quit(1)
		return
	_g = BattleGrid.new()
	_g.carregar(TerrainMaps.obter(mapa_id)["mapa"])
	_terreno = TerrainBuilder.new()
	add_child(_terreno)
	_terreno.construir(_g)
	var quadrados := _quadrados(_g, precisa)
	_montar_camera(quadrados)
	_montar_luz()
	print("DESFILE: mapa %s, lado %d, degrau %d, %d heróis em %d quadrados" % [
		mapa_id, _lado, _degrau, nomes.size(), quadrados.size()])

	for i in range(nomes.size()):
		var nome := nomes[i]
		var perimetro := _perimetro(quadrados[i / 2])
		var comeco := (i % 2) * 2 * _lado
		var u := UnitFactory.do_personagem(nome, 8)
		u.cell = perimetro[comeco]
		u.facing = VOLTA[comeco / _lado]
		var s := UnitSprite3D.new()
		add_child(s)
		s.camera = _cam
		s.montar(u, _terreno)
		s.ir_para(u.cell, true)
		var rotulo: Label3D = null
		if not _medir:
			## Filho da CENA, e não do sprite: o nó do `UnitSprite3D` fica na casa
			## de origem e quem anda é a placa (`_base`). Pendurado nele, o nome
			## ficava para trás.
			rotulo = Label3D.new()
			rotulo.text = nome
			rotulo.billboard = BaseMaterial3D.BILLBOARD_ENABLED
			rotulo.no_depth_test = true
			rotulo.font_size = 30
			rotulo.outline_size = 8
			rotulo.pixel_size = 0.005
			add_child(rotulo)
		_tropa.append({"nome": nome, "u": u, "s": s, "perimetro": perimetro, "rotulo": rotulo,
			"lado": comeco / _lado, "arq": ArteImportada.arquetipo_de(u)})

	## `--filme SEG`: grava um quadro a cada dois, por SEG segundos, em
	## capturas/_desfile/filme/ (use com --fixed-fps 30 e janela).
	if filme > 0.0:
		var pasta := ProjectSettings.globalize_path(PASTA + "filme")
		DirAccess.make_dir_recursive_absolute(pasta)
		for f in DirAccess.get_files_at(pasta):
			if f.ends_with(".png"):
				DirAccess.remove_absolute(pasta + "/" + f)
		FileAccess.open(pasta + "/.gdignore", FileAccess.WRITE).close()
		_marchar()
		for q in int(filme * 30.0):
			await get_tree().process_frame
			if q % 2 == 0:
				get_viewport().get_texture().get_image().save_png("%s/q%04d.png" % [pasta, q / 2])
		get_tree().quit()
		return
	if foto > 0.0:
		_marchar()
		await get_tree().create_timer(foto).timeout
		_foto()
		get_tree().quit()
		return
	await _marchar()
	if _medir:
		get_tree().quit(_relatorio())


func _process(_delta: float) -> void:
	for t: Dictionary in _tropa:
		var rotulo: Label3D = t["rotulo"]
		if rotulo != null:
			## O herói mede cerca de 1,0 no mundo (`AuditoriaMovimento`, "alt"): a
			## 2,0 o nome caía na cabeça de quem estava na fileira de trás.
			rotulo.position = (t["s"] as UnitSprite3D)._base + Vector3(0.0, 1.25, 0.0)


func _unhandled_input(e: InputEvent) -> void:
	if e is InputEventKey and e.pressed and not e.echo:
		if e.keycode == KEY_F12:
			_foto()
		elif e.keycode == KEY_ESCAPE:
			get_tree().quit()


## --- A marcha -----------------------------------------------------------------

## Todos saem juntos e todos esperam o último chegar antes do lado seguinte. Com
## degrau no caminho um herói demora mais que o outro; sem esperar, os dois do
## mesmo quadrado se alcançariam.
func _marchar() -> void:
	var lados := 0
	while true:
		## A vista sai do facing, e ninguém vira andando: vira ANTES de sair.
		for t: Dictionary in _tropa:
			(t["u"] as TacticalUnit).facing = VOLTA[int(t["lado"])]
		await get_tree().process_frame
		for t: Dictionary in _tropa:
			var rota: Array = []
			for k in range(_lado + 1):
				rota.append((t["perimetro"] as Array)[(int(t["lado"]) * _lado + k) % (4 * _lado)])
			t["rota"] = rota
			t["m"] = {"imagens": [], "pernas_max": 0, "vista_errada": 0, "nulas": 0}
			t["anterior"] = null
			t["vistos"] = {}
			(t["s"] as UnitSprite3D).andar(rota)
		var andando := true
		while andando:
			await get_tree().process_frame
			andando = false
			for t: Dictionary in _tropa:
				var s: UnitSprite3D = t["s"]
				if not s.andando():
					continue
				andando = true
				if _medir:
					_amostrar(t)
		for t: Dictionary in _tropa:
			var rota: Array = t["rota"]
			(t["u"] as TacticalUnit).cell = rota[rota.size() - 1]
			if _medir:
				if not _medidas.has(t["nome"]):
					_medidas[t["nome"]] = {}
				(_medidas[t["nome"]] as Dictionary)[NOME_DO_LADO[VOLTA[int(t["lado"])]]] = t["m"]
			t["lado"] = (int(t["lado"]) + 1) % 4
		for _q in range(QUADROS_DE_PAUSA):
			await get_tree().process_frame
		lados += 1
		if _medir and lados >= 4:
			return


func _amostrar(t: Dictionary) -> void:
	var s: UnitSprite3D = t["s"]
	var m: Dictionary = t["m"]
	var tex := s._placa.texture
	if tex == null:
		m["nulas"] = int(m["nulas"]) + 1
		return
	var esperado := UnitSprite3D.vista_para(VOLTA[int(t["lado"])], _cam.quartos_do_jogador())
	if s._vista != String(esperado[0]) or s._espelhado != bool(esperado[1]):
		m["vista_errada"] = int(m["vista_errada"]) + 1
	var h := _hash(tex)
	var vistos: Dictionary = t["vistos"]
	if vistos.has(h):
		return
	vistos[h] = true
	(m["imagens"] as Array).append(tex)
	var img := tex.get_image()
	if t["anterior"] != null:
		m["pernas_max"] = maxi(int(m["pernas_max"]), _pernas_que_mudam(t["anterior"], img))
	t["anterior"] = img


## As casas da borda de um quadrado, a partir do canto, no sentido da `VOLTA`.
func _perimetro(canto: Vector2i) -> Array:
	var p: Array = []
	for d: Vector2i in VOLTA:
		for _k in range(_lado):
			p.append(canto)
			canto += d
	return p


## --- Onde andar ---------------------------------------------------------------

## Campo ABERTO primeiro. O mapa com mais quadrados planos é a `vila`, e lá as
## casas tampam metade do elenco na foto. Só se nenhum campo aberto couber todo
## mundo, em nenhum arranjo, vale o resto do catálogo.
const CAMPOS_ABERTOS := ["clareira", "estrada", "vaelthar", "passo", "mata", "escarpa", "turfeira"]


## O primeiro arranjo (lado, degrau) em que um mapa tem quadrados para todos,
## procurando nos campos abertos antes do catálogo inteiro.
func _escolher_mapa(precisa: int) -> String:
	var todos := Array(TerrainMaps.ORDEM)
	for grupo: Array in [CAMPOS_ABERTOS, todos]:
		for arranjo: Array in ARRANJOS:
			_lado = int(arranjo[0])
			_degrau = int(arranjo[1])
			for id: String in grupo:
				var g := BattleGrid.new()
				g.carregar(TerrainMaps.obter(id)["mapa"])
				if _quadrados(g, precisa).size() >= precisa:
					return id
	return ""


func _quadrados(g: BattleGrid, quantos: int) -> Array[Vector2i]:
	var saida: Array[Vector2i] = []
	var ocupado := {}
	for y in range(g.height - _lado):
		for x in range(g.width - _lado):
			if saida.size() >= quantos:
				return saida
			var canto := Vector2i(x, y)
			var livre := true
			for dy in range(_lado + 1):
				for dx in range(_lado + 1):
					if ocupado.has(canto + Vector2i(dx, dy)):
						livre = false
			if not livre:
				continue
			var p := _perimetro(canto)
			var ok := true
			for k in range(p.size()):
				var c: Vector2i = p[k]
				var prox: Vector2i = p[(k + 1) % p.size()]
				if not g.pisavel(c) or absi(g.altura(c) - g.altura(prox)) > _degrau:
					ok = false
					break
			if not ok:
				continue
			saida.append(canto)
			for dy in range(_lado + 1):
				for dx in range(_lado + 1):
					ocupado[canto + Vector2i(dx, dy)] = true
	return saida


func _montar_camera(quadrados: Array[Vector2i]) -> void:
	_cam = TacticsCamera.new()
	add_child(_cam)
	var camera := Camera3D.new()
	camera.current = true
	_cam.add_child(camera)
	_cam.montar(camera, _terreno)
	_cam.definir_desvio_hud(TacticsCamera.DESVIO_SEM_FAIXA)
	var pontos: Array = []
	for q: Vector2i in quadrados:
		pontos.append(_terreno.topo(q).lerp(_terreno.topo(q + Vector2i(_lado, _lado)), 0.5))
	_cam.focar_grupo(pontos, 1.5)
	## Sem isto, seis segundos parados e a câmera sai passeando pelo mapa.
	_cam.travar(true)


## A mesma luz de fim de tarde da vila e do combate.
func _montar_luz() -> void:
	var sol := DirectionalLight3D.new()
	sol.rotation_degrees = Vector3(-48.0, -38.0, 0.0)
	sol.light_energy = 1.02
	sol.light_color = Color(1.0, 0.94, 0.84)
	sol.shadow_enabled = true
	add_child(sol)
	var preenche := DirectionalLight3D.new()
	preenche.rotation_degrees = Vector3(-28.0, 132.0, 0.0)
	preenche.light_energy = 0.24
	preenche.light_color = Color(0.68, 0.76, 0.94)
	add_child(preenche)
	var amb := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.09, 0.11, 0.16)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.40, 0.44, 0.56)
	env.ambient_light_energy = 0.36
	amb.environment = env
	add_child(amb)


## --- Medida -------------------------------------------------------------------

## Quantos pixels da metade de BAIXO do corpo trocam de opaco para vazio entre
## dois desenhos. A conta de `TacticsTests._pernas_que_mudam`, com uma diferença:
## células de LARGURA diferente são comparadas centradas, como a placa as mostra
## (`_assentar_placa` centraliza pela largura). A conta do teste devolve um número
## enorme nesse caso, e o perfil do Léo e do MV — capa e espada alargam a célula
## de um passo para o outro — "passava" sem ter sido medido.
func _pernas_que_mudam(a: Image, b: Image) -> int:
	if a.get_height() != b.get_height():
		return 0
	var l := maxi(a.get_width(), b.get_width())
	var da := (l - a.get_width()) / 2
	var db := (l - b.get_width()) / 2
	var ra := a.get_used_rect()
	var rb := b.get_used_rect()
	ra.position.x += da
	rb.position.x += db
	var r := ra.merge(rb)
	var cintura: int = r.position.y + int(float(r.size.y) * ArteImportada.CINTURA)
	var n := 0
	for y in range(cintura, r.position.y + r.size.y):
		for x in range(r.position.x, r.position.x + r.size.x):
			var pa := x - da >= 0 and x - da < a.get_width() and a.get_pixel(x - da, y).a > 0.5
			var pb := x - db >= 0 and x - db < b.get_width() and b.get_pixel(x - db, y).a > 0.5
			if pa != pb:
				n += 1
	return n


func _hash(tex: Texture2D) -> int:
	var id := tex.get_instance_id()
	if not _hash_de.has(id):
		_hash_de[id] = hash(tex.get_image().get_data())
	return int(_hash_de[id])


func _relatorio() -> int:
	var falhas := 0
	var linhas: Array[String] = []
	var tiras: Array = []
	for t: Dictionary in _tropa:
		var nome := String(t["nome"])
		var arq := String(t["arq"])
		var tipo := "passada desenhada" if ArteImportada.passada_desenhada(arq) else "passada derivada"
		var partes: Array[String] = []
		var erros: Array[String] = []
		var tira: Array = []
		for lado: String in ["direita", "frente", "esquerda", "costas"]:
			var m: Dictionary = (_medidas.get(nome, {}) as Dictionary).get(lado, {})
			var imgs: Array = m.get("imagens", [])
			tira.append_array(imgs)
			partes.append("%s %d img, pernas %4d" % [lado.substr(0, 3), imgs.size(), int(m.get("pernas_max", 0))])
			if imgs.size() < MIN_IMAGENS:
				erros.append("%s: só %d desenho(s)" % [lado, imgs.size()])
			if int(m.get("pernas_max", 0)) < PERNAS_MINIMO:
				erros.append("%s: pernas paradas (%d px)" % [lado, int(m.get("pernas_max", 0))])
			if int(m.get("vista_errada", 0)) > 0:
				erros.append("%s: %d quadro(s) na vista errada" % [lado, int(m["vista_errada"])])
			if int(m.get("nulas", 0)) > 0:
				erros.append("%s: %d quadro(s) sem imagem" % [lado, int(m["nulas"])])
		tiras.append(tira)
		linhas.append("  [%s] %-9s %-20s %-18s %s" % ["OK " if erros.is_empty() else "ERRO",
			nome, arq, tipo, "  |  ".join(partes)])
		for e in erros:
			falhas += 1
			linhas.append("         FALHA: " + e)
	linhas.append("RESUMO: %d herói(s), %d falha(s)" % [_tropa.size(), falhas])
	for l in linhas:
		print(l)
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(PASTA))
	var f := FileAccess.open(PASTA + "relatorio_desfile.txt", FileAccess.WRITE)
	if f != null:
		f.store_string("\n".join(linhas) + "\n")
		f.close()
	_salvar_folha(tiras)
	return 1 if falhas > 0 else 0


func _salvar_folha(linhas: Array) -> void:
	var largura := 0
	var imagens: Array[Image] = []
	for tiras: Array in linhas:
		var partes: Array[Image] = []
		var w := 0
		for t: Texture2D in tiras:
			var img := Image.create_empty(1, 1, false, Image.FORMAT_RGBA8)
			img.copy_from(t.get_image())
			img.decompress()
			img.clear_mipmaps()
			img.convert(Image.FORMAT_RGBA8)
			if img.get_height() != ALTURA_TIRA:
				var k := float(ALTURA_TIRA) / float(img.get_height())
				img.resize(int(img.get_width() * k), ALTURA_TIRA, Image.INTERPOLATE_NEAREST)
			partes.append(img)
			w += img.get_width()
		var linha := Image.create_empty(maxi(1, w), ALTURA_TIRA, false, Image.FORMAT_RGBA8)
		var x := 0
		for p in partes:
			linha.blit_rect(p, Rect2i(Vector2i.ZERO, p.get_size()), Vector2i(x, 0))
			x += p.get_width()
		imagens.append(linha)
		largura = maxi(largura, w)
	if imagens.is_empty():
		return
	var folha := Image.create_empty(largura, ALTURA_TIRA * imagens.size(), false, Image.FORMAT_RGBA8)
	folha.fill(Color(0.36, 0.38, 0.42))
	for k in range(imagens.size()):
		folha.blend_rect(imagens[k], Rect2i(Vector2i.ZERO, imagens[k].get_size()),
			Vector2i(0, k * ALTURA_TIRA))
	folha.save_png(PASTA + "folha_desfile.png")
	print("folha -> %s" % ProjectSettings.globalize_path(PASTA + "folha_desfile.png"))


func _foto() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(PASTA))
	var img := get_viewport().get_texture().get_image()
	img.save_png(PASTA + "desfile.png")
	print("foto -> %s" % ProjectSettings.globalize_path(PASTA + "desfile.png"))
