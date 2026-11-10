class_name MenuDePausa
extends CanvasLayer

## O MENU DE PAUSA: continuar, opções, voltar ao título, sair.
##
## Medido em 29/10/2026, antes de existir: `get_tree().quit()` aparecia em UM
## lugar no jogo todo — a opção "Sair" do título — e `get_tree().paused` em
## nenhum. Quem começasse uma batalha e quisesse parar não tinha saída: Esc
## cancela a seleção, e a única `fugir()` do projeto vivia no `BattleManager`, da
## batalha antiga e morta — removida inteira em 03/11/2026 por decisão da
## cliente. Fechar o jogo era Alt+F4, com o que não foi gravado indo junto.
##
## ## Por que pausar de verdade
##
## `get_tree().paused = true` para o mundo. Esta camada e a tela de opções
## continuam andando porque pedem `PROCESS_MODE_ALWAYS` — sem isso, o menu de
## pausa abriria e não responderia a tecla nenhuma, que é a pior forma de travar
## um jogo: parecendo de propósito.
##
## ## "Voltar ao título" recarrega a cena em vez de desmontar a batalha
##
## Desmontar na mão uma batalha no meio de uma animação significa liberar nós
## que uma corrotina ainda vai acordar e procurar. A cena inteira é remontada
## (`reload_current_scene`), e o `TacticsScene._ready` volta a abrir o título
## porque é o que ele faz quando não há bandeira de conferência. As opções e as
## teclas sobrevivem: elas moram em autoload, que a recarga não destrói.
##
## ## Grava ANTES de sair, nos dois caminhos
##
## O item 3.5 da lista do beta: o jogo gravava na vitória, na troca de arma, na
## compra e na rede — nunca ao sair. Meia hora andando no mapa-múndi e fechar o
## jogo perdia o caminho andado. Agora as duas saídas daqui gravam primeiro, e
## quem grava é o `TacticsScene`, que é quem tem o save na mão.

signal continuar
signal abrir_opcoes
signal voltar_ao_titulo
signal sair

## O jogador pediu para gravar AGORA. Quem grava é a `TacticsScene`, que é
## quem tem o loadout; este menu só pergunta e mostra a resposta.
##
## Entrou em 10/11/2026 pelo item 3.5 da lista do beta: "o jogo salva em quatro
## momentos, e nenhum é 'quando você quer'". Gravava na vitória, na troca de
## arma, na compra e na tela de progressão — nunca por pedido.
signal salvar_agora

const TITULO := "PAUSA"

const COR_ESCOLHIDA := Color(0.97, 0.90, 0.63)
const COR_PARADA := Color(0.72, 0.75, 0.82)

var _raiz: Control = null
var _miolo: VBoxContainer = null
var _coluna: VBoxContainer = null
## A resposta ao "SALVAR": gravou, ou por que não.
var _aviso: Label = null
var _rodape: Label = null
var _rotulos: Array[Label] = []
var _opcoes: Array[String] = []
var _i := 0
var _escala := 1.0


func _ready() -> void:
	## Entre o título (70) e a tela de opções (90).
	layer = 80
	## Anda com o jogo parado — ver a nota lá em cima.
	process_mode = Node.PROCESS_MODE_ALWAYS
	_montar()
	get_viewport().size_changed.connect(_ajustar)
	visible = false
	set_process_input(false)


func _montar() -> void:
	_raiz = Control.new()
	_raiz.set_anchors_preset(Control.PRESET_FULL_RECT)
	_raiz.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_raiz)

	var cortina := ColorRect.new()
	cortina.set_anchors_preset(Control.PRESET_FULL_RECT)
	## A pausa DEIXA VER o jogo por baixo, de propósito: ela é uma interrupção e
	## não um lugar, e quem pausou quer saber onde parou. Mas a 0.72 a captura
	## mostrou o acampamento legível demais, com a linha dele disputando a
	## leitura com o menu. 0.88 deixa a forma do que está atrás e tira o texto.
	cortina.color = Color(0.02, 0.025, 0.04, 0.88)
	cortina.mouse_filter = Control.MOUSE_FILTER_STOP
	_raiz.add_child(cortina)

	_miolo = TelaEstilo.moldura_de_tela(_raiz, _escala)

	var cabeca := TelaEstilo.rotulo_linha(TITULO, 26, TelaEstilo.TITULO)
	cabeca.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_miolo.add_child(cabeca)
	_miolo.add_child(TelaEstilo.separador())

	## AS QUATRO OPÇÕES FICAM NUMA COLUNA DE LARGURA INTEIRA, entre dois
	## espaçadores que crescem. Parece rodeio e é o conserto de um defeito que
	## duas capturas seguidas mostraram, em 29/10/2026, e que a suíte não via:
	## o menu abria com o título, o rodapé e NENHUMA das quatro linhas.
	##
	## A primeira versão ancorava a coluna à mão no meio; a segunda usou um
	## `CenterContainer`. As duas somem pela MESMA razão, e ela está escrita no
	## `TelaEstilo`: `rotulo_linha` é um rótulo ELIDIDO, e `clip_text` zera a
	## largura mínima do Label. Quem pede ao filho a largura mínima dele — e é
	## isso que um centralizador faz — recebe ZERO e desenha um rótulo de um
	## pixel. O título e o rodapé escapavam por serem filhos diretos da coluna
	## de largura inteira, que é exatamente o que estas três linhas montam.
	##
	## Centraliza-se pelo ALINHAMENTO do texto, não pelo tamanho da caixa.
	var acima := Control.new()
	acima.size_flags_vertical = Control.SIZE_EXPAND_FILL
	acima.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_miolo.add_child(acima)

	_coluna = VBoxContainer.new()
	_coluna.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_coluna.add_theme_constant_override("separation", 10)
	_miolo.add_child(_coluna)

	## A confirmação da gravação. Fica logo abaixo das opções e não no rodapé:
	## o rodapé diz o que as teclas fazem e está lá sempre, então uma resposta
	## a uma acção do jogador misturada com ele passa despercebida.
	_aviso = TelaEstilo.rotulo_linha("", 15, TelaEstilo.BOM)
	_aviso.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_miolo.add_child(_aviso)

	var abaixo := Control.new()
	abaixo.size_flags_vertical = Control.SIZE_EXPAND_FILL
	abaixo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_miolo.add_child(abaixo)

	_miolo.add_child(TelaEstilo.separador())
	_rodape = TelaEstilo.rotulo_linha(
		"Setas andam · Enter escolhe · Esc volta ao jogo", 14, TelaEstilo.TEXTO_FRACO)
	_rodape.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_miolo.add_child(_rodape)


## Diz ao jogador o que aconteceu com o pedido de gravar. Texto vazio apaga.
##
## Público porque quem GRAVA é a `TacticsScene` — este menu não sabe se havia
## partida, se o disco recusou, nem se a corrida é de conferência. Mostrar
## "gravado" sem saber disso seria o menu a responder por outro.
func dizer(texto: String, bom := true) -> void:
	if _aviso == null:
		return
	_aviso.text = texto
	_aviso.add_theme_color_override("font_color",
		TelaEstilo.BOM if bom else TelaEstilo.RUIM)


func _nome(id: String) -> String:
	match id:
		"continuar": return "CONTINUAR"
		"salvar": return "SALVAR"
		"opcoes": return "OPÇÕES"
		"titulo": return "VOLTAR AO TÍTULO"
		"sair": return "SAIR DO JOGO"
	return id.to_upper()


## `parar` desligado abre o menu SEM pausar a árvore, e existe para a captura.
##
## Com a árvore parada, o que está ATRÁS nunca termina de se arrumar: a captura
## de `--demo-tela pausa` saiu com o acampamento pela metade, porque ele foi
## aberto no mesmo quadro e o arranjo dele é adiado para o quadro seguinte, que
## a pausa não deixou acontecer. Jogando, isso não existe — o que está atrás já
## estava pronto muito antes de alguém apertar a pausa.
func abrir(parar := true) -> void:
	_opcoes = ["continuar", "salvar", "opcoes", "titulo", "sair"]
	if _aviso != null:
		## O aviso da gravação ANTERIOR não sobrevive a reabrir a pausa: ler
		## "Partida gravada." numa pausa em que não se gravou nada é pior que
		## não ler nada.
		_aviso.text = ""
	_i = 0
	_montar_opcoes()
	_ajustar()
	visible = true
	set_process_input(true)
	if parar:
		get_tree().paused = true


func fechar() -> void:
	visible = false
	set_process_input(false)
	get_tree().paused = false


func aberto() -> bool:
	return visible


## Fecha sem despausar: quem vai abrir outra tela por cima (as opções) precisa
## do mundo ainda parado, e quem vai recarregar a cena despausa por conta
## própria — cena nova nascida pausada é jogo travado na primeira tela.
func esconder() -> void:
	visible = false
	set_process_input(false)


func reabrir() -> void:
	visible = true
	set_process_input(true)
	_pintar()


func _montar_opcoes() -> void:
	for f in _coluna.get_children():
		_coluna.remove_child(f)
		f.queue_free()
	_rotulos.clear()
	for id: String in _opcoes:
		var r := TelaEstilo.rotulo_linha(_nome(id), int(22.0 * _escala), COR_PARADA)
		r.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		r.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		r.mouse_filter = Control.MOUSE_FILTER_STOP
		var meu := _rotulos.size()
		r.gui_input.connect(func(e: InputEvent) -> void:
			if e is InputEventMouseButton and (e as InputEventMouseButton).pressed \
					and (e as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
				if _i == meu:
					_confirmar()
				else:
					_i = meu
					_pintar())
		_coluna.add_child(r)
		_rotulos.append(r)
	_pintar()


func _pintar() -> void:
	for k in _rotulos.size():
		_rotulos[k].add_theme_color_override("font_color",
			COR_ESCOLHIDA if k == _i else COR_PARADA)


func _ajustar() -> void:
	_escala = TelaEstilo.escala_de(Vector2(get_viewport().get_visible_rect().size))
	TelaEstilo.remedir_moldura(_miolo, _escala)
	for r in _rotulos:
		r.add_theme_font_size_override("font_size", int(22.0 * _escala))
	if _rodape != null:
		_rodape.add_theme_font_size_override("font_size", int(14.0 * _escala))



func _mover(passo: int) -> void:
	_i = wrapi(_i + passo, 0, _opcoes.size())
	_pintar()


func _confirmar() -> void:
	match _opcoes[_i]:
		"continuar":
			fechar()
			continuar.emit()
		"salvar":
			## NÃO fecha o menu: o jogador fica a ver a confirmação. Fechar e
			## gravar ao mesmo tempo deixaria a dúvida de sempre — gravou?
			salvar_agora.emit()
		"opcoes":
			esconder()
			abrir_opcoes.emit()
		"titulo":
			voltar_ao_titulo.emit()
		"sair":
			sair.emit()


func _input(evento: InputEvent) -> void:
	if not visible:
		return
	var e := Controles.traduzir(evento)
	if not (e is InputEventKey):
		return
	var k := e as InputEventKey
	if not k.pressed or k.echo:
		return
	get_viewport().set_input_as_handled()
	match k.keycode:
		KEY_UP: _mover(-1)
		KEY_DOWN: _mover(1)
		KEY_ENTER, KEY_KP_ENTER, KEY_SPACE: _confirmar()
		KEY_ESCAPE, KEY_BACKSPACE:
			## Esc aqui VOLTA AO JOGO. A pausa é a única tela em que "voltar" não
			## é subir um nível: ela não é um lugar, é uma interrupção.
			fechar()
			continuar.emit()
