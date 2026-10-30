extends CanvasLayer
## Animação de vitória no fim da batalha (cliente, 22/09/2026, pelo DESIGNER MAPS).
##
## O TacticsScene carrega este arquivo por CAMINHO, e não por class_name, para
## não pedir --import. Contrato combinado com o DIRETOR:
##
##   var no = load(caminho).call("tocar", cena, aliados_vivos, exp, espolio)
##   await no.terminou
##
## FICA NA TELA ATÉ O JOGADOR FECHAR (cliente, 24/09/2026). Antes durava 2,5 s e
## saía sozinha; agora espera Enter ou clique, e a dica está escrita na própria
## faixa. O motivo é do cliente e vale registrar: ganhar uma batalha é o momento
## em que ele quer PARAR e olhar, e um cronômetro decide isso por ele — ainda
## mais com EXP e espólio para ler. A trava de 0,3 s continua, e continua pelo
## mesmo motivo de sempre: o Enter que fechou a batalha não pode fechar esta
## tela no mesmo quadro.
##
## Não existe tela igual na DERROTA: perder cai no `_ao_fim` do TacticsScene,
## que só escreve no HUD e volta. Se um dia houver, é aqui que ela mora.
##
## Enquanto espera, os heróis vivos fazem a comemoração que já existe no
## UnitSprite3D — a mesma pose de vitória desenhada para cada um, e nada de pose
## nova aqui.
##
## Ritmo: o letreiro ESTOURA e assenta (a mesma gramática do `avisar` do HUD),
## a EXP e o espólio entram em cascata logo depois, e tudo segura parado. Quem
## ganhou a batalha precisa de tempo para ler, e não de mais movimento.

signal terminou

## Enter que fechou a batalha não pode fechar a vitória no mesmo quadro.
const TRAVA_DO_PULO := 0.3
## Quando a dica de fechar aparece. Depois da cascata de EXP e espólio: pedir
## para fechar antes de o jogador ter o que ler é apressá-lo de novo, só que
## com texto em vez de relógio.
const ATRASO_DA_DICA := 0.9
const SAIDA := 0.25

const OURO := Color(1.0, 0.86, 0.38)
const CLARO := Color(0.96, 0.94, 0.86)
const CONTORNO := Color(0.06, 0.05, 0.08)
const FAIXA := Color(0.03, 0.035, 0.06, 0.72)

var _tempo := 0.0
var _saindo := false
var _acabou := false
var _raiz: Control
var _letreiro: Label
var _linhas: Array[Label] = []
var _dica: Label


## Monta, liga e devolve o nó. `cena` é o TacticsScene: dele saem os sprites
## (`_sprites`, TacticalUnit -> UnitSprite3D). Aceita qualquer Node, e sem
## sprites a animação ainda roda, só sem a comemoração.
static func tocar(cena: Node, aliados_vivos: Array, ganho := 0, espolio := []) -> Node:
	var no: CanvasLayer = load("res://scripts/tactics3d/AnimacaoVitoria.gd").new()
	no.layer = 60
	no.process_mode = Node.PROCESS_MODE_ALWAYS
	no._montar(ganho, espolio)
	cena.add_child(no)
	no._comemorar(cena, aliados_vivos)
	no._entrar()
	return no


static func _texto_do_espolio(item: Variant) -> String:
	if item is Dictionary:
		var nome := String(item.get("nome", item.get("name", "")))
		var qtd := int(item.get("qtd", item.get("quantidade", 1)))
		return nome if qtd <= 1 else "%s ×%d" % [nome, qtd]
	if item is Object and item.get("nome") != null:
		return String(item.get("nome"))
	return String(item)


func _montar(ganho: int, espolio: Array) -> void:
	_raiz = Control.new()
	_raiz.set_anchors_preset(Control.PRESET_FULL_RECT)
	_raiz.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_raiz.modulate.a = 0.0
	add_child(_raiz)

	var caixa := VBoxContainer.new()
	caixa.alignment = BoxContainer.ALIGNMENT_CENTER
	caixa.add_theme_constant_override("separation", 6)
	caixa.mouse_filter = Control.MOUSE_FILTER_IGNORE

	## A faixa escura atrás do texto: o campo de batalha continua à vista, mas
	## o letreiro não briga com o chão claro nem com o céu. Fica no terço de
	## CIMA: no fim da batalha a câmera enquadra os sobreviventes no centro, e a
	## faixa no meio da tela tampava justamente quem estava comemorando.
	var faixa := PanelContainer.new()
	var estilo := StyleBoxFlat.new()
	estilo.bg_color = FAIXA
	estilo.content_margin_top = 18
	estilo.content_margin_bottom = 20
	faixa.add_theme_stylebox_override("panel", estilo)
	faixa.set_anchors_preset(Control.PRESET_HCENTER_WIDE)
	faixa.anchor_top = 0.19
	faixa.anchor_bottom = 0.19
	faixa.grow_vertical = Control.GROW_DIRECTION_BOTH
	faixa.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_raiz.add_child(faixa)
	faixa.add_child(caixa)

	_letreiro = _rotulo("VITÓRIA", 64, OURO, 10)
	caixa.add_child(_letreiro)
	if ganho > 0:
		_linhas.append(_rotulo("+%d EXP" % ganho, 26, CLARO, 6))
	for item in espolio:
		var texto := _texto_do_espolio(item)
		if texto != "":
			_linhas.append(_rotulo(texto, 22, CLARO, 5))
	for l in _linhas:
		l.modulate.a = 0.0
		caixa.add_child(l)

	## A dica fica DENTRO da faixa, e não num canto da tela: quem está lendo o
	## espólio está olhando para cá, e uma dica fora do olhar não é dica.
	_dica = _rotulo("Enter para continuar", 20, Color(0.82, 0.84, 0.90), 5)
	_dica.modulate.a = 0.0
	caixa.add_child(_dica)


func _rotulo(texto: String, tamanho: int, cor: Color, contorno: int) -> Label:
	var l := Label.new()
	l.text = texto
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.add_theme_font_size_override("font_size", tamanho)
	l.add_theme_color_override("font_color", cor)
	l.add_theme_color_override("font_outline_color", CONTORNO)
	l.add_theme_constant_override("outline_size", contorno)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l


func _comemorar(cena: Node, aliados_vivos: Array) -> void:
	var sprites: Variant = cena.get("_sprites")
	if not (sprites is Dictionary):
		return
	## Os efeitos da comemoração nascem no MESMO nó dos efeitos de combate, e
	## não neste CanvasLayer: são objetos 3D no campo, e um filho de camada de
	## interface não tem onde existir no mundo.
	var efeitos: Variant = cena.get("fx")
	var pai: Node3D = efeitos if efeitos is Node3D else null
	for u in aliados_vivos:
		var sp: Variant = sprites.get(u, null)
		if sp is Object and is_instance_valid(sp) and sp.has_method("comemorar"):
			sp.comemorar(pai)


func _entrar() -> void:
	## O pivô só existe depois do primeiro layout; sem esperar, a escala estoura
	## a partir do canto esquerdo e o letreiro "voa" em vez de pulsar.
	await get_tree().process_frame
	if _acabou:
		return
	_letreiro.pivot_offset = _letreiro.size * 0.5
	_letreiro.scale = Vector2(0.7, 0.7)

	var tw := create_tween()
	tw.tween_property(_raiz, "modulate:a", 1.0, 0.12)
	tw.parallel().tween_property(_letreiro, "scale", Vector2(1.15, 1.15), 0.16).set_trans(Tween.TRANS_QUINT).set_ease(Tween.EASE_OUT)
	tw.tween_property(_letreiro, "scale", Vector2.ONE, 0.18).set_trans(Tween.TRANS_BACK)
	for l in _linhas:
		tw.tween_property(l, "modulate:a", 1.0, 0.14)
		tw.tween_interval(0.06)
	tw.tween_interval(ATRASO_DA_DICA)
	tw.tween_property(_dica, "modulate:a", 1.0, 0.2)
	## E fica respirando. Texto parado numa tela parada lê como jogo travado; é
	## a pulsação que diz que ele está ESPERANDO alguma coisa.
	var pulso := create_tween().set_loops()
	pulso.tween_property(_dica, "modulate:a", 0.45, 0.8).set_delay(ATRASO_DA_DICA + 0.2) \
			.set_trans(Tween.TRANS_SINE)
	pulso.tween_property(_dica, "modulate:a", 1.0, 0.8).set_trans(Tween.TRANS_SINE)


## O relógio só serve à trava do Enter. Nada aqui fecha a tela: quem fecha é o
## jogador, em `_unhandled_input`.
func _process(delta: float) -> void:
	_tempo += delta


func _unhandled_input(ev: InputEvent) -> void:
	if _tempo < TRAVA_DO_PULO:
		return
	var fecha := ev.is_action_pressed("ui_accept")
	if ev is InputEventMouseButton and ev.pressed:
		fecha = true
	if fecha:
		get_viewport().set_input_as_handled()
		_sair()


## Enter e clique passam pelo mesmo lugar, e o sinal sai uma vez só.
func _sair() -> void:
	if _saindo:
		return
	_saindo = true
	var tw := create_tween()
	tw.tween_property(_raiz, "modulate:a", 0.0, SAIDA)
	await tw.finished
	_acabou = true
	terminou.emit()
	queue_free()
