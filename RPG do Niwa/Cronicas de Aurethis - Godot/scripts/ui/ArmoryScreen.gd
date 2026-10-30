class_name ArmoryScreen
extends CanvasLayer

## O baú: a tela onde o jogador escolhe com que arma cada um entra.
##
## Abre por cima do acampamento e trata de UMA pessoa por vez, de propósito. A
## alternativa — uma grade de dezesseis pessoas por doze armas — mostra tudo e
## não ajuda a decidir nada: a pergunta que o jogador está fazendo é "o que ponho
## na mão DESTE aqui", e a resposta depende da ficha dele, que precisa estar na
## tela junto.
##
## Por isso o lado esquerdo é a pessoa (retrato, build, ficha ANTES e DEPOIS) e o
## direito é a lista de armas. Mover na lista não equipa: só reescreve a coluna
## do "depois". O jogador vê o efeito antes de pagar por ele, que é a única forma
## de uma escolha de equipamento ser uma escolha e não um sorteio.
##
## O que esta tela NÃO faz: não gasta BP, não mexe em build e não decide quem
## entra em campo. Equipamento é a decisão mais barata do jogo — reversível a
## qualquer momento e sem custo — e misturá-la com as caras deixaria as duas
## confusas.

## Alguma arma mudou de mão. O acampamento ouve para redesenhar a linha.
signal mudou()
signal fechado()

## Quantas linhas a descrição pode ocupar. Ver a nota no `_montar()`.
const LINHAS_DA_DESCRICAO := 4

## Altura de tela a partir da qual o boneco da ficha cabe ampliado quatro vezes.
## Ver a conta no `_boneco()`.
const ALTURA_PARA_BONECO_GRANDE := 750

var _loadout: PartyLoadout = null
var _nome := ""
## O lugar do corpo que a lista está mostrando: Arma, Armadura ou Acessório
## (cliente, 22/09/2026). Esquerda e direita trocam; a ficha compara sempre o
## corpo INTEIRO antes e depois, porque a armadura soma por cima da arma.
var _lugar := Armory.ARMA
var _itens: Array[Dictionary] = []
var _i := 0
var _escala := 1.0

var _raiz: Control = null
var _coluna: VBoxContainer = null
var _titulo: Label = null
var _sub: Label = null
var _ficha: VBoxContainer = null
var _rolagem: ScrollContainer = null
var _lista: VBoxContainer = null
var _detalhe: Label = null
var _dica: Label = null
var _linhas: Array[PanelContainer] = []


func _ready() -> void:
	## Acima do acampamento (50) e abaixo da rede (60): o baú abre por cima da
	## lista de personagens, e a rede continua sendo a tela mais alta.
	layer = 55
	_montar()
	get_viewport().size_changed.connect(_ajustar)
	visible = false
	set_process(false)


## --- Montagem ----------------------------------------------------------------

func _montar() -> void:
	_raiz = Control.new()
	_raiz.set_anchors_preset(Control.PRESET_FULL_RECT)
	_raiz.mouse_filter = Control.MOUSE_FILTER_PASS
	add_child(_raiz)

	var cortina := ColorRect.new()
	cortina.set_anchors_preset(Control.PRESET_FULL_RECT)
	cortina.color = TelaEstilo.FUNDO_FORTE
	cortina.mouse_filter = Control.MOUSE_FILTER_STOP
	_raiz.add_child(cortina)

	_coluna = TelaEstilo.moldura_de_tela(_raiz, _escala)

	var cab := VBoxContainer.new()
	cab.add_theme_constant_override("separation", 2)
	_coluna.add_child(cab)
	_titulo = TelaEstilo.rotulo_linha("Baú de armas", 24, TelaEstilo.TEXTO)
	cab.add_child(_titulo)
	_sub = TelaEstilo.rotulo_linha("", 12, TelaEstilo.TEXTO_FRACO)
	cab.add_child(_sub)

	## Duas colunas, repartidas por `stretch_ratio` e não por largura escrita:
	## é o que o manual pede para filho de container, e é o que faz a tela
	## sobreviver a uma janela estreita sem ninguém remedir nada.
	var corpo := HBoxContainer.new()
	corpo.add_theme_constant_override("separation", 12)
	corpo.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	corpo.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_coluna.add_child(corpo)

	var caixa_ficha := PanelContainer.new()
	caixa_ficha.add_theme_stylebox_override("panel", TelaEstilo.caixa(
		TelaEstilo.FUNDO_FICHA, TelaEstilo.BORDA_FRACA, 1, 10))
	caixa_ficha.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	caixa_ficha.size_flags_stretch_ratio = 1.0
	corpo.add_child(caixa_ficha)
	_ficha = VBoxContainer.new()
	_ficha.add_theme_constant_override("separation", 4)
	caixa_ficha.add_child(_ficha)

	var direita := VBoxContainer.new()
	direita.add_theme_constant_override("separation", 6)
	direita.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	direita.size_flags_stretch_ratio = 1.35
	corpo.add_child(direita)

	_rolagem = ScrollContainer.new()
	_rolagem.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_rolagem.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_rolagem.size_flags_vertical = Control.SIZE_EXPAND_FILL
	direita.add_child(_rolagem)
	_lista = VBoxContainer.new()
	_lista.add_theme_constant_override("separation", 4)
	_lista.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_rolagem.add_child(_lista)

	var caixa_det := PanelContainer.new()
	caixa_det.add_theme_stylebox_override("panel", TelaEstilo.caixa(
		Color(0, 0, 0, 0.30), TelaEstilo.BORDA_FRACA, 1, 8))
	direita.add_child(caixa_det)
	_detalhe = TelaEstilo.rotulo("", 12, TelaEstilo.TEXTO_FRACO)
	## TETO DE LINHAS na descrição, e ele não é estética: é o que impede o
	## leiaute de entrar em disparada.
	##
	## Este é o único rótulo da tela que QUEBRA linha (os da lista usam
	## `rotulo_linha`, que não quebra). Rótulo que quebra tem altura mínima
	## dependente da largura; a largura vem da coluna da direita, que divide o
	## corpo com a lista. Quando essa coluna chega perto de zero — o que acontece
	## num viewport sem tamanho —, as cem letras da descrição mais longa quebram
	## em OITENTA E UMA linhas, a altura mínima explode, e cada passada de
	## leiaute enfileira outra: `Container::_sort_children` e
	## `Control::_update_minimum_size` enchem a fila de mensagens até
	## "Message queue out of memory", e o processo cai com sinal 11.
	##
	## Medido em 02/10/2026: com a janela do jogo (1280x720) o rótulo tem 695 px
	## e a maior descrição do catálogo (100 letras) ocupa UMA linha. O teto de
	## quatro, portanto, nunca corta texto no jogo — ele só põe um limite para o
	## caso degenerado, em que a largura some e nada seria legível de qualquer
	## forma. É teto de segurança, não decisão de desenho.
	##
	## Quem derrubava com isso era a suíte: ela roda `--headless` sem dar tamanho
	## ao viewport, e o `_teste_tres_lugares_do_corpo` era o único teste que
	## chegava aqui com uma peça equipada — com nada equipado o cursor para na
	## linha "Nada", cuja descrição é curta e cabe.
	_detalhe.max_lines_visible = LINHAS_DA_DESCRICAO
	caixa_det.add_child(_detalhe)

	_dica = TelaEstilo.rotulo_linha(
		"↑↓ escolher · ←→ Arma / Armadura / Acessório · Enter equipar · Esc voltar",
		12, TelaEstilo.TEXTO_FRACO)
	_coluna.add_child(_dica)


## --- Abrir e fechar ----------------------------------------------------------

func abrir(l: PartyLoadout, nome: String) -> void:
	_loadout = l
	_nome = nome
	_lugar = Armory.ARMA
	visible = true
	set_process(true)
	_recarregar()
	_raiz.modulate = Color(1, 1, 1, 0)
	var tw := create_tween()
	tw.tween_property(_raiz, "modulate:a", 1.0, 0.20).set_trans(Tween.TRANS_SINE)


func fechar() -> void:
	visible = false
	set_process(false)
	fechado.emit()


func aberto() -> bool:
	return visible


## --- Conteúdo ----------------------------------------------------------------

func _recarregar() -> void:
	if _loadout == null or _nome == "":
		return
	_itens = _loadout.oferecidos(_nome, _lugar)
	## A seleção começa na arma que ele JÁ usa, e não no topo. Abrir a tela
	## sempre na primeira linha faria o jogador ter de procurar onde está para
	## saber o que ele tem — informação que a tela já sabia.
	_i = 0
	for k in range(_itens.size()):
		if bool(_itens[k].get("equipada", false)):
			_i = k
			break
	_ajustar()
	_atualizar()


func _ajustar() -> void:
	var tela := Vector2(get_viewport().get_visible_rect().size)
	_escala = TelaEstilo.escala_de(tela)
	TelaEstilo.remedir_moldura(_coluna, _escala)
	_titulo.add_theme_font_size_override("font_size", int(24.0 * _escala))
	_sub.add_theme_font_size_override("font_size", int(12.0 * _escala))
	_dica.add_theme_font_size_override("font_size", int(12.0 * _escala))
	_detalhe.add_theme_font_size_override("font_size", int(12.0 * _escala))


func _atualizar() -> void:
	if _itens.is_empty():
		return
	_i = clampi(_i, 0, _itens.size() - 1)
	var abas: Array[String] = []
	for lugar: String in Armory.SLOTS:
		var rotulo := String(Armory.NOMES_DE_SLOT[lugar])
		abas.append("[%s]" % rotulo if lugar == _lugar else rotulo)
	_titulo.text = "Equipamento — %s · %s" % [_nome, "  ".join(abas)]
	_sub.text = "Arma: %s · Armadura: %s · Acessório: %s" % [
		_loadout.arma_visivel(_nome), _nome_no_lugar(Armory.ARMADURA),
		_nome_no_lugar(Armory.ACESSORIO)]
	_montar_ficha()
	_montar_lista()
	var d: Dictionary = _itens[_i]
	_detalhe.text = String(d.get("descricao", ""))


## A ficha, com as duas colunas do ANTES e do DEPOIS lado a lado.
##
## É o miolo da tela. Comparar "+10 Golpe" com a ficha real é conta que o
## jogador não devia ter de fazer de cabeça, ainda mais porque a arma entra
## antes das passivas da rede — então o 10 do catálogo pode chegar como 11 ou 12
## na ficha, e sem as duas colunas isso pareceria erro de programação.
func _montar_ficha() -> void:
	for c in _ficha.get_children():
		_ficha.remove_child(c)
		c.queue_free()

	var atual := _loadout.unidade(_nome)
	var futuro := _unidade(String(_itens[_i].get("id", "")))
	if atual == null or futuro == null:
		return

	var topo := HBoxContainer.new()
	topo.add_theme_constant_override("separation", 8)
	_ficha.add_child(topo)
	topo.add_child(TelaEstilo.retrato(futuro, 52.0 * _escala))
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 0)
	col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	topo.add_child(col)
	col.add_child(TelaEstilo.rotulo_linha(_nome, int(16.0 * _escala), TelaEstilo.TEXTO))
	col.add_child(TelaEstilo.rotulo_linha(
		futuro.role_name, int(12.0 * _escala), TelaEstilo.TEXTO_FRACO))
	col.add_child(TelaEstilo.rotulo_linha(
		"na mão: " + String(_itens[_i].get("nome", "")),
		int(12.0 * _escala), TelaEstilo.PONTO))

	_ficha.add_child(TelaEstilo.separador())
	## O CORPO INTEIRO, grande, com a arma que está sob o cursor.
	##
	## É a prova que o cliente pediu, e nenhuma tabela de número a substitui:
	## andar na lista troca a arma no desenho na hora, antes de equipar. O
	## retrato acá em cima mostra o rosto; este mostra o que a pessoa empunha,
	## que é o que muda.
	_ficha.add_child(_boneco(futuro))
	_ficha.add_child(TelaEstilo.separador())

	## O retrato acima já é o do FUTURO: quem estiver com o cursor numa espada
	## vê a espada no retrato antes de apertar Enter. É a prova visual mais
	## barata que existe de que equipar muda o personagem.
	for par: Array in [
			["Vida", atual.max_hp, futuro.max_hp],
			["Ânima", atual.max_mp, futuro.max_mp],
			["Golpe", atual.atk, futuro.atk],
			["Dom", atual.mat, futuro.mat],
			["Guarda", atual.def, futuro.def],
			["Ânimo", atual.mdf, futuro.mdf],
			["Rapidez", atual.agi, futuro.agi],
			["Sorte", atual.luk, futuro.luk],
			["Alcance", float(atual.attack_range), float(futuro.attack_range)],
			["Passo", float(atual.move_range), float(futuro.move_range)],
	]:
		_ficha.add_child(_linha_de_stat(
			String(par[0]), float(par[1]), float(par[2])))


## O sprite de campo, ampliado e sem filtro. Ampliar por números inteiros e com
## filtro NEAREST é obrigatório aqui: qualquer interpolação transforma uma
## lâmina de três pixels numa mancha, e aí as doze armas voltam a parecer a
## mesma coisa — exatamente o que esta tela existe para desmentir.
func _boneco(u: TacticalUnit) -> CenterContainer:
	var caixa := CenterContainer.new()
	caixa.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	caixa.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var r := TextureRect.new()
	r.texture = SpriteFactory.sprite(u, "parado", SpriteFactory.FRENTE)
	## A ampliação de QUATRO só entra quando a tela tem altura para ela.
	##
	## Medido em 02/10/2026, a 1280x720: com zoom 4 o boneco reserva 320 px fixos,
	## a ficha inteira pede 607 e a coluna da tela pede 717 — e a moldura começa
	## em y=16, então ela termina em 733, treze px ABAIXO da borda. Quem pagava a
	## conta era a última linha da coluna: o rodapé "↑↓ escolher · ←→ Arma /
	## Armadura / Acessório · Enter equipar · Esc voltar" nascia em y=716 e saía
	## cortado pela borda de baixo. O jogador perdia justamente a linha que diz
	## que trocar de lugar existe — numa tela em que ←→ é metade do que se faz.
	##
	## 750 é a conta, não um palpite: 717 da coluna mais os 32 das margens de
	## cima e de baixo. Abaixo disso, o boneco vai a três (240 px) e a coluna cai
	## para 637 — cabe com folga, e a arte continua ampliada por número INTEIRO,
	## que é o que esta tela exige (ver a nota do `_boneco`).
	var cabe_grande := get_viewport().get_visible_rect().size.y >= ALTURA_PARA_BONECO_GRANDE
	var zoom := 4.0 if (_escala >= 0.9 and cabe_grande) else 3.0
	r.custom_minimum_size = Vector2(
		float(SpriteFactory.L) * zoom, float(SpriteFactory.A) * zoom)
	r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	r.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	r.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	caixa.add_child(r)
	return caixa


## Uma linha "Golpe   32 → 36". A seta só aparece quando o número muda: uma
## coluna inteira de setas apontando para o mesmo valor esconde as duas ou três
## linhas que realmente mudaram.
func _linha_de_stat(rotulo: String, antes: float, depois: float) -> HBoxContainer:
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 6)
	var l := TelaEstilo.rotulo_linha(rotulo, int(12.0 * _escala), TelaEstilo.TEXTO_FRACO)
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.add_child(l)
	if is_equal_approx(antes, depois):
		h.add_child(TelaEstilo.rotulo_linha(
			"%d" % int(antes), int(12.0 * _escala), TelaEstilo.TEXTO))
		return h
	var cor := TelaEstilo.BOM if depois > antes else TelaEstilo.RUIM
	h.add_child(TelaEstilo.rotulo_linha(
		"%d → %d" % [int(antes), int(depois)], int(12.0 * _escala), cor))
	return h


## Monta a unidade como ela ficaria com `id` no lugar aberto, sem tocar no
## loadout. É a prévia: nada aqui é gravado até o jogador apertar Enter. Os
## outros dois lugares continuam com o que já estão — o "depois" é o corpo
## inteiro, e não a peça sozinha.
func _unidade(id: String) -> TacticalUnit:
	if _lugar == Armory.ARMA:
		return _loadout.unidade(_nome, id)
	var roupa: Array = []
	for lugar: String in [Armory.ARMADURA, Armory.ACESSORIO]:
		var peca := id if lugar == _lugar else _loadout.equipado(_nome, lugar)
		if peca != "":
			roupa.append(peca)
	return _loadout.unidade(_nome, "-", roupa)


func _nome_no_lugar(lugar: String) -> String:
	var id := _loadout.equipado(_nome, lugar)
	return Armory.nome(id) if id != "" else "nada"


func _trocar_lugar(passo: int) -> void:
	var i := Armory.SLOTS.find(_lugar)
	_lugar = String(Armory.SLOTS[wrapi(i + passo, 0, Armory.SLOTS.size())])
	_recarregar()


func _montar_lista() -> void:
	for c in _lista.get_children():
		_lista.remove_child(c)
		c.queue_free()
	_linhas.clear()
	for k in range(_itens.size()):
		var linha := _linha(k)
		_lista.add_child(linha)
		_linhas.append(linha)
	_seguir_selecao()


func _linha(k: int) -> PanelContainer:
	var d: Dictionary = _itens[k]
	var sel := k == _i
	var equipada := bool(d.get("equipada", false))

	var caixa := PanelContainer.new()
	caixa.add_theme_stylebox_override("panel", TelaEstilo.caixa(
		TelaEstilo.SELECAO if sel else Color(0, 0, 0, 0.25),
		TelaEstilo.BORDA if sel else TelaEstilo.BORDA_FRACA, 1, 6))
	caixa.mouse_filter = Control.MOUSE_FILTER_STOP
	caixa.gui_input.connect(func(e: InputEvent):
		if e is InputEventMouseButton and (e as InputEventMouseButton).pressed \
				and (e as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
			if _i == k:
				_equipar()
			else:
				_i = k
				_atualizar())

	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 0)
	caixa.add_child(v)

	var topo := HBoxContainer.new()
	topo.add_theme_constant_override("separation", 6)
	v.add_child(topo)
	var marca := "◆ " if equipada else ""
	var nome := TelaEstilo.rotulo_linha(
		marca + String(d.get("nome", "")), int(14.0 * _escala),
		TelaEstilo.PONTO if equipada else TelaEstilo.TEXTO)
	nome.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	topo.add_child(nome)
	## Quantas sobram no baú. Aparece só quando há mais de uma: "×1" em toda
	## linha é ruído, e o que interessa é justamente notar as que são únicas.
	var quantos := int(d.get("quantos", 0))
	if String(d.get("id", "")) != "" and quantos > 1:
		topo.add_child(TelaEstilo.rotulo_linha(
			"×%d" % quantos, int(12.0 * _escala), TelaEstilo.TEXTO_FRACO))

	var grau := int(d.get("grau", 0))
	var linha_baixo := "%s%s" % [
		("grau %d · " % grau) if grau > 0 else "", String(d.get("resumo", ""))]
	v.add_child(TelaEstilo.rotulo_linha(
		linha_baixo, int(11.0 * _escala), TelaEstilo.TEXTO_FRACO))
	return caixa


## Mantém a linha escolhida visível. Com treze linhas a lista passa da janela em
## tela baixa, e sem isto a seta moveria uma seleção fora do quadro.
func _seguir_selecao() -> void:
	if _rolagem == null or _i < 0 or _i >= _linhas.size():
		return
	await get_tree().process_frame
	if _rolagem != null and _i >= 0 and _i < _linhas.size() \
			and is_instance_valid(_linhas[_i]):
		_rolagem.ensure_control_visible(_linhas[_i])


## --- Ações -------------------------------------------------------------------

func _mover(passo: int) -> void:
	if _itens.size() <= 1:
		return
	_i = wrapi(_i + passo, 0, _itens.size())
	_atualizar()


func _equipar() -> void:
	var d: Dictionary = _itens[_i]
	var id := String(d.get("id", ""))
	var feito := false
	if id == "":
		feito = _loadout.desequipar(_nome, _lugar)
	else:
		feito = _loadout.equipar(_nome, id)
	if not feito:
		## Já está equipada: não é erro, é o jogador confirmando o que já vale.
		## Fechar é a resposta certa; piscar um aviso vermelho seria mentira.
		fechar()
		return
	mudou.emit()
	_recarregar()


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
		KEY_UP, KEY_W:
			_mover(-1)
		KEY_DOWN, KEY_S:
			_mover(1)
		KEY_LEFT, KEY_A, KEY_Q:
			_trocar_lugar(-1)
		KEY_RIGHT, KEY_D, KEY_E, KEY_TAB:
			_trocar_lugar(1)
		KEY_ENTER, KEY_KP_ENTER, KEY_SPACE:
			_equipar()
		KEY_ESCAPE, KEY_BACKSPACE:
			fechar()
