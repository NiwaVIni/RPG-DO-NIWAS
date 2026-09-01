extends Node

## Folha de contato dos sprites: todas as builds em todas as poses, num PNG so.
##
## Existe porque julgar arte pela captura do jogo nao funciona — o personagem
## aparece com 40 pixels de altura, de longe e parcialmente coberto. Aqui cada
## sprite sai no tamanho real, ampliado, com legenda.
##
##   godot --headless --path . res://tools/FolhaSprites.tscn

## Cada coluna e um par [pose, vista]. As tres primeiras sao a MESMA pose nas
## tres vistas, lado a lado: e assim que se ve se o perfil e o mesmo
## personagem da frente, que e o erro mais comum quando se desenha vista nova.
const COLUNAS_POSE := [
	["parado", SpriteFactory.FRENTE],
	["parado", SpriteFactory.PERFIL],
	["parado", SpriteFactory.COSTAS],
	## O ciclo de caminhada INTEIRO, na ordem em que roda. Dois quadros não
	## se julgam: o que se julga é a sequência, e a perna precisa passar por
	## baixo do corpo entre um contato e o outro.
	["andar_a", SpriteFactory.PERFIL],
	["salto", SpriteFactory.PERFIL],
	["andar_a2", SpriteFactory.PERFIL],
	["andar_b", SpriteFactory.PERFIL],
	## Os CINCO tempos do golpe lado a lado. Julgar um golpe pelo quadro do
	## impacto sozinho não funciona: o que dá peso é a DIFERENÇA entre a
	## antecipação e a investida, e isso só se vê comparando. Os quadros do
	## meio (`preparo2`, `ataque_a`) são o conserto do golpe picotado: sem
	## eles a arma saltava duzentos graus de uma imagem para a outra.
	["preparo", SpriteFactory.PERFIL],
	["preparo2", SpriteFactory.PERFIL],
	["ataque_a", SpriteFactory.PERFIL],
	["ataque", SpriteFactory.PERFIL],
	["golpe_fim", SpriteFactory.PERFIL],
	["golpe_volta", SpriteFactory.PERFIL],
	["conjura_a", SpriteFactory.FRENTE],
	["conjura_b", SpriteFactory.FRENTE],
	["magia", SpriteFactory.FRENTE],
	["dano", SpriteFactory.FRENTE],
	["vitoria", SpriteFactory.FRENTE],
]
const ZOOM := 3
const MARGEM := 6

func _ready() -> void:
	var builds: Array = BuildLibrary.ids()
	var linhas := builds.size() + 3
	var colunas := COLUNAS_POSE.size() + 1

	var cel_l := SpriteFactory.L * ZOOM + MARGEM
	var cel_a := SpriteFactory.A * ZOOM + MARGEM
	var folha := Image.create(colunas * cel_l, linhas * cel_a, false, Image.FORMAT_RGBA8)
	folha.fill(Color(0.20, 0.21, 0.26, 1.0))

	var y := 0
	for id in builds:
		var u := UnitFactory.do_personagem("Ronin", String(id), 8)
		_linha(folha, u, y, cel_l, cel_a)
		y += 1

	for fam in ["Ecos", "Chefes", "Trapaceiros das Sombras"]:
		var e := EnemyData.new()
		e.enemy_name = fam
		e.family = fam
		e.mhp = 10.0
		var u := UnitFactory.do_inimigo(e)
		_linha(folha, u, y, cel_l, cel_a)
		y += 1

	var destino := "user://folha_sprites.png"
	var erro := folha.save_png(destino)
	if erro == OK:
		print("FOLHA OK -> ", ProjectSettings.globalize_path(destino))
	else:
		printerr("FOLHA FALHOU ", erro)
	get_tree().quit(0 if erro == OK else 1)


func _linha(folha: Image, u: TacticalUnit, linha: int, cel_l: int, cel_a: int) -> void:
	## Coluna 0: o retrato do HUD, para conferir se combina com o boneco.
	var ret := SpriteFactory.retrato(u).get_image()
	_colar(folha, ret, 0, linha * cel_a + MARGEM / 2, cel_l)

	for i in range(COLUNAS_POSE.size()):
		var col: Array = COLUNAS_POSE[i]
		var img := SpriteFactory.sprite(u, String(col[0]), String(col[1])).get_image()
		_colar(folha, img, (i + 1) * cel_l, linha * cel_a + MARGEM / 2, 0)


## Cola ampliado com vizinho mais proximo. Ampliar aqui, e nao no visualizador,
## garante que eu veja exatamente os pixels que o jogo desenha.
func _colar(folha: Image, img: Image, x0: int, y0: int, _pad: int) -> void:
	FolhaComum.colar(folha, img, x0, y0,
		SpriteFactory.L * ZOOM, SpriteFactory.A * ZOOM)
