class_name BattlePrepScreen
extends CanvasLayer

## A tela de preparação: o que o jogador vê antes de a batalha começar.
##
## Responde a três perguntas, nesta ordem, e a nenhuma outra:
##
##   1. **quem entra** e em que ordem — a ordem decide de que ponto do mapa cada
##      um surge, então é decisão tática, não arrumação;
##   2. **com qual slot de build** cada um entra;
##   3. **precisa ajustar alguma rede antes?** — daqui se abre a tela de
##      progressão sem perder o lugar.
##
## O que ela deliberadamente NÃO faz: comprar nós, trocar build, mexer em
## trilha. Tudo isso é da tela da rede. Duas telas que fazem a mesma coisa é o
## caminho mais curto para o jogador não saber em qual delas a mudança valeu.
##
## Não desenha nada com imagem própria: a paleta e as peças vêm de `TelaEstilo`,
## as mesmas da rede, para as duas telas parecerem o mesmo jogo.

## O jogador confirmou e a batalha pode montar.
signal comecar()
## Pediu para abrir a rede de progressão deste personagem.
signal editar_rede(nome: String)

## Abaixo desta largura o painel de detalhe vai para baixo da lista.
const LIMITE_ESTREITO := 900.0
const LARGURA_PAINEL := 340.0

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


func _ready() -> void:
	layer = 55
	_montar()
	visible = false
	set_process(false)


## --- Montagem ----------------------------------------------------------------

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

	var cab := VBoxContainer.new()
	cab.name = "Cabecalho"
	cab.add_theme_constant_override("separation", 2)
	_raiz.add_child(cab)
	_titulo = TelaEstilo.rotulo("Preparação de batalha", 24, TelaEstilo.TEXTO, false)
	cab.add_child(_titulo)
	_sub = TelaEstilo.rotulo("", 12, TelaEstilo.TEXTO_FRACO, false)
	cab.add_child(_sub)

	_rolagem = ScrollContainer.new()
	_rolagem.name = "Rolagem"
	_rolagem.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_raiz.add_child(_rolagem)
	_lista = VBoxContainer.new()
	_lista.add_theme_constant_override("separation", 6)
	_lista.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_rolagem.add_child(_lista)

	_painel = PanelContainer.new()
	_painel.add_theme_stylebox_override("panel",
		TelaEstilo.caixa(TelaEstilo.FUNDO, TelaEstilo.BORDA_FRACA))
	_raiz.add_child(_painel)
	var rol2 := ScrollContainer.new()
	rol2.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_painel.add_child(rol2)
	_conteudo = VBoxContainer.new()
	_conteudo.add_theme_constant_override("separation", 4)
	_conteudo.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rol2.add_child(_conteudo)

	_rodape = HBoxContainer.new()
	_rodape.name = "Rodape"
	_rodape.add_theme_constant_override("separation", 8)
	_raiz.add_child(_rodape)

	_dica = TelaEstilo.rotulo("", 12, TelaEstilo.TEXTO_FRACO, false)
	_dica.name = "Dica"
	_raiz.add_child(_dica)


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

func _ajustar() -> void:
	if _raiz == null:
		return
	var tela := _raiz.size
	if tela.x <= 4.0:
		tela = get_viewport().get_visible_rect().size
	_escala = clampf(minf(tela.x / 1280.0, tela.y / 720.0), 0.62, 1.5)
	_estreito = tela.x < LIMITE_ESTREITO

	var margem := roundf(16.0 * _escala)
	_titulo.add_theme_font_size_override("font_size", int(24.0 * _escala))
	_sub.add_theme_font_size_override("font_size", int(12.0 * _escala))
	## Altura somada das duas linhas, calculada e não perguntada ao container:
	## `get_combined_minimum_size` só está certo no quadro SEGUINTE ao que os
	## filhos foram criados, e no quadro em que a tela abre ele mente.
	var altura_cab := roundf(24.0 * _escala + 12.0 * _escala + 10.0)
	var cab := _raiz.get_node("Cabecalho") as Control
	cab.position = Vector2(margem, margem)
	cab.size = Vector2(tela.x - margem * 2.0, altura_cab)

	var altura_rodape := roundf(34.0 * _escala)
	var topo := margem + altura_cab + roundf(10.0 * _escala)
	var fundo_util := tela.y - margem - altura_rodape - roundf(10.0 * _escala)
	var alto := maxf(80.0, fundo_util - topo)

	if _estreito:
		## Retrato: lista em cima, detalhe embaixo. Painel lateral numa tela
		## estreita deixaria as duas colunas ilegíveis em vez de uma legível.
		var alto_lista := roundf(alto * 0.55)
		_rolagem.position = Vector2(margem, topo)
		_rolagem.size = Vector2(tela.x - margem * 2.0, alto_lista)
		_painel.position = Vector2(margem, topo + alto_lista + 8.0)
		_painel.size = Vector2(tela.x - margem * 2.0, alto - alto_lista - 8.0)
	else:
		var largura := roundf(LARGURA_PAINEL * _escala)
		_rolagem.position = Vector2(margem, topo)
		_rolagem.size = Vector2(tela.x - margem * 3.0 - largura, alto)
		_painel.position = Vector2(tela.x - margem - largura, topo)
		_painel.size = Vector2(largura, alto)

	_rodape.position = Vector2(margem, tela.y - margem - altura_rodape)
	_rodape.size = Vector2(tela.x - margem * 2.0, altura_rodape)

	_dica.position = Vector2(margem, tela.y - margem - altura_rodape - roundf(16.0 * _escala))
	_dica.size = Vector2(tela.x - margem * 2.0, roundf(14.0 * _escala))
	_dica.add_theme_font_size_override("font_size", int(12.0 * _escala))
	_dica.visible = not _estreito


## --- Dados -------------------------------------------------------------------

func _nome() -> String:
	return _nomes[_i] if _i >= 0 and _i < _nomes.size() else ""


func _slot_de(nome: String) -> CharacterProgress:
	return _loadout.slot_de(nome, _loadout.slot_ativo(nome))


func _unidade(nome: String) -> TacticalUnit:
	var p := _slot_de(nome)
	return UnitFactory.do_personagem(nome, p.build, _loadout.nivel, p)


## --- Atualização -------------------------------------------------------------

func _atualizar() -> void:
	if _loadout == null or _nome() == "":
		return
	_sub.text = "Nível %d · %d em campo · a ordem decide de que ponto do mapa cada um entra" % [
		_loadout.nivel, _nomes.size()]
	_dica.text = "↑↓ escolher · ←→ trocar de slot · Shift+↑↓ reordenar entrada · R editar a rede · Enter começar"
	_montar_lista()
	_montar_detalhe()
	_montar_rodape()
	_ajustar()


func _montar_lista() -> void:
	for c in _lista.get_children():
		c.queue_free()
	for i in range(_nomes.size()):
		_lista.add_child(_linha(i))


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
	v.add_child(TelaEstilo.rotulo(nome, int(15.0 * _escala),
		TelaEstilo.TEXTO if ativo else TelaEstilo.TEXTO_FRACO, false))
	v.add_child(TelaEstilo.rotulo(p.resumo(), int(11.0 * _escala),
		TelaEstilo.TEXTO_FRACO, false))
	var n := NodeCatalog.nome_de_atributo
	v.add_child(TelaEstilo.rotulo("%s %d · %s %d · %s %d · %s %d" % [
		n.call("mhp"), int(u.max_hp), n.call("atk"), int(u.atk),
		n.call("def"), int(u.def), n.call("mobilidade"), u.move_range],
		int(11.0 * _escala), TelaEstilo.TEXTO_FRACO, false))

	## Os slots como botões de verdade, e não só como texto: quem está no mouse
	## precisa conseguir trocar sem descobrir que a tecla é a seta.
	var chips := HBoxContainer.new()
	chips.add_theme_constant_override("separation", 4)
	h.add_child(chips)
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
	cab.add_child(TelaEstilo.rotulo(nome, int(19.0 * _escala), TelaEstilo.TEXTO))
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
			"%d BP sem gastar — R abre a rede" % p.pontos(),
			int(13.0 * _escala), TelaEstilo.PONTO))

	## O outro slot, resumido. Mostrar a alternativa ao lado da atual é o que
	## torna a escolha uma escolha, em vez de um botão que muda algo invisível.
	_conteudo.add_child(TelaEstilo.separador())
	_conteudo.add_child(TelaEstilo.rotulo("Slots", int(11.0 * _escala),
		TelaEstilo.TEXTO_FRACO))
	for k in range(PartyLoadout.SLOTS):
		var sp := _loadout.slot_de(nome, k)
		var em_campo := k == _loadout.slot_ativo(nome)
		_conteudo.add_child(TelaEstilo.rotulo("Slot %d — %s%s" % [
			k + 1, sp.resumo(), "  ← em campo" if em_campo else ""],
			int(12.0 * _escala),
			TelaEstilo.BOM if em_campo else TelaEstilo.TEXTO_FRACO))


func _montar_rodape() -> void:
	for c in _rodape.get_children():
		c.queue_free()
	_rodape.add_child(_botao("Editar rede de " + _nome(), _abrir_rede))
	_rodape.add_child(_botao("Trocar slot", func(): _girar_slot(1)))
	_rodape.add_child(_botao("Começar batalha", _comecar))


func _botao(texto: String, acao: Callable) -> Button:
	var b := Button.new()
	b.text = texto
	b.add_theme_font_size_override("font_size", int(13.0 * _escala))
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.pressed.connect(acao)
	return b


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


func _abrir_rede() -> void:
	if _nome() == "":
		return
	editar_rede.emit(_nome())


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
		KEY_R: _abrir_rede()
		KEY_ENTER, KEY_KP_ENTER, KEY_SPACE: _comecar()
