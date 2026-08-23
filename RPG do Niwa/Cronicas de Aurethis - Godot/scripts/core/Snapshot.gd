class_name Snapshot
extends RefCounted

## Captura o frame da tela para um PNG, para conferir a composição da HUD sem
## depender de olhar a janela.
##
## Uso: rodar o jogo com `-- --snap caminho.png` (ou só `--snap`, que salva em
## `user://snap.png`). Opcionalmente `--snap-frames N` para esperar N frames
## antes de capturar, dando tempo de a UI assentar.
##
## Para conferir MOVIMENTO (a câmera de batalha, por exemplo), um frame parado
## não serve: `--tira pasta/prefixo` grava uma tira de frames espaçados, que
## lida em sequência mostra o percurso da câmera.
##
## **Why:** cliques e mouse sintéticos não alcançam a janela do Godot nesta
## máquina, então inspeção visual externa não funciona. Capturar de dentro do
## próprio jogo é o caminho que funciona.

const PADRAO_FRAMES := 12

static func pedido() -> bool:
	return OS.get_cmdline_user_args().has("--snap")

## Leitura de um argumento nomeado da linha de comando, para quem precisa de
## um parâmetro próprio (o roteiro de demonstração da câmera, por exemplo).
static func arg(nome: String, padrao: String) -> String:
	return _arg(nome, padrao)

static func _arg(nome: String, padrao: String) -> String:
	var args := OS.get_cmdline_user_args()
	var i := args.find(nome)
	if i >= 0 and i + 1 < args.size() and not args[i + 1].begins_with("--"):
		return args[i + 1]
	return padrao

## Espera a UI assentar, salva o PNG e encerra o jogo.
static func capturar_e_sair(no: Node) -> void:
	var destino := _arg("--snap", "user://snap.png")
	var frames := int(_arg("--snap-frames", str(PADRAO_FRAMES)))
	var arvore := no.get_tree()
	for i in frames:
		await arvore.process_frame

	var img := no.get_viewport().get_texture().get_image()
	var erro := img.save_png(destino)
	if erro == OK:
		print("SNAP OK -> ", ProjectSettings.globalize_path(destino))
	else:
		printerr("SNAP FALHOU (", erro, ") -> ", destino)
	arvore.quit()

## Colunas da folha de contato. Quatro miniaturas por linha cabem numa leitura
## sem virar um mosaico ilegível.
const TIRA_COLUNAS := 4

## Salva UM quadro agora, sem encerrar o jogo. Serve para o fim de um roteiro
## de demonstracao, quando o estado interessante so existe depois da acao.
static func capturar_agora(no: Node, destino: String) -> void:
	var erro := no.get_viewport().get_texture().get_image().save_png(destino)
	if erro == OK:
		print("SNAP OK -> ", ProjectSettings.globalize_path(destino))
	else:
		printerr("SNAP FALHOU (", erro, ") -> ", destino)

## Grava uma tira de frames espaçados no tempo e monta TUDO numa única folha de
## contato. `no` só é usado para chegar na árvore e no viewport; a captura roda
## em paralelo ao que estiver acontecendo na cena.
##
## A folha é montada aqui dentro de propósito: um PNG por frame vira uma pilha
## de arquivos que precisa ser aberta um a um, e o que interessa num movimento
## de câmera é justamente ver os quadros LADO A LADO.
static func gravar_tira(no: Node, prefixo: String, quantos: int, cada: int) -> void:
	var arvore := no.get_tree()
	var quadros: Array[Image] = []
	for i in quantos:
		for f in cada:
			await arvore.process_frame
		quadros.append(no.get_viewport().get_texture().get_image())

	if quadros.is_empty():
		return

	# Miniatura de um quarto da largura: legível o bastante para julgar
	# enquadramento, pequena o bastante para caber a tira inteira.
	var lg := quadros[0].get_width() / 2
	var al := quadros[0].get_height() / 2
	var linhas := int(ceil(float(quadros.size()) / float(TIRA_COLUNAS)))
	var folha := Image.create(lg * TIRA_COLUNAS, al * linhas, false, quadros[0].get_format())

	for i in quadros.size():
		var q := quadros[i]
		q.resize(lg, al, Image.INTERPOLATE_BILINEAR)
		folha.blit_rect(q, Rect2i(0, 0, lg, al),
			Vector2i((i % TIRA_COLUNAS) * lg, int(i / TIRA_COLUNAS) * al))

	var destino := prefixo + "_tira.png"
	folha.save_png(destino)
	print("TIRA OK -> ", quadros.size(), " quadros em ", ProjectSettings.globalize_path(destino))

## Pedido de tira pela linha de comando: `-- --tira pasta/prefixo`.
static func tira_pedida() -> bool:
	return OS.get_cmdline_user_args().has("--tira")

static func tira_prefixo() -> String:
	return _arg("--tira", "user://tira")

static func tira_quantos() -> int:
	return int(_arg("--tira-n", "14"))

static func tira_cada() -> int:
	return int(_arg("--tira-cada", "6"))
