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
