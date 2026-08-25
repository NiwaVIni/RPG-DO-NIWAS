extends Node

## Folha de contato das poses de EVENTO: as que existiam como regra e não como
## imagem.
##
## As outras cinco folhas conferem coisas diferentes desta. `FolhaElenco` mostra
## que os dezesseis não são iguais entre si; `FolhaGolpe` conta os quadros do
## ataque; esta aqui responde a uma pergunta só, e ela é binária:
##
##   **este gesto se distingue do parado a olho nu?**
##
## É a pergunta que importa porque o modo de uma pose nova falhar não é errar
## bonito — é não acontecer. Uma pose sem entrada no `SpriteFactory` cai
## calada no "parado", e a animação simplesmente não existe. Já aconteceu neste
## projeto com a comemoração de vitória, que passou meses sendo chamada por
## `comemorar()` e caindo no boneco parado.
##
## A suíte já cobre a parte que dá para automatizar (a pose existe nos dois
## mapas, e o desenho sai diferente do parado). O que ela não cobre, e nenhum
## teste cobre, é se o gesto se LÊ como o que ele diz ser: se a esquiva parece
## alguém saindo da linha do golpe e não alguém tropeçando. Isso é olho, e é
## para isso que esta folha existe.
##
## Cada linha traz o mesmo personagem nas duas fontes: **em cima a arte
## desenhada, embaixo o boneco gerado**. É de propósito que os dois fiquem
## colados, porque as poses novas são justamente onde os dois mais divergem —
## a folha desenhada não tem quadro de corrida nem de esquiva, então lá elas
## caem em aproximações, e aqui dá para ver o tamanho da aproximação.
##
##   godot --headless --path . res://tools/FolhaEventos.tscn

## As poses novas, na ordem em que o jogo as dispara.
const COLUNAS := [
	["parado", SpriteFactory.PERFIL, "parado"],
	["correr_a", SpriteFactory.PERFIL, "corre"],
	["correr_ar", SpriteFactory.PERFIL, "corre/ar"],
	["escalar", SpriteFactory.PERFIL, "sobe"],
	["defesa", SpriteFactory.FRENTE, "guarda"],
	["esquiva", SpriteFactory.PERFIL, "esquiva"],
	["usar_a", SpriteFactory.FRENTE, "item/pega"],
	["usar_b", SpriteFactory.FRENTE, "item/usa"],
	["dano", SpriteFactory.FRENTE, "dano"],
	["derrota", SpriteFactory.FRENTE, "derrota"],
]
const ZOOM := 3
const MARGEM := 6

## Quem aparece. Um herói de cada folha de origem, e um bicho — que é o único
## que tem célula de queda desenhada, e portanto a única linha em que a
## derrota não é aproximação.
const ELENCO := ["Garrik", "Sela", "Ymira"]  ## parte 1, parte 2 de 6 celulas, parte 2 de 7


func _ready() -> void:
	var l := PartyLoadout.sugestao()
	var linhas: Array = []
	for nome: String in ELENCO:
		var u := UnitFactory.do_personagem(nome, l.build_de(nome), l.nivel,
			l.progresso_de(nome))
		linhas.append([nome + " (desenhado)", u])
		## O MESMO personagem com arma equipada: aí a arte desenhada cede a vez
		## e quem responde é o gerador. É o par que interessa comparar.
		linhas.append([nome + " (gerado)", UnitFactory.do_personagem(
			nome, l.build_de(nome), l.nivel, l.progresso_de(nome),
			"martelo_simples")])
	for ed: EnemyData in _bichos():
		linhas.append([ed.enemy_name + " (bicho)", UnitFactory.do_inimigo(ed)])

	var cel_l := SpriteFactory.L * ZOOM + MARGEM
	var cel_a := SpriteFactory.A * ZOOM + MARGEM
	var folha := Image.create(COLUNAS.size() * cel_l, linhas.size() * cel_a,
		false, Image.FORMAT_RGBA8)
	folha.fill(Color(0.20, 0.21, 0.26, 1.0))

	for i in range(linhas.size()):
		var u: TacticalUnit = linhas[i][1]
		for c in range(COLUNAS.size()):
			var col: Array = COLUNAS[c]
			var img := SpriteFactory.sprite(u, String(col[0]), String(col[1])).get_image()
			FolhaComum.colar(folha, img, c * cel_l, i * cel_a + MARGEM / 2,
				SpriteFactory.L * ZOOM, SpriteFactory.A * ZOOM)
		print("  %-24s %s" % [linhas[i][0],
			" ".join(COLUNAS.map(func(c: Array) -> String: return String(c[2])))
				if i == 0 else ""])

	var destino := "user://folha_eventos.png"
	var erro := folha.save_png(destino)
	if erro == OK:
		print("FOLHA OK -> ", ProjectSettings.globalize_path(destino))
	else:
		printerr("FOLHA FALHOU ", erro)
	get_tree().quit(0 if erro == OK else 1)


## Duas famílias, para a derrota desenhada aparecer. São as únicas linhas da
## folha em que a queda não é aproximação — os dezesseis não têm esse quadro.
const FAMILIAS := ["Feras da Mare", "Guardioes de Pedra"]
const PASTA_FICHAS := "res://data/enemies/"


func _bichos() -> Array:
	var fora: Array = []
	var vistas := {}
	var d := DirAccess.open(PASTA_FICHAS)
	if d == null:
		return fora
	for f in d.get_files():
		if not f.ends_with(".tres"):
			continue
		var ed := load(PASTA_FICHAS + f) as EnemyData
		if ed == null or not FAMILIAS.has(ed.family) or vistas.has(ed.family):
			continue
		vistas[ed.family] = true
		fora.append(ed)
	return fora
