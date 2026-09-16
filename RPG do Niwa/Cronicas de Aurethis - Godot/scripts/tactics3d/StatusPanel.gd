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
## ficha ficava ilegivel sobre o proprio painel de rodape. Como no resto da
## interface, nenhuma cor nasce aqui: todas saem de `TelaEstilo`.
const FUNDO := TelaEstilo.FUNDO_FICHA
const BORDA := TelaEstilo.BORDA
const BORDA_FRACA := TelaEstilo.BORDA_FRACA
const TEXTO := TelaEstilo.TEXTO
const FRACO := TelaEstilo.TEXTO_FRACO
const TITULO := TelaEstilo.TITULO

## Margem interna da ficha, em unidades da tela BASE. Escala junto com a fonte.
const MARGEM := 12.0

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
## Ultima medida de tela recebida, para a altura poder ser refeita sozinha
## quando o conteudo terminar de se medir.
var _ultima_tela := Vector2.ZERO


func _init() -> void:
	add_theme_stylebox_override("panel", _caixa(FUNDO, BORDA))
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	## Se algum dia o conteudo minimo ainda passar da largura reservada, que
	## sobre igual dos dois lados em vez de vazar so pela direita: assim o
	## defeito aparece na captura em vez de sumir fora da tela.
	grow_horizontal = Control.GROW_DIRECTION_BOTH
	grow_vertical = Control.GROW_DIRECTION_BOTH
	visible = false
	_montar()


func _caixa(fundo: Color, borda: Color, largura := 1, margem := MARGEM) -> StyleBoxFlat:
	return TelaEstilo.caixa_escalada(fundo, borda, largura, margem, _escala)


## Rótulo da ficha. O tamanho pedido é o da tela BASE; a escala corrente entra
## aqui, e o tamanho pedido fica guardado no próprio nó para `_reescalar` poder
## reaplicar sem que o arquivo tenha uma segunda tabela de tamanhos dizendo
## outra coisa — que é como as duas telas do projeto já divergiram uma vez.
func _rotulo(txt: String, tam: int, cor: Color) -> Label:
	var l := TelaEstilo.rotulo_hud(txt, int(roundf(float(tam) * _escala)), cor)
	l.set_meta("tam", tam)
	return l


## Rótulo que cede em vez de empurrar. Ver `TelaEstilo.rotulo_elidido`.
func _elidido(txt: String, tam: int, cor: Color) -> Label:
	var l := TelaEstilo.rotulo_elidido(txt, int(roundf(float(tam) * _escala)), cor)
	l.set_meta("tam", tam)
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
	raiz.minimum_size_changed.connect(_encaixar_altura)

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
	moldura.add_theme_stylebox_override("panel",
		_caixa(TelaEstilo.FUNDO_MOLDURA, BORDA_FRACA))
	## Encolhe em vez de preencher a celula. Preenchendo, em uma coluna so o
	## retrato esticava para metade da largura da tela e virava um cartaz de
	## trezentos pixels com a mesma arte de trinta e dois.
	moldura.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	moldura.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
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
	## Os três rótulos de identidade são elididos: um Label comum informa o texto
	## inteiro como largura mínima, e um nome comprido não era cortado — ele
	## esticava a coluna, empurrava os vitais e vazava a ficha pela direita.
	_nome = _elidido("—", 28, TEXTO)
	ident.add_child(_nome)
	_papel = _elidido("", 15, FRACO)
	ident.add_child(_papel)
	_nivel = _rotulo("", 16, TEXTO)
	ident.add_child(_nivel)
	_exp = _elidido("", 13, FRACO)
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
	## O TRAÇO vem primeiro, antes de qualquer número.
	##
	## É a única coisa da ficha que o jogador não pode mudar nem deduzir:
	## build ele escolheu, atributos ele vê subir, alcance está no menu. O
	## traço é a regra própria daquela pessoa, e uma regra que o jogo não
	## conta é indistinguível de bug.
	if u.is_ally and Identidades.traco_nome(u.unit_name) != "":
		_traco(_campo, Identidades.traco_nome(u.unit_name),
			Identidades.traco_texto(u.unit_name))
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
		nome.custom_minimum_size.x = roundf(74.0 * _escala)
		h.add_child(nome)
		h.add_child(_rotulo(rot, 14, Elements.cor_do_rotulo(f)))
		_resistencias.add_child(h)
	## Sem resistência nenhuma, a seção SOME — não vira uma linha dizendo que
	## não há nada.
	##
	## Até 11/09/2026 ela escrevia "Nenhuma — recebe tudo por igual", e isso
	## fazia sentido enquanto ter ou não ter resistência era informação: quem
	## lia a ficha precisava saber que aquela pessoa não tinha. Com os elementos
	## fora do jogo, ninguém tem — e uma linha que aparece em todos os
	## dezesseis, em todo turno, dizendo sempre a mesma coisa, deixa de ser
	## informação e passa a ser ruído ocupando o painel.
	##
	## A seção continua aqui, e não foi apagada, porque a exceção do cliente
	## continua de pé: as invocações do Lucca podem ter elemento, e quando
	## tiverem é aqui que isso aparece.
	_resistencias.visible = achou

	_limpar(_habilidade)
	var s := u.skill
	if s == null:
		_habilidade.add_child(_rotulo("Sem habilidade. Só o ataque básico.", 13, FRACO))
	else:
		_habilidade.add_child(_elidido(s.nome, 18, TEXTO))
		var desc := _rotulo(s.descricao, 13, FRACO)
		desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		## Mínima de 1 px, e não de 200: 200 px numa tela de celular era largura
		## suficiente para a coluna de habilidade sozinha estourar a ficha. Quem
		## dá largura à coluna é o `SIZE_EXPAND_FILL` do pai; a mínima só precisa
		## ser pequena o bastante para a quebra de linha poder acontecer.
		desc.custom_minimum_size.x = 1
		desc.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		_habilidade.add_child(desc)
		_linha(_habilidade, "Custo", "%d MP" % int(s.custo_mp))
		_linha(_habilidade, "Alcance", "%d a %d" % [s.alcance_min, s.alcance_max])
		if s.area_ativa():
			_linha(_habilidade, "Área", "%s %d" % [s.forma, s.tamanho])
		## A linha de elemento saiu em 13/09/2026, a pedido do cliente: elemento
		## não aparece mais no menu.
		if s.recarga > 0:
			var falta := u.recarga_de(s.id)
			_linha(_habilidade, "Recarga", "%d turno(s)" % s.recarga if falta <= 0 else "esperando %d" % falta)

	visible = true


## Reaplica o tamanho de fonte de toda a subárvore na escala corrente.
##
## Percorre a árvore em vez de guardar uma lista de rótulos porque a ficha é
## remontada a cada `mostrar` — uma lista guardada apontaria para nós já
## liberados na segunda abertura.
func _reescalar(no: Node) -> void:
	var l := no as Label
	if l != null and l.has_meta("tam"):
		l.add_theme_font_size_override("font_size",
			int(roundf(float(l.get_meta("tam")) * _escala)))
	for f in no.get_children():
		_reescalar(f)


func _limpar(c: Control) -> void:
	for f in c.get_children():
		c.remove_child(f)
		f.queue_free()


## O traço tem bloco próprio, e não uma linha de rótulo e valor.
##
## O texto dele é uma FRASE, não um número: posto numa linha horizontal ele
## somava trinta caracteres à largura mínima da coluna e era o que mais empurrava
## a ficha para fora da tela. Aqui ele ganha o nome em destaque e a frase
## quebrada por baixo, que também é como se lê melhor.
func _traco(pai: Control, nome: String, texto: String) -> void:
	pai.add_child(_rotulo(nome, 14, TITULO))
	var t := _rotulo(texto, 13, TEXTO)
	t.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	## Sem mínima de largura o Label pede a frase inteira numa linha só e a
	## quebra nunca acontece.
	t.custom_minimum_size.x = 1
	t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	pai.add_child(t)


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
	r.custom_minimum_size.x = roundf(34.0 * _escala)
	h.add_child(r)
	var v := _rotulo("%d/%d" % [int(ceilf(atual)), int(maximo)], 14, TEXTO)
	v.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.add_child(v)
	pai.add_child(h)

	var b := TelaEstilo.barra(cor, roundf(10.0 * _escala))
	b.custom_minimum_size.x = roundf(60.0 * _escala)
	b.max_value = maxf(maximo, 1.0)
	b.value = atual
	pai.add_child(b)


## Reposiciona a ficha na tela. Ocupa uma faixa central com margem — em tela
## estreita, quase tudo; em monitor largo, não vira um cartaz.
func ajustar(tela: Vector2, escala: float) -> void:
	_escala = escala
	var margem_x := maxf(tela.x * 0.06, 16.0)
	var margem_y := maxf(tela.y * 0.07, 16.0)
	## Arranjo antes da medida: o numero de colunas muda a altura do conteudo.
	##
	## O limiar vem de `TelaEstilo` e é o mesmo do resto da interface. Escrito à
	## mão como `tela.x < 720.0`, ele deixava de fora justamente a janela de 720
	## px de largura: a ficha continuava em tres colunas, a largura minima do
	## conteudo passava da largura da tela e metade da ficha ficava fora do
	## monitor, do lado direito, sem rolagem horizontal para alcançar.
	var estreito := TelaEstilo.estreito(tela)
	## A escala tambem tem de chegar nas fontes. Antes ela so era guardada, entao
	## numa janela pequena a HUD encolhia e a ficha continuava em tamanho de
	## monitor — que era a outra metade do vazamento.
	_reescalar(self)
	if _corpo:
		_corpo.columns = 1 if estreito else 3
	if _topo:
		_topo.columns = 2 if estreito else 3

	if _retrato:
		var lado := clampf(minf(tela.x, tela.y) * 0.16, 56.0, 128.0)
		_retrato.custom_minimum_size = Vector2(lado, lado)
	add_theme_stylebox_override("panel", _caixa(FUNDO, BORDA))
	if _topo:
		_topo.add_theme_constant_override("h_separation", int(roundf(14.0 * _escala)))
		_topo.add_theme_constant_override("v_separation", int(roundf(10.0 * _escala)))
	if _corpo:
		_corpo.add_theme_constant_override("h_separation", int(roundf(18.0 * _escala)))
		_corpo.add_theme_constant_override("v_separation", int(roundf(12.0 * _escala)))

	## Largura por margem, ALTURA pelo conteudo (com teto). Esticar ate embaixo
	## deixava metade da ficha em branco no monitor.
	set_anchors_preset(Control.PRESET_FULL_RECT)
	offset_left = margem_x
	offset_right = -margem_x
	_ultima_tela = tela
	_encaixar_altura()

	## Rotulo de EXP encurtado em tela estreita: a frase inteira empurrava a
	## coluna de identidade para fora do painel.
	if _exp and _exp.has_meta("longo"):
		_exp.text = String(_exp.get_meta("curto")) if estreito else String(_exp.get_meta("longo"))


## Altura da ficha: a do conteudo, com piso e teto, centrada na tela.
##
## Vive separado de `ajustar` porque o conteudo so sabe a propria altura DEPOIS
## de o container ter medido os filhos, e isso acontece um quadro adiante. Na
## abertura, a conta rodava com a medida do quadro anterior e a ficha vinha ou
## esticada ate o teto ou curta demais, com uma faixa morta embaixo. Ligada em
## `minimum_size_changed`, ela se corrige sozinha assim que a medida certa
## existe, sem depender de ninguem de fora chamar de novo.
func _encaixar_altura() -> void:
	if not visible or _ultima_tela.y <= 0.0:
		return
	var margem_y := maxf(_ultima_tela.y * 0.07, 16.0)
	var teto := _ultima_tela.y - margem_y * 2.0
	## A altura do CONTEUDO, e nao a do ScrollContainer: no eixo em que rola, o
	## ScrollContainer informa altura minima zero, e medir por ele colapsava a
	## ficha para uma tira de nada. Se o conteudo passar do teto, o teto vence e a
	## rolagem por dentro resolve o resto — em tela de celular deitado nao ha
	## altura para tudo, e exigir um deslize e melhor que espremer o texto.
	var alt := _conteudo.get_combined_minimum_size().y if _conteudo else 320.0
	alt += _caixa(FUNDO, BORDA).get_minimum_size().y
	## Uma folga de um pelo. Sem ela, conteudo e caixa dao exatamente a mesma
	## altura, o arredondamento de um pixel sobra para o lado errado e o
	## ScrollContainer acende a barra de rolagem numa ficha que cabe inteira.
	alt += roundf(4.0 * _escala)
	var altura := clampf(alt, 220.0, teto)
	var sobra := roundf((_ultima_tela.y - altura) * 0.5)
	offset_top = sobra
	offset_bottom = -sobra
