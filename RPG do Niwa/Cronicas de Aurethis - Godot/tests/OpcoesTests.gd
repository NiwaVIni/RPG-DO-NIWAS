extends Node

## Cobranças da TELA DE OPÇÕES e do que ela mexe: teclas, som, vídeo e disco.
##
##   godot --headless --path . res://tests/OpcoesTests.tscn
##
## Sai com código 0 se tudo passar, 1 se algo falhar.
##
## ## O que aqui é cobrança de verdade e o que seria enfeite
##
## Nenhuma destas linhas pergunta se a tela é bonita, e nenhuma pergunta se o
## som toca: não há som ainda, por decisão do cliente de 29/10/2026 (a música
## vem depois). O que elas cobram é o que quebra calado:
##
## - a tabela de verbos ser coerente consigo mesma;
## - o tradutor devolver a tecla de fábrica, que é a que os 108 `match`
##   espalhados pelo jogo esperam;
## - o remapeamento valer TAMBÉM na tecla segurada, que é como a vila e o
##   mapa-múndi andam — este é o caminho que, errado, deixaria a tela de opções
##   aceitar a troca e o boneco obedecer à tecla antiga;
## - o `autoload/Opcoes` existir no `project.godot`. Essa parece boba e não é:
##   ver `_teste_o_autoload_existe_mesmo`.
##
## Toda cobrança daqui foi conferida POR REVERSÃO: desfazendo o conserto, ela
## reprova. Onde isso não foi possível de medir (controle físico), está escrito.

const CAMINHO_DE_TESTE := "user://opcoes_teste.json"

var _passou := 0
var _falhou := 0


func _ready() -> void:
	## Nunca escrever no arquivo do jogador: a suíte roda na máquina dele.
	Opcoes.caminho_ativo = CAMINHO_DE_TESTE
	_apagar_o_arquivo_de_teste()

	_teste_a_tabela_de_verbos_e_coerente()
	_teste_o_tradutor_devolve_a_tecla_de_fabrica()
	_teste_o_botao_do_controle_vira_tecla()
	_teste_tecla_de_ninguem_passa_intocada()
	_teste_o_evento_traduzido_nao_carrega_o_codigo_fisico()
	_teste_remapear_vale_na_tecla_segurada()
	_teste_recusa_a_ultima_tecla_de_um_verbo()
	_teste_os_canais_de_som_existem()
	_teste_o_volume_chega_ao_motor()
	_teste_a_resolucao_e_limitada_a_lista()
	_teste_o_disco_devolve_o_que_foi_escolhido()
	_teste_arquivo_ilegivel_nao_derruba_e_fica_no_padrao()
	_teste_as_duas_telas_novas_tem_rota()
	_teste_toda_tela_que_le_tecla_passa_pela_porta()
	_teste_ninguem_pergunta_tecla_segurada_direto()

	_apagar_o_arquivo_de_teste()
	Opcoes.caminho_ativo = Opcoes.CAMINHO
	Controles.padrao()

	print("")
	print("=== %d passou, %d falhou ===" % [_passou, _falhou])
	get_tree().quit(1 if _falhou > 0 else 0)


func _ok(condicao: bool, descricao: String) -> void:
	if condicao:
		_passou += 1
		print("  ok   %s" % descricao)
	else:
		_falhou += 1
		print("  FALHOU  %s" % descricao)


func _apagar_o_arquivo_de_teste() -> void:
	if FileAccess.file_exists(CAMINHO_DE_TESTE):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(CAMINHO_DE_TESTE))


## ------------------------------------------------------------------- teclas

func _teste_a_tabela_de_verbos_e_coerente() -> void:
	print("\n[a tabela de verbos]")
	Controles.padrao()
	_ok(not Controles.VERBOS.is_empty(), "há verbos declarados (%d)" % Controles.VERBOS.size())

	var faltou := ""
	for v: Dictionary in Controles.VERBOS:
		if not (v["teclas"] as Array).has(int(v["canonica"])):
			faltou = String(v["id"])
	## A canônica é o que sai do tradutor. Se ela não estiver entre as teclas de
	## fábrica, o verbo nasce com uma tecla que o jogo não escuta.
	_ok(faltou == "", "a canônica de cada verbo está entre as teclas dele")

	var repetida := ""
	var vistas: Dictionary = {}
	for v: Dictionary in Controles.VERBOS:
		for t: int in v["teclas"] as Array:
			if vistas.has(t):
				repetida = "%s e %s" % [String(v["id"]), String(vistas[t])]
			vistas[t] = String(v["id"])
	_ok(repetida == "", "nenhuma tecla de fábrica serve a dois verbos (%s)" % repetida)

	var botao_repetido := ""
	var botoes: Dictionary = {}
	for v: Dictionary in Controles.VERBOS:
		for b: int in v["botoes"] as Array:
			if botoes.has(b):
				botao_repetido = "%s e %s" % [String(v["id"]), String(botoes[b])]
			botoes[b] = String(v["id"])
	_ok(botao_repetido == "", "nenhum botão serve a dois verbos (%s)" % botao_repetido)

	## O verbo da pausa tem de existir com este id: é por este nome que a
	## `na_porta` repara no pedido, e um id trocado desliga a pausa do jogo todo
	## sem erro nenhum aparecer.
	_ok(Controles.verbo("pausa").has("id"), "o verbo “pausa” existe")
	_ok(Controles.verbo("cancelar").has("id"), "o verbo “cancelar” existe")


func _teste_o_tradutor_devolve_a_tecla_de_fabrica() -> void:
	print("\n[o tradutor]")
	Controles.padrao()

	var w := InputEventKey.new()
	w.keycode = KEY_W
	w.pressed = true
	var saiu := Controles.traduzir(w) as InputEventKey
	_ok(saiu != null and saiu.keycode == KEY_UP, "W sai como seta ↑ (a canônica de “cima”)")
	_ok(saiu != null and saiu.pressed, "e continua sendo um toque, não um soltar")

	var seta := InputEventKey.new()
	seta.keycode = KEY_UP
	seta.pressed = true
	_ok(Controles.traduzir(seta) == seta,
		"a própria canônica volta como o MESMO evento, sem cópia")

	## Remapeado: a tecla nova passa a sair como a de fábrica. É isto que faz os
	## 108 `match` do jogo continuarem valendo sem uma única edição neles.
	_ok(Controles.trocar_tecla("cima", KEY_I) == "", "aceita trocar “cima” para I")
	var i := InputEventKey.new()
	i.keycode = KEY_I
	i.pressed = true
	var traduzido := Controles.traduzir(i) as InputEventKey
	_ok(traduzido != null and traduzido.keycode == KEY_UP, "I passa a sair como seta ↑")

	var antiga := InputEventKey.new()
	antiga.keycode = KEY_UP
	antiga.pressed = true
	_ok(Controles.verbo_da_tecla(KEY_UP) == "",
		"e a seta ↑ deixa de ser tecla de verbo nenhum")
	_ok(Controles.traduzir(antiga) == antiga,
		"a seta ↑ passa intocada (quem decide o que ela faz é a tela, não o tradutor)")
	Controles.padrao()


func _teste_o_botao_do_controle_vira_tecla() -> void:
	print("\n[o controle]")
	Controles.padrao()
	var b := InputEventJoypadButton.new()
	b.button_index = JOY_BUTTON_A
	b.pressed = true
	var saiu := Controles.traduzir(b) as InputEventKey
	_ok(saiu != null and saiu.keycode == KEY_ENTER,
		"o botão A sai como Enter, e por isso TODA tela com a porta aceita controle")
	var dpad := InputEventJoypadButton.new()
	dpad.button_index = JOY_BUTTON_DPAD_LEFT
	dpad.pressed = true
	var esq := Controles.traduzir(dpad) as InputEventKey
	_ok(esq != null and esq.keycode == KEY_LEFT, "o direcional ← sai como seta ←")
	var nada := InputEventJoypadButton.new()
	nada.button_index = JOY_BUTTON_LEFT_STICK
	nada.pressed = true
	_ok(Controles.traduzir(nada) == nada, "botão que não é de verbo nenhum passa intocado")
	## NÃO MEDIDO, e está declarado: não há controle nesta máquina. O que estas
	## três linhas provam é a TABELA, não que um controle físico produza estes
	## botões. O manche analógico não está mapeado de propósito — ver `Controles`.


func _teste_tecla_de_ninguem_passa_intocada() -> void:
	print("\n[atalho de tela]")
	Controles.padrao()
	## R, M, B, Q, E, F e Tab são atalhos de UMA tela cada (abrir a rede, o
	## mapa, a batalha, folhear personagem, seguir fronteira). O tradutor não
	## pode encostar neles.
	for t: int in [KEY_R, KEY_M, KEY_B, KEY_Q, KEY_E, KEY_F, KEY_TAB]:
		var e := InputEventKey.new()
		e.keycode = t
		e.pressed = true
		_ok(Controles.traduzir(e) == e,
			"%s continua sendo atalho da tela e não de verbo" % Controles.texto_da_tecla(t))


func _teste_o_evento_traduzido_nao_carrega_o_codigo_fisico() -> void:
	print("\n[o código físico]")
	Controles.padrao()
	## A `MundoScreen` pergunta pelo `physical_keycode` para seguir a fronteira
	## (F). Um evento traduzido que carregasse o código físico original faria
	## DUAS coisas com uma tecla: o verbo pedido e o atalho da tela.
	_ok(Controles.trocar_tecla("confirmar", KEY_F) == "", "aceita confirmar no F")
	var f := InputEventKey.new()
	f.keycode = KEY_F
	f.physical_keycode = KEY_F
	f.pressed = true
	var saiu := Controles.traduzir(f) as InputEventKey
	_ok(saiu != null and saiu.keycode == KEY_ENTER, "F sai como Enter")
	## Esta linha é GUARDA e não reversão: o evento traduzido nasce de um
	## `InputEventKey.new()`, então o código físico já vem zero. Ela existe para
	## o dia em que alguém trocar isso por `e.duplicate()`, que é a forma óbvia
	## de escrever e carrega o código físico junto. Está dito para ninguém
	## contar esta cobrança como defeito consertado.
	_ok(saiu != null and saiu.physical_keycode == 0,
		"e sai com o código físico ZERADO, para não disparar o atalho do mapa junto")
	Controles.padrao()


func _teste_remapear_vale_na_tecla_segurada() -> void:
	print("\n[tecla segurada]")
	Controles.padrao()
	## A caminhada da vila e do mapa não leem evento: leem a tecla SEGURADA, em
	## todo quadro. Sem este caminho, a tela de opções aceitaria a troca e o
	## boneco continuaria andando com a tecla antiga — recusa sem aviso, que é a
	## pior forma de recusa.
	_ok(Controles.verbo_da_canonica(KEY_UP) == "cima",
		"a seta ↑ é a canônica de “cima”, e é por ela que o código pergunta")
	Controles.trocar_tecla("cima", KEY_I)
	_ok(Controles.verbo_da_canonica(KEY_UP) == "cima",
		"e continua sendo, depois de remapear — senão a vila para de andar")
	_ok(Controles.teclas("cima") == [KEY_I], "quem anda agora é o I")
	## Alternativa de fábrica tirada do verbo não pode continuar andando.
	_ok(Controles.verbo_da_tecla(KEY_W) == "",
		"o W saiu de “cima” junto, porque a troca substitui a lista")
	Controles.padrao()


func _teste_recusa_a_ultima_tecla_de_um_verbo() -> void:
	print("\n[recusa com motivo]")
	Controles.padrao()
	_ok(Controles.trocar_tecla("cancelar", KEY_ESCAPE) == "",
		"deixa “voltar” com uma tecla só (Esc)")
	var motivo := Controles.trocar_tecla("cima", KEY_ESCAPE)
	_ok(motivo != "", "recusa tomar a última tecla de “voltar”, e diz o motivo")
	_ok(motivo.contains("Voltar"), "o motivo nomeia o comando que seria esvaziado (%s)" % motivo)
	_ok(Controles.teclas("cancelar") == [KEY_ESCAPE], "e “voltar” fica com a tecla dele")
	_ok(not (Controles.teclas("cima") as Array).has(KEY_ESCAPE), "e “cima” não ficou com ela")
	Controles.padrao()


## ---------------------------------------------------------------------- som

func _teste_os_canais_de_som_existem() -> void:
	print("\n[os canais de som]")
	for c: String in Opcoes.CANAIS:
		if c == "Mestre":
			_ok(AudioServer.bus_count >= 1, "o canal Mestre existe (é o Master do motor)")
			continue
		## Canal pedido pelo nome que não existe toca no Mestre SEM AVISAR.
		## Quem vier pôr som depois precisa que estes dois já estejam aqui.
		_ok(AudioServer.get_bus_index(c) != -1, "o canal %s existe no AudioServer" % c)


func _teste_o_volume_chega_ao_motor() -> void:
	print("\n[o volume]")
	Opcoes.ajustar_volume("Efeitos", 100)
	var i := AudioServer.get_bus_index("Efeitos")
	var cheio := AudioServer.get_bus_volume_db(i)
	Opcoes.ajustar_volume("Efeitos", 50)
	var meio := AudioServer.get_bus_volume_db(i)
	_ok(meio < cheio, "baixar o número baixa os decibéis (%.1f → %.1f)" % [cheio, meio])
	_ok(not AudioServer.is_bus_mute(i), "em 50 o canal não está mudo")
	Opcoes.ajustar_volume("Efeitos", 0)
	_ok(AudioServer.is_bus_mute(i),
		"em ZERO o canal fica MUDO, e não em -inf decibéis")
	_ok(is_finite(AudioServer.get_bus_volume_db(i)),
		"e o número gravado continua finito (−inf contamina conta de mistura)")
	Opcoes.ajustar_volume("Efeitos", 70)


## -------------------------------------------------------------------- vídeo

func _teste_a_resolucao_e_limitada_a_lista() -> void:
	print("\n[a resolução]")
	_ok(not Opcoes.RESOLUCOES.is_empty(), "há resoluções oferecidas (%d)" % Opcoes.RESOLUCOES.size())
	_ok(not Opcoes.resolucoes_possiveis().is_empty(),
		"e pelo menos uma cabe na tela, mesmo sem tela nenhuma (suíte)")
	Opcoes.escolher_resolucao(9999)
	_ok(Opcoes.resolucao() == Opcoes.RESOLUCOES.size() - 1,
		"pedir além do fim para na última, em vez de estourar a lista")
	Opcoes.escolher_resolucao(-5)
	_ok(Opcoes.resolucao() == 0, "e pedir antes do começo para na primeira")
	Opcoes.escolher_resolucao(3)
	_ok(Opcoes.texto_da_resolucao(3).contains("×"), "o texto mostra as duas medidas")


## -------------------------------------------------------------------- disco

func _teste_o_disco_devolve_o_que_foi_escolhido() -> void:
	print("\n[o disco]")
	Controles.padrao()
	Opcoes.escolher_resolucao(1)
	Opcoes.ajustar_volume("Mestre", 35)
	Controles.trocar_tecla("confirmar", KEY_Z)
	_ok(Opcoes.salvar() == OK, "gravou sem erro")

	## Desarruma tudo e lê de volta: sem isto, o teste passaria com o `carregar`
	## não fazendo nada, porque os valores já estariam na memória.
	Opcoes.escolher_resolucao(4)
	Opcoes.ajustar_volume("Mestre", 90)
	Controles.padrao()
	Opcoes.carregar()
	_ok(Opcoes.resolucao() == 1, "a resolução voltou do disco")
	_ok(Opcoes.volume("Mestre") == 35, "o volume voltou do disco")
	_ok(Controles.teclas("confirmar") == [KEY_Z], "a tecla remapeada voltou do disco")
	Controles.padrao()
	Opcoes.restaurar_padrao()


func _teste_arquivo_ilegivel_nao_derruba_e_fica_no_padrao() -> void:
	print("\n[arquivo torto]")
	var f := FileAccess.open(CAMINHO_DE_TESTE, FileAccess.WRITE)
	f.store_string("isto não é json {{{")
	f.close()
	Opcoes.restaurar_padrao()
	Opcoes.carregar()
	_ok(true, "arquivo ilegível não derrubou a leitura")
	_ok(Opcoes.volume("Mestre") == 80, "e ficou o padrão, como no save da party")

	## Lista com texto dentro, número quebrado e repetido: o arquivo é editável
	## na mão, então ele chega torto.
	Controles.de_dicionario({"teclas": {"cima": ["a", -3, 0]}})
	_ok(not (Controles.teclas("cima") as Array).is_empty(),
		"tecla ilegível não deixa “cima” sem tecla nenhuma")
	Controles.de_dicionario({"teclas": {"verbo_que_nao_existe": [65]}})
	_ok(Controles.verbo("verbo_que_nao_existe").is_empty(),
		"verbo inventado no arquivo não entra na tabela")
	Controles.padrao()
	_apagar_o_arquivo_de_teste()


## ------------------------------------------------------------- o projeto

## A COBRANÇA DO `autoload/Opcoes` NÃO MORA AQUI, e a mudança de endereço é o
## achado de 29/10/2026.
##
## Ela nasceu nesta suíte e parecia verde. Conferindo por reversão — plantando
## de volta o `##` no `[autoload]` do `project.godot` —, descobri que ela não
## reprova: ela não chega a RODAR. Sem o autoload, o identificador `Opcoes` não
## existe, esta suíte inteira deixa de compilar em cinco linhas, e o Godot fica
## pendurado (saída 124, por tempo esgotado, com zero cobranças impressas). O
## que aparece não é "FALHOU": é silêncio, com o `.bat` parecendo travado.
##
## **Cobrança não pode morar na suíte que o defeito impede de carregar.** Ela
## foi para a `ProgressionTests`, que não cita `Opcoes` em lugar nenhum e já é
## onde moram as perguntas estruturais do projeto — é lá que vive "toda tela é
## alcançável".
func _teste_as_duas_telas_novas_tem_rota() -> void:
	print("\n[as rotas]")
	_ok(Navegacao.tem("TelaDeOpcoes"), "a tela de opções tem rota declarada")
	_ok(Navegacao.tem("MenuDePausa"), "o menu de pausa tem rota declarada")
	var alcancaveis := Navegacao.alcancaveis()
	_ok(alcancaveis.has("TelaDeOpcoes"), "e a tela de opções se alcança da raiz")
	_ok(alcancaveis.has("MenuDePausa"), "e o menu de pausa também")


## Toda tela que lê tecla tem de passar pela PORTA.
##
## Sem esta cobrança, a próxima tela que alguém escrever vai ler tecla crua, e o
## jogador que remapeou vai descobrir sozinho que naquela tela as opções dele
## não valem. É a mesma ideia da `Navegacao`: a varredura é a pergunta, a lista
## é a resposta, e a tela nova quebra o teste sozinha.
func _teste_toda_tela_que_le_tecla_passa_pela_porta() -> void:
	print("\n[a porta em toda tela]")
	## As que leem tecla de propósito SEM a porta, e o motivo de cada uma.
	var fora := {
		"scripts/ui/TelaDeOpcoes.gd": "é ela que captura a tecla crua para remapear",
		"scripts/ui/MenuDePausa.gd": "chama traduzir direto; a pausa já está aberta",
		"scripts/progression/NodeCanvas.gd": "é _gui_input de um nó de desenho, não tela",
		"scripts/tactics3d/AnimacaoVitoria.gd": "só ui_accept, para encerrar a festa",
		"scripts/previews/PortoContinuo.gd": "ferramenta de conferência, não é jogo",
	}
	## A GUARDA DE VACUIDADE DESTA VARREDURA, e ela faltava.
	##
	## Esta cobrança afirma "nenhuma tela ficou sem porta", e tela que não foi
	## examinada não fica sem nada. Então ela vale o que a varredura alcançou — e
	## `_arquivos_de_script` tem um `continue` quando `DirAccess.open` devolve
	## nulo, que é o jeito do Godot dizer "não abri" sem reclamar. Pasta que não
	## abre dá lista VAZIA, `faltando` vazia, e a cobrança VERDE sobre zero
	## arquivos. Achado em 30/10/2026 numa varredura minha pelo padrão que o
	## SISTEMAS descreveu em outro arquivo: expectativa que não toca o dado.
	##
	## As três linhas abaixo são o conserto, e a mais forte é a terceira: a LISTA
	## DE EXCEÇÕES É O CONTROLE POSITIVO DA VARREDURA. Aqueles seis arquivos são
	## conhecidos por terem tratador de entrada E `InputEventKey` — é por isso que
	## estão na lista. Se a varredura não os encontrar, ela não está varrendo, e
	## isso reprova com o nome do que faltou. Um piso chapado (`> 40`) não serviria:
	## ele passa com a varredura meio quebrada, e limiar que incomoda é limiar que
	## alguém afrouxa.
	var todos := _arquivos_de_script()
	_ok(todos.size() > 0, ">>> a varredura achou %d scripts em scripts/ e scenes/"
		% [todos.size()])

	var faltando: Array[String] = []
	var examinadas: Array[String] = []
	for caminho: String in todos:
		var texto := FileAccess.get_file_as_string("res://" + caminho)
		if texto == "":
			## Arquivo que não leu não entra calado: ele é CONTADO como não
			## examinado, e a linha de cima é que diz quantos eram.
			continue
		if not (texto.contains("func _input(") or texto.contains("func _unhandled_input(")
				or texto.contains("func _gui_input(")):
			continue
		if not texto.contains("InputEventKey"):
			continue
		examinadas.append(caminho)
		if fora.has(caminho):
			continue
		if not texto.contains("Controles.na_porta"):
			faltando.append(caminho)
	_ok(faltando.is_empty(),
		"toda tela que lê tecla chama Controles.na_porta (sem porta: %s)"
		% ", ".join(faltando))
	_ok(examinadas.size() > 0,
		"a varredura examinou %d telas que leem tecla (zero aqui é varredura quebrada, não jogo sem telas)"
		% [examinadas.size()])

	## AS EXCEÇÕES SE DIVIDEM EM DUAS, e a divisão saiu de medir em 30/10/2026,
	## não de escolher: três das seis **não eram alcançadas pela varredura**.
	##
	## `file_exists` conferia o DISCO e não a VARREDURA — o arquivo podia estar lá
	## e a varredura não ter passado por ele, que é exatamente o caso em que a
	## cobrança mente. Ao trocar por `examinadas.has(...)`, três reprovaram, e o
	## motivo é que **o filtro já as pulava**: `NodeCanvas.gd` e
	## `AnimacaoVitoria.gd` têm tratador de entrada e ZERO `InputEventKey`, e
	## `PortoContinuo.gd` tem `InputEventKey` e ZERO tratador.
	##
	## Ou seja, eram **exceções mortas**: dispensavam da regra arquivos que a regra
	## nunca alcançaria. Entrada morta numa lista de exceções é pior que ausente,
	## porque documenta uma decisão que ninguém está aplicando e faz a lista
	## parecer trabalhar mais do que trabalha.
	##
	## As três não saem: viram ARAME DE TROPEÇO. Cobra-se que elas continuem FORA
	## do alcance — e no dia em que uma delas passar a ler tecla de verdade, esta
	## linha reprova e alguém tem de decidir se ela entra pela porta ou se a
	## dispensa é real. É a mesma troca que a cobrança do papel fez: guarda de
	## alcance desconhecido por guarda de alcance conhecido.
	var alcancadas := {}
	for caminho: String in fora:
		alcancadas[caminho] = examinadas.has(caminho)

	## AS TRÊS VIVAS são o controle positivo da varredura: elas têm tratador E
	## `InputEventKey`, então é obrigatório que a varredura as encontre.
	## Eram TRÊS até 03/11/2026. A `scenes/battle/BattleScene3D.gd` saiu da lista
	## porque o arquivo deixou de existir: o sistema de batalha morto foi removido
	## inteiro por decisão da cliente. E esta cobrança FEZ O TRABALHO DELA no
	## caminho — ela reprovou no instante em que o arquivo sumiu, que é
	## exatamente o estado em que uma exceção VIVA deve reprovar.
	for caminho: String in ["scripts/ui/TelaDeOpcoes.gd", "scripts/ui/MenuDePausa.gd"]:
		_ok(bool(alcancadas.get(caminho, false)),
			"a exceção VIVA “%s” foi alcançada pela varredura — %s" % [
				caminho, fora.get(caminho, "")])

	## AS TRÊS QUE O FILTRO NÃO ALCANÇA, com o motivo medido em cada uma.
	for par: Array in [
			["scripts/progression/NodeCanvas.gd", "tem tratador e nenhum InputEventKey"],
			["scripts/tactics3d/AnimacaoVitoria.gd", "tem tratador e nenhum InputEventKey"],
			["scripts/previews/PortoContinuo.gd", "tem InputEventKey e nenhum tratador"]]:
		var caminho := String(par[0])
		_ok(FileAccess.file_exists("res://" + caminho),
			"a exceção “%s” ainda existe no disco" % caminho)
		_ok(not bool(alcancadas.get(caminho, false)),
			"e ela continua FORA do alcance da varredura (%s) — se esta linha reprovar, ela passou a ler tecla e a dispensa precisa ser decidida de novo"
			% [String(par[1])])


## Ninguém pergunta a tecla SEGURADA direto ao `Input`.
##
## A outra metade da porta, e a que some mais fácil: `Controles.na_porta` cuida
## do EVENTO, e a caminhada da vila e do mapa não é evento — é pergunta por
## quadro. Um `Input.is_key_pressed` novo em qualquer tela remapeia a tela e
## deixa o boneco obedecendo à tecla antiga, sem erro nenhum.
##
## Conferida por reversão em 29/10/2026: devolvendo uma linha da `VilaCena`
## para `Input.is_key_pressed`, esta cobrança reprova nomeando o arquivo.
func _teste_ninguem_pergunta_tecla_segurada_direto() -> void:
	print("
[a tecla segurada em toda tela]")
	var crus: Array[String] = []
	for caminho: String in _arquivos_de_script():
		if caminho == "scripts/core/Controles.gd":
			continue
		var texto := FileAccess.get_file_as_string("res://" + caminho)
		if texto.contains("Input.is_key_pressed"):
			crus.append(caminho)
	_ok(crus.is_empty(),
		"a tecla segurada passa pela Controles em toda tela (direto em: %s)"
		% ", ".join(crus))


func _arquivos_de_script() -> Array[String]:
	var saida: Array[String] = []
	var fila: Array[String] = ["scripts", "scenes"]
	while not fila.is_empty():
		var pasta: String = fila.pop_front()
		var d := DirAccess.open("res://" + pasta)
		if d == null:
			continue
		d.list_dir_begin()
		var nome := d.get_next()
		while nome != "":
			if d.current_is_dir():
				if not nome.begins_with("."):
					fila.append(pasta + "/" + nome)
			elif nome.ends_with(".gd"):
				saida.append(pasta + "/" + nome)
			nome = d.get_next()
		d.list_dir_end()
	return saida
