class_name ProgressionScreen
extends CanvasLayer

## A tela de construção de personagem: a rede de progressão, a troca de build e
## a escolha de trilha, tudo dentro do jogo.
##
## Substitui a edição à mão de `user://loadout.json`. Nada aqui é só enfeite: o
## que se muda nesta tela é salvo no mesmo arquivo e a batalha remonta o grupo
## quando ela fecha, então atributo, alcance, movimento e lista de habilidades
## mudam de verdade no combate seguinte.
##
## Divisão: o `NodeCanvas` desenha a rede e diz onde o jogador clicou; esta
## classe manda nos painéis, na navegação e nas confirmações. Regra de compra e
## custo ficam em `ProgressionGraph` — nenhuma delas é decidida aqui.

signal fechado()
## Emitido quando algo que afeta o combate mudou e o grupo precisa ser remontado.
signal grupo_mudou()

const FUNDO := Color(0.055, 0.065, 0.095, 0.95)
const FUNDO_FORTE := Color(0.043, 0.050, 0.078, 1.0)
const BORDA := Color(0.72, 0.76, 0.86, 0.85)
const BORDA_FRACA := Color(0.40, 0.44, 0.55, 0.75)
const TEXTO := Color(0.94, 0.95, 0.98)
const TEXTO_FRACO := Color(0.62, 0.66, 0.76)
const SELECAO := Color(0.24, 0.38, 0.78, 0.95)
const BOM := Color(0.52, 0.88, 0.60)
const RUIM := Color(0.94, 0.44, 0.40)
const PONTO := Color(0.98, 0.86, 0.42)

## Largura do painel de detalhe em tela larga.
const LARGURA_PAINEL := 336.0
## Abaixo desta largura o painel vai para baixo da rede.
const LIMITE_ESTREITO := 900.0

var _loadout: PartyLoadout = null
var _nomes: Array[String] = []
var _i := 0
## Qual slot está sendo EDITADO. Começa no que está em campo, mas o jogador
## pode editar o outro sem que ele entre em combate — é o ponto de ter dois:
## montar a alternativa com calma e só então trocar.
var _slot := 0
var _sel := NodeCatalog.NUCLEO
## "rede", "builds", "trilhas", "slots" ou "confirma".
var _modo := "rede"
var _confirma := {}
var _opcao := 0
var _escala := 1.0
var _estreito := false
var _mudou := false
## Modo consulta. A rede aberta DE DENTRO da batalha mostra tudo e não deixa
## mudar nada: BP, build, trilha e slot são decisões da preparação. Deixar
## comprar nó no meio do turno transformava a rede num menu de combate e
## obrigava a reequipar personagem por personagem toda vez que a vez virava.
var _so_leitura := false

var _raiz: Control = null
var _canvas: NodeCanvas = null
var _fita: HBoxContainer = null
var _fita_rolagem: ScrollContainer = null
var _pontos_rot: Label = null
var _painel: PanelContainer = null
var _conteudo: VBoxContainer = null
var _veu: ColorRect = null
var _modal: PanelContainer = null
var _modal_corpo: VBoxContainer = null
var _dica: Label = null
var _retrato: TextureRect = null


func _ready() -> void:
	layer = 60
	_montar()
	visible = false
	set_process(false)


## --- Montagem ----------------------------------------------------------------

func _caixa(fundo: Color, borda: Color, largura := 1) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = fundo
	s.border_color = borda
	s.set_border_width_all(largura)
	s.set_content_margin_all(10)
	return s


## `quebrar` decide se o texto pode virar de linha. Ligado é o certo para o
## painel, onde a descrição é longa; DESLIGADO é obrigatório nos chips da fita,
## porque lá o container aperta o Label até a largura mínima e o texto desce
## uma letra por linha — a fita inteira virava uma coluna de garrafas.
func _rotulo(texto: String, tamanho: int, cor: Color, quebrar := true) -> Label:
	var l := Label.new()
	l.text = texto
	l.add_theme_font_size_override("font_size", tamanho)
	l.add_theme_color_override("font_color", cor)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART if quebrar else TextServer.AUTOWRAP_OFF
	## Nada de `clip_text` aqui: ele zera a largura MÍNIMA do Label, e dentro de
	## um HBoxContainer isso vira largura zero de verdade — os chips da fita
	## saíam como retângulos vazios. Desligar a quebra já basta.
	return l


func _montar() -> void:
	_raiz = Control.new()
	_raiz.set_anchors_preset(Control.PRESET_FULL_RECT)
	_raiz.mouse_filter = Control.MOUSE_FILTER_PASS
	add_child(_raiz)

	## Cortina opaca cobrindo a tela inteira. O céu do NodeCanvas só pinta a
	## região dele; sem esta camada, o HUD da batalha aparecia por baixo da fita
	## e do painel, e a tela lia como um pop-up em cima do jogo em vez de uma
	## tela própria.
	var cortina := ColorRect.new()
	cortina.set_anchors_preset(Control.PRESET_FULL_RECT)
	cortina.color = FUNDO_FORTE
	cortina.mouse_filter = Control.MOUSE_FILTER_STOP
	_raiz.add_child(cortina)

	_canvas = NodeCanvas.new()
	_canvas.no_apontado.connect(_ao_apontar_no)
	_canvas.no_clicado.connect(_ao_clicar_no)
	_raiz.add_child(_canvas)

	_montar_fita()
	_montar_painel()
	_montar_dica()
	_montar_modal()

	get_viewport().size_changed.connect(_ajustar)


## Fita de personagens no topo, mais o contador de pontos. Fica sobre a rede de
## propósito: é a informação que o jogador consulta o tempo todo.
func _montar_fita() -> void:
	var barra := PanelContainer.new()
	barra.name = "Fita"
	barra.add_theme_stylebox_override("panel", _caixa(FUNDO, BORDA_FRACA))
	barra.mouse_filter = Control.MOUSE_FILTER_PASS
	_raiz.add_child(barra)

	var linha := HBoxContainer.new()
	linha.add_theme_constant_override("separation", 10)
	barra.add_child(linha)

	## Os dezesseis chips somados passam da largura da tela, e o manual é claro:
	## filho de container não tem posição própria, então não adianta empurrar o
	## contador para fora do HBox e posicioná-lo à mão — era o que estava aqui, e
	## quebrava a cada redimensionamento.
	##
	## A saída de container é o ScrollContainer: a largura MÍNIMA dele é
	## pequena, então o HBox lhe dá só a sobra e o contador nunca é espremido
	## para fora da tela. De quebra o chip que não coube deixa de sumir — ele
	## rola, e `ensure_control_visible` traz o selecionado de volta sozinho.
	_fita_rolagem = ScrollContainer.new()
	_fita_rolagem.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_fita_rolagem.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	## A barra de rolagem visível numa fita de quarenta pixels de altura come
	## a segunda linha do chip. Escondê-la não desliga a rolagem: roda do mouse
	## e arraste continuam funcionando.
	_fita_rolagem.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
	linha.add_child(_fita_rolagem)

	_fita = HBoxContainer.new()
	_fita.add_theme_constant_override("separation", 6)
	_fita_rolagem.add_child(_fita)

	_pontos_rot = _rotulo("", 17, PONTO, false)
	_pontos_rot.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_pontos_rot.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_pontos_rot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_pontos_rot.name = "Contador"
	## SHRINK_END mantém o contador colado na direita com a largura do texto
	## dele, sem depender da soma dos chips. É o que o `position` à mão tentava
	## imitar.
	_pontos_rot.size_flags_horizontal = Control.SIZE_SHRINK_END
	_pontos_rot.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	linha.add_child(_pontos_rot)


func _montar_painel() -> void:
	_painel = PanelContainer.new()
	_painel.name = "Detalhe"
	_painel.add_theme_stylebox_override("panel", _caixa(FUNDO_FORTE, BORDA))
	_raiz.add_child(_painel)

	var rolagem := ScrollContainer.new()
	rolagem.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_painel.add_child(rolagem)

	_conteudo = VBoxContainer.new()
	_conteudo.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_conteudo.add_theme_constant_override("separation", 7)
	rolagem.add_child(_conteudo)


func _montar_dica() -> void:
	_dica = _rotulo("", 12, TEXTO_FRACO)
	_dica.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_raiz.add_child(_dica)


func _montar_modal() -> void:
	## O modal fica dentro de um CenterContainer de tela cheia em vez de ser
	## posicionado à mão. Calcular posição a partir de
	## `get_combined_minimum_size()` não funciona: o valor só é recalculado no
	## quadro seguinte ao de montar os filhos, e no quadro em que a caixa abre
	## ela saía preta e vazia, do tamanho errado.
	_veu = ColorRect.new()
	_veu.set_anchors_preset(Control.PRESET_FULL_RECT)
	_veu.color = Color(0.02, 0.02, 0.04, 0.62)
	_veu.visible = false
	_veu.mouse_filter = Control.MOUSE_FILTER_STOP
	_raiz.add_child(_veu)

	var centro := CenterContainer.new()
	centro.name = "CentroModal"
	centro.set_anchors_preset(Control.PRESET_FULL_RECT)
	centro.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_raiz.add_child(centro)

	_modal = PanelContainer.new()
	_modal.name = "Modal"
	_modal.add_theme_stylebox_override("panel", _caixa(FUNDO_FORTE, BORDA, 2))
	_modal.visible = false
	centro.add_child(_modal)

	_modal_corpo = VBoxContainer.new()
	_modal_corpo.add_theme_constant_override("separation", 8)
	_modal.add_child(_modal_corpo)


## --- Abrir e fechar ----------------------------------------------------------

func abrir(l: PartyLoadout, nome_inicial := "", so_leitura := false) -> void:
	_loadout = l
	_so_leitura = so_leitura
	_nomes.clear()
	## O elenco inteiro, pelo mesmo motivo do acampamento: rede aberta só
	## para cinco pessoas deixa onze árvores montadas e inalcançáveis.
	for n in l.elenco:
		_nomes.append(String(n))
	if _nomes.is_empty():
		push_warning("Loadout sem ninguém; a tela de progressão não tem o que mostrar.")
		return

	_i = maxi(0, _nomes.find(nome_inicial))
	_slot = _loadout.slot_ativo(_nome())
	_modo = "rede"
	_mudou = false
	_sel = _progresso().adquiridos.back() if not _progresso().adquiridos.is_empty() else NodeCatalog.NUCLEO
	visible = true
	set_process(true)
	_canvas.abrir_animacao()
	_ajustar()
	_atualizar()

	## Entrada suave: a tela inteira desbota para dentro enquanto a rede cresce.
	_raiz.modulate = Color(1, 1, 1, 0)
	var tw := create_tween()
	tw.tween_property(_raiz, "modulate:a", 1.0, 0.28).set_trans(Tween.TRANS_SINE)


func fechar() -> void:
	if not visible:
		return
	var tw := create_tween()
	tw.tween_property(_raiz, "modulate:a", 0.0, 0.20)
	tw.tween_callback(func():
		visible = false
		set_process(false)
		if _mudou:
			grupo_mudou.emit()
		fechado.emit())


func aberto() -> bool:
	return visible


## --- Layout ------------------------------------------------------------------

func _ajustar() -> void:
	if _raiz == null:
		return
	var tela := _raiz.size
	if tela.x <= 4.0:
		tela = get_viewport().get_visible_rect().size
	_escala = clampf(minf(tela.x / 1280.0, tela.y / 720.0), 0.62, 1.5)
	_estreito = tela.x < LIMITE_ESTREITO

	## Altura calculada das duas linhas de texto do chip mais a margem da caixa.
	## Perguntar ao container (`get_combined_minimum_size`) não serve aqui: o
	## valor só é recalculado no quadro seguinte, e no quadro em que a tela abre
	## ele vem errado — foi assim que a fita nasceu com trezentos pixels.
	var altura_fita := roundf(13.0 * _escala + 10.0 * _escala + 26.0)
	var barra := _raiz.get_node("Fita") as Control
	barra.position = Vector2.ZERO
	barra.size = Vector2(tela.x, altura_fita)
	barra.clip_contents = true

	if _estreito:
		## Retrato: a rede fica em cima, o painel embaixo. Painel lateral numa
		## tela estreita comeria metade da rede e não sobraria nada para navegar.
		var altura_rede := roundf((tela.y - altura_fita) * 0.52)
		_canvas.position = Vector2(0.0, altura_fita)
		_canvas.size = Vector2(tela.x, altura_rede)
		_painel.position = Vector2(0.0, altura_fita + altura_rede)
		_painel.size = Vector2(tela.x, tela.y - altura_fita - altura_rede)
	else:
		var largura := roundf(LARGURA_PAINEL * _escala)
		_canvas.position = Vector2(0.0, altura_fita)
		_canvas.size = Vector2(tela.x - largura, tela.y - altura_fita)
		_painel.position = Vector2(tela.x - largura, altura_fita)
		_painel.size = Vector2(largura, tela.y - altura_fita)

	_dica.position = Vector2(12.0, tela.y - 24.0 * _escala)
	_dica.size = Vector2(_canvas.size.x - 24.0, 20.0 * _escala)
	_dica.add_theme_font_size_override("font_size", int(12.0 * _escala))
	_dica.visible = not _estreito

	_modal.custom_minimum_size.x = minf(540.0 * _escala, tela.x - 32.0)

	## Só o tamanho da FONTE é decidido aqui. Posição e largura do contador e da
	## fita são do HBox que os contém — filho de container "give up their own
	## positioning ability", e escrever `position`/`size` neles é escrever num
	## valor que o próximo redimensionamento desfaz.
	_pontos_rot.add_theme_font_size_override("font_size", int(17.0 * _escala))


## --- Dados -------------------------------------------------------------------

func _nome() -> String:
	return _nomes[_i] if _i >= 0 and _i < _nomes.size() else ""



## A roda que esta tela desenha: a DA PESSOA selecionada.
##
## Era `ProgressionGraph.obter()`, a generica, e por isso as dezesseis arvores
## pessoais existiam sem aparecer — estavam prontas, testadas e invisiveis. A
## tela e o unico caminho entre elas e quem joga.
func _grafo() -> ProgressionGraph:
	return ProgressionGraph.obter(_nome())


## Esta pessoa tem arvore propria?
##
## Quem tem nao tem TRILHA: a roda dela e o caminho dela, e nao ha tres
## arquetipos entre os quais escolher. A tela precisa saber disso em tres
## lugares — o rotulo do cabecalho, a cor do desenho e o botao que troca de
## trilha —, e os tres mentiam depois que as arvores pessoais foram ligadas: a
## captura mostrava "Trilha: Fio Runico" em cima da roda do Kobbin, que nao tem
## nada de runico.
func _tem_arvore() -> bool:
	return NodeCatalog.tem_grid_pessoal(_nome())


## A cor que representa esta roda.
##
## Na generica e a da trilha escolhida. Na pessoal e a do TIPO de no mais comum
## da arvore — a do Kobbin puxa para o azul de defesa, a da Niwa para o roxo de
## magia. Sai do conteudo em vez de ser escrita a mao para nao existir um
## segundo lugar onde a identidade da pessoa esta declarada e pode divergir.
func _cor_da_roda(p: CharacterProgress) -> Color:
	if not _tem_arvore():
		return Color(NodeCatalog.TRILHAS[p.trilha]["cor"])
	var contagem := {}
	for aneis: Array in NodeCatalog.ARVORES[_nome()]:
		for spec: Array in aneis:
			if spec.is_empty():
				continue
			var t := String(spec[0])
			if t == "skill" or t == "passiva":
				continue
			contagem[t] = int(contagem.get(t, 0)) + 1
	var melhor := NodeCatalog.FISICO
	var quantas := -1
	for t: String in contagem:
		if int(contagem[t]) > quantas:
			quantas = int(contagem[t])
			melhor = t
	return NodeCatalog.cor_do_tipo(melhor)

func _progresso() -> CharacterProgress:
	return _loadout.slot_de(_nome(), _slot)


## O slot em edição é o que entra em campo?
func _editando_o_ativo() -> bool:
	return _slot == _loadout.slot_ativo(_nome())


## Monta a unidade como ela entraria em campo agora. `extra` permite simular um
## nó ainda não comprado — é o que alimenta a prévia de "o que este nó faz".
func _unidade(extra := "") -> TacticalUnit:
	var p := _progresso()
	## A build sai do SLOT em edição, não do personagem: editando o slot 2
	## a ficha tem de mostrar o que o slot 2 faria, não o que está em campo.
	if extra == "":
		return UnitFactory.do_personagem(_nome(), p.build, _loadout.nivel, p,
			_loadout.arma_de(_nome()))
	var copia := CharacterProgress.inicial(p.nome, p.trilha, p.nivel, p.build)
	copia.adquiridos = p.adquiridos.duplicate()
	if not copia.adquiridos.has(extra):
		copia.adquiridos.append(extra)
	return UnitFactory.do_personagem(_nome(), p.build, _loadout.nivel, copia,
		_loadout.arma_de(_nome()))


## --- Atualização da tela -----------------------------------------------------

func _atualizar() -> void:
	if _loadout == null or _nome() == "":
		return
	var p := _progresso()
	_canvas.grafo = _grafo()
	_canvas.adquiridos = p.adquiridos
	_canvas.pontos = p.pontos()
	_canvas.selecionado = _sel
	## A cor do desenho. Na roda generica e a da trilha; na pessoal, a do tipo
	## de no que mais aparece na arvore — que e o que aquela pessoa E.
	_canvas.cor_da_trilha = _cor_da_roda(p)
	_canvas.queue_redraw()

	_pontos_rot.text = "Slot %d · BP %d / %d%s" % [
		_slot + 1, p.pontos(), p.pontos_totais(),
		"  · consulta" if _so_leitura else ""]
	if _so_leitura:
		_dica.text = "Setas navegar · Tab personagem · Esc voltar · gastar BP só na preparação"
	else:
		_dica.text = "Setas navegar · Enter adquirir · 1/2 slot · U usar em campo · Tab personagem · B build · R redefinir · Esc voltar"
		if not _tem_arvore():
			_dica.text = _dica.text.replace("· R redefinir", "· T trilha · R redefinir")
	_montar_fita_de_personagens()
	_montar_detalhe()
	_ajustar()


func _montar_fita_de_personagens() -> void:
	for c in _fita.get_children():
		c.queue_free()
	for i in range(_nomes.size()):
		var nome := _nomes[i]
		var chip := PanelContainer.new()
		var ativo := i == _i
		chip.add_theme_stylebox_override("panel",
			_caixa(SELECAO if ativo else Color(0, 0, 0, 0.25),
				BORDA if ativo else BORDA_FRACA))
		chip.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
		var v := VBoxContainer.new()
		v.add_theme_constant_override("separation", 0)
		chip.add_child(v)
		v.add_child(_rotulo(nome, int(13.0 * _escala),
			TEXTO if ativo else TEXTO_FRACO, false))
		## Mostra o slot que está EM CAMPO, não o que está em edição: a fita
		## responde "como o grupo entra na batalha", que é outra pergunta.
		var pg := _loadout.progresso_de(nome)
		v.add_child(_rotulo("S%d · %s · %d BP" % [
			_loadout.slot_ativo(nome) + 1,
			BuildLibrary.obter(pg.build).nome, pg.pontos()],
			int(10.0 * _escala), TEXTO_FRACO, false))
		_fita.add_child(chip)

	## Com dezesseis no grupo o chip ativo cai fora da faixa visível. Trazê-lo
	## de volta é o que faz Tab continuar navegando o elenco inteiro em vez dos
	## cinco primeiros.
	##
	## Adiado porque a posição do chip só existe depois do próximo passo de
	## layout: chamado agora, o retângulo dele ainda é zero.
	call_deferred("_rolar_ate_o_ativo")


## Precisa reencontrar o chip na hora, e não guardar a referência: `_atualizar`
## pode rodar duas vezes no mesmo quadro (navegar já chama `_ajustar` no fim), e
## aí a fita foi remontada e o chip de antes está em `queue_free` — passá-lo ao
## ScrollContainer rende "Must be an ancestor of the control" a cada quadro.
func _rolar_ate_o_ativo() -> void:
	if _fita_rolagem == null or _fita == null:
		return
	if _i < 0 or _i >= _fita.get_child_count():
		return
	var chip := _fita.get_child(_i) as Control
	if chip == null or not is_instance_valid(chip) or chip.is_queued_for_deletion():
		return
	_fita_rolagem.ensure_control_visible(chip)


func _montar_detalhe() -> void:
	for c in _conteudo.get_children():
		c.queue_free()

	var p := _progresso()
	var u := _unidade()
	var build := BuildLibrary.obter(p.build)

	## Cabeçalho: retrato, nome, build e trilha. É a resposta para "quem estou
	## editando", que é a primeira coisa que se perde numa tela como esta.
	var topo := HBoxContainer.new()
	topo.add_theme_constant_override("separation", 9)
	_conteudo.add_child(topo)

	_retrato = TextureRect.new()
	_retrato.texture = SpriteFactory.retrato(u)
	_retrato.custom_minimum_size = Vector2.ONE * roundf(58.0 * _escala)
	_retrato.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_retrato.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_retrato.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	topo.add_child(_retrato)

	var cab := VBoxContainer.new()
	cab.add_theme_constant_override("separation", 1)
	cab.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	topo.add_child(cab)
	cab.add_child(_rotulo(_nome(), int(19.0 * _escala), TEXTO))
	cab.add_child(_rotulo(
		("%s · %s · nível %d" % [NodeCatalog.categoria_do_grid(_nome()),
			NodeCatalog.classe_do_grid(_nome()), _loadout.nivel]) if _tem_arvore()
		else ("%s · nível %d" % [build.nome, _loadout.nivel]),
		int(12.0 * _escala), TEXTO_FRACO))
	## Quem tem arvore propria le o proprio nome, e nao uma trilha que ele nao
	## segue. "Árvore de Kobbin" é verdade; "Trilha: Fio Rúnico" era herança.
	cab.add_child(_rotulo(
		("Grid %s · 33 nós" % NodeCatalog.nome_do_formato(_nome())) if _tem_arvore()
		else ("Trilha: " + NodeCatalog.nome_da_trilha(p.trilha)),
		int(12.0 * _escala), _cor_da_roda(p)))
	## Editar um slot que não entra em campo é fácil de fazer sem perceber.
	## Esta linha é o aviso, e é verde ou âmbar de propósito.
	## Uma linha só, e nunca duas: o `else` daqui estava pendurado no
	## `_so_leitura` e não no slot, então editando o slot ATIVO a tela escrevia
	## "Slot 1 · em campo" e "Slot 1 · guardado" uma embaixo da outra. Duas
	## afirmações opostas sobre a mesma coisa é pior que nenhuma.
	if _editando_o_ativo():
		cab.add_child(_rotulo("Slot %d · em campo" % (_slot + 1),
			int(12.0 * _escala), BOM))
	else:
		cab.add_child(_rotulo("Slot %d · guardado · U para usar" % (_slot + 1),
			int(12.0 * _escala), PONTO))
	if _so_leitura:
		cab.add_child(_rotulo("Consulta · a build se monta na preparação",
			int(11.0 * _escala), PONTO))

	_conteudo.add_child(_separador())

	## O nó em foco.
	var g := _grafo()
	var d := g.no(_sel)
	var tipo := String(d.get("tipo", NodeCatalog.ESPECIAL))
	var cor := NodeCatalog.cor_do_tipo(tipo)

	_conteudo.add_child(_rotulo(String(d.get("rotulo", "—")), int(17.0 * _escala), cor))
	_conteudo.add_child(_rotulo(NodeCatalog.nome_do_tipo(tipo) + " · anel %d" % int(d.get("anel", 0)),
		int(11.0 * _escala), TEXTO_FRACO))
	var desc := String(d.get("descricao", ""))
	if desc != "":
		_conteudo.add_child(_rotulo(desc, int(12.0 * _escala), TEXTO))

	var motivo := g.motivo_bloqueio(_sel, p.adquiridos, p.pontos())
	if p.tem(_sel):
		_conteudo.add_child(_rotulo("✓ Adquirido", int(13.0 * _escala), BOM))
	elif motivo == "":
		## Em consulta a linha não pode dizer "Enter para adquirir": seria
		## prometer uma tecla que vai recusar.
		if _so_leitura:
			_conteudo.add_child(_rotulo(
				"Custa %d BP · dá para comprar na próxima preparação" % g.custo(_sel),
				int(13.0 * _escala), PONTO))
		else:
			_conteudo.add_child(_rotulo("Custa %d BP · Enter para adquirir" % g.custo(_sel),
				int(13.0 * _escala), PONTO))
	else:
		_conteudo.add_child(_rotulo(motivo, int(12.0 * _escala), RUIM))

	## Prévia do efeito. Só aparece para nó que ainda dá para comprar — mostrar
	## o ganho de um nó inalcançável é convite para frustração.
	if not p.tem(_sel) and g.na_fronteira(_sel, p.adquiridos):
		var previa := _previa(u, _unidade(_sel))
		if previa != "":
			_conteudo.add_child(_separador())
			_conteudo.add_child(_rotulo("Se adquirir", int(11.0 * _escala), TEXTO_FRACO))
			_conteudo.add_child(_rotulo(previa, int(13.0 * _escala), BOM))

	_conteudo.add_child(_separador())
	## Editando um slot guardado, a ficha abaixo é hipotética. Chamá-la de "em
	## campo agora" seria mentira — e é justamente o engano que esta tela
	## precisa evitar.
	_conteudo.add_child(_rotulo(
		"Em campo agora" if _editando_o_ativo() else "Se usar o slot %d" % (_slot + 1),
		int(11.0 * _escala), TEXTO_FRACO))
	_conteudo.add_child(_rotulo(_ficha(u), int(12.0 * _escala), TEXTO))

	var nomes_hab: Array[String] = []
	for s in u.skills:
		nomes_hab.append(TelaEstilo.linha_de_habilidade(s))
	_conteudo.add_child(_rotulo("Habilidades", int(11.0 * _escala), TEXTO_FRACO))
	_conteudo.add_child(_rotulo("\n".join(nomes_hab) if not nomes_hab.is_empty()
		else "nenhuma", int(12.0 * _escala), TEXTO))

	var passivas := p.passivas()
	if not passivas.is_empty():
		var textos: Array[String] = []
		for id in passivas:
			textos.append(String(NodeCatalog.PASSIVAS[id]["nome"]))
		_conteudo.add_child(_rotulo("Passivas", int(11.0 * _escala), TEXTO_FRACO))
		_conteudo.add_child(_rotulo(", ".join(textos), int(12.0 * _escala), TEXTO))

	if _estreito:
		## No celular não há barra de dica embaixo; os botões fazem o papel dela.
		_conteudo.add_child(_separador())
		var botoes := HBoxContainer.new()
		botoes.add_theme_constant_override("separation", 6)
		_conteudo.add_child(botoes)
		## Em consulta os botões que mudam coisa nem aparecem. Botão que existe
		## só para recusar é pior do que botão nenhum.
		if not _so_leitura:
			botoes.add_child(_botao("Adquirir", _tentar_adquirir))
			botoes.add_child(_botao("Slot", _abrir_slots))
			botoes.add_child(_botao("Build", _abrir_builds))
			## Trocar de trilha nao existe para quem tem arvore propria: nao
			## ha para onde trocar. Botao que abre uma escolha vazia e pior que
			## botao ausente.
			if not _tem_arvore():
				botoes.add_child(_botao("Trilha", _abrir_trilhas))
		botoes.add_child(_botao("Voltar", fechar))


func _botao(texto: String, acao: Callable) -> Button:
	var b := Button.new()
	b.text = texto
	b.add_theme_font_size_override("font_size", int(12.0 * _escala))
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.pressed.connect(acao)
	return b


func _separador() -> HSeparator:
	var s := HSeparator.new()
	var e := StyleBoxFlat.new()
	e.bg_color = BORDA_FRACA
	e.content_margin_top = 1
	s.add_theme_stylebox_override("separator", e)
	return s


## Os rótulos saem de `NodeCatalog.NOMES_DE_ATRIBUTO` e não de texto escrito
## aqui: renomear "Golpe" para "ATK" tem de ser uma edição só, no arquivo de
## conteúdo, ou os nomes divergem entre a ficha e os nós.
func _ficha(u: TacticalUnit) -> String:
	var n := NodeCatalog.nome_de_atributo
	return "%s %d   %s %d\n%s %d   %s %d\n%s %d   %s %d\n%s %d   %s %d\n%s %d   %s %d" % [
		n.call("mhp"), int(u.max_hp), n.call("mmp"), int(u.max_mp),
		n.call("atk"), int(u.atk), n.call("def"), int(u.def),
		n.call("mat"), int(u.mat), n.call("mdf"), int(u.mdf),
		n.call("agi"), int(u.agi), n.call("luk"), int(u.luk),
		n.call("mobilidade"), u.move_range, n.call("alcance"), u.attack_range]


## Diferença entre a unidade de agora e a unidade com o nó comprado, em texto.
## Comparar duas unidades montadas de verdade — em vez de somar o efeito do nó à
## mão — garante que a prévia nunca minta: ela passa exatamente pelo mesmo
## caminho que a batalha vai usar.
func _previa(antes: TacticalUnit, depois: TacticalUnit) -> String:
	var partes: Array[String] = []
	var n := NodeCatalog.nome_de_atributo
	var pares := [
		[n.call("mhp"), antes.max_hp, depois.max_hp],
		[n.call("mmp"), antes.max_mp, depois.max_mp],
		[n.call("atk"), antes.atk, depois.atk],
		[n.call("def"), antes.def, depois.def],
		[n.call("mat"), antes.mat, depois.mat],
		[n.call("mdf"), antes.mdf, depois.mdf],
		[n.call("agi"), antes.agi, depois.agi],
		[n.call("luk"), antes.luk, depois.luk],
		[n.call("mobilidade"), float(antes.move_range), float(depois.move_range)],
		[n.call("alcance"), float(antes.attack_range), float(depois.attack_range)],
	]
	for par in pares:
		var delta := int(par[2]) - int(par[1])
		if delta != 0:
			partes.append("%s %+d" % [String(par[0]), delta])

	if depois.skills.size() > antes.skills.size():
		partes.append("nova habilidade: " + depois.skills.back().nome)
	elif not depois.skills.is_empty() and not antes.skills.is_empty() \
			and int(depois.skills[0].custo_mp) != int(antes.skills[0].custo_mp):
		partes.append("MP das habilidades %+d" % (
			int(depois.skills[0].custo_mp) - int(antes.skills[0].custo_mp)))

	return "\n".join(partes)


## --- Navegação ---------------------------------------------------------------

## Anda para o vizinho cuja direção mais se parece com a tecla apertada. É como
## se navega uma rede que não é uma grade: não existe "o de cima", existe "o que
## está mais para cima".
func _navegar(dir: Vector2) -> void:
	var g := _grafo()
	var origem := g.posicao(_sel)
	var melhor := ""
	var melhor_nota := -1.0
	for v in g.vizinhos(_sel):
		var d := (g.posicao(v) - origem)
		if d.length() < 0.001:
			continue
		var alinhamento := d.normalized().dot(dir)
		if alinhamento < 0.35:
			continue
		## Entre dois vizinhos igualmente alinhados, o mais perto ganha —
		## saltar por cima do nó vizinho seria desorientador.
		var nota := alinhamento - d.length() / 4000.0
		if nota > melhor_nota:
			melhor_nota = nota
			melhor = v
	if melhor != "":
		_sel = melhor
		_atualizar()


func _ao_apontar_no(id: String) -> void:
	if _modo != "rede":
		return
	_sel = id
	_atualizar()


func _ao_clicar_no(id: String) -> void:
	if _modo != "rede":
		return
	## Primeiro clique escolhe, segundo compra. Comprar no primeiro clique faria
	## o jogador gastar ponto sem ler o que o nó fazia.
	if _sel == id:
		_tentar_adquirir()
	else:
		_sel = id
		_atualizar()


## --- Ações -------------------------------------------------------------------

## Recusa em bloco toda ação que MUDA o loadout quando a rede foi aberta em
## consulta. Uma porta só, e não um `if` espalhado por sete funções, porque
## esquecer um desses `if` seria abrir de novo exatamente o buraco que o modo
## existe para fechar.
func _bloqueado() -> bool:
	if not _so_leitura:
		return false
	_canvas.recusar()
	_avisar("Em batalha a rede é só consulta. BP, build e slot mudam na preparação.")
	return true


func _tentar_adquirir() -> void:
	if _bloqueado():
		return
	var p := _progresso()
	var g := _grafo()
	var motivo := g.motivo_bloqueio(_sel, p.adquiridos, p.pontos())
	if motivo != "":
		_canvas.recusar()
		_avisar(motivo)
		return

	## Toda compra é confirmada. BP é recurso escasso e a rede é grande: um
	## Enter a mais custa meio segundo, um nó comprado por engano custa uma
	## ida ao Redefinir e todo o resto do investimento junto.
	##
	## A caixa mostra o efeito, não só o preço — confirmar sem saber o que se
	## está confirmando não é confirmar.
	var d := g.no(_sel)
	var linhas: Array[String] = [
		"Custa %d BP. Sobram %d." % [g.custo(_sel), p.pontos() - g.custo(_sel)]]
	var efeito := _previa(_unidade(), _unidade(_sel))
	if efeito != "":
		linhas.append(efeito.replace("\n", "   "))
	if int(d.get("anel", 0)) >= NodeCatalog.NOS_POR_SETOR.size() - 1:
		linhas.append("É o fim desta trilha.")
	_pedir_confirmacao("Gastar BP em " + String(d.get("rotulo", "este nó")),
		"\n".join(linhas), _adquirir_agora)


func _adquirir_agora() -> void:
	var p := _progresso()
	var g := _grafo()
	var motivo := p.adquirir(_sel)
	if motivo != "":
		_canvas.recusar()
		_avisar(motivo)
		return
	_canvas.celebrar(_sel, NodeCatalog.cor_do_tipo(g.tipo(_sel)))
	_marcar_mudanca()
	_atualizar()


## Escolher que slot editar. Não troca o que entra em campo: para isso existe
## o `U`, que é uma decisão diferente e por isso tem confirmação própria.
func _abrir_slots() -> void:
	if _bloqueado():
		return
	_modo = "slots"
	_opcao = _slot
	_desenhar_modal("Editar qual slot",
		"Cada personagem tem %d slots. Editar um slot guardado não muda nada em campo até você escolher usá-lo." % PartyLoadout.SLOTS,
		_opcoes_de_slot())


func _opcoes_de_slot() -> Array:
	var saida: Array = []
	for i in range(PartyLoadout.SLOTS):
		var sp := _loadout.slot_de(_nome(), i)
		var marca := "  ← em campo" if i == _loadout.slot_ativo(_nome()) else ""
		saida.append({"id": str(i), "titulo": "Slot %d%s" % [i + 1, marca],
			"texto": sp.resumo()})
	return saida


## Põe o slot em edição em campo. Pede confirmação porque muda os atributos e
## a lista de habilidades de quem já está no tabuleiro.
func _usar_slot() -> void:
	if _bloqueado():
		return
	if _editando_o_ativo():
		_avisar("O slot %d já é o que entra em campo." % (_slot + 1))
		return
	var nome := _nome()
	var alvo := _slot
	var sp := _loadout.slot_de(nome, alvo)
	_pedir_confirmacao("Usar o slot %d em campo" % (alvo + 1),
		"%s entra como %s. Vale já nesta batalha." % [nome, sp.resumo()],
		func():
			_loadout.definir_slot_ativo(nome, alvo)
			_marcar_mudanca()
			_atualizar())


## Troca o slot que está sendo editado. Não custa nada e não muda o combate.
func _editar_slot(i: int) -> void:
	if i < 0 or i >= PartyLoadout.SLOTS or i == _slot:
		return
	_slot = i
	var p := _progresso()
	_sel = p.adquiridos.back() if not p.adquiridos.is_empty() else NodeCatalog.NUCLEO
	_canvas.abrir_animacao()
	_atualizar()


func _abrir_builds() -> void:
	if _bloqueado():
		return
	_modo = "builds"
	_opcao = maxi(0, BuildLibrary.ids().find(_progresso().build))
	_desenhar_modal("Trocar build",
		"A build decide a curva de atributos, a paleta, a resistência elemental e a habilidade principal. Trocar não custa BP e não mexe na rede.",
		_opcoes_de_build())


func _abrir_trilhas() -> void:
	if _bloqueado():
		return
	_modo = "trilhas"
	_opcao = maxi(0, NodeCatalog.trilhas().find(_progresso().trilha))
	_desenhar_modal("Trocar trilha",
		"A trilha decide por onde este personagem entra na rede. Trocar DEVOLVE todos os BP e apaga os nós adquiridos.",
		_opcoes_de_trilha())


func _abrir_redefinir() -> void:
	if _bloqueado():
		return
	_pedir_confirmacao("Redefinir rede",
		"Devolve todos os BP do slot %d de %s e apaga os nós adquiridos. A trilha continua a mesma." % [_slot + 1, _nome()],
		func():
			_progresso().redefinir()
			_sel = _grafo().entrada_da_trilha(_progresso().trilha)
			_marcar_mudanca()
			_atualizar())


func _marcar_mudanca() -> void:
	_mudou = true
	## Salvar na hora, e não ao fechar: se o jogo cair no meio da sessão, o
	## ponto gasto não pode desaparecer.
	var erro := _loadout.salvar()
	if erro != OK:
		push_warning("Não deu para salvar o loadout: %s" % error_string(erro))


func _avisar(texto: String) -> void:
	_dica.text = texto
	_dica.add_theme_color_override("font_color", RUIM)
	var tw := create_tween()
	tw.tween_interval(1.6)
	tw.tween_callback(func():
		_dica.add_theme_color_override("font_color", TEXTO_FRACO)
		_atualizar())


## --- Modal -------------------------------------------------------------------

func _opcoes_de_build() -> Array:
	var saida: Array = []
	for id in BuildLibrary.ids():
		var b := BuildLibrary.obter(id)
		saida.append({"id": id, "titulo": b.nome, "texto": "%s — %s" % [b.papel, b.descricao]})
	return saida


func _opcoes_de_trilha() -> Array:
	var saida: Array = []
	for id in NodeCatalog.trilhas():
		var t: Dictionary = NodeCatalog.TRILHAS[id]
		saida.append({"id": id, "titulo": String(t["nome"]), "texto": String(t["resumo"])})
	return saida


func _desenhar_modal(titulo: String, explicacao: String, opcoes: Array) -> void:
	for c in _modal_corpo.get_children():
		c.queue_free()
	_modal_corpo.add_child(_rotulo(titulo, int(18.0 * _escala), TEXTO))
	_modal_corpo.add_child(_rotulo(explicacao, int(12.0 * _escala), TEXTO_FRACO))
	_modal_corpo.add_child(_separador())

	for i in range(opcoes.size()):
		var o: Dictionary = opcoes[i]
		var linha := PanelContainer.new()
		var ativo := i == _opcao
		linha.add_theme_stylebox_override("panel",
			_caixa(SELECAO if ativo else Color(0, 0, 0, 0.2),
				BORDA if ativo else BORDA_FRACA))
		var v := VBoxContainer.new()
		v.add_theme_constant_override("separation", 1)
		linha.add_child(v)
		v.add_child(_rotulo(String(o["titulo"]), int(14.0 * _escala),
			TEXTO if ativo else TEXTO_FRACO))
		v.add_child(_rotulo(String(o["texto"]), int(11.0 * _escala), TEXTO_FRACO))
		_modal_corpo.add_child(linha)

	_modal_corpo.add_child(_rotulo("Enter confirma · Esc cancela",
		int(11.0 * _escala), TEXTO_FRACO))
	_veu.visible = true
	_modal.visible = true
	_ajustar()


func _pedir_confirmacao(titulo: String, texto: String, acao: Callable) -> void:
	_modo = "confirma"
	_confirma = {"acao": acao}
	_opcao = 0
	for c in _modal_corpo.get_children():
		c.queue_free()
	_modal_corpo.add_child(_rotulo(titulo, int(18.0 * _escala), TEXTO))
	_modal_corpo.add_child(_rotulo(texto, int(13.0 * _escala), TEXTO_FRACO))
	_modal_corpo.add_child(_separador())
	_modal_corpo.add_child(_rotulo("Enter confirma · Esc cancela",
		int(12.0 * _escala), PONTO))
	_veu.visible = true
	_modal.visible = true
	_ajustar()


func _fechar_modal() -> void:
	_modo = "rede"
	_veu.visible = false
	_modal.visible = false
	_confirma.clear()
	_atualizar()


func _confirmar_modal() -> void:
	match _modo:
		"confirma":
			var acao: Callable = _confirma.get("acao", Callable())
			_fechar_modal()
			if acao.is_valid():
				acao.call()
		"slots":
			var qual := clampi(_opcao, 0, PartyLoadout.SLOTS - 1)
			_fechar_modal()
			_editar_slot(qual)
		"builds":
			var ids := BuildLibrary.ids()
			var novo := String(ids[clampi(_opcao, 0, ids.size() - 1)])
			if novo == _progresso().build:
				_fechar_modal()
				return
			var nome := _nome()
			_pedir_confirmacao("Trocar para " + BuildLibrary.obter(novo).nome,
				"Muda os atributos, a resistência elemental e a habilidade principal de %s. A rede não é afetada." % nome,
				func():
					## Vai no SLOT em edição, não no personagem: trocar a build do
					## slot guardado não pode mexer no que está em campo.
					_progresso().definir_build(novo)
					if not _loadout.ordem.has(nome):
						_loadout.ordem.append(nome)
					_marcar_mudanca()
					_atualizar())
		"trilhas":
			var lista := NodeCatalog.trilhas()
			var nova := String(lista[clampi(_opcao, 0, lista.size() - 1)])
			if nova == _progresso().trilha:
				_fechar_modal()
				return
			_pedir_confirmacao("Trocar para " + NodeCatalog.nome_da_trilha(nova),
				"Todos os BP deste slot voltam e os nós adquiridos são apagados.",
				func():
					_progresso().definir_trilha(nova)
					_sel = _grafo().entrada_da_trilha(nova)
					_marcar_mudanca()
					_atualizar())


func _mover_opcao(passo: int) -> void:
	var total := 0
	match _modo:
		"builds": total = BuildLibrary.ids().size()
		"trilhas": total = NodeCatalog.trilhas().size()
		"slots": total = PartyLoadout.SLOTS
		_: return
	if total <= 0:
		return
	_opcao = wrapi(_opcao + passo, 0, total)
	if _modo == "slots":
		_desenhar_modal("Editar qual slot",
			"Cada personagem tem %d slots. Editar um slot guardado não muda nada em campo até você escolher usá-lo." % PartyLoadout.SLOTS,
			_opcoes_de_slot())
	elif _modo == "builds":
		_desenhar_modal("Trocar build",
			"A build decide a curva de atributos, a paleta, a resistência elemental e a habilidade principal. Trocar não custa BP e não mexe na rede.",
			_opcoes_de_build())
	else:
		_desenhar_modal("Trocar trilha",
			"A trilha decide por onde este personagem entra na rede. Trocar DEVOLVE todos os BP e apaga os nós adquiridos.",
			_opcoes_de_trilha())


## --- Personagem --------------------------------------------------------------

func _trocar_personagem(passo: int) -> void:
	if _nomes.size() <= 1:
		return
	_i = wrapi(_i + passo, 0, _nomes.size())
	## Cada personagem abre no slot que ele usa em campo, não no índice que o
	## personagem anterior estava sendo editado.
	_slot = _loadout.slot_ativo(_nome())
	var p := _progresso()
	_sel = p.adquiridos.back() if not p.adquiridos.is_empty() else NodeCatalog.NUCLEO
	_canvas.abrir_animacao()
	_atualizar()


## --- Entrada -----------------------------------------------------------------

## Roda em `_input` e consome o evento: a batalha atrás desta tela escuta em
## `_unhandled_input`, e sem consumir aqui as setas moveriam o cursor do mapa ao
## mesmo tempo em que navegam a rede.
func _input(evento: InputEvent) -> void:
	if not visible:
		return
	if not (evento is InputEventKey):
		return
	var e := evento as InputEventKey
	if not e.pressed or e.echo:
		return

	get_viewport().set_input_as_handled()

	if _modo != "rede":
		match e.keycode:
			KEY_UP, KEY_W: _mover_opcao(-1)
			KEY_DOWN, KEY_S: _mover_opcao(1)
			KEY_ENTER, KEY_KP_ENTER, KEY_SPACE: _confirmar_modal()
			KEY_ESCAPE, KEY_BACKSPACE: _fechar_modal()
		return

	match e.keycode:
		KEY_UP, KEY_W: _navegar(Vector2(0, -1))
		KEY_DOWN, KEY_S: _navegar(Vector2(0, 1))
		KEY_LEFT, KEY_A: _navegar(Vector2(-1, 0))
		KEY_RIGHT, KEY_D: _navegar(Vector2(1, 0))
		KEY_ENTER, KEY_KP_ENTER, KEY_SPACE: _tentar_adquirir()
		KEY_TAB, KEY_E: _trocar_personagem(1)
		KEY_Q: _trocar_personagem(-1)
		KEY_1: _editar_slot(0)
		KEY_2: _editar_slot(1)
		KEY_3: _editar_slot(2)
		KEY_U: _usar_slot()
		KEY_L: _abrir_slots()
		KEY_B: _abrir_builds()
		KEY_T: _abrir_trilhas()
		KEY_R: _abrir_redefinir()
		KEY_ESCAPE, KEY_BACKSPACE: fechar()
