class_name CatalogoDeHabilidades
extends RefCounted

## Acha uma habilidade pelo NOME em qualquer tabela do jogo.
##
## ## Por que isto existe, e por que não é um detalhe de ferramenta
##
## A captura `--demo-tela mira --demo-hab <nome>` precisa montar uma habilidade
## que talvez ninguém em campo traga — as formas que mais precisam ser vistas
## são justamente as raras, porque são as que ninguém viu desenhadas. A primeira
## versão dessa busca era uma lista de duas tabelas escrita à mão dentro do
## `match` da cena de batalha, e ela estava incompleta: faltava
## `TacticalSkillbook.SEGUNDO`, o par de golpes de cada família do bestiário.
##
## Vinte e quatro habilidades invisíveis para a ferramenta, e entre elas TRÊS
## DAS CINCO MAIORES ÁREAS DO JOGO. Pedir uma delas devolvia nada, a captura
## voltava ao caso fácil e não dizia nada a ninguém — o defeito que a ferramenta
## tinha acabado de consertar, sobrevivendo dentro de um dicionário que ela não
## sabia que existia.
##
## A lista continua sendo uma lista; o que mudou é que ela tem um lugar com
## nome, e um teste que a percorre por reflexão contra as constantes dos dois
## catálogos. Quando alguém escrever `TERCEIRO`, o teste reprova no mesmo dia em
## vez de a ferramenta emudecer por seis meses.

## As tabelas onde há habilidade escrita, na ordem em que se procura.
##
## `POR_PAPEL` primeiro porque é o que o jogador leva para o campo; o bestiário
## depois. A ordem só decide o desempate de nomes repetidos, e nome repetido
## entre elenco e bestiário é outra coisa que um teste cobra.
static func tabelas() -> Array[Dictionary]:
	return [
		## MONTADA, e não `HABILIDADES` cru. A camada
		## `NodeCatalog.AJUSTES_DE_IDENTIDADE` troca o nome de 77 habilidades —
		## é ela que diz "Mina Incendiária" onde a base ainda diz
		## "alan_asa_de_brasa". Lendo a base crua, a busca procurava por nomes
		## que o jogo não mostra mais e não achava nenhum dos que mostra.
		##
		## É a mesma falha que esta classe existe para impedir, uma volta mais
		## fundo: não uma tabela fora da lista, mas uma CAMADA da tabela listada.
		NodeCatalog.habilidades_do_grid(),
		## E a BASE crua logo atrás, para o nome ANTIGO também achar.
		##
		## Vem depois de propósito: em empate quem responde é a montada, que é o
		## nome que o jogo mostra. Guardar as duas custa umas dezenas de entradas
		## no índice e paga por si na primeira vez que alguém pedir uma captura
		## usando o nome que leu num documento de seis meses atrás.
		NodeCatalog.HABILIDADES,
		TacticalSkillbook.POR_PAPEL,
		TacticalSkillbook.POR_FAMILIA,
		TacticalSkillbook.SEGUNDO,
		TacticalSkillbook.POR_INIMIGO,
		TacticalSkillbook.MAGIAS,
	]


## A habilidade chamada `nome`, montada, ou `null`.
##
## Devolve uma cópia montada por `TacticalSkill.criar` e não a entrada crua: quem
## chama quer uma habilidade para mirar, e a entrada crua é um dicionário
## congelado que não sabe responder `area_ativa()`.
static func por_nome(nome: String) -> TacticalSkill:
	if nome.is_empty():
		return null
	for tabela: Dictionary in tabelas():
		for chave: String in tabela:
			var d: Dictionary = tabela[chave]
			if String(d.get("nome", "")) == nome:
				return TacticalSkill.criar(d)
	return null


## Todo nome de habilidade que as tabelas conhecem. Para o teste poder cobrar a
## cobertura sem repetir a lista de tabelas — se ele repetisse, ele erraria a
## lista exatamente como a ferramenta errou.
static func nomes() -> Array[String]:
	var saida: Array[String] = []
	for tabela: Dictionary in tabelas():
		for chave: String in tabela:
			var n := String(Dictionary(tabela[chave]).get("nome", ""))
			if not n.is_empty() and not saida.has(n):
				saida.append(n)
	return saida
