class_name SpriteFactory
extends RefCounted

## Desenha os personagens: sprite de campo em várias poses, versão de costas e
## retrato do HUD.
##
## Continua sendo arte gerada, mas não é mais rascunho. O que mudou em relação à
## primeira versão: rampa de cinco tons por material com luz vinda sempre da
## mesma direção, brilho de borda, sombra de contato, e uma pose desenhada por
## momento do combate em vez de uma figura só que era empurrada de um lado para
## o outro. Cada build ganhou também um adereço de cabeça e um manto próprios,
## porque num sprite deste tamanho quem identifica a função à distância é a
## SILHUETA, não a cor da roupa.
##
## Arte encomendada continua tendo prioridade: um PNG em `res://art/units/`
## com o nome do personagem (`Lu.png`) ou da build (`vanguarda.png`)
## substitui o desenho gerado sem exigir mudança nenhuma de código.

const PASTA_ARTE := "res://art/units/"
const PASTA_RETRATO := "res://art/portraits/"
const PASTA_RETRATO_UMBRALUNA_HD := "res://art/portraits/umbraluna_hd/herois/"

## Tela do sprite de campo. Foi de 32x40 para 48x56 e agora para 64x80.
## O motivo do último aumento é proporção: no corpo curto que cabia em 56
## linhas, a cabeça ocupava quase metade do boneco e nada mais cabia entre
## o ombro e o cinto. Cinto, fivela, bandoleira, braçadeira e cano de bota
## só existem porque agora há espaço vertical para eles.
const L := 64
const A := 80
## Linha em que os pés encostam.
const CHAO := 76
## Eixo do corpo.
const CX := 32.0

## Marcos verticais do corpo, do topo para baixo. Reunidos aqui porque a
## proporção é o que mais se ajusta, e porque o desenho inteiro pendura
## nestes quatro números.
##
## Com a cabeça em 20 e os pés em 76, o boneco tem pouco mais de três
## cabeças de altura: levemente chibi, com a cabeça ainda expressiva o
## bastante para ter olhos e sobrancelha, que é o alvo da direção de arte.
const CABECA := 20
const OMBRO := 34
const CINTA := 51
const QUADRIL := 57
const JOELHO := 64

## As três vistas. Quatro direções de grade com três desenhos: frente,
## costas e perfil, e o perfil serve os dois lados espelhado. É a mesma
## economia que os jogos de sprite da época faziam, e ela some no jogo —
## ninguém repara que o cabelo trocou de lado quando o personagem vira.
const FRENTE := "frente"
const COSTAS := "costas"
const PERFIL := "perfil"

const RL := 48
const RA := 48
## Lado do retrato quando ele vem da arte DESENHADA, e não do busto gerado.
##
## O busto gerado tem de continuar em 48: ele é desenhado à mão, pixel a pixel,
## com coordenadas que não escalam — dobrar o quadro dele só espalharia os
## mesmos traços.
##
## A arte desenhada não tem essa amarra, e depois do recorte a 128×160 a cabeça
## na célula tem uns cinquenta pixels de altura. Espremê-la em 48 seria jogar
## fora, de novo, exatamente a resolução que o recorte novo foi buscar. E o
## retrato é onde isso mais se vê: na HUD ele aparece a 34–58 px multiplicados
## pela escala da tela, ou seja, já era ampliado em tela cheia.
const RL_ARTE := 96

static var _cache: Dictionary = {}


## As poses. Cada uma é um conjunto de deslocamentos aplicados às mesmas peças —
## é assim que o personagem continua sendo o mesmo em todas elas.
const POSES := {
	## O "parado" NAO e simetrico de proposito. Um boneco de pe com os dois
	## bracos colados e a arma encostada no corpo le como boneco de vitrine;
	## a referencia esta sempre em guarda, com um ombro a frente e a arma
	## solta do tronco.
	"parado":  {"corpo": 0, "cabeca": 0, "inclina": 1.0, "braco_f": -2, "braco_t": 1,
				"perna_a": 0, "perna_b": 0, "arma": 0.0, "arma_y": 1, "lado": 0.0},
	"parado2": {"corpo": -1, "cabeca": 0, "inclina": 0.6, "braco_f": -3, "braco_t": 0,
				"perna_a": 0, "perna_b": 0, "arma": -5.0, "arma_y": 0, "lado": 0.0},
	## Caminhada: alem das pernas, o corpo inteiro balanca de lado. Metade do
	## elenco usa manto comprido e as pernas mal aparecem — sem o balanco lateral
	## a caminhada deles seria invisivel.
	"andar_a": {"corpo": -2, "cabeca": 0, "inclina": 2.0, "braco_f": -4, "braco_t": 4,
				"perna_a": -4, "perna_b": 4, "arma": 10.0, "arma_y": -1, "lado": -1.0},
	"andar_b": {"corpo": 0, "cabeca": 1, "inclina": -2.0, "braco_f": 4, "braco_t": -4,
				"perna_a": 4, "perna_b": -4, "arma": -10.0, "arma_y": 1, "lado": 1.0},
	## --- Golpe em três tempos ---
	##
	## Um golpe só com o quadro do impacto não tem peso: o braço aparece já
	## chegando, sem ter saído de lugar nenhum. O que dá peso é a sequência
	## que animação desenhada usa há um século: ANTECIPAÇÃO contra o sentido
	## do golpe, INVESTIDA rápida, ARREMATE passando do ponto e voltando.
	##
	## Repare que o ângulo da arma vai de +110 (erguida por cima do ombro de
	## trás) a -110 (varrida até o outro lado): duzentos e vinte graus de
	## percurso em três quadros. É esse arco que o olho lê como força.
	
	## 1. Antecipação: arma erguida atrás da cabeça, corpo QUASE PARADO.
	##
	## O corpo mal se mexe aqui, e isso é medido: no vídeo o atacante
	## levanta a arma e fica em pé, sem agachar nem torcer o tronco. A
	## versão anterior fazia um afundanço de esgrimista que brigava com a
	## própria pose — o que carrega o golpe é a arma NO ALTO, parada,
	## por onze quadros.
	"preparo": {"corpo": 0, "cabeca": 1, "inclina": -3.0, "braco_f": 6, "braco_t": -3,
				"perna_a": 2, "perna_b": -2, "arma": 112.0, "arma_y": -8, "lado": -1.0},
	## 2. Investida: peso todo a frente, arma ja descendo por cima.
	"ataque":  {"corpo": 0, "cabeca": 2, "inclina": 7.0, "braco_f": -11, "braco_t": 5,
				"perna_a": -5, "perna_b": 5, "arma": -72.0, "arma_y": -6, "lado": 2.0},
	## 3. Arremate: a arma passou do ponto e o corpo ainda está seguindo ela.
	"golpe_fim": {"corpo": 1, "cabeca": 1, "inclina": 11.0, "braco_f": -6, "braco_t": 9,
				"perna_a": -8, "perna_b": 8, "arma": -110.0, "arma_y": 4, "lado": 3.0},
	## --- Conjuração em dois tempos ---
	##
	## Mesma lógica do golpe, invertida no eixo vertical: primeiro RECOLHE
	## (agacha, braços para dentro, arma baixa), depois SOLTA (estica, braços
	## e arma no alto). Sem o recolhimento, a magia sai do nada e o efeito na
	## tela parece não ter sido causado por ninguém.
	"conjura_a": {"corpo": 3, "cabeca": 2, "inclina": 2.0, "braco_f": 5, "braco_t": 4,
				"perna_a": 2, "perna_b": -2, "arma": -30.0, "arma_y": 6, "lado": 0.0},
	## Conjurar: corpo aberto para tras, bracos e arma no alto.
	"magia":   {"corpo": -3, "cabeca": -3, "inclina": -3.0, "braco_f": -14, "braco_t": -12,
				"perna_a": -1, "perna_b": 1, "arma": 26.0, "arma_y": -14, "lado": 0.0},
	## Passo no ar: as duas pernas recolhidas ao mesmo tempo. É o quadro que
	## falta para a caminhada ter salto em vez de deslizamento.
	"salto":   {"corpo": -3, "cabeca": -1, "inclina": 1.0, "braco_f": -6, "braco_t": 6,
				"perna_a": -7, "perna_b": -6, "arma": 6.0, "arma_y": -2, "lado": 0.0},
	## Vitória: arma no alto e peito aberto. Existia como nome chamado por
	## `comemorar()` e não existia como pose — caía no "parado" e a
	## comemoração simplesmente não acontecia.
	"vitoria": {"corpo": -4, "cabeca": -2, "inclina": -4.0, "braco_f": -16, "braco_t": -14,
				"perna_a": -2, "perna_b": 2, "arma": 96.0, "arma_y": -16, "lado": 0.0},
	## O SEGUNDO quadro da vitória: o braço desce um pouco e o corpo assenta.
	##
	## A comemoração era **uma imagem segurada três segundos** — medido, não
	## suposto. Três segundos é muito tempo para um boneco parado, e é o último
	## que o jogador vê de uma batalha ganha: era o quadro mais importante do
	## jogo e o mais imóvel.
	##
	## O par não é um gesto novo, é o mesmo gesto respirando. Inventar uma festa
	## com pulo pediria desenho que a folha não tem, e o cliente pediu polir.
	"vitoria_b": {"corpo": -2, "cabeca": -1, "inclina": -2.0, "braco_f": -11, "braco_t": -9,
				"perna_a": -1, "perna_b": 1, "arma": 88.0, "arma_y": -12, "lado": 0.0},
	## --- Quadros intermediários ---
	##
	## Estes não são poses novas: são os MEIOS-CAMINHOS entre as que já
	## existiam. Foram o conserto do “golpe quadrado”.
	##
	## O problema não era o tempo nem a curva do tween — era contagem de
	## quadros. A arma saltava de +110° direto para −72° em UM quadro: cento
	## e oitenta e dois graus sem nada no meio. O olho não lê isso como uma
	## arma girando, lê como duas imagens diferentes trocadas na cara dele, e
	## é exatamente essa troca que dá a sensação de coisa dura e picotada.
	## Suavizar o tween não resolveria, porque o tween move o CORPO inteiro;
	## o desenho é discreto e só melhora ganhando quadro.
	##
	## Animação desenhada chama isto de breakdown, e a regra que vale aqui é
	## a de sempre: o intermediário NÃO é a média dos dois extremos. Ele
	## puxa um pouco para fora do arco, senão a passagem sai reta e o golpe
	## perde a curva que faz parecer que tem peso na ponta.

	## Meio do impulso do golpe: a arma passou do alto e está na descida,
	## corpo ainda recuado. Sem ele, a lâmina teleporta.
	"ataque_a": {"corpo": 0, "cabeca": 1, "inclina": -1.0, "braco_f": 1, "braco_t": -1,
				"perna_a": 1, "perna_b": -1, "arma": 34.0, "arma_y": -8, "lado": -1.0},
	## Pico da preparação: um quadro a mais, e mais extremo que o anterior.
	## É o instante em que o corpo está mais torcido — o que enche o golpe.
	"preparo2": {"corpo": 0, "cabeca": 1, "inclina": -5.0, "braco_f": 9, "braco_t": -5,
				"perna_a": 2, "perna_b": -2, "arma": 138.0, "arma_y": -13, "lado": -1.0},
	## Assentamento: o corpo já voltando do arremate, arma quase em guarda.
	"golpe_volta": {"corpo": 1, "cabeca": 0, "inclina": 4.0, "braco_f": -3, "braco_t": 4,
				"perna_a": -3, "perna_b": 3, "arma": -34.0, "arma_y": 3, "lado": 1.0},
	## Meio da conjuração: já subindo, ainda fechado. É o quadro que faz a
	## magia parecer que foi PUXADA para cima em vez de aparecer no alto.
	"conjura_b": {"corpo": 1, "cabeca": 0, "inclina": 0.0, "braco_f": -4, "braco_t": -3,
				"perna_a": 1, "perna_b": -1, "arma": -2.0, "arma_y": -2, "lado": 0.0},
	## Depois de soltar a magia: braços descendo, corpo ainda aberto.
	"magia_b": {"corpo": -1, "cabeca": -1, "inclina": -1.0, "braco_f": -8, "braco_t": -6,
				"perna_a": -1, "perna_b": 1, "arma": 54.0, "arma_y": -7, "lado": 0.0},

	## --- Caminhada de quatro quadros ---
	##
	## Eram dois (`andar_a` e `andar_b`), trocados por relógio a cada 0,17 s.
	## Como atravessar um tile leva mais ou menos esse tempo, a perna mudava
	## de posição cerca de UMA vez por casa andada — e um passo com um quadro
	## é uma peça de tabuleiro deslizando, não alguém caminhando.
	##
	## Agora são quatro por casa, e sorteados pela FASE DO PASSO em vez de
	## pelo relógio: contato → passagem → contato oposto → passagem. Amarrar
	## ao deslocamento é o ponto — com relógio, andar por terreno caro (que
	## demora mais) deixava a perna fora de sincronia com o chão.
	"andar_a2": {"corpo": -3, "cabeca": 0, "inclina": 3.0, "braco_f": -6, "braco_t": 6,
				"perna_a": -6, "perna_b": 1, "arma": 14.0, "arma_y": -2, "lado": -1.0},
	"andar_b2": {"corpo": -1, "cabeca": 1, "inclina": -3.0, "braco_f": 6, "braco_t": -6,
				"perna_a": 1, "perna_b": -6, "arma": -14.0, "arma_y": 1, "lado": 1.0},
	## Segundo quadro no ar, com a perna de trás recolhendo. Alterna com o
	## "salto" para os dois passos de um mesmo trajeto não saírem idênticos.
	"salto2":  {"corpo": -3, "cabeca": -1, "inclina": -1.0, "braco_f": 6, "braco_t": -6,
				"perna_a": -6, "perna_b": -7, "arma": -6.0, "arma_y": -2, "lado": 0.0},

	## Recuperação de quem apanhou: ainda torto, já se endireitando. Sem ele
	## o alvo volta de “levando pancada” para “parado” num quadro só.
	"dano_b":  {"corpo": 1, "cabeca": 1, "inclina": -3.0, "braco_f": 3, "braco_t": 3,
				"perna_a": 1, "perna_b": -1, "arma": 18.0, "arma_y": 2, "lado": -1.0},
	## Apanhar: tronco jogado para tras, bracos soltos, cabeca caida.
	"dano":    {"corpo": 2, "cabeca": 3, "inclina": -8.0, "braco_f": 6, "braco_t": 7,
				"perna_a": 2, "perna_b": -2, "arma": 40.0, "arma_y": 4, "lado": -2.0},

	## --- Poses de eventos que o jogo ja tinha e nao desenhava ---
	##
	## As de cima cobrem andar, bater, conjurar e apanhar. Estas cobrem coisas
	## que o combate JA RESOLVE ha tempos e que so chegavam ao jogador como
	## texto ou como nada:
	##
	##   errar o golpe   saia a etiqueta "Errou" e o alvo nao se mexia
	##   segurar posicao o traco Muralha vale 40% de defesa e era invisivel
	##   usar um item    o usuario ficava parado enquanto o efeito saia dele
	##   morrer          o corpo afundava na pose de DANO, e nao de derrota
	##   correr          rota de dez casas com o mesmo passo de uma
	##   subir degrau    o relevo ja custava mais tempo e nao mudava o corpo
	##
	## Nenhuma delas e enfeite: cada uma tem um evento com nome no codigo
	## atras. Poses sem evento e o que enche `POSES` de linha morta.

	## Esquiva: o corpo SAI da linha do golpe, jogando o peso para tras.
	##
	## O recuo em MUNDO fica no `UnitSprite3D`, que sabe de onde veio o
	## ataque; aqui e so o desenho. Inclinacao forte para tras, pernas
	## abertas para a esquiva ter base, arma fora do caminho.
	"esquiva": {"corpo": -1, "cabeca": 2, "inclina": -13.0, "braco_f": 8, "braco_t": 6,
				"perna_a": 5, "perna_b": -5, "arma": 30.0, "arma_y": 3, "lado": -3.0},
	## Voltando ao eixo. Sem este quadro a esquiva vira um estalo.
	"esquiva_b": {"corpo": 0, "cabeca": 1, "inclina": -5.0, "braco_f": 4, "braco_t": 3,
				"perna_a": 2, "perna_b": -2, "arma": 14.0, "arma_y": 1, "lado": -1.0},

	## Guarda firme: agachado, arma ERGUIDA NA FRENTE do corpo.
	##
	## A arma na vertical a frente e o que separa esta pose da de preparo, que
	## tambem e agachada: ali a arma esta atras da cabeca, para sair; aqui esta
	## entre o corpo e quem vem, para ficar. E a diferenca entre quem vai bater
	## e quem vai aguentar, e ela tem de se ler de longe.
	"defesa":  {"corpo": 2, "cabeca": 1, "inclina": 0.0, "braco_f": 9, "braco_t": 2,
				"perna_a": 3, "perna_b": -3, "arma": 78.0, "arma_y": -4, "lado": 0.0},
	"defesa2": {"corpo": 3, "cabeca": 1, "inclina": -1.0, "braco_f": 8, "braco_t": 2,
				"perna_a": 3, "perna_b": -3, "arma": 74.0, "arma_y": -3, "lado": 0.0},

	## Usar item, em dois tempos: RECOLHE ao peito e SOLTA para cima.
	##
	## E de proposito a mesma gramatica da conjuracao, com metade da amplitude:
	## usar uma poção e da familia de conjurar — o efeito nasce de um gesto —,
	## mas quem trabalha e o objeto, e um gesto tao amplo quanto o de um
	## feitico faria a bolsa parecer magia.
	"usar_a":  {"corpo": 2, "cabeca": 1, "inclina": 1.0, "braco_f": 7, "braco_t": 6,
				"perna_a": 2, "perna_b": -2, "arma": -20.0, "arma_y": 5, "lado": 0.0},
	"usar_b":  {"corpo": -2, "cabeca": -2, "inclina": -2.0, "braco_f": -12, "braco_t": -9,
				"perna_a": -1, "perna_b": 1, "arma": 40.0, "arma_y": -12, "lado": 0.0},

	## Corrida: a caminhada com o peso jogado a frente.
	##
	## O que diz "corrida" e a INCLINACAO, e nao a velocidade da troca de
	## quadro. Um ciclo de andar rodado rapido le como caminhada acelerada, que
	## e outra coisa — quem corre cai para a frente e as pernas correm atras
	## para nao deixar. Por isso `inclina` aqui e o triplo do de `andar`.
	"correr_a": {"corpo": -3, "cabeca": 1, "inclina": 7.0, "braco_f": -8, "braco_t": 8,
				"perna_a": -8, "perna_b": 7, "arma": 18.0, "arma_y": -2, "lado": -2.0},
	"correr_b": {"corpo": -1, "cabeca": 2, "inclina": 5.0, "braco_f": 8, "braco_t": -8,
				"perna_a": 7, "perna_b": -8, "arma": -18.0, "arma_y": 0, "lado": 2.0},
	## Suspensão: os dois pes fora do chao ao mesmo tempo. E o quadro que
	## separa correr de andar depressa — caminhada sempre tem um pe no chao.
	"correr_ar": {"corpo": -6, "cabeca": 0, "inclina": 8.0, "braco_f": -10, "braco_t": 10,
				"perna_a": -9, "perna_b": -7, "arma": 10.0, "arma_y": -4, "lado": 0.0},

	## Subir degrau: bracos ACIMA da cabeca, joelho recolhido alto.
	##
	## O terreno ja cobrava mais tempo e mais arco para vencer um nivel, e o
	## corpo atravessava isso na mesma pose de passo — o personagem subia dois
	## metros de pedra caminhando no ar.
	"escalar": {"corpo": -5, "cabeca": -2, "inclina": 4.0, "braco_f": -13, "braco_t": -10,
				"perna_a": -8, "perna_b": -3, "arma": 60.0, "arma_y": -10, "lado": 0.0},

	## Derrota: o corpo cedeu. Joelhos dobrados, tronco caido, arma no chao.
	##
	## Nao e o `dano` mais forte, e a diferenca importa: `dano` joga o tronco
	## para TRAS, porque alguem acabou de empurra-lo; aqui ele desce, porque
	## ninguem esta mais segurando. Cair para tras le como pancada, e a pancada
	## ja aconteceu no quadro anterior.
	"derrota": {"corpo": 6, "cabeca": 5, "inclina": -14.0, "braco_f": 10, "braco_t": 11,
				"perna_a": 6, "perna_b": -6, "arma": 96.0, "arma_y": 8, "lado": -4.0},
}

## Criaturas. UMA SILHUETA POR FAMÍLIA, e a cor só depois disso.
##
## Antes eram três formas (`espectro`, `bruto`, `bicho`) para oito famílias:
## dez inimigos chegavam ao campo com o MESMO contorno e outra pintura. Assim
## que a câmera afasta, a pintura some antes do contorno — dois bichos da mesma
## forma em cores diferentes viram o mesmo bicho. Agora cada família tem
## desenho próprio, e dentro dela o POSTO (Comum, Elite, Ancestral) acrescenta
## PEÇA à silhueta em vez de só clarear o tom.
##
## `esqueleto` é chave separada de `forma` de propósito: o `CharacterModel3D`
## monta osso a partir de três arquétipos e não precisa saber de oito.
##
## As chaves são montadas em `UnitFactory.do_inimigo` como
## `"inimigo_" + family.to_lower().replace(" ", "_")`, e as famílias reais dos
## `.tres` são exatamente estas oito. Conferido uma a uma contra
## `data/enemies/*.tres` — errar aqui não dá erro, dá paleta errada calada.
const PALETAS_INIMIGO := {
	"inimigo_ecos": {
		"corpo": Color(0.40, 0.45, 0.74), "borda": Color(0.70, 0.78, 0.98),
		"olho": Color(0.96, 0.98, 1.00), "forma": "eco", "esqueleto": "espectro"},
	"inimigo_espiritos_elementais": {
		"corpo": Color(0.36, 0.60, 0.70), "borda": Color(0.72, 0.92, 0.98),
		"olho": Color(0.90, 1.00, 1.00), "forma": "elemental", "esqueleto": "espectro"},
	"inimigo_geleiformes": {
		"corpo": Color(0.44, 0.68, 0.78), "borda": Color(0.82, 0.96, 1.00),
		"olho": Color(1.00, 1.00, 1.00), "forma": "geleia", "esqueleto": "espectro"},
	"inimigo_chefes": {
		"corpo": Color(0.46, 0.40, 0.32), "borda": Color(0.70, 0.62, 0.46),
		"olho": Color(0.99, 0.82, 0.32), "forma": "colosso", "esqueleto": "bruto"},
	"inimigo_guardioes_de_pedra": {
		"corpo": Color(0.50, 0.49, 0.45), "borda": Color(0.72, 0.70, 0.63),
		"olho": Color(0.70, 0.95, 0.85), "forma": "monolito", "esqueleto": "bruto"},
	"inimigo_trapaceiros_das_sombras": {
		"corpo": Color(0.56, 0.42, 0.24), "borda": Color(0.84, 0.68, 0.36),
		"olho": Color(0.99, 0.76, 0.28), "forma": "trapaceiro", "esqueleto": "bicho"},
	"inimigo_wyrms": {
		"corpo": Color(0.54, 0.25, 0.22), "borda": Color(0.90, 0.50, 0.28),
		"olho": Color(1.00, 0.86, 0.36), "forma": "wyrm", "esqueleto": "bicho"},
	"inimigo_feras_da_mare": {
		"corpo": Color(0.28, 0.52, 0.50), "borda": Color(0.60, 0.88, 0.80),
		"olho": Color(0.86, 1.00, 0.92), "forma": "mare", "esqueleto": "bicho"},

	## --- As dezesseis famílias novas ------------------------------------------
	##
	## ## O que aqui está honesto e o que aqui é empréstimo
	##
	## A COR é própria de cada uma: vinte e quatro paletas, nenhuma repetida.
	## A FORMA é emprestada — existem oito desenhadas e vinte e quatro famílias,
	## então três famílias dividem cada contorno.
	##
	## Isso é exatamente o defeito que este dicionário foi criado para corrigir
	## ("dez inimigos chegavam ao campo com o MESMO contorno e outra pintura"),
	## e não adianta escrever o contrário aqui: quando a câmera afasta, a
	## pintura some antes do contorno. **A silhueta própria de cada família nova
	## é trabalho que ainda não foi feito**, e está pedida em
	## `Processo-Estilo-Visual/Pedido-de-Arte.md` junto com as folhas.
	##
	## O que dá para fazer sem desenhar nada é escolher BEM o empréstimo, e a
	## regra usada foi: quem divide contorno não divide região nem faixa de
	## nível. O jogador não vê os três lado a lado, e o que ele vê lado a lado
	## nunca tem o mesmo contorno. É um remendo, mas é um remendo com regra.
	##
	## Cair no `_:` do `match` seria pior que o empréstimo: o padrão é
	## `_forma_eco`, então as dezesseis nasceriam TODAS com cara de Eco, calado.

	## Vespário e Rei Vespa emprestam do Espírito Elemental — é a única forma
	## que voa sem asa, com o anel de lascas em volta que serve de enxame.
	"inimigo_vespario": {
		"corpo": Color(0.62, 0.52, 0.16), "borda": Color(0.94, 0.86, 0.38),
		"olho": Color(1.00, 0.96, 0.62), "forma": "elemental", "esqueleto": "espectro"},
	"inimigo_rei_vespa": {
		"corpo": Color(0.48, 0.34, 0.08), "borda": Color(1.00, 0.82, 0.24),
		"olho": Color(1.00, 0.42, 0.24), "forma": "elemental", "esqueleto": "espectro"},

	## Alcateia, Cardume e Boca emprestam da Fera da Maré: corpo baixo e largo,
	## que é o contorno de bicho que anda em quatro. Mata alta, raso da praia e
	## fundo da enseada — três regiões que não se encontram.
	"inimigo_alcateia_da_nevoa": {
		"corpo": Color(0.42, 0.44, 0.50), "borda": Color(0.78, 0.82, 0.90),
		"olho": Color(0.98, 0.86, 0.40), "forma": "alcateia", "esqueleto": "bicho"},
	"inimigo_cardume": {
		"corpo": Color(0.34, 0.58, 0.66), "borda": Color(0.74, 0.94, 1.00),
		"olho": Color(0.98, 1.00, 0.86), "forma": "mare", "esqueleto": "bicho"},
	"inimigo_boca_da_enseada": {
		"corpo": Color(0.16, 0.34, 0.42), "borda": Color(0.52, 0.82, 0.88),
		"olho": Color(1.00, 0.94, 0.52), "forma": "mare", "esqueleto": "bicho"},
	"inimigo_alcateia_de_grahl": {
		"corpo": Color(0.30, 0.32, 0.40), "borda": Color(0.88, 0.92, 1.00),
		"olho": Color(1.00, 0.62, 0.30), "forma": "alcateia", "esqueleto": "bicho"},

	## Asas da Falésia e Ysbra emprestam do Wyrm — a única forma com asa.
	"inimigo_asas_da_falesia": {
		"corpo": Color(0.38, 0.26, 0.32), "borda": Color(0.74, 0.54, 0.62),
		"olho": Color(1.00, 0.70, 0.40), "forma": "wyrm", "esqueleto": "bicho"},
	"inimigo_wyrm_branca": {
		"corpo": Color(0.78, 0.84, 0.90), "borda": Color(0.96, 0.99, 1.00),
		"olho": Color(0.42, 0.86, 1.00), "forma": "wyrm", "esqueleto": "bicho"},

	## Afogados e Coroa emprestam do Eco: o contorno que não fecha embaixo. Cai
	## bem — um afogado não tem pé firme no chão, ele arrasta.
	"inimigo_afogados": {
		"corpo": Color(0.26, 0.44, 0.46), "borda": Color(0.56, 0.80, 0.78),
		"olho": Color(0.86, 1.00, 0.94), "forma": "eco", "esqueleto": "espectro"},
	"inimigo_coroa_afogada": {
		"corpo": Color(0.18, 0.36, 0.44), "borda": Color(0.72, 0.92, 0.90),
		"olho": Color(1.00, 0.88, 0.36), "forma": "eco", "esqueleto": "espectro"},

	## Ossada, Salteadores e Contramestre emprestam do Trapaceiro. É o único
	## empréstimo que não é aproximação nenhuma: os três são humanoides de pé,
	## que é exatamente o que aquela forma desenha.
	"inimigo_ossada": {
		"corpo": Color(0.72, 0.70, 0.62), "borda": Color(0.92, 0.90, 0.84),
		"olho": Color(0.40, 0.90, 0.72), "forma": "ossada", "esqueleto": "bicho"},
	"inimigo_salteadores_da_enseada": {
		"corpo": Color(0.46, 0.36, 0.28), "borda": Color(0.80, 0.66, 0.44),
		"olho": Color(0.96, 0.92, 0.86), "forma": "trapaceiro", "esqueleto": "bicho"},
	"inimigo_contramestre": {
		"corpo": Color(0.34, 0.26, 0.34), "borda": Color(0.88, 0.72, 0.36),
		"olho": Color(1.00, 0.94, 0.88), "forma": "trapaceiro", "esqueleto": "bicho"},

	## Fungos e Mãe-Esporo emprestam do Geleiforme — massa sem membro, que é o
	## que um chapéu de fungo é visto de longe.
	"inimigo_fungos_da_mata": {
		"corpo": Color(0.48, 0.52, 0.36), "borda": Color(0.78, 0.84, 0.58),
		"olho": Color(0.96, 0.98, 0.72), "forma": "geleia", "esqueleto": "espectro"},
	"inimigo_mae_esporo": {
		"corpo": Color(0.40, 0.46, 0.26), "borda": Color(0.86, 0.92, 0.54),
		"olho": Color(1.00, 0.78, 0.86), "forma": "geleia", "esqueleto": "espectro"},

	## O Cantor empresta do Guardião de Pedra. Único a dividir aquele contorno
	## — o Guardião não aparece na luta dele, justamente por isso.
	"inimigo_cantor_de_pedra": {
		"corpo": Color(0.44, 0.42, 0.48), "borda": Color(0.76, 0.74, 0.86),
		"olho": Color(0.86, 0.72, 1.00), "forma": "monolito", "esqueleto": "bruto"},

	## --- As quatro linhagens do fim do jogo (02/10/2026) ---------------------
	##
	## O bestiário parava no nível 14 e a campanha vai até 24. Estas quatro são a
	## oposição dos trechos IV a VII, e as cores são o que separa os quatro
	## lugares antes de qualquer desenho existir: areia clara, bronze esverdeado,
	## ferrugem, brasa.
	##
	## O CONTORNO é empréstimo declarado, e a escolha foi pelo teto de três
	## famílias por forma que `BalancoTests` cobra — não por acaso. Com estas
	## quatro: ossada 2, colosso 2, monolito 3, alcateia 3. Nenhuma forma estoura,
	## e nenhuma delas divide contorno com a família que mais aparece ao lado
	## dela em campo (a Areia Cantante não pega "ossada", que é da Ossada da
	## mesma necrópole, justamente para os dois não virarem o mesmo bicho).
	"inimigo_areia_cantante": {
		"corpo": Color(0.80, 0.72, 0.52), "borda": Color(0.96, 0.92, 0.74),
		"olho": Color(0.46, 0.38, 0.22), "forma": "colosso", "esqueleto": "bruto"},
	"inimigo_vigia_de_bronze": {
		"corpo": Color(0.52, 0.44, 0.24), "borda": Color(0.86, 0.74, 0.36),
		"olho": Color(0.98, 0.96, 0.78), "forma": "ossada", "esqueleto": "bicho"},
	"inimigo_ferro_doente": {
		"corpo": Color(0.46, 0.30, 0.22), "borda": Color(0.82, 0.52, 0.32),
		"olho": Color(0.72, 0.94, 0.86), "forma": "monolito", "esqueleto": "bruto"},
	"inimigo_forja_viva": {
		"corpo": Color(0.30, 0.22, 0.22), "borda": Color(1.00, 0.56, 0.24),
		"olho": Color(1.00, 0.86, 0.42), "forma": "alcateia", "esqueleto": "bicho"},
}

## Postos do bestiário. Sai do NOME porque é só lá que ele existe: o `.tres`
## traz `enemy_name = "Wyrm Elite"` e mais nada que separe um posto do outro.
const POSTO_COMUM := 0
const POSTO_ELITE := 1
const POSTO_ANCESTRAL := 2

## Os quatro Espíritos Elementais não têm posto — têm elemento, e é o elemento
## que muda o desenho deles. Cada um recebe uma silhueta secundária própria
## sobre o mesmo núcleo, para os quatro não virarem a mesma pedra flutuante.
const TINTA_ELEMENTO := {
	"igneo": Color(0.88, 0.36, 0.16),
	"glacial": Color(0.58, 0.82, 0.96),
	"eolico": Color(0.62, 0.88, 0.70),
	"telurico": Color(0.62, 0.47, 0.26),
}


## As palavras que marcam POSTO no nome, fora "Elite" e "Ancestral".
##
## As oito famílias antigas nomeavam o posto pelo posto: Comum, Elite,
## Ancestral. As dezesseis novas nomeiam pelo que o bicho É — Rainha, Alfa,
## Coroada, Timoneiro —, que é melhor nome e pior chave.
##
## Sem esta tabela, `posto_de` devolvia COMUM para todos eles, e o efeito era
## silencioso e completo: a Ossada **Coroada** não recebia coroa, a Vespa
## **Rainha** não recebia nada que a separasse da Batedora, e o Alfa era um
## filhote do tamanho do pai. Toda peça de silhueta que os desenhos põem em
## posto alto ficou morta para dezesseis famílias de uma vez, sem erro nenhum.
const PALAVRAS_DE_POSTO := {
	POSTO_ANCESTRAL: ["ancestral", "antiga", "coroad", "rainha", "rei-", "rei ", "ysbra"],
	POSTO_ELITE: ["elite", "alfa", "timoneiro", "contramestre", "cantor",
		"coroa", "rompe", "mae-esporo", "boca da enseada", "grahl", "vhorn"],
}


## Posto de um inimigo pelo nome. Comum quando não diz nada — é o caso da
## maioria e também o de qualquer nome inventado por ferramenta.
##
## Ancestral é conferido ANTES de Elite: "A Mãe-Esporo Antiga" casa com
## "mae-esporo" (Elite) e com "antiga" (Ancestral), e o que ela é vem da
## palavra mais forte.
static func posto_de(nome: String) -> int:
	for pedaco: String in PALAVRAS_DE_POSTO[POSTO_ANCESTRAL]:
		if nome.findn(pedaco) >= 0:
			return POSTO_ANCESTRAL
	for pedaco: String in PALAVRAS_DE_POSTO[POSTO_ELITE]:
		if nome.findn(pedaco) >= 0:
			return POSTO_ELITE
	return POSTO_COMUM


## Elemento de um Espírito Elemental pelo nome, ou "" se não for um deles.
static func elemento_de(nome: String) -> String:
	for e: String in ["igneo", "glacial", "eolico", "telurico"]:
		if nome.findn(e) >= 0:
			return e
	return ""


## --- Entrada ---

static func sprite(u: TacticalUnit, pose := "parado", vista := FRENTE) -> Texture2D:
	## A arma e o adereço entram na chave, e não só o nome.
	##
	## Hoje os dois saem de `Identidades` a partir do nome, então incluí-los
	## não muda nenhum resultado — muda o que acontece no dia em que alguém
	## fizer a arma variar sem o nome variar (equipamento, forma alternativa,
	## inimigo nomeado). Nesse dia, sem isto aqui, o cache devolveria o sprite
	## antigo CALADO, que é o mesmo acidente que já serviu retrato errado
	## neste projeto. O retrato já guardava o adereço na chave dele; o sprite
	## de campo não guardava nada, e era o mais exposto dos dois.
	var chave := "s_%s_%s_%s_%s_%s_%s" % [
		u.unit_name, u.palette_key, u.arma, u.adereco, pose, vista]
	if _cache.has(chave):
		return _cache[chave]

	## A arte DESENHADA ganha, quando existe para esta pose e esta vista.
	##
	## Ela não passa pelo pós-processamento abaixo, e isso é importante: o
	## contorno, o realçe e a sombra de contato existem para dar acabamento ao
	## que o código desenha chapado. Aplicados por cima de arte que já tem
	## contorno e volume, só engrossam a borda e lavam a cor.
	var desenhada := ArteImportada.textura(u, pose, vista)
	if desenhada != null:
		_cache[chave] = desenhada
		return desenhada

	## Gente sem arte desenhada é ERRO, e não caso normal. Decisão do cliente em
	## 13/09/2026: herói e morador só aparecem desenhados, e os bonecos gerados
	## de gente foram eliminados. Não há recuo — a placa fica vazia e o aviso diz
	## quem ficou sem folha. A suíte cobra os dezesseis e os vinte moradores.
	if u.is_ally:
		push_error("SpriteFactory: '%s' não tem arte desenhada para %s/%s" % [
			u.unit_name, pose, vista])
		return null

	## Bicho: PNG solto na pasta de arte vale para a pose parada, e senão o
	## gerador desenha a criatura.
	if pose == "parado":
		var externo := _procurar_png(PASTA_ARTE, u.unit_name, u.palette_key)
		if externo != null:
			_cache[chave] = externo
			return externo

	var t := gerar(u, pose, vista)
	_cache[chave] = t
	return t


## O sprite DESENHADO PELO CÓDIGO, sem consultar a arte importada.
##
## Estava embutido no fim de `sprite()`, e por isso não havia como olhar para
## ele: `sprite()` devolve a folha desenhada sempre que existe uma, e as folhas
## cobrem quase tudo. Desenhei duas silhuetas novas (`alcateia` e `ossada`) e
## elas não apareceram em nenhuma folha de contato — porque toda folha de
## contato passa por `sprite()`. Escrevi dois desenhos que ninguém, nem eu,
## tinha visto uma vez.
##
## Desde 13/09/2026 ele só desenha CRIATURA. O boneco gerado de gente — corpo,
## adereços, as doze armas e o busto — foi eliminado por decisão do cliente:
## herói e morador só aparecem com arte desenhada. Para gente, `null`, calado:
## quem avisa é `sprite()`, que é o caminho do jogo.
##
## `ferramenta` é o único chamador esperado além de `sprite()`.
static func gerar(u: TacticalUnit, pose := "parado", vista := FRENTE) -> Texture2D:
	if u.is_ally:
		return null
	var img := Image.create(L, A, false, Image.FORMAT_RGBA8)
	img.fill(Pixel.TRANSPARENTE)
	_criatura(img, u, POSES.get(pose, POSES["parado"]), vista)

	Pixel.contornar(img)
	## Realce e sombra de contato mais fortes do que antes. A referência tem
	## uma faixa de luz nítida no alto do corpo e a metade de baixo bem mais
	## escura; com valores mornos o sprite chegava lavado e chapado, sem o
	## degradê vertical que faz o boneco parecer redondo.
	Pixel.realce(img, 0.38)
	Pixel.assentar(img, 7, 0.34)
	## Mipmaps, e este é um caso em que pixel art PRECISA deles.
	##
	## O mundo é renderizado num SubViewport rebaixado (o pixel grosso do
	## estilo), e num plano geral o personagem ocupa uns trinta pixels desse
	## alvo. Sem mipmap, amostrar um desenho de oitenta linhas em trinta pela
	## regra do vizinho mais próximo joga fora dois terços das linhas: o
	## boneco desmancha num borrão diagonal, e de longe parecia até que ele
	## estava DEITADO no chão. Com mipmap, a redução é média e o sprite
	## continua sendo o mesmo personagem, só menor.
	img.generate_mipmaps()
	return ImageTexture.create_from_image(img)


static func retrato(u: TacticalUnit) -> Texture2D:
	## O nome entra na chave, e por isso o cache já separa pessoa de pessoa.
	## O adereço entra junto porque um dia ele pode passar a variar sem o
	## nome mudar, e aí o cache serviria o retrato errado calado.
	var chave := "r_%s_%s_%s" % [u.unit_name, u.palette_key, u.adereco]
	if _cache.has(chave):
		return _cache[chave]
	## Os retratos aprovados de Umbraluna têm prioridade no status; usam a
	## identidade dos sprites do projeto em resolução maior.
	var retrato_hd := _procurar_png(PASTA_RETRATO_UMBRALUNA_HD,
		_slug_retrato(u.unit_name), "")
	if retrato_hd != null:
		_cache[chave] = retrato_hd
		return retrato_hd
	## A cara vem da mesma arte que o corpo, quando ela existe. Corpo
	## desenhado com busto gerado ao lado é o mesmo personagem em dois
	## estilos, e o jogador nota na primeira olhada.
	var desenhado := ArteImportada.retrato(u, RL_ARTE)
	if desenhado != null:
		_cache[chave] = desenhado
		return desenhado
	## Gente sem arte desenhada: sem busto gerado de recuo (ver `sprite()`).
	if u.is_ally:
		push_error("SpriteFactory: '%s' não tem arte desenhada para o retrato" % u.unit_name)
		return null
	var externo := _procurar_png(PASTA_RETRATO, u.unit_name, u.palette_key)
	if externo != null:
		_cache[chave] = externo
		return externo

	var img := Image.create(RL, RA, false, Image.FORMAT_RGBA8)
	img.fill(Pixel.TRANSPARENTE)
	_busto_criatura(img, u)
	Pixel.contornar(img)
	Pixel.realce(img, 0.4)
	var t := ImageTexture.create_from_image(img)
	_cache[chave] = t
	return t


static func _slug_retrato(nome: String) -> String:
	var slug := nome.strip_edges().to_lower()
	for par: Array in [["á", "a"], ["ã", "a"], ["â", "a"], ["à", "a"],
		["é", "e"], ["ê", "e"], ["í", "i"], ["ó", "o"], ["ô", "o"],
		["õ", "o"], ["ú", "u"], ["ç", "c"]]:
		slug = slug.replace(String(par[0]), String(par[1]))
	slug = slug.replace(" ", "_").replace("-", "_")
	return slug


static func _procurar_png(pasta: String, nome: String, build: String) -> Texture2D:
	for candidato: String in [nome, build]:
		var caminho := pasta + candidato + ".png"
		if ResourceLoader.exists(caminho):
			return load(caminho) as Texture2D
	return null


## As criaturas. Todas as medidas saem de `CX` e de `CHAO`, e nenhuma é número
## solto: quando a tela cresceu de 48x56 para 64x80, a versão anterior — que
## tinha o eixo escrito como 24 e os pés como 52 — ficou pendurada no canto de
## cima à esquerda. Amarrar tudo aos dois marcos impede que aconteça de novo.
##
## O despacho é por FAMÍLIA, uma função por silhueta. Um `match` gordo dentro
## de uma função só foi o que segurou o bestiário em três formas por tanto
## tempo: acrescentar a quarta exigia mexer no corpo das outras três.
static func _criatura(img: Image, u: TacticalUnit, pose: Dictionary, vista: String) -> void:
	## As criaturas não ganham perfil próprio: nenhuma delas tem frente e
	## costas tão diferentes quanto uma pessoa de manto. O que some de lado é
	## a cara, e é isso que a vista de costas já faz.
	var costas := vista != FRENTE
	## Chave conferida em vez de `get` com padrão: uma família nova sem paleta
	## cairia calada no visual dos Ecos, que é exatamente como dez inimigos
	## passaram muito tempo com a pintura errada.
	if not PALETAS_INIMIGO.has(u.palette_key):
		push_warning("SpriteFactory: paleta de inimigo ausente para '%s'" % u.palette_key)
	var p: Dictionary = PALETAS_INIMIGO.get(u.palette_key, PALETAS_INIMIGO["inimigo_ecos"])
	var v := u.visual_seed
	var cx := CX + float(pose.get("lado", 0.0))
	var dy := float(pose["corpo"])
	var inc: float = pose["inclina"]
	## O membro de golpe segue o mesmo ângulo de arma das poses do elenco. É o
	## que faz a criatura participar do golpe em três tempos sem que nenhuma
	## delas precise de quadro próprio — e sem tocar na tabela de tempo, que
	## foi medida do vídeo e não se mexe.
	var sw := clampf(float(pose.get("arma", 0.0)) / 110.0, -1.0, 1.0)
	var posto := posto_de(u.unit_name)

	match String(p["forma"]):
		"eco":
			_forma_eco(img, p, cx, dy, inc, posto, costas, v, sw)
		"elemental":
			_forma_elemental(img, p, cx, dy, inc, elemento_de(u.unit_name), costas, v, sw)
		"geleia":
			_forma_geleia(img, p, cx, dy, inc, posto, costas, v, sw)
		"colosso":
			_forma_colosso(img, p, cx, dy, inc, posto, costas, v, sw)
		"monolito":
			_forma_monolito(img, p, cx, dy, inc, posto, costas, v, sw)
		"trapaceiro":
			_forma_trapaceiro(img, p, cx, dy, inc, posto, costas, v, sw)
		"alcateia":
			_forma_alcateia(img, p, cx, dy, inc, posto, costas, v, sw)
		"ossada":
			_forma_ossada(img, p, cx, dy, inc, posto, costas, v, sw)
		"wyrm":
			_forma_wyrm(img, p, cx, dy, inc, posto, costas, v, sw)
		"mare":
			_forma_mare(img, p, cx, dy, inc, posto, costas, v, sw)
		_:
			_forma_eco(img, p, cx, dy, inc, posto, costas, v, sw)


## Alcateia — QUADRÚPEDE DE PERFIL. Corpo comprido na horizontal, quatro pernas
## retas, cabeça baixa à frente, cauda erguida atrás.
##
## Nasceu porque a Alcateia e o Grahl estavam emprestando o contorno da Fera da
## Maré, e um teste passou a cobrar o teto de três famílias por forma. Podia ter
## afrouxado o teto; o teto era a parte certa.
##
## O que separa este contorno do da Fera é a HORIZONTAL: a Fera é um bloco largo
## e baixo com uma pinça erguida, e esta aqui é uma linha deitada sobre quatro
## hastes. A trinta pixels, com a cor já ilegível, é a proporção que fica — e as
## duas proporções são opostas.
static func _forma_alcateia(img: Image, p: Dictionary, cx: float, dy: float, inc: float,
		posto: int, costas: bool, v: int, sw: float) -> void:
	var corpo: Color = p["corpo"]
	var borda: Color = p["borda"]
	var olho: Color = p["olho"]
	var base := float(CHAO) + dy
	var alto := float(posto) * 2.0
	## O dorso fica a 26 do chão e o corpo tem 34 de comprimento: mais comprido
	## que alto, que é a única coisa que este desenho precisa dizer.
	var dorso := base - 26.0 - alto

	## Cauda: sobe atrás e cai na ponta. Acompanha o golpe abrindo para cima —
	## é o que dá movimento sem quadro próprio.
	for i in range(9):
		var t := float(i) / 8.0
		Pixel.esfera(img, cx - 17.0 - t * 12.0,
			dorso - 2.0 - sin(t * PI * 0.55) * (9.0 + sw * 4.0),
			3.6 - t * 2.2, 3.2 - t * 2.0, corpo.darkened(0.30 + t * 0.10))

	## As quatro pernas. O par de trás fica mais atrás e mais escuro; o da
	## frente acompanha a passada. Retas de propósito — perna dobrada some no
	## contorno e o bicho vira um tronco flutuando.
	for par in range(2):
		var px_ := cx + (12.0 if par == 0 else -12.0)
		var tras := par == 1
		for lado: float in [-1.0, 1.0]:
			var ox := px_ + 2.0 * lado + (sw * 4.0 if not tras else 0.0)
			var tinta := corpo.darkened(0.22 if lado > 0.0 else 0.40)
			if tras:
				tinta = tinta.darkened(0.10)
			Pixel.linha(img, Vector2(ox, dorso + 3.0), Vector2(ox + 1.0 * lado, base - 5.0),
				4.5, tinta)
			Pixel.ret(img, int(ox + 1.0 * lado) - 4, int(base) - 5, 8, 4,
				tinta.darkened(0.20))

	## Tronco deitado: uma esfera comprida do quadril ao peito, com o peito mais
	## alto que a garupa. É a linha que dá o perfil de lobo.
	for i in range(9):
		var t2 := float(i) / 8.0
		Pixel.esfera(img, cx - 14.0 + t2 * 30.0, dorso + 1.0 - t2 * 2.5,
			5.0 + sin(t2 * PI) * 3.5, 7.5 + sin(t2 * PI) * 2.0,
			corpo.darkened(0.20 - t2 * 0.14))

	## Pelo do CANGOTE — do ombro à nuca, e nada além disso.
	##
	## A primeira versão espalhava os espetos por dezesseis pixels, que é quase
	## o comprimento inteiro do tronco: na folha do gerador o bicho saiu com a
	## espinha eriçada de ponta a ponta e lia como porco-espinho, não como lobo.
	## O pelo levantado de um canídeo é uma faixa curta sobre as escápulas; é a
	## curva do lombo LIMPA depois dela que diz que o bicho é rápido.
	##
	## Ancestral levanta mais alto, não mais longo: altura muda o contorno,
	## comprimento muda o animal.
	var espetos := 4 + posto
	for i in range(espetos):
		var t3 := float(i) / float(espetos - 1)
		Pixel.cunha(img, Vector2(cx + 6.0 + t3 * 7.0, dorso - 4.0),
			Vector2(cx + 4.0 + t3 * 7.0, dorso - 10.0 - float(posto) * 3.5
				- float((v + i) % 3)), 3.0, corpo.lightened(0.06))

	## Cabeça baixa, na altura do dorso ou abaixo dele: cabeça alta lê como
	## cavalo, cabeça baixa lê como caçada.
	var hx := cx + 19.0 + inc
	var hy := dorso + 2.0
	Pixel.esfera(img, hx, hy, 7.0, 6.0, corpo.lightened(0.08))
	## Focinho comprido, o traço que mais separa lobo de urso.
	Pixel.cunha(img, Vector2(hx + 3.0, hy + 1.0), Vector2(hx + 13.0, hy + 3.0), 6.0,
		corpo.lightened(0.14))
	## Orelhas de pé.
	for lado: float in [-1.0, 1.0]:
		Pixel.cunha(img, Vector2(hx - 2.0 + 2.0 * lado, hy - 4.0),
			Vector2(hx - 4.0 + 3.0 * lado, hy - 13.0), 3.4, borda.darkened(0.18))
	if not costas:
		Pixel.esfera(img, hx + 2.0, hy - 1.0, 2.6, 2.2, olho)
		Pixel.px(img, int(hx + 2.0), int(hy) - 1, Pixel.CONTORNO)
		## Dentes: três riscos claros na linha do focinho. Some de costas, que é
		## o único jeito honesto de virar um bicho que só tem um lado.
		for k in range(3):
			Pixel.px(img, int(hx) + 6 + k * 3, int(hy) + 4, Color(0.96, 0.96, 0.92))


## Ossada — ESQUELETO DE PÉ. Vão entre as costelas, quadril estreito, crânio.
##
## O traço da família é o BURACO: este é o único contorno do bestiário que tem
## fundo aparecendo no meio do peito. Costela é linha separada por vão, e é isso
## que o olho pega antes da cor — um esqueleto pintado de verde continua lendo
## como esqueleto, e um vulto pintado de osso não.
static func _forma_ossada(img: Image, p: Dictionary, cx: float, dy: float, inc: float,
		posto: int, costas: bool, v: int, sw: float) -> void:
	var corpo: Color = p["corpo"]
	var borda: Color = p["borda"]
	var olho: Color = p["olho"]
	var base := float(CHAO) + dy
	var alto := float(posto) * 3.0

	## Pernas: fêmur e canela como dois ossos finos, com o joelho marcado. Sem
	## carne nenhuma — a largura é 3, contra 5 das outras famílias de pé.
	for lado: float in [-1.0, 1.0]:
		var bx := cx + 5.0 * lado + inc * 0.4
		var joelho := base - 20.0
		Pixel.linha(img, Vector2(bx, base - 34.0 - alto), Vector2(bx + 1.0 * lado, joelho),
			3.2, corpo.darkened(0.18))
		Pixel.esfera(img, bx + 1.0 * lado, joelho, 2.6, 2.4, corpo.lightened(0.10))
		Pixel.linha(img, Vector2(bx + 1.0 * lado, joelho), Vector2(bx + 2.0 * lado, base - 5.0),
			3.0, corpo.darkened(0.10))
		Pixel.ret(img, int(bx + 2.0 * lado) - 4, int(base) - 5, 8, 4, corpo.darkened(0.34))

	## Quadril: uma chapa estreita. É o que impede as pernas de nascerem do ar.
	Pixel.chapa(img, cx + inc * 0.5, base - 36.0 - alto, 7.5, 4.5, corpo.darkened(0.24), 0.0)

	## Coluna e costelas. As costelas são pares de riscos que descem para fora,
	## e o vão entre elas é o desenho — por isso nada é pintado atrás delas.
	Pixel.linha(img, Vector2(cx + inc * 0.5, base - 36.0 - alto),
		Vector2(cx + inc, base - 54.0 - alto), 3.0, corpo.darkened(0.30))
	## Quatro costelas, com TRÊS pixels de vão entre elas.
	##
	## Eram cinco a sete costelas em treze linhas — um pixel e meio de vão, que
	## o contorno e o realce fecham depois e o peito voltava a ser sólido. O vão
	## é o desenho inteiro desta família: costela colada em costela é só um
	## tronco listrado, e aí a Ossada vira o Trapaceiro pintado de osso.
	##
	## Menos costelas e mais espaço, portanto — e o posto engrossa a caixa em
	## vez de acrescentar barra, para o vão nunca fechar de novo.
	const COSTELAS := 4
	const VAO := 4.0
	for i in range(COSTELAS):
		var t := float(i) / float(COSTELAS - 1)
		var y := base - 40.0 - alto - float(i) * VAO
		var largura := (8.5 + float(posto) * 0.8) - absf(t - 0.3) * 3.5
		for lado: float in [-1.0, 1.0]:
			Pixel.linha(img, Vector2(cx + inc * 0.6, y),
				Vector2(cx + largura * lado + inc * 0.6, y + 1.5), 2.0,
				corpo.lightened(0.12 if lado > 0.0 else -0.04))

	## Ombros e braços. O da frente segura a lâmina e acompanha o golpe; o de
	## trás fica caído, porque um esqueleto não tem músculo para segurar os dois.
	Pixel.chapa(img, cx + inc, base - 55.0 - alto, 9.0, 3.0, corpo.darkened(0.16), 0.0)
	for lado: float in [-1.0, 1.0]:
		var frente := lado > 0.0
		var ax := cx + 8.0 * lado + inc
		var cot := Vector2(ax + (5.0 + sw * 6.0) * lado, base - 44.0 - alto)
		Pixel.linha(img, Vector2(ax, base - 54.0 - alto), cot, 2.8,
			corpo.darkened(0.06 if frente else 0.30))
		var mao := Vector2(cot.x + 3.0 * lado, cot.y + (10.0 if not frente else 4.0))
		Pixel.linha(img, cot, mao, 2.6, corpo.darkened(0.02 if frente else 0.26))
		if frente:
			## Lâmina cega e curta. É a arma que o `talho` descreve, e ela
			## acompanha o ângulo do golpe como a dos personagens.
			Pixel.cunha(img, Vector2(mao.x, mao.y),
				Vector2(mao.x + 6.0 + sw * 8.0, mao.y - 14.0 - sw * 4.0), 4.0,
				borda.lightened(0.12))

	## Crânio: caixa alta, maxilar curto, e duas órbitas VAZIAS. A órbita é
	## desenhada escura primeiro e o brilho vem depois, menor — é o que faz o
	## buraco parecer buraco em vez de olho pintado.
	var hy := base - 62.0 - alto
	Pixel.esfera(img, cx + inc, hy, 6.5, 6.0, corpo.lightened(0.12))
	Pixel.chapa(img, cx + inc, hy + 5.5, 4.5, 2.6, corpo.darkened(0.10), 0.0)
	if not costas:
		for lado: float in [-1.0, 1.0]:
			Pixel.esfera(img, cx + 2.6 * lado + inc, hy - 0.5, 2.2, 2.4,
				corpo.darkened(0.62))
			Pixel.esfera(img, cx + 2.6 * lado + inc, hy - 0.5, 1.2, 1.2, olho)
		for k in range(3):
			Pixel.px(img, int(cx + inc) - 2 + k * 2, int(hy) + 6,
				corpo.darkened(0.50))
	## Ancestral ganha uma coroa lascada. Muda o alto do contorno, que é onde o
	## olho vai primeiro, e é o que separa a Ossada Coroada das outras duas.
	if posto >= POSTO_ELITE:
		## A ponta da coroa é PRESA dentro da célula.
		##
		## Sem o teto ela saía em y = -6 no posto Ancestral: a célula tem 80
		## linhas e começa em 0, então os seis pixels de cima da coroa eram
		## cortados fora e o bicho ficava com três tocos. Contas de silhueta
		## medem para cima a partir do chão (76) e não sabem sozinhas onde o
		## desenho acaba.
		var topo := maxf(2.0, hy - 12.0 - float(posto))
		for k in range(3):
			Pixel.cunha(img, Vector2(cx + float(k - 1) * 4.0 + inc, hy - 5.0),
				Vector2(cx + float(k - 1) * 5.0 + inc, topo),
				2.6, borda.darkened(0.10))


## Ecos — VULTO ENCAPUZADO. Sem pé, corpo abrindo em sino, barra rasgada.
##
## É a silhueta original do projeto e ela continua sendo a certa para esta
## família: o contorno nunca fecha embaixo, que é o que se quer de uma coisa
## que flutua. O que mudou é que agora ela é SÓ dos Ecos.
static func _forma_eco(img: Image, p: Dictionary, cx: float, dy: float, inc: float,
		posto: int, costas: bool, v: int, sw: float) -> void:
	var corpo: Color = p["corpo"]
	var borda: Color = p["borda"]
	var olho: Color = p["olho"]
	## Posto alto paira mais alto. Sobe a criatura inteira, e o vão que abre
	## entre a barra e o chão é a primeira coisa que se lê de longe.
	var base := float(CHAO) + dy - float(posto) * 3.0
	var tiras := 9 + posto * 2

	for i in range(tiras):
		var t := float(i) / float(tiras - 1)
		## Tiras do meio compridas, tiras da beirada curtas: a barra do manto
		## vira arco em vez de linha reta.
		var arco := 1.0 - absf(t - 0.5) * 1.55
		var h := int(6.0 + arco * 15.0) + int((v / (i + 2)) % 5)
		var larg := 3 + (i % 2)
		var fx := int(cx - float(tiras) * 1.5 + inc) + i * 3
		Pixel.tubo(img, fx, int(base) - 6 - h, larg, h,
			corpo.darkened(0.30 + float((i * 3) % 4) * 0.06))

	Pixel.tronco(img, cx + inc, int(base) - 46, int(base) - 12, 8.5, 14.0, corpo, inc * 0.05)

	## Braços de fumo. Acompanham o golpe abrindo para fora.
	for lado: float in [-1.0, 1.0]:
		Pixel.esfera(img, cx + (12.0 + sw * 3.0) * lado + inc, base - 34.0, 5.0, 6.5,
			corpo.darkened(0.14))
		Pixel.esfera(img, cx + (15.0 + sw * 5.0) * lado + inc, base - 26.0, 3.0, 4.2,
			corpo.darkened(0.26))

	Pixel.esfera(img, cx + inc, base - 48.0, 11.0, 11.5, borda.darkened(0.04))
	Pixel.esfera(img, cx + inc, base - 52.0, 9.5, 7.0, borda.lightened(0.14))
	Pixel.chapa(img, cx + inc, base - 58.0, 4.0, 4.5, borda.darkened(0.10), 0.3)

	## Elite: dois cornos de fumo abrindo do capuz. Muda o contorno do alto,
	## que é onde o olho vai primeiro.
	if posto >= POSTO_ELITE:
		for lado: float in [-1.0, 1.0]:
			Pixel.cunha(img, Vector2(cx + 8.0 * lado + inc, base - 54.0),
				Vector2(cx + 16.0 * lado + inc, base - 68.0), 5.5, borda.darkened(0.16))
	## Ancestral: coroa de contas em arco por cima dos cornos.
	if posto >= POSTO_ANCESTRAL:
		for i in range(5):
			var a := PI * (0.16 + float(i) * 0.17)
			Pixel.esfera(img, cx + inc - cos(a) * 17.0, base - 62.0 - sin(a) * 8.0,
				2.4, 2.4, olho)

	if not costas:
		Pixel.esfera(img, cx + inc, base - 45.0, 7.0, 6.0, corpo.darkened(0.55))
		for lado: float in [-1.0, 1.0]:
			Pixel.esfera(img, cx + 3.4 * lado + inc, base - 45.0, 2.0, 2.6, olho)
			Pixel.px(img, int(cx + 3.4 * lado + inc), int(base - 46.0), Color(1, 1, 1))
	else:
		Pixel.ret(img, int(cx + inc), int(base) - 56, 1, 12, borda.darkened(0.24))

	## Núcleos acesos: o Eco é um som preso, e a luz é onde ele está preso.
	## Um por posto — contar as luzes diz o posto sem ler o nome.
	var nucleos := 1 + posto
	for i in range(nucleos):
		var ox := (float(i) - float(nucleos - 1) * 0.5) * 7.5
		Pixel.esfera(img, cx + inc + ox, base - 30.0, 4.2 - float(i) * 0.5, 5.0,
			borda.lightened(0.22))
		Pixel.esfera(img, cx + inc + ox, base - 30.0, 2.0, 2.6, Color(0.97, 0.99, 1.0))


## Espíritos Elementais — NÚCLEO DE LOSANGO COM ANEL DE LASCAS.
##
## Não tem corpo, não tem cabeça, não tem barra: é a única família do
## bestiário cuja silhueta não toca o chão em ponto nenhum, e é assim que se
## reconhece de longe. Os quatro membros não têm posto — têm elemento, e cada
## elemento acrescenta uma segunda silhueta por cima do mesmo núcleo.
static func _forma_elemental(img: Image, p: Dictionary, cx: float, dy: float, inc: float,
		elem: String, costas: bool, v: int, sw: float) -> void:
	var borda: Color = p["borda"]
	var olho: Color = p["olho"]
	## Sem elemento reconhecido o espírito fica com a cor da família em vez de
	## cair calado na de outro. Só os quatro nomes conhecidos tingem.
	var corpo: Color = p["corpo"]
	if TINTA_ELEMENTO.has(elem):
		corpo = (p["corpo"] as Color).lerp(TINTA_ELEMENTO[elem], 0.72)
	var base := float(CHAO) + dy
	var cy := base - 36.0

	## Anel de lascas girando em volta. A semente escolhe a fase, então dois
	## espíritos lado a lado não têm as lascas no mesmo lugar.
	var fase := float(v % 12) * 0.26
	for i in range(6):
		var a := fase + float(i) * TAU / 6.0
		var rr := 15.0 + sw * 3.0
		Pixel.losango(img, cx + cos(a) * rr + inc, cy + sin(a) * rr * 0.72,
			3.2, 4.6, corpo.darkened(0.20))

	match elem:
		"igneo":
			## Três plumas subindo: a silhueta fica alta e pontuda.
			for k in range(3):
				var ox := (float(k) - 1.0) * 7.0
				Pixel.cunha(img, Vector2(cx + ox + inc, cy - 4.0),
					Vector2(cx + ox * 1.8 + inc, cy - 26.0 - float(k % 2) * 7.0),
					8.0 - absf(ox) * 0.3, corpo.lightened(0.10))
		"glacial":
			## Seis agulhas na horizontal: a silhueta fica larga e em estrela.
			for k in range(6):
				var a2 := float(k) * TAU / 6.0 + 0.2
				Pixel.cunha(img, Vector2(cx + inc, cy),
					Vector2(cx + cos(a2) * 24.0 + inc, cy + sin(a2) * 15.0),
					6.0, borda.darkened(0.06))
		"eolico":
			## Duas vírgulas de vento arrastando para um lado só. É a única
			## silhueta assimétrica dos quatro.
			for k in range(2):
				for i in range(10):
					var t := float(i) / 9.0
					var a3 := t * PI * 1.1 + float(k) * 0.7
					Pixel.esfera(img, cx + inc + cos(a3) * (10.0 + t * 14.0),
						cy + sin(a3) * (7.0 + t * 9.0) - float(k) * 6.0,
						3.2 - t * 2.2, 2.8 - t * 1.9, corpo.lightened(0.06))
		"telurico":
			## Três lajes empilhadas embaixo do núcleo: peso na base, que é o
			## contrário exato do ígneo.
			for k in range(3):
				var w := 26 - k * 7
				Pixel.bloco(img, int(cx + inc) - w / 2, int(cy) + 6 + k * 8, w, 9,
					corpo.darkened(0.10 + float(k) * 0.08), 3)
		_:
			pass

	## O núcleo por cima de tudo.
	Pixel.losango(img, cx + inc, cy, 9.0, 14.0, corpo.lightened(0.10))
	Pixel.losango(img, cx + inc, cy, 4.5, 8.0, borda.lightened(0.20))
	if not costas:
		Pixel.losango(img, cx + inc, cy, 2.0, 4.0, olho)


## Geleiformes — MASSA BAIXA E LARGA. Mais larga que alta, sem membro nenhum.
##
## É a silhueta oposta à do Eco de propósito: onde o Eco é vertical e rasgado,
## este é horizontal e fechado. Duas famílias que antes dividiam a mesma bola
## com franja agora não se confundem nem em miniatura.
static func _forma_geleia(img: Image, p: Dictionary, cx: float, dy: float, inc: float,
		posto: int, costas: bool, v: int, sw: float) -> void:
	var corpo: Color = p["corpo"]
	var borda: Color = p["borda"]
	var olho: Color = p["olho"]
	var base := float(CHAO) + dy

	## Poça de contato: a massa se espalha onde encosta.
	Pixel.esfera(img, cx + inc * 0.4, base - 4.0, 24.0, 5.0, corpo.darkened(0.34))
	## Domo principal. O golpe achata e alarga em vez de mover — é gelatina.
	Pixel.esfera(img, cx + inc * 0.5, base - 14.0, 22.0 + sw * 2.0, 13.0 - sw * 1.5, corpo)
	## Pingos escorrendo da beirada, de comprimento desigual.
	for i in range(5):
		var ox := (float(i) - 2.0) * 9.0
		var h := 4 + int((v / (i + 3)) % 5)
		Pixel.esfera(img, cx + ox + inc * 0.4, base - 6.0 + float(h) * 0.3,
			3.4, 2.0 + float(h) * 0.4, corpo.darkened(0.22))

	## Lóbulo por posto: um, dois ou três. A contagem de bolhas é a leitura
	## do posto, e ela sobrevive a qualquer distância porque muda o contorno.
	if posto >= POSTO_ELITE:
		Pixel.esfera(img, cx + 5.0 + inc, base - 30.0, 13.0, 10.0, corpo.lightened(0.05))
	if posto >= POSTO_ANCESTRAL:
		Pixel.esfera(img, cx - 4.0 + inc, base - 44.0, 9.0, 8.0, corpo.lightened(0.10))
		## E espinhos de gelo saindo do alto, que é o que dá ponta a uma
		## família que não tem nenhuma.
		for k in range(3):
			Pixel.cunha(img, Vector2(cx - 4.0 + float(k - 1) * 6.0 + inc, base - 48.0),
				Vector2(cx - 6.0 + float(k - 1) * 11.0 + inc, base - 64.0), 6.0,
				borda.darkened(0.06))

	## Cristais suspensos dentro da massa: é o que impede o domo de ler como
	## pedra lisa. Ficam sempre dentro do corpo principal.
	for i in range(3):
		var a := float((v + i * 7) % 10) * 0.6
		Pixel.losango(img, cx + cos(a) * 11.0 + inc * 0.5, base - 14.0 + sin(a) * 5.0,
			2.6, 4.2, borda.darkened(0.10))

	if not costas:
		var oy := -14.0 if posto < POSTO_ELITE else (-30.0 if posto == POSTO_ELITE else -44.0)
		var ox2 := 0.0 if posto < POSTO_ELITE else (5.0 if posto == POSTO_ELITE else -4.0)
		for lado: float in [-1.0, 1.0]:
			Pixel.esfera(img, cx + ox2 + 5.0 * lado + inc, base + oy - 1.0, 2.6, 3.0, olho)
			Pixel.px(img, int(cx + ox2 + 5.0 * lado + inc), int(base + oy), Pixel.CONTORNO)


## Chefes — O COLOSSO. Desenho próprio, e o único do bestiário que enche a
## tela do sprite de ponta a ponta.
##
## Antes ele era a forma "bruto" com outra paleta, e um chefe que tem o mesmo
## contorno de um Guardião comum não anuncia nada. O que faz presença aqui não
## é tamanho sozinho: é o triângulo invertido (ombro muito largo, base
## estreita), o contorno QUEBRADO por espinho e chifre, e a assimetria — um
## braço maior que o outro. Silhueta simétrica lê como objeto; assimétrica lê
## como algo que já lutou.
static func _forma_colosso(img: Image, p: Dictionary, cx: float, dy: float, inc: float,
		posto: int, costas: bool, v: int, sw: float) -> void:
	var corpo: Color = p["corpo"]
	var borda: Color = p["borda"]
	var olho: Color = p["olho"]
	var base := float(CHAO) + dy
	## Cresce por posto, mas pouco: o Colosso Comum já é grande, e o que
	## separa os três é PEÇA acrescentada, não zoom.
	var g := 1.0 + float(posto) * 0.06

	## Placas de dorso: duas lajes que saem POR TRÁS dos ombros, largas em
	## cima e presas embaixo. Substituem o manto da primeira tentativa, que
	## era largo na barra e cobria perna, braço e punho — o Colosso voltava a
	## ser o borrão que ele era antes de ter desenho próprio. A regra que
	## isso ensinou vale para a família inteira: peça de trás só pode alargar
	## a silhueta ONDE ela já é larga.
	for lado: float in [-1.0, 1.0]:
		Pixel.cunha(img, Vector2(cx + 5.0 * lado, base - 28.0),
			Vector2(cx + 27.0 * lado, base - 62.0), 22.0, corpo.darkened(0.44))

	## Pernas: dois blocos curtos e muito grossos, afastados um do outro para
	## abrir um vão no meio. Perna comprida leria como ágil.
	for lado: float in [-1.0, 1.0]:
		var lx := int(cx + 11.0 * lado)
		Pixel.bloco(img, lx - 7, int(base) - 25, 14, 25, corpo.darkened(0.30), 4)
		Pixel.bloco(img, lx - 9, int(base) - 7, 18, 7, corpo.darkened(0.48), 2)

	## Torso em trapézio INVERTIDO: largo no peito, estreito na cinta.
	Pixel.tronco(img, cx + inc, int(base) - 54, int(base) - 23, 17.0 * g, 9.0, corpo)

	## Braços pendurados FORA do torso, com vão de ar entre eles e o corpo. É
	## esse vão que faz o tronco continuar sendo um triângulo legível.
	Pixel.tubo(img, int(cx - 26.0) - 5, int(base) - 47, 10, 26, corpo.darkened(0.22))
	Pixel.esfera(img, cx - 26.0, base - 20.0, 7.0, 6.5, borda.darkened(0.22))
	## O direito é o de golpe: sobe com o ângulo de arma da pose.
	var by := base - 47.0 - sw * 7.0
	Pixel.tubo(img, int(cx + 26.0) - 6, int(by), 13, 27, corpo.darkened(0.12))
	Pixel.esfera(img, cx + 26.0, by + 29.0, 9.0, 8.0, borda.darkened(0.06))

	## Ombreiras: laje angular com DOIS espinhos, e não com uma serra inteira.
	## Nove pontas em cima do ombro viravam mato e sumiam contra a coroa.
	for lado: float in [-1.0, 1.0]:
		var ox := cx + 21.0 * lado * g
		Pixel.bloco(img, int(ox) - 9, int(base) - 60, 18, 15, borda.darkened(0.12), 5)
		for k in range(2):
			Pixel.cunha(img, Vector2(ox + float(k) * 4.0 * lado, base - 57.0),
				Vector2(ox + (9.0 + float(k) * 5.0) * lado, base - 66.0 - float(k) * 5.0),
				6.0, borda.lightened(0.06))
		if posto >= POSTO_ELITE:
			Pixel.bloco(img, int(ox) - 7, int(base) - 67, 14, 9, borda.darkened(0.02), 3)

	## Cabeça pequena, afundada entre os ombros — é o que faz o ombro parecer
	## ainda mais largo. Cabeça grande neste corpo devolveria ar de boneco.
	Pixel.esfera(img, cx + inc, base - 57.0, 8.0, 7.0, borda.darkened(0.06))
	## Presas viradas para baixo, saindo da maçã do rosto.
	for lado: float in [-1.0, 1.0]:
		Pixel.cunha(img, Vector2(cx + 6.0 * lado + inc, base - 54.0),
			Vector2(cx + 8.0 * lado + inc, base - 45.0), 4.0, Color(0.94, 0.92, 0.84))
	## Coroa: poucos chifres e altos. Três no Comum, quatro no Elite, cinco no
	## Ancestral — dá para CONTAR de longe, que é o ponto.
	var chifres := 3 + posto
	for k in range(chifres):
		var t := (float(k) / float(chifres - 1)) * 2.0 - 1.0
		Pixel.cunha(img, Vector2(cx + t * 7.0 + inc, base - 61.0),
			Vector2(cx + t * 14.0 + inc, base - 70.0 - (1.0 - absf(t)) * 4.0),
			5.5, borda.lightened(0.14))

	## Núcleo rachado no peito: o "acerte aqui", e a única fonte de luz de um
	## corpo inteiro de pedra apagada. Sem as fissuras radiais da primeira
	## tentativa — quatro linhas saindo do centro liam como rabisco em X.
	Pixel.losango(img, cx + inc, base - 41.0, 6.0, 9.5, olho)
	Pixel.losango(img, cx + inc, base - 41.0, 2.8, 5.0, Color(1.0, 0.98, 0.86))
	Pixel.ret(img, int(cx + inc), int(base) - 51, 1, 4, (olho as Color).darkened(0.35))
	Pixel.ret(img, int(cx + inc), int(base) - 31, 1, 4, (olho as Color).darkened(0.35))

	## Ancestral: anel de lascas orbitando a cabeça. Nenhum outro inimigo tem
	## peça solta no ar, então basta isso para dizer que é o último deles.
	if posto >= POSTO_ANCESTRAL:
		for k in range(6):
			var a2 := float(k) * TAU / 6.0 + float(v % 7) * 0.2
			Pixel.losango(img, cx + inc + cos(a2) * 27.0, base - 56.0 + sin(a2) * 12.0,
				3.0, 4.4, olho.darkened(0.10))

	if not costas:
		## Fendas de olho, e não olho redondo: fenda lê como máscara.
		for lado: float in [-1.0, 1.0]:
			Pixel.ret(img, int(cx + inc) + (-6 if lado < 0.0 else 2), int(base) - 59, 4, 3, olho)
		Pixel.ret(img, int(cx + inc) - 5, int(base) - 54, 10, 2, Pixel.CONTORNO)
	else:
		## De costas: uma quilha no meio das costas, e nada de rosto.
		Pixel.ret(img, int(cx + inc) - 1, int(base) - 52, 3, 22, corpo.darkened(0.30))


## Guardiões de Pedra — MONÓLITO. A única família RETILÍNEA do bestiário.
##
## Tudo aqui é bloco de quina viva, e os blocos NÃO se tocam: há vão de ar
## entre um e outro. Um contorno feito de retângulos separados não se confunde
## com nenhuma criatura de carne, mesmo em vinte pixels de altura.
static func _forma_monolito(img: Image, p: Dictionary, cx: float, dy: float, inc: float,
		posto: int, costas: bool, v: int, sw: float) -> void:
	var corpo: Color = p["corpo"]
	var borda: Color = p["borda"]
	var olho: Color = p["olho"]
	var base := float(CHAO) + dy
	## Não tem perna: a base é uma pirâmide truncada, e ela flutua um dedo
	## acima do chão.
	Pixel.tronco(img, cx + inc * 0.3, int(base) - 20, int(base) - 6, 5.0, 14.0,
		corpo.darkened(0.36))

	## Coluna de blocos com vão entre eles. Um a mais no Ancestral.
	var blocos := 3 + (1 if posto >= POSTO_ANCESTRAL else 0)
	var topo := int(base) - 18
	for k in range(blocos):
		var meia := 12 - k
		var y := topo - 10 - k * 11
		Pixel.bloco(img, int(cx + inc) - meia, y, meia * 2, 10, corpo, 3,
			float(k) * 0.04)
	var y_cabeca := topo - 10 - (blocos - 1) * 11 - 14

	## Cabeça: bloco largo e chato com uma fenda só. Sem queixo, sem nariz.
	Pixel.bloco(img, int(cx + inc) - 13, y_cabeca, 26, 14, borda.darkened(0.08), 5)
	if not costas:
		Pixel.ret(img, int(cx + inc) - 9, y_cabeca + 5, 18, 3, olho)
		Pixel.ret(img, int(cx + inc) - 9, y_cabeca + 8, 18, 1, olho.darkened(0.40))

	## Ombros: blocos DESTACADOS do corpo, flutuando ao lado. O golpe os
	## empurra para fora — a criatura não tem articulação, ela reposiciona
	## as próprias pedras.
	for lado: float in [-1.0, 1.0]:
		var ox := cx + (18.0 + sw * 5.0) * lado + inc
		Pixel.bloco(img, int(ox) - 6, int(base) - 52, 13, 17, borda.darkened(0.18), 4)
		## Elite: uma segunda pedra menor abaixo da ombreira, formando braço.
		if posto >= POSTO_ELITE:
			Pixel.bloco(img, int(ox) - 5, int(base) - 32, 10, 12, borda.darkened(0.26), 3)

	## Elite: cinta de quatro seixos girando na altura do quadril.
	if posto >= POSTO_ELITE:
		for k in range(4):
			var a := float(k) * TAU / 4.0 + float(v % 8) * 0.3
			Pixel.bloco(img, int(cx + inc + cos(a) * 16.0) - 3,
				int(base - 26.0 + sin(a) * 5.0) - 3, 7, 7, corpo.lightened(0.06), 2)
	## Ancestral: quatro satélites grandes nas quinas, bem afastados. É a
	## única silhueta do jogo que ocupa os cantos da moldura.
	if posto >= POSTO_ANCESTRAL:
		for qx: float in [-1.0, 1.0]:
			for qy: float in [-1.0, 1.0]:
				Pixel.bloco(img, int(cx + inc + 25.0 * qx) - 5,
					int(base - 44.0 + 20.0 * qy) - 5, 11, 11,
					corpo.darkened(0.08), 3)


## Trapaceiros das Sombras — BÍPEDE MAGRO E CURVADO. Membro fino, muito
## comprido, e orelha maior que a cabeça.
##
## É a silhueta mais LEVE do bestiário: quase toda ela é linha de dois ou três
## pixels. Ao lado do Guardião (bloco maciço) e do Colosso (triângulo pesado),
## ele se lê antes mesmo de aparecer inteiro na tela.
static func _forma_trapaceiro(img: Image, p: Dictionary, cx: float, dy: float, inc: float,
		posto: int, costas: bool, _v: int, sw: float) -> void:
	var corpo: Color = p["corpo"]
	var borda: Color = p["borda"]
	var olho: Color = p["olho"]
	var base := float(CHAO) + dy
	var alto := float(posto) * 4.0

	## Caudas: uma, duas, três. Sobem ATRÁS e para trás, nunca descendo até a
	## altura do joelho — na primeira versão a cauda fechava com as pernas e o
	## bicho virava um "A" com um vão hexagonal no meio, que não lê como nada.
	var caudas := 1 + posto
	for c in range(caudas):
		var abre := (float(c) - float(caudas - 1) * 0.5) * 0.30
		for i in range(12):
			var t := float(i) / 11.0
			Pixel.esfera(img, cx - 9.0 - t * 15.0,
				base - 40.0 - alto - sin(t * PI * 0.62 + abre) * 19.0,
				3.4 - t * 2.2, 3.0 - t * 1.9, corpo.darkened(0.26 + float(c) * 0.05))

	## Pernas digitígradas, com a base ESTREITA: coxa para trás, canela para a
	## frente, pé chato. Os dois pés quase se tocam, e é isso que faz a figura
	## ler como agachada em vez de escancarada.
	for lado: float in [-1.0, 1.0]:
		var bx := cx + 4.0 * lado
		Pixel.linha(img, Vector2(bx, base - 34.0 - alto), Vector2(bx + 4.0 * lado, base - 20.0),
			5.0, corpo.darkened(0.30))
		Pixel.linha(img, Vector2(bx + 4.0 * lado, base - 20.0), Vector2(bx + 1.0 * lado, base - 7.0),
			4.0, corpo.darkened(0.16))
		Pixel.ret(img, int(bx + 1.0 * lado) - 4, int(base) - 7, 9, 4, corpo.darkened(0.42))

	## Torso pequeno e jogado para a frente.
	Pixel.tronco(img, cx + 2.0 + inc * 0.6, int(base) - 49 - int(alto), int(base) - 32 - int(alto),
		6.5, 8.5, corpo, 0.12)

	## Braços longuíssimos e finos, terminando em garra de três dedos. O da
	## frente (mais claro) segue o golpe; o de trás fica recolhido.
	for lado: float in [-1.0, 1.0]:
		var frente := lado > 0.0
		var ax := cx + 2.0 + 5.0 * lado + inc * 0.6
		var mx := cx + (14.0 if frente else 6.0) + sw * (7.0 if frente else 3.0)
		var my := base - 36.0 - alto
		Pixel.linha(img, Vector2(ax, base - 46.0 - alto), Vector2(mx, my), 3.0,
			corpo.darkened(0.08 if frente else 0.32))
		var gx := mx + (5.0 if frente else 3.0)
		var gy := my + 13.0
		Pixel.linha(img, Vector2(mx, my), Vector2(gx, gy), 2.5,
			corpo.darkened(0.04 if frente else 0.28))
		if frente:
			for k in range(3):
				Pixel.cunha(img, Vector2(gx, gy), Vector2(gx + 5.0 + float(k), gy + 3.0 + float(k) * 2.5),
					2.4, borda.lightened(0.10))

	## Elite: capuz de retalho caindo dos ombros. Muda o alto do contorno sem
	## engordar a silhueta magra, que é o traço da família.
	if posto >= POSTO_ELITE:
		Pixel.chapa(img, cx + 2.0 + inc * 0.6, base - 48.0 - alto, 12.0, 6.5,
			corpo.darkened(0.36), -0.2)

	## Cabeça baixa e comprida, com focinho curto.
	Pixel.esfera(img, cx + 5.0 + inc, base - 53.0 - alto, 6.5, 5.0, corpo.lightened(0.06))
	Pixel.cunha(img, Vector2(cx + 8.0 + inc, base - 52.0 - alto),
		Vector2(cx + 16.0 + inc, base - 50.0 - alto), 6.0, corpo.lightened(0.12))
	## Orelhas: duas lâminas finas e MUITO separadas uma da outra. Antes eram
	## duas cunhas grossas nascendo quase do mesmo ponto, e as duas mais o
	## focinho fechavam num bico só — o bicho lia como pássaro.
	for lado: float in [-1.0, 1.0]:
		Pixel.cunha(img, Vector2(cx + 3.0 + 4.0 * lado + inc, base - 56.0 - alto),
			Vector2(cx + 1.0 + 13.0 * lado + inc, base - 71.0 - alto), 4.5,
			borda.darkened(0.14))
	## Ancestral: crista de três chifres curtos entre as orelhas.
	if posto >= POSTO_ANCESTRAL:
		for k in range(3):
			Pixel.cunha(img, Vector2(cx + 4.0 + float(k - 1) * 4.0 + inc, base - 57.0 - alto),
				Vector2(cx + 4.0 + float(k - 1) * 5.0 + inc, base - 67.0 - alto), 3.2,
				borda.lightened(0.08))

	if not costas:
		Pixel.ret(img, int(cx + 4.0 + inc), int(base) - 55 - int(alto), 3, 2, olho)
		Pixel.ret(img, int(cx + 9.0 + inc), int(base) - 54 - int(alto), 3, 2, olho)


## Wyrms — SERPENTE ERGUIDA EM S. Sem perna, cauda enrolada na base, pescoço
## longo e cabeça em cunha bem à frente do eixo do corpo.
##
## É a única silhueta do bestiário cujo eixo NÃO é vertical: ela serpenteia, e
## esse desvio é reconhecível mesmo quando o sprite tem vinte pixels.
static func _forma_wyrm(img: Image, p: Dictionary, cx: float, dy: float, inc: float,
		posto: int, costas: bool, _v: int, sw: float) -> void:
	var corpo: Color = p["corpo"]
	var borda: Color = p["borda"]
	var olho: Color = p["olho"]
	var base := float(CHAO) + dy

	## Cauda enrolada, formando a base larga em que o corpo se apoia.
	for i in range(11):
		var t := float(i) / 10.0
		var a := t * PI * 1.7
		Pixel.esfera(img, cx - 5.0 + cos(a) * (14.0 - t * 9.0),
			base - 9.0 - sin(a) * (6.0 - t * 3.5),
			5.2 - t * 2.4, 4.2 - t * 1.9, corpo.darkened(0.34 - t * 0.12))

	## Asas. Fechadas no Comum (duas cunhas curtas), uma aberta no Elite, as
	## duas abertas no Ancestral — a envergadura é a leitura do posto.
	var abertas := posto
	for lado: float in [-1.0, 1.0]:
		var aberta := (lado > 0.0 and abertas >= 1) or (lado < 0.0 and abertas >= 2)
		var ombro := Vector2(cx - 1.0, base - 40.0)
		if aberta:
			var ponta := Vector2(cx + 27.0 * lado, base - 58.0)
			Pixel.cunha(img, ombro, ponta, 15.0, corpo.darkened(0.30))
			for k in range(3):
				Pixel.linha(img, ombro,
					ombro.lerp(ponta, 1.0) + Vector2(-4.0 * lado, 6.0 + float(k) * 5.0),
					1.5, borda.darkened(0.34))
		else:
			Pixel.cunha(img, ombro, ombro + Vector2(9.0 * lado, -12.0), 9.0,
				corpo.darkened(0.30))

	## Corpo subindo em S. `sin` de mais de meia volta é o que faz a curva
	## voltar sobre si mesma em vez de virar um arco só.
	for i in range(15):
		var t := float(i) / 14.0
		var x := cx + sin(t * PI * 1.15) * 9.5 * (1.0 - t * 0.25) + inc * t
		var y := base - 15.0 - t * 33.0
		var r := 7.6 - t * 3.2
		Pixel.esfera(img, x, y, r, r * 0.95, corpo.lightened(t * 0.10))
	## Crista dorsal: a serra que corre por cima da curva.
	for i in range(7):
		var t2 := 0.25 + float(i) * 0.11
		var x2 := cx + sin(t2 * PI * 1.15) * 9.5 * (1.0 - t2 * 0.25) + inc * t2
		var y2 := base - 15.0 - t2 * 33.0
		Pixel.cunha(img, Vector2(x2 - 5.0, y2), Vector2(x2 - 11.0, y2 - 6.0), 5.0,
			borda.darkened(0.16))

	## Cabeça: cunha comprida, adiantada, e ela é quem avança no golpe.
	var hx := cx + sin(PI * 1.15) * 7.1 + inc + sw * -7.0
	var hy := base - 50.0
	Pixel.esfera(img, hx, hy, 8.0, 5.6, corpo.lightened(0.12))
	Pixel.cunha(img, Vector2(hx + 4.0, hy + 1.0), Vector2(hx + 18.0, hy + 3.0), 9.0,
		corpo.lightened(0.06))
	## Mandíbula solta embaixo do focinho: é ela que faz ler como boca.
	Pixel.cunha(img, Vector2(hx + 4.0, hy + 4.0), Vector2(hx + 15.0, hy + 7.0), 5.0,
		corpo.darkened(0.30))
	## Chifres para trás.
	for k in range(2):
		Pixel.cunha(img, Vector2(hx - 2.0, hy - 3.0 + float(k) * 4.0),
			Vector2(hx - 14.0 - float(k) * 3.0, hy - 11.0 + float(k) * 6.0), 5.0,
			borda.darkened(0.08))
	## Ancestral: uma segunda coroa de chifres, mais alta.
	if posto >= POSTO_ANCESTRAL:
		for k in range(3):
			Pixel.cunha(img, Vector2(hx - 3.0 + float(k) * 4.0, hy - 5.0),
				Vector2(hx - 7.0 + float(k) * 7.0, hy - 18.0), 4.0, borda.lightened(0.10))

	if not costas:
		Pixel.esfera(img, hx + 3.0, hy - 1.0, 2.4, 2.0, olho)
		Pixel.px(img, int(hx + 3.0), int(hy - 1.0), Pixel.CONTORNO)
		## Dentes de fora: três pontinhos claros no beiço.
		for k in range(3):
			Pixel.px(img, int(hx + 8.0 + float(k) * 3.0), int(hy + 4.0),
				Color(0.96, 0.96, 0.92))


## Feras da Maré — CRUSTÁCEO ASSIMÉTRICO. Corpo baixo e comprido, leque de
## barbatanas nas costas e UMA pinça desproporcional erguida.
##
## A assimetria é o ponto: é a única família em que os dois lados do sprite
## não se parecem, e o olho encontra isso instantaneamente numa fileira de
## inimigos parados.
static func _forma_mare(img: Image, p: Dictionary, cx: float, dy: float, inc: float,
		posto: int, costas: bool, _v: int, sw: float) -> void:
	var corpo: Color = p["corpo"]
	var borda: Color = p["borda"]
	var olho: Color = p["olho"]
	var base := float(CHAO) + dy

	## Cauda em leque, atrás e à esquerda.
	Pixel.cunha(img, Vector2(cx - 14.0, base - 16.0), Vector2(cx - 30.0, base - 26.0),
		13.0, corpo.darkened(0.30))
	Pixel.cunha(img, Vector2(cx - 14.0, base - 14.0), Vector2(cx - 28.0, base - 6.0),
		11.0, corpo.darkened(0.36))

	## Leque de barbatanas dorsais: cinco no Comum, sete a partir do Elite.
	var barbatanas := 5 if posto < POSTO_ELITE else 7
	for k in range(barbatanas):
		var t := float(k) / float(barbatanas - 1)
		Pixel.cunha(img, Vector2(cx - 14.0 + t * 22.0, base - 22.0),
			Vector2(cx - 20.0 + t * 26.0, base - 36.0 - sin(t * PI) * 9.0), 7.0,
			borda.darkened(0.14))
	## Ancestral: espinha dorsal alta, uma torre única acima do leque.
	if posto >= POSTO_ANCESTRAL:
		Pixel.cunha(img, Vector2(cx - 4.0, base - 26.0), Vector2(cx - 8.0, base - 58.0),
			13.0, borda.darkened(0.04))

	## Patas curtas dos dois lados, quatro ao todo.
	for k in range(4):
		var px_ := cx - 15.0 + float(k) * 9.0
		Pixel.linha(img, Vector2(px_, base - 14.0), Vector2(px_ - 3.0, base - 4.0), 3.0,
			corpo.darkened(0.36))

	## Carapaça: corpo baixo e comprido, mais largo que alto.
	Pixel.esfera(img, cx - 2.0 + inc * 0.4, base - 16.0, 19.0, 11.5, corpo)
	## Placas da carapaça, três faixas escuras.
	for k in range(3):
		Pixel.esfera(img, cx - 10.0 + float(k) * 8.0 + inc * 0.4, base - 20.0, 4.0, 3.0,
			corpo.darkened(0.16))

	## Pinça grande à direita. Sobe com o golpe — é o membro de ataque.
	var py := base - 34.0 - sw * 9.0
	Pixel.tubo(img, int(cx + 11.0), int(py) + 6, 7, int(base - 16.0 - py) + 2,
		corpo.darkened(0.14))
	Pixel.esfera(img, cx + 20.0, py, 8.0, 9.5, borda.darkened(0.08))
	Pixel.cunha(img, Vector2(cx + 21.0, py - 5.0), Vector2(cx + 28.0, py - 18.0), 8.0, borda)
	Pixel.cunha(img, Vector2(cx + 19.0, py - 4.0), Vector2(cx + 13.0, py - 15.0), 6.5,
		borda.darkened(0.18))

	## Pinça pequena à esquerda no Comum; do Elite em diante ela também cresce,
	## e aí a criatura fica com duas torres em vez de uma.
	if posto >= POSTO_ELITE:
		var qy := base - 30.0 - sw * 5.0
		Pixel.tubo(img, int(cx - 20.0), int(qy) + 5, 6, int(base - 16.0 - qy) + 2,
			corpo.darkened(0.22))
		Pixel.esfera(img, cx - 21.0, qy, 6.5, 7.5, borda.darkened(0.20))
		Pixel.cunha(img, Vector2(cx - 22.0, qy - 4.0), Vector2(cx - 28.0, qy - 14.0), 6.5,
			borda.darkened(0.12))
	else:
		Pixel.esfera(img, cx - 18.0, base - 20.0, 5.0, 4.0, corpo.darkened(0.20))
		Pixel.cunha(img, Vector2(cx - 20.0, base - 22.0), Vector2(cx - 26.0, base - 29.0),
			5.0, borda.darkened(0.20))

	## Olhos em haste, saindo da frente da carapaça.
	for lado: float in [-1.0, 1.0]:
		var ex := cx - 4.0 + 5.0 * lado + inc * 0.4
		Pixel.linha(img, Vector2(cx - 4.0 + 2.0 * lado, base - 24.0), Vector2(ex, base - 33.0),
			2.0, corpo.lightened(0.10))
		if not costas:
			Pixel.esfera(img, ex, base - 34.0, 2.8, 2.8, olho)
			Pixel.px(img, int(ex), int(base - 34.0), Pixel.CONTORNO)


## --- Retratos ---

## Retrato de criatura, por família.
##
## Era um só para o bestiário inteiro — uma bola com dois olhos e quatro dentes
## — e o HUD mostrava a MESMA cara para os vinte e cinco. O retrato é o único
## lugar em que o jogador vê o inimigo grande, então é justamente onde a
## família tem de ser mais óbvia, não menos. Cada um repete aqui a peça que
## define a silhueta em campo: a coroa do Colosso, a fenda do Monólito, as
## orelhas do Trapaceiro.
static func _busto_criatura(img: Image, u: TacticalUnit) -> void:
	if not PALETAS_INIMIGO.has(u.palette_key):
		push_warning("SpriteFactory: paleta de inimigo ausente para '%s'" % u.palette_key)
	var p: Dictionary = PALETAS_INIMIGO.get(u.palette_key, PALETAS_INIMIGO["inimigo_ecos"])
	var corpo: Color = p["corpo"]
	var borda: Color = p["borda"]
	var olho: Color = p["olho"]
	var posto := posto_de(u.unit_name)
	var cx := 24.0

	match String(p["forma"]):
		"eco":
			Pixel.tronco(img, cx, 30, 47, 12.0, 20.0, corpo.darkened(0.20))
			Pixel.esfera(img, cx, 24.0, 17.0, 17.0, borda.darkened(0.04))
			Pixel.esfera(img, cx, 18.0, 14.0, 10.0, borda.lightened(0.12))
			Pixel.esfera(img, cx, 27.0, 11.0, 10.0, corpo.darkened(0.55))
			for lado: float in [-1.0, 1.0]:
				Pixel.esfera(img, cx + 5.5 * lado, 26.0, 3.2, 4.0, olho)
			if posto >= POSTO_ELITE:
				for lado: float in [-1.0, 1.0]:
					Pixel.cunha(img, Vector2(cx + 12.0 * lado, 18.0),
						Vector2(cx + 22.0 * lado, 2.0), 7.0, borda.darkened(0.16))
		"elemental":
			var tinta := corpo
			var el := elemento_de(u.unit_name)
			if TINTA_ELEMENTO.has(el):
				tinta = corpo.lerp(TINTA_ELEMENTO[el], 0.72)
			for k in range(6):
				var a := float(k) * TAU / 6.0 + 0.3
				Pixel.losango(img, cx + cos(a) * 17.0, 26.0 + sin(a) * 15.0, 4.0, 6.0,
					tinta.darkened(0.22))
			Pixel.losango(img, cx, 26.0, 12.0, 21.0, tinta.lightened(0.10))
			Pixel.losango(img, cx, 26.0, 6.0, 12.0, borda.lightened(0.20))
			Pixel.losango(img, cx, 26.0, 2.6, 6.0, olho)
		"geleia":
			Pixel.esfera(img, cx, 38.0, 23.0, 12.0, corpo)
			Pixel.esfera(img, cx + 2.0, 22.0, 16.0, 12.0, corpo.lightened(0.04))
			for k in range(3):
				Pixel.losango(img, cx - 9.0 + float(k) * 9.0, 34.0, 3.0, 6.0,
					borda.darkened(0.10))
			for lado: float in [-1.0, 1.0]:
				Pixel.esfera(img, cx + 2.0 + 6.0 * lado, 20.0, 3.4, 4.0, olho)
				Pixel.px(img, int(cx + 2.0 + 6.0 * lado), 21, Pixel.CONTORNO)
			if posto >= POSTO_ANCESTRAL:
				for k in range(3):
					Pixel.cunha(img, Vector2(cx + float(k - 1) * 8.0, 14.0),
						Vector2(cx + float(k - 1) * 13.0, 0.0), 7.0, borda.darkened(0.06))
		"colosso":
			## Ombreira entrando pelas beiradas: o retrato não cabe o Colosso
			## inteiro, e é bom que não caiba — a moldura apertada é parte do
			## recado de que ele é grande demais.
			for lado: float in [-1.0, 1.0]:
				Pixel.bloco(img, int(cx + 20.0 * lado) - 10, 30, 20, 18,
					borda.darkened(0.14), 5)
			Pixel.tronco(img, cx, 30, 47, 13.0, 18.0, corpo)
			Pixel.losango(img, cx, 40.0, 5.0, 8.0, olho)
			Pixel.esfera(img, cx, 24.0, 13.0, 12.0, borda.darkened(0.06))
			var chifres := 3 + posto
			for k in range(chifres):
				var t := (float(k) / float(chifres - 1)) * 2.0 - 1.0
				Pixel.cunha(img, Vector2(cx + t * 11.0, 18.0),
					Vector2(cx + t * 21.0, 3.0 - (1.0 - absf(t)) * 3.0), 8.0,
					borda.lightened(0.14))
			for lado: float in [-1.0, 1.0]:
				Pixel.ret(img, int(cx + 3.0 * lado) + (-9 if lado < 0.0 else 3), 22, 6, 4, olho)
				Pixel.cunha(img, Vector2(cx + 9.0 * lado, 29.0),
					Vector2(cx + 11.0 * lado, 40.0), 5.0, Color(0.94, 0.92, 0.84))
		"monolito":
			for lado: float in [-1.0, 1.0]:
				Pixel.bloco(img, int(cx + 20.0 * lado) - 8, 26, 16, 20,
					borda.darkened(0.20), 4)
			Pixel.bloco(img, int(cx) - 13, 34, 26, 14, corpo, 4)
			Pixel.bloco(img, int(cx) - 16, 10, 32, 22, borda.darkened(0.08), 6)
			Pixel.ret(img, int(cx) - 11, 19, 22, 4, olho)
			Pixel.ret(img, int(cx) - 11, 23, 22, 1, olho.darkened(0.40))
			if posto >= POSTO_ANCESTRAL:
				for lado: float in [-1.0, 1.0]:
					Pixel.bloco(img, int(cx + 19.0 * lado) - 5, 4, 11, 11,
						corpo.darkened(0.08), 3)
		"trapaceiro":
			Pixel.tronco(img, cx, 34, 47, 10.0, 16.0, corpo.darkened(0.16))
			for lado: float in [-1.0, 1.0]:
				Pixel.cunha(img, Vector2(cx + 5.0 * lado, 26.0),
					Vector2(cx + 20.0 * lado, 1.0), 10.0, borda.darkened(0.14))
			Pixel.esfera(img, cx, 28.0, 12.0, 10.0, corpo.lightened(0.06))
			Pixel.cunha(img, Vector2(cx, 31.0), Vector2(cx + 1.0, 46.0), 14.0,
				corpo.lightened(0.12))
			for lado: float in [-1.0, 1.0]:
				Pixel.esfera(img, cx + 5.0 * lado, 26.0, 3.4, 2.6, olho)
				Pixel.px(img, int(cx + 5.0 * lado), 26, Pixel.CONTORNO)
			for k in range(3):
				Pixel.px(img, int(cx) - 3 + k * 3, 41, Color(0.96, 0.96, 0.92))
		"alcateia":
			## De perfil, como em campo. A cara de frente de um lobo é a de
			## qualquer bicho de focinho; o perfil é o que diz qual.
			Pixel.esfera(img, cx - 4.0, 34.0, 14.0, 12.0, corpo.lightened(0.06))
			Pixel.cunha(img, Vector2(cx + 2.0, 34.0), Vector2(cx + 24.0, 40.0), 12.0,
				corpo.lightened(0.14))
			for lado: float in [-1.0, 1.0]:
				Pixel.cunha(img, Vector2(cx - 8.0 + 3.0 * lado, 24.0),
					Vector2(cx - 12.0 + 5.0 * lado, 2.0), 7.0, borda.darkened(0.16))
			var espetos_r := 6
			for i in range(espetos_r):
				var t_r := float(i) / float(espetos_r - 1)
				Pixel.cunha(img, Vector2(cx - 18.0 + t_r * 6.0, 30.0 + t_r * 14.0),
					Vector2(cx - 26.0 + t_r * 5.0, 22.0 + t_r * 16.0), 5.0,
					corpo.darkened(0.24))
			Pixel.esfera(img, cx + 1.0, 30.0, 3.4, 2.8, olho)
			Pixel.px(img, int(cx + 1.0), 30, Pixel.CONTORNO)
			for k in range(4):
				Pixel.px(img, int(cx) + 8 + k * 3, 42, Color(0.96, 0.96, 0.92))
		"ossada":
			## Crânio de frente, e só o crânio. A órbita vazia é o retrato
			## inteiro desta família — corpo nenhum diria mais.
			Pixel.esfera(img, cx, 28.0, 17.0, 16.0, corpo.lightened(0.12))
			Pixel.chapa(img, cx, 43.0, 11.0, 6.0, corpo.darkened(0.10), 0.0)
			for lado: float in [-1.0, 1.0]:
				Pixel.esfera(img, cx + 7.0 * lado, 26.0, 5.4, 6.0, corpo.darkened(0.62))
				Pixel.esfera(img, cx + 7.0 * lado, 27.0, 2.6, 2.6, olho)
			Pixel.chapa(img, cx, 36.0, 2.6, 3.4, corpo.darkened(0.55), 0.0)
			for k in range(5):
				Pixel.px(img, int(cx) - 6 + k * 3, 44, corpo.darkened(0.50))
			if posto >= POSTO_ELITE:
				for k in range(3):
					Pixel.cunha(img, Vector2(cx + float(k - 1) * 9.0, 13.0),
						Vector2(cx + float(k - 1) * 11.0, 1.0), 5.0,
						borda.darkened(0.10))
		"wyrm":
			## De perfil, como em campo: o Wyrm é a única criatura cuja cara
			## de frente não diria nada.
			for i in range(7):
				var t := float(i) / 6.0
				Pixel.esfera(img, cx - 16.0 + t * 8.0, 46.0 - t * 12.0,
					9.0 - t * 2.0, 8.0 - t * 2.0, corpo.darkened(0.20 - t * 0.1))
			Pixel.esfera(img, cx, 24.0, 13.0, 9.0, corpo.lightened(0.10))
			Pixel.cunha(img, Vector2(cx + 6.0, 26.0), Vector2(cx + 24.0, 30.0), 14.0,
				corpo.lightened(0.04))
			Pixel.cunha(img, Vector2(cx + 6.0, 31.0), Vector2(cx + 20.0, 36.0), 8.0,
				corpo.darkened(0.30))
			for k in range(2):
				Pixel.cunha(img, Vector2(cx - 4.0, 20.0 + float(k) * 6.0),
					Vector2(cx - 20.0 - float(k) * 3.0, 6.0 + float(k) * 10.0), 8.0,
					borda.darkened(0.08))
			Pixel.esfera(img, cx + 5.0, 22.0, 3.4, 2.8, olho)
			Pixel.px(img, int(cx + 5.0), 22, Pixel.CONTORNO)
			for k in range(3):
				Pixel.px(img, int(cx) + 11 + k * 4, 32, Color(0.96, 0.96, 0.92))
		"mare":
			Pixel.esfera(img, cx - 2.0, 38.0, 22.0, 14.0, corpo)
			for k in range(5):
				var t2 := float(k) / 4.0
				Pixel.cunha(img, Vector2(cx - 16.0 + t2 * 26.0, 30.0),
					Vector2(cx - 22.0 + t2 * 32.0, 12.0 - sin(t2 * PI) * 8.0), 9.0,
					borda.darkened(0.16))
			## A pinça grande entra pela beirada direita, erguida.
			Pixel.tubo(img, int(cx) + 12, 24, 8, 16, corpo.darkened(0.14))
			Pixel.esfera(img, cx + 18.0, 22.0, 9.0, 10.0, borda.darkened(0.08))
			Pixel.cunha(img, Vector2(cx + 19.0, 16.0), Vector2(cx + 26.0, 1.0), 9.0, borda)
			Pixel.cunha(img, Vector2(cx + 16.0, 17.0), Vector2(cx + 10.0, 4.0), 7.0,
				borda.darkened(0.18))
			for lado: float in [-1.0, 1.0]:
				Pixel.linha(img, Vector2(cx - 6.0 + 2.0 * lado, 30.0),
					Vector2(cx - 8.0 + 6.0 * lado, 18.0), 3.0, corpo.lightened(0.10))
				Pixel.esfera(img, cx - 8.0 + 6.0 * lado, 17.0, 3.4, 3.4, olho)
				Pixel.px(img, int(cx - 8.0 + 6.0 * lado), 17, Pixel.CONTORNO)
		_:
			Pixel.esfera(img, cx, 28.0, 18.0, 18.0, corpo)
			Pixel.esfera(img, cx, 20.0, 14.0, 11.0, borda.darkened(0.06))
			for lado: float in [-1.0, 1.0]:
				Pixel.esfera(img, cx + 7.0 * lado, 24.0, 4.0, 4.6, olho)


## Material de billboard. `unshaded` é obrigatório: com iluminação, o sprite
## escurece quando a câmera passa pelo lado oposto do campo — problema que já
## custou caro numa versão anterior deste projeto.
static func material_sprite(tex: Texture2D) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_texture = tex
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
	m.alpha_scissor_threshold = 0.5
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	m.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	m.billboard_keep_scale = true
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	return m


static func limpar_cache() -> void:
	_cache.clear()


## Quantos desenhos o cache guarda agora. O elenco em campo passou de cinco
## para dezesseis com substituição no meio da batalha, e o cache é estático e
## não expira: saber o tamanho dele deixou de ser curiosidade.
static func tamanho_do_cache() -> int:
	return _cache.size()


## Memória aproximada do cache, em KiB.
##
## Duas coisas mudaram aqui, e a segunda é a que importa.
##
## **O tamanho é MEDIDO na textura**, e não deduzido de `L × A`. Deduzir passou
## a mentir por um fator de quatro no dia em que a arte desenhada virou 128×160
## enquanto o boneco gerado continuou 64×80.
##
## **E cada desenho é contado UMA vez.** Este cache é indexado por
## personagem × pose × vista, mas as entradas de arte desenhada não são imagens
## próprias: são referências à MESMA `Texture2D` que o `ArteImportada` guarda por
## célula. Dezesseis pessoas em vinte e duas poses e três vistas dão mais de mil
## chaves apontando para umas trezentas imagens.
##
## Contar chave por chave dava 106 MiB numa folha de conferência, e o número
## assustou por engano: a memória de verdade é um terço disso. Um vigia de
## consumo que superestima é tão inútil quanto um que subestima — o primeiro faz
## otimizar o que não precisa, e é o que quase aconteceu aqui.
static func memoria_do_cache_kib() -> float:
	var bytes := 0.0
	var vistos := {}
	for chave: String in _cache.keys():
		var t := _cache[chave] as Texture2D
		if t == null:
			continue
		var id := t.get_instance_id()
		if vistos.has(id):
			continue
		vistos[id] = true
		var pixels := float(t.get_width() * t.get_height() * 4)
		## Retrato não tem mipmap; sprite de campo tem, e mipmap custa um terço.
		bytes += pixels if chave.begins_with("r_") else pixels * 1.34
	return bytes / 1024.0
