class_name BattleFX
extends Node3D

## As folhas desenhadas de habilidade (f9). `preload`, e não `class_name`: ver o
## cabeçalho de `AnimacoesHabilidade.gd`.
const FOLHAS := preload("res://scripts/tactics3d/AnimacoesHabilidade.gd")

## Números de dano e efeitos de habilidade.
##
## Tudo desenhado com malha e Label3D, nada de arquivo de partícula. Mantém o
## projeto autossuficiente e, na prática, um efeito de PS1 é feito de poucos
## elementos grandes e rápidos — não de mil partículas finas.


## Número que salta e sobe. `cor` separa dano de cura sem o jogador ter que ler.
static func numero(pai: Node3D, pos: Vector3, texto: String, cor: Color, grande := false) -> void:
	var l := Label3D.new()
	l.text = texto
	l.font_size = 92 if grande else 64
	l.outline_size = 26
	l.outline_modulate = Color(0.04, 0.03, 0.06, 1.0)
	l.modulate = cor
	l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	## Sem teste de profundidade: o número precisa aparecer mesmo se estourar
	## dentro de uma coluna. Informação de combate nunca pode ficar escondida.
	l.no_depth_test = true
	l.pixel_size = 0.0022
	l.position = pos + Vector3(0.0, 1.3, 0.0)
	pai.add_child(l)

	## Salto curto e queda: dá peso ao impacto. Um número que só sobe reto
	## parece notificação de aplicativo.
	var tw := l.create_tween()
	tw.set_parallel(true)
	tw.tween_property(l, "position:y", l.position.y + 0.75, 0.30).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_property(l, "scale", Vector3.ONE * (1.25 if grande else 1.0), 0.16).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.chain().tween_property(l, "position:y", l.position.y + 0.45, 0.22).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.chain().tween_interval(0.24)
	tw.chain().tween_property(l, "modulate:a", 0.0, 0.28)
	tw.chain().tween_callback(l.queue_free)


## Texto curto no lugar do golpe: "Errou", "Crítico", "Pelas costas".
static func etiqueta(pai: Node3D, pos: Vector3, texto: String, cor: Color) -> void:
	var l := Label3D.new()
	l.text = texto
	l.font_size = 44
	l.outline_size = 20
	l.outline_modulate = Color(0.04, 0.03, 0.06, 1.0)
	l.modulate = cor
	l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	l.no_depth_test = true
	l.pixel_size = 0.0022
	l.position = pos + Vector3(0.0, 1.95, 0.0)
	pai.add_child(l)

	var tw := l.create_tween()
	tw.tween_property(l, "position:y", l.position.y + 0.5, 0.6).set_trans(Tween.TRANS_SINE)
	tw.parallel().tween_property(l, "modulate:a", 0.0, 0.6).set_delay(0.3)
	tw.tween_callback(l.queue_free)


## A etiqueta da AÇÃO EM CURSO, sobre a cabeça de quem age. Fica; não sobe e
## não some.
##
## É a irmã de `etiqueta` e a diferença entre as duas é toda a razão desta
## existir. `etiqueta` conta um acontecimento — "crítico", "errou", "pelas
## costas" — e por isso ela nasce, sobe e morre: o acontecimento já passou. Esta
## conta um ESTADO — "estou mirando um ataque" —, e estado que se apaga sozinho
## mente, porque o estado continua lá depois de a animação acabar.
##
## Vem do vídeo de referência, onde a palavra ATK aparece em amarelo sobre quem
## vai golpear e permanece o tempo todo em que o jogador move a mira. Ela
## responde a pergunta que a barra de baixo não responde: a barra diz QUE ação
## está escolhida, e esta diz DE QUEM ela é — e no instante da mira o cursor
## está longe do dono, muitas vezes fora do alcance da vista.
##
## Devolve o nó porque quem a criou é quem sabe quando o estado acaba. Uma
## etiqueta de estado que se limpasse sozinha por cronômetro seria a etiqueta
## de acontecimento de novo, com outro nome.
static func rotulo_acao(pai: Node3D, pos: Vector3, texto: String,
		cor := Color(1.0, 0.82, 0.22)) -> Label3D:
	var l := Label3D.new()
	l.text = texto
	l.font_size = 38
	## Contorno GROSSO, e escuro. A etiqueta fica sobre o campo de batalha, que
	## tem pedra clara, grama e sombra no mesmo quadro: sem contorno ela some
	## sobre um dos três, e qual dos três depende de onde o jogador parou.
	l.outline_size = 18
	l.outline_modulate = Color(0.05, 0.04, 0.03, 1.0)
	l.modulate = cor
	l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	l.no_depth_test = true
	l.pixel_size = 0.0026
	## ACIMA da seta de turno, e nao na altura dela.
	##
	## A 1,72 a etiqueta nascia atras do triangulo que marca de quem e a vez, e
	## as duas coisas se comiam: sobrava meia palavra de cada lado da seta. Sao
	## as duas marcas que ficam sobre a MESMA pessoa no MESMO instante, entao
	## elas nao podem disputar altura — a seta fica na cabeca, o nome da acao
	## fica acima dela.
	l.position = pos + Vector3(0.0, 2.24, 0.0)
	l.name = "RotuloAcao"
	pai.add_child(l)
	return l


## Impacto de golpe físico: um clarão curto e um anel que abre no chão.
static func impacto(pai: Node3D, pos: Vector3, cor: Color) -> void:
	_clarao(pai, pos + Vector3(0.0, 0.7, 0.0), cor, 0.5, 0.22)
	_anel(pai, pos, cor, 1.5, 0.34)


## Habilidade: sobe uma coluna de luz, estoura e abre dois anéis. `fx` escolhe o
## sabor; a cor vem da própria habilidade, então uma habilidade nova ganha
## efeito coerente sem código novo.
## `assinatura` é o id da habilidade, e serve para dois remates do MESMO elemento
## não saírem idênticos. Vazia é o caso normal: quase toda habilidade se
## contenta com o gesto da família dela.
##
## ## Por que isto passou a existir
##
## `chama`, `eco` e `gelo` dividiam o MESMO ramo: mesmas formas, mesmos tempos,
## e só a cor mudando. Três famílias elementais inteiras com um efeito só.
##
## Isso ficou visível quando o bestiario e a rede cresceram: **seis remates de
## seis pessoas diferentes acendem a mesma figura na mesma cor**, e a conta diz
## que **24% dos esquadrões possíveis (1056 de 4368)** põem duas dessas pessoas
## no mesmo campo. Não é canto raro: é um em cada quatro.
##
## O conserto tem duas camadas, e as duas são de FORMA, não de cor — cor
## sozinha não separa nada em quarenta pixels vistos de cima:
##
##   1. cada família elemental ganha o seu gesto: brasa SOBE, gelo vem do CHÃO,
##      eco se ESPALHA em anéis;
##   2. dentro de um par que colide, a assinatura troca o sentido do movimento.
## A família de efeito que a habilidade usa NA TELA.
##
## Em 12/09/2026 o apoio de quem não é o Reger deixou de curar e passou a
## `tipo: "mp"` com condição, mas o `fx` continuou "cura": escudo e bênção
## acendiam a coluna de cura, e na tela pareciam curar. O cliente pediu em
## 13/09/2026 cura com cara de cura e escudo com cara de escudo. A regra sai do
## que a habilidade FAZ, e não do texto do `fx`, para uma habilidade nova (ou uma
## assinatura em `Identidades`) não repetir o erro:
##   fx "cura" que cura de verdade  -> "cura"
##   fx "cura" que deixa guarda     -> "escudo"
##   fx "cura" que deixa outra coisa -> "apoio"
##   fx "cura" num GOLPE            -> "" (o clarão padrão)
## O último caso existe porque id reaproveitado herda `fx` da base: o Troco em
## Dobro do Gabideus é golpe e herdava a cura da antiga Liturgia do Círculo.
static func fx_de(s: TacticalSkill) -> String:
	if s == null:
		return ""
	if s.fx != "cura" or s.tipo == "cura":
		return s.fx
	if not s.eh_apoio():
		return ""
	return "escudo" if s.condicao == "guarda" else "apoio"


static func habilidade(pai: Node3D, pos: Vector3, cor: Color, fx: String,
		assinatura := "", casas: Array = []) -> void:
	Som.tocar("cura" if fx == "cura" else ("apoio" if fx in ["escudo", "apoio"] else "magia"))
	## Folha DESENHADA da habilidade, quando a arte já chegou (f9, 13/09/2026).
	## Vem antes de tudo: arte pintada ganha do gesto de malha. Sem folha (ou sem
	## o PNG), segue o procedural de sempre.
	##
	## `casas` são as posições de chão de TODAS as casas atingidas. Folha com
	## `por_casa` toca em cada uma: uma casa mede ~110 px na densidade dos heróis,
	## e uma cruz inteira não cabe num quadro. Sem as casas, toca só no centro.
	if assinatura != "" and FOLHAS.tem(assinatura):
		var onde: Array = [pos]
		if bool(FOLHAS.dados(assinatura).get("por_casa", false)) and not casas.is_empty():
			onde = casas
		var tocou := false
		for p: Vector3 in onde:
			if FOLHAS.tocar(pai, p, assinatura) != null:
				tocou = true
		if tocou:
			return
	if assinatura != "" and ASSINATURAS.has(assinatura):
		(Callable(BattleFX, String(ASSINATURAS[assinatura]))).call(pai, pos, cor)
		return
	match fx:
		"cura":
			## Cura SOBE EM VOLTA do corpo: dois anéis que nascem nos pés e sobem
			## até o peito, cruzes pequenas subindo e um brilho curto no coração.
			## Era uma coluna de 2,4 de altura e 0,42 de raio, que tapava o alvo, a
			## criatura do Lucca e o número que sai de cima dele. Pedido do
			## cliente em 13/09/2026: "melhore essa animação de cura".
			_anel(pai, pos, cor, 1.9, 0.50)
			_anel_subindo(pai, pos, cor.lightened(0.25), 1.15, 1.25, 0.60, 0.00)
			_anel_subindo(pai, pos, cor, 0.90, 1.55, 0.60, 0.16)
			_cruzes(pai, pos, cor.lightened(0.40), 7, 1.5)
			## Brilho pequeno e escuro na cor: na primeira captura, a 0,75 e na
			## cor cheia, ele virou uma bolha amarela acima da cabeça.
			_clarao(pai, pos + Vector3(0, 0.70, 0), cor.darkened(0.55), 0.45, 0.28)
		"escudo":
			## Escudo FECHA de fora para dentro e PARA: um anel que encolhe até o
			## corpo e seis placas que acendem em volta e apagam no lugar. É o
			## contrário da cura, que sobe — o sentido do movimento separa
			## "protegeu" de "curou" antes de a cor ser lida. Era uma cúpula; na
			## captura ela saía como um cone de luz, que é coluna com outro nome.
			_anel_fechando(pai, pos, cor, 2.6, 0.34)
			_placas(pai, pos, cor, 6, 0.60)
		"apoio":
			## Bênção e foco: um anel largo e rápido e faíscas subindo. Sem coluna e
			## sem casca, para não passar por cura nem por escudo.
			_anel(pai, pos, cor, 2.4, 0.36)
			_faiscas(pai, pos, cor.lightened(0.20), 9, 1.8)
		"chama":
			## Brasa SOBE. Clarão alto, faíscas longas, anel só para dizer a área.
			_clarao(pai, pos + Vector3(0, 1.0, 0), cor, 1.6, 0.32)
			_faiscas(pai, pos, cor.lightened(0.25), 10, 2.2)
			_anel(pai, pos, cor, 2.6, 0.40)
		"gelo":
			## Gelo vem do CHÃO e é duro. Estilhaços e anéis rentes, nada de
			## clarão na altura do peito — congelar é coisa que acontece nos pés.
			_estilhacos(pai, pos, cor)
			_anel(pai, pos, cor, 3.0, 0.50)
			_anel(pai, pos, cor.lightened(0.45), 1.8, 0.34)
		"eco":
			## Eco se ESPALHA. Só anéis, em cascata, sem nenhum sólido — som não
			## tem corpo, e a ausência de estilhaço é metade do que o separa dos
			## outros dois.
			_anel(pai, pos, cor, 2.2, 0.30)
			_anel(pai, pos, cor.lightened(0.30), 3.2, 0.46)
			_anel(pai, pos, cor, 4.0, 0.60)
		"terra":
			_anel(pai, pos, cor, 3.2, 0.5)
			_estilhacos(pai, pos, cor)
		"arco":
			_anel(pai, pos, cor, 2.6, 0.26)
		_:
			_clarao(pai, pos + Vector3(0, 0.8, 0), cor, 1.1, 0.28)
			_anel(pai, pos, cor, 2.2, 0.34)


## --- Os seis remates que colidiam ---------------------------------------------
##
## ## Por que a identidade do remate vive AQUI, e não na pose do boneco
##
## Contei os dezesseis remates: **quinze são área centrada num tile, e um só
## toca corpo** (o `ronin_golpe_de_misericordia`). Naqueles quinze, o que o olho
## lê é o CHÃO: a figura que acende e o sentido em que ela se move. O corpo faz
## o mesmo gesto de sempre e ninguém repara nele, porque ninguém está olhando
## para ele.
##
## Isso explica uma economia que, sem a contagem escrita, pareceria preguiça
## daqui a três meses: a passada de POSE dos remates é de duas famílias de gesto
## (área física e área mágica) mais um gesto próprio para o remate do Ronin — e
## não dezesseis desenhos. **15/1.**
##
## Medido com `tools/FolhaRemate.tscn`, que fotografa os dois de um par nos
## mesmos instantes e conta quanto do que foi PINTADO os dois não compartilham.
## Depois deste conserto: 81%, 91% e 74% no pior instante de cada par.
##
## Cada par divide elemento, cor e forma de área. O que os separa aqui é o
## SENTIDO DO MOVIMENTO, que é o que o olho lê primeiro num tabuleiro visto de
## cima — antes da cor e muito antes do texto.
const ASSINATURAS := {
	"bradesco_incendio_curto": "_incendio_rasteiro",
	"alan_forno": "_forno_que_sobe",
	"niwa_inverno": "_gelo_que_prende",
	"mv_coro_final": "_coro_que_abre",
	"lucca_ultimo_capitulo": "_capitulo_que_fecha",
}


## Bradesco: incêndio CURTO, e curto quer dizer rasteiro. Nada sobe.
static func _incendio_rasteiro(pai: Node3D, pos: Vector3, cor: Color) -> void:
	_anel(pai, pos, cor, 4.2, 0.30)
	_anel(pai, pos, cor.lightened(0.30), 3.0, 0.22)
	_faiscas(pai, pos, cor, 12, 0.5)


## Alan: FORNO. O calor sobe e fica; o chão quase não participa.
static func _forno_que_sobe(pai: Node3D, pos: Vector3, cor: Color) -> void:
	_coluna(pai, pos, cor, 3.2, 0.75, true)
	_clarao(pai, pos + Vector3(0, 1.6, 0), cor.lightened(0.2), 1.4, 0.45)
	_faiscas(pai, pos, cor, 8, 3.0)


## Vicent: a MARÉ sobe e volta. Coluna larga e anel que abre atrás dela.
static func _mare_que_sobe(pai: Node3D, pos: Vector3, cor: Color) -> void:
	_coluna(pai, pos, cor, 2.6, 0.70, true)
	_anel(pai, pos, cor, 4.0, 0.62)
	_anel(pai, pos, cor.lightened(0.35), 2.4, 0.44)


## Niwa: o gelo PRENDE OS PÉS. Ordem da direção, e ela está certa — a
## habilidade cobra movimento, então o efeito tem de estar onde o movimento
## acontece. Nada acima do joelho, e o anel não abre: ele fecha.
static func _gelo_que_prende(pai: Node3D, pos: Vector3, cor: Color) -> void:
	_estilhacos(pai, pos, cor)
	_anel_fechando(pai, pos, cor, 3.4, 0.55)
	_anel(pai, pos, cor.lightened(0.45), 1.2, 0.30)


## MV: o coro ABRE. Quatro anéis em cascata, cada um maior e mais lento.
static func _coro_que_abre(pai: Node3D, pos: Vector3, cor: Color) -> void:
	for i in range(4):
		_anel(pai, pos, cor if i % 2 == 0 else cor.lightened(0.3),
			1.8 + 0.9 * float(i), 0.28 + 0.12 * float(i))


## Lucca: o capítulo FECHA. É o único efeito do jogo que converge, e é por isso
## que ele não se confunde com o coro nem com nada: tudo o mais no jogo abre.
static func _capitulo_que_fecha(pai: Node3D, pos: Vector3, cor: Color) -> void:
	_anel_fechando(pai, pos, cor, 4.2, 0.50)
	_anel_fechando(pai, pos, cor.lightened(0.30), 3.0, 0.38)
	_clarao(pai, pos + Vector3(0, 0.7, 0), cor, 1.0, 0.20)


## Anel que começa grande e FECHA. O contrário de `_anel`, e existe só para os
## dois remates que precisam se distinguir por sentido.
static func _anel_fechando(pai: Node3D, pos: Vector3, cor: Color, de: float,
		tempo: float) -> void:
	var m := MeshInstance3D.new()
	var toro := TorusMesh.new()
	toro.inner_radius = 0.40
	toro.outer_radius = 0.50
	toro.rings = 16
	m.mesh = toro
	m.material_override = _material(cor)
	m.position = pos + Vector3(0.0, 0.06, 0.0)
	m.scale = Vector3(de, 0.6, de)
	pai.add_child(m)

	var tw := m.create_tween()
	tw.set_parallel(true)
	tw.tween_property(m, "scale", Vector3(0.2, 1.0, 0.2), tempo) \
			.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	tw.tween_property(m.material_override, "albedo_color:a", 0.0, tempo) \
			.set_delay(tempo * 0.55)
	tw.chain().tween_callback(m.queue_free)


## --- Peças ---

static func _material(cor: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = cor
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	## Aditivo: efeito de energia soma luz em vez de tapar o que está atrás,
	## que é o que mantém a leitura tática durante a magia.
	m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	m.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	return m


static func _clarao(pai: Node3D, pos: Vector3, cor: Color, tamanho: float, tempo: float) -> void:
	var m := MeshInstance3D.new()
	var esfera := SphereMesh.new()
	esfera.radius = 0.5
	esfera.height = 1.0
	esfera.radial_segments = 10
	esfera.rings = 6
	m.mesh = esfera
	m.material_override = _material(cor)
	m.position = pos
	m.scale = Vector3.ONE * 0.2
	pai.add_child(m)

	var tw := m.create_tween()
	tw.set_parallel(true)
	tw.tween_property(m, "scale", Vector3.ONE * tamanho, tempo).set_trans(Tween.TRANS_QUINT).set_ease(Tween.EASE_OUT)
	tw.tween_property(m.material_override, "albedo_color:a", 0.0, tempo)
	tw.chain().tween_callback(m.queue_free)


## Anel horizontal que abre no chão. É o elemento que comunica ÁREA, então ele
## fica rente ao piso, onde a área realmente vale.
static func _anel(pai: Node3D, pos: Vector3, cor: Color, tamanho: float, tempo: float) -> void:
	var m := MeshInstance3D.new()
	var toro := TorusMesh.new()
	toro.inner_radius = 0.40
	toro.outer_radius = 0.50
	toro.rings = 16
	m.mesh = toro
	m.material_override = _material(cor)
	m.position = pos + Vector3(0.0, 0.06, 0.0)
	m.scale = Vector3(0.2, 1.0, 0.2)
	pai.add_child(m)

	var tw := m.create_tween()
	tw.set_parallel(true)
	tw.tween_property(m, "scale", Vector3(tamanho, 0.6, tamanho), tempo).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tw.tween_property(m.material_override, "albedo_color:a", 0.0, tempo)
	tw.chain().tween_callback(m.queue_free)


## Coluna de luz. Usada na cura, subindo — o sentido do movimento é o que
## diferencia curar de queimar antes de a cor ser processada.
static func _coluna(pai: Node3D, pos: Vector3, cor: Color, altura: float, tempo: float,
		subindo: bool, raio := 0.42) -> void:
	var m := MeshInstance3D.new()
	var cil := CylinderMesh.new()
	cil.top_radius = raio
	cil.bottom_radius = raio
	cil.height = altura
	cil.radial_segments = 10
	m.mesh = cil
	m.material_override = _material(cor)
	m.position = pos + Vector3(0.0, altura * 0.5, 0.0)
	m.scale = Vector3(0.3, 0.1 if subindo else 1.0, 0.3)
	pai.add_child(m)

	var tw := m.create_tween()
	tw.set_parallel(true)
	tw.tween_property(m, "scale", Vector3(1.0, 1.0, 1.0), tempo * 0.5).set_trans(Tween.TRANS_QUINT).set_ease(Tween.EASE_OUT)
	tw.tween_property(m.material_override, "albedo_color:a", 0.0, tempo).set_delay(tempo * 0.3)
	tw.chain().tween_callback(m.queue_free)


## Anel que nasce nos pés e SOBE, fechando um pouco. É a peça da cura: movimento
## para cima em volta do corpo, sem sólido nenhum na frente dele.
static func _anel_subindo(pai: Node3D, pos: Vector3, cor: Color, raio: float,
		altura: float, tempo: float, atraso: float) -> void:
	var m := MeshInstance3D.new()
	var toro := TorusMesh.new()
	toro.inner_radius = 0.44
	toro.outer_radius = 0.50
	toro.rings = 20
	m.mesh = toro
	var mat := _material(cor)
	mat.albedo_color.a = 0.0
	m.material_override = mat
	m.position = pos + Vector3(0.0, 0.08, 0.0)
	m.scale = Vector3(raio, 0.5, raio)
	pai.add_child(m)

	var tw := m.create_tween()
	tw.set_parallel(true)
	tw.tween_property(mat, "albedo_color:a", cor.a, 0.08).set_delay(atraso)
	tw.tween_property(m, "position:y", pos.y + altura, tempo).set_delay(atraso) \
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	tw.tween_property(m, "scale", Vector3(raio * 0.7, 0.5, raio * 0.7), tempo).set_delay(atraso)
	tw.tween_property(mat, "albedo_color:a", 0.0, tempo * 0.6).set_delay(atraso + tempo * 0.4)
	tw.chain().tween_callback(m.queue_free)


## Cruzes "+" que sobem devagar em volta do corpo. É a leitura mais antiga de
## cura em jogo de pixel. Label3D com billboard, e não malha: a cruz tem de estar
## de frente para a câmera de qualquer lado do campo.
static func _cruzes(pai: Node3D, pos: Vector3, cor: Color, quantas: int, altura: float) -> void:
	var rng := RandomNumberGenerator.new()
	rng.randomize()
	for i in range(quantas):
		var l := Label3D.new()
		l.text = "+"
		## 72 a 96: de 40 a 58, na distância da câmera de batalha, a cruz virava
		## um ponto que ninguém lia como "+".
		l.font_size = rng.randi_range(72, 96)
		l.outline_size = 16
		l.outline_modulate = Color(cor.darkened(0.55), 0.0)
		l.modulate = Color(cor, 0.0)
		l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		l.pixel_size = 0.0022
		var ang := TAU * float(i) / float(quantas) + rng.randf_range(-0.3, 0.3)
		var raio := rng.randf_range(0.30, 0.60)
		l.position = pos + Vector3(cos(ang) * raio, rng.randf_range(0.15, 0.55), sin(ang) * raio)
		pai.add_child(l)

		var tempo := rng.randf_range(0.70, 1.00)
		var atraso := rng.randf_range(0.0, 0.25)
		var tw := l.create_tween()
		tw.set_parallel(true)
		tw.tween_property(l, "modulate:a", 1.0, 0.10).set_delay(atraso)
		tw.tween_property(l, "outline_modulate:a", 1.0, 0.10).set_delay(atraso)
		tw.tween_property(l, "position:y", l.position.y + altura * rng.randf_range(0.6, 1.0), tempo) \
			.set_delay(atraso).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
		tw.tween_property(l, "modulate:a", 0.0, tempo * 0.45).set_delay(atraso + tempo * 0.55)
		tw.tween_property(l, "outline_modulate:a", 0.0, tempo * 0.45).set_delay(atraso + tempo * 0.55)
		tw.chain().tween_callback(l.queue_free)


## As placas do escudo: lâminas finas em volta do corpo, voltadas para fora, que
## chegam de um pouco mais longe, ENCOSTAM e apagam no lugar, sem subir. Placa
## em volta lê como barreira; cúpula de luz lia como coluna.
static func _placas(pai: Node3D, pos: Vector3, cor: Color, quantas: int, tempo: float,
		escala := 1.0, raio_de := 0.95, raio_para := 0.58) -> void:
	for i in range(quantas):
		var ang := TAU * float(i) / float(quantas) + 0.26
		var m := MeshInstance3D.new()
		var caixa := BoxMesh.new()
		caixa.size = Vector3(0.40, 0.62, 0.03) * escala
		m.mesh = caixa
		var mat := _material(cor)
		mat.albedo_color.a = 0.0
		m.material_override = mat
		var fora := Vector3(cos(ang), 0.0, sin(ang))
		m.position = pos + fora * raio_de + Vector3(0.0, 0.55, 0.0)
		## Placa virada para fora do corpo: o lado largo encara quem vem.
		m.rotation.y = -ang + PI * 0.5
		pai.add_child(m)

		var atraso := 0.03 * float(i)
		var tw := m.create_tween()
		tw.set_parallel(true)
		tw.tween_property(mat, "albedo_color:a", 0.55, 0.10).set_delay(atraso)
		tw.tween_property(m, "position", pos + fora * raio_para + Vector3(0.0, 0.55, 0.0), 0.18) \
			.set_delay(atraso).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		tw.tween_property(mat, "albedo_color:a", 0.0, tempo * 0.5).set_delay(atraso + tempo * 0.5)
		tw.chain().tween_callback(m.queue_free)


## Cacos que pulam do chão. Poucos e grandes, ao gosto da época.
static func _estilhacos(pai: Node3D, pos: Vector3, cor: Color) -> void:
	for i in range(7):
		var m := MeshInstance3D.new()
		var caixa := BoxMesh.new()
		caixa.size = Vector3(0.16, 0.24, 0.16)
		m.mesh = caixa
		var mat := StandardMaterial3D.new()
		mat.albedo_color = cor
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		m.material_override = mat
		m.position = pos
		pai.add_child(m)

		var ang := TAU * float(i) / 7.0
		var destino := pos + Vector3(cos(ang), 0.0, sin(ang)) * 1.1 + Vector3(0.0, 0.9, 0.0)
		var tw := m.create_tween()
		tw.tween_property(m, "position", destino, 0.22).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		tw.parallel().tween_property(m, "rotation", Vector3(ang * 2.0, ang, ang * 1.5), 0.5)
		tw.tween_property(m, "position:y", pos.y, 0.28).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		tw.parallel().tween_property(mat, "albedo_color:a", 0.0, 0.28)
		tw.tween_callback(m.queue_free)


## Subida de nivel: coluna dourada subindo, anel e faiscas. Sobe, sempre — e a
## direcao do movimento que diz "melhorou" antes de qualquer texto ser lido.
static func nivel(pai: Node3D, pos: Vector3) -> void:
	var ouro := Color(1.0, 0.86, 0.40)
	_coluna(pai, pos, ouro, 3.4, 0.85, true)
	_anel(pai, pos, ouro, 2.6, 0.55)
	_anel(pai, pos, Color(1.0, 0.96, 0.72), 1.7, 0.40)
	_faiscas(pai, pos, ouro, 12, 2.0)


## Os visuais da COMEMORAÇÃO, por nome (cliente, 24/09/2026: uma vitória própria
## para cada um dos dezesseis).
##
## Existe como despachante e não como dez chamadas espalhadas pela tabela das
## comemorações por um motivo prático: a tabela é DADO — quem escreve a
## coreografia de um herói escolhe um nome de uma lista, e não uma malha, uma
## cor de anel e um tempo. E os tijolos abaixo continuam privados, que é onde
## eles devem ficar.
##
## Os nomes são de leitura, não de elemento: "poeira" é o que sobe quando algo
## pesado encosta no chão, e serve à lança do Ronin e à coronha do Juka.
##
## ## O efeito da comemoração ENQUADRA o corpo, nunca o cobre
##
## A primeira versão usava os mesmos números do combate e a folha de contato
## mostrou por que isso não serve aqui: a faísca nasce num raio de 0,15 a 0,75
## do pé, ou seja DENTRO do boneco, e o clarão do corte abria 1,1 de largura na
## altura do peito. No combate isso é o que se quer — o efeito acontece em cima
## de quem apanha, e dura dois quadros. Numa comemoração o que o jogador está
## olhando é o personagem, e um quadrado branco na cara dele por meio segundo
## apaga justamente o que a animação existe para mostrar.
##
## Então: as faíscas saem num ANEL em volta (de 0,7 a 1,4), o clarão desce para
## a altura da arma e encolhe, e tudo perde alfa. O efeito continua lá, e o
## rosto também.
const ANEL_DA_FESTA_MIN := 0.70
const ANEL_DA_FESTA_MAX := 1.40
## Meio passo para o FUNDO. A placa do boneco escreve profundidade
## (ALPHA_CUT_DISCARD), entao o que nasce atras dela fica atras: e assim que a
## faisca some por tras do ombro em vez de passar na frente do rosto.
const ATRAS_DO_CORPO := Vector3(0.0, 0.0, -0.30)

static func comemoracao(pai: Node3D, pos: Vector3, cor: Color, qual: String) -> void:
	var suave := Color(cor.r, cor.g, cor.b, cor.a * 0.55)
	match qual:
		"anel":
			_anel(pai, pos, cor, 2.6, 0.55)
		"faiscas":
			_faiscas(pai, pos + ATRAS_DO_CORPO, cor, 10, 2.2,
				ANEL_DA_FESTA_MIN, ANEL_DA_FESTA_MAX)
		"poeira":
			## Poeira é RASTEIRA: um anel no chão e cacos baixos. A coluna que
			## estava aqui tinha o raio do combate (0,42, quase a largura do
			## boneco) e, mesmo com meia altura, virava um cilindro leitoso em
			## volta de quem acabou de vencer — a folha de contato mostrou seis
			## heróis assim.
			_anel(pai, pos, cor, 2.0, 0.45)
			_faiscas(pai, pos + ATRAS_DO_CORPO, suave, 6, 0.55, 0.45, 1.20)
		"coluna":
			## Fina e ATRÁS do corpo. A placa do boneco escreve profundidade,
			## então uma coluna estreita meio tile ao fundo passa por trás do
			## ombro e aparece acima da cabeça, que é onde ela tem de estar.
			_coluna(pai, pos + Vector3(0.0, 0.0, -0.55), suave, 3.2, 0.85, true, 0.14)
			_anel(pai, pos, cor, 2.4, 0.5)
		"cruzes":
			_cruzes(pai, pos, cor, 7, 2.2)
		"acordes":
			## Três anéis saindo um atrás do outro: é som, e som sai em ondas.
			for i in range(3):
				_anel_subindo(pai, pos, cor, 1.0 + i * 0.35, 2.1, 0.9, i * 0.16)
		"estilhacos":
			_estilhacos(pai, pos, cor)
		"paginas":
			## Páginas pequenas voando PARA FORA. As placas do combate são
			## escudo — grandes e convergindo para o corpo —, e no Lucca elas
			## tapavam o herói inteiro com cinco lajes translúcidas.
			_placas(pai, pos, cor, 9, 0.9, 0.45, 0.60, 1.45)
		"clarao":
			## Na altura da CINTURA, atrás, e menor que o corpo: é o brilho
			## saindo de quem está de pé, e não uma lua na frente dele.
			_clarao(pai, pos + Vector3(0.0, 0.45, -0.45), suave, 0.7, 0.18)
			_anel(pai, pos, cor, 2.2, 0.4)
		"corte":
			## O rastro de um corte que já passou: baixo, curto e estreito, na
			## altura em que a lâmina acabou de sair.
			_clarao(pai, pos + Vector3(0.0, 0.55, -0.30), suave, 0.6, 0.12)
			_faiscas(pai, pos + ATRAS_DO_CORPO, cor, 5, 1.2,
				ANEL_DA_FESTA_MIN, ANEL_DA_FESTA_MAX)
		_:
			celebrar(pai, pos)


## Vitoria: faiscas subindo devagar em volta de um ponto. Chamado uma vez por
## aliado de pe, para a comemoracao ser do GRUPO e nao um efeito solto no centro.
static func celebrar(pai: Node3D, pos: Vector3) -> void:
	_anel(pai, pos, Color(1.0, 0.92, 0.58), 2.2, 0.7)
	_faiscas(pai, pos, Color(1.0, 0.90, 0.55), 9, 2.6)


## Faiscas que sobem e apagam. Poucas e grandes, ao gosto da epoca — nuvem de
## particulas finas nao combina com pixel grosso.
static func _faiscas(pai: Node3D, pos: Vector3, cor: Color, quantas: int, altura: float,
		raio_min := 0.15, raio_max := 0.75) -> void:
	var rng := RandomNumberGenerator.new()
	rng.randomize()
	for i in range(quantas):
		var m := MeshInstance3D.new()
		var caixa := BoxMesh.new()
		var lado := rng.randf_range(0.07, 0.15)
		caixa.size = Vector3(lado, lado, lado)
		m.mesh = caixa
		m.material_override = _material(cor)
		var ang := rng.randf() * TAU
		var raio := rng.randf_range(raio_min, raio_max)
		m.position = pos + Vector3(cos(ang) * raio, 0.1, sin(ang) * raio)
		pai.add_child(m)

		var tempo := rng.randf_range(0.55, 1.05)
		var tw := m.create_tween()
		tw.set_parallel(true)
		tw.tween_property(m, "position:y", m.position.y + altura * rng.randf_range(0.6, 1.0), tempo).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		tw.tween_property(m, "rotation", Vector3(ang * 3.0, ang * 2.0, ang), tempo)
		tw.tween_property(m.material_override, "albedo_color:a", 0.0, tempo).set_delay(tempo * 0.35)
		tw.chain().tween_callback(m.queue_free)


## Clarao branco no impacto critico: cresce rapido e some, cobrindo o alvo por
## dois quadros. E o que faz o critico DOER na tela.
static func estouro(pai: Node3D, pos: Vector3, cor: Color) -> void:
	_clarao(pai, pos + Vector3(0.0, 0.75, 0.0), Color(1, 1, 1, 1), 2.2, 0.16)
	_anel(pai, pos, cor, 3.4, 0.32)
	_faiscas(pai, pos, cor, 8, 1.4)
