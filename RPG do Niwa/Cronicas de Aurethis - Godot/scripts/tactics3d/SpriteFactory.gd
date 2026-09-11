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

## Inclinação de repouso de cada arma, somada ao ângulo da pose.
##
## É o detalhe que mais aproxima da referência, e era o que faltava: lá a
## lâmina desce na diagonal ATRAVESSANDO a frente do corpo, bem clara contra
## a roupa, e sai da silhueta. Aqui a arma ficava de pé encostada no tronco,
## dentro do contorno — de longe sumia, e o personagem virava um bloco de
## cor sem profissão nenhuma.
##
## Cajado, harpa e violão ficam de pé: bastão apontado para o chão não lê como
## conjurador, lê como bengala.
const INCLINACAO_ARMA := {
	"machado": 196.0, "adagas": 204.0, "escudo": 0.0, "punhos": 0.0,
	"cajado_brasa": 6.0, "cajado_luz": 6.0, "cajado_torto": 6.0,
	"harpa": 0.0, "violao": 0.0,
	## As equipáveis (ver `Armory`). O machado leve inclina como o pesado e
	## a adaga como o par de adagas, porque o que decide a inclinação é como
	## a arma é CARREGADA, e não quanto ela pesa.
	"machado_leve": 196.0, "adaga": 204.0,
	"cajado_aprendiz": 6.0, "cajado_runico": 6.0,
	## Arcos ficam de pé ao lado do corpo: arco que gira com o braço vira aro
	## solto no ar. O desenho deles ignora o ângulo, mas a entrada existe
	## para ficar escrito que é escolha, e não esquecimento.
	"arco": 0.0, "arco_simples": 0.0, "arco_reforcado": 0.0,
	"pistola": 90.0, "pistola_sucata": 90.0,
	"rifle": 90.0, "carabina_ferro": 90.0,
	## As quatro da folha dos heróis: todas de lâmina, todas atravessando a
	## frente do corpo como as outras espadas.
	"sabre": 0.0, "rapieira": 0.0, "florete": 0.0, "lamina_negra": 0.0,
}

## Paleta e adereços por build. `chapeu` e `manto` são o que dá silhueta;
## `arma` é o segundo sinal de leitura, a alguma distância.
const PALETAS := {
	"aco": {
		"pele": Color(0.86, 0.68, 0.53), "cabelo": Color(0.36, 0.20, 0.12),
		"roupa": Color(0.66, 0.22, 0.20), "acento": Color(0.90, 0.72, 0.30),
		"couro": Color(0.42, 0.27, 0.18), "metal": Color(0.74, 0.77, 0.82),
		"manto": Color(0.52, 0.16, 0.16),
		"chapeu": "elmo_crista", "arma": "machado", "capa": true,
	},
	"ferro": {
		"pele": Color(0.80, 0.62, 0.48), "cabelo": Color(0.24, 0.20, 0.18),
		"roupa": Color(0.33, 0.39, 0.50), "acento": Color(0.72, 0.75, 0.80),
		"couro": Color(0.32, 0.28, 0.26), "metal": Color(0.62, 0.66, 0.72),
		"manto": Color(0.24, 0.30, 0.42),
		"chapeu": "elmo_fechado", "arma": "escudo", "capa": false,
	},
	"sombra": {
		"pele": Color(0.78, 0.61, 0.50), "cabelo": Color(0.15, 0.13, 0.20),
		"roupa": Color(0.24, 0.21, 0.33), "acento": Color(0.56, 0.42, 0.78),
		"couro": Color(0.30, 0.24, 0.28), "metal": Color(0.80, 0.83, 0.90),
		"manto": Color(0.18, 0.15, 0.26),
		"chapeu": "capuz", "arma": "adagas", "capa": true,
	},
	"linho": {
		"pele": Color(0.84, 0.65, 0.49), "cabelo": Color(0.18, 0.15, 0.13),
		"roupa": Color(0.88, 0.85, 0.76), "acento": Color(0.82, 0.44, 0.22),
		"couro": Color(0.55, 0.36, 0.22), "metal": Color(0.80, 0.78, 0.72),
		"manto": Color(0.80, 0.40, 0.20),
		"chapeu": "faixa", "arma": "punhos", "capa": false,
	},
	"brasa": {
		"pele": Color(0.87, 0.70, 0.57), "cabelo": Color(0.64, 0.26, 0.15),
		"roupa": Color(0.55, 0.20, 0.20), "acento": Color(0.97, 0.62, 0.24),
		"couro": Color(0.38, 0.22, 0.18), "metal": Color(0.90, 0.74, 0.40),
		"manto": Color(0.42, 0.15, 0.16),
		"chapeu": "chapeu_aba", "arma": "cajado_brasa", "capa": true,
	},
	"luz": {
		"pele": Color(0.89, 0.73, 0.60), "cabelo": Color(0.82, 0.71, 0.44),
		"roupa": Color(0.92, 0.90, 0.84), "acento": Color(0.50, 0.78, 0.70),
		"couro": Color(0.66, 0.58, 0.40), "metal": Color(0.90, 0.82, 0.52),
		"manto": Color(0.72, 0.86, 0.82),
		"chapeu": "diadema", "arma": "cajado_luz", "capa": true,
	},
	"terra": {
		"pele": Color(0.76, 0.59, 0.44), "cabelo": Color(0.30, 0.23, 0.15),
		"roupa": Color(0.44, 0.42, 0.28), "acento": Color(0.68, 0.55, 0.28),
		"couro": Color(0.36, 0.28, 0.18), "metal": Color(0.60, 0.56, 0.44),
		"manto": Color(0.32, 0.34, 0.22),
		"chapeu": "galhada", "arma": "cajado_torto", "capa": true,
	},
	"seda": {
		"pele": Color(0.86, 0.69, 0.56), "cabelo": Color(0.48, 0.30, 0.17),
		"roupa": Color(0.28, 0.44, 0.62), "acento": Color(0.86, 0.82, 0.90),
		"couro": Color(0.44, 0.30, 0.20), "metal": Color(0.84, 0.80, 0.66),
		"manto": Color(0.22, 0.36, 0.54),
		"chapeu": "chapeu_pena", "arma": "harpa", "capa": true,
	},

## --- MORADORES DE VILA -----------------------------------------------------
##
## Dez paletas de gente comum, para os NPCs das cinco vilas. São PROVISÓRIAS:
## o boneco gerado sai em 64x80, metade da resolução da arte desenhada dos
## dezesseis, e o cliente já rejeitou essa mistura uma vez. Ver `PROVISORIO` em
## `scripts/npc/Moradores.gd` e o pedido de folha em
## `Processo-Estilo-Visual/Pedido-de-Arte.md`.
##
## A COR DO PEITO É O REQUISITO, e veio medido do cenário: a rua da vila ficou
## escura (calçamento em 0,235 na tela) e os prédios claros. Roupa de valor
## médio some no calçamento — o que faz a pessoa existir na tela é o contraste
## do torso contra o chão. Por isso `roupa` é sempre clara ou saturada nestas
## dez, mesmo quando o personagem seria mais sóbrio: avental, xale, lenço.
##
## `arma` é `SEM_ARMA` em nove das dez. A guarda é a exceção — e é ela que prova
## que o valor novo não quebrou o desenho de arma.
"npc_comerciante": {
	"pele": Color(0.84, 0.66, 0.50), "cabelo": Color(0.30, 0.22, 0.16),
	"roupa": Color(0.88, 0.84, 0.72), "acento": Color(0.72, 0.44, 0.22),
	"couro": Color(0.46, 0.32, 0.20), "metal": Color(0.66, 0.66, 0.62),
	"manto": Color(0.52, 0.36, 0.24),
	"chapeu": "chapeu_aba", "arma": SEM_ARMA, "capa": false,
},
"npc_ferreira": {
	"pele": Color(0.72, 0.52, 0.38), "cabelo": Color(0.18, 0.14, 0.12),
	"roupa": Color(0.80, 0.52, 0.24), "acento": Color(0.90, 0.78, 0.46),
	"couro": Color(0.36, 0.24, 0.16), "metal": Color(0.60, 0.62, 0.66),
	"manto": Color(0.34, 0.24, 0.18),
	"chapeu": "faixa", "arma": SEM_ARMA, "capa": false,
},
"npc_taberneiro": {
	"pele": Color(0.86, 0.68, 0.54), "cabelo": Color(0.42, 0.30, 0.18),
	"roupa": Color(0.90, 0.88, 0.80), "acento": Color(0.56, 0.28, 0.24),
	"couro": Color(0.44, 0.30, 0.20), "metal": Color(0.68, 0.68, 0.64),
	"manto": Color(0.48, 0.26, 0.22),
	"chapeu": "", "arma": SEM_ARMA, "capa": false,
},
"npc_guarda": {
	"pele": Color(0.78, 0.60, 0.46), "cabelo": Color(0.26, 0.20, 0.16),
	"roupa": Color(0.72, 0.74, 0.82), "acento": Color(0.86, 0.72, 0.34),
	"couro": Color(0.38, 0.28, 0.20), "metal": Color(0.74, 0.76, 0.80),
	"manto": Color(0.28, 0.34, 0.46),
	"chapeu": "elmo_de_barra", "arma": "lanca_curta", "capa": false,
},
"npc_crianca": {
	"pele": Color(0.88, 0.72, 0.58), "cabelo": Color(0.52, 0.36, 0.20),
	"roupa": Color(0.82, 0.80, 0.62), "acento": Color(0.60, 0.66, 0.48),
	"couro": Color(0.44, 0.32, 0.22), "metal": Color(0.60, 0.60, 0.58),
	"manto": Color(0.56, 0.48, 0.34),
	"chapeu": "", "arma": SEM_ARMA, "capa": false,
},
"npc_velha": {
	"pele": Color(0.82, 0.68, 0.58), "cabelo": Color(0.82, 0.82, 0.80),
	"roupa": Color(0.86, 0.62, 0.68), "acento": Color(0.92, 0.86, 0.74),
	"couro": Color(0.40, 0.30, 0.22), "metal": Color(0.62, 0.62, 0.60),
	"manto": Color(0.66, 0.44, 0.50),
	"chapeu": "veu_longo", "arma": SEM_ARMA, "capa": true,
},
"npc_carroceira": {
	"pele": Color(0.76, 0.56, 0.42), "cabelo": Color(0.34, 0.22, 0.14),
	"roupa": Color(0.90, 0.76, 0.38), "acento": Color(0.54, 0.40, 0.26),
	"couro": Color(0.34, 0.24, 0.16), "metal": Color(0.64, 0.64, 0.62),
	"manto": Color(0.44, 0.34, 0.22),
	"chapeu": "chapeu_aba", "arma": SEM_ARMA, "capa": false,
},
"npc_marinheiro": {
	"pele": Color(0.80, 0.62, 0.46), "cabelo": Color(0.24, 0.20, 0.18),
	"roupa": Color(0.78, 0.86, 0.90), "acento": Color(0.32, 0.46, 0.62),
	"couro": Color(0.40, 0.30, 0.22), "metal": Color(0.66, 0.68, 0.70),
	"manto": Color(0.26, 0.40, 0.54),
	"chapeu": "faixa", "arma": SEM_ARMA, "capa": false,
},
"npc_serva": {
	"pele": Color(0.86, 0.70, 0.56), "cabelo": Color(0.46, 0.30, 0.16),
	"roupa": Color(0.92, 0.88, 0.78), "acento": Color(0.70, 0.44, 0.52),
	"couro": Color(0.42, 0.30, 0.20), "metal": Color(0.66, 0.66, 0.62),
	"manto": Color(0.62, 0.40, 0.46),
	"chapeu": "", "arma": SEM_ARMA, "capa": false,
},
"npc_mineiro": {
	"pele": Color(0.74, 0.58, 0.44), "cabelo": Color(0.28, 0.22, 0.18),
	"roupa": Color(0.86, 0.80, 0.52), "acento": Color(0.90, 0.84, 0.40),
	"couro": Color(0.38, 0.28, 0.20), "metal": Color(0.62, 0.64, 0.66),
	"manto": Color(0.40, 0.34, 0.26),
	"chapeu": "elmo_de_barra", "arma": SEM_ARMA, "capa": false,
},
## --- MORADORES, SEGUNDA LEVA -----------------------------------------------
##
## Mesma regra da primeira: `roupa` clara ou saturada, porque a rua da vila é
## escura. Aqui a peça clara quase sempre É o objeto de trabalho — a rede, o
## fardo, a trouxa, o cesto de pães, a tábua de notas, o mapa, a bateia —, então
## a cor do torso os acompanha em vez de brigar com eles.
##
## Duas reutilizações que o gerador já sabia desenhar e que caem bem aqui: o
## escriba usa `oculos_redondos`, e a BENGALA do velho da mina é o
## `cajado_torto` — um cajado torto lido como bordão de quem anda devagar.
"npc_pescador": {
	"pele": Color(0.78, 0.60, 0.46), "cabelo": Color(0.26, 0.22, 0.18),
	"roupa": Color(0.74, 0.88, 0.84), "acento": Color(0.36, 0.54, 0.56),
	"couro": Color(0.40, 0.30, 0.20), "metal": Color(0.64, 0.66, 0.68),
	"manto": Color(0.30, 0.46, 0.48),
	"chapeu": "capuz", "arma": SEM_ARMA, "capa": false,
},
"npc_estivadora": {
	"pele": Color(0.70, 0.50, 0.36), "cabelo": Color(0.16, 0.14, 0.12),
	"roupa": Color(0.88, 0.70, 0.46), "acento": Color(0.60, 0.38, 0.22),
	"couro": Color(0.34, 0.24, 0.16), "metal": Color(0.62, 0.62, 0.60),
	"manto": Color(0.46, 0.32, 0.20),
	"chapeu": "faixa", "arma": SEM_ARMA, "capa": false,
},
"npc_lavadeira": {
	"pele": Color(0.84, 0.66, 0.52), "cabelo": Color(0.34, 0.24, 0.16),
	"roupa": Color(0.92, 0.92, 0.88), "acento": Color(0.56, 0.70, 0.74),
	"couro": Color(0.42, 0.30, 0.20), "metal": Color(0.66, 0.66, 0.64),
	"manto": Color(0.60, 0.70, 0.72),
	"chapeu": "", "arma": SEM_ARMA, "capa": false,
},
"npc_carpinteiro": {
	"pele": Color(0.80, 0.62, 0.48), "cabelo": Color(0.38, 0.26, 0.16),
	"roupa": Color(0.86, 0.78, 0.58), "acento": Color(0.66, 0.46, 0.26),
	"couro": Color(0.44, 0.32, 0.20), "metal": Color(0.70, 0.72, 0.74),
	"manto": Color(0.50, 0.36, 0.22),
	"chapeu": "chapeu_aba", "arma": SEM_ARMA, "capa": false,
},
"npc_padeira": {
	"pele": Color(0.86, 0.70, 0.56), "cabelo": Color(0.48, 0.32, 0.18),
	"roupa": Color(0.94, 0.86, 0.66), "acento": Color(0.80, 0.56, 0.30),
	"couro": Color(0.44, 0.32, 0.22), "metal": Color(0.64, 0.64, 0.62),
	"manto": Color(0.72, 0.52, 0.30),
	"chapeu": "", "arma": SEM_ARMA, "capa": false,
},
"npc_escriba": {
	"pele": Color(0.82, 0.66, 0.54), "cabelo": Color(0.28, 0.22, 0.18),
	"roupa": Color(0.84, 0.82, 0.90), "acento": Color(0.44, 0.40, 0.58),
	"couro": Color(0.38, 0.28, 0.20), "metal": Color(0.66, 0.66, 0.68),
	"manto": Color(0.38, 0.34, 0.50),
	"chapeu": "oculos_redondos", "arma": SEM_ARMA, "capa": false,
},
"npc_batedor": {
	"pele": Color(0.76, 0.58, 0.44), "cabelo": Color(0.30, 0.20, 0.14),
	"roupa": Color(0.80, 0.88, 0.72), "acento": Color(0.48, 0.58, 0.38),
	"couro": Color(0.36, 0.28, 0.18), "metal": Color(0.62, 0.64, 0.62),
	"manto": Color(0.42, 0.52, 0.34),
	"chapeu": "capuz_de_pele", "arma": SEM_ARMA, "capa": true,
},
"npc_cabo": {
	"pele": Color(0.74, 0.56, 0.42), "cabelo": Color(0.70, 0.68, 0.64),
	"roupa": Color(0.78, 0.80, 0.86), "acento": Color(0.84, 0.68, 0.32),
	"couro": Color(0.36, 0.26, 0.18), "metal": Color(0.72, 0.74, 0.78),
	"manto": Color(0.30, 0.36, 0.48),
	"chapeu": "elmo_alado", "arma": "espada_ferro", "capa": false,
},
"npc_peneiradora": {
	"pele": Color(0.72, 0.54, 0.40), "cabelo": Color(0.22, 0.18, 0.14),
	"roupa": Color(0.86, 0.84, 0.60), "acento": Color(0.58, 0.62, 0.36),
	"couro": Color(0.34, 0.26, 0.18), "metal": Color(0.68, 0.70, 0.70),
	"manto": Color(0.44, 0.40, 0.24),
	"chapeu": "faixa", "arma": SEM_ARMA, "capa": false,
},
"npc_velho_da_mina": {
	"pele": Color(0.78, 0.64, 0.52), "cabelo": Color(0.84, 0.84, 0.82),
	"roupa": Color(0.88, 0.82, 0.70), "acento": Color(0.62, 0.54, 0.38),
	"couro": Color(0.40, 0.32, 0.22), "metal": Color(0.62, 0.62, 0.60),
	"manto": Color(0.52, 0.46, 0.34),
	"chapeu": "", "arma": "cajado_torto", "capa": false,
},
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

	## PNG solto na pasta de arte continua valendo para a pose parada: é o
	## caminho de quem quiser substituir um personagem sozinho, sem folha.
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
## O gerador não é código morto: é o que entra em campo quando a folha não cobre
## a pose, quando a família não tem arquétipo, e quando o jogador equipa uma
## arma (a folha traz a arma pintada, então quem equipa volta para o boneco).
## Um caminho que sempre roda e nunca é olhado é onde defeito mora.
##
## `ferramenta` é o único chamador esperado além de `sprite()`.
static func gerar(u: TacticalUnit, pose := "parado", vista := FRENTE) -> Texture2D:
	var img := Image.create(L, A, false, Image.FORMAT_RGBA8)
	img.fill(Pixel.TRANSPARENTE)
	if u.is_ally:
		_pessoa(img, u, POSES.get(pose, POSES["parado"]), vista)
	else:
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
	## A cara vem da mesma arte que o corpo, quando ela existe. Corpo
	## desenhado com busto gerado ao lado é o mesmo personagem em dois
	## estilos, e o jogador nota na primeira olhada.
	var desenhado := ArteImportada.retrato(u, RL_ARTE)
	if desenhado != null:
		_cache[chave] = desenhado
		return desenhado
	var externo := _procurar_png(PASTA_RETRATO, u.unit_name, u.palette_key)
	if externo != null:
		_cache[chave] = externo
		return externo

	var img := Image.create(RL, RA, false, Image.FORMAT_RGBA8)
	img.fill(Pixel.TRANSPARENTE)
	if u.is_ally:
		_busto(img, u)
	else:
		_busto_criatura(img, u)
	Pixel.contornar(img)
	Pixel.realce(img, 0.4)
	var t := ImageTexture.create_from_image(img)
	_cache[chave] = t
	return t


static func _procurar_png(pasta: String, nome: String, build: String) -> Texture2D:
	for candidato: String in [nome, build]:
		var caminho := pasta + candidato + ".png"
		if ResourceLoader.exists(caminho):
			return load(caminho) as Texture2D
	return null


## --- Pessoa ---

## Ordem de desenho: o que está atrás primeiro. Manto, braço de trás, pernas,
## tronco, braço da frente, cabeça, adereço. Trocar essa ordem é o jeito mais
## rápido de fazer um sprite parecer recortado.
static func _pessoa(img: Image, u: TacticalUnit, pose: Dictionary, vista: String) -> void:
	## Duas perguntas resolvem as três vistas. O perfil não é um desenho
	## separado: são as MESMAS peças, estreitadas no eixo X e reposicionadas.
	## Desenhar um segundo boneco inteiro para o lado sairia diferente do da
	## frente em algum detalhe, e é exatamente isso que faz um elenco de
	## sprites parecer feito por duas pessoas diferentes.
	var costas := vista == COSTAS
	var perfil := vista == PERFIL
	var p: Dictionary = PALETAS.get(u.palette_key, PALETAS["aco"])
	var v := u.visual_seed
	var cx := CX

	## Variação por pessoa: tom de pele e de cabelo. Pequena de propósito — a
	## build é que precisa ser reconhecível, não o indivíduo.
	var pele: Color = (p["pele"] as Color).lightened(((v % 5) - 2) * 0.045)
	var cabelo: Color = (p["cabelo"] as Color).lightened(float((v / 5) % 4) * 0.05)
	var roupa: Color = p["roupa"]
	var acento: Color = p["acento"]
	var couro: Color = p["couro"]
	var metal: Color = p["metal"]
	## A ARMA e o ADEREÇO são da PESSOA, não da build.
	##
	## É o que faz Ronin continuar sendo Ronin quando o jogador o põe de
	## artilheiro: a paleta e o corte da roupa mudam com o papel, a espada
	## longa e o elmo alado não. Inimigo e qualquer nome fora de
	## `Identidades` caem no par da paleta, como sempre foi.
	var arma_usada := u.arma if u.arma != "" else String(p["arma"])
	var chapeu_usado := u.adereco if u.adereco != "" else String(p["chapeu"])
	var blindado: bool = chapeu_usado in [
		"elmo_crista", "elmo_fechado", "elmo_alado", "elmo_de_barra"]

	var dy := int(pose["corpo"])
	var inclina: float = pose["inclina"]
	cx += float(pose.get("lado", 0.0))

	## Marcos verticais do corpo. Estão reunidos aqui, e não espalhados em
	## números soltos pelo desenho, porque a proporção é a coisa que mais se
	## mexe: mudar OMBRO e CINTA aqui reacomoda tudo que depende deles.
	var ombro := OMBRO + dy
	var cinta := CINTA + dy
	var quadril := QUADRIL + dy
	var joelho := JOELHO + dy

	## Manto por trás, quando a build tem. É ele que engrossa a silhueta e faz o
	## personagem ocupar espaço em campo.
	if bool(p.get("capa", false)):
		_manto(img, cx + inclina * 0.5 - (3.0 if perfil else 0.0), ombro - 3,
			p["manto"], costas, int(pose["braco_t"]), perfil)

	## Braço de trás, antes das pernas e do tronco.
	## De perfil os dois braços quase se cobrem: o de trás só aparece um
	## pouco atrás do corpo, e é essa sobreposição que diz que o
	## personagem está de lado.
	_braco(img, cx - (4.0 if perfil else 10.0) + inclina, ombro,
		int(pose["braco_t"]), roupa, pele, couro, metal, blindado, true)

	## --- Pernas ---
	## Coxa, canela e bota são peças SEPARADAS. Na versão anterior a perna era
	## um tubo só até o chão, e era isso que fazia o boneco ler como brinquedo:
	## perna de gente tem joelho, e bota tem cano.
	for lado: int in [-1, 1]:
		var passo := int(pose["perna_a"] if lado < 0 else pose["perna_b"])
		## De perfil as pernas se alinham quase no mesmo eixo; a de trás fica
		## meio passo atrás e um tom mais escura pela ordem de desenho.
		var px_ := int(cx) + ((-6 if lado < 0 else -2) if perfil else (-8 if lado < 0 else 3))
		var jy := joelho + passo / 2
		Pixel.tubo(img, px_, quadril + passo / 2, 6, jy - quadril - passo / 2 + 2, couro.lightened(0.10))
		Pixel.tubo(img, px_, jy, 6, CHAO - 5 - jy + 1, couro)
		## Cano da bota, um tom mais fundo, com o punho marcado em cima. É o
		## detalhe barato que dá acabamento ao pé — sem ele a perna termina.
		Pixel.tubo(img, px_ - 1, CHAO - 9 + passo / 2, 8, 6, couro.darkened(0.34))
		Pixel.ret(img, px_ - 1, CHAO - 9 + passo / 2, 8, 2, couro.lightened(0.18))
		## Sola avançando para a frente: apoio, e leitura de pé apontando.
		Pixel.ret(img, px_ - 1, CHAO - 4 + passo / 2, 9, 3, couro.darkened(0.48))
		if blindado:
			## Joelheira só em quem é blindado: é assim que a build aparece nas
			## pernas e não só na cabeça.
			Pixel.esfera(img, float(px_ + 3), float(jy + 1), 4.0, 3.0, metal.darkened(0.06))

	## --- Tronco ---
	## O tronco visto de lado é bem mais estreito que de frente. É a única
	## medida que precisa mudar para a silhueta inteira virar de perfil.
	var meia_peito := 6.0 if perfil else 9.5
	var meia_cinta := 5.0 if perfil else 7.5
	Pixel.tronco(img, cx + inclina * 0.5, ombro - 2, cinta + 3,
		meia_peito, meia_cinta, roupa, inclina * 0.06)
	## Saiote curto cobrindo a junção com as pernas. Sem ele o tronco encosta
	## direto na coxa e a emenda aparece.
	Pixel.tronco(img, cx + inclina * 0.4, cinta + 3, quadril + 4,
		meia_cinta, meia_cinta + 1.5, couro.lightened(0.06), inclina * 0.05)

	if perfil:
		## De lado, a bandoleira vira uma faixa quase vertical descendo do
		## ombro para o cinto, e o peitoral não aparece.
		Pixel.linha(img, Vector2(cx - 1, float(ombro + 1)),
			Vector2(cx + 2, float(cinta + 1)), 3.0, couro.darkened(0.16))
		## Costura lateral da roupa: uma linha só, no limite da silhueta.
		Pixel.ret(img, int(cx) + 4, ombro + 2, 1, cinta - ombro - 2, roupa.darkened(0.24))
	elif not costas:
		## Peitoral: painel central mais claro, com a costura de cada lado.
		Pixel.ret(img, int(cx) - 3, ombro + 1, 7, cinta - ombro - 1, roupa.lightened(0.16))
		Pixel.ret(img, int(cx) - 4, ombro + 1, 1, cinta - ombro - 1, roupa.darkened(0.22))
		Pixel.ret(img, int(cx) + 4, ombro + 1, 1, cinta - ombro - 1, roupa.darkened(0.22))
		## Bandoleira cruzando o peito. É o detalhe que mais aproxima da
		## referência: quebra o bloco de cor do tronco na diagonal, que é
		## exatamente o que a roupa desenhada à mão faz.
		Pixel.linha(img, Vector2(cx - 8, float(ombro + 1)),
			Vector2(cx + 6, float(cinta + 1)), 3.0, couro.darkened(0.16))
		Pixel.esfera(img, cx + 1.0, float(ombro + 7), 2.2, 2.2, metal.lightened(0.10))

	## Gola alta fechando o pescoço. Peça pequena, mas é ela que impede a
	## cabeça de parecer pousada no tronco.
	Pixel.chapa(img, cx + inclina, float(ombro - 3), 7.0, 2.6,
		(metal if blindado else acento).darkened(0.10))

	## --- Cinto ---
	var meio_cinto := 6 if perfil else 9
	Pixel.ret(img, int(cx) - meio_cinto, cinta, meio_cinto * 2, 4, couro.darkened(0.30))
	Pixel.ret(img, int(cx) - meio_cinto, cinta, meio_cinto * 2, 1, couro.lightened(0.10))
	if perfil:
		## De lado a fivela some e quem aparece é a bolsa, pendurada atrás.
		Pixel.esfera(img, cx - 5.0, float(cinta + 5), 3.0, 3.4, couro.lightened(0.14))
	elif not costas:
		## Fivela: três pixels de metal no centro. É o menor detalhe do sprite e
		## um dos que mais fazem falta quando não está lá.
		Pixel.ret(img, int(cx) - 2, cinta, 5, 4, metal)
		Pixel.ret(img, int(cx) - 1, cinta + 1, 3, 2, metal.darkened(0.35))
		## Bolsa no quadril, do lado oposto à arma.
		Pixel.esfera(img, cx - 9.0, float(cinta + 5), 3.4, 3.8, couro.lightened(0.14))
		Pixel.ret(img, int(cx) - 12, cinta + 3, 7, 2, couro.darkened(0.22))

	## --- Ombreiras ---
	## Duas chapas em vez de duas bolas: chapa tem quina, e é a quina que
	## desenha o ombro contra o céu.
	var cor_ombreira: Color = metal if blindado else roupa.lightened(0.12)
	## De perfil só a ombreira da frente tem quina; a de trás vira um
	## caroço estreito espiando por cima do ombro.
	var lados_ombreira: Array = [-0.35, 0.55] if perfil else [-1.0, 1.0]
	for lado in lados_ombreira:
		var largura := (3.4 if lado < 0.0 else 4.8) if perfil else 5.4
		Pixel.chapa(img, cx + 10.0 * lado + inclina, float(ombro - 1), largura, 4.4,
			cor_ombreira.darkened(0.10) if lado < 0.0 else cor_ombreira)
		Pixel.ret(img, int(cx + 10.0 * lado + inclina) - int(largura * 0.75),
			ombro + 2, int(largura * 1.5), 1, cor_ombreira.darkened(0.30))

	## --- Cabeça ---
	var cab_x := cx + inclina
	var cab_y := float(CABECA + dy + int(pose["cabeca"]))
	_cabeca(img, cab_x, cab_y, pele, cabelo, costas, perfil)
	_adereco(img, cab_x, cab_y, chapeu_usado, p, costas)

	## Braço da frente e arma, por último: são o que passa por cima de tudo.
	_braco(img, cx + (5.0 if perfil else 10.0) + inclina, ombro, int(pose["braco_f"]), roupa, pele,
		couro, metal, blindado, false)
	## O ângulo de repouso da arma soma ao da pose, e não substitui: golpe e
	## conjuração continuam sendo descritos como desvio a partir do repouso.
	var giro := float(pose["arma"]) + float(INCLINACAO_ARMA.get(arma_usada, 0.0))
	_arma(img, arma_usada, cx + 12.0 + inclina,
		float(ombro + 12 + int(pose["arma_y"])),
		giro, metal, couro, acento)


## Braço em três peças: manga, antebraço com braçadeira e luva. Antes era um
## tubo de nove pixels com uma bolinha na ponta, e era o pedaço do sprite que
## mais denunciava desenho provisório — braço não tem cotovelo nenhum.
static func _braco(img: Image, x: float, ombro: int, dy: int, roupa: Color,
		pele: Color, couro: Color, metal: Color, blindado: bool, atras: bool) -> void:
	var d := maxi(dy, -8)
	var topo := ombro + d
	var recuo := 0.10 if atras else 0.0

	## Manga, do ombro ao cotovelo.
	Pixel.tubo(img, int(x) - 3, topo + 1, 6, 10, roupa.darkened(0.10 + recuo))
	## Antebraço, um pouco mais fino.
	Pixel.tubo(img, int(x) - 2, topo + 10, 5, 9, roupa.darkened(0.18 + recuo))
	## Braçadeira: a faixa que separa manga de mão e marca o punho.
	Pixel.ret(img, int(x) - 3, topo + 15, 6, 3,
		(metal if blindado else couro).darkened(0.06 + recuo))
	Pixel.ret(img, int(x) - 3, topo + 15, 6, 1,
		(metal if blindado else couro).lightened(0.20))
	## Luva: mais escura que a pele. Mão cor de pele nesta escala vira um ponto
	## claro solto no meio da roupa.
	Pixel.esfera(img, x, float(topo + 20), 3.2, 3.2, couro.lightened(0.28 - recuo))
	Pixel.esfera(img, x, float(topo + 19), 2.0, 1.6, pele.darkened(0.10 + recuo))


## Manto atrás do corpo, com barra irregular e dobras. A irregularidade é o que
## impede que ele leia como retângulo de pano; as dobras são o que impede que
## ele leia como chapa de cor lisa.
static func _manto(img: Image, cx: float, topo: int, cor: Color, costas: bool,
		balanco: int, perfil := false) -> void:
	var largura := 15.0 if costas else 13.0
	## De perfil o manto é uma faixa estreita caindo atrás das costas, e não
	## um pano aberto. Deixá-lo largo era o erro que mais denunciava que o
	## perfil era o desenho da frente disfarçado.
	if perfil:
		largura = 6.5
	Pixel.tronco(img, cx, topo, CHAO - 3, largura * 0.60, largura, cor, -0.25)
	## Dobras verticais: duas linhas escuras que acompanham a abertura do pano.
	for lado: float in [-1.0, 1.0]:
		Pixel.linha(img, Vector2(cx + largura * 0.30 * lado, float(topo + 5)),
			Vector2(cx + largura * 0.62 * lado, float(CHAO - 5)), 1.0,
			cor.darkened(0.26))
	## Barra recortada.
	var passo := int(largura * 2.0 / 6.0)
	for i in range(6):
		var x := int(cx - largura) + i * passo
		var h := 2 + ((i * 5 + balanco + 7) % 4)
		Pixel.ret(img, x, CHAO - 3, passo + 1, h, cor.darkened(0.18))


## Mechas quebrando a linha de cima da cabeça.
##
## Cabelo desenhado como calota lisa fecha a cabeça num círculo perfeito, e
## círculo perfeito é a forma que menos se distingue de outra a trinta pixels
## de distância. Na referência o cabelo é sempre a parte mais recortada do
## sprite: é ele que dá o contorno pelo qual se reconhece quem é quem antes
## de dar para ver a roupa.
##
## Quem usa elmo ou capuz recebe as mechas do mesmo jeito e o adereço
## desenha por cima — sai de graça e não atrapalha.
static func _topete(img: Image, cx: float, cy: float, cabelo: Color) -> void:
	## Cinco mechas fixas. Sortear aqui daria cabelo diferente a cada pose,
	## porque a semente do personagem não chega até esta função.
	for m: Array in [[-8.0, -8.0, 2.6, 3.4], [-4.0, -10.5, 2.2, 3.0],
			[0.5, -11.5, 2.6, 3.4], [5.0, -10.0, 2.4, 3.2], [8.5, -7.5, 2.2, 2.8]]:
		Pixel.esfera(img, cx + float(m[0]), cy + float(m[1]),
			float(m[2]), float(m[3]), cabelo)
	## Costeleta descendo na frente da orelha: sem ela a cabeça termina reta
	## na altura do queixo e o pescoço vira um cano.
	Pixel.ret(img, int(cx) - 11, int(cy) - 1, 3, 6, cabelo.darkened(0.12))
	Pixel.ret(img, int(cx) + 8, int(cy) - 1, 3, 5, cabelo.darkened(0.06))


static func _cabeca(img: Image, cx: float, cy: float, pele: Color, cabelo: Color,
		costas: bool, perfil := false) -> void:
	if perfil:
		_cabeca_de_lado(img, cx, cy, pele, cabelo)
		return

	Pixel.esfera(img, cx, cy, 10.0, 10.5, pele)
	## Orelhas
	Pixel.esfera(img, cx - 10.0, cy + 1.0, 2.0, 2.6, pele.darkened(0.06))
	Pixel.esfera(img, cx + 10.0, cy + 1.0, 2.0, 2.6, pele.lightened(0.05))

	if costas:
		## De costas, o cabelo cobre quase tudo. É a diferença mais barata e
		## mais eficaz entre as duas vistas — sem rosto, a direção fica óbvia.
		Pixel.esfera(img, cx, cy - 0.5, 10.2, 10.0, cabelo)
		Pixel.esfera(img, cx, cy + 4.0, 8.0, 6.0, cabelo.darkened(0.10))
		_topete(img, cx, cy, cabelo)
		return

	## Calota de cabelo com franja irregular.
	Pixel.esfera(img, cx, cy - 3.5, 10.2, 7.5, cabelo)
	Pixel.ret(img, int(cx) - 10, int(cy) - 4, 4, 6, cabelo.darkened(0.08))
	Pixel.ret(img, int(cx) + 6, int(cy) - 4, 4, 4, cabelo.darkened(0.04))
	_topete(img, cx, cy, cabelo)

	## Olhos: branco, íris e um pixel de brilho. Três pixels por olho é o
	## máximo que esta escala aguenta sem virar borrão.
	Pixel.ret(img, int(cx) - 6, int(cy) + 1, 4, 4, Color(0.98, 0.98, 1.0))
	Pixel.ret(img, int(cx) + 2, int(cy) + 1, 4, 4, Color(0.98, 0.98, 1.0))
	Pixel.ret(img, int(cx) - 5, int(cy) + 2, 2, 3, Pixel.CONTORNO)
	Pixel.ret(img, int(cx) + 3, int(cy) + 2, 2, 3, Pixel.CONTORNO)
	Pixel.px(img, int(cx) - 5, int(cy) + 2, Color(0.85, 0.92, 1.0))
	Pixel.px(img, int(cx) + 3, int(cy) + 2, Color(0.85, 0.92, 1.0))
	## Sobrancelhas: um pixel de altura muda a expressão inteira.
	Pixel.ret(img, int(cx) - 6, int(cy) - 1, 4, 1, cabelo.darkened(0.25))
	Pixel.ret(img, int(cx) + 2, int(cy) - 1, 4, 1, cabelo.darkened(0.25))
	## Boca
	Pixel.ret(img, int(cx) - 1, int(cy) + 7, 3, 1, pele.darkened(0.35))


## Cabeça de lado. Três coisas fazem o perfil ler, e nenhuma é o formato do
## crânio: o NARIZ saindo da silhueta, UM olho só, e o cabelo pesando atrás.
## Sem o nariz, uma cabeça de perfil nesta escala é indistinguível de uma
## cabeça de frente com um olho apagado.
static func _cabeca_de_lado(img: Image, cx: float, cy: float, pele: Color,
		cabelo: Color) -> void:
	Pixel.esfera(img, cx - 0.5, cy, 9.0, 10.5, pele)
	## Nariz: dois degraus de pele avançando na altura dos olhos.
	Pixel.ret(img, int(cx) + 7, int(cy) + 2, 3, 2, pele.lightened(0.06))
	Pixel.ret(img, int(cx) + 8, int(cy) + 4, 2, 1, pele.darkened(0.12))
	## Queixo e mandíbula, um tom abaixo: dá o ângulo da cara.
	Pixel.ret(img, int(cx) + 3, int(cy) + 7, 5, 2, pele.darkened(0.10))
	## Orelha, atrás do meio.
	Pixel.esfera(img, cx - 3.0, cy + 1.5, 2.2, 2.8, pele.darkened(0.12))

	## Cabelo: calota inteira mais a nuca cheia. De lado o cabelo é metade
	## da silhueta.
	Pixel.esfera(img, cx - 1.5, cy - 3.5, 9.0, 7.5, cabelo)
	Pixel.esfera(img, cx - 5.5, cy + 1.5, 4.6, 6.5, cabelo.darkened(0.08))
	Pixel.ret(img, int(cx) - 2, int(cy) - 6, 8, 3, cabelo.darkened(0.04))

	## Um olho, virado para a frente do sprite.
	Pixel.ret(img, int(cx) + 2, int(cy) + 1, 4, 4, Color(0.98, 0.98, 1.0))
	Pixel.ret(img, int(cx) + 4, int(cy) + 2, 2, 3, Pixel.CONTORNO)
	Pixel.px(img, int(cx) + 4, int(cy) + 2, Color(0.85, 0.92, 1.0))
	Pixel.ret(img, int(cx) + 2, int(cy) - 1, 4, 1, cabelo.darkened(0.25))
	## Boca: encostada na frente do rosto, não no meio.
	Pixel.ret(img, int(cx) + 4, int(cy) + 7, 3, 1, pele.darkened(0.35))


## Adereço de cabeça. É a peça que dá silhueta — o que se reconhece de longe.
static func _adereco(img: Image, cx: float, cy: float, tipo: String, p: Dictionary, costas: bool) -> void:
	var metal: Color = p["metal"]
	var acento: Color = p["acento"]
	var manto: Color = p["manto"]
	match tipo:
		"elmo_crista":
			## Elmo ABERTO: calota alta e protetores laterais, com o rosto a
			## mostra. Fechado, os olhos sumiam — e a Vanguarda e o personagem
			## que mais aparece em campo; precisa haver alguem ali dentro.
			Pixel.esfera(img, cx, cy - 6.5, 10.4, 5.6, metal)
			Pixel.ret(img, int(cx) - 11, int(cy) - 5, 22, 2, metal.darkened(0.22))
			Pixel.chapa(img, cx - 9.5, cy + 1.0, 2.6, 5.0, metal.darkened(0.10))
			Pixel.chapa(img, cx + 9.5, cy + 1.0, 2.6, 5.0, metal.lightened(0.04))
			## Crista: a linha vertical que cresce a silhueta para cima.
			for i in range(9):
				var h := 7 - absi(i - 4)
				Pixel.ret(img, int(cx) - 4 + i, int(cy) - 13 - h, 1, h + 3, acento)
		"elmo_fechado":
			Pixel.esfera(img, cx, cy - 1.0, 10.4, 9.5, metal)
			if not costas:
				## Visor: duas fendas escuras. Sem rosto, o Baluarte lê como
				## parede — que é exatamente a função dele.
				Pixel.ret(img, int(cx) - 7, int(cy) + 1, 5, 2, Pixel.CONTORNO)
				Pixel.ret(img, int(cx) + 2, int(cy) + 1, 5, 2, Pixel.CONTORNO)
				Pixel.ret(img, int(cx) - 1, int(cy) - 2, 2, 8, metal.darkened(0.28))
		"capuz":
			Pixel.esfera(img, cx, cy - 2.5, 11.6, 10.0, manto)
			## Bico caído para trás. Sem ele o capuz é uma cúpula lisa, e três
			## pessoas do elenco usam cobertura de cabeça arredondada — o véu
			## longo e o capuz de pele. Na folha de contato os três liam quase
			## igual de perfil, que é exatamente o que o cliente cobrou que
			## não podia acontecer entre os dezesseis.
			Pixel.cunha(img, Vector2(cx - 2.0, cy - 10.0),
				Vector2(cx - 15.0, cy + 4.0), 9.0, manto.darkened(0.16))
			Pixel.esfera(img, cx - 15.0, cy + 4.0, 2.6, 2.6, acento.darkened(0.10))
			if not costas:
				## O capuz projeta sombra e come a testa: só a parte de baixo do
				## rosto aparece. É a leitura de "encapuzado".
				## Sombra do capuz so ate a altura da testa. Descendo mais, ela
				## apagava os olhos e a Lamina virava um vulto sem leitura.
				Pixel.esfera(img, cx, cy - 6.0, 9.4, 4.6, manto.darkened(0.30))
			Pixel.chapa(img, cx - 9.0, cy + 7.0, 4.0, 5.0, manto.darkened(0.12))
			Pixel.chapa(img, cx + 9.0, cy + 7.0, 4.0, 5.0, manto.darkened(0.05))
		"faixa":
			Pixel.ret(img, int(cx) - 11, int(cy) - 4, 22, 3, acento)
			Pixel.ret(img, int(cx) - 11, int(cy) - 4, 22, 1, acento.lightened(0.3))
			## Pontas da faixa esvoaçando atrás.
			Pixel.linha(img, Vector2(cx - 11, cy - 3), Vector2(cx - 17, cy + 3), 2.0, acento.darkened(0.12))
			Pixel.linha(img, Vector2(cx - 11, cy - 3), Vector2(cx - 16, cy + 7), 2.0, acento.darkened(0.2))
		"chapeu_aba":
			## Aba larga: a silhueta mais reconhecível da lista, de qualquer ângulo.
			Pixel.chapa(img, cx, cy - 4.0, 17.0, 4.2, manto)
			Pixel.esfera(img, cx, cy - 9.0, 7.5, 7.0, manto.lightened(0.06))
			Pixel.ret(img, int(cx) - 8, int(cy) - 6, 16, 2, acento)
			if not costas:
				Pixel.esfera(img, cx, cy - 2.0, 9.6, 3.4, manto.darkened(0.40))
		"diadema":
			Pixel.ret(img, int(cx) - 9, int(cy) - 6, 18, 2, p["metal"])
			Pixel.esfera(img, cx, cy - 7.5, 2.6, 2.6, acento)
			## Véu caindo dos lados.
			Pixel.chapa(img, cx - 10.0, cy + 6.0, 3.6, 7.0, manto)
			Pixel.chapa(img, cx + 10.0, cy + 6.0, 3.6, 7.0, manto.lightened(0.06))
		"galhada":
			## Galhada: silhueta irregular que ninguém confunde com chapéu.
			Pixel.esfera(img, cx, cy - 4.0, 10.4, 6.4, manto.darkened(0.10))
			for lado: float in [-1.0, 1.0]:
				var base := Vector2(cx + 7.0 * lado, cy - 8.0)
				Pixel.linha(img, base, base + Vector2(5.0 * lado, -8.0), 2.0, p["couro"].lightened(0.25))
				Pixel.linha(img, base + Vector2(2.5 * lado, -4.0), base + Vector2(8.0 * lado, -4.0), 2.0, p["couro"].lightened(0.15))
				Pixel.linha(img, base + Vector2(4.0 * lado, -6.5), base + Vector2(9.0 * lado, -9.0), 2.0, p["couro"].lightened(0.2))
		## --- Os oito adereços pessoais ---
		##
		## A cabeça tem doze pixels de largura e é a primeira coisa que o olho
		## acha num sprite pequeno, então é nela que a identidade cabe. Cada um
		## destes muda a SILHUETA — coisa saindo para fora do contorno da
		## cabeça —, e não só a cor: dois chapéus da mesma forma em cores
		## diferentes viram o mesmo chapéu assim que a câmera se afasta.
		"elmo_alado":
			## Ronin. Elmo com duas asas curtas nos lados. Larga a silhueta na
			## horizontal, que é o eixo em que nenhum outro cresce.
			Pixel.esfera(img, cx, cy - 1.0, 10.2, 9.2, p["metal"])
			Pixel.esfera(img, cx, cy - 3.5, 8.4, 4.0, (p["metal"] as Color).lightened(0.14))
			for lado: float in [-1.0, 1.0]:
				var raiz := Vector2(cx + 9.0 * lado, cy - 4.0)
				Pixel.linha(img, raiz, raiz + Vector2(6.0 * lado, -5.0), 2.4, acento)
				Pixel.linha(img, raiz + Vector2(1.0 * lado, 1.5), raiz + Vector2(7.0 * lado, -1.0),
					2.0, (acento as Color).darkened(0.16))
			if not costas:
				Pixel.ret(img, int(cx) - 1, int(cy) - 2, 2, 8, (p["metal"] as Color).darkened(0.26))
		"elmo_de_barra":
			## Juka. Elmo fechado com uma barra vertical grossa no rosto. Sem
			## nada saindo para fora — ele é o único com a cabeça LISA, e num
			## elenco em que todos têm algo espetado, liso também é assinatura.
			Pixel.esfera(img, cx, cy - 1.0, 10.8, 10.0, (p["metal"] as Color).darkened(0.08))
			Pixel.chapa(img, cx, cy + 7.0, 9.0, 3.0, (p["metal"] as Color).darkened(0.20))
			if not costas:
				Pixel.ret(img, int(cx) - 2, int(cy) - 6, 4, 14, (p["metal"] as Color).lightened(0.10))
				Pixel.ret(img, int(cx) - 8, int(cy) + 1, 5, 2, Pixel.CONTORNO)
				Pixel.ret(img, int(cx) + 3, int(cy) + 1, 5, 2, Pixel.CONTORNO)
		"chifres":
			## Bradesco. Dois chifres curvos para cima e para trás.
			Pixel.esfera(img, cx, cy - 3.0, 10.0, 7.4, p["cabelo"])
			for lado: float in [-1.0, 1.0]:
				var base := Vector2(cx + 7.5 * lado, cy - 6.0)
				Pixel.linha(img, base, base + Vector2(3.0 * lado, -6.0), 3.0, acento)
				Pixel.linha(img, base + Vector2(3.0 * lado, -6.0),
					base + Vector2(8.0 * lado, -9.0), 2.4, (acento as Color).lightened(0.22))
		"coroa_de_conchas":
			## Vicent. Aro baixo com três conchas por cima e mechas caindo.
			Pixel.esfera(img, cx, cy - 3.0, 10.2, 7.6, p["cabelo"])
			Pixel.ret(img, int(cx) - 9, int(cy) - 6, 18, 2, p["metal"])
			for k: float in [-6.0, 0.0, 6.0]:
				Pixel.esfera(img, cx + k, cy - 9.0, 3.2, 3.0, acento)
				Pixel.esfera(img, cx + k, cy - 9.5, 1.4, 1.4, (acento as Color).lightened(0.40))
			Pixel.chapa(img, cx - 10.0, cy + 6.0, 3.0, 7.0, p["cabelo"])
			Pixel.chapa(img, cx + 10.0, cy + 6.0, 3.0, 7.0, (p["cabelo"] as Color).lightened(0.10))
		"veu_longo":
			## MV. Véu que desce dos dois lados até abaixo do ombro. É o único
			## adereço que ALONGA a silhueta para baixo em vez de para cima.
			Pixel.esfera(img, cx, cy - 3.0, 10.0, 7.0, p["cabelo"])
			Pixel.chapa(img, cx, cy - 6.0, 10.5, 3.2, p["manto"])
			Pixel.chapa(img, cx - 10.5, cy + 8.0, 3.4, 11.0, p["manto"])
			Pixel.chapa(img, cx + 10.5, cy + 8.0, 3.4, 11.0, (p["manto"] as Color).lightened(0.07))
			Pixel.esfera(img, cx, cy - 8.0, 2.2, 2.2, acento)
		"oculos_redondos":
			## Lucca. Dois aros na frente do rosto. Detalhe mínimo e mesmo
			## assim inconfundível — é o único do elenco com algo NO ROSTO.
			Pixel.esfera(img, cx, cy - 4.0, 10.2, 7.2, p["cabelo"])
			Pixel.chapa(img, cx - 3.0, cy - 9.0, 5.0, 2.4, (p["cabelo"] as Color).lightened(0.16))
			if not costas:
				for lado: float in [-1.0, 1.0]:
					Pixel.esfera(img, cx + 4.0 * lado, cy + 1.0, 3.4, 3.2, acento)
					Pixel.esfera(img, cx + 4.0 * lado, cy + 1.0, 2.0, 1.9, Pixel.CONTORNO)
				Pixel.ret(img, int(cx) - 1, int(cy), 2, 1, acento)
		"mascara_de_osso":
			## Léo. Máscara clara cobrindo o rosto inteiro, com capuz escuro por
			## trás. O contraste entre os dois é o que se vê de longe.
			Pixel.esfera(img, cx, cy - 2.5, 11.0, 9.6, (p["manto"] as Color).darkened(0.16))
			if not costas:
				Pixel.esfera(img, cx, cy + 0.5, 7.6, 8.0, Color(0.88, 0.86, 0.78))
				Pixel.ret(img, int(cx) - 5, int(cy) - 1, 3, 3, Pixel.CONTORNO)
				Pixel.ret(img, int(cx) + 2, int(cy) - 1, 3, 3, Pixel.CONTORNO)
				for k in range(4):
					Pixel.ret(img, int(cx) - 4 + k * 3, int(cy) + 5, 2, 3, Color(0.70, 0.68, 0.60))
		"capuz_de_pele":
			## Niwa. Capuz com gola de pele larga em volta — a silhueta mais
			## GORDA do elenco, e o oposto exato do capuz liso da Reger.
			Pixel.esfera(img, cx, cy - 2.0, 11.0, 9.6, p["manto"])
			for k in range(7):
				var ang := -PI * 0.5 + (float(k) / 6.0 - 0.5) * PI * 1.5
				Pixel.esfera(img, cx + cos(ang) * 11.5, cy - 1.0 + sin(ang) * 10.0,
					3.2, 3.0, (p["couro"] as Color).lightened(0.28 + float(k % 2) * 0.10))
			if not costas:
				Pixel.esfera(img, cx, cy - 5.0, 8.4, 4.2, (p["manto"] as Color).darkened(0.34))
		"chapeu_pena":
			Pixel.chapa(img, cx, cy - 5.0, 11.5, 3.4, manto)
			Pixel.esfera(img, cx, cy - 8.0, 8.0, 5.0, manto.lightened(0.08))
			Pixel.ret(img, int(cx) - 8, int(cy) - 7, 16, 2, acento)
			## Pena longa inclinada para trás.
			Pixel.linha(img, Vector2(cx + 7, cy - 9), Vector2(cx + 16, cy - 20), 2.0, acento)
			Pixel.linha(img, Vector2(cx + 10, cy - 13), Vector2(cx + 14, cy - 18), 3.0, acento.lightened(0.2))
		_:
			Pixel.esfera(img, cx, cy - 4.0, 10.2, 7.0, p["cabelo"])


## Quem NÃO carrega arma. É um valor, e não a ausência de um.
##
## `arma` vazia já significava outra coisa: "usa a arma da paleta". Os dezesseis
## dependem disso — todos passam "" e recebem a espada, o cajado ou o arco que a
## paleta deles declara. Então mão vazia precisava de um valor PRÓPRIO, senão o
## morador da vila sai de escudo na mão, que foi exatamente o que a primeira
## sonda mostrou.
const SEM_ARMA := "nenhuma"


static func _arma(img: Image, tipo: String, x: float, y: float, ang: float,
		metal: Color, couro: Color, acento: Color) -> void:
	if tipo == SEM_ARMA:
		return
	var r := deg_to_rad(ang)
	## Eixo do cabo, girado pela pose. Uma arma que não acompanha o corpo é o
	## detalhe que mais denuncia sprite montado em pedaços.
	var dir := Vector2(sin(r), -cos(r))
	var punho := Vector2(x, y)
	## Aço CLARO, e não o metal da paleta. Na referência a lâmina é a coisa
	## mais clara do sprite inteiro — quase branca — e é por isso que se
	## enxerga quem está armado num tabuleiro visto de longe. Usar o mesmo
	## cinza da armadura fazia a arma desaparecer dentro do personagem.
	var aco := metal.lightened(0.34)
	var gume := metal.lightened(0.68)

	match tipo:
		"machado":
			var topo := punho + dir * 20.0
			Pixel.linha(img, punho - dir * 5.0, topo, 3.0, couro)
			## Cabeca em cunha: duas chapas encostadas, a de fora maior. A versao
			## anterior abria um vazio no meio da lamina e o resultado lia como
			## gancho de acougue.
			var lamina := punho + dir * 17.0
			var lado := Vector2(dir.y, -dir.x)
			Pixel.chapa(img, lamina.x + lado.x * 2.5, lamina.y + lado.y * 2.5, 4.0, 6.5, aco.darkened(0.22), 0.1)
			Pixel.chapa(img, lamina.x + lado.x * 5.5, lamina.y + lado.y * 5.5, 3.2, 7.5, aco, 0.35)
			Pixel.linha(img, lamina + lado * 7.5 - dir * 5.0, lamina + lado * 7.5 + dir * 5.0, 2.0, gume)
			Pixel.esfera(img, punho.x, punho.y, 2.4, 2.4, acento)
		"escudo":
			Pixel.esfera(img, x + 3.0, y + 5.0, 8.0, 10.0, aco)
			Pixel.esfera(img, x + 3.0, y + 5.0, 5.0, 6.6, aco.darkened(0.20))
			Pixel.esfera(img, x + 3.0, y + 5.0, 2.6, 2.6, acento)
		"adagas":
			## Guarda cruzada e pomo. Sem esses dois detalhes a lamina fina lia
			## como vela acesa, que foi o que aconteceu na primeira versao.
			var lado_d := Vector2(dir.y, -dir.x)
			## A adaga virou lâmina longa: com doze pixels ela sumia atrás do
			## braço. Dezoito atravessam a coxa e aparecem do outro lado.
			var ponta := punho + dir * 18.0
			Pixel.linha(img, punho + dir * 2.0, ponta, 3.0, aco)
			Pixel.linha(img, punho + dir * 3.0, ponta, 1.0, gume)
			Pixel.linha(img, punho + dir * 2.0 - lado_d * 3.0, punho + dir * 2.0 + lado_d * 3.0, 2.0, acento)
			Pixel.esfera(img, punho.x, punho.y, 2.0, 2.0, acento.darkened(0.15))
			## A segunda adaga, na outra mao, apontando para baixo.
			var p2 := punho + Vector2(-21.0, 1.0)
			Pixel.linha(img, p2, p2 + Vector2(0.0, 11.0), 2.0, aco.darkened(0.18))
			Pixel.linha(img, p2 - Vector2(3.0, 0.0), p2 + Vector2(3.0, 0.0), 2.0, acento)
		## --- As nove armas pessoais ---
		##
		## Todas seguem a mesma regra, que saiu do vídeo de referência: a arma
		## é a coisa mais CLARA do sprite e a que mais sai da silhueta. Num
		## tabuleiro visto de longe é só por ela que se reconhece quem é quem
		## antes de ler o nome no HUD — o corpo tem quarenta pixels e todos os
		## corpos são parecidos. Por isso nenhuma delas cabe dentro do
		## contorno do personagem: todas atravessam ou ultrapassam.
		"espada_longa":
			## Ronin. Lâmina reta e comprida, guarda em cruz. A leitura mais
			## clássica que existe, e por isso a do personagem mais direto.
			var lado_e := Vector2(dir.y, -dir.x)
			var ponta_e := punho + dir * 30.0
			Pixel.linha(img, punho - dir * 5.0, punho + dir * 3.0, 3.0, couro)
			Pixel.linha(img, punho + dir * 3.0, ponta_e, 3.4, aco)
			Pixel.linha(img, punho + dir * 4.0, ponta_e, 1.2, gume)
			Pixel.linha(img, punho + dir * 3.0 - lado_e * 5.0,
				punho + dir * 3.0 + lado_e * 5.0, 2.4, acento)
			Pixel.esfera(img, punho.x - dir.x * 5.0, punho.y - dir.y * 5.0, 2.4, 2.4, acento)
		"espada_curva":
			## Bill. Mesma família da longa, e ainda assim inconfundível: a
			## lâmina ARQUEIA. Três segmentos abrindo para o lado bastam — curva
			## em pixel art é uma questão de dois desvios, não de matemática.
			var lado_c := Vector2(dir.y, -dir.x)
			var a1 := punho + dir * 9.0 + lado_c * 1.5
			var a2 := punho + dir * 18.0 + lado_c * 4.5
			var a3 := punho + dir * 25.0 + lado_c * 9.5
			Pixel.linha(img, punho - dir * 5.0, punho + dir * 2.0, 3.0, couro)
			Pixel.linha(img, punho + dir * 2.0, a1, 3.2, aco)
			Pixel.linha(img, a1, a2, 3.0, aco)
			Pixel.linha(img, a2, a3, 2.4, aco.lightened(0.10))
			Pixel.linha(img, a1, a3, 1.2, gume)
			Pixel.esfera(img, punho.x, punho.y, 2.2, 2.2, acento)
		"lanca":
			## Lu. Haste longa que sai do quadro por cima e por baixo, com
			## ponta de folha. É a silhueta mais alta do elenco.
			var lado_l := Vector2(dir.y, -dir.x)
			var ponta_l := punho + dir * 34.0
			Pixel.linha(img, punho - dir * 12.0, ponta_l - dir * 6.0, 2.6, couro)
			Pixel.linha(img, ponta_l - dir * 8.0, ponta_l, 3.6, aco)
			Pixel.linha(img, ponta_l - dir * 7.0, ponta_l, 1.4, gume)
			Pixel.linha(img, ponta_l - dir * 8.0 - lado_l * 3.0,
				ponta_l - dir * 8.0 + lado_l * 3.0, 2.0, acento)
		"tridente":
			## Vicent. Mesma haste da lança, e aí as duas se separam de longe:
			## três pontas em vez de uma. Detalhe pequeno que muda a silhueta
			## inteira, que é como se faz elenco reconhecível em quarenta pixels.
			var lado_t := Vector2(dir.y, -dir.x)
			var base_t := punho + dir * 24.0
			Pixel.linha(img, punho - dir * 12.0, base_t, 2.6, couro)
			for k: float in [-1.0, 0.0, 1.0]:
				var pe: Vector2 = base_t + lado_t * (k * 5.0)
				Pixel.linha(img, pe, pe + dir * (9.0 if k == 0.0 else 7.0), 2.2, aco)
			Pixel.linha(img, base_t - lado_t * 5.0, base_t + lado_t * 5.0, 2.4, aco.darkened(0.12))
			Pixel.esfera(img, base_t.x, base_t.y, 2.2, 2.2, acento)
		"martelo":
			## Kobbin. O contrário da lança: cabo curto e cabeça ENORME. Toda a
			## massa concentrada na ponta — é o que faz a arma parecer pesada
			## parada, sem depender de animação nenhuma.
			var lado_m := Vector2(dir.y, -dir.x)
			var cabeca_m := punho + dir * 19.0
			Pixel.linha(img, punho - dir * 6.0, cabeca_m, 3.4, couro)
			Pixel.chapa(img, cabeca_m.x, cabeca_m.y, 6.5, 5.5, aco, 0.28)
			Pixel.chapa(img, cabeca_m.x + lado_m.x * 4.0, cabeca_m.y + lado_m.y * 4.0,
				3.0, 5.0, aco.lightened(0.14), 0.2)
			Pixel.linha(img, cabeca_m - lado_m * 6.5, cabeca_m + lado_m * 6.5, 2.0, gume)
			Pixel.esfera(img, punho.x, punho.y, 2.4, 2.4, acento)
		"foice":
			## Léo. Haste longa E lâmina em gancho na ponta, aberta para o lado.
			## Nenhuma outra arma do elenco tem massa longe do eixo assim.
			var lado_f := Vector2(dir.y, -dir.x)
			var topo_f := punho + dir * 28.0
			Pixel.linha(img, punho - dir * 10.0, topo_f, 2.8, couro.darkened(0.10))
			var g1 := topo_f + lado_f * 4.0
			var g2 := topo_f + lado_f * 11.0 - dir * 3.0
			var g3 := topo_f + lado_f * 13.0 - dir * 11.0
			Pixel.linha(img, topo_f, g1, 3.0, aco)
			Pixel.linha(img, g1, g2, 3.0, aco)
			Pixel.linha(img, g2, g3, 2.4, aco.lightened(0.12))
			Pixel.linha(img, g1, g3, 1.2, gume)
			Pixel.esfera(img, topo_f.x, topo_f.y, 2.4, 2.4, acento)
		"chicote":
			## Gabideus. A única arma MOLE do elenco: cai em degraus em vez de sair
			## reta. Como ela acompanha o ângulo da pose como todas as outras, o
			## açoite muda de forma a cada quadro do golpe sem custar desenho.
			var lado_w := Vector2(dir.y, -dir.x)
			Pixel.linha(img, punho - dir * 4.0, punho + dir * 5.0, 3.0, couro)
			var atual := punho + dir * 5.0
			for k in range(5):
				var passo := dir * 5.0 + lado_w * (2.5 if k % 2 == 0 else -2.5)
				var prox := atual + passo
				Pixel.linha(img, atual, prox, 2.4 - float(k) * 0.3, couro.lightened(0.20 + k * 0.05))
				atual = prox
			Pixel.esfera(img, atual.x, atual.y, 2.0, 2.0, acento)
		"livro":
			## Lucca. Também sem giro: livro de cabeça para baixo não lê como
			## livro. Aberto, com as duas páginas claras — é o único objeto branco
			## e retangular do elenco inteiro, e por isso se acha de longe.
			Pixel.chapa(img, x + 2.0, y + 3.0, 6.5, 5.0, couro.darkened(0.18), 0.15)
			Pixel.chapa(img, x - 1.0, y + 2.0, 4.5, 4.4, gume.lightened(0.30), 0.1)
			Pixel.chapa(img, x + 5.5, y + 2.0, 4.5, 4.4, gume.lightened(0.18), 0.1)
			Pixel.ret(img, int(x) + 1, int(y) - 3, 1, 11, couro.darkened(0.35))
			Pixel.esfera(img, x + 2.0, y - 5.0, 2.2, 2.2, acento)
		"punhos":
			## Sem arma: ataduras nas mãos. A ausência também é leitura.
			Pixel.esfera(img, x - 1.0, y + 8.0, 4.0, 4.0, acento)
			Pixel.ret(img, int(x) - 4, int(y) + 5, 8, 2, acento.lightened(0.2))
		"cajado_brasa", "cajado_luz", "cajado_torto":
			var alto := punho + dir * 24.0
			if tipo == "cajado_torto":
				## Nó no meio: o cajado do Raiz é galho, não bastão torneado.
				var meio := punho + dir * 12.0
				Pixel.linha(img, punho - dir * 6.0, meio, 3.0, couro)
				Pixel.linha(img, meio, alto + Vector2(2.0, 0.0), 3.0, couro.lightened(0.08))
				Pixel.esfera(img, meio.x + 2.0, meio.y, 2.4, 2.4, couro.darkened(0.2))
			else:
				Pixel.linha(img, punho - dir * 6.0, alto, 3.0, couro)
			## Pomo: a fonte de luz da build.
			Pixel.esfera(img, alto.x, alto.y, 4.2, 4.2, acento)
			Pixel.esfera(img, alto.x + 1.0, alto.y - 1.0, 2.0, 2.0, acento.lightened(0.45))
		## --- As doze equipáveis (ver `Armory`) ---------------------------------
		##
		## Estas são as armas que o JOGADOR põe na mão de quem quiser, e por isso
		## obedecem a uma regra a mais que as pessoais: duas armas do mesmo tipo
		## têm de se distinguir A QUARENTA PIXELS DE DISTÂNCIA. Espada de madeira
		## e espada de ferro não podem ser a mesma lâmina em outro tom — se fossem,
		## trocar de equipamento melhoraria os números sem mudar a tela, que é
		## exatamente o que o cliente pediu para não acontecer.
		##
		## O que separa cada par, em uma linha:
		##   madeira x ferro  -> COMPRIMENTO e guarda (curta e sem cruz; longa e
		##                       com cruz larga), mais a cor do gume
		##   arco x reforcado -> UMA curva contra DUAS (recurvo) e a flecha nocada
		##   cajados          -> ponta NUA contra pedra acesa com anéis
		##   machado x leve   -> cunha dupla e larga contra pá ÚNICA em cabo longo
		"espada_madeira":
			## A arma mais pobre do jogo, e tem de PARECER pobre. Nada de aço: a
			## lâmina inteira sai do couro clareado, o gume é só um risco mais
			## claro do mesmo marrom, e a guarda é uma tira reta atravessada.
			var madeira := couro.lightened(0.26)
			var lado_wd := Vector2(dir.y, -dir.x)
			var ponta_wd := punho + dir * 20.0
			Pixel.linha(img, punho - dir * 4.0, punho + dir * 2.0, 3.0, couro.darkened(0.22))
			Pixel.linha(img, punho + dir * 2.0, ponta_wd, 3.6, madeira)
			Pixel.linha(img, punho + dir * 3.0, ponta_wd - dir * 1.0, 1.2, madeira.lightened(0.22))
			Pixel.linha(img, punho + dir * 2.0 - lado_wd * 3.5,
				punho + dir * 2.0 + lado_wd * 3.5, 2.0, couro.darkened(0.30))
			Pixel.esfera(img, punho.x - dir.x * 4.0, punho.y - dir.y * 4.0, 2.0, 2.0,
				couro.darkened(0.30))
		"espada_ferro":
			## O meio-termo, e a arma mais neutra do arsenal. Lâmina de aço de 25,
			## guarda em cruz LARGA (é o que a separa da de madeira de longe) e
			## pomo quadrado. Nada de curva, nada de brilho extra: quem quiser
			## personalidade equipa outra coisa.
			var lado_fe := Vector2(dir.y, -dir.x)
			var ponta_fe := punho + dir * 25.0
			Pixel.linha(img, punho - dir * 5.0, punho + dir * 3.0, 3.0, couro)
			Pixel.linha(img, punho + dir * 3.0, ponta_fe, 3.4, aco)
			Pixel.linha(img, punho + dir * 4.0, ponta_fe, 1.2, gume)
			Pixel.linha(img, punho + dir * 3.0 - lado_fe * 6.0,
				punho + dir * 3.0 + lado_fe * 6.0, 2.4, aco.darkened(0.18))
			Pixel.chapa(img, punho.x - dir.x * 5.0, punho.y - dir.y * 5.0, 2.6, 2.6,
				acento, 0.0)
		"adaga":
			## UMA lâmina, e aí está a diferença para o par de adagas do Reger:
			## mão vazia do outro lado. Curta (14), fina e com o gume mais claro
			## do arsenal — é uma arma que se lê pelo brilho, não pelo tamanho.
			var lado_ad := Vector2(dir.y, -dir.x)
			var ponta_ad := punho + dir * 14.0
			Pixel.linha(img, punho - dir * 4.0, punho + dir * 1.0, 2.6, couro)
			Pixel.linha(img, punho + dir * 1.0, ponta_ad, 2.6, aco)
			Pixel.linha(img, punho + dir * 2.0, ponta_ad, 1.0, gume.lightened(0.20))
			Pixel.linha(img, punho + dir * 1.0 - lado_ad * 3.0,
				punho + dir * 1.0 + lado_ad * 3.0, 2.0, acento)
			Pixel.esfera(img, punho.x - dir.x * 4.0, punho.y - dir.y * 4.0, 1.8, 1.8,
				acento.darkened(0.15))
		"arco", "arco_simples", "arco_reforcado":
			## Arco NÃO gira com a pose, fica de pé ao lado do corpo. A corda
			## vertical é o que fecha a leitura — sem ela o desenho vira foice.
			##
			## O reforçado se separa do simples por TRÊS coisas somadas, porque uma
			## só não basta em quarenta pixels: barriga mais funda, pontas recurvas
			## viradas para FORA (a silhueta em S do arco composto) e uma flecha
			## nocada, que nenhum outro objeto do jogo tem.
			## O braço do arco é desenhado em SEGMENTOS LIGADOS, e não pixel a
			## pixel.
			##
			## A versão anterior punha treze pontos ao longo da curva com
			## `Pixel.px`. No jogo, a quarenta pixels, passava; na folha de
			## contato ampliada ficou evidente que aquilo não é um arco — é uma
			## fieira de pontos soltos, que lê como corrente de bicicleta. Curva
			## em pixel art é feita de poucos segmentos retos ligados, e não de
			## muitos pontos amostrados.
			var forte := tipo == "arco_reforcado"
			var barriga := 10.0 if forte else 8.0
			var madeira_arco := couro.lightened(0.24) if forte else couro.lightened(0.14)
			var grosso := 2.6 if forte else 2.0
			var corda := x + 8.0
			## Sete pontos, seis segmentos. As duas pontas do recurvo saem para
			## FORA da corda, e é isso que transforma o C num S — a silhueta do
			## arco composto, e a única coisa que separa os dois de longe.
			var pontos: Array[Vector2] = []
			for k in range(7):
				var t := float(k) / 6.0
				var ay := y - 16.0 + t * 32.0
				var ax := corda - sin(t * PI) * barriga
				if forte and (k == 0 or k == 6):
					ax = corda + 3.0
				pontos.append(Vector2(ax, ay))
			for k in range(6):
				Pixel.linha(img, pontos[k], pontos[k + 1], grosso, madeira_arco)
			if forte:
				## Laminação de chifre: uma segunda linha mais clara colada por
				## dentro. É o que diz "composto" sem precisar de mais silhueta.
				for k in range(6):
					Pixel.linha(img, pontos[k] + Vector2(1.6, 0.0),
						pontos[k + 1] + Vector2(1.6, 0.0), 1.0, gume.darkened(0.06))
			## O punho, no meio: bloco escuro atravessando a madeira. Sem ele o
			## arco parece flutuar ao lado do corpo em vez de estar segurado.
			Pixel.chapa(img, corda - barriga + 0.5, y, 2.6, 4.0, couro.darkened(0.28), 0.0)
			## A corda, reta e clara — sem ela o desenho é uma foice.
			Pixel.linha(img, Vector2(corda, y - 16.0), Vector2(corda, y + 16.0),
				1.0, gume.lightened(0.20))
			if forte:
				## A flecha nocada. Nenhum outro objeto do jogo tem uma, e ela sai
				## para a frente do corpo — sobra da silhueta e se conta de longe.
				Pixel.linha(img, Vector2(corda - 2.0, y), Vector2(corda + 13.0, y),
					1.6, couro.lightened(0.10))
				Pixel.linha(img, Vector2(corda + 9.0, y - 3.0),
					Vector2(corda + 14.0, y), 1.6, aco)
				Pixel.linha(img, Vector2(corda + 9.0, y + 3.0),
					Vector2(corda + 14.0, y), 1.6, aco)
			Pixel.esfera(img, corda - barriga + 0.5, y, 1.8, 2.4, acento)
		"violao":
			## Thauan: violão pequeno de sprite, com caixa em oito, braço comprido
			## e cordas claras. Precisa ler como instrumento, não como escudo.
			var centro_v := punho + Vector2(-3.0, 7.0)
			var braco_v := centro_v + Vector2(5.0, -29.0)
			var boca_v := centro_v + Vector2(0.5, -1.0)
			Pixel.esfera(img, centro_v.x - 2.5, centro_v.y + 4.0, 7.0, 8.0,
				couro.lightened(0.14))
			Pixel.esfera(img, centro_v.x + 1.5, centro_v.y - 5.0, 5.8, 6.4,
				couro.lightened(0.22))
			Pixel.esfera(img, boca_v.x, boca_v.y, 2.5, 2.5, couro.darkened(0.42))
			Pixel.linha(img, centro_v + Vector2(2.0, -8.0), braco_v, 3.2,
				couro.darkened(0.08))
			Pixel.linha(img, braco_v + Vector2(-5.0, -1.0), braco_v + Vector2(5.0, 1.0),
				2.4, couro.darkened(0.18))
			for s in range(3):
				var off := -1.5 + float(s) * 1.5
				Pixel.linha(img, centro_v + Vector2(off, 7.0), braco_v + Vector2(off * 0.4, 0.0),
					0.8, gume.lightened(0.12))
			Pixel.chapa(img, centro_v.x - 0.5, centro_v.y + 9.0, 6.0, 2.0,
				acento.darkened(0.08), 0.0)
		"pistola", "pistola_sucata":
			## Arma de fogo curta: cano reto, cabo escuro e um ponto de brilho
			## quente na boca. Precisa ler diferente da adaga em tamanho pequeno.
			var lado_p := Vector2(dir.y, -dir.x)
			var cano_p := punho + dir * 19.0
			var sucata := tipo == "pistola_sucata"
			var metal_p := aco.darkened(0.18) if sucata else aco.lightened(0.06)
			var cabo_p := punho - dir * 5.0 + lado_p * 6.0
			var boca_p := cano_p + dir * 2.0
			Pixel.linha(img, punho - lado_p * 1.5, cano_p - lado_p * 1.5, 4.2,
				metal_p.darkened(0.30))
			Pixel.linha(img, punho, cano_p, 3.0, metal_p)
			Pixel.linha(img, punho + lado_p * 1.8, cano_p + lado_p * 1.8, 1.0,
				gume.lightened(0.12))
			Pixel.linha(img, punho - dir * 2.0, cabo_p, 4.0, couro.darkened(0.20))
			Pixel.linha(img, punho - dir * 1.0 + lado_p * 2.4,
				punho - dir * 4.0 + lado_p * 5.2, 1.0, gume.darkened(0.22))
			Pixel.chapa(img, punho.x - dir.x * 1.0, punho.y - dir.y * 1.0,
				4.4, 2.8, acento.darkened(0.20), 0.0)
			Pixel.esfera(img, boca_p.x, boca_p.y, 2.2, 1.8,
				acento.lightened(0.25) if sucata else Color(1.0, 0.78, 0.28))
		"rifle", "carabina_ferro":
			## Rifle/carabina: a silhueta longa é a leitura. Cano claro para a
			## frente, coronha marrom para trás e uma mira de um pixel por cima.
			var lado_r := Vector2(dir.y, -dir.x)
			var longo := tipo == "rifle"
			var cano_r := punho + dir * (34.0 if longo else 27.0)
			var coronha := punho - dir * (12.0 if longo else 9.0) - lado_r * 3.5
			var metal_r := aco.lightened(0.03) if longo else aco.darkened(0.10)
			Pixel.linha(img, punho - dir * 4.0 - lado_r * 1.4,
				cano_r - lado_r * 1.4, 4.2, metal_r.darkened(0.32))
			Pixel.linha(img, punho - dir * 3.0, cano_r, 3.0, metal_r)
			Pixel.linha(img, punho + lado_r * 1.8, cano_r + lado_r * 1.8, 1.0,
				gume.lightened(0.10))
			Pixel.linha(img, punho - dir * 2.0, coronha, 5.0, couro.lightened(0.08))
			Pixel.chapa(img, coronha.x - lado_r.x * 1.0, coronha.y - lado_r.y * 1.0,
				5.4, 3.4, couro.darkened(0.16), 0.0)
			Pixel.chapa(img, punho.x + lado_r.x * 2.5, punho.y + lado_r.y * 2.5,
				5.2, 2.8, acento.darkened(0.18), 0.0)
			Pixel.esfera(img, cano_r.x + dir.x * 1.4, cano_r.y + dir.y * 1.4,
				2.0, 1.8, Color(1.0, 0.72, 0.22))
			Pixel.linha(img, punho + dir * 10.0 - lado_r * 1.6,
				punho + dir * 10.0 - lado_r * 6.0, 1.2, gume)
			if longo:
				Pixel.linha(img, punho + dir * 19.0 - lado_r * 1.6,
					punho + dir * 19.0 - lado_r * 5.4, 1.0, gume.darkened(0.08))
		"cajado_aprendiz":
			## Bastão NU: sem pedra, sem anéis, com a ponta só lascada em dois.
			## A ausência é a leitura — quem olha o tabuleiro e não vê luz na
			## ponta sabe que aquele conjurador ainda não tem nada.
			var alto_ap := punho + dir * 23.0
			var lado_ap := Vector2(dir.y, -dir.x)
			Pixel.linha(img, punho - dir * 7.0, alto_ap, 2.8, couro)
			Pixel.linha(img, punho - dir * 7.0, alto_ap, 1.0, couro.lightened(0.18))
			Pixel.linha(img, alto_ap, alto_ap + dir * 4.0 - lado_ap * 2.5, 2.0,
				couro.lightened(0.10))
			Pixel.linha(img, alto_ap, alto_ap + dir * 4.0 + lado_ap * 2.5, 2.0,
				couro.lightened(0.10))
		"cajado_runico":
			## O oposto do de aprendiz: pedra acesa no alto, halo em volta e três
			## anéis de metal descendo pelo bastão. É o objeto mais claro do
			## arsenal e o único com halo — acha-se de longe.
			var alto_ru := punho + dir * 24.0
			var lado_ru := Vector2(dir.y, -dir.x)
			## Haste GROSSA e clara. Com três pixels escuros ela sumia dentro do
			## corpo e sobrava a pedra flutuando: o desenho lia como pirulito.
			Pixel.linha(img, punho - dir * 6.0, alto_ru, 3.4, couro.lightened(0.14))
			Pixel.linha(img, punho - dir * 6.0, alto_ru, 1.2, couro.lightened(0.34))
			## Anéis CURTOS e grossos, colados à haste. Compridos e finos, eles se
			## soltavam do bastão e viravam três riscos brancos no ar.
			for k in range(3):
				var anel: Vector2 = punho + dir * (7.0 + float(k) * 5.0)
				Pixel.linha(img, anel - lado_ru * 2.2, anel + lado_ru * 2.2, 2.2, aco)
			## A pedra: aro escuro por fora e miolo aceso. O aro é obrigatório —
			## sem ele a pedra encosta na haste clara e as duas viram uma massa só.
			Pixel.esfera(img, alto_ru.x, alto_ru.y, 5.6, 5.6, couro.darkened(0.40))
			Pixel.esfera(img, alto_ru.x, alto_ru.y, 4.0, 4.0, acento)
			Pixel.esfera(img, alto_ru.x + 1.2, alto_ru.y - 1.2, 1.8, 1.8,
				acento.lightened(0.55))
		"lanca_curta":
			## A lança da Lu sai do quadro por cima e por baixo; esta cabe
			## inteira dentro dele. Mesma ponta de folha, metade da haste — a
			## silhueta diz na hora que é a irmã pequena, e não outra arma.
			var lado_lc := Vector2(dir.y, -dir.x)
			var ponta_lc := punho + dir * 22.0
			Pixel.linha(img, punho - dir * 5.0, ponta_lc - dir * 6.0, 2.6, couro)
			Pixel.linha(img, ponta_lc - dir * 7.0, ponta_lc, 3.4, aco)
			Pixel.linha(img, ponta_lc - dir * 6.0, ponta_lc, 1.4, gume)
			Pixel.linha(img, ponta_lc - dir * 7.0 - lado_lc * 2.6,
				ponta_lc - dir * 7.0 + lado_lc * 2.6, 2.0, acento)
		"machado_leve":
			## Uma pá só, em cabo LONGO. O machado pesado tem duas chapas e cabo
			## curto; este tem massa pequena longe da mão. São silhuetas opostas
			## e por isso não se confundem, mesmo sendo a mesma família.
			var lado_ml := Vector2(dir.y, -dir.x)
			var cabeca_ml := punho + dir * 22.0
			Pixel.linha(img, punho - dir * 6.0, cabeca_ml, 2.4, couro)
			## A pá: uma só, aberta para um lado, com o gume marcado na borda de
			## fora. Cresceu de 3,4 para 4,2 de largura depois da folha de
			## contato — no tamanho antigo ela lia como um nó branco no cabo, e
			## "machado" e "bastão com coisa na ponta" ficavam iguais.
			Pixel.chapa(img, cabeca_ml.x + lado_ml.x * 3.2, cabeca_ml.y + lado_ml.y * 3.2,
				4.2, 5.6, aco, 0.30)
			Pixel.linha(img, cabeca_ml + lado_ml * 6.4 - dir * 5.0,
				cabeca_ml + lado_ml * 6.4 + dir * 5.0, 2.0, gume)
			Pixel.esfera(img, punho.x - dir.x * 6.0, punho.y - dir.y * 6.0, 1.8, 1.8,
				acento)
		"martelo_simples":
			## Cabeça QUADRADA de madeira cintada, e não o bloco de aço do martelo
			## do Kobbin. É ferramenta virada arma, e o desenho tem de dizer isso:
			## marrom com duas cintas de metal, sem gume nenhum.
			var lado_ms := Vector2(dir.y, -dir.x)
			var cabeca_ms := punho + dir * 18.0
			Pixel.linha(img, punho - dir * 5.0, cabeca_ms, 3.0, couro)
			## Cabeça GRANDE. Com cinco por quatro ela lia como um nó no cabo, e
			## as duas cintas viravam dois riscos soltos. O que faz um martelo
			## parecer martelo parado é massa concentrada na ponta, e massa
			## pequena demais não é massa.
			Pixel.chapa(img, cabeca_ms.x, cabeca_ms.y, 7.0, 5.4,
				couro.lightened(0.22), 0.0)
			Pixel.chapa(img, cabeca_ms.x + lado_ms.x * 3.0,
				cabeca_ms.y + lado_ms.y * 3.0, 3.0, 5.0, couro.lightened(0.36), 0.0)
			## As duas cintas de metal, coladas nas bordas da cabeça: é o único
			## metal desta arma, e o que diz que é ferramenta de oficina.
			Pixel.linha(img, cabeca_ms - lado_ms * 6.6 - dir * 3.4,
				cabeca_ms + lado_ms * 6.6 - dir * 3.4, 1.8, aco)
			Pixel.linha(img, cabeca_ms - lado_ms * 6.6 + dir * 3.4,
				cabeca_ms + lado_ms * 6.6 + dir * 3.4, 1.8, aco)
		"fio_de_aurethis":
			## A rara. Vidro de rio, e não metal: a lâmina é a coisa mais CLARA do
			## sprite inteiro, com um halo em volta e dois estilhaços soltos
			## acompanhando. Nenhuma outra arma do jogo tem pedaço flutuante — é
			## de propósito, porque uma arma rara que parece comum não é prêmio.
			var vidro := Color(0.82, 0.95, 1.00)
			var lado_fa := Vector2(dir.y, -dir.x)
			var ponta_fa := punho + dir * 27.0
			Pixel.linha(img, punho - dir * 5.0, punho + dir * 2.0, 3.0, couro.darkened(0.18))
			## Halo: a mesma lâmina mais grossa e escura por baixo. Dois traços
			## fazem o brilho sem precisar de canal alfa — o corte de alfa do
			## Sprite3D é duro, então meio-tom aqui não existiria mesmo.
			Pixel.linha(img, punho + dir * 2.0, ponta_fa, 5.0, vidro.darkened(0.45))
			Pixel.linha(img, punho + dir * 2.0, ponta_fa, 3.0, vidro)
			Pixel.linha(img, punho + dir * 3.0, ponta_fa, 1.2, Color(1.0, 1.0, 1.0))
			Pixel.linha(img, punho + dir * 2.0 - lado_fa * 5.0,
				punho + dir * 2.0 + lado_fa * 5.0, 2.2, acento)
			Pixel.esfera(img, punho.x - dir.x * 5.0, punho.y - dir.y * 5.0, 2.2, 2.2,
				acento.lightened(0.30))
			## Os dois estilhaços. Ficam FORA do eixo da lâmina para sobrarem da
			## silhueta; presos ao eixo, virariam serrilha do desenho.
			var meio_fa := punho + dir * 15.0
			Pixel.esfera(img, meio_fa.x + lado_fa.x * 6.0, meio_fa.y + lado_fa.y * 6.0,
				1.6, 1.6, vidro)
			Pixel.esfera(img, ponta_fa.x - lado_fa.x * 5.0, ponta_fa.y - lado_fa.y * 5.0,
				1.4, 1.4, vidro.lightened(0.20))
		## --- As quatro lâminas da folha dos heróis -----------------------------
		##
		## Cinco personagens tinham arma que a folha desenhada não mostra em
		## ninguém — martelo, tridente, machado, foice e harpa — e receberam
		## corpos de espadachim. Casar a identidade com o desenho exigia dar
		## uma lâmina a cada um, e a regra do cliente é que as dezesseis armas
		## pessoais sejam TODAS diferentes: repetir "espada longa" em dois
		## é reprovado por teste, e com razão.
		##
		## Então são quatro lâminas novas, e cada uma se separa das outras por
		## UMA coisa que se conta de longe: a curva, a espessura, o punho ou
		## a cor do gume. Quatro espadas retas em quatro tons não resolveriam
		## nada — seriam a mesma arma quatro vezes.
		"sabre":
			## Vicent. Fio ÚNICO: o dorso é grosso e escuro, o gume é uma linha
			## clara só de um lado. É o que separa um sabre de uma espada reta a
			## quarenta pixels, e vale mais que a curva, que é sutil demais.
			var lado_sb := Vector2(dir.y, -dir.x)
			var meio_sb := punho + dir * 14.0 + lado_sb * 2.0
			var ponta_sb := punho + dir * 26.0 + lado_sb * 6.0
			Pixel.linha(img, punho - dir * 5.0, punho + dir * 2.0, 3.0, couro)
			Pixel.linha(img, punho + dir * 2.0, meio_sb, 3.4, aco.darkened(0.18))
			Pixel.linha(img, meio_sb, ponta_sb, 3.0, aco.darkened(0.18))
			## O gume, deslocado para o lado de fora da curva.
			Pixel.linha(img, punho + dir * 3.0 + lado_sb * 1.4, ponta_sb, 1.2, gume)
			## Guarda em concha: meia argola cobrindo os dedos.
			Pixel.linha(img, punho + dir * 2.0 - lado_sb * 2.0,
				punho - dir * 3.0 - lado_sb * 3.0, 2.0, acento)
			Pixel.esfera(img, punho.x, punho.y, 2.0, 2.0, acento)
		"rapieira":
			## Bradesco. A lâmina mais FINA e mais COMPRIDA do elenco: trinta e dois
			## de comprimento por dois de espessura. Nenhuma outra arma tem essa
			## proporção, e é só por ela que se reconhece uma arma de estocada.
			var lado_rp := Vector2(dir.y, -dir.x)
			var ponta_rp := punho + dir * 32.0
			Pixel.linha(img, punho - dir * 5.0, punho + dir * 1.0, 2.6, couro)
			Pixel.linha(img, punho + dir * 1.0, ponta_rp, 2.0, aco)
			Pixel.linha(img, punho + dir * 2.0, ponta_rp, 1.0, gume)
			## Copo: um anél fechado em volta da mão, e não uma cruz. É o segundo
			## sinal, para ela não virar uma vareta quando a pose a deixa de perfil.
			Pixel.esfera(img, punho.x + dir.x, punho.y + dir.y, 3.6, 3.6, acento.darkened(0.25))
			Pixel.esfera(img, punho.x + dir.x, punho.y + dir.y, 2.0, 2.0, couro)
			Pixel.linha(img, punho - dir * 5.0 - lado_rp * 1.5,
				punho - dir * 5.0 + lado_rp * 1.5, 2.0, acento)
		"florete":
			## MV. Mesma família da rapieira e ainda assim inconfundível: mais
			## curta, e com uma FITA presa ao punho que cai em ondas. Ela era a
			## bardo do elenco; a fita é o que sobrou disso, e é a única coisa mole
			## do arsenal inteiro depois do chicote da Gabideus.
			var lado_fl := Vector2(dir.y, -dir.x)
			var ponta_fl := punho + dir * 24.0
			Pixel.linha(img, punho - dir * 4.0, punho + dir * 1.0, 2.4, couro)
			Pixel.linha(img, punho + dir * 1.0, ponta_fl, 2.0, aco)
			Pixel.linha(img, punho + dir * 2.0, ponta_fl, 1.0, gume)
			## Guarda em sino.
			Pixel.esfera(img, punho.x + dir.x * 2.0, punho.y + dir.y * 2.0, 3.2, 2.2, acento)
			## A fita: três degraus caindo do punho, alternando de lado. Como ela
			## acompanha o ângulo da pose, muda de forma a cada quadro do golpe sem
			## custar desenho nenhum.
			var fita := punho - dir * 3.0
			for k in range(3):
				var prox: Vector2 = fita - dir * 4.0 + lado_fl * (2.5 if k % 2 == 0 else -2.5)
				Pixel.linha(img, fita, prox, 2.0 - float(k) * 0.4,
					acento.lightened(0.12 + k * 0.10))
				fita = prox
		"lamina_negra":
			## Léo. A única lâmina ESCURA do elenco, com o gume vermelho. Todas as
			## outras armas do jogo obedecem à regra de serem a coisa mais clara do
			## sprite; esta é a exceção, e funciona pelo motivo contrário — ela é a
			## única coisa mais ESCURA que o corpo, e por isso também salta.
			var lado_ln := Vector2(dir.y, -dir.x)
			var ponta_ln := punho + dir * 28.0
			var negro := couro.darkened(0.55)
			Pixel.linha(img, punho - dir * 5.0, punho + dir * 3.0, 3.0, negro)
			Pixel.linha(img, punho + dir * 3.0, ponta_ln, 3.6, negro.lightened(0.10))
			Pixel.linha(img, punho + dir * 4.0 + lado_ln * 1.2, ponta_ln, 1.4,
				Color(0.86, 0.20, 0.22))
			## Guarda em gancho, virada para baixo: nenhuma outra guarda do elenco
			## aponta para trás.
			Pixel.linha(img, punho + dir * 3.0 - lado_ln * 5.0,
				punho + dir * 3.0 + lado_ln * 5.0, 2.2, negro)
			Pixel.linha(img, punho + dir * 3.0 - lado_ln * 5.0,
				punho - dir * 1.0 - lado_ln * 5.0, 2.0, negro)
			Pixel.esfera(img, punho.x - dir.x * 5.0, punho.y - dir.y * 5.0, 2.2, 2.2,
				Color(0.72, 0.18, 0.20))
		"harpa":
			## Coluna reta mais moldura em arco: e o arco que faz reconhecer o
			## instrumento. Retangulo com riscas dentro lia como grade.
			var topo_h := punho + dir * 15.0
			Pixel.linha(img, punho, topo_h, 3.0, couro)
			for i in range(9):
				var t := float(i) / 8.0
				var arco: Vector2 = punho.lerp(topo_h, t) + Vector2(sin(t * PI) * 8.0, 0.0)
				Pixel.esfera(img, arco.x, arco.y, 1.6, 1.6, couro.lightened(0.14))
			for i in range(4):
				var t2 := 0.25 + float(i) * 0.16
				var de: Vector2 = punho.lerp(topo_h, t2)
				Pixel.linha(img, de, de + Vector2(sin(t2 * PI) * 7.0, 0.0), 1.0, acento)
		_:
			pass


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

static func _busto(img: Image, u: TacticalUnit) -> void:
	var p: Dictionary = PALETAS.get(u.palette_key, PALETAS["aco"])
	var v := u.visual_seed
	var pele: Color = (p["pele"] as Color).lightened(((v % 5) - 2) * 0.045)
	var cabelo: Color = (p["cabelo"] as Color).lightened(float((v / 5) % 4) * 0.05)
	var cx := 24.0

	## Ombros e gola primeiro; a cabeça entra por cima.
	if bool(p.get("capa", false)):
		Pixel.tronco(img, cx, 32, 47, 15.0, 22.0, p["manto"], -0.2)
	Pixel.tronco(img, cx, 34, 47, 11.0, 17.0, p["roupa"])
	## Os mesmos detalhes que o corpo ganhou, para retrato e boneco lerem como
	## a MESMA pessoa: ombreira, bandoleira e gola. Sem isso o retrato fica
	## sendo de um personagem parecido, e não daquele que está em campo.
	## Mesmo par de campo: adereço da PESSOA, resto da build. O retrato
	## aparece no HUD, na preparação e no acampamento — se ele não
	## distinguisse as pessoas, o jogador escolheria quem entra em campo
	## olhando dezesseis miniaturas idênticas.
	var chapeu_usado := u.adereco if u.adereco != "" else String(p["chapeu"])
	var blindado: bool = chapeu_usado in [
		"elmo_crista", "elmo_fechado", "elmo_alado", "elmo_de_barra"]
	var cor_ombreira: Color = p["metal"] if blindado else (p["roupa"] as Color).lightened(0.12)
	for lado: float in [-1.0, 1.0]:
		Pixel.chapa(img, cx + 15.0 * lado, 40.0, 7.0, 5.5,
			cor_ombreira.darkened(0.10) if lado < 0.0 else cor_ombreira)
	## Bandoleira: a mesma diagonal do sprite de campo.
	Pixel.linha(img, Vector2(cx - 10, 36.0), Vector2(cx + 8, 47.0), 4.0,
		(p["couro"] as Color).darkened(0.16))
	Pixel.ret(img, 6, 38, 36, 3, p["acento"])
	Pixel.ret(img, 6, 38, 36, 1, (p["acento"] as Color).lightened(0.3))
	## Gola alta fechando o pescoço, como no corpo.
	Pixel.chapa(img, cx, 35.0, 9.0, 3.2,
		(p["metal"] if blindado else p["acento"] as Color).darkened(0.10))

	## Rosto em escala de retrato: os mesmos traços do campo, com espaço para
	## expressão. Manter a mesma anatomia é o que faz o retrato e o boneco
	## parecerem a mesma pessoa.
	Pixel.esfera(img, cx, 22.0, 13.5, 14.5, pele)
	Pixel.esfera(img, cx - 13.5, 23.0, 2.6, 3.4, pele.darkened(0.06))
	Pixel.esfera(img, cx + 13.5, 23.0, 2.6, 3.4, pele.lightened(0.05))
	Pixel.esfera(img, cx, 16.5, 13.8, 10.5, cabelo)
	Pixel.ret(img, 10, 17, 5, 9, cabelo.darkened(0.08))
	Pixel.ret(img, 33, 17, 5, 7, cabelo.darkened(0.04))

	Pixel.ret(img, 15, 23, 6, 5, Color(0.98, 0.98, 1.0))
	Pixel.ret(img, 27, 23, 6, 5, Color(0.98, 0.98, 1.0))
	Pixel.ret(img, 17, 24, 3, 4, Pixel.CONTORNO)
	Pixel.ret(img, 29, 24, 3, 4, Pixel.CONTORNO)
	Pixel.px(img, 17, 24, Color(0.86, 0.93, 1.0))
	Pixel.px(img, 29, 24, Color(0.86, 0.93, 1.0))
	Pixel.ret(img, 15, 20, 6, 2, cabelo.darkened(0.25))
	Pixel.ret(img, 27, 20, 6, 2, cabelo.darkened(0.25))
	Pixel.ret(img, 22, 32, 4, 1, pele.darkened(0.32))

	_adereco_retrato(img, cx, chapeu_usado, p)


static func _adereco_retrato(img: Image, cx: float, tipo: String, p: Dictionary) -> void:
	var metal: Color = p["metal"]
	var acento: Color = p["acento"]
	var manto: Color = p["manto"]
	match tipo:
		"elmo_crista":
			Pixel.esfera(img, cx, 15.0, 14.0, 9.5, metal)
			Pixel.ret(img, 9, 17, 30, 2, metal.darkened(0.22))
			for i in range(11):
				var h := 9 - absi(i - 5)
				Pixel.ret(img, int(cx) - 5 + i, 5 - h + 1, 1, h + 3, acento)
		"elmo_fechado":
			Pixel.esfera(img, cx, 20.0, 14.0, 13.5, metal)
			Pixel.ret(img, 11, 23, 8, 3, Pixel.CONTORNO)
			Pixel.ret(img, 29, 23, 8, 3, Pixel.CONTORNO)
			## Brilho dos olhos dentro do visor. Sem isso o retrato do Baluarte
			## era so um capacete, e o jogador nao lembrava de ninguem.
			Pixel.ret(img, 13, 24, 3, 2, Color(0.72, 0.88, 0.98))
			Pixel.ret(img, 32, 24, 3, 2, Color(0.72, 0.88, 0.98))
			Pixel.ret(img, 22, 18, 4, 12, metal.darkened(0.28))
		"capuz":
			Pixel.esfera(img, cx, 19.0, 16.0, 14.5, manto)
			Pixel.esfera(img, cx, 13.0, 13.0, 7.0, manto.darkened(0.35))
			## Dois pontos de luz sob o capuz: mesmo escondido, ha um olhar.
			Pixel.esfera(img, cx - 6.0, 24.0, 2.4, 2.0, (p["acento"] as Color).lightened(0.35))
			Pixel.esfera(img, cx + 6.0, 24.0, 2.4, 2.0, (p["acento"] as Color).lightened(0.35))
		"faixa":
			Pixel.ret(img, 9, 15, 30, 4, acento)
			Pixel.ret(img, 9, 15, 30, 1, acento.lightened(0.3))
		"chapeu_aba":
			Pixel.chapa(img, cx, 14.0, 23.0, 5.0, manto)
			Pixel.esfera(img, cx, 7.0, 10.0, 8.0, manto.lightened(0.06))
			Pixel.ret(img, 13, 11, 22, 3, acento)
		"diadema":
			Pixel.ret(img, 12, 13, 24, 3, metal)
			Pixel.esfera(img, cx, 10.0, 3.4, 3.4, acento)
		"galhada":
			Pixel.esfera(img, cx, 15.0, 13.8, 9.0, manto.darkened(0.10))
			for lado: float in [-1.0, 1.0]:
				var base := Vector2(cx + 9.0 * lado, 9.0)
				Pixel.linha(img, base, base + Vector2(6.0 * lado, -8.0), 2.5, (p["couro"] as Color).lightened(0.25))
				Pixel.linha(img, base + Vector2(3.0 * lado, -4.0), base + Vector2(10.0 * lado, -4.0), 2.5, (p["couro"] as Color).lightened(0.15))
		## --- Os oito adereços pessoais, na escala do retrato ---
		##
		## Redesenhados, e não ampliados: o retrato tem quarenta e oito pixels
		## e o boneco tem quarenta, então a mesma rotina em escalas diferentes
		## sai com espessura errada. É trabalho dobrado de propósito — o
		## retrato é o único lugar em que se vê o rosto de perto.
		"elmo_alado":
			Pixel.esfera(img, cx, 18.0, 14.5, 12.5, metal)
			Pixel.esfera(img, cx, 12.0, 12.0, 5.5, metal.lightened(0.14))
			for lado: float in [-1.0, 1.0]:
				var raiz := Vector2(cx + 13.0 * lado, 16.0)
				Pixel.linha(img, raiz, raiz + Vector2(9.0 * lado, -8.0), 3.2, acento)
				Pixel.linha(img, raiz + Vector2(2.0 * lado, 3.0),
					raiz + Vector2(10.0 * lado, -2.0), 2.6, acento.darkened(0.16))
			Pixel.ret(img, int(cx) - 2, 20, 4, 12, metal.darkened(0.26))
		"elmo_de_barra":
			Pixel.esfera(img, cx, 20.0, 14.5, 14.0, metal.darkened(0.08))
			Pixel.ret(img, int(cx) - 3, 12, 6, 20, metal.lightened(0.10))
			Pixel.ret(img, 11, 23, 8, 3, Pixel.CONTORNO)
			Pixel.ret(img, 29, 23, 8, 3, Pixel.CONTORNO)
			Pixel.ret(img, 13, 24, 3, 2, Color(0.70, 0.95, 0.85))
			Pixel.ret(img, 32, 24, 3, 2, Color(0.70, 0.95, 0.85))
		"chifres":
			Pixel.esfera(img, cx, 14.0, 13.8, 9.5, p["cabelo"])
			for lado: float in [-1.0, 1.0]:
				var base := Vector2(cx + 11.0 * lado, 11.0)
				Pixel.linha(img, base, base + Vector2(4.0 * lado, -8.0), 3.6, acento)
				Pixel.linha(img, base + Vector2(4.0 * lado, -8.0),
					base + Vector2(11.0 * lado, -12.0), 3.0, acento.lightened(0.22))
		"coroa_de_conchas":
			Pixel.esfera(img, cx, 14.0, 14.0, 9.5, p["cabelo"])
			Pixel.ret(img, 11, 11, 26, 3, metal)
			for k: float in [-9.0, 0.0, 9.0]:
				Pixel.esfera(img, cx + k, 6.5, 4.4, 4.0, acento)
				Pixel.esfera(img, cx + k, 5.5, 1.8, 1.8, acento.lightened(0.40))
		"veu_longo":
			Pixel.esfera(img, cx, 14.0, 13.6, 9.0, p["cabelo"])
			Pixel.chapa(img, cx, 10.0, 15.0, 4.4, manto)
			Pixel.chapa(img, cx - 15.0, 30.0, 4.4, 16.0, manto)
			Pixel.chapa(img, cx + 15.0, 30.0, 4.4, 16.0, manto.lightened(0.07))
			Pixel.esfera(img, cx, 7.0, 3.0, 3.0, acento)
		"oculos_redondos":
			Pixel.esfera(img, cx, 14.0, 13.8, 9.5, p["cabelo"])
			Pixel.chapa(img, cx - 4.0, 8.0, 7.0, 3.0, (p["cabelo"] as Color).lightened(0.16))
			for lado: float in [-1.0, 1.0]:
				Pixel.esfera(img, cx + 6.0 * lado, 25.0, 5.6, 5.4, acento)
				Pixel.esfera(img, cx + 6.0 * lado, 25.0, 3.6, 3.4, Color(0.98, 0.98, 1.0))
				Pixel.ret(img, int(cx) - 8 + (0 if lado < 0.0 else 11), 24, 3, 4, Pixel.CONTORNO)
			Pixel.ret(img, int(cx) - 1, 24, 2, 1, acento)
		"mascara_de_osso":
			Pixel.esfera(img, cx, 19.0, 16.0, 15.0, manto.darkened(0.16))
			Pixel.esfera(img, cx, 23.0, 11.5, 12.0, Color(0.88, 0.86, 0.78))
			Pixel.ret(img, int(cx) - 8, 21, 5, 5, Pixel.CONTORNO)
			Pixel.ret(img, int(cx) + 3, 21, 5, 5, Pixel.CONTORNO)
			for k in range(4):
				Pixel.ret(img, int(cx) - 6 + k * 4, 30, 3, 4, Color(0.70, 0.68, 0.60))
		"capuz_de_pele":
			Pixel.esfera(img, cx, 19.0, 15.5, 14.0, manto)
			for k in range(9):
				var ang := -PI * 0.5 + (float(k) / 8.0 - 0.5) * PI * 1.6
				Pixel.esfera(img, cx + cos(ang) * 16.5, 19.0 + sin(ang) * 15.0,
					4.4, 4.2, (p["couro"] as Color).lightened(0.28 + float(k % 2) * 0.10))
			Pixel.esfera(img, cx, 12.0, 12.0, 6.0, manto.darkened(0.34))
		"chapeu_pena":
			Pixel.chapa(img, cx, 13.0, 16.0, 4.4, manto)
			Pixel.esfera(img, cx, 7.0, 10.5, 6.5, manto.lightened(0.08))
			Pixel.ret(img, 13, 9, 22, 3, acento)
			Pixel.linha(img, Vector2(cx + 9, 6), Vector2(cx + 19, -4), 3.0, acento)
		_:
			pass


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
