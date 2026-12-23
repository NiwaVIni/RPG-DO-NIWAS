class_name LojaPainel
extends Control

## O balcao de uma loja de vila. Teclado so: setas escolhem, Enter compra um,
## Esc fecha. As regras de preco e de estoque sao de `Lojas`; aqui so se mostra
## e se repassa a tecla.

## Fechou o balcao.
signal fechou
## Uma compra deu certo. Quem montou a vila salva o jogo neste sinal.
signal comprou(item: String)

var _progresso: ProgressoMundo = null
var _itens: Array[String] = []
var _cursor := 0

var _titulo: Label
var _moedas: Label
## De que cidade e este balcao. Vazio quer dizer balcao sem cidade (teste, ou
## lojista de um lugar que nao esta na tabela).
var _cidade := ""
var _lista: VBoxContainer
var _descricao: Label
var _aviso: Label


func _init() -> void:
	visible = false
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE

	var centro := CenterContainer.new()
	centro.set_anchors_preset(Control.PRESET_FULL_RECT)
	centro.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(centro)

	var painel := PanelContainer.new()
	painel.custom_minimum_size = Vector2(460, 0)
	painel.add_theme_stylebox_override("panel",
		TelaEstilo.caixa(TelaEstilo.FUNDO_MENU, TelaEstilo.BORDA, 1, 16))
	centro.add_child(painel)

	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 8)
	painel.add_child(col)

	var topo := HBoxContainer.new()
	col.add_child(topo)
	_titulo = TelaEstilo.rotulo_hud("", 20, TelaEstilo.TITULO)
	_titulo.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	topo.add_child(_titulo)
	_moedas = TelaEstilo.rotulo_hud("", 16, TelaEstilo.PONTO)
	topo.add_child(_moedas)

	_lista = VBoxContainer.new()
	_lista.add_theme_constant_override("separation", 2)
	col.add_child(_lista)

	_descricao = TelaEstilo.rotulo_hud("", 14, TelaEstilo.TEXTO_FRACO)
	_descricao.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_descricao.custom_minimum_size = Vector2(428, 40)
	col.add_child(_descricao)

	_aviso = TelaEstilo.rotulo_hud("", 14, TelaEstilo.RUIM)
	col.add_child(_aviso)

	col.add_child(TelaEstilo.rotulo_hud(
		"↑↓ escolher   ·   Enter comprar   ·   Esc sair", 13, TelaEstilo.TEXTO_FRACO))


func abrir(quem: String, itens: Array, progresso: ProgressoMundo,
		cidade := "") -> void:
	_progresso = progresso
	_cidade = cidade
	_itens.clear()
	## O balcao desta CIDADE manda (cliente, 22/09/2026). A lista do lojista e
	## a resposta para cidade que ainda nao entrou em `Lojas.POR_CIDADE`.
	var da_cidade := Lojas.itens_da_cidade(cidade)
	for i: Variant in (da_cidade if not da_cidade.is_empty() else itens):
		if Lojas.existe(String(i)) and not _itens.has(String(i)):
			_itens.append(String(i))
	_cursor = 0
	_titulo.text = quem
	_aviso.text = ""
	visible = true
	_redesenhar()


func aberta() -> bool:
	return visible


func itens() -> Array[String]:
	return _itens


func fechar() -> void:
	if not visible:
		return
	visible = false
	fechou.emit()


## Uma tecla do balcao. Devolve true quando a tecla foi usada.
func tecla(codigo: int) -> bool:
	match codigo:
		KEY_UP, KEY_W:
			_mover(-1)
		KEY_DOWN, KEY_S:
			_mover(1)
		KEY_ENTER, KEY_KP_ENTER, KEY_SPACE:
			comprar_selecionado()
		KEY_ESCAPE, KEY_BACKSPACE:
			fechar()
		_:
			return false
	return true


func comprar_selecionado() -> String:
	if _itens.is_empty():
		return "vazio"
	var item := _itens[_cursor]
	var motivo := Lojas.comprar_em(_progresso, _cidade, item) if _cidade != "" \
			else Lojas.comprar(_progresso, item)
	_aviso.text = motivo
	_redesenhar()
	if motivo.is_empty():
		Som.tocar("moeda")
		comprou.emit(item)
	return motivo


func _mover(passo: int) -> void:
	if _itens.is_empty():
		return
	_cursor = posmod(_cursor + passo, _itens.size())
	_aviso.text = ""
	_redesenhar()


func _redesenhar() -> void:
	_moedas.text = Economia.quanto(_progresso.moedas if _progresso != null else 0)
	for f: Node in _lista.get_children():
		f.free()
	for i in _itens.size():
		var item := _itens[i]
		## "(tem N)" e o que o GRUPO ja tem; "(resta N)" e o que a cidade ainda
		## vende. Sem o segundo, prateleira contada acaba sem aviso nenhum.
		var resta := Lojas.restam(_progresso, _cidade, item) if _cidade != "" else Lojas.ILIMITADO
		var linha := "%s %s   (tem %d)%s" % ["▶" if i == _cursor else "  ",
			Lojas.nome(item), Lojas.quantos(_progresso, item),
			"" if resta == Lojas.ILIMITADO else "   (resta %d)" % resta]
		var preco := "%d" % (Lojas.preco_em(_cidade, item) if _cidade != "" \
				else Lojas.preco(item))
		var h := HBoxContainer.new()
		var a := TelaEstilo.rotulo_hud(linha, 16,
			TelaEstilo.TEXTO if i == _cursor else TelaEstilo.TEXTO_FRACO)
		a.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		h.add_child(a)
		h.add_child(TelaEstilo.rotulo_hud(preco, 16, TelaEstilo.PONTO))
		_lista.add_child(h)
	_descricao.text = Lojas.descricao(_itens[_cursor]) if not _itens.is_empty() else ""
