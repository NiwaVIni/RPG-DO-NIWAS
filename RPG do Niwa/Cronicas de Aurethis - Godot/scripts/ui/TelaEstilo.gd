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


static func caixa(fundo: Color, borda: Color, largura := 1, margem := 10) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = fundo
	s.border_color = borda
	s.set_border_width_all(largura)
	s.set_content_margin_all(margem)
	return s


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
