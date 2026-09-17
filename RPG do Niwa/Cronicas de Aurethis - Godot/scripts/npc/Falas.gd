class_name Falas
extends RefCounted

## O que os NPCs dizem.
##
## Mora aqui, e não em `data/dialogos/*.json`, e a decisão vale ser escrita.
## O `EQUIPE.md` previa arquivos de dados soltos, mas o projeto inteiro guarda
## conteúdo em tabela de GDScript — as 48 habilidades, as 16 árvores, as 12
## regiões, as 10 condições. Não existe um único `.json` em `res://`.
##
## A razão não é gosto: id errado numa tabela `const` é erro no teste, que roda
## em dois minutos; id errado num JSON é uma caixa vazia no meio de uma conversa,
## descoberta por quem estiver jogando. Uma fala é conteúdo obrigatório, e
## conteúdo obrigatório vai onde o compilador olha.
##
## ## Como uma conversa é escrita
##
## Uma lista de CAIXAS. Cada caixa é uma tela de diálogo: quem fala e o que
## está escrito. Trocar de `quem` no meio da lista é a conversa passando de uma
## pessoa para outra, e é por isso que o nome fica em cada caixa em vez de ficar
## no topo da conversa.
##
## `{p}` é pausa — ver `Dialogo`. Um quarto de segundo, para ritmo. Usado com
## parcimônia de propósito: pausa em toda frase vira lentidão, e o jogador
## aprende a pular tudo.
##
## ## O que estas falas fazem, além de existir
##
## Cada vila diz alguma coisa sobre o MUNDO que o mapa não diz sozinho: que a
## barca se ganha no porto, que a corda é o que separa encosta de paredão, que
## sem lanterna um túnel é um buraco. São os três meios de travessia do
## `MundoMapa`, ditos por quem mora ao lado deles. Não é missão e não é loja —
## as duas ficaram fora desta rodada por decisão do cliente. É o mundo se
## explicando pela boca de quem vive nele.

const CONVERSAS := {
	## --- Porto das Velas: onde o grupo desembarca -------------------------
	"selane_mestra": [
		{"quem": "Mestra do cais", "texto":
			"Vocês vieram pela água,{p} então já sabem o pouco que ela perdoa."},
		{"quem": "Mestra do cais", "texto":
			"O casco que traz gente para cá não serve para sair. Água parada "
			+ "pede outro casco, e esse ninguém empresta:{p} ganha-se."},
	],
	"selane_barqueiro": [
		{"quem": "Barqueiro", "texto":
			"Barca de fundo raso. Passa em canal de maré onde navio encalha."},
		{"quem": "Barqueiro", "texto":
			"Se quiserem uma,{p} o porto decide. Não eu."},
	],
	"selane_menina": [
		{"quem": "Menina do balde", "texto":
			"Você é de fora! Dá para ver pelo sapato."},
		{"quem": "Menina do balde", "texto":
			"Todo mundo que chega olha para o mar.{p} Quem é daqui olha para "
			+ "a estrada."},
	],
	"selane_velho": [
		{"quem": "Velho do armazém", "texto":
			"Provisão é o que decide viagem. Não é a perna, não é a coragem."},
		{"quem": "Velho do armazém", "texto":
			"Ganha-se lutando, gasta-se andando.{p} Nunca saia daqui com o "
			+ "saco pela metade."},
	],

	## --- Campina do Sol: a vila da estrada ------------------------
	"ravena_ferreira": [
		{"quem": "Ferreira", "texto":
			"Traga a lâmina quando ela parar de morder. Não quando quebrar."},
		{"quem": "Ferreira", "texto":
			"Aço bom avisa antes.{p} Quem não escuta é que fica sem arma no "
			+ "meio do campo."},
	],
	"ravena_taberneiro": [
		{"quem": "Taberneiro", "texto":
			"Daqui para dentro não tem mais vila. Tem gente,{p} mas vila não."},
		{"quem": "Taberneiro", "texto":
			"O Passo das Caravanas ainda é um posto. Depois dele é areia e o que a "
			+ "areia guarda."},
	],
	"ravena_guarda": [
		{"quem": "Guarda da praça", "texto":
			"Ninguém saiu da Campina com pressa.{p} Só não voltaram."},
		{"quem": "Guarda da praça", "texto":
			"Eu fico no poço. Se a noite trouxer alguma coisa,{p} ela passa "
			+ "por mim primeiro."},
	],

	## --- Passo das Caravanas: o cruzamento ----------------------------------
	"marcos_cartografo": [
		{"quem": "Cartógrafo", "texto":
			"O mapa na parede não está errado. Está VELHO,{p} que é pior."},
		{"quem": "Cartógrafo", "texto":
			"Desenhei a escarpa como encosta. Quem subiu depois me corrigiu "
			+ "de longe, gritando."},
		{"quem": "Cartógrafo", "texto":
			"Corda e cravo. É isso que separa uma encosta de um paredão,{p} e "
			+ "eu levei um ano para escrever essa linha."},
	],
	"marcos_carroceira": [
		{"quem": "Carroceira", "texto":
			"Levo o que couber para onde der. Hoje não dá para o norte."},
		{"quem": "Carroceira", "texto":
			"A Sentinela Rubra está de guarda dobrada.{p} Quando um posto "
			+ "dobra a guarda, não é para me impedir de passar."},
	],

	## --- Sentinela Rubra: a torre da caldeira ----------------------------
	"kernvalt_sargento": [
		{"quem": "Sargento", "texto":
			"Quatro soldados e um fogo. É o que a coroa achou que bastava."},
		{"quem": "Sargento", "texto":
			"O fogo não pode apagar.{p} Não pelo frio — pelo que vem quando "
			+ "escurece deste lado."},
	],
	"kernvalt_recruta": [
		{"quem": "Recruta", "texto":
			"Eu nunca vi o castelo. Só a parede que olha para cá."},
		{"quem": "Recruta", "texto":
			"Dizem que dá para subir.{p} Dizem também que quem subiu não "
			+ "desceu pelo mesmo lado."},
	],

	## --- Veio de Ferro: a boca da mina --------------------------------------------
	"corvan_capataz": [
		{"quem": "Capataz", "texto":
			"Cavamos atrás de metal.{p} Achamos outra coisa, e continuamos "
			+ "cavando, que é o que assusta."},
		{"quem": "Capataz", "texto":
			"A vila cresceu na entrada e nunca decidiu se fica ou vai."},
	],
	"corvan_lanterneira": [
		{"quem": "Lanterneira", "texto":
			"Sem uma destas, um túnel não é caminho.{p} É um buraco."},
		{"quem": "Lanterneira", "texto":
			"E não adianta comprar. As minhas eu dou a quem já provou que "
			+ "volta do escuro."},
	],
	"corvan_garoto": [
		{"quem": "Garoto da carroça", "texto":
			"Meu pai desceu no veio profundo. Faz três semanas."},
		{"quem": "Garoto da carroça", "texto":
			"Todo mundo aqui fala baixo quando eu pergunto.{p} Eu já entendi. "
			+ "Só quero que alguém diga."},
	],

	## --- DENTRO DE CASA ---------------------------------------------------
	##
	## Seis moradores que so existem depois que o jogador atravessa uma porta.
	##
	## Sao provisorios de proposito — o cliente vai escrever a historia, e estas
	## falas saem quando ela chegar. Provisorio nao quer dizer vazio: cada uma
	## diz do LUGAR, e nenhuma diz de enredo. Uma fala de recheio ("Ola,
	## viajante!") custaria o mesmo trabalho e ensinaria ao jogador que entrar
	## numa casa nao vale a pena, que e a licao mais cara que uma porta pode dar.
	##
	## A regra que elas seguem: quem esta dentro sabe algo que quem esta na rua
	## nao sabe. E o unico motivo pelo qual atravessar a porta e uma acao.
	"selane_armazenista": [
		{"quem": "Armazenista", "texto":
			"Conta pelo peso, não pelo caixote. Caixote mente."},
		{"quem": "Armazenista", "texto":
			"O que sobe a rampa daqui é o que o mundo lá fora vai comer no mês "
			+ "que vem.{p} Ninguém pensa nisso enquanto come."},
	],
	"ravena_serva": [
		{"quem": "Serva da taberna", "texto":
			"Senta onde quiser. As duas mesas do fundo mancam."},
		{"quem": "Serva da taberna", "texto":
			"Quem chega de fora sempre pergunta da estrada.{p} Eu só sei o que "
			+ "bebe quem volta dela."},
	],
	"ravena_hospede": [
		{"quem": "Hóspede", "texto":
			"Três noites. Ia ser uma."},
		{"quem": "Hóspede", "texto":
			"Não é a chuva que me segura.{p} É que daqui para a frente a "
			+ "estrada deixa de ter nome."},
	],
	"marcos_viajante": [
		{"quem": "Viajante", "texto":
			"Dormir em posto é dormir com um olho na porta. Você acostuma."},
		{"quem": "Viajante", "texto":
			"Levo carta de um lado para o outro. Já li nenhuma{p} e sei o "
			+ "conteúdo de todas pelo peso do lacre."},
	],
	"kernvalt_armeiro": [
		{"quem": "Armeiro", "texto":
			"Ferro daqui é ferro de guarda: pesado, feio, e volta inteiro."},
		{"quem": "Armeiro", "texto":
			"Lâmina bonita é lâmina que alguém puxou pouco.{p} Não me tragam "
			+ "bonita para consertar."},
	],
	"corvan_mae": [
		{"quem": "Mãe do garoto", "texto":
			"Ele fica na carroça o dia inteiro. Eu deixo."},
		{"quem": "Mãe do garoto", "texto":
			"Aqui dentro eu não consigo dizer para ele.{p} Lá fora ele não "
			+ "pergunta. Assim vai indo."},
	],
	"pomar_alto_1": [
		{"quem": "Colhedor", "texto": "Colheita boa este ano.{p} Boa demais: alguma coisa está comendo a mata por dentro."},
		{"quem": "Colhedor", "texto": "Se subir para o santuário, vá de dia. As raízes andam quando escurece."},
	],
	"pomar_alto_2": [
		{"quem": "Herborista", "texto": "Folha de pomar cura tosse. Folha do santuário cura saudade,{p} e é por isso que eu não colho."},
		{"quem": "Herborista", "texto": "O castelo lá em cima compra tudo que eu tenho e não diz para quê."},
	],
	"pomar_alto_3": [
		{"quem": "Menina do pomar", "texto": "Eu subo na árvore mais alta e vejo o mar!{p} Às vezes vejo um barco."},
		{"quem": "Menina do pomar", "texto": "Meu pai diz que a Vigília Verde é a única coisa entre a gente e o deserto."},
	],
	"pomar_alto_celeiro_dono": [
		{"quem": "Doceiro de frutas", "texto": "Tudo que não vende eu cozinho.{p} Tudo que eu cozinho vende."},
		{"quem": "Doceiro de frutas", "texto": "O santuário acima da vila solta raízes no inverno. As maçãs de lá ninguém come."},
	],
	"aguas_claras_1": [
		{"quem": "Moleiro", "texto": "O rio sobe duas mãos na primavera. A ponte aguenta três.{p} Ainda."},
		{"quem": "Moleiro", "texto": "Quem mói o grão sabe de tudo que a vila come, e de tudo que falta."},
	],
	"aguas_claras_2": [
		{"quem": "Pescador do rio", "texto": "Peixe de rio é miúdo, mas não afunda barco."},
		{"quem": "Pescador do rio", "texto": "Rio acima tem cachoeira e mais nada. Rio abaixo tem o mar e tudo o resto."},
	],
	"aguas_claras_3": [
		{"quem": "Dona da hospedaria", "texto": "Cama tem, sopa tem.{p} Silêncio não tem, por causa da roda."},
		{"quem": "Dona da hospedaria", "texto": "Viajante que chega pela ponte sempre pergunta pelo castelo. Nenhum volta contando."},
	],
	"aguas_claras_moinho_dono": [
		{"quem": "Filha do moleiro", "texto": "A roda não para nem de noite.{p} Quando para, a vila inteira acorda."},
		{"quem": "Filha do moleiro", "texto": "Farinha daqui vai até o castelo. Volta em moeda e em ordem."},
	],
	"oasis_tamara_1": [
		{"quem": "Dona do poço", "texto": "Água do oásis é de graça. O balde é que se paga."},
		{"quem": "Dona do poço", "texto": "Quem chega do litoral sempre bebe demais no primeiro dia."},
	],
	"oasis_tamara_2": [
		{"quem": "Guia mirim", "texto": "Eu conheço o caminho até a pedreira de olho fechado!{p} De olho aberto também."},
		{"quem": "Guia mirim", "texto": "Não é para ir aos cânions do leste. A areia de lá canta, e canta feio."},
	],
	"oasis_tamara_3": [
		{"quem": "Mercador de água", "texto": "Vendo odre, vendo sombra, vendo notícia.{p} A notícia sai mais cara."},
		{"quem": "Mercador de água", "texto": "O Palácio do Sol de Bronze fechou a estrada do norte. Ninguém passa sem o selo."},
	],
	"oasis_tamara_estalagem_dono": [
		{"quem": "Contratadora de guias", "texto": "Guia bom custa caro. Guia barato custa o resto da caravana."},
		{"quem": "Contratadora de guias", "texto": "Para o palácio, pela pedreira. Para a necrópole,{p} não contrato ninguém."},
	],
	"pedra_clara_1": [
		{"quem": "Canteiro", "texto": "Pedra clara é mole de cortar e dura de quebrar.{p} Igual gente daqui."},
		{"quem": "Canteiro", "texto": "O palácio pediu mais blocos para a muralha. Muralha contra o quê, ninguém diz."},
	],
	"pedra_clara_2": [
		{"quem": "Construtora", "texto": "Guindaste velho, corda nova. É assim que ninguém morre."},
		{"quem": "Construtora", "texto": "Da rampa de cima se vê o domo do palácio brilhando o dia todo."},
	],
	"pedra_clara_oficina_dono": [
		{"quem": "Afiador", "texto": "Cinzel cego não corta pedra. Corta dedo."},
		{"quem": "Afiador", "texto": "Metade das pontes da região saiu daqui, bloco por bloco."},
	],
	"terracos_nascente_1": [
		{"quem": "Hortelão", "texto": "Cada patamar bebe primeiro o de cima. O de baixo bebe o que sobra."},
		{"quem": "Hortelão", "texto": "Ano passado a água faltou três semanas. Vieram soldados, não chuva."},
	],
	"terracos_nascente_2": [
		{"quem": "Anciã dos canais", "texto": "Eu vi cavarem esses canais. Eu era a menina que carregava a lama."},
		{"quem": "Anciã dos canais", "texto": "Nascente não é de ninguém. Quem diz que é, está vendendo alguma coisa."},
	],
	"terracos_nascente_3": [
		{"quem": "Menino do canal", "texto": "Se pular no canal a guardiã grita.{p} Vale a pena mesmo assim."},
		{"quem": "Menino do canal", "texto": "Tem peixe no canal! Pequeno. Tipo, muito pequeno."},
	],
	"terracos_nascente_casa_dono": [
		{"quem": "Guardiã das comportas", "texto": "Abro a comporta de manhã e fecho de tarde.{p} Todo mundo me odeia um pouco."},
		{"quem": "Guardiã das comportas", "texto": "O palácio quer a chave das comportas. Enquanto eu viver, não leva."},
	],
	"porto_aurora_1": [
		{"quem": "Pescador do fiorde", "texto": "O gelo abriu cedo este ano. Bom para a pesca,{p} ruim para quem dorme na margem."},
		{"quem": "Pescador do fiorde", "texto": "No fundo do fiorde há luz à noite. Luz de forja, dizem os velhos."},
	],
	"porto_aurora_2": [
		{"quem": "Remendeira de redes", "texto": "Rede rasgada é peixe perdido. Peixe perdido é fome."},
		{"quem": "Remendeira de redes", "texto": "As redes voltam rasgadas por dente que não é de peixe."},
	],
	"porto_aurora_3": [
		{"quem": "Garoto do cais", "texto": "Eu levo recado até Águas de Bruma correndo!{p} Na volta eu ando."},
		{"quem": "Garoto do cais", "texto": "O mosteiro fechou o portão. Até os monges estão do lado de fora."},
	],
	"porto_aurora_defumadouro_dono": [
		{"quem": "Defumador", "texto": "Peixe defumado dura o inverno inteiro. Eu também."},
		{"quem": "Defumador", "texto": "O mosteiro compra meu peixe e paga em reza. Reza não esquenta casa."},
	],
	"pinho_branco_1": [
		{"quem": "Lenhador", "texto": "Árvore cai para onde o machado manda.{p} Neve cai para onde quer."},
		{"quem": "Lenhador", "texto": "A trilha do mosteiro está aberta, mas os monges não descem mais."},
	],
	"pinho_branco_2": [
		{"quem": "Tratadora de trenós", "texto": "Os cães não gostam da estrada do leste. Eu confio nos cães."},
		{"quem": "Tratadora de trenós", "texto": "Lenha para o inverno inteiro, e ainda assim a vila dorme de casaco."},
	],
	"pinho_branco_serraria_dono": [
		{"quem": "Serrador", "texto": "Pinho branco racha reto. Por isso a ponte do mosteiro ainda está de pé."},
		{"quem": "Serrador", "texto": "Trenó novo sai amanhã. Quem quiser subir o passo, que pague hoje."},
	],
	"aguas_bruma_1": [
		{"quem": "Zeladora das termas", "texto": "A água sai da montanha quente como sopa.{p} Ninguém sabe o que a esquenta."},
		{"quem": "Zeladora das termas", "texto": "Depois que acenderam a forja lá em cima, a fonte ficou mais quente."},
	],
	"aguas_bruma_2": [
		{"quem": "Velho do banho", "texto": "Venho aqui há quarenta invernos. O joelho agradece; a esposa, não."},
		{"quem": "Velho do banho", "texto": "O Veio de Ferro cavou fundo demais. Dá para ouvir martelo debaixo da neve."},
	],
	"aguas_bruma_3": [
		{"quem": "Viajante", "texto": "Andei desde o porto só para molhar os pés.{p} Valeu cada passo."},
		{"quem": "Viajante", "texto": "Dizem que a estrada para as caldeiras começa no mosteiro. Eu não vou."},
	],
	"aguas_bruma_pavilhao_dono": [
		{"quem": "Dona do pavilhão", "texto": "Aqui dentro ninguém briga. Ninguém consegue, de tão mole que sai da água."},
		{"quem": "Dona do pavilhão", "texto": "Viajante de armadura paga dobrado. Enferruja a banheira."},
	],
	"enxofre_baixo_1": [
		{"quem": "Mineiro do enxofre", "texto": "Aqui o ar arde no nariz. Depois de um ano, arde na alma."},
		{"quem": "Mineiro do enxofre", "texto": "Os soldados da cidadela passam de noite e não olham para ninguém."},
	],
	"enxofre_baixo_2": [
		{"quem": "Coletora de reagentes", "texto": "O amarelo mais bonito é o mais perigoso. Igual quase tudo."},
		{"quem": "Coletora de reagentes", "texto": "Quem vem do norte sempre tosse três dias. No quarto dia para ou vai embora."},
	],
	"enxofre_baixo_3": [
		{"quem": "Menino de lenço", "texto": "Lenço molhado no nariz, sempre!{p} Minha mãe fala isso toda hora."},
		{"quem": "Menino de lenço", "texto": "Eu vi o vulcão soltar fogo azul uma vez. Ninguém acreditou."},
	],
	"enxofre_baixo_botica_dono": [
		{"quem": "Boticária", "texto": "Enxofre, cinza e sal de pedra. Com isso se faz remédio, pólvora ou encrenca."},
		{"quem": "Boticária", "texto": "A cidadela do portão negro compra reagente aos barris. Nunca diz para quê."},
	],
	"terracos_cinza_1": [
		{"quem": "Lavrador da cinza", "texto": "Cinza é o melhor adubo do mundo. Só precisa o vulcão não acordar."},
		{"quem": "Lavrador da cinza", "texto": "Tudo que planto aqui cresce preto por fora e doce por dentro."},
	],
	"terracos_cinza_2": [
		{"quem": "Anciã dos terraços", "texto": "Três vezes a lava desceu. Três vezes a gente subiu os muros de novo."},
		{"quem": "Anciã dos terraços", "texto": "A torre da Sentinela pisca quando a caldeira mexe. Esta semana piscou duas vezes."},
	],
	"terracos_cinza_silo_dono": [
		{"quem": "Menino do silo", "texto": "Eu conto os sacos. Tem sempre um a menos.{p} Acho que é rato."},
		{"quem": "Menino do silo", "texto": "O bastião leva metade do grão. A outra metade o rato leva."},
	],
	"lago_de_vidro_1": [
		{"quem": "Vidreiro", "texto": "Vidro bom sai da areia da cratera. Vidro ruim sai da pressa."},
		{"quem": "Vidreiro", "texto": "A água do lago não congela nem ferve. Ninguém nada nela duas vezes."},
	],
	"lago_de_vidro_2": [
		{"quem": "Polidora de lentes", "texto": "Uma lente boa leva um mês. Um arranhão leva um segundo."},
		{"quem": "Polidora de lentes", "texto": "Da Sentinela Rubra dá para ver o bastião inteiro com uma lente minha."},
	],
	"lago_de_vidro_3": [
		{"quem": "Aprendiz", "texto": "Eu já queimei a mão três vezes. O mestre diz que é pouco."},
		{"quem": "Aprendiz", "texto": "Um dia vou soprar uma garrafa do tamanho de mim!"},
	],
	"lago_de_vidro_forno_dono": [
		{"quem": "Mestre vidreiro", "texto": "O forno não apaga desde que meu avô acendeu.{p} Se apagar, eu apago junto."},
		{"quem": "Mestre vidreiro", "texto": "O bastião encomendou lentes do tamanho de uma porta. Para ver o quê, de tão longe?"},
	],
	## Os lojistas (17/09/2026). A conversa e curta porque o balcao abre
	## logo depois dela.
	"selane_docas_loja": [
		{"quem": "Vendedora do cais", "texto":
			"Corda, pão seco e o que a maré deixou.{p} Paga-se em moeda, não em conversa."},
	],
	"ravena_praca_loja": [
		{"quem": "Merceeiro", "texto":
			"Da campina sai trigo e sai gente.{p} O trigo eu vendo; a gente, deixo ir."},
	],
	"marcos_posto_loja": [
		{"quem": "Tropeiro", "texto":
			"Caravana que para aqui leva ração.{p} Quem não leva, eu encontro na volta."},
	],
	"kernvalt_guarda_loja": [
		{"quem": "Intendente", "texto":
			"Sobra do paiol da guarda.{p} Não pergunte de onde saiu, pergunte quanto custa."},
	],
	"corvan_bocamina_loja": [
		{"quem": "Vendeiro da mina", "texto":
			"Estilhaço de veio quente.{p} Embrulhe em pano, que ele não gosta de bolso."},
	],
	"pomar_alto_loja": [
		{"quem": "Quitandeira", "texto":
			"Fruta que aguenta estrada e água de calha.{p} O resto apodrece antes de você chegar."},
	],
	"aguas_claras_loja": [
		{"quem": "Aguadeiro", "texto":
			"Esta água foi decantada três vezes.{p} Por isso custa três vezes mais."},
	],
	"oasis_tamara_loja": [
		{"quem": "Mascate das dunas", "texto":
			"No deserto o preço sobe com o sol.{p} Compre agora, que ainda é de manhã."},
	],
	"pedra_clara_loja": [
		{"quem": "Vendedora de sal", "texto":
			"Sal e carne seca.{p} Pouco, mas é o que chega vivo até o próximo poço."},
	],
	"terracos_nascente_loja": [
		{"quem": "Feirante dos terraços", "texto":
			"Subiu os degraus todos?{p} Então merece desconto nenhum, mas merece sentar."},
	],
	"porto_aurora_loja": [
		{"quem": "Peleiro", "texto":
			"Peixe defumado e pedra que esquenta a mão.{p} No frio, as duas coisas salvam."},
	],
	"pinho_branco_loja": [
		{"quem": "Lenhadora", "texto":
			"Pão de centeio e toucinho.{p} Estrada de neve come mais do que a de terra."},
	],
	"aguas_bruma_loja": [
		{"quem": "Vendedor da bruma", "texto":
			"Na névoa ninguém vê o balcão.{p} Quem acha, compra; quem não acha, volta amanhã."},
	],
	"enxofre_baixo_loja": [
		{"quem": "Boticária do enxofre", "texto":
			"Pó que arde e água que acalma o fôlego.{p} Não confunda os frascos."},
	],
	"terracos_cinza_loja": [
		{"quem": "Trocador de cinza", "texto":
			"Aqui se troca o que o vulcão deixa.{p} Hoje ele deixou brasa."},
	],
	"lago_de_vidro_loja": [
		{"quem": "Vidreira do balcão", "texto":
			"Frasco de vidro do lago, e o que vai dentro.{p} O vidro sai caro, o resto é brinde."},
	],
	## As casas novas e os tres castelos (17/09/2026).
	"selane_casa_rede_morador": [
		{"quem": "Remendadeira", "texto":
			"Rede rasgada volta do mar antes do peixe.{p} Eu remendo as duas coisas."},
	],
	"selane_paco_dono": [
		{"quem": "Camareira do paço", "texto":
			"O paço olha o mar de cima.{p} Daqui se vê quem chega antes de o porto saber."},
	],
	"selane_paco_escriba": [
		{"quem": "Escrivã do paço", "texto":
			"Toda carta que entra em Selane passa por esta mesa.{p} A sua também vai passar."},
	],
	"selane_paco_sentinela": [
		{"quem": "Guarda do portão", "texto":
			"Armas ficam na entrada.{p} As suas eu deixo passar, mas estou olhando."},
	],
	"ravena_casa_forno_morador": [
		{"quem": "Padeiro da rua", "texto":
			"O forno acende antes do sol.{p} Quem passa cedo leva pão quente, e ninguém passa cedo."},
	],
	"marcos_casa_muda_morador": [
		{"quem": "Tratadora", "texto":
			"Aqui a mula descansa e o dono espera.{p} Adivinhe quem reclama mais."},
	],
	"kernvalt_casa_arreio_morador": [
		{"quem": "Seleira", "texto":
			"Couro de sentinela é costurado três vezes.{p} A primeira pelo uso, as outras pelo susto."},
	],
	"kernvalt_fortaleza_dono": [
		{"quem": "Comandante rubra", "texto":
			"A Sentinela não cai por assalto.{p} Cai por dentro, e é isso que me tira o sono."},
	],
	"kernvalt_fortaleza_escriba": [
		{"quem": "Ferreiro da fortaleza", "texto":
			"Aqui a bigorna não para.{p} Lâmina de muralha gasta mais que lâmina de estrada."},
	],
	"kernvalt_fortaleza_sentinela": [
		{"quem": "Recruta de guarda", "texto":
			"Eu levo recado de torre em torre.{p} Corro mais que o vento da muralha."},
	],
	"corvan_casa_lampiao_morador": [
		{"quem": "Lampioneiro", "texto":
			"Cada lampião desce com um nome escrito.{p} Se ele volta apagado, alguém vai buscar."},
	],
	"pomar_alto_casa_estufa_morador": [
		{"quem": "Enxertadeira", "texto":
			"A muda pega se você conversar com ela.{p} Não é verdade, mas pega."},
	],
	"aguas_claras_casa_calha_morador": [
		{"quem": "Calheiro", "texto":
			"A água chega pela calha e sai pela horta.{p} No meio, passa por esta casa."},
	],
	"oasis_tamara_casa_tenda_morador": [
		{"quem": "Tecelã do oásis", "texto":
			"Tecido claro engana o sol.{p} Por isso o deserto todo se veste de areia."},
	],
	"pedra_clara_casa_poco_morador": [
		{"quem": "Poceira", "texto":
			"O poço é raso e a fila é longa.{p} Beba pouco e volte depois."},
	],
	"terracos_nascente_casa_banho_morador": [
		{"quem": "Banhista", "texto":
			"A água da nascente sobe quente por dentro da pedra.{p} Sente e deixe as botas."},
	],
	"terracos_solar_dono": [
		{"quem": "Senhora do solar", "texto":
			"A nascente é da casa, e a casa é de quem cuida dela.{p} Por ora, sou eu."},
	],
	"terracos_solar_escriba": [
		{"quem": "Copeiro do solar", "texto":
			"Água da fonte, pão quente e silêncio.{p} O silêncio é o mais difícil de servir."},
	],
	"terracos_solar_sentinela": [
		{"quem": "Guarda do solar", "texto":
			"Degrau molhado já derrubou mais gente que espada.{p} Suba pelo lado seco."},
	],
	"porto_aurora_casa_lenha_morador": [
		{"quem": "Lenheira do porto", "texto":
			"Lenha seca vale mais que peixe no inverno.{p} Peixe eu pesco; lenha eu guardo."},
	],
	"pinho_branco_casa_resina_morador": [
		{"quem": "Resineiro", "texto":
			"A resina fecha barco, bota e ferida.{p} O gosto é que não serve pra nada."},
	],
	"aguas_bruma_casa_sino_morador": [
		{"quem": "Sineiro", "texto":
			"Na bruma o sino faz o trabalho do farol.{p} Conte as badaladas e você sabe onde está."},
	],
	"enxofre_baixo_casa_mascara_morador": [
		{"quem": "Mascareira", "texto":
			"Pano molhado sobre a boca, e o enxofre fica do lado de fora.{p} Leve dois."},
	],
	"terracos_cinza_casa_peneira_morador": [
		{"quem": "Peneireira", "texto":
			"A cinza passa, a pedra fica.{p} É esse o dia inteiro, e é bom assim."},
	],
	"lago_de_vidro_casa_lapida_morador": [
		{"quem": "Lapidário", "texto":
			"Vidro do lago corta quem tem pressa.{p} Eu tenho paciência e dez dedos."},
	],
}


static func existe(id: String) -> bool:
	return CONVERSAS.has(id)


## As caixas de uma conversa, ou lista vazia.
static func conversa(id: String) -> Array:
	return CONVERSAS.get(id, [])


## Todos os ids escritos, na ordem da tabela.
static func ids() -> Array[String]:
	var saida: Array[String] = []
	for id: String in CONVERSAS:
		saida.append(String(id))
	return saida
