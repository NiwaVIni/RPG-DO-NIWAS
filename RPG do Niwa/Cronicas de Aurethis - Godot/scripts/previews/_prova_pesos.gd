extends SceneTree

## QUANTO CADA PESO VALE DE VERDADE NA NOTA, nos trechos I, IV e VII.
##
## A pergunta e uma so: **a ordem argumentada nos comentarios de `TacticsAI`
## inverte em algum trecho?** As tres afirmacoes escritas la sao:
##   1. `PESO_PROVOCADO` (35) ACIMA de `PESO_COSTAS` (12) — provocacao ganha de
##      um flanco bom.
##   2. `PESO_PROVOCADO` ABAIXO de `PESO_MATAR` (60) — provocacao nao faz o
##      inimigo largar um abate garantido.
##   3. `PESO_AMEACA` (45) ABAIXO de `PESO_PODER_ATACAR` (100) — atacar ganha de
##      recuar em quase toda situacao.
## Ordem invertida e defeito. Grau diferente pode ser aceitavel. MEDIR, NAO
## CONSERTAR: seis pesos ao mesmo tempo e decisao do cliente, nao minha.
##
## ---------------------------------------------------------------------------
## OS DOIS LADOS, e um erro meu que fica registrado porque a forma dele repete
##
## A primeira perna desta bancada media so decisao de INIMIGO e com um elenco
## sem provocador. `PESO_PROVOCADO` nao disparou nenhuma vez em 201 decisoes, e
## eu conclui que **`provoca` existia num lugar so no projeto** — na
## `TacticalSkillbook.POR_PAPEL["tanque"]` — e que portanto o jogador nao tinha
## a jogada que o comentario do peso descreve.
##
## ERRADO, E ERRADO NO FATO. `provoca` existe em TRES lugares, e dois sao
## herois: `NodeCatalog` `gabideus_estalo` ("Lacada de Aviso") e
## `NodeCatalog` `leo_sangria` ("Lamina Arremessada"), os dois com
## `"provoca": 2`. O comentario do peso fala do Leo, e o Leo TEM provocacao.
##
## A CAUSA DO MEU ERRO E DE METODO, e ela e prima de duas que a casa ja
## conhece: eu varri a `TacticalSkillbook`, que e a tabela de papel de INIMIGO,
## e conclui sobre kit de HEROI — que nao mora ali, mora no `NodeCatalog`, no
## tabuleiro de esferas. E a mesma armadilha de "varrer por dono nao acha o que
## vive em outro assunto", e prima do `comum` ser papel padrao que nenhuma busca
## por texto acha. **Regra: antes de afirmar que uma capacidade nao existe,
## varrer pelo CAMPO em todos os arquivos, nao pela tabela que eu ja conheco.**
##
## E uma armadilha de segunda ordem, achada ao conferir o conserto: `leo_sangria`
## esta definido DUAS vezes no `NodeCatalog` — na `HABILIDADES` (linha 416, sem
## `provoca`, alcance 1-1) e na `AJUSTES_DE_IDENTIDADE` (linha 1290, com
## `provoca: 2`, alcance 2-4). Quem vale e a segunda, porque
## `habilidade_do_grid` faz `base.merge(AJUSTES_DE_IDENTIDADE, true)`. Ler so a
## primeira daria a conclusao errada de novo, por outro caminho.
##
## Entao agora: os dois lados medidos em tabelas separadas, um `tanque` por
## cenario (a unica ficha de bicho que concede provocacao), e o Leo no grupo com
## a Lamina Arremessada em mao. Separadas e nao somadas: kit de heroi e kit de
## bicho nao tem a mesma forma, e a media dos dois seria um numero de ninguem.
##
## ---------------------------------------------------------------------------
## ---------------------------------------------------------------------------
## ESTES NUMEROS DESCREVEM LUTA DE MASMORRA. Nao "a batalha do jogo".
##
## Os cenarios de IV e VII sao os rosters reais de `necropole_areias` e
## `cidadela_cinza`, que sao masmorras — e batalha de masmorra vem do bicho em
## que o jogador encostou (`_grupo_do_encontro`). **Fora de masmorra o jogo
## SORTEIA da lista da regiao** desde 11/10/2026 (`Povoamento`), e esta bancada
## nao modela isso: ela usa trio fixo.
##
## Entao: o que sai daqui vale para masmorra, e nao vale para campo aberto. Fica
## escrito porque implicito e o que vira erro de relatorio — foi assim que o
## `faixa[1]`, que era o centro de uma varredura, virou "o nivel do jogador" sem
## ninguem decidir nada.
##
## ---------------------------------------------------------------------------
## E A SEVERA NAO CHEGA AQUI, tambem por construcao.
##
## O desgaste severo (chao de 0,30, nada volta acima dele) cobra entre uma luta e
## a seguinte. `_uma_batalha` monta o bando CHEIO a cada semente, entao desgaste
## acumulado nao tem como entrar neste numero. Provado e nao suposto: a
## linha-base rodada depois da severa gravada voltou **identica digito a digito**
## a de antes dela (IV 9,7 golpes, 19 de 2.370 turnos de perigo, 12,0 rodadas;
## VII 8,3 golpes, 83 de 845, 4,3 rodadas).
##
## Isso **nao** e defeito: e o recorte desta regua. Mas quer dizer que nenhuma
## mudanca de desgaste, descanso ou economia move um numero deste arquivo, e quem
## quiser medir o efeito dessas coisas tem de usar a regua da DESCIDA.
##
## ---------------------------------------------------------------------------
## O LIMITE QUE ESTA BANCADA NAO DECLARAVA, e que custou um dia — 10/10/2026
##
## **Esta bancada monta o bando CHEIO a cada luta.** `_uma_batalha` chama
## `UnitFactory.do_personagem` por semente, entao toda batalha comeca com vida e
## anima inteiras. Ou seja ela responde **"o bando vence uma luta isolada?"** e
## nunca **"o bando sobrevive a masmorra?"**.
##
## A diferenca nao e academica. No mesmo dia, esta bancada deu **30 vitorias em
## 30** no roster real e a regua da descida (que acumula dano e gasto de uma luta
## para a outra) deu **3 derrotas em 18** na mesma classe de masmorra. Os dois
## numeros estao certos e nunca se contradisseram: um e sobre luta avulsa com
## bando cheio, o outro e sobre descida com desgaste. **Perguntas diferentes.**
##
## O estrago veio de o limite NAO estar escrito: "0 turnos de perigo em 2.117"
## virou "a batalha comum nao ameaca ninguem" no caminho entre a bancada e o
## cliente, e a segunda frase e maior que a primeira. **Limite nao declarado e
## exatamente o que engana** — ninguem precisa mentir, basta ninguem dizer.
##
## DIVISAO DE REGUA, decidida em 10/10/2026: desta bancada vale a razao **golpes
## para derrubar um heroi**, que so faz sentido em luta controlada com bando
## cheio e e o alvo que o cliente escolheu. **Quedas e derrotas NAO sao regua
## daqui** — elas so significam algo ao longo de uma descida, e aquela regua e de
## outra frente. Os "0 quedas, 30 vitorias" desta bancada dizem que a luta avulsa
## e vencivel, e nada sobre a dificuldade do jogo.
##
## ---------------------------------------------------------------------------
## O QUE ESTA BANCADA **NAO** RESPONDE
##
## - Nao diz se o jogo esta dificil. Diz de onde vem a nota de uma decisao.
## - Nao cobre decisao de apoio, de cura, de item nem a conta do Aritmetico
##   (`forma` comecando com `regra_`). Essas somam `PESO_PODER_ATACAR * 0.55` e
##   proveitos de outra natureza, e misturar com golpe faria a fracao de cada
##   peso significar duas coisas na mesma coluna. Entram em "fora da conta", e o
##   numero delas e impresso para se ver quanto ficou de fora.
## - A IA joga os dois lados. Decisao de heroi aqui e decisao de batalha
##   automatica, nao de jogador escolhendo. E a unica forma de medir o termo da
##   provocacao, e e menos que o jogo de verdade.
##
## ---------------------------------------------------------------------------
## POR QUE A QUEBRA PODE SER CONFIADA, e como ela se denuncia se nao puder
##
## Bancada que reimplementa a conta do motor mede a si mesma. Ja aconteceu
## nesta casa: tres bancadas moviam pela via do jogador e ninguem andava, e
## cinco achados cairam juntos. Entao a quebra e verificada por FECHAMENTO, em
## tres niveis, e nenhum numero sai sem fechar:
##
##   NIVEL DO GOLPE — as partes que eu somo tem de dar exatamente o que
##   `TacticsAI._nota_golpe` devolveu para o mesmo golpe. Se diferirem mais que
##   `FOLGA`, o golpe e descartado e contado em `golpes_abertos`.
##
##   NIVEL DA DECISAO — a soma de todos os termos tem de dar exatamente o
##   `nota` que `TacticsAI._avaliar` devolveu para o tile escolhido.
##
##   NIVEL DO PLANO — a acao e o alvo que a reavaliacao do tile escolhido
##   devolve tem de ser os mesmos que `TacticsAI.decidir` escolheu para a mesma
##   unidade no mesmo estado. Isto e o que prova que eu reproduzi o preambulo de
##   `decidir` (mapa de ameaca, desconto de ficar parado, area do outro lado) e
##   nao uma versao minha dele.
##
## Se qualquer um dos tres contadores nao for zero, a leitura das fracoes esta
## SUSPENSA naquele lado. Instrumento que nao fecha nao imprime numero: uma
## previsao que falha e ainda imprime foi exatamente o defeito de 09/10.
##
## ---------------------------------------------------------------------------
## COMO SE LE A COLUNA "fracao"
##
## E a media de |termo| dividida pela media da soma de |termos| da mesma
## decisao. Em modulo de proposito: `PESO_AMEACA` e `PESO_APROXIMAR` sao
## negativos, e somar com sinal faria um termo grande e negativo APAGAR a
## participacao de outro em vez de aparecer. A fracao responde "quanto desta
## decisao foi este peso", nao "para que lado ela foi".
##
## A coluna "quando aparece" e a media do termo **so nas decisoes em que ele
## nao e zero**. E ela que responde a pergunta da ordem: um peso que vale 35
## mas so entra em 3% das decisoes tem fracao pequena e ordem intacta, e as
## duas coisas sao verdade ao mesmo tempo.
##
## ---------------------------------------------------------------------------
## AS DUAS FRONTEIRAS DO TRIO, uma cruzavel e uma impossivel
##
## `PESO_MATAR` entra como `PESO_MATAR * chance`, e `chance_acerto` tem piso
## `ACERTO_MINIMO`. Logo o abate vale no minimo `60 * 0.35 = 21`:
##   - matar x costas (12): **impossivel cruzar**. Exigiria chance < 0,20, que
##     esta debaixo do piso. Impossibilidade provada vale tanto quanto inversao
##     medida, e esta nao precisa de bancada.
##   - matar x provocado (35): **cruzavel**, abaixo de chance 0,583.
## Como quem pontua tambem e o inimigo, esse cruzamento exige atacante LENTO
## contra alvo rapido. Entao a quantidade a medir nao e a chance media solta: e
## a diferenca de agilidade `atacante - alvo` por trecho. A tabela imprime as
## duas coisas.

## CRITERIO DE MONTAGEM DOS CENARIOS, escrito ANTES de eu olhar qualquer ficha
## das listas reais — 10/10/2026.
##
## Por que ele existe: os cenarios antigos de IV e VII eram feitos de fichas que
## **o jogo nao coloca em lugar nenhum**. Cinco das oito eram orfas, e o trio da
## necropole era orfao tres de tres. Toda a calibracao do dano estava sendo
## afinada contra um elenco que o jogador nunca encontra, e com ela todo numero
## grande medido hoje. Os cenarios novos saem das listas de colocacao de verdade,
## lidas do `Vilas.gd`.
##
## O CRITERIO, declarado para a escolha nao ser feita de olho no atributo:
##   1. Só fichas que o jogo COLOCA na região do trecho, lidas do `Vilas.gd`.
##   2. Só fichas DENTRO da faixa de bicho que a própria região declara em
##      `Escalonamento.POR_REGIAO` — a regra é da região, não minha.
##   3. A forma dos trios antigos: **duas sem papel mágico e uma `magico`**, mais
##      o `tanque` da lista se houver um, porque tanque é a única ficha que
##      concede provocação e sem ele as ordens 1 e 2 dos pesos ficam vazias.
##   4. Empate resolvido por **ordem alfabética**, e não por atributo. É a parte
##      que importa: escolher pelo `atk` seria escolher o resultado.
##
## O que isto NÃO conserta: o trecho I fica **em suspenso**, e de propósito.
## Nenhuma região de trecho 0 coloca bicho nenhum no `Vilas.gd` — o primeiro
## trecho do jogo não tem encontro povoado. Inventar um cenário para ele foi
## exatamente o que custou o dia, e "o número do trecho I não existe" é resposta
## melhor que um palpite bem-feito.
const CENARIOS := [
	## I — FICA, MAS MARCADO. Este elenco é invenção da bancada: nenhuma região de
	## trecho 0 coloca bicho nenhum no `Vilas.gd`, o `Sopro_de_Mofo` não é
	## colocado em parte alguma do jogo, e o `Afogado_de_Coral` é de trecho II.
	## Não apago porque os quatro pontos de amplitude já medidos nele (0, 0,12,
	## 0,25, 0,45) são a curva de elasticidade e essa continua valendo. Mas o
	## rótulo vai junto em toda linha que ele imprime, para ninguém ler o número
	## como se ele descrevesse o primeiro trecho do jogo. O número do trecho I
	## **não existe** até o povoamento ser respondido.
	{"regiao": "porto_das_velas", "trecho": "I (SUSPENSO — elenco inventado)",
		"bichos": ["Larva_de_Casca", "Chapeu_Cinzento", "Sopro_de_Mofo", "Afogado_de_Coral"]},
	## IV — aplicando o critério à lista real da `necropole_areias` (faixa [15,18]):
	## fora da faixa saem `Eco_Ancestral` e `Trapaceiro_Ancestral` (nv20, os dois
	## mini-chefes). Sobram cinco; a única `magico` é a `Garganta_de_Duna`, o
	## tanque é o `Dorso_de_Gesso`, e as duas sem papel mágico saem por ordem
	## alfabética entre `Manto_de_Areia`, `Ossada_Lacrada` e `Serpe_de_Areia`.
	{"regiao": "necropole_areias", "trecho": "IV",
		"bichos": ["Manto_de_Areia", "Ossada_Lacrada", "Garganta_de_Duna",
			"Dorso_de_Gesso"],
		## Trinta lutas tambem aqui. A fronteira entre "passou a ameacar" (queda
		## de heroi) e "foi longe demais" (derrota) e a unica coisa que o cliente
		## precisa decidir, e em dez lutas ela se apoiava em UMA derrota. Uma
		## derrota em dez nao e uma taxa; e um caso. Ver `SEMENTES_EXTRA`.
		"mais_amostra": true},
	## VII — aplicando o mesmo critério à `cidadela_cinza` (faixa [22,24]), sobram
	## **três fichas e nenhum tanque**. Fora da faixa saem `Colosso_Ancestral` e
	## `Wyrm_Ancestral` (nv20) e o `Colosso_Comum` (**nv5** numa região de faixa
	## [22,24] — é a colocação que já está na fila do cliente, não achado novo).
	##
	## Duas consequências que eu NÃO escondo, porque elas são do dado e não da
	## minha escolha: este cenário tem **3 inimigos contra os 4 do IV**, e **não
	## tem provocação** porque nenhum tanque da lista cabe na faixa. Os "golpes
	## para derrubar um herói" seguem comparáveis, porque a medida é dano por
	## TURNO de inimigo contra vida de herói e não vazão do bando; já "turnos de
	## perigo" e "rodadas por luta" dependem de quantos inimigos agem, e entre IV
	## e VII essas duas não se comparam de igual para igual.
	{"regiao": "cidadela_cinza", "trecho": "VII",
		"bichos": ["Borralho_Andante", "Fagulha_Tecida", "Boca_de_Fornalha"],
		## Ver `SEMENTES_EXTRA`: luta curta, poucos golpes por luta, amostra que
		## não aguenta sustentar uma elasticidade.
		"mais_amostra": true},
]

## O Kobbin saiu e o Leo entrou, e e a unica troca: um grupo diferente move
## todos os outros numeros, e eu quero que as fracoes da perna 2 ainda sejam
## comparaveis com as da perna 1. Quem provoca e o Leo.
## CONTROLE PURO, ao lado e nao no lugar — decisao do Diretor de 10/10/2026.
##
## O cenario do trecho I em `CENARIOS` **nao e** grupo de controle limpo: duas
## das quatro fichas dele estao acima do nivel seco da rampa de ofensa
## (`Sopro_de_Mofo` nv10 e `Afogado_de_Coral` nv11), e a segunda tem atk 56
## contra 20, 22 e 24 das outras, ou seja carrega quase todo o dano. Com a rampa
## em 0,12 isso bastou para o trecho I andar de 7,9 para 7,5 golpes, e eu parei
## achando que era vazamento. Nao era: era o controle que nunca foi puro.
##
## Este cenario existe so para detectar vazamento, e **toda ficha dele esta em
## nivel <= 9**, que e onde `UnitFactory.ofensa_da_campanha` devolve exatamente
## 1,0. Se um numero daqui se mexer quando a amplitude da rampa muda, a rampa
## vazou de verdade — e dessa vez a conclusao e limpa, porque o detector nao tem
## como dar alarme falso.
##
## NAO SUBSTITUI o cenario do trecho I: aquele e a linha-base de tudo que foi
## medido em 10/10 (7,9/13,9/15,6, os 0 turnos de perigo em 2.117, as fatias dos
## pesos), e trocar a linha-base jogaria fora a capacidade de dizer "antes e
## depois". O de la e "o que o jogo tem"; este e o detector.
##
## Montado para ser comparavel ao trecho I: um tanque (a unica ficha que concede
## provocacao), um magico, e dois comuns.
const CONTROLE := {"regiao": "porto_das_velas", "trecho": "CONTROLE <=nv9",
	"bichos": ["Larva_de_Casca", "Chapeu_Cinzento", "Eco_Comum",
		"Guardiao_de_Pedra_Comum"]}

const GRUPO := ["Léo", "Lu", "Bill", "Reger", "Mirim"]

## GRUPO SEM NENHUMA FONTE DE CURA, para separar o que a cura faz do que o dano
## faz — 17/10/2026.
##
## Por que ele existe: o diretor levantou que "golpes para derrubar um heroi"
## podia estar contaminado por cura, porque golpe desfeito por cura contaria como
## golpe a mais. Vale para uma regua que conta pancadas ate o colapso; **esta nao
## e essa** — ela e a razao `max_hp` sobre `dano por turno de inimigo que
## machuca`, e cura acontece em turno de HEROI e vai para balde proprio. Mas isso
## e raciocinio sobre o proprio instrumento, que e exatamente o que nao se aceita
## nesta casa, entao mede-se.
##
## A COMPOSICAO SE CONFERE POR SAIDA E NAO POR NOME. Curandeiro escondido por
## ANCORA ja contaminou duas reguas neste projeto: o Kobbin curava em grupo por
## `cantico` e o Bill tambem, e os dois estavam num grupo rotulado "sem
## curandeiro". Entao o criterio e: rodar e exigir **`lancamentos de cura` e
## `cura recebida` iguais a ZERO**. Se nao vierem zero, o grupo nao esta limpo e
## o numero nao se usa. Ver [[kit-montado-e-a-verdade]].
const GRUPO_SEM_CURA := ["Lu", "Mirim", "Juka", "Ronin", "Alan"]

## O GRUPO DA CALIBRAÇÃO — decisão do diretor, 17/10/2026.
##
## Nem o "com cura" que eu vinha usando, nem o sem cura nenhuma, e o motivo é de
## registro e não de gosto: **o projeto decidiu em setembro que "só o Reger
## cura"**. Mas o Kobbin cura por âncora `cantico` e o Bill por `vigilia` — a
## mesma do Reger —, **sem ninguém ter escolhido**. Então o grupo com os três não
## é "o jogo como ele é": é o jogo **mais duas curas que contradizem uma decisão
## registrada**, e calibrar contra elas seria desenhar em cima de um defeito.
## Zero cura seria desenhar em cima de um jogo que não existe, porque o Reger
## existe de propósito. O meio certo é o projeto como foi decidido: **um
## curandeiro, o Reger**, mais quatro de âncora conferida que não curam.
##
## CONFERE-SE PELA SAÍDA: a linha `QUEM curou` tem de trazer **só o Reger**. Se
## aparecer outro autor, o grupo não serve e há uma quarta fonte que ninguém
## achou.
const GRUPO_DA_CALIBRACAO := ["Reger", "Lu", "Mirim", "Juka", "Ronin"]

const SEMENTES := [11, 23, 37, 49, 61, 73, 87, 99, 103, 117]

## AMOSTRA EXTRA, para o cenário que rende poucos golpes por luta.
##
## O VII do elenco real tem 3 inimigos e luta de 4,2 rodadas contra 12,6 do IV:
## dez lutas lá rendem 93 golpes de bicho contra 177 do IV, e a elasticidade
## medida saiu **0,86** — abaixo do que a própria fórmula permite, ou seja ou é
## ruído ou a fórmula não vale ali. Tratar como ruído é razoável e **razoável
## não é medido**. Então o cenário que pede mais amostra leva mais sementes, até
## a contagem de golpes ficar comparável, antes de qualquer número de lá ser
## usado para cravar amplitude.
##
## São sementes NOVAS e não repetições: repetir semente fixa devolve a mesma
## batalha por construção, e o piso de ruído de uma bancada semeada está entre
## CONJUNTOS de sementes, nunca entre corridas repetidas.
const SEMENTES_EXTRA := [131, 149, 157, 167, 179, 191, 199, 211, 223, 227,
	233, 241, 251, 263, 271, 277, 281, 293, 307, 311]
const LADOS := ["inimigo", "heroi"]

## ONDE NA FAIXA O GRUPO E MEDIDO, e por que isto precisou de nome.
##
## `Escalonamento.faixa_do_grupo` devolve **[minimo, maximo]** do nivel esperado
## do grupo. Estas bancadas usavam `faixa[1]` — o TOPO — e ninguem escolheu isso:
## a linha foi copiada do `_prova_escalonamento.gd`, onde `faixa[1]` se chama
## `referencia` e existe para ser o CENTRO de `DESVIOS := [-4, 0, 4, 8]`. As
## copias trouxeram a linha e deixaram os desvios para tras, e o topo da faixa
## virou "o nivel esperado" por heranca.
##
## Isso importa porque em 10/10/2026 a regua do SISTEMAS mediu uma masmorra no
## **piso** da faixa e perdeu 3 de 18 lutas, enquanto estas bancadas mediam o
## **topo** e ganhavam 30 de 30. Tres niveis de diferenca podem ser a explicacao
## inteira — e nesse caso nenhuma das duas estava medindo dificuldade: estavam
## medindo sub-nivelamento, uma pelo piso e outra pelo teto.
##
## Fica como constante com nome para a pergunta voltar a ser respondivel sem
## arqueologia. O que ela NAO responde: em que nivel o roteiro diz que o jogador
## chega. Essa e pergunta de projeto e nao de bancada.
const NIVEL_NO_PISO := false

## Nos do tabuleiro que a bancada acende a mao. Sem progresso,
## `UnitFactory.do_personagem` da so a assinatura e a habilidade da ancora — nos
## de rede nao entram, e a Lamina Arremessada e no de rede. Acender aqui mede o
## PESO, nao se o jogador chega ao no: essa e outra pergunta, e nao e esta.
const NOS_ACESOS := {"Léo": ["leo_sangria"]}

## O grupo cheio nao exercita o abate: `bruto >= alvo.hp` quer um golpe que
## FECHA, e golpe de 23 a 40 nao fecha heroi inteiro. Entao mede-se tambem com
## o grupo a beira da morte — nao para dizer que o jogo e assim, mas porque um
## zero medido onde o termo nao pode disparar nao e medida do termo, e isso ja
## custou uma noite nesta casa com os 2% de MP fora da faixa.
const CONDICOES := [
	{"nome": "grupo cheio", "vida": 1.0},
	{"nome": "grupo a beira da morte", "vida": 0.10},
]

## Folga do fechamento. Nao e tolerancia de medida: e so o erro de ponto
## flutuante de somar os mesmos termos em ordem diferente.
const FOLGA := 0.01

const TERMOS := ["dano", "costas", "matar", "provocado", "foco", "chefe_cura",
	"condicao", "reflexo", "atacar", "altura", "aproximar", "ameaca", "aglomerar"]


func _init() -> void:
	_anunciar_de_onde_vem_o_grupo()
	print("== FRACAO DE CADA PESO NA NOTA — trechos I, IV, VII ==")
	print("   os dois lados, so acao de golpe, tudo verificado por fechamento")
	print("   cada cenario leva um tanque: e a unica ficha que concede provocacao")
	for cen: Dictionary in CENARIOS:
		_um_trecho(cen)
	print("")
	print("== as duas fronteiras do trio ==")
	print("   matar x costas: impossivel cruzar (piso de acerto deixa o abate em 21 contra 12)")
	print("   matar x provocado: cruzavel abaixo de chance 0,583 — medido acima, lado por lado")
	print("")
	print("== QUANTOS GOLPES UM HEROI AGUENTA, e quantos turnos de perigo a luta tem ==")
	print("   SEGUNDO INSTRUMENTO, independente do de cima: nao chama `_avaliar`, nao")
	print("   quebra termo nenhum, nao usa `dano_esperado`. Le so a VIDA no jogo, antes")
	print("   e depois de cada turno. Se os dois instrumentos disserem a mesma coisa por")
	print("   caminhos que nao se encostam, a conclusao fica de pe sem depender de nenhum.")
	print("   'turno de perigo' = turno que termina com algum heroi abaixo de 40%% de vida.")
	print("   Grupo CHEIO sempre: a pergunta e sobre a luta comum, nao sobre a excecao.")
	## OS DOIS GRUPOS NA MESMA CORRIDA, e nao em dias diferentes.
	##
	## Comparar numero de hoje com numero de anteontem ja custou caro nesta casa:
	## entre as duas corridas o mundo muda (elenco, desgaste, sorteio) e a
	## diferenca passa a ter duas causas possiveis e nenhuma separavel. Na mesma
	## corrida, a unica coisa que difere e o grupo.
	##
	## `com cura` tem **duas** fontes e nao uma: o Reger de proposito e o **Bill
	## por ancora `vigilia`, a mesma do Reger** — ninguem escolheu a segunda.
	## `sem cura` tem de sair com `lancamentos de cura` ZERO, e e assim que ele se
	## confere: pela saida, nunca pelo nome. Ver `GRUPO_SEM_CURA`.
	for cen: Dictionary in CENARIOS:
		_perigo(cen, GRUPO_DA_CALIBRACAO, "CALIBRACAO (so o Reger cura)")
		## O grupo antigo rodado DE NOVO, agora com a atribuicao por autor: nunca
		## se mediu QUEM curava nele, e a planura que ele mostra foi atribuida ao
		## Bill sem prova. O Leo tem SEDE, que devolve vida ao bater e que esta
		## contabilidade conta como cura — pode ser dele e nao do Bill.
		_perigo(cen, GRUPO, "ANTIGO (quem cura aqui?)")
	print("")
	print("  -- DETECTOR DE VAZAMENTO: toda ficha em nivel <= 9, onde a rampa de")
	print("     ofensa devolve exatamente 1,0. Se algum numero daqui se mexer com a")
	print("     amplitude da rampa, a rampa vazou. Ver `CONTROLE`.")
	_perigo(CONTROLE, GRUPO, "com cura (Reger + Bill por ancora)")
	quit()


## Vida somada de quem esta vivo numa lista.
func _vida_total(lista: Array) -> float:
	var t := 0.0
	for u: TacticalUnit in lista:
		if u != null and u.is_alive():
			t += u.hp
	return t


## A menor fracao de vida entre os herois vivos. 1.0 se nao houver ninguem — e
## nao 0.0, porque bando morto nao e bando em perigo, e um zero ali contaria
## como perigo justamente a luta que acabou.
func _menor_fracao(lista: Array) -> float:
	var menor := 1.0
	for u: TacticalUnit in lista:
		if u == null or not u.is_alive() or u.max_hp <= 0.0:
			continue
		menor = minf(menor, u.hp / u.max_hp)
	return menor


## TRANSBORDO DE CURA: o que a habilidade PROMETEU contra o que o bando GANHOU.
##
## A pergunta decide se um numero que esta hoje no STATUS como causa medida
## (cura rendendo x1,86 / x2,19 / x2,88 o dano) e promessa ou entrega. `curar`
## faz `hp = minf(max_hp, hp + quanto)` e devolve o que entrou; quem chama
## (`TacticsBattle._aplicar`) **descarta esse retorno**. Entao curar 60 em quem
## falta 20 restaura 20 e o nominal continua dizendo 60.
##
## O nominal aqui e o `g.cura` (e o `g.devolve_hp`) do PROPRIO motor, lido do
## array que `usar_habilidade` e `atacar` devolvem — nao uma formula minha. O
## entregue e a soma das subidas de vida de todas as unidades em volta do turno.
## Os dois lados entram: cura de bicho transborda pelo mesmo mecanismo.
##
## PRE-REGISTRO DO DIRETOR, antes do numero: razao entre 1,5 e 2,5, e CRESCENDO
## com o trecho, porque quanto mais saudavel o bando mais cura transborda. Se a
## razao for plana, o mecanismo dele esta errado mesmo que o numero bata.
##
## MEU PRE-REGISTRO, e ele contraria a minha propria hipotese: eu espero a razao
## **perto de 1**, com pouco transbordo. O motivo e aritmetico e eu o devia ter
## visto antes de propor o transbordo: `LIMIAR_DE_CURA := 0.72` faz o curandeiro
## so lancar quando alguem esta abaixo de 72% de vida, ou seja faltando pelo
## menos 28% do pote. Em 340 de vida isso e 95 pontos de espaco vazio, contra
## uma cura que entrega 27,6 em media. O espaco e tres vezes maior que o remendo,
## entao quase nada deveria transbordar. Se eu estiver certo, **a minha hipotese
## do transbordo cai e o x1,86 tem outra causa que nenhum de nos viu ainda.**
func _perigo(cen: Dictionary, grupo: Array, rotulo: String) -> void:
	var regiao := String(cen["regiao"])
	var faixa: Array = Escalonamento.faixa_do_grupo(regiao)
	if faixa.is_empty():
		return
	var nivel := int(faixa[0] if _no_piso() else faixa[1])

	var vida_heroi := 0.0
	var dano := 0.0
	var golpes := 0
	## OS DOIS TERMOS DA FORMULA, para saber quanto um fator no ataque rende de
	## fato. `TacticalCombat` faz `bruto = ofensa * poder - defesa * PESO_DEFESA`:
	## a defesa e SUBTRAIDA e nao escala quando eu multiplico o ataque. Logo um
	## fator F no dano **nao** pede fator F no ataque, e sim
	##   k = F - (F - 1) * D / O,   com O = ofensa e D = defesa * PESO_DEFESA.
	## Sem medir O e D nao da para pre-registrar o fator certo, so chutar.
	var ofensa_inimigo := 0.0
	var defesa_heroi := 0.0
	var fichas := 0
	var cura := 0.0
	var turnos := 0
	var turnos_inimigo := 0
	## Lancamento de cura = turno de heroi que AUMENTOU a vida do bando. Medido
	## pelo efeito e nao pelo tipo da habilidade de proposito: pega cura, item,
	## area e regeneracao sem eu ter de listar o que conta como curar. Ver a
	## hipotese que isto testa: a cura pode render muito por lancamento E pouco
	## no total, se for eficiente e RARA.
	var lancamentos_cura := 0
	var autores_de_cura := {}
	var cura_remendo := 0.0
	var cura_dreno := 0.0
	var cura_sem_origem := 0.0
	var cura_nominal := 0.0
	var cura_entregue := 0.0
	var curas_contadas := 0
	## O PISO SATURADO, para a pergunta da elasticidade. `TacticalCombat` faz
	## `g.dano = maxf(DANO_MINIMO, round(bruto))`, com `DANO_MINIMO = 1.0`: golpe
	## cuja ofensa nao vence a defesa sai valendo 1. Piso saturado e a explicacao
	## mais barata para elasticidade estranha, e e barata de medir — entao e a
	## primeira a ser descartada ou confirmada, antes de qualquer romance.
	## O recorte magico/fisico e por ELEMENTO e e aproximado: habilidade fisica
	## de elemento nao-fisico existe, e o `Golpe` nao carrega o `magico`. Serve
	## para saber se a conta do trecho e dominada por `mat` contra `mdf`, que tem
	## outro D/O e portanto outra elasticidade.
	var golpes_do_bicho := 0
	## A RÉGUA DIVIDIDA, por tipo de dano. Ver o bloco antes do print.
	var golpes_fis := 0
	var golpes_mag := 0
	var dano_fis := 0.0
	var dano_mag := 0.0
	var trocaram_de_coluna := 0
	## O 5.1 pede a coluna MAGICA repartida POR ATACANTE, e aqui ela sai
	## repartida nas DUAS colunas. Dividir so a coluna incomoda seria o
	## pre-registro vazando pela escolha do instrumento: o filtro extra no
	## resultado que me interessa e exatamente o vies que eu digo cobrar.
	##
	## Cada chave e um nome de bicho e guarda os quatro acumuladores do tipo
	## mais o papel. O dano ENTREGUE continua saindo da proporcao do nominal
	## do motor NO TURNO, e turno tem UM dono (`u`): a atribuicao nao inventa
	## nada, ela so para de somar donos diferentes no mesmo balde. Nenhuma
	## conta de cima muda — estes baldes sao COPIA, igual ao que a divisao
	## por tipo ja faz com o numerador combinado.
	var por_atacante := {}
	## E A REPARTICAO POR HABILIDADE, que e a unica que responde ESCOLHA.
	##
	## A reparticao por atacante disse QUEM bate. Ela nao diz por que o Dorso
	## de Gesso gastou 159 golpes num feitico que entrega 1 tendo ataque basico
	## que entrega uns 64 — nem por que as duas fichas fisicas do VII, com o
	## mesmo defeito na ficha, lancaram ZERO em 30 lutas.
	##
	## O QUE CONTA AQUI E O LANCAMENTO, nao o golpe. Habilidade de area rende
	## varios golpes por lancamento, entao contar golpe e dizer "escolheu" e
	## contar evento e chamar de volume. Os dois numeros saem, lado a lado.
	##
	## O lancamento conta mesmo quando NADA acerta: a escolha da IA aconteceu
	## antes do sorteio, e habilidade escolhida que errou tudo e exatamente o
	## caso que uma contagem por golpe apaga.
	##
	## A chave e atacante + habilidade porque as duas perguntas sao a mesma: a
	## mesma habilidade na mao de duas fichas e o achado do espelho.
	var por_habilidade := {}
	## ITEM 6.6: QUANTO CUSTA A DECISAO DA IA.
	##
	## O rabo de tempo de quadro (1 em 10 ao dobro do orcamento) nunca foi
	## atribuido a ninguem — "e a IA" esta a caminho de virar verdade por
	## repeticao, e nao ha medida em lugar nenhum. Aqui ela existe.
	##
	## INIMIGO E ALIADO SEPARADOS de proposito: no jogo de verdade quem decide
	## pelo aliado e o JOGADOR, e a `decidir` so roda por ele nesta bancada.
	## Somar os dois faria a amostra falar de um caminho que o jogo nao anda.
	var t_decidir_inimigo: Array[float] = []
	var t_decidir_aliado: Array[float] = []
	## A CONTAGEM DE TRIPLAS SO LIGA POR BANDEIRA (`--contar-triplas sim`), e a
	## corrida que conta NAO vale como cronometragem: a ramificacao a mais
	## dentro do laco quente da IA muda o tempo que ela mesma mediria. As duas
	## medidas existem juntas e se leem separadas.
	var contando := String(Snapshot.arg("--contar-triplas", "nao")) == "sim"
	var triplas_por_chamada: Array[float] = []
	var golpes_no_piso := 0
	var golpes_nao_fisicos := 0
	var turnos_perigo := 0
	var rodadas := 0
	var vitorias := 0
	var quedas := 0
	var lutas_com_perigo := 0

	for semente: int in _sementes(cen):
		var b := TacticsBattle.new(semente)
		var aliados: Array[TacticalUnit] = []
		for quem: String in grupo:
			var h := _montar_heroi(quem, nivel)
			aliados.append(h)
		var inimigos: Array[TacticalUnit] = []
		for id: String in cen["bichos"]:
			var ed := load("res://data/enemies/%s.tres" % id) as EnemyData
			if ed == null:
				continue
			inimigos.append(UnitFactory.do_inimigo(ed))
		b.iniciar("vaelthar", aliados, inimigos)
		for h: TacticalUnit in aliados:
			vida_heroi += h.max_hp
			defesa_heroi += h.def
		for e: TacticalUnit in inimigos:
			ofensa_inimigo += e.atk
		fichas += 1

		var teve_perigo := false
		var limite := 400
		while b.fase != TacticsBattle.Fase.FIM and limite > 0:
			limite -= 1
			var u := b.atual
			if u == null or not u.is_alive():
				b.avancar_turno()
				continue
			## A contabilidade e a DIFERENCA de vida do bando em volta do turno.
			## Medida em jogo de proposito: pega item, magia, area e veneno sem
			## reimplementar nenhuma conta do `TacticalCombat` — e portanto sem
			## herdar nenhum erro dele nem inventar um meu.
			var antes := _vida_total(aliados)
			## Vida de CADA unidade dos dois lados, para o transbordo: a subida
			## e por unidade, e somar por time perderia a cura de quem subiu
			## junto com outro que caiu no mesmo turno.
			var antes_de_cada := {}
			for q: TacticalUnit in (aliados + inimigos):
				antes_de_cada[q] = q.hp
			## O relogio fica COLADO na chamada: qualquer coisa entre as duas
			## leituras entra na conta como se fosse da IA.
			if contando:
				TacticsAI.triplas_avaliadas = 0
			var t0_decidir := Time.get_ticks_usec()
			var plano := TacticsAI.decidir(b, u)
			var ms_decidir := float(Time.get_ticks_usec() - t0_decidir) / 1000.0
			if contando and not u.is_ally:
				triplas_por_chamada.append(float(TacticsAI.triplas_avaliadas))
				## DEVOLVE AO REPOUSO na mesma passada: instrumento que fica ligado
				## depois da medida e o defeito que a cobranca da suite vigia.
				TacticsAI.triplas_avaliadas = -1
			if u.is_ally:
				t_decidir_aliado.append(ms_decidir)
			else:
				t_decidir_inimigo.append(ms_decidir)
			var golpes_saida: Array = []
			## A ESCOLHA DESTE TURNO, por nome. O ataque basico entra com nome
			## proprio porque e ele o padrao de comparacao: um feitico só e
			## escolha ruim contra o que o bicho faria sem ele.
			var id_hab := ""
			var basico_alcancava := false
			if plano != null:
				if plano.destino != u.cell:
					## Ver `TacticsAI.mover_pela_ia`: anda E tira a Muralha.
					TacticsAI.mover_pela_ia(b, u, plano.destino)
					u.moved = true
				## O BASICO ALCANCAVA ALGUEM DAQUI?
				##
				## Esta e a pergunta que separa os DOIS consertos opostos do item
				## 5.1: se o bicho lanca o feitico de piso TENDO o basico ao
				## alcance, a escolha e cega ao dano e o conserto e na decisao ou
				## na habilidade; se ele lanca por nao alcancar ninguem, o feitico
				## de piso e o comportamento CERTO de um bicho sem opcao e o
				## conserto e no alcance.
				##
				## A CONDICAO E DO MOTOR, copiada da propria IA
				## (`TacticsAI.gd:656`: `d >= 1 and d <= u.attack_range`), com a
				## mesma `BattleGrid.distancia` e a partir do tile de onde ele age.
				## Refazer a conta aqui seria proxy, e proxy ja fabricou uma
				## assimetria publicada nesta mesma bancada.
				##
				## Calculado DEPOIS do passo e ANTES da acao de proposito: o passo
				## muda de onde ele mede, e a acao mata heroi e mudaria quem esta
				## vivo para contar.
				for alvo_possivel: TacticalUnit in aliados:
					if alvo_possivel == null or not alvo_possivel.is_alive():
						continue
					var d_ate := BattleGrid.distancia(u.cell, alvo_possivel.cell)
					if d_ate >= 1 and d_ate <= u.attack_range:
						basico_alcancava = true
						break
				if plano.acao == "habilidade" and plano.habilidade != null:
					id_hab = plano.habilidade.id
					golpes_saida = b.usar_habilidade(plano.habilidade, plano.alvo)
				elif plano.acao == "atacar":
					## `atacar` devolve UM `Golpe` e `usar_habilidade` devolve
					## um array deles. A diferenca de forma e do motor; o Sede
					## do Leo devolve vida pelo ataque basico, entao este caso
					## nao pode ser ignorado.
					id_hab = "(ataque basico)"
					var um: TacticalCombat.Golpe = b.atacar(plano.alvo)
					if um != null:
						golpes_saida = [um]
			## O NOMINAL sai do motor, do proprio `Golpe` que ele devolveu.
			var prometido := 0.0
			## Nominal do motor NESTE turno, repartido por tipo. Serve de
			## proporcao para repartir o dano ENTREGUE, do mesmo jeito que os
			## dois baldes de cura ja fazem — ver `cura_remendo`/`cura_dreno`.
			var nom_fis := 0.0
			var nom_mag := 0.0
			## O lancamento, contado AQUI: antes do laco dos golpes, para nao
			## depender de nenhum acertar.
			if not u.is_ally and id_hab != "":
				var bl := _balde_da_habilidade(por_habilidade, u, id_hab)
				bl["lancamentos"] = int(bl["lancamentos"]) + 1
				if basico_alcancava:
					bl["com_basico"] = int(bl["com_basico"]) + 1
			var prometido_cura := 0.0
			var prometido_dreno := 0.0
			for g: TacticalCombat.Golpe in golpes_saida:
				if g == null:
					continue
				if g.cura > 0.0:
					prometido += g.cura
					prometido_cura += g.cura
				if g.devolve_hp > 0.0:
					prometido += g.devolve_hp
					prometido_dreno += g.devolve_hp
				## Censo do piso, so nos golpes do bicho que de fato acertaram.
				if not u.is_ally and g.acertou and g.dano > 0.0:
					golpes_do_bicho += 1
					if g.dano <= TacticalCombat.DANO_MINIMO:
						golpes_no_piso += 1
					if g.elemento != Elements.FISICO:
						golpes_nao_fisicos += 1
					## A DIVISAO SAI DA BANDEIRA DO MOTOR, nao do elemento.
					##
					## `g.magico` diz qual conta o `TacticalCombat` cobrou —
					## MAT/MDF ou ATK/DEF (`:182-183`). O elemento era PROXY: um
					## golpe fisico com elemento cairia na coluna errada. A linha
					## de baixo conta quantos golpes o proxy classificava errado,
					## porque conserto sem o tamanho do erro que ele conserta e fe.
					if g.magico != (g.elemento != Elements.FISICO):
						trocaram_de_coluna += 1
					var bal := _balde_do_atacante(por_atacante, u)
					var bh := _balde_da_habilidade(por_habilidade, u, id_hab)
					bh["golpes"] = int(bh["golpes"]) + 1
					bh["magico"] = g.magico
					if g.dano <= TacticalCombat.DANO_MINIMO:
						bh["no_piso"] = int(bh["no_piso"]) + 1
					if g.magico:
						golpes_mag += 1
						nom_mag += g.dano
						bal["golpes_mag"] = int(bal["golpes_mag"]) + 1
					else:
						golpes_fis += 1
						nom_fis += g.dano
						bal["golpes_fis"] = int(bal["golpes_fis"]) + 1
			if prometido > 0.0:
				var entrou := 0.0
				for q: TacticalUnit in (aliados + inimigos):
					var subiu := q.hp - float(antes_de_cada.get(q, q.hp))
					if subiu > 0.0:
						entrou += subiu
				cura_nominal += prometido
				cura_entregue += entrou
				curas_contadas += 1
			var depois := _vida_total(aliados)
			if not u.is_ally:
				turnos_inimigo += 1
				if depois < antes:
					dano += antes - depois
					golpes += 1
					## O numerador combinado continua sendo o mesmo de sempre;
					## o que se reparte e uma COPIA dele.
					var nom := nom_fis + nom_mag
					if nom > 0.0:
						dano_fis += (antes - depois) * nom_fis / nom
						dano_mag += (antes - depois) * nom_mag / nom
						var bd := _balde_do_atacante(por_atacante, u)
						var ent := antes - depois
						## SEM PROPORCAO AQUI, e de proposito: o turno tem UMA
						## escolha, entao o entregue do turno e inteiro dela. A
						## reparticao por tipo precisa de proporcao porque uma
						## habilidade so pode render golpes dos dois tipos; a
						## reparticao por habilidade nao precisa de nenhuma.
						if id_hab != "":
							var bq := _balde_da_habilidade(por_habilidade, u, id_hab)
							bq["dano"] = float(bq["dano"]) + ent
						bd["dano_fis"] = float(bd["dano_fis"]) + ent * nom_fis / nom
						bd["dano_mag"] = float(bd["dano_mag"]) + ent * nom_mag / nom
			elif depois > antes:
				cura += depois - antes
				lancamentos_cura += 1
				## OS DOIS BALDES, repartidos pela proporcao do NOMINAL do motor.
				##
				## `g.cura` e remendo lancado em alguem; `g.devolve_hp` e DRENO que
				## volta para quem bateu (Sede do Leo, Rapina do Alan). Esta conta
				## somava os dois, porque olhava so a subida de vida do bando num
				## turno de heroi — e a mistura fabricou uma semana de conclusao
				## errada: o grupo antigo parecia ter DOIS curandeiros, e a planura
				## da campanha foi atribuida a um curandeiro por engano. Medido
				## depois, o Bill nunca curou e a segunda fonte era a Sede do Leo —
				## no trecho IV, a fonte MAIOR (200 contra 159 do Reger).
				##
				## Reparte pela proporcao do nominal e nao por unidade, porque o
				## mesmo turno pode curar E drenar.
				var nom := prometido_cura + prometido_dreno
				if nom > 0.0:
					cura_remendo += (depois - antes) * prometido_cura / nom
					cura_dreno += (depois - antes) * prometido_dreno / nom
				else:
					cura_sem_origem += depois - antes
				## QUEM curou, e nao so quantas vezes.
				##
				## Contar lancamentos nao distingue "o Reger curou dez vezes" de
				## "o Reger curou cinco e alguem que nao devia curar curou
				## cinco". Duas reguas deste projeto foram contaminadas por
				## curandeiro escondido em ANCORA — o Kobbin por `cantico` e o
				## Bill por `vigilia`, a mesma do Reger —, e as duas acreditaram
				## no rotulo do grupo. Atribuir por autor e a unica forma de
				## conferir a composicao pela SAIDA em vez de pelo nome.
				autores_de_cura[u.unit_name] = int(
					autores_de_cura.get(u.unit_name, 0)) + 1
			turnos += 1
			if _menor_fracao(aliados) < 0.40:
				turnos_perigo += 1
				teve_perigo = true
			b.avancar_turno()
		rodadas += b.rodada
		if teve_perigo:
			lutas_com_perigo += 1
		## Vitoria aqui e "sobrou heroi de pe quando a batalha fechou". Nao
		## pergunto ao motor quem venceu de proposito: a bancada tem limite de
		## 400 turnos, e luta que estourou o limite nao e vitoria de ninguem —
		## este criterio a conta como derrota, que e o lado seguro do erro.
		if b.fase == TacticsBattle.Fase.FIM and _vivos(aliados) > 0:
			vitorias += 1
		for h: TacticalUnit in aliados:
			if not h.is_alive():
				quedas += 1

	var n := float(_sementes(cen).size())
	var media_vida := vida_heroi / (n * float(grupo.size()))
	var media_dano := dano / float(maxi(1, golpes))
	print("")
	print("  TRECHO %s (nivel %d) — %d lutas — GRUPO %s" % [cen["trecho"], nivel, int(n), rotulo])
	print("    vida media de heroi %.0f | dano medio por turno de inimigo que machuca %.1f" % [
		media_vida, media_dano])
	## AS DUAS RAZOES LADO A LADO, e a de cima fica para a de baixo ser julgada.
	##
	## POR TURNO (a antiga) divide o dano pelos turnos de inimigo que machucaram.
	## Ela tem um vies que eu declarei em 17/10 e que o diretor mostrou ser pior
	## do que eu achava: a media e tirada sobre os turnos que a luta POR ACASO
	## tem, e luta esticada dilui — os turnos do fim tem menos bicho vivo agindo.
	## Como a duracao varia **sistematicamente** entre os trechos (sem cura, 6,5
	## rodadas no IV contra 3,1 no VII), o vies **anda junto com a variavel que se
	## compara**. Vies que correlaciona com o que se mede nao e ruido: e o
	## resultado. A "inversao" entre IV e VII podia ser inteiramente dele.
	##
	## POR GOLPE (a nova) divide o mesmo dano pelo numero de golpes de bicho que
	## de fato machucaram. Turno sem bicho vivo nao produz golpe, entao a conta
	## deixa de depender de quantos turnos a luta teve.
	##
	## As duas ficam impressas de proposito: apagar a velha esconderia o tamanho
	## do vies, e o tamanho e que diz se a conclusao antiga sobrevive.
	var por_golpe := dano / float(maxi(1, golpes_do_bicho))
	print("    >>> GOLPES PARA DERRUBAR UM HEROI: %.1f (por GOLPE, %.1f de dano em %d golpes)" % [
		media_vida / maxf(0.01, por_golpe), por_golpe, golpes_do_bicho])
	print("        e pela razao ANTIGA, por turno: %.1f (%.1f de dano por turno que machuca)" % [
		media_vida / maxf(1.0, media_dano), media_dano])
	## A RÉGUA DIVIDIDA — e por que a combinada acima NAO sai.
	##
	## Em 27/10/2026 a linha de cima se mostrou uma media sobre populacao de
	## COMPOSICAO VARIAVEL: `TacticalCombat` cobra defesa no golpe fisico e NAO
	## cobra na magia, e a fracao de golpes nao-fisicos andou de 70% para 100%
	## quando o grupo enriqueceu. Resultado: no trecho VII o heroi ganhou 21% de
	## defesa e o dano POR GOLPE SUBIU, o que nenhuma conta do motor permite.
	## Enquanto a mistura e estavel a media funciona; quando a composicao anda,
	## a media anda e nada na saida diz por que.
	##
	## A combinada fica impressa para sempre porque e ela que mostra o TAMANHO
	## do vies — sem ela ninguem sabe se a divisao mudou a leitura em 2% ou em
	## 200%. Mesma regra da razao por turno acima.
	##
	## E CELULA SEM OBSERVACAO NAO IMPRIME NUMERO: se um dos dois tipos nao
	## acertou nenhum golpe, sai "SEM MEDIDA". Razao calculada sobre zero
	## observacao foi o que quase fez um 24,7 virar fato de projeto.
	print("        dividida: %s" % _regua_do_tipo("FISICO", dano_fis, golpes_fis, media_vida))
	print("        dividida: %s" % _regua_do_tipo("MAGICO", dano_mag, golpes_mag, media_vida))
	print("        (proxy do elemento classificava %d de %d golpes na coluna errada)" % [
		trocaram_de_coluna, golpes_do_bicho])
	## ITEM 5.1: A COLUNA REPARTIDA POR ATACANTE.
	##
	## A divisao por tipo consertou uma media sobre composicao variavel ENTRE
	## colunas e deixou a mesma doenca DENTRO de cada uma: no trecho IV os
	## quatro bichos tem `mat` de 18 a 72 (`data/enemies/*.tres`), e a magia
	## de um bicho de mat 18 nao e a mesma amostra que a de mat 72. A media da
	## coluna some os dois e nada na saida diz quantos golpes vieram de cada.
	##
	## Nao sai dali um mecanismo: sai de QUEM vem o golpe. O mecanismo, se
	## houver, e passo seguinte — `papel` vai impresso porque e dele que sai a
	## magia do bicho (`TacticalSkillbook.MAGIAS_DO_PAPEL`), e sem o papel a
	## linha nao diz de onde uma ficha fisica tirou um golpe magico.
	##
	## Cada celula passa pela MESMA `_regua_do_tipo` da coluna inteira, entao
	## balde sem golpe sai "SEM MEDIDA" e nao zero — e repartir multiplica os
	## baldes pequenos, que e precisamente onde razao sobre tres observacoes
	## viraria fato. A contagem de golpes vai na mesma linha de proposito.
	print("        por atacante (golpe contado em cada linha; as duas colunas):")
	if por_atacante.is_empty():
		print("          SEM MEDIDA — nenhum golpe de bicho acertou nesta celula")
	for nome: String in _nomes_por_magia(por_atacante):
		var bal: Dictionary = por_atacante[nome]
		var d_fis: float = bal["dano_fis"]
		var d_mag: float = bal["dano_mag"]
		var g_fis: int = bal["golpes_fis"]
		var g_mag: int = bal["golpes_mag"]
		print("          %s [papel %s]" % [nome, bal["papel"]])
		print("            %s" % _regua_do_tipo("FISICO", d_fis, g_fis,
			media_vida))
		print("            %s" % _regua_do_tipo("MAGICO", d_mag, g_mag,
			media_vida))
	## POR HABILIDADE: a coluna que responde ESCOLHA.
	##
	## `lanc` e quantas vezes a IA ESCOLHEU aquilo, e e o numero que importa:
	## conta antes de qualquer sorteio de acerto e nao e inflado por area.
	## `golpes` e quantos golpes sairam dali, e `golpes/lanc` acima de 1 e
	## area. `piso` e quantos desses golpes sairam valendo `DANO_MINIMO`.
	##
	## Habilidade escolhida que nao acertou nada aparece com lancamentos e
	## ZERO golpes, de proposito: e o caso que uma tabela por golpe apaga, e
	## pode ser a resposta do contraste do VII.
	## 6.6: o custo da decisao, com o TAMANHO do que foi medido na mesma
	## linha. Numero sem denominador nao se confere.
	print("        custo de TacticsAI.decidir, em %d lutas (%d turnos de inimigo):" % [
		n, turnos_inimigo])
	print("          INIMIGO (o caminho que o jogo anda): %s" % _percentis_ms(
		t_decidir_inimigo))
	print("          aliado  (so existe nesta bancada):   %s" % _percentis_ms(
		t_decidir_aliado))
	if contando:
		print("          TRIPLAS avaliadas por chamada de inimigo: %s" % (
			_percentis_crus(triplas_por_chamada)))
		print("          (esta corrida NAO vale como cronometragem: o contador"
			+ " esta ligado dentro do laco)")
	print("        por habilidade escolhida (lanc = escolhas da IA):")
	if por_habilidade.is_empty():
		print("          SEM MEDIDA — nenhum bicho escolheu acao nesta celula")
	for chave: String in _chaves_por_lancamento(por_habilidade):
		var bh: Dictionary = por_habilidade[chave]
		var lanc: int = bh["lancamentos"]
		var gol: int = bh["golpes"]
		var dn: float = bh["dano"]
		var piso: int = bh["no_piso"]
		var media_do_golpe := "SEM MEDIDA" if gol == 0 else "%.1f" % (dn / float(gol))
		## O TIPO SO E MEDIDO SE ALGUM GOLPE SAIU. `magico` e gravado dentro
		## do laco dos golpes, entao numa linha de ZERO golpes ele ainda e o
		## `false` do balde — e `false` impresso como "fisico" e PADRAO
		## disfarcado de medida. Foi assim que `anteparo_de_bruma`, que e
		## `tipo apoio` e nao resolve golpe nenhum, saiu rotulada "fisico"
		## na primeira corrida desta tabela.
		var tipo_medido := "SEM TIPO" if gol == 0 else (
			"magico" if bh["magico"] else "fisico")
		var com_b: int = bh["com_basico"]
		## `c/bas` = de quantos desses lancamentos o ataque BASICO alcancava
		## alguem. Alto num feitico de piso = escolha cega ao dano. Zero =
		## bicho sem opcao, e ai o feitico de piso e o certo.
		print("          %-40s %-8s lanc %4d (c/bas %4d) | golpes %4d | piso %4d | dano/golpe %s" % [
			chave, tipo_medido, lanc, com_b, gol, piso, media_do_golpe])
	## O e D medios, e o fator de ataque que cada fator de dano pediria.
	var med_o := ofensa_inimigo / (n * float(cen["bichos"].size()))
	var med_d := (defesa_heroi / (n * float(grupo.size()))) * 0.6
	var fator_dano := (media_vida / 8.0) / maxf(1.0, media_dano)
	print("    ofensa media de bicho %.0f | defesa de heroi x0,6 = %.0f | para 8 golpes o DANO pede x%.2f" % [
		med_o, med_d, fator_dano])
	print("    e o ATAQUE pede x%.2f para render isso (k = F - (F-1)*D/O)" % [
		fator_dano - (fator_dano - 1.0) * med_d / maxf(1.0, med_o)])
	print("    turnos de perigo (algum heroi abaixo de 40%% de vida): %d de %d turnos (%.1f%%)" % [
		turnos_perigo, turnos, 100.0 * float(turnos_perigo) / float(maxi(1, turnos))])
	print("    lutas que tiveram ALGUM turno de perigo: %d de %d" % [
		lutas_com_perigo, int(n)])
	print("    quedas de heroi %d em %d lutas | vitorias %d | %.1f rodadas por luta" % [
		quedas, int(n), vitorias, float(rodadas) / n])
	print("    cura recebida %.0f contra dano levado %.0f — razao x%.2f" % [
		cura, dano, cura / maxf(1.0, dano)])
	## AS DUAS GRANDEZAS LADO A LADO, na MESMA corrida. A de cima e total contra
	## total; a de baixo e por lancamento contra por turno de inimigo, que e a
	## forma do numero antigo (x1,86 / x2,19 / x2,88). Se as duas convivem, a
	## cura e eficiente e rara, e a raridade e mais um sintoma de que o bando nao
	## precisa curar. Se a cura for FREQUENTE e as duas nao fecharem, existe um
	## terceiro mecanismo que ninguem viu.
	var por_lancamento := cura / float(maxi(1, lancamentos_cura))
	var por_turno_inimigo := dano / float(maxi(1, turnos_inimigo))
	print("    lancamentos de cura %.1f por luta (%d em %d) | cura por lancamento %.1f" % [
		float(lancamentos_cura) / n, lancamentos_cura, int(n), por_lancamento])
	var quem_curou: Array[String] = []
	for nome: String in autores_de_cura:
		quem_curou.append("%s %d" % [nome, int(autores_de_cura[nome])])
	quem_curou.sort()
	print("    QUEM curou: %s" % [
		"ninguem" if quem_curou.is_empty() else ", ".join(quem_curou)])
	## OS DOIS BALDES IMPRESSOS SEPARADOS. Ver o comentario no laco: somar
	## remendo com dreno fabricou uma semana de conclusao errada, entao os dois
	## saem sempre lado a lado, com o total velho para a comparacao ser possivel.
	print("    REMENDO %.0f | DRENO %.0f | sem origem %.0f  (o total velho, somado, era %.0f)" % [
		cura_remendo, cura_dreno, cura_sem_origem, cura])
	print("    dano por turno de inimigo %.1f (%d turnos de inimigo) — cura por lancamento contra ele: x%.2f" % [
		por_turno_inimigo, turnos_inimigo, por_lancamento / maxf(0.01, por_turno_inimigo)])
	if golpes_do_bicho == 0:
		print("    PISO: nenhum golpe de bicho acertou — SEM MEDIDA, nao e zero")
	else:
		print("    PISO: %d de %d golpes de bicho sairam no DANO_MINIMO (%.1f%%) | nao-fisicos %d (%.0f%%)" % [
			golpes_no_piso, golpes_do_bicho,
			100.0 * float(golpes_no_piso) / float(golpes_do_bicho),
			golpes_nao_fisicos,
			100.0 * float(golpes_nao_fisicos) / float(golpes_do_bicho)])
	## TRANSBORDO. Ver o bloco de pre-registro acima de `_perigo`.
	if curas_contadas == 0:
		print("    TRANSBORDO: nenhuma cura com nominal declarado — SEM MEDIDA, nao e zero")
	else:
		print("    TRANSBORDO: prometido %.0f contra entregue %.0f em %d curas — razao x%.2f (%.0f%% transbordou)" % [
			cura_nominal, cura_entregue, curas_contadas,
			cura_nominal / maxf(1.0, cura_entregue),
			100.0 * (1.0 - cura_entregue / maxf(1.0, cura_nominal))])



## Uma ponta da regua dividida. Devolve texto e nao numero de proposito: o caso
## "nenhum golpe deste tipo acertou" tem de sair escrito, e nao como zero nem
## como razao sobre denominador inventado.
func _regua_do_tipo(tipo: String, dano_tipo: float, golpes_tipo: int,
		media_vida: float) -> String:
	if golpes_tipo == 0:
		return "%s: SEM MEDIDA — nenhum golpe deste tipo acertou, nao e zero" % tipo
	var por_golpe := dano_tipo / float(golpes_tipo)
	if por_golpe <= 0.0:
		return "%s: SEM MEDIDA — %d golpes acertaram e nenhum tirou vida" % [
			tipo, golpes_tipo]
	return "%s %.1f golpes para derrubar (%.1f de dano em %d golpes)" % [
		tipo, media_vida / por_golpe, por_golpe, golpes_tipo]

## O balde deste atacante, criado na primeira vez que ele acerta. Dicionario
## e tipo de referencia em GDScript, entao quem chama escreve no balde de
## dentro do mapa sem ter de guardar de volta.
##
## O `papel` entra junto e NAO e redundante com o nome: e o papel que decide
## quais magias o bicho recebe (`Bestiario.habilidades_de` ->
## `TacticalSkillbook.magias_do_papel`), e a leitura da linha depende disso.
func _balde_do_atacante(mapa: Dictionary, u: TacticalUnit) -> Dictionary:
	if not mapa.has(u.unit_name):
		mapa[u.unit_name] = {"golpes_fis": 0, "golpes_mag": 0,
			"dano_fis": 0.0, "dano_mag": 0.0, "papel": u.papel}
	var b: Dictionary = mapa[u.unit_name]
	return b


## O balde desta habilidade NA MAO DESTE BICHO. A chave junta os dois porque a
## mesma habilidade em fichas de papel oposto e o proprio achado: `canto_de_areia`
## entrega 46 na Garganta e 1 no Dorso.
func _balde_da_habilidade(mapa: Dictionary, u: TacticalUnit,
		id_hab: String) -> Dictionary:
	var chave := "%s / %s" % [u.unit_name, id_hab]
	if not mapa.has(chave):
		mapa[chave] = {"lancamentos": 0, "golpes": 0, "dano": 0.0,
			"no_piso": 0, "magico": false, "com_basico": 0}
	var b: Dictionary = mapa[chave]
	return b


## Os nomes do maior para o menor numero de golpes MAGICOS. E ordem de
## LEITURA e nada mais: nenhuma conta desta bancada depende dela, e o nome
## da funcao diz por qual coluna ela ordena para ninguem ler a ordem como
## ranking de ameaca.
func _nomes_por_magia(mapa: Dictionary) -> Array:
	var restam: Array = mapa.keys()
	var saida: Array = []
	while not restam.is_empty():
		var melhor: int = 0
		for i: int in range(restam.size()):
			var bi: Dictionary = mapa[restam[i]]
			var bm: Dictionary = mapa[restam[melhor]]
			if int(bi["golpes_mag"]) > int(bm["golpes_mag"]):
				melhor = i
		saida.append(restam[melhor])
		restam.remove_at(melhor)
	return saida


## Percentis de uma amostra de tempos, em milissegundos.
##
## Devolve TEXTO e nao numero: amostra vazia tem de sair ESCRITA, porque
## "0,000 ms" parece medida plausivel e valor inicial que parece medida e o
## disfarce que nenhum olhar de revisao desfaz. Foi assim que `false` virou
## "fisico" em 13 linhas desta mesma bancada, hoje.
##
## O p95 esta aqui porque e nele que o criterio do item 6.6 foi declarado,
## ANTES da medida: acima de 16,7 ms derruba quadro, abaixo de 5 ms a
## suspeita morre. Os outros percentis vao junto para a leitura nao depender
## de um corte so.
func _percentis_ms(v: Array[float]) -> String:
	if v.is_empty():
		return "SEM MEDIDA — nenhuma chamada cronometrada, nao e zero"
	var c := v.duplicate()
	c.sort()
	var n_am := c.size()
	## QUANTAS ESTOURARAM O ORCAMENTO, contadas e nao inferidas do percentil.
	## O criterio do 6.6 e sobre ESTOURAR quadro, e percentil nao diz quantas
	## passaram de um corte — diz onde esta o corte. Sao perguntas diferentes,
	## e deduzir uma da outra e inventar o numero que falta.
	var acima_do_quadro := 0
	var acima_do_dobro := 0
	for t: float in c:
		if t > 16.7:
			acima_do_quadro += 1
		if t > 33.4:
			acima_do_dobro += 1
	return ("n=%d | mediana %.3f | p90 %.3f | p95 %.3f | p99 %.3f | pior %.3f ms"
			+ " | >16,7ms: %d (%.2f%%) | >33,4ms: %d") % [
		n_am, c[n_am / 2], c[int(n_am * 0.90)], c[int(n_am * 0.95)],
		c[int(n_am * 0.99)], c[n_am - 1], acima_do_quadro,
		100.0 * float(acima_do_quadro) / float(n_am), acima_do_dobro]


## Percentis de uma amostra sem unidade (contagens). Mesma regra do
## `_percentis_ms`: amostra vazia sai ESCRITA e nao como zero.
func _percentis_crus(v: Array[float]) -> String:
	if v.is_empty():
		return "SEM MEDIDA — a bandeira --contar-triplas nao ligou, nao e zero"
	var c := v.duplicate()
	c.sort()
	var n_am := c.size()
	var soma := 0.0
	for x: float in c:
		soma += x
	return "n=%d | media %.0f | mediana %.0f | p95 %.0f | pior %.0f" % [
		n_am, soma / float(n_am), c[n_am / 2], c[int(n_am * 0.95)], c[n_am - 1]]


## As chaves do maior para o menor numero de LANCAMENTOS. Ordem de leitura.
func _chaves_por_lancamento(mapa: Dictionary) -> Array:
	var restam: Array = mapa.keys()
	var saida: Array = []
	while not restam.is_empty():
		var melhor: int = 0
		for i: int in range(restam.size()):
			var bi: Dictionary = mapa[restam[i]]
			var bm: Dictionary = mapa[restam[melhor]]
			if int(bi["lancamentos"]) > int(bm["lancamentos"]):
				melhor = i
		saida.append(restam[melhor])
		restam.remove_at(melhor)
	return saida


func _vivos(lista: Array) -> int:
	var c := 0
	for u: TacticalUnit in lista:
		if u != null and u.is_alive():
			c += 1
	return c


## Poe na mao do heroi os nos de rede que a bancada precisa. Ver `NOS_ACESOS`.
## Nao passa pelo tabuleiro de propósito: `adquirir` cobra AP, pre-requisito e
## caminho andado, e eu nao quero que a medida do peso dependa de eu ter
## reimplementado a progressao certa. O que entra e o dicionario final de
## `habilidade_do_grid`, que e o MESMO que o jogo monta — inclusive o merge com
## `AJUSTES_DE_IDENTIDADE`, que e onde vive o `provoca` do Leo.
## ONDE, DENTRO DA FAIXA, o grupo é montado — e é escolha, não natureza.
##
## `faixa[1]` é o TOPO da faixa declarada do grupo, e esta bancada rodou nele
## desde sempre. É o ponto MAIS FAVORÁVEL AO HERÓI de uma faixa legítima, e o
## cabeçalho antigo dizia "grupo e bichos no nivel 19", afirmando paridade onde
## o desenho declara desnível. A montagem está certa; a frase ao lado do número
## é que mentia — e foi ela que fez uma conclusão soar mais forte do que a
## medida sustenta.
##
## Fica como ARGUMENTO e não só como constante, para as duas pontas da faixa
## saírem na mesma rodada sem editar o arquivo: o cliente decide sobre a FAIXA,
## não sobre um ponto dela.
func _no_piso() -> bool:
	return bool(Snapshot.arg("--nivel-na-faixa", "topo") == "piso") \
			or (NIVEL_NO_PISO and Snapshot.arg("--nivel-na-faixa", "") == "")


## O cabeçalho do trecho, dizendo ONDE na faixa o grupo está.
func _onde_na_faixa(faixa: Array, nivel: int) -> String:
	return "grupo no nivel %d (%s da faixa [%d,%d])" % [
		nivel, "PISO" if _no_piso() else "TOPO", int(faixa[0]), int(faixa[1])]


## E os níveis que os bichos de fato têm, com o desnível escrito por extenso.
##
## A ficha do inimigo é ABSOLUTA (ver `UnitFactory.do_inimigo`): o nível dela
## não é ajustado para o trecho, e nesta bancada ninguém o ajusta. Então dizer
## "bichos no nivel 19" era falso — as fichas do IV estão em 15 a 18. O desnível
## sai escrito porque é ele que o leitor precisa para não ler a medida como luta
## de igual para igual.
func _niveis_dos_bichos(cen: Dictionary, regiao: String, nivel: int) -> String:
	var niveis: Array[int] = []
	for id: String in cen["bichos"]:
		var ed := load("res://data/enemies/%s.tres" % id) as EnemyData
		if ed != null:
			niveis.append(int(ed.level))
	if niveis.is_empty():
		return "SEM FICHA DE BICHO — nada a comparar"
	niveis.sort()
	var faixa_b: Array = Escalonamento.faixa_dos_bichos(regiao)
	var menor := nivel - niveis[niveis.size() - 1]
	var maior := nivel - niveis[0]
	var texto := ", ".join(PackedStringArray(niveis.map(
		func(n: int) -> String: return str(n))))
	return "contra bichos nos niveis %s (ficha absoluta%s) — o heroi esta de %d a %d niveis ACIMA" % [
		texto,
		"" if faixa_b.is_empty() else ", faixa de bicho [%d,%d]" % [
			int(faixa_b[0]), int(faixa_b[1])],
		menor, maior]


## ANUNCIA EM QUE RÉGUA a corrida está, e mede o lado INIMIGO para provar que
## ele não andou junto.
##
## O anúncio existe porque a primeira corrida de três réguas de 26/10 saiu com
## os TRÊS números iguais: `Snapshot.arg` lê `OS.get_cmdline_user_args()`, que
## só vê o que vem depois de `--`, e espera `--grupo-de valor` com ESPAÇO. Eu
## passei `--grupo-de=jogo` sem o `--` e rodei "seco" três vezes sem saber.
## Número igual nas três colunas não é achado de que o progresso não importa: é
## a chave não tendo virado. Bancada que não diz qual ramo tomou deixa isso
## passar, e já me custou uma tarde antes.
##
## A IMPRESSÃO DO LADO INIMIGO é condição do diretor: se o bicho mudasse junto
## com o herói, a comparação teria duas peças andando e nenhum dos três números
## significaria o que se quer que signifique. A digital tem de sair IDÊNTICA nas
## três corridas.
func _anunciar_de_onde_vem_o_grupo() -> void:
	var de := String(Snapshot.arg("--grupo-de", "seco"))
	var rotulo: String = {
		"seco": "SEM PROGRESSO (o que foi publicado)",
		"jogo": "PELO FUNIL DO JOGO (piso do jogador: nucleo + no de entrada)",
		"roda": "RODA INTEIRA ACESA (teto declarado, nao e caminho de jogo)",
	}.get(de, "DESCONHECIDO '%s' — caiu no seco" % de)
	print("== GRUPO MONTADO: %s | NIVEL NO %s DA FAIXA ==" % [
		rotulo, "PISO" if _no_piso() else "TOPO"])
	var hp := 0
	var atk := 0
	var mat := 0
	var fichas := 0
	for cen: Dictionary in CENARIOS:
		for id: String in cen["bichos"]:
			var ed := load("res://data/enemies/%s.tres" % id) as EnemyData
			if ed == null:
				continue
			var u := UnitFactory.do_inimigo(ed)
			fichas += 1
			hp += u.max_hp
			atk += u.atk
			mat += u.mat
	print("   lado INIMIGO (tem de ser igual nas tres reguas): %d fichas, hp %d, atk %d, mat %d" % [
		fichas, hp, atk, mat])
	print("")


## De onde SAI o grupo, e são três lugares diferentes de propósito.
##
## A pergunta do diretor em 26/10: os números que esta bancada publicou saíram
## de `do_personagem(quem, nivel)`, **sem progresso** — e o jogador nunca tem
## herói sem progresso. Medido no funil do jogo (`PartyLoadout.unidade`), a Lu
## de nível 8 sai com 33 de agilidade e aqui saía com 30; o +3 vem do nó de
## ENTRADA, que `semear()` acende desde 22/09/2026.
##
## As três colunas, e nenhuma delas se chama "o jogador":
##   "seco" — sem progresso. É O QUE FOI PUBLICADO, e fica sendo o padrão para
##            a linha publicada continuar reproduzível enquanto não houver com
##            que substituí-la;
##   "jogo" — o funil do jogo, `PartyLoadout.unidade`: núcleo + nó de entrada.
##            É o PISO do jogador, o que ele tem no nível 1 sem gastar nada;
##   "roda" — roda inteira acesa. TETO declarado meu: não existe caminho de
##            jogo que acenda a roda sozinho, porque acender é o jogador
##            gastando AP na tela. Inventar "o jogador do nível 20" seria
##            caminho novo, e caminho novo não tem cobrança por construção.
## O jogador real mora ENTRE o piso e o teto.
##
## ARMA E VESTES ENTRAM VAZIAS no modo "jogo" de propósito: o funil equipa pelo
## que o save tiver, e equipamento mudando junto faria a comparação medir duas
## diferenças ao mesmo tempo. Aqui a única diferença entre as colunas é o
## progresso.
func _montar_heroi(quem: String, nivel: int) -> TacticalUnit:
	var h: TacticalUnit
	match String(Snapshot.arg("--grupo-de", "seco")):
		"jogo", "roda":
			var l := PartyLoadout.sugestao()
			l.nivel = nivel
			if String(Snapshot.arg("--grupo-de", "seco")) == "roda":
				var p := l.progresso_de(quem)
				p.adquiridos.assign(ProgressionGraph.obter(quem).ordem)
			h = l.unidade(quem, "", [])
		_:
			h = UnitFactory.do_personagem(quem, nivel)
	_acender_nos(h, quem)
	return h


func _acender_nos(u: TacticalUnit, quem: String) -> void:
	if not NOS_ACESOS.has(quem):
		return
	var lista: Array[TacticalSkill] = []
	for s: TacticalSkill in u.skills:
		lista.append(s)
	for id: String in NOS_ACESOS[quem]:
		var d: Dictionary = NodeCatalog.habilidade_do_grid(id)
		if d.is_empty():
			continue
		lista.append(TacticalSkill.criar(d))
	u.definir_habilidades(lista)


## As sementes deste cenario. Ver `SEMENTES_EXTRA`: o cenario que rende poucos
## golpes por luta pede mais lutas, e isso e propriedade do cenario e nao da
## bancada — por isso mora no dicionario dele e nao numa constante global.
func _sementes(cen: Dictionary) -> Array:
	if bool(cen.get("mais_amostra", false)):
		return SEMENTES + SEMENTES_EXTRA
	return SEMENTES


## Um acumulador vazio. Um por lado, por trecho.
func _pool() -> Dictionary:
	var p := {"soma": {}, "vezes": {}, "modulos": 0.0, "decisoes": 0,
		"fora": 0, "golpes_abertos": 0, "decisoes_abertas": 0,
		"planos_divergentes": 0, "matar_menor": 0, "matar_presente": 0,
		"pior_matar": 999.0, "maior_ameaca": 0.0, "dano_area": 0.0,
		"vezes_area": 0, "soma_agi": 0.0, "soma_chance": 0.0, "vezes_golpe": 0,
		## CENSO DE VIDA DO ALVO. A pergunta que decide se o zero do abate mede
		## o peso ou mede o cenario: em quantas decisoes existia alvo com vida
		## baixa o bastante para um golpe fechar? Sem isto, "o abate nunca
		## disparou" e ambiguo entre "peso morto" e "ninguem chegou perto de
		## morrer", e os dois pedem coisas opostas.
		"alvo_mais_fraco": 99999.0, "decisoes_com_alvo_fraco": 0,
		"decisoes_com_alvo_fechavel": 0}
	for t: String in TERMOS:
		p["soma"][t] = 0.0
		p["vezes"][t] = 0
	return p


func _juntar(acc: Dictionary, novo: Dictionary) -> void:
	for t: String in TERMOS:
		acc["soma"][t] = float(acc["soma"][t]) + float(novo["soma"][t])
		acc["vezes"][t] = int(acc["vezes"][t]) + int(novo["vezes"][t])
	for k: String in ["modulos", "dano_area", "soma_agi", "soma_chance"]:
		acc[k] = float(acc[k]) + float(novo[k])
	for k: String in ["decisoes", "fora", "golpes_abertos", "decisoes_abertas",
			"planos_divergentes", "matar_menor", "matar_presente", "vezes_area",
			"vezes_golpe", "decisoes_com_alvo_fraco", "decisoes_com_alvo_fechavel"]:
		acc[k] = int(acc[k]) + int(novo[k])
	acc["alvo_mais_fraco"] = minf(float(acc["alvo_mais_fraco"]),
		float(novo["alvo_mais_fraco"]))
	acc["pior_matar"] = minf(float(acc["pior_matar"]), float(novo["pior_matar"]))
	acc["maior_ameaca"] = maxf(float(acc["maior_ameaca"]), float(novo["maior_ameaca"]))


func _um_trecho(cen: Dictionary) -> void:
	var regiao := String(cen["regiao"])
	var faixa: Array = Escalonamento.faixa_do_grupo(regiao)
	if faixa.is_empty():
		print("  regiao %s sem faixa — trecho pulado" % regiao)
		return
	var nivel := int(faixa[0] if _no_piso() else faixa[1])

	print("")
	print("== TRECHO %s (%s) — %s ==" % [
		cen["trecho"], regiao, _onde_na_faixa(faixa, nivel)])
	print("   %s" % _niveis_dos_bichos(cen, regiao, nivel))
	for cond: Dictionary in CONDICOES:
		var acc := {}
		for lado: String in LADOS:
			acc[lado] = _pool()
		var com_provocacao := 0
		for semente: int in _sementes(cen):
			var r := _uma_batalha(cen, nivel, semente, cond)
			com_provocacao = int(r["com_provocacao"])
			for lado: String in LADOS:
				_juntar(acc[lado], r[lado])
		print("")
		print(" ## %s — herois com provocacao em mao: %d (se for 0, as ordens 1 e 2 sao vacuas)" % [
			String(cond["nome"]).to_upper(), com_provocacao])
		for lado: String in LADOS:
			_imprimir(lado, acc[lado])


func _imprimir(lado: String, a: Dictionary) -> void:
	var decisoes := int(a["decisoes"])
	print("  -- quem pontua: %s --  decisoes com golpe %d | fora da conta (apoio/cura/item/regra) %d" % [
		lado.to_upper(), decisoes, int(a["fora"])])
	print("     FECHAMENTO — golpes abertos %d | decisoes abertas %d | planos divergentes %d" % [
		int(a["golpes_abertos"]), int(a["decisoes_abertas"]), int(a["planos_divergentes"])])
	if int(a["golpes_abertos"]) > 0 or int(a["decisoes_abertas"]) > 0 \
			or int(a["planos_divergentes"]) > 0:
		print("     >>> O INSTRUMENTO NAO FECHOU. Fracoes SUSPENSAS neste lado.")
		print("     >>> Nao leia os numeros abaixo e nao me deixe reporta-los.")
	if decisoes == 0:
		print("     nenhuma decisao de golpe — nada a repartir")
		return

	print("     %-11s | %8s | %8s | %s" % ["peso", "fracao", "media", "quando aparece"])
	for t: String in TERMOS:
		var n := int(a["vezes"][t])
		if n == 0:
			continue
		print("     %-11s | %7.1f%% | %8.2f | %7.2f em %d de %d (%.0f%%)" % [
			t, 100.0 * absf(float(a["soma"][t])) / maxf(0.001, float(a["modulos"])),
			float(a["soma"][t]) / float(decisoes), float(a["soma"][t]) / float(n),
			n, decisoes, 100.0 * float(n) / float(decisoes)])

	## A resposta da ordem, dita em palavras e nao em tabela, porque a pergunta
	## e binaria e tabela deixa quem le concluir sozinho.
	var m_prov := float(a["soma"]["provocado"]) / float(maxi(1, int(a["vezes"]["provocado"])))
	var m_cost := float(a["soma"]["costas"]) / float(maxi(1, int(a["vezes"]["costas"])))
	var m_matar := float(a["soma"]["matar"]) / float(maxi(1, int(a["vezes"]["matar"])))
	var m_dano := float(a["soma"]["dano"]) / float(maxi(1, int(a["vezes"]["dano"])))
	if int(a["vezes"]["provocado"]) == 0:
		print("     ordem 1 e 2: provocacao NAO apareceu neste lado — ficam SEM MEDIDA aqui.")
		print("        e vacuidade, nao aprovacao. Ver o cabecalho: so ficha de tanque concede.")
	else:
		print("     ordem 1 (provocado ACIMA de costas): %s — %.1f contra %.1f" % [
			"OK" if m_prov > m_cost else "INVERTIDA", m_prov, m_cost])
		if int(a["vezes"]["matar"]) == 0:
			print("     ordem 2 (provocado ABAIXO de matar): SEM MEDIDA — o abate nao disparou nenhuma vez.")
		else:
			print("     ordem 2 (provocado ABAIXO de matar): %s — %.1f contra %.1f" % [
				"OK" if m_matar > m_prov else "INVERTIDA", m_prov, m_matar])
	print("     abate: apareceu em %d golpes, abaixo dos 35 da provocacao em %d; pior chance deu abate de %.1f" % [
		int(a["matar_presente"]), int(a["matar_menor"]),
		float(a["pior_matar"]) if int(a["matar_presente"]) > 0 else 0.0])
	print("     censo de vida — alvo mais fraco visto %.0f de vida | alvo com 40 ou menos em %d decisoes | alvo FECHAVEL num golpe em %d" % [
		float(a["alvo_mais_fraco"]), int(a["decisoes_com_alvo_fraco"]),
		int(a["decisoes_com_alvo_fechavel"])])
	print("     ordem 3 (ameaca ABAIXO de atacar): %s — maior |ameaca| vista %.1f contra os 100 de atacar" % [
		"OK" if float(a["maior_ameaca"]) < TacticsAI.PESO_PODER_ATACAR else "INVERTIDA",
		float(a["maior_ameaca"])])
	print("     agilidade do atacante menos a do alvo: %+.1f em media | chance media %.3f (%d golpes)" % [
		float(a["soma_agi"]) / float(maxi(1, int(a["vezes_golpe"]))),
		float(a["soma_chance"]) / float(maxi(1, int(a["vezes_golpe"]))),
		int(a["vezes_golpe"])])
	print("     dano: %.1f somado por decisao | %.1f por alvo dentro de area (%d golpes de area)" % [
		m_dano, float(a["dano_area"]) / float(maxi(1, int(a["vezes_area"]))),
		int(a["vezes_area"])])


## Uma batalha, com o laco de turno da CENA (`TacticsScene.gd:2426-2442`) e nao
## a via do jogador. Ver o cabecalho de `_prova_escalonamento.gd`: `mover_para`
## recusa calada no turno da IA e deixa a bancada num mundo em que ninguem anda.
func _uma_batalha(cen: Dictionary, nivel: int, semente: int,
		cond: Dictionary) -> Dictionary:
	var b := TacticsBattle.new(semente)
	var aliados: Array[TacticalUnit] = []
	var com_provocacao := 0
	for quem: String in GRUPO:
		var h := _montar_heroi(quem, nivel)
		for s: TacticalSkill in h.skills:
			if s != null and s.provoca > 0:
				com_provocacao += 1
				break
		aliados.append(h)
	var inimigos: Array[TacticalUnit] = []
	for id: String in cen["bichos"]:
		var ed := load("res://data/enemies/%s.tres" % id) as EnemyData
		if ed == null:
			continue
		inimigos.append(UnitFactory.do_inimigo(ed))
	b.iniciar("vaelthar", aliados, inimigos)

	## A vida se ajusta DEPOIS de `iniciar`, porque e ele que planta e enche.
	var fracao := float(cond["vida"])
	if not is_equal_approx(fracao, 1.0):
		for h: TacticalUnit in aliados:
			h.hp = maxf(1.0, h.max_hp * fracao)

	var out := {"com_provocacao": com_provocacao}
	for lado: String in LADOS:
		out[lado] = _pool()

	var limite := 400
	while b.fase != TacticsBattle.Fase.FIM and limite > 0:
		limite -= 1
		var u := b.atual
		if u == null or not u.is_alive():
			b.avancar_turno()
			continue
		var plano := TacticsAI.decidir(b, u)
		if plano != null:
			_medir(b, u, plano, out["heroi" if u.is_ally else "inimigo"])
			if plano.destino != u.cell:
				## Ver `TacticsAI.mover_pela_ia`: anda E tira a Muralha.
				TacticsAI.mover_pela_ia(b, u, plano.destino)
				u.moved = true
			if plano.acao == "habilidade" and plano.habilidade != null:
				b.usar_habilidade(plano.habilidade, plano.alvo)
			elif plano.acao == "atacar":
				b.atacar(plano.alvo)
		b.avancar_turno()
	return out


## A medida de UMA decisao. Reproduz o preambulo de `decidir` e confere contra
## o plano que `decidir` devolveu de verdade — ver NIVEL DO PLANO no cabecalho.
func _medir(b: TacticsBattle, u: TacticalUnit, plano: TacticsAI.Plano,
		out: Dictionary) -> void:
	var alvos: Array = b.vivos(b.aliados) if not u.is_ally else b.vivos(b.inimigos)
	if alvos.is_empty():
		out["fora"] = int(out["fora"]) + 1
		return

	## O censo de vida roda ANTES de qualquer descarte, porque ele descreve o
	## ESTADO DA BATALHA e nao a decisao: se o abate nunca dispara, a pergunta
	## e se havia alguem para abater, e isso vale igual na decisao que eu
	## descartei. Ver o censo em `_pool`.
	var mais_fraco := 99999.0
	var fechavel := false
	for a: TacticalUnit in alvos:
		mais_fraco = minf(mais_fraco, a.hp)
		if TacticalCombat.dano_esperado(b.grid, u, a, 1.0, false, Elements.FISICO) >= a.hp:
			fechavel = true
	out["alvo_mais_fraco"] = minf(float(out["alvo_mais_fraco"]), mais_fraco)
	if mais_fraco <= 40.0:
		out["decisoes_com_alvo_fraco"] = int(out["decisoes_com_alvo_fraco"]) + 1
	if fechavel:
		out["decisoes_com_alvo_fechavel"] = int(out["decisoes_com_alvo_fechavel"]) + 1

	if plano.acao == "aguardar":
		out["fora"] = int(out["fora"]) + 1
		return
	## Apoio, cura, item e a conta do Aritmetico ficam fora: ver cabecalho.
	if plano.acao == "habilidade" and plano.habilidade != null:
		var s := plano.habilidade
		if s.eh_apoio() or s.alvo == "aliado" or s.forma.begins_with("regra_"):
			out["fora"] = int(out["fora"]) + 1
			return

	var repertorio := b.habilidades_usaveis(u)
	var ameaca := TacticsAI._mapa_de_ameaca(b, u, alvos)
	var desconto := TacticsAI._desconto_de_ficar(b, u, alvos)
	var area_contra := TacticsAI._o_outro_lado_tem_area(b, u)
	var av := TacticsAI._avaliar(b, u, plano.destino, alvos, repertorio, ameaca,
		desconto if plano.destino == u.cell else 1.0, area_contra)

	## NIVEL DO PLANO.
	if String(av["acao"]) != plano.acao or Vector2i(av["alvo"]) != plano.alvo:
		out["planos_divergentes"] = int(out["planos_divergentes"]) + 1
		return

	var partes := _partes(b, u, plano, ameaca, desconto, av, out)
	if partes.is_empty():
		return

	## NIVEL DA DECISAO.
	var total := 0.0
	for k: String in partes:
		total += float(partes[k])
	if absf(total - float(av["nota"])) > FOLGA:
		out["decisoes_abertas"] = int(out["decisoes_abertas"]) + 1
		return

	out["decisoes"] = int(out["decisoes"]) + 1
	var modulos := 0.0
	for k: String in partes:
		modulos += absf(float(partes[k]))
		out["soma"][k] = float(out["soma"][k]) + float(partes[k])
		out["vezes"][k] = int(out["vezes"][k]) + 1
	out["modulos"] = float(out["modulos"]) + modulos


## Os termos da nota, um por um. A posicao e FINGIDA como `_avaliar` finge, e
## devolvida no fim: costas e altura dependem de onde o atacante vai ESTAR.
func _partes(b: TacticsBattle, u: TacticalUnit, plano: TacticsAI.Plano,
		ameaca: Dictionary, desconto: float, av: Dictionary,
		out: Dictionary) -> Dictionary:
	var origem := u.cell
	var facing := u.facing
	u.cell = plano.destino

	var p := {}
	var ok := true
	if plano.acao == "atacar":
		var alvo := b.grid.ocupante(plano.alvo)
		if alvo == null or not alvo.is_alive():
			ok = false
		else:
			ok = _somar_golpe(b, u, alvo, 1.0, false, Elements.FISICO, p, out)
			p["atacar"] = TacticsAI.PESO_PODER_ATACAR
	else:
		var s := plano.habilidade
		var acertou := false
		for c: Vector2i in GridPathfinder.area(b.grid, plano.alvo, s.forma, s.tamanho):
			var quem := b.grid.ocupante(c)
			if quem == null or not quem.is_alive() or quem.is_ally == u.is_ally:
				continue
			var antes := float(p.get("dano", 0.0))
			if not _somar_golpe(b, u, quem, s.poder, s.tipo == "magico", s.elemento, p, out):
				ok = false
				break
			acertou = true
			p["condicao"] = float(p.get("condicao", 0.0)) \
				+ TacticsAI._nota_condicao(u, quem, s)
			out["dano_area"] = float(out["dano_area"]) + float(p.get("dano", 0.0)) - antes
			out["vezes_area"] = int(out["vezes_area"]) + 1
		if not acertou:
			ok = false
		p["atacar"] = TacticsAI.PESO_PODER_ATACAR

	if ok:
		p["altura"] = float(b.grid.altura(plano.destino)) * TacticsAI.PESO_ALTURA
		var perto := 9999
		var lista: Array = b.vivos(b.aliados) if not u.is_ally else b.vivos(b.inimigos)
		for a: TacticalUnit in lista:
			perto = mini(perto, BattleGrid.distancia(plano.destino, a.cell))
		p["aproximar"] = float(perto) * TacticsAI.PESO_APROXIMAR
		var d := desconto if plano.destino == origem else 1.0
		var risco := minf(1.0, float(ameaca.get(plano.destino, 0.0)) * d / maxf(1.0, u.hp))
		p["ameaca"] = risco * TacticsAI.PESO_AMEACA
		out["maior_ameaca"] = maxf(float(out["maior_ameaca"]), absf(float(p["ameaca"])))
		p["aglomerar"] = -float(av["desconto_aglomerar"])

	u.cell = origem
	u.facing = facing
	if not ok:
		out["fora"] = int(out["fora"]) + 1
		return {}
	## Zero nao e participacao: termo ausente nao ocupa linha na tabela.
	var limpo := {}
	for k: String in p:
		if not is_zero_approx(float(p[k])):
			limpo[k] = p[k]
	return limpo


## As partes de um golpe, conferidas contra `_nota_golpe` — NIVEL DO GOLPE.
func _somar_golpe(b: TacticsBattle, u: TacticalUnit, alvo: TacticalUnit,
		poder: float, magico: bool, elemento: String, p: Dictionary,
		out: Dictionary) -> bool:
	var oficial := TacticsAI._nota_golpe(b, u, alvo, poder, magico, elemento)
	u.olhar_para(alvo.cell)
	var meu := {}
	if magico and alvo.tem_condicao("reflexo"):
		meu["reflexo"] = -TacticsAI.PESO_PODER_ATACAR
	else:
		var bruto := TacticalCombat.dano_esperado(b.grid, u, alvo, poder, magico, elemento)
		if bruto > 0.0:
			var chance := 1.0 if magico else TacticalCombat.chance_acerto(b.grid, u, alvo)
			meu["dano"] = bruto * chance * TacticsAI.PESO_DANO
			if TacticalCombat.orientacao(u, alvo) == "costas":
				meu["costas"] = TacticsAI.PESO_COSTAS
			if bruto >= alvo.hp:
				meu["matar"] = TacticsAI.PESO_MATAR * chance
				out["matar_presente"] = int(out["matar_presente"]) + 1
				out["pior_matar"] = minf(float(out["pior_matar"]), TacticsAI.PESO_MATAR * chance)
				if TacticsAI.PESO_MATAR * chance < TacticsAI.PESO_PROVOCADO:
					out["matar_menor"] = int(out["matar_menor"]) + 1
			if alvo.provocando > 0:
				meu["provocado"] = TacticsAI.PESO_PROVOCADO
			if alvo.max_hp > 0.0:
				meu["foco"] = TacticsAI.PESO_FOCO * clampf(1.0 - alvo.hp / alvo.max_hp, 0.0, 1.0)
			if TacticsAI.chefe_ferido(u) and TacticsAI.cura_o_time(alvo):
				meu["chefe_cura"] = TacticsAI.PESO_CHEFE_CACA_CURA
			## A agilidade entra aqui porque e aqui que a chance e lida: medir
			## a diferenca solta na ficha daria a diferenca de quem NAO esta
			## trocando golpe. Ver a nota das duas fronteiras no cabecalho.
			out["soma_agi"] = float(out["soma_agi"]) + (u.agi - alvo.agi)
			out["soma_chance"] = float(out["soma_chance"]) + chance
			out["vezes_golpe"] = int(out["vezes_golpe"]) + 1
	var soma := 0.0
	for k: String in meu:
		soma += float(meu[k])
	if absf(soma - oficial) > FOLGA:
		out["golpes_abertos"] = int(out["golpes_abertos"]) + 1
		return false
	for k: String in meu:
		p[k] = float(p.get(k, 0.0)) + float(meu[k])
	return true
