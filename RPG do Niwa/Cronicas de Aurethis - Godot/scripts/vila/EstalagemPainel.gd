class_name EstalagemPainel
extends Control

## O balcao da estalagem: paga-se e descansa-se (cliente, 10/10/2026, decisao 5).
##
## Teclado so, como o balcao da loja: Enter descansa, Esc sai. A regra de preco
## e de quanto volta e de `Descanso`; aqui so se mostra e se repassa a tecla.
##
## O painel mostra o grupo LINHA A LINHA, com a vida e a anima que faltam em
## cada um, porque o preco sai exatamente disso: quem olha a conta tem de poder
## conferir de onde ela veio sem abrir o codigo.

## Fechou o balcao.
signal fechou
## O descanso foi pago. Quem montou a vila salva o jogo neste sinal.
signal descansou(gasto: int)

var _progresso: ProgressoMundo = null

## A coluna e a linha que decidem ONDE na tela o balcao fica. Ver `abrir`.
var _coluna: VBoxContainer
var _linha: HBoxContainer

var _titulo: Label
var _moedas: Label
var _lista: VBoxContainer
var _preco: Label
var _aviso: Label


func _init() -> void:
	visible = false
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE

	## O balcao nao e centralizado nos dois eixos como o da loja, e tem motivo:
	## a estalajadeira de Aguas Claras fica no MEIO da tela, e o painel centrado
	## cobria exatamente ela — o jogador conversava com alguem escondido pela
	## propria conversa. Descoberto na captura, nao no codigo: a primeira saiu
	## com uma silhueta escura atras do painel e so a medida das posicoes de
	## tela disse de quem era.
	##
	## Entao a coluna manda o painel para a metade LIVRE, e quem diz qual e ela
	## e `abrir`, com a altura de tela de quem esta falando.
	_coluna = VBoxContainer.new()
	_coluna.set_anchors_preset(Control.PRESET_FULL_RECT)
	_coluna.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_coluna.alignment = BoxContainer.ALIGNMENT_END
	_coluna.add_theme_constant_override("separation", 0)
	## Uma margem de tela: encostado na beirada, o rodape do painel — a linha
	## das teclas — saia cortado pela borda de baixo.
	_coluna.offset_left = 16
	_coluna.offset_top = 16
	_coluna.offset_right = -16
	_coluna.offset_bottom = -16
	add_child(_coluna)

	_linha = HBoxContainer.new()
	_linha.alignment = BoxContainer.ALIGNMENT_CENTER
	_linha.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_coluna.add_child(_linha)

	var painel := PanelContainer.new()
	painel.custom_minimum_size = Vector2(460, 0)
	painel.add_theme_stylebox_override("panel",
		TelaEstilo.caixa(TelaEstilo.FUNDO_MENU, TelaEstilo.BORDA, 1, 16))
	_linha.add_child(painel)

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

	_preco = TelaEstilo.rotulo_hud("", 16, TelaEstilo.TEXTO)
	_preco.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_preco.custom_minimum_size = Vector2(428, 40)
	col.add_child(_preco)

	_aviso = TelaEstilo.rotulo_hud("", 14, TelaEstilo.RUIM)
	col.add_child(_aviso)

	col.add_child(TelaEstilo.rotulo_hud(
		"Enter descansar   ·   Esc sair", 13, TelaEstilo.TEXTO_FRACO))


## O RETANGULO do painel, em fracao de tela, medido da captura de 10/10/2026:
## 460 de 1920 de largo, ~300 de 1035 de alto.
const LARGO := 0.24
const ALTO := 0.32
## E a MANCHA de uma figura, em volta do ponto que a camera devolve.
##
## A caixa e SIMETRICA — sobe e desce o mesmo tanto — porque o ponto nao e o pe
## do boneco: conforme a camera e a vila, ele cai perto da cintura. Com a caixa
## so para cima, o balcao da estalagem do oasis disse "nao tapo ninguem" e
## tapou o personagem do jogador, que estava doze pontos de tela abaixo do
## ponto medido. Duas capturas, duas vitimas diferentes, a mesma causa: a
## figura e maior que o ponto.
const FIGURA_LARGA := 0.035
const FIGURA_ALTA := 0.13

## Os seis lugares onde o balcao cabe, EM ORDEM DE PREFERENCIA declarada.
##
## Rodape primeiro porque e onde a fala do jogo mora e onde o jogador ja
## procura texto; centro antes dos lados porque painel encostado na beirada le
## como aviso de sistema, e nao como balcao. Os lados existem para o caso em
## que as duas metades tem gente: a rua de Aguas Claras e vertical, entao
## deslocar para o lado livra o centro inteiro sem tapar ninguem.
##
## A ordem e escolha, e nao sorteio da geometria: com empate, ganha sempre a
## primeira da lista, e por isso o balcao fica no mesmo lugar em vilas
## diferentes em vez de pular conforme quem esta passando na rua.
const LUGARES := [
	[BoxContainer.ALIGNMENT_END, BoxContainer.ALIGNMENT_CENTER],
	[BoxContainer.ALIGNMENT_BEGIN, BoxContainer.ALIGNMENT_CENTER],
	[BoxContainer.ALIGNMENT_END, BoxContainer.ALIGNMENT_END],
	[BoxContainer.ALIGNMENT_END, BoxContainer.ALIGNMENT_BEGIN],
	[BoxContainer.ALIGNMENT_BEGIN, BoxContainer.ALIGNMENT_END],
	[BoxContainer.ALIGNMENT_BEGIN, BoxContainer.ALIGNMENT_BEGIN],
]


## `figuras` sao as posicoes de tela, em fracao (0,0 canto superior esquerdo;
## 1,1 inferior direito), de TODO MUNDO que esta no quadro — quem atende, o
## personagem do jogador e os moradores.
##
## A primeira versao olhava so quem atende, e o conserto trocou de vitima: o
## painel saiu de cima da estalajadeira e foi parar em cima do jogador. Por
## isso a entrada e o CONJUNTO, e a escolha e entre seis lugares e nao dois.
func abrir(quem: String, progresso: ProgressoMundo, figuras: Array = []) -> void:
	var onde: Array = melhor_lugar(figuras)
	_coluna.alignment = int(onde[0])
	_linha.alignment = int(onde[1])
	_progresso = progresso
	_titulo.text = quem
	_aviso.text = ""
	visible = true
	_redesenhar()


## O lugar do balcao: `[alinhamento_vertical, alinhamento_horizontal, tapados]`.
## Publica para a regua perguntar a MESMA funcao que a tela usa.
static func melhor_lugar(figuras: Array) -> Array:
	var melhor: Array = [LUGARES[0][0], LUGARES[0][1], 999]
	for lugar: Array in LUGARES:
		var n := _tapados_em(lugar[0], lugar[1], figuras)
		if n < int(melhor[2]):
			melhor = [lugar[0], lugar[1], n]
		if n == 0:
			break
	return melhor


static func _tapados_em(vertical: int, horizontal: int, figuras: Array) -> int:
	var y0 := 0.0 if vertical == BoxContainer.ALIGNMENT_BEGIN else 1.0 - ALTO
	var x0 := 0.5 - LARGO / 2.0
	if horizontal == BoxContainer.ALIGNMENT_BEGIN:
		x0 = 0.02
	elif horizontal == BoxContainer.ALIGNMENT_END:
		x0 = 0.98 - LARGO
	var n := 0
	for f: Vector2 in figuras:
		var cruza_x: bool = f.x + FIGURA_LARGA > x0 and f.x - FIGURA_LARGA < x0 + LARGO
		var cruza_y: bool = f.y + FIGURA_ALTA > y0 and f.y - FIGURA_ALTA < y0 + ALTO
		if cruza_x and cruza_y:
			n += 1
	return n


func aberta() -> bool:
	return visible


func fechar() -> void:
	if not visible:
		return
	visible = false
	fechou.emit()


## Uma tecla do balcao. Devolve true quando a tecla foi usada.
func tecla(codigo: int) -> bool:
	match codigo:
		KEY_ENTER, KEY_KP_ENTER, KEY_SPACE:
			descansar()
		KEY_ESCAPE, KEY_BACKSPACE:
			fechar()
		_:
			return false
	return true


## Paga o que o bolso cobrir. Devolve o motivo de nao ter feito nada, ou "".
##
## SEM DINHEIRO NAO E RECUSA: o pagamento parcial e a propria regra do preco, e
## so o bolso vazio de verdade — zero aure, ou zero a pagar — nao faz nada.
func descansar() -> String:
	if _progresso == null:
		return "sem grupo"
	if Descanso.preco(_progresso) <= 0:
		_aviso.text = "Ninguém precisa descansar."
		return _aviso.text
	var gasto := Descanso.descansar(_progresso)
	if gasto <= 0:
		_aviso.text = "Não dá nem para a palha do chão."
		_redesenhar()
		return _aviso.text
	_aviso.text = ""
	_redesenhar()
	descansou.emit(gasto)
	return ""


func _redesenhar() -> void:
	_moedas.text = Economia.quanto(_progresso.moedas if _progresso != null else 0)
	for f: Node in _lista.get_children():
		f.free()
	var nomes: Array[String] = []
	if _progresso != null:
		for quem: Variant in _progresso.desgaste.keys():
			nomes.append(String(quem))
	nomes.sort()
	for quem: String in nomes:
		var d := _progresso.desgaste_de(quem)
		var fh := clampf(float(d.get("hp", 1.0)), 0.0, 1.0)
		var fm := clampf(float(d.get("mp", 1.0)), 0.0, 1.0)
		var h := HBoxContainer.new()
		var a := TelaEstilo.rotulo_hud(quem, 16, TelaEstilo.TEXTO)
		a.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		h.add_child(a)
		h.add_child(TelaEstilo.rotulo_hud(
			"vida %.0f%%   ânima %.0f%%" % [fh * 100.0, fm * 100.0], 16,
			TelaEstilo.PONTO))
		_lista.add_child(h)
	if nomes.is_empty():
		_lista.add_child(TelaEstilo.rotulo_hud(
			"O grupo está inteiro.", 16, TelaEstilo.TEXTO_FRACO))
	var cheio := Descanso.preco(_progresso) if _progresso != null else 0
	if cheio <= 0:
		_preco.text = "Nada a pagar."
		return
	var fatia := Descanso.fatia_que_cabe(_progresso)
	if fatia >= 1.0:
		_preco.text = "A noite custa %s, e devolve tudo." % Economia.quanto(cheio)
	else:
		## O PARCIAL E DITO EM NUMERO, e nao em "o que der": o jogador tem de
		## poder decidir entre pagar agora pouco e voltar depois inteiro.
		_preco.text = "A noite inteira custa %s. Com %s, fecha %.0f%% do que falta." % [
			Economia.quanto(cheio), Economia.quanto(_progresso.moedas), fatia * 100.0]
