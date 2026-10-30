class_name UnitSprite3D
extends Node3D

## A unidade vista em campo: o modelo 3D, a sombra no chão e as animações curtas
## de combate.
##
## Divisão de responsabilidade: este nó só sabe MOSTRAR. Ele nunca decide se um
## golpe acertou nem move a unidade na grade — recebe ordens da cena e devolve
## sinal quando a animação acaba. Foi assim que deu para rodar a batalha inteira
## sem janela nos testes.
##
## O que aparece em campo é um SPRITE 2D PEQUENO em pé sobre o terreno 3D.
##
## Essa é a decisão de direção de arte do projeto, e ela já foi e voltou:
## billboard, modelo articulado, sprite, modelo, e agora sprite de novo. O
## que fechou a questão foi a referência — RPG tático de PS1: sprite 2D
## desenhado sobre cenário 3D isométrico, não boneco 3D andando pelo mapa.
##
## Duas coisas seguram esse visual, e as duas são fáceis de perder:
##
##   1. ESCALA. O personagem tem que caber folgado no tile e ser MENOR que
##      o cenário. Assim que ele passa de uma vez o tile de altura, a cena
##      vira action RPG moderno e perde a leitura tática de longe.
##   2. SOMBRA pequena e redonda. É ela que gruda o sprite no chão; sem
##      ela, ou com ela grande demais, a placa flutua.
##
## A interface pública nunca mudou em nenhuma dessas viradas: a cena continua
## chamando `andar`, `golpear`, `conjurar`, `apanhar` e `cair` do mesmo jeito.
## É o que permitiu trocar a técnica de desenho inteira sem tocar na batalha.
##
## Direção: existe arte de frente, de costas e de perfil. Qual das três
## aparece sai da comparação entre para onde a unidade olha e para onde a
## câmera olha; o espelhamento horizontal cobre os dois perfis. Três desenhos
## para quatro direções — a conta que os jogos da época faziam.

signal animacao_terminou()
## O quadro exato em que a arma toca o alvo.
##
## Existe porque a cena esperava um cronômetro fixo (0,17 s) depois de
## mandar golpear, e cronômetro fixo não acompanha animação: bastava
## mudar o tempo da investida para o número de dano aparecer antes ou
## depois do golpe encostar. Quem sabe quando o golpe conecta é a
## animação, então é ela que avisa.
signal impacto()

## Balanço parado. Pequeno de propósito — é para a unidade não parecer congelada,
## não para chamar atenção.
## O CORPO marca cada passo, e não só a perna.
##
## O cliente relatou em 12/09/2026 que os bonecos andavam sem mexer as pernas.
## As pernas mexiam: a passada derivada abre uns 2 px na textura. O que as
## apagava é o render — a batalha desenha a 540 de altura e o sprite passa por
## mipmap, então 2 px de textura viram menos de um pixel de tela e somem na
## média. De frente e de costas é pior, e em quem veste túnica não há perna
## para ver.
##
## Movimento do corpo inteiro sobrevive a isso. Cada casa ganha DOIS quiques,
## um por pé que pousa — `abs(sin)` sobre a fase do passo dá exatamente dois
## montes por casa — e um BALANÇO de peso para o lado, perpendicular à direção
## em que anda. O balanço troca de lado a cada meia casa e continua de uma casa
## para a outra sem inverter, para o peso ir e voltar em vez de mancar.
##
## Valores em unidades de mundo. Três centésimos e meio de altura e quatro e
## meio de lado dão entre dois e três pixels no alvo rebaixado: o bastante para
## ler de longe, pouco para virar pula-pula.
const PASSO_QUIQUE := 0.035
const PASSO_BALANCO := 0.045
const BOB_ALTURA := 0.026
const BOB_PERIODO := 2.2
## Segundos por quadro do vaivem parado. Lento: respiracao, nao agitacao.
const IDLE_QUADRO := 0.62
## Quadros da caminhada por CASA andada.
##
## Deixou de ser tempo e passou a ser contagem. Antes o quadro trocava a
## cada 0,17 s de relógio; como atravessar um tile leva mais ou menos isso,
## dava UM quadro por casa — e um passo de um quadro não é uma caminhada,
## é uma peça de tabuleiro deslizando. Quatro por casa, tirados da fase do
## próprio passo, mantêm a perna em sincronia com o chão mesmo em terreno
## caro, que demora mais para atravessar.
const QUADROS_POR_PASSO := 4

## Os dois ciclos de caminhada, um para cada perna que lidera.
const CICLO_PAR := ["andar_a", "salto", "andar_a2", "andar_b"]
const CICLO_IMPAR := ["andar_b", "salto2", "andar_b2", "andar_a"]
## Os dois ciclos de CORRIDA.
##
## A diferença de forma para os de cima não está na velocidade: está em quantas
## vezes os dois pés saem do chão. Caminhada tem sempre um pé apoiado — por isso
## `CICLO_PAR` tem um único quadro no ar entre dois contatos. Corrida tem
## SUSPENSÃO depois de cada contato, e é essa alternância contato-ar-contato-ar
## que o olho lê como corrida mesmo quando a cadência é a mesma.
##
## Rodar o ciclo de andar mais rápido não vira correr; vira caminhada adiantada,
## que é o defeito clássico e o que se via aqui numa rota de dez casas.
const CICLO_CORRIDA_PAR := ["correr_a", "correr_ar", "correr_b", "correr_ar"]
const CICLO_CORRIDA_IMPAR := ["correr_b", "correr_ar", "correr_a", "correr_ar"]
## A partir de quantas casas a rota vira corrida.
##
## Quatro porque abaixo disso não há corrida nenhuma: acelerar e desacelerar
## comem duas casas, e o que sobraria seria um solavanco no meio do trajeto. E
## porque uma rota curta é o passo de reposicionamento, que deve ler como
## cuidadoso, não como fuga.
const CASAS_PARA_CORRER := 4
## Quanto a corrida acelera o passo. Era 1,55 (10,2 casas/s); caiu junto com
## `VEL_PASSO` a pedido do cliente (13/09/2026) e fica em ~6,4 casas/s.
const CORRIDA_VEL := 1.4
## O ativo respira mais forte, e é assim que se acha quem é a vez sem HUD.
const BOB_ATIVO := 2.6

## CICLO DE OITO QUADROS (pedido do cliente pelo Diretor, 22/09/2026: "a
## caminhada ainda parece rígida e deslizando").
##
## O que estava errado, medido e não suposto:
##   - o quadro seguia a FASE da casa (4 por casa), e o ciclo par tocava
##     contato, passagem, passagem, contato: um desenho segurava o dobro do
##     outro. O tempo entre quadros não era constante;
##   - cada casa tinha um pulinho próprio (`ARCO_PASSO`) que não casava com
##     nenhum pé tocando o chão;
##   - a passada desenhada dos heróis mede 0,8 a 1,0 casa, e o jogo dava
##     exatamente um passo por casa. O pé de apoio escorregava a diferença.
##
## Agora o quadro sai da DISTÂNCIA andada: um passo (meio ciclo, quatro
## quadros) cobre `ArteImportada.passada_em_casas` — a passada medida no
## próprio desenho. Com velocidade constante o tempo entre quadros é constante
## por construção, e o pé de apoio fica onde pisou. A ordem dos oito quadros é
## a do pedido: contato → recuo → passagem → elevação, uma perna e a outra.
const QUADROS_DO_CICLO := 8
## Quem ainda não tem a folha de oito (heróis, NPCs, o gerador de gente) toca a
## de quatro que já tem, com cada desenho segurado DOIS quadros iguais: 0,0,1,1,
## 2,2,3,3. É a mesma cadência do ciclo de oito, sem inventar desenho.
const PASSO_PARA_FOLHA_DE_QUATRO := ["andar_a", "andar_a", "salto", "salto",
	"andar_b", "andar_b", "salto2", "salto2"]
const CORRIDA_PARA_FOLHA_DE_QUATRO := ["correr_a", "correr_a", "correr_ar", "correr_ar",
	"correr_b", "correr_b", "correr_ar", "correr_ar"]
## O freio de quem não tem o quadro próprio: um último contato, segurado.
const FREIO_DA_FOLHA_DE_QUATRO := "andar_a"
## Quanto o quadro de freio segura antes do parado.
const FREIO_SEG := 0.10
## Correndo, o passo é mais longo que andando — é o que separa correr de andar
## depressa. 1,3 vezes a passada medida.
const CORRIDA_PASSADA := 1.3
## Sobe-desce do corpo para quem NÃO tem o ciclo de oito: baixo no recuo, alto
## na elevação. Na folha de oito ele já vem desenhado, e somar os dois dobrava.
const SOBE_DESCE := 0.016
## Voo da corrida: os dois pés fora do chão na elevação. Tem de ser do motor,
## para todos — a placa reassenta o pé na última linha de cada célula, então um
## desenho no ar dentro da célula voltaria para o chão.
const VOO_DA_CORRIDA := 0.040
## Balanço do peso para o lado da perna de apoio, trocando a cada passo.
const PESO_DE_LADO := 0.026

## Casas por segundo. Subiu de 5,2: a caminhada estava correta e lenta, e
## num tático ela acontece dezenas de vezes por batalha — cada décimo a
## mais vira espera acumulada. A fluídez veio dos quadros a mais, não de
## esticar o tempo; por isso dá para correr sem perder o passo.
##
## Desceu de 6,6 para 4,6 em 13/09/2026, a pedido do cliente: "muito rápido".
## Com a caminhada desenhada o jogo dá UM PASSO POR CASA
## (`ArteImportada.COLUNA_DA_CAMINHADA`), e 6,6 passos por segundo lia como
## gente apressada, não como alguém se reposicionando.
const VEL_PASSO := 4.6
## O pulinho de cada casa em chão plano (o degrau soma por cima). `escala_arco`
## existe para o filme de comparação do desfile medir a fluidez com e sem ele;
## o jogo usa 1.
## Metade do original (0,075) a pedido do cliente (17/09/2026): o balanço já
## está no desenho da caminhada, e o pulinho inteiro saltitava de lado.
##
## ZERADO em 22/09/2026 com o ciclo de oito: o sobe-desce passou a seguir o pé
## (`SOBE_DESCE`, recuo e elevação), e um pulinho por CASA não casa com passo
## nenhum. A constante fica porque as ferramentas de filme ainda a leem.
const ARCO_PASSO := 0.0
## Quanto tempo o quadro de caminhada segura depois de um passo ENCADEADO (seta
## segurada). Se o passo seguinte começa dentro dele, a passada continua; se não,
## o boneco para. Ver `andar`.
const EMENDA := 0.12
## Quanto tempo o CICLO DE PERNAS continua valendo depois de um passo, mesmo sem
## emenda. É quatro vezes `EMENDA`, e o motivo está em `andar`: quem TOCA a seta
## casa a casa dava um `andar()` novo a cada toque, e cada um recomeçava o ciclo
## no primeiro contato. Medido no Niwa: uma casa cobre 1,09 passo, então o toque
## mostrava contato A e passagem, parava, e o toque seguinte mostrava contato A
## e passagem OUTRA VEZ — o mesmo pé à frente a batalha inteira. É o relato do
## cliente em 23/09/2026: "as pernas não se mexem".
##
## Meio segundo é o intervalo de quem anda casa a casa numa batalha tática, e é
## curto o bastante para quem larga a seta e volta depois começar um passo novo
## em vez de emendar num passo de um minuto atrás.
const CICLO_VIVO := 0.55
static var escala_arco := 1.0
## Velocidade com que o corpo gira para a direção nova. Rápido, mas não
## instantâneo: ver o personagem VIRAR é o que denuncia que ele foi pego pelas
## costas.
const VEL_GIRO := 11.0

## Tamanho de um pixel do sprite em unidades de mundo.
##
## Este número é a coisa mais importante do arquivo, e agora ele é MEDIDO,
## não estimado. No vídeo de referência, com o tabuleiro visto de cima, o
## personagem tem por volta de 1,3 vez a largura de um tile de altura: ele
## é mais alto que a célula em que pisa, e mesmo assim lê como pequeno,
## porque a câmera está longe e o campo inteiro cabe na tela.
##
## O tile mede 1.0 e o desenho tem uns 70 pixels do topo do cabelo ao pé:
## 0.0182 dá 1,27 tile. Já esteve em 0.0136 (0,95 tile), e aí o elenco
## sumia dentro do relêvo; e em 0.021 (1,5 tile), que virava action RPG
## moderno. O que segura a leitura é o par escala + distância de câmera:
## mexer num sem olhar o outro sempre erra.
const PIXEL := 0.0182

## O pixel DESTE boneco. Sai de `PIXEL` e o mapa-mundi baixa antes de montar.
##
## Existe porque o mesmo desenho tem de aparecer em duas escalas: na vila o
## corpo ocupa um oitavo da tela e no mapa-mundi um doze avos, que e o que diz
## que ali se atravessa um pais e nao uma praca. A alternativa seria um recorte
## de arte menor, e ela foi MEDIDA e descartada: nesta faixa a reducao por
## mipmap que a placa faz sozinha e indistinguivel da feita a mao, e o rosto se
## perde nas duas — ele ja tem nove pixels na arte cheia. Um asset a mais seria
## trabalho para chegar no mesmo lugar, e mais um arquivo para manter em dia.
var pixel := PIXEL

var unidade: TacticalUnit = null
var terreno: TerrainBuilder = null

var _placa: Sprite3D = null
## Seta apontando para baixo em cima de quem está na vez.
var _seta: Sprite3D = null
## O respiro entre o alto da cabeça e a ponta do marcador, em unidades de
## mundo. Pequeno de propósito: marcador longe da cabeça deixa de apontar.
const FOLGA_DA_SETA := 0.12
## Qual das três vistas está desenhada, e se ela sai espelhada. Guardados
## para só redesenhar quando um dos dois muda — recalcular o sprite a cada
## quadro custaria uma imagem inteira por unidade por quadro.
var _vista := SpriteFactory.FRENTE
var _espelhado := false
## A que altura do chao a sombra flutua.
##
## 0,026 e nao 0,012, e o numero nao e estetico: e uma disputa de profundidade.
##
## O chao continuo de vila, de interior e de mapa-mundi e um pano unico que
## corre a 0,012 acima do tile (ver `TerrainBuilder._quadrado_de_chao`). Com a
## sombra tambem em 0,012 as duas superficies ficam COPLANARES, e o chao ganha:
## a sombra continua montada, com o no certo na arvore e o material certo, e
## simplesmente nao e desenhada.
##
## Foi assim que o jogo passou a ter sombra de contato no codigo e nenhuma na
## tela — e a captura nao denuncia, porque o que se ve e um boneco sem sombra,
## que e exatamente o que se veria se a sombra nao existisse. So o zoom no pe,
## comparado com o do chao, mostrou que o problema era de altura e nao de
## alfa, de cor ou de tamanho.
##
## E a mesma armadilha que ja tinha comido os tapetes das salas, um andar acima.
const ALTURA_DA_SOMBRA := 0.026

var _sombra: MeshInstance3D = null
var _base := Vector3.ZERO
var _fase := 0.0
var _ativo := false
var _andando := false
var _flash := 0.0
var _fade := 1.0
## Deslocamento momentâneo do golpe (avanço e recuo).
var _empurrao := Vector3.ZERO
## Arco vertical do passo: o pé sai do chão entre um tile e o seguinte.
var _arco := 0.0
## Passada contínua entre passos encadeados: qual pé lidera o próximo, e quanto
## resta da emenda do último passo.
var _proximo_par := true
var _emenda := 0.0
## Fase do passo atual, de 0 a 1 dentro da casa que está sendo cruzada.
## É daqui que sai o quadro da caminhada.
var _passo_t := 0.0
## Distância andada no ciclo, em casas, e o ponto de referência da troca de
## andar para correr (ver `_fase_do_ciclo`).
var _ciclo_dist := 0.0
var _ciclo_ref_dist := 0.0
var _ciclo_ref_fase := 0.0
var _ciclo_corre := false
## Casas andadas em sequência pela seta (vila): a partir de
## `CASAS_PARA_CORRER` a caminhada livre também vira corrida.
var _casas_seguidas := 0
var _arq_ciclo := "?"
var _ciclo_alvo := 0.0
## Conta-gotas do ciclo de pernas. Ver `CICLO_VIVO`.
var _ciclo_vivo := 0.0
## Alterna a cada casa, para a perna que lidera trocar de um passo para o
## outro. Sem isto o personagem manca: sempre o mesmo pé à frente.
var _passo_par := true
## Achatamento e estiramento do corpo (x, y).
##
## É a ferramenta mais barata que animação tem para dar matéria a uma
## figura: agacha antes de sair, estica no impulso, achata ao aterrissar
## e ao levar pancada. Trabalha na escala da PLACA, então funciona com
## qualquer desenho e não exige um quadro novo para cada momento.
var _esmaga := Vector2.ONE
## Ligado durante a queda, quando a escala da placa passa a ser da queda.
var _caindo := false

## Pose atual e trava temporaria. `_pose_presa` segura uma pose de acao pelo
## tempo do golpe; sem isso o vaivem parado voltaria no meio da animacao.
var _pose := "parado"
## Direção do passo atual no chão, para o balanço saber para que lado é "lado".
var _dir_passo := Vector3.ZERO
var _pose_presa := 0.0
## Segurando a posição: o repouso passa a ser a GUARDA em vez do parado.
##
## Fica ligado enquanto o turno termina sem a unidade ter andado, que é a
## condição que o traço Muralha lê para valer 40% de defesa a mais. Era uma
## regra que só existia na conta do dano — o jogador tinha de saber de cor que
## não andar valia alguma coisa, porque a tela não dizia.
var _guarda := false
## Ligado durante a metade de subida de um passo que ganha altura.
var _escalando := false
## Ligado quando a rota é longa o bastante para virar corrida.
var _correndo := false
var _giro_alvo := 0.0


func montar(u: TacticalUnit, terra: TerrainBuilder) -> void:
	unidade = u
	terreno = terra

	## A sombra de disco macio fica aqui, e não no modelo: ela precisa ficar
	## colada no chão enquanto o corpo balança, e o modelo balança junto com
	## o nó. O `CharacterModel3D` desenha um octógono próprio para a folha de
	## contato; em campo quem manda é esta.
	_sombra = MeshInstance3D.new()
	var disco := QuadMesh.new()
	## Oval e achatada, e não redonda: a câmera olha o chão em ângulo, e
	## um círculo deitado nesse ângulo já chega à tela como elipse. Deixar
	## o disco redondo no MUNDO fazia a sombra parecer larga demais para
	## quem ela pertence. Na referência é uma mancha escura curta, colada
	## no pé — é ela que prende o sprite ao chão em vez de deixá-lo
	## flutuando sobre o tabuleiro.
	## 0,62 x 0,46: a sombra cobre pouco mais que a largura dos ombros. Mais
	## curta que isso ela some entre os pes; mais larga, vira poca.
	disco.size = Vector2(0.62, 0.46)
	_sombra.mesh = disco
	_sombra.rotation_degrees.x = -90.0
	_sombra.position.y = ALTURA_DA_SOMBRA
	_sombra.material_override = _material_sombra()
	add_child(_sombra)

	_placa = Sprite3D.new()
	_placa.pixel_size = pixel
	## Billboard CHEIO, e não preso no eixo Y.
	##
	## Este ponto já foi errado duas vezes e vale escrever por quê. Um quadro
	## que fica em pé no mundo e só gira em Y — seja o `BILLBOARD_FIXED_Y` do
	## motor, seja a mão girando `rotation.y` — continua sendo um plano
	## VERTICAL. Sob projeção em perspectiva, plano vertical visto fora do
	## eixo ótico projeta como paralelogramo: quem está no meio da tela fica
	## de pé e quem está na beirada aparece DEITADO na diagonal. Com a câmera
	## tática olhando de cima, isso é gritante.
	##
	## O billboard cheio deixa a placa paralela ao plano da câmera. Aí a
	## projeção vira escala pura: o sprite sai sempre em pé e sempre inteiro,
	## em qualquer canto do quadro. É o que o gênero inteiro faz.
	_placa.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	## Recorte por alfa, e não mistura: assim o sprite ESCREVE profundidade e
	## se ordena certo contra o terreno e contra os outros. Com transparência
	## comum, quem estivesse atrás de um degrau apareceria por cima dele.
	_placa.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
	## Vizinho mais próximo COM mipmap. O vizinho mais próximo puro é o certo
	## enquanto o sprite aparece do tamanho que foi desenhado ou maior; assim
	## que a câmera afasta e ele é reduzido, sem mipmap ele desmancha.
	_placa.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST_WITH_MIPMAPS
	## Sem iluminação: o volume já está PINTADO no sprite, com a luz vindo
	## sempre de cima e da direita. Deixar a luz da cena somar por cima
	## brigaria com esse sombreado e lavaria o desenho.
	_placa.shaded = false
	## Pivô no PÉ, e não no meio da imagem.
	##
	## Com billboard cheio a placa gira em torno da própria origem. Origem no
	## centro faria o pé subir e descer conforme a câmera baixa e sobe, e o
	## personagem ficaria patinando acima do tile. `offset` empurra o desenho
	## para cima da origem: a origem passa a ser a linha CHAO, o pé fica
	## cravado no chão e quem se inclina em direção à câmera é o corpo.
	##
	## O valor do `offset` e o do `pixel_size` são postos em `_assentar_placa`,
	## porque os dois dependem da RESOLUÇÃO da textura que está na placa agora —
	## ver lá.
	_placa.position.y = 0.0
	add_child(_placa)

	_montar_seta()

	_fase = float(u.visual_seed % 100) * 0.06  ## dessincroniza o balanço do elenco
	_giro_alvo = _angulo_de(u.facing)
	_repintar()
	ir_para(u.cell, true)


## A seta de vez: um triângulo apontando para baixo, flutuando acima da
## cabeça de quem está agindo.
##
## Num tabuleiro com dez figuras pequenas e parecidas, “de quem é a vez”
## era respondido só pelo nome na faixa de baixo e por um balanço um pouco
## mais rápido — nenhum dos dois se enxerga sem procurar. Um marcador em
## cima do alvo é o que o gênero usa, e resolve em um olhar.
##
## A cor vem do time: quente para o inimigo, clara para o grupo. Assim o
## marcador responde duas perguntas de uma vez — quem age e de que lado.
func _montar_seta() -> void:
	var lado := 16
	var img := Image.create(lado, lado, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	var quente := unidade != null and not unidade.is_ally
	var cor := Color(1.0, 0.62, 0.26) if quente else Color(0.72, 0.92, 1.0)
	for y in range(lado):
		## Triângulo cheio: meia largura por linha, estreitando para baixo.
		var meia := int(round(float(lado - y) * 0.42))
		for x in range(lado):
			if absi(x - lado / 2) > meia:
				continue
			## Borda escura de um pixel: sem ela o marcador some contra o
			## céu claro do horizonte.
			var beira := absi(x - lado / 2) >= meia - 1 or y >= lado - 2
			img.set_pixel(x, y, Color(0.06, 0.05, 0.08) if beira
				else cor.lightened(0.16 * (1.0 - float(y) / float(lado))))
	img.generate_mipmaps()

	_seta = Sprite3D.new()
	_seta.texture = ImageTexture.create_from_image(img)
	_seta.pixel_size = pixel * 1.5
	_seta.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_seta.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
	_seta.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST_WITH_MIPMAPS
	_seta.shaded = false
	## Sempre na frente do cenário. Marcador tapado por uma coluna é pior
	## do que marcador nenhum: o jogador procura e não acha.
	_seta.no_depth_test = true
	_seta.render_priority = 4
	## A altura definitiva vem de `_assentar_placa`, que conhece a textura. Esta
	## aqui é só o lugar de partida do quadro em que o boneco nasce.
	_seta.position.y = altura_efeito() * 1.12
	_seta.visible = false
	add_child(_seta)


## Sombra: uma mancha oval escura desenhada em código. Oval e não redonda porque
## a câmera olha o chão em ângulo; fiel à silhueta ela ficaria nervosa.
func _material_sombra() -> StandardMaterial3D:
	var tam := 32
	var img := Image.create(tam, tam, false, Image.FORMAT_RGBA8)
	for y in range(tam):
		for x in range(tam):
			var d := Vector2(float(x) - 15.5, float(y) - 15.5).length() / 15.5
			## NÚCLEO CHAPADO e beirada curta, e não um degradê do centro à
			## borda. Medido em 02/10/2026: com o degradê antigo a mancha sob o
			## pé ficava em 84 % da luz do chão ao lado — existia no arquivo e
			## quase não existia na tela. O que a referência tem é uma mancha
			## de valor único com a borda esfumada em poucos pixels, e é o
			## núcleo chapado que ancora o boneco; o degradê só suja o chão.
			var a := clampf((1.0 - d) / 0.42, 0.0, 1.0)
			img.set_pixel(x, y, Color(0.07, 0.07, 0.08, a * 0.66))
	var m := StandardMaterial3D.new()
	m.albedo_texture = ImageTexture.create_from_image(img)
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	## Sem escrita de profundidade: a sombra é decalque, não deve recortar o
	## modelo de quem passa por cima dela.
	m.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
	m.no_depth_test = false
	return m


func ir_para(c: Vector2i, imediato := false) -> void:
	## Quem foi POSTO numa casa não estava andando para ela: o ciclo morre aqui,
	## senão o primeiro passo depois de um reposicionamento continuaria um passo
	## que o jogador nunca viu.
	_ciclo_vivo = 0.0
	_base = terreno.topo(c)
	if imediato:
		position = _base


## Se o corpo esta no meio de um passo. A vila pergunta isto a cada quadro para
## saber se ja pode pedir a casa seguinte: pedir antes atropelaria o tween em
## curso, e a caminhada sairia aos trancos.
func andando() -> bool:
	return _andando


## A pose que o corpo mostra AGORA.
##
## Existe para a medição poder perguntar. A folha de contato prova que os
## quadros desenhados são distintos; esta função é a única forma de saber se o
## jogo chega a pedir mais de um deles — e entre as duas coisas mora um ciclo
## parado com a arte toda certa no disco.
func pose_atual() -> String:
	return _pose


## O pe no chao, sem o balanco nem o arco do passo.
##
## A camera segue ISTO, e nao `global_position`, porque `global_position` carrega
## o vaivem parado e o arco do salto. Uma camera presa neles subiria e desceria
## junto com o boneco, e a tela inteira ficaria respirando.
func base_no_chao() -> Vector3:
	return _base


func marcar_ativo(v: bool) -> void:
	_ativo = v
	if _seta != null:
		_seta.visible = v


## Altura de referência para a cena ancorar número de dano e efeito.
func altura_efeito() -> float:
	## Um pouco acima da cabeça: é onde número de dano e clarão de magia
	## nascem. Sai da altura do próprio sprite para acompanhar sozinho se a
	## escala mudar.
	return float(SpriteFactory.CHAO) * pixel * 1.12


## Troca a pose. `segurar` mantem ela por N segundos, ignorando o vaivem parado —
## e o que faz o golpe ter forma de golpe do inicio ao fim.
func definir_pose(nome: String, segurar := 0.0) -> void:
	_pose = nome
	if segurar > 0.0:
		_pose_presa = segurar
	_repintar()


## --- Animações ---

## Caminhada tile a tile. Não corta caminho em linha reta de propósito: ver o
## corpo dobrar a esquina é o que faz o custo de movimento parecer real.
## Caminhada tile a tile. Não corta caminho em linha reta de propósito: ver
## o corpo dobrar a esquina é o que faz o custo de movimento parecer real.
##
## Cada tile é um PASSO, e passo tem arco. Antes era um único deslocamento
## linear por célula: o personagem chegava ao destino sem nunca ter tirado
## o pé do chão, e o resultado lia como peça de tabuleiro sendo arrastada.
## Agora cada célula é dividida em duas metades — sobe na primeira, desce
## na segunda —, com agachada antes de sair e amortecimento ao chegar.
## `encadeado` e o modo de caminhada LIVRE, e existe por causa da vila.
##
## Em combate uma caminhada e um evento fechado: o personagem agacha, atravessa
## a rota inteira e amortece ao chegar. Isso esta certo la, porque a rota chega
## pronta e ninguem anda de novo no quadro seguinte.
##
## Fora do combate o jogador segura a seta e a cena pede UMA casa de cada vez.
## Com a agachada de partida e o amortecimento de chegada em toda casa, andar
## tres casas seguidas viravam tres partidas e tres paradas — o boneco engasgava
## a cada tile. Encadeado tira as duas pontas e deixa so o passo, que e o que
## emenda uma casa na seguinte sem costura visivel.
func andar(rota: Array, encadeado := false) -> void:
	if rota.size() <= 1:
		## ADIADO, e não na hora. Relato do cliente (13/09/2026): "às vezes no
		## início do turno eu não consigo movimentar, preciso abrir o grid e
		## fechar". O cursor nasce em cima do herói; Enter ali é "ficar parado",
		## a rota tem uma casa só, e o sinal saía DENTRO desta chamada — antes de
		## a cena chegar no `await s.animacao_terminou` da linha seguinte. Ninguém
		## escutava, a espera nunca acabava e a batalha ficava em ESPERA até a
		## rede reabrir o menu. Adiado para o fim do quadro, o sinal chega depois
		## de quem espera por ele.
		animacao_terminou.emit.call_deferred()
		return
	_andando = true
	## Rota longa vira CORRIDA.
	##
	## A decisão é tomada aqui e não pela cena de propósito: quem chama
	## `andar()` passa uma rota, e o tamanho dela é toda a informação de que
	## esta escolha precisa. Deixar a cena decidir espalharia a regra por três
	## lugares (turno do jogador, turno da IA, entrada em campo) que teriam de
	## concordar entre si para sempre.
	_correndo = rota.size() - 1 >= CASAS_PARA_CORRER
	## PASSADA CONTÍNUA (cliente, 17/09/2026: "movimentos laterais mais fluidos").
	##
	## Pela seta o jogo anda UMA casa por chamada. Cada chamada recomeçava o ciclo
	## no pé par: contato A, passagem, contato B — e na casa seguinte o contato A de
	## novo. O quarto desenho da passada nunca aparecia, a perna voltava para trás a
	## cada casa, e no fim de cada uma o boneco piscava parado. Agora, se o passo
	## emenda no anterior (dentro de `EMENDA`), o pé continua de onde parou e o
	## quadro não é trocado na largada.
	## DUAS continuidades, e não uma.
	##
	## `emendado` é a do passo ENCADEADO: a seta continua apertada e o passo
	## emenda no anterior sem pausa nenhuma. É ela que conta as casas seguidas, e
	## por isso é ela que vira corrida; dura um oitavo de segundo de propósito.
	##
	## `continua` é a do CICLO DE PERNAS, e vale quatro vezes mais
	## (`CICLO_VIVO`). Uma coisa é o corpo não ter parado; outra é o PÉ ainda
	## estar no ar. Enquanto as duas foram a mesma, tocar a seta casa a casa
	## recomeçava o ciclo a cada toque, e o boneco andava com o mesmo pé à frente
	## para sempre.
	var emendado := encadeado and _emenda > 0.0
	var continua := encadeado and _ciclo_vivo > 0.0
	_emenda = 0.0
	if not continua:
		_ciclo_dist = 0.0
		_ciclo_alvo = 0.0
		_ciclo_ref_dist = 0.0
		_ciclo_ref_fase = 0.0
		_ciclo_corre = false
		definir_pose(pose_do_ciclo(0, false))
	if not emendado:
		_proximo_par = true
		_casas_seguidas = 0
	## Andando livre pela seta, quem segura o passo começa a correr.
	if encadeado:
		_casas_seguidas += 1
		_correndo = _casas_seguidas > CASAS_PARA_CORRER
	var tw := create_tween()

	## Antecipação da partida: agacha um instante antes do primeiro passo.
	## São sete centésimos e mudam a saída inteira — o personagem passa a
	## ter um MOTIVO para começar a andar em vez de simplesmente começar.
	if not encadeado:
		tw.tween_property(self, "_esmaga", Vector2(1.10, 0.90), 0.05).set_trans(Tween.TRANS_SINE)
		tw.tween_property(self, "_esmaga", Vector2.ONE, 0.04).set_trans(Tween.TRANS_SINE)

	var ultimo := rota.size() - 1
	for i in range(1, rota.size()):
		var origem: Vector3 = terreno.topo(rota[i - 1])
		var destino: Vector3 = terreno.topo(rota[i])
		var passo: Vector3 = destino - origem
		## parado → andar → correr → andar → parar: numa rota de corrida a
		## primeira e a última casa são de CAMINHADA. Quem arranca correndo e
		## para correndo não acelera nem freia, só liga e desliga.
		var corre_aqui := _correndo and (encadeado or (i > 1 and i < ultimo))
		var vel := VEL_PASSO * (CORRIDA_VEL if corre_aqui else 1.0)
		var tempo := passo.length() / vel
		var plano := Vector2(passo.x, passo.z).length()
		## Arranque e chegada: a primeira metade da primeira casa acelera e a
		## última metade da última desacelera. Em curva quadrática a velocidade
		## na emenda só casa com a do trecho reto se a metade durar o DOBRO —
		## e como o quadro sai da distância, o pé continua preso ao chão enquanto
		## o corpo ganha e perde velocidade.
		## A RAMPA de partida só existe se houver trecho reto depois dela.
		##
		## `t1` dura o DOBRO na casa que arranca, e em curva quadrática: numa
		## rota longa isso é a saída ganhando velocidade até o cruzeiro. Numa
		## rota de UMA casa — que é toda rota da vila e da batalha pela seta —
		## não há cruzeiro nenhum, e a rampa vira a viagem inteira. Medido no
		## Niwa: das 20 telas do toque, 13 ficavam no primeiro desenho, porque o
		## corpo levava 8 delas para andar as primeiras 0,19 casa. O jogador vê
		## o boneco avançar com a perna parada; é o que o cliente relatou.
		var arranca := i == 1 and not continua and rota.size() > 2
		var chega := i == ultimo and not encadeado
		var degrau := absf(passo.y) > 0.01
		## Subir degrau custa mais tempo que andar no plano — dá peso ao relevo.
		if degrau:
			tempo *= 1.45
		## Degrau também pede mais ar: quem sobe um nível salta, não pisa.
		var alto := ARCO_PASSO * escala_arco + absf(passo.y) * 0.22
		var meio := origem + passo * 0.5

		## A perna que lidera troca a cada casa. Sem isto o personagem manca.
		var par := _proximo_par
		_proximo_par = not _proximo_par
		tw.tween_callback(func():
			_trocar_modo_do_ciclo(corre_aqui)
			## NINGUÉM vira durante a caminhada.
			##
			## Virava a cada passo, e num caminho que contorna obstáculo isso
			## era o personagem rodopiando entre quatro desenhos enquanto anda.
			## O cliente pediu duas vezes que os bonecos parem de girar, e a
			## segunda vez foi explícita: **só mudam de direção ao encerrar o
			## turno**. Andar de lado mostrando a mesma vista é estável de ler; o
			## rodopio não era.
			_passo_par = par
			_dir_passo = Vector3(passo.x, 0.0, passo.z).normalized()
			## A ESCALADA vale só na subida, e só na metade de cima do passo.
			##
			## O tempo a mais e o arco a mais já estavam aqui desde sempre — o
			## degrau custava 45% mais tempo e saltava mais alto —, mas o corpo
			## atravessava tudo isso na pose de caminhada. O personagem vencia
			## dois metros de pedra andando no ar, e o relevo, que é metade do
			## que este jogo tem de tático, não aparecia no boneco.
			##
			## Descer não entra: quem desce um degrau cai, e cair já é o arco.
			_escalando = degrau and passo.y > 0.0)
		## Primeira metade: sobe. O horizontal segue LINEAR de propósito —
		## suavizar as pontas de cada célula faria a caminhada engasgar a
		## cada tile em vez de correr por cima da rota inteira.
		var t1 := tempo * (1.0 if arranca else 0.5)
		var d0 := _ciclo_alvo
		_ciclo_alvo += plano
		var trans1 := Tween.TRANS_QUAD if arranca else Tween.TRANS_LINEAR
		tw.tween_property(self, "_base", meio, t1).set_trans(trans1).set_ease(Tween.EASE_IN)
		tw.parallel().tween_property(self, "_ciclo_dist", d0 + plano * 0.5, t1) \
			.from(d0).set_trans(trans1).set_ease(Tween.EASE_IN)
		tw.parallel().tween_property(self, "_arco", alto, t1) \
			.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
		## Subindo, o corpo se ESTICA. É o que faz a escalada aparecer também na
		## arte desenhada.
		##
		## O quadro de `escalar` resolve a subida para o boneco gerado, que
		## desenha braços acima da cabeça. Para os dezesseis desenhados não
		## resolve, e vale dizer por quê em vez de fingir que resolve: as duas
		## folhas não trazem nenhum quadro de escalada, então lá `escalar` cai
		## num perfil e o degrau ficaria igual a um passo no plano.
		##
		## O estiramento funciona nos dois porque não é desenho, é escala da
		## placa — a mesma ferramenta que já dá a agachada da partida e o
		## amortecimento da chegada. Seis por cento, e só na subida: acima disso
		## o personagem afina e vira elástico, que é o vício que este recurso
		## tem e o motivo de ele estar proibido no ataque.
		if degrau and passo.y > 0.0:
			tw.parallel().tween_property(self, "_esmaga", Vector2(0.95, 1.06),
				t1).set_trans(Tween.TRANS_SINE)
		## A fase do passo anda JUNTO com a travessia, metade a metade. É ela
		## que sorteia o quadro da perna (ver `_atualizar_pose`); amarrada ao
		## deslocamento e não ao relógio, atravessar escombro — que custa o
		## dobro e demora o dobro — sai com o mesmo número de passadas.
		tw.parallel().tween_property(self, "_passo_t", 0.5, t1) \
			.from(0.0).set_trans(Tween.TRANS_LINEAR)
		## Segunda metade: desce. A escalada acaba no topo do arco — daí para
		## baixo o corpo já está por cima do degrau e volta a andar.
		tw.tween_callback(func(): _escalando = false)
		var t2 := tempo * (1.0 if chega else 0.5)
		var trans2 := Tween.TRANS_QUAD if chega else Tween.TRANS_LINEAR
		tw.tween_property(self, "_base", destino, t2).set_trans(trans2).set_ease(Tween.EASE_OUT)
		tw.parallel().tween_property(self, "_ciclo_dist", d0 + plano, t2) \
			.set_trans(trans2).set_ease(Tween.EASE_OUT)
		tw.parallel().tween_property(self, "_arco", 0.0, t2) \
			.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
		## E volta ao normal ao pousar em cima do degrau. Sem esta volta o
		## estiramento se acumularia degrau após degrau e a unidade chegaria ao
		## alto da encosta esticada.
		if degrau and passo.y > 0.0:
			tw.parallel().tween_property(self, "_esmaga", Vector2.ONE,
				t2).set_trans(Tween.TRANS_SINE)
		tw.parallel().tween_property(self, "_passo_t", 1.0, t2) \
			.set_trans(Tween.TRANS_LINEAR)

	## Chegada: amortece. O corpo achata contra o chão e volta com uma
	## sobra elástica, que é o que diz que ele PAROU em vez de o tween ter
	## simplesmente acabado.
	##
	## Mais brando desde 22/09/2026 (era 1,13 × 0,87 com volta elástica): a
	## chegada agora já desacelera e passa pelo quadro de FREIO, e o achatamento
	## forte em cima disso lia como borracha.
	if not encadeado:
		tw.tween_property(self, "_esmaga", Vector2(1.05, 0.95), 0.05).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
		tw.tween_property(self, "_esmaga", Vector2.ONE, 0.10).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	tw.tween_callback(func():
		_andando = false
		_correndo = false
		_escalando = false
		## O ciclo continua VIVO depois que o corpo para: é o que deixa o toque
		## seguinte pegar o pé de onde ele ficou. Ver `CICLO_VIVO`.
		_ciclo_vivo = CICLO_VIVO
		if encadeado:
			_emenda = EMENDA
		else:
			## O FREIO entra AQUI, e nao antes do amortecimento de chegada:
			## enquanto o corpo ainda chegava ele contava como caminhada, e a
			## ordem saia andar -> parado -> freio. Agora e o primeiro quadro de
			## quem ja parou de andar, e o parado vem quando ele solta.
			definir_pose(pose_de_freio(), FREIO_SEG)
		animacao_terminou.emit())


## O arquétipo que decide a folha do ciclo (guardado: é lido a cada quadro).
func _arquetipo_do_ciclo() -> String:
	if _arq_ciclo == "?":
		_arq_ciclo = ArteImportada.arquetipo_de(unidade) if unidade != null else ""
	return _arq_ciclo


## Passos andados desde a largada, em PASSOS (meio ciclo cada).
func _fase_do_ciclo() -> float:
	return _ciclo_ref_fase + (_ciclo_dist - _ciclo_ref_dist) / _passada_atual()


func _passada_atual() -> float:
	var p := ArteImportada.passada_em_casas(_arquetipo_do_ciclo())
	return p * (CORRIDA_PASSADA if _ciclo_corre else 1.0)


## Troca andar ↔ correr SEM saltar de quadro: a fase continua de onde estava e
## só o comprimento do passo muda dali em diante.
func _trocar_modo_do_ciclo(corre: bool) -> void:
	if corre == _ciclo_corre:
		return
	## A fase continua de onde estava, mas ENCAIXADA na fronteira do quadro
	## seguinte (um quadro é um quarto de passo). Sem isso a troca caía no meio
	## de um quadro, o passo novo o cortava, e aparecia um desenho de uma tela
	## só no meio da corrida — foi assim que a conferência achou "ritmo
	## desigual" em 28 unidades, com a caminhada inteira certa.
	_ciclo_ref_fase = ceilf(_fase_do_ciclo() * 4.0) / 4.0
	_ciclo_ref_dist = _ciclo_dist
	_ciclo_corre = corre


## Qual quadro do ciclo de oito está na tela agora (0..7).
func quadro_do_ciclo() -> int:
	return int(fposmod(_fase_do_ciclo(), 2.0) * 4.0) % QUADROS_DO_CICLO


## O nome da pose do quadro `n` do ciclo para ESTA unidade: a célula própria
## de oito quando a folha existe, e a folha de quatro que ela já tem quando não.
func pose_do_ciclo(n: int, correndo: bool) -> String:
	var arq := _arquetipo_do_ciclo()
	if correndo and ArteImportada.tem_ciclo(arq, true):
		return "corre_%d" % n
	if ArteImportada.tem_ciclo(arq, false):
		return "passo_%d" % n
	## Correndo SEM folha de corrida (os heróis e os NPCs, até o Codex entregar):
	## vale a folha de andar, com os quatro desenhos dela e a cadência da
	## corrida. A tabela de corrida antiga usava só três das quatro colunas —
	## a passagem entrava duas vezes e a quarta coluna nunca aparecia —, e o
	## desenho repetido ficava o dobro do tempo na tela. A conferência mediu
	## isso em cinco heróis: "corrida com desenhos de 3 a 7 telas".
	##
	## Isto NÃO é a corrida definitiva: correr com a folha de andar é o que o
	## cliente recusou. É o que dá para tocar sem inventar desenho, e sai assim
	## que `CODEX_PEDIDO_CAMINHADA_8Q_E_NPCS.md` chegar.
	return String(PASSO_PARA_FOLHA_DE_QUATRO[n % QUADROS_DO_CICLO])


func pose_de_freio() -> String:
	if ArteImportada.tem_ciclo(_arquetipo_do_ciclo(), false):
		return "freio"
	## Na folha de quatro o freio é um ÚLTIMO CONTATO, e contato é o pé que está
	## À FRENTE. Fixo em `andar_a`, um passo que terminou no pé direito voltava
	## para o esquerdo só para parar: a perna andava PARA TRÁS na hora de frear,
	## e esse quadro fica 0,10 s na tela — mais que qualquer quadro da caminhada.
	## O freio é o PRÓXIMO contato, e não o contato que está na tela.
	##
	## Parar é o pé que está no ar terminar de descer: o desenho TEM de trocar,
	## senão o quadro que já estava na tela fica segurado `EMENDA` mais
	## `FREIO_SEG` — quase um quarto de segundo de perna congelada no fim de
	## cada casa. Fixo em `andar_a`, ele trocava metade das vezes e na outra
	## metade voltava a perna para trás. O contato seguinte acerta as duas.
	return FREIO_DA_FOLHA_DE_QUATRO if ceili(_fase_do_ciclo()) % 2 == 0 else "andar_b"


## O ataque físico, medido quadro a quadro no vídeo de referência.
##
## Esta função já foi reescrita três vezes, e as duas primeiras erraram
## pelo mesmo motivo, que vale deixar registrado: eu tentei dar peso ao
## golpe com FÍSICA — avanço do corpo, agachada, estica, parada de tempo
## — e a referência não tem NADA disso. Medindo a 60 quadros por segundo:
##
##   quadros  0..11   arma erguida atrás da cabeça, corpo PARADO   (0,18 s)
##   quadros 11..17   arma descendo à frente                       (0,10 s)
##   quadros 17..35   arma varrida para baixo, corpo seguindo     (0,30 s)
##   quadro     ~39   número de dano nasce no alvo
##   quadros 35..48   guarda e volta ao parado                    (0,22 s)
##
## O atacante NÃO SAI DO LUGAR em nenhum quadro, não deforma e não pisca.
## Cada pose fica PARADA por seis a dezoito quadros — é animação de quadro
## segurado, não de interpolação. O peso vem de três coisas só: o tempo que
## a arma passa erguida antes de descer, o tamanho do arco que ela varre, e
## o fato de o golpe inteiro levar quase um segundo.
##
## O deslize do corpo era justamente o que fazia parecer duro: a pose dizia
## “braço girando” e o corpo dizia “tronco escorregando no gelo”, e as duas
## leituras brigavam. Tirar o deslize resolveu mais do que qualquer ajuste
## de curva resolveria.
##
## `direcao` e `forca` continuam na assinatura porque a cena passa os dois,
## e `forca` ainda serve para o crítico esticar a espera antes do impacto.
## `impacto` é emitido no quadro em que a arma chega ao alvo.
## A linha do tempo do golpe, medida no vídeo e escrita como DADO.
##
## Ela era código solto dentro de `golpear`, e isso passou a doer quando os
## dezesseis heróis entraram desenhados: eu precisava conferir, fora do jogo, o
## que está na tela em cada momento do golpe — e uma folha de contato que lesse
## os tempos de um lugar e o jogo de outro mentiria no dia em que os dois
## divergissem. Agora a folha e o jogo leem a MESMA tabela.
##
## `prender` é por quanto tempo a pose fica travada contra o balanço ocioso;
## `impacto_antes` marca o passo cujo início é o quadro do acerto.
const TEMPOS_DO_GOLPE: Array[Dictionary] = [
	## Arma erguida. É o quadro mais longo do golpe, e é ele que faz a coisa
	## toda ter peso — o olho tem tempo de ver a arma parada no alto antes de
	## ela sumir na descida.
	{"pose": "preparo2", "seg": 0.18, "prender": 1.4},
	## Descendo à frente.
	{"pose": "ataque_a", "seg": 0.10, "prender": 1.4},
	## Varrida. O quadro em que a lâmina atravessa a frente do corpo, segurado
	## meio segundo longo — na referência é aqui que o olho fica. É o único
	## passo que a força do crítico estica.
	{"pose": "ataque", "seg": 0.30, "prender": 1.4, "estica_com_forca": true},
	## Arremate. O impacto nasce AQUI, no fim da varrida e não no começo dela.
	{"pose": "golpe_fim", "seg": 0.12, "prender": 1.0, "impacto_antes": true},
	## Guarda, e aí sim de volta ao parado.
	{"pose": "golpe_volta", "seg": 0.10, "prender": 0.30},
]


func golpear(_direcao: Vector3, forca := 1.0) -> void:
	## Nada de empurrão nem esmagamento: o corpo fica onde está.
	_empurrao = Vector3.ZERO
	_esmaga = Vector2.ONE
	var tw := create_tween()
	for passo: Dictionary in TEMPOS_DO_GOLPE:
		if bool(passo.get("impacto_antes", false)):
			tw.tween_callback(func() -> void: impacto.emit())
		var nome := String(passo["pose"])
		var prender := float(passo["prender"])
		tw.tween_callback(func() -> void: definir_pose(nome, prender))
		var seg := float(passo["seg"])
		if bool(passo.get("estica_com_forca", false)):
			seg /= maxf(0.7, forca)
		tw.tween_interval(seg)
	tw.tween_callback(func(): animacao_terminou.emit())


## Conjurar, no mesmo formato do golpe: poses SEGURADAS, corpo parado.
##
## A magia se separa do ataque por dois sinais, e nenhum deles é movimento:
## ela demora mais para sair (o recolhimento sozinho leva mais tempo que o
## golpe inteiro até a varrida) e termina com o corpo ABERTO, braços e arma
## no alto, em vez de fechado em guarda.
const TEMPOS_DA_MAGIA: Array[Dictionary] = [
	## Recolhe: agacha e se fecha sobre a arma baixa. Só este passo já leva mais
	## tempo que o golpe inteiro até a varrida, e é assim que a magia se anuncia
	## como magia antes de qualquer efeito aparecer.
	{"pose": "conjura_a", "seg": 0.24, "prender": 1.6},
	## Começa a subir, ainda fechado.
	{"pose": "conjura_b", "seg": 0.10, "prender": 1.4},
	## Abre: braços e arma no alto. Fica assim enquanto o efeito nasce.
	{"pose": "magia", "seg": 0.34, "prender": 1.2},
	## Desce os braços e volta.
	{"pose": "magia_b", "seg": 0.16, "prender": 0.40},
]


## Os tempos da VARREDURA: habilidade física de área.
##
## Existia um buraco aqui, e ele valia oito das dezesseis pessoas. `conjurar()`
## era chamada para TODA habilidade, e metade delas é física: a Ceifa do Léo, a
## Chuva de Flechas do Thauan, a Dança Curva do Bill. Todas se recolhiam, se
## fechavam sobre a arma baixa e ABRIAM os braços no alto — o gesto de quem
## conjura. Um ladino ceifando com pose de mago.
##
## A varredura sai das mesmas células do golpe, e não das de magia. O que a
## separa do golpe comum é o TEMPO: ela recua mais (0,26 contra 0,18) e sustenta
## a varrida (0,40 contra 0,30), porque cobre área. Um remate de quatro turnos
## de recarga que passasse tão rápido quanto um golpe básico não valeria a
## espera — e valer a espera é metade do que faz dele um remate.
##
## Os números do golpe medido no vídeo NÃO mudam: esta é outra tabela, e a
## ordem do cliente sobre `TEMPOS_DO_GOLPE` continua intacta.
const TEMPOS_DA_VARREDURA: Array[Dictionary] = [
	{"pose": "preparo2", "seg": 0.26, "prender": 1.4},
	{"pose": "ataque_a", "seg": 0.10, "prender": 1.4},
	{"pose": "ataque", "seg": 0.40, "prender": 1.4},
	{"pose": "golpe_fim", "seg": 0.14, "prender": 1.0},
	{"pose": "golpe_volta", "seg": 0.12, "prender": 0.30},
]

## Os tempos da MISERICÓRDIA: o único remate que toca corpo.
##
## Quinze dos dezesseis remates são área centrada num tile, e neles o olho lê o
## chão. Este é o outro: alvo único, corpo a corpo, e por isso é o único que
## ganha gesto próprio em vez de entrar numa das duas famílias.
##
## O ritmo é o contrário do golpe: o golpe segura a arma no alto e resolve
## rápido; este PARA antes. Meio segundo de arma erguida e imobilidade, depois
## um golpe só, curto. A pausa é o gesto — é o que separa executar de bater.
const TEMPOS_DA_MISERICORDIA: Array[Dictionary] = [
	{"pose": "preparo2", "seg": 0.50, "prender": 2.0},
	{"pose": "ataque", "seg": 0.12, "prender": 1.6},
	{"pose": "golpe_fim", "seg": 0.22, "prender": 1.0},
	{"pose": "golpe_volta", "seg": 0.10, "prender": 0.30},
]


## Habilidade física de área: varre, e não conjura.
func varrer() -> void:
	_tocar_tabela(TEMPOS_DA_VARREDURA)


## O remate de alvo único do Ronin.
func misericordia() -> void:
	_tocar_tabela(TEMPOS_DA_MISERICORDIA)


## Toca uma tabela de tempos, passo a passo. As duas famílias novas usam isto em
## vez de repetir o laço; `golpear` e `conjurar` têm cada uma o seu porque
## carregam coisa a mais (estiramento e foco de câmera).
func _tocar_tabela(tabela: Array[Dictionary]) -> void:
	var tw := create_tween()
	for passo: Dictionary in tabela:
		var nome := String(passo["pose"])
		var prender := float(passo["prender"])
		var quanto := float(passo["seg"])
		tw.tween_callback(func() -> void: definir_pose(nome, prender))
		tw.tween_interval(quanto)
	tw.tween_callback(func() -> void: animacao_terminou.emit())


func conjurar() -> void:
	_empurrao = Vector3.ZERO
	_esmaga = Vector2.ONE
	var tw := create_tween()
	for passo: Dictionary in TEMPOS_DA_MAGIA:
		var nome := String(passo["pose"])
		var prender := float(passo["prender"])
		tw.tween_callback(func() -> void: definir_pose(nome, prender))
		tw.tween_interval(float(passo["seg"]))
	tw.tween_callback(func(): animacao_terminou.emit())


## Tomar dano: TROCA DE POSE e fica nela. Sem recuo, sem esmagamento, sem
## clarão branco.
##
## Medido no vídeo, quadro a quadro: no instante do golpe o alvo passa da
## postura agachada para uma postura ERGUIDA — uma pose completamente
## diferente, não uma variação da anterior — e permanece nela por mais de
## meio segundo. Ele não anda um pixel, não deforma e não muda de cor. O que
## voa é um ESTÔURO alaranjado por cima do corpo, oito quadros, e o número,
## que nasce já no tamanho cheio e sobe devagar.
##
## As versões anteriores empurravam, achatavam e pintavam o alvo de branco.
## As três coisas juntas faziam a pancada parecer um interruptor sendo
## acionado; a referência é mais quieta e acerta muito mais, porque a
## informação fica toda no desenho e o efeito fica todo no ESTÔURO.
##
## Vale igual para os dois lados: aliado e inimigo usam esta mesma rotina.
## Os tempos do DANO, agora em tabela como os outros.
##
## Eram dois `definir_pose` soltos dentro de `apanhar()`. Vira dado pelo mesmo
## motivo que os do golpe viraram: a folha de conferência LÊ as tabelas em vez
## de guardar cópia, e o que está escrito à mão dentro de uma função é
## exatamente o que ela não consegue conferir. Foi assim que "dano mostra uma
## imagem só" sobreviveu — a folha cobria golpe e magia, e o dano estava fora
## do alcance dela.
##
## Meio segundo largo no primeiro: o alvo tem de ficar visível na pose de dano
## enquanto o número ainda sobe, senão o jogador lê o número e não vê em quem
## ele caiu. O segundo é o corpo voltando, e é curto.
const TEMPOS_DO_DANO: Array[Dictionary] = [
	{"pose": "dano", "seg": 0.30},
	{"pose": "dano_b", "seg": 0.16},
]


func apanhar(_de: Vector3) -> void:
	_empurrao = Vector3.ZERO
	_esmaga = Vector2.ONE
	definir_pose(String(TEMPOS_DO_DANO[0]["pose"]), 0.44)
	var tw := create_tween()
	tw.tween_interval(float(TEMPOS_DO_DANO[0]["seg"]))
	var qual := String(TEMPOS_DO_DANO[1]["pose"])
	var quanto := float(TEMPOS_DO_DANO[1]["seg"])
	tw.tween_callback(func(): definir_pose(qual, quanto))


## Esquivar: o golpe passou e o corpo saiu da linha dele.
##
## Isto existia como TEXTO. Quando o ataque errava, a cena escrevia "Errou"
## acima do alvo e mais nada acontecia — o defensor ficava parado no vaivém
## enquanto uma lâmina atravessava o lugar onde ele estava. Errar é o segundo
## resultado mais comum de um ataque neste jogo e era o único sem imagem.
##
## Segue a gramática dos outros: pose SEGURADA e corpo quase parado. O quase é
## a diferença — aqui há deslocamento de verdade, e ele é a coisa toda. Mas é um
## deslocamento CURTO e que volta: um oitavo de tile para trás em cinco
## centésimos, e o resto do tempo voltando. Recuo grande faria o alvo parecer
## empurrado, que é o que acontece quando o golpe ACERTA.
##
## O recuo é calculado no MUNDO, a partir de onde o atacante está, e por isso
## funciona com o sprite espelhado ou não — o mesmo motivo pelo qual as poses
## derivadas deste projeto só mexem no eixo vertical.
func esquivar(de: Vector3) -> void:
	_esmaga = Vector2.ONE
	definir_pose("esquiva", 0.42)
	var fuga := global_position - de
	fuga.y = 0.0
	## Atacante em cima do alvo (magia centrada, por exemplo): sem direção para
	## fugir, fica só a pose. Inventar um lado seria escolher um ao acaso.
	if fuga.length_squared() < 0.0001:
		var tw_parado := create_tween()
		tw_parado.tween_interval(0.26)
		tw_parado.tween_callback(func(): definir_pose("esquiva_b", 0.14))
		return
	var alvo := fuga.normalized() * 0.13

	var tw := create_tween()
	tw.tween_property(self, "_empurrao", alvo, 0.05).set_trans(Tween.TRANS_QUINT).set_ease(Tween.EASE_OUT)
	tw.tween_interval(0.16)
	tw.tween_callback(func(): definir_pose("esquiva_b", 0.20))
	tw.tween_property(self, "_empurrao", Vector3.ZERO, 0.18).set_trans(Tween.TRANS_SINE)


## Segurar a posição: liga ou desliga a postura de guarda.
##
## O traço Muralha dá 40% de defesa a mais a quem termina o turno sem ter
## andado, e essa era uma regra que só existia dentro da conta do dano. O
## jogador tinha de saber de cor que ficar parado valia alguma coisa, porque
## nada na tela diferenciava um personagem em guarda de um personagem à toa.
##
## Não é uma animação disparada: é um ESTADO de repouso. Por isso não usa tween
## nem pose presa — troca qual par de quadros o vaivém ocioso alterna, e
## `_atualizar_pose` cuida do resto.
func defender(ligado: bool) -> void:
	if _guarda == ligado:
		return
	_guarda = ligado
	## Se uma pose de ação estiver presa, ela termina antes; a troca entra
	## sozinha quando o `_pose_presa` zerar.
	if _pose_presa <= 0.0 and not _andando:
		definir_pose("defesa" if ligado else "parado")


## Usar um item: recolhe e solta, na metade do tempo de um feitiço.
##
## O usuário ficava PARADO enquanto o efeito do item nascia em cima do alvo —
## um frasco que se abre sozinho no ar. É o mesmo defeito que a conjuração já
## tinha antes de ganhar o recolhimento: efeito sem causa visível.
##
## Metade do tempo da magia, e é o que separa os dois na tela. Um feitiço se
## anuncia; um item é rápido de propósito, porque quem trabalha é o objeto.
const TEMPOS_DO_ITEM: Array[Dictionary] = [
	## Recolhe ao peito.
	{"pose": "usar_a", "seg": 0.14, "prender": 0.90},
	## Ergue e solta.
	{"pose": "usar_b", "seg": 0.22, "prender": 0.70},
]


func usar_item() -> void:
	_empurrao = Vector3.ZERO
	_esmaga = Vector2.ONE
	var tw := create_tween()
	for passo: Dictionary in TEMPOS_DO_ITEM:
		var nome := String(passo["pose"])
		var prender := float(passo["prender"])
		tw.tween_callback(func() -> void: definir_pose(nome, prender))
		tw.tween_interval(float(passo["seg"]))
	tw.tween_callback(func(): animacao_terminou.emit())


func curar_efeito() -> void:
	_flash = 0.8


## Os tempos da COMEMORAÇÃO.
##
## Era `definir_pose("vitoria", 3.0)`: **uma imagem segurada três segundos**.
## Contei, não supus — uma imagem, nos dezesseis e nas três vistas. Três
## segundos é muito tempo para um boneco imóvel, e este é o último quadro de
## uma batalha ganha: era o momento mais importante do jogo e o mais parado.
##
## O ritmo é o inverso do golpe de propósito. O golpe segura o quadro forte e
## resolve rápido; a comemoração ergue rápido e SUSTENTA, com o corpo assentando
## duas vezes no meio. É a diferença entre um gesto que acontece com o inimigo
## e um gesto que acontece com quem joga.
const TEMPOS_DA_VITORIA: Array[Dictionary] = [
	{"pose": "vitoria", "seg": 0.55},
	{"pose": "vitoria_b", "seg": 0.35},
	{"pose": "vitoria", "seg": 0.55},
	{"pose": "vitoria_b", "seg": 0.35},
	{"pose": "vitoria", "seg": 1.20},
]


## Quanto cada uma das duas poses do PÓDIO fica na tela, no laço que segura o
## fim da comemoração. Ritmo de respiração, e não de gesto: o gesto já aconteceu.
const PODIO_A := 0.95
const PODIO_B := 0.55

var _tw_festa: Tween = null
var _tw_podio: Tween = null


## Comemoração de vitória, para a cena chamar no fim.
##
## Cada herói tem a SUA (`ComemoracoesDosHerois`, 24/09/2026). Quem não tem —
## os bichos, e qualquer arquétipo novo — cai na tabela antiga, que continua
## valendo e continua servindo de rede.
##
## `fx_pai` é o nó em que os efeitos nascem. Sem ele a coreografia roda sem
## efeito nenhum, e é assim que a medição a roda: o que se cobra lá é a ordem
## dos desenhos, e não o brilho.
func comemorar(fx_pai: Node3D = null) -> void:
	if _tw_festa != null and _tw_festa.is_valid():
		_tw_festa.kill()
	if _tw_podio != null and _tw_podio.is_valid():
		_tw_podio.kill()
	var arq := _arquetipo_do_ciclo()
	if not ComemoracoesDosHerois.tem(arq):
		_tw_festa = create_tween()
		for passo: Dictionary in TEMPOS_DA_VITORIA:
			var qual := String(passo["pose"])
			var quanto := float(passo["seg"])
			_tw_festa.tween_callback(func() -> void: definir_pose(qual, quanto))
			_tw_festa.tween_interval(quanto)
		return
	var cor := ComemoracoesDosHerois.cor(arq)
	_tw_festa = create_tween()
	for passo: Dictionary in ComemoracoesDosHerois.passos(arq):
		_encenar_passo(_tw_festa, passo, cor, fx_pai)
	var duplas := ComemoracoesDosHerois.podio(arq)
	_tw_festa.tween_callback(func() -> void: _laco_do_podio(duplas))


## Um passo da coreografia: troca a vista e a pose de uma vez, e leva o corpo
## até o deslocamento pedido e de volta dentro do próprio passo.
##
## A ida dura 45% e a volta 55%: chegar mais rápido do que voltar é o que faz o
## gesto ter ATAQUE. Invertido, todo passo lê como o boneco sendo puxado.
func _encenar_passo(tw: Tween, passo: Dictionary, cor: Color, fx_pai: Node3D) -> void:
	var pose := String(passo["pose"])
	var seg := float(passo["seg"])
	var vista := String(passo.get("vista", ""))
	var sobe := float(passo.get("sobe", 0.0))
	var lado := float(passo.get("lado", 0.0))
	var esmaga: Vector2 = passo.get("esmaga", Vector2.ONE)
	var efeito := String(passo.get("fx", ""))
	var brilho := float(passo.get("brilho", 0.0))
	var mantem := bool(passo.get("mantem", false))
	tw.tween_callback(func() -> void:
		if vista != "" and unidade != null:
			unidade.facing = ComemoracoesDosHerois.FACING_DA_VISTA[vista]
		## Segura um pouco MAIS que o passo: se a prisão vencer antes do passo
		## seguinte começar, `_atualizar_pose` devolve o parado por um quadro, e
		## um quadro de parado no meio de um gesto é um pisca.
		definir_pose(pose, seg + 0.05)
		if brilho > 0.0:
			_flash = brilho
		if efeito != "" and fx_pai != null:
			BattleFX.comemoracao(fx_pai, base_no_chao(), cor, efeito))
	var alvo := Vector3(_lado_da_tela() * lado, sobe, 0.0)
	tw.tween_property(self, "_empurrao", alvo, seg * 0.45) \
			.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	tw.parallel().tween_property(self, "_esmaga", esmaga, seg * 0.45) \
			.set_trans(Tween.TRANS_SINE)
	if mantem:
		## O passo que MANTÉM não devolve o corpo ao chão: é assim que o salto do
		## Bill vira um arco só, e não dois pulinhos emendados.
		tw.tween_interval(seg * 0.55)
		return
	tw.tween_property(self, "_empurrao", Vector3.ZERO, seg * 0.55) \
			.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	tw.parallel().tween_property(self, "_esmaga", Vector2.ONE, seg * 0.55) \
			.set_trans(Tween.TRANS_SINE)


## Para que lado da TELA o corpo avança. Sempre no eixo horizontal, nunca em
## direção à lente: com billboard cheio, andar para a câmera só faz o boneco
## crescer, e crescer não é gesto.
func _lado_da_tela() -> float:
	return -1.0 if unidade != null and unidade.facing.x < 0 else 1.0


## O laço que segura o fim: duas poses alternando até a tela de vitória fechar.
func _laco_do_podio(duplas: Array) -> void:
	if duplas.size() < 2:
		return
	var a := String(duplas[0])
	var b := String(duplas[1])
	_empurrao = Vector3.ZERO
	_esmaga = Vector2.ONE
	_tw_podio = create_tween().set_loops()
	_tw_podio.tween_callback(func() -> void: definir_pose(a, PODIO_A + 0.05))
	_tw_podio.tween_interval(PODIO_A)
	_tw_podio.tween_callback(func() -> void: definir_pose(b, PODIO_B + 0.05))
	_tw_podio.tween_interval(PODIO_B)


## Entrada em campo de quem chega com a batalha já em curso.
##
## O grupo passou de cinco para dezesseis com substituição no meio do combate:
## alguém vai APARECER num tile vazio enquanto o jogador olha para outro canto.
## Uma figura que simplesmente existe no quadro seguinte não lê como reforço
## chegando, lê como falha de desenho.
##
## Segue a mesma gramática da tabela de golpe medida no vídeo, e de propósito
## os mesmos quatro tempos na mesma ordem — é isso que faz a entrada soar como
## parte deste jogo e não como efeito importado de outro:
##
##   0,18 s   só a SOMBRA no tile; o corpo ainda não existe
##   0,10 s   o corpo entra DE CORTE, na pose de passo no ar
##   0,30 s   pose de chegada, segurada
##   0,22 s   assentamento no parado
##
## Pose segurada e cortada, corpo sem deslocamento, placa sem deformação e sem
## clarão nenhum: as quatro condições que o cliente já recusou ver quebradas
## duas vezes.
##
## Por que CORTE e não esmaecimento do corpo: a placa usa recorte por alfa
## (`ALPHA_CUT_DISCARD`), e sob recorte não existe meio-termo — qualquer
## opacidade abaixo do limiar descarta o pixel inteiro. Um esmaecimento ali não
## esmaece, ele estala no meio do caminho. A sombra é que pode esmaecer, porque
## ela usa mistura comum; e é ela quem reserva o tile e diz onde olhar antes de
## haver o que ver.
func entrar() -> void:
	_empurrao = Vector3.ZERO
	_esmaga = Vector2.ONE
	_caindo = false
	_fade = 0.0
	if _sombra != null:
		_sombra.transparency = 1.0
	## Segura a pose pelo tempo TOTAL da entrada, senão o vaivém do parado
	## volta por baixo e desmancha a sequência no meio.
	definir_pose("salto", 0.80)

	var tw := create_tween()
	if _sombra != null:
		tw.tween_property(_sombra, "transparency", 0.0, 0.18)
	else:
		tw.tween_interval(0.18)
	tw.tween_callback(func() -> void: _fade = 1.0)
	tw.tween_interval(0.10)
	tw.tween_callback(func() -> void: definir_pose("vitoria", 0.30))
	tw.tween_interval(0.30)
	tw.tween_callback(func() -> void: definir_pose("parado"))
	tw.tween_interval(0.22)
	tw.tween_callback(func() -> void: animacao_terminou.emit())


## Queda: o corpo tomba de lado, afunda e desbota. O nó só é liberado no fim,
## para a cena não precisar coordenar o tempo disso.
func cair() -> void:
	## A pose de DERROTA, e não a de dano.
	##
	## As oito famílias do bestiário vêm com um quadro de corpo caído desenhado
	## na folha — sempre vieram —, e ele estava no disco sem ninguém pedir:
	## `cair()` usava a célula de DANO, então todo bicho do jogo morria com a
	## cara de quem levou uma pancada e continua em pé, enquanto a placa afundava
	## por baixo dele. Duas leituras contrárias no mesmo instante.
	##
	## Para os dezesseis heróis a folha não traz quadro de queda, e o recuo de
	## `ArteImportada` devolve DANO — que é exatamente o que se tinha antes. Os
	## bichos melhoram, ninguém piora.
	##
	## A guarda cai junto: quem morre não está mais segurando posição nenhuma.
	_guarda = false
	definir_pose("derrota", 9.0)
	## Desliga o recorte por alfa enquanto o corpo some.
	##
	## O desbotar do fim desta rotina é um tween em `_fade`, e `_fade` entra em
	## `modulate`. Sob `ALPHA_CUT_DISCARD` o motor compara o alfa FINAL com o
	## limiar e descarta o pixel inteiro: a opacidade descendo de 1 para 0
	## nunca foi vista como desbotar, ela estalava de uma vez ao cruzar a
	## metade do caminho. Aqui o custo de desligar é nulo — a unidade está
	## morrendo e o nó é liberado logo em seguida, então a ordenação de
	## transparência que o recorte protegia não tem mais o que proteger.
	_placa.alpha_cut = SpriteBase3D.ALPHA_CUT_DISABLED
	## A queda passa a mandar na escala da placa; o esmagamento sai de cena.
	_caindo = true
	var tw := create_tween()
	tw.set_parallel(true)
	## O corpo AFUNDA e se achata, em vez de tombar de lado.
	##
	## Tombar era um giro em Z na placa, e giro na placa não existe mais:
	## sob billboard cheio o motor reescreve a orientação dela todo quadro e
	## a rotação era simplesmente ignorada. Afundar escalando lê como queda
	## do mesmo jeito, e tem a vantagem de funcionar de qualquer ângulo de
	## câmera — tombar para a esquerda ficava errado quando a câmera dava
	## meia volta.
	tw.tween_property(_placa, "scale", Vector3(1.15, 0.18, 1.0), 0.55).set_trans(Tween.TRANS_BACK)
	tw.tween_property(_sombra, "scale", Vector3(1.25, 1.0, 1.25), 0.55)
	tw.chain().tween_property(self, "_fade", 0.0, 0.35)
	tw.chain().tween_callback(func():
		animacao_terminou.emit()
		queue_free())


## --- Quadro a quadro ---

func _process(delta: float) -> void:
	_fase += delta
	if not _andando and _ciclo_vivo > 0.0:
		_ciclo_vivo = maxf(0.0, _ciclo_vivo - delta)

	_atualizar_pose(delta)

	## Balanço parado. Some enquanto anda, senão o passo fica saltitante — e
	## some também enquanto uma pose está PRESA, que é o caso do golpe inteiro,
	## da conjuração e da reação ao dano.
	##
	## Isto é da mesma família do deslize que eu já tinha tirado do ataque. A
	## referência não move o atacante em nenhum quadro, e o balanço ocioso é
	## movimento: com ele ligado, o corpo subia e descia dois centésimos de tile
	## durante os oito décimos do golpe, e a pose deixava de ler como SEGURADA
	## para ler como o boneco esperando. Quadro segurado precisa ficar parado de
	## verdade; é disso que vem o peso.
	var bob := 0.0
	if not _andando and _pose_presa <= 0.0:
		var ritmo := BOB_PERIODO / (BOB_ATIVO if _ativo else 1.0)
		bob = sin(_fase * TAU / ritmo) * BOB_ALTURA * (1.6 if _ativo else 1.0)

	## O corpo marcando o passo. Ver `PASSO_QUIQUE`.
	##
	## Fora da escalada: subir degrau é um gesto só, com o arco próprio, e
	## quicar em cima dele faria a subida tremer. E fora de pose presa, pelo
	## mesmo motivo que o balanço parado sai do golpe.
	##
	## Desde 22/09/2026 segue o CICLO, e não a casa: dentro de um passo, 0 é o
	## contato, 0,25 o recuo (o corpo mais baixo), 0,5 a passagem e 0,75 a
	## elevação (o mais alto). O peso vai para o lado da perna de apoio e troca
	## a cada passo.
	var passo_corpo := Vector3.ZERO
	if _andando and not _escalando and _pose_presa <= 0.0:
		var fase_passo := _fase_do_ciclo()
		var p := fposmod(fase_passo, 1.0)
		if _ciclo_corre:
			passo_corpo.y = maxf(0.0, sin((p - 0.5) * TAU)) * VOO_DA_CORRIDA
		elif not ArteImportada.tem_ciclo(_arquetipo_do_ciclo(), false):
			passo_corpo.y = (0.5 - 0.5 * cos((p - 0.25) * TAU)) * SOBE_DESCE
		var lado := Vector3(-_dir_passo.z, 0.0, _dir_passo.x)
		passo_corpo += lado * sin(fase_passo * PI) * PESO_DE_LADO

	## O balanço parado NÃO levanta o corpo (cliente, 13/09/2026: "os personagens
	## flutuam no chão quando estão parados"). Subindo a placa inteira, os PÉS
	## saíam do chão a cada respiro. A respiração fica no desenho — `parado` e
	## `parado2`, tronco que desce com o pé plantado — e o `bob` só marca o
	## contratempo da seta de vez.
	position = _base + _empurrao + passo_corpo + Vector3(0.0, _arco, 0.0)
	## O esmagamento vai na PLACA, e não no nó: o nó carrega a posição na
	## grade e a sombra, e nenhum dos dois deve achatar junto com o corpo.
	if _placa != null and not _caindo:
		_placa.scale = Vector3(_esmaga.x, _esmaga.y, 1.0)
	## A sombra fica colada no chão: ela não acompanha o balanço nem o empurrão
	## vertical, senão o personagem parece flutuar junto com ela.
	if _sombra:
		## A altura sai da CONSTANTE, e nao de um 0,012 escrito aqui de novo.
		## Era este o numero que mandava: o construtor punha a sombra na altura
		## certa e esta linha, que roda todo quadro, a devolvia para dentro do
		## chao continuo. Mexer so no construtor nao mudou nada na tela — e
		## durante um bom tempo a conclusao foi que o problema nao era altura.
		_sombra.global_position = Vector3(global_position.x,
			_base.y + ALTURA_DA_SOMBRA, global_position.z)
		## A sombra ENCOLHE quando o corpo sobe no arco do passo. É o sinal que
		## diz ao olho que ele saiu do chão — sombra de tamanho fixo faz o
		## salto parecer o boneco crescendo em vez de subindo.
		var perto := clampf(1.0 - _arco * 1.9, 0.55, 1.0)
		if not _caindo:
			_sombra.scale = Vector3(perto, 1.0, perto)

	## A seta pulsa em contratempo com o corpo: as duas subindo juntas
	## viravam um bloco só e o marcador deixava de saltar aos olhos.
	if _seta != null and _seta.visible:
		_seta.position.y = altura_efeito() * 1.12 \
			+ absf(sin(_fase * 3.1)) * 0.10 - bob

	_atualizar_giro(delta)
	_atualizar_tinta(delta)


## Qual das três vistas desenhadas mostrar — frente, costas ou perfil — e se
## ela sai espelhada. A tabela é lida com o `facing` já GIRADO pela quina de
## onde a câmera olha, e não com o `facing` cru do mundo.
##
## Esta tabela sozinha, sem giro nenhum, foi o conserto de 25/08, e ela vale a
## história inteira porque o mesmo relato do cliente já veio duas vezes com o
## sinal trocado.
##
## Na primeira, a conta era camera-relativa e a câmera saltava de QUARENTA E
## CINCO em quarenta e cinco graus. Com passo de 45° quatro desenhos cardeais
## não quantizam: metade dos ângulos caía entre dois desenhos, a vista trocava
## em lugares onde não havia vista certa, e o que se lia era "quando eu giro a
## câmera todos giram também". A tabela fixa matou aquilo — e cobrou um preço
## que estava escrito aqui com todas as letras: com a câmera girada o desenho
## deixava de bater com o ângulo de observação.
##
## Na segunda, 31/08, o preço veio cobrar. A câmera passou a saltar de NOVENTA
## em noventa (`TacticsCamera.PASSO_GIRO`), e com 90° a conta camera-relativa
## quantiza EXATO — os quatro ângulos do jogo são a mesma quina vista de quatro
## lados, e um passo de câmera é uma PERMUTAÇÃO da tabela, não uma interpolação
## entre desenhos que não existem. A tabela fixa deixou de ser o conserto e
## passou a ser a causa: o cenário girava 90°, o desenho de todo mundo ficava
## idêntico, e em relação ao chão cada boneco parecia ter girado junto. É a
## mesma queixa perceptiva, com o sinal invertido.
##
## O que a referência estabelece: em Arc the Lad III a câmera de batalha NÃO
## gira — é uma quina só, fixa, e por isso lá o sprite nunca precisa se
## perguntar nada: ele está ancorado ao mundo de graça. Nós temos giro, que é
## recurso a mais; a única forma de manter a mesma ancoragem com giro é a vista
## acompanhar a quina. Um personagem que não mexeu não pode mudar de desenho, e
## um campo que girou tem de mudar todos.
##
## Então a tabela continua sendo a de quatro entradas — ela é a convenção
## ancorada em `TacticsCamera.YAW_INICIAL` —, e quem gira é a CHAVE.
const VISTA_DO_FACING := {
	Vector2i(0, 1): [SpriteFactory.FRENTE, false],
	Vector2i(0, -1): [SpriteFactory.COSTAS, false],
	Vector2i(1, 0): [SpriteFactory.PERFIL, false],
	Vector2i(-1, 0): [SpriteFactory.PERFIL, true],
}


## O `facing` do mundo levado para a tela: gira `quartos` de volta no sentido
## que DESFAZ o giro da câmera.
##
## O sentido é o que importa e é fácil de errar em silêncio, então está fixado
## aqui e conferido por teste. A câmera olhando de `YAW_INICIAL + 90°` vê o
## campo girado um quarto no sentido contrário; para o desenho ficar preso ao
## chão, a chave da tabela tem de girar o mesmo tanto no sentido oposto ao da
## câmera. Em coordenadas de grade isso é (x, z) -> (-z, x), aplicado `quartos`
## vezes.
##
## Com `quartos` = 0 devolve o `facing` intacto — que é o que faz o
## comportamento antigo ser o caso particular deste, e o que deixa um sprite
## sem câmera (os testes, a folha de modelos) desenhar como sempre desenhou.
static func facing_na_tela(f: Vector2i, quartos: int) -> Vector2i:
	var r := f
	for _i: int in range(posmod(quartos, 4)):
		r = Vector2i(-r.y, r.x)
	return r


## A vista e o espelhamento para um `facing` de mundo visto de uma quina.
## Devolve `[vista, espelhado]`, ou vazio se o `facing` não for cardeal.
##
## Fica estática e pura de propósito: é a garantia que o teste precisa cobrar —
## dado um facing e um quarto de volta, qual desenho aparece — e cobrá-la sem
## montar cena nenhuma é o que a torna barata o bastante para valer os quatro
## facings vezes os quatro ângulos.
static func vista_para(f: Vector2i, quartos: int) -> Array:
	var par: Variant = VISTA_DO_FACING.get(facing_na_tela(f, quartos))
	if par == null:
		return []
	return [par[0], par[1]]


## A câmera do campo, para saber de que quina se olha. Fica opcional: sem ela o
## sprite desenha pelo `facing` cru, que é o certo fora da batalha.
var camera: TacticsCamera = null


func _atualizar_giro(_delta: float) -> void:
	if unidade == null or _placa == null:
		return
	## `quartos_do_jogador` é ASSENTADO — só muda quando o jogador toca em
	## girar. Ler o ângulo instantâneo aqui trocaria o desenho no meio da
	## varredura de 90°, e trocar desenho durante o movimento é o que piscava:
	## as três vistas são desenhos DIFERENTES, não ângulos do mesmo corpo.
	var quartos := camera.quartos_do_jogador() if camera != null else 0
	var par := vista_para(unidade.facing, quartos)
	if par.is_empty():
		return
	var vista: String = par[0]
	var espelhado: bool = par[1]
	if vista != _vista or espelhado != _espelhado:
		_vista = vista
		_espelhado = espelhado
		_repintar()


## O modelo olha para -Z quando não está girado; esta é a rotação que leva -Z
## até a direção pedida.
static func _angulo_de(f: Vector2i) -> float:
	if f == Vector2i.ZERO:
		return 0.0
	return atan2(-float(f.x), -float(f.y))


func _atualizar_tinta(delta: float) -> void:
	if _placa == null:
		return
	if _flash > 0.0:
		_flash = maxf(0.0, _flash - delta * 3.4)
	var c := Color(1, 1, 1, _fade)
	if _flash > 0.0:
		c = Color(1.0 + 2.0 * _flash, 1.0 + 2.0 * _flash, 1.0 + 2.0 * _flash, _fade)
	_placa.modulate = c


## Redesenha a textura para a pose e a vista de agora. Único lugar que fala
## com o `SpriteFactory`.
func _repintar() -> void:
	if _placa == null or unidade == null:
		return
	var tex := SpriteFactory.sprite(unidade, _pose, _vista)
	_placa.texture = tex
	_assentar_placa(tex)
	_placa.flip_h = _espelhado


## Ajusta `pixel_size` e `offset` à RESOLUÇÃO da textura que acabou de entrar.
##
## Os dois caminhos de sprite não têm mais o mesmo tamanho de imagem: a arte
## desenhada é recortada a 128×160 e o boneco gerado continua sendo desenhado a
## 64×80. Isso é de propósito — as folhas têm detalhe para 128 e o gerador
## desenha em pixel grosso, à mão, com coordenadas que não escalam.
##
## Mas `pixel_size` é o tamanho de UM PIXEL DA TEXTURA em unidades de mundo. Se
## ele ficasse fixo, o mesmo personagem apareceria com o DOBRO da altura quando
## estivesse com a arte desenhada e voltasse ao normal ao equipar uma arma — que
## é justamente a hora em que o gerador reassume. Um personagem que muda de
## tamanho ao trocar de espada.
##
## Então o que é fixo não é o pixel: é a ALTURA EM MUNDO. `PIXEL` continua sendo
## o número medido para a célula de 80 linhas, e aqui ele é dividido pela razão
## entre a textura de agora e essa referência. Dobrou a resolução, o pixel vale
## metade, o boneco tem o mesmo tamanho — e o dobro de detalhe.
##
## O `offset` acompanha pela mesma razão porque ele é contado em pixels de
## textura: é ele que põe o pivô na linha do chão, e o chão está em 76/80 da
## altura da célula seja ela qual for.
func _assentar_placa(tex: Texture2D) -> void:
	if _placa == null or tex == null:
		return
	var ajuste := escala_da_placa(tex, pixel)
	if ajuste.is_empty():
		return
	_placa.pixel_size = float(ajuste["pixel_size"])
	_placa.offset = Vector2(0.0, float(ajuste["offset_y"]))
	## O marcador acompanha a CABEÇA desenhada, e não o alto da célula: ver
	## `escala_da_placa`. Fica aqui, e não em `_montar_seta`, porque a altura
	## depende da textura que está na placa AGORA — pose e folha mudam.
	if _seta != null:
		## A PONTA do marcador é que tem de ficar logo acima da cabeça, e o
		## `Sprite3D` se posiciona pelo CENTRO: sem somar a meia altura dele, o
		## triângulo desce por cima do desenho.
		_seta.position.y = float(ajuste["topo"]) + FOLGA_DA_SETA + 8.0 * _seta.pixel_size


## O `pixel_size` e o `offset` que esta textura pede, em função da RESOLUÇÃO
## dela. Vazio quando não há o que assentar.
##
## Está separada de `_assentar_placa` pelo mesmo motivo que `ArteImportada.
## resolver()` está separada de `textura()`: para o teste PERCORRER esta conta
## em vez de REPRODUZI-LA.
##
## E aqui a lição foi mais cara, porque o teste que eu tinha escrito não era só
## frágil — era vazio. Ele recalculava a fórmula do lado dele e comparava as
## duas alturas em mundo. Só que a fórmula, aberta, é
##
##     altura × (PIXEL / (altura / A))  =  PIXEL × A
##
## e a altura se CANCELA. A função devolvia uma constante, a asserção era
## `0 < 0.0001`, e ela passava para qualquer par de texturas — inclusive se
## `_assentar_placa` fosse apagada inteira, porque o teste nunca a chamava.
##
## É o mesmo defeito que o vizinho da frente 6 descreveu melhor do que eu:
## **um teste que exercita o caminho com o valor NEUTRO da operação não
## exercita o caminho.** Multiplicar por 1, somar 0, ou — como aqui — montar
## uma conta cujos termos se anulam.
## `px` entra por parametro e nao sai do no porque esta funcao e ESTATICA — e
## ela e estatica porque ha teste cobrando a conta sem montar sprite nenhum. O
## padrao e o pixel da vila; o mapa-mundi passa o dele.
static func escala_da_placa(tex: Texture2D, px := PIXEL) -> Dictionary:
	if tex == null:
		return {}
	var k := float(tex.get_height()) / float(SpriteFactory.A)
	if k <= 0.0:
		return {}
	## O recorte inteiro tem uma linha de base comum, mas nem todo desenho usa
	## exatamente a mesma última linha: chapéus, capas e efeitos podem terminar
	## dois ou três pixels antes do limite da célula. Ancorar só pelo tamanho da
	## imagem deixa esses personagens suspensos. Corrigimos pela última linha
	## realmente visível, mantendo o gerador de 80 px e a arte HD na mesma altura.
	var usada := tex.get_image().get_used_rect()
	var base_alvo := float(SpriteFactory.CHAO) * k
	var base_real := float(usada.position.y + usada.size.y) if usada.size != Vector2i.ZERO else base_alvo
	## A borda visual precisa manter a mesma posição relativa ao centro da placa
	## nos dois tamanhos de célula. Para a célula de referência isso equivale a
	## duas vezes o deslocamento da linha do chão; a diferença é compensada aqui
	## sem esticar nem cortar a arte.
	var relacao_pe := 2.0 * (float(SpriteFactory.CHAO) - float(SpriteFactory.A) * 0.5) * k
	var offset_pe := relacao_pe - base_real + float(tex.get_height()) * 0.5
	## A ALTURA DA CABEÇA, em mundo, acima da origem: do alto do que está
	## DESENHADO até a linha do chão, e não até o alto da célula.
	##
	## Foi por confundir as duas que o marcador de "este é você" ficava
	## flutuando no vazio: a arte HD da vila ocupa só parte da célula, então o
	## alto da célula fica muito acima da cabeça. Em Águas Claras o marcador
	## pousava nos PÉS da estalajadeira, a uns 110 pixels de tela acima do
	## herói, e dois leitores atentos — eu e o Diretor — leram a cena errada por
	## causa dele. O jogador olha por dois segundos.
	return {
		"pixel_size": px / k,
		"offset_y": offset_pe,
		"topo": (offset_pe + float(tex.get_height()) * 0.5
			- float(usada.position.y)) * (px / k),
	}


## Cicla os quadros de vaivem e de caminhada, e solta a pose presa quando o
## tempo dela acaba.
func _atualizar_pose(delta: float) -> void:
	if _pose_presa > 0.0:
		_pose_presa = maxf(0.0, _pose_presa - delta)
		if _pose_presa > 0.0:
			return
		## Volta para o repouso que estiver valendo. Cair sempre em "parado"
		## fazia quem estava segurando a posição largar a guarda por um quadro
		## depois de cada reação, e um quadro de guarda largada é um pisca.
		definir_pose("defesa" if _guarda else "parado")
		return

	## Emenda de passo encadeado: segura o quadro de caminhada um instante.
	if not _andando and _emenda > 0.0:
		_emenda = maxf(0.0, _emenda - delta)
		if _emenda > 0.0:
			return
		_proximo_par = true
		_casas_seguidas = 0
		## Soltou a seta: o último pé chega (freio) e só então o parado.
		definir_pose(pose_de_freio(), FREIO_SEG)
		return
	var alvo := ""
	if _andando:
		## No alto do arco o quadro é o de SALTO, com as duas pernas
		## recolhidas. É o que amarra o desenho ao deslocamento: sem ele o
		## corpo sobe no ar ainda alternando perna esquerda e direita, e a
		## caminhada parece patinação.
		## Quatro quadros por casa, sorteados pela FASE do passo:
		## contato → passagem no ar → contato oposto → recolhida.
		##
		## Antes era relógio (`_fase / PASSO_QUADRO`) e dava um quadro por
		## casa. O ciclo também ESPELHA a cada casa — sem isso o mesmo pé
		## lidera sempre e o personagem manca de longe.
		if _escalando:
			## Enquanto sobe, a escalada manda em cima do ciclo: subir degrau
			## é UM gesto, e não um trecho de caminhada com o quadro sorteado.
			alvo = "escalar"
		else:
			alvo = pose_do_ciclo(quadro_do_ciclo(), _ciclo_corre)
	elif _guarda:
		## Segurando a posição: mesma cadência do repouso, outra postura. O
		## respiro continua porque uma guarda congelada lê como jogo travado, e
		## não como alguém firme.
		var ritmo_g := IDLE_QUADRO / (1.7 if _ativo else 1.0)
		alvo = "defesa" if int(_fase / ritmo_g) % 2 == 0 else "defesa2"
	else:
		## Quem esta na vez respira mais rapido. E como se acha o personagem
		## ativo sem precisar olhar para o HUD.
		var ritmo := IDLE_QUADRO / (1.7 if _ativo else 1.0)
		alvo = "parado" if int(_fase / ritmo) % 2 == 0 else "parado2"

	if alvo != _pose:
		definir_pose(alvo)
