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
var _dica: Label = null

## MODO LIVRE, so para teste: qualquer lugar do mapa abre ao confirmar,
## sem barca, sem provisao e sem o castelo do bioma anterior. Liga com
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
	## O boneco reaparece em cima do lugar onde o grupo esta.
	if MundoMapa.existe(p.regiao):
		heroi = MundoMapa.REGIOES[p.regiao]["pos"]
	visible = true
	_remontar()
	if _dica != null:
		_dica.text = _dica_do_lugar()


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
	## Sem clique (cliente, 22/09/2026): o grupo ANDA pela pintura e confirma
	## em cima do lugar. O clique nas linhas entre cidades saiu inteiro.
	_mapa.mouse_filter = Control.MOUSE_FILTER_IGNORE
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

	_dica = TelaEstilo.rotulo(DICA_ANDAR,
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

	## As setas e o controle pertencem ao boneco: botao com foco comeria a seta
	## e o Enter antes de o mapa ver.
	for caixa: Control in [_vila, _campos]:
		for b in caixa.get_children():
			if b is BaseButton:
				(b as BaseButton).focus_mode = Control.FOCUS_NONE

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


## --- O grupo anda pela pintura (cliente, 22/09/2026) -----------------------
##
## "O personagem anda livre pelo mapa com WASD, setas e controle. Cidades e
## masmorras sao pontos: o jogador chega e confirma para entrar." Ir e a pe e
## sem custo; o que continua valendo e a TRAVA: o lugar so abre se
## `MundoMapa.alcancaveis` o alcanca com os meios ganhos (barca, passagem do
## castelo) — a mesma regra de antes, agora lida no lugar e nao na estrada.
## Pintura nao tem mapa de colisao: o boneco anda por toda a arte.

## A posicao do boneco, na fracao da pintura (0..1), como o `pos` das regioes.
var heroi := Vector2(-1.0, -1.0)
## Para onde o boneco olha: baixo, cima, esquerda, direita, na tela.
var olhar := Vector2i(0, 1)
## Qual chibi de `art/mundo_herois` anda no mapa (o lider). Quem abre o mapa
## pode trocar; sem troca e o Niwa.
var arte_do_heroi := "niwa_final"
## Fracao da LARGURA da pintura por segundo: atravessa o mapa em uns 5 s.
const VELOCIDADE_HEROI := 0.20
## Quao perto do ponto, na fracao da largura, o boneco "esta" no lugar.
const RAIO_CHEGADA := 0.045
const DICA_ANDAR := "WASD / setas / controle andam    ·    Enter / A entra    ·    F / Y segue a fronteira    ·    Q / E olham outra região    ·    Esc fecha."


func _heroi_na_tela() -> bool:
	return _progresso != null and _bioma_visto == MundoMapa.bioma_de(_progresso.regiao)


## A direcao pedida agora: setas e controle pelas acoes `ui_*`, WASD a parte.
func _direcao_pedida() -> Vector2:
	var v := Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	if Input.is_physical_key_pressed(KEY_A):
		v.x -= 1.0
	if Input.is_physical_key_pressed(KEY_D):
		v.x += 1.0
	if Input.is_physical_key_pressed(KEY_W):
		v.y -= 1.0
	if Input.is_physical_key_pressed(KEY_S):
		v.y += 1.0
	return v.limit_length(1.0)


func _process(delta: float) -> void:
	if not visible or _progresso == null:
		return
	var dir := _direcao_pedida()
	if dir == Vector2.ZERO:
		return
	## Andar olhando outra regiao traz a pintura de volta para onde o grupo esta.
	if not _heroi_na_tela():
		_bioma_visto = MundoMapa.bioma_de(_progresso.regiao)
	andar(dir, delta)


## Anda o boneco. Publico para o teste. A pintura e 4:3, entao o passo em Y e
## corrigido pela proporcao: a mesma velocidade na tela nas duas direcoes.
func andar(dir: Vector2, delta: float) -> void:
	if dir == Vector2.ZERO:
		return
	heroi += Vector2(dir.x, dir.y * PROPORCAO_ARTE) * VELOCIDADE_HEROI * delta
	heroi = heroi.clamp(Vector2(0.02, 0.03), Vector2(0.98, 0.97))
	if absf(dir.x) >= absf(dir.y):
		olhar = Vector2i(1 if dir.x > 0.0 else -1, 0)
	else:
		olhar = Vector2i(0, 1 if dir.y > 0.0 else -1)
	_dica.text = _dica_do_lugar()
	_mapa.queue_redraw()


## O lugar debaixo do boneco, ou "". So os da pintura em que ele esta.
func lugar_aqui() -> String:
	if _progresso == null:
		return ""
	var melhor := ""
	var perto := RAIO_CHEGADA
	for id: String in MundoMapa.regioes_do_bioma(MundoMapa.bioma_de(_progresso.regiao)):
		var p: Vector2 = MundoMapa.REGIOES[id]["pos"]
		var d := ((p - heroi) * Vector2(1.0, 1.0 / PROPORCAO_ARTE)).length()
		if d <= perto:
			perto = d
			melhor = id
	return melhor


func _aberto(id: String) -> bool:
	return livre or MundoMapa.alcancaveis(_progresso.vencidos).has(id)


## Por que este lugar ainda nao abre: o bioma trancado, ou o meio que falta.
func _motivo_de(id: String) -> String:
	var nome := String(MundoMapa.REGIOES[id]["nome"])
	for r: Dictionary in MundoMapa.rotas_de(id):
		var meio := String(r["meio"])
		if not _progresso.meios().has(meio) and MundoMapa.MEIOS.has(meio):
			return "%s: precisa de %s." % [nome, String(MundoMapa.MEIOS[meio]["nome"])]
	return "%s: %s." % [nome, _motivo_do_bloqueio()]


## A rota que sai deste lugar para OUTRA pintura, ou vazio.
func _fronteira(id: String) -> Dictionary:
	for r: Dictionary in MundoMapa.rotas_de(id):
		if MundoMapa.bioma_de(String(r["para"])) != MundoMapa.bioma_de(id):
			return r
	return {}


func _dica_do_lugar() -> String:
	var id := lugar_aqui()
	if id == "":
		return DICA_ANDAR
	if not _aberto(id):
		return _motivo_de(id)
	var o_que := "entrar em %s" % String(MundoMapa.REGIOES[id]["nome"])
	var v := MundoMapa.vila_de(id)
	if not v.is_empty():
		o_que = "entrar em %s" % String(v["nome"])
	elif Vilas.e_masmorra(id):
		o_que = "descer em %s" % Vilas.nome(id)
	var texto := "Enter / A: %s" % o_que
	var f := _fronteira(id)
	if not f.is_empty():
		texto += "    ·    F / Y: seguir para %s" % String(
			MundoMapa.REGIOES[String(f["para"])]["nome"])
	return texto


## Confirma o lugar debaixo do boneco. Devolve "" quando entrou, ou o motivo.
## Vila e masmorra abrem direto; lugar so de batalha vira o lugar atual, e as
## batalhas dele aparecem na lista ao lado.
func confirmar() -> String:
	var id := lugar_aqui()
	if id == "":
		return "Ande até uma cidade ou masmorra para entrar."
	if not _aberto(id):
		return _motivo_de(id)
	_progresso.regiao = id
	_remontar()
	var v := MundoMapa.vila_de(id)
	if not v.is_empty():
		entrar_na_vila.emit(String(v["id"]))
	elif Vilas.e_masmorra(id):
		entrar_na_masmorra.emit(id)
	return ""


## Atravessa para a outra pintura pela rota de fronteira deste lugar (o castelo
## vencido abre a passagem). Devolve "" quando foi, ou o motivo.
func seguir_fronteira() -> String:
	var id := lugar_aqui()
	var f := _fronteira(id) if id != "" else {}
	if f.is_empty():
		return "Daqui não há fronteira."
	var para := String(f["para"])
	if not livre and not _progresso.meios().has(String(f["meio"])):
		return _motivo_de(para)
	_progresso.regiao = para
	_bioma_visto = MundoMapa.bioma_de(para)
	heroi = MundoMapa.REGIOES[para]["pos"]
	_remontar()
	_dica.text = _dica_do_lugar()
	return ""


## O quadro do chibi: 0-3 frente, 4-7 perfil (direita), 8-11 costas; o 1 de
## cada trio e o parado. A troca de quadro da caminhada e da ANIMACOES: aqui
## so se escolhe a DIRECAO, com o quadro parado dela.
func quadro_do_heroi() -> int:
	if olhar.y < 0:
		return 9
	if olhar.x != 0:
		return 5
	return 1


func _desenhar_heroi(area: Rect2) -> void:
	if not _heroi_na_tela():
		return
	var tex := _textura("res://art/mundo_herois/%s_%d.png" % [arte_do_heroi, quadro_do_heroi()])
	var pe := area.position + area.size * heroi
	var alto := 64.0 * _escala
	var larg := alto * 192.0 / 160.0
	_mapa.draw_circle(pe, 9.0 * _escala, Color(0, 0, 0, 0.40))
	if tex == null:
		_mapa.draw_circle(pe - Vector2(0, 10.0 * _escala), 8.0 * _escala, TelaEstilo.PONTO)
		return
	## O pe da folha esta na linha 152 de 160.
	var r := Rect2(pe - Vector2(larg * 0.5, alto * 152.0 / 160.0), Vector2(larg, alto))
	if olhar.x < 0:
		r = Rect2(r.position + Vector2(larg, 0), Vector2(-larg, alto))
	_mapa.draw_texture_rect(tex, r, false)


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

	for id: String in MundoMapa.regioes_do_bioma(_bioma_visto):
		_desenhar_marcador(id, area, alcance.has(id))
	_desenhar_heroi(area)

	## Região ainda fechada: a pintura aparece, escurecida, com o motivo.
	## Esconder o mundo que falta não ensina nada; mostrar e dizer o que abre
	## é o que faz o jogador querer chegar lá.
	if livre:
		aberto = true
		_rotulo_com_fundo(area.position + Vector2(10.0 * _escala, 10.0 * _escala),
			"MODO LIVRE (teste) — todo lugar abre", int(13.0 * _escala),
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
		if evento.physical_keycode == KEY_F:
			_dica.text = _ou_dica(seguir_fronteira())
			get_viewport().set_input_as_handled()
			return
	if evento is InputEventJoypadButton and evento.pressed \
			and (evento as InputEventJoypadButton).button_index == JOY_BUTTON_Y:
		_dica.text = _ou_dica(seguir_fronteira())
		get_viewport().set_input_as_handled()
		return
	if evento.is_action_pressed("ui_accept"):
		_dica.text = _ou_dica(confirmar())
		get_viewport().set_input_as_handled()
		return
	if evento.is_action_pressed("ui_cancel"):
		visible = false
		fechar.emit()
		get_viewport().set_input_as_handled()


func _ou_dica(motivo: String) -> String:
	return motivo if motivo != "" else _dica_do_lugar()
