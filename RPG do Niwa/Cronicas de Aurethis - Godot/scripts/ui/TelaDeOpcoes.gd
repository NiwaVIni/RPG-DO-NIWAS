class_name TelaDeOpcoes
extends CanvasLayer

## A TELA DE OPÇÕES: vídeo, som e teclas.
##
## A maquete do cliente já pedia "OPÇÕES" na terceira linha do título em
## 06/10/2026, e ela não entrou — não por discordância, mas porque não existia
## tela para abrir, e botão que não leva a lugar nenhum é defeito que a
## `Navegacao` existe para pegar. Em 29/10/2026 o cliente pediu a tela com
## nome e sobrenome: controles, volume e resolução. Agora o botão tem para onde
## levar, e o "Sair" desceu uma linha.
##
## ## Uma lista só, e não três abas
##
## Vídeo, Som e Controles são vinte e uma linhas no total. Em abas, o jogador
## que quer baixar o volume precisa descobrir que existe uma aba chamada Som;
## numa lista, ele desce e vê. Aba ganha quando o conteúdo não cabe na cabeça
## de quem chega — não é o caso de três assuntos com sete linhas cada.
##
## ## O gesto é o mesmo das outras telas
##
## Setas andam, ←/→ mudam o valor, Enter aciona, Esc fecha. Clicar numa linha
## escolhe; clicar na que já está escolhida aciona. É a gramática do título e do
## baú, e repetir a gramática é o que faz o jogador não precisar reaprender.
##
## ## Enquanto espera uma tecla, esta tela NÃO traduz
##
## Todas as outras telas pedem `Controles.traduzir(evento)` na porta, para que a
## tecla remapeada chegue como a canônica. Aqui, durante a captura, é o
## contrário: o que interessa é a tecla CRUA que o jogador apertou. Traduzir
## nesse instante gravaria a canônica de novo, e remapear não mudaria nada —
## um defeito que passaria por "não funciona" sem nenhuma mensagem de erro.

signal fechou

const TITULO := "OPÇÕES"
const PASSO_DO_VOLUME := 5

## O que cada linha é. `tipo` manda no que ←/→ e Enter fazem com ela.
enum Tipo { SECAO, RESOLUCAO, TELA_CHEIA, VOLUME, TECLA, PADRAO, FECHAR }

const COR_SECAO := Color(0.96, 0.88, 0.58)
const COR_ESCOLHIDA := Color(0.97, 0.90, 0.63)
const COR_PARADA := Color(0.72, 0.75, 0.82)

var _raiz: Control = null
var _miolo: VBoxContainer = null
var _rolo: ScrollContainer = null
var _coluna: VBoxContainer = null
var _rodape: Label = null
var _aviso: Label = null

## Cada item: {"tipo", "id", "nome", "linha", "rotulo", "valor", "barra"}
var _itens: Array[Dictionary] = []
var _i := 0
var _escala := 1.0

## Verbo cuja tecla está sendo capturada, ou "". Enquanto não está vazio, a tela
## inteira espera uma tecla e mais nada funciona — inclusive as setas.
var _capturando := ""
## Mensagem da última recusa, para o jogador saber POR QUE não trocou.
var _motivo := ""


func _ready() -> void:
	## Acima do título (70) e acima do menu de pausa (80): esta tela se abre dos
	## dois, e tela de opções por baixo de quem a abriu é tela que o jogador não
	## vê e mesmo assim recebe as teclas.
	layer = 90
	## Anda com o jogo parado: ela se abre de dentro da pausa.
	process_mode = Node.PROCESS_MODE_ALWAYS
	_montar()
	get_viewport().size_changed.connect(_ajustar)
	visible = false
	set_process_input(false)


func _montar() -> void:
	_raiz = Control.new()
	_raiz.set_anchors_preset(Control.PRESET_FULL_RECT)
	_raiz.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_raiz)

	var cortina := ColorRect.new()
	cortina.set_anchors_preset(Control.PRESET_FULL_RECT)
	## OPACA. Com 0.88 a captura de 29/10/2026 mostrou o acampamento inteiro
	## legível por baixo das opções, com a linha escolhida DELE acesa junto — duas
	## telas disputando a mesma leitura, e a de baixo respondendo a nada.
	cortina.color = Color(0.02, 0.025, 0.04, 1.0)
	cortina.mouse_filter = Control.MOUSE_FILTER_STOP
	_raiz.add_child(cortina)

	_miolo = TelaEstilo.moldura_de_tela(_raiz, _escala)

	var cabeca := TelaEstilo.rotulo_linha(TITULO, 26, COR_SECAO)
	cabeca.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_miolo.add_child(cabeca)
	_miolo.add_child(TelaEstilo.separador())

	_rolo = ScrollContainer.new()
	_rolo.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_rolo.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_miolo.add_child(_rolo)

	_coluna = VBoxContainer.new()
	_coluna.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_coluna.add_theme_constant_override("separation", 2)
	_rolo.add_child(_coluna)

	_miolo.add_child(TelaEstilo.separador())
	_aviso = TelaEstilo.rotulo_linha("", 14, TelaEstilo.RUIM)
	_miolo.add_child(_aviso)
	_rodape = TelaEstilo.rotulo_linha("", 14, TelaEstilo.TEXTO_FRACO)
	_miolo.add_child(_rodape)


## ------------------------------------------------------------------- abrir

func abrir() -> void:
	_capturando = ""
	_motivo = ""
	_montar_itens()
	_i = _primeiro_escolhivel()
	_ajustar()
	visible = true
	set_process_input(true)
	_pintar()


func fechar() -> void:
	## Grava ao SAIR, e não a cada tecla: o jogador que arrasta o volume de 80 a
	## 20 e volta para 80 não precisa de trinta gravações em disco. O que ele
	## ouve já mudou — a aplicação é imediata; só a escrita espera.
	Opcoes.salvar()
	visible = false
	set_process_input(false)
	fechou.emit()


func aberto() -> bool:
	return visible


## -------------------------------------------------------------------- itens

func _montar_itens() -> void:
	for f in _coluna.get_children():
		_coluna.remove_child(f)
		f.queue_free()
	_itens.clear()

	_secao("VÍDEO")
	_linha(Tipo.RESOLUCAO, "resolucao", "Resolução")
	_linha(Tipo.TELA_CHEIA, "tela_cheia", "Tela cheia")

	_secao("SOM")
	for c: String in Opcoes.CANAIS:
		_linha(Tipo.VOLUME, c, String(Opcoes.NOME_DO_CANAL.get(c, c)))

	_secao("CONTROLES")
	for id: String in Controles.ids():
		_linha(Tipo.TECLA, id, Controles.nome(id))

	_secao("")
	_linha(Tipo.PADRAO, "padrao", "Restaurar o padrão")
	_linha(Tipo.FECHAR, "fechar", "Voltar")
	_atualizar_valores()


func _secao(nome: String) -> void:
	var r := TelaEstilo.rotulo_linha(nome, 16, COR_SECAO)
	var espaco := Control.new()
	espaco.custom_minimum_size = Vector2(0, 6)
	_coluna.add_child(espaco)
	_coluna.add_child(r)
	_itens.append({
		"tipo": Tipo.SECAO, "id": "", "nome": nome,
		"linha": r, "rotulo": r, "valor": null, "barra": null,
	})


func _linha(tipo: Tipo, id: String, nome: String) -> void:
	var linha := HBoxContainer.new()
	linha.add_theme_constant_override("separation", 12)
	linha.mouse_filter = Control.MOUSE_FILTER_STOP

	var rotulo := TelaEstilo.rotulo_linha(nome, 16, COR_PARADA)
	rotulo.custom_minimum_size = Vector2(230.0 * _escala, 0)
	linha.add_child(rotulo)

	var barra: ProgressBar = null
	if tipo == Tipo.VOLUME:
		barra = TelaEstilo.barra(TelaEstilo.MP_COR, 10.0)
		barra.min_value = 0
		barra.max_value = 100
		barra.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		barra.custom_minimum_size = Vector2(160.0 * _escala, 10.0 * _escala)
		barra.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		linha.add_child(barra)

	var valor := TelaEstilo.rotulo_linha("", 16, TelaEstilo.TEXTO)
	valor.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	linha.add_child(valor)

	_coluna.add_child(linha)
	var meu := _itens.size()
	linha.gui_input.connect(func(e: InputEvent) -> void:
		if _capturando != "":
			return
		if e is InputEventMouseButton and (e as InputEventMouseButton).pressed \
				and (e as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
			if _i == meu:
				_acionar()
			else:
				_i = meu
				_pintar())
	_itens.append({
		"tipo": tipo, "id": id, "nome": nome,
		"linha": linha, "rotulo": rotulo, "valor": valor, "barra": barra,
	})


func _escolhivel(k: int) -> bool:
	return k >= 0 and k < _itens.size() and int(_itens[k]["tipo"]) != Tipo.SECAO


func _primeiro_escolhivel() -> int:
	for k in _itens.size():
		if _escolhivel(k):
			return k
	return 0


## ------------------------------------------------------------------- pintar

func _atualizar_valores() -> void:
	for it: Dictionary in _itens:
		var valor: Label = it["valor"]
		if valor == null:
			continue
		match int(it["tipo"]):
			Tipo.RESOLUCAO:
				var texto := Opcoes.texto_da_resolucao(Opcoes.resolucao())
				if Opcoes.tela_cheia():
					## Em tela cheia quem manda é o monitor. Mostrar o número
					## escolhido aqui seria dizer ao jogador que ele está jogando
					## numa resolução que não é a que está na tela.
					texto = "%s · em tela cheia, o monitor manda" % texto
				valor.text = texto
			Tipo.TELA_CHEIA:
				valor.text = "sim" if Opcoes.tela_cheia() else "não"
			Tipo.VOLUME:
				var v := Opcoes.volume(String(it["id"]))
				valor.text = "%d" % v
				var b: ProgressBar = it["barra"]
				if b != null:
					b.value = v
				if String(it["id"]) == "Musica":
					## Dizer a verdade na própria linha: o canal existe, o volume
					## obedece, e não há uma nota para ele mexer. O cliente vai
					## entregar a música depois (29/10/2026).
					valor.text = "%d · sem música ainda" % v
			Tipo.TECLA:
				valor.text = Controles.texto_do_verbo(String(it["id"]))
			Tipo.PADRAO, Tipo.FECHAR:
				valor.text = ""
	if _capturando != "":
		for it: Dictionary in _itens:
			if int(it["tipo"]) == Tipo.TECLA and String(it["id"]) == _capturando:
				(it["valor"] as Label).text = "aperte a tecla ou o botão…"


func _pintar() -> void:
	for k in _itens.size():
		var it := _itens[k]
		if int(it["tipo"]) == Tipo.SECAO:
			continue
		var sel := k == _i
		var cor := COR_ESCOLHIDA if sel else COR_PARADA
		(it["rotulo"] as Label).add_theme_color_override("font_color", cor)
		var valor: Label = it["valor"]
		if valor != null:
			valor.add_theme_color_override("font_color",
				COR_ESCOLHIDA if sel else TelaEstilo.TEXTO)
	_atualizar_valores()
	_aviso.text = _motivo
	_rodape.text = _dica()
	_mostrar_escolhida()


func _dica() -> String:
	if _capturando != "":
		return "Aperte a tecla ou o botão que você quer · Esc desiste"
	if not _escolhivel(_i):
		return "Setas andam · Esc fecha"
	match int(_itens[_i]["tipo"]):
		Tipo.RESOLUCAO, Tipo.VOLUME:
			return "←/→ muda · Setas andam · Esc fecha"
		Tipo.TELA_CHEIA:
			return "Enter ou ←/→ alterna · Setas andam · Esc fecha"
		Tipo.TECLA:
			return "Enter escolhe outra tecla · Setas andam · Esc fecha"
	return "Enter aciona · Setas andam · Esc fecha"


## Rola para a linha escolhida ficar à vista. Lista mais alta que a janela com
## cursor invisível é o jogador apertando seta e nada mudando na tela.
func _mostrar_escolhida() -> void:
	if not _escolhivel(_i) or _rolo == null:
		return
	var linha: Control = _itens[_i]["linha"]
	if linha == null:
		return
	var topo := linha.position.y
	var fundo := topo + linha.size.y
	var visao := _rolo.size.y
	if topo < _rolo.scroll_vertical:
		_rolo.scroll_vertical = int(topo)
	elif fundo > _rolo.scroll_vertical + visao:
		_rolo.scroll_vertical = int(fundo - visao)


func _ajustar() -> void:
	_escala = TelaEstilo.escala_de(Vector2(get_viewport().get_visible_rect().size))
	TelaEstilo.remedir_moldura(_miolo, _escala)
	for it: Dictionary in _itens:
		var rotulo: Label = it["rotulo"]
		if int(it["tipo"]) == Tipo.SECAO:
			rotulo.add_theme_font_size_override("font_size", int(16.0 * _escala))
			continue
		rotulo.add_theme_font_size_override("font_size", int(16.0 * _escala))
		rotulo.custom_minimum_size = Vector2(230.0 * _escala, 0)
		var valor: Label = it["valor"]
		if valor != null:
			valor.add_theme_font_size_override("font_size", int(16.0 * _escala))
		var b: ProgressBar = it["barra"]
		if b != null:
			b.custom_minimum_size = Vector2(160.0 * _escala, 10.0 * _escala)
	if _aviso != null:
		_aviso.add_theme_font_size_override("font_size", int(14.0 * _escala))
	if _rodape != null:
		_rodape.add_theme_font_size_override("font_size", int(14.0 * _escala))


## -------------------------------------------------------------------- gestos

func _mover(passo: int) -> void:
	var k := _i
	for _t in _itens.size():
		k = wrapi(k + passo, 0, _itens.size())
		if _escolhivel(k):
			_i = k
			_pintar()
			return


## ←/→ na linha escolhida. `lado` é -1 ou 1.
func _mexer(lado: int) -> void:
	if not _escolhivel(_i):
		return
	var it := _itens[_i]
	match int(it["tipo"]):
		Tipo.RESOLUCAO:
			var possiveis := Opcoes.resolucoes_possiveis()
			var onde := possiveis.find(Opcoes.resolucao())
			if onde < 0:
				onde = 0
			onde = clampi(onde + lado, 0, possiveis.size() - 1)
			Opcoes.escolher_resolucao(possiveis[onde])
		Tipo.TELA_CHEIA:
			Opcoes.alternar_tela_cheia()
		Tipo.VOLUME:
			var c := String(it["id"])
			Opcoes.ajustar_volume(c, Opcoes.volume(c) + lado * PASSO_DO_VOLUME)
	_motivo = ""
	_pintar()


func _acionar() -> void:
	if not _escolhivel(_i):
		return
	var it := _itens[_i]
	match int(it["tipo"]):
		Tipo.TELA_CHEIA:
			Opcoes.alternar_tela_cheia()
		Tipo.TECLA:
			_capturando = String(it["id"])
			_motivo = ""
		Tipo.PADRAO:
			Opcoes.restaurar_padrao()
			_motivo = ""
		Tipo.FECHAR:
			fechar()
			return
	_pintar()


## A captura: a PRÓXIMA tecla ou botão vira o comando escolhido.
func _capturar(evento: InputEvent) -> void:
	if evento is InputEventKey:
		var e := evento as InputEventKey
		if not e.pressed or e.echo:
			return
		if e.keycode == KEY_ESCAPE:
			## Esc desiste da captura, e por isso Esc não pode ser gravado para
			## outro comando. É o preço de ter como desistir sem mouse, e é mais
			## barato que a alternativa: jogador que apertou Enter por engano e
			## fica preso esperando uma tecla.
			_capturando = ""
			_motivo = ""
			_pintar()
			return
		_motivo = Controles.trocar_tecla(_capturando, e.keycode)
		if _motivo == "":
			_capturando = ""
		_pintar()
		return
	if evento is InputEventJoypadButton:
		var b := evento as InputEventJoypadButton
		if not b.pressed:
			return
		_motivo = Controles.trocar_botao(_capturando, b.button_index)
		if _motivo == "":
			_capturando = ""
		_pintar()


func _input(evento: InputEvent) -> void:
	if not visible:
		return
	if _capturando != "":
		get_viewport().set_input_as_handled()
		_capturar(evento)
		return
	## Fora da captura, esta tela obedece ao remapeamento como qualquer outra.
	var e := Controles.traduzir(evento)
	if not (e is InputEventKey):
		return
	var k := e as InputEventKey
	if not k.pressed or k.echo:
		return
	get_viewport().set_input_as_handled()
	match k.keycode:
		KEY_UP: _mover(-1)
		KEY_DOWN: _mover(1)
		KEY_LEFT: _mexer(-1)
		KEY_RIGHT: _mexer(1)
		KEY_ENTER, KEY_KP_ENTER, KEY_SPACE: _acionar()
		KEY_ESCAPE, KEY_BACKSPACE: fechar()
