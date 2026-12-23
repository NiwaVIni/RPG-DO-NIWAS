class_name TelaDeTitulo
extends CanvasLayer

## A PRIMEIRA TELA do jogo.
##
## Até 03/10/2026 o jogo não tinha uma: `Navegacao.ROTAS` declarava o
## `TacticsHUD` como raiz, e abrir o executável punha o jogador direto no
## acampamento, com a interface de combate montada por baixo. Quem abria pela
## primeira vez não via o nome do jogo, não sabia se havia partida salva, e não
## tinha como sair a não ser fechando a janela.
##
## Em 06/10/2026 o cliente entregou a arte, e ela passou a mandar na aparência:
## o santuário ao luar, com o nome do jogo já desenhado dentro da imagem.
##
## ## O que ela decide, e por que são só três coisas
##
## Continuar, começar de novo, abrir as opções, e sair. Créditos continuam fora:
## inventar botão que não leva a lugar nenhum é o defeito que a `Navegacao`
## existe para pegar — tela órfã ao contrário, botão órfão.
##
## **A maquete do cliente mostrava "OPÇÕES", e por três semanas ele não entrou.**
## Não por discordância: não existia tela de opções para ele abrir. Em
## 29/10/2026 ela passou a existir (`TelaDeOpcoes`: resolução, volume e teclas)
## e o botão entrou, com a rota declarada na `Navegacao`. "Sair" desceu uma
## linha e continua sendo a saída deliberada — ver a nota do Esc lá embaixo.
##
## **"Continuar" só aparece quando há save.** Um botão apagado que o jogador não
## pode apertar diz a ele que existe partida salva quando não existe; um botão
## ausente não mente. Pela mesma razão ele é a opção JÁ ESCOLHIDA quando existe:
## quem tem partida em andamento quase sempre quer ela, e fazer o jogador descer
## uma linha toda vez cobra um gesto por uma escolha que já estava feita.
##
## A maquete põe "NOVO JOGO" em primeiro e com o losango ao lado. Isso vale para
## quem nunca jogou, que é o estado em que uma maquete é desenhada — e é o que
## acontece: sem save, "Novo jogo" é a primeira linha e já vem escolhida. Com
## save, "Continuar" entra na frente.
##
## ## O título não é desenhado aqui
##
## O nome do jogo e o subtítulo estão PINTADOS na arte, com um letreiro que
## nenhuma fonte do projeto imita. Desenhar os rótulos por cima dobraria o texto.
##
## Mas eles continuam existindo como **reserva**: se a arte não carregar, os
## rótulos aparecem e a tela ainda diz o nome do jogo. Tela de título que abre
## preta e muda é pior do que feia — parece travamento, e é a primeira coisa que
## o jogador vê.
##
## ## O cuidado do rótulo que quebra linha
##
## Todo rótulo daqui usa `rotulo_linha`, que NÃO quebra. Em 02/10/2026 o baú
## derrubou o motor porque um rótulo que quebrava linha ficou numa coluna
## estreita e as cem letras viraram oitenta e uma linhas, estourando a fila de
## mensagens. Numa tela de uma coluna só isso é menos provável, e "menos
## provável" não é motivo para repetir o ingrediente.

## O jogador escolheu entrar. `continuar` diz se é para carregar o save ou
## começar do zero.
signal comecar(continuar: bool)

## O jogador quer mexer em resolução, volume ou teclas. Quem abre a tela é o
## `TacticsScene`, como em toda outra porta deste jogo: a tela de título não
## conhece as outras telas.
signal abrir_opcoes

## O jogador quer ver os créditos. Mesmo arranjo do `abrir_opcoes`: a tela
## de título não conhece a tela de créditos, e quem abre é o `TacticsScene`.
## O fim da demo chama a MESMA tela por outro caminho — por isso ela expõe
## `abrir()` e `fechou` em vez de ser montada aqui dentro.
signal abrir_creditos

const TITULO := "Crônicas de Aurethis"
const SUBTITULO := "O Santuário do Luar"

const ARTE := "res://art/telas/titulo.png"

## Onde o menu mora, em frações do quadro. São as mesmas medidas do menu que
## vinha pintado na arte: o menu de verdade ocupa o lugar que a maquete reservou
## para ele, em cima da sombra que o `ImportaArteDoTitulo` abriu.
const MENU_ESQUERDA := 0.075
const MENU_TOPO := 0.675
const MENU_DIREITA := 0.460
const MENU_RODAPE := 0.915

## Lado do losango de seleção, antes da escala.
const LADO_DO_LOSANGO := 11.0

## Cor do texto escolhido e do não escolhido. O dourado é o mesmo da arte.
const COR_ESCOLHIDA := Color(0.97, 0.90, 0.63)
const COR_PARADA := Color(0.72, 0.75, 0.82)

var _raiz: Control = null
var _arte: TextureRect = null
## Só existem quando a arte NÃO carregou. Ver a nota sobre a reserva.
var _marca: Label = null
var _sub: Label = null
## O bloco onde as opções moram, ancorado no canto de baixo à esquerda.
var _menu: VBoxContainer = null
var _linhas: Array[HBoxContainer] = []
var _rotulos: Array[Label] = []
var _bercos: Array[Control] = []
var _losangos: Array[ColorRect] = []
var _opcoes: Array[String] = []
var _i := 0
var _escala := 1.0


func _ready() -> void:
	## Acima de todas as outras: enquanto o título está na tela, nada atrás dele
	## deve aparecer nem receber tecla. O acampamento é 50, o baú 55, a rede e a
	## vitória 60.
	layer = 70
	_montar()
	get_viewport().size_changed.connect(_ajustar)
	visible = false
	set_process_input(false)


func _montar() -> void:
	_raiz = Control.new()
	_raiz.set_anchors_preset(Control.PRESET_FULL_RECT)
	_raiz.mouse_filter = Control.MOUSE_FILTER_PASS
	add_child(_raiz)

	## O pano preto fica mesmo com a arte por cima: se a janela tiver proporção
	## que a arte não cubra, o que sobra é escuro e não o que estava desenhado
	## atrás da `CanvasLayer`.
	var cortina := ColorRect.new()
	cortina.set_anchors_preset(Control.PRESET_FULL_RECT)
	cortina.color = TelaEstilo.FUNDO_FORTE
	cortina.mouse_filter = Control.MOUSE_FILTER_STOP
	_raiz.add_child(cortina)

	var textura: Texture2D = load(ARTE) as Texture2D if ResourceLoader.exists(ARTE) else null
	if textura != null:
		_arte = TextureRect.new()
		_arte.texture = textura
		_arte.set_anchors_preset(Control.PRESET_FULL_RECT)
		_arte.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		## COVERED e não SCALE: esticar a pintura para caber na proporção da
		## janela entorta o luar e o letreiro. Cobrir corta a beirada, que é o
		## preço mais barato dos dois.
		_arte.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		_arte.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_raiz.add_child(_arte)
	else:
		_montar_letreiro_de_reserva()

	_menu = VBoxContainer.new()
	_menu.add_theme_constant_override("separation", 10)
	_menu.alignment = BoxContainer.ALIGNMENT_CENTER
	_menu.anchor_left = MENU_ESQUERDA
	_menu.anchor_top = MENU_TOPO
	_menu.anchor_right = MENU_DIREITA
	_menu.anchor_bottom = MENU_RODAPE
	_menu.offset_left = 0.0
	_menu.offset_top = 0.0
	_menu.offset_right = 0.0
	_menu.offset_bottom = 0.0
	_raiz.add_child(_menu)


## O nome do jogo escrito com fonte, para quando a pintura não estiver lá.
func _montar_letreiro_de_reserva() -> void:
	var coluna := VBoxContainer.new()
	coluna.anchor_left = 0.06
	coluna.anchor_top = 0.14
	coluna.anchor_right = 0.70
	coluna.anchor_bottom = 0.40
	coluna.add_theme_constant_override("separation", 8)
	_raiz.add_child(coluna)
	_marca = TelaEstilo.rotulo_linha(TITULO, 44, COR_ESCOLHIDA)
	coluna.add_child(_marca)
	_sub = TelaEstilo.rotulo_linha(SUBTITULO, 16, COR_PARADA)
	coluna.add_child(_sub)


## Abre o título. `tem_save` manda ou não a opção de continuar — quem pergunta é
## quem sabe onde o save mora, e não esta tela.
func abrir(tem_save: bool) -> void:
	_opcoes.clear()
	if tem_save:
		_opcoes.append("continuar")
	_opcoes.append("novo")
	_opcoes.append("opcoes")
	## Entre "Opções" e "Sair", por pedido da cliente em 23/12/2026. A ordem
	## importa: "Sair" é a última linha em todo menu deste jogo, e entrada
	## nova depois dela faria o jogador passar por cima de sair para chegar
	## ao que quer.
	_opcoes.append("creditos")
	_opcoes.append("sair")
	_i = 0
	_montar_opcoes()
	_ajustar()
	visible = true
	set_process_input(true)
	## Entra com um clarão curto. É a primeira coisa que o jogador vê; aparecer
	## instantaneamente lê como engasgo de carregamento.
	_raiz.modulate = Color(1, 1, 1, 0)
	var tw := create_tween()
	tw.tween_property(_raiz, "modulate:a", 1.0, 0.35).set_trans(Tween.TRANS_SINE)


func fechar() -> void:
	visible = false
	set_process_input(false)


func aberto() -> bool:
	return visible


## Em caixa alta, como na arte.
func _nome_da_opcao(id: String) -> String:
	match id:
		"continuar": return "CONTINUAR"
		"novo": return "NOVO JOGO"
		"opcoes": return "OPÇÕES"
		"creditos": return "CRÉDITOS"
		"sair": return "SAIR"
	return id.to_upper()


func _montar_opcoes() -> void:
	for c in _linhas:
		_menu.remove_child(c)
		c.queue_free()
	_linhas.clear()
	_rotulos.clear()
	_losangos.clear()
	_bercos.clear()
	for k in _opcoes.size():
		var linha := HBoxContainer.new()
		linha.add_theme_constant_override("separation", int(14.0 * _escala))
		linha.mouse_filter = Control.MOUSE_FILTER_STOP

		## O losango da escolha é um quadrado virado, e não uma letra: "◆" só
		## aparece se a fonte carregada tiver o desenho dela, e fonte sem o
		## desenho mostra um retângulo vazio no lugar — a marca da escolha é a
		## última coisa que pode virar tofu.
		##
		## Ele vai DENTRO de um `Control` solto, e não direto na linha. Posto
		## direto, saiu quadrado na captura: contêiner reposiciona o filho a cada
		## medida e a virada se perde no caminho. O `Control` do meio é filho do
		## contêiner, e quem vira é o quadrado lá dentro, onde ninguém mexe.
		var berco := Control.new()
		berco.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		berco.mouse_filter = Control.MOUSE_FILTER_IGNORE
		linha.add_child(berco)
		_bercos.append(berco)

		var losango := ColorRect.new()
		losango.color = COR_ESCOLHIDA
		losango.set_anchors_preset(Control.PRESET_FULL_RECT)
		losango.rotation = PI * 0.25
		losango.mouse_filter = Control.MOUSE_FILTER_IGNORE
		berco.add_child(losango)
		_losangos.append(losango)

		var r := TelaEstilo.rotulo_linha(
			_nome_da_opcao(_opcoes[k]), int(22.0 * _escala), COR_PARADA)
		r.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		## Sombra atrás da letra: o menu fica sobre pintura, e pintura tem pedra
		## clara e vaga-lume. Sem a sombra, a letra some justamente onde o fundo
		## clareia.
		r.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.85))
		r.add_theme_constant_override("shadow_offset_x", 2)
		r.add_theme_constant_override("shadow_offset_y", 2)
		r.add_theme_constant_override("shadow_outline_size", 3)
		linha.add_child(r)
		_rotulos.append(r)

		## Clicar escolhe a linha; clicar na que já está escolhida confirma. É a
		## mesma gramática do baú, e vale a pena ser a mesma: duas telas que
		## respondem diferente ao mesmo gesto ensinam o jogador a desconfiar.
		var meu := k
		linha.gui_input.connect(func(e: InputEvent) -> void:
			if e is InputEventMouseButton and (e as InputEventMouseButton).pressed \
					and (e as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
				if _i == meu:
					_confirmar()
				else:
					_i = meu
					_pintar())
		_menu.add_child(linha)
		_linhas.append(linha)
	_medir_opcoes()
	_pintar()


func _pintar() -> void:
	for k in _rotulos.size():
		var sel := k == _i
		_rotulos[k].add_theme_color_override("font_color",
			COR_ESCOLHIDA if sel else COR_PARADA)
		## O losango só existe na linha escolhida. Um losango apagado em todas as
		## linhas seria enfeite; um losango só é resposta.
		_losangos[k].visible = sel


func _medir_opcoes() -> void:
	var lado := LADO_DO_LOSANGO * _escala
	## O berço é um pouco maior que o quadrado: virado, ele ocupa a diagonal, e
	## um berço do tamanho do lado cortaria as duas pontas.
	for b in _bercos:
		b.custom_minimum_size = Vector2(lado, lado) * sqrt(2.0)
	for q in _losangos:
		q.custom_minimum_size = Vector2(lado, lado)
		## O quadrado vira em volta do próprio meio; sem isto ele gira pelo canto
		## de cima à esquerda e sai de baixo da linha.
		q.pivot_offset = Vector2(lado, lado) * 0.5
		q.offset_left = (q.get_parent_area_size().x - lado) * 0.5
		q.offset_top = (q.get_parent_area_size().y - lado) * 0.5
		q.offset_right = q.offset_left + lado
		q.offset_bottom = q.offset_top + lado
		q.anchor_left = 0.0
		q.anchor_top = 0.0
		q.anchor_right = 0.0
		q.anchor_bottom = 0.0
	for k in _linhas.size():
		_linhas[k].add_theme_constant_override("separation", int(14.0 * _escala))
	for r in _rotulos:
		r.add_theme_font_size_override("font_size", int(22.0 * _escala))


func _ajustar() -> void:
	_escala = TelaEstilo.escala_de(Vector2(get_viewport().get_visible_rect().size))
	if _marca != null:
		_marca.add_theme_font_size_override("font_size", int(44.0 * _escala))
	if _sub != null:
		_sub.add_theme_font_size_override("font_size", int(16.0 * _escala))
	_medir_opcoes()


func _mover(passo: int) -> void:
	if _opcoes.size() <= 1:
		return
	_i = wrapi(_i + passo, 0, _opcoes.size())
	_pintar()


func _confirmar() -> void:
	match _opcoes[_i]:
		"continuar":
			fechar()
			comecar.emit(true)
		"novo":
			fechar()
			comecar.emit(false)
		"opcoes":
			## NÃO fecha o título: as opções abrem por cima, na camada 90, e ao
			## voltar o jogador está onde estava, com a mesma linha escolhida.
			abrir_opcoes.emit()
		"creditos":
			## Também NÃO fecha o título, pela mesma razão das opções: os
			## créditos abrem por cima e ao voltar a linha escolhida continua a
			## mesma.
			abrir_creditos.emit()
		"sair":
			get_tree().quit()


func _input(evento: InputEvent) -> void:
	## A PORTA. O evento chega traduzido (a tecla que o jogador escolheu vira a
	## tecla de fábrica) e o pedido de pausa é notado aqui. Ver `Controles`: é
	## esta linha que faz o remapeamento e o controle valerem nesta tela, sem
	## mexer em nenhum dos `match` abaixo.
	evento = Controles.na_porta(evento)
	if not visible or not (evento is InputEventKey):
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
		KEY_ENTER, KEY_KP_ENTER, KEY_SPACE:
			_confirmar()
		## Esc no título NÃO sai do jogo. Sair é uma das opções e pede escolha
		## deliberada: fechar o jogo por engano com a tecla de "voltar" é perda
		## de progresso por um gesto que significa o contrário em toda outra tela.
		KEY_ESCAPE:
			_i = _opcoes.find("sair")
			_pintar()
