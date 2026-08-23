class_name StatusPanel
extends PanelContainer

## A ficha completa do personagem, aberta por cima da batalha.
##
## Existe porque o painel de rodapé só cabe o que se olha o tempo todo (HP, MP,
## ATQ, DEF). O resto — mobilidade, alcance, resistências, estado da recarga — é
## o que decide a jogada e estava invisível. Sem esta tela, a build que o
## jogador montou era metade adivinhação.
##
## Toda a informação daqui é DERIVADA: nada é digitado duas vezes. Se um número
## mudar na regra, muda aqui junto.

## Opaco de verdade. Com 97% de opacidade o HUD de baixo ainda atravessava e a
## ficha ficava ilegivel sobre o proprio painel de rodape.
const FUNDO := Color(0.045, 0.055, 0.085, 1.0)
const BORDA := Color(0.72, 0.76, 0.86, 0.9)
const BORDA_FRACA := Color(0.40, 0.44, 0.54, 0.8)
const TEXTO := Color(0.94, 0.95, 0.98)
const FRACO := Color(0.62, 0.66, 0.76)
const TITULO := Color(0.96, 0.88, 0.58)

var _retrato: TextureRect = null
var _nome: Label = null
var _papel: Label = null
var _nivel: Label = null
var _exp: Label = null
var _vitais: VBoxContainer = null
var _atributos: GridContainer = null
var _campo: VBoxContainer = null
var _habilidade: VBoxContainer = null
var _resistencias: VBoxContainer = null
var _escala := 1.0
## Os dois contentores que mudam de arranjo conforme a largura da tela.
var _topo: GridContainer = null
var _corpo: GridContainer = null
var _rolagem: ScrollContainer = null
## O conteudo de verdade. E dele que sai a altura — o ScrollContainer nunca
## informa o tamanho do que carrega, e medir por ele colapsava a ficha.
var _conteudo: VBoxContainer = null


func _init() -> void:
	add_theme_stylebox_override("panel", _caixa(FUNDO, BORDA))
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	visible = false
	_montar()


func _caixa(fundo: Color, borda: Color, largura := 1) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = fundo
	s.border_color = borda
	s.set_border_width_all(largura)
	s.set_corner_radius_all(0)
	s.set_content_margin_all(14)
	return s


func _rotulo(txt: String, tam: int, cor: Color) -> Label:
	var l := Label.new()
	l.text = txt
	l.add_theme_color_override("font_color", cor)
	l.add_theme_font_size_override("font_size", tam)
	l.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.85))
	l.add_theme_constant_override("outline_size", 4)
	return l


## Cabeçalho de seção: rótulo dourado com um filete por baixo. É o que quebra a
## ficha em blocos legíveis em vez de uma lista corrida de números.
func _secao(pai: Control, txt: String) -> void:
	pai.add_child(_rotulo(txt, 13, TITULO))
	var risco := Panel.new()
	risco.custom_minimum_size.y = 1
	var st := StyleBoxFlat.new()
	st.bg_color = BORDA_FRACA
	risco.add_theme_stylebox_override("panel", st)
	pai.add_child(risco)


func _montar() -> void:
	## Rolagem por fora de tudo: em celular deitado a ficha nao cabe na vertical,
	## e cortar informacao de atributo e pior que exigir um deslize.
	_rolagem = ScrollContainer.new()
	_rolagem.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	add_child(_rolagem)

	var raiz := VBoxContainer.new()
	raiz.add_theme_constant_override("separation", 10)
	raiz.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_conteudo = raiz
	_rolagem.add_child(raiz)

	## Cabecalho: retrato, identidade e vitais. Em grade, e nao em linha, para as
	## colunas poderem QUEBRAR em tela estreita em vez de serem cortadas.
	var topo := GridContainer.new()
	topo.columns = 3
	topo.add_theme_constant_override("h_separation", 14)
	topo.add_theme_constant_override("v_separation", 10)
	topo.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_topo = topo
	raiz.add_child(topo)

	var moldura := PanelContainer.new()
	moldura.add_theme_stylebox_override("panel", _caixa(Color(0.09, 0.10, 0.14, 1.0), BORDA_FRACA))
	topo.add_child(moldura)
	_retrato = TextureRect.new()
	_retrato.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_retrato.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_retrato.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_retrato.custom_minimum_size = Vector2(96, 96)
	moldura.add_child(_retrato)

	var ident := VBoxContainer.new()
	ident.add_theme_constant_override("separation", 3)
	ident.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	topo.add_child(ident)
	_nome = _rotulo("—", 28, TEXTO)
	ident.add_child(_nome)
	_papel = _rotulo("", 15, FRACO)
	ident.add_child(_papel)
	_nivel = _rotulo("", 16, TEXTO)
	ident.add_child(_nivel)
	_exp = _rotulo("", 13, FRACO)
	ident.add_child(_exp)

	_vitais = VBoxContainer.new()
	_vitais.add_theme_constant_override("separation", 3)
	_vitais.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	topo.add_child(_vitais)

	## Corpo: atributos, campo e habilidade. Tres colunas no monitor, uma so no
	## celular — mesma informacao, arranjo diferente.
	var corpo := GridContainer.new()
	corpo.columns = 3
	corpo.add_theme_constant_override("h_separation", 18)
	corpo.add_theme_constant_override("v_separation", 12)
	corpo.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_corpo = corpo
	raiz.add_child(corpo)

	var c1 := VBoxContainer.new()
	c1.add_theme_constant_override("separation", 4)
	c1.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	corpo.add_child(c1)
	_secao(c1, "ATRIBUTOS")
	_atributos = GridContainer.new()
	_atributos.columns = 2
	_atributos.add_theme_constant_override("h_separation", 16)
	_atributos.add_theme_constant_override("v_separation", 2)
	c1.add_child(_atributos)

	var c2 := VBoxContainer.new()
	c2.add_theme_constant_override("separation", 4)
	c2.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	corpo.add_child(c2)
	_secao(c2, "EM CAMPO")
	_campo = VBoxContainer.new()
	_campo.add_theme_constant_override("separation", 2)
	c2.add_child(_campo)
	_secao(c2, "RESISTÊNCIAS")
	_resistencias = VBoxContainer.new()
	_resistencias.add_theme_constant_override("separation", 2)
	c2.add_child(_resistencias)

	var c3 := VBoxContainer.new()
	c3.add_theme_constant_override("separation", 4)
	c3.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	c3.size_flags_stretch_ratio = 1.3
	corpo.add_child(c3)
	_secao(c3, "HABILIDADE")
	_habilidade = VBoxContainer.new()
	_habilidade.add_theme_constant_override("separation", 3)
	c3.add_child(_habilidade)

	raiz.add_child(_rotulo("Esc para fechar", 12, FRACO))


## --- Preenchimento ---

func mostrar(u: TacticalUnit, batalha: TacticsBattle) -> void:
	if u == null:
		return
	_retrato.texture = SpriteFactory.retrato(u)
	_nome.text = u.unit_name
	_papel.text = u.role_name if not u.is_ally else "Build: %s" % u.role_name
	_nivel.text = "Nível %d" % u.level
	var longo := "EXP %d / %d para o próximo" % [u.exp_no_nivel(), u.exp_do_nivel()] if u.is_ally else "Recompensa: %d EXP" % u.exp_reward
	var curto := "EXP %d/%d" % [u.exp_no_nivel(), u.exp_do_nivel()] if u.is_ally else "%d EXP" % u.exp_reward
	_exp.set_meta("longo", longo)
	_exp.set_meta("curto", curto)
	_exp.text = longo

	_limpar(_vitais)
	_barra(_vitais, "HP", u.hp, u.max_hp, Color(0.52, 0.86, 0.36))
	if u.max_mp > 0.0:
		_barra(_vitais, "MP", u.mp, u.max_mp, Color(0.34, 0.72, 0.92))
	if u.is_ally:
		_barra(_vitais, "EXP", float(u.exp_no_nivel()), float(maxi(u.exp_do_nivel(), 1)), Color(0.85, 0.42, 0.62))

	_limpar(_atributos)
	for par in [["Ataque", u.atk], ["Defesa", u.def], ["Poder mágico", u.mat],
				["Resist. mágica", u.mdf], ["Agilidade", u.agi], ["Sorte", u.luk]]:
		_atributos.add_child(_rotulo(String(par[0]), 14, FRACO))
		_atributos.add_child(_rotulo(str(int(par[1])), 14, TEXTO))

	_limpar(_campo)
	_linha(_campo, "Movimento", "%d passos" % u.move_range)
	_linha(_campo, "Alcance da arma", "%d" % u.attack_range)
	## Ordem de turno é por agilidade — dizer isso aqui evita que o jogador
	## descubra na tentativa e erro por que age antes ou depois.
	_linha(_campo, "Ordem de turno", "por agilidade")
	if batalha != null and batalha.grid != null and u.is_alive():
		_linha(_campo, "Altura do terreno", "%d degrau(s)" % batalha.grid.altura(u.cell))

	_limpar(_resistencias)
	var achou := false
	for e in Elements.TODOS:
		var f := u.resistencia_a(e)
		var rot := Elements.rotulo(f)
		if rot == "":
			continue
		achou = true
		var h := HBoxContainer.new()
		h.add_theme_constant_override("separation", 8)
		var nome := _rotulo(Elements.nome(e), 14, Elements.cor(e))
		nome.custom_minimum_size.x = 74
		h.add_child(nome)
		h.add_child(_rotulo(rot, 14, Elements.cor_do_rotulo(f)))
		_resistencias.add_child(h)
	if not achou:
		_resistencias.add_child(_rotulo("Nenhuma — recebe tudo por igual.", 13, FRACO))

	_limpar(_habilidade)
	var s := u.skill
	if s == null:
		_habilidade.add_child(_rotulo("Sem habilidade. Só o ataque básico.", 13, FRACO))
	else:
		_habilidade.add_child(_rotulo(s.nome, 18, TEXTO))
		var desc := _rotulo(s.descricao, 13, FRACO)
		desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		desc.custom_minimum_size.x = 200
		_habilidade.add_child(desc)
		_linha(_habilidade, "Custo", "%d MP" % int(s.custo_mp))
		_linha(_habilidade, "Alcance", "%d a %d" % [s.alcance_min, s.alcance_max])
		if s.area_ativa():
			_linha(_habilidade, "Área", "%s %d" % [s.forma, s.tamanho])
		_linha(_habilidade, "Elemento", Elements.nome(s.elemento))
		if s.recarga > 0:
			var falta := u.recarga_de(s.id)
			_linha(_habilidade, "Recarga", "%d turno(s)" % s.recarga if falta <= 0 else "esperando %d" % falta)

	visible = true


func _limpar(c: Control) -> void:
	for f in c.get_children():
		c.remove_child(f)
		f.queue_free()


func _linha(pai: Control, rotulo: String, valor: String) -> void:
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 8)
	var a := _rotulo(rotulo, 14, FRACO)
	a.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.add_child(a)
	h.add_child(_rotulo(valor, 14, TEXTO))
	pai.add_child(h)


func _barra(pai: Control, rotulo: String, atual: float, maximo: float, cor: Color) -> void:
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 6)
	var r := _rotulo(rotulo, 14, FRACO)
	r.custom_minimum_size.x = 34
	h.add_child(r)
	var v := _rotulo("%d/%d" % [int(ceilf(atual)), int(maximo)], 14, TEXTO)
	v.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.add_child(v)
	pai.add_child(h)

	var b := ProgressBar.new()
	b.show_percentage = false
	b.custom_minimum_size = Vector2(140, 10)
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.max_value = maxf(maximo, 1.0)
	b.value = atual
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
	pai.add_child(b)


## Reposiciona a ficha na tela. Ocupa uma faixa central com margem — em tela
## estreita, quase tudo; em monitor largo, não vira um cartaz.
func ajustar(tela: Vector2, escala: float) -> void:
	_escala = escala
	var margem_x := maxf(tela.x * 0.06, 16.0)
	var margem_y := maxf(tela.y * 0.07, 16.0)
	## Arranjo antes da medida: o numero de colunas muda a altura do conteudo.
	var estreito := tela.x < 720.0
	if _corpo:
		_corpo.columns = 1 if estreito else 3
	if _topo:
		_topo.columns = 2 if estreito else 3

	if _retrato:
		var lado := clampf(minf(tela.x, tela.y) * 0.16, 56.0, 128.0)
		_retrato.custom_minimum_size = Vector2(lado, lado)

	## Largura por margem, ALTURA pelo conteudo (com teto). Esticar ate embaixo
	## deixava metade da ficha em branco no monitor.
	set_anchors_preset(Control.PRESET_FULL_RECT)
	offset_left = margem_x
	offset_right = -margem_x
	var teto := tela.y - margem_y * 2.0
	if estreito:
		## Em retrato a ficha ocupa a altura toda disponivel e rola por dentro.
		## Tentar caber tudo sem rolagem so espremia o texto ate ficar ilegivel.
		offset_top = margem_y
		offset_bottom = -margem_y
	else:
		var alt_conteudo := _conteudo.get_combined_minimum_size().y + 40.0 if _conteudo else 320.0
		var altura := clampf(alt_conteudo, 220.0, teto)
		var sobra := (tela.y - altura) * 0.5
		offset_top = sobra
		offset_bottom = -sobra

	## Rotulo de EXP encurtado em tela estreita: a frase inteira empurrava a
	## coluna de identidade para fora do painel.
	if _exp and _exp.has_meta("longo"):
		_exp.text = String(_exp.get_meta("curto")) if estreito else String(_exp.get_meta("longo"))
