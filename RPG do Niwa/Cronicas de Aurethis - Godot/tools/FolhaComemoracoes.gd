extends Node3D

## Folha de contato das dezesseis comemorações de vitória (cliente, 24/09/2026).
##
##   godot --path . --fixed-fps 60 res://tools/FolhaComemoracoes.tscn
##   python tools/folha_comemoracoes.py
##
## Um herói por vez, num pedaço de campo de verdade, com a câmera de batalha e
## os efeitos ligados: a coreografia roda e um PNG sai a cada quadro. O Python
## depois recorta em volta do corpo e monta uma tira por herói.
##
## Com janela e `--fixed-fps 60`, pelo mesmo motivo do filme da caminhada:
## gravar um PNG por quadro custa mais que um quadro de jogo, e sem a trava o
## motor recebe esse custo como delta — a coreografia sairia picotada na folha e
## inteira no jogo.
##
## Roda fora do TacticsScene de propósito. O que se quer ver é o GESTO, e a
## batalha inteira só traria HUD, turno e espera por cima dele.

const PASTA := "res://capturas/comemoracoes"
## Quadros gravados por herói. A 60 por segundo, tem de cobrir a coreografia
## mais longa E o laço do pódio INTEIRO depois dela — senão a fita acaba antes
## da primeira troca e a folha mente dizendo que o boneco congelou.
##
## Foi o que aconteceu com 130 (06/10/2026): o pódio segura a pose A por
## `PODIO_A` = 0,95 s = 57 quadros, e só Gabideus (coreografia de 1,06 s) e
## Tico (1,20 s) chegavam à troca dentro da janela. Os outros catorze saíam com
## zero quadros de `vitoria_b` e eu li isso como pódio parado — medir numa
## janela que não contém o fenômeno não é medir.
##
## A conta: a coreografia mais longa é a do Reger, 1,57 s = 95 quadros; mais
## `PODIO_A` (57) chega a 152, e mais `PODIO_B` (33) a 185. 200 cobre a troca e
## a pose B inteira em todos os dezesseis, com folga.
const QUADROS := 200

var _terreno: TerrainBuilder = null
var _cam: TacticsCamera = null
var _lente: Camera3D = null
var _dados := {"herois": []}


func _ready() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(PASTA))
	for f in DirAccess.get_files_at(PASTA):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(PASTA + "/" + f))

	var g := BattleGrid.new()
	g.carregar(TerrainMaps.obter("patio")["mapa"])
	_terreno = TerrainBuilder.new()
	add_child(_terreno)
	_terreno.construir(g)

	_cam = TacticsCamera.new()
	add_child(_cam)
	_lente = Camera3D.new()
	_lente.current = true
	_cam.add_child(_lente)
	_cam.montar(_lente, _terreno)

	var casa := _casa_plana(g)
	for nome: String in Identidades.nomes():
		await _gravar_um(nome, casa)

	var f := FileAccess.open(PASTA + "/quadros.json", FileAccess.WRITE)
	f.store_string(JSON.stringify(_dados))
	f.close()
	print("folha das comemorações: %d heróis em %s" % [
		(_dados["herois"] as Array).size(), PASTA])
	get_tree().quit()


func _casa_plana(g: BattleGrid) -> Vector2i:
	for y in range(g.height):
		for x in range(g.width):
			var c := Vector2i(x, y)
			if g.pisavel(c):
				return c
	return Vector2i(0, 0)


func _gravar_um(nome: String, casa: Vector2i) -> void:
	var u := UnitFactory.do_personagem(nome, 8)
	u.cell = casa
	u.facing = Vector2i(0, 1)
	var s := UnitSprite3D.new()
	add_child(s)
	s.montar(u, _terreno)
	s.ir_para(casa, true)
	_cam.focar_unidade(_terreno.topo(casa))
	## Deixa a câmera assentar antes do primeiro quadro: metade da tira seria
	## enquadramento se mexendo.
	for _i in range(40):
		await get_tree().process_frame

	var arq := ArteImportada.arquetipo_de(u)
	var meus: Array = []
	s.comemorar(self)
	for n in range(QUADROS):
		await get_tree().process_frame
		var img := get_viewport().get_texture().get_image()
		var caminho := "%s/%s_%03d.png" % [PASTA, arq, n]
		img.save_png(caminho)
		var p := _lente.unproject_position(s.global_position + Vector3(0.0, 0.7, 0.0))
		meus.append({"n": n, "pose": s.pose_atual(), "x": p.x, "y": p.y})
	(_dados["herois"] as Array).append({
		"nome": nome, "arquetipo": arq,
		"duracao": ComemoracoesDosHerois.duracao(arq), "quadros": meus})
	print("%-10s %s · %.2f s" % [nome, arq, ComemoracoesDosHerois.duracao(arq)])
	s.queue_free()
	await get_tree().process_frame
