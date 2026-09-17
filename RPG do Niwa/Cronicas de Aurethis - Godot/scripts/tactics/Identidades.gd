class_name Identidades
extends RefCounted

## Quem cada um dos dezesseis É, independentemente da build que o jogador
## escolher para ele.
##
## O sistema tinha uma lacuna que só apareceu quando o elenco cresceu: a build
## decidia TUDO — números, arma, chapéu, habilidade, paleta. Duas pessoas na
## mesma build eram o mesmo personagem com nome diferente, e trocar de build
## apagava a identidade de quem já estava em campo. O jogador pediu o oposto
## com todas as letras: cada um com arma própria, habilidade própria e um jeito
## de jogar próprio, **mesmo que eu faça uma build diferente para ele**.
##
## Então a divisão passou a ser:
##
##   * **build** — o que a pessoa FAZ nesta batalha: a curva de atributos, o
##     papel na formação, o alcance, a mobilidade. Isso o jogador troca.
##   * **identidade** (este arquivo) — quem ela É: a arma que empunha, o
##     adereço que a distingue de longe, a habilidade de assinatura que ela
##     sempre sabe, e um traço que muda o jeito de jogá-la. Isso não se troca.
##
## Três regras que este arquivo tem de respeitar, e que `ProgressionTests`
## cobra uma por uma:
##
##   1. **Nada se repete.** Arma, adereço, id de assinatura e traço são únicos
##      entre os dezesseis. Dois personagens iguais em qualquer um desses
##      campos é falha de teste, não questão de gosto.
##   2. **Todo traço muda um número visível.** Traço que não altera dano,
##      alcance, movimento, defesa, MP ou chance de crítico é enfeite, e
##      enfeite descrito como mecânica é mentira para quem joga.
##   3. **A assinatura entra na lista de habilidades ANTES das da rede**, e
##      nunca é substituída pela da build. É o que garante que o personagem
##      continue reconhecível numa build que não é a dele.

## --- Traços ------------------------------------------------------------------
##
## Os ids abaixo são consumidos em dois lugares: `UnitFactory` (o que mexe na
## ficha na hora de montar) e `TacticalCombat` (o que só se sabe no momento do
## golpe). Quem for acrescentar traço precisa escrever o efeito num dos dois —
## a tabela sozinha não faz nada.

const PRIMEIRO_SANGUE := "primeiro_sangue"
const PASSO_LEVE := "passo_leve"
const MURALHA := "muralha"
const CONTRAGOLPE := "contragolpe"
## Esquiva (Tico) substituiu Sombra Fiel em 12/09/2026. A Sombra Fiel era o
## critico de assassino do Reger, e ele virou mago branco; ninguem ficou com
## ela. O Longo Alcance passou do Tico para o Reger, e o monge ganhou o traco
## de quem luta colado: desviar. Mora em `TacticalCombat.chance_acerto`.
const ESQUIVA := "esquiva"
const LONGO_ALCANCE := "longo_alcance"
const MARE := "mare"
const ROCHA := "rocha"
## Conta Longa (Bradesko) substituiu Brasa Viva em 11/09/2026. O traco antigo
## trocava o elemento do ataque comum dele para brasa; com elementos fora do
## jogo — decisao do cliente, so as invocacoes do Lucca tem —, ele deixaria de
## mudar numero nenhum, e traco que nao muda numero e proibido pela regra 2
## deste arquivo. O novo diz a mesma classe por outro lado: o Aritmetico e o
## mais LENTO do jogo e o que ALCANCA mais longe.
const CONTA_LONGA := "conta_longa"
const CACADOR := "cacador"
const RAPINA := "rapina"
const CANTICO_FIRME := "cantico_firme"
const SORTE_DO_TOLO := "sorte_do_tolo"
const SEDE := "sede"
const VENTO := "vento"
## Corte Seguinte (Niwa) substituiu Gelo Eterno em 12/09/2026. O antigo cortava
## metade da resistencia elemental de quem resistia a magia dela — e desde a
## ADR-015 ninguem resiste a nada, entao ele nunca mudava numero nenhum. Pior:
## so valia para golpe MAGICO, e a Niwa virou samurai de ATQ 44 e MAT 23. O novo
## diz a classe pelo lado que ela tem: um corte que derruba traz o proximo mais
## cedo. Aprovado pelo cliente, que escolheu esta entre as opcoes.
const CORTE_SEGUINTE := "corte_seguinte"
## Braço de Boticário (Mirim) entrou em 13/09/2026 com o Alquimista que ocupou a
## vaga do Vicent. É o "arremessar itens" da classe de referência: o item da
## bolsa do grupo, na mão dele, alcança mais longe. O efeito mora no uso de item
## de `TacticsBattle`, e não em `UnitFactory`, porque item não é habilidade da
## ficha.
const ARREMESSO := "arremesso"


## --- Quem se LE como curandeiro --------------------------------------------

## Quem possui cura direta forte. Thauan e Healer de suporte, mas foi definido
## sem cura direta; por isso nao entra nesta lista apesar da categoria.
##
## A lista existe porque o criterio nao esta em numero nenhum da ficha: esta no
## desenho. Aberta a folha dos dezesseis lado a lado, dois saltam — `heroi_03`,
## de armadura branca e dourada com uma haste de cabeca alada, e `heroi_12`, de
## placa dourada e maos abertas, sem arma na mao. Os outros catorze empunham
## lamina, arco ou cajado de ataque.
##
## Isso vira REGRA, e nao gosto, porque o teste cobra os dois lados:
##
##   * quem esta aqui tem de ter cura de forca cheia na arvore (`poder >= 1.0`);
##   * e quem NAO esta aqui nao pode ter nenhuma.
##
## A segunda metade e a que importa. Cura espalhada por meia dezena de arvores
## faz o curandeiro deixar de ser uma escolha de formacao — e faz o desenho
## mentir, porque ai qualquer um cura e ninguem parece curar. As guardas e os
## escudos continuam sendo `tipo: "cura"` de forca baixa em varias arvores: isso
## e ANTEPARO, e nao remendo, e a diferenca esta no numero.
##
## Nomes, e nao classes: quem muda de build continua sendo quem e.
const CURANDEIROS := ["Reger"]

## Forca a partir da qual um `tipo: "cura"` conta como cura de verdade, e nao
## como guarda. Todo anteparo do jogo fica em 0,95 ou menos; toda cura, em 1,0
## ou mais. O vao entre os dois nao e coincidencia — e onde a regra mora.
const CURA_DE_VERDADE := 1.0


const HEROIS := {
	"Lu": {
		"arma": "espada_ferro", "adereco": "elmo_crista",
		"traco": PRIMEIRO_SANGUE, "traco_nome": "Primeiro Sangue",
		"traco_texto": "Bate 25% mais forte em quem ainda está com a vida cheia.",
		"assinatura": {
			"id": "furo_de_linha", "nome": "Furo de Linha", "elemento": Elements.FISICO,
			"descricao": "A lâmina entra pelo vão da formação e alcança quem está atrás.",
			"custo_mp": 7.0, "alcance_min": 1, "alcance_max": 2, "recarga": 1,
			"forma": "linha", "tamanho": 2, "alvo": "tile", "tipo": "fisico",
			"poder": 1.10, "fx": "corte", "cor": Color(0.86, 0.88, 0.94),
		},
	},
	"Bill": {
		"arma": "espada_curva", "adereco": "faixa",
		"traco": PASSO_LEVE, "traco_nome": "Passo Leve",
		"traco_texto": "Escombro, água e mato custam um passo só, como chão limpo.",
		"assinatura": {
			"id": "corte_de_passagem", "nome": "Corte de Passagem", "elemento": Elements.FISICO,
			"descricao": "Um talho dado de raspão, sem parar de andar.",
			"custo_mp": 5.0, "alcance_min": 1, "alcance_max": 1, "recarga": 0,
			"forma": "unico", "tamanho": 1, "alvo": "inimigo", "tipo": "fisico",
			"poder": 1.05, "fx": "corte", "cor": Color(0.80, 0.92, 0.86),
		},
	},
	"Kobbin": {
		"arma": "megafone", "adereco": "elmo_fechado",
		"traco": MURALHA, "traco_nome": "Muralha",
		"traco_texto": "Segurando a posição sem andar no turno, a defesa sobe 40%.",
		## A assinatura dele era um MARTELO, e a arma de identidade virou megafone
		## na passada de 11/09: um orador de praca que derrubava uma marreta.
		## Vira voz — e continua FISICA, que e o que o cliente pediu em
		## 12/09/2026: "o Kobbin estara dando ataque fisico porem usando o
		## megafone para isso, as habilidades dele sao da classe orador".
		##
		## A divisao que isso desenha, e que vale para ler o kit inteiro dele: o
		## que vem do MEGAFONE bate no corpo e usa ATQ; o que vem da RETORICA sao
		## as cinco falas da roda, que nao derrubam vida, empurram atributo. Aqui
		## e megafone, entao o sopro chacoalha quem esta perto e cobra da carne.
		##
		## O numero fica onde sempre esteve: 1,15 de fisico sobre ATQ 28. Trocou
		## a ficcao, e so. O alcance vai a 2 porque o sopro alcanca mais que o
		## braco, e PARA em 2 porque as tres casas sao das falas TREINADAS da
		## roda — o que vem de graca nao pode valer mais que o que se compra.
		"assinatura": {
			"id": "grito_de_praca", "nome": "Grito de Praça", "elemento": Elements.ECO,
			"descricao": "O sopro sai do megafone e bate na laje e no peito de quem estava perto.",
			"custo_mp": 9.0, "alcance_min": 1, "alcance_max": 2, "recarga": 2,
			"forma": "cruz", "tamanho": 1, "alvo": "tile", "tipo": "fisico",
			"poder": 1.15, "fx": "eco", "cor": Color(0.76, 0.72, 0.60),
		},
	},
	"Ronin": {
		"arma": "lanca", "adereco": "elmo_alado",
		"traco": VENTO, "traco_nome": "Vento",
		"traco_texto": "Anda uma casa a mais e não sofre penalidade por atacar de baixo.",
		"assinatura": {
			"id": "guarda_alta", "nome": "Guarda Alta", "elemento": Elements.FISICO,
			"descricao": "Espera o golpe vir e responde por cima dele.",
			"custo_mp": 8.0, "alcance_min": 1, "alcance_max": 1, "recarga": 1,
			"forma": "unico", "tamanho": 1, "alvo": "inimigo", "tipo": "fisico",
			"poder": 1.30, "fx": "corte", "cor": Color(0.92, 0.94, 1.00),
		},
	},
	"Reger": {
		"arma": "cajado_luz", "adereco": "capuz",
		"traco": LONGO_ALCANCE, "traco_nome": "Longo Alcance",
		"traco_texto": "Toda habilidade dele alcança uma casa a mais.",
		"assinatura": {
			## Era "Duas Luas", duas adagas pelas costas — assinatura de assassino
			## num White Mage. O cliente fechou em 12/09/2026: mago branco, e o
			## ÚNICO que cura. A assinatura vira a cura barata do dia a dia, com o
			## mesmo custo e a mesma recarga da antiga: não compete com a Cura da
			## roda (1,20), fica abaixo dela de propósito.
			"id": "duas_luas", "nome": "Prece Breve", "elemento": Elements.LUZ,
			"descricao": "Uma frase só, dita sem parar de andar, e a ferida de quem está perto fecha.",
			"custo_mp": 7.0, "alcance_min": 0, "alcance_max": 3, "recarga": 1,
			"forma": "unico", "tamanho": 1, "alvo": "aliado", "tipo": "cura",
			"poder": 1.10, "fx": "cura", "cor": Color(0.96, 0.92, 0.70),
		},
	},
	"Tico": {
		"arma": "punhos", "adereco": "chapeu_de_palha",
		"traco": ESQUIVA, "traco_nome": "Esquiva",
		"traco_texto": "Desvia de 15% dos golpes físicos que recebe.",
		"assinatura": {
			## Era "Toque Distante", uma CURA de 1,35 a quatro casas — mais cura que
			## a Cura do próprio Reger, de graça e desde o nível 1, num monge de
			## ATQ 43. O cliente fechou em 12/09/2026: monge por inteiro, e só o
			## Reger cura. Vira o soco que alcança uma casa além do braço, com o
			## mesmo custo e a mesma recarga. O poder cai para 1,25 porque passa a
			## sair do ATQ: 1,35 sobre ATQ 43 seria o golpe barato mais forte do
			## elenco.
			"id": "toque_distante", "nome": "Punho de Vento", "elemento": Elements.FISICO,
			"descricao": "O soco para no ar, e o vento dele segue até o alvo.",
			"custo_mp": 9.0, "alcance_min": 1, "alcance_max": 2, "recarga": 1,
			"forma": "unico", "tamanho": 1, "alvo": "inimigo", "tipo": "fisico",
			"poder": 1.25, "fx": "corte", "cor": Color(0.94, 0.88, 0.74),
		},
	},
	"Juka": {
		"arma": "rifle", "adereco": "elmo_de_barra",
		"traco": ROCHA, "traco_nome": "Rocha",
		"traco_texto": "Sofre 20% menos de todo dano físico.",
		"assinatura": {
			"id": "tiro_de_ruptura", "nome": "Tiro de Ruptura", "elemento": Elements.FISICO,
			"descricao": "Apoia o rifle no ombro e dispara contra a junta da armadura.",
			"custo_mp": 8.0, "alcance_min": 2, "alcance_max": 4, "recarga": 2,
			"forma": "unico", "tamanho": 1, "alvo": "inimigo", "tipo": "fisico",
			"poder": 1.20, "fx": "impacto", "cor": Color(0.72, 0.74, 0.78),
		},
	},
	"Bradesko": {
		"arma": "rapieira", "adereco": "chifres",
		"traco": CONTA_LONGA, "traco_nome": "Conta Longa",
		"traco_texto": "Anda um passo a menos, e todo cálculo alcança um passo a mais.",
		"assinatura": {
			"id": "corte_ardente", "nome": "Corte Ardente", "elemento": Elements.FISICO,
			"descricao": "O gume sai quente e o corte continua queimando.",
			"custo_mp": 8.0, "alcance_min": 1, "alcance_max": 1, "recarga": 1,
			"forma": "unico", "tamanho": 1, "alvo": "inimigo", "tipo": "fisico",
			"poder": 1.25, "fx": "chama", "cor": Color(1.00, 0.52, 0.22),
		},
	},
	"Thauan": {
		"arma": "violao", "adereco": "chapeu_pena",
		"traco": CACADOR, "traco_nome": "Caçador de Ecos",
		"traco_texto": "Bate 30% mais forte em quem já está abaixo de metade da vida, como um refrão final.",
		"assinatura": {
			"id": "acorde_medido", "nome": "Acorde Medido", "elemento": Elements.ECO,
			"descricao": "Dedilha uma nota seca que atravessa o campo e quebra a concentração do alvo.",
			"custo_mp": 6.0, "alcance_min": 2, "alcance_max": 4, "recarga": 1,
			"forma": "unico", "tamanho": 1, "alvo": "inimigo", "tipo": "magico",
			"poder": 1.15, "fx": "eco", "cor": Color(0.88, 0.78, 0.54),
		},
	},
	"Alan": {
		"arma": "pistola", "adereco": "chapeu_aba",
		"traco": RAPINA, "traco_nome": "Rapina",
		"traco_texto": "Recupera 12% do dano causado em MP.",
		"assinatura": {
			"id": "disparo_rapina", "nome": "Disparo Rapina", "elemento": Elements.BRASA,
			"descricao": "Um tiro curto que rouba calor do alvo e devolve fôlego ao atirador.",
			"custo_mp": 9.0, "alcance_min": 2, "alcance_max": 4, "recarga": 1,
			"forma": "unico", "tamanho": 1, "alvo": "inimigo", "tipo": "fisico",
			"poder": 1.10, "fx": "chama", "cor": Color(1.00, 0.62, 0.28),
		},
	},
	## A MV tinha o mesmo empilhamento do Léo, em escala menor: rótulo de
	## Cavaleira Sagrada (ADR-003) com ficção de bardo por baixo — "Nota
	## Sustentada", "uma nota só", elemento ECO, e um traço chamado "Cântico
	## Firme".
	##
	## Aqui a arte NÃO desempatou como desempatou no Léo: `mv_final` desenha um
	## florete, e a ficha já dizia florete. Os dois concordam, então a arma fica
	## e nada em `DIVERGENCIA_ACEITA` muda. O que discordava era só a ficção
	## sonora, e ela cede ao rótulo, que é decisão fechada do cliente.
	##
	## **O traço só tinha o NOME errado.** "Aliados colados nela sofrem 15%
	## menos dano" é bandeira de cavaleira com precisão — quem fica atrás do
	## escudo apanha menos. Trocou a etiqueta, não a mecânica: a constante
	## continua sendo `CANTICO_FIRME` porque ela é chave de código e renomear
	## chave por causa de etiqueta é como trocar o número da casa para combinar
	## com a cor da porta.
	##
	## A assinatura DEIXOU DE CURAR em 12/09/2026: o cliente decidiu que só o
	## Reger cura. Ela curava 1,00, exatamente o limite que a regra reserva ao
	## curandeiro. Mesma área (losango 1, alcance 0–2), mesmo custo e recarga,
	## e agora dá GUARDA a quem está no alcance — `tipo: "mp"` é o apoio que não
	## cura vida. Casa com o traço dela, que já protege quem fica colado.
	"MV": {
		"arma": "florete", "adereco": "veu_longo",
		"traco": CANTICO_FIRME, "traco_nome": "Guarda Estendida",
		"traco_texto": "Aliados colados nela sofrem 15% menos dano.",
		"assinatura": {
			"id": "nota_sustentada", "nome": "Luz de Amparo", "elemento": Elements.LUZ,
			"descricao": "A luz abre em volta dela e endurece diante de quem está ao alcance do escudo.",
			"custo_mp": 10.0, "alcance_min": 0, "alcance_max": 2, "recarga": 2,
			"forma": "losango", "tamanho": 1, "alvo": "tile", "tipo": "apoio",
			"poder": 0.0, "condicao": "guarda", "fx": "escudo", "cor": Color(0.96, 0.90, 0.62),
		},
	},
	"Lucca": {
		"arma": "livro", "adereco": "oculos_redondos",
		"traco": SORTE_DO_TOLO, "traco_nome": "Sorte do Tolo",
		"traco_texto": "Chance de crítico 12 pontos maior, em qualquer golpe.",
		"assinatura": {
			"id": "pagina_errada", "nome": "Página Errada", "elemento": Elements.ECO,
			"descricao": "Lê o trecho que não devia e alguma coisa acontece.",
			"custo_mp": 10.0, "alcance_min": 1, "alcance_max": 4, "recarga": 2,
			"forma": "losango", "tamanho": 1, "alvo": "tile", "tipo": "magico",
			"poder": 1.05, "fx": "eco", "cor": Color(0.72, 0.76, 0.98),
		},
	},
	## O Léo era TRÊS pessoas empilhadas, e o cliente desempatou em 12/09/2026:
	## *"Leo é um paladino tank para segurar os danos e chamar atenção para si,
	## ele é um guerreiro da luz."*
	##
	## As três camadas que discordavam: o rótulo e a paleta diziam "Paladino
	## Muralha" e "luz"; a ficha dizia lâmina negra, máscara de osso e elemento
	## Sombra; e os nomes por baixo eram de bardo fúnebre (Réquiem Faminto,
	## Concerto da Ceifa). Quem estava certo o tempo todo era a ARTE — a folha
	## `leo_final` desenha um cavaleiro de placa branca e dourada com espada
	## CLARA e escudo, e a divergência entre ela e a ficha estava declarada em
	## `ArteImportada.DIVERGENCIA_ACEITA` há sessões, esperando alguém decidir.
	##
	## Então a ficha passa a seguir o desenho, e não o contrário: espada longa,
	## luz, e uma assinatura que é a mesma MECÂNICA de sempre com outra ficção —
	## cruz de tamanho 1 em volta dos pés, poder 0,95, 10 de MP, recarga 2. Um
	## número só mudaria se alguém quisesse rebalancear, e ninguém quis.
	##
	## O adereço veio por último, com a palavra do cliente ("vamos mudar o Leo
	## para o Paladino"): `mascara_de_osso` era de caveira e ele não usa
	## nenhuma na arte. Virou `aro_de_juramento`, peça nova no `SpriteFactory`
	## — nova porque os dezesseis adereços são um por pessoa e o teste de
	## identidades cobra isso. Cabelo à mostra, e não elmo: a folha desenha a
	## cabeça dele descoberta.
	"Léo": {
		"arma": "espada_longa", "adereco": "aro_de_juramento",
		"traco": SEDE, "traco_nome": "Sede",
		"traco_texto": "Cura 15% de todo dano que causa.",
		"assinatura": {
			"id": "ceifa", "nome": "Ronda do Juramento", "elemento": Elements.LUZ,
			"descricao": "A espada varre um círculo em volta dos pés: quem está colado nele apanha.",
			"custo_mp": 10.0, "alcance_min": 0, "alcance_max": 0, "recarga": 2,
			"forma": "cruz", "tamanho": 1, "alvo": "tile", "tipo": "fisico",
			"poder": 0.95, "fx": "corte", "cor": Color(0.96, 0.90, 0.62),
		},
	},
	"Gabideus": {
		"arma": "chicote", "adereco": "galhada",
		"traco": CONTRAGOLPE, "traco_nome": "Contragolpe",
		"traco_texto": "Revida metade do dano em quem o acerta colado.",
		"assinatura": {
			"id": "laco_longo", "nome": "Laço Longo", "elemento": Elements.FISICO,
			"descricao": "O açoite chega onde o braço não chega.",
			"custo_mp": 6.0, "alcance_min": 2, "alcance_max": 3, "recarga": 1,
			"forma": "unico", "tamanho": 1, "alvo": "inimigo", "tipo": "fisico",
			"poder": 1.10, "fx": "corte", "cor": Color(0.78, 0.86, 0.62),
		},
	},
	## A Niwa era uma MAGA DE GELO debaixo do rótulo Samurai (ADR-003): cajado
	## torto, capuz de pele, elemento gelo e uma assinatura de magia — com a
	## ficha medida dando ATQ 44 e MAT 23, a maior força e quase o menor arcano
	## do elenco. O cliente fechou em 12/09/2026: samurai por inteiro.
	##
	## Quem desempatou foi a ARTE, como no Léo: `niwa_final` desenha katana e
	## tranças, e a divergência estava declarada em `DIVERGENCIA_ACEITA`. A
	## katana é peça NOVA porque `espada_longa` — o rótulo mais próximo que a
	## tabela tinha — virou a arma do Léo no mesmo dia, e as dezesseis armas
	## são uma por pessoa.
	##
	## A assinatura mudou de EIXO por decisão do cliente ("física, mesma
	## força"): o mesmo `poder` 1,10, alcance 2–4, linha de 3, 12 de MP e
	## recarga 2, agora sobre o ATQ. Isso bate mais forte do que batia — 1,10
	## sobre 44 contra 1,10 sobre 23 —, e é a consequência de o golpe deixar de
	## sair do atributo mais fraco dela.
	##
	## O traço logo abaixo é o Corte Seguinte, que substituiu Gelo Eterno: o
	## antigo não fazia nada desde que os elementos saíram.
	"Niwa": {
		"arma": "katana", "adereco": "trancas",
		"traco": CORTE_SEGUINTE, "traco_nome": "Corte Seguinte",
		"traco_texto": "Ao derrubar um inimigo, as recargas dela andam um turno.",
		"assinatura": {
			"id": "sopro_do_norte", "nome": "Vento Cortante", "elemento": Elements.FISICO,
			"descricao": "A lâmina sai da bainha e o corte segue em linha até quem achava que estava longe.",
			"custo_mp": 12.0, "alcance_min": 2, "alcance_max": 4, "recarga": 2,
			"forma": "linha", "tamanho": 3, "alvo": "tile", "tipo": "fisico",
			"poder": 1.10, "fx": "corte", "cor": Color(0.86, 0.88, 0.92),
		},
	},
	## Mirim, o Alquimista, entrou em 13/09/2026 na vaga do Vicent, por decisão do
	## cliente (ADR-018). A classe de referência é o Chemist de Final Fantasy
	## Tactics — suporte por item e arremesso —, e só a metade que NÃO cura: o
	## cliente escolheu manter fechada a regra de que só o Reger cura. Nada do kit
	## Dark Knight do Vicent volta.
	##
	## A arma de identidade são os FRASCOS: o ataque básico dele é arremessar um
	## frasco, dano bruto, sem condição nem elemento ("somente dano bruto", nas
	## palavras do cliente). A pistola que a folha desenha NÃO entra no kit.
	##
	## A assinatura é o ANTÍDOTO, o item mais barato da classe de referência:
	## antídoto, colírio e erva do eco viram uma coisa só, porque `limpa` tira
	## todas as condições ruins de uma vez. `tipo: "mp"` com poder zero é o apoio
	## que não devolve número nenhum — nem vida, nem MP. O éter e o elixir moram
	## na roda dele (`NodeCatalog`, desenho da sessão das classes).
	##
	## O fx "frasco" não tem ramo em `BattleFX` e cai no clarão com anel: de
	## propósito, para não acender a coluna branca de cura em quem não cura.
	"Mirim": {
		"arma": "frascos", "adereco": "cinto_de_frascos",
		"traco": ARREMESSO, "traco_nome": "Braço de Boticário",
		"traco_texto": "Itens da bolsa usados por ele alcançam 2 casas a mais.",
		"assinatura": {
			"id": "antidoto", "nome": "Antídoto", "elemento": Elements.FISICO,
			"descricao": "Um frasco verde jogado em quem precisa. Veneno, queimadura, cegueira: tudo que é ruim sai, e o que era bom fica. Não cura vida.",
			"custo_mp": 6.0, "alcance_min": 0, "alcance_max": 2, "recarga": 2,
			"forma": "unico", "tamanho": 1, "alvo": "aliado", "tipo": "mp",
			"poder": 0.0, "limpa": true, "fx": "frasco", "cor": Color(0.62, 0.86, 0.40),
		},
	},
}


## --- O CORPO de cada um ------------------------------------------------------
##
## A curva de atributos, a mobilidade, o alcance e a cor de cada herói.
##
## ## Por que isto saiu da build e veio parar aqui
##
## Até 11/09/2026 esta tabela não existia: os oito multiplicadores, a
## mobilidade, o alcance e a paleta vinham da BUILD que o jogador pendurava na
## pessoa. Quem era o tanque do grupo era uma escolha de menu, e a ficha do
## herói não tinha opinião.
##
## A decisão fechada (ADR-004) é o contrário disso: **não existe sistema de
## builds; cada herói tem identidade fixa dentro da sua categoria.** Um Paladino
## Muralha que pode ser configurado como Lâmina não é um Paladino Muralha — é um
## boneco com um menu em cima.
##
## Então o corpo passou a ser da pessoa, e mora ao lado da arma, do adereço e da
## assinatura, que são as outras três coisas que a build nunca trocou.
##
## ## De onde saem os números, e por que nenhum é novo
##
## Cada perfil é ancorado na build que a CATEGORIA dele já usava, e diferenciado
## pela ESPECIALIDADE da tabela dos dezesseis. **Nenhum valor sai do envelope
## das oito builds** — mhp 0,75 a 1,35 · mmp 0,60 a 1,60 · atk 0,60 a 1,25 ·
## def 0,70 a 1,35 · mat 0,60 a 1,40 · mdf 0,85 a 1,25 · agi 0,75 a 1,40 ·
## luk 0,95 a 1,35 · mobilidade 3 a 5 · alcance 1 a 2.
##
## Isso é de propósito e é a única razão pela qual esta troca não é um
## rebalanceamento às cegas: o que muda é QUEM recebe cada número, e não a faixa
## de números que o jogo já jogou e mediu. Há teste que cobra o envelope.
##
## ## A âncora, e o que ela ainda decide
##
## `ancora` é o id de uma das oito builds antigas, e ela sobrevive por UMA
## coisa que não é curva de atributo: a **habilidade extra** que a build
## concedia depois da assinatura. É conteúdo escrito e testado, e apagá-la
## tiraria uma linha do menu de todo mundo.
##
## Eram duas até 11/09/2026. A outra era a tabela de resistência elemental, e
## ela caiu junto com os elementos, no mesmo dia: ninguém mais recebe
## resistência, nem herói nem monstro. Se a habilidade extra um dia virar
## conteúdo próprio de cada um, a âncora deixa de ter razão de existir e some.
##
## Oito âncoras para dezesseis pessoas significa que elas andam em PARES, e os
## pares foram escolhidos, não sorteados — Kobbin e Thauan dividem `cantico`
## porque os dois lutam com som; Lu e Juka dividem `lamina` porque os dois vivem
## de velocidade e sorte. O par divide só a habilidade extra; tudo o que é único
## por pessoa (arma, adereço, assinatura, traço, curva) continua único.
const PERFIL := {
	## --- Tank -----------------------------------------------------------------
	## Léo é a muralha pura: o teto de vida e de guarda do elenco. A luz dele
	## paga em resistência mágica e ânima, nunca em ataque.
	"Léo": {"ancora": "baluarte", "paleta": "luz",
		"mhp": 1.35, "mmp": 0.85, "atk": 0.85, "def": 1.35,
		"mat": 0.80, "mdf": 1.25, "agi": 0.75, "luk": 0.95,
		"mobilidade": 3, "alcance": 1},
	## Gabideus é o tanque que REVIDE: troca guarda e resistência mágica por
	## ataque, e anda uma casa a mais para alcançar quem o feriu.
	"Gabideus": {"ancora": "punho", "paleta": "ferro",
		"mhp": 1.30, "mmp": 0.60, "atk": 1.10, "def": 1.20,
		"mat": 0.60, "mdf": 1.00, "agi": 0.85, "luk": 1.00,
		"mobilidade": 4, "alcance": 1},
	## --- DPS Físico -----------------------------------------------------------
	## Ronin é o ÚNICO corpo-a-corpo com alcance 2. A haste é a identidade dele,
	## e alcance é o que separa uma lança de uma espada — sem isso ele seria o
	## Lancer só no nome.
	"Ronin": {"ancora": "vanguarda", "paleta": "aco",
		"mhp": 1.10, "mmp": 0.65, "atk": 1.20, "def": 1.00,
		"mat": 0.60, "mdf": 0.85, "agi": 0.95, "luk": 1.00,
		"mobilidade": 4, "alcance": 2},
	## Lu fica com a Lâmina intacta: o teto de agilidade, de sorte e de
	## mobilidade, e o piso de vida. Quem chega primeiro e cai primeiro.
	"Lu": {"ancora": "lamina", "paleta": "sombra",
		"mhp": 0.85, "mmp": 0.70, "atk": 1.15, "def": 0.80,
		"mat": 0.65, "mdf": 0.85, "agi": 1.40, "luk": 1.35,
		"mobilidade": 5, "alcance": 1},
	## Niwa tem o PICO DE ATAQUE do elenco, crítico alto e corpo mediano: o
	## golpe único que decide, que é o que um Samurai é.
	## Paleta "ferro", e não "gelo": NÃO EXISTE paleta "gelo" em
	## `SpriteFactory.PALETAS`. A Niwa caía calada no padrão "aco", vermelho,
	## desde que a paleta passou a ser da pessoa. "ferro" é roupa escura com
	## manto azul, o mais perto do quimono escuro de faixa azul da folha dela.
	"Niwa": {"ancora": "raiz", "paleta": "ferro",
		"mhp": 1.00, "mmp": 0.70, "atk": 1.25, "def": 0.90,
		"mat": 0.65, "mdf": 0.90, "agi": 1.15, "luk": 1.20,
		"mobilidade": 4, "alcance": 1},
	## Tico é o perseguidor: cinco de mobilidade como a Lu, mas com corpo de
	## Punho. O chakra é o pouco de ânima e arcano que ele carrega.
	"Tico": {"ancora": "punho", "paleta": "linho",
		"mhp": 1.05, "mmp": 0.80, "atk": 1.20, "def": 0.95,
		"mat": 0.75, "mdf": 0.95, "agi": 1.25, "luk": 1.05,
		"mobilidade": 5, "alcance": 1},
	## MV é a mais dura dos DPS físicos: metade cavaleiro, metade sagrado. Não
	## chega a tanque e não chega a curandeira, e é esse o lugar dela.
	"MV": {"ancora": "baluarte", "paleta": "luz",
		"mhp": 1.15, "mmp": 0.95, "atk": 1.10, "def": 1.05,
		"mat": 0.90, "mdf": 1.05, "agi": 0.90, "luk": 1.00,
		"mobilidade": 4, "alcance": 1},

	## --- DPS Ranged -----------------------------------------------------------
	## Juka é o atirador puro: quase a Lâmina, com alcance 2 no lugar da
	## mobilidade. Sorte alta — o tiro que acha a junta da armadura.
	"Juka": {"ancora": "lamina", "paleta": "ferro",
		"mhp": 0.90, "mmp": 0.70, "atk": 1.20, "def": 0.80,
		"mat": 0.65, "mdf": 0.85, "agi": 1.25, "luk": 1.30,
		"mobilidade": 4, "alcance": 2},
	## Alan tem o mesmo alcance da Juka com mais ânima: ferramenta custa, e o
	## traço Rapina devolve MP do dano causado.
	"Alan": {"ancora": "cinza", "paleta": "brasa",
		"mhp": 0.95, "mmp": 0.95, "atk": 1.15, "def": 0.85,
		"mat": 0.70, "mdf": 0.90, "agi": 1.10, "luk": 1.20,
		"mobilidade": 4, "alcance": 2},
	## Kobbin é o único à distância que bate com a VOZ: o dano dele é mágico, e
	## não físico. Anda pouco porque discurso se faz parado.
	"Kobbin": {"ancora": "cantico", "paleta": "seda",
		"mhp": 0.90, "mmp": 1.20, "atk": 0.80, "def": 0.85,
		"mat": 1.05, "mdf": 1.10, "agi": 1.10, "luk": 1.25,
		"mobilidade": 3, "alcance": 2},

	## --- DPS Mágico -----------------------------------------------------------
	## Bradesko fica com a Artilharia intacta: o teto de arcano e o piso de vida
	## e de guarda. A fórmula exata não aguenta pancada.
	"Bradesko": {"ancora": "cinza", "paleta": "brasa",
		"mhp": 0.75, "mmp": 1.50, "atk": 0.60, "def": 0.70,
		"mat": 1.40, "mdf": 1.10, "agi": 0.90, "luk": 1.05,
		"mobilidade": 3, "alcance": 2},
	## Lucca tem menos arcano que o Bradesko e mais ânima e corpo: invocação é
	## presença contínua em campo, e não um estouro.
	"Lucca": {"ancora": "raiz", "paleta": "terra",
		"mhp": 0.85, "mmp": 1.55, "atk": 0.60, "def": 0.80,
		"mat": 1.30, "mdf": 1.15, "agi": 0.85, "luk": 1.00,
		"mobilidade": 3, "alcance": 2},

	## --- Healer ---------------------------------------------------------------
	## Reger é a cura massiva: o teto de ânima do elenco, e mobilidade 4 para
	## alcançar quem caiu longe.
	"Reger": {"ancora": "vigilia", "paleta": "luz",
		"mhp": 0.90, "mmp": 1.60, "atk": 0.65, "def": 0.85,
		"mat": 1.20, "mdf": 1.15, "agi": 1.05, "luk": 1.10,
		"mobilidade": 4, "alcance": 1},
	## Bill é um CONJURADOR, e isso foi corrigido pelo cliente em 11/09/2026.
	##
	## O perfil dele tinha saído como "o curandeiro que aguenta" — corpo duro,
	## guarda alta, alcance 1. Estava errado pela classe: o Sage é uma classe
	## mágica, e as lâminas que flutuam ao lado dele DISPARAM. O dano dele é
	## arcano e vem de longe.
	##
	## Então ele é o segundo maior arcano do elenco, atrás só do Bradesko, com
	## alcance 2 e corpo de mago. O que sobra da leitura de proteção é a
	## resistência mágica no teto (1,25) e a ânima quase no teto: ele aguenta
	## MAGIA e sustenta anteparo, não aguenta pancada.
	"Bill": {"ancora": "vigilia", "paleta": "luz",
		"mhp": 0.85, "mmp": 1.55, "atk": 0.60, "def": 0.80,
		"mat": 1.30, "mdf": 1.25, "agi": 0.95, "luk": 1.00,
		"mobilidade": 3, "alcance": 2},
	## Thauan tem o arcano mais baixo dos três curandeiros, porque ele NÃO cura:
	## só dá benção e tira defesa. Paga em agilidade, sorte e alcance 2.
	"Thauan": {"ancora": "cantico", "paleta": "seda",
		"mhp": 0.90, "mmp": 1.40, "atk": 0.75, "def": 0.85,
		"mat": 1.00, "mdf": 1.10, "agi": 1.25, "luk": 1.20,
		"mobilidade": 4, "alcance": 2},
	## Mirim é o suporte de BOLSA, e também não cura: corpo frágil, fôlego para
	## lançar a batalha inteira e a sorte de quem acha o frasco certo. Não é
	## conjurador — arcano baixo — e o alcance 2 é o braço que arremessa.
	## Âncora "vanguarda" porque desde a saída do Vicent ela era a única build
	## com um dono só, e as âncoras andam em pares.
	"Mirim": {"ancora": "vanguarda", "paleta": "terra",
		"mhp": 0.90, "mmp": 1.10, "atk": 0.85, "def": 0.85,
		"mat": 0.80, "mdf": 1.00, "agi": 1.05, "luk": 1.15,
		"mobilidade": 4, "alcance": 2},
}


## O perfil de corpo de alguém, ou um vazio se o nome não é do elenco.
static func perfil(nome: String) -> Dictionary:
	return PERFIL.get(nome, {})


## O multiplicador de um atributo. Devolve 1,0 para quem não tem perfil — que é
## o caso de inimigo e de morador, e para os dois a curva base crua é o certo.
static func fator(nome: String, stat: String) -> float:
	return float(PERFIL.get(nome, {}).get(stat, 1.0))


## A build de onde vêm a resistência elemental e a habilidade extra. Ver o
## comentário de `PERFIL`: ela não decide mais nenhum número de ficha.
static func ancora(nome: String) -> String:
	return String(PERFIL.get(nome, {}).get("ancora", BuildLibrary.PADRAO))


static func tem(nome: String) -> bool:
	return HEROIS.has(nome)


static func de(nome: String) -> Dictionary:
	return HEROIS.get(nome, {})


## A arma de identidade de CINCO personagens mudou em 25/08/2026, e vale saber
## por quê antes de mexer nela de novo.
##
## Kobbin carregava martelo, Bradesko machado, Vicent tridente, Léo foice e MV
## harpa. A folha de dezesseis heróis que o cliente entregou é toda de
## espadachins e não desenha nenhuma dessas cinco armas. A escolha foi entre
## deixar cinco de dezesseis como bonecos gerados ao lado de onze desenhados, ou
## casar a arma de identidade com o desenho.
##
## Ficou o desenho, porque o cliente disse duas vezes que os personagens estavam
## feios e nenhuma vez que sentia falta de um tridente. O que se perdeu foi
## variedade de arma PESSOAL; as doze equipáveis do `Armory` continuam inteiras,
## e é lá que a variedade mora agora.
##
## Reverter é uma linha por personagem aqui, mais tirar o nome dele de
## `ArteImportada.ARQUETIPO_DE_HEROI`.
static func arma(nome: String, padrao: String) -> String:
	var d := de(nome)
	return String(d.get("arma", padrao)) if not d.is_empty() else padrao


static func adereco(nome: String, padrao: String) -> String:
	var d := de(nome)
	return String(d.get("adereco", padrao)) if not d.is_empty() else padrao


static func traco(nome: String) -> String:
	return String(de(nome).get("traco", ""))


static func traco_nome(nome: String) -> String:
	return String(de(nome).get("traco_nome", ""))


static func traco_texto(nome: String) -> String:
	return String(de(nome).get("traco_texto", ""))


## A habilidade de assinatura, já pronta. Devolve `null` para quem não estiver
## na tabela — inimigos e qualquer nome que apareça de fora.
static func assinatura(nome: String) -> TacticalSkill:
	var d := de(nome)
	if d.is_empty() or not d.has("assinatura"):
		return null
	return TacticalSkill.criar(d["assinatura"])


static func nomes() -> Array[String]:
	var saida: Array[String] = []
	for n in HEROIS.keys():
		saida.append(String(n))
	saida.sort()
	return saida
