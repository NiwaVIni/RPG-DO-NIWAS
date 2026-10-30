extends SceneTree

## QUANTO CUSTA UM QUADRO DO JOGO — e quanto disso e TRABALHO.
##
##   godot --path . --resolution 1920x1080 --script res://tools/MedeDesempenho.gd
##   godot --path . --resolution 1366x768  --script res://tools/MedeDesempenho.gd
##
## SEM `--headless`: sem janela nao ha desenho, e desenho e o que se quer medir.
##
## ## Por que cronometrar o processo nao serve
##
## Primeira tentativa (29/10/2026): rodei o jogo por 60 e por 660 quadros e
## subtrai os tempos. Deu 16,5 ms por quadro — exatamente 60 fps. Rodei de novo
## com `--disable-vsync` e deu 17,0 ms: **o mesmo numero**. Desligar a
## sincronia nao mudar nada quer dizer que o relogio de fora nao estava medindo
## o jogo; estava medindo ESPERA. Cronometro de processo nao separa trabalho de
## espera, e "60 fps" com vsync quer dizer "pelo menos 60", nunca "no maximo".
##
## ## O que esta ferramenta mede
##
## Os medidores do proprio motor, amostrados a cada quadro:
##
##   TIME_PROCESS          segundos gastos DENTRO de `_process` — trabalho de CPU
##   TIME_PHYSICS_PROCESS  idem, na fisica
##   RENDER_TOTAL_DRAW_CALLS_IN_FRAME   quantas chamadas de desenho
##   RENDER_TOTAL_PRIMITIVES_IN_FRAME   quantos triangulos
##   MEMORY_STATIC         memoria viva
##
## `TIME_PROCESS` nao conta espera de sincronia: se ele for muito menor que o
## quadro, HA FOLGA e o numero de fora era o monitor e nao o jogo.
##
## ## O QUE ESTE NUMERO NAO DIZ, e isto vai no relatorio junto
##
## Esta maquina tem uma RTX 2060. O que sai daqui e TETO, nao garantia: nao diz
## nada sobre a maquina de quem for jogar, e um beta que roda aqui pode nao
## rodar em notebook integrado. Medir em uma maquina so responde "ha folga
## nesta?" e nao "roda na deles?".

const QUADROS := 420
const AQUECIMENTO := 60


func _initialize() -> void:
	_rodar.call_deferred()


func _rodar() -> void:
	## A CENA PRECISA ESTAR EM JOGO, e nao na tela de titulo.
	##
	## A primeira corrida mediu 36 chamadas de desenho e 758 primitivas — isso
	## nao e batalha, e a TELA DE TITULO, que e a tela mais leve do jogo. Eu
	## teria reportado a mais leve como "o desempenho do jogo". Os modos de
	## conferencia (`--demo-auto` e irmaos) entram direto no combate, que e
	## exatamente o que se quer medir; passe um deles na linha de comando.
	if OS.get_cmdline_user_args().is_empty():
		push_warning("sem --demo-*: vai medir a TELA DE TITULO, nao o jogo")
	var cena := load("res://scenes/tactics/TacticsScene.tscn") as PackedScene
	if cena == null:
		push_error("a cena principal nao abriu")
		quit(1)
		return
	var no: Node = cena.instantiate()
	get_root().add_child(no)
	await process_frame

	## A JANELA SE TROCA POR DENTRO, e nao por `--resolution`.
	##
	## Medido em 29/10/2026: com `--resolution 1366x768` e ate com `--windowed`
	## junto, `DisplayServer.window_get_size()` continuou devolvendo 1920x1080 —
	## o `window/size/viewport_width` do projeto ganha. Eu "medi" tres
	## resolucoes e as tres eram 1080p; so percebi porque a ferramenta IMPRIME
	## o tamanho da janela ao lado do numero. Medida que nao diz em que condicao
	## foi feita nao se confere.
	var pedida := Snapshot.arg("--janela", "")
	if pedida != "":
		var partes := pedida.split("x")
		if partes.size() == 2:
			DisplayServer.window_set_size(Vector2i(int(partes[0]), int(partes[1])))
			for _e in 10:
				await process_frame

	var proc: Array[float] = []
	var fis: Array[float] = []
	var chamadas: Array[float] = []
	var prims: Array[float] = []
	var quadro: Array[float] = []
	var antes := Time.get_ticks_usec()
	for i in range(QUADROS + AQUECIMENTO):
		await process_frame
		var agora := Time.get_ticks_usec()
		if i < AQUECIMENTO:
			antes = agora
			continue
		quadro.append(float(agora - antes) / 1000.0)
		antes = agora
		proc.append(Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0)
		fis.append(Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS) * 1000.0)
		chamadas.append(Performance.get_monitor(
			Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))
		prims.append(Performance.get_monitor(
			Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME))

	var tela := DisplayServer.window_get_size()
	print("== CUSTO DE UM QUADRO ==")
	print("janela %dx%d, %d quadros medidos apos %d de aquecimento\n"
		% [tela.x, tela.y, QUADROS, AQUECIMENTO])
	print("%-26s %8s %8s %8s %8s" % ["", "p50", "p90", "p99", "max"])
	_linha("quadro inteiro (ms)", quadro)
	_linha("dentro de _process (ms)", proc)
	_linha("fisica (ms)", fis)
	_linha("chamadas de desenho", chamadas)
	_linha("primitivas", prims)
	quadro.sort()
	var mediana := quadro[quadro.size() / 2]
	var pior := quadro[int(quadro.size() * 0.99)]
	print("\nfps pela mediana: %.1f | pelo pior centesimo: %.1f"
		% [1000.0 / maxf(0.001, mediana), 1000.0 / maxf(0.001, pior)])
	proc.sort()
	var trabalho := proc[proc.size() / 2]
	## `TIME_PROCESS` NAO E INTERPRETAVEL AQUI, e a prova esta na propria conta:
	## na primeira corrida ele deu 19,71 ms dentro de um quadro de 16,66 ms —
	## 118% do todo. Parte maior que o inteiro quer dizer que o medidor nao mede
	## o que o nome dele sugere (ele e suavizado entre quadros). Fica impresso
	## como dado cru, COM o aviso, e nao entra em conclusao nenhuma.
	print("_process bruto: %.2f ms (NAO comparavel ao quadro: ja deu 118%% dele)"
		% trabalho)
	print("memoria viva: %.1f MB"
		% (Performance.get_monitor(Performance.MEMORY_STATIC) / 1048576.0))
	## A TELA NAQUELE TAMANHO, para o olho ver se algo saiu de quadro: numero
	## de quadro por segundo nao diz se a HUD coube.
	var destino := Snapshot.arg("--tela", "")
	if destino != "":
		var img := get_root().get_texture().get_image()
		if img != null:
			img.save_png(ProjectSettings.globalize_path(destino))
			print("tela gravada em %s" % destino)
		else:
			push_error("a textura da janela nao veio")

	print("\nTETO E NAO GARANTIA: medido numa RTX 2060. Nao diz nada sobre a")
	print("maquina de quem for jogar.")
	quit(0)


func _linha(nome: String, v: Array[float]) -> void:
	if v.is_empty():
		return
	v.sort()
	print("%-26s %8.2f %8.2f %8.2f %8.2f" % [nome, v[v.size() / 2],
		v[int(v.size() * 0.90)], v[int(v.size() * 0.99)], v[v.size() - 1]])
