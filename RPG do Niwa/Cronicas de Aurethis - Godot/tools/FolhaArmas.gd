extends Node

## Folha de contato do ARSENAL: cada arma equipável em cinco momentos do golpe.
##
## Existe pela mesma razão da folha de sprites — arte não se julga pela captura
## do jogo, onde o personagem tem quarenta pixels e está meio coberto — mas
## responde a outra pergunta. A folha de sprites pergunta "o personagem está bem
## desenhado"; esta pergunta "**dá para dizer, de longe, qual arma ele está
## carregando**".
##
## É a conferência que o cliente pediu com todas as letras: trocar arco por
## espada tem de aparecer, e espada de madeira não pode ser espada de ferro
## repintada. Se duas linhas desta folha parecerem a mesma coisa, o arsenal
## falhou, por mais que os números estejam certos.
##
##   godot --headless --path . res://tools/FolhaArmas.tscn
##
## Argumentos depois de `--`:
##   --quem <Nome>   de quem é o corpo (padrão: Ronin, o mais neutro do elenco)

## As colunas. Parado de frente e de perfil primeiro, porque é assim que a arma
## aparece 90% do tempo de jogo; depois os três tempos que mais mexem no ângulo,
## porque uma arma pode ler bem parada e virar risco no meio do golpe.
const COLUNAS := [
	["parado", SpriteFactory.FRENTE],
	["parado", SpriteFactory.PERFIL],
	["preparo", SpriteFactory.PERFIL],
	["ataque", SpriteFactory.PERFIL],
	["golpe_fim", SpriteFactory.PERFIL],
	["magia", SpriteFactory.FRENTE],
]
const ZOOM := 3
const MARGEM := 6


func _ready() -> void:
	var quem := _arg("--quem", "Ronin")
	if not Identidades.tem(quem):
		push_warning("--quem %s não está em Identidades; usando Ronin." % quem)
		quem = "Ronin"

	## Uma linha por arma, mais uma para a arma de identidade da pessoa: sem
	## essa primeira linha não há com o que comparar, e o ponto da folha é
	## justamente a comparação.
	var armas: Array[String] = [""]
	armas.append_array(Armory.ids())

	var cel_l := SpriteFactory.L * ZOOM + MARGEM
	var cel_a := SpriteFactory.A * ZOOM + MARGEM
	var folha := Image.create(
		COLUNAS.size() * cel_l, armas.size() * cel_a, false, Image.FORMAT_RGBA8)
	folha.fill(Color(0.20, 0.21, 0.26, 1.0))

	for linha in range(armas.size()):
		var id := armas[linha]
		var u := UnitFactory.do_personagem(quem, "vanguarda", 8, null, id)
		## Faixa alternada por trás das linhas. Numa folha de treze linhas com
		## fundo liso, o olho perde a linha ao andar para a direita — e aí a
		## comparação, que é o serviço da folha, sai errada.
		if linha % 2 == 1:
			_faixa(folha, linha * cel_a, cel_a, Color(0.24, 0.25, 0.31, 1.0))
		for c in range(COLUNAS.size()):
			var col: Array = COLUNAS[c]
			var img := SpriteFactory.sprite(
				u, String(col[0]), String(col[1])).get_image()
			_colar(folha, img, c * cel_l, linha * cel_a + MARGEM / 2)
		print("linha %2d  %s" % [linha, "(arma de %s)" % quem if id == "" else id])

	var destino := "user://folha_armas.png"
	var erro := folha.save_png(destino)
	if erro == OK:
		print("FOLHA OK -> ", ProjectSettings.globalize_path(destino))
	else:
		printerr("FOLHA FALHOU ", erro)
	get_tree().quit(0 if erro == OK else 1)


func _arg(chave: String, padrao: String) -> String:
	var args := OS.get_cmdline_user_args()
	for i in range(args.size() - 1):
		if args[i] == chave:
			return String(args[i + 1])
	return padrao


func _faixa(folha: Image, y0: int, altura: int, cor: Color) -> void:
	for y in range(y0, mini(y0 + altura, folha.get_height())):
		for x in range(folha.get_width()):
			folha.set_pixel(x, y, cor)


## Cola ampliado com vizinho mais próximo. Ampliar aqui, e não no visualizador,
## garante que eu veja exatamente os pixels que o jogo desenha.
func _colar(folha: Image, img: Image, x0: int, y0: int) -> void:
	FolhaComum.colar(folha, img, x0, y0,
		SpriteFactory.L * ZOOM, SpriteFactory.A * ZOOM)
