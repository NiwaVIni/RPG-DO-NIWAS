class_name BattleCameraController
extends Node3D

## Câmera de batalha com vida própria, no espírito de Chrono Cross: ela se
## desloca sozinha conforme o estado do combate em vez de ficar parada olhando
## a arena de um ponto fixo.
##
## **Como funciona:** este nó é o BRAÇO da câmera (o rig). Todo enquadramento
## move e gira ESTE nó; a Camera3D é filha e sua posição local guarda apenas o
## tremor. Sem essa separação, um tremor no meio de uma aproximação disputaria
## a mesma propriedade e a câmera terminaria fora do lugar — foi por isso que o
## `_reassentar` do animador precisava existir.
##
## Todo movimento passa por `_ir_para`, que mata o tween anterior antes de
## começar o novo. Não existe corte seco em lugar nenhum: mesmo uma troca de
## foco no meio de outra tem easing.

## Ponto que a câmera olha no plano geral. Vem do enquadramento aprovado
## (câmera em (0, 5.0, 5.9) inclinada -32°): é o alvo implícito daquela pose.
const CENTRO_ARENA := Vector3(0.0, 0.97, -0.55)
const PITCH_GERAL := -32.0
const DIST_GERAL := 7.6
const FOV_GERAL := 45.0

## Altura do peito, onde a ação acontece — enquadrar o pé do modelo deixaria
## a cabeça encostando na borda de cima.
const ALTURA_ALVO := 1.05

## O HUD come a faixa de baixo da tela. Mirar no peito do personagem deixava
## ele centrado na tela INTEIRA e portanto com as pernas atras dos cards. Baixar
## o ponto mirado sobe a figura no quadro; o fator e por unidade de distancia,
## porque quanto mais perto a camera esta, menos deslocamento e preciso.
##
## O plano geral NAO usa este desvio: aquele enquadramento ja foi aprovado como
## esta e mexer nele seria refazer trabalho fechado.
const DESVIO_HUD := 0.055

## Limite de giro lateral. Passando disso a camera comeca a contornar o grupo
## e os proprios companheiros entram na frente da lente - foi o que apagou o
## alvo do quadro no meio do Feroz.
const YAW_MAX := 16.0
## Quanto a câmera se inclina para o lado da ação, em graus por unidade de X.
const YAW_POR_X := 2.6

var camera: Camera3D
var _tw: Tween
var _tw_tremor: Tween

## Seguimento vivo: enquanto estes estiverem preenchidos, o enquadramento e
## recalculado A CADA FRAME a partir das posicoes reais dos dois nos.
##
## **Why:** um tween calcula a pose uma vez, no comeco. No Feroz o personagem
## SALTA sobre o alvo depois disso, e a camera ficava mirando o ponto onde ele
## estava - o alvo saia da tela e sobrava o atacante num chao vazio. Seguindo,
## a aproximacao acontece sozinha conforme os dois se juntam.
var _seguir_a: Node3D
var _seguir_b: Node3D
var _seguir_cfg: Dictionary = {}
## Quanto a camera "corre atras" por segundo. Alto demais vira corte seco.
const SEGUIR_VELOCIDADE := 7.0

## Passeio ocioso: enquanto o jogador nao escolheu nada, a camera nao para.
## Um plano geral imovel le como tela congelada; em Chrono Cross a camera
## respira mesmo sem acao nenhuma acontecendo.
##
## As tres oscilacoes usam periodos DIFERENTES e primos entre si de proposito.
## Com a mesma frequencia o passeio fecharia um circulo exato e leria como
## animacao em loop; desencontrados, o caminho so se repete depois de minutos.
var _livre := false
var _fase := 0.0
## Pose em torno da qual o passeio oscila. E o enquadramento ocioso que acabou
## de entrar, nao o plano geral fixo: se a camera recentrou num personagem, e
## em volta DELE que ela deriva.
var _livre_base: Dictionary = {}

## Segundos de uma volta COMPLETA em torno da arena. O passeio nao vai e volta:
## ele orbita 360 graus sem parar, entao a camera passa por tras dos inimigos e
## enquadra o grupo DE FRENTE na metade do percurso - do outro lado, ve os
## inimigos de frente.
##
## O `YAW_MAX` de 16 graus continua valendo para o enquadramento de ACAO, onde
## contornar o grupo poe um companheiro na frente da lente e apaga o alvo. O
## passeio nao tem alvo para perder, entao ignora esse limite por completo.
##
## Lento de proposito: uma volta rapida vira carrossel e embrulha o estomago.
const LIVRE_VOLTA := 52.0
## Inclinacao do passeio. Amarrada ao ciclo de distancia (ver `_pose_livre`):
## quanto mais longe, mais de cima, que e como se olha um palco inteiro.
const LIVRE_PITCH := 5.5
## Distancia media do passeio e o quanto ela varia. O extremo aberto (10.9)
## enquadra a plataforma inteira - ela tem raio 7.5, e a 45 graus de FOV a meia
## largura de tela cobre 7.8 a essa distancia. O extremo fechado (6.3) e um
## plano medio do grupo. O passeio respira entre os dois.
const LIVRE_DIST_BASE := 8.2
const LIVRE_DIST := 1.9

## Pivo do passeio. NAO e o CENTRO_ARENA: aquele ponto foi calibrado para o
## plano geral parado e fica bem a frente do elenco, entre o grupo e os
## inimigos mas puxado para o grupo. Orbitando em torno dele, o elenco escorrega
## para um canto conforme o giro abre, e sobra meia tela vazia.
##
## Aqui o pivo e o centroide real das seis marcas de combate (grupo em z ~0.4,
## inimigos em z ~-3.9), entao qualquer angulo do passeio mantem todo mundo
## centrado.
const CENTRO_PASSEIO := Vector3(0.1, 1.0, -1.75)
## Segundos de um ciclo do giro lateral. Longo: a camera precisa parecer que
## deriva, nao que balanca.
const LIVRE_PERIODO := 19.0
## O ciclo de abrir e fechar corre bem mais devagar que o giro (19 / 0.55 = 35s),
## entao o plano geral e o plano medio nao voltam sempre no mesmo angulo.
const LIVRE_RITMO_DIST := 0.55

## Quanto a orbita SOBE ao passar pelo lado oposto, em graus de inclinacao, e
## quanto ela se afasta junto.
##
## **Why:** o pivo do passeio fica entre as duas fileiras. Vindo de tras, a
## fileira de inimigos passa entre a lente e o grupo e um deles enche meia tela.
## Afastar corrige pouco - a dominancia cai so na proporcao das distancias, e
## encolhe o elenco todo junto. Subir ataca o mesmo problema pelo termo da
## altura, que pesa muito mais: a 47 graus a fileira da frente desce para o
## rodape e a de tras aparece inteira por cima dela, sem ninguem encolher.
##
## Fechar a lente para comprimir a perspectiva seria a saida classica, mas
## estreita o campo e o plano aberto deixaria de pegar a plataforma inteira.
const LIVRE_PITCH_FUNDO := 14.0
const LIVRE_DIST_FUNDO := 0.9
## Suavizacao ao entrar no passeio. Baixa de proposito, para a camera escorregar
## para a trajetoria em vez de saltar para ela.
const LIVRE_VELOCIDADE := 1.6

func montar(cam: Camera3D) -> void:
	camera = cam
	if camera.get_parent() != self:
		if camera.get_parent():
			camera.get_parent().remove_child(camera)
		add_child(camera)
	camera.position = Vector3.ZERO
	camera.rotation = Vector3.ZERO
	_aplicar(_pose_geral(), true)

# ------------------------------------------------------------- enquadramentos

## Monta uma pose a partir do ponto olhado. A câmera é colocada para trás ao
## longo do próprio eixo de visão, então ela sempre termina mirando o centro —
## não é preciso ajustar posição e rotação separadamente.
func _pose(centro: Vector3, pitch: float, yaw: float, dist: float, fov: float,
		desviar := true) -> Dictionary:
	var alvo := centro
	if desviar:
		alvo.y -= dist * DESVIO_HUD
	var b := Basis.from_euler(Vector3(deg_to_rad(pitch), deg_to_rad(yaw), 0.0))
	return {
		"pos": alvo + b.z * dist,
		"rot": Vector3(pitch, yaw, 0.0),
		"fov": fov,
	}

func _pose_geral() -> Dictionary:
	return _pose(CENTRO_ARENA, PITCH_GERAL, 0.0, DIST_GERAL, FOV_GERAL, false)

## Giro base: a câmera acompanha lateralmente onde a ação está acontecendo.
func _yaw_de(centro: Vector3) -> float:
	return clampf(centro.x * YAW_POR_X, -YAW_MAX, YAW_MAX)

## Giro que coloca a câmera de lado em relação à linha ator->alvo, deixando os
## dois lado a lado no quadro em vez de um escondido atrás do outro.
##
## `mistura` controla quanto desse giro entra: 0 mantém a câmera de frente,
## 1 vai para o perfil completo. Golpes fracos usam pouco, Feroz usa bastante.
func _yaw_entre(a: Vector3, b: Vector3, base: float, mistura: float) -> float:
	var d := b - a
	d.y = 0.0
	if d.length() < 0.05:
		return base
	# Perpendicular à linha da ação, sempre escolhida do lado do jogador
	# (z positivo) — do outro lado a câmera passaria para trás dos inimigos.
	var perp := Vector3(d.z, 0.0, -d.x)
	if perp.z < 0.0:
		perp = -perp
	var yaw_perp := rad_to_deg(atan2(perp.x, perp.z))
	return clampf(lerpf(base, yaw_perp, mistura), -YAW_MAX, YAW_MAX)

## Proporcao da tela, para deduzir a abertura horizontal a partir do FOV (que
## no Godot e sempre o vertical).
const RAZAO_TELA := 16.0 / 9.0
## Altura util a enquadrar: um personagem de pe mais uma folga. E o que impede
## a camera de cortar a cabeca quando fecha o plano.
const ALTURA_CENA := 3.2

## Distancia minima para que os DOIS pontos caibam no quadro.
##
## Fixar a distancia por nivel de golpe nao funciona: no Feroz a camera chegava
## a 4.6 e o alvo simplesmente saia da tela, restando o atacante sozinho num
## chao vazio. Aqui a aproximacao e o quanto o enquadramento permitir, nao um
## numero escolhido a dedo.
func _dist_para_caber(pa: Vector3, pb: Vector3, fov: float, minimo: float,
		margem := 1.5) -> float:
	var meia_v := deg_to_rad(fov) * 0.5
	var meia_h := atan(tan(meia_v) * RAZAO_TELA)
	var d_larg := (pa.distance_to(pb) * 0.5) / maxf(0.05, tan(meia_h)) * margem
	var d_alt := (ALTURA_CENA * 0.5) / maxf(0.05, tan(meia_v))
	return clampf(maxf(d_larg, d_alt), minimo, 9.0)

func _ponto(no: Node3D) -> Vector3:
	return no.global_position + Vector3(0.0, ALTURA_ALVO, 0.0)

func _centro_de(nos: Array) -> Vector3:
	var soma := Vector3.ZERO
	var n := 0
	for no in nos:
		if no != null and is_instance_valid(no):
			soma += _ponto(no)
			n += 1
	if n == 0:
		return CENTRO_ARENA
	return soma / float(n)

# ------------------------------------------------------------------ movimento

func _aplicar(pose: Dictionary, imediato: bool, duracao := 0.5,
		trans := Tween.TRANS_SINE, easing := Tween.EASE_IN_OUT) -> void:
	# Qualquer enquadramento explicito encerra o seguimento: os dois disputando
	# a mesma transformacao dariam tranco.
	_seguir_a = null
	_seguir_b = null
	# Escolher alvo, atacar ou conjurar tira a camera do passeio na hora: a
	# deriva ociosa nao pode disputar a transformacao com um enquadramento.
	_livre = false
	if _tw and _tw.is_valid():
		_tw.kill()

	# O passeio acumula o angulo sem normalizar, entao o rig pode estar em 700
	# graus. Tweenar dali direto para uma pose de -12 faria a camera desfiar
	# duas voltas para tras. Reescrever o angulo atual como o equivalente mais
	# proximo do alvo nao move nada na tela - a pose e a mesma - mas garante que
	# o tween sempre pegue o caminho curto.
	var alvo_y := float(pose["rot"].y)
	rotation_degrees.y = alvo_y + wrapf(rotation_degrees.y - alvo_y, -180.0, 180.0)

	# Quanto maior o giro, mais tempo ele leva. Com duracao fixa, sair da orbita
	# do lado oposto virava um chicote de 180 graus em meio segundo - tecnicamente
	# um tween, na pratica quase um corte. Perto do zero o fator e 1.0, entao
	# nada muda no caso comum, inclusive no seguimento por frame do ataque.
	var giro := absf(rotation_degrees.y - alvo_y)
	duracao *= 1.0 + minf(giro / 180.0, 1.0) * 1.2

	if imediato:
		position = pose["pos"]
		rotation_degrees = pose["rot"]
		if camera:
			camera.fov = pose["fov"]
		return
	_tw = create_tween()
	_tw.set_trans(trans)
	_tw.set_ease(easing)
	_tw.set_parallel(true)
	_tw.tween_property(self, "position", pose["pos"], duracao)
	_tw.tween_property(self, "rotation_degrees", pose["rot"], duracao)
	if camera:
		_tw.tween_property(camera, "fov", pose["fov"], duracao)

func _ir_para(pose: Dictionary, duracao: float,
		trans := Tween.TRANS_SINE, easing := Tween.EASE_IN_OUT) -> void:
	_aplicar(pose, false, duracao, trans, easing)

## Passa a seguir a acao entre dois nos, recalculando o enquadramento por frame.
func _seguir(a: Node3D, b: Node3D, cfg: Dictionary) -> void:
	_aplicar(_pose_seguida(a, b, cfg), false, 0.18, Tween.TRANS_CUBIC, Tween.EASE_OUT)
	_seguir_a = a
	_seguir_b = b
	_seguir_cfg = cfg

func _pose_seguida(a: Node3D, b: Node3D, cfg: Dictionary) -> Dictionary:
	var pa := _ponto(a)
	var pb := _ponto(b)
	var centro := pa.lerp(pb, float(cfg["peso"]))
	var yaw := _yaw_entre(pa, pb, _yaw_de(centro), float(cfg["mistura"]))
	var dist := _dist_para_caber(pa, pb, float(cfg["fov"]), float(cfg["dist"]),
		float(cfg["margem"]))
	return _pose(centro, float(cfg["pitch"]), yaw, dist, float(cfg["fov"]))

func _process(delta: float) -> void:
	if _livre:
		_passear(delta)
		return
	if _seguir_a == null or _seguir_b == null:
		return
	if not is_instance_valid(_seguir_a) or not is_instance_valid(_seguir_b):
		_seguir_a = null
		_seguir_b = null
		return
	if _tw and _tw.is_valid() and _tw.is_running():
		# A entrada no enquadramento ainda esta tocando; o seguimento so assume
		# depois, senao os dois brigam pela mesma transformacao.
		return
	var alvo := _pose_seguida(_seguir_a, _seguir_b, _seguir_cfg)
	# Suavizacao exponencial: independe da taxa de quadros e nunca chega com
	# tranco, entao continua valendo a regra de nao existir corte seco.
	var t := 1.0 - exp(-SEGUIR_VELOCIDADE * delta)
	position = position.lerp(alvo["pos"], t)
	rotation_degrees = rotation_degrees.lerp(alvo["rot"], t)
	if camera:
		camera.fov = lerpf(camera.fov, float(alvo["fov"]), t)

## Pose do passeio no instante atual. As tres oscilacoes saem do mesmo relogio
## `_fase`, mas com periodos diferentes, entao o giro nunca coincide com a
## subida nem com o avanco.
func _pose_livre() -> Dictionary:
	var t := _fase * TAU / LIVRE_PERIODO
	var centro: Vector3 = _livre_base.get("centro", CENTRO_ARENA)

	# Giro continuo, contado a partir de onde a camera estava quando o passeio
	# comecou. O angulo ACUMULA (pode passar de 360) em vez de ser normalizado:
	# assim a interpolacao por frame nunca encontra o salto de +180 para -180,
	# que daria um tranco no meio da volta.
	var voltas := (_fase - float(_livre_base.get("fase0", 0.0))) / LIVRE_VOLTA
	var yaw := float(_livre_base.get("yaw", 0.0)) + voltas * 360.0

	# Abrir e fechar. Pitch sai do MESMO ciclo de proposito: afastar sem subir
	# junto deixaria a camera rasante, olhando o palco de lado e enchendo a tela
	# de chao. Afastar subindo e o movimento que revela o cenario.
	var ciclo := sin(t * LIVRE_RITMO_DIST + 0.7)
	var dist := LIVRE_DIST_BASE + ciclo * LIVRE_DIST
	var pitch := float(_livre_base.get("pitch", PITCH_GERAL)) - ciclo * LIVRE_PITCH

	# Zero de frente, 1 no lado oposto - e nao no meio do caminho, porque de
	# perfil as duas fileiras aparecem lado a lado e nao ha o que desempilhar.
	# Assim o angulo da frente, que ja estava fechado, nao muda em nada.
	var fundo := (1.0 - cos(deg_to_rad(yaw))) * 0.5
	pitch -= fundo * LIVRE_PITCH_FUNDO
	dist += fundo * LIVRE_DIST_FUNDO

	# Desvio de HUD LIGADO aqui, ao contrario do plano geral parado. Aquele
	# enquadramento e fixo e ja foi fechado com a faixa de cards no lugar; o
	# passeio chega bem mais perto que ele, e sem o desvio as pernas do grupo
	# somem atras dos cards no extremo fechado. Como o desvio e proporcional a
	# distancia, no extremo aberto ele quase nao pesa - so sobe o elenco o
	# suficiente para o vazio ficar no rodape, onde o HUD cobre, e nao no topo.
	return _pose(centro, pitch, yaw, dist,
		float(_livre_base.get("fov", FOV_GERAL)), true)

func _passear(delta: float) -> void:
	# A entrada no enquadramento ocioso ainda esta tocando: o passeio so assume
	# quando ela termina, senao os dois brigam pela mesma transformacao.
	if _tw and _tw.is_valid() and _tw.is_running():
		return
	_fase += delta
	var alvo := _pose_livre()
	var t := 1.0 - exp(-LIVRE_VELOCIDADE * delta)
	position = position.lerp(alvo["pos"], t)
	rotation_degrees = rotation_degrees.lerp(alvo["rot"], t)
	if camera:
		camera.fov = lerpf(camera.fov, float(alvo["fov"]), t)

# --------------------------------------------------------------- API pública

## 1. Estado neutro: arena inteira, grupo na frente, inimigos ao fundo.
func camera_plano_geral(duracao := 0.55) -> void:
	_ir_para(_pose_geral(), duracao)

## Fim de ação: o mesmo plano geral, com o nome que a chamada de retorno usa.
func camera_retorno(duracao := 0.55) -> void:
	camera_plano_geral(duracao)

## Passeio ocioso: a câmera deriva devagar em torno do enquadramento atual até
## que algo aconteça. Chame LOGO DEPOIS do enquadramento ocioso — o tween de
## entrada continua tocando, e o passeio só assume quando ele termina.
##
## Passe o personagem ativo para a câmera derivar em volta dele; sem ator, ela
## deriva em volta da arena. Qualquer enquadramento explícito (mira, ataque,
## magia) desliga o passeio sozinho, por `_aplicar`.
func camera_livre(ator: Node3D = null) -> void:
	# O passeio orbita o CENTRO DA ARENA, nao o personagem ativo: preso ao ator
	# ele mostraria sempre o mesmo canto do palco. O ator so puxa o centro de
	# leve, o bastante para o quadro nao esquecer de quem e a vez.
	var centro := CENTRO_PASSEIO
	if ator != null and is_instance_valid(ator):
		centro = CENTRO_PASSEIO.lerp(_ponto(ator), 0.10)

	if _livre:
		# Ja estava passeando: so atualiza o centro. Reancorar aqui seria um
		# erro sutil - esta funcao e chamada a cada `state_changed`, e como a
		# camera vem sempre com um atraso atras do alvo, reancorar toda vez
		# empurraria a ancora para tras sem parar e a volta nunca fecharia.
		_livre_base["centro"] = centro
		return

	# Entrando agora: o giro comeca EXATAMENTE onde a camera esta. Sem esta
	# ancora, retomar o passeio depois de um ataque jogaria a camera direto para
	# o ponto da orbita correspondente ao relogio, que e um salto.
	_livre_base = {
		"centro": centro, "yaw": rotation_degrees.y, "fase0": _fase,
		"pitch": PITCH_GERAL, "fov": FOV_GERAL,
	}
	# `_fase` NÃO volta a zero: reiniciar faria a câmera recomeçar sempre do
	# mesmo ângulo depois de cada ação, e o passeio leria como ciclo.
	_livre = true

## 2. Comando selecionado: aproximação discreta no personagem ativo. O peso da
## tela continua no HUD, então o centro é puxado só parcialmente para ele.
func camera_focar_ator(ator: Node3D, duracao := 0.45) -> void:
	if ator == null or not is_instance_valid(ator):
		camera_plano_geral(duracao)
		return
	# Deriva DISCRETA, nao aproximacao: no estado de comando a arena inteira
	# precisa continuar legivel (inimigos no fundo inclusive). Com 0.55 de
	# mistura a camera ia parar em cima do personagem e os inimigos saiam do
	# quadro logo no comeco da batalha.
	var centro: Vector3 = CENTRO_ARENA.lerp(_ponto(ator), 0.28)
	_ir_para(_pose(centro, -31.0, _yaw_de(centro) * 0.55, 7.3, 44.5), duracao)

## 3. Escolha de alvo: desloca o suficiente para ator e alvo ficarem os dois
## claramente visíveis. A distância cresce com a separação entre eles, senão
## um alvo lá no fundo sairia do quadro.
func camera_focar_alvo(ator: Node3D, alvo: Node3D, duracao := 0.40) -> void:
	if alvo == null or not is_instance_valid(alvo):
		camera_focar_ator(ator, duracao)
		return
	if ator == null or not is_instance_valid(ator):
		camera_focar_ator(alvo, duracao)
		return
	var pa := _ponto(ator)
	var pb := _ponto(alvo)
	var centro := (pa + pb) * 0.5
	var dist := _dist_para_caber(pa, pb, 44.0, 6.2, 1.55)
	_ir_para(_pose(centro, -29.0, _yaw_entre(pa, pb, _yaw_de(centro), 0.35), dist, 44.0), duracao)

## 4-7. Avanço do golpe. Cada nível tem seu próprio grau de aproximação, giro
## e abertura de lente — é o que separa um Fraco de um Feroz na leitura.
## `dist` aqui e um PISO, nao o valor final: a distancia real sai de
## `_dist_para_caber`, que garante atacante e alvo no mesmo quadro.
## `dist` e um PISO e `pitch` fica perto do neutro de proposito: deitar a
## camera enchia a tela de chao vazio e jogava os bonecos para debaixo do HUD.
## A diferenca entre os niveis vem da lente, do giro e do quanto o quadro pende
## para o alvo - nao de descer o ponto de vista.
const ATAQUE := [
	{"dist": 6.4, "pitch": -31.0, "fov": 45.0, "mistura": 0.12, "margem": 1.60, "peso": 0.55, "dur": 0.22},  # Fraco
	{"dist": 6.0, "pitch": -30.0, "fov": 43.0, "mistura": 0.22, "margem": 1.48, "peso": 0.58, "dur": 0.26},  # Forte
	{"dist": 5.5, "pitch": -28.0, "fov": 41.0, "mistura": 0.32, "margem": 1.36, "peso": 0.60, "dur": 0.34},  # Feroz
]

func camera_ataque(ator: Node3D, alvo: Node3D, tier: int) -> void:
	if ator == null or alvo == null:
		return
	if not is_instance_valid(ator) or not is_instance_valid(alvo):
		return
	# Segue os dois: o quadro pende para o alvo (e la que o golpe termina) e a
	# aproximacao acontece sozinha conforme o atacante avanca sobre ele.
	_seguir(ator, alvo, ATAQUE[clampi(tier, 0, 2)])

## Momento do contato: fecha mais um pouco em cima do alvo. Feroz ainda ganha
## um tremor curto, que soma por cima sem desmontar este enquadramento.
## O atacante entra na conta porque, quando o corte aparece, ele ja voltou para
## a marca dele: enquadrar so o alvo deixaria o golpe sem autor no quadro.
func camera_impacto(ator: Node3D, alvo: Node3D, tier: int) -> void:
	if alvo == null or not is_instance_valid(alvo):
		return
	var i := clampi(tier, 0, 2)
	var p: Dictionary = ATAQUE[i]
	var pb := _ponto(alvo)
	var pa := _ponto(ator) if (ator != null and is_instance_valid(ator)) else pb
	# Pende bem para o alvo: o impacto e nele.
	var centro := pa.lerp(pb, 0.72)
	var aperto: float = [0.92, 0.90, 0.86][i]
	var fov: float = float(p["fov"]) - 2.0
	var dist := _dist_para_caber(pa, pb, fov, float(p["dist"]) - 0.4,
		float(p["margem"]) * aperto)
	_ir_para(_pose(centro, float(p["pitch"]) + 2.0, _yaw_entre(pa, pb, _yaw_de(centro),
		float(p["mistura"])), dist, fov), 0.14, Tween.TRANS_QUAD, Tween.EASE_OUT)

## 8. Magia: primeiro o conjurador, para o jogador ver de onde vem.
func camera_magia(ator: Node3D, _alvos: Array = []) -> void:
	if ator == null or not is_instance_valid(ator):
		return
	var centro := _ponto(ator)
	_ir_para(_pose(centro, -26.0, _yaw_de(centro), 5.4, 40.0), 0.40)

## Depois acompanha o efeito indo até quem vai ser atingido, abrindo a lente
## quando o alvo é o grupo inteiro.
func camera_magia_impacto(alvos: Array, duracao := 0.30) -> void:
	var vivos := alvos.filter(func(a): return a != null and is_instance_valid(a))
	if vivos.is_empty():
		camera_plano_geral(duracao)
		return
	var centro := _centro_de(vivos)
	# Alvo múltiplo precisa caber: afasta e abre conforme a dispersão.
	var espalhamento := 0.0
	for a in vivos:
		espalhamento = maxf(espalhamento, _ponto(a).distance_to(centro))
	var dist := clampf(5.0 + espalhamento * 0.9, 5.0, 7.6)
	var fov := clampf(40.0 + espalhamento * 2.2, 40.0, 48.0)
	_ir_para(_pose(centro, -28.0, _yaw_de(centro), dist, fov), duracao,
		Tween.TRANS_CUBIC, Tween.EASE_OUT)

## 9. Interrupção inimiga: vira para quem cortou a vez, com giro mais marcado
## que um foco comum — a virada precisa ser sentida.
func camera_focar_interrupcao(ator: Node3D, duracao := 0.28) -> void:
	if ator == null or not is_instance_valid(ator):
		return
	var centro := _ponto(ator)
	var yaw := clampf(centro.x * YAW_POR_X * 1.6, -YAW_MAX, YAW_MAX)
	_ir_para(_pose(centro, -27.0, yaw, 5.8, 42.0), duracao,
		Tween.TRANS_CUBIC, Tween.EASE_OUT)

## 10. Troca de personagem ativo: recentragem lenta, sem parecer teleporte.
func camera_recentrar(ator: Node3D) -> void:
	camera_focar_ator(ator, 0.65)

# --------------------------------------------------------------------- tremor

## Tremor curto no impacto. Age só na posição LOCAL da câmera, então nunca
## conflita com o enquadramento que o rig está executando ao mesmo tempo.
func tremor(forca: float, duracao: float) -> void:
	if camera == null:
		return
	if _tw_tremor and _tw_tremor.is_valid():
		_tw_tremor.kill()
	_tw_tremor = create_tween()
	var passos := maxi(1, int(duracao / 0.03))
	for i in passos:
		# A amplitude decai até zerar, para a câmera assentar sozinha.
		var decai := forca * (1.0 - float(i) / float(passos))
		_tw_tremor.tween_property(camera, "position", Vector3(
			randf_range(-decai, decai), randf_range(-decai, decai), 0.0), 0.03)
	_tw_tremor.tween_property(camera, "position", Vector3.ZERO, 0.06)
