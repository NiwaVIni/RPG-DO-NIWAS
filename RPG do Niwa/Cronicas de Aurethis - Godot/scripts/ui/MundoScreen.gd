class_name MundoScreen
extends CanvasLayer

## O mapa-múndi jogável: onde o grupo está, para onde pode ir, e o que falta
## para ir aonde ainda não pode.
##
## `MundoMapa` tem as regiões e as rotas; `ProgressoMundo` tem o estado. Esta
## tela não decide nada — ela desenha o grafo, lista os destinos e devolve por
## sinal o que o jogador escolheu. A regra de quem pode viajar para onde mora
## em `ProgressoMundo.destinos()`, e é de propósito: se a tela decidisse, a
## mesma pergunta teria duas respostas possíveis no projeto.
##
## ## A decisão de interface que importa
##
## **Destino que o grupo não pode alcançar aparece assim mesmo, apagado e com o
## MOTIVO escrito.** Não é enfeite: um mapa que esconde o que ainda não dá para
## alcançar não é um mapa, é um corredor — o jogador não tem como saber que
## existe um lugar do outro lado do canal, e muito menos que precisa de uma
## barca para chegar lá. Esconder também apagaria a única coisa que dá sentido
## a vencer o Porto de Selane.
##
## É a mesma regra que o menu de batalha já segue ("Item desabilitado sempre diz
## POR QUÊ"), e ela vale mais aqui, onde a distância entre ver e poder é a
## progressão inteira do jogo.

## O jogador escolheu uma batalha desta região.
signal entrar_no_campo(id: String)
## O jogador entrou na vila desta região.
##
## Sinal SEPARADO, e não um `entrar(tipo, id)` que servisse aos dois. Campo e
## vila levam a cenas diferentes, com regras diferentes: um gasta o grupo numa
## batalha, o outro não gasta nada. Um sinal só obrigaria quem escuta a
## desempacotar o tipo antes de saber o que fazer, e é exatamente aí que um dia
## alguém esquece um caso.
signal entrar_na_vila(id: String)
## O jogador fechou o mapa.
signal fechar()

## Tamanho da grade do mundo, em casas. Bate com as `pos` de `MundoMapa.REGIOES`.
const GRADE := Vector2(12.0, 8.0)
const RAIO_PONTO := 9.0

## Cor por meio de travessia. A mesma da folha de conferência, de propósito:
## quem olhou a folha reconhece o mapa, e quem olhou o mapa reconhece a folha.
const COR_MEIO := {
	"a_pe": Color(0.60, 0.66, 0.74),
	"barca": Color(0.36, 0.72, 0.82),
	"corda": Color(0.92, 0.72, 0.34),
	"tunel": Color(0.82, 0.44, 0.40),
}

var _progresso: ProgressoMundo = null
var _escala := 1.0

var _raiz: Control = null
var _coluna: VBoxContainer = null
var _titulo: Label = null
var _sub: Label = null
var _mapa: Control = null
var _vila: VBoxContainer = null
var _campos: VBoxContainer = null
var _destinos: VBoxContainer = null
var _dica: Label = null


func _ready() -> void:
	## Acima do acampamento (50) e abaixo da rede (60): o mapa abre por cima do
	## preparo e sai de baixo da rede quando ela é chamada de dentro dele.
	layer = 52
	_montar()
	get_viewport().size_changed.connect(_ajustar)
	visible = false


func abrir(p: ProgressoMundo) -> void:
	_progresso = p
	visible = true
	_remontar()


## --- Montagem ----------------------------------------------------------------

func _montar() -> void:
	_raiz = Control.new()
	_raiz.set_anchors_preset(Control.PRESET_FULL_RECT)
	var fundo := ColorRect.new()
	fundo.color = TelaEstilo.FUNDO_FORTE
	fundo.set_anchors_preset(Control.PRESET_FULL_RECT)
	_raiz.add_child(fundo)
	add_child(_raiz)

	_escala = TelaEstilo.escala_de(_tela())
	_coluna = TelaEstilo.moldura_de_tela(_raiz, _escala)

	_titulo = TelaEstilo.rotulo_hud("Aurethis", int(24.0 * _escala), TelaEstilo.TITULO)
	_coluna.add_child(_titulo)
	_sub = TelaEstilo.rotulo("", int(12.0 * _escala), TelaEstilo.TEXTO_FRACO)
	_coluna.add_child(_sub)
	_coluna.add_child(TelaEstilo.separador())

	## O miolo é o mapa à esquerda e as duas listas à direita. Em tela estreita
	## as listas vão para baixo do mapa — a mesma virada que as outras telas
	## fazem, e pelo mesmo motivo: coluna dupla em 400 px de largura não é
	## coluna dupla, é texto espremido.
	var miolo: BoxContainer = (VBoxContainer.new() if TelaEstilo.estreito(_tela())
		else HBoxContainer.new())
	miolo.name = "Miolo"
	miolo.add_theme_constant_override("separation", int(12.0 * _escala))
	miolo.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_coluna.add_child(miolo)

	_mapa = Control.new()
	_mapa.name = "Mapa"
	_mapa.custom_minimum_size = Vector2(360.0, 250.0) * _escala
	_mapa.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_mapa.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_mapa.draw.connect(_desenhar_mapa)
	miolo.add_child(_mapa)

	var lado := VBoxContainer.new()
	lado.add_theme_constant_override("separation", int(8.0 * _escala))
	lado.custom_minimum_size = Vector2(300.0 * _escala, 0.0)
	lado.size_flags_vertical = Control.SIZE_EXPAND_FILL
	miolo.add_child(lado)

	## A vila vem ANTES das batalhas, e a ordem é a mensagem.
	##
	## Chegar num lugar e a primeira coisa oferecida ser uma luta faz do mundo
	## um menu de combate com mapa desenhado atrás. Quem mora ali vem primeiro;
	## a batalha continua a um clique de distância, logo abaixo.
	_vila = VBoxContainer.new()
	_vila.add_theme_constant_override("separation", int(4.0 * _escala))
	lado.add_child(_vila)

	lado.add_child(TelaEstilo.rotulo_hud("Batalhas daqui",
		int(15.0 * _escala), TelaEstilo.TEXTO))
	_campos = VBoxContainer.new()
	_campos.add_theme_constant_override("separation", int(4.0 * _escala))
	lado.add_child(_campos)

	lado.add_child(TelaEstilo.separador())
	lado.add_child(TelaEstilo.rotulo_hud("Viajar para",
		int(15.0 * _escala), TelaEstilo.TEXTO))
	_destinos = VBoxContainer.new()
	_destinos.add_theme_constant_override("separation", int(4.0 * _escala))
	lado.add_child(_destinos)

	_dica = TelaEstilo.rotulo("Esc fecha o mapa.", int(12.0 * _escala),
		TelaEstilo.TEXTO_FRACO)
	_coluna.add_child(_dica)


func _remontar() -> void:
	if _progresso == null:
		return
	var r: Dictionary = MundoMapa.REGIOES.get(_progresso.regiao, {})
	_titulo.text = String(r.get("nome", "Aurethis"))
	_sub.text = "%s    ·    Provisões %d/%d    ·    %s" % [
		String(r.get("descricao", "")), _progresso.provisoes,
		ProgressoMundo.PROVISAO_MAXIMA, _meios_escritos()]

	for filho in _vila.get_children():
		filho.queue_free()
	## Região sem vila não mostra seção nenhuma — nem um título vazio, nem um
	## botão apagado dizendo "não há". A maioria das doze não tem povoado, e um
	## aviso repetido em sete telas ensina o jogador a ignorar aquele canto.
	var v := MundoMapa.vila_de(_progresso.regiao)
	if not v.is_empty():
		_vila.add_child(TelaEstilo.rotulo_hud("Vila",
			int(15.0 * _escala), TelaEstilo.TEXTO))
		var id_vila := String(v["id"])
		var b := TelaEstilo.botao("⌂  %s" % String(v["nome"]),
			int(13.0 * _escala),
			func() -> void: entrar_na_vila.emit(id_vila))
		b.tooltip_text = String(v.get("descricao", ""))
		_vila.add_child(b)
		_vila.add_child(TelaEstilo.separador())

	for filho in _campos.get_children():
		filho.queue_free()
	for campo: String in r.get("campos", []):
		_campos.add_child(_linha_de_campo(campo))

	for filho in _destinos.get_children():
		filho.queue_free()
	for d: Dictionary in _progresso.destinos():
		_destinos.add_child(_linha_de_destino(d))

	_mapa.queue_redraw()


func _meios_escritos() -> String:
	var nomes: Array[String] = []
	for id: String in _progresso.meios():
		nomes.append(String(MundoMapa.MEIOS[id]["nome"]))
	return ", ".join(nomes)


## Uma batalha da região. Vencida continua na lista, e continua clicável.
##
## Poder repetir é escolha: o grupo precisa de algum lugar para ganhar EXP e
## repor provisão quando o mundo cobra mais do que ele tem, e um mapa em que
## toda batalha some depois de vencida é um mapa em que dá para ficar sem
## nenhuma. O que muda é a marca — vencida diz que já foi.
func _linha_de_campo(campo: String) -> Control:
	var venceu := _progresso.venceu(campo)
	var m := TerrainMaps.obter(campo)
	var b := TelaEstilo.botao("%s  %s" % ["✓" if venceu else "•", String(m["nome"])],
		int(13.0 * _escala), func() -> void: entrar_no_campo.emit(campo))
	b.tooltip_text = String(m.get("descricao", ""))
	if venceu:
		b.add_theme_color_override("font_color", TelaEstilo.TEXTO_FRACO)
	return b


## Um destino. O que não dá para alcançar aparece APAGADO e com o motivo.
func _linha_de_destino(d: Dictionary) -> Control:
	var pode := bool(d["pode"])
	var nome := String(MundoMapa.REGIOES[String(d["para"])]["nome"])
	var cor: Color = COR_MEIO.get(String(d["meio"]), TelaEstilo.TEXTO)

	var caixa := VBoxContainer.new()
	caixa.add_theme_constant_override("separation", 0)

	var alvo := String(d["para"])
	var b := TelaEstilo.botao("%s   (%d)" % [nome, int(d["custo"])],
		int(13.0 * _escala), func() -> void: _viajar(alvo))
	b.disabled = not pode
	b.tooltip_text = String(d["nome"])
	b.add_theme_color_override("font_color", cor if pode else TelaEstilo.APAGADO)
	caixa.add_child(b)

	## O motivo fica SEMPRE que houver: é ele que transforma "não dá" em "ainda
	## não dá, e é isto que falta".
	var motivo := String(d["motivo"])
	if motivo != "":
		caixa.add_child(TelaEstilo.rotulo("      " + motivo,
			int(11.0 * _escala), TelaEstilo.APAGADO_FRACO))
	return caixa


func _viajar(para: String) -> void:
	if _progresso != null and _progresso.viajar(para):
		_remontar()


## --- O grafo ------------------------------------------------------------------

func _desenhar_mapa() -> void:
	if _progresso == null:
		return
	var tam := _mapa.size
	if tam.x <= 4.0 or tam.y <= 4.0:
		return
	var alcance := MundoMapa.alcancaveis(_progresso.vencidos)

	## Rotas primeiro, para os pontos ficarem por cima delas.
	for rota: Dictionary in MundoMapa.ROTAS:
		var a := _ponto(String(rota["de"]), tam)
		var b := _ponto(String(rota["para"]), tam)
		var meio := String(rota["meio"])
		var tem := _progresso.meios().has(meio)
		var cor: Color = COR_MEIO.get(meio, TelaEstilo.BORDA_FRACA)
		## Rota cujo meio o grupo ainda não tem sai fina e translúcida: dá para
		## ver que o caminho existe sem ele parecer disponível.
		_mapa.draw_line(a, b, cor if tem else Color(cor, 0.30),
			(3.0 if tem else 2.0) * _escala, true)

	for id: String in MundoMapa.REGIOES:
		var c := _ponto(id, tam)
		var aqui := id == _progresso.regiao
		var conhecida := alcance.has(id)
		## O nome do mapa é o curto — "Kernvalt", não "Passo de Kernvalt". Doze
		## nomes inteiros num grafo se atropelam, e o nome longo já está no
		## título e na lista de destinos.
		var nome_curto := _nome_curto(String(MundoMapa.REGIOES[id]["nome"]))
		var cor := TelaEstilo.PONTO if aqui else (
			TelaEstilo.TEXTO if conhecida else TelaEstilo.APAGADO)
		_mapa.draw_circle(c, RAIO_PONTO * _escala, Color(cor, 0.22))
		_mapa.draw_arc(c, RAIO_PONTO * _escala, 0.0, TAU, 24, cor,
			2.0 * _escala, true)
		## Onde o grupo está ganha um anel a mais. É a única informação da tela
		## que o jogador procura toda vez que abre o mapa.
		if aqui:
			_mapa.draw_arc(c, (RAIO_PONTO + 4.0) * _escala, 0.0, TAU, 24,
				TelaEstilo.PONTO, 1.0 * _escala, true)

		## O NOME, embaixo do ponto.
		##
		## A primeira versão não desenhava nome nenhum, e a captura mostrou o
		## que isso é: doze círculos idênticos. O grafo ficava bonito e não
		## dizia nada — o jogador não tem como saber qual ponto é o castelo, e
		## a lista ao lado só nomeia os VIZINHOS, então o resto do mundo era
		## anônimo. Um mapa sem topônimo não é mapa.
		var fonte := _mapa.get_theme_default_font()
		var corpo := int(11.0 * _escala)
		var largura := fonte.get_string_size(nome_curto,
			HORIZONTAL_ALIGNMENT_LEFT, -1.0, corpo).x
		_mapa.draw_string(fonte,
			c + Vector2(-largura * 0.5, (RAIO_PONTO + 14.0) * _escala),
			nome_curto, HORIZONTAL_ALIGNMENT_LEFT, -1.0, corpo, cor)


## "Passo de Kernvalt" -> "Kernvalt". Corta a preposição e o que vem antes
## dela, que é a parte genérica: quase toda região do mundo se chama
## "<acidente geográfico> de <nome>", e o que identifica é o nome.
func _nome_curto(nome: String) -> String:
	var i := nome.rfind(" de ")
	return nome.substr(i + 4) if i >= 0 else nome


func _ponto(id: String, tam: Vector2) -> Vector2:
	var p: Vector2i = MundoMapa.REGIOES[id]["pos"]
	var margem := 24.0 * _escala
	var util := tam - Vector2(margem, margem) * 2.0
	return Vector2(margem, margem) + Vector2(
		util.x * (float(p.x) / (GRADE.x - 1.0)),
		util.y * (float(p.y) / (GRADE.y - 1.0)))


## --- Ajuste -------------------------------------------------------------------

func _tela() -> Vector2:
	return Vector2(get_viewport().get_visible_rect().size)


func _ajustar() -> void:
	_escala = TelaEstilo.escala_de(_tela())
	TelaEstilo.remedir_moldura(_coluna, _escala)
	_titulo.add_theme_font_size_override("font_size", int(24.0 * _escala))
	_sub.add_theme_font_size_override("font_size", int(12.0 * _escala))
	_dica.add_theme_font_size_override("font_size", int(12.0 * _escala))
	_remontar()


func _unhandled_input(evento: InputEvent) -> void:
	if not visible:
		return
	if evento.is_action_pressed("ui_cancel"):
		visible = false
		fechar.emit()
		get_viewport().set_input_as_handled()
