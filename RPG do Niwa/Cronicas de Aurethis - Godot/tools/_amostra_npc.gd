extends Node

## SONDA descartavel: o gerador procedural serve para MORADOR?
##
## Outra sessao pediu vinte NPCs de cidade. Eu nao desenho sprite — esta sessao
## provou isso varias vezes —, entao a pergunta antes de prometer qualquer coisa
## e se o `SpriteFactory` produz gente COMUM com qualidade de ir para a tela ao
## lado dos dezesseis desenhados. Isto so olha; nao grava nada no jogo.

const PALETAS_TESTE := ["aco", "ferro", "sombra"]

func _ready() -> void:
	var l := PartyLoadout.novo_padrao()
	var nomes := l.elenco
	var linhas: Array[Image] = []
	for i in mini(3, nomes.size()):
		var nome := String(nomes[i])
		var u := UnitFactory.do_personagem(nome, l.build_de(nome), 5,
			l.progresso_de(nome), "")
		## Morador: sem arma, sem capa, chapeu simples.
		u.arma = ""
		u.adereco = "chapeu_aba"
		var linha: Array[Image] = []
		for vista in [SpriteFactory.FRENTE, SpriteFactory.COSTAS, SpriteFactory.PERFIL]:
			var t := SpriteFactory.sprite(u, "parado", vista)
			if t == null:
				print("  %s vista %d: NULO" % [nome, vista])
				continue
			linha.append(t.get_image())
		if linha.is_empty():
			continue
		var larg := 0
		for im in linha:
			larg += im.get_width()
		var alt := linha[0].get_height()
		var junta := Image.create(larg, alt, false, Image.FORMAT_RGBA8)
		junta.fill(Color(0, 0, 0, 0))
		var x := 0
		for im in linha:
			junta.blit_rect(im, Rect2i(Vector2i.ZERO, im.get_size()), Vector2i(x, 0))
			x += im.get_width()
		linhas.append(junta)
		print("  %s: %d vistas, celula %dx%d" % [nome, linha.size(),
			linha[0].get_width(), linha[0].get_height()])
	if linhas.is_empty():
		print("NADA GERADO")
		get_tree().quit(1)
		return
	var W := 0
	var H := 0
	for im in linhas:
		W = maxi(W, im.get_width())
		H += im.get_height()
	var folha := Image.create(W, H, false, Image.FORMAT_RGBA8)
	folha.fill(Color(0.12, 0.13, 0.16, 1.0))
	var y := 0
	for im in linhas:
		folha.blit_rect(im, Rect2i(Vector2i.ZERO, im.get_size()), Vector2i(0, y))
		y += im.get_height()
	var destino := "user://amostra_npc.png"
	print("AMOSTRA -> %s  (%dx%d)" % [ProjectSettings.globalize_path(destino), W, H])
	folha.save_png(destino)
	get_tree().quit()
