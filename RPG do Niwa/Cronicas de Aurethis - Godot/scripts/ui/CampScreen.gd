class_name CampScreen
extends CanvasLayer

## O acampamento: onde as builds se montam, FORA da batalha.
##
## Esta tela existe para separar duas decisões que estavam grudadas e não
## deviam estar:
##
##   * **montar a build** — gastar BP, escolher trilha, trocar de build,
##     redefinir um slot e começar outro do zero. É trabalho de preparo, feito
##     com calma, entre uma batalha e outra;
##   * **escolher com o que entrar** — só dizer se o personagem entra no slot 1
##     ou no slot 2, olhando o inimigo da vez.
##
## Antes as duas moravam na tela de preparação, e o resultado é que começar uma
## batalha virava uma sessão de compras: a cada início o jogador era lembrado
## de que tinha pontos parados e ia gastá-los ali, apressado. O ciclo que o
## sistema quer é outro — montar dois planos completos aqui, com sossego, e
## depois só apontar qual dos dois usar.
##
## O caminho é: acampamento → (rede, quantas vezes quiser) → preparação →
## batalha. A preparação não abre mais a rede.

## O jogador quer montar/ajustar a rede deste personagem.
signal abrir_rede(nome: String)
## O jogador quer trocar a ARMA deste personagem.
signal abrir_armas(nome: String)
## Acabou o preparo; vai para a tela de preparação de batalha.
signal iniciar_batalha()
## O jogador quer ver o mapa-múndi e escolher para onde ir.
##
## Entra ao lado de `iniciar_batalha`, e não no lugar dela, de propósito: o
## ciclo novo é acampamento → mapa → preparação, mas quem liga os dois é o
## `TacticsScene`, que é arquivo compartilhado. Enquanto a ligação não for
## aplicada, trocar um sinal pelo outro deixaria o acampamento com um botão que
## não leva a lugar nenhum — e botão morto é pior que caminho antigo.
signal abrir_mundo()

var _loadout: PartyLoadout = null
var _nomes: Array[String] = []
var _i := 0
var _escala := 1.0

var _raiz: Control = null
var _titulo: Label = null
var _sub: Label = null
var _rolagem: ScrollContainer = null
var _lista: VBoxContainer = null
var _rodape: HBoxContainer = null
var _dica: Label = null
var _coluna: VBoxContainer = null
## Uma linha por pessoa, na mesma ordem, para a rolagem saber a quem seguir.
var _linhas: Array[PanelContainer] = []


func _ready() -> void:
	## Abaixo da rede (60) e da preparação (55): quando uma delas abre por
	## cima, o acampamento fica atrás e reaparece inteiro quando ela fecha.
	layer = 50
	_montar()
	## Sem isto o layout só era refeito quando o conteúdo mudava: arrastar a
	## borda da janela deixava a tela no arranjo do tamanho anterior.
	get_viewport().size_changed.connect(_ajustar)
	visible = false
	set_process(false)


## --- Montagem ----------------------------------------------------------------

## Mesma espinha da tela de preparação, montada pelo mesmo `TelaEstilo`:
## cortina, margem, cabeçalho, miolo que cresce, dica, rodapé. Nada aqui recebe
## `position` nem `size` — a repartição é `size_flags`, como manda o manual para
## filho de container.
func _montar() -> void:
	_raiz = Control.new()
	_raiz.set_anchors_preset(Control.PRESET_FULL_RECT)
	_raiz.mouse_filter = Control.MOUSE_FILTER_PASS
	add_child(_raiz)

	var cortina := ColorRect.new()
	cortina.set_anchors_preset(Control.PRESET_FULL_RECT)
	cortina.color = TelaEstilo.FUNDO_FORTE
	cortina.mouse_filter = Control.MOUSE_FILTER_STOP
	_raiz.add_child(cortina)

	_coluna = TelaEstilo.moldura_de_tela(_raiz, _escala)

	var cab := VBoxContainer.new()
	cab.name = "Cabecalho"
	cab.add_theme_constant_override("separation", 2)
	_coluna.add_child(cab)
	_titulo = TelaEstilo.rotulo_linha("Acampamento", 24, TelaEstilo.TEXTO)
	cab.add_child(_titulo)
	_sub = TelaEstilo.rotulo_linha("", 12, TelaEstilo.TEXTO_FRACO)
	cab.add_child(_sub)

	_rolagem = ScrollContainer.new()
	_rolagem.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_rolagem.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_rolagem.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_coluna.add_child(_rolagem)
	_lista = VBoxContainer.new()
	_lista.add_theme_constant_override("separation", 6)
	_lista.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_rolagem.add_child(_lista)

	_dica = TelaEstilo.rotulo_linha("", 12, TelaEstilo.TEXTO_FRACO)
	_dica.name = "Dica"
	_coluna.add_child(_dica)

	_rodape = HBoxContainer.new()
	_rodape.name = "Rodape"
	_rodape.add_theme_constant_override("separation", 8)
	_rodape.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_coluna.add_child(_rodape)


## --- Abrir e fechar ----------------------------------------------------------

func abrir(l: PartyLoadout) -> void:
	_loadout = l
	_nomes.clear()
	## O ELENCO inteiro, e não só quem entra em campo.
	##
	## Esta linha dizia `l.ordem`, que tem cinco nomes. O resultado é que os
	## outros onze personagens — com identidade, arma, traço, assinatura e
	## duas redes montadas — não apareciam em NENHUMA tela fora da batalha:
	## não dá para evoluir quem não dá para selecionar. A separação entre
	## elenco e campo foi feita em `PartyLoadout`, mas as telas continuaram
	## lendo a lista antiga — e por isso o bug sobreviveu à correção dele.
	for n in l.elenco:
		_nomes.append(String(n))
	if _nomes.is_empty():
		push_warning("Loadout sem ninguém; pulando o acampamento.")
		iniciar_batalha.emit()
		return
	_i = clampi(_i, 0, _nomes.size() - 1)
	visible = true
	set_process(true)
	_atualizar()

	_raiz.modulate = Color(1, 1, 1, 0)
	var tw := create_tween()
	tw.tween_property(_raiz, "modulate:a", 1.0, 0.25).set_trans(Tween.TRANS_SINE)


func fechar() -> void:
	visible = false
	set_process(false)


func aberto() -> bool:
	return visible


## Rechamado quando a rede fecha por cima desta tela: os números mudaram.
func revalidar() -> void:
	if visible:
		_atualizar()


## --- Layout ------------------------------------------------------------------

func _ajustar() -> void:
	if _raiz == null:
		return
	var tela := _raiz.size
	if tela.x <= 4.0:
		tela = get_viewport().get_visible_rect().size
	_escala = TelaEstilo.escala_de(tela)

	TelaEstilo.remedir_moldura(_coluna, _escala)
	_titulo.add_theme_font_size_override("font_size", int(24.0 * _escala))
	_sub.add_theme_font_size_override("font_size", int(12.0 * _escala))
	_dica.add_theme_font_size_override("font_size", int(12.0 * _escala))
	_dica.visible = not TelaEstilo.estreito(tela)


## --- Conteúdo ----------------------------------------------------------------

func _nome() -> String:
	return _nomes[_i] if _i >= 0 and _i < _nomes.size() else ""


func _atualizar() -> void:
	if _loadout == null or _nome() == "":
		return
	_sub.text = "Nível %d · %d no elenco, %d em campo · aqui os pontos são gastos" % [
		_loadout.nivel, _loadout.elenco.size(), _loadout.ordem.size()]
	_dica.text = "↑↓ escolher · R montar a build · A trocar arma · C campo/banco · M mapa · B começar"
	## Os dois rótulos do cabeçalho e a dica são elididos; o texto inteiro fica
	## no tooltip, senão cortar vira esconder.
	_sub.tooltip_text = _sub.text
	_dica.tooltip_text = _dica.text
	_montar_lista()
	_montar_rodape()
	_ajustar()


func _montar_lista() -> void:
	for c in _lista.get_children():
		_lista.remove_child(c)
		c.queue_free()
	_linhas.clear()
	for i: int in range(_nomes.size()):
		var linha := _linha(i)
		_lista.add_child(linha)
		_linhas.append(linha)
	_seguir_selecao()


## Mantém a linha escolhida dentro da janela de rolagem.
##
## Com cinco pessoas a lista inteira cabia na tela e isto não fazia falta. Com
## dezesseis, a partir da nona linha a seta para baixo movia uma seleção que o
## jogador não conseguia ver — a lista continuava parada no topo.
func _seguir_selecao() -> void:
	if _rolagem == null or _i < 0 or _i >= _linhas.size():
		return
	## Um quadro de atraso: a linha só tem posição depois de o container medir.
	await get_tree().process_frame
	if _rolagem != null and _i >= 0 and _i < _linhas.size() 			and is_instance_valid(_linhas[_i]):
		_rolagem.ensure_control_visible(_linhas[_i])


## Uma linha por personagem, mostrando os DOIS slots lado a lado.
##
## Ver os dois planos ao mesmo tempo é o ponto da tela. O sistema promete que o
## mesmo personagem pode ser mago de dano num slot e lâmina no outro; se a tela
## mostrasse um de cada vez, essa promessa ficaria invisível e o jogador não
## teria motivo para montar o segundo.
func _linha(i: int) -> PanelContainer:
	var nome := _nomes[i]
	var ativo := i == _i
	var progresso := _loadout.slot_de(nome, _loadout.slot_ativo(nome))
	var u := UnitFactory.do_personagem(nome, progresso.build, _loadout.nivel,
		progresso, _loadout.arma_de(nome))

	var linha := PanelContainer.new()
	linha.add_theme_stylebox_override("panel", TelaEstilo.caixa(
		TelaEstilo.SELECAO if ativo else Color(0, 0, 0, 0.25),
		TelaEstilo.BORDA if ativo else TelaEstilo.BORDA_FRACA, 1, 8))
	linha.mouse_filter = Control.MOUSE_FILTER_STOP
	linha.gui_input.connect(func(e: InputEvent):
		if e is InputEventMouseButton and (e as InputEventMouseButton).pressed \
				and (e as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
			_i = i
			_atualizar())

	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 10)
	linha.add_child(h)
	h.add_child(TelaEstilo.retrato(u, 44.0 * _escala))

	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 0)
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.add_child(v)
	## Elidido: ver a nota em `TelaEstilo.elidir`. Um nome comprido numa linha de
	## lista não é cortado por um Label comum — ele estica a coluna, e a rolagem
	## desta tela tem o eixo horizontal desligado, então a esticada sobe intacta
	## até a borda da janela.
	var em_campo := _loadout.em_campo(nome)
	## Quem está no banco tem de dizer que está, na PRÓPRIA linha. Sem esta
	## marca a lista de dezesseis vira uma lista sem hierarquia, e a
	## pergunta "quem vai lutar hoje" fica sem resposta na tela.
	v.add_child(TelaEstilo.rotulo_linha(
		"%s%s" % [nome, "" if em_campo else "   · no banco"],
		int(15.0 * _escala),
		TelaEstilo.TEXTO if ativo else TelaEstilo.TEXTO_FRACO))
	## A arma na linha, e não só dentro do baú: ela é metade da identidade
	## de combate da pessoa, e o jogador precisa dela para decidir sem ter
	## de abrir uma tela por personagem.
	v.add_child(TelaEstilo.rotulo_linha(
		"Arma: %s%s" % [_loadout.arma_visivel(nome), _resumo_da_arma(nome)],
		int(12.0 * _escala), TelaEstilo.TEXTO_FRACO))

	for k in range(PartyLoadout.SLOTS):
		var sp := _loadout.slot_de(nome, k)
		var livre := sp.pontos()
		var marca := "  ← entra em campo" if k == _loadout.slot_ativo(nome) \
			and em_campo else ""
		var sobra := "  ·  %d BP por gastar" % livre if livre > 0 else ""
		v.add_child(TelaEstilo.rotulo_linha(
			"Slot %d — %s%s%s" % [k + 1, sp.resumo(), sobra, marca],
			int(12.0 * _escala),
			TelaEstilo.PONTO if livre > 0 else TelaEstilo.TEXTO_FRACO))

	return linha


func _montar_rodape() -> void:
	for c in _rodape.get_children():
		c.queue_free()
	_rodape.add_child(_botao("Montar a build", _abrir))
	_rodape.add_child(_botao("Trocar arma", _abrir_armas))
	## O botão muda de texto conforme o lado em que a pessoa está: um
	## único "Trocar" obrigaria o jogador a olhar a linha para saber o que
	## vai acontecer, e a linha está do outro lado da tela.
	_rodape.add_child(_botao(
		"Tirar de campo" if _loadout != null and _loadout.em_campo(_nome())
		else "Pôr em campo", _alternar_campo))
	_rodape.add_child(_botao("Mapa do mundo", func(): abrir_mundo.emit()))
	_rodape.add_child(_botao("Começar a batalha", func(): iniciar_batalha.emit()))


func _botao(texto: String, acao: Callable) -> Button:
	return TelaEstilo.botao(texto, int(13.0 * _escala), acao)


## O resumo da arma equipada, ou o traço da arma de identidade. Nunca vazio:
## linha em branco no lugar de uma ficha faz o jogador achar que o jogo
## esqueceu de carregar alguma coisa.
func _resumo_da_arma(nome: String) -> String:
	var id := _loadout.arma_de(nome)
	if id == "":
		## Sem sufixo: a linha já diz "Lança de Brenna", e acrescentar "a que
		## ela sempre carregou" seria a mesma frase duas vezes.
		return ""
	return "  ·  " + Armory.resumo(id)


func _abrir_armas() -> void:
	if _nome() != "":
		abrir_armas.emit(_nome())


## Põe no tabuleiro quem está no banco, ou manda para o banco quem está no
## tabuleiro.
##
## Com o campo cheio, pôr alguém exige tirar alguém — e quem sai é o ÚLTIMO
## da ordem, e não um qualquer: a ordem decide de que ponto do mapa cada um
## entra, então mexer no meio dela reposicionaria gente que o jogador não
## pediu para mexer.
##
## Tirar o ÚLTIMO que sobra é recusado: party vazia é batalha perdida na
## abertura, e o acampamento não é lugar de perder o jogo.
func _alternar_campo() -> void:
	var nome := _nome()
	if nome == "" or _loadout == null:
		return
	if _loadout.em_campo(nome):
		if _loadout.ordem.size() <= 1:
			_dica.text = "Alguém tem de entrar em campo."
			return
		_loadout.ordem.erase(nome)
	elif _loadout.ordem.size() < PartyLoadout.EM_CAMPO:
		_loadout.ordem.append(nome)
	else:
		var sai := String(_loadout.ordem[_loadout.ordem.size() - 1])
		_loadout.substituir(sai, nome)
	_atualizar()


func _abrir() -> void:
	if _nome() != "":
		abrir_rede.emit(_nome())


func _mover(passo: int) -> void:
	if _nomes.size() <= 1:
		return
	_i = wrapi(_i + passo, 0, _nomes.size())
	_atualizar()


## --- Entrada -----------------------------------------------------------------

## Consome o evento, como as outras telas cheias: sem isso as setas mexeriam no
## cursor do mapa por baixo ao mesmo tempo em que andam nesta lista.
func _input(evento: InputEvent) -> void:
	if not visible:
		return
	if not (evento is InputEventKey):
		return
	var e := evento as InputEventKey
	if not e.pressed or e.echo:
		return
	get_viewport().set_input_as_handled()

	match e.keycode:
		KEY_UP, KEY_W: _mover(-1)
		KEY_DOWN, KEY_S: _mover(1)
		KEY_R, KEY_ENTER, KEY_KP_ENTER, KEY_SPACE: _abrir()
		KEY_A: _abrir_armas()
		KEY_C: _alternar_campo()
		## O mapa tem tecla como os outros quatro. O botao entrou sem ela, e uma
		## tela em que quatro acoes tem atalho e a quinta nao ensina errado: o
		## jogador aprende que a barra de baixo lista tudo, e ela deixaria de
		## listar.
		KEY_M: abrir_mundo.emit()
		KEY_B: iniciar_batalha.emit()
