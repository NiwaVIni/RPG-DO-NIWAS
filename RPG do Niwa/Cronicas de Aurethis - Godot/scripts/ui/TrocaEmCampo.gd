class_name TrocaEmCampo
extends Control

## Substituir quem está em campo, no MEIO da batalha.
##
## O jogador abre esta tela pelo menu de comando de quem está agindo, escolhe
## alguém do banco e confirma. Quem entra chega com o **slot de build que já
## estava ativo** para aquela pessoa — o mesmo que a preparação mostrou — e a
## tela deixa isso explícito em cada linha, porque é a pergunta que o jogador
## vai fazer antes de confirmar: "ela entra com qual das duas builds?".
##
## Duas coisas que esta tela DELIBERADAMENTE não faz, e o motivo:
##
##   * **não troca o slot de build.** Se trocasse, a substituição viraria a
##     porta dos fundos da preparação: bastava mandar alguém entrar para
##     reconfigurar o plano no meio da luta. O slot se escolhe onde sempre se
##     escolheu — no acampamento e na preparação — e aqui só se lê.
##   * **não gasta BP.** Pelo mesmo motivo: BP parado aparece como NOTA
##     apagada ("3 BP guardados"), com a lembrança de que o lugar de gastar é o
##     acampamento. Nenhum botão daqui leva à rede.
##
## A mecânica da troca (quem pode, o que custa, o que acontece com o turno) não
## mora aqui. Esta tela recebe a lista pronta e devolve um nome; ver
## `abrir` para o formato exato, e `banco_falso` para um exemplo completo.

## O jogador confirmou: `nome` entra no lugar de quem estava em campo.
signal confirmado(nome: String)
## Desistiu. A batalha volta ao estado anterior, sem custo.
signal cancelado()

## Chaves de cada candidato. Escritas aqui porque `Dictionary.get(k, padrao)`
## devolve o padrão calado quando a chave está errada: um `"nome"` grafado
## `"Nome"` pela mecânica produziria uma lista inteira de linhas em branco sem
## um único aviso. `_ler` cobra a chave em vez de aceitar o silêncio.
const OBRIGATORIAS: Array[String] = ["nome", "unidade", "slot", "slot_nome"]

## Repartição do miolo. Mesma ideia da tela de preparação: razão, e não pixel.
const RAZAO_LISTA := 2.0
const RAZAO_DETALHE := 1.5

var _sai: TacticalUnit = null
var _candidatos: Array = []
var _i := 0
var _escala := 1.0
var _estreito := false

var _cortina: ColorRect = null
var _margem: MarginContainer = null
var _quadro: PanelContainer = null
var _coluna: VBoxContainer = null
var _titulo: Label = null
var _custo: Label = null
var _quem_sai: HBoxContainer = null
var _miolo: BoxContainer = null
var _rolagem: ScrollContainer = null
var _lista: VBoxContainer = null
var _detalhe: PanelContainer = null
var _conteudo: VBoxContainer = null
var _dica: Label = null
var _rodape: HBoxContainer = null
var _botao_confirmar: Button = null
## Uma linha por candidato, na mesma ordem, para a rolagem saber a quem seguir.
var _linhas: Array[PanelContainer] = []


func _init() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	## Para tudo: com a troca aberta, clique no campo por baixo não pode mover
	## cursor nem selecionar unidade.
	mouse_filter = Control.MOUSE_FILTER_STOP
	visible = false
	_montar()


## --- Montagem ----------------------------------------------------------------

## Container aninhado do topo ao rodapé.
##
## Nada aqui recebe `position` nem `size`: o manual do Godot é literal em dizer
## que filho de `Container` "abre mão da própria capacidade de posicionamento",
## e o que é escrito à mão some no próximo redimensionamento. Quem reparte é
## `size_flags` + `stretch_ratio`; quem muda de arranjo é o eixo do miolo.
func _montar() -> void:
	_cortina = ColorRect.new()
	_cortina.name = "Cortina"
	_cortina.set_anchors_preset(Control.PRESET_FULL_RECT)
	## Mais escura que a da ficha: aqui o jogador está decidindo, e o campo
	## atrás é referência, não leitura.
	_cortina.color = Color(0.02, 0.02, 0.04, 0.72)
	_cortina.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_cortina)

	_margem = MarginContainer.new()
	_margem.name = "Margem"
	_margem.set_anchors_preset(Control.PRESET_FULL_RECT)
	_margem.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_margem)

	_quadro = PanelContainer.new()
	_quadro.name = "Quadro"
	_quadro.add_theme_stylebox_override("panel",
		TelaEstilo.caixa(TelaEstilo.FUNDO_FICHA, TelaEstilo.BORDA))
	_margem.add_child(_quadro)

	_coluna = VBoxContainer.new()
	_coluna.name = "Coluna"
	_coluna.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_coluna.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_quadro.add_child(_coluna)

	var cab := VBoxContainer.new()
	cab.name = "Cabecalho"
	cab.add_theme_constant_override("separation", 2)
	_coluna.add_child(cab)
	_titulo = _rotulo("Trocar quem está em campo", 22, TelaEstilo.TEXTO)
	cab.add_child(_titulo)
	## O custo fica NO CABEÇALHO, e não escondido junto do botão: é o que
	## transforma a troca numa decisão em vez de um menu de arrumação.
	_custo = _elidido("", 13, TelaEstilo.PONTO)
	cab.add_child(_custo)

	_quem_sai = HBoxContainer.new()
	_quem_sai.name = "QuemSai"
	_quem_sai.add_theme_constant_override("separation", 10)
	_coluna.add_child(_quem_sai)

	_coluna.add_child(TelaEstilo.separador())

	_miolo = BoxContainer.new()
	_miolo.name = "Miolo"
	_miolo.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_miolo.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_coluna.add_child(_miolo)

	_rolagem = ScrollContainer.new()
	_rolagem.name = "Rolagem"
	_rolagem.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_rolagem.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_rolagem.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_rolagem.size_flags_stretch_ratio = RAZAO_LISTA
	_miolo.add_child(_rolagem)
	_lista = VBoxContainer.new()
	_lista.name = "Lista"
	_lista.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_rolagem.add_child(_lista)

	_detalhe = PanelContainer.new()
	_detalhe.name = "Detalhe"
	_detalhe.add_theme_stylebox_override("panel",
		TelaEstilo.caixa(TelaEstilo.FUNDO, TelaEstilo.BORDA_FRACA))
	_detalhe.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_detalhe.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_detalhe.size_flags_stretch_ratio = RAZAO_DETALHE
	_miolo.add_child(_detalhe)
	var rol2 := ScrollContainer.new()
	rol2.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_detalhe.add_child(rol2)
	_conteudo = VBoxContainer.new()
	_conteudo.name = "Conteudo"
	_conteudo.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rol2.add_child(_conteudo)

	_dica = _elidido("", 12, TelaEstilo.TEXTO_FRACO)
	_dica.name = "Dica"
	_coluna.add_child(_dica)

	_rodape = HBoxContainer.new()
	_rodape.name = "Rodape"
	_rodape.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_coluna.add_child(_rodape)
	_rodape.add_child(_botao("Cancelar", func() -> void: _cancelar()))
	_botao_confirmar = _botao("Confirmar a troca", func() -> void: _confirmar())
	_rodape.add_child(_botao_confirmar)


## --- Abrir e fechar ----------------------------------------------------------

## `candidatos` é uma lista de dicionários, um por pessoa no banco, na ordem em
## que devem aparecer. Chaves:
##
##   * `nome`       (String)        — quem é;
##   * `unidade`    (TacticalUnit)  — a unidade JÁ MONTADA com o slot de build
##                                    ativo dela. Todo número da tela sai daqui,
##                                    para nada ser digitado duas vezes;
##   * `slot`       (int)           — índice do slot ativo, base zero;
##   * `slot_nome`  (String)        — o nome da build desse slot;
##   * `bp_parado`  (int, opcional) — BP não gasto, só para a nota apagada;
##   * `disponivel` (bool, opcional, padrão `true`);
##   * `motivo`     (String, opcional) — por que não pode entrar, quando
##                                    `disponivel` é falso. Vazio é defeito:
##                                    linha apagada sem explicação faz o jogador
##                                    achar que o jogo travou.
##
## `custo` é a frase que descreve o preço da troca, já pronta pela mecânica —
## esta tela não tem opinião sobre qual é.
func abrir(sai: TacticalUnit, candidatos: Array, custo: String) -> void:
	_sai = sai
	_candidatos = _validar(candidatos)
	_i = _primeiro_disponivel()
	visible = true
	_atualizar()
	## Entrada suave, pelo mesmo motivo da ficha: a tela não pode aparecer como
	## um susto no meio de um turno.
	modulate.a = 0.0
	var tw := create_tween()
	tw.tween_property(self, "modulate:a", 1.0, 0.16)
	_custo.text = custo
	_custo.tooltip_text = custo


func fechar() -> void:
	visible = false


func aberto() -> bool:
	return visible


## Confere as chaves em vez de confiar no padrão. Candidato malformado é
## descartado COM aviso: entrar na lista pela metade daria uma linha em branco
## que o jogador poderia escolher, e a mecânica receberia um nome vazio.
func _validar(entrada: Array) -> Array:
	var saida: Array = []
	for d: Dictionary in entrada:
		var falta := ""
		for k: String in OBRIGATORIAS:
			if not d.has(k):
				falta = k
				break
		if falta != "":
			push_warning("Candidato à troca sem a chave '%s'; fora da lista." % falta)
			continue
		if d["unidade"] == null:
			push_warning("Candidato '%s' sem unidade montada; fora da lista." % d["nome"])
			continue
		if not bool(d.get("disponivel", true)) and String(d.get("motivo", "")) == "":
			push_warning("Candidato '%s' indisponível sem motivo." % d["nome"])
		saida.append(d)
	return saida


func _primeiro_disponivel() -> int:
	for i: int in range(_candidatos.size()):
		if bool(_candidatos[i].get("disponivel", true)):
			return i
	return 0


## --- Conteúdo ----------------------------------------------------------------

func _atual() -> Dictionary:
	if _i < 0 or _i >= _candidatos.size():
		return {}
	return _candidatos[_i]


func _atualizar() -> void:
	_montar_quem_sai()
	_montar_lista()
	_montar_detalhe()
	_dica.text = "↑↓ escolher · Enter confirmar · Esc cancelar · o slot de build se troca no acampamento"
	_dica.tooltip_text = _dica.text
	var d := _atual()
	var pode := not d.is_empty() and bool(d.get("disponivel", true))
	_botao_confirmar.disabled = not pode
	_botao_confirmar.text = "Confirmar a troca" if pode else "Não pode entrar"
	_seguir_selecao()


func _montar_quem_sai() -> void:
	_limpar(_quem_sai)
	if _sai == null:
		return
	_quem_sai.add_child(TelaEstilo.retrato(_sai, 34.0 * _escala))
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 0)
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_quem_sai.add_child(v)
	v.add_child(_elidido("Sai do campo: " + _sai.unit_name, 14, TelaEstilo.TEXTO))
	v.add_child(_elidido("HP %d/%d · MP %d/%d · a posição no tabuleiro é herdada por quem entra" % [
		int(ceilf(_sai.hp)), int(_sai.max_hp),
		int(ceilf(_sai.mp)), int(_sai.max_mp)], 12, TelaEstilo.TEXTO_FRACO))


func _montar_lista() -> void:
	_limpar(_lista)
	_linhas.clear()
	if _candidatos.is_empty():
		_lista.add_child(_rotulo("Ninguém no banco.", 14, TelaEstilo.TEXTO_FRACO))
		return
	for i: int in range(_candidatos.size()):
		var linha := _linha(i)
		_lista.add_child(linha)
		_linhas.append(linha)


## Uma linha por pessoa no banco.
##
## Mostra o slot de build ANTES dos números, e não depois: é o dado que muda o
## que os números querem dizer. Ver "Ronin — ATQ 41" sem saber que é o slot 2
## não informa nada, porque o slot 1 dele tem outro ATQ.
func _linha(i: int) -> PanelContainer:
	var d: Dictionary = _candidatos[i]
	var u: TacticalUnit = d["unidade"]
	var ativo := i == _i
	var pode := bool(d.get("disponivel", true))

	var linha := PanelContainer.new()
	linha.add_theme_stylebox_override("panel", TelaEstilo.caixa_escalada(
		TelaEstilo.SELECAO if ativo else Color(0, 0, 0, 0.25),
		TelaEstilo.BORDA if ativo else TelaEstilo.BORDA_FRACA, 1, 8.0, _escala))
	linha.mouse_filter = Control.MOUSE_FILTER_STOP
	## Quem não pode entrar continua na lista, apagado. Sumir com ele faria o
	## jogador procurar por alguém que "desapareceu" e concluir que perdeu a
	## pessoa; apagado com motivo escrito conta o que houve.
	linha.modulate.a = 1.0 if pode else 0.45
	linha.gui_input.connect(func(e: InputEvent) -> void:
		if e is InputEventMouseButton and (e as InputEventMouseButton).pressed \
				and (e as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
			_i = i
			_atualizar())

	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", int(roundf(10.0 * _escala)))
	linha.add_child(h)
	h.add_child(TelaEstilo.retrato(u, 38.0 * _escala))

	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 0)
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	h.add_child(v)
	v.add_child(_elidido(String(d["nome"]), 15,
		TelaEstilo.TEXTO if ativo else TelaEstilo.TEXTO_FRACO))
	v.add_child(_elidido("Entra com o slot %d — %s" % [
		int(d["slot"]) + 1, String(d["slot_nome"])], 12,
		TelaEstilo.BOM if pode else TelaEstilo.APAGADO))
	var n := NodeCatalog.nome_de_atributo
	v.add_child(_elidido("HP %d/%d · %s %d · %s %d · %s %d" % [
		int(ceilf(u.hp)), int(u.max_hp), n.call("atk"), int(u.atk),
		n.call("def"), int(u.def), n.call("mobilidade"), u.move_range],
		12, TelaEstilo.TEXTO_FRACO))
	if not pode:
		v.add_child(_elidido(String(d.get("motivo", "")), 12, TelaEstilo.RUIM))

	## Selo do slot, à direita: é a mesma marca "S1/S2" da preparação, para o
	## jogador reconhecer de onde veio o número. Aqui é SELO, e não botão —
	## trocar de slot no meio da batalha é o que esta tela não faz.
	var selo := PanelContainer.new()
	selo.add_theme_stylebox_override("panel", TelaEstilo.caixa_escalada(
		Color(0, 0, 0, 0.35), TelaEstilo.BORDA_FRACA, 1, 6.0, _escala))
	selo.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	selo.add_child(_rotulo("S%d" % (int(d["slot"]) + 1), 13, TelaEstilo.TEXTO))
	h.add_child(selo)

	var bp := int(d.get("bp_parado", 0))
	if bp > 0:
		var nota := PanelContainer.new()
		nota.add_theme_stylebox_override("panel", TelaEstilo.caixa_escalada(
			Color(0.30, 0.24, 0.06, 0.85), TelaEstilo.PONTO, 1, 6.0, _escala))
		nota.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		nota.tooltip_text = "Só se gasta no acampamento."
		nota.add_child(_rotulo("%d BP" % bp, 12, TelaEstilo.PONTO))
		h.add_child(nota)

	return linha


func _montar_detalhe() -> void:
	_limpar(_conteudo)
	var d := _atual()
	if d.is_empty():
		return
	var u: TacticalUnit = d["unidade"]

	var topo := HBoxContainer.new()
	topo.add_theme_constant_override("separation", int(roundf(9.0 * _escala)))
	_conteudo.add_child(topo)
	topo.add_child(TelaEstilo.retrato(u, 52.0 * _escala))
	var cab := VBoxContainer.new()
	cab.add_theme_constant_override("separation", 1)
	cab.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cab.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	topo.add_child(cab)
	cab.add_child(_elidido(String(d["nome"]), 18, TelaEstilo.TEXTO))
	cab.add_child(_elidido("Slot %d · %s" % [int(d["slot"]) + 1, String(d["slot_nome"])],
		13, TelaEstilo.BOM))
	if not bool(d.get("disponivel", true)):
		cab.add_child(_elidido(String(d.get("motivo", "")), 12, TelaEstilo.RUIM))

	_conteudo.add_child(TelaEstilo.separador())
	_conteudo.add_child(_rotulo("Entra em campo assim", 11, TelaEstilo.TEXTO_FRACO))
	_conteudo.add_child(_rotulo(TelaEstilo.ficha(u), 12, TelaEstilo.TEXTO))

	## O traço vem antes das habilidades pelo mesmo motivo da ficha de combate:
	## é a regra própria da pessoa, a única coisa da tela que o jogador não
	## consegue deduzir olhando número nenhum.
	var traco := Identidades.traco_nome(String(d["nome"]))
	if traco != "":
		_conteudo.add_child(TelaEstilo.separador())
		_conteudo.add_child(_rotulo(traco, 12, TelaEstilo.TITULO))
		var t := _rotulo(Identidades.traco_texto(String(d["nome"])), 12, TelaEstilo.TEXTO_FRACO)
		t.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		## Sem mínima de 1 px o Label pede a frase inteira numa linha só e o
		## painel estoura a largura antes de decidir quebrar.
		t.custom_minimum_size.x = 1
		t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		_conteudo.add_child(t)

	var habs: Array[String] = []
	for s: TacticalSkill in u.skills:
		habs.append(TelaEstilo.linha_de_habilidade(s))
	_conteudo.add_child(TelaEstilo.separador())
	_conteudo.add_child(_rotulo("Habilidades", 11, TelaEstilo.TEXTO_FRACO))
	var lh := _rotulo("\n".join(habs) if not habs.is_empty() else "nenhuma",
		12, TelaEstilo.TEXTO)
	lh.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	lh.custom_minimum_size.x = 1
	lh.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_conteudo.add_child(lh)

	var bp := int(d.get("bp_parado", 0))
	if bp > 0:
		_conteudo.add_child(TelaEstilo.separador())
		_conteudo.add_child(_rotulo(
			"%d BP guardados neste slot — só se gasta no acampamento." % bp,
			12, TelaEstilo.TEXTO_FRACO))


## Mantém a linha escolhida dentro da janela de rolagem. Com dezesseis no banco
## a décima terceira linha nasce fora da vista, e sem isto a seta para baixo
## movia uma seleção que o jogador não conseguia ver.
func _seguir_selecao() -> void:
	if _rolagem == null or _i < 0 or _i >= _linhas.size():
		return
	_rolagem.ensure_control_visible(_linhas[_i])


## --- Layout ------------------------------------------------------------------

## Só três coisas mudam com o tamanho: a escala das fontes, a margem externa e o
## EIXO do miolo. O resto os containers refazem sozinhos.
func ajustar(tela: Vector2, escala: float) -> void:
	_escala = escala
	_estreito = TelaEstilo.estreito(tela)
	if _margem != null:
		## Margem generosa: a troca é uma janela por cima da batalha, e não uma
		## tela cheia. Em retrato ela encosta mais, porque lá não há folga.
		var mx := int(roundf(maxf(tela.x * (0.04 if _estreito else 0.10), 12.0)))
		var my := int(roundf(maxf(tela.y * (0.04 if _estreito else 0.08), 12.0)))
		_margem.add_theme_constant_override("margin_left", mx)
		_margem.add_theme_constant_override("margin_right", mx)
		_margem.add_theme_constant_override("margin_top", my)
		_margem.add_theme_constant_override("margin_bottom", my)
	if _quadro != null:
		_quadro.add_theme_stylebox_override("panel", TelaEstilo.caixa_escalada(
			TelaEstilo.FUNDO_FICHA, TelaEstilo.BORDA, 1, 12.0, _escala))
	if _detalhe != null:
		_detalhe.add_theme_stylebox_override("panel", TelaEstilo.caixa_escalada(
			TelaEstilo.FUNDO, TelaEstilo.BORDA_FRACA, 1, 10.0, _escala))
	if _coluna != null:
		_coluna.add_theme_constant_override("separation", int(roundf(8.0 * _escala)))
	if _lista != null:
		_lista.add_theme_constant_override("separation", int(roundf(6.0 * _escala)))
	if _rodape != null:
		_rodape.add_theme_constant_override("separation", int(roundf(8.0 * _escala)))
	if _miolo != null:
		## Retrato: lista em cima, detalhe embaixo. Duas colunas numa tela
		## estreita deixariam as duas ilegíveis em vez de uma legível.
		_miolo.vertical = _estreito
		_miolo.add_theme_constant_override("separation", int(roundf(10.0 * _escala)))
	## Em retrato a dica sai: ela é uma linha de teclado, e teclado não é o que
	## se usa numa tela dessa largura — os botões do rodapé continuam lá.
	if _dica != null:
		_dica.visible = not _estreito
	_reescalar(self)
	if visible:
		## As caixas das linhas guardam a margem interna na escala em que
		## nasceram; remontar é mais barato que caçar cada StyleBox.
		_atualizar()


## Reaplica o tamanho de fonte de toda a subárvore. Percorre em vez de guardar
## uma lista porque a lista é remontada a cada `_atualizar` — uma lista guardada
## apontaria para nós já liberados.
func _reescalar(no: Node) -> void:
	var l := no as Label
	if l != null and l.has_meta("tam"):
		l.add_theme_font_size_override("font_size",
			int(roundf(float(l.get_meta("tam")) * _escala)))
	var b := no as Button
	if b != null and b.has_meta("tam"):
		b.add_theme_font_size_override("font_size",
			int(roundf(float(b.get_meta("tam")) * _escala)))
	for f in no.get_children():
		_reescalar(f)


## --- Peças -------------------------------------------------------------------

func _rotulo(txt: String, tam: int, cor: Color) -> Label:
	var l := TelaEstilo.rotulo_hud(txt, int(roundf(float(tam) * _escala)), cor)
	l.set_meta("tam", tam)
	return l


func _elidido(txt: String, tam: int, cor: Color) -> Label:
	var l := TelaEstilo.rotulo_elidido(txt, int(roundf(float(tam) * _escala)), cor)
	l.set_meta("tam", tam)
	return l


func _botao(texto: String, acao: Callable) -> Button:
	var b := TelaEstilo.botao(texto, int(roundf(13.0 * _escala)), acao)
	b.set_meta("tam", 13)
	return b


func _limpar(c: Control) -> void:
	for f in c.get_children():
		c.remove_child(f)
		f.queue_free()


## --- Ações -------------------------------------------------------------------

func _mover(passo: int) -> void:
	if _candidatos.size() <= 1:
		return
	_i = wrapi(_i + passo, 0, _candidatos.size())
	_atualizar()


func _confirmar() -> void:
	var d := _atual()
	if d.is_empty() or not bool(d.get("disponivel", true)):
		return
	fechar()
	confirmado.emit(String(d["nome"]))


func _cancelar() -> void:
	fechar()
	cancelado.emit()


## Roda em `_input` e consome o evento, como as telas cheias: a batalha por
## baixo escuta em `_unhandled_input`, e sem consumir aqui as setas andariam no
## cursor do mapa ao mesmo tempo em que andam nesta lista.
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
		KEY_ENTER, KEY_KP_ENTER, KEY_SPACE: _confirmar()
		KEY_ESCAPE, KEY_BACKSPACE: _cancelar()


## --- Banco falso -------------------------------------------------------------

## Banco de mentira, no formato exato que a mecânica vai entregar.
##
## Existe porque a troca em batalha ainda não tem regra: sem isto, a tela só
## poderia ser conferida depois de a mecânica ficar pronta, e aí os dois
## defeitos apareceriam juntos e misturados. Serve à prova de layout e à
## captura, e some no dia em que `candidatos_para_troca` existir de verdade.
##
## O elenco todo menos os cinco primeiros da ordem — que é a hipótese mais
## provável: quem já está em campo não é candidato a entrar. Dois saem
## indisponíveis de propósito, para o estado apagado ser conferido também.
static func banco_falso(l: PartyLoadout) -> Array:
	var em_campo := 5
	var ids := BuildLibrary.ids()
	var saida: Array = []
	var i := 0
	for n in l.ordem:
		i += 1
		if i <= em_campo:
			continue
		var nome := String(n)
		## Slot e build VARIADOS de propósito. Um banco falso em que todo mundo
		## está no slot 1 com a mesma build deixaria a tela bonita e não provaria
		## nada: o ponto dela é justamente mostrar que cada pessoa entra com uma
		## build diferente, e isso só se confere quando elas diferem.
		var slot := i % PartyLoadout.SLOTS
		var build := String(ids[i % ids.size()])
		## Progresso NOVO, e não o do loadout com a build trocada por cima: um
		## dado falso que escreve no save do jogador contamina toda tela aberta
		## depois dele. Foi o que aconteceu na primeira captura — a preparação
		## saiu mostrando as builds inventadas por este banco.
		var p := CharacterProgress.inicial(nome, l.slot_de(nome, slot).trilha,
			l.nivel, build)
		var u := UnitFactory.do_personagem(nome, build, l.nivel, p, l.arma_de(nome))
		var d := {
			"nome": nome,
			"unidade": u,
			"slot": slot,
			"slot_nome": BuildLibrary.obter(build).nome,
			"bp_parado": p.pontos() if i % 3 == 0 else 0,
			"disponivel": true,
			"motivo": "",
		}
		if i == em_campo + 2:
			u.hp = 0.0
			d["disponivel"] = false
			d["motivo"] = "Caiu nesta batalha."
		elif i == em_campo + 4:
			d["disponivel"] = false
			d["motivo"] = "Já entrou neste turno."
		saida.append(d)
	return saida
