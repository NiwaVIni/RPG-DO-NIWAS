class_name TelaDeAbertura
extends CanvasLayer

## O prólogo da Umbraluna, dito por cima de uma tela preta.
##
## Entrou em 06/11/2026. Toca uma vez, antes de o jogo começar, e marca-se como
## visto no save — ver `Campanha.abertura_vista`.
##
## ## Esta tela NÃO é a abertura que o pacote pede
##
## O pacote descreve quatro a seis minutos de ANIMAÇÃO: o mapa sendo desenhado
## a tinta, a segunda linha que atravessa as cidades, o eclipse, a cidade
## submersa, o barco que chega sem tripulação, a água que sobe pelo casco. Nada
## disso existe como arte e nada disso se escreve aqui.
##
## O que esta tela faz é dizer o TEXTO dessa sequência, que é a parte que a
## cliente escreveu e entregou. A tela preta não é estilo: é a ausência da
## animação, assumida em vez de disfarçada. Trocar o preto por uma imagem
## qualquer do jogo seria pior — daria a impressão de que a cena foi dirigida.
##
## ## Por que ela é PULÁVEL, e por que isso é requisito e não gentileza
##
## O pacote exige. E a razão é a segunda vez: uma abertura de cinco minutos que
## volta a tocar a cada partida nova é a primeira coisa que faz alguém
## desinstalar. Esc pula tudo de uma vez; Enter anda caixa a caixa.
##
## ## Por que reaproveita a `CaixaDeDialogo` em vez de desenhar texto
##
## A caixa já sabe datilografar, pausar em `{p}`, quebrar linha, achar o retrato
## de quem fala pelo nome e esperar o botão. Desenhar isso de novo aqui seria um
## segundo jeito de mostrar uma fala, e dois jeitos divergem: um dia a caixa
## ganha uma melhoria e o prólogo continua com a antiga.
##
## A caixa nasce SEM ÂNCORA (`Vector2.INF`), que é o estado em que ela volta a
## ser a faixa do rodapé. Isso importa aqui: no prólogo ninguém está no mapa —
## não há cabeça para o rabicho apontar, e a própria caixa já prevê o caso
## ("quem fala pode estar atrás da câmera, fora do quadro, ou nem existir").

## Avisa que o prólogo acabou — por ter chegado ao fim ou por ter sido pulado.
## Quem ouve é que grava o save; esta tela não sabe o que é um save.
signal terminou

## O cartaz do fim da sequência.
##
## **CORRIGIDO EM 10/11/2026, por teste da cliente.** Dizia só "UMBRALUNA /
## A OUTRA MARGEM", e num jogo chamado *Crônicas de Aurethis* um cartaz com
## outro nome em letra grande lê-se como **o nome do jogo**. Umbraluna é a
## CAMPANHA, não o jogo. O pacote pede o cartaz da campanha e está certo em
## pedi-lo; o que estava errado era ele aparecer sozinho.
const CARTAZ := "CRÔNICAS DE AURETHIS"
const CARTAZ_SUB := "Umbraluna · A Outra Margem"

const DICA_ANDAR := "Enter avança   ·   Esc pula a abertura"
const DICA_FIM := "Enter começa"

var _raiz: Control = null
var _fundo: ColorRect = null
## A pintura de fundo da caixa de agora.
var _quadro: TextureRect = null
## Qual caixa da conversa está na tela, para escolher a pintura.
var _caixa_atual := -1
## A cena aberta, para perguntar a pintura de cada caixa.
var _cena := ""
var _caixa: CaixaDeDialogo = null
var _cartaz: VBoxContainer = null
var _dica: Label = null
## Fecha com o nome do jogo? Só o prólogo.
var _com_cartaz := true
var _no_cartaz := false


func _init() -> void:
	## Camada 95: acima do título (70), do acampamento (50) e das opções (90).
	## Nada pode aparecer por cima do prólogo, e as opções são o único vizinho
	## que chegaria perto — elas abrem na 90 e abririam POR BAIXO do preto.
	layer = 95
	_montar()
	visible = false
	set_process_input(false)


func _montar() -> void:
	_raiz = Control.new()
	_raiz.name = "Raiz"
	_raiz.set_anchors_preset(Control.PRESET_FULL_RECT)
	_raiz.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_raiz)

	## Preto OPACO, e não uma cortina translúcida: o que estiver atrás — o
	## título, o acampamento — não pode aparecer por baixo do prólogo. A cena
	## começa do nada, que é o que a direção pede.
	_fundo = ColorRect.new()
	_fundo.color = Color(0.0, 0.0, 0.0, 1.0)
	_fundo.set_anchors_preset(Control.PRESET_FULL_RECT)
	_fundo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_raiz.add_child(_fundo)

	## A PINTURA, por cima do preto e por baixo de tudo o resto.
	##
	## O preto fica em baixo de propósito: ele é o fundo de quando não há
	## pintura para aquela caixa, e é também o que aparece nas bordas se a
	## proporção da tela não for a da arte.
	_quadro = TextureRect.new()
	_quadro.set_anchors_preset(Control.PRESET_FULL_RECT)
	_quadro.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	## `COVER` e não `KEEP_ASPECT`: a pintura enche a tela e o corte fica nas
	## bordas. Numa cena de abertura, barra preta ao lado da arte é pior que
	## perder um pedaço da margem.
	_quadro.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	_quadro.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_raiz.add_child(_quadro)

	## Um véu escuro entre a pintura e o texto. Sem ele, texto claro sobre
	## pintura clara some — e a fala é o conteúdo da cena.
	var veu := ColorRect.new()
	veu.color = Color(0.0, 0.0, 0.0, 0.45)
	veu.set_anchors_preset(Control.PRESET_FULL_RECT)
	veu.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_raiz.add_child(veu)

	_cartaz = VBoxContainer.new()
	_cartaz.set_anchors_preset(Control.PRESET_FULL_RECT)
	_cartaz.alignment = BoxContainer.ALIGNMENT_CENTER
	_cartaz.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_cartaz.visible = false
	_raiz.add_child(_cartaz)
	var marca := TelaEstilo.rotulo(CARTAZ, 54, TelaEstilo.TITULO)
	marca.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_cartaz.add_child(marca)
	var sub := TelaEstilo.rotulo(CARTAZ_SUB, 22, TelaEstilo.TEXTO_FRACO)
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_cartaz.add_child(sub)

	_caixa = CaixaDeDialogo.new()
	_caixa.name = "CaixaDeDialogo"
	_raiz.add_child(_caixa)
	_caixa.terminou.connect(_ao_fim_da_conversa)

	## A dica fica por CIMA da caixa e no alto, e não no rodapé, porque o rodapé
	## é onde a caixa sem âncora mora. Duas coisas no mesmo lugar é a dica
	## sumindo atrás da fala.
	_dica = TelaEstilo.rotulo_hud(DICA_ANDAR, 13, TelaEstilo.TEXTO_FRACO)
	_dica.set_anchors_preset(Control.PRESET_CENTER_TOP)
	_dica.anchor_left = 0.0
	_dica.anchor_right = 1.0
	_dica.offset_left = 0.0
	_dica.offset_right = 0.0
	_dica.offset_top = 18.0
	_dica.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_raiz.add_child(_dica)


## Abre o prólogo. Conversa vazia NÃO abre a tela: uma tela preta sem fala é
## um jogo que não arranca, e é exatamente o que aconteceria se o id da cena
## fosse trocado.
func abrir(conversa: Array, cena := "", com_cartaz := true) -> bool:
	if conversa.is_empty():
		return false
	_com_cartaz = com_cartaz
	_no_cartaz = false
	_cartaz.visible = false
	_dica.text = DICA_ANDAR
	visible = true
	set_process_input(true)
	_caixa.ancorar(Vector2.INF)
	_caixa.abrir(conversa)
	_cena = cena
	_caixa_atual = -1
	_mostrar_quadro(0)
	set_process(true)
	return true


## Troca a pintura quando a caixa muda.
##
## Pergunta à caixa em que fala ela está, a cada quadro, em vez de contar os
## Enter: `avancar()` ora enche a caixa de uma vez, ora passa à seguinte, e
## quem conta os toques fica desalinhado na primeira vez que o jogador apressa
## o texto. A caixa sabe; eu pergunto.
##
## Lê um campo privado da `CaixaDeDialogo` (`_qual`) e isso é dívida declarada:
## a caixa não publica em que fala está, e eu não quis acrescentar método a um
## arquivo que outra mão está a editar. Se o campo mudar de nome, a guarda
## abaixo faz a abertura continuar a funcionar **sem pintura** em vez de
## quebrar — falha para o lado seguro.
func _process(_delta: float) -> void:
	if not visible or _caixa == null or _no_cartaz:
		return
	if not ("_qual" in _caixa):
		return
	var q: int = _caixa._qual
	if q != _caixa_atual:
		_mostrar_quadro(q)


func _mostrar_quadro(qual: int) -> void:
	_caixa_atual = qual
	var caminho := FalasDaCampanha.imagem_da_cena(_cena, qual)
	if caminho.is_empty() or not ResourceLoader.exists(caminho):
		_quadro.texture = null
		return
	_quadro.texture = load(caminho) as Texture2D


func aberta() -> bool:
	return visible


func fechar() -> void:
	visible = false
	set_process_input(false)
	_caixa.fechar()


## A conversa acabou: entra o cartaz. O prólogo só termina depois dele, com
## mais um toque — o cartaz é a última imagem da sequência no pacote, e fechar
## sozinho tiraria da tela a única coisa que diz o nome da campanha.
func _ao_fim_da_conversa() -> void:
	if _no_cartaz:
		return
	## Cena curta no meio do jogo não repete o nome dele no fim.
	if not _com_cartaz:
		## O Esc já fechou a tela, e a caixa avisa por tabela: não encerrar duas
		## vezes, senão a cena SEGUINTE é que sai.
		if visible:
			_encerrar.call_deferred()
		return
	_no_cartaz = true
	_cartaz.visible = true
	_dica.text = DICA_FIM
	## O cartaz volta ao PRETO: o nome do jogo sobre uma pintura de cidade
	## disputaria a atenção com ela, e este é o único quadro da sequência em
	## que não há nada para ver além do nome.
	_quadro.texture = null


func _encerrar() -> void:
	if not visible:
		return
	fechar()
	terminou.emit()


## `_input` e não `_unhandled_input`, com o evento marcado como tratado: é o
## mesmo que a `TelaDeTitulo` faz, e é o que impede a tecla de chegar ao jogo
## por baixo do prólogo. Sem isso, o Enter que avança uma fala também mexeria
## na tela que estiver montada atrás.
func _input(evento: InputEvent) -> void:
	## A PORTA, primeiro de tudo. `Controles.na_porta` traduz a tecla que o
	## jogador escolheu para a tecla de fábrica, e sem esta linha o prólogo
	## ignora o remapeamento: quem trocou o Enter não consegue avançar, e o
	## Esc pode não pular. Não é convenção — é a tela a desobedecer à
	## configuração do jogador.
	##
	## Esta linha entrou porque a `OpcoesTests` reprovou: "toda tela que le
	## tecla chama Controles.na_porta (sem porta: TelaDeAbertura.gd)". É a
	## SEGUNDA vermelha que esta mesma tela deu em dois dias, e a outra foi a
	## rota em falta na `Navegacao`. Tela nova tem duas obrigações que nenhum
	## compilador cobra, e as duas estão escritas em suítes que eu não corri.
	evento = Controles.na_porta(evento)
	if not visible:
		return
	if not (evento is InputEventKey) or not evento.pressed or evento.echo:
		return
	var tecla := (evento as InputEventKey).keycode
	get_viewport().set_input_as_handled()
	if tecla == KEY_ESCAPE:
		_encerrar()
		return
	if tecla != KEY_ENTER and tecla != KEY_KP_ENTER and tecla != KEY_SPACE:
		return
	if _no_cartaz:
		_encerrar()
		return
	_caixa.avancar()
