class_name EscolhaPainel
extends Control

## Duas opções, e a história muda conforme a que for escolhida.
##
## Entrou em 07/11/2026, e é a peça que faltava para as cinco missões da
## campanha Umbraluna **fecharem**. Até aqui elas abriam e ficavam abertas: a
## escolha estava guardada no save, as falas de conclusão estavam escritas, e
## não havia tela nenhuma por onde escolher.
##
## ## Por que DUAS e não N
##
## Porque o pacote da cliente dá exatamente duas saídas a cada missão —
## `deixar`/`trazer`, `ambas`/`conhecida`, `plantar`/`consumir`,
## `termas`/`ponte`, `guardar`/`destruir`. Um painel genérico de N opções
## aceitaria três, e a primeira missão com três saídas seria escrita sem
## ninguém decidir que agora há três. Duas é o contrato, e o painel recusa
## qualquer outra coisa.
##
## ## A escolha PODE ser cancelada, e isso é decisão
##
## Esc fecha sem escolher, e a missão continua aberta. O contrário — prender o
## jogador até ele decidir — transformaria uma conversa com um morador numa
## armadilha, e a escolha destas missões muda a vila depois: quem quiser
## pensar, volta. O que não se pode é escolher duas vezes, e disso cuida a
## `Campanha.fechar_missao`, que recusa missão que não esteja aberta.

## O jogador escolheu. Quem abriu o painel é que fecha a missão e toca a fala.
signal escolheu(opcao: String)
## Saiu sem escolher.
signal fechou

## A largura MÍNIMA da moldura. A altura NÃO é fixa: o painel cresce com o que
## tem dentro.
##
## A primeira versão fixava as duas (46% x 26% da tela) e a captura mostrou o
## defeito na hora: a moldura ficava com o dobro da altura do conteúdo, o texto
## encostado no topo e um vazio enorme por baixo. Caixa que não acompanha o
## conteúdo parece inacabada mesmo quando o conteúdo está certo — e nenhuma
## cobrança veria isso, porque não há nada errado no estado.
const LARGURA_MINIMA := 620.0

var _coluna: VBoxContainer
var _pergunta: Label
var _linhas: Array[Label] = []
var _ids: Array[String] = []
var _qual := 0


func _init() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	visible = false
	_montar()


func _montar() -> void:
	var fundo := PanelContainer.new()
	fundo.name = "Moldura"
	fundo.add_theme_stylebox_override("panel",
		TelaEstilo.caixa(TelaEstilo.FUNDO_MENU, TelaEstilo.BORDA, 1, 14))
	fundo.set_anchors_preset(Control.PRESET_CENTER)
	fundo.grow_horizontal = Control.GROW_DIRECTION_BOTH
	fundo.grow_vertical = Control.GROW_DIRECTION_BOTH
	fundo.custom_minimum_size = Vector2(LARGURA_MINIMA, 0.0)
	add_child(fundo)

	_coluna = VBoxContainer.new()
	_coluna.add_theme_constant_override("separation", 10)
	fundo.add_child(_coluna)

	_pergunta = TelaEstilo.rotulo("", 17, TelaEstilo.TEXTO)
	_coluna.add_child(_pergunta)
	_coluna.add_child(TelaEstilo.separador())

	for i: int in 2:
		var l := TelaEstilo.rotulo("", 16, TelaEstilo.TEXTO_FRACO)
		_coluna.add_child(l)
		_linhas.append(l)

	_coluna.add_child(TelaEstilo.separador())
	var dica := TelaEstilo.rotulo(
		"Cima e baixo escolhem   ·   Enter confirma   ·   Esc decide depois",
		12, TelaEstilo.APAGADO)
	dica.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_coluna.add_child(dica)


## Abre a escolha. `opcoes` são duas, cada uma `{"id": ..., "texto": ...}`.
##
## Devolve `false` sem abrir nada quando não vierem exatamente duas: painel que
## aceita o número errado de opções mostra uma linha vazia e deixa o jogador
## escolher o nada.
func abrir(pergunta: String, opcoes: Array) -> bool:
	if opcoes.size() != 2:
		push_warning("EscolhaPainel pede DUAS opcoes; vieram %d." % opcoes.size())
		return false
	_ids.clear()
	for i: int in 2:
		var o: Dictionary = opcoes[i]
		_ids.append(String(o.get("id", "")))
		_linhas[i].text = String(o.get("texto", ""))
	if _ids.has(""):
		push_warning("EscolhaPainel: opcao sem id.")
		return false
	_pergunta.text = pergunta
	_qual = 0
	_pintar()
	visible = true
	return true


func aberta() -> bool:
	return visible


func fechar() -> void:
	visible = false


## A tecla, no mesmo contrato da loja e da estalagem: devolve `true` quando
## consumiu. Quem roteia é a `VilaCena`.
func tecla(codigo: int) -> bool:
	match codigo:
		KEY_UP, KEY_W, KEY_LEFT, KEY_A:
			_mover(-1)
		KEY_DOWN, KEY_S, KEY_RIGHT, KEY_D:
			_mover(1)
		KEY_ENTER, KEY_KP_ENTER, KEY_SPACE:
			var id := _ids[_qual]
			fechar()
			escolheu.emit(id)
		KEY_ESCAPE, KEY_BACKSPACE:
			fechar()
			fechou.emit()
		_:
			return false
	return true


func _mover(passo: int) -> void:
	_qual = wrapi(_qual + passo, 0, 2)
	_pintar()


## A linha escolhida ganha a cor forte E o losango. Só a cor não basta: num
## painel de duas linhas com a mesma forma, quem joga de relance não vê qual
## está acesa — e esta tela decide o fim de uma missão.
func _pintar() -> void:
	for i: int in 2:
		var escolhida := i == _qual
		_linhas[i].add_theme_color_override("font_color",
			TelaEstilo.TITULO if escolhida else TelaEstilo.TEXTO_FRACO)
		var texto := _linhas[i].text.trim_prefix("◆ ").trim_prefix("   ")
		_linhas[i].text = ("◆ " if escolhida else "   ") + texto
