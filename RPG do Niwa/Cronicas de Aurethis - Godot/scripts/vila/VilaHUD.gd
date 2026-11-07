class_name VilaHUD
extends CanvasLayer

## A camada de interface da vila: o nome do lugar, a linha de comandos e a
## caixa de fala.
##
## É deliberadamente magra. A HUD da batalha tem de mostrar HP, turno, fila de
## iniciativa e alcance porque tudo isso é decisão; aqui não se decide nada —
## anda-se e conversa-se. Uma HUD do tamanho da de combate numa praça só
## esconderia a praça.
##
## Fica FORA do SubViewport retrô, como a HUD de batalha: o mundo é desenhado em
## resolução baixa e ampliado, o texto não.

var caixa: CaixaDeDialogo = null
var loja: LojaPainel = null
## O balcao da estalagem. Irmao do da loja: mesma moldura, mesma tecla de sair.
var estalagem: EstalagemPainel = null
## A tela de duas opcoes das missoes secundarias (07/11/2026).
var escolha: EscolhaPainel = null

var _titulo: Label
var _dica: Label
var _rodape: PanelContainer


## Montada no `_init`, e nao no `_ready`.
##
## Quem cria a HUD precisa ligar um sinal da `caixa` na linha seguinte ao
## `add_child`. Com a montagem no `_ready` isso funciona por acaso — so enquanto
## o pai ja estiver na arvore — e devolve `null` calado no dia em que alguem
## montar a vila antes de pendura-la. No `_init` a caixa existe assim que o no
## existe, que e a garantia que o chamador de fato precisa.
func _init() -> void:
	## Acima do SubViewport da vila, e abaixo de nada — não há outra camada.
	layer = 10
	_montar()


func _montar() -> void:
	var raiz := Control.new()
	raiz.set_anchors_preset(Control.PRESET_FULL_RECT)
	raiz.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(raiz)

	## O nome do lugar, no alto e à esquerda. Existe por um motivo prático: o
	## jogador chegou aqui pelo mapa-múndi, onde o povoado era uma palavra numa
	## lista. Sem repetir o nome na chegada, a lista e o lugar viram duas coisas
	## que ele não liga uma à outra.
	var alto := MarginContainer.new()
	alto.set_anchors_preset(Control.PRESET_TOP_WIDE)
	alto.add_theme_constant_override("margin_left", 22)
	alto.add_theme_constant_override("margin_top", 18)
	alto.mouse_filter = Control.MOUSE_FILTER_IGNORE
	raiz.add_child(alto)

	var tarja := PanelContainer.new()
	tarja.add_theme_stylebox_override("panel",
		TelaEstilo.caixa(TelaEstilo.FUNDO_HUD, TelaEstilo.BORDA_FRACA, 1, 10))
	tarja.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	tarja.mouse_filter = Control.MOUSE_FILTER_IGNORE
	alto.add_child(tarja)

	_titulo = TelaEstilo.rotulo_hud("", 20, TelaEstilo.TITULO)
	tarja.add_child(_titulo)

	## A linha de comandos fica embaixo, e some enquanto alguém fala: durante a
	## conversa ela seria a única coisa competindo com o texto por atenção, e o
	## comando que importa naquele instante já está escrito na própria caixa.
	var baixo := MarginContainer.new()
	baixo.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	## Cresce para CIMA a partir da borda de baixo.
	##
	## Sem isto o rodape some, e some em silencio: ancorado embaixo, o
	## `MarginContainer` toma a altura minima dele para BAIXO, ou seja, para
	## fora da tela. Nao ha erro, nao ha aviso, e o no continua `visible = true`
	## — so nao ha um pixel dele no quadro. Foi a primeira captura da vila que
	## mostrou, e e o mesmo tipo de defeito que nenhum teste de estado pega.
	baixo.grow_vertical = Control.GROW_DIRECTION_BEGIN
	baixo.add_theme_constant_override("margin_left", 22)
	baixo.add_theme_constant_override("margin_bottom", 16)
	baixo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	raiz.add_child(baixo)

	_rodape = PanelContainer.new()
	_rodape.add_theme_stylebox_override("panel",
		TelaEstilo.caixa(TelaEstilo.FUNDO_HUD, TelaEstilo.BORDA_FRACA, 1, 8))
	_rodape.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	_rodape.size_flags_vertical = Control.SIZE_SHRINK_END
	_rodape.mouse_filter = Control.MOUSE_FILTER_IGNORE
	baixo.add_child(_rodape)

	_dica = TelaEstilo.rotulo_hud(
		"Setas/WASD andar   ·   Enter falar   ·   Esc sair",
		14, TelaEstilo.TEXTO_FRACO)
	_rodape.add_child(_dica)

	## A caixa entra por último e por cima de tudo o mais desta camada.
	caixa = CaixaDeDialogo.new()
	caixa.name = "CaixaDeDialogo"
	raiz.add_child(caixa)

	loja = LojaPainel.new()
	loja.name = "Loja"
	raiz.add_child(loja)

	estalagem = EstalagemPainel.new()
	estalagem.name = "Estalagem"
	raiz.add_child(estalagem)

	## A escolha das missoes da campanha entra DEPOIS dos outros dois paineis e
	## ANTES da caixa de fala: ela cobre a loja e a estalagem (nunca estao
	## abertas ao mesmo tempo, mas a ordem de desenho nao pode depender disso) e
	## fica por baixo da bolha, que e quem fala por ultimo.
	escolha = EscolhaPainel.new()
	escolha.name = "Escolha"
	raiz.add_child(escolha)


func nomear(texto: String) -> void:
	if _titulo != null:
		_titulo.text = texto


## Diz o que fazer AGORA, e só isso. Trocar a linha inteira em vez de somar
## outra mantém o rodapé com uma altura só — rodapé que cresce empurra o
## cenário e o olho lê como coisa quebrada.
func dizer(texto: String) -> void:
	if _dica != null:
		_dica.text = texto


## O que o rodape esta dizendo agora. Existe para o teste poder LER a tela: a
## dica e a unica coisa que diz ao jogador o que fazer naquele lugar, e conferir
## o texto no rotulo e a unica prova de que ele nao ficou no padrao.
## O nome na tarja de cima, para o teste poder ler a tela junto com a dica.
func nome_escrito() -> String:
	return _titulo.text if _titulo != null else ""


func dica_escrita() -> String:
	return _dica.text if _dica != null else ""


func esconder_dica(v: bool) -> void:
	if _rodape != null:
		_rodape.visible = not v
