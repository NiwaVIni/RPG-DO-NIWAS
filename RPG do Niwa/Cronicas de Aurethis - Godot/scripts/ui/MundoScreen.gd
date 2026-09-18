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
## a vencer o Porto das Velas.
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
## O jogador vai DESCER numa das cinco masmorras. E a mesma cena da vila: um
## lugar por onde se anda. O que muda e quem mora nele (ver `Vilas.bichos`).
signal entrar_na_masmorra(id: String)
## O jogador fechou o mapa.
signal fechar()

const RAIO_PONTO := 9.0

## Proporção das pinturas do Codex (1448×1086). O mapa se encaixa nela sem
## esticar: pintura deformada é pintura errada.
const PROPORCAO_ARTE := 1448.0 / 1086.0

## Cor por meio de travessia. A mesma da folha de conferência, de propósito:
## quem olhou a folha reconhece o mapa, e quem olhou o mapa reconhece a folha.
## As três passagens entre macrobiomas dividem a cor dourada: são a mesma
## coisa, uma fronteira aberta por um castelo vencido.
const COR_MEIO := {
	"a_pe": Color(0.93, 0.90, 0.80),
	"barca": Color(0.36, 0.78, 0.90),
	"passagem_ambar": Color(0.98, 0.78, 0.30),
	"passagem_fiordes": Color(0.98, 0.78, 0.30),
	"passagem_caldeiras": Color(0.98, 0.78, 0.30),
}

var _progresso: ProgressoMundo = null
var _escala := 1.0

## Qual das quatro pinturas está na tela. Abre na do lugar onde o grupo está;
## Q e E folheiam as outras, para o jogador ver o mundo inteiro sem viajar.
var _bioma_visto := ""
var _texturas := {}

var _raiz: Control = null
var _coluna: VBoxContainer = null
var _titulo: Label = null
var _sub: Label = null
var _mapa: Control = null
var _vila: VBoxContainer = null
var _campos: VBoxContainer = null
var _destinos: VBoxContainer = null
var _dica: Label = null

## MODO LIVRE, so para teste: qualquer regiao do mapa e alcancavel com um
## clique, sem estrada, sem provisao e sem o castelo do bioma anterior. Liga com
## `-- --mundo-livre` na linha de comando (ver TESTES/MUNDO_LIVRE.bat). O jogo
## normal nao tem como ligar isto: a trava de bioma e decisao do cliente
## (ADR-020), e o modo livre existe para ele conferir cidade e masmorra sem
## precisar vencer a campanha ate la.
var livre := OS.get_cmdline_user_args().has("--mundo-livre")


func _ready() -> void:
	## Acima do acampamento (50) e abaixo da rede (60): o mapa abre por cima do
	## preparo e sai de baixo da rede quando ela é chamada de dentro dele.
	layer = 52
	_montar()
	get_viewport().size_changed.connect(_ajustar)
	visible = false


func abrir(p: ProgressoMundo) -> void:
	_progresso = p
	_bioma_visto = MundoMapa.bioma_de(p.regiao)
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
	## O mapa aceita CLIQUE nos marcadores (cliente, 18/09/2026: "no mapa mundi
	## eu consiga selecionar as outras cidades e dungeons"). Antes a unica porta
	## era a lista de destinos ao lado, e o jogador clicava na cidade pintada e
	## nada acontecia.
	_mapa.mouse_filter = Control.MOUSE_FILTER_STOP
	_mapa.gui_input.connect(_clique_no_mapa)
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

	_dica = TelaEstilo.rotulo("Q / E  trocam a região do mapa    ·    Esc fecha o mapa.",
		int(12.0 * _escala),
		TelaEstilo.TEXTO_FRACO)
	_coluna.add_child(_dica)


func _remontar() -> void:
	if _progresso == null:
		return
	var r: Dictionary = MundoMapa.REGIOES.get(_progresso.regiao, {})
	_titulo.text = String(r.get("nome", "Aurethis"))
	var macro := MundoMapa.macrobioma(String(r.get("bioma", "")))
	_sub.text = "%s    ·    %s    ·    Provisões %d/%d    ·    %s" % [
		String(macro.get("nome", "")),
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

	## Masmorra da regiao atual. Nao e "vila" e nao e "campo": entrar nela nao
	## comeca batalha nenhuma — a batalha comeca quando o jogador encosta num
	## bicho la dentro. Por isso ela tem secao propria e nao entra na lista de
	## campos, onde todo botao abre uma luta.
	if Vilas.e_masmorra(_progresso.regiao):
		_vila.add_child(TelaEstilo.rotulo_hud("Masmorra",
			int(15.0 * _escala), TelaEstilo.TEXTO))
		var id_masmorra := _progresso.regiao
		var bm := TelaEstilo.botao("✦  %s" % Vilas.nome(id_masmorra),
			int(13.0 * _escala),
			func() -> void: entrar_na_masmorra.emit(id_masmorra))
		bm.tooltip_text = String(r.get("descricao", ""))
		_vila.add_child(bm)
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


func _clique_no_mapa(evento: InputEvent) -> void:
	if not (evento is InputEventMouseButton):
		return
	var m := evento as InputEventMouseButton
	if not m.pressed or m.button_index != MOUSE_BUTTON_LEFT:
		return
	var id := regiao_no_ponto(m.position)
	if id == "":
		return
	var motivo := escolher(id)
	if motivo != "" and _dica != null:
		_dica.text = motivo


## A regiao cujo marcador esta sob este ponto do mapa, ou "". So as do bioma
## que esta na tela, e com folga de dois raios: marcador pequeno e alvo ruim
## para o mouse, e o jogador clica no desenho da cidade, nao no centro exato.
func regiao_no_ponto(p: Vector2) -> String:
	if _mapa == null:
		return ""
	var area := retangulo_da_arte(_mapa.size)
	var melhor := ""
	var perto := RAIO_PONTO * _escala * 2.2
	for id: String in MundoMapa.regioes_do_bioma(_bioma_visto):
		var d := _ponto(id, area).distance_to(p)
		if d <= perto:
			perto = d
			melhor = id
	return melhor


## Vai para a regiao escolhida no mapa. Devolve "" quando foi, ou o motivo
## escrito de nao ter ido.
##
## Fora do modo livre valem as MESMAS regras da lista de destinos, e nao outras:
## estrada direta, meio de transporte e provisao. Um clique que teletransportasse
## pelo mapa seria uma segunda regra de viagem, e a lista ao lado passaria a
## mentir sobre o que custa ir.
func escolher(id: String) -> String:
	if _progresso == null or not MundoMapa.existe(id):
		return "Lugar desconhecido."
	if id == _progresso.regiao:
		return ""
	if livre:
		_progresso.regiao = id
		_bioma_visto = MundoMapa.bioma_de(id)
		_remontar()
		return ""
	for d: Dictionary in _progresso.destinos():
		if String(d["para"]) == id:
			if bool(d["pode"]):
				_viajar(id)
				return ""
			return "%s: %s" % [String(MundoMapa.REGIOES[id]["nome"]), String(d["motivo"])]
	return "%s: sem estrada direta daqui — vá por um destino da lista." % String(
		MundoMapa.REGIOES[id]["nome"])


func _viajar(para: String) -> void:
	if _progresso != null and _progresso.viajar(para):
		## Viajar para outro macrobioma troca a pintura: o mapa acompanha o grupo.
		_bioma_visto = MundoMapa.bioma_de(_progresso.regiao)
		_remontar()


## --- A pintura ----------------------------------------------------------------
##
## O mapa é a pintura do Codex do macrobioma visto, com os lugares marcados em
## cima dela. Até 16/09/2026 isto era um grafo de pontos sobre fundo liso, e o
## cliente o recusou: o mapa do mundo é o que o Codex pintou (ADR-020).

func _desenhar_mapa() -> void:
	if _progresso == null:
		return
	var tam := _mapa.size
	if tam.x <= 4.0 or tam.y <= 4.0:
		return
	if _bioma_visto == "":
		_bioma_visto = MundoMapa.bioma_de(_progresso.regiao)
	var area := retangulo_da_arte(tam)
	var macro := MundoMapa.macrobioma(_bioma_visto)
	var tex := _textura(String(macro.get("arte", "")))
	if tex != null:
		_mapa.draw_texture_rect(tex, area, false)
	else:
		_mapa.draw_rect(area, TelaEstilo.FUNDO_FORTE)

	var alcance := MundoMapa.alcancaveis(_progresso.vencidos)
	var aberto := false
	for id: String in MundoMapa.regioes_do_bioma(_bioma_visto):
		if alcance.has(id):
			aberto = true
			break

	## Rotas primeiro, para os marcadores ficarem por cima delas. Só as de
	## dentro desta pintura: a que atravessa para outra região aparece na
	## lista "Viajar para", e uma linha saindo da borda não diria para onde.
	for rota: Dictionary in MundoMapa.ROTAS:
		var de := String(rota["de"])
		var para := String(rota["para"])
		if MundoMapa.bioma_de(de) != _bioma_visto or MundoMapa.bioma_de(para) != _bioma_visto:
			continue
		var a := _ponto(de, area)
		var b := _ponto(para, area)
		var meio := String(rota["meio"])
		var tem := _progresso.meios().has(meio)
		var cor: Color = COR_MEIO.get(meio, TelaEstilo.TEXTO)
		## Contorno escuro por baixo: sobre a pintura, linha clara sem contorno
		## some nas estradas de terra.
		_mapa.draw_line(a, b, Color(0, 0, 0, 0.55), 5.0 * _escala, true)
		_mapa.draw_line(a, b, cor if tem else Color(cor, 0.35),
			(2.5 if tem else 1.5) * _escala, true)

	for id: String in MundoMapa.regioes_do_bioma(_bioma_visto):
		_desenhar_marcador(id, area, alcance.has(id))

	## Região ainda fechada: a pintura aparece, escurecida, com o motivo.
	## Esconder o mundo que falta não ensina nada; mostrar e dizer o que abre
	## é o que faz o jogador querer chegar lá.
	if livre:
		aberto = true
		_rotulo_com_fundo(area.position + Vector2(10.0 * _escala, 10.0 * _escala),
			"MODO LIVRE (teste) — clique em qualquer lugar", int(13.0 * _escala),
			TelaEstilo.PONTO)
	if not aberto:
		_mapa.draw_rect(area, Color(0, 0, 0, 0.55))
		_texto_centrado(area.get_center(), _motivo_do_bloqueio(), int(16.0 * _escala),
			TelaEstilo.TITULO)

	## Qual das quatro é esta, no canto de BAIXO: no de cima ficam o santuário e
	## a necrópole, e a primeira captura mostrou o rótulo em cima do marcador.
	var i := _indice_do_bioma(_bioma_visto)
	_rotulo_com_fundo(area.position + Vector2(10.0 * _escala, area.size.y - 32.0 * _escala),
		"Q ◀   %s  (%d/%d)   ▶ E" % [String(macro.get("nome", "")), i + 1,
			MundoMapa.MACROBIOMAS.size()],
		int(14.0 * _escala), TelaEstilo.TITULO)


func _desenhar_marcador(id: String, area: Rect2, conhecida: bool) -> void:
	var c := _ponto(id, area)
	var r: Dictionary = MundoMapa.REGIOES[id]
	var aqui := id == _progresso.regiao
	var cor := TelaEstilo.PONTO if aqui else (
		Color(1, 1, 1) if conhecida else Color(0.70, 0.70, 0.70))
	var raio := RAIO_PONTO * _escala
	var tipo := String(r.get("tipo", "vila"))
	## Vila é círculo, castelo é losango maior, dungeon é quadrado: dá para ler o
	## mapa sem abrir nome nenhum.
	match tipo:
		"castelo":
			var pts := PackedVector2Array([c + Vector2(0, -raio * 1.5),
				c + Vector2(raio * 1.5, 0), c + Vector2(0, raio * 1.5),
				c + Vector2(-raio * 1.5, 0)])
			_mapa.draw_colored_polygon(pts, Color(0, 0, 0, 0.65))
			pts.append(pts[0])
			_mapa.draw_polyline(pts, cor, 2.5 * _escala, true)
		"dungeon":
			var q := Rect2(c - Vector2(raio, raio), Vector2(raio, raio) * 2.0)
			_mapa.draw_rect(q, Color(0, 0, 0, 0.65))
			_mapa.draw_rect(q, cor, false, 2.5 * _escala)
		_:
			_mapa.draw_circle(c, raio, Color(0, 0, 0, 0.65))
			_mapa.draw_arc(c, raio, 0.0, TAU, 24, cor, 2.5 * _escala, true)
	## Onde o grupo está ganha um anel a mais. É a única informação da tela
	## que o jogador procura toda vez que abre o mapa.
	if aqui:
		_mapa.draw_arc(c, raio + 6.0 * _escala, 0.0, TAU, 32, TelaEstilo.PONTO,
			2.0 * _escala, true)
	_rotulo_com_fundo(c + Vector2(0, raio * 1.6 + 4.0 * _escala),
		String(r["nome"]), int(12.0 * _escala), cor, true)


## Texto com uma faixa escura por trás. Sobre a pintura, texto solto não se lê.
func _rotulo_com_fundo(onde: Vector2, texto: String, corpo: int, cor: Color,
		centrado := false) -> void:
	var fonte := _mapa.get_theme_default_font()
	var med := fonte.get_string_size(texto, HORIZONTAL_ALIGNMENT_LEFT, -1.0, corpo)
	var x := onde.x - (med.x * 0.5 if centrado else 0.0)
	var folga := 4.0 * _escala
	_mapa.draw_rect(Rect2(Vector2(x - folga, onde.y), med + Vector2(folga * 2.0, folga)),
		Color(0, 0, 0, 0.62))
	_mapa.draw_string(fonte, Vector2(x, onde.y + med.y - folga * 0.5), texto,
		HORIZONTAL_ALIGNMENT_LEFT, -1.0, corpo, cor)


func _texto_centrado(centro: Vector2, texto: String, corpo: int, cor: Color) -> void:
	_rotulo_com_fundo(centro, texto, corpo, cor, true)


func _motivo_do_bloqueio() -> String:
	var i := _indice_do_bioma(_bioma_visto)
	if i <= 0:
		return "Região fechada"
	var anterior: Dictionary = MundoMapa.MACROBIOMAS[i - 1]
	var castelo := String(MundoMapa.REGIOES[String(anterior["castelo"])]["nome"])
	return "Fechada — vença o %s" % castelo


func _indice_do_bioma(id: String) -> int:
	for i in MundoMapa.MACROBIOMAS.size():
		if String(MundoMapa.MACROBIOMAS[i]["id"]) == id:
			return i
	return 0


func _textura(caminho: String) -> Texture2D:
	if caminho == "":
		return null
	if not _texturas.has(caminho):
		_texturas[caminho] = load(caminho) if ResourceLoader.exists(caminho) else null
	return _texturas[caminho]


## Onde a pintura fica dentro do espaço do mapa: o maior retângulo 4:3 que
## cabe, centrado. Público para o teste conferir que a arte não estica.
func retangulo_da_arte(tam: Vector2) -> Rect2:
	var larg := tam.x
	var alt := larg / PROPORCAO_ARTE
	if alt > tam.y:
		alt = tam.y
		larg = alt * PROPORCAO_ARTE
	return Rect2((tam - Vector2(larg, alt)) * 0.5, Vector2(larg, alt))


func _ponto(id: String, area: Rect2) -> Vector2:
	var p: Vector2 = MundoMapa.REGIOES[id]["pos"]
	return area.position + area.size * p


## Qual pintura está na tela. Público para teste e captura.
func bioma_visto() -> String:
	return _bioma_visto


func folhear(passo: int) -> void:
	var n := MundoMapa.MACROBIOMAS.size()
	var i := (_indice_do_bioma(_bioma_visto) + passo + n) % n
	_bioma_visto = String(MundoMapa.MACROBIOMAS[i]["id"])
	_mapa.queue_redraw()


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
	if evento is InputEventKey and evento.pressed and not evento.echo:
		if evento.keycode == KEY_Q:
			folhear(-1)
			get_viewport().set_input_as_handled()
			return
		if evento.keycode == KEY_E:
			folhear(1)
			get_viewport().set_input_as_handled()
			return
	if evento.is_action_pressed("ui_cancel"):
		visible = false
		fechar.emit()
		get_viewport().set_input_as_handled()
