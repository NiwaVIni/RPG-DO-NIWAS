extends Node

## Evidência EM MOVIMENTO do Porto das Velas. Cada cenário do pedido
## (`CLAUDE_PORTO_DAS_VELAS_TESTES.md`) vira uma sequência de quadros em
## `capturas/porto/<cenário>/`, e `tools/porto_gif.py` junta cada uma em GIF.
##
## Com janela (headless não desenha):
##   godot --path . res://tools/FotoPorto.tscn --fixed-fps 30 --resolution 1280x1000 -- --cenario rua
## Sem `--cenario`, roda todos.
##
## É a cena de verdade (`PortoContinuo`), com o herói guiado por
## `direcao_forcada` e por fila de passos no lugar das teclas.

const PortoModelo := preload("res://scripts/previews/PortoModelo.gd")
const CENARIOS := ["herois", "moradores", "altura", "rua", "portas", "piso", "oclusao", "encontros", "efeitos"]
const LARGURA := 640

var cena: Control
var m: PortoModelo
var _todos: Array = []
var _pasta := ""
var _n := 0
var _quadro := 0
var _a_cada := 2


func _ready() -> void:
	cena = load("res://scenes/previews/PortoContinuo.tscn").instantiate()
	add_child(cena)
	cena.usar_teclado = false
	m = cena.modelo
	_todos = cena.moradores.duplicate()
	await get_tree().process_frame
	var args := OS.get_cmdline_user_args()
	var i := args.find("--cenario")
	var lista: Array = [args[i + 1]] if i >= 0 and i + 1 < args.size() else CENARIOS
	for nome: String in lista:
		match nome:
			"herois": await herois()
			"moradores": await moradores()
			"altura": await altura()
			"rua": await rua()
			"portas": await portas()
			"piso": await piso()
			"oclusao": await oclusao()
			"encontros": await encontros()
			"efeitos": await efeitos()
		print("cenário %s: %d quadros" % [nome, _n])
	get_tree().quit()


# --- Apoio --------------------------------------------------------------------

func _comecar(nome: String, a_cada := 2) -> void:
	_pasta = ProjectSettings.globalize_path("res://capturas/porto/" + nome)
	DirAccess.make_dir_recursive_absolute(_pasta)
	for f in DirAccess.get_files_at(_pasta):
		DirAccess.remove_absolute(_pasta + "/" + f)
	var fps := FileAccess.open(_pasta + "/fps.txt", FileAccess.WRITE)
	## A cadência é a do `--fixed-fps 30` do comando de uso.
	fps.store_string(str(30 / a_cada))
	fps.close()
	_n = 0
	_a_cada = a_cada
	cena.direcao_forcada = Vector2.ZERO
	cena.efeitos = true
	cena.mostrar_moradores = true
	cena.moradores = []
	cena.escolher_heroi("Alan")
	cena.heroi.fila.clear()


func _esperar(quadros: int) -> void:
	for _i in quadros:
		await get_tree().process_frame
		_quadro += 1
		if _quadro % _a_cada == 0:
			_gravar()


func _gravar() -> void:
	var img := get_viewport().get_texture().get_image()
	img.resize(LARGURA, int(img.get_height() * LARGURA / float(img.get_width())), Image.INTERPOLATE_BILINEAR)
	img.save_png("%s/q%04d.png" % [_pasta, _n])
	_n += 1


## Quadro parado em tamanho cheio, para medir altura contra a arte.
func _foto(nome: String) -> void:
	await _esperar(4)
	get_viewport().get_texture().get_image().save_png("%s/%s.png" % [_pasta, nome])


func _no_piso(p: Vector2, sala: String) -> Vector2:
	if m.valido(p, sala):
		return p
	var melhor := p
	var d := INF
	for q in m.nos(sala):
		if q.distance_to(p) < d:
			d = q.distance_to(p)
			melhor = q
	push_warning("ponto %s fora do piso de '%s'; usei o nó %s" % [p, sala, melhor])
	return melhor


func _por(p: Vector2, sala := "", olhando := "down") -> void:
	var h: PortoModelo.Ator = cena.heroi
	h.sala = sala
	h.fila.clear()
	h.p = _no_piso(p, sala)
	h.facing = olhando
	if sala == "":
		h.camera = 0 if h.p.x < 0.30 else (2 if h.p.x > 0.70 else 1)


func _morador(id: String, p: Vector2, sala := "") -> PortoModelo.Ator:
	var a := PortoModelo.ator_de_morador(id)
	a.sala = sala
	a.p = _no_piso(p, sala)
	a.espera = 9999.0
	return a


func _rota(ator: PortoModelo.Ator, pontos: Array) -> void:
	ator.fila.clear()
	var p := ator.p
	for q: Vector2 in pontos:
		q = _no_piso(q, ator.sala)
		for r in m.caminho(p, q, ator.sala):
			ator.fila.append({"pos": r})
		p = q


func _andar(dir: Vector2, quadros: int) -> void:
	cena.direcao_forcada = dir
	await _esperar(quadros)
	cena.direcao_forcada = Vector2.ZERO


func _ate_parar(limite := 2400) -> void:
	var n := 0
	while not cena.heroi.fila.is_empty() and n < limite:
		await _esperar(1)
		n += 1


## Anda, para e retoma nas quatro direções, no mesmo lugar da rua.
func _vai_e_volta() -> void:
	_por(Vector2(0.36, 0.70))
	await _andar(Vector2.RIGHT, 20)
	await _esperar(10)
	await _andar(Vector2.LEFT, 20)
	await _andar(Vector2.DOWN, 8)
	await _esperar(6)
	await _andar(Vector2.UP, 12)
	await _esperar(8)


# --- Cenários -----------------------------------------------------------------

## 1. Cada herói do cadastro anda, para e retoma.
func herois() -> void:
	_comecar("herois", 3)
	for nome: String in cena.herois:
		cena.escolher_heroi(nome)
		await _vai_e_volta()


## 1. Cada morador do cadastro anda, para e retoma — pelo mesmo desenho do
## herói: ele vira o boneco guiado, sem atalho nenhum.
func moradores() -> void:
	_comecar("moradores", 3)
	for mo: Dictionary in Moradores.LISTA:
		var a := PortoModelo.ator_de_morador(String(mo.id))
		a.p = cena.heroi.p
		cena.heroi = a
		await _vai_e_volta()


## 2. Altura contra portas, balcões, mesas e outros personagens.
func altura() -> void:
	_comecar("altura")
	var adulto := _morador("npc_pescador", Vector2(0.72, 0.60))
	var crianca := _morador("npc_menino_aldeia", Vector2(0.79, 0.66))
	cena.moradores = [adulto, crianca]
	_por(Vector2(0.756, 0.54))
	await _foto("porta_casa")
	_por(Vector2(0.872, 0.64))
	adulto.p = _no_piso(Vector2(0.84, 0.70), "")
	crianca.p = _no_piso(Vector2(0.80, 0.72), "")
	await _foto("porta_estalagem")
	_por(Vector2(0.548, 0.45))
	adulto.p = _no_piso(Vector2(0.50, 0.62), "")
	crianca.p = _no_piso(Vector2(0.58, 0.53), "")
	await _foto("porta_botica")
	for sala: String in ["estalagem", "botica", "casa", "oficina"]:
		_por(Vector2(0.62, 0.52), sala)
		adulto.sala = sala
		adulto.p = _no_piso(Vector2(0.52, 0.56), sala)
		crianca.sala = sala
		crianca.p = _no_piso(Vector2(0.45, 0.62), sala)
		await _foto("dentro_" + sala)
	adulto.sala = ""
	crianca.sala = ""
	adulto.p = _no_piso(Vector2(0.72, 0.60), "")
	crianca.p = _no_piso(Vector2(0.79, 0.66), "")
	_por(Vector2(0.70, 0.62))
	_rota(cena.heroi, [Vector2(0.756, 0.54), Vector2(0.756, 0.64), Vector2(0.872, 0.72), Vector2(0.872, 0.64)])
	await _ate_parar()
	await _esperar(10)


## 3. Cais ↔ Mercado ↔ Rua dos Lares, com as trocas de câmera.
func rua() -> void:
	_comecar("rua", 3)
	_por(Vector2(0.07, 0.675))
	cena.caminhar_ate("lares")
	await _ate_parar()
	await _esperar(10)
	cena.caminhar_ate("cais")
	await _ate_parar()
	await _esperar(10)


## 4. Entra e sai dos quatro interiores pela mesma porta.
func portas() -> void:
	_comecar("portas", 3)
	_por(PortoModelo.vetor(m.dados.exterior.start))
	for id: String in m.dados.rooms.keys():
		cena.caminhar_ate(id)
		await _ate_parar()
		await _esperar(15)
		cena.caminhar_ate("mercado")
		await _ate_parar()
		await _esperar(6)


## 5. Empurra o herói contra o que está pintado no caminho.
func piso() -> void:
	_comecar("piso")
	var testes := [
		[Vector2(0.43, 0.67), Vector2.UP, "barraca"], [Vector2(0.47, 0.64), Vector2.UP, "barril do mercado"],
		[Vector2(0.79, 0.70), Vector2.UP, "barril da casa"], [Vector2(0.86, 0.74), Vector2.RIGHT, "caixotes"],
		[Vector2(0.47, 0.70), Vector2.RIGHT, "poço"], [Vector2(0.12, 0.66), Vector2.LEFT, "grua"],
		[Vector2(0.30, 0.71), Vector2.DOWN, "borda do cais"],
	]
	for t: Array in testes:
		_por(t[0])
		await _andar(t[1], 40)
		await _esperar(6)


## 6. Profundidade e oclusão com mais de um personagem.
func oclusao() -> void:
	_comecar("oclusao")
	cena.escolher_heroi("Léo")
	var a := _morador("npc_mercador", Vector2(0.67, 0.79))
	var b := _morador("npc_menina_viajante", Vector2(0.36, 0.765))
	cena.moradores = [a, b]
	_por(Vector2(0.49, 0.75))
	_rota(cena.heroi, [Vector2(0.52, 0.575), Vector2(0.62, 0.575), Vector2(0.66, 0.72), Vector2(0.67, 0.79)])
	_rota(a, [Vector2(0.645, 0.66), Vector2(0.60, 0.57), Vector2(0.53, 0.575), Vector2(0.505, 0.72)])
	_rota(b, [Vector2(0.47, 0.752), Vector2(0.36, 0.765)])
	await _ate_parar()
	await _esperar(20)
	_por(Vector2(0.10, 0.715))
	b.p = _no_piso(Vector2(0.30, 0.745), "")
	_rota(cena.heroi, [Vector2(0.46, 0.752)])
	_rota(b, [Vector2(0.12, 0.718)])
	await _ate_parar()
	_por(Vector2(0.548, 0.53))
	_rota(cena.heroi, [Vector2(0.548, 0.445)])
	await _ate_parar()
	await _esperar(10)
	_por(Vector2(0.80, 0.70))
	_rota(cena.heroi, [Vector2(0.872, 0.72), Vector2(0.872, 0.64)])
	await _ate_parar()
	await _esperar(10)
	_por(Vector2(0.5, 0.85), "estalagem")
	a.sala = "estalagem"
	a.p = _no_piso(Vector2(0.62, 0.81), "estalagem")
	b.sala = "estalagem"
	b.p = _no_piso(Vector2(0.39, 0.79), "estalagem")
	_rota(cena.heroi, [Vector2(0.38, 0.79), Vector2(0.5, 0.80), Vector2(0.63, 0.80), Vector2(0.5, 0.85)])
	_rota(a, [Vector2(0.40, 0.79)])
	_rota(b, [Vector2(0.62, 0.81)])
	await _ate_parar()
	await _esperar(20)


## 7. Moradores andando e parados, encontros com o herói, escala nas trocas de câmera.
func encontros() -> void:
	_comecar("encontros", 3)
	cena.moradores = _todos
	_por(Vector2(0.07, 0.675))
	for mo: PortoModelo.Ator in _todos:
		if mo.nome == "npc_pescador":
			mo.sala = ""
			mo.p = _no_piso(Vector2(0.30, 0.70), "")
			_rota(mo, [Vector2(0.08, 0.68)])
		elif mo.nome == "npc_padeiro":
			mo.sala = ""
			mo.p = _no_piso(Vector2(0.40, 0.72), "")
			_rota(mo, [Vector2(0.12, 0.70)])
	cena.caminhar_ate("lares")
	await _ate_parar()
	cena.caminhar_ate("estalagem")
	await _ate_parar()
	await _esperar(45)
	cena.caminhar_ate("botica")
	await _ate_parar()
	await _esperar(45)


## 8. Água, lanternas, lareiras e vapor em movimento.
func efeitos() -> void:
	_comecar("efeitos")
	_por(Vector2(0.20, 0.72))
	await _esperar(60)
	_por(Vector2(0.85, 0.76))
	await _esperar(40)
	for sala: String in ["estalagem", "botica", "casa"]:
		_por(Vector2(0.5, 0.7), sala)
		await _esperar(50)
	cena.efeitos = false
	await _esperar(12)
