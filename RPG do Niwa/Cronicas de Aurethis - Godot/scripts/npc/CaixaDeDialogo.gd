class_name CaixaDeDialogo
extends Control

## A caixa de fala: a moldura, o nome de quem fala, a máquina de escrever e o
## indicador de que ainda tem texto.
##
## É a metade que desenha. A metade que pensa é `Dialogo`, e a separação não é
## simetria de arquitetura: a contagem de letras e as pausas são justamente a
## parte em que um erro passa despercebido a olho, e teste não abre janela.
## Aqui dentro fica só o que precisa de quadro, de botão e de pixel.
##
## ## As convenções que este desenho respeita, e por quê
##
## São as do gênero em PS1, fixadas em `docs/EQUIPE.md`, e cada uma existe por
## um defeito concreto:
##
## - **Moldura visível e fundo opaco.** A caixa passa por cima de cenário 3D.
##   Texto claro sobre pedra clara some, e caixa translúcida demais vira o
##   mesmo problema com um passo a mais.
## - **Nome de quem fala em toda caixa.** Numa roda de três moradores, sem o
##   nome o jogador perde o fio na segunda troca. É cobrado por teste.
## - **Indicador de "tem mais".** Sem ele, o fim de uma caixa e o fim da
##   conversa são a mesma imagem parada, e o jogador aperta no escuro.
## - **Pulo por botão.** A máquina de escrever é ritmo, não pedágio. Quem lê
##   rápido aperta uma vez e vê o texto inteiro; apertar de novo avança. Nunca
##   prender o leitor rápido é a regra que decide o resto do arquivo.
##
## A moldura reusa `ChanfroStyleBox`, que é a cara do projeto. Inventar um
## segundo visual aqui daria ao jogo duas interfaces que não se conhecem.

## O jogador terminou a conversa — pela última caixa ou por desistência.
signal terminou

## Segundos por letra. Perto de 45 letras por segundo: rápido o bastante para
## não irritar, lento o bastante para o olho acompanhar a linha se formando.
## É o mesmo número que `CenariosTests` usa para medir se uma caixa arrasta.
const VELOCIDADE := 0.022

const MARGEM := 28

var _conversa: Array[Dictionary] = []
var _qual := 0

## Os pedaços da caixa de agora, já compilados por `Dialogo.pedacos`.
var _pedacos: Array[Dictionary] = []
var _pedaco := 0
## Quantas letras do pedaço de agora já apareceram. Guardado como float porque
## o avanço é por tempo, e truncar todo quadro perderia o resto.
var _letras := 0.0
var _espera := 0.0
## Já mostrou tudo desta caixa e está esperando o botão.
var _cheia := false

var _nome: Label
var _texto: RichTextLabel
var _mais: Label
var _piscar := 0.0


func _ready() -> void:
	## Ancoras E deslocamentos, e nao so as ancoras.
	##
	## `set_anchors_preset` sozinho manteve a caixa em 0x0: ela nasce dentro do
	## `_init` da `VilaHUD`, quando ainda nao ha area de pai nenhuma, e o preset
	## so escreveu ancoras por cima de deslocamentos que continuaram zerados. O
	## resultado foi uma caixa de fala funcionando perfeitamente — datilografando,
	## com nome e indicador — espremida num canto de 0x0 no alto da tela. Nada
	## acusa: o no esta visivel, o texto esta certo, o estado esta certo.
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	## A caixa não come o rato do mundo por baixo: quem decide o que fazer com
	## a tecla é ela, mas o clique continua chegando na cena.
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_montar()
	visible = false


func _montar() -> void:
	var raiz := VBoxContainer.new()
	raiz.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	raiz.mouse_filter = Control.MOUSE_FILTER_IGNORE
	raiz.alignment = BoxContainer.ALIGNMENT_END
	add_child(raiz)

	var faixa := MarginContainer.new()
	faixa.add_theme_constant_override("margin_left", MARGEM)
	faixa.add_theme_constant_override("margin_right", MARGEM)
	faixa.add_theme_constant_override("margin_bottom", MARGEM)
	faixa.mouse_filter = Control.MOUSE_FILTER_IGNORE
	raiz.add_child(faixa)

	var coluna := VBoxContainer.new()
	coluna.add_theme_constant_override("separation", 0)
	coluna.mouse_filter = Control.MOUSE_FILTER_IGNORE
	faixa.add_child(coluna)

	## A tarjeta do nome fica ACIMA e à esquerda da caixa, e não dentro dela.
	## Dentro, o nome disputa a primeira linha com o texto e o olho tem de
	## descobrir toda vez onde um acaba e o outro começa.
	var linha_nome := HBoxContainer.new()
	linha_nome.mouse_filter = Control.MOUSE_FILTER_IGNORE
	coluna.add_child(linha_nome)

	var tarjeta := PanelContainer.new()
	tarjeta.add_theme_stylebox_override("panel", _moldura(true))
	tarjeta.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	tarjeta.mouse_filter = Control.MOUSE_FILTER_IGNORE
	linha_nome.add_child(tarjeta)

	_nome = TelaEstilo.rotulo(" ", 17, TelaEstilo.TITULO, false)
	tarjeta.add_child(_nome)

	var painel := PanelContainer.new()
	painel.add_theme_stylebox_override("panel", _moldura(false))
	painel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	coluna.add_child(painel)

	var dentro := HBoxContainer.new()
	dentro.add_theme_constant_override("separation", 12)
	dentro.mouse_filter = Control.MOUSE_FILTER_IGNORE
	painel.add_child(dentro)

	## `RichTextLabel` e não `Label`: a quebra de linha de um texto que cresce
	## letra a letra precisa ser a MESMA quebra do texto inteiro, senão a
	## última palavra pula de linha sozinha enquanto é digitada e a caixa
	## treme. `visible_characters` resolve isso do jeito certo — o texto todo
	## já está lá, medido e quebrado, e só o quanto se vê muda.
	_texto = RichTextLabel.new()
	_texto.bbcode_enabled = false
	_texto.scroll_active = false
	_texto.custom_minimum_size.y = 92.0
	_texto.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_texto.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_texto.add_theme_font_size_override("normal_font_size", 18)
	_texto.add_theme_color_override("default_color", TelaEstilo.TEXTO)
	dentro.add_child(_texto)

	## O indicador vive na coluna da direita, alinhado embaixo: é onde o olho
	## para depois de varrer a última linha.
	var canto := VBoxContainer.new()
	canto.alignment = BoxContainer.ALIGNMENT_END
	canto.mouse_filter = Control.MOUSE_FILTER_IGNORE
	dentro.add_child(canto)

	_mais = TelaEstilo.rotulo("▼", 16, TelaEstilo.PONTO, false)
	_mais.visible = false
	canto.add_child(_mais)


## A moldura. A tarjeta do nome corta um canto só, e a caixa grande corta os
## dois opostos: lidas juntas as duas formam uma peça, em vez de dois
## retângulos empilhados por acaso.
func _moldura(tarjeta: bool) -> ChanfroStyleBox:
	var s := ChanfroStyleBox.new()
	s.cor_fundo = TelaEstilo.FUNDO_FORTE
	s.cor_borda = TelaEstilo.BORDA
	s.espessura = 2.0
	s.chanfro = 10.0 if tarjeta else 14.0
	s.cortar_sup_dir = true
	s.cortar_inf_esq = not tarjeta
	s.cortar_sup_esq = false
	s.cortar_inf_dir = false
	s.set_content_margin_all(10.0 if tarjeta else 16.0)
	return s


## Começa uma conversa. `conversa` é o que `Falas.conversa` devolve: caixas com
## `quem` e `texto`.
func abrir(conversa: Array) -> void:
	_conversa.clear()
	for caixa: Dictionary in conversa:
		_conversa.append(caixa)
	visible = not _conversa.is_empty()
	if not visible:
		## Conversa vazia não abre caixa nenhuma. Uma caixa em branco esperando
		## botão é o pior fim possível: parece travamento. O teste
		## `_teste_toda_fala_tem_dono` existe para isto nunca chegar aqui, e
		## este ramo é o cinto de quem escrever a próxima vila.
		terminou.emit()
		return
	_qual = 0
	_montar_caixa()


func aberta() -> bool:
	return visible


## O gesto do jogador, uma tecla só. Enche a caixa se ela ainda está enchendo;
## avança se já está cheia.
func avancar() -> void:
	if not visible:
		return
	if not _cheia:
		_encher()
		return
	_qual += 1
	if _qual >= _conversa.size():
		fechar()
		return
	_montar_caixa()


## Desistir no meio. Sai sem esperar as caixas restantes — quem já leu, ou já
## decidiu que não quer ler, não deve ser obrigado a apertar até o fim.
func fechar() -> void:
	visible = false
	_conversa.clear()
	terminou.emit()


func _montar_caixa() -> void:
	var caixa: Dictionary = _conversa[_qual]
	_nome.text = String(caixa.get("quem", ""))
	var bruto := String(caixa.get("texto", ""))
	_pedacos = Dialogo.pedacos(bruto)
	_pedaco = 0
	_letras = 0.0
	_espera = 0.0
	_cheia = false
	_mais.visible = false
	## O texto INTEIRO entra já, e o que muda é quanto dele se vê. Ver o
	## comentário do `RichTextLabel` acima: é o que impede a caixa de tremer.
	_texto.text = Dialogo.limpo(bruto)
	_texto.visible_characters = 0


## Mostra tudo de uma vez. Pular a animação pula as pausas junto — uma pausa
## que sobrevivesse ao pulo seria exatamente o pedágio que a convenção existe
## para evitar.
func _encher() -> void:
	_texto.visible_characters = -1
	_pedaco = _pedacos.size()
	_letras = 0.0
	_espera = 0.0
	_cheia = true
	_mais.visible = true
	_piscar = 0.0


func _process(delta: float) -> void:
	if not visible:
		return
	if _cheia:
		## O indicador pisca. Parado, ele lê como enfeite da moldura; piscando,
		## lê como "estou esperando você".
		_piscar += delta
		_mais.modulate.a = 0.35 + 0.65 * absf(sin(_piscar * 3.4))
		return
	_datilografar(delta)


func _datilografar(delta: float) -> void:
	if _espera > 0.0:
		_espera = maxf(0.0, _espera - delta)
		return
	if _pedaco >= _pedacos.size():
		_encher()
		return
	_letras += delta / VELOCIDADE
	## Quantas letras deste pedaço já cabem, mais as que os pedaços anteriores
	## já puseram na tela. A soma é o índice no texto LIMPO — o mesmo que
	## `Dialogo.limpo` devolve, e por isso os dois nunca discordam.
	var atual := String(_pedacos[_pedaco]["texto"])
	var antes := 0
	for i in range(_pedaco):
		antes += String(_pedacos[i]["texto"]).length()
	var quantas: int = mini(int(_letras), atual.length())
	_texto.visible_characters = antes + quantas
	if quantas < atual.length():
		return
	## Pedaço terminado: cobra a pausa dele e passa ao próximo.
	_espera = float(_pedacos[_pedaco]["pausa"])
	_letras = 0.0
	_pedaco += 1
	if _pedaco >= _pedacos.size() and _espera <= 0.0:
		_encher()
