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
## São as do gênero em PS1, fixadas em `06-Logs/Log-Sessoes-IA.md`, e cada
## uma existe por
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

## --- A caixa ANCORADA, medida no video de referencia ---
##
## Na referencia a fala nao e uma faixa no rodape: e uma bolha compacta que
## aparece ACIMA de quem esta falando, com um rabicho apontando para a pessoa.
## A diferenca nao e enfeite. Numa praca com quatro moradores, a faixa do rodape
## obriga o jogador a lembrar com quem ele apertou Enter; a bolha responde essa
## pergunta sozinha, sem gastar uma linha de texto com o nome.
##
## Medido no quadro de 14:29 do video, a 640x480: a bolha ocupa cerca de 75% da
## largura da tela e 19% da altura, e a ponta do rabicho encosta na cabeca de
## quem fala. `LARGURA_BOLHA` e essa fracao; o resto sai do conteudo.
const LARGURA_BOLHA := 0.62
const LARGURA_MINIMA := 340.0
## Quanto a base da bolha fica acima do ponto ancorado. A ponta do rabicho
## desce por dentro dessa folga ate encostar em quem fala.
const FOLGA_ANCORA := 26.0
const RABICHO_LARGO := 22.0
const RABICHO_ALTO := 13.0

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
var _retrato_dialogo: TextureRect
var _piscar := 0.0

const PASTAS_RETRATO_DIALOGO := [
	"res://art/portraits/umbraluna_hd/npcs/",
	"res://art/portraits/umbraluna_hd/viloes/",
	"res://art/portraits/umbraluna_hd/herois/",
]
const ALIASES_RETRATO_DIALOGO := {
	"grahl": "grahl_o_alfa_de_nevoa",
	"grahl_alfa_de_nevoa": "grahl_o_alfa_de_nevoa",
	"kaelor": "kaelor_o_contramestre",
	"vhorn": "vhorn_o_rei_vespa",
	"boca_da_enseada": "a_boca_da_enseada",
	"mae_esporo_antiga": "a_mae_esporo_antiga",
	"coroa_afogada": "a_coroa_afogada",
	"cantor_de_pedra": "o_cantor_de_pedra",
	"ysbra": "ysbra_a_wyrm_branca",
	"primeiro_cartografo": "primeiro_cartografo_rosto_apagado",
	"primeiro_cartografo_silhueta": "primeiro_cartografo_rosto_apagado",
}

## O ponto da tela em que a fala nasce — a cabeca de quem fala. `Vector2.INF`
## quer dizer "sem ancora", e ai a caixa volta a ser a faixa do rodape. Esse
## recuo importa: quem fala pode estar atras da camera, fora do quadro, ou nem
## existir (uma placa, um bau, um narrador), e a fala tem de aparecer do mesmo
## jeito.
var _ancora := Vector2.INF
var _bolha: Control = null
var _rabicho: Control = null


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
	## O RABICHO entra ANTES da bolha, para ficar por baixo dela: a base do
	## triangulo tem de sumir atras da moldura, senao aparece uma costura entre
	## os dois. Ele e desenhado a mao porque e a unica peca desta tela que nao e
	## um retangulo — `ChanfroStyleBox` corta cantos, nao aponta para lugar.
	_rabicho = Control.new()
	_rabicho.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_rabicho.visible = false
	_rabicho.draw.connect(_desenhar_rabicho)
	add_child(_rabicho)

	## A bolha NAO fica dentro de container nenhum.
	##
	## Antes ela era a ultima linha de um `VBoxContainer` de tela cheia, o que a
	## prendia ao rodape — e prender ao rodape era justamente o que este trecho
	## deixou de fazer. Solta, ela toma o tamanho do proprio conteudo e a cena
	## diz onde ela fica (ver `ancorar`).
	var coluna := VBoxContainer.new()
	coluna.add_theme_constant_override("separation", 0)
	coluna.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(coluna)
	_bolha = coluna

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
	## Tres linhas, e nao a altura de uma faixa. A bolha da referencia tem duas
	## ou tres linhas curtas; o texto longo quebra em mais CAIXAS, que e o que a
	## maquina de escrever e o indicador de "tem mais" existem para conduzir.
	_texto.custom_minimum_size.y = 62.0
	_texto.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_texto.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_texto.add_theme_font_size_override("normal_font_size", 18)
	_texto.add_theme_color_override("default_color", TelaEstilo.TEXTO)
	_retrato_dialogo = TextureRect.new()
	_retrato_dialogo.custom_minimum_size = Vector2(88.0, 88.0)
	_retrato_dialogo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_retrato_dialogo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_retrato_dialogo.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_retrato_dialogo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_retrato_dialogo.visible = false
	dentro.add_child(_retrato_dialogo)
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


## Onde a fala nasce, em pixels de tela. A cena chama isto a cada quadro
## enquanto a caixa esta aberta, porque a camera se move: uma bolha ancorada uma
## vez so descolaria de quem fala assim que o mundo deslizasse por baixo dela.
##
## `Vector2.INF` desancora e devolve a caixa ao rodape.
func ancorar(ponto: Vector2) -> void:
	_ancora = ponto
	_posicionar()


## A conta da colocacao, pura e estatica, pelo mesmo motivo que a do menu de
## acao: assim o teste varre a tela inteira em vez de conferir um caso.
##
## A bolha fica ACIMA da ancora e centrada nela — e o que a referencia faz, e
## faz sentido: a fala sai da cabeca, e o corpo de quem fala nao pode ficar
## escondido atras da propria fala. Quando nao cabe em cima, ela desce para
## baixo da ancora em vez de invadir a borda; o rabicho vira junto.
##
## Sem ancora, o recuo e o rodape — e nao o canto, como no menu. Fala sem dono
## visivel ainda e fala, e o rodape e onde o genero inteiro a coloca.
static func lugar_da_bolha(ancora: Vector2, tamanho: Vector2, tela: Vector2,
		margem: float, folga: float) -> Vector2:
	var dir := tela.x - margem
	var baixo := tela.y - margem
	if not (is_finite(ancora.x) and is_finite(ancora.y)):
		return Vector2((tela.x - tamanho.x) * 0.5, baixo - tamanho.y)
	var y := ancora.y - folga - tamanho.y
	if y < margem:
		## Nao cabe em cima: desce para baixo da ancora. So entao clampa — a
		## ordem importa, porque clampar antes grudaria a bolha na testa de quem
		## fala em vez de move-la para o outro lado.
		y = ancora.y + folga
	y = clampf(y, margem, maxf(margem, baixo - tamanho.y))
	var x := ancora.x - tamanho.x * 0.5
	x = clampf(x, margem, maxf(margem, dir - tamanho.x))
	return Vector2(x, y)


## Assenta a bolha e o rabicho. Chamada a cada quadro: o tamanho da bolha muda
## quando o texto muda, e a ancora muda quando a camera anda.
func _posicionar() -> void:
	if _bolha == null or not is_inside_tree():
		return
	var tela := get_viewport_rect().size
	## A largura sai da TELA e nao do texto. Bolha que encolhe e cresce a cada
	## caixa da conversa pisca; largura fixa deixa o olho parado no mesmo lugar.
	var larg := maxf(LARGURA_MINIMA, tela.x * LARGURA_BOLHA)
	larg = minf(larg, tela.x - MARGEM * 2.0)
	_bolha.custom_minimum_size.x = larg
	_bolha.size.x = larg
	var tam := Vector2(larg, maxf(_bolha.get_combined_minimum_size().y, _bolha.size.y))
	var canto := lugar_da_bolha(_ancora, tam, tela, float(MARGEM), FOLGA_ANCORA)
	_bolha.position = canto

	var tem_ancora := is_finite(_ancora.x) and is_finite(_ancora.y)
	_rabicho.visible = tem_ancora and visible
	if not tem_ancora:
		return
	## O rabicho aponta para a ancora a partir da borda mais proxima dela. Ele
	## acompanha o X da ancora, e nao o meio da bolha: com a bolha encostada na
	## beira da tela os dois deixam de coincidir, e um rabicho no meio apontaria
	## para o vizinho de quem esta falando.
	var em_cima := canto.y + tam.y <= _ancora.y
	var px := clampf(_ancora.x, canto.x + RABICHO_LARGO, canto.x + tam.x - RABICHO_LARGO)
	var base := (canto.y + tam.y) if em_cima else canto.y
	_rabicho.position = Vector2(px - RABICHO_LARGO * 0.5,
		base - (0.0 if em_cima else RABICHO_ALTO))
	_rabicho.size = Vector2(RABICHO_LARGO, RABICHO_ALTO)
	_rabicho.set_meta("para_baixo", em_cima)
	_rabicho.queue_redraw()


## O triangulo. Preenchido com a cor da moldura e contornado com a da borda, nos
## dois lados que ficam de fora — o terceiro lado e a base, que fica escondida
## atras da bolha e nao pode ganhar linha nenhuma.
func _desenhar_rabicho() -> void:
	var l := RABICHO_LARGO
	var a := RABICHO_ALTO
	var para_baixo: bool = _rabicho.get_meta("para_baixo", true)
	var pontos := PackedVector2Array([Vector2(0.0, 0.0), Vector2(l, 0.0), Vector2(l * 0.5, a)]) \
			if para_baixo else \
			PackedVector2Array([Vector2(0.0, a), Vector2(l, a), Vector2(l * 0.5, 0.0)])
	_rabicho.draw_colored_polygon(pontos, TelaEstilo.FUNDO_FORTE)
	_rabicho.draw_line(pontos[0], pontos[2], TelaEstilo.BORDA, 2.0)
	_rabicho.draw_line(pontos[1], pontos[2], TelaEstilo.BORDA, 2.0)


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
	_retrato_dialogo.texture = _resolver_retrato_dialogo(
		String(caixa.get("retrato", "")), _nome.text)
	_retrato_dialogo.visible = _retrato_dialogo.texture != null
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


func _resolver_retrato_dialogo(caminho_explicito: String, quem: String) -> Texture2D:
	if not caminho_explicito.is_empty() and ResourceLoader.exists(caminho_explicito):
		return load(caminho_explicito) as Texture2D
	var nome := _slug_retrato_dialogo(quem)
	var original := nome
	if ALIASES_RETRATO_DIALOGO.has(nome):
		nome = String(ALIASES_RETRATO_DIALOGO[nome])
	for pasta: String in PASTAS_RETRATO_DIALOGO:
		var caminho := pasta + nome + ".png"
		if ResourceLoader.exists(caminho):
			return load(caminho) as Texture2D
		if original != nome:
			caminho = pasta + original + ".png"
			if ResourceLoader.exists(caminho):
				return load(caminho) as Texture2D
	return null


func _slug_retrato_dialogo(nome: String) -> String:
	var slug := nome.strip_edges().to_lower()
	for par: Array in [["á", "a"], ["ã", "a"], ["â", "a"], ["à", "a"],
		["é", "e"], ["ê", "e"], ["í", "i"], ["ó", "o"], ["ô", "o"],
		["õ", "o"], ["ú", "u"], ["ç", "c"]]:
		slug = slug.replace(String(par[0]), String(par[1]))
	return slug.replace(",", "").replace("(", "").replace(")", "") \
		.replace(" ", "_").replace("-", "_")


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
	## A cada quadro, e nao so ao abrir: a camera anda enquanto a fala esta na
	## tela, e a bolha cresce enquanto o texto e digitado. Assentar uma vez so
	## deixaria a bolha para tras de quem fala no primeiro passo de camera.
	_posicionar()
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
	## Um estalo a cada três letras: por letra vira zumbido.
	if (antes + quantas) / 3 != _texto.visible_characters / 3:
		Som.tocar("fala", -12.0)
	_texto.visible_characters = antes + quantas
	if quantas < atual.length():
		return
	## Pedaço terminado: cobra a pausa dele e passa ao próximo.
	_espera = float(_pedacos[_pedaco]["pausa"])
	_letras = 0.0
	_pedaco += 1
	if _pedaco >= _pedacos.size() and _espera <= 0.0:
		_encher()
