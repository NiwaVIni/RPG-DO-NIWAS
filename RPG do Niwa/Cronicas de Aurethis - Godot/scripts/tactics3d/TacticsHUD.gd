class_name TacticsHUD
extends CanvasLayer

## Toda a interface da batalha, montada em código.
##
## Fica em CanvasLayer separada do mundo 3D de propósito: o campo é renderizado
## em resolução baixa para dar o grão de PS1, e a HUD NÃO deve passar por isso.
## Texto pixelado de verdade fica ilegível em tela moderna — o que se quer é a
## FORMA retrô (painel escuro, borda fina, canto reto) com nitidez atual.
##
## Regra de layout: tudo ancorado, nada em pixel fixo. A mesma tela precisa
## servir monitor e celular, e o painel inferior é dimensionado por proporção da
## altura, com teto e piso para não sumir nem engolir o campo.

signal comando_escolhido(id: String)
## Emitido ao navegar o menu, para a cena atualizar a caixa de descricao.
signal selecao_mudou(id: String)
## A troca em campo foi confirmada: `nome` entra no lugar de quem estava. A HUD
## só repassa — quem sabe o que uma troca faz é a batalha.
signal troca_confirmada(nome: String)
## A troca foi cancelada, sem custo nenhum.
signal troca_cancelada()

## A ficha de quem está na vez é uma CAIXA PEQUENA no canto inferior esquerdo,
## e não mais uma faixa de ponta a ponta.
##
## Pedido do cliente em 13/09/2026, com a captura da faixa ao lado da de um jogo
## de referência: a faixa preta cobria a fileira da frente do tabuleiro inteira
## para mostrar meia dúzia de números. A caixa mostra os mesmos números — nome,
## nível, EXP, HP, MP, ATQ, DEF, MOV — no espaço de um retrato, e devolve ao
## jogador o resto da borda de baixo.
##
## Largura em unidades de tela BASE; a altura sai do conteúdo.
const LARGURA_FICHA := 340.0
const LADO_RETRATO := 46.0

## O fundo da caixa é OPACO.
##
## Ela passa por cima do campo 3D, e um fundo translúcido deixa cenário
## aparecendo atrás do número de HP: legível ou não conforme a câmera anda.
const FAIXA_COMBATE := Color(0.035, 0.04, 0.065, 1.0)

## O retrato voltou.
##
## Saiu quando o rodapé era uma tira de texto de ponta a ponta, que uma moldura
## quadrada quebrava em duas. Numa caixa pequena é o contrário: o retrato é o que
## diz de quem é a ficha antes de o olho chegar ao nome.
const RETRATO_NA_FAIXA := true

## O menu de ação fica PRESO ao canto superior direito.
##
## Por um tempo ele nasceu ao lado de quem age. O cliente pediu de volta o canto
## em 13/09/2026: a caixa ao lado do boneco cobria justamente as casas para onde
## ele ia andar ou bater. `false` aqui devolve o menu flutuante — a conta dele
## continua em `lugar_do_menu`, que é também o recuo do canto.
const MENU_NO_CANTO := true

## Folga entre o menu flutuante e a unidade que age, em unidades de tela BASE.
## Só vale com `MENU_NO_CANTO` desligado.
const FOLGA_MENU := 30.0

## Altura reservada à caixa de descrição, que mora logo abaixo do menu, em
## unidades de tela BASE. Reservada mesmo com a caixa escondida, para o menu não
## pular de tamanho no instante em que ela aparece.
const RESERVA_DESCRICAO := 150.0

## Ate quantas letras uma nota de menu conta como PRECO, e nao como motivo.
## Cobre "MP 12", "alc 1", "slot 1", "turno", "banco vazio"; deixa de fora as
## frases que explicam um bloqueio, que sao as que precisam ceder largura.
const NOTA_CURTA := 12

## Largura reservada ao menu, em unidades de tela BASE. E ela que decide onde o
## nome de um comando comprido e elidido, entao nao pode sair do conteudo.
const LARGURA_MENU := 250.0
## Altura de RECUO do menu, em unidades de tela BASE.
##
## A altura de verdade sai do conteudo, e nao daqui: um `Control` nunca fica
## menor que o proprio minimo, entao um numero fixo aqui e uma promessa que o
## menu nao cumpre. Com 240 fixos e nove comandos na lista, o painel crescia
## para baixo por conta propria e cobria a caixa de descricao inteira — e o
## calculo de posicao continuava achando que ele tinha 240. Este valor so vale
## no quadro em que a lista ainda nao foi medida.
const ALTURA_MENU := 240.0

## Paleta e peças: TODAS vêm de `TelaEstilo`. Estes apelidos existem só para o
## corpo do arquivo continuar curto — nenhum valor de cor nasce aqui, senão a
## HUD e as telas de fora do combate voltam a divergir com o tempo.
const FUNDO := TelaEstilo.FUNDO_HUD
const FUNDO_MENU := TelaEstilo.FUNDO_MENU
const BORDA := TelaEstilo.BORDA
const BORDA_FRACA := TelaEstilo.BORDA_FRACA
const TEXTO := TelaEstilo.TEXTO
const TEXTO_FRACO := TelaEstilo.TEXTO_FRACO
const SELECAO := TelaEstilo.SELECAO

const HP_CHEIO := TelaEstilo.HP_CHEIO
const HP_MEIO := TelaEstilo.HP_MEIO
const HP_BAIXO := TelaEstilo.HP_BAIXO
const MP_COR := TelaEstilo.MP_COR
const EXP_COR := TelaEstilo.EXP_COR

## Margem interna do painel, em unidades de tela BASE. Escala junto com a fonte:
## margem fixa num painel que cresce era o que fazia a coluna de ATQ/DEF encostar
## na borda direita em 1080p.
const MARGEM_PAINEL := 8.0
const MARGEM_MOLDURA := 2.0
## Margem do item de menu: a caixa de seleção é fina de propósito, para a lista
## não virar uma pilha de botões gordos.
const MARGEM_ITEM := 6.0

var _raiz: Control = null
var _painel: PanelContainer = null
var _moldura: PanelContainer = null
var _retrato: TextureRect = null
var _nome: Label = null
var _papel: Label = null
## Linha das condições ativas. Fica logo abaixo do papel, dentro da ficha, e
## não num canto próprio: o jogador já olha para cá quando quer saber de quem
## está na vez, e uma segunda área para "estados" seria um segundo lugar para
## esquecer de olhar.
var _condicoes: RichTextLabel = null
var _nivel: Label = null
var _atk: Label = null
var _def: Label = null
## Movimento e alcance. Ficam na ficha porque são os dois números que
## decidem o turno ANTES de qualquer conta de dano: quantas casas eu ando
## e de que distância eu bato.
var _mov: Label = null
var _hp_txt: Label = null
var _mp_txt: Label = null
var _hp_barra: ProgressBar = null
var _mp_barra: ProgressBar = null
## A linha inteira do MP, guardada para sumir junto com a barra.
var _mp_linha: HBoxContainer = null
var _exp_barra: ProgressBar = null
var _exp_txt: Label = null
## Os rótulos fixos ("HP", "MP", "EXP"), guardados para escalar junto: criados
## soltos, eles ficavam em tamanho de 720p numa tela de 1080.
var _rot_hp: Label = null
var _rot_mp: Label = null
var _rot_exp: Label = null

var _menu: PanelContainer = null
var _menu_lista: VBoxContainer = null
var _menu_rolagem: ScrollContainer = null
## Onde, na JANELA, esta quem age agora. `INF` quer dizer "sem ancora": a camera
## ainda nao existe, a unidade esta atras da camera, ou a tela e estreita demais
## para uma caixa flutuante. Nesse caso o menu volta ao canto superior direito,
## que e o unico lugar que cabe sempre.
var _ancora_menu := Vector2.INF
## Medidas do ultimo `_ajustar`, guardadas porque o menu se reposiciona sozinho
## a cada quadro enquanto a camera assenta, e recalcular tudo isso ali seria
## refazer o layout inteiro sessenta vezes por segundo.
var _tela := Vector2.ZERO
var _margem := 14.0
## O que o menu nao pode invadir embaixo: a caixa de status, quando as duas
## colunas se cruzam (tela estreita). Em tela larga e zero — o menu mora na
## direita e a caixa na esquerda.
var _zona_baixa := 0.0
## Onde menu e ficha ficaram na ultima conta, em coordenada da janela. Guardados
## para a descricao sentar embaixo do menu e para o teste cobrar o lugar sem
## precisar de janela aberta.
var _retangulo_menu := Rect2()
var _retangulo_ficha := Rect2()
var _itens: Array = []
var _selecao := 0

var _descricao: PanelContainer = null
var _descricao_titulo: Label = null
var _descricao_texto: Label = null
var _descricao_custo: Label = null

## Cortina que escurece a batalha atras da ficha. Sem ela, o campo continua
## disputando atencao com a tela que o jogador acabou de abrir.
var _cortina: ColorRect = null
var _status: StatusPanel = null
## Substituição de quem está em campo, aberta por cima da batalha. Mora aqui, e
## não na cena, porque é interface: a cena só entrega a lista e recebe o nome.
var _troca: TrocaEmCampo = null
var _aviso: Label = null
var _faixa: Label = null
## Altura de repouso da faixa de turno, guardada pelo layout para a animação de
## entrada ter de onde partir sem se acumular.
var _faixa_repouso := 0.0
var _dica: Label = null

var _escala := 1.0
## Linha de ATQ/DEF, embaixo da EXP.
var _col_stats: HBoxContainer = null
var _col_identidade: VBoxContainer = null
var _estreito := false


func _ready() -> void:
	layer = 10
	_montar()
	get_viewport().size_changed.connect(_ajustar)
	_ajustar()


## --- Estilos ---

## Painel retrô: canto reto, borda fina clara, fundo escuro translúcido. Passa
## por `TelaEstilo` para o desenho da caixa existir num lugar só.
func _caixa(fundo: Color, borda: Color, largura := 1, margem := MARGEM_PAINEL) -> StyleBoxFlat:
	return TelaEstilo.caixa_escalada(fundo, borda, largura, margem, _escala)


func _rotulo(texto: String, tamanho: int, cor: Color) -> Label:
	return TelaEstilo.rotulo_hud(texto, tamanho, cor)


func _barra(cor: Color, altura: int) -> ProgressBar:
	return TelaEstilo.barra(cor, altura)


## --- Montagem ---

func _montar() -> void:
	_raiz = Control.new()
	_raiz.set_anchors_preset(Control.PRESET_FULL_RECT)
	_raiz.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_raiz)

	_montar_painel()
	_montar_menu()
	_montar_descricao()

	_cortina = ColorRect.new()
	_cortina.color = Color(0.02, 0.02, 0.04, 0.62)
	_cortina.set_anchors_preset(Control.PRESET_FULL_RECT)
	_cortina.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_cortina.visible = false
	_raiz.add_child(_cortina)

	_status = StatusPanel.new()
	_raiz.add_child(_status)

	_troca = TrocaEmCampo.new()
	_troca.name = "Troca"
	_raiz.add_child(_troca)
	## Confirmada ou cancelada, o que estava por baixo volta antes de o aviso
	## subir: sem isto, uma troca recusada pela mecânica deixava o jogador com
	## a batalha sem menu nenhum na tela.
	_troca.confirmado.connect(func(nome: String) -> void:
		_restaurar_apos_troca()
		troca_confirmada.emit(nome))
	_troca.cancelado.connect(_ao_cancelar_troca)

	_montar_avisos()


## O painel de rodapé, inteiro em container aninhado.
##
## Toda a repartição de espaço é `size_flags` + `stretch_ratio`; nada aqui
## recebe `position` nem `size`. O único número em pixel que sobra é a ALTURA
## do painel, e ela é escrita em `offset_*` do próprio painel, que é filho de um
## `Control` cru e não de um `Container` — que é onde âncora ainda vale.
func _montar_painel() -> void:
	_painel = PanelContainer.new()
	_painel.add_theme_stylebox_override("panel", _caixa(FAIXA_COMBATE, BORDA))
	## Presa ao canto inferior ESQUERDO, crescendo para cima e para a direita.
	## A altura sai do conteúdo: uma linha de condição a mais empurra a caixa
	## para dentro da tela, nunca pela borda de baixo — foi o que cortou o
	## retrato inteiro em 1280x720 quando a direção era a padrão.
	_painel.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	_painel.grow_horizontal = Control.GROW_DIRECTION_END
	_painel.grow_vertical = Control.GROW_DIRECTION_BEGIN
	_painel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_raiz.add_child(_painel)

	var linha := HBoxContainer.new()
	linha.name = "Linha"
	linha.add_theme_constant_override("separation", 8)
	_painel.add_child(linha)

	## Retrato, com moldura própria, preso ao topo da caixa.
	_moldura = PanelContainer.new()
	_moldura.add_theme_stylebox_override("panel",
		_caixa(TelaEstilo.FUNDO_MOLDURA, BORDA_FRACA, 1, MARGEM_MOLDURA))
	_moldura.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	_moldura.visible = RETRATO_NA_FAIXA
	linha.add_child(_moldura)
	_retrato = TextureRect.new()
	_retrato.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_retrato.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	## Nearest: o retrato é desenhado em 40px e precisa subir com pixel duro.
	_retrato.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_moldura.add_child(_retrato)

	## Coluna da esquerda: QUEM é. Nome, nível e papel, EXP, ataque e defesa.
	var col1 := VBoxContainer.new()
	col1.add_theme_constant_override("separation", 1)
	col1.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	col1.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	linha.add_child(col1)
	_col_identidade = col1

	## Elidido, e não cortado nem quebrado: um Label comum informa o texto
	## inteiro como largura mínima, e um nome comprido empurrava a coluna de HP
	## para fora da caixa em vez de ser encurtado. O nome inteiro fica no
	## tooltip.
	_nome = TelaEstilo.rotulo_elidido("—", 17, TelaEstilo.TITULO)
	col1.add_child(_nome)

	var linha_nivel := HBoxContainer.new()
	linha_nivel.add_theme_constant_override("separation", 6)
	col1.add_child(linha_nivel)
	_nivel = _rotulo("Nv 1", 13, TEXTO)
	linha_nivel.add_child(_nivel)
	_papel = TelaEstilo.rotulo_elidido("", 12, TEXTO_FRACO)
	linha_nivel.add_child(_papel)

	_condicoes = RichTextLabel.new()
	_condicoes.bbcode_enabled = true
	_condicoes.fit_content = true
	_condicoes.scroll_active = false
	_condicoes.autowrap_mode = TextServer.AUTOWRAP_OFF
	_condicoes.custom_minimum_size = Vector2(0, 14)
	_condicoes.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_condicoes.visible = false
	col1.add_child(_condicoes)

	## EXP em uma linha só: rótulo, barra fina e o número. A barra centra na
	## altura do texto, senão ela gruda no topo da linha e parece desalinhada.
	var linha_exp := HBoxContainer.new()
	linha_exp.add_theme_constant_override("separation", 5)
	col1.add_child(linha_exp)
	_rot_exp = _rotulo("EXP", 11, TEXTO_FRACO)
	linha_exp.add_child(_rot_exp)
	_exp_barra = _barra(EXP_COR, 5)
	_exp_barra.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	linha_exp.add_child(_exp_barra)
	_exp_txt = _rotulo("", 11, TEXTO_FRACO)
	linha_exp.add_child(_exp_txt)

	## ATQ, DEF, MOV e ALC saem da ficha da BATALHA (cliente, 24/09/2026): ele não
	## quer esses números na tela enquanto joga. Os rótulos continuam montados e
	## atualizados — a ficha é a mesma em outras telas, e apagar as linhas espalharia
	## `if` por todo o painel —, só não aparecem aqui.
	_col_stats = HBoxContainer.new()
	_col_stats.add_theme_constant_override("separation", 10)
	col1.add_child(_col_stats)
	_col_stats.visible = false
	_atk = _rotulo("ATQ —", 13, TEXTO)
	_col_stats.add_child(_atk)
	_def = _rotulo("DEF —", 13, TEXTO)
	_col_stats.add_child(_def)

	## Coluna da direita: HP e MP, o que se olha o tempo todo. Número em cima da
	## barra, e o movimento embaixo, que é o terceiro número que decide o turno.
	var col2 := VBoxContainer.new()
	col2.add_theme_constant_override("separation", 1)
	col2.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	col2.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	linha.add_child(col2)

	var l_hp := HBoxContainer.new()
	col2.add_child(l_hp)
	_rot_hp = _rotulo("HP", 12, TEXTO_FRACO)
	l_hp.add_child(_rot_hp)
	_hp_txt = _rotulo("0/0", 13, TEXTO)
	_hp_txt.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_hp_txt.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	l_hp.add_child(_hp_txt)
	_hp_barra = _barra(HP_CHEIO, 8)
	col2.add_child(_hp_barra)

	_mp_linha = HBoxContainer.new()
	var l_mp := _mp_linha
	col2.add_child(l_mp)
	_rot_mp = _rotulo("MP", 12, TEXTO_FRACO)
	l_mp.add_child(_rot_mp)
	_mp_txt = _rotulo("0/0", 13, TEXTO)
	_mp_txt.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_mp_txt.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	l_mp.add_child(_mp_txt)
	_mp_barra = _barra(MP_COR, 6)
	col2.add_child(_mp_barra)

	_mov = _rotulo("MOV —", 12, TelaEstilo.MOV_COR)
	_mov.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	## Fora da tela de batalha pelo mesmo motivo do ATQ/DEF acima.
	_mov.visible = false
	col2.add_child(_mov)


func _montar_menu() -> void:
	_menu = PanelContainer.new()
	_menu.add_theme_stylebox_override("panel", _caixa(FUNDO_MENU, BORDA))
	_menu.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	## Cresce para a ESQUERDA. Sem isto, um item de texto mais longo que a largura
	## reservada empurra o painel para fora da tela e o custo em MP fica cortado —
	## que foi exatamente o que aconteceu na primeira montagem.
	_menu.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	_menu.grow_vertical = Control.GROW_DIRECTION_END
	_menu.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_menu.visible = false
	_raiz.add_child(_menu)

	## A lista mora DENTRO de uma rolagem, e nao direto no painel.
	##
	## Enquanto todo mundo tinha cinco tecnicas, o menu tinha nove linhas e
	## cabia com folga. As dezesseis invocacoes do Lucca levam o menu a vinte e
	## tres linhas — pela medida da captura, 55px por linha, quase 1300px de
	## altura numa tela de 1080. Sem rolagem o painel simplesmente passava por
	## baixo da caixa de descricao, e as ultimas invocacoes, que sao as caras,
	## eram as que sumiam.
	_menu_rolagem = ScrollContainer.new()
	_menu_rolagem.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_menu_rolagem.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_menu.add_child(_menu_rolagem)

	_menu_lista = VBoxContainer.new()
	_menu_lista.add_theme_constant_override("separation", 2)
	## Sem o FILL horizontal a linha encolhe para o texto e a nota de MP deixa
	## de encostar na borda direita do painel.
	_menu_lista.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_menu_rolagem.add_child(_menu_lista)


func _montar_descricao() -> void:
	_descricao = PanelContainer.new()
	_descricao.add_theme_stylebox_override("panel", _caixa(FUNDO, BORDA_FRACA))
	## Mora logo ABAIXO do menu, na mesma coluna do canto direito, e não mais numa
	## faixa de ponta a ponta sobre o rodapé: a faixa cobria o tabuleiro inteiro
	## na altura em que as unidades da frente pisam. Cresce para baixo, a partir
	## do fim do menu; a largura é a do menu.
	_descricao.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	_descricao.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	_descricao.grow_vertical = Control.GROW_DIRECTION_END
	_descricao.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_descricao.visible = false
	_raiz.add_child(_descricao)

	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 2)
	_descricao.add_child(v)

	## Título e custo em linhas separadas. Lado a lado, na coluna estreita do
	## canto, o custo comia a largura e o nome da habilidade saía cortado
	## ("Estoca" no lugar de "Estocada Sombria") — nome errado na tela.
	var topo := VBoxContainer.new()
	topo.add_theme_constant_override("separation", 0)
	v.add_child(topo)
	## O título é quem cede espaço se a linha não couber; o custo em MP é curto e
	## é a informação que não pode ser cortada — sem ele o jogador escolhe uma
	## habilidade que não tem como pagar.
	_descricao_titulo = TelaEstilo.rotulo_elidido("", 18, TEXTO)
	topo.add_child(_descricao_titulo)
	_descricao_custo = _rotulo("", 14, Color(0.55, 0.80, 0.95))
	topo.add_child(_descricao_custo)

	_descricao_texto = _rotulo("", 14, TEXTO_FRACO)
	_descricao_texto.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	## Duas travas, e as duas são necessárias.
	##
	## A mínima de 1 px de largura impede o Label de pedir a frase inteira numa
	## linha só — sem ela a caixa estoura a tela pela direita antes de decidir
	## quebrar. Mas largura mínima de 1 px faz o Label calcular a ALTURA mínima
	## como se coubesse uma letra por linha, e a caixa passou a estourar a tela
	## por cima, com mil e quatrocentos pixels de altura. `max_lines_visible`
	## fecha o outro lado: a descrição tem teto de três linhas, o que sobra vira
	## reticências, e a caixa volta a ter altura previsível.
	_descricao_texto.custom_minimum_size.x = 1
	## Cinco linhas, e não três: na coluna do canto a caixa é estreita, e a
	## mesma frase ocupa mais linhas do que ocupava na faixa larga.
	_descricao_texto.max_lines_visible = 5
	_descricao_texto.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	_descricao_texto.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.add_child(_descricao_texto)


func _montar_avisos() -> void:
	## Faixa de turno, no topo.
	_faixa = _rotulo("", 20, TEXTO)
	_faixa.set_anchors_preset(Control.PRESET_CENTER_TOP)
	_faixa.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_faixa.modulate.a = 0.0
	_raiz.add_child(_faixa)

	## Aviso grande, no meio da tela. Fica acima do centro para não cobrir a
	## unidade que costuma estar enquadrada bem no meio.
	_aviso = _rotulo("", 40, TEXTO)
	_aviso.set_anchors_preset(Control.PRESET_CENTER)
	_aviso.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_aviso.modulate.a = 0.0
	_raiz.add_child(_aviso)

	## Dica de controles, discreta, no canto.
	_dica = _rotulo("", 13, TEXTO_FRACO)
	_dica.set_anchors_preset(Control.PRESET_TOP_LEFT)
	_raiz.add_child(_dica)


## --- Responsividade ---

## Reposiciona tudo em função do tamanho atual da janela. Chamado no início e a
## cada redimensionamento, o que cobre desktop e celular com o mesmo código.
func _ajustar() -> void:
	ajustar_para(get_viewport().get_visible_rect().size)


## O mesmo layout para uma tela dada. Público para o teste medir numa tela de
## verdade: em modo headless a janela tem 64 px e nada ali quer dizer nada.
func ajustar_para(tela: Vector2) -> void:
	if tela.x <= 0.0:
		return
	## Escala tipográfica presa à altura, com teto: em tela larga e baixa o texto
	## não pode crescer até engolir o campo.
	## A escala sai da MENOR dimensao. Amarrar so na altura fazia a interface
	## crescer numa tela estreita e alta, que e o oposto do necessario — foi o que
	## quebrou o retrato de celular na primeira montagem.
	_escala = TelaEstilo.escala_de(tela)
	## Retrato ou janela muito estreita: muda o arranjo, nao so o tamanho. O
	## limiar é o MESMO de todas as telas (ver `TelaEstilo.estreito`), senão
	## existem larguras em que metade da interface está num arranjo e metade no
	## outro.
	_estreito = TelaEstilo.estreito(tela)
	_dica.visible = not _estreito
	var margem := roundf(14.0 * _escala)
	_reestilizar()
	## Fontes ANTES de medir a caixa: a altura dela sai do conteúdo, e medida com
	## as fontes da escala anterior ela mentiria por um quadro inteiro.
	_escalar_fontes()

	## A caixa de status: largura pela escala, com teto na tela; altura pelo
	## conteúdo. Os deslocamentos de cima e de baixo são o MESMO número de
	## propósito — a caixa tem altura zero reservada e cresce para cima até o
	## mínimo dela, que é exatamente o que o conteúdo pede.
	var largura := minf(roundf(LARGURA_FICHA * _escala), tela.x - margem * 2.0)
	var lado_retrato := roundf(LADO_RETRATO * _escala)
	if _retrato:
		_retrato.custom_minimum_size = Vector2(lado_retrato, lado_retrato)
	_hp_barra.custom_minimum_size.y = maxf(4.0, roundf(8.0 * _escala))
	_mp_barra.custom_minimum_size.y = maxf(3.0, roundf(6.0 * _escala))
	_exp_barra.custom_minimum_size.y = maxf(3.0, roundf(5.0 * _escala))
	_painel.offset_left = margem
	_painel.offset_right = margem + largura
	_painel.offset_bottom = -margem
	_painel.offset_top = -margem
	var alt_ficha := _painel.get_combined_minimum_size().y
	_retangulo_ficha = Rect2(margem, tela.y - margem - alt_ficha, largura, alt_ficha)

	## O menu vem por ULTIMO. Ele so precisa desviar da caixa de status quando as
	## duas colunas se cruzam na horizontal, o que so acontece em tela estreita.
	_tela = tela
	_margem = margem
	var largura_menu := minf(roundf(LARGURA_MENU * _escala), tela.x * 0.5)
	var cruzam := _retangulo_ficha.end.x > tela.x - margem - largura_menu
	_zona_baixa = (alt_ficha + margem) if cruzam else 0.0
	_posicionar_menu()

	_faixa.offset_top = margem * 1.6
	_faixa.offset_left = -tela.x * 0.5
	_faixa.offset_right = tela.x * 0.5
	_faixa_repouso = _faixa.position.y

	_aviso.offset_left = -tela.x * 0.5
	_aviso.offset_right = tela.x * 0.5
	_aviso.offset_top = -tela.y * 0.30
	_aviso.offset_bottom = -tela.y * 0.30 + 60.0

	_dica.offset_left = margem
	_dica.offset_top = margem

	if _status:
		_status.ajustar(tela, _escala)
	if _troca:
		_troca.ajustar(tela, _escala)
	_escalar_fontes()


## Reaplica as caixas na escala corrente.
##
## A margem interna do painel é parte do estilo, e estilo em Godot é um recurso
## imutável do ponto de vista do container: mudar a escala exige recriar o
## `StyleBox`, senão o painel cresce e a margem continua a mesma — que é o que
## fazia o texto de ATQ/DEF encostar na borda direita em 1080p.
func _reestilizar() -> void:
	if _painel:
		## Com borda clara: como caixa solta sobre o campo, e não mais faixa
		## encostada nas bordas da tela, é a linha que a separa do cenário.
		_painel.add_theme_stylebox_override("panel",
			_caixa(FAIXA_COMBATE, BORDA))
	if _moldura:
		_moldura.add_theme_stylebox_override("panel",
			_caixa(TelaEstilo.FUNDO_MOLDURA, BORDA_FRACA, 1, MARGEM_MOLDURA))
	if _menu:
		_menu.add_theme_stylebox_override("panel", _caixa(FUNDO_MENU, BORDA))
	if _descricao:
		_descricao.add_theme_stylebox_override("panel", _caixa(FUNDO, BORDA_FRACA))
	var linha := _painel.get_node_or_null("Linha") as HBoxContainer
	if linha:
		linha.add_theme_constant_override("separation", int(roundf(8.0 * _escala)))
	_pintar_selecao()


## Reaplica os tamanhos de fonte na escala corrente. Os valores base são os
## mesmos usados na montagem — mantidos aqui em tabela para não haver dois
## lugares dizendo coisas diferentes sobre o mesmo rótulo.
func _escalar_fontes() -> void:
	var tabela := {
		_nome: 17, _papel: 12, _nivel: 13, _exp_txt: 11, _rot_exp: 11,
		_hp_txt: 13, _mp_txt: 13, _rot_hp: 12, _rot_mp: 12,
		_atk: 13, _def: 13, _mov: 12,
		_descricao_titulo: 17, _descricao_texto: 13, _descricao_custo: 13,
		_faixa: 20, _aviso: 40, _dica: 13,
	}
	for l in tabela.keys():
		if l != null:
			l.add_theme_font_size_override("font_size", int(roundf(float(tabela[l]) * _escala)))
	for item in _itens:
		var l: Label = item.get("rotulo", null)
		if l != null:
			l.add_theme_font_size_override("font_size", int(roundf(17.0 * _escala)))


## --- Painel de status ---

func mostrar_unidade(u: TacticalUnit) -> void:
	if u == null:
		return
	_retrato.texture = SpriteFactory.retrato(u)
	_nome.text = u.unit_name
	## O tooltip acompanha: `rotulo_elidido` só o preenche na montagem, com "—".
	_nome.tooltip_text = u.unit_name
	_papel.text = u.role_name
	_papel.tooltip_text = u.role_name
	_escrever_condicoes(u)
	_nivel.text = "Nv %d" % u.level
	_atk.text = "ATQ %d" % int(u.atk)
	_def.text = "DEF %d" % int(u.def)
	_mov.text = "MOV %d · ALC %d" % [u.move_range, u.attack_range]

	_hp_txt.text = "%d/%d" % [int(ceilf(u.hp)), int(u.max_hp)]
	_hp_barra.value = u.hp_ratio()
	_cor_da_barra(_hp_barra, _cor_hp(u.hp_ratio()))

	## Quem não tem MP não ganha barra vazia: barra zerada parece defeito, e
	## metade do bestiário simplesmente não conjura.
	var tem_mp := u.max_mp > 0.0
	_mp_barra.visible = tem_mp
	_mp_linha.visible = tem_mp
	if tem_mp:
		_mp_txt.text = "%d/%d" % [int(ceilf(u.mp)), int(u.max_mp)]
		_mp_barra.value = u.mp_ratio()

	## Inimigo não tem barra de EXP: ele não sobe de nível.
	if u.is_ally:
		_rot_exp.visible = true
		_exp_barra.visible = true
		_exp_barra.value = u.exp_ratio()
		_exp_txt.text = "%d/%d" % [u.exp_no_nivel(), u.exp_do_nivel()]
	else:
		_rot_exp.visible = false
		_exp_barra.visible = false
		_exp_txt.text = "inimigo"


## Nome e turnos de cada condição, na cor dela.
##
## Texto e não ícone, e é escolha: seis condições em quadradinhos de doze pixels
## viram seis borrões coloridos que o jogador decora ou ignora. O nome escrito
## custa uma linha e não precisa ser aprendido. O contador vai junto porque
## "Veneno" sem prazo não ajuda a decidir se vale curar agora ou aguentar.
func _escrever_condicoes(u: TacticalUnit) -> void:
	if _condicoes == null:
		return
	if u.condicoes.is_empty():
		_condicoes.visible = false
		_condicoes.text = ""
		return
	var partes: Array[String] = []
	for a: Condicoes.Ativa in u.condicoes:
		partes.append("[color=#%s]%s %d[/color]" % [
			Condicoes.cor_de(a.id).to_html(false), Condicoes.nome_de(a.id), a.turnos])
	_condicoes.text = "  ".join(partes)
	_condicoes.visible = true


static func _cor_hp(r: float) -> Color:
	return TelaEstilo.cor_hp(r)


func _cor_da_barra(b: ProgressBar, cor: Color) -> void:
	TelaEstilo.pintar_barra(b, cor)


## --- Menu ---

## Onde nasce o canto superior esquerdo do menu de acao.
##
## Funcao PURA de propósito, e estatica: a colocacao do menu e a unica parte
## disto que da para errar em silencio — uma caixa meio enfiada atras da faixa
## preta, ou meio fora da tela, continua com estado perfeito e so aparece em
## captura. Sendo pura, o teste cobra as tres garantias sem abrir janela:
## cabe na tela, nao invade a faixa, e troca de lado quando nao ha espaco.
##
## `ancora` e o ponto da JANELA onde esta quem age. Nao-finita quer dizer "sem
## ancora", e ai o menu volta ao canto superior direito.
static func lugar_do_menu(ancora: Vector2, tamanho: Vector2, tela: Vector2,
		margem: float, reservado_baixo: float, folga: float) -> Vector2:
	var dir := tela.x - margem
	## `reservado_baixo` e a faixa de status MAIS a caixa de descricao. As duas,
	## e nao so a faixa: a descricao diz o que a habilidade selecionada faz, e um
	## menu por cima dela obriga o jogador a escolher primeiro e ler depois.
	var baixo := tela.y - reservado_baixo - margem
	if not (is_finite(ancora.x) and is_finite(ancora.y)):
		return Vector2(dir - tamanho.x, margem)

	## Primeira tentativa: a direita de quem age, que e o lado que a referencia
	## usa. Se nao couber, vai para a esquerda — e nunca por cima do boneco.
	var x := ancora.x + folga
	if x + tamanho.x > dir:
		x = ancora.x - folga - tamanho.x
	## O `maxf` no teto do clamp existe para tela menor que o menu: sem ele o
	## limite inferior passaria o superior e `clampf` devolveria o valor errado.
	x = clampf(x, margem, maxf(margem, dir - tamanho.x))

	## Centrado na altura da unidade: e o que faz a caixa ler como "deste aqui",
	## e nao como um painel que por acaso esta perto.
	var y := ancora.y - tamanho.y * 0.5
	y = clampf(y, margem, maxf(margem, baixo - tamanho.y))
	return Vector2(x, y)


## Cola o menu em quem age. `pos` e coordenada da JANELA, nao do SubViewport —
## quem converte e a cena, que e quem tem a camera.
func ancorar_menu(pos: Vector2) -> void:
	_ancora_menu = pos
	_posicionar_menu()


## Solta o menu de volta ao canto. Chamado quando nao ha para onde projetar:
## sem camera, ou com a unidade atras dela.
func desancorar_menu() -> void:
	if _ancora_menu == Vector2.INF:
		return
	_ancora_menu = Vector2.INF
	_posicionar_menu()


func _posicionar_menu() -> void:
	if _menu == null or _tela.x <= 0.0:
		return
	## O menu nunca passa de metade da largura da tela: em celular ele cobria o
	## campo inteiro e o jogador escolhia comando sem ver o tabuleiro.
	##
	## A ALTURA vem do conteudo ja medido. Ver o comentario de `ALTURA_MENU`:
	## reservar altura fixa nao encolhe o painel, so faz o calculo mentir sobre
	## onde ele termina. No primeiro quadro depois de `abrir_menu` a lista ainda
	## nao foi medida e o minimo volta zero — dai o recuo.
	## A medida vem da LISTA, e nao do painel: com a rolagem no meio, o minimo
	## do painel nao cresce mais com o conteudo — ele ficaria travado na altura
	## de uma linha e todo menu sairia do tamanho de um botao.
	var recheio := _menu.get_theme_stylebox("panel").get_minimum_size()
	var conteudo := _menu_lista.get_combined_minimum_size()
	## E o TETO: o que sobra da tela depois da faixa de baixo (rodape mais
	## descricao). Passar disso nao mostra mais nada, so desenha por baixo.
	## A caixa de descricao mora embaixo do menu e entra na conta sempre, aberta
	## ou nao, para o menu nao mudar de altura quando ela aparece.
	var teto := maxf(_tela.y - _zona_baixa - _margem * 2.5
		- roundf(RESERVA_DESCRICAO * _escala), roundf(ALTURA_MENU * _escala))
	var tamanho := Vector2(
		minf(roundf(LARGURA_MENU * _escala), _tela.x * 0.5),
		roundf(maxf(recheio.y, ALTURA_MENU * _escala)) if conteudo.y <= 0.0
			else roundf(minf(conteudo.y + recheio.y, teto)))
	## Tela estreita nao ganha caixa flutuante. Em retrato de celular o campo
	## util e uma tira, e uma caixa ao lado do boneco cobriria o tabuleiro
	## inteiro — ali o canto continua sendo o lugar menos ruim.
	var ancora := Vector2.INF if (_estreito or MENU_NO_CANTO) else _ancora_menu
	var canto := lugar_do_menu(ancora, tamanho, _tela, _margem, _zona_baixa,
		roundf(FOLGA_MENU * _escala))
	## As ancoras do `_menu` sao TOP_RIGHT: os deslocamentos horizontais contam
	## a partir da borda DIREITA da tela, e por isso levam o `- _tela.x`.
	_menu.offset_left = canto.x - _tela.x
	_menu.offset_right = canto.x + tamanho.x - _tela.x
	_menu.offset_top = canto.y
	_menu.offset_bottom = canto.y + tamanho.y
	## Conteudo mais largo que o reservado cresce para o lado em que ha tela.
	## Fixo em BEGIN, um menu na metade esquerda transbordava para fora pela
	## esquerda em vez de usar o campo vazio a direita dele.
	_menu.grow_horizontal = (Control.GROW_DIRECTION_END
		if canto.x + tamanho.x * 0.5 < _tela.x * 0.5
		else Control.GROW_DIRECTION_BEGIN)
	_retangulo_menu = Rect2(canto, tamanho)
	_posicionar_descricao()


## A descricao senta logo abaixo do menu, com a largura dele. Sem menu aberto
## (na mira, por exemplo) ela sobe para o topo do canto, que e onde o olho ja
## esta acostumado a procurar.
func _posicionar_descricao() -> void:
	if _descricao == null or _tela.x <= 0.0:
		return
	var largura := _retangulo_menu.size.x
	if largura <= 0.0:
		largura = minf(roundf(LARGURA_MENU * _escala), _tela.x * 0.5)
	var topo := _margem
	if _menu != null and _menu.visible and _retangulo_menu.size.y > 0.0:
		topo = _retangulo_menu.end.y + roundf(_margem * 0.5)
	## Ancoras TOP_RIGHT: o horizontal conta a partir da borda direita.
	_descricao.offset_right = -_margem
	_descricao.offset_left = -_margem - largura
	_descricao.offset_top = topo
	_descricao.offset_bottom = topo


## Onde o menu ficou na ultima conta, em coordenada da janela.
func retangulo_do_menu() -> Rect2:
	return _retangulo_menu


## Onde a caixa de status ficou na ultima conta, em coordenada da janela.
func retangulo_da_ficha() -> Rect2:
	return _retangulo_ficha


func margem() -> float:
	return _margem


## `itens` = [{id, texto, ativo(bool), nota(String)}]. A cena decide o que entra;
## o HUD só desenha e navega.
func abrir_menu(itens: Array) -> void:
	_itens.clear()
	for filho in _menu_lista.get_children():
		filho.queue_free()

	for d in itens:
		var linha := PanelContainer.new()
		linha.add_theme_stylebox_override("panel",
			_caixa(Color(0, 0, 0, 0), Color(0, 0, 0, 0), 0, MARGEM_ITEM))
		var h := HBoxContainer.new()
		h.add_theme_constant_override("separation", 10)
		linha.add_child(h)

		var ativo := bool(d.get("ativo", true))
		## O nome do comando é quem elide; a nota (custo em MP, recarga) é curta e
		## precisa sobreviver inteira, senão o menu deixa de dizer o preço.
		var l := TelaEstilo.rotulo_elidido(String(d["texto"]), 17,
			TEXTO if ativo else TelaEstilo.APAGADO)
		h.add_child(l)

		var nota := String(d.get("nota", ""))
		if nota != "":
			var cor_nota := TEXTO_FRACO if ativo else TelaEstilo.APAGADO_FRACO
			## Nota curta pede a largura inteira dela; nota longa cede.
			##
			## As duas regras existem por defeitos opostos. Pedindo sempre a
			## largura inteira, "Custa o turno de Alan." comia o menu todo e o
			## nome do comando encolhia ate "Tr" — item mudo. Mas cedendo sempre,
			## por proporcao fixa, "MP 9" passava a reservar um terco do painel
			## que nao usa, e quem encolhia era "Estocada Sombria". A nota curta e
			## um PRECO e cabe; a longa e um MOTIVO, e motivo tem a caixa de
			## descricao logo abaixo para ser lido inteiro.
			var n: Label
			if nota.length() <= NOTA_CURTA:
				n = _rotulo(nota, 13, cor_nota)
			else:
				n = TelaEstilo.rotulo_elidido(nota, 13, cor_nota)
				n.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
				n.size_flags_stretch_ratio = 0.5
			h.add_child(n)

		_menu_lista.add_child(linha)
		_itens.append({"id": String(d["id"]), "ativo": ativo, "linha": linha, "rotulo": l})

	_selecao = 0
	_garantir_selecao_valida(1)
	_menu.visible = true
	_pintar_selecao()
	_escalar_fontes()
	## Remedir DEPOIS de montar a lista, e nao so no proximo redimensionamento.
	##
	## Antes da rolagem isto nao fazia falta: o painel era pai direto da lista e
	## crescia sozinho com ela, e o tamanho calculado aqui era um piso. Com a
	## rolagem no meio o painel nao cresce mais — o que este calculo disser e o
	## que se ve. Sem esta chamada todo menu abria com a altura de reserva e
	## mostrava quatro linhas, tivesse ele nove ou vinte e tres.
	_posicionar_menu()
	selecao_mudou.emit(item_selecionado())


func fechar_menu() -> void:
	_menu.visible = false
	_posicionar_descricao()


func menu_aberto() -> bool:
	return _menu.visible


func mover_selecao(passo: int) -> void:
	if _itens.is_empty():
		return
	_selecao = wrapi(_selecao + passo, 0, _itens.size())
	_garantir_selecao_valida(1 if passo >= 0 else -1)
	_pintar_selecao()
	selecao_mudou.emit(item_selecionado())


## Pula os itens desativados. Se TODOS estiverem desativados, para em vez de
## girar para sempre — situação rara mas que travaria o jogo.
func _garantir_selecao_valida(sentido: int) -> void:
	for _i in range(_itens.size()):
		if bool(_itens[_selecao]["ativo"]):
			return
		_selecao = wrapi(_selecao + sentido, 0, _itens.size())


func _pintar_selecao() -> void:
	for i in range(_itens.size()):
		var linha: PanelContainer = _itens[i]["linha"]
		var marcado := i == _selecao
		linha.add_theme_stylebox_override("panel",
			_caixa(SELECAO if marcado else Color(0, 0, 0, 0),
				   BORDA if marcado else Color(0, 0, 0, 0),
				   1 if marcado else 0, MARGEM_ITEM))
		## Sem isto a barra de selecao desce para fora da janela de rolagem e o
		## jogador passa a escolher no escuro: o menu nao mexe e o nome
		## selecionado esta a dez linhas de distancia.
		if marcado and _menu_rolagem != null:
			_menu_rolagem.ensure_control_visible(linha)


func item_selecionado() -> String:
	if _itens.is_empty():
		return ""
	return String(_itens[_selecao]["id"])


func confirmar() -> void:
	var id := item_selecionado()
	if id != "" and bool(_itens[_selecao]["ativo"]):
		comando_escolhido.emit(id)


## --- Descrição, faixa e avisos ---

func mostrar_descricao(titulo: String, texto: String, custo := "") -> void:
	_descricao_titulo.text = titulo
	_descricao_texto.text = texto
	_descricao_custo.text = custo
	_descricao.visible = true
	_posicionar_descricao()


func esconder_descricao() -> void:
	_descricao.visible = false


## Faixa de turno: entra deslizando de cima, segura e sai. O deslocamento e o
## que faz o olho registrar a troca de vez sem precisar ler o nome.
func anunciar_turno(texto: String, cor := TEXTO) -> void:
	_faixa.text = texto
	_faixa.add_theme_color_override("font_color", cor)
	_faixa.modulate.a = 0.0
	## A base é a posição de REPOUSO calculada pelo layout, e não a posição atual.
	## Ler `position.y` funcionava só na primeira chamada: anunciado um segundo
	## turno antes de a animação anterior assentar, a faixa tomava o ponto de
	## partida deslocado como repouso e subia 14 px a cada troca de vez, até sair
	## pela borda de cima.
	var base := _faixa_repouso
	_faixa.position.y = base - 14.0

	var tw := create_tween()
	tw.set_parallel(true)
	tw.tween_property(_faixa, "modulate:a", 1.0, 0.16)
	tw.tween_property(_faixa, "position:y", base, 0.26).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.chain().tween_interval(1.0)
	tw.chain().tween_property(_faixa, "modulate:a", 0.0, 0.4)


## Aviso grande e curto: "Crítico", "Errou", "Subiu de nível". Sobe enquanto
## desaparece — o movimento é o que faz ser lido de canto de olho.
func avisar(texto: String, cor := TEXTO) -> void:
	_aviso.text = texto
	_aviso.add_theme_color_override("font_color", cor)
	_aviso.modulate.a = 0.0
	_aviso.scale = Vector2(0.8, 0.8)
	_aviso.pivot_offset = _aviso.size * 0.5

	## Estoura grande e assenta. O exagero no primeiro quadro e o que faz o aviso
	## ser lido de canto de olho, sem tirar o jogador do campo.
	var tw := create_tween()
	tw.set_parallel(true)
	tw.tween_property(_aviso, "modulate:a", 1.0, 0.08)
	tw.tween_property(_aviso, "scale", Vector2(1.18, 1.18), 0.13).set_trans(Tween.TRANS_QUINT).set_ease(Tween.EASE_OUT)
	tw.chain().tween_property(_aviso, "scale", Vector2.ONE, 0.16).set_trans(Tween.TRANS_BACK)
	tw.chain().tween_interval(0.55)
	tw.chain().tween_property(_aviso, "modulate:a", 0.0, 0.35)


func definir_dica(texto: String) -> void:
	_dica.text = texto


## --- Ficha do personagem ---

func abrir_status(u: TacticalUnit, batalha: TacticsBattle) -> void:
	if _status == null:
		return
	_status.mostrar(u, batalha)
	_status.ajustar(get_viewport().get_visible_rect().size, _escala)
	_cortina.visible = true
	## O menu e a descricao somem enquanto a ficha esta aberta: sao a mesma
	## informacao em versao curta, e brigariam por atencao com a versao longa.
	_menu.visible = false
	_descricao.visible = false
	## Entrada suave, para a ficha nao aparecer como um susto.
	_status.modulate.a = 0.0
	_cortina.modulate.a = 0.0
	var tw := create_tween()
	tw.set_parallel(true)
	tw.tween_property(_cortina, "modulate:a", 1.0, 0.14)
	tw.tween_property(_status, "modulate:a", 1.0, 0.18)


func fechar_status() -> void:
	if _status == null or not _status.visible:
		return
	_status.visible = false
	_cortina.visible = false
	_menu.visible = not _itens.is_empty()
	_descricao.visible = _descricao_titulo.text != ""
	_posicionar_descricao()


func status_aberto() -> bool:
	return _status != null and _status.visible


## --- Troca em campo ---

## Abre a lista de quem está no banco. `candidatos` e `custo` vêm prontos da
## mecânica; ver [TrocaEmCampo.abrir] para o formato exato de cada candidato.
##
## Esconde o menu e a descrição pelo mesmo motivo da ficha: são a versão curta
## da mesma decisão, e brigariam por atenção com a versão longa.
func abrir_troca(sai: TacticalUnit, candidatos: Array, custo: String) -> void:
	if _troca == null:
		return
	_menu.visible = false
	_descricao.visible = false
	_troca.ajustar(get_viewport().get_visible_rect().size, _escala)
	_troca.abrir(sai, candidatos, custo)


func fechar_troca() -> void:
	if _troca == null or not _troca.visible:
		return
	_troca.fechar()
	_restaurar_apos_troca()


func troca_aberta() -> bool:
	return _troca != null and _troca.visible


## O cancelamento vem do próprio painel, que já se fechou sozinho; aqui só o
## que estava por baixo volta.
func _ao_cancelar_troca() -> void:
	_restaurar_apos_troca()
	troca_cancelada.emit()


func _restaurar_apos_troca() -> void:
	_menu.visible = not _itens.is_empty()
	_descricao.visible = _descricao_titulo.text != ""
	_posicionar_descricao()
