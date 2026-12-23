class_name TelaDeCreditos
extends CanvasLayer

## OS CRÉDITOS, e eles existem por obrigação antes de existirem por cortesia.
##
## Pedido da cliente em 23/12/2026, para a demo. A parte de cortesia é dizer
## quem fez; a parte de obrigação é a licença MIT dos componentes de terceiros,
## que **permite uso comercial mas exige que o aviso de copyright acompanhe o
## jogo publicado**. Sem esta tela, o jogo distribuído descumpria a licença dos
## shaders que ele usa em todo personagem e todo cenário.
##
## ## Por que o nome de terceiro aparece e o nosso não
##
## O briefing manda não escrever nome real de ninguém. Isso vale para a EQUIPE:
## o estúdio assina, as pessoas não. Já o `© <autor>` de cada addon **é o texto
## da licença**, não uma homenagem — omiti-lo seria exatamente o descumprimento
## que esta tela existe para evitar. São coisas diferentes com a mesma forma.
##
## ## Só o que VAI NO PACOTE
##
## O `ps1_shader_mixer` está no repositório e **não** está no jogo distribuído:
## em 06/11/2026 ele saiu do `exclude_filter`, e a leitura do `.pck` exportado
## em 10/12 confirmou — `addons/ps1_shader_mixer: 0 arquivos no pacote`, e
## `LICENSE: 2` exatas. Creditar o que não embarca seria aviso falso, e aviso
## falso numa página de licença é pior que aviso nenhum: ele afirma uma
## distribuição que não aconteceu.

## A tela fechou e quem abriu pode voltar ao que estava.
signal fechou

## Camada alta: os créditos abrem POR CIMA do que estiver atrás, como as opções.
## O fim da demo chama a mesma tela, e nos dois casos o fundo continua lá.
const CAMADA := 92

const CORPO := [
	["NiwaLuna Studios", "marca"],
	["Crônicas de Aurethis — O Santuário do Luar", "sub"],
	["", "vazio"],

	["Motor", "secao"],
	["Godot Engine", "forte"],
	["© 2014-presente Juan Linietsky, Ariel Manzur e colaboradores da Godot Engine.",
		"fraco"],
	["Distribuído sob a licença MIT.", "fraco"],
	["", "vazio"],

	["Componentes de terceiros no jogo distribuído", "secao"],
	["godot-psx-style — © MenacingMecha", "forte"],
	["psx_visuals_gd4 — © Joschua Becker", "forte"],
	["Ambos sob licença MIT, cujo texto completo acompanha o jogo em "
		+ "addons/<nome>/LICENSE e em TERCEIROS.md.", "fraco"],
	["", "vazio"],

	["Licença MIT, texto", "secao"],
	["A permissão é concedida, livre de encargos, a qualquer pessoa que obtenha "
		+ "uma cópia deste software e dos arquivos de documentação associados, "
		+ "para negociar no software sem restrição, incluindo os direitos de "
		+ "usar, copiar, modificar, fundir, publicar, distribuir, sublicenciar "
		+ "e vender cópias, desde que o aviso de copyright acima e este aviso "
		+ "de permissão sejam incluídos em todas as cópias.", "fraco"],
	["O software é fornecido \"como está\", sem garantia de qualquer tipo.",
		"fraco"],
	["", "vazio"],

	["Arte", "secao"],
	## DITO COM CLAREZA, por pedido da cliente e porque é o que é. A frase
	## anterior do `TERCEIROS.md` — "todo o conteúdo do jogo é gerado por código
	## escrito no projeto" — deixou de ser verdade e foi corrigida junto com
	## esta tela.
	["Parte da arte deste jogo foi produzida com apoio de inteligência "
		+ "artificial (Codex), a partir de direção, referências e revisão "
		+ "humanas. As pinturas de cenário, os retratos e as folhas de "
		+ "personagem passaram por esse processo.", "fraco"],
	["Os sprites, modelos, paletas e efeitos restantes são gerados por código "
		+ "escrito no próprio projeto.", "fraco"],
	["", "vazio"],

	["Obrigado por jogar.", "sub"],
]

var _raiz: Control = null
var _escala := 1.0


func _ready() -> void:
	layer = CAMADA
	hide()


## Abre por cima do que estiver atrás. Quem chama não precisa saber de nada:
## a tela monta, escolhe o foco e devolve `fechou` quando acabar.
func abrir() -> void:
	_escala = TelaEstilo.escala_de(Vector2(get_viewport().get_visible_rect().size))
	_montar()
	show()


func fechar() -> void:
	hide()
	if _raiz != null:
		_raiz.queue_free()
		_raiz = null
	fechou.emit()


func _montar() -> void:
	if _raiz != null:
		_raiz.queue_free()
	## MESMO ESQUELETO DAS OUTRAS TELAS, de proposito: `moldura_de_tela` e o que
	## da a borda, o fundo e as margens que as opcoes e a rede ja usam. Tela de
	## credito com moldura propria seria a unica do jogo com outra cara.
	_raiz = Control.new()
	_raiz.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_raiz)
	## Fundo opaco: `moldura_de_tela` dá margem e coluna, não dá fundo, e esta
	## tela também abre por cima da vila, no fim da demo.
	var fundo := ColorRect.new()
	fundo.color = TelaEstilo.FUNDO_FORTE
	fundo.set_anchors_preset(Control.PRESET_FULL_RECT)
	_raiz.add_child(fundo)
	var miolo := TelaEstilo.moldura_de_tela(_raiz, _escala)

	## ROLAGEM, porque o texto da licenca nao cabe em tela pequena e cortar
	## texto de licenca e descumpri-la em silencio.
	var rolagem := ScrollContainer.new()
	rolagem.size_flags_vertical = Control.SIZE_EXPAND_FILL
	rolagem.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rolagem.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	miolo.add_child(rolagem)

	var caixa := VBoxContainer.new()
	caixa.add_theme_constant_override("separation", int(4.0 * _escala))
	caixa.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rolagem.add_child(caixa)

	for par: Array in CORPO:
		caixa.add_child(_linha(String(par[0]), String(par[1])))

	miolo.add_child(TelaEstilo.separador())
	miolo.add_child(TelaEstilo.rotulo_linha(
		"Enter ou Esc para voltar", int(12.0 * _escala), TelaEstilo.TEXTO_FRACO))


## O texto longo usa `rotulo` (que QUEBRA) e o curto usa `rotulo_linha` (que não
## quebra). Trocar os dois é o defeito de 02/10/2026 outra vez: rótulo que não
## quebra informa o texto inteiro como largura mínima e empurra a tela para fora
## da janela.
func _linha(texto: String, tipo: String) -> Control:
	match tipo:
		"vazio":
			var vazio := Control.new()
			vazio.custom_minimum_size.y = 10.0 * _escala
			return vazio
		"marca":
			return TelaEstilo.rotulo_linha(texto, int(26.0 * _escala),
				TelaEstilo.TEXTO)
		"sub":
			return TelaEstilo.rotulo_linha(texto, int(14.0 * _escala),
				TelaEstilo.BOM)
		"secao":
			return TelaEstilo.rotulo_linha(texto, int(15.0 * _escala),
				TelaEstilo.TEXTO)
		"forte":
			return TelaEstilo.rotulo(texto, int(13.0 * _escala), TelaEstilo.TEXTO)
		_:
			return TelaEstilo.rotulo(texto, int(12.0 * _escala),
				TelaEstilo.TEXTO_FRACO)


func _input(evento: InputEvent) -> void:
	if not visible:
		return
	## A PORTA, na primeira linha, como em toda tela deste jogo: o evento chega
	## traduzido, então a tecla que o jogador remapeou e o botão do controle
	## chegam aqui como a tecla canônica do verbo. Sem esta linha, os créditos
	## seriam a terceira tela que ignora o controle inteiro — e a cobrança
	## `toda tela que lê tecla chama Controles.na_porta` reprovaria.
	var e := Controles.na_porta(evento)
	if not (e is InputEventKey) or not (e as InputEventKey).pressed:
		return
	match (e as InputEventKey).keycode:
		KEY_ESCAPE, KEY_ENTER, KEY_KP_ENTER, KEY_SPACE:
			get_viewport().set_input_as_handled()
			fechar()
