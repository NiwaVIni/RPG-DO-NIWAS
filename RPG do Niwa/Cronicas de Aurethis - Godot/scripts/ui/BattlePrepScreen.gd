class_name BattlePrepScreen
extends CanvasLayer

## A tela de preparação: o que o jogador vê antes de a batalha começar.
##
## Responde a DUAS perguntas, e a nenhuma outra:
##
##   1. **quem entra e em que ordem** — a ordem decide de que ponto do mapa
##      cada um surge, então é decisão tática, não arrumação;
##   2. **com qual dos dois slots** cada um entra.
##
## Só isso. Comprar nó, trocar build, escolher trilha e redefinir um slot
## acontecem no [CampScreen], entre uma batalha e outra. Esta tela chegou a
## abrir a rede e a cobrar BP parado antes de começar, e era um erro de
## desenho: transformava o início de toda batalha numa sessão de compras
## apressada, quando o ciclo que o sistema quer é montar dois planos com
## calma e depois só apontar qual usar.
##
## Não desenha nada com imagem própria: a paleta e as peças vêm de `TelaEstilo`,
## as mesmas da rede, para as duas telas parecerem o mesmo jogo.

## O jogador confirmou e a batalha pode montar.
signal comecar()
## Quer voltar ao acampamento para mexer nas builds.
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
	_titulo = TelaEstilo.rotulo_linha("Preparação de batalha", 24, TelaEstilo.TEXTO)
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
	for n in l.ordem:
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


## BP sem gastar no slot que vai entrar em campo, somando o grupo inteiro.
## Só o slot ATIVO conta: ponto guardado num slot que fica no banco não é
## desperdício, é o outro plano do jogador.
func _bp_livres() -> Dictionary:
	var total := 0
	var quem: Array[String] = []
	for nome in _nomes:
		var n := _slot_de(nome).pontos()
		if n > 0:
			total += n
			quem.append("%s (%d)" % [nome, n])
	return {"total": total, "quem": quem}


func _slot_de(nome: String) -> CharacterProgress:
	return _loadout.slot_de(nome, _loadout.slot_ativo(nome))


func _unidade(nome: String) -> TacticalUnit:
	var p := _slot_de(nome)
	return UnitFactory.do_personagem(nome, p.build, _loadout.nivel, p,
		_loadout.arma_de(nome))


## --- Atualização -------------------------------------------------------------

func _atualizar() -> void:
	if _loadout == null or _nome() == "":
		return
	_sub.text = "Nível %d · %d em campo · a ordem decide de que ponto do mapa cada um entra" % [
		_loadout.nivel, _nomes.size()]
	## O texto inteiro no tooltip: os dois rótulos são elididos, e elidir só é
	## honesto se o que foi cortado puder ser recuperado.
	_sub.tooltip_text = _sub.text
	var livres: Dictionary = _bp_livres()
	## BP parado vira NOTA, e não cobrança. É informação útil — pode ser que
	## o jogador tenha esquecido — mas guardar pontos é jogada legítima, e o
	## lugar de gastá-los não é aqui.
	_dica.text = "↑↓ escolher · ←→ ou 1/2 trocar de slot · Shift+↑↓ reordenar entrada · Esc acampamento · Enter começar"
	if int(livres["total"]) > 0:
		_dica.text = "%d BP guardados (%s) · gastar é no acampamento, Esc · " % [
			int(livres["total"]), ", ".join(livres["quem"])] + _dica.text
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
	if _rolagem != null and _i >= 0 and _i < _linhas.size() 			and is_instance_valid(_linhas[_i]):
		_rolagem.ensure_control_visible(_linhas[_i])


func _linha(i: int) -> PanelContainer:
	var nome := _nomes[i]
	var ativo := i == _i
	var p := _slot_de(nome)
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

	## Número de entrada. É o dado que justifica a ordem existir, então aparece
	## antes do retrato e não escondido numa nota lateral.
	h.add_child(TelaEstilo.rotulo("%d" % (i + 1), int(18.0 * _escala),
		TelaEstilo.PONTO if ativo else TelaEstilo.TEXTO_FRACO, false))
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
	v.add_child(TelaEstilo.rotulo_linha(nome, int(15.0 * _escala),
		TelaEstilo.TEXTO if ativo else TelaEstilo.TEXTO_FRACO))
	v.add_child(TelaEstilo.rotulo_linha(p.resumo(), int(11.0 * _escala),
		TelaEstilo.TEXTO_FRACO))
	var n := NodeCatalog.nome_de_atributo
	v.add_child(TelaEstilo.rotulo_linha("%s %d · %s %d · %s %d · %s %d" % [
		n.call("mhp"), int(u.max_hp), n.call("atk"), int(u.atk),
		n.call("def"), int(u.def), n.call("mobilidade"), u.move_range],
		int(11.0 * _escala), TelaEstilo.TEXTO_FRACO))

	## Os slots como botões de verdade, e não só como texto: quem está no mouse
	## precisa conseguir trocar sem descobrir que a tecla é a seta.
	var chips := HBoxContainer.new()
	chips.add_theme_constant_override("separation", 4)
	h.add_child(chips)
	## Selo de BP parado, na linha e não só no painel: quem tem ponto para
	## gastar tem de aparecer na varredura da lista, sem precisar selecionar
	## um por um para descobrir.
	if p.pontos() > 0:
		var selo := PanelContainer.new()
		selo.add_theme_stylebox_override("panel", TelaEstilo.caixa(
			Color(0.30, 0.24, 0.06, 0.85), TelaEstilo.PONTO, 1, 6))
		selo.add_child(TelaEstilo.rotulo("%d BP" % p.pontos(),
			int(12.0 * _escala), TelaEstilo.PONTO, false))
		chips.add_child(selo)
	for k in range(PartyLoadout.SLOTS):
		chips.add_child(_chip_de_slot(nome, k, i))

	return linha


func _chip_de_slot(nome: String, k: int, indice_linha: int) -> Button:
	var em_campo := k == _loadout.slot_ativo(nome)
	var b := Button.new()
	b.text = "S%d" % (k + 1)
	b.tooltip_text = _loadout.slot_de(nome, k).resumo()
	b.add_theme_font_size_override("font_size", int(13.0 * _escala))
	b.add_theme_stylebox_override("normal", TelaEstilo.caixa(
		TelaEstilo.SELECAO if em_campo else Color(0, 0, 0, 0.3),
		TelaEstilo.BORDA if em_campo else TelaEstilo.BORDA_FRACA, 1, 6))
	b.add_theme_color_override("font_color",
		TelaEstilo.TEXTO if em_campo else TelaEstilo.TEXTO_FRACO)
	b.pressed.connect(func():
		_i = indice_linha
		_definir_slot(nome, k))
	return b


func _montar_detalhe() -> void:
	for c in _conteudo.get_children():
		c.queue_free()
	var nome := _nome()
	var p := _slot_de(nome)
	var u := _unidade(nome)
	var build := BuildLibrary.obter(p.build)

	var topo := HBoxContainer.new()
	topo.add_theme_constant_override("separation", 9)
	_conteudo.add_child(topo)
	topo.add_child(TelaEstilo.retrato(u, 58.0 * _escala))
	var cab := VBoxContainer.new()
	cab.add_theme_constant_override("separation", 1)
	cab.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	topo.add_child(cab)
	cab.add_child(TelaEstilo.rotulo_linha(nome, int(19.0 * _escala), TelaEstilo.TEXTO))
	cab.add_child(TelaEstilo.rotulo("Slot %d · %s" % [
		_loadout.slot_ativo(nome) + 1, build.nome],
		int(12.0 * _escala), TelaEstilo.BOM))
	cab.add_child(TelaEstilo.rotulo("Trilha: " + NodeCatalog.nome_da_trilha(p.trilha),
		int(12.0 * _escala), Color(NodeCatalog.TRILHAS[p.trilha]["cor"])))

	_conteudo.add_child(TelaEstilo.separador())
	_conteudo.add_child(TelaEstilo.rotulo(build.descricao, int(12.0 * _escala),
		TelaEstilo.TEXTO_FRACO))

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

	## BP não gasto é a informação mais fácil de esquecer e a mais cara de
	## esquecer: entrar na batalha com pontos parados é perda pura.
	if p.pontos() > 0:
		_conteudo.add_child(TelaEstilo.separador())
		_conteudo.add_child(TelaEstilo.rotulo(
			"%d BP guardados neste slot — gaste no acampamento (Esc)" % p.pontos(),
			int(13.0 * _escala), TelaEstilo.TEXTO_FRACO))

	## O outro slot, resumido. Mostrar a alternativa ao lado da atual é o que
	## torna a escolha uma escolha, em vez de um botão que muda algo invisível.
	_conteudo.add_child(TelaEstilo.separador())
	_conteudo.add_child(TelaEstilo.rotulo("Slots", int(11.0 * _escala),
		TelaEstilo.TEXTO_FRACO))
	for k in range(PartyLoadout.SLOTS):
		var sp := _loadout.slot_de(nome, k)
		var em_campo := k == _loadout.slot_ativo(nome)
		_conteudo.add_child(TelaEstilo.rotulo_linha("Slot %d — %s%s" % [
			k + 1, sp.resumo(), "  ← em campo" if em_campo else ""],
			int(12.0 * _escala),
			TelaEstilo.BOM if em_campo else TelaEstilo.TEXTO_FRACO))


func _montar_rodape() -> void:
	for c in _rodape.get_children():
		c.queue_free()
	_rodape.add_child(_botao("Voltar ao acampamento", func(): voltar.emit()))
	_rodape.add_child(_botao("Trocar slot", func(): _girar_slot(1)))
	_rodape.add_child(_botao("Começar batalha", _comecar))


func _botao(texto: String, acao: Callable) -> Button:
	return TelaEstilo.botao(texto, int(13.0 * _escala), acao)


## --- Ações -------------------------------------------------------------------

func _definir_slot(nome: String, k: int) -> void:
	if k == _loadout.slot_ativo(nome):
		return
	_loadout.definir_slot_ativo(nome, k)
	## Salva na hora: a escolha de slot é uma decisão do jogador como qualquer
	## outra, e não pode sumir se o jogo cair antes de a batalha acabar.
	var erro := _loadout.salvar()
	if erro != OK:
		push_warning("Não deu para salvar o loadout: %s" % error_string(erro))
	_atualizar()


func _girar_slot(passo: int) -> void:
	var nome := _nome()
	if nome == "":
		return
	_definir_slot(nome, wrapi(_loadout.slot_ativo(nome) + passo, 0, PartyLoadout.SLOTS))


func _mover(passo: int) -> void:
	if _nomes.size() <= 1:
		return
	_i = wrapi(_i + passo, 0, _nomes.size())
	_atualizar()


## Reordena a entrada em campo. Mexe na `ordem` do loadout, que é de onde os
## pontos de entrada do mapa saem — por isso é salvo na hora também.
func _reordenar(passo: int) -> void:
	var alvo := _i + passo
	if alvo < 0 or alvo >= _nomes.size():
		return
	if not _loadout.trocar_posicao(_i, alvo):
		return
	var t := _nomes[_i]
	_nomes[_i] = _nomes[alvo]
	_nomes[alvo] = t
	_i = alvo
	var erro := _loadout.salvar()
	if erro != OK:
		push_warning("Não deu para salvar o loadout: %s" % error_string(erro))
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
	if not (evento is InputEventKey):
		return
	var e := evento as InputEventKey
	if not e.pressed or e.echo:
		return
	get_viewport().set_input_as_handled()

	match e.keycode:
		KEY_UP, KEY_W:
			if e.shift_pressed:
				_reordenar(-1)
			else:
				_mover(-1)
		KEY_DOWN, KEY_S:
			if e.shift_pressed:
				_reordenar(1)
			else:
				_mover(1)
		KEY_LEFT, KEY_A: _girar_slot(-1)
		KEY_RIGHT, KEY_D: _girar_slot(1)
		KEY_1: _definir_slot(_nome(), 0)
		KEY_2: _definir_slot(_nome(), 1)
		## Esc e R levam ao mesmo lugar: o acampamento, onde a build se monta.
		KEY_R, KEY_ESCAPE, KEY_BACKSPACE: voltar.emit()
		KEY_ENTER, KEY_KP_ENTER, KEY_SPACE: _comecar()
