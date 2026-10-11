class_name Povoamento

## DE ONDE SAEM OS BICHOS DE CADA REGIÃO (cliente, 10/10/2026, pedido E).
##
## ## O buraco que isto fecha
##
## Até hoje o jogo tinha DUAS fontes de inimigo e um vazio no meio:
##
## - as cinco masmorras (`Vilas.bichos`), com lista escrita à mão;
## - e, fora delas, **um grupo fixo escrito no código** da cena de batalha —
##   `Eco_Comum, Eco_Elite, Guardiao_de_Pedra_Comum, Trapaceiro_Comum,
##   Eco_Comum` —, o mesmo quinteto do primeiro trecho ao último, em qualquer
##   região.
##
## Medido em 10/10/2026: de 83 fichas do bestiário, a maior parte não era
## alcançável porque não havia de onde sair. O cliente pediu "inimigos mais
## inteligentes"; o que ele sentia era enfrentar sempre os mesmos cinco. Nenhum
## peso de IA conserta isso.
##
## ## A regra, em duas linhas
##
## 1. **Masmorra com lista à mão manda.** Lista escrita é afirmação de projeto
##    — quem a escreveu escolheu aqueles encontros, naquelas células, com
##    aquelas escoltas. Esta classe não a substitui nem a completa.
## 2. **O resto deriva da FAIXA que a região já declara** em
##    `Escalonamento.POR_REGIAO`. A faixa existia desde 06/10 e nada a ligava à
##    batalha; aqui ela vira a lista de quem pode aparecer.
##
## Chefe e mini-chefe ficam **fora** da lista derivada. A faixa os isenta de
## propósito (ver `Escalonamento.cabe`), e isenção de faixa viraria aqui o
## contrário do que ela quer dizer: um chefe cabendo em toda região. Chefe se
## coloca à mão, que é o que a masmorra faz.
##
## ## O que esta classe NÃO faz
##
## Não sorteia, não monta encontro e não liga nada à batalha: ela diz QUEM PODE
## aparecer em cada lugar. Quem sorteia é a cena, e isso é de outro setor nesta
## rodada.

const PASTA := "res://data/enemies"

static var _fichas: Array[String] = []
static var _dados := {}
static var _listas := {}


## Todas as fichas do bestiário, pelo id do arquivo.
static func fichas() -> Array[String]:
	if not _fichas.is_empty():
		return _fichas
	var dir := DirAccess.open(PASTA)
	if dir == null:
		push_error("Povoamento: não abri " + PASTA)
		return _fichas
	for nome: String in dir.get_files():
		## `.remap` aparece no lugar do `.tres` quando o jogo roda exportado.
		var id := nome.trim_suffix(".remap").trim_suffix(".tres")
		if nome.ends_with(".tres") or nome.ends_with(".tres.remap"):
			if not _fichas.has(id):
				_fichas.append(id)
	_fichas.sort()
	return _fichas


static func dados(id: String) -> EnemyData:
	if _dados.has(id):
		return _dados[id]
	var ed := load("%s/%s.tres" % [PASTA, id]) as EnemyData
	_dados[id] = ed
	return ed


## As regiões que declaram faixa. É a lista de lugares que o jogo conhece.
static func regioes() -> Array[String]:
	var saida: Array[String] = []
	for r: Variant in Escalonamento.POR_REGIAO.keys():
		saida.append(String(r))
	saida.sort()
	return saida


## A região tem lista escrita à mão? (As cinco masmorras têm.)
static func tem_mao(regiao: String) -> bool:
	return not Vilas.bichos(regiao).is_empty()


## QUEM PODE APARECER nesta região, pelos ids das fichas.
##
## Com lista à mão, são os ids que os encontros dela põem em campo — pedidos a
## `Escalonamento.lista_de_combate`, que é a mesma função que a batalha usa, e
## não uma segunda leitura do mesmo dicionário.
static func lista_de(regiao: String) -> Array[String]:
	if _listas.has(regiao):
		return _listas[regiao]
	var saida: Array[String] = []
	if tem_mao(regiao):
		for e: Variant in Vilas.bichos(regiao):
			for id: String in Escalonamento.lista_de_combate(e as Dictionary):
				if not saida.has(id):
					saida.append(id)
	else:
		for id: String in fichas():
			var ed := dados(id)
			if ed == null:
				continue
			if Bestiario.papel_de(ed) in [Bestiario.CHEFE, Bestiario.MINI_CHEFE]:
				continue
			if Escalonamento.cabe(ed, regiao):
				saida.append(id)
	saida.sort()
	_listas[regiao] = saida
	return saida


## As fichas que NÃO aparecem na lista de região nenhuma.
##
## Não é lixo: chefe e mini-chefe estão aqui por regra, e ficha cuja faixa não
## corresponde a trecho nenhum também. São coisas diferentes e o relatório as
## separa — ver `tools/MedePovoamento.gd`.
static func orfas() -> Array[String]:
	var vistas := {}
	for r: String in regioes():
		for id: String in lista_de(r):
			vistas[id] = true
	var saida: Array[String] = []
	for id: String in fichas():
		if not vistas.has(id):
			saida.append(id)
	return saida


## As fichas colocadas À MÃO numa masmorra que estão FORA da faixa que a
## própria masmorra declara, com a distância: `[[id, nivel, de, ate], ...]`.
##
## Lista à mão é afirmação de projeto e esta função não a corrige — ela só diz
## onde a mão e a faixa discordam, para alguém decidir qual das duas muda.
static func fora_da_faixa(regiao: String) -> Array:
	var saida: Array = []
	if not tem_mao(regiao) or not Escalonamento.tem(regiao):
		return saida
	var f := Escalonamento.faixa_dos_bichos(regiao)
	for id: String in lista_de(regiao):
		var ed := dados(id)
		if ed == null or Escalonamento.cabe(ed, regiao):
			continue
		saida.append([id, ed.level, int(f[0]), int(f[1])])
	return saida


## O MESMO, ignorando a isenção de chefe e mini-chefe.
##
## `Escalonamento.cabe` deixa o chefe passar de propósito: é dele o direito de
## ser o teto do trecho. Mas a isenção esconde duas coisas diferentes debaixo
## do mesmo "cabe" — o chefe acima da faixa, que é projeto, e o chefe ABAIXO
## dela, que não é. Esta função mostra o cru, para alguém comparar as duas
## leituras em vez de confiar numa só.
static func fora_da_faixa_cru(regiao: String) -> Array:
	var saida: Array = []
	if not tem_mao(regiao) or not Escalonamento.tem(regiao):
		return saida
	var f := Escalonamento.faixa_dos_bichos(regiao)
	for id: String in lista_de(regiao):
		var ed := dados(id)
		if ed == null:
			continue
		if ed.level >= int(f[0]) and ed.level <= int(f[1]):
			continue
		saida.append([id, ed.level, int(f[0]), int(f[1])])
	return saida
