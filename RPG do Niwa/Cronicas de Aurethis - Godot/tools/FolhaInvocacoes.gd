extends Node

## FOLHA DE CONTATO DAS DEZESSEIS INVOCACOES: as 16 criaturas do Lucca, duas
## por linha, com as TRES poses de cada uma lado a lado.
##
##   godot --headless --path . res://tools/FolhaInvocacoes.tscn
##
## Pedido da cliente em 03/11/2026: ela quer VER as dezesseis antes de decidir
## o degrau. Pela regra do projeto, arte se julga na FOLHA DE CONTATO e nunca na
## captura do jogo — em campo a criatura aparece por um segundo, atras do heroi,
## e sai. A `FolhaBestiario` existe pelo mesmo motivo e este arquivo copia a
## forma dela.
##
## ## O QUE ESTA FOLHA NAO FAZ
##
## Nao escreve NOME nenhum, e isso nao e esquecimento: a `FolhaBestiario`
## tambem nao escreve, e a ordem vai documentada em vez de desenhada. A ordem
## aqui e a de `Invocacoes.POR_HABILIDADE` com as criaturas sem repetir, na
## ordem em que aparecem na tabela — a mesma que o log imprime abaixo, linha
## por linha, para a folha poder ser lida com o log do lado.
##
## E nao decide nada sobre o degrau. A folha e para olhar.
##
## ## O TAMANHO E O ORIGINAL, sem escala
##
## Os recortes tem tamanhos diferentes (de 152x187 a 308x261) e cada um entra
## CENTRADO numa celula do tamanho do maior. Escalar para uniformizar mentiria
## sobre o tamanho relativo, que e justamente uma das coisas que se julga numa
## folha de contato: duas criaturas que deviam ter porte diferente e saem do
## mesmo tamanho e defeito, nao estilo.

const PASTA := "res://art/invocacoes/"
const POSES := 3
const CRIATURAS_POR_LINHA := 2
const MARGEM := 8
const FUNDO := Color(0.12, 0.12, 0.14, 1.0)


func _ready() -> void:
	var nomes := _criaturas_em_ordem()
	if nomes.is_empty():
		printerr("FOLHA FALHOU: nenhuma criatura na tabela de Invocacoes")
		get_tree().quit(1)
		return

	## As imagens primeiro, porque a celula sai do MAIOR recorte e nao de um
	## numero escrito a mao que envelhece quando a arte for redesenhada.
	var imgs := {}
	var maior := Vector2i.ZERO
	var faltando: Array[String] = []
	for nome: String in nomes:
		for pose in range(POSES):
			var caminho := "%s%s_%d.png" % [PASTA, nome, pose]
			var tex := load(caminho) as Texture2D
			if tex == null:
				faltando.append("%s_%d" % [nome, pose])
				continue
			var img := tex.get_image()
			imgs["%s_%d" % [nome, pose]] = img
			maior.x = maxi(maior.x, img.get_width())
			maior.y = maxi(maior.y, img.get_height())

	## GUARDA: folha com recorte faltando sai incompleta e PARECE completa.
	if not faltando.is_empty():
		printerr("FOLHA FALHOU: %d recortes nao abriram: %s" % [
			faltando.size(), ", ".join(faltando)])
		get_tree().quit(1)
		return

	var cel := Vector2i(maior.x + MARGEM, maior.y + MARGEM)
	var colunas := CRIATURAS_POR_LINHA * POSES
	var linhas := int(ceil(float(nomes.size()) / float(CRIATURAS_POR_LINHA)))
	var folha := Image.create(colunas * cel.x, linhas * cel.y, false,
		Image.FORMAT_RGBA8)
	folha.fill(FUNDO)

	print("== FOLHA DE CONTATO DAS INVOCACOES ==")
	print("%d criaturas x %d poses | celula %dx%d | folha %dx%d" % [
		nomes.size(), POSES, cel.x, cel.y, colunas * cel.x, linhas * cel.y])
	print("ordem de leitura: esquerda para a direita, duas criaturas por linha\n")

	for i in range(nomes.size()):
		var nome: String = nomes[i]
		var linha := i / CRIATURAS_POR_LINHA
		var dentro := i % CRIATURAS_POR_LINHA
		for pose in range(POSES):
			var img: Image = imgs["%s_%d" % [nome, pose]]
			var col := dentro * POSES + pose
			## CENTRADO na celula: o recorte menor nao fica colado no canto,
			## senao a folha sugere alinhamento que a arte nao tem.
			var em := Vector2i(
				col * cel.x + (cel.x - img.get_width()) / 2,
				linha * cel.y + (cel.y - img.get_height()) / 2)
			folha.blit_rect(img, Rect2i(Vector2i.ZERO, img.get_size()), em)
		print("  linha %2d, %s: %-14s (%dx%d)" % [
			linha + 1, "esquerda" if dentro == 0 else "direita", nome,
			(imgs[nome + "_0"] as Image).get_width(),
			(imgs[nome + "_0"] as Image).get_height()])

	var destino := "user://folha_invocacoes.png"
	var erro := folha.save_png(destino)
	if erro == OK:
		print("\nFOLHA OK -> ", ProjectSettings.globalize_path(destino))
	else:
		printerr("FOLHA FALHOU ao salvar: ", erro)
	get_tree().quit(0 if erro == OK else 1)


## As criaturas da tabela, sem repetir, na ordem em que aparecem nela.
func _criaturas_em_ordem() -> Array[String]:
	var saida: Array[String] = []
	for id: String in Invocacoes.POR_HABILIDADE:
		var c := String(Invocacoes.POR_HABILIDADE[id])
		if c != "" and not saida.has(c):
			saida.append(c)
	return saida
