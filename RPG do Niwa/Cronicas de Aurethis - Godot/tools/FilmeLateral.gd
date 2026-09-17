extends Node

## Filme da caminhada LATERAL como o jogador anda: uma casa por vez, pela seta
## segurada (`UnitSprite3D.andar([a, b], true)`, igual ao andar livre da batalha
## e à vila), com a câmera do jogo perto.
##
##   godot --path . res://tools/FilmeLateral.tscn --fixed-fps 30 --resolution 1280x720 -- --rotulo antes
##   ... -- --rotulo teste --so Alan,Léo --arco 0.5 --segundos 6
##
## Grava cada quadro em capturas/lateral/<rotulo>/ e o recorte da área em
## recorte.txt (x0 y0 x1 y1), para `tools/filme_lateral_gif.py` montar a comparação.

const PASTA := "res://capturas/lateral/"
const CASAS := 4

var _terreno: TerrainBuilder
var _cam: TacticsCamera
var _g: BattleGrid


func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	var rotulo := _arg(args, "--rotulo", "filme")
	var nomes := _arg(args, "--so", "Alan,Ronin,Léo").split(",")
	var segundos := float(_arg(args, "--segundos", "6"))
	UnitSprite3D.escala_arco = float(_arg(args, "--arco", "1"))

	var linhas: Array[Vector2i] = []
	for mapa: String in ["clareira", "estrada", "vaelthar", "passo", "mata", "escarpa", "turfeira"]:
		_g = BattleGrid.new()
		_g.carregar(TerrainMaps.obter(mapa)["mapa"])
		linhas = _linhas_planas(nomes.size())
		if not linhas.is_empty():
			print("FILME: mapa ", mapa)
			break
	_terreno = TerrainBuilder.new()
	add_child(_terreno)
	_terreno.construir(_g)
	if linhas.is_empty():
		print("FILME: sem linhas planas")
		get_tree().quit(1)
		return
	_montar_camera(linhas)
	_montar_luz()

	var tropa: Array = []
	for i in nomes.size():
		var u := UnitFactory.do_personagem(nomes[i], 8)
		u.cell = linhas[i]
		u.facing = Vector2i(1, 0)
		var s := UnitSprite3D.new()
		add_child(s)
		s.camera = _cam
		s.montar(u, _terreno)
		s.ir_para(u.cell, true)
		tropa.append({"u": u, "s": s, "inicio": linhas[i], "passos": 0, "dir": Vector2i(1, 0)})

	var pasta := ProjectSettings.globalize_path(PASTA + rotulo)
	DirAccess.make_dir_recursive_absolute(pasta)
	for f in DirAccess.get_files_at(pasta):
		if f.ends_with(".png"):
			DirAccess.remove_absolute(pasta + "/" + f)
	FileAccess.open(pasta + "/.gdignore", FileAccess.WRITE).close()
	var r := _recorte(linhas)
	var txt := FileAccess.open(pasta + "/recorte.txt", FileAccess.WRITE)
	txt.store_string("%d %d %d %d" % [r.position.x, r.position.y, r.end.x, r.end.y])
	txt.close()

	for q in int(segundos * 30.0):
		for t: Dictionary in tropa:
			var s: UnitSprite3D = t["s"]
			if s.andando():
				continue
			var u: TacticalUnit = t["u"]
			if int(t["passos"]) >= CASAS:
				t["passos"] = 0
				t["dir"] = -(t["dir"] as Vector2i)
			var d: Vector2i = t["dir"]
			u.facing = d
			var destino := u.cell + d
			s.andar([u.cell, destino], true)
			u.cell = destino
			t["passos"] = int(t["passos"]) + 1
		await get_tree().process_frame
		get_viewport().get_texture().get_image().save_png("%s/q%04d.png" % [pasta, q])
	print("FILME %s: %d quadros" % [rotulo, int(segundos * 30.0)])
	get_tree().quit()


func _arg(args: PackedStringArray, nome: String, padrao: String) -> String:
	var i := args.find(nome)
	return args[i + 1] if i >= 0 and i + 1 < args.size() else padrao


## `n` linhas paralelas (uma casa entre elas) com CASAS+1 casas planas na mesma altura.
func _linhas_planas(n: int) -> Array[Vector2i]:
	for y in range(_g.height - 3 * (n - 1)):
		for x in range(_g.width - CASAS):
			var ok := true
			for k in n:
				var h := _g.altura(Vector2i(x, y + 3 * k))
				for c in CASAS + 1:
					var cel := Vector2i(x + c, y + 3 * k)
					if not _g.pisavel(cel) or _g.altura(cel) != h:
						ok = false
			if ok:
				var r: Array[Vector2i] = []
				for k in n:
					r.append(Vector2i(x, y + 3 * k))
				return r
	return []


func _montar_camera(linhas: Array[Vector2i]) -> void:
	_cam = TacticsCamera.new()
	add_child(_cam)
	var camera := Camera3D.new()
	camera.current = true
	_cam.add_child(camera)
	_cam.montar(camera, _terreno)
	_cam.definir_desvio_hud(TacticsCamera.DESVIO_SEM_FAIXA)
	var pontos: Array = []
	for l in linhas:
		pontos.append(_terreno.topo(l))
		pontos.append(_terreno.topo(l + Vector2i(CASAS, 0)))
	_cam.focar_grupo(pontos, 1.2)
	_cam.travar(true)


## A área da tela onde os bonecos andam, com folga para a cabeça.
func _recorte(linhas: Array[Vector2i]) -> Rect2i:
	var camera := get_viewport().get_camera_3d()
	var r := Rect2()
	var primeiro := true
	for l in linhas:
		for c in [l, l + Vector2i(CASAS, 0)]:
			var p := _terreno.topo(c)
			for alto in [0.0, 1.6]:
				var tela := camera.unproject_position(p + Vector3(0.0, alto, 0.0))
				if primeiro:
					r = Rect2(tela, Vector2.ZERO)
					primeiro = false
				else:
					r = r.expand(tela)
	r = r.grow(90.0)
	var vp := get_viewport().get_visible_rect().size
	return Rect2i(r.intersection(Rect2(Vector2.ZERO, vp)))


func _montar_luz() -> void:
	var sol := DirectionalLight3D.new()
	sol.rotation_degrees = Vector3(-48.0, -38.0, 0.0)
	sol.light_energy = 1.02
	sol.shadow_enabled = true
	add_child(sol)
	var amb := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.09, 0.11, 0.16)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.40, 0.44, 0.56)
	env.ambient_light_energy = 0.4
	amb.environment = env
	add_child(amb)
