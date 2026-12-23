class_name TelaFimDaDemo
extends CanvasLayer

## O fim da demonstração: o Capítulo I fechou e a história para aqui.
##
## Só aparece no pacote da demo (`OS.has_feature("demo")`, ligado no preset de
## exportação) ou com `-- --versao-demo`. No jogo completo o capítulo fecha e a
## estrada continua, sem tela nenhuma no meio.

signal escolheu(id: String)

const FUNDO := "res://Cidades/marcos_posto_07_mirante_da_estrada.png"
const OPCOES := [
	["continuar", "Continuar explorando"],
	["creditos", "Créditos"],
	["titulo", "Voltar ao título"],
]

var _linhas: Array[Label] = []
var _qual := 0


func _init() -> void:
	layer = 92
	visible = false
	var raiz := Control.new()
	raiz.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(raiz)
	var quadro := TextureRect.new()
	quadro.name = "Quadro"
	quadro.set_anchors_preset(Control.PRESET_FULL_RECT)
	quadro.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	quadro.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	quadro.texture = load(FUNDO) as Texture2D
	raiz.add_child(quadro)
	var veu := ColorRect.new()
	veu.color = Color(0.0, 0.0, 0.02, 0.66)
	veu.set_anchors_preset(Control.PRESET_FULL_RECT)
	raiz.add_child(veu)
	var coluna := VBoxContainer.new()
	coluna.set_anchors_preset(Control.PRESET_FULL_RECT)
	coluna.alignment = BoxContainer.ALIGNMENT_CENTER
	coluna.add_theme_constant_override("separation", 14)
	raiz.add_child(coluna)
	for par: Array in [
		["FIM DA DEMONSTRAÇÃO", 46, TelaEstilo.TITULO],
		["Capítulo I — A linha que falta", 22, TelaEstilo.TEXTO],
		["A linha parou sobre o Veio de Ferro. A estrada continua no jogo completo.",
			18, TelaEstilo.TEXTO_FRACO],
		["Obrigado por jogar Crônicas de Aurethis.", 18, TelaEstilo.TEXTO_FRACO],
		["", 14, TelaEstilo.TEXTO]]:
		var l := TelaEstilo.rotulo(String(par[0]), int(par[1]), par[2] as Color)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		coluna.add_child(l)
	for o: Array in OPCOES:
		var l := TelaEstilo.rotulo("", 22, TelaEstilo.TEXTO_FRACO)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		coluna.add_child(l)
		_linhas.append(l)
	_pintar()


static func e_demo() -> bool:
	return OS.has_feature("demo") or OS.get_cmdline_user_args().has("--versao-demo")


func abrir() -> void:
	_qual = 0
	_pintar()
	visible = true


func aberto() -> bool:
	return visible


func fechar() -> void:
	visible = false


func _pintar() -> void:
	for i in _linhas.size():
		var aqui := i == _qual
		_linhas[i].text = ("◆ %s ◆" if aqui else "%s") % String(OPCOES[i][1])
		_linhas[i].add_theme_color_override("font_color",
			TelaEstilo.TITULO if aqui else TelaEstilo.TEXTO_FRACO)


func _input(evento: InputEvent) -> void:
	if not visible:
		return
	evento = Controles.na_porta(evento)
	if not (evento is InputEventKey) or not evento.pressed or evento.echo:
		return
	get_viewport().set_input_as_handled()
	match (evento as InputEventKey).keycode:
		KEY_UP, KEY_W:
			_qual = wrapi(_qual - 1, 0, OPCOES.size())
			_pintar()
		KEY_DOWN, KEY_S:
			_qual = wrapi(_qual + 1, 0, OPCOES.size())
			_pintar()
		KEY_ENTER, KEY_KP_ENTER, KEY_SPACE:
			escolheu.emit(String(OPCOES[_qual][0]))
