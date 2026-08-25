class_name TacticsCamera
extends Node3D

## Câmera da batalha tática.
##
## Padrão de braço: ESTE nó é o braço e carrega o enquadramento; a Camera3D é
## filha e só carrega o tremor. Misturar as duas coisas no mesmo nó faz o tremor
## contaminar a interpolação do enquadramento, e o resultado é uma câmera que
## parece embriagada durante o impacto.
##
## O ângulo é ACUMULADO, não normalizado. Um passeio de volta completa passa por
## 180°, e se o valor voltasse para -180 no meio, a interpolação daria um giro
## inteiro para trás em um quadro. A normalização só acontece na SAÍDA do
## passeio, pelo caminho curto.

## --- Enquadramento de jogo ---
const PITCH_JOGO := -42.0
## Distância de jogo. Encolheu de 14,5 quando os personagens deixaram de ser
## billboards de 1,78 e viraram modelos de 1,58: à distância antiga cada um
## ocupava sessenta pixels de uma tela de setecentos e não dava para distinguir
## quem era quem.
const DIST_JOGO := 11.2
const FOV_JOGO := 36.0
## O ponto de mira desce um pouco em relação à unidade, para o corpo dela subir
## acima da faixa de HUD no rodapé em vez de ficar atrás dela.
const DESVIO_HUD := 0.16

## Aproximação usada no golpe. Comedida de propósito: fechar até o rosto é
## bonito num quadro parado e péssimo jogando — perde-se de vista quem mais está
## em alcance, que é a informação de que o jogador precisa no turno seguinte.
const PITCH_ACAO := -34.0
const DIST_ACAO := 9.0
const FOV_ACAO := 32.0

## Plano geral, usado no início da batalha e na vitória.
const PITCH_GERAL := -46.0
const FOV_GERAL := 38.0

## --- Passeio ocioso ---
## Segundos de uma volta COMPLETA. Longo de propósito: o passeio é papel de
## parede, não um giro de apresentação.
const LIVRE_VOLTA := 78.0
## Período das oscilações de altura e distância. Incomensurável com a volta, de
## propósito — se batessem certo, o passeio viraria um loop óbvio.
const LIVRE_PERIODO := 23.0
const LIVRE_PITCH_MIN := -27.0
const LIVRE_PITCH_MAX := -52.0
## Segundos entre trocas do ponto de interesse.
const LIVRE_TROCA := 13.0
## Quanto o pivô sai do centro do campo em direção à unidade de interesse.
const LIVRE_APROXIMA := 0.62

## Segundos parado antes de o passeio começar.
const OCIOSO_ATE_PASSEAR := 6.0

## --- Volta rápida para conferência ---
##
## `-- --cam-volta 22` encurta a volta do passeio e o dispara na hora. Existe
## por uma razão de trabalho e não de jogo: a única maneira honesta de afirmar
## que uma peça de cenário não esconde ninguém É VER O CAMPO DE TODOS OS
## ÂNGULOS, e com a volta real de setenta e oito segundos uma tira de captura
## cobre vinte graus. Com vinte e dois, cobre os trezentos e sessenta.
##
## Fica no código de propósito, como o `--dbg-cam` ao lado: foi este atalho que
## mostrou que as estalactites da caverna cruzavam a lente, e esse é o tipo de
## defeito que uma captura parada nunca revela.
static func _volta_forcada() -> float:
	var args := OS.get_cmdline_user_args()
	var i := args.find("--cam-volta")
	if i >= 0 and i + 1 < args.size():
		return maxf(4.0, float(args[i + 1]))
	return 0.0

## Suavizações. Valor alto = alcança o alvo mais rápido.
const VEL_ENQUADRE := 6.0
const VEL_PASSEIO := 1.5
## O passeio entra devagar para o começo dele não parecer um empurrão.
const VEL_ENTRADA_PASSEIO := 0.9

var camera: Camera3D = null
var terreno: TerrainBuilder = null

## Ângulo horizontal atual, acumulado e sem normalizar.
var _yaw := 45.0
var _pitch := PITCH_JOGO
var _dist := DIST_JOGO
var _fov := FOV_JOGO
var _pivo := Vector3.ZERO

## Alvos que a suavização persegue.
var _yaw_alvo := 45.0
var _pitch_alvo := PITCH_JOGO
var _dist_alvo := DIST_JOGO
var _fov_alvo := FOV_JOGO
var _pivo_alvo := Vector3.ZERO

var _passeando := false
var _ocioso := 0.0
var _fase := 0.0
## Ângulo em que o passeio começou, para a volta ser contada a partir dali.
var _yaw_base := 0.0
var _fase_base := 0.0
var _interesse := Vector3.ZERO
var _desde_troca := 0.0
## Pontos que o passeio pode escolher olhar (posicao das unidades vivas).
var _candidatos: Array = []

var _tremor := 0.0
var _rng := RandomNumberGenerator.new()

## Enquanto verdadeiro, nada de passeio: tem ação acontecendo.
var _travado := false


func montar(cam: Camera3D, terra: TerrainBuilder) -> void:
	camera = cam
	terreno = terra
	_rng.randomize()
	_pivo = terra.centro()
	_pivo_alvo = _pivo
	_interesse = _pivo
	_dist = _dist_confortavel() * 1.7
	_dist_alvo = _dist
	_aplicar_imediato()


## Distância em que o campo inteiro cabe na tela. Sai do raio do terreno, então
## redesenhar o mapa não exige recalibrar a câmera na mão.
func _dist_confortavel() -> float:
	if terreno == null:
		return DIST_JOGO
	return maxf(8.0, terreno.raio() * 1.35) * _compensacao_de_tela()


## Tela estreita ve menos campo na horizontal, porque o FOV do Godot e vertical.
## Sem compensar, o mesmo enquadramento que funciona no monitor vira um tunel no
## celular em pe — e num jogo tatico perder a largura do tabuleiro e perder o
## jogo. O teto existe para o campo nao virar formiga numa tela muito estreita.
func _compensacao_de_tela() -> float:
	if camera == null:
		return 1.0
	var tam := camera.get_viewport().get_visible_rect().size
	if tam.y <= 0.0:
		return 1.0
	var proporcao := tam.x / tam.y
	if proporcao >= 1.34:
		return 1.0
	return clampf(1.34 / maxf(proporcao, 0.25), 1.0, 1.85)


## --- API que a cena chama ---

## Qualquer comando do jogador. Zera o ocioso e tira do passeio.
func acordar() -> void:
	_ocioso = 0.0
	if _passeando:
		_sair_do_passeio()


## Trava o passeio enquanto uma animação roda.
func travar(v: bool) -> void:
	_travado = v
	if v:
		acordar()


## O alvo do olhar nao e a unidade exata: e um ponto entre ela e o centro do
## campo. Focar so nela deixa metade do tabuleiro fora da tela, e num jogo
## tatico perder de vista o tabuleiro e perder a jogada.
const VIES_CENTRO := 0.34

func focar_unidade(pos: Vector3) -> void:
	acordar()
	var meio := terreno.centro() if terreno != null else pos
	_pivo_alvo = pos.lerp(meio, VIES_CENTRO) + Vector3(0.0, -DESVIO_HUD, 0.0)
	_pitch_alvo = PITCH_JOGO
	_dist_alvo = DIST_JOGO * _compensacao_de_tela()
	_fov_alvo = FOV_JOGO


## Enquadra atacante e alvo juntos, olhando do lado de fora da linha entre eles.
func focar_golpe(de: Vector3, para: Vector3) -> void:
	acordar()
	var meio: Vector3 = de.lerp(para, 0.5)
	_pivo_alvo = meio + Vector3(0.0, -DESVIO_HUD * 0.5, 0.0)
	_pitch_alvo = PITCH_ACAO
	_fov_alvo = FOV_ACAO
	## Afasta conforme a distância entre os dois, senão um golpe de longe
	## enquadra o atacante e deixa o alvo fora da tela.
	_dist_alvo = (DIST_ACAO + de.distance_to(para) * 0.55) * _compensacao_de_tela()

	## Vira para o eixo perpendicular ao golpe: de lado se lê quem bate em quem.
	var eixo := para - de
	if eixo.length() > 0.05:
		var perp := rad_to_deg(atan2(eixo.x, eixo.z)) + 90.0
		_yaw_alvo = _yaw + wrapf(perp - _yaw, -180.0, 180.0)


## O quanto ainda falta para a câmera chegar onde foi mandada, em unidades
## comparaveis entre si: 0 é chegou, 1 é um enquadramento inteiro de distância.
##
## O enquadre é suavização exponencial, e suavização exponencial nunca termina
## — ela só chega perto. Quem quiser esperar a câmera precisa de um número para
## comparar, e não de um sinal de "acabou" que nunca vem.
func resto_do_enquadre() -> float:
	return maxf(_pivo.distance_to(_pivo_alvo) / 2.0,
		maxf(absf(_yaw_alvo - _yaw) / 25.0, absf(_dist_alvo - _dist) / 3.0))


## Espera a câmera assentar antes de deixar a ação começar.
##
## O golpe é animação de QUADRO SEGURADO: o peso vem de a pose ficar parada por
## dezoito centésimos enquanto o olho a lê. Com a câmera ainda viajando, nada
## fica parado — o chão desliza sob a pose e a imobilidade, que é o efeito
## inteiro, vira apenas o boneco não acompanhando o cenário.
##
## Era o que a tira de conferência mostrava: com espera fixa de 0,28 s e
## suavização a 6 por segundo, ainda faltavam dezenove por cento do movimento
## quando a arma subia, e o resto escorria pelos oito décimos do ataque.
##
## A espera é por CHEGADA e não por relógio, porque um golpe no vizinho quase
## não move a câmera e não deve pagar o preço de um golpe do outro lado do mapa.
## O limite existe para um enquadramento impossível não travar o turno.
func esperar_enquadre(limite := 0.85, tolerancia := 0.05) -> void:
	var gasto := 0.0
	while resto_do_enquadre() > tolerancia and gasto < limite:
		await get_tree().process_frame
		gasto += get_process_delta_time()


## Enquadra um GRUPO de pontos: acha o centro deles e afasta o bastante para
## caberem todos. Usado no fim da batalha — mirar o centro geometrico do mapa
## deixava os sobreviventes na beirada, atras do painel de rodape.
func focar_grupo(pontos: Array, folga := 3.2) -> void:
	acordar()
	if pontos.is_empty():
		plano_geral()
		return

	var meio := Vector3.ZERO
	for p: Vector3 in pontos:
		meio += p
	meio /= float(pontos.size())

	## Raio do grupo: a distancia do mais afastado ate o centro.
	var raio_grupo := 0.0
	for p: Vector3 in pontos:
		raio_grupo = maxf(raio_grupo, meio.distance_to(p))

	_pivo_alvo = meio + Vector3(0.0, -DESVIO_HUD, 0.0)
	_pitch_alvo = -34.0
	_fov_alvo = FOV_JOGO
	_dist_alvo = clampf((raio_grupo + folga) * 2.0, DIST_JOGO, _dist_confortavel() * 1.6) * _compensacao_de_tela()


func plano_geral() -> void:
	acordar()
	_pivo_alvo = terreno.centro() if terreno != null else Vector3.ZERO
	_pitch_alvo = PITCH_GERAL
	_dist_alvo = _dist_confortavel()
	_fov_alvo = FOV_GERAL


## Gira a câmera em passos. É o jogador reposicionando para ver atrás de uma
## coluna — em passo fixo porque giro livre desorienta numa grade.
func girar(passos: int) -> void:
	acordar()
	_yaw_alvo += 45.0 * float(passos)


func aproximar(delta: float) -> void:
	acordar()
	_dist_alvo = clampf(_dist_alvo + delta, 5.0, _dist_confortavel() * 2.2)


func tremer(forca: float) -> void:
	_tremor = maxf(_tremor, forca)


## Direção "para a frente" da câmera projetada no chão, em passos de grade.
## O cursor precisa disso: com a câmera girada, apertar para cima tem que andar
## para cima NA TELA, não no eixo Z do mundo.
func direcao_de_tela(entrada: Vector2i) -> Vector2i:
	var ang := deg_to_rad(_yaw)
	## `frente` aponta do campo PARA a câmera, que na tela é para baixo; por isso
	## o menos na componente y da entrada.
	var frente := Vector2(sin(ang), cos(ang))
	var direita := Vector2(frente.y, -frente.x)
	var v := direita * float(entrada.x) - frente * float(entrada.y)
	if v.length_squared() < 0.0001:
		return Vector2i.ZERO

	## Arredonda o ÂNGULO para o quarto mais próximo, com o meio sempre para
	## CIMA. A regra de desempate é o coração desta função e vale explicar,
	## porque o jeito óbvio está errado e o defeito era enorme.
	##
	## O jeito óbvio — "fica no eixo em que o vetor é maior" — quebra
	## exatamente no ângulo em que o jogo vive. A câmera padrão está a 45°, e a
	## 45° as duas componentes de TODA seta têm o mesmo tamanho. Com o desempate
	## caindo sempre no mesmo eixo, as QUATRO setas passavam a andar no eixo X:
	##
	##   cima  -> (-1, 0)    baixo   -> (1, 0)
	##   esquerda -> (-1, 0) direita -> (1, 0)
	##
	## O cursor não conseguia sair da linha. Era o "os quadrados aparecem em
	## outra direção" que o cliente relatou: as casas de movimento estavam
	## certas, e o cursor é que não alcançava metade delas.
	##
	## Arredondar pelo ângulo com meio-para-cima resolve porque é a MESMA
	## regra para as quatro entradas, e entradas separadas por noventa graus
	## continuam separadas por noventa graus depois de arredondadas. A 45° cada
	## seta cai no eixo vizinho no sentido horário — o giro fica um passo fora
	## do esperado, e continua sendo um giro certo, com os quatro lados
	## alcançáveis, que é o que importa.
	var quarto := int(floor(atan2(v.y, v.x) / (PI * 0.5) + 0.5)) % 4
	match posmod(quarto, 4):
		0:
			return Vector2i(1, 0)
		1:
			return Vector2i(0, 1)
		2:
			return Vector2i(-1, 0)
		_:
			return Vector2i(0, -1)


func esta_passeando() -> bool:
	return _passeando


## --- Ciclo ---

## Diagnostico do passeio, ligado por --dbg-cam. Fica no codigo de proposito:
## foi o que revelou que a trava da camera so ligava e nunca desligava, e esse
## e o tipo de defeito que nao aparece em captura de tela.
var _dbg := 0.0
var _dbg_ligado := OS.get_cmdline_user_args().has("--dbg-cam")
## Zero quando o passeio é o normal do jogo.
var _volta := _volta_forcada()

func _process(delta: float) -> void:
	if _dbg_ligado:
		_dbg += delta
		if _dbg >= 1.0:
			_dbg = 0.0
			print("CAM passeando=%s travado=%s ocioso=%.1f fase=%.1f base=%.1f yaw=%.1f alvo=%.1f" % [
				str(_passeando), str(_travado), _ocioso, _fase, _fase_base, _yaw, _yaw_alvo])

	if not _travado:
		_ocioso += delta
		if not _passeando and _ocioso >= (0.4 if _volta > 0.0 else OCIOSO_ATE_PASSEAR):
			_entrar_no_passeio()

	if _passeando:
		_passear(delta)

	var t := 1.0 - exp(-(VEL_PASSEIO if _passeando else VEL_ENQUADRE) * delta)
	## Na entrada do passeio a suavização é ainda mais lenta, para a transição
	## do enquadramento de jogo para o panorâmico não ter arranque.
	if _passeando and _fase - _fase_base < 3.0:
		t = 1.0 - exp(-VEL_ENTRADA_PASSEIO * delta)

	_pivo = _pivo.lerp(_pivo_alvo, t)
	_yaw = lerpf(_yaw, _yaw_alvo, t)
	_pitch = lerpf(_pitch, _pitch_alvo, t)
	_dist = lerpf(_dist, _dist_alvo, t)
	_fov = lerpf(_fov, _fov_alvo, t)
	_aplicar_imediato()

	if _tremor > 0.001 and camera != null:
		_tremor = maxf(0.0, _tremor - delta * 4.0)
		camera.position = Vector3(
			_rng.randf_range(-1.0, 1.0), _rng.randf_range(-1.0, 1.0), 0.0) * _tremor * 0.12
	elif camera != null:
		camera.position = camera.position.lerp(Vector3.ZERO, 1.0 - exp(-14.0 * delta))


## Posiciona o braço olhando para o pivô a partir do ângulo corrente.
func _aplicar_imediato() -> void:
	var base := Basis.from_euler(Vector3(deg_to_rad(_pitch), deg_to_rad(_yaw), 0.0))
	position = _pivo + base.z * _dist
	rotation_degrees = Vector3(_pitch, _yaw, 0.0)
	if camera != null:
		camera.fov = _fov


## --- Passeio ocioso ---

func _entrar_no_passeio() -> void:
	_passeando = true
	_fase_base = _fase
	_yaw_base = _yaw
	_desde_troca = LIVRE_TROCA  ## força escolher um interesse já no primeiro quadro


func _sair_do_passeio() -> void:
	_passeando = false
	## Volta o ângulo para a faixa normal pelo caminho CURTO. Sem isso a câmera
	## desfaria as voltas inteiras que acumulou passeando.
	var normalizado := wrapf(_yaw, -180.0, 180.0)
	_yaw_alvo = normalizado
	_yaw = normalizado


## Pontos que o passeio pode escolher olhar. A cena mantem isso atualizado
## com a posicao das unidades vivas.
func definir_candidatos(pontos: Array) -> void:
	_candidatos = pontos


func _passear(delta: float) -> void:
	_fase += delta
	_desde_troca += delta

	if _desde_troca >= LIVRE_TROCA:
		_desde_troca = 0.0
		## Metade das vezes o campo inteiro, metade uma unidade. A alternância é
		## o que dá ao passeio a leitura de "mostrando o cenário E o elenco".
		if _candidatos.is_empty() or _rng.randf() < 0.45:
			_interesse = terreno.centro()
		else:
			_interesse = _candidatos[_rng.randi() % _candidatos.size()]

	var meio := terreno.centro()
	_pivo_alvo = meio.lerp(_interesse, LIVRE_APROXIMA)

	## Volta completa contada desde a entrada no passeio.
	var voltas := (_fase - _fase_base) / (_volta if _volta > 0.0 else LIVRE_VOLTA)
	_yaw_alvo = _yaw_base + voltas * 360.0

	var ciclo := sin((_fase - _fase_base) * TAU / LIVRE_PERIODO)
	_pitch_alvo = lerpf(LIVRE_PITCH_MIN, LIVRE_PITCH_MAX, ciclo * 0.5 + 0.5)

	## A distância respira entre "campo inteiro" e "grupo de perto". Quando o
	## interesse é uma unidade, fecha mais — senão a aproximação não se nota.
	var confortavel := _dist_confortavel()
	## O piso minimo importa: abaixo disso a camera entra no terreno e o quadro
	## vira um paredao de pedra. Aproximar so vale enquanto ainda se ve o campo.
	var perto := confortavel * (0.88 if _interesse != meio else 1.02)
	var longe := confortavel * 1.55
	var respiro := sin((_fase - _fase_base) * TAU / (LIVRE_PERIODO * 1.37)) * 0.5 + 0.5
	_dist_alvo = lerpf(perto, longe, respiro)
	_fov_alvo = FOV_GERAL
