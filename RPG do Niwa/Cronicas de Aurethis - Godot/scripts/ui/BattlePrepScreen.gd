class_name BattlePrepScreen
extends CanvasLayer

## A tela antes da batalha: mostra QUEM o jogador vai levar, e só isso.
##
## Pedido do cliente em 13/09/2026: "apenas apareça quem eu irei levar para a
## batalha". Slot, BP, trilha e build saíram desta tela (ADR-004: não existe
## sistema de builds). Quem entra em campo se escolhe no acampamento.
##
## Não desenha nada com imagem própria: a paleta e as peças vêm de `TelaEstilo`,
## as mesmas da rede, para as duas telas parecerem o mesmo jogo.

## O jogador confirmou e a batalha pode montar.
signal comecar()
## Quer voltar ao acampamento para mudar quem vai.
signal voltar()

## Repartição do miolo entre a lista de quem entra e o painel de detalhe.
## Deixou de ser uma largura em pixel: em pixel, a lista ficava espremida em
## monitor pequeno e o detalhe virava uma tira em monitor grande.
const RAZAO_LISTA := 2.2
const RAZAO_DETALHE := 1.0

var _loadout: PartyLoadout = null
var _nomes: Array[String] = []
var _i := 0
var _escala := 1.0
var _estreito := false

var _raiz: Control = null
var _titulo: Label = null
var _sub: Label = null
var _rolagem: ScrollContainer = null
var _lista: VBoxContainer = null
var _painel: PanelContainer = null
var _conteudo: VBoxContainer = null
var _dica: Label = null
var _rodape: HBoxContainer = null
var _coluna: VBoxContainer = null
var _miolo: BoxContainer = null
## Uma linha por pessoa, na mesma ordem, para a rolagem saber a quem seguir.
var _linhas: Array[PanelContainer] = []


func _ready() -> void:
	layer = 55
	_montar()
	## Sem isto o layout só era refeito quando o conteúdo mudava: arrastar a
	## borda da janela deixava a tela no arranjo do tamanho anterior.
	get_viewport().size_changed.connect(_ajustar)
	visible = false
	set_process(false)


## --- Montagem ----------------------------------------------------------------

## Toda a tela em container aninhado.
##
## O manual do Godot é literal: filho de `Container` "abre mão da própria
## capacidade de posicionamento", e `position`/`size` escritos à mão são
## ignorados ou desfeitos no próximo redimensionamento. A montagem anterior
## calculava cinco retângulos em pixel numa função só, e o custo apareceu na
## tela: a dica de controles era desenhada POR CIMA do painel de detalhe, porque
## as duas contas de posição não sabiam uma da outra, e a lista ficava com um
## palmo de vazio embaixo quando o grupo era pequeno, porque a altura dela era
## uma fração fixa em vez do que sobrava.
##
## Agora quem reparte espaço é `size_flags` + `stretch_ratio`, e sobra UM número
## de layout no arquivo inteiro: a razão entre lista e detalhe.
func _montar() -> void:
	_raiz = Control.new()
	_raiz.set_anchors_preset(Control.PRESET_FULL_RECT)
	_raiz.mouse_filter = Control.MOUSE_FILTER_PASS
	add_child(_raiz)

	## Cortina opaca: esta tela cobre o jogo inteiro, não flutua sobre ele.
	var cortina := ColorRect.new()
	cortina.set_anchors_preset(Control.PRESET_FULL_RECT)
	cortina.color = TelaEstilo.FUNDO_FORTE
	cortina.mouse_filter = Control.MOUSE_FILTER_STOP
	_raiz.add_child(cortina)

	_coluna = TelaEstilo.moldura_de_tela(_raiz, _escala)

	var cab := VBoxContainer.new()
	cab.name = "Cabecalho"
	cab.add_theme_constant_override("separation", 2)
	_coluna.add_child(cab)
	_titulo = TelaEstilo.rotulo_linha("Quem vai para a batalha", 24, TelaEstilo.TEXTO)
	cab.add_child(_titulo)
	_sub = TelaEstilo.rotulo_linha("", 12, TelaEstilo.TEXTO_FRACO)
	cab.add_child(_sub)

	## O miolo é uma caixa que troca de eixo: colunas no monitor, empilhado no
	## celular. Trocar `vertical` é a mudança de arranjo inteira — não há duas
	## versões do layout para manter em sincronia.
	_miolo = BoxContainer.new()
	_miolo.name = "Miolo"
	_miolo.add_theme_constant_override("separation", 10)
	_miolo.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_miolo.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_coluna.add_child(_miolo)

	_rolagem = ScrollContainer.new()
	_rolagem.name = "Rolagem"
	_rolagem.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_rolagem.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_rolagem.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_rolagem.size_flags_stretch_ratio = RAZAO_LISTA
	_miolo.add_child(_rolagem)
	_lista = VBoxContainer.new()
	_lista.add_theme_constant_override("separation", 6)
	_lista.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_rolagem.add_child(_lista)
	## A altura da lista só é conhecida um quadro depois de as linhas nascerem;
	## refazer o encaixe no sinal evita depender de alguém chamar de novo.
	_lista.minimum_size_changed.connect(_encaixar_lista)

	_painel = PanelContainer.new()
	_painel.add_theme_stylebox_override("panel",
		TelaEstilo.caixa(TelaEstilo.FUNDO, TelaEstilo.BORDA_FRACA))
	_painel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_painel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_painel.size_flags_stretch_ratio = RAZAO_DETALHE
	_miolo.add_child(_painel)
	var rol2 := ScrollContainer.new()
	rol2.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_painel.add_child(rol2)
	_conteudo = VBoxContainer.new()
	_conteudo.add_theme_constant_override("separation", 4)
	_conteudo.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rol2.add_child(_conteudo)

	_dica = TelaEstilo.rotulo_linha("", 12, TelaEstilo.TEXTO_FRACO)
	_dica.name = "Dica"
	## Elidida em vez de cortada: a dica é uma linha longa, e um Label comum
	## pediria a linha inteira como largura mínima — foi o que fez a coluna do
	## detalhe encolher e o texto vazar por cima dela.
	_coluna.add_child(_dica)

	_rodape = HBoxContainer.new()
	_rodape.name = "Rodape"
	_rodape.add_theme_constant_override("separation", 8)
	_rodape.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_coluna.add_child(_rodape)


## --- Abrir e fechar ----------------------------------------------------------

func abrir(l: PartyLoadout) -> void:
	_loadout = l
	_nomes.clear()
	## A lista sai na ORDEM DA VEZ, e não na ordem em que o grupo foi montado.
	##
	## O cliente jogou em 23/09/2026 e disse que "dá para escolher quem começa".
	## Não dava: esta tela nunca reordenou nada (as teclas são ↑↓, Esc e Enter),
	## e a vez sempre saiu da velocidade (`TacticsBattle._nova_rodada`). O que
	## havia era uma tela PROMETENDO escolha — a lista vinha em ordem
	## alfabética, com a primeira linha destacada em azul e a Presteza nem
	## aparecendo, então mover o cursor lia como escolher quem abre a luta.
	##
	## Agora a primeira linha É quem começa, e a ordem aqui é a mesma regra do
	## motor: mais ágil antes, empate pelo nome. Uma tela que mostra a verdade
	## não precisa avisar que não se pode mexer nela.
	for n in _na_ordem_da_vez(l):
		_nomes.append(String(n))
	if _nomes.is_empty():
		## Sem ninguém não há o que preparar; deixar a tela aberta e vazia
		## prenderia o jogador antes da primeira batalha.
		push_warning("Loadout sem ninguém; pulando a preparação.")
		comecar.emit()
		return
	_i = clampi(_i, 0, _nomes.size() - 1)
	visible = true
	set_process(true)
	_atualizar()

	_raiz.modulate = Color(1, 1, 1, 0)
	var tw := create_tween()
	tw.tween_property(_raiz, "modulate:a", 1.0, 0.25).set_trans(Tween.TRANS_SINE)


func fechar() -> void:
	visible = false
	set_process(false)


func aberto() -> bool:
	return visible


## Rechamado quando a tela da rede fecha por cima desta: o slot editado lá pode
## ter mudado de build ou de nós, e a lista aqui precisa refletir isso.
func revalidar() -> void:
	if visible:
		_atualizar()


## --- Layout ------------------------------------------------------------------

## Só três coisas mudam com o tamanho da janela: a escala das fontes, a margem
## externa e o EIXO do miolo. O resto os containers refazem sozinhos.
func _ajustar() -> void:
	if _raiz == null:
		return
	var tela := _raiz.size
	if tela.x <= 4.0:
		tela = get_viewport().get_visible_rect().size
	_escala = TelaEstilo.escala_de(tela)
	_estreito = TelaEstilo.estreito(tela)

	TelaEstilo.remedir_moldura(_coluna, _escala)
	_titulo.add_theme_font_size_override("font_size", int(24.0 * _escala))
	_sub.add_theme_font_size_override("font_size", int(12.0 * _escala))
	_dica.add_theme_font_size_override("font_size", int(12.0 * _escala))
	_dica.add_theme_color_override("font_color", TelaEstilo.TEXTO_FRACO)
	## Em retrato a dica sai: ela é uma linha de teclado, e teclado não é o que
	## se usa numa tela dessa largura.
	_dica.visible = not _estreito

	## Retrato: lista em cima, detalhe embaixo. Painel lateral numa tela estreita
	## deixaria as duas colunas ilegíveis em vez de uma legível.
	_miolo.vertical = _estreito
	_miolo.add_theme_constant_override("separation", int(roundf(10.0 * _escala)))
	_encaixar_lista()


## Em retrato a lista para de crescer quando acaba o grupo.
##
## Empilhada, ela dividia a altura por razão fixa e, com cinco pessoas numa tela
## de celular, sobrava meio palmo de nada entre a lista e o detalhe. Aqui a
## altura dela é a do conteúdo, com teto de 45% da tela para um grupo grande não
## empurrar o detalhe para fora; quem fica com a sobra é o detalhe, que é o
## texto longo. Em paisagem a divisão volta a ser por razão, que é o certo: lá
## as duas colunas dividem LARGURA e as duas têm o que mostrar.
func _encaixar_lista() -> void:
	if _rolagem == null or _raiz == null:
		return
	if not _estreito:
		_rolagem.size_flags_vertical = Control.SIZE_EXPAND_FILL
		_rolagem.custom_minimum_size.y = 0.0
		return
	_rolagem.size_flags_vertical = Control.SIZE_FILL
	var alto := _lista.get_combined_minimum_size().y if _lista else 0.0
	_rolagem.custom_minimum_size.y = minf(alto, maxf(_raiz.size.y, 1.0) * 0.45)


## --- Dados -------------------------------------------------------------------

func _nome() -> String:
	return _nomes[_i] if _i >= 0 and _i < _nomes.size() else ""


func _unidade(nome: String) -> TacticalUnit:
	return _loadout.unidade(nome)


## Quem age antes de quem, pela mesma conta do motor. Ver `_montar_lista` para o
## porquê de esta tela não listar na ordem do acampamento.
func _na_ordem_da_vez(l: PartyLoadout) -> Array[String]:
	var saida: Array[String] = []
	for n: Variant in l.ordem:
		saida.append(String(n))
	var agi := {}
	for n2: String in saida:
		agi[n2] = l.unidade(n2).agi
	saida.sort_custom(func(a: String, b: String) -> bool:
		if is_equal_approx(float(agi[a]), float(agi[b])):
			return a < b
		return float(agi[a]) > float(agi[b]))
	return saida


## --- Atualização -------------------------------------------------------------

func _atualizar() -> void:
	if _loadout == null or _nome() == "":
		return
	_sub.text = "Nível %d · %d em campo · a vez sai da %s" % [_loadout.nivel,
		_nomes.size(), NodeCatalog.nome_de_atributo("agi")]
	## O texto inteiro no tooltip: os dois rótulos são elididos, e elidir só é
	## honesto se o que foi cortado puder ser recuperado.
	_sub.tooltip_text = _sub.text
	_dica.text = "↑↓ ver cada um · Esc acampamento · Enter começar"
	_dica.tooltip_text = _dica.text
	_dica.add_theme_color_override("font_color", TelaEstilo.TEXTO_FRACO)
	_montar_lista()
	_montar_detalhe()
	_montar_rodape()
	_ajustar()


func _montar_lista() -> void:
	for c in _lista.get_children():
		_lista.remove_child(c)
		c.queue_free()
	_linhas.clear()
	for i: int in range(_nomes.size()):
		var linha := _linha(i)
		_lista.add_child(linha)
		_linhas.append(linha)
	_seguir_selecao()


## Mantém a linha escolhida dentro da janela de rolagem.
##
## Com cinco pessoas a lista inteira cabia na tela; com dezesseis, reordenar
## alguém para o fim da fila movia a seleção para fora da vista e o Shift+↓
## passava a mexer em algo invisível.
func _seguir_selecao() -> void:
	if _rolagem == null or _i < 0 or _i >= _linhas.size():
		return
	## Um quadro de atraso: a linha só tem posição depois de o container medir.
	await get_tree().process_frame
	if _rolagem != null and _i >= 0 and _i < _linhas.size() \
			and is_instance_valid(_linhas[_i]):
		_rolagem.ensure_control_visible(_linhas[_i])


func _linha(i: int) -> PanelContainer:
	var nome := _nomes[i]
	var ativo := i == _i
	var u := _unidade(nome)

	var linha := PanelContainer.new()
	linha.add_theme_stylebox_override("panel", TelaEstilo.caixa(
		TelaEstilo.SELECAO if ativo else Color(0, 0, 0, 0.25),
		TelaEstilo.BORDA if ativo else TelaEstilo.BORDA_FRACA, 1, 8))
	linha.mouse_filter = Control.MOUSE_FILTER_STOP
	linha.gui_input.connect(func(e: InputEvent):
		if e is InputEventMouseButton and (e as InputEventMouseButton).pressed \
				and (e as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
			_i = i
			_atualizar())

	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 10)
	linha.add_child(h)

	h.add_child(TelaEstilo.retrato(u, 44.0 * _escala))

	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 0)
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.add_child(v)
	## Elididos, e não só sem quebra: um Label comum informa o texto inteiro como
	## largura MÍNIMA, e a rolagem desta lista tem o eixo horizontal desligado —
	## então a mínima de uma linha só subia intacta até a tela. Com dezesseis
	## pessoas e um nome comprido entre elas, a tela media 685 px de largura numa
	## janela de 540 e vazava a borda direita com o rodapé junto.
	## "1º" na frente do nome: é o que responde, sem texto de ajuda, a pergunta
	## que o jogador estava fazendo à tela — quem começa.
	v.add_child(TelaEstilo.rotulo_linha("%dº  %s" % [i + 1, nome], int(15.0 * _escala),
		TelaEstilo.TEXTO if ativo else TelaEstilo.TEXTO_FRACO))
	## O Lv entra na linha do PAPEL, e nao na do nome: o "1º" tem de ficar na
	## frente, porque e ele que responde "quem comeca", e nome comprido com Lv
	## atras empurrava a ordem para fora da linha em janela pequena.
	v.add_child(TelaEstilo.rotulo_linha("%s · Lv %d" % [u.role_name, u.level],
		int(11.0 * _escala), TelaEstilo.TEXTO_FRACO))
	var n := NodeCatalog.nome_de_atributo
	## A PRESTEZA entra na linha porque é ela que decide a ordem, e era o único
	## número da fila que a tela não mostrava. O Movimento saiu daqui e continua
	## no detalhe, à direita: a linha tem lugar para quatro números, e entre
	## "anda 4 casas" e "age antes de todo mundo" quem manda na leitura desta
	## tela é o segundo.
	## O `mhp` SAIU desta linha e nao se perdeu: ele virou o denominador do
	## "atual / maximo" logo abaixo, que diz tudo o que ele dizia e mais.
	v.add_child(TelaEstilo.rotulo_linha("%s %d · %s %d · %s %d" % [
		n.call("atk"), int(u.atk),
		n.call("def"), int(u.def), n.call("agi"), int(u.agi)],
		int(11.0 * _escala), TelaEstilo.TEXTO_FRACO))

	## HP E MP NA LISTA, e nao so no detalhe — e esta e a razao da tela.
	##
	## A cliente escolheu acrescentar estes numeros por um problema de jogo que
	## ela nomeou: entra na luta e descobre TARDE que alguem esta com a vida
	## baixa. Isso so se resolve se der para varrer o grupo inteiro de uma vez.
	## Num painel de detalhe, ver quem esta ferido exigiria clicar nos dezesseis,
	## um a um — a tela responderia a pergunta errada, com a resposta certa.
	##
	## E o numero carrega informacao porque o descanso foi para a estalagem e e
	## PAGO (`Descanso.gd`, `EstalagemPainel`): quem nao pagou chega ferido. Se
	## a cura voltasse a ser de graca na entrada, estas barras passariam a dizer
	## sempre "cheio" e viravam enfeite — entao esta linha depende daquela
	## decisao de economia, e quem a mudar tem de olhar para ca.
	v.add_child(TelaEstilo.rotulo_linha("%s %d/%d · %s %d/%d" % [
		n.call("mhp"), int(u.hp), int(u.max_hp),
		n.call("mmp"), int(u.mp), int(u.max_mp)],
		int(11.0 * _escala), TelaEstilo.TEXTO_FRACO))

	## LARGURA PRESA, e isto so apareceu na CAPTURA.
	##
	## `TelaEstilo.barra` nasce com EXPAND_FILL, entao as duas esticavam pela
	## linha inteira. Com o grupo inteiro curado — que e o estado comum — elas
	## ficavam solidas de ponta a ponta e liam-se como um SUBLINHADO do texto,
	## nao como medidor. Barra que so parece barra quando o valor esta baixo
	## falha justamente no estado em que ninguem precisa dela.
	var barras := HBoxContainer.new()
	barras.add_theme_constant_override("separation", 8)
	barras.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	v.add_child(barras)
	var b_hp := TelaEstilo.barra(TelaEstilo.cor_hp(u.hp_ratio()),
		5.0 * _escala)
	b_hp.value = u.hp_ratio()
	b_hp.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	b_hp.custom_minimum_size.x = 132.0 * _escala
	barras.add_child(b_hp)
	## MP zerado de nascenca (o Bill nao tem anima) desenharia uma barra vazia
	## que parece dano. Quem nao tem MP nenhum nao mostra barra de MP.
	if u.max_mp > 0.0:
		var b_mp := TelaEstilo.barra(TelaEstilo.MP_COR, 5.0 * _escala)
		b_mp.value = u.mp_ratio()
		b_mp.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
		## Mais estreita que a de Vigor de proposito: a vida decide se entra na
		## luta, a anima decide o que faz la dentro. Tamanho segue importancia.
		b_mp.custom_minimum_size.x = 96.0 * _escala
		barras.add_child(b_mp)

	return linha


## Um rotulo com a barra por baixo. Existe para as tres barras do detalhe
## saiRem iguais: tres copias do mesmo empilhamento divergiriam na primeira
## vez que alguem mexesse numa delas.
func _medidor(texto: String, fracao: float, cor: Color) -> VBoxContainer:
	var cx := VBoxContainer.new()
	cx.add_theme_constant_override("separation", 1)
	cx.add_child(TelaEstilo.rotulo_linha(texto, int(12.0 * _escala),
		TelaEstilo.TEXTO))
	var b := TelaEstilo.barra(cor, 7.0 * _escala)
	b.value = fracao
	cx.add_child(b)
	return cx


func _montar_detalhe() -> void:
	for c in _conteudo.get_children():
		c.queue_free()
	var nome := _nome()
	var p := _loadout.progresso_de(nome)
	var u := _unidade(nome)

	var topo := HBoxContainer.new()
	topo.add_theme_constant_override("separation", 9)
	_conteudo.add_child(topo)
	topo.add_child(TelaEstilo.retrato(u, 58.0 * _escala))
	var cab := VBoxContainer.new()
	cab.add_theme_constant_override("separation", 1)
	cab.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	topo.add_child(cab)
	cab.add_child(TelaEstilo.rotulo_linha(nome, int(19.0 * _escala), TelaEstilo.TEXTO))
	cab.add_child(TelaEstilo.rotulo(u.role_name, int(12.0 * _escala), TelaEstilo.BOM))
	cab.add_child(TelaEstilo.rotulo_linha("Lv %d" % u.level,
		int(13.0 * _escala), TelaEstilo.TEXTO))

	## As tres barras do video, no detalhe, onde ha largura para elas terem
	## numero ao lado. A da lista responde "quem esta ferido"; estas respondem
	## "quanto", que e outra pergunta e pede outro tamanho.
	_conteudo.add_child(_medidor("%s %d/%d" % [
		NodeCatalog.nome_de_atributo.call("mhp"), int(u.hp), int(u.max_hp)],
		u.hp_ratio(), TelaEstilo.cor_hp(u.hp_ratio())))
	if u.max_mp > 0.0:
		_conteudo.add_child(_medidor("%s %d/%d" % [
			NodeCatalog.nome_de_atributo.call("mmp"), int(u.mp), int(u.max_mp)],
			u.mp_ratio(), TelaEstilo.MP_COR))
	## A EXP vai por ULTIMA de proposito: ela nao muda a decisao de entrar na
	## luta, e HP e MP mudam. Ordem de leitura segue a ordem de importancia.
	_conteudo.add_child(_medidor("EXP %d/%d" % [u.exp_no_nivel(),
		u.exp_do_nivel()], u.exp_ratio(), TelaEstilo.EXP_COR))

	_conteudo.add_child(TelaEstilo.separador())
	_conteudo.add_child(TelaEstilo.rotulo("Entra em campo assim",
		int(11.0 * _escala), TelaEstilo.TEXTO_FRACO))
	_conteudo.add_child(TelaEstilo.rotulo(TelaEstilo.ficha(u),
		int(12.0 * _escala), TelaEstilo.TEXTO))

	var habs: Array[String] = []
	for s in u.skills:
		habs.append(TelaEstilo.linha_de_habilidade(s))
	_conteudo.add_child(TelaEstilo.rotulo("Habilidades", int(11.0 * _escala),
		TelaEstilo.TEXTO_FRACO))
	_conteudo.add_child(TelaEstilo.rotulo(
		"\n".join(habs) if not habs.is_empty() else "nenhuma",
		int(12.0 * _escala), TelaEstilo.TEXTO))

	var pas := p.passivas()
	if not pas.is_empty():
		var textos: Array[String] = []
		for id in pas:
			textos.append(String(NodeCatalog.PASSIVAS[id]["nome"]))
		_conteudo.add_child(TelaEstilo.rotulo("Passivas", int(11.0 * _escala),
			TelaEstilo.TEXTO_FRACO))
		_conteudo.add_child(TelaEstilo.rotulo(", ".join(textos),
			int(12.0 * _escala), TelaEstilo.TEXTO))



func _montar_rodape() -> void:
	for c in _rodape.get_children():
		c.queue_free()
	_rodape.add_child(_botao("Voltar ao acampamento", func(): voltar.emit()))
	_rodape.add_child(_botao("Começar batalha", _comecar))


func _botao(texto: String, acao: Callable) -> Button:
	return TelaEstilo.botao(texto, int(13.0 * _escala), acao)


## --- Ações -------------------------------------------------------------------

func _mover(passo: int) -> void:
	if _nomes.size() <= 1:
		return
	_i = wrapi(_i + passo, 0, _nomes.size())
	_atualizar()


func _comecar() -> void:
	comecar.emit()


## --- Entrada -----------------------------------------------------------------

## Roda em `_input` e consome o evento. A batalha por baixo escuta em
## `_unhandled_input`; sem consumir aqui, as setas mexeriam no cursor do mapa ao
## mesmo tempo em que andam nesta lista.
func _input(evento: InputEvent) -> void:
	if not visible:
		return
	## A PORTA. O evento chega traduzido (a tecla que o jogador escolheu vira a
	## tecla de fábrica) e o pedido de pausa é notado aqui. Ver `Controles`: é
	## esta linha que faz o remapeamento e o controle valerem nesta tela, sem
	## mexer em nenhum dos `match` abaixo.
	evento = Controles.na_porta(evento)
	if not (evento is InputEventKey):
		return
	var e := evento as InputEventKey
	if not e.pressed or e.echo:
		return
	get_viewport().set_input_as_handled()

	match e.keycode:
		KEY_UP, KEY_W: _mover(-1)
		KEY_DOWN, KEY_S: _mover(1)
		KEY_ESCAPE, KEY_BACKSPACE: voltar.emit()
		KEY_ENTER, KEY_KP_ENTER, KEY_SPACE: _comecar()
