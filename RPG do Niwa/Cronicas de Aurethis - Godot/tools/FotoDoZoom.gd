extends Node

## Prova em IMAGEM do zoom da câmera (cliente, 23/09/2026: "uma forma de afastar
## e aproximar a câmera para que o jogador veja o campo de batalha da forma que
## preferir").
##
##   godot --path . --fixed-fps 60 res://tools/FotoDoZoom.tscn
##
## Três fotos da batalha de verdade, da mesma posição: o mais perto, o
## enquadramento de jogo e o campo inteiro. É a conferência que a suíte não faz
## — ela mede se os cantos do tabuleiro entram no quadro, e não se o que entrou
## dá para JOGAR.

const PASTA := "res://capturas/zoom"

var _cena: Node = null


func _ready() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(PASTA))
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
	await get_tree().create_timer(2.0).timeout

	var cam: TacticsCamera = _cena.get("cam")
	await _foto(cam, "2-padrao")
	cam.aproximar(-100.0)
	await _foto(cam, "1-perto")
	cam.aproximar(200.0)
	await _foto(cam, "3-campo-inteiro")
	cam.zoom_padrao()
	get_tree().quit()


func _foto(cam: TacticsCamera, nome: String) -> void:
	## A câmera chega por suavização: fotografar antes do fim mostraria o meio
	## do caminho, que não é enquadramento nenhum.
	await get_tree().create_timer(1.8).timeout
	var img := get_viewport().get_texture().get_image()
	img.save_png("%s/%s.png" % [PASTA, nome])
	print("%s: dist %.2f · pitch %.1f · %s" % [
		nome, cam._dist_alvo, cam._pitch_alvo, cam.rotulo_do_zoom()])
