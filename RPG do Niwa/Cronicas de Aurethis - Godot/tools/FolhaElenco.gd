extends Node

## Folha de contato do ELENCO: os dezesseis, um por linha, com a arma e o
## adereço de cada um.
##
## A `FolhaSprites` mostra as oito BUILDS; esta mostra as dezesseis PESSOAS. As
## duas precisam existir porque as duas coisas podem quebrar sozinhas: a build
## erra a cor e a curva, a identidade erra a arma e a silhueta da cabeça.
##
## É aqui que se confere a promessa que o jogador cobrou com todas as letras —
## nenhum igual ao outro. Julgar isso por captura do jogo não funciona: em
## campo o sprite tem quarenta pixels e metade dele está atrás de outro.
##
##   godot --headless --path . res://tools/FolhaElenco.tscn

const COLUNAS_POSE := [
	["parado", SpriteFactory.FRENTE],
	["parado", SpriteFactory.PERFIL],
	["parado", SpriteFactory.COSTAS],
	["preparo2", SpriteFactory.PERFIL],
	["ataque", SpriteFactory.PERFIL],
	["magia", SpriteFactory.FRENTE],
]
const ZOOM := 3
const MARGEM := 6


func _ready() -> void:
	var nomes := Identidades.nomes()
	var colunas := COLUNAS_POSE.size() + 1
	var cel_l := SpriteFactory.L * ZOOM + MARGEM
	var cel_a := SpriteFactory.A * ZOOM + MARGEM
	var folha := Image.create(colunas * cel_l, nomes.size() * cel_a, false, Image.FORMAT_RGBA8)
	folha.fill(Color(0.20, 0.21, 0.26, 1.0))

	## Todos na MESMA build de propósito. Se a build variasse, a folha provaria
	## que builds diferentes ficam diferentes — que não é o que está em questão.
	## Iguais em papel, tudo que sobrar de diferença é identidade.
	for i in range(nomes.size()):
		var u := UnitFactory.do_personagem(nomes[i], "vanguarda", 8)
		_linha(folha, u, i, cel_l, cel_a)
		print("  %-9s arma %-14s adereco %-18s traco %s" % [
			nomes[i], u.arma, u.adereco, Identidades.traco_nome(nomes[i])])

	_medir_custo(nomes)

	var destino := "user://folha_elenco.png"
	var erro := folha.save_png(destino)
	if erro == OK:
		print("FOLHA OK -> ", ProjectSettings.globalize_path(destino))
	else:
		printerr("FOLHA FALHOU ", erro)
	get_tree().quit(0 if erro == OK else 1)


func _linha(folha: Image, u: TacticalUnit, linha: int, cel_l: int, cel_a: int) -> void:
	var ret := SpriteFactory.retrato(u).get_image()
	_colar(folha, ret, 0, linha * cel_a + MARGEM / 2)
	for i in range(COLUNAS_POSE.size()):
		var col: Array = COLUNAS_POSE[i]
		var img := SpriteFactory.sprite(u, String(col[0]), String(col[1])).get_image()
		_colar(folha, img, (i + 1) * cel_l, linha * cel_a + MARGEM / 2)


func _colar(folha: Image, img: Image, x0: int, y0: int) -> void:
	FolhaComum.colar(folha, img, x0, y0,
		SpriteFactory.L * ZOOM, SpriteFactory.A * ZOOM)


## Custo de geração do elenco inteiro.
##
## Passou a importar quando o grupo em campo foi de cinco para dezesseis com
## substituição no meio da batalha: são muito mais desenhos diferentes na tela
## ao mesmo tempo, e unidades que ENTRAM com o combate já rodando não têm o
## carregamento da cena para se esconder atrás.
##
## Mede as duas perguntas que de fato se fazem:
##
##   1. CHEGADA — o que custa a primeira aparição de UMA pessoa, que é o que
##      trava (ou não) o quadro no instante da substituição.
##   2. PRÉ-AQUECIMENTO — o elenco todo em todas as poses e vistas, que é o
##      teto do cache e o custo de carregar tudo de uma vez na entrada da
##      batalha, se um dia se decidir por isso.
func _medir_custo(nomes: Array) -> void:
	print("
--- custo de geração ---")
	var vistas := [SpriteFactory.FRENTE, SpriteFactory.COSTAS, SpriteFactory.PERFIL]

	## 1. Chegada de uma pessoa: as três vistas da pose parada mais o retrato.
	SpriteFactory.limpar_cache()
	var u0 := UnitFactory.do_personagem(String(nomes[0]), "vanguarda", 8)
	var t0 := Time.get_ticks_usec()
	for vista: String in vistas:
		SpriteFactory.sprite(u0, "parado", vista)
	SpriteFactory.retrato(u0)
	var chegada := float(Time.get_ticks_usec() - t0) / 1000.0
	print("  chegada de 1 pessoa (3 vistas + retrato): %.1f ms" % chegada)

	## 2. Elenco inteiro, todas as poses, todas as vistas.
	SpriteFactory.limpar_cache()
	var t1 := Time.get_ticks_usec()
	var n := 0
	for nome: String in nomes:
		var u := UnitFactory.do_personagem(nome, "vanguarda", 8)
		SpriteFactory.retrato(u)
		for pose: String in SpriteFactory.POSES.keys():
			for vista: String in vistas:
				SpriteFactory.sprite(u, pose, vista)
				n += 1
	var total := float(Time.get_ticks_usec() - t1) / 1000.0
	print("  pré-aquecimento: %d pessoas x %d poses x %d vistas = %d desenhos" % [
		nomes.size(), SpriteFactory.POSES.size(), vistas.size(), n])
	print("  tempo total: %.0f ms   por desenho: %.2f ms" % [total, total / maxf(float(n), 1.0)])
	print("  cache: %d entradas, ~%.0f KiB (~%.1f MiB)" % [
		SpriteFactory.tamanho_do_cache(), SpriteFactory.memoria_do_cache_kib(),
		SpriteFactory.memoria_do_cache_kib() / 1024.0])
