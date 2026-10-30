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

## O passeio ocioso SÓ roda onde ele foi pedido (cliente, 24/09/2026).
##
## Na batalha ele estava ligado: bastavam seis segundos sem tocar em tecla para a
## câmera sair sozinha, trocando o que olhava, subindo e descendo o ângulo e
## respirando a distância. Quem está pensando no turno passa seis segundos parado
## o tempo todo — então, do lado de cá, o que se via era a câmera se mexendo sem
## ninguém pedir, e era isso que o cliente chamava de "câmera que gira".
##
## Continua existindo para a DEMONSTRAÇÃO (`--demonstracao` e `--demo-ocioso`),
## onde a máquina joga para alguém assistir e um quadro imóvel lê como tela
## congelada. Quem quer o passeio liga; no jogo ninguém liga.
var passeio_ligado := false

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
var _fase_base := 0.0
var _interesse := Vector3.ZERO
var _desde_troca := 0.0
## Pontos que o passeio pode escolher olhar (posicao das unidades vivas).
var _candidatos: Array = []

var _tremor := 0.0
var _rng := RandomNumberGenerator.new()

## Enquanto verdadeiro, nada de passeio: tem ação acontecendo.
var _travado := false

## --- A câmera do JOGADOR: arrastar e aproximar -------------------------------
##
## Pedido do cliente em 13/09/2026: "um sistema de movimentação de câmeras porém
## sem alterar as posições dos personagens em campo".
##
## As duas metades do pedido cabem juntas, e cabem na ADR-011, por um motivo só:
## a câmera ANDA e APROXIMA, e não GIRA. O desenho de cada boneco sai de
## `quartos_do_jogador()`, que é o ângulo; arrastar o pivô e mudar a distância
## não tocam no ângulo, então ninguém troca de vista, ninguém sai da casa e o
## golpe pelas costas continua valendo o que valia. Um giro faria o contrário —
## e foi exatamente o giro que o cliente mandou tirar em 11/09.
##
## Três regras, cada uma com o defeito que ela evita:
##
##   1. O pivô não sai do anel de `raio * (1 - VIES_CENTRO)`. É a mesma fronteira
##      que `raio_maximo_de_orbita` usa para afastar o cenário alto; arrastar para
##      fora dela poria coluna de ruína entre a lente e o campo.
##   2. Com a câmera na mão do jogador, o passeio ocioso NÃO começa. Ele levaria
##      o olhar embora seis segundos depois de o jogador escolher o que ver.
##   3. A APROXIMAÇÃO fica de um turno para o outro; o arraste não. O começo do
##      turno recentraliza em quem joga — é quando o jogador precisa achar o
##      boneco —, mas quem escolheu ver o campo mais de perto continua perto.

## Unidades de mundo por segundo com a tecla segurada.
const ARRASTE_VEL := 7.5
const DIST_MINIMA := 5.0
## Quanto a aproximação guardada pode somar ou tirar da distância de jogo.
const APROXIMA_MAX := 4.5

## Ate onde a lente pode BAIXAR quando o jogador afasta.
##
## Afastar sozinho nao basta, e a geometria diz por que. O cenario alto forma um
## anel em volta do campo (`TerrainBuilder.distancia_do_cenario_alto`), e o que
## esse anel limita e o quanto a lente avanca NO CHAO — `dist * cos(pitch)` —, e
## nao a distancia em si. No angulo de jogo isso trancava o afastamento em 11,3
## unidades contra as 9,4 do padrao: o botao existia e quase nao fazia nada.
## Olhando mais de cima, a mesma distancia ocupa menos chao, e a lente cabe onde
## nao cabia. Por isso o afastamento tambem inclina a camera — e so o quanto
## precisar, quadro a quadro.
##
## Sessenta e dois graus e o limite porque acima disso o tabuleiro vira planta
## baixa e o RELEVO some, e relevo e metade do que este jogo tem de tatico.
const PITCH_AFASTADO := -62.0

var _manual := false
var _aproximacao := 0.0
## O que o enquadramento esta olhando, sem o arraste do jogador. `aproximar`
## precisa dele para refazer a mira ao afastar sem desfazer o arraste.
var _foco := Vector3.ZERO
## O quanto o jogador arrastou o olhar para longe do enquadramento. Guardado
## separado do pivô porque o afastamento o RECALCULA: ver `_aplicar_arrasto`.
var _arrasto := Vector3.ZERO
## Enquadramento em que o CAMPO INTEIRO cabe: a ponta de fora do zoom. Medido
## em `_medir_campo_inteiro`, e refeito quando o campo ou a tela mudam.
var _campo_dist := 0.0
var _campo_pitch := PITCH_JOGO
var _campo_tela := Vector2.ZERO


## Arrasta o olhar `tela` unidades de mundo nos eixos da TELA: x para a direita,
## y para baixo. Nunca mexe no ângulo.
func arrastar(tela: Vector2) -> void:
	if tela == Vector2.ZERO:
		return
	acordar()
	_manual = true
	var ang := deg_to_rad(_yaw)
	var direita := Vector3(cos(ang), 0.0, -sin(ang))
	## Para baixo na tela é na direção da lente, que fica em +Z no ângulo zero.
	var para_a_lente := Vector3(sin(ang), 0.0, cos(ang))
	_arrasto += direita * tela.x + para_a_lente * tela.y
	_aplicar_arrasto()


## Põe o olhar onde o enquadramento pede, mais o que o jogador arrastou.
##
## O arraste ENCOLHE conforme a lente afasta, e é zero no campo inteiro. Não é
## enfeite: com o campo todo na tela não há para onde arrastar — e, se houvesse,
## o olhar sairia do anel e a lente acabaria atrás do cenário alto. A conferência
## pegou exatamente isso: arrastar até a borda e depois afastar ao máximo punha
## a lente a 22,7 do centro num campo cujo cenário começa em 16,0.
func _aplicar_arrasto() -> void:
	var teto := 1.0e9
	if terreno != null:
		teto = terreno.raio() * (1.0 - VIES_CENTRO)
	var plano := Vector2(_arrasto.x, _arrasto.z)
	if plano.length() > teto:
		plano = plano.normalized() * teto
		_arrasto = Vector3(plano.x, 0.0, plano.y)
	_pivo_alvo = _limitar_pivo(
		_pivo_base(_dist_alvo) + _arrasto * (1.0 - _fora(_dist_alvo)))


## O anel de que o olhar nao sai. Mesma fronteira que afasta o cenario alto:
## arrastar para fora dela poria coluna de ruina entre a lente e o campo.
func _limitar_pivo(p: Vector3) -> Vector3:
	if terreno == null:
		return p
	var meio := terreno.centro()
	var plano := Vector2(p.x - meio.x, p.z - meio.z)
	var teto := terreno.raio() * (1.0 - VIES_CENTRO)
	if plano.length() > teto:
		plano = plano.normalized() * teto
		p.x = meio.x + plano.x
		p.z = meio.z + plano.y
	return p


## O arraste do MOUSE: o chão acompanha o ponteiro. `altura_janela` é a da
## janela, e não a do SubViewport, porque o movimento do mouse chega em pixel de
## janela.
func arrastar_pixels(relativo: Vector2, altura_janela: float) -> void:
	if altura_janela <= 0.0:
		return
	var mundo_por_px := 2.0 * _dist * tan(deg_to_rad(_fov) * 0.5) / altura_janela
	## De cima para baixo a tela cobre MAIS chão do que da esquerda para a
	## direita, porque o chão está deitado sob a lente.
	var deitado := maxf(0.2, sin(deg_to_rad(absf(_pitch))))
	arrastar(Vector2(-relativo.x * mundo_por_px, -relativo.y * mundo_por_px / deitado))


## Se o jogador está com a câmera na mão. Existe para a conferência.
func com_o_jogador() -> bool:
	return _manual


func montar(cam: Camera3D, terra: TerrainBuilder) -> void:
	camera = cam
	terreno = terra
	_rng.randomize()
	_pivo = terra.centro()
	_pivo_alvo = _pivo
	_interesse = _pivo
	_foco = _pivo
	_campo_tela = Vector2.ZERO
	## E a MEDIDA do campo inteiro também se perde aqui, não só a tela em que ela
	## foi feita. Zerar só a tela não bastava: a medida é refeita quando a tela
	## muda, e duas montagens seguidas têm a mesma tela — então um campo pequeno
	## herdava o limite de afastamento de um campo grande, e a lente recuava para
	## trás do anel de cenário. Aparecia como zoom que mostra pedra em vez de
	## tabuleiro, e só saiu do esconderijo quando o passeio ocioso parou de
	## reescrever a distância por cima.
	_campo_dist = 0.0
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
## 6,1 e nao 7,4: medido contra a foto de interior do cliente em 30/09/2026.
##
## Com 7,4 a sala de sete por seis aparecia INTEIRA e ainda sobrava quadro em
## volta — a quina de fora da caixa, a faixa da soleira e o escuro atras dela
## ocupavam o terco de baixo. Na foto de referencia nunca se ve onde o comodo
## acaba: ele continua para fora dos quatro lados, e quem corta e a borda da
## TELA.
const DIST_SALA := 6.1
## A inclinacao de interior, e o unico lugar do jogo que a usa.
##
## Cinquenta e dois graus e o angulo medido na foto do cliente: e nele que se ve
## o TAMPO do barril e do caixote — o que diz que sao recipientes e nao blocos —
## e ainda se ve a FACE da estante, que e onde a mercadoria esta. Os trinta e
## sete graus do campo de batalha existem para ler ALTURA de degrau, e um comodo
## nao tem degrau: ali o angulo raso so serve para esconder metade do chao e
## mostrar o lado de fora da parede do fundo.
## Quarenta e seis, e nao cinquenta e dois. A rodada 3 usou 52 — o angulo lido
## na foto — e a captura mostrou o que faltava na leitura: com a mira no CHAO, a
## inclinacao da foto tira a parede do fundo do quadro, e o que sobra e um
## tabuleiro de pedra visto de cima. Na referencia a parede ocupa o terco de
## cima. O angulo nao vem sozinho: vem com a altura da mira.
const PITCH_SALA := -46.0
## Quanto a mira sobe do chao, dentro de casa.
##
## E o mesmo remedio do povoado (`ALTO_POVOADO`) pelo mesmo motivo, e o motivo e
## geometrico: inclinar a lente sem levantar o alvo gira o quadro em torno do
## piso, e tudo o que esta ACIMA do piso — parede, estante, mercadoria — escorrega
## para fora por cima. Meio corpo de altura devolve a parede do fundo ao quadro
## sem desfazer o angulo que mostra o tampo dos barris.
const ALTO_SALA := 0.72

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
##
## 18/09/2026: a referencia MUDOU, e com ela os dois numeros. A foto de rua que o
## cliente mandou nao mostra telhado nenhum — a fachada sai pelo alto do quadro,
## e o que ocupa a tela e o terreo, a calcada e a gente, maior do que aqui
## (boneco de ~90 px em 736 la, ~70 px em 720 aqui). A lente chegou 1,6 mais
## perto, a mira SUBIU e deixou de puxar para o centro da praca (`_vies` zero):
## com o vies, o grupo junto das fachadas ficava no alto da tela e a fachada
## saia do quadro — a captura mostrou isso na primeira tentativa, com a mira
## baixa. Centrado no grupo, a fachada ocupa o terco de cima, como na foto.
const DIST_POVOADO := 9.0
const ALTO_POVOADO := 0.95

var _vies := VIES_CENTRO
var _dist_jogo := DIST_JOGO
var _alto := 0.0


## Passa a enquadrar como SALA. So a cena de interior chama; a batalha nunca.
func enquadrar_sala() -> void:
	_campo_dist = 0.0
	_vies = VIES_SALA
	## A distancia ACOMPANHA o tamanho do comodo, e nao e um numero so.
	##
	## `DIST_SALA` foi medida contra a sala de sete por seis, que e o tamanho de
	## quase todas. O salao de castelo tem onze por oito, e com a distancia da
	## salinha a captura mostrou o grupo cortado pela borda de baixo: a lente
	## certa para um quarto e perto demais para um salao. O fator sai da propria
	## medida — 6,1 dividido pelo raio de uma sala de sete por seis — entao o
	## comodo comum continua exatamente como foi ajustado, e so o grande afasta.
	_dist_jogo = maxf(DIST_SALA, _raio_do_comodo() * 1.32)
	_pitch_jogo = PITCH_SALA
	_alto = ALTO_SALA
	_sem_teto = false


func _raio_do_comodo() -> float:
	return 4.61 if terreno == null else terreno.raio()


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
	_campo_dist = 0.0
	_dist_jogo = DIST_MUNDO
	_pitch_jogo = PITCH_MUNDO
	_vies = 0.0
	_alto = 0.0
	_sem_teto = true


## Passa a enquadrar como POVOADO: lente um pouco mais longe e mira mais alta,
## para o telhado caber no quadro.
func enquadrar_povoado() -> void:
	_campo_dist = 0.0
	_dist_jogo = DIST_POVOADO
	## Dito de volta por escrito, e nao herdado. Desde que a sala passou a ter
	## inclinacao propria, "nao mexer no pitch" deixou de querer dizer "pitch de
	## jogo": uma lente que tivesse enquadrado uma sala antes ficaria com os
	## cinquenta e dois graus dela na rua seguinte.
	_pitch_jogo = PITCH_JOGO
	_alto = ALTO_POVOADO
	_vies = 0.0
	_sem_teto = false


## --- Onde a lente MIRA num campo de batalha ---------------------------------
##
## A camera segue a unidade da vez (guia §5), e ate 09/10/2026 ela mirava a
## unidade e so. Medido em captura, isso quebrava o enquadramento dos dois
## lados ao mesmo tempo:
##
## - o grupo nasce na BEIRADA de perto, entao a metade de baixo do quadro caia
##   fora do tabuleiro: em seis campos conferidos, de 30% a 42% da altura da
##   tela era a lateral da plataforma e o poco atras dela;
## - e o lado de la, que e onde estao os inimigos, ficava ACIMA da moldura.
##   Conferido em seis de seis; na `escarpa` os inimigos nao apareciam de jeito
##   nenhum. Num tatico isso nao e feiura: e decidir o turno sem ver o outro
##   lado.
##
## Os dois sao o mesmo defeito — a lente mirando a beirada em vez do tabuleiro.
## Mirar o centro resolveria os dois e acabaria com o "segue a unidade da vez",
## entao a mira anda do personagem PARA o centro e para no meio do caminho.
##
## O teto existe porque a fracao sozinha nao serve: num campo grande, 0,6 do
## caminho ate o centro sao muitas unidades, e quem sai do quadro passa a ser a
## propria unidade da vez. Dois e meio e pouco menos da metade da altura
## visivel do quadro (6,1 unidades a distancia de jogo), entao a unidade nunca
## se afasta mais do que isso do meio da tela.
##
## Medido em `mata`: o rodape fora do tabuleiro cai de 42% para ~12%, e o
## inimigo do alto entra inteiro. Em `vaelthar`, `escarpa` e `jardim` o ganho e
## o mesmo. Ver `tools/MedeCenarioDeBatalha.gd`.
const VIES_DO_CAMPO := 0.6
const VIES_TETO := 2.5


## A mira de batalha: a posicao da unidade, puxada para o centro do campo.
##
## Publica e aqui, e nao escondida na `TacticsScene`, porque a cobranca precisa
## perguntar a MESMA funcao que o jogo usa. Enquadramento conferido por uma
## conta paralela prova a conta paralela.
##
## A vila nao chama isto: la a lente segue quem anda e nao ha tabuleiro para
## centralizar.
static func mira_de_campo(pos: Vector3, meio: Vector3) -> Vector3:
	var d := Vector3(meio.x - pos.x, 0.0, meio.z - pos.z) * VIES_DO_CAMPO
	if d.length() > VIES_TETO:
		d = d.normalized() * VIES_TETO
	return pos + d


func focar_unidade(pos: Vector3) -> void:
	acordar()
	## Enquadrar é a cena retomando a câmera: o arraste do jogador acaba aqui.
	_manual = false
	## O enquadramento de jogo é o estado de repouso da batalha, e é aqui que o
	## empréstimo de `focar_golpe` é devolvido.
	retomar_angulo_do_jogador()
	_foco = pos
	var recuo := _recuo_base()
	## A aproximação escolhida pelo jogador sobrevive à troca de turno. Os
	## limites são neutros quando ela é zero: o piso nunca passa do recuo e o teto
	## nunca fica abaixo dele.
	_dist_alvo = clampf(recuo + _aproximacao, minf(DIST_MINIMA, recuo),
		maxf(recuo, _dist_campo_inteiro()))
	_pitch_alvo = _pitch_do_afastamento(_dist_alvo)
	_arrasto = Vector3.ZERO
	_aplicar_arrasto()
	_fov_alvo = FOV_JOGO


## A distância de repouso do enquadramento, sem a escolha do jogador.
##
## A compensação de tela estreita afasta a lente, e afastar tem limite: o
## entorno foi posto logo depois da órbita da tela larga, então numa tela muito
## estreita a lente recuaria para trás do anel de ruínas e o jogador veria pedra
## na frente do campo. Aqui ela para antes. Perder um pouco de largura de
## tabuleiro numa tela de celular em pé é preço; ver o campo por trás de uma
## coluna não é preço, é defeito.
##
## O teto NÃO vale no mapa-múndi: lá não há anel, há oceano, e o oceano é para
## ser visto (`_teto_do_cenario` devolve infinito).
func _recuo_base() -> float:
	return minf(_dist_jogo * _compensacao_de_tela(), _teto_do_cenario())


## Onde o olhar assenta para uma dada distância de lente, sem o arraste.
##
## Afastando, a mira caminha para o MEIO do campo: "ver o campo inteiro" é olhar
## para o campo, e não para a unidade com o campo em volta. É o mesmo viés de
## `VIES_CENTRO`, aberto até o fim.
func _pivo_base(dist: float) -> Vector3:
	var meio := terreno.centro() if terreno != null else _foco
	return _foco.lerp(meio, _vies_do_afastamento(dist)) \
			+ Vector3(0.0, _alto - _desvio_hud, 0.0)


## Quanto o jogador afastou, de 0 (enquadramento de jogo) a 1 (campo inteiro).
func _fora(dist: float) -> float:
	var recuo := _recuo_base()
	var campo := _dist_campo_inteiro()
	if campo <= recuo + 0.01:
		return 0.0
	return clampf((dist - recuo) / (campo - recuo), 0.0, 1.0)


func _vies_do_afastamento(dist: float) -> float:
	return lerpf(_vies, 1.0, _fora(dist))


func _pitch_do_afastamento(dist: float) -> float:
	return lerpf(_pitch_jogo, _campo_pitch, _fora(dist))


## Enquadra atacante e alvo juntos, olhando do lado de fora da linha entre eles.
func focar_golpe(de: Vector3, para: Vector3) -> void:
	acordar()
	_manual = false
	_arrasto = Vector3.ZERO
	var meio: Vector3 = de.lerp(para, 0.5)
	_pivo_alvo = meio + Vector3(0.0, -DESVIO_HUD * 0.5, 0.0)
	_pitch_alvo = PITCH_ACAO
	_fov_alvo = FOV_ACAO
	## Afasta conforme a distância entre os dois, senão um golpe de longe
	## enquadra o atacante e deixa o alvo fora da tela.
	_dist_alvo = (DIST_ACAO + de.distance_to(para) * 0.55) * _compensacao_de_tela()

	## O ângulo NÃO muda. Este bloco virava a câmera para o eixo perpendicular
	## ao golpe, "de lado se lê quem bate em quem" — e era a maior das rotações
	## automáticas, porque acontecia a cada ataque. Saiu com as outras em
	## 11/09/2026.
	##
	## O enquadramento do golpe continua inteiro: o pivô vai para o meio entre
	## os dois, a lente fecha e desce. O que se perde é só a troca de lado, e o
	## que se ganha é o chão parado — que é justamente o que a animação de
	## quadro segurado precisa para ter peso.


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
	_manual = false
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
	_manual = false
	_pivo_alvo = terreno.centro() if terreno != null else Vector3.ZERO
	_pitch_alvo = PITCH_GERAL
	_dist_alvo = _dist_confortavel()
	_fov_alvo = FOV_GERAL


## --- A câmera não gira ---
##
## Havia um `girar(passos)` aqui, ligado a Q e E, que rodava o tabuleiro um
## quarto de volta por toque. **Saiu por pedido do cliente em 11/09/2026: a
## câmera não gira mais, em cena nenhuma. Quem vira é o personagem.**
##
## O pedido devolve o jogo à referência, e isso vale registrar porque o
## comentário que ficava aqui dizia o contrário: a nota antiga observava que
## Arc the Lad III "não gira a câmera de jeito nenhum" e tratava a falta como
## defeito da época, a ser corrigido por nós. O cliente decidiu o oposto — a
## falta era a leitura, e não um defeito.
##
## O que sobra é uma quina só, `YAW_INICIAL`, com a grade retilínea na tela.
## `quartos_do_jogador()` passa a valer zero durante o jogo inteiro, e é isso
## que faz `UnitSprite3D.vista_para` desenhar direto do `facing` da unidade —
## ou seja, **o desenho muda quando a PESSOA vira, e só então**.
##
## `girar_conferencia` continua existindo, e não contradiz nada: ela é da
## ferramenta de captura, que precisa fotografar as três vistas de um sprite.
## Nenhum caminho de jogo chega nela.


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
	_campo_dist = 0.0


## Afasta (`delta` positivo) ou aproxima (negativo) a lente, em unidades de
## mundo. É o comando do jogador: roda do mouse, + e −, PageUp e PageDown.
##
## A faixa vai do mais perto que ainda mostra o corpo inteiro (`DIST_MINIMA`)
## até o enquadramento em que o CAMPO INTEIRO cabe na tela — medido campo a
## campo em `_medir_campo_inteiro`, e não escolhido à mão. Afastando, a lente
## também baixa e a mira caminha para o meio do tabuleiro; as três coisas são o
## mesmo gesto, porque afastar sem baixar esbarra no anel de cenário alto em
## menos de duas unidades (ver `PITCH_AFASTADO`).
##
## O arraste do jogador NÃO se perde no caminho: ele é medido como a diferença
## entre o pivô de agora e o pivô que este afastamento pediria, e resomado
## depois. Sem isso, girar a roda jogaria o olhar de volta para a unidade.
func aproximar(delta: float) -> void:
	acordar()
	var recuo := _recuo_base()
	var piso := minf(DIST_MINIMA, recuo)
	var teto := maxf(recuo, _dist_campo_inteiro())
	_dist_alvo = clampf(_dist_alvo + delta, piso, teto)
	## Guardada, para o começo do turno seguinte não desfazer a escolha.
	_aproximacao = clampf(_dist_alvo - recuo, -APROXIMA_MAX, teto - recuo)
	preferido = _aproximacao
	_pitch_alvo = _pitch_do_afastamento(_dist_alvo)
	_aplicar_arrasto()


## Devolve a lente ao enquadramento de jogo, sem mexer no arraste.
func zoom_padrao() -> void:
	acordar()
	_aproximacao = 0.0
	preferido = 0.0
	_dist_alvo = _recuo_base()
	_pitch_alvo = _pitch_do_afastamento(_dist_alvo)
	_aplicar_arrasto()


## O que dizer ao jogador quando ele mexe no zoom. Cem por cento é o
## enquadramento de jogo; mais é mais perto.
func rotulo_do_zoom() -> String:
	var recuo := _recuo_base()
	if absf(_dist_alvo - recuo) < 0.05:
		return "Câmera: padrão"
	if _dist_alvo >= _dist_campo_inteiro() - 0.05:
		return "Câmera: campo inteiro"
	if _dist_alvo <= minf(DIST_MINIMA, recuo) + 0.05:
		return "Câmera: o mais perto"
	return "Câmera: %d%%" % roundi(recuo / maxf(0.01, _dist_alvo) * 100.0)


## A escolha do jogador atravessa a BATALHA, e não só o turno.
##
## Fica em `static` e não no save: é preferência de quem está olhando, como o
## volume, e não progresso de campanha. A vila e o mapa-múndi não a herdam
## porque quem a retoma é a cena, por esta chamada — o enquadramento de lá foi
## medido contra outra coisa (ver `enquadrar_sala`, `enquadrar_povoado`).
static var preferido := 0.0

func lembrar_zoom() -> void:
	_aproximacao = preferido


## A maior distância de lente que não põe cenário alto na frente do campo.
## Infinita onde não há anel de cenário: no mapa-mundi, ou sem terreno.
##
## `focar_unidade` já respeitava esta fronteira e `aproximar` não: o único teto
## dele era `_dist_confortavel() * 2.2`, que não sabe onde o cenário começa.
## Com a roda do mouse afastar ficou a um gesto, então a fronteira passou a
## valer aqui também.
func _teto_do_cenario() -> float:
	if terreno == null or _sem_teto:
		return INF
	var r := terreno.raio()
	return dist_que_cabe(r, TerrainBuilder.distancia_do_cenario_alto(r))


## --- Onde o CAMPO INTEIRO cabe -----------------------------------------------

## Quanto a busca fecha a inclinacao por tentativa, em graus.
const PASSO_DO_PITCH := 2.0
## Folga do quadro: os cantos do tabuleiro param a 3% da borda, e nao coladas
## nela. Sem isso o campo "cabe" com a quina raspando o canto da tela, que o
## jogador le como cortado.
const FOLGA_DO_QUADRO := 0.94


## A distancia em que o campo inteiro aparece. Medida, e nao escolhida.
func _dist_campo_inteiro() -> float:
	var tam := Vector2.ZERO
	if camera != null:
		tam = camera.get_viewport().get_visible_rect().size
	if _campo_dist <= 0.0 or tam != _campo_tela:
		_medir_campo_inteiro(tam)
	return _campo_dist


## Procura o enquadramento de campo inteiro: a inclinacao mais RASA em que os
## quatro cantos do tabuleiro cabem na lente sem que ela passe do anel de
## cenario alto.
##
## Por que a inclinacao entra na conta: o anel limita o quanto a lente avanca NO
## CHAO (`dist * cos(pitch)`), e nao a distancia. No angulo de jogo isso trancava
## o afastamento em 11,3 contra as 9,4 do padrao — vinte por cento, que na tela
## e quase nada, e era esse o "zoom" que existia. Olhando de mais alto a mesma
## distancia ocupa menos chao, e a lente cabe onde nao cabia.
##
## E a mais RASA que serve, e nao a mais alta: cada grau a mais achata o relevo,
## e o relevo e o que um jogo tatico tem para ler. So se baixa o que o anel
## obrigar.
##
## A conta e refeita quando o campo ou a TELA mudam: a tela entra porque o FOV
## do Godot e vertical, e uma janela estreita ve menos campo de lado.
func _medir_campo_inteiro(tam: Vector2) -> void:
	_campo_tela = tam
	_campo_pitch = _pitch_jogo
	_campo_dist = _recuo_base()
	if terreno == null or terreno.grid == null:
		return
	var cantos := _cantos_do_campo()
	## No campo inteiro o olhar esta no MEIO do tabuleiro, entao a folga do anel
	## e toda da lente.
	var meio := terreno.centro() + Vector3(0.0, _alto - _desvio_hud, 0.0)
	var no_chao := INF
	if not _sem_teto:
		no_chao = TerrainBuilder.distancia_do_cenario_alto(terreno.raio())
	var p := absf(_pitch_jogo)
	while p <= absf(PITCH_AFASTADO) + 0.01:
		var d := _menor_dist_que_cabe(cantos, meio, -p)
		if d > 0.0 and d * cos(deg_to_rad(p)) <= no_chao:
			_campo_pitch = -p
			_campo_dist = maxf(_recuo_base(), d)
			return
		p += PASSO_DO_PITCH
	## Campo grande demais para caber: vai ate onde o anel deixa, da inclinacao
	## mais alta. E melhor que o jogador veja quase tudo do que nada.
	_campo_pitch = PITCH_AFASTADO
	var limite := _dist_confortavel()
	if not is_inf(no_chao):
		limite = no_chao / cos(deg_to_rad(PITCH_AFASTADO))
	_campo_dist = maxf(_recuo_base(), limite)


## Os quatro cantos do tabuleiro, no alto do tile: sao eles que tem de caber.
## O canto leva a ALTURA junto, entao um campo com encosta alta pede mais lente
## que um campo plano do mesmo tamanho.
func _cantos_do_campo() -> Array:
	var g := terreno.grid
	var saida: Array = []
	for c: Vector2i in [Vector2i(0, 0), Vector2i(g.width - 1, 0),
			Vector2i(0, g.height - 1), Vector2i(g.width - 1, g.height - 1)]:
		saida.append(terreno.topo(c))
	return saida


## A menor distancia, naquela inclinacao, em que todos os pontos cabem no
## quadro. Busca binaria: afastar so tira ponto de fora, nunca poe.
func _menor_dist_que_cabe(pontos: Array, pivo: Vector3, pitch: float) -> float:
	var alto := 200.0
	if not _cabe(pontos, pivo, alto, pitch):
		return -1.0
	var baixo := DIST_MINIMA
	if _cabe(pontos, pivo, baixo, pitch):
		return baixo
	for _i in range(22):
		var meio := (baixo + alto) * 0.5
		if _cabe(pontos, pivo, meio, pitch):
			alto = meio
		else:
			baixo = meio
	return alto


## Se todos os pontos caem dentro do quadro, com a lente a `dist` do `pivo`
## naquela inclinacao. Conta de tronco de piramide, sem mexer na camera: pedir
## `unproject_position` obrigaria a POR a camera no lugar de teste, e o teste
## roda dezenas de vezes por medida.
func _cabe(pontos: Array, pivo: Vector3, dist: float, pitch: float) -> bool:
	var base := Basis.from_euler(Vector3(deg_to_rad(pitch), deg_to_rad(_yaw), 0.0))
	var olho := pivo + base.z * dist
	var inv := base.inverse()
	var proporcao := 16.0 / 9.0
	if _campo_tela.y > 0.0:
		proporcao = _campo_tela.x / _campo_tela.y
	var tv := tan(deg_to_rad(FOV_JOGO) * 0.5) * FOLGA_DO_QUADRO
	var th := tv * proporcao
	for p: Vector3 in pontos:
		var v: Vector3 = inv * (p - olho)
		if v.z > -0.05:
			return false
		if absf(v.x) > -v.z * th or absf(v.y) > -v.z * tv:
			return false
	return true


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

	## Com a câmera na mão do jogador o passeio não começa: ele levaria embora o
	## que o jogador acabou de escolher olhar.
	if not _travado and not _manual and (passeio_ligado or _volta > 0.0):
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
	## `_yaw` continua interpolando porque `girar_conferencia` ainda o move para
	## a ferramenta de captura. No jogo `_yaw_alvo` nunca sai de `_yaw`, e esta
	## linha não faz nada — é assim que se quer.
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
	_desde_troca = LIVRE_TROCA  ## força escolher um interesse já no primeiro quadro


func _sair_do_passeio() -> void:
	_passeando = false
	## A normalização que ficava aqui existia porque o passeio acumulava voltas
	## inteiras no ângulo. Sem giro não há volta a desfazer, e normalizar por
	## conta própria seria a câmera se mexendo sozinha de novo — justamente o
	## que o cliente mandou acabar.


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

	## O passeio NÃO gira mais. Aqui ficava a volta completa contada desde a
	## entrada no passeio: o alvo do ângulo recebia uma volta completa a cada 78
	## segundos. Era a terceira rotação automática, e saiu em
	## 11/09/2026 com as outras duas.
	##
	## O que resta do passeio é o pivô escolhendo o que olhar e a lente
	## respirando em altura e distância — de uma quina só.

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
