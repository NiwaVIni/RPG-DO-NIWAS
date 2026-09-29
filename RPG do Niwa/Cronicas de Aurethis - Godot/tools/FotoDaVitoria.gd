extends Node3D

## Prova em IMAGEM de que a tela de vitória ESPERA o jogador (cliente,
## 24/09/2026), com os sobreviventes comemorando cada um do seu jeito
## (24/09/2026 também). A foto sai SEIS segundos depois de a tela abrir — mais
## que o dobro dos 2,5 s do relógio que saiu. Se ela ainda estiver lá, ficou.
##
##   godot --path . --fixed-fps 60 res://tools/FotoDaVitoria.tscn
##
## Monta o campo À MÃO, e não pelo TacticsScene. A primeira versão abria a
## batalha de verdade e esperava a vez do primeiro herói; isso depende do estado
## salvo em `user://loadout.json` — com o grupo no mapa-múndi a cena nem chega a
## abrir batalha, e a ferramenta rodou quatro minutos e fotografou nada. O que
## esta prova precisa é de campo, gente de pé e a tela por cima; nada disso pede
## um combate em curso.

const PASTA := "res://capturas/vitoria"
const ESPERA := 6.0
const QUEM := ["Niwa", "Reger", "Tico", "Mirim"]


func _ready() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(PASTA))
	var g := BattleGrid.new()
	g.carregar(TerrainMaps.obter("vaelthar")["mapa"])
	var terreno := TerrainBuilder.new()
	add_child(terreno)
	terreno.construir(g)

	var cam := TacticsCamera.new()
	add_child(cam)
	var lente := Camera3D.new()
	lente.current = true
	cam.add_child(lente)
	cam.montar(lente, terreno)

	var fx := BattleFX.new()
	add_child(fx)

	var cena := Node.new()
	cena.name = "CenaFalsa"
	cena.set_script(load("res://tools/CenaDaVitoria.gd"))
	cena.set("fx", fx)
	add_child(cena)

	var vivos: Array = []
	var sprites := {}
	var casa := _primeira_casa(g)
	var pontos: Array = []
	for i in range(QUEM.size()):
		var u := UnitFactory.do_personagem(String(QUEM[i]), 8)
		u.cell = casa + Vector2i(i, 0)
		u.facing = Vector2i(0, 1)
		var s := UnitSprite3D.new()
		add_child(s)
		s.montar(u, terreno)
		s.ir_para(u.cell, true)
		vivos.append(u)
		sprites[u] = s
		pontos.append(terreno.topo(u.cell))
	cena.set("_sprites", sprites)
	## Enquadra o GRUPO, que e o mesmo enquadramento que o TacticsScene usa no
	## fim da batalha. Enquadrando UMA unidade a mira puxa para o centro do campo
	## e sobe pelo desvio do HUD, e os quatro saem pequenos no canto de cima —
	## atras da propria faixa de vitoria.
	cam.focar_grupo(pontos)
	for _i in range(60):
		await get_tree().process_frame

	var no: Object = load("res://scripts/tactics3d/AnimacaoVitoria.gd").call(
		"tocar", cena, vivos, 240,
		["Poção", {"nome": "Éter", "qtd": 2}, "Essência de Brasa"])
	print("tela montada; esperando %.0f s" % ESPERA)
	await get_tree().create_timer(ESPERA, true, false, true).timeout
	var viva: bool = is_instance_valid(no) and not bool(no.get("_saindo"))
	get_viewport().get_texture().get_image().save_png(PASTA + "/esperando.png")
	print("%.0f s depois a tela %s" % [ESPERA, "CONTINUA na tela" if viva else "JA SAIU"])
	get_tree().quit(0 if viva else 1)


func _primeira_casa(g: BattleGrid) -> Vector2i:
	for y in range(g.height):
		for x in range(g.width - QUEM.size()):
			var ok := true
			for k in range(QUEM.size()):
				if not g.pisavel(Vector2i(x + k, y)):
					ok = false
			if ok:
				return Vector2i(x, y)
	return Vector2i(0, 0)
