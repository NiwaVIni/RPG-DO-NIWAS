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
const PITCH_JOGO := -37.0
## Distância de jogo. Encolheu de 14,5 quando os personagens deixaram de ser
## billboards de 1,78 e viraram modelos de 1,58: à distância antiga cada um
## ocupava sessenta pixels de uma tela de setecentos e não dava para distinguir
## quem era quem.
const DIST_JOGO := 9.4
const FOV_JOGO := 36.0
## O ponto de mira desce em relação à unidade, para o corpo dela subir acima da
## faixa de HUD no rodapé em vez de ficar atrás dela.
##
## Subiu de 0,16 quando a faixa virou uma tira preta OPACA. Com o rodapé
## translúcido de antes, uma unidade meio coberta ainda dava para ver; com
## preto chapado, meio coberta é invisível — e a unidade que some é justamente
## a que está jogando o turno. O valor é o que faz o corpo inteiro caber acima
## da tira no pior caso, que é a unidade na fileira mais perto da câmera.
const DESVIO_HUD := 0.35

## O desvio de quem NAO tem faixa preta embaixo: a vila.
##
## A vila reusa esta camera inteira, e por isso herdava tambem um desvio medido
## contra uma tira opaca que ela nao tem — o rodape dela e uma linha fina de
## dica. O resultado aparecia em captura: o terco de baixo da tela era a beirada
## do mapa e a plataforma de sustentacao, e a praca ficava espremida em cima.
## Nao e enfeite: e um terco de tela gasto escondendo a HUD de outra cena.
const DESVIO_SEM_FAIXA := 0.08

## Aproximação usada no golpe. Comedida de propósito: fechar até o rosto é
## bonito num quadro parado e péssimo jogando — perde-se de vista quem mais está
## em alcance, que é a informação de que o jogador precisa no turno seguinte.
const PITCH_ACAO := -31.0
const DIST_ACAO := 9.0
const FOV_ACAO := 32.0

## Plano geral, usado no início da batalha e na vitória.
const PITCH_GERAL := -41.0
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

## --- Giro do jogador, na base do Arc the Lad III ---------------------------
##
## **Um quarto de volta por toque**, e não um oitavo.
##
## O passo era 45°, e é o que o cliente filmou como "a câmera ainda está
## esquisita". Com 45° metade dos ângulos mostra a grade de canto — a leitura
## isométrica clássica — e a outra metade mostra de frente, com as fileiras
## paralelas à tela. São duas leituras diferentes do MESMO tabuleiro, e o
## jogador tem de reaprender onde é o norte a cada toque.
##
## Com 90° partindo de `YAW_INICIAL`, os quatro ângulos são 0°, 90°, 180° e
## 270°: todos retilíneos, todos com o mesmo desenho, e o que muda é só de qual
## lado se olha. A referência não gira a câmera de jeito nenhum — isso foi
## medido, não suposto, e as resenhas da época tratam a falta como defeito. O
## giro é recurso nosso; o que se herda dela é a LEITURA, e a leitura só
## sobrevive ao giro se todos os quatro ângulos forem a mesma leitura.
const PASSO_GIRO := 90.0

## Acima disto ainda falta giro, e um toque novo é IGNORADO.
##
## Sem isto, tocar depressa empilha passos: no vídeo do cliente oito toques
## viraram uma volta completa de dois segundos e meio, com o campo rodando
## debaixo dos bonecos. Um quarto de volta de cada vez é o que faz o giro ser
## uma reposição e não um carrossel.
##
## 12° a 6,0 de suavização é cerca de 0,35 s entre toques aceitos — rápido o
## bastante para não parecer travado, lento o bastante para não empilhar.
const GIRO_EM_CURSO := 12.0

## A quina de onde se olha o tabuleiro quando ninguém girou nada ainda.
##
## **Zero: as fileiras paralelas à tela.** Era 45°, a leitura isométrica de
## canto, e o comentário que ficava aqui dizia que a zero "o campo some na
## perspectiva". Era palpite, e o palpite estava errado — a referência que o
## cliente entregou (uma hora de batalha de Arc the Lad III) foi medida quadro
## a quadro e mostra o contrário: a grade é RETILÍNEA na tela, com as colunas
## de pé e as fileiras deitadas, e os tiles saem com cerca de 200 por 118
## pixels, ou seja, um ângulo de elevação de uns 37°.
##
## A diferença não é de gosto. A vista de canto obriga o jogador a converter
## toda seta em diagonal antes de saber para onde o cursor vai; a retilínea faz
## a seta e a fileira serem a mesma coisa. É a primeira e maior das diferenças
## entre o nosso campo e o da referência, e é o que o cliente vinha chamando de
## "o layout de batalha".
##
## Os quatro ângulos do jogo são este mais 90°, 180° e 270° — todos retilíneos,
## que é o que faz o giro trocar de lado sem trocar de leitura.
const YAW_INICIAL := 0.0

## Ângulo horizontal atual, acumulado e sem normalizar.
## Quanto o olhar desce para a faixa de HUD nao cobrir quem age. Variavel, e
## nao constante, porque a vila usa esta mesma camera sem ter faixa nenhuma.
var _desvio_hud := DESVIO_HUD
var _yaw := YAW_INICIAL

## O ângulo que o JOGADOR escolheu, e para onde a câmera volta.
##
## Existe porque `focar_golpe` empresta o `yaw` para olhar o golpe de lado, e
## nada devolvia: depois de cada ataque a câmera ficava no ângulo do golpe, fora
## das quatro quinas, e o tabuleiro nunca mais voltava à leitura que o jogador
## tinha escolhido. Girar dali somava 90° a um ângulo torto e o campo ia parar
## em lugar nenhum.
var _yaw_jogador := YAW_INICIAL
var _pitch := PITCH_JOGO
var _dist := DIST_JOGO
var _fov := FOV_JOGO
var _pivo := Vector3.ZERO

## Alvos que a suavização persegue.
var _yaw_alvo := YAW_INICIAL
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
	return clampf(1.34 / maxf(proporcao, 0.25), 1.0, COMPENSACAO_MAX)


## Teto da compensação de tela. Vira constante porque o CENÁRIO precisa dele:
## quem monta o entorno tem de saber até onde a câmera pode chegar, e o caso
## mais longe é o da tela mais estreita.
const COMPENSACAO_MAX := 1.85


## Até que distância do centro do campo a câmera pode chegar, no enquadramento
## de jogo. É a fronteira que o cenário de fora não pode cruzar.
##
## Existe porque o entorno estava sendo colocado por números escolhidos à mão —
## `r + 3.5` para as ruínas, `r + 9.0` para o vale — e nenhum deles sabia onde a
## câmera anda. As ruínas soltas ficavam a 12,0 do centro num campo em que a
## câmera chega a 13,9, e com até 4 unidades de altura: uma coluna inteira entre
## a lente e o tabuleiro. O cliente filmou isso como cenário "piscando ou
## bugado", e é exatamente o que é — pedaço de cenário passando na frente do
## campo conforme a câmera gira.
##
## A conta, em duas parcelas:
##
##   o pivô sai do centro       o olhar não é a unidade exata, é um ponto entre
##                              ela e o meio do campo (`VIES_CENTRO`); no pior
##                              caso a unidade está na borda, e o pivô fica a
##                              `raio * (1 - VIES_CENTRO)` do centro;
##   a lente sai do pivô        `DIST_JOGO` na diagonal, projetada no chão pelo
##                              cosseno do pitch, e no teto da compensação de
##                              tela estreita.
##
## Quem monta cenário chama isto em vez de escolher um número. Um número
## escolhido à mão concorda com a câmera no dia em que foi escrito e para de
## concordar na primeira vez que alguém mexe na distância ou no pitch.
## `compensacao` é o afastamento extra da tela estreita, e o padrão é 1,0 —
## a tela larga, que é onde o jogo é jogado.
##
## Ela é parâmetro, e não o teto fixo, porque usar o teto aqui empurraria o
## entorno inteiro para 21 unidades do centro num campo em que a câmera de
## verdade chega a 13,9. O cenário fugiria de um enquadramento que nunca
## acontece, e o vale nem ficaria mais no lugar em que ele lê como vale.
##
## O caso da tela estreita é fechado do outro lado: `focar_unidade` não deixa a
## lente passar da fronteira do cenário. Ou seja, ou o cenário sai da frente, ou
## a câmera para antes dele — e nunca o meio-termo em que ninguém cede.
static func raio_maximo_de_orbita(raio_do_campo: float, compensacao := 1.0) -> float:
	var do_pivo := raio_do_campo * (1.0 - VIES_CENTRO)
	var da_lente := DIST_JOGO * compensacao * cos(deg_to_rad(PITCH_JOGO))
	return do_pivo + da_lente


## A maior distância de lente que ainda cabe dentro do anel de cenário.
##
## Inversa da conta de cima: dado que o entorno começa em `fronteira`, até onde
## a lente pode recuar sem que uma coluna entre ela e o campo.
static func dist_que_cabe(raio_do_campo: float, fronteira: float) -> float:
	var do_pivo := raio_do_campo * (1.0 - VIES_CENTRO)
	return maxf(DIST_JOGO * 0.5,
		(fronteira - do_pivo) / cos(deg_to_rad(PITCH_JOGO)))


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
const VIES_CENTRO := 0.18

## O enquadramento de SALA, e por que ele e outro.
##
## Num campo de batalha a camera segue a UNIDADE: o tabuleiro e maior que a
## tela, e o que importa e quem esta jogando o turno. `VIES_CENTRO` de 0,18 puxa
## so um pouco para o meio, o bastante para nao perder o contexto.
##
## Um comodo cabe inteiro na tela, e ai a regra se inverte. Seguindo a pessoa, a
## sala escorrega para cima e sobra um terco de tela preta embaixo — foi o que a
## captura mostrou. Com o vies quase todo no meio do comodo, o quarto fica
## centrado e a pessoa anda dentro dele, que e o que a referencia faz: la a
## camera de interior nao segue ninguem, e fixa por comodo.
##
## A distancia tambem encolhe. Nove e meia foi medida para um tabuleiro de
## batalha; num quarto de sete por seis ela deixa o comodo pequeno no meio da
## tela e mostra o lado de fora da caixa.
const VIES_SALA := 0.88
const DIST_SALA := 7.4

## O enquadramento de POVOADO, e por que ele tambem e outro.
##
## Uma vila tem PREDIO, e predio sobe. Com a distancia de campo de batalha — que
## foi medida contra bonecos de 1,38 e pedras de meio metro — uma fachada de tres
## pavimentos e telhado sai pelo alto do quadro: o jogador ve a porta e a janela
## do terreo e nunca ve a telha. Na referencia o telhado aparece, e ele e metade
## do que faz aquela rua ter cara de rua.
##
## Dois numeros resolvem. `DIST_POVOADO` afasta a lente um metro; `ALTO_POVOADO`
## levanta o ponto de mira meio corpo — e e este que faz o trabalho, porque
## afastar sozinho encolhe a pessoa sem mostrar mais telhado.
const DIST_POVOADO := 10.6
const ALTO_POVOADO := 0.62

var _vies := VIES_CENTRO
var _dist_jogo := DIST_JOGO
var _alto := 0.0


## Passa a enquadrar como SALA. So a cena de interior chama; a batalha nunca.
func enquadrar_sala() -> void:
	_vies = VIES_SALA
	_dist_jogo = DIST_SALA
	_alto = 0.0
	_sem_teto = false


## O enquadramento de MUNDO.
##
## O vies fica em zero: aqui a camera segue a PESSOA de novo, como no combate e
## ao contrario da sala.
##
## ## Vinte e uma unidades, e nao quarenta e duas
##
## A primeira versao punha a lente a quarenta e dois para caber a ilha inteira, e
## isso era ler o pedido ao contrario. Medi o video que o cliente mandou: a tela
## de la mostra cerca de DEZESSEIS celulas de profundidade, nunca a ilha toda —
## o jogador ve o pedaco de costa em que esta e a trilha saindo dele, e a forma
## do pais ele monta andando. Um mapa que cabe inteiro na tela nao pede viagem,
## pede um clique.
##
## Vinte e um sai da conta: com FOV de trinta e seis graus, a faixa de mundo que
## a tela cobre e `2 * dist * tan(18°)`, e projetada no chao por `sin(58°)` da
## dezesseis celulas. Quem mexer neste numero refaz a conta ou mede de novo.
const DIST_MUNDO := 21.0
const PITCH_MUNDO := -58.0

var _pitch_jogo := PITCH_JOGO

## O mapa-mundi dispensa o TETO de distancia. Ver `focar_unidade`.
##
## Era uma comparacao com `DIST_MUNDO`, e comparacao de numero com numero quebra
## calada: baixar a distancia do mundo de quarenta e dois para vinte e um teria
## religado o teto sem aviso, e a ilha voltaria ao tamanho de tres tiles com o
## codigo do teto intacto e nenhum teste vermelho.
var _sem_teto := false


## Passa a enquadrar como MUNDO: lente longe e olhar mais de cima.
##
## O pitch fecha de 37 para 58 graus porque a leitura muda de assunto. Num campo
## de batalha o angulo raso e o que deixa ver a ALTURA — quem esta em cima de
## que degrau. Num mapa-mundi a altura nao decide nada e o que importa e a
## FORMA da terra; de cima, a costa aparece, e e a costa que diz onde se pode
## andar. A referencia do cliente e quase um mapa de verdade.
func enquadrar_mundo() -> void:
	_dist_jogo = DIST_MUNDO
	_pitch_jogo = PITCH_MUNDO
	_vies = 0.0
	_alto = 0.0
	_sem_teto = true


## Passa a enquadrar como POVOADO: lente um pouco mais longe e mira mais alta,
## para o telhado caber no quadro.
func enquadrar_povoado() -> void:
	_dist_jogo = DIST_POVOADO
	_alto = ALTO_POVOADO
	_sem_teto = false


func focar_unidade(pos: Vector3) -> void:
	acordar()
	## O enquadramento de jogo é o estado de repouso da batalha, e é aqui que o
	## empréstimo de `focar_golpe` é devolvido.
	retomar_angulo_do_jogador()
	var meio := terreno.centro() if terreno != null else pos
	_pivo_alvo = pos.lerp(meio, _vies) + Vector3(0.0, _alto - _desvio_hud, 0.0)
	_pitch_alvo = _pitch_jogo
	## A compensação de tela estreita afasta a lente, e afastar tem limite: o
	## entorno foi posto logo depois da órbita da tela larga, então numa tela
	## muito estreita a lente recuaria para trás do anel de ruínas e o jogador
	## veria pedra na frente do campo. Aqui ela para antes.
	##
	## Perder um pouco de largura de tabuleiro numa tela de celular em pé é
	## preço; ver o campo por trás de uma coluna não é preço, é defeito.
	var recuo := _dist_jogo * _compensacao_de_tela()
	## O teto de distancia NAO vale no mapa-mundi.
	##
	## Ele existe para a lente nao recuar para tras do anel de cenario alto de um
	## campo de batalha e mostrar pedra na frente do tabuleiro. O mundo nao tem
	## anel: tem oceano, e o oceano e para ser visto. Com o teto ligado, os
	## cinquenta e dois de distancia eram cortados para os nove e meio do combate
	## e a ilha continuava do tamanho de tres tiles.
	if terreno != null and not _sem_teto:
		var r := terreno.raio()
		recuo = minf(recuo, dist_que_cabe(r,
			TerrainBuilder.distancia_do_cenario_alto(r)))
	_dist_alvo = recuo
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


## Gira a câmera um quarto de volta. É o jogador reposicionando para ver atrás
## de uma coluna.
##
## Devolve se o giro foi aceito. Um toque durante um giro que ainda corre é
## recusado — ver `GIRO_EM_CURSO`.
func girar(passos: int) -> bool:
	acordar()
	if not aceita_giro(_yaw, _yaw_alvo):
		return false
	## Um passo por toque, mesmo que peçam três. Quem chama com `signi()` já
	## manda ±1; travar aqui também é o que impede um atalho de conferência de
	## produzir um giro que o jogo não sabe fazer.
	var passo := signi(passos)
	if passo == 0:
		return false
	_yaw_alvo += PASSO_GIRO * float(passo)
	_yaw_jogador = _yaw_alvo
	return true


## A regra do "um giro por vez", separada em função pura.
##
## Fica pura para poder ser conferida sem esperar quadro nenhum: a suavização é
## exponencial e só chega perto, então um teste que quisesse ver a câmera
## assentar teria de esperar tempo real — e teste que espera tempo real é teste
## que um dia falha por lentidão da máquina e não por defeito.
static func aceita_giro(yaw: float, yaw_alvo: float) -> bool:
	return absf(yaw_alvo - yaw) <= GIRO_EM_CURSO


## O ângulo para onde a câmera está indo, e o ângulo em que ela está.
## Existem para a conferência poder afirmar alguma coisa sobre o giro.
func angulo_alvo() -> float:
	return _yaw_alvo


func angulo() -> float:
	return _yaw


## Quantos QUARTOS DE VOLTA o jogador girou o tabuleiro, de 0 a 3, contados a
## partir de `YAW_INICIAL`.
##
## É o número que o desenho das unidades consulta para continuar ancorado ao
## chão quando a câmera muda de quina (ver `UnitSprite3D.vista_para`). Três
## cuidados, e nenhum deles é detalhe:
##
##   1. Sai de `_yaw_jogador`, e NÃO de `_yaw` nem de `_yaw_alvo`. Os dois
##      últimos são emprestados o tempo todo — `focar_golpe` vira a câmera para
##      um ângulo perpendicular ao golpe, `_passear` roda voltas inteiras — e um
##      desenho que os seguisse trocaria de vista no meio de cada ataque, que é
##      exatamente o piscar que este sistema existe para não ter.
##   2. `_yaw_jogador` só muda quando o jogador toca em girar. O desenho troca
##      UMA vez por toque, e não quadro a quadro durante a varredura.
##   3. É um quarto ASSENTADO: mesmo com o campo ainda em movimento, o valor já
##      é o de destino. Girar é uma reposição, e uma reposição tem um começo e
##      um fim, não um meio.
func quartos_do_jogador() -> int:
	return quartos_de(_yaw_jogador)


## O quarto de volta de um ângulo qualquer. Pura para o teste poder conferir os
## quatro casos sem montar câmera nenhuma.
static func quartos_de(yaw: float) -> int:
	return posmod(int(round((yaw - YAW_INICIAL) / PASSO_GIRO)), 4)


## Giro sem trava, e só para os atalhos de conferência.
##
## O JOGO nunca chama isto. As duas regras que `girar` impõe — um quarto de
## volta por toque, um giro por vez — são regras de quem joga; uma captura que
## tivesse de obedecê-las gastaria um terço de segundo por passo esperando a
## suavização, e a foto sairia no meio do caminho.
##
## Existe separado, e não como um parâmetro de `girar`, porque um parâmetro
## seria uma porta para o jogo burlar a própria regra sem que ninguém percebesse.
func girar_conferencia(graus: float) -> void:
	acordar()
	_yaw_alvo += graus
	_yaw_jogador = _yaw_alvo


## Devolve o olhar ao ângulo que o jogador escolheu, pelo caminho curto.
##
## Chamada pelo enquadramento de jogo, que é para onde a batalha sempre volta.
## O caminho curto importa: `_yaw` é acumulado e sem normalizar, então depois de
## algumas voltas a diferença bruta entre ele e o ângulo do jogador pode ser de
## vários giros inteiros — e a câmera daria essas voltas todas para chegar num
## lugar a 30° de distância.
func retomar_angulo_do_jogador() -> void:
	_yaw_alvo = _yaw + wrapf(_yaw_jogador - _yaw, -180.0, 180.0)


## Diz quanta faixa de HUD ha embaixo, em unidades de mundo. A vila chama isto
## com `DESVIO_SEM_FAIXA`; a batalha nao chama e fica com o padrao.
func definir_desvio_hud(v: float) -> void:
	_desvio_hud = maxf(0.0, v)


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
