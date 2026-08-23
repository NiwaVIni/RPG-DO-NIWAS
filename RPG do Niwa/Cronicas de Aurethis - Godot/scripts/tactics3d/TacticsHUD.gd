class_name TacticsHUD
extends CanvasLayer

## Toda a interface da batalha, montada em código.
##
## Fica em CanvasLayer separada do mundo 3D de propósito: o campo é renderizado
## em resolução baixa para dar o grão de PS1, e a HUD NÃO deve passar por isso.
## Texto pixelado de verdade fica ilegível em tela moderna — o que se quer é a
## FORMA retrô (painel escuro, borda fina, canto reto) com nitidez atual.
##
## Regra de layout: tudo ancorado, nada em pixel fixo. A mesma tela precisa
## servir monitor e celular, e o painel inferior é dimensionado por proporção da
## altura, com teto e piso para não sumir nem engolir o campo.

signal comando_escolhido(id: String)
## Emitido ao navegar o menu, para a cena atualizar a caixa de descricao.
signal selecao_mudou(id: String)

## Proporção da altura da tela ocupada pelo painel de status.
const ALTURA_PAINEL := 0.21
const ALTURA_PAINEL_MIN := 118.0
const ALTURA_PAINEL_MAX := 210.0

## Paleta da interface. Escura, fria e translúcida — o campo tem que continuar
## visível por baixo do painel nas bordas.
const FUNDO := Color(0.055, 0.065, 0.095, 0.90)
const FUNDO_MENU := Color(0.05, 0.06, 0.09, 0.94)
const BORDA := Color(0.72, 0.76, 0.86, 0.85)
const BORDA_FRACA := Color(0.42, 0.46, 0.56, 0.7)
const TEXTO := Color(0.94, 0.95, 0.98)
const TEXTO_FRACO := Color(0.62, 0.66, 0.76)
const SELECAO := Color(0.24, 0.38, 0.78, 0.95)

## Barras. HP muda de cor conforme esvazia — é o aviso periférico que o jogador
## capta sem ler número.
const HP_CHEIO := Color(0.52, 0.86, 0.36)
const HP_MEIO := Color(0.95, 0.80, 0.26)
const HP_BAIXO := Color(0.90, 0.30, 0.26)
const MP_COR := Color(0.34, 0.72, 0.92)
const EXP_COR := Color(0.85, 0.42, 0.62)

var _raiz: Control = null
var _painel: PanelContainer = null
var _retrato: TextureRect = null
var _nome: Label = null
var _papel: Label = null
var _nivel: Label = null
var _atk: Label = null
var _def: Label = null
var _hp_txt: Label = null
var _mp_txt: Label = null
var _hp_barra: ProgressBar = null
var _mp_barra: ProgressBar = null
## A linha inteira do MP, guardada para sumir junto com a barra.
var _mp_linha: HBoxContainer = null
var _exp_barra: ProgressBar = null
var _exp_txt: Label = null

var _menu: PanelContainer = null
var _menu_lista: VBoxContainer = null
var _itens: Array = []
var _selecao := 0

var _descricao: PanelContainer = null
var _descricao_titulo: Label = null
var _descricao_texto: Label = null
var _descricao_custo: Label = null

## Cortina que escurece a batalha atras da ficha. Sem ela, o campo continua
## disputando atencao com a tela que o jogador acabou de abrir.
var _cortina: ColorRect = null
var _status: StatusPanel = null
var _aviso: Label = null
var _faixa: Label = null
var _dica: Label = null

var _escala := 1.0
## Coluna de ATQ/DEF e sua versao compacta, para o modo retrato.
var _col_stats: VBoxContainer = null
var _stats_compacto: Label = null
var _col_identidade: VBoxContainer = null
var _estreito := false


func _ready() -> void:
	layer = 10
	_montar()
	get_viewport().size_changed.connect(_ajustar)
	_ajustar()


## --- Estilos ---

## Painel retrô: canto reto, borda fina clara, fundo escuro translúcido. O canto
## reto é metade da identidade — arredondar já joga a tela para 2015.
func _caixa(fundo: Color, borda: Color, largura := 1) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = fundo
	s.border_color = borda
	s.set_border_width_all(largura)
	s.set_corner_radius_all(0)
	s.set_content_margin_all(8)
	return s


func _rotulo(texto: String, tamanho: int, cor: Color) -> Label:
	var l := Label.new()
	l.text = texto
	l.add_theme_color_override("font_color", cor)
	l.add_theme_font_size_override("font_size", tamanho)
	## Contorno escuro: o texto passa por cima do campo em algumas telas e sem
	## isso some em cima de pedra clara.
	l.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.85))
	l.add_theme_constant_override("outline_size", 4)
	return l


func _barra(cor: Color, altura: int) -> ProgressBar:
	var b := ProgressBar.new()
	b.show_percentage = false
	b.custom_minimum_size.y = altura
	b.max_value = 1.0
	b.value = 1.0

	var fundo := StyleBoxFlat.new()
	fundo.bg_color = Color(0.10, 0.11, 0.15, 0.95)
	fundo.border_color = BORDA_FRACA
	fundo.set_border_width_all(1)
	fundo.set_corner_radius_all(0)
	b.add_theme_stylebox_override("background", fundo)

	var cheio := StyleBoxFlat.new()
	cheio.bg_color = cor
	cheio.set_corner_radius_all(0)
	b.add_theme_stylebox_override("fill", cheio)
	return b


## --- Montagem ---

func _montar() -> void:
	_raiz = Control.new()
	_raiz.set_anchors_preset(Control.PRESET_FULL_RECT)
	_raiz.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_raiz)

	_montar_painel()
	_montar_menu()
	_montar_descricao()

	_cortina = ColorRect.new()
	_cortina.color = Color(0.02, 0.02, 0.04, 0.62)
	_cortina.set_anchors_preset(Control.PRESET_FULL_RECT)
	_cortina.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_cortina.visible = false
	_raiz.add_child(_cortina)

	_status = StatusPanel.new()
	_raiz.add_child(_status)
	_montar_avisos()


func _montar_painel() -> void:
	_painel = PanelContainer.new()
	_painel.add_theme_stylebox_override("panel", _caixa(FUNDO, BORDA))
	_painel.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	_painel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_raiz.add_child(_painel)

	var linha := HBoxContainer.new()
	linha.add_theme_constant_override("separation", 14)
	_painel.add_child(linha)

	## Retrato, com moldura própria.
	var moldura := PanelContainer.new()
	moldura.add_theme_stylebox_override("panel", _caixa(Color(0.09, 0.10, 0.14, 1.0), BORDA_FRACA))
	linha.add_child(moldura)
	_retrato = TextureRect.new()
	_retrato.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_retrato.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	## Nearest: o retrato é desenhado em 40px e precisa subir com pixel duro.
	_retrato.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	moldura.add_child(_retrato)

	## Coluna 1: identidade e EXP.
	var col1 := VBoxContainer.new()
	col1.add_theme_constant_override("separation", 2)
	col1.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	linha.add_child(col1)

	_nome = _rotulo("—", 24, TEXTO)
	col1.add_child(_nome)
	_papel = _rotulo("", 14, TEXTO_FRACO)
	col1.add_child(_papel)

	var linha_nivel := HBoxContainer.new()
	linha_nivel.add_theme_constant_override("separation", 10)
	col1.add_child(linha_nivel)
	_nivel = _rotulo("Nv 1", 16, TEXTO)
	linha_nivel.add_child(_nivel)
	_exp_txt = _rotulo("", 12, TEXTO_FRACO)
	linha_nivel.add_child(_exp_txt)

	_exp_barra = _barra(EXP_COR, 6)
	col1.add_child(_exp_barra)

	## Coluna 2: HP e MP, que é o que se olha o tempo todo.
	var col2 := VBoxContainer.new()
	col2.add_theme_constant_override("separation", 4)
	col2.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	col2.size_flags_stretch_ratio = 1.4
	linha.add_child(col2)

	var l_hp := HBoxContainer.new()
	col2.add_child(l_hp)
	l_hp.add_child(_rotulo("HP", 15, TEXTO_FRACO))
	_hp_txt = _rotulo("0/0", 15, TEXTO)
	_hp_txt.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_hp_txt.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	l_hp.add_child(_hp_txt)
	_hp_barra = _barra(HP_CHEIO, 13)
	col2.add_child(_hp_barra)

	_mp_linha = HBoxContainer.new()
	var l_mp := _mp_linha
	col2.add_child(l_mp)
	l_mp.add_child(_rotulo("MP", 15, TEXTO_FRACO))
	_mp_txt = _rotulo("0/0", 15, TEXTO)
	_mp_txt.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_mp_txt.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	l_mp.add_child(_mp_txt)
	_mp_barra = _barra(MP_COR, 10)
	col2.add_child(_mp_barra)

	## Coluna 3: ataque e defesa.
	_col_stats = VBoxContainer.new()
	_col_stats.add_theme_constant_override("separation", 6)
	linha.add_child(_col_stats)
	_atk = _rotulo("ATQ —", 17, TEXTO)
	_col_stats.add_child(_atk)
	_def = _rotulo("DEF —", 17, TEXTO)
	_col_stats.add_child(_def)

	## Versao de uma linha so, para tela de celular em pe. Em retrato nao ha
	## largura para tres colunas, e cortar numero de atributo e pior que
	## reorganizar: o jogador precisa DESSE numero para decidir o golpe.
	_stats_compacto = _rotulo("", 14, TEXTO_FRACO)
	_stats_compacto.visible = false
	col1.add_child(_stats_compacto)
	_col_identidade = col1


func _montar_menu() -> void:
	_menu = PanelContainer.new()
	_menu.add_theme_stylebox_override("panel", _caixa(FUNDO_MENU, BORDA))
	_menu.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	## Cresce para a ESQUERDA. Sem isto, um item de texto mais longo que a largura
	## reservada empurra o painel para fora da tela e o custo em MP fica cortado —
	## que foi exatamente o que aconteceu na primeira montagem.
	_menu.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	_menu.grow_vertical = Control.GROW_DIRECTION_END
	_menu.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_menu.visible = false
	_raiz.add_child(_menu)

	_menu_lista = VBoxContainer.new()
	_menu_lista.add_theme_constant_override("separation", 2)
	_menu.add_child(_menu_lista)


func _montar_descricao() -> void:
	_descricao = PanelContainer.new()
	_descricao.add_theme_stylebox_override("panel", _caixa(FUNDO, BORDA_FRACA))
	_descricao.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	_descricao.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_descricao.visible = false
	_raiz.add_child(_descricao)

	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 2)
	_descricao.add_child(v)

	var topo := HBoxContainer.new()
	topo.add_theme_constant_override("separation", 12)
	v.add_child(topo)
	_descricao_titulo = _rotulo("", 18, TEXTO)
	topo.add_child(_descricao_titulo)
	_descricao_custo = _rotulo("", 14, Color(0.55, 0.80, 0.95))
	topo.add_child(_descricao_custo)

	_descricao_texto = _rotulo("", 14, TEXTO_FRACO)
	_descricao_texto.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v.add_child(_descricao_texto)


func _montar_avisos() -> void:
	## Faixa de turno, no topo.
	_faixa = _rotulo("", 20, TEXTO)
	_faixa.set_anchors_preset(Control.PRESET_CENTER_TOP)
	_faixa.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_faixa.modulate.a = 0.0
	_raiz.add_child(_faixa)

	## Aviso grande, no meio da tela. Fica acima do centro para não cobrir a
	## unidade que costuma estar enquadrada bem no meio.
	_aviso = _rotulo("", 40, TEXTO)
	_aviso.set_anchors_preset(Control.PRESET_CENTER)
	_aviso.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_aviso.modulate.a = 0.0
	_raiz.add_child(_aviso)

	## Dica de controles, discreta, no canto.
	_dica = _rotulo("", 13, TEXTO_FRACO)
	_dica.set_anchors_preset(Control.PRESET_TOP_LEFT)
	_raiz.add_child(_dica)


## --- Responsividade ---

## Reposiciona tudo em função do tamanho atual da janela. Chamado no início e a
## cada redimensionamento, o que cobre desktop e celular com o mesmo código.
func _ajustar() -> void:
	var tela := get_viewport().get_visible_rect().size
	if tela.x <= 0.0:
		return
	## Escala tipográfica presa à altura, com teto: em tela larga e baixa o texto
	## não pode crescer até engolir o campo.
	## A escala sai da MENOR dimensao. Amarrar so na altura fazia a interface
	## crescer numa tela estreita e alta, que e o oposto do necessario — foi o que
	## quebrou o retrato de celular na primeira montagem.
	_escala = clampf(minf(tela.x / 1280.0, tela.y / 720.0), 0.62, 1.5)
	## Retrato ou janela muito estreita: muda o arranjo, nao so o tamanho.
	_estreito = tela.x < 620.0 or (tela.x / maxf(tela.y, 1.0)) < 1.05
	_col_stats.visible = not _estreito
	_stats_compacto.visible = _estreito
	_dica.visible = not _estreito
	var margem := roundf(14.0 * _escala)

	var altura := clampf(tela.y * ALTURA_PAINEL, ALTURA_PAINEL_MIN * _escala, ALTURA_PAINEL_MAX * _escala)
	_painel.offset_left = margem
	_painel.offset_right = -margem
	_painel.offset_top = -altura - margem
	_painel.offset_bottom = -margem

	## Em retrato o retrato do personagem cede espaco para os numeros.
	var lado_retrato := roundf((altura - 26.0 * _escala) * (0.66 if _estreito else 1.0))
	if _retrato:
		_retrato.custom_minimum_size = Vector2(lado_retrato, lado_retrato)

	## Menu no canto superior direito, com largura mínima confortável.
	_menu.offset_right = -margem
	## O menu nunca passa de metade da largura da tela: em celular ele cobria o
	## campo inteiro e o jogador escolhia comando sem ver o tabuleiro.
	_menu.offset_left = -margem - minf(roundf(215.0 * _escala), tela.x * 0.5)
	_menu.offset_top = margem
	_menu.offset_bottom = margem + roundf(240.0 * _escala)

	## A descrição senta EM CIMA do painel inferior, nunca sobre ele.
	_descricao.offset_left = margem
	_descricao.offset_right = -margem
	_descricao.offset_bottom = -altura - margem * 2.0
	_descricao.offset_top = _descricao.offset_bottom - roundf(76.0 * _escala)

	_faixa.offset_top = margem * 1.6
	_faixa.offset_left = -tela.x * 0.5
	_faixa.offset_right = tela.x * 0.5

	_aviso.offset_left = -tela.x * 0.5
	_aviso.offset_right = tela.x * 0.5
	_aviso.offset_top = -tela.y * 0.30
	_aviso.offset_bottom = -tela.y * 0.30 + 60.0

	_dica.offset_left = margem
	_dica.offset_top = margem

	if _status:
		_status.ajustar(tela, _escala)
	_escalar_fontes()


## Reaplica os tamanhos de fonte na escala corrente. Os valores base são os
## mesmos usados na montagem — mantidos aqui em tabela para não haver dois
## lugares dizendo coisas diferentes sobre o mesmo rótulo.
func _escalar_fontes() -> void:
	var tabela := {
		_nome: 24, _papel: 14, _nivel: 16, _exp_txt: 12,
		_hp_txt: 15, _mp_txt: 15, _atk: 17, _def: 17,
		_descricao_titulo: 18, _descricao_texto: 14, _descricao_custo: 14,
		_stats_compacto: 14,
		_faixa: 20, _aviso: 40, _dica: 13,
	}
	for l in tabela.keys():
		if l != null:
			l.add_theme_font_size_override("font_size", int(roundf(float(tabela[l]) * _escala)))
	for item in _itens:
		var l: Label = item.get("rotulo", null)
		if l != null:
			l.add_theme_font_size_override("font_size", int(roundf(17.0 * _escala)))


## --- Painel de status ---

func mostrar_unidade(u: TacticalUnit) -> void:
	if u == null:
		return
	_retrato.texture = SpriteFactory.retrato(u)
	_nome.text = u.unit_name
	_papel.text = u.role_name
	_nivel.text = "Nv %d" % u.level
	_atk.text = "ATQ %d" % int(u.atk)
	_def.text = "DEF %d" % int(u.def)
	_stats_compacto.text = "ATQ %d · DEF %d" % [int(u.atk), int(u.def)]

	_hp_txt.text = "%d/%d" % [int(ceilf(u.hp)), int(u.max_hp)]
	_hp_barra.value = u.hp_ratio()
	_cor_da_barra(_hp_barra, _cor_hp(u.hp_ratio()))

	## Quem não tem MP não ganha barra vazia: barra zerada parece defeito, e
	## metade do bestiário simplesmente não conjura.
	var tem_mp := u.max_mp > 0.0
	_mp_barra.visible = tem_mp
	_mp_linha.visible = tem_mp
	if tem_mp:
		_mp_txt.text = "%d/%d" % [int(ceilf(u.mp)), int(u.max_mp)]
		_mp_barra.value = u.mp_ratio()

	## Inimigo não tem barra de EXP: ele não sobe de nível.
	if u.is_ally:
		_exp_barra.visible = true
		_exp_barra.value = u.exp_ratio()
		_exp_txt.text = "EXP %d/%d" % [u.exp_no_nivel(), u.exp_do_nivel()]
	else:
		_exp_barra.visible = false
		_exp_txt.text = "inimigo"


static func _cor_hp(r: float) -> Color:
	if r > 0.5:
		return HP_CHEIO
	if r > 0.22:
		return HP_MEIO
	return HP_BAIXO


func _cor_da_barra(b: ProgressBar, cor: Color) -> void:
	var s := b.get_theme_stylebox("fill") as StyleBoxFlat
	if s != null:
		s.bg_color = cor


## --- Menu ---

## `itens` = [{id, texto, ativo(bool), nota(String)}]. A cena decide o que entra;
## o HUD só desenha e navega.
func abrir_menu(itens: Array) -> void:
	_itens.clear()
	for filho in _menu_lista.get_children():
		filho.queue_free()

	for d in itens:
		var linha := PanelContainer.new()
		linha.add_theme_stylebox_override("panel", _caixa(Color(0, 0, 0, 0), Color(0, 0, 0, 0), 0))
		var h := HBoxContainer.new()
		h.add_theme_constant_override("separation", 10)
		linha.add_child(h)

		var ativo := bool(d.get("ativo", true))
		var l := _rotulo(String(d["texto"]), 17, TEXTO if ativo else Color(0.42, 0.44, 0.50))
		l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		h.add_child(l)

		var nota := String(d.get("nota", ""))
		if nota != "":
			var n := _rotulo(nota, 13, TEXTO_FRACO if ativo else Color(0.36, 0.38, 0.44))
			h.add_child(n)

		_menu_lista.add_child(linha)
		_itens.append({"id": String(d["id"]), "ativo": ativo, "linha": linha, "rotulo": l})

	_selecao = 0
	_garantir_selecao_valida(1)
	_menu.visible = true
	_pintar_selecao()
	_escalar_fontes()
	selecao_mudou.emit(item_selecionado())


func fechar_menu() -> void:
	_menu.visible = false


func menu_aberto() -> bool:
	return _menu.visible


func mover_selecao(passo: int) -> void:
	if _itens.is_empty():
		return
	_selecao = wrapi(_selecao + passo, 0, _itens.size())
	_garantir_selecao_valida(1 if passo >= 0 else -1)
	_pintar_selecao()
	selecao_mudou.emit(item_selecionado())


## Pula os itens desativados. Se TODOS estiverem desativados, para em vez de
## girar para sempre — situação rara mas que travaria o jogo.
func _garantir_selecao_valida(sentido: int) -> void:
	for _i in range(_itens.size()):
		if bool(_itens[_selecao]["ativo"]):
			return
		_selecao = wrapi(_selecao + sentido, 0, _itens.size())


func _pintar_selecao() -> void:
	for i in range(_itens.size()):
		var linha: PanelContainer = _itens[i]["linha"]
		var marcado := i == _selecao
		linha.add_theme_stylebox_override("panel",
			_caixa(SELECAO if marcado else Color(0, 0, 0, 0),
				   BORDA if marcado else Color(0, 0, 0, 0), 1 if marcado else 0))


func item_selecionado() -> String:
	if _itens.is_empty():
		return ""
	return String(_itens[_selecao]["id"])


func confirmar() -> void:
	var id := item_selecionado()
	if id != "" and bool(_itens[_selecao]["ativo"]):
		comando_escolhido.emit(id)


## --- Descrição, faixa e avisos ---

func mostrar_descricao(titulo: String, texto: String, custo := "") -> void:
	_descricao_titulo.text = titulo
	_descricao_texto.text = texto
	_descricao_custo.text = custo
	_descricao.visible = true


func esconder_descricao() -> void:
	_descricao.visible = false


## Faixa de turno: entra deslizando de cima, segura e sai. O deslocamento e o
## que faz o olho registrar a troca de vez sem precisar ler o nome.
func anunciar_turno(texto: String, cor := TEXTO) -> void:
	_faixa.text = texto
	_faixa.add_theme_color_override("font_color", cor)
	_faixa.modulate.a = 0.0
	var base := _faixa.position.y
	_faixa.position.y = base - 14.0

	var tw := create_tween()
	tw.set_parallel(true)
	tw.tween_property(_faixa, "modulate:a", 1.0, 0.16)
	tw.tween_property(_faixa, "position:y", base, 0.26).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.chain().tween_interval(1.0)
	tw.chain().tween_property(_faixa, "modulate:a", 0.0, 0.4)


## Aviso grande e curto: "Crítico", "Errou", "Subiu de nível". Sobe enquanto
## desaparece — o movimento é o que faz ser lido de canto de olho.
func avisar(texto: String, cor := TEXTO) -> void:
	_aviso.text = texto
	_aviso.add_theme_color_override("font_color", cor)
	_aviso.modulate.a = 0.0
	_aviso.scale = Vector2(0.8, 0.8)
	_aviso.pivot_offset = _aviso.size * 0.5

	## Estoura grande e assenta. O exagero no primeiro quadro e o que faz o aviso
	## ser lido de canto de olho, sem tirar o jogador do campo.
	var tw := create_tween()
	tw.set_parallel(true)
	tw.tween_property(_aviso, "modulate:a", 1.0, 0.08)
	tw.tween_property(_aviso, "scale", Vector2(1.18, 1.18), 0.13).set_trans(Tween.TRANS_QUINT).set_ease(Tween.EASE_OUT)
	tw.chain().tween_property(_aviso, "scale", Vector2.ONE, 0.16).set_trans(Tween.TRANS_BACK)
	tw.chain().tween_interval(0.55)
	tw.chain().tween_property(_aviso, "modulate:a", 0.0, 0.35)


func definir_dica(texto: String) -> void:
	_dica.text = texto


## --- Ficha do personagem ---

func abrir_status(u: TacticalUnit, batalha: TacticsBattle) -> void:
	if _status == null:
		return
	_status.mostrar(u, batalha)
	_status.ajustar(get_viewport().get_visible_rect().size, _escala)
	_cortina.visible = true
	## O menu e a descricao somem enquanto a ficha esta aberta: sao a mesma
	## informacao em versao curta, e brigariam por atencao com a versao longa.
	_menu.visible = false
	_descricao.visible = false
	## Entrada suave, para a ficha nao aparecer como um susto.
	_status.modulate.a = 0.0
	_cortina.modulate.a = 0.0
	var tw := create_tween()
	tw.set_parallel(true)
	tw.tween_property(_cortina, "modulate:a", 1.0, 0.14)
	tw.tween_property(_status, "modulate:a", 1.0, 0.18)


func fechar_status() -> void:
	if _status == null or not _status.visible:
		return
	_status.visible = false
	_cortina.visible = false
	_menu.visible = not _itens.is_empty()
	_descricao.visible = _descricao_titulo.text != ""


func status_aberto() -> bool:
	return _status != null and _status.visible
