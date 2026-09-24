extends Node

## Filme do caminho do JOGADOR, tirado da TELA do jogo (23/09/2026).
##
## A conferência mede números; isto mostra a tela. A batalha de verdade abre,
## espera a vez do primeiro herói e TOCA a seta quatro vezes — uma casa por
## toque, com a pausa de quem joga entre elas —, gravando um PNG por quadro.
##
##   godot --path . --fixed-fps 60 res://tools/FilmeDoToque.tscn
##
## `--fixed-fps 60` e OBRIGATORIO, e nao detalhe: gravar um PNG por quadro custa
## um decimo de segundo, e sem ele o motor recebe esse decimo como delta. O
## boneco atravessa a casa em quatro quadros, o ciclo de pernas vence o prazo
## entre um toque e o outro, e o FILME mostra um defeito que o jogo nao tem.
## Medido: 4 quadros por casa sem a trava, 14 com ela.
##   python tools/filme_do_toque.py
##
## Com janela, e não `--headless`: sem render não há tela para fotografar, e era
## justamente na tela que o defeito estava.

const TOQUES := 4
const TELAS_ENTRE_TOQUES := 18
const PASTA := "res://capturas/toque"

var _cena: Node = null
var _n := 0


func _ready() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(PASTA))
	for f in DirAccess.get_files_at(PASTA):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(PASTA + "/" + f))
	_cena = load("res://scenes/tactics/TacticsScene.tscn").instantiate()
	add_child(_cena)
	var espera := 0
	while espera < 60 * 240:
		await get_tree().process_frame
		espera += 1
		var b = _cena.get("batalha")
		if b != null and b.atual != null and b.atual.is_ally \
				and int(_cena.get("_estado")) == int(_cena.Estado.MOVER):
			break
	## A câmera chega ao herói por suavização; fotografar antes disso filmaria o
	## enquadramento se mexendo, e não a perna.
	await get_tree().create_timer(2.0).timeout

	var b: TacticsBattle = _cena.get("batalha")
	if b == null or b.atual == null:
		print("a batalha nao chegou na vez de ninguem")
		get_tree().quit(1)
		return
	var u := b.atual
	var s: UnitSprite3D = (_cena.get("_sprites") as Dictionary)[u]
	var dados := {"heroi": u.unit_name, "quadros": []}
	## A area azul e pequena e o heroi pode nascer encostado na borda dela: se o
	## lado escolhido for recusado, tenta os outros antes de desistir. Um filme
	## de um toque so nao mostra o que este conserto faz, que e o pe ALTERNAR de
	## um toque para o outro.
	var lados := [Vector2i(1, 0), Vector2i(0, 1), Vector2i(-1, 0), Vector2i(0, -1)]
	var dir: Vector2i = lados[0]
	for k in range(TOQUES):
		var andou := false
		for tentativa in range(lados.size()):
			if _cena.andar_para(dir):
				andou = true
				break
			dir = lados[(lados.find(dir) + 1) % lados.size()]
		if not andou:
			break
		while s.andando():
			await get_tree().process_frame
			_gravar(s, dados)
		for _i in range(TELAS_ENTRE_TOQUES):
			await get_tree().process_frame
			_gravar(s, dados)

	var f := FileAccess.open(PASTA + "/quadros.json", FileAccess.WRITE)
	f.store_string(JSON.stringify(dados))
	f.close()
	print("filme do toque: %d quadros de %s em %s" % [_n, u.unit_name, PASTA])
	get_tree().quit()


func _gravar(s: UnitSprite3D, dados: Dictionary) -> void:
	var img := get_viewport().get_texture().get_image()
	img.save_png("%s/%04d.png" % [PASTA, _n])
	## A posição do herói NA JANELA, para o recorte sair centrado nele: o campo
	## é desenhado num SubViewport menor, então o pixel dele não é o da janela.
	var mundo: SubViewport = _cena.get("_mundo")
	var cam3d := mundo.get_camera_3d()
	var p := cam3d.unproject_position(s.global_position + Vector3(0.0, 0.6, 0.0))
	var escala := float(img.get_width()) / float(mundo.size.x)
	(dados["quadros"] as Array).append({
		"n": _n, "pose": s.pose_atual(), "andando": s.andando(),
		"x": p.x * escala, "y": p.y * escala})
	_n += 1
