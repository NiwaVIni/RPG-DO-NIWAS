extends SceneTree

## A foto de um interior, do jeito que o JOGADOR o vê — para comparar com a foto
## de referência do cliente lado a lado.
##
##   godot --path . --script res://tools/FotoInteriores.gd -- capturas/interiores_r1
##   godot --path . --script res://tools/FotoInteriores.gd -- capturas/x selane_armazem
##
## Sem `--headless`: precisa desenhar.
##
## ## Por que a lente aqui é a do jogo, e não uma lente de instrumento
##
## `FotoCidades` fotografa com câmera ortográfica própria porque lá a foto é uma
## MEDIDA — o cliente compara dezesseis cidades e precisa que todas saiam na
## mesma escala. Aqui é o contrário: o que está em julgamento é exatamente o
## enquadramento do jogo. Trocar a lente esconderia o defeito que se quer ver.
##
## O que sai da foto é a HUD, e só ela: o nome do lugar e a linha de dica são
## interface, não cenário, e com elas na imagem a comparação com a referência
## discute fonte em vez de discutir sala.

## A pessoa que entra na sala. Nível alto só para a ficha não interferir.
const HEROI := "Lu"


func _initialize() -> void:
	_rodar.call_deferred()


func _rodar() -> void:
	var args := OS.get_cmdline_user_args()
	var pasta := "capturas/interiores"
	if not args.is_empty():
		pasta = args[0]
	var quais: Array = args.slice(1)
	if quais.is_empty():
		quais = Vilas.interiores()
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://" + pasta))
	root.size = Vector2i(1280, 720)
	var lider := UnitFactory.do_personagem(HEROI, 8)
	for id: String in quais:
		var sala := VilaCena.new()
		root.add_child(sala)
		sala.montar(id, lider)
		if sala.hud != null:
			sala.hud.visible = false
		## Vinte quadros: a câmera do cômodo chega ao enquadre por interpolação,
		## e foto tirada antes disso sai com a sala ainda escorregando.
		for i in 20:
			await process_frame
		root.get_texture().get_image().save_png("res://%s/%s.png" % [pasta, id])
		print("%s" % id)
		sala.free()
	print("interiores: %d em %s" % [quais.size(), pasta])
	quit()
