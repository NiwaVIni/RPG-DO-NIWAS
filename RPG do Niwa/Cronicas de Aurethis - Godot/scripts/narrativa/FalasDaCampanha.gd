class_name FalasDaCampanha
extends RefCounted

## As falas da campanha **Umbraluna: A Outra Margem**, capítulo a capítulo.
##
## Transcritas em 05/11/2026 do pacote que a cliente entregou
## (`UMBRALUNA_PACOTE_COMPLETO.md`, seção 3). O texto é dela; o que este
## arquivo faz é dar a ele um ID ESTÁVEL e pô-lo onde o compilador olha.
##
## ## Por que aqui e não num `.json`
##
## Mesma decisão do `Falas.gd`, e vale repetir porque ela é a razão de este
## arquivo existir nesta forma: id errado numa tabela `const` é erro de
## compilação, que aparece em dois minutos; id errado num JSON é uma caixa
## vazia no meio de uma conversa, descoberta por quem estiver jogando. Uma fala
## de capítulo é conteúdo obrigatório.
##
## ## Separado do `Falas.gd` de propósito
##
## O `Falas.gd` é o mundo se explicando pela boca de quem vive nele — fala de
## vila, que não depende de nada e está sempre disponível. Estas dependem do
## ESTADO da campanha (ver `Campanha`), e misturar as duas faria uma conversa
## cotidiana e um gatilho de capítulo morarem na mesma tabela sem nada na tela
## dizendo qual é qual. Separado, a pergunta "esta fala pode aparecer agora?"
## tem uma resposta por arquivo.
##
## ## A FORMA DE UM ID, e ela é contrato
##
##   `m01_cartografo`      a cena do capítulo
##   `m01_cartografo_pos`  o que se diz DEPOIS da batalha daquele capítulo
##
## O sufixo `_pos` existe porque o documento marca essas falas como
## "Pós-batalha" e elas não podem tocar antes: a fala pós-batalha do capítulo I
## diz que os inimigos guardavam a carroça, e ouvir isso ANTES de lutar entrega
## a resposta da cena. Dois ids, dois momentos.
##
## ## Uma adaptação registrada, como o pacote exige
##
## Nenhuma. Os dezesseis falantes do roteiro — Alan, Bill, Bradesko, Gabideus,
## Juka, Kobbin, Léo, Lu, Lucca, Mirim, MV, Niwa, Reger, Ronin, Thauan e Tico —
## foram conferidos UM A UM contra `Identidades.HEROIS` e todos existem.
##
## E fica escrito como quase não ficou: a primeira conferência disse que "Leo"
## NÃO existia, porque o padrão de busca era `[A-Za-z]+` e o nome real é
## **Léo**, com acento. A régua não alcançava o que ela media, e a conclusão
## errada teria me feito "substituir um nome de rascunho" que era canon.
## Conferência de nome em projeto com acento se faz com padrão que aceita
## acento.

const CONVERSAS := {
	## --- Capítulo I — A linha que falta -----------------------------------
	"m01_cartografo": [
		{"quem": "Cartógrafo", "texto":
			"O mapa na parede não está errado.{p} Está velho. Só que esta "
			+ "linha apareceu hoje."},
		{"quem": "Alan", "texto": "A linha parece sair do papel."},
		{"quem": "Bradesko", "texto": "Não.{p} Parece chegar nele."},
		{"quem": "Mirim", "texto":
			"A tinta reage a alguma coisa no ar. Não toquem."},
		{"quem": "Cartógrafo", "texto":
			"Já toquei.{p} Vi a estrada antes de ela existir."},
		{"quem": "Ronin", "texto": "E o que havia no fim dela?"},
		{"quem": "Cartógrafo", "texto":
			"Uma vila com as janelas acesas.{p} Nenhuma pessoa na rua."},
		{"quem": "Carroceira", "texto":
			"Então não subimos por ela até alguém saber quem está esperando."},
	],
	"m01_cartografo_pos": [
		{"quem": "Juka", "texto":
			"Eles não tentavam nos cercar. Estavam guardando a carroça."},
		{"quem": "Kobbin", "texto":
			"A gente aprende mais quando não ataca primeiro."},
	],

	## --- Capítulo II — Debaixo do ferro -----------------------------------
	"m02_mina": [
		{"quem": "Lanterneira", "texto":
			"Três piscadas: túnel seguro.{p} Duas: volte.{p} Quatro: não "
			+ "existe túnel."},
		{"quem": "Lu", "texto": "E cinco?"},
		{"quem": "Lanterneira", "texto":
			"Cinco é alguém tentando me assustar."},
		{"quem": "Mãe do garoto", "texto":
			"Não diga que vai trazer o pai dele.{p} Eu não quero uma promessa "
			+ "bonita."},
		{"quem": "Gabideus", "texto":
			"Não vou prometer. Vou escutar o que ele consegue dizer."},
		{"quem": "Garoto da carroça", "texto": "A lanterna piscou o nome dele."},
		{"quem": "Ronin", "texto": "Qual foi?"},
		{"quem": "Garoto da carroça", "texto":
			"O meu.{p} Ele está dizendo para eu ficar aqui."},
		{"quem": "Alan", "texto":
			"Ou alguém está repetindo uma memória dele."},
		{"quem": "Gabideus", "texto":
			"Ainda assim, a escolha de ficar é dele."},
		{"quem": "Pai-eco", "texto":
			"Não desçam.{p} O ferro está segurando uma porta."},
		{"quem": "Mirim", "texto":
			"O veio está quente por dentro. Essa forja é alimentada daqui."},
	],
	"m02_mina_pos": [
		{"quem": "Mãe do garoto", "texto": "Você não trouxe meu marido."},
		{"quem": "Gabideus", "texto":
			"Não.{p} O garoto ouviu a escolha dele."},
		{"quem": "Mãe do garoto", "texto":
			"Então eu vou contar ao meu filho a verdade toda.{p} Mesmo a parte "
			+ "que dói."},
	],

	## --- Capítulo III — O pomar de duas chuvas ----------------------------
	"m03_pomar": [
		{"quem": "Herborista", "texto":
			"Esta folha cresce em dois solos e morre em nenhum.{p} Não é cura. "
			+ "É uma pergunta."},
		{"quem": "Menina do pomar", "texto": "A árvore sabe que eu sou eu?"},
		{"quem": "Bill", "texto":
			"Talvez saiba que você voltou.{p} Às vezes isso basta."},
		{"quem": "Juka", "texto":
			"Tem movimento atrás da raiz. Não está vindo para cá."},
		{"quem": "Gabideus", "texto":
			"Então não ataquem até sabermos o que ela protege."},
		{"quem": "Grahl, o Alfa de Névoa", "texto":
			"Não sigo vocês.{p} Estou mantendo vocês longe deles."},
		{"quem": "Mãe-Esporo Antiga", "texto": "RAIZ…{p} CASA…{p} NÃO CORTAR."},
	],
	"m03_pomar_pos": [
		{"quem": "Menina do pomar", "texto": "A árvore ficou quieta."},
		{"quem": "Mirim", "texto":
			"Ela está escutando.{p} O silêncio não quer dizer que morreu."},
	],

	## --- Capítulo IV — A muralha por dentro -------------------------------
	"m04_sentinela": [
		{"quem": "Recruta", "retrato": RETRATO_RECRUTA, "texto":
			"Recebi duas ordens iguais. Uma veio de hoje.{p} A outra chegou "
			+ "molhada, com a data de amanhã."},
		{"quem": "Comandante rubra", "texto":
			"A muralha tem uma porta. A culpa não é de quem a vigia."},
		{"quem": "Léo", "texto":
			"Então guardamos as pessoas, não o papel."},
		{"quem": "Intendente", "texto":
			"Apaguei os relatórios.{p} Disseram que o medo abriria a passagem."},
		{"quem": "MV", "texto": "Quem disse?"},
		{"quem": "Intendente", "texto":
			"Uma voz na forja. Não tinha rosto.{p} Sabia o meu nome e uma "
			+ "coisa que ainda não fiz."},
		{"quem": "Niwa", "texto": "Você obedeceria de novo?"},
		{"quem": "Intendente", "texto":
			"Não, se vocês ficarem para ouvir a resposta."},
		{"quem": "Vhorn", "texto": "NÃO QUEIMEM A COLMEIA."},
	],
	"m04_sentinela_pos": [
		{"quem": "Comandante rubra", "texto":
			"A ordem veio de dentro da história.{p} Isso não a torna justa."},
		{"quem": "Recruta", "retrato": RETRATO_RECRUTA, "texto":
			"Se o papel chegou amanhã,{p} quem entrega o próximo?"},
	],

	## --- Capítulo V — A maré que lembra -----------------------------------
	"m05_mare": [
		{"quem": "Kaelor", "texto":
			"Matar o capitão não salva quem ainda está no porão."},
		{"quem": "Lu", "texto":
			"Você podia ter começado explicando isso."},
		{"quem": "Kaelor", "texto":
			"Eu chamei reforços.{p} Ninguém escutou além das armas."},
		{"quem": "Niwa", "texto":
			"Nós ouvimos agora. Afaste os seus do barco."},
		{"quem": "Kaelor", "texto":
			"Se eu parar de chamar os meus, eles somem.{p} Você chama isso de "
			+ "escolha?"},
		{"quem": "Niwa", "texto":
			"Chamo de uma decisão que ainda é sua."},
		{"quem": "Timoneiro afogado", "texto":
			"O mar não devolve ninguém.{p} Só repete a última coisa que ouviu."},
		{"quem": "Gabideus", "texto": "E quem está usando essa repetição?"},
		{"quem": "Timoneiro afogado", "texto":
			"O homem que acendeu a forja.{p} A rainha tenta salvar os vivos. "
			+ "Ele usa os mortos."},
	],
	"m05_mare_pos": [
		{"quem": "Kaelor", "texto": "Eu devia ter parado antes."},
		{"quem": "Ronin", "texto":
			"Ainda pode decidir o que faz depois."},
	],

	## --- Capítulo VI — A rainha do outro lado -----------------------------
	"m06_coroa": [
		{"quem": "Coroa Afogada", "texto":
			"Ele ensinou vocês a chamar a minha casa de reflexo.{p} É assim "
			+ "que se rouba um lugar sem deixar pegadas."},
		{"quem": "MV", "texto":
			"Se abrirmos a passagem, o que acontece com a nossa gente?"},
		{"quem": "Coroa Afogada", "texto": "Não sei."},
		{"quem": "Reger", "texto":
			"Essa é a primeira resposta honesta que ouvimos dela."},
		{"quem": "Coroa Afogada", "texto":
			"Não me peça para esperar.{p} No meu céu, as estrelas estão "
			+ "apagando uma por uma."},
		{"quem": "Gabideus", "texto":
			"Não vamos escolher quem some sem ouvir esse povo."},
		{"quem": "Coroa Afogada", "texto":
			"Então venham ouvir.{p} Mas se demorarem, não haverá ninguém para "
			+ "responder."},
		{"quem": "Kobbin", "texto":
			"A gente volta com uma resposta.{p} Não com uma promessa vazia."},
	],

	## --- Capítulo VII — A canção sem voz ----------------------------------
	"m07_cantor": [
		{"quem": "Cantor de Pedra", "texto":
			"Escutem a parte que a pedra não canta."},
		{"quem": "Thauan", "texto":
			"Essa canção não quer ser cantada por nós."},
		{"quem": "Tico", "texto": "Então a gente espera a pausa."},
		{"quem": "Kobbin", "texto": "E quando ela vier?"},
		{"quem": "Tico", "texto": "Dessa vez, ninguém fala por eles."},
		{"quem": "Bradesko", "texto":
			"Sete focos.{p} Nenhum é fonte; cada um fecha o circuito."},
		{"quem": "Alan", "texto":
			"A máquina não precisa de uma vítima.{p} Precisa que os dois lados "
			+ "a liguem ao mesmo tempo."},
		{"quem": "Lucca", "texto":
			"E quem mora do outro lado precisa querer."},
	],
	"m07_cantor_pos": [
		{"quem": "Thauan", "texto":
			"A inscrição diz “lembrar não é possuir”."},
		{"quem": "Bill", "texto":
			"O primeiro Cartógrafo apagou essa linha."},
	],

	## --- Capítulo VIII — A outra Aurethis ---------------------------------
	"m08_ysbra": [
		{"quem": "Ysbra", "texto":
			"Duas chamas. Uma passagem.{p} Escolham quem atravessa."},
		{"quem": "Mirim", "texto":
			"Não é um teste de dano.{p} O gelo e a brasa estão mantendo a "
			+ "passagem estável."},
		{"quem": "Reger", "texto":
			"Se apagarmos uma das duas fontes, o outro lado perde a margem."},
		{"quem": "Ronin", "texto":
			"Então ninguém luta sozinho. Troquem quando eu chamar."},
	],
	"m08_ysbra_pos": [
		{"quem": "Ysbra", "texto": "NÃO ATRAVESSEM SEM RESPOSTA."},
	],

	"m09_cartografo_final": [
		{"quem": "Primeiro Cartógrafo", "texto":
			"Vocês viram o que atravessa.{p} Não viram o que fica."},
		{"quem": "Mirim", "texto":
			"Vimos os dois lados. Você só mediu um."},
		{"quem": "Alan", "texto":
			"Sua máquina funciona.{p} O preço é que foi escondido."},
		{"quem": "Primeiro Cartógrafo", "texto": "Eu paguei."},
		{"quem": "Gabideus", "texto":
			"E decidiu que os outros também pagariam."},
		{"quem": "Primeiro Cartógrafo", "texto":
			"Eu vi uma cidade inteira desaparecer quando a porta abriu."},
		{"quem": "Coroa Afogada", "texto":
			"Você viu a cidade que escolheu salvar."},
		{"quem": "Primeiro Cartógrafo", "texto":
			"Se abrirem,{p} talvez não sobre mundo nenhum."},
		{"quem": "Thauan", "texto": "Então vamos perguntar aos dois mundos."},
		{"quem": "Ronin", "texto":
			"Cada foco precisa de uma pessoa.{p} Não há lugar para um herói "
			+ "sozinho."},
		{"quem": "Kobbin", "texto":
			"Pela primeira vez, a voz não vai mandar.{p} Vai chamar."},
	],

	## --- Epílogo, uma fala por final --------------------------------------
	##
	## Os três ids espelham as constantes de `Campanha.FINAIS`, e a conferência
	## entre eles é feita por código em `fala_do_final` em vez de por leitura:
	## um final sem fala seria uma tela vazia no fim de quarenta horas.
	## --- O prólogo: "A carta que chega molhada" -------------------------
	##
	## Transcrito do pacote §CIN_00_ABERTURA e §CIN_01_DOCAS. As linhas entre
	## colchetes do documento NÃO estão aqui: o próprio pacote manda tratá-las
	## como direção de cena e não como texto exibido.
	##
	## ## O que isto NÃO é
	##
	## O pacote pede uma sequência ANIMADA de quatro a seis minutos: tela preta,
	## o mapa sendo desenhado a tinta, a cidade submersa, o eclipse, o barco sem
	## tripulação. Nada disso existe, e nada disso se escreve em GDScript — é
	## arte. O que está aqui é o TEXTO dessa sequência, dito por cima de uma tela
	## preta. É o prólogo que dá para ter hoje, não o prólogo que o pacote
	## descreve, e a diferença está escrita também na documentação para ninguém
	## marcar a abertura como feita.
	## --- A introdução, de 23/12/2026 --------------------------------------
	##
	## Regra da cliente: *"o jogo nunca deve começar na batalha, tem que ter a
	## introdução de mundo com a história e depois os diálogos, andar no mapa"*.
	## O `cin00_abertura` é dela e continua palavra por palavra; ele fala de um
	## mapa e de uma porta sem dizer que mundo é esse. O `cin00_mundo` diz, e o
	## `cin00_lucca` apresenta quem o jogador vai controlar.
	##
	## Os dois contam só o que Aurethis SABE no começo. Que o outro lado é um
	## mundo vivo é a virada central da campanha, e não se entrega aqui.
	"cin00_mundo": [
		{"quem": "Narrador", "texto":
			"Aurethis é um mundo de portos, minas e fortalezas.{p} Quem mantém "
			+ "tudo unido são as estradas, e quem mantém as estradas são os mapas."},
		{"quem": "Narrador", "texto":
			"Os mapas mais velhos desenham duas Aurethis,{p} lado a lado,{p} e "
			+ "entre elas uma fronteira chamada Umbra."},
		{"quem": "Narrador", "texto":
			"Quando a lua escurecia, a Umbra afinava.{p} Coisas de um lado "
			+ "apareciam no outro."},
		{"quem": "Narrador", "texto":
			"Então o Primeiro Cartógrafo fechou a passagem com um selo.{p} O "
			+ "outro lado saiu dos mapas,{p} e depois saiu da memória."},
	],
	"cin00_lucca": [
		{"quem": "Narrador", "texto": "Porto das Velas.{p} Hoje."},
		{"quem": "Narrador", "texto":
			"Lucca é invocador.{p} Abre o grimório, chama um Eco,{p} e alguma "
			+ "coisa responde."},
		{"quem": "Narrador", "texto":
			"Ninguém nunca soube dizer a ele quem é que responde."},
		{"quem": "Lucca", "texto":
			"Três noites seguidas o livro se abriu sozinho.{p} Sempre na mesma "
			+ "página:{p} Porto das Velas."},
		{"quem": "Lucca", "texto":
			"Eu não chamei ninguém.{p} Desta vez, estão me chamando."},
	],
	"cin00_abertura": [
		{"quem": "Narrador", "texto":
			"Um mapa não diz onde o mundo termina.{p} Diz onde alguém teve medo "
			+ "de continuar."},
		{"quem": "Rainha Maereth", "retrato": RETRATO_MAERETH, "texto":
			"Se fechar a porta,{p} eles deixam de existir para você.{p} Não "
			+ "para mim."},
		{"quem": "Primeiro Cartógrafo", "texto":
			"Se eu a abrir,{p} os dois lados se devoram."},
		{"quem": "Rainha Maereth", "retrato": RETRATO_MAERETH, "texto":
			"Então pare de chamar o seu medo de mapa."},
		{"quem": "Primeiro Cartógrafo", "texto":
			"Perdoem-me por salvar o que consigo nomear."},
		{"quem": "Narrador", "texto":
			"Séculos depois,{p} o mar devolveu uma carta escrita do outro lado."},
	],
	"cin01_docas": [
		{"quem": "Ronin", "texto": "Você viu?"},
		{"quem": "Gabideus", "texto": "Vi alguém voltar."},
		{"quem": "Ronin", "texto":
			"Não.{p} Vi alguém que ainda não chegou."},
		{"quem": "Mestra do cais", "texto":
			"Esse barco não veio da tempestade.{p} Veio de onde a tempestade "
			+ "ainda vai acontecer."},
		{"quem": "Gabideus", "texto": "Tem gente do outro lado?"},
		{"quem": "Mestra do cais", "texto":
			"Se tivesse,{p} o que você faria?"},
		{"quem": "Ronin", "texto":
			"Perguntaria por que mandaram a carta."},
		## Daqui para baixo é acréscimo de 23/12/2026: o jogador controla o
		## Lucca e ele não dizia nada na primeira cena. As sete falas de cima
		## são da cliente e não mudaram.
		{"quem": "Lucca", "texto":
			"A tinta da carta mexe quando eu chego perto do livro."},
		{"quem": "Mestra do cais", "texto":
			"Você não é o primeiro a contar coisa estranha hoje.{p} Uma "
			+ "carroceira passou por aqui falando de uma estrada nova."},
		{"quem": "Mestra do cais", "texto":
			"Foi para a Campina do Sol, pelo Caminho da Enseada."},
		{"quem": "Lucca", "texto": "Então é por lá que a gente começa."},
	],
	"cin02_campina": [
		{"quem": "Lu", "texto":
			"Praça cheia e ninguém comprando nada.{p} Estão todos olhando para "
			+ "o mesmo lado."},
		{"quem": "Gabideus", "texto": "Para a carroceira."},
		{"quem": "Lucca", "texto": "É ela.{p} Vamos conversar."},
	],
	"cin02_carroceira": [
		{"quem": "Carroceira", "texto":
			"Saí do Passo das Caravanas de manhã e cheguei antes do "
			+ "almoço.{p} Essa viagem leva três dias."},
		{"quem": "Alan", "texto": "Isso não é possível."},
		{"quem": "Carroceira", "texto":
			"Foi o que eu disse à estrada.{p} Ontem ela não existia."},
		{"quem": "Lucca", "texto": "Tinha alguém nela?"},
		{"quem": "Carroceira", "texto":
			"Pegadas.{p} Todas vindo para cá."},
		{"quem": "Carroceira", "texto":
			"Vou voltar.{p} O Cartógrafo do Passo precisa saber. Se quiserem "
			+ "ver, subam na carroça."},
	],
	"cin03_estrada": [
		{"quem": "Carroceira", "texto":
			"Os animais pararam.{p} Eles nunca param aqui."},
		{"quem": "Lucca", "texto":
			"São Ecos.{p} E esses não fui eu que chamei."},
		{"quem": "Lu", "texto": "Atrás da carroça! A gente abre caminho."},
	],
	## As três coisas que se precisa saber para a primeira luta, uma por caixa.
	"cin03_como_lutar": [
		{"quem": "Como lutar", "texto":
			"Na sua vez, escolha Mover e ande pela área azul.{p} Depois "
			+ "escolha Atacar ou uma habilidade."},
		{"quem": "Como lutar", "texto":
			"Golpe pelas costas ou pelo lado dói mais.{p} No fim do turno, "
			+ "escolha para onde o herói fica olhando."},
		{"quem": "Como lutar", "texto":
			"Lucca luta de longe.{p} Deixe quem tem mais Vigor na frente "
			+ "dele."},
	],
	"cin03_estrada_pos": [
		{"quem": "Lucca", "texto":
			"Quando o último caiu, o livro virou a página sozinho."},
		{"quem": "Gabideus", "texto": "Isso costuma acontecer?"},
		{"quem": "Lucca", "texto": "Nunca."},
		{"quem": "Carroceira", "texto":
			"O Passo é logo ali.{p} O Cartógrafo fica no largo, depois da "
			+ "guarita."},
	],
	"m01_mirante": [
		{"quem": "Lucca", "texto":
			"Daqui dá para ver a estrada inteira."},
		{"quem": "Ronin", "texto":
			"E tem uma carroça parada no meio.{p} Com alguém enorme do lado."},
		{"quem": "Lucca", "texto":
			"Ele não anda.{p} O livro está quente."},
		{"quem": "Lu", "texto": "Ficar olhando daqui não resolve."},
	],
	"m01_fecho": [
		{"quem": "Cartógrafo", "texto": "A linha parou de crescer."},
		{"quem": "Lucca", "texto": "Onde?"},
		{"quem": "Cartógrafo", "texto":
			"Em cima do Veio de Ferro.{p} Bem na boca da mina."},
		{"quem": "Lucca", "texto":
			"Se eu não abri essa estrada,{p} alguém abriu."},
		{"quem": "Cartógrafo", "texto":
			"E sabia o caminho até você."},
	],

	## --- As cinco missões secundárias -----------------------------------
	##
	## Transcritas do pacote §"Side quests — conversas de entrada, virada e
	## conclusão". As falas são as da cliente, palavra por palavra; o que eu
	## acrescentei são as PAUSAS (`{p}`) e nada mais — nenhuma linha de ligação
	## foi inventada, e onde o pacote dá uma conclusão só, há uma conclusão só.
	##
	## ## Os treze NPCs já existiam, e isso foi conferido um a um
	##
	## Nenhum morador foi criado para estas missões. Três deles não moram na
	## praça da missão, e sim num interior dela, o que importa para quem for
	## ligar a conversa ao boneco: a **Mãe do garoto** é `corvan_mae`, e mora em
	## `corvan_casa` e não na boca da mina; o **Serrador** é
	## `pinho_branco_serraria_dono`, dentro da serraria; a **Comandante rubra**
	## é `kernvalt_fortaleza_dono`, dentro do salão da fortaleza. Os outros dez
	## estão na praça: Lanterneira, Garoto da carroça, Cartógrafo, Carroceira,
	## Herborista, Colhedor, Menina do pomar, Zeladora das termas, Tratadora de
	## trenós e Mestra do cais.
	##
	## ## O nome do id diz o momento, e é de onde o código deriva
	##
	## `<missão>_inicio`, `<missão>_meio`, `<missão>_fim` e, quando a escolha
	## muda o que se diz, `<missão>_fim_<escolha>`. A `cena_de_fim` monta o id a
	## partir da escolha e cai no `_fim` comum quando não há versão própria —
	## por isso a escolha da missão e o sufixo do id são a MESMA palavra, e
	## trocar uma sem a outra apaga a fala em vez de dar erro.

	"sq01_lanterna_inicio": [
		{"quem": "Lanterneira", "texto":
			"Pisca três vezes se o túnel é seguro.{p} Hoje piscou cinco."},
		{"quem": "Mãe do garoto", "texto":
			"Eu não vou pedir que o tragam. Só quero saber se ele escolheu "
			+ "ficar."},
		{"quem": "Garoto da carroça", "texto":
			"Se eu aprender o código,{p} posso responder para ele?"},
		{"quem": "Gabideus", "texto":
			"Pode tentar. Eu fico aqui para ouvir com você."},
	],
	"sq01_lanterna_meio": [
		{"quem": "Pai-eco", "texto":
			"Fiquem na luz.{p} Eu vou guiar os outros."},
		{"quem": "Garoto da carroça", "texto":
			"Então não vou apagar a lanterna."},
	],
	"sq01_lanterna_fim": [
		{"quem": "Mãe do garoto", "texto":
			"Não trouxe meu marido de volta."},
		{"quem": "Garoto da carroça", "texto":
			"Trouxemos o caminho dele."},
	],

	"sq02_mapa_inicio": [
		{"quem": "Cartógrafo", "texto":
			"Toda vez que corrijo essa linha,{p} outra estrada aparece."},
		{"quem": "Carroceira", "texto":
			"Talvez o mapa não queira ser corrigido.{p} Talvez queira companhia."},
		{"quem": "Bradesko", "texto":
			"As coordenadas são incompatíveis. As duas, porém, levam a pessoas."},
	],
	"sq02_mapa_fim_ambas": [
		{"quem": "Cartógrafo", "texto":
			"Pela primeira vez,{p} meu mapa está incompleto de propósito."},
	],
	"sq02_mapa_fim_conhecida": [
		{"quem": "Cartógrafo", "texto":
			"Eu protegi a estrada.{p} Não sei se protegi quem mora nela."},
	],

	"sq03_pomar_inicio": [
		{"quem": "Herborista", "texto":
			"A fruta guarda a chuva da outra margem.{p} Se a abrirmos, talvez "
			+ "percamos a semente."},
		{"quem": "Menina do pomar", "texto":
			"Se plantarmos,{p} a árvore vai lembrar nós duas?"},
		{"quem": "Mirim", "texto":
			"Não sei.{p} Mas podemos deixar que ela tente."},
	],
	"sq03_pomar_fim_plantar": [
		{"quem": "Menina do pomar", "texto":
			"Então não é minha árvore.{p} É nossa."},
	],
	"sq03_pomar_fim_consumir": [
		{"quem": "Menina do pomar", "texto":
			"A árvore ainda está aqui. A gente cuida dela até a próxima semente."},
	],

	"sq04_fogo_inicio": [
		{"quem": "Zeladora das termas", "texto":
			"A fonte ferve quando a forja pulsa.{p} Os velhos dizem que a "
			+ "montanha está com febre."},
		{"quem": "Serrador", "texto":
			"Se fecharem o duto,{p} minha ponte congela."},
		{"quem": "Mirim", "texto":
			"Posso desviar o vapor,{p} mas preciso de alguém nos dois lados da "
			+ "válvula."},
	],
	"sq04_fogo_fim": [
		{"quem": "Zeladora das termas", "texto":
			"A água voltou a ser água.{p} Parece pouco até você perdê-la."},
	],

	"sq05_carta_inicio": [
		{"quem": "Recruta", "retrato": RETRATO_RECRUTA, "texto":
			"Chegou uma carta com a letra do nosso comandante{p} e a data de "
			+ "amanhã."},
		{"quem": "Comandante rubra", "texto":
			"Não escrevi isso."},
		{"quem": "Thauan", "texto":
			"A tinta ainda está fresca.{p} A memória, não."},
		{"quem": "A carta", "texto":
			"\"Quando a porta abrir,{p} não confie na primeira voz que chamar "
			+ "seu nome.\""},
	],
	## Não é o fim da missão: é o que o Ronin diz NO EPÍLOGO da Porta Aberta,
	## e só se a carta tiver sido guardada. Destruída, o ciclo fica sem prova e
	## ninguém diz nada — a ausência é o conteúdo.
	"sq05_carta_epilogo_guardada": [
		{"quem": "Ronin", "texto":
			"Eu ainda não escrevi isso."},
	],

	"m10_epilogo_porta_aberta": [
		{"quem": "Mestra do cais", "texto":
			"O barco tem dois nomes pintados no casco.{p} Nenhum apagou o "
			+ "outro."},
		{"quem": "Ronin", "texto":
			"A linha termina no mapa.{p} Não na estrada."},
	],
	"m10_epilogo_mapa_rasgado": [
		{"quem": "Primeiro Cartógrafo", "texto":
			"Desenhei as duas margens.{p} Desta vez deixei espaço para quem "
			+ "vier depois."},
		{"quem": "Ronin", "texto":
			"A linha termina no mapa.{p} Não na estrada."},
	],
	"m10_epilogo_margem_unica": [
		{"quem": "Menina do pomar", "texto":
			"A sombra da árvore ficou.{p} Só não sei de quem ela era."},
		{"quem": "Ronin", "texto":
			"A linha termina no mapa.{p} Não na estrada."},
	],
}


## A cena de um capítulo, pelo id do capítulo em `Campanha.CAPITULOS`.
##
## A ligação é por TABELA e não por nome montado em texto. Montar
## `"m0%d_..." % n` a partir do número pareceria mais curto e seria a mesma
## armadilha do id em JSON: quando um capítulo mudasse de nome, o erro
## apareceria como conversa vazia em vez de erro de compilação.
## O retrato do Recruta, dito pelo caminho e não pelo nome.
##
## A `CaixaDeDialogo` acha o retrato sozinha pelo nome de quem fala: "Cartógrafo"
## encontra `cartografo.png`. Com o Recruta isso falha, e a captura do Porto das
## Velas mostrou a falha antes de qualquer código acusar: a fala apareceu **sem
## rosto**. O NPC em `Vilas.gd` chama-se "Recruta", o pacote escreve "RECRUTA",
## e o arquivo de arte chama-se `recruta_rubra.png`.
##
## O lugar CERTO deste conserto é a tabela de apelidos da própria
## `CaixaDeDialogo`, que já traduz nove nomes de chefe. Não foi feito lá porque
## aquele arquivo está sendo editado por outra mão neste momento, e reescrever
## trecho em árvore compartilhada some com trabalho alheio sem dar erro. A chave
## `"retrato"` é entrada legítima da mesma função (ela tenta o caminho explícito
## antes do nome), então isto não é contorno: é a outra porta da mesma casa.
## Quando o trabalho de retratos estiver commitado, vale mover para o apelido e
## apagar esta constante.
const RETRATO_RECRUTA := "res://art/portraits/umbraluna_hd/npcs/recruta_rubra.png"

## A Rainha Maereth usa o retrato da Coroa Afogada, e isto é DECISÃO, não acaso.
##
## São a mesma personagem: o pacote marca a M06 como "primeira conversa com
## Maereth" e a cena é a da Coroa Afogada. O retrato existente é a forma dela
## depois do afogamento, e no prólogo ela ainda é a rainha de uma cidade seca —
## então o rosto está adiantado em séculos.
##
## Escolhi mostrar mesmo assim porque a alternativa é pior: o Primeiro
## Cartógrafo TEM retrato, e deixar só a rainha sem rosto na mesma conversa lê
## como esquecimento, não como escolha. Se a cliente preferir o contrário, é uma
## linha: apagar a chave `retrato` das duas falas dela.
const RETRATO_MAERETH := "res://art/portraits/umbraluna_hd/viloes/a_coroa_afogada.png"

const CENA_DO_CAPITULO := {
	"c1_linha_que_falta": "m01_cartografo",
	"c2_debaixo_do_ferro": "m02_mina",
	"c3_pomar_de_duas_chuvas": "m03_pomar",
	"c4_muralha_por_dentro": "m04_sentinela",
	"c5_mare_que_lembra": "m05_mare",
	"c6_rainha_do_outro_lado": "m06_coroa",
	"c7_cancao_sem_voz": "m07_cantor",
	"c8_outra_aurethis": "m08_ysbra",
}


static func existe(id: String) -> bool:
	return CONVERSAS.has(id)


static func conversa(id: String) -> Array:
	return CONVERSAS.get(id, [])


static func ids() -> Array[String]:
	var saida: Array[String] = []
	for k: Variant in CONVERSAS.keys():
		saida.append(String(k))
	saida.sort()
	return saida


## A cena de abertura de um capítulo, ou vazio se ele não tiver uma.
static func cena_do_capitulo(capitulo: String) -> String:
	return String(CENA_DO_CAPITULO.get(capitulo, ""))


## A cena de DEPOIS da batalha de um capítulo, ou vazio quando ele não tem.
##
## Só UM capítulo não tem: o VI. A sua cena é a conversa com a Coroa Afogada,
## e o pacote não escreve nenhum momento de "após a luta" ali. Os outros sete
## têm par. Devolver vazio é a resposta certa, e quem chama tem de aceitar o
## vazio em vez de supor que toda cena tem um par.
##
## ## O que estava escrito aqui antes, e era falso
##
## Esta mesma nota dizia "o VI é conversa e não luta, e o VII fecha no mesmo
## lugar" — duas exceções. O VII TEM par: `m07_cantor_pos` está na tabela,
## vinte linhas acima. Eu escrevi a razão sem contar as chaves, e ela passou
## porque a função devolve a resposta certa por conta própria: ela pergunta à
## tabela, e não à nota. **Comentário errado ao lado de código certo não
## reprova em teste nenhum** — foi conferir quais capítulos a tabela fecha, uma
## chave por vez, que achou isto.
static func cena_pos_batalha(capitulo: String) -> String:
	var cena := cena_do_capitulo(capitulo)
	if cena.is_empty():
		return ""
	var pos := cena + "_pos"
	return pos if CONVERSAS.has(pos) else ""


## A fala de epílogo de um final de `Campanha.FINAIS`.
static func fala_do_final(final_id: String) -> String:
	var id := "m10_epilogo_" + final_id
	return id if CONVERSAS.has(id) else ""


## --- O prólogo ---

## A sequência de abertura, que toca uma vez antes do jogo começar.
const CENA_DA_ABERTURA := "cin00_abertura"

## O que se VÊ durante cada fala da abertura, caixa por caixa.
##
## Entrou em 10/11/2026, por teste da cliente: *"está ficando numa tela toda
## preta sem mostrar o prólogo completo"*. Ela tem razão, e a culpa é de uma
## decisão minha que eu defendi por escrito — pus o texto sobre PRETO e
## escrevi que o preto era "a ausência da animação, assumida em vez de
## disfarçada". Assumir a ausência é honesto num documento; **na tela é só uma
## tela preta.**
##
## As pinturas são as que já existem: 7 por cidade, 16 cidades, 112 no total.
## Nenhuma arte nova foi pedida nem feita.
##
## ## As escolhas, e o que nelas é meu
##
## O pacote descreve imagens que NÃO existem — o mapa desenhado a tinta, o
## eclipse, a cidade submersa. Escolhi, de entre o que há, o que menos mente:
## o **Lago de Vidro** para os séculos antigos, porque é a cidade de espelho e
## de vidro, e a **doca de Porto das Velas** para o presente, porque é onde a
## carta chega e onde o jogo começa. **Isto é direção de arte minha, não da
## cliente** — trocar é trocar o caminho nesta tabela, e nada mais.
const IMAGEM_DA_ABERTURA := {
	"cin00_mundo": [
		"res://art/world_maps_conceitos/v1/01-costa-de-valeclaro.png",
		"res://Cidades/lago_de_vidro_05_mirante_envidracado.png",
		"res://Cidades/terracos_cinza_07_mirante_cinzento.png",
		"res://Cidades/terracos_cinza_04_patio_afundado.png",
	],
	"cin00_lucca": ["res://Cidades/selane_docas_04_cais_da_lota.png"],
	"cin03_estrada": ["res://Cidades/marcos_posto_03_encruzilhada_caravanas.png"],
	"cin03_como_lutar": ["res://Cidades/marcos_posto_03_encruzilhada_caravanas.png"],
	"cin03_estrada_pos": ["res://Cidades/marcos_posto_03_encruzilhada_caravanas.png"],
	"cin00_abertura": [
		"res://Cidades/lago_de_vidro_05_mirante_envidracado.png",
		"res://Cidades/lago_de_vidro_07_teatro_da_margem.png",
		"res://Cidades/terracos_cinza_04_patio_afundado.png",
		"res://Cidades/lago_de_vidro_07_teatro_da_margem.png",
		"res://Cidades/terracos_cinza_07_mirante_cinzento.png",
		"res://Cidades/selane_docas_04_cais_da_lota.png",
	],
}


## A pintura da caixa `qual` desta cena, ou vazio.
##
## Vazio quando a cena não tem imagens, e também quando tem menos imagens que
## caixas — e nesse caso vale a ÚLTIMA, que é o que faz uma fala a mais não
## apagar o quadro. Devolver vazio aí deixaria a tela preta no meio da cena,
## que é exatamente o defeito que esta tabela existe para consertar.
static func imagem_da_cena(cena: String, qual: int) -> String:
	var lista: Array = IMAGEM_DA_ABERTURA.get(cena, [])
	if lista.is_empty() or qual < 0:
		return ""
	return String(lista[min(qual, lista.size() - 1)])

## A primeira cena jogável, no Porto das Velas.
const CENA_DAS_DOCAS := "cin01_docas"


## --- O que os moradores passam a dizer ---

## Morador -> as falas que ele ganha conforme a história anda.
##
## Transcritas do pacote §"Falas de retorno da vila — estados após capítulos",
## que é a lista em que a própria cliente já mapeou cada fala ao **id real do
## NPC**. Os quinze ids foram conferidos um a um contra `Vilas.VILAS`: existem
## todos, e em todos o id do NPC e o id do diálogo são a mesma palavra.
##
## ## A regra: a ÚLTIMA condição satisfeita ganha
##
## As listas estão em ordem de história. `reacao()` percorre e fica com a última
## que vale, não com a primeira — senão um morador com duas reações ficaria preso
## na mais antiga para sempre, e a fala mais recente, que é a que o jogador
## acabou de merecer, nunca apareceria.
##
## Sem nenhuma condição satisfeita, devolve vazio e o `Falas.gd` responde como
## sempre. **A fala cotidiana não é substituída**, que é o pedido explícito do
## §8: "manter as linhas cotidianas existentes e acrescentar estados de história
## nos IDs originais; não substituir todo o texto de `Falas.gd`".
##
## ## O que é CENA VISTA e por que não é CAPÍTULO FECHADO
##
## A leitura óbvia de "pós-cap. V" é "depois de o capítulo V fechar". Capítulo
## não fecha ainda (ver `GatilhosDaCampanha`), e com essa leitura as quinze falas
## seriam letra morta.
##
## Mas várias destas condições não são sobre o capítulo ter FECHADO: são sobre o
## jogador ter VISTO aquilo. A Menina do balde reage ao barco-reflexo, que é a
## cena das docas; o Cartógrafo e a Polidora reagem à lente do Lago de Vidro, que
## é a cena do capítulo VI, e o capítulo VI é conversa e não luta — não há
## "depois da luta" nele. Nesses casos **cena vista é a condição certa**, não um
## substituto.
##
## Onde a fala é mesmo sobre o que aconteceu DEPOIS da batalha — a carroceira
## que volta com três pessoas, a mãe que passa a contar a verdade inteira —, a
## condição é a cena de pós-batalha, e essas esperam. Preferi a fala que espera
## à fala que toca cedo: uma é pendência, a outra conta a história errada.
##
## ## Três tocam hoje, doze esperam
##
## Tocam: `selane_menina` (cena das docas), `marcos_cartografo` e
## `lago_de_vidro_2` (cena do capítulo VI). As outras doze esperam as cenas de
## pós-batalha ou o fechamento das missões.
##
## ## Uma divergência do pacote, para a cliente decidir
##
## O §8 ("Diálogos secundários reativos") traz cinco destas falas com redação
## DIFERENTE da lista que eu usei. Exemplo: aqui o Herborista diz "A raiz não
## cura saudade. Ensina a lembrar sem arrancar"; no §8 ele diz "Não cura. Ensina
## a lembrar sem arrancar a raiz". São o mesmo sentido em duas escritas. Usei a
## lista de retorno porque é a que já vem com o id do NPC, ou seja, a que a
## cliente já mapeou. Se ela preferir a redação do §8, é trocar o texto; as
## condições não mudam.
const REACOES := {
	## --- Tocam hoje ---
	"selane_menina": [
		{"cena": "cin01_docas", "fala": [
			{"quem": "Menina do balde", "texto":
				"Hoje olhei para a estrada.{p} Ela olhou de volta."}]},
	],
	"marcos_cartografo": [
		{"cena": "m06_coroa", "fala": [
			{"quem": "Cartógrafo", "texto":
				"Agora vejo as duas linhas.{p} Não sei qual delas fui eu que "
				+ "desenhei."}]},
	],
	"lago_de_vidro_2": [
		{"cena": "m06_coroa", "fala": [
			{"quem": "Polidora de lentes", "texto":
				"Agora sei o que a lente mostra.{p} Ainda prefiro vidro fosco."}]},
	],

	## --- Esperam a cena de pós-batalha do capítulo ---
	"marcos_carroceira": [
		{"cena": "m01_cartografo_pos", "fala": [
			{"quem": "Carroceira", "texto":
				"Não subimos.{p} Voltamos com três pessoas que estavam "
				+ "esperando do outro lado."}]},
	],
	"corvan_mae": [
		{"cena": "m02_mina_pos", "fala": [
			{"quem": "Mãe do garoto", "texto":
				"Agora eu conto a verdade inteira.{p} Mesmo a parte que dói."}]},
	],
	"kernvalt_sargento": [
		{"cena": "m04_sentinela_pos", "fala": [
			{"quem": "Sargento", "texto":
				"Quatro soldados, um fogo{p} e nenhuma ordem escondida."}]},
	],
	"kernvalt_fortaleza_dono": [
		{"cena": "m04_sentinela_pos", "fala": [
			{"quem": "Comandante rubra", "texto":
				"A ordem veio de dentro da história.{p} Isso não a torna justa."}]},
	],
	"terracos_cinza_2": [
		{"cena": "m04_sentinela_pos", "fala": [
			{"quem": "Anciã dos terraços", "texto":
				"A torre piscou uma vez.{p} Era só o fogo."}]},
	],
	"enxofre_baixo_3": [
		{"cena": "m04_sentinela_pos", "fala": [
			{"quem": "Menino de lenço", "texto":
				"Eu vi o fogo azul de novo.{p} Desta vez, todo mundo olhou."}]},
	],
	"selane_velho": [
		{"cena": "m05_mare_pos", "fala": [
			{"quem": "Velho do armazém", "texto":
				"Dessa vez o barco trouxe gente de volta."}]},
	],

	## --- Esperam o fechamento de uma missão ---
	"corvan_lanterneira": [
		{"missao": "sq01_lanterna", "fala": [
			{"quem": "Lanterneira", "texto":
				"Cinco piscadas.{p} Não é perigo. É resposta."}]},
	],
	"corvan_garoto": [
		{"missao": "sq01_lanterna", "fala": [
			{"quem": "Garoto da carroça", "texto":
				"A luz está acesa.{p} Eu sei que ele sabe."}]},
	],
	"pomar_alto_2": [
		{"missao": "sq03_pomar", "fala": [
			{"quem": "Herborista", "texto":
				"A raiz não cura saudade.{p} Ensina a lembrar sem arrancar."}]},
	],
	"aguas_bruma_1": [
		{"missao": "sq04_fogo", "fala": [
			{"quem": "Zeladora das termas", "texto":
				"A fonte voltou a esfriar.{p} A montanha está respirando."}]},
	],
	"kernvalt_recruta": [
		{"missao": "sq05_carta", "fala": [
			{"quem": "Recruta", "retrato": RETRATO_RECRUTA, "texto":
				"A próxima carta ainda não chegou.{p} Hoje isso é uma boa "
				+ "notícia."}]},
	],
}


## O que este morador diz AGORA, ou vazio se ele ainda não tem nada de novo.
##
## Vazio é a resposta normal e não é erro: o jogo tem mais de setenta moradores e
## quinze têm reação. Quem chama cai na fala de sempre, do `Falas.gd`.
static func reacao(dialogo_id: String, campanha: Campanha) -> Array:
	if campanha == null or not REACOES.has(dialogo_id):
		return []
	var escolhida: Array = []
	for r: Variant in REACOES[dialogo_id]:
		var regra: Dictionary = r
		if regra.has("cena") and not campanha.cena_vista(String(regra["cena"])):
			continue
		if regra.has("missao"):
			var id := String(regra["missao"])
			if campanha.estado_da_missao(id) != Campanha.MISSAO_FECHADA:
				continue
			## Reação presa a UMA das duas saídas da missão só vale naquela.
			## Nenhuma usa isto hoje; está aqui porque a `sq03` e a `sq05`
			## mudam a vila de maneiras opostas conforme a escolha, e quando
			## essas falas existirem elas vão precisar da distinção.
			if regra.has("escolha") 					and campanha.escolha_da_missao(id) != String(regra["escolha"]):
				continue
		escolhida = regra["fala"]
	return escolhida


## --- A escolha de cada missão ---

## O que a tela de escolha pergunta, e o rótulo de cada saída.
##
## **Estes textos são MEUS, e é a única coisa nesta tabela que não saiu da boca
## da cliente.** O pacote descreve as escolhas em prosa — *"Escolha: consumir as
## sementes para cura imediata ou plantá-las para recurso futuro na vila"* — e
## uma tela precisa de uma pergunta curta e de dois rótulos. Escrevi o mais
## perto possível da frase dela, sem acrescentar consequência que ela não tenha
## escrito. Se a redação não servir, é trocar aqui: os IDs (`plantar`,
## `consumir`) são o que o save guarda e o que escolhe a fala de conclusão, e
## esses não podem mudar sem migrar save.
const PERGUNTA_DA_MISSAO := {
	"sq01_lanterna": {
		"pergunta": "A lanterna fica ou volta com vocês?",
		"deixar": "Deixar acesa, como guia para quem ainda estiver lá dentro.",
		"trazer": "Trazer a lanterna de volta.",
	},
	"sq02_mapa": {
		"pergunta": "Qual camada fica no mapa público?",
		"ambas": "Publicar as duas rotas, lado a lado.",
		"conhecida": "Manter só a rota conhecida.",
	},
	"sq03_pomar": {
		"pergunta": "As sementes?",
		"plantar": "Plantar — a vila pode ter cura própria um dia.",
		"consumir": "Consumir agora, pela cura imediata.",
	},
	"sq04_fogo": {
		"pergunta": "O vapor vai para onde?",
		"termas": "Preservar as termas.",
		"ponte": "Preservar o calor da ponte.",
	},
	"sq05_carta": {
		"pergunta": "E a carta de amanhã?",
		"guardar": "Guardar a carta.",
		"destruir": "Destruir a carta.",
	},
}


## As duas opções de uma missão, prontas para o `EscolhaPainel`. Vazio quando
## a missão não tem pergunta escrita, e a ORDEM é a de `Campanha.ESCOLHAS_DA_MISSAO`
## — a mesma ordem em que o pacote as escreve.
static func opcoes_da_missao(missao: String) -> Array:
	var d: Dictionary = PERGUNTA_DA_MISSAO.get(missao, {})
	if d.is_empty():
		return []
	var saida: Array = []
	for e: Variant in Campanha.ESCOLHAS_DA_MISSAO.get(missao, []):
		var id := String(e)
		if not d.has(id):
			return []
		saida.append({"id": id, "texto": String(d[id])})
	return saida


static func pergunta_da_missao(missao: String) -> String:
	return String(PERGUNTA_DA_MISSAO.get(missao, {}).get("pergunta", ""))


## --- As missões secundárias ---
##
## Os três momentos de uma missão, pelo id dela em `Campanha.MISSOES`. Todas
## devolvem vazio quando a conversa não existe, e vazio é resposta legítima:
## só a `sq01_lanterna` tem cena de meio.

static func cena_de_inicio(missao: String) -> String:
	var id := missao + "_inicio"
	return id if CONVERSAS.has(id) else ""


static func cena_do_meio(missao: String) -> String:
	var id := missao + "_meio"
	return id if CONVERSAS.has(id) else ""


## A conclusão de uma missão, que pode depender da escolha.
##
## Tenta primeiro a versão da escolha (`sq03_pomar_fim_plantar`) e cai na
## comum (`sq04_fogo_fim`) quando a missão fecha igual dos dois jeitos. A ordem
## importa: começar pela comum faria as duas conclusões da `sq02` nunca
## aparecerem, e o jogo contaria a história errada sem errar nada.
static func cena_de_fim(missao: String, escolha: String = "") -> String:
	if not escolha.is_empty():
		var proprio := missao + "_fim_" + escolha
		if CONVERSAS.has(proprio):
			return proprio
	var comum := missao + "_fim"
	return comum if CONVERSAS.has(comum) else ""


## O que a `sq05_carta` acrescenta ao epílogo, se tiver sido guardada e se o
## final for a Porta Aberta. Fora dessas duas condições não há nada a dizer, e
## o silêncio é o conteúdo: sem a carta, o ciclo fica sem prova.
static func epilogo_da_carta(final_id: String, escolha: String) -> String:
	if final_id != Campanha.FINAL_PORTA_ABERTA or escolha != "guardar":
		return ""
	return "sq05_carta_epilogo_guardada"
