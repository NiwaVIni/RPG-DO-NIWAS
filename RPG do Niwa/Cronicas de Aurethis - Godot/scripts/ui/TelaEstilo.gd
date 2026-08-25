class_name TelaEstilo
extends RefCounted

## Paleta e peças de interface das telas de fora do combate — a rede de
## progressão e a preparação de batalha.
##
## Existe para as duas não divergirem. Uma cor definida em dois arquivos vira
## duas cores no dia em que alguém ajusta uma delas, e aí as telas parecem de
## jogos diferentes. Aqui é o único lugar que decide como uma caixa, um rótulo
## e um separador se parecem.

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

## --- Paleta da HUD de combate ---
##
## Vivia repetida em `TacticsHUD` e em `StatusPanel`, com valores que já tinham
## começado a divergir (o mesmo "fundo de painel" existia em três alfas
## diferentes). Fica aqui para haver UM lugar que decide a cara do jogo.
## O painel do combate é mais translúcido que o das telas de fora porque o campo
## precisa continuar visível por baixo; a ficha aberta é opaca porque ela SUBSTITUI
## a leitura do campo enquanto está na tela.
const FUNDO_HUD := Color(0.055, 0.065, 0.095, 0.90)
const FUNDO_MENU := Color(0.05, 0.06, 0.09, 0.94)
const FUNDO_FICHA := Color(0.045, 0.055, 0.085, 1.0)
const FUNDO_MOLDURA := Color(0.09, 0.10, 0.14, 1.0)
const FUNDO_BARRA := Color(0.10, 0.11, 0.15, 0.95)
const TITULO := Color(0.96, 0.88, 0.58)
const APAGADO := Color(0.42, 0.44, 0.50)
const APAGADO_FRACO := Color(0.36, 0.38, 0.44)

## Barras. O HP muda de cor conforme esvazia — é o aviso periférico que o
## jogador capta sem ler número.
const HP_CHEIO := Color(0.52, 0.86, 0.36)
const HP_MEIO := Color(0.95, 0.80, 0.26)
const HP_BAIXO := Color(0.90, 0.30, 0.26)
const MP_COR := Color(0.34, 0.72, 0.92)
const EXP_COR := Color(0.85, 0.42, 0.62)
## Movimento e alcance ganham cor própria e fria: são os dois números que
## decidem o turno antes de qualquer conta de dano.
const MOV_COR := Color(0.66, 0.84, 1.0)

## --- Métrica comum de layout ---
##
## Tela de referência do projeto. Toda escala de fonte e de margem sai daqui,
## para as telas não escolherem cada uma o seu ponto de partida.
const BASE := Vector2(1280.0, 720.0)
const ESCALA_MIN := 0.62
const ESCALA_MAX := 1.5
## Abaixo desta largura o arranjo MUDA (coluna vira lista), em vez de só encolher.
const LIMITE_ESTREITO := 900.0
## Proporção abaixo da qual a janela já é "retrato", mesmo sendo larga em pixel.
const LIMITE_RETRATO := 1.05


## Escala tipográfica da tela. Sai da MENOR das duas razões: amarrar só na
## altura fazia a interface crescer numa janela estreita e alta, que é o oposto
## do necessário.
static func escala_de(tela: Vector2) -> float:
	if tela.x <= 0.0 or tela.y <= 0.0:
		return 1.0
	return clampf(minf(tela.x / BASE.x, tela.y / BASE.y), ESCALA_MIN, ESCALA_MAX)


## Uma decisão de arranjo só, usada por TODAS as telas. Antes cada arquivo tinha
## o seu limiar — a HUD virava para o modo retrato em 620 px, a ficha em 720 e
## as telas de fora em 900 — e existiam larguras em que metade da interface
## estava num arranjo e metade no outro. Numa janela de exatamente 720 px a
## ficha ficava em três colunas e vazava a tela inteira pela direita.
static func estreito(tela: Vector2) -> bool:
	if tela.x <= 0.0 or tela.y <= 0.0:
		return false
	return tela.x < LIMITE_ESTREITO or (tela.x / maxf(tela.y, 1.0)) < LIMITE_RETRATO


## Margem externa das telas, já arredondada ao pixel: meia unidade de margem
## deixa a borda de 1 px do painel borrada.
static func margem_de(escala: float, base := 16.0) -> int:
	return int(roundf(base * escala))


static func caixa(fundo: Color, borda: Color, largura := 1, margem := 10) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = fundo
	s.border_color = borda
	s.set_border_width_all(largura)
	## Canto reto é metade da identidade retrô desta interface; arredondar já
	## joga a tela para 2015.
	s.set_corner_radius_all(0)
	s.set_content_margin_all(margem)
	return s


## A mesma caixa, com a margem interna presa à escala da tela. Margem fixa num
## painel que escala é o que fazia o texto encostar na borda em 1080p.
static func caixa_escalada(fundo: Color, borda: Color, largura := 1, margem := 10.0,
		escala := 1.0) -> StyleBoxFlat:
	return caixa(fundo, borda, largura, int(roundf(margem * escala)))


## Rótulo da HUD: igual ao das telas, mais o contorno escuro. O contorno não é
## enfeite — este texto passa por cima do campo 3D e, sem ele, some em cima de
## pedra clara.
static func rotulo_hud(texto: String, tamanho: int, cor: Color) -> Label:
	var l := rotulo(texto, tamanho, cor, false)
	l.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.85))
	l.add_theme_constant_override("outline_size", 4)
	return l


## Rótulo que NUNCA empurra o container que o contém.
##
## Um Label comum informa como largura mínima o texto inteiro, então um nome
## comprido não é cortado: ele estica o pai e vaza a tela. `clip_text` zera essa
## mínima, e por isso só pode ser usado em rótulo que ganha espaço por
## `SIZE_EXPAND_FILL` — sem isso ele encolheria a zero e sumiria, que é a
## armadilha descrita em `rotulo`.
static func rotulo_elidido(texto: String, tamanho: int, cor: Color) -> Label:
	return elidir(rotulo_hud(texto, tamanho, cor))


## Faz um rótulo já pronto ceder em vez de empurrar. Vive separado de
## `rotulo_elidido` porque as telas de fora do combate não querem o contorno
## escuro da HUD — não há campo 3D por baixo delas — mas querem exatamente a
## mesma regra de elisão. Era esse o buraco: as linhas de lista das duas telas
## usavam `rotulo` puro, então cada nome pedia a largura inteira como MÍNIMA, e
## como o `ScrollContainer` delas tem a rolagem horizontal desligada essa mínima
## subia intacta até a tela. Numa janela de 540 px, a preparação media 685 px de
## largura e vazava a borda direita inteira, com o rodapé junto.
static func elidir(l: Label) -> Label:
	l.clip_text = true
	l.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	## O texto inteiro fica no tooltip: elidir só é honesto se o que foi cortado
	## puder ser recuperado.
	if l.tooltip_text == "":
		l.tooltip_text = l.text
	return l


## Rótulo de lista das telas de fora do combate: sem contorno, e elidido.
static func rotulo_linha(texto: String, tamanho: int, cor: Color) -> Label:
	return elidir(rotulo(texto, tamanho, cor, false))


## Botão das telas: nunca pede o próprio texto como largura mínima.
##
## Dois botões de frase longa lado a lado num `HBoxContainer` somavam mais que a
## largura da janela e empurravam o rodapé para fora da tela — o mesmo defeito
## dos rótulos, por baixo do mesmo motivo.
static func botao(texto: String, tamanho: int, acao: Callable) -> Button:
	var b := Button.new()
	b.text = texto
	b.tooltip_text = texto
	b.clip_text = true
	b.add_theme_font_size_override("font_size", tamanho)
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.pressed.connect(acao)
	return b


## Cor do HP conforme a barra esvazia.
static func cor_hp(r: float) -> Color:
	if r > 0.5:
		return HP_CHEIO
	if r > 0.22:
		return HP_MEIO
	return HP_BAIXO


## Barra de valor com moldura escura, no formato usado pela HUD e pela ficha.
static func barra(cor: Color, altura: float) -> ProgressBar:
	var b := ProgressBar.new()
	b.show_percentage = false
	b.custom_minimum_size.y = roundf(altura)
	b.max_value = 1.0
	b.value = 1.0
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL

	var fundo := StyleBoxFlat.new()
	fundo.bg_color = FUNDO_BARRA
	fundo.border_color = BORDA_FRACA
	fundo.set_border_width_all(1)
	fundo.set_corner_radius_all(0)
	b.add_theme_stylebox_override("background", fundo)

	var cheio := StyleBoxFlat.new()
	cheio.bg_color = cor
	cheio.set_corner_radius_all(0)
	b.add_theme_stylebox_override("fill", cheio)
	return b


## Troca a cor de preenchimento de uma barra já montada.
static func pintar_barra(b: ProgressBar, cor: Color) -> void:
	var s := b.get_theme_stylebox("fill") as StyleBoxFlat
	if s != null:
		s.bg_color = cor


## --- Esqueleto de tela cheia ---
##
## Toda tela de fora do combate tem a mesma espinha: cortina opaca, margem,
## cabeçalho, miolo que cresce, rodapé. Montada com container aninhado e
## `size_flags`, e NÃO com posição em pixel.
##
## O manual do Godot é literal sobre isso: filho de `Container` "abre mão da
## própria capacidade de posicionamento", e `position`/`size` escritos à mão são
## ignorados ou desfeitos no próximo redimensionamento. Mesmo fora de container,
## posicionar em pixel só funciona enquanto alguém lembra de rechamar a conta —
## e era exatamente o que faltava: a dica do rodapé era desenhada por cima do
## painel de detalhe porque as duas contas de posição não sabiam uma da outra.
##
## Devolve o `VBoxContainer` do miolo, onde a tela pendura o conteúdo dela.
static func moldura_de_tela(raiz: Control, escala: float) -> VBoxContainer:
	var margem := margem_de(escala)
	var m := MarginContainer.new()
	m.name = "Margem"
	m.set_anchors_preset(Control.PRESET_FULL_RECT)
	m.mouse_filter = Control.MOUSE_FILTER_PASS
	for lado: String in ["left", "right", "top", "bottom"]:
		m.add_theme_constant_override("margin_" + lado, margem)
	raiz.add_child(m)

	var v := VBoxContainer.new()
	v.name = "Coluna"
	v.add_theme_constant_override("separation", int(roundf(10.0 * escala)))
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.size_flags_vertical = Control.SIZE_EXPAND_FILL
	m.add_child(v)
	return v


## Reaplica a margem externa e a separação do miolo quando a janela muda de
## tamanho. Só isto: o resto do arranjo os containers refazem sozinhos.
static func remedir_moldura(miolo: Control, escala: float) -> void:
	if miolo == null:
		return
	var m := miolo.get_parent() as MarginContainer
	if m == null:
		return
	var margem := margem_de(escala)
	for lado: String in ["left", "right", "top", "bottom"]:
		m.add_theme_constant_override("margin_" + lado, margem)
	var v := miolo as VBoxContainer
	if v != null:
		v.add_theme_constant_override("separation", int(roundf(10.0 * escala)))


## `quebrar` decide se o texto pode virar de linha. Ligado é o certo para painel,
## onde a descrição é longa; DESLIGADO é obrigatório dentro de linha horizontal
## apertada, porque lá o container espreme o Label até a largura mínima e o texto
## desce uma letra por linha.
##
## Nada de `clip_text`: ele zera a largura MÍNIMA do Label, e dentro de um
## HBoxContainer isso vira largura zero de verdade — o rótulo some. Desligar a
## quebra já basta.
static func rotulo(texto: String, tamanho: int, cor: Color, quebrar := true) -> Label:
	var l := Label.new()
	l.text = texto
	l.add_theme_font_size_override("font_size", tamanho)
	l.add_theme_color_override("font_color", cor)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART if quebrar else TextServer.AUTOWRAP_OFF
	return l


static func separador() -> HSeparator:
	var s := HSeparator.new()
	var e := StyleBoxFlat.new()
	e.bg_color = BORDA_FRACA
	e.content_margin_top = 1
	s.add_theme_stylebox_override("separator", e)
	return s


## Retrato quadrado com filtro nearest. Filtro linear num retrato de 32 px o
## transforma numa mancha — a arte é de pixel, e tem de continuar sendo.
static func retrato(u: TacticalUnit, lado: float) -> TextureRect:
	var r := TextureRect.new()
	r.texture = SpriteFactory.retrato(u)
	r.custom_minimum_size = Vector2.ONE * roundf(lado)
	r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	r.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	r.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	return r


## Uma habilidade em uma linha. `alcance_max` zero não é defeito: quer dizer
## centrada na própria unidade. Escrever "alc 0" faria o jogador ler isso como
## bug, então esse caso ganha palavra em vez de número.
static func linha_de_habilidade(s: TacticalSkill) -> String:
	var alc := "em volta"
	if s.alcance_max > 0:
		if s.alcance_min < s.alcance_max:
			alc = "alc %d–%d" % [maxi(1, s.alcance_min), s.alcance_max]
		else:
			alc = "alc %d" % s.alcance_max
	return "%s (MP %d, %s)" % [s.nome, int(s.custo_mp), alc]


## Ficha de atributos em texto, com os rótulos vindos de `NodeCatalog` para
## renomear "Golpe" para "ATK" ser uma edição só, no arquivo de conteúdo.
static func ficha(u: TacticalUnit) -> String:
	var n := NodeCatalog.nome_de_atributo
	return "%s %d   %s %d\n%s %d   %s %d\n%s %d   %s %d\n%s %d   %s %d\n%s %d   %s %d" % [
		n.call("mhp"), int(u.max_hp), n.call("mmp"), int(u.max_mp),
		n.call("atk"), int(u.atk), n.call("def"), int(u.def),
		n.call("mat"), int(u.mat), n.call("mdf"), int(u.mdf),
		n.call("agi"), int(u.agi), n.call("luk"), int(u.luk),
		n.call("mobilidade"), u.move_range, n.call("alcance"), u.attack_range]
