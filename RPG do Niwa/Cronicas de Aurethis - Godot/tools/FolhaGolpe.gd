extends Node

## Folha de contato do TEMPO: o que está na tela em cada passo do golpe e da magia.
##
## As outras folhas perguntam se o desenho está bom. Esta pergunta outra coisa,
## e é a pergunta que a chegada dos dezesseis heróis desenhados abriu:
##
##   **o golpe de cinco tempos ainda tem cinco imagens?**
##
## O gerador desenha uma pose diferente para cada passo, então lá a resposta é
## sim por construção. A arte importada não: ela tem uma célula de guarda e uma
## de golpe, e os cinco passos caem nessas duas. Isso pode estar certo — animação
## de quadro segurado vive de poucas imagens paradas por muito tempo — mas
## "pode estar certo" não é resposta. A folha CONTA as imagens distintas, por
## bytes, e diz de cada personagem quantas ele realmente mostra.
##
## Um personagem que mostra **uma** imagem só num gesto inteiro está quebrado: o
## ataque dele é um boneco parado enquanto um número aparece do outro lado.
##
## **`golpe 2/5` NÃO é defeito, e vale saber antes de tentar consertar.** A folha
## do cliente traz uma célula de guarda e uma de golpe, e os cinco tempos foram
## medidos do vídeo de referência e não se mexe — ordem do cliente. Animação de
## quadro segurado vive de poucas imagens paradas por muito tempo; o que ela não
## pode ter é UMA.
##
##   godot --headless --path . res://tools/FolhaGolpe.tscn
##
## Argumentos depois de `--`:
##   --quem <Nome>   só esse personagem (padrão: o elenco inteiro)
##   --vista <v>     frente | costas | perfil (padrão: perfil, que é como o
##                   jogo quase sempre mostra quem ataca)

const ZOOM := 3
const MARGEM := 6


func _ready() -> void:
	var vista := _arg("--vista", SpriteFactory.PERFIL)
	var quem := _arg("--quem", "")
	var elenco: Array[String] = []
	if quem != "":
		elenco.append(quem)
	else:
		elenco.assign(Identidades.nomes())

	## As colunas são os passos das DUAS tabelas do `UnitSprite3D`, na ordem em
	## que o jogo as executa. Lidas de lá, e não copiadas: uma folha que guarda
	## sua própria cópia dos tempos mente no dia em que alguém mexer num só lado.
	## QUATRO tabelas, e não duas.
	##
	## A folha cobria golpe e magia, e por isso "dano mostra uma imagem só" e
	## "vitória é um boneco parado três segundos" viveram sob conferência verde.
	## **O instrumento só acha defeito onde ele olha**, e não havia nada dizendo
	## que ele olhava para dois dos quatro gestos.
	var tabelas := [
		["golpe", UnitSprite3D.TEMPOS_DO_GOLPE],
		["magia", UnitSprite3D.TEMPOS_DA_MAGIA],
		["dano", UnitSprite3D.TEMPOS_DO_DANO],
		["vitória", UnitSprite3D.TEMPOS_DA_VITORIA],
		["varredura", UnitSprite3D.TEMPOS_DA_VARREDURA],
		["miseric.", UnitSprite3D.TEMPOS_DA_MISERICORDIA],
	]
	var passos: Array[Dictionary] = []
	var faixa: Array[Vector2i] = []
	for t in tabelas:
		var ini := passos.size()
		passos.append_array(t[1])
		faixa.append(Vector2i(ini, passos.size()))
	var n_golpe: int = faixa[0].y

	var cel_l := SpriteFactory.L * ZOOM + MARGEM
	var cel_a := SpriteFactory.A * ZOOM + MARGEM
	var folha := Image.create(
		passos.size() * cel_l, elenco.size() * cel_a, false, Image.FORMAT_RGBA8)
	folha.fill(Color(0.20, 0.21, 0.26, 1.0))

	var quebrados := 0
	for linha in range(elenco.size()):
		var nome := elenco[linha]
		var u := UnitFactory.do_personagem(nome, "vanguarda", 8)
		if linha % 2 == 1:
			_faixa(folha, linha * cel_a, cel_a, Color(0.24, 0.25, 0.31, 1.0))
		## A separação entre o golpe e a magia, para o olho não ler as nove
		## colunas como uma sequência só.
		_coluna(folha, n_golpe * cel_l - MARGEM / 2, Color(0.13, 0.13, 0.17, 1.0))

		## Um conjunto de marcas por tabela. Antes eram duas variáveis com nome
		## fixo, e foi por isso que acrescentar uma terceira animação exigiu
		## mexer em três lugares: o instrumento sabia contar dois gestos, e só.
		var contagem: Array = []
		for _t in range(tabelas.size()):
			contagem.append({})
		for c in range(passos.size()):
			var pose := String(passos[c]["pose"])
			var img := SpriteFactory.sprite(u, pose, vista).get_image()
			_colar(folha, img, c * cel_l, linha * cel_a + MARGEM / 2)
			var marca := hash(img.get_data())
			for t in range(tabelas.size()):
				if c >= faixa[t].x and c < faixa[t].y:
					(contagem[t] as Dictionary)[marca] = true

		var arte := ArteImportada.arquetipo_de(u)
		var aviso := ""
		var texto := "%-9s %-14s" % [nome, arte if arte != "" else "(gerado)"]
		for t in range(tabelas.size()):
			var quantas: int = (contagem[t] as Dictionary).size()
			## O denominador é quantas POSES DISTINTAS a tabela pede, e não quantos
			## passos ela tem.
			##
			## A primeira versão comparava com o número de passos e gritava em todo
			## mundo: o golpe tem cinco tempos e duas poses de arte, e a vitória
			## alterna dois quadros em cinco passos de propósito. **Alarme que
			## dispara sempre é alarme que se aprende a ignorar**, e aí ele deixa de
			## servir no dia em que houver defeito de verdade.
			var poses := {}
			for k in range(faixa[t].x, faixa[t].y):
				poses[String(passos[k]["pose"])] = true
			texto += "  %s %d/%d" % [String(tabelas[t][0]), quantas, poses.size()]
			## SÓ uma imagem é animação parada, e isso é sempre defeito.
			if quantas <= 1:
				aviso += "  <<< %s PARADA" % String(tabelas[t][0]).to_upper()
				quebrados += 1
		print("%s%s" % [texto, aviso])

	var destino := "user://folha_golpe.png"
	var erro := folha.save_png(destino)
	if erro == OK:
		print("FOLHA OK -> ", ProjectSettings.globalize_path(destino))
	else:
		printerr("FOLHA FALHOU ", erro)
	if quebrados > 0:
		printerr("%d animações mostram uma imagem só." % quebrados)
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


func _coluna(folha: Image, x0: int, cor: Color) -> void:
	for x in range(x0, mini(x0 + 3, folha.get_width())):
		for y in range(folha.get_height()):
			folha.set_pixel(x, y, cor)


## Cola ampliado com vizinho mais próximo, para eu ver os pixels do jogo.
##
## MISTURA pelo alfa em vez de pintar tudo opaco. A primeira versão pintava
## qualquer pixel com alfa acima de zero, e a borda meio-transparente do desenho
## — que em jogo desaparece contra o cenário — virava um contorno branco
## pontilhado em volta de cada personagem. A folha inteira existe para eu
## confiar no que vejo; uma folha que inventa contorno não serve.
func _colar(folha: Image, img: Image, x0: int, y0: int) -> void:
	FolhaComum.colar(folha, img, x0, y0,
		SpriteFactory.L * ZOOM, SpriteFactory.A * ZOOM)
