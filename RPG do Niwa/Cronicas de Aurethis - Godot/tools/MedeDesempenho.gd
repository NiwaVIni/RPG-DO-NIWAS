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
	## ESTE AVISO SO AVISAVA, E AGORA RECUSA.
	##
	## Ele dizia "vai medir a TELA DE TITULO, nao o jogo" e seguia rodando: a
	## medida saia com a cara de medida de batalha. Guarda que avisa e continua
	## nao e guarda, e `push_warning` nao reprova nada nem para ninguem.
	##
	## A capacidade de medir o titulo NAO foi tirada: ficou EXPLICITA, com
	## `--medir-titulo`. Decisao minha, declarada aqui: nenhum `.bat` da arvore
	## invoca esta ferramenta (varrido), entao a recusa nao quebra caminho.
	var bandeiras := OS.get_cmdline_user_args()
	if bandeiras.is_empty():
		push_error("sem bandeira nenhuma esta ferramenta mede a TELA DE TITULO. "
			+ "Use --demo-auto (a IA joga os dois lados, com turno de inimigo), "
			+ "--demo-ocioso (campo na tela e NINGUEM age: o controle negativo) "
			+ "ou --medir-titulo, se o titulo for o que voce quer medir.")
		quit(1)
		return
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

	## DESLIGAR A SINCRONIA DE DENTRO, E PROVAR QUE PEGOU.
	##
	## O "quadro inteiro" medido aqui e RELOGIO DE PAREDE entre dois
	## `process_frame`, e portanto INCLUI a espera de vsync. Com sincronia
	## ligada, p50 de 16,6 ms nao diz "o jogo gasta 16,6": diz 1000/60.
	##
	## O cabecalho deste arquivo afirma, desde 29/10, que rodar com
	## `--disable-vsync` deu o mesmo 17,0 ms e que por isso o relogio media
	## ESPERA. Essa inferencia pode estar INVERTIDA: sem espera, 17 ms seria
	## trabalho de verdade, e o jogo nao teria folga nenhuma a 60 fps. A outra
	## leitura e que a bandeira nunca pegou — `--disable-vsync` e do Godot 3; no
	## 4 quem manda e `DisplayServer.window_set_vsync_mode`. Ninguem conferiu.
	##
	## Entao aqui se desliga pela API do 4 e se LE DE VOLTA. Modo lido sai
	## impresso ao lado das bandeiras, pela mesma regra: medida que nao diz em
	## que condicao foi feita nao se confere — e esta ferramenta e reincidente.
	if bandeiras.has("--sem-vsync"):
		DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
		for _v in 10:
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
	print("janela %dx%d, %d quadros medidos apos %d de aquecimento"
		% [tela.x, tela.y, QUADROS, AQUECIMENTO])
	## A CONDICAO INTEIRA, e nao a parte que eu me lembrei de olhar.
	##
	## O cabecalho deste arquivo ja diz que medida sem condicao nao se
	## confere, e foi por isso que a JANELA passou a sair impressa. A mesma
	## medida violava a mesma regra em outra dimensao: o numero de 29/10 do
	## item 6.6 saiu como "batalha em campo", e essa frase descreve
	## `--demo-auto` e `--demo-ocioso` IGUALMENTE — num ha turno de inimigo
	## em todo quadro, no outro nao ha NENHUM. Quem leu nao tinha como saber.
	##
	## Imprime a LISTA CRUA e completa de proposito: imprimir so as
	## bandeiras conhecidas repete o defeito em escala menor, porque a
	## bandeira que importa amanha e a que ninguem listou hoje.
	print("bandeiras recebidas: %s" % [
		"(nenhuma)" if bandeiras.is_empty() else ", ".join(bandeiras)])
	## E O QUE ELAS SIGNIFICAM PARA ESTA MEDIDA, porque a lista crua nao
	## diz: o que separa as duas corridas e se a IA DECIDE nestes quadros.
	## A SINCRONIA COMO ELA ESTA DE FATO, lida do servidor e nao suposta — e o
	## `Engine.max_fps`, que trava quadro INDEPENDENTE de vsync e seria uma
	## segunda condicao nao registrada se ficasse de fora.
	var vs := DisplayServer.window_get_vsync_mode()
	## TIPO EXPLICITO: `{...}.get()` devolve Variant, e inferir dele e erro
	## de compilacao nesta arvore (aviso tratado como erro). Ja me pegou antes.
	var nome_vs: String = {
		DisplayServer.VSYNC_DISABLED: "DESLIGADA",
		DisplayServer.VSYNC_ENABLED: "LIGADA",
		DisplayServer.VSYNC_ADAPTIVE: "adaptativa",
		DisplayServer.VSYNC_MAILBOX: "mailbox",
	}.get(vs, "desconhecida(%d)" % vs)
	print("sincronia vertical: %s (lida de volta) | Engine.max_fps = %d" % [
		nome_vs, Engine.max_fps])
	print("turno de inimigo durante a medida: %s\n" % [
		"SIM (--demo-auto: a IA joga os dois lados)"
		if bandeiras.has("--demo-auto")
		else "NAO (ninguem age; serve de CONTROLE NEGATIVO da IA)"])
	print("%-26s %8s %8s %8s %8s" % ["", "p50", "p90", "p99", "max"])
	_linha("quadro inteiro (ms)", quadro)
	## QUANTOS QUADROS RUINS EM QUANTOS MEDIDOS — contados, nao inferidos do
	## percentil.
	##
	## Percentil diz ONDE esta o corte; nao diz quantos passaram de um corte
	## escolhido. Sao perguntas diferentes e deduzir uma da outra e inventar o
	## numero que falta. E "o rabo apareceu" e binario: a 1 em 10, estes 420
	## quadros deveriam dar uns 42, entao 3 e 40 sao resultados completamente
	## diferentes e os dois contariam como "apareceu".
	##
	## 16,7 ms e o orcamento de 60 fps; 33,4 e o dobro, que e onde o engasgo
	## fica visivel sem ninguem procurar.
	_contar_acima("quadros acima do orcamento", quadro, 16.7)
	_contar_acima("quadros acima do DOBRO", quadro, 33.4)
	## CONTROLE POSITIVO DA PROPRIA CONTAGEM, com corte baixo de proposito.
	##
	## Pedido do SISTEMAS depois de o leitor de .pck dele devolver "0
	## ARQUIVOS" por estar lendo o layout errado: **zero que confirma a
	## hipotese e o zero mais perigoso que existe.** Se um dos modos der
	## ZERO quadros ruins, essa linha diz se a contagem esta viva. Com corte
	## de 1 ms praticamente todo quadro tem de contar; se ESTA der zero, o
	## que morreu foi o contador e nao o rabo.
	_contar_acima("CONTROLE acima de 1ms", quadro, 1.0)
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


## Quantos valores da amostra passaram de um corte, COM o denominador ao lado.
##
## Amostra vazia sai escrita e nao como zero: "0 de 0" parece resultado e nao
## e. E amostra que nao observou nenhum caso nao prova ausencia — por isso a
## linha diz quantos seriam ESPERADOS a 1 em 10, que e a taxa que o item 6.6
## publicou. Zero contra 42 esperados e noticia; zero contra 2 nao e.
func _contar_acima(nome: String, v: Array[float], corte: float) -> void:
	if v.is_empty():
		print("%-26s SEM MEDIDA — amostra vazia, nao e zero" % nome)
		return
	var quantos := 0
	for t: float in v:
		if t > corte:
			quantos += 1
	print("%-26s %d de %d (%.1f%%) acima de %.1f ms | a 1 em 10 seriam ~%d" % [
		nome, quantos, v.size(), 100.0 * float(quantos) / float(v.size()),
		corte, v.size() / 10])


func _linha(nome: String, v: Array[float]) -> void:
	if v.is_empty():
		return
	v.sort()
	print("%-26s %8.2f %8.2f %8.2f %8.2f" % [nome, v[v.size() / 2],
		v[int(v.size() * 0.90)], v[int(v.size() * 0.99)], v[v.size() - 1]])
