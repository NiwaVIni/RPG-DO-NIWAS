class_name PartyLoadout
extends RefCounted

## Quem entra em campo e com que build. É a decisão do jogador, e é a única
## coisa que separa um personagem de outro mecanicamente.
##
## Cada personagem tem **dois slots de build**. Um slot guarda o papel equipado,
## a trilha de entrada na rede e os nós já ativados — tudo junto, porque a
## decisão do jogador é o conjunto, não as partes. O slot ativo é o que entra em
## campo; o outro fica guardado, intacto, para ser trocado antes da batalha sem
## desmontar nada.
##
## Fica em JSON em `user://` porque precisa sobreviver ao fechamento do jogo e
## ser editável na mão. Nada aqui é derivado: se o arquivo diz que Lu está no
## slot 2 com Vigília, Lu entra curando, e o jogo não discute.

const CAMINHO := "user://loadout.json"

## Desde a versão 8 (13/09/2026) cada herói tem UMA rede, e não dois slots de
## build: ADR-004, reafirmada pelo cliente. Save antigo fica com o slot que
## estava ativo.
const VERSAO_SEM_BUILDS := 8

## Desde a versao 9 (22/09/2026) a rede anda com AP e esferas, no estilo do
## tabuleiro do FFX, e nao mais com BP por nivel. Save antigo e migrado em
## `CharacterProgress.de_dicionario`: os nos comprados continuam acesos e o BP
## que sobrava vira nivel de grid parado.
const VERSAO_COM_ESFERAS := 9

## Desde a versao 10 (02/10/2026) o mundo guarda o DESGASTE: a fracao de vida e
## de anima com que cada heroi saiu da ultima batalha (ver `ProgressoMundo`).
##
## Save de versao 9 ou menor nao tem o campo, e isso NAO e erro: ele cai em
## vazio, e vazio quer dizer CHEIO. Quem salvou antes desta regra jogou um jogo
## em que o recurso nao atravessava a porta, e abrir o save dele nao pode cobrar
## um desgaste que ele nunca sofreu. A migracao, portanto, nao converte nada —
## ela so nao inventa.
const VERSAO_COM_DESGASTE := 10

## Desde a versao 11 (05/11/2026) o save guarda a CAMPANHA: abertura vista,
## capitulos fechados, missoes secundarias e o final escolhido (ver
## `Campanha`). Entrou com o pacote Umbraluna que a cliente entregou.
##
## Save de versao 10 ou menor nao tem o campo, e isso NAO e erro: ele cai em
## campanha NAO COMECADA, que e exatamente o que aquela pessoa jogou. A
## migracao nao converte nada — ela so nao inventa que alguem viu uma abertura
## que ainda nao existia.
const VERSAO_COM_CAMPANHA := 11

## Para onde o loadout é lido e gravado. É `static var` e não constante para os
## testes poderem apontar para um arquivo descartável: uma suíte que grava no
## save de verdade apaga a party do jogador toda vez que roda.
static var caminho_ativo := CAMINHO

## Quantos entram em campo de uma vez. O elenco é de dezesseis; o
## tabuleiro recebe cinco por vez e o resto espera no banco, de onde pode
## ser chamado no meio da luta.
##
## O número vive aqui e não espalhado pelas telas porque mapa apertado
## pode um dia querer quatro e mapa largo, seis.
const EM_CAMPO := 5

## Ordem de entrada em campo. Casa com os pontos de entrada do mapa.
##
## Atenção ao histórico: esta lista já fez DOIS trabalhos ao mesmo tempo
## — dizia quem nasce no tabuleiro E quem aparece para evoluir. Como ela
## tinha cinco nomes, onze personagens não existiam em lugar nenhum do
## jogo, com árvore montada e tudo. Uma lista, dois significados: o bug
## não estava em nenhuma linha de código, estava no nome da variável.
var ordem: Array[String] = []

## Todo mundo que o jogador possui, esteja em campo ou no banco. É esta
## que a tela da rede e o acampamento percorrem.
var elenco: Array[String] = []

## --- Progressão do grupo -----------------------------------------------------
##
## O nível é DO GRUPO, e não de cada um. É escolha de desenho e combina com o
## resto: o que separa um personagem de outro aqui é a build e a rede que o
## jogador montou, não quantas vezes ele saiu para o campo. Nível individual
## faria o jogador levar sempre os mesmos cinco para não "perder" progresso, o
## que é o oposto do banco de dezesseis que o jogo acabou de ganhar.
##
## O EXP era um número flutuante bonito e MAIS NADA: `nivel` estava fixo em 8,
## nunca subia, e como os BP saem do nível (`4 + nivel`), a rede também nunca
## abria. O ciclo inteiro entre batalhas — lutar, subir, gastar — não existia.
var exp_total: int = 0
var nivel: int = 8

## nome do personagem -> CharacterProgress, a rede dele.
## Preenchido sob demanda: personagem que nunca foi editado não ocupa espaço.
var redes: Dictionary = {}

## --- Progressão ---------------------------------------------------------------

## Soma EXP à bolsa do grupo e devolve quantos níveis subiram.
##
## O nível é sempre RECALCULADO da bolsa, nunca incrementado: assim não existe
## estado que possa sair de sincronia com o EXP guardado, nem save antigo que
## carregue um nível que a bolsa não justifica.
func ganhar_exp(quanto: int) -> int:
	if quanto <= 0:
		return 0
	var antes := nivel
	exp_total += quanto
	nivel = _nivel_do_exp(exp_total)
	return maxi(0, nivel - antes)


## O que a vitória rende, entregue de uma vez: EXP do grupo, AP de quem lutou,
## moedas, esferas e o que caiu do chefe (cliente, 22/09/2026).
##
## `espolio` é o que `TacticsBattle.espolio_da_vitoria` somou, e `quem` é quem
## estava em campo. O AP vai só para eles: é a regra da fonte, e é o que faz
## trocar gente no banco ser uma decisão e não um detalhe.
##
## Devolve um resumo para a tela anunciar — quem grava é quem chamou, com
## `salvar()`.
func receber_espolio(espolio: Dictionary, quem: Array) -> Dictionary:
	var ganho_exp := int(espolio.get("exp", 0))
	var ap := int(espolio.get("ap", 0))
	var resumo := {"exp": ganho_exp, "subiu": ganhar_exp(ganho_exp), "ap": ap,
		"moedas": 0, "esferas": 0, "itens": [], "niveis": 0}
	for nome: Variant in quem:
		var subiu := progresso_de(String(nome)).ganhar_ap(ap)
		resumo["niveis"] = maxi(int(resumo["niveis"]), subiu)

	var din := int(espolio.get("moedas", 0))
	if din > 0 and mundo != null:
		mundo.moedas = mini(ProgressoMundo.MOEDAS_MAXIMAS, mundo.moedas + din)
		resumo["moedas"] = din

	var caidas: Dictionary = espolio.get("esferas", {})
	for tipo: String in caidas:
		Esferas.guardar(esferas, tipo, int(caidas[tipo]))
		resumo["esferas"] = int(resumo["esferas"]) + int(caidas[tipo])

	## O que o chefe deixou vai para onde aquilo mora: esfera na bolsa de
	## esferas, equipamento no baú, item na bolsa de batalha salva.
	for id: Variant in espolio.get("itens", []):
		var s := String(id)
		if Esferas.eh_esfera(s):
			Esferas.guardar(esferas, s)
		elif Armory.existe(s):
			arsenal[s] = estoque(s) + 1
		elif mundo != null and Inventory.CATALOGO.has(s):
			mundo.bolsa[s] = mini(ProgressoMundo.BOLSA_MAXIMA_POR_ITEM,
				int(mundo.bolsa.get(s, 0)) + 1)
		else:
			continue
		(resumo["itens"] as Array).append(Economia.nome(s))
	return resumo


## Quanto falta para o próximo nível. A tela mostra; ninguém recalcula por fora.
func exp_no_nivel() -> int:
	return exp_total - TacticalUnit.exp_para_nivel(nivel)


func exp_do_nivel() -> int:
	return maxi(1, TacticalUnit.exp_para_nivel(nivel + 1)
		- TacticalUnit.exp_para_nivel(nivel))


## Teto de 40 e não `while` aberto: uma bolsa corrompida com um número enorme
## prenderia o jogo num laço antes de qualquer tela aparecer.
static func _nivel_do_exp(quanto: int) -> int:
	var n := 1
	while n < 40 and quanto >= TacticalUnit.exp_para_nivel(n + 1):
		n += 1
	return n


## --- Arsenal -----------------------------------------------------------------
##
## Duas tabelas, e a divisão entre elas é o que impede a arma de existir em
## dois lugares ao mesmo tempo:
##
##   `arsenal` — id -> quantas ainda estão no BAÚ, sem dono.
##   `armas`   — nome do personagem -> id da arma na MÃO dele.
##
## Equipar tira uma do baú; desequipar devolve. Uma arma nunca é contada nas
## duas, e por isso não há como equipar a mesma espada em dois personagens —
## que é o bug clássico de inventário de RPG e o mais chato de descobrir
## depois, porque só aparece quando o jogador desequipa e ganha uma cópia.
##
## Quem não aparece em `armas` está com a arma de IDENTIDADE, que não é item:
## é dela, não ocupa lugar no baú e não pode ser perdida.
## Onde o grupo esta no mundo, o que venceu e quanta provisao tem.
##
## Mora AQUI, e nao num save proprio, de proposito: dois arquivos de save e
## como dois sistemas de progressao nascem, mesmo quando os dados nao se
## sobrepoem — um dia um salva e o outro nao, e o jogador perde metade. Ver
## `ProgressoMundo`, que guarda a regra; este campo so o carrega junto.
var mundo: ProgressoMundo = ProgressoMundo.inicial()

## Onde a historia esta. Mora aqui pelo mesmo motivo que o mundo mora: dois
## arquivos de save e como dois sistemas de progressao nascem, e um dia um
## grava e o outro nao.
var campanha := Campanha.new()

var arsenal: Dictionary = {}
var armas: Dictionary = {}
## nome -> {"armadura": id, "acessorio": id}. Os outros dois lugares do corpo
## (cliente, 22/09/2026). A regra do baú é a mesma da arma: vestir tira uma do
## `arsenal`, despir devolve, e nada é contado nos dois lados. Quem não aparece
## aqui está com o lugar vazio — armadura e acessório não têm "o de
## identidade", ao contrário da arma.
var vestes: Dictionary = {}
## As esferas da rede, do GRUPO (ver `Esferas`): id da esfera -> quantas. Cada
## `CharacterProgress` recebe esta MESMA bolsa em `progresso_de`, e é dela que
## a ativação de um nó tira.
var esferas: Dictionary = {}


## Sugestão inicial: os DEZESSEIS montados, cinco deles em campo.
##
## Todos nascem com build e trilha atribuídas porque personagem sem build
## não entra em campo, e um banco de onze pessoas inválidas seria um banco
## decorativo. A escolha inicial segue a arma de cada um (`Identidades`),
## mas é só um ponto de partida: trocar tudo isso é exatamente o que o
## sistema existe para permitir.
##
## Os cinco primeiros mantêm a combinação que o jogo já sugeria, para quem
## vinha de um save reconhecer o grupo.
## Quem nasce no elenco. Constante, e não variável da sugestão, porque a migração
## de save também confere quem entrou no elenco depois do save.
const ELENCO_INICIAL: Array[String] = ["Lu", "Thauan", "Alan", "Lucca", "Bill",
	"Kobbin", "Ronin", "Reger", "Tico", "Juka", "Bradesko", "MV", "Léo",
	"Gabideus", "Niwa", "Mirim"]

## Quem ocupou a vaga do Vicent (13/09/2026, ADR-018), e a versão de save a
## partir da qual o elenco salvo já o conhece.
const RECEBE_A_VAGA := "Mirim"
const VERSAO_COM_MIRIM := 7


static func sugestao() -> PartyLoadout:
	var l := PartyLoadout.new()
	l.nivel = 8
	l.exp_total = TacticalUnit.exp_para_nivel(l.nivel)
	l.arsenal = Armory.inicial()
	l.esferas = Esferas.inicial()
	for nome in Identidades.nomes():
		if ELENCO_INICIAL.has(nome):
			l.elenco.append(String(nome))
	## O grupo inicial de campo é ESCRITO, e não fatiado do elenco: `nomes()`
	## vem em ordem alfabética, e fatiar dali daria os cinco primeiros do
	## alfabeto em vez de cinco funções que se completam.
	##
	## **O LUCCA VEM PRIMEIRO desde 10/11/2026, por decisão da cliente:** *"quero
	## que inicie com o primeiro herói, o Lucca"*. Ele era o ÚLTIMO dos cinco, e
	## o primeiro da lista não é só o primeiro da fila — é **quem anda na vila e
	## no mapa-múndi**, porque `_lider_do_grupo()` monta o boneco a partir de
	## `ordem[0]`. Trocar a ordem troca o protagonista na tela.
	##
	## Os outros quatro mantêm a ordem anterior entre si: a decisão foi sobre
	## quem começa, não sobre o resto da formação.
	for nome in ["Lucca", "Lu", "Thauan", "Alan", "Gabideus"]:
		if l.elenco.has(nome) and l.ordem.size() < EM_CAMPO:
			l.ordem.append(nome)
	for nome in l.elenco:
		l.redes[nome] = CharacterProgress.inicial(nome, l.nivel)
	return l


## --- Elenco, campo e banco ---------------------------------------------------

## Quem o jogador possui mas não está no tabuleiro agora. Derivado, nunca
## guardado: duas listas que precisam concordar acabam discordando.
func banco() -> Array[String]:
	var saida: Array[String] = []
	for nome in elenco:
		if not ordem.has(nome):
			saida.append(String(nome))
	return saida


func em_campo(nome: String) -> bool:
	return ordem.has(nome)


## Troca quem está em campo por quem está no banco, preservando a POSIÇÃO.
##
## A posição importa: ela decide de que ponto do mapa a pessoa entra. Quem
## chega ocupa o lugar de quem sai, e não o fim da fila.
##
## O slot de build NÃO é tocado aqui, e isso é a regra do cliente: quem entra
## entra com o slot que já estava ativo para ele. Substituir não pode virar
## um jeito de reconfigurar a rede no meio da luta — a rede se monta fora da
## batalha, e continua assim.
func substituir(sai: String, entra: String) -> bool:
	if sai == entra:
		return false
	var i := ordem.find(sai)
	if i < 0:
		return false
	if not elenco.has(entra) or ordem.has(entra):
		return false
	ordem[i] = entra
	return true


## --- Arsenal -----------------------------------------------------------------

## Quantas desta arma estão no baú, disponíveis para equipar.
func estoque(id: String) -> int:
	return int(arsenal.get(id, 0))


## A arma NA MÃO deste personagem, ou vazio se ele está com a de identidade.
func arma_de(nome: String) -> String:
	var id := String(armas.get(nome, ""))
	## Um save antigo pode citar arma que já saiu do catálogo. Devolver o id
	## morto faria o sprite não achar desenho e o personagem sair de mãos
	## vazias sem explicação; cair na identidade é o pior caso aceitável.
	return id if Armory.tem(id) else ""


## O nome que a tela mostra: a arma equipada, ou a de identidade com a marca
## de que é dela. O jogador precisa ver a diferença entre "escolhi isto" e
## "é o que ele trouxe de casa".
func arma_visivel(nome: String) -> String:
	var id := arma_de(nome)
	if id != "":
		return Armory.nome(id)
	## O nome do DESENHO de identidade, e não "Arma de Fulano": o jogador
	## precisa saber que é uma lança para decidir se vale trocar.
	return "%s de %s" % [Armory.nome_do_desenho(Identidades.arma(nome, "")), nome]


## Põe `id` no lugar dele em `nome`. O que estava lá volta para o baú.
##
## Recusa em silêncio quando não há a peça em estoque — e é o certo: a tela
## só oferece o que existe, então um `false` aqui significa que duas telas
## discordaram, e não que o jogador fez algo errado.
##
## O LUGAR sai da peça (`Armory.slot`), e não de quem chama: uma armadura
## nunca cai na mão, e a tela não precisa saber a diferença para equipar.
func equipar(nome: String, id: String) -> bool:
	if not elenco.has(nome) or not Armory.existe(id):
		return false
	if Armory.slot(id) != Armory.ARMA:
		return _vestir(nome, id)
	if estoque(id) <= 0:
		return false
	var antiga := arma_de(nome)
	if antiga == id:
		return false
	arsenal[id] = estoque(id) - 1
	if int(arsenal[id]) <= 0:
		arsenal.erase(id)
	if antiga != "":
		arsenal[antiga] = estoque(antiga) + 1
	armas[nome] = id
	return true


## Tira a peça do lugar e devolve ao baú. Na ARMA o personagem volta para a
## de identidade — nunca fica desarmado, porque unidade sem arma no tabuleiro
## lê como sprite quebrado, e não como escolha. Armadura e acessório ficam
## vazios.
func desequipar(nome: String, lugar := Armory.ARMA) -> bool:
	if lugar != Armory.ARMA:
		return _despir(nome, lugar)
	var antiga := arma_de(nome)
	if antiga == "":
		return false
	arsenal[antiga] = estoque(antiga) + 1
	armas.erase(nome)
	return true


## --- Armadura e acessório ----------------------------------------------------

## A peça que `nome` usa em `lugar`, ou vazio. Vale para os três lugares.
func equipado(nome: String, lugar: String) -> String:
	if lugar == Armory.ARMA:
		return arma_de(nome)
	var dele: Variant = vestes.get(nome, {})
	if not (dele is Dictionary):
		return ""
	var id := String((dele as Dictionary).get(lugar, ""))
	## Save antigo citando peça que saiu do catálogo, ou que mudou de lugar:
	## vazio, e não uma peça fantasma somando número na ficha.
	return id if Armory.slot(id) == lugar else ""


## Armadura e acessório vestidos, na ordem dos lugares. É o que a fábrica de
## unidades soma por cima da arma.
func vestes_de(nome: String) -> Array[String]:
	var saida: Array[String] = []
	for lugar: String in Armory.SLOTS:
		if lugar == Armory.ARMA:
			continue
		var id := equipado(nome, lugar)
		if id != "":
			saida.append(id)
	return saida


func _vestir(nome: String, id: String) -> bool:
	if estoque(id) <= 0:
		return false
	var lugar := Armory.slot(id)
	var antiga := equipado(nome, lugar)
	if antiga == id:
		return false
	arsenal[id] = estoque(id) - 1
	if int(arsenal[id]) <= 0:
		arsenal.erase(id)
	if antiga != "":
		arsenal[antiga] = estoque(antiga) + 1
	if not (vestes.get(nome, null) is Dictionary):
		vestes[nome] = {}
	vestes[nome][lugar] = id
	return true


func _despir(nome: String, lugar: String) -> bool:
	var antiga := equipado(nome, lugar)
	if antiga == "":
		return false
	arsenal[antiga] = estoque(antiga) + 1
	(vestes[nome] as Dictionary).erase(lugar)
	if (vestes[nome] as Dictionary).is_empty():
		vestes.erase(nome)
	return true


## A unidade como ela entra em campo AGORA: rede, arma, armadura e acessório.
## Um lugar só para montar, para as telas não discordarem da batalha.
## O DESGASTE entra por aqui porque aqui é o funil: a party da batalha
## (`UnitFactory.party_do_loadout`), a preparação, o acampamento, a troca em
## campo e a roda de progressão montam o herói todas por esta função. Pôr a
## regra em cada uma delas seria cinco lugares para alguém esquecer o sexto.
##
## A tela de equipamento também passa por aqui, e isso está certo: ela compara
## MÁXIMOS ("Vida 241 → 249"), e não o que sobrou. O herói ferido continua
## mostrando o que a peça somaria.
func unidade(nome: String, arma_no_lugar := "-", vestes_no_lugar: Variant = null) -> TacticalUnit:
	var arma := arma_de(nome) if arma_no_lugar == "-" else arma_no_lugar
	var roupa: Array = vestes_de(nome) if vestes_no_lugar == null else vestes_no_lugar
	return UnitFactory.do_personagem(nome, nivel, progresso_de(nome), arma, roupa,
		mundo.desgaste_de(nome) if mundo != null else {})


## O que a tela de equipamento lista para `nome` num LUGAR. A arma tem a lista
## própria (com a de identidade); armadura e acessório oferecem o baú daquele
## lugar, a peça vestida e a opção de deixar vazio.
func oferecidos(nome: String, lugar: String) -> Array[Dictionary]:
	if lugar == Armory.ARMA:
		return armas_oferecidas(nome)
	var saida: Array[Dictionary] = []
	var vestida := equipado(nome, lugar)
	saida.append({
		"id": "", "nome": "Nada", "grau": 0, "slot": lugar,
		"resumo": "lugar vazio", "quantos": 1, "equipada": vestida == "",
		"descricao": "Tira a peça e devolve ao baú.",
	})
	for id in Armory.ids_do_slot(lugar):
		var quantos := estoque(id)
		var equipada := id == vestida
		if quantos <= 0 and not equipada:
			continue
		saida.append({
			"id": id, "nome": Armory.nome(id), "grau": Armory.grau(id), "slot": lugar,
			"resumo": Armory.resumo(id), "quantos": quantos,
			"equipada": equipada, "descricao": Armory.descricao(id),
		})
	return saida


## --- Inventário ----------------------------------------------------------------
##
## As TRÊS categorias que o jogador vê (cliente, 22/09/2026):
##
##   consumível  — a bolsa de batalha comprada (`mundo.bolsa`) e as esferas da
##                 rede (`esferas`). Gasta-se.
##   item-chave  — o que abre caminho e não se gasta nem se vende: os meios de
##                 travessia que o grupo GANHOU (`MundoMapa.meios_de`, menos o
##                 "a pé", que todo mundo tem desde o começo).
##   equipamento — o baú (`arsenal`) mais o que está no corpo de alguém.
##
## Cada entrada é {id, nome, quantos}. A tela desenha; ninguém recalcula.
const CONSUMIVEL := "consumivel"
const ITEM_CHAVE := "item_chave"
const EQUIPAMENTO := "equipamento"
const CATEGORIAS := [CONSUMIVEL, ITEM_CHAVE, EQUIPAMENTO]
const NOMES_DE_CATEGORIA := {CONSUMIVEL: "Consumíveis", ITEM_CHAVE: "Itens-chave",
	EQUIPAMENTO: "Equipamentos"}


func inventario() -> Dictionary:
	var saida := {CONSUMIVEL: [], ITEM_CHAVE: [], EQUIPAMENTO: []}
	for id: String in Inventory.CATALOGO:
		var q := int(mundo.bolsa.get(id, 0))
		if q > 0:
			saida[CONSUMIVEL].append({"id": id, "nome": Inventory.info(id).get("nome", id), "quantos": q})
	for tipo: String in Esferas.TIPOS:
		var qe := Esferas.quantas(esferas, tipo)
		if qe > 0:
			saida[CONSUMIVEL].append({"id": tipo, "nome": Esferas.nome(tipo), "quantos": qe})
	for meio: String in mundo.meios():
		if String((MundoMapa.MEIOS.get(meio, {}) as Dictionary).get("ganha_em", "")) == "":
			continue
		saida[ITEM_CHAVE].append({"id": meio,
			"nome": String((MundoMapa.MEIOS.get(meio, {}) as Dictionary).get("nome", meio)),
			"quantos": 1})
	for id2: String in Armory.todos():
		var no_corpo := 0
		for quem: String in elenco:
			if equipado(quem, Armory.slot(id2)) == id2:
				no_corpo += 1
		var total := estoque(id2) + no_corpo
		if total > 0:
			saida[EQUIPAMENTO].append({"id": id2, "nome": Armory.nome(id2),
				"quantos": total, "slot": Armory.slot(id2)})
	return saida


## O que a tela de equipamento lista para `nome`: tudo que está no baú, mais
## a que ele já tem na mão (senão a arma equipada some da própria lista) e
## mais a opção de voltar para a de identidade.
##
## Cada entrada traz `equipada`, `quantos` e `resumo` prontos: a tela desenha,
## não calcula.
func armas_oferecidas(nome: String) -> Array[Dictionary]:
	var saida: Array[Dictionary] = []
	var na_mao := arma_de(nome)
	saida.append({
		"id": "", "nome": arma_visivel(nome), "grau": 0,
		"resumo": "a que ela sempre carregou", "quantos": 1,
		"equipada": na_mao == "",
		"descricao": "Não é item: é dela. Não ocupa lugar no baú.",
	})
	for id in Armory.ids():
		var quantos := estoque(id)
		var equipada := id == na_mao
		if quantos <= 0 and not equipada:
			continue
		saida.append({
			"id": id, "nome": Armory.nome(id), "grau": Armory.grau(id),
			"resumo": Armory.resumo(id), "quantos": quantos,
			"equipada": equipada, "descricao": Armory.descricao(id),
		})
	return saida


## --- Rede --------------------------------------------------------------------

## A rede de um personagem, criada na hora se ainda não existir. Devolver sempre
## uma rede (e nunca `null`) é o que permite à tela e à fábrica de unidades
## tratarem "nunca editou nada" como caso normal.
func progresso_de(nome: String) -> CharacterProgress:
	if not redes.has(nome):
		redes[nome] = CharacterProgress.inicial(nome, nivel)
	var p: CharacterProgress = redes[nome]
	## O nível do grupo pode ter mudado desde o save; a curva base sai dele,
	## então precisa acompanhar.
	p.nivel = nivel
	## A bolsa de esferas é do GRUPO, e vai por REFERÊNCIA: acender um nó na
	## roda do Reger tem de tirar a esfera da mesma bolsa que a do Lucca, senão
	## cada herói teria uma bolsa própria e a escolha "em quem eu invisto"
	## desapareceria.
	p.esferas = esferas
	return p


func remover(nome: String) -> void:
	## Arma, armadura e acessório voltam ao baú ANTES de a pessoa sair do
	## elenco: perder o personagem não pode consumir o item.
	desequipar(nome)
	for lugar: String in [Armory.ARMADURA, Armory.ACESSORIO]:
		_despir(nome, lugar)
	ordem.erase(nome)
	elenco.erase(nome)
	redes.erase(nome)


## Troca duas posições da ordem de entrada. Importa porque a ordem decide de
## qual ponto do mapa cada um entra.
func trocar_posicao(a: int, b: int) -> bool:
	if a < 0 or b < 0 or a >= ordem.size() or b >= ordem.size():
		return false
	var t := ordem[a]
	ordem[a] = ordem[b]
	ordem[b] = t
	return true


## --- Persistência ---

## O que foi comprado no balcao de uma vila entra no bau e na bolsa de esferas.
##
## A loja mexe no `mundo` (e so nele: a vila nao conhece o bau), entao a
## passagem acontece aqui, nos dois pontos em que o save e o jogo se encontram
## — salvar e carregar. Sem isto a esfera comprada existiria no save e em lugar
## nenhum da tela.
func recolher_compras() -> void:
	if mundo == null:
		return
	for tipo: String in mundo.esferas_compradas.keys():
		Esferas.guardar(esferas, tipo, int(mundo.esferas_compradas[tipo]))
	mundo.esferas_compradas.clear()
	for id: String in mundo.compras_de_equipamento.keys():
		if Armory.existe(id):
			arsenal[id] = estoque(id) + int(mundo.compras_de_equipamento[id])
	mundo.compras_de_equipamento.clear()


func salvar() -> Error:
	recolher_compras()
	var f := FileAccess.open(caminho_ativo, FileAccess.WRITE)
	if f == null:
		return FileAccess.get_open_error()
	var gravadas := {}
	for nome in redes.keys():
		gravadas[String(nome)] = (redes[nome] as CharacterProgress).para_dicionario()
	f.store_string(JSON.stringify({
		"versao": VERSAO_COM_CAMPANHA, "ordem": ordem, "elenco": elenco, "nivel": nivel,
		"exp_total": exp_total,
		"redes": gravadas,
		"arsenal": arsenal, "armas": armas, "vestes": vestes,
		"esferas": esferas,
		"mundo": mundo.para_dicionario(),
		"campanha": campanha.para_dicionario(),
	}, "  "))
	f.close()
	return OK


## Carrega o loadout salvo. Se não houver arquivo — ou se ele estiver corrompido
## — devolve a sugestão inicial em vez de falhar: nunca deve ser possível ficar
## sem party jogável por causa de um JSON quebrado.
static func carregar() -> PartyLoadout:
	if not FileAccess.file_exists(caminho_ativo):
		return sugestao()
	var f := FileAccess.open(caminho_ativo, FileAccess.READ)
	if f == null:
		return sugestao()
	var bruto := f.get_as_text()
	f.close()

	var dados: Variant = JSON.parse_string(bruto)
	if typeof(dados) != TYPE_DICTIONARY:
		push_warning("loadout.json ilegível; usando a sugestão inicial.")
		return sugestao()

	## O Vicent saiu e o Mirim entrou na vaga dele (ADR-017 e ADR-018). Quem
	## estava EM CAMPO com o Vicent recebe o Mirim na mesma posição, para o grupo
	## continuar com cinco. A arma equipada no Vicent volta ao baú (logo abaixo)
	## e a rede dele NÃO passa para o Mirim: os nós eram de outra roda, e o BP sai
	## do nível do grupo, então nada que o jogador ganhou se perde.
	var versao_salva := int(dados.get("versao", 0))
	if dados.get("ordem") is Array:
		var i_vicent: int = (dados["ordem"] as Array).find("Vicent")
		if i_vicent >= 0:
			if (dados["ordem"] as Array).has(RECEBE_A_VAGA):
				(dados["ordem"] as Array).remove_at(i_vicent)
			else:
				dados["ordem"][i_vicent] = RECEBE_A_VAGA
	if dados.get("elenco") is Array:
		dados["elenco"].erase("Vicent")
	var armas_salvas: Variant = dados.get("armas", {})
	if armas_salvas is Dictionary and armas_salvas.has("Vicent"):
		var retirada := String(armas_salvas["Vicent"])
		if dados.get("arsenal") is Dictionary and Armory.tem(retirada):
			dados["arsenal"][retirada] = int(dados["arsenal"].get(retirada, 0)) + 1
	for campo in ["redes", "slots", "ativos", "armas", "builds", "progressao"]:
		if dados.get(campo) is Dictionary:
			dados[campo].erase("Vicent")
	var l := PartyLoadout.new()
	l.nivel = int(dados.get("nivel", 8))
	## Save anterior à versão 5 não tem bolsa de EXP: naquele tempo o nível
	## era um número fixo. A bolsa é semeada com o mínimo que justifica o
	## nível salvo, para o jogador não perder nem ganhar nada na travessia.
	l.exp_total = int(dados.get("exp_total",
		TacticalUnit.exp_para_nivel(l.nivel)))
	l.nivel = _nivel_do_exp(l.exp_total)
	for nome in dados.get("ordem", []):
		l.ordem.append(String(nome))
	if l.ordem.is_empty():
		return sugestao()
	## Save da versão 2 não tem elenco: naquele tempo `ordem` era tudo que
	## existia. Herdar dela mantém o grupo salvo intacto; os outros onze
	## voltam pela tela de acampamento, sem apagar nada de ninguém.
	for nome in dados.get("elenco", []):
		if not l.elenco.has(String(nome)):
			l.elenco.append(String(nome))
	for nome in l.ordem:
		if not l.elenco.has(nome):
			l.elenco.append(nome)
	## Save de antes do Mirim: ele chega no BANCO. Só para save anterior à
	## versão 7 — num save novo, um elenco sem ele é escolha gravada, e não
	## esquecimento.
	if versao_salva < VERSAO_COM_MIRIM and not l.elenco.has(RECEBE_A_VAGA):
		l.elenco.append(RECEBE_A_VAGA)

	## Save anterior à versão 4 não tem arsenal: o jogador daquele save nunca
	## teve arma nenhuma para perder, então recebe o baú inicial inteiro e
	## todo mundo continua com a arma de identidade.
	l._ler_arsenal(dados)

	## O mapa-mundi. Save de antes dele — ou com a chave estragada — comeca a
	## campanha do zero em vez de derrubar o carregamento: `de_dicionario` trata
	## chave faltando, tipo errado e regiao que nao existe mais, um caso por vez.
	l.mundo = ProgressoMundo.de_dicionario(dados.get("mundo", null))

	## A campanha. Save de antes dela cai em NAO COMECADA, que e o requisito
	## escrito no pacote: quem salvou antes de 05/11 jogou um jogo em que a
	## Umbraluna nao existia, e abrir o save dele nao pode fingir que ele
	## assistiu a abertura nem que recusou um final.
	l.campanha = Campanha.de_dicionario(dados.get("campanha", null))

	## As esferas da rede. Save de antes delas (versao 8 e menores) recebe as
	## iniciais: sem esfera nenhuma, a rede daquele save nao andaria mais.
	var bolsa_esferas: Variant = dados.get("esferas", null)
	if typeof(bolsa_esferas) == TYPE_DICTIONARY:
		for tipo: Variant in (bolsa_esferas as Dictionary):
			if Esferas.eh_esfera(String(tipo)):
				l.esferas[String(tipo)] = clampi(
					int((bolsa_esferas as Dictionary)[tipo]), 0, Esferas.TETO)
	else:
		l.esferas = Esferas.inicial()
	l.recolher_compras()

	## Três formatos de rede, do mais novo ao mais velho. Quem não aparece em
	## nenhum (o Mirim num save de antes dele, por exemplo) nasce com a rede
	## intocada em `progresso_de`, na primeira vez que alguém perguntar.
	if dados.get("redes") is Dictionary:
		l._ler_redes(dados["redes"])
	elif dados.get("slots") is Dictionary:
		l._migrar_de_slots(dados)
	else:
		l._migrar_de_v1(dados)
	return l


func _ler_arsenal(dados: Dictionary) -> void:
	var bau: Variant = dados.get("arsenal", null)
	if typeof(bau) != TYPE_DICTIONARY:
		arsenal = Armory.inicial()
		return
	for id in (bau as Dictionary).keys():
		## Peça que saiu do catálogo some do baú em vez de virar linha morta
		## na tela de equipamento.
		if Armory.existe(String(id)):
			arsenal[String(id)] = int((bau as Dictionary)[id])
	var mao: Variant = dados.get("armas", {})
	if typeof(mao) != TYPE_DICTIONARY:
		return
	for nome in (mao as Dictionary).keys():
		var id2 := String((mao as Dictionary)[nome])
		if Armory.tem(id2):
			armas[String(nome)] = id2
	## Save de antes das armaduras não tem `vestes`: todo mundo de lugar vazio.
	var roupa: Variant = dados.get("vestes", {})
	if typeof(roupa) != TYPE_DICTIONARY:
		return
	for nome2 in (roupa as Dictionary).keys():
		var dele: Variant = (roupa as Dictionary)[nome2]
		if typeof(dele) != TYPE_DICTIONARY:
			continue
		for lugar: Variant in (dele as Dictionary).keys():
			var id3 := String((dele as Dictionary)[lugar])
			if Armory.slot(id3) == String(lugar) and String(lugar) != Armory.ARMA:
				if not (vestes.get(String(nome2), null) is Dictionary):
					vestes[String(nome2)] = {}
				vestes[String(nome2)][String(lugar)] = id3


## Versão 8 em diante: uma rede por nome.
func _ler_redes(salvas: Dictionary) -> void:
	for nome in salvas.keys():
		var d: Variant = salvas[nome]
		if typeof(d) == TYPE_DICTIONARY:
			redes[String(nome)] = CharacterProgress.de_dicionario(String(nome), d, nivel)


## Save das versões 3 a 7, com dois slots por pessoa. Fica a rede do slot que
## estava ATIVO — é a que o jogador levava para a batalha. A do outro slot sai;
## os BP dela não se perdem, porque BP sai do nível do grupo e não do nó.
func _migrar_de_slots(dados: Dictionary) -> void:
	var salvas: Dictionary = dados["slots"]
	var quais: Variant = dados.get("ativos", {})
	for nome in salvas.keys():
		var lista: Variant = salvas[nome]
		if typeof(lista) != TYPE_ARRAY or (lista as Array).is_empty():
			continue
		var k := 0
		if quais is Dictionary:
			k = clampi(int((quais as Dictionary).get(nome, 0)), 0, (lista as Array).size() - 1)
		var d: Variant = (lista as Array)[k]
		if typeof(d) == TYPE_DICTIONARY:
			redes[String(nome)] = CharacterProgress.de_dicionario(String(nome), d, nivel)


## Save anterior aos slots: havia uma progressão só, num dicionário à parte.
func _migrar_de_v1(dados: Dictionary) -> void:
	var antigas: Variant = dados.get("progressao", {})
	if not (antigas is Dictionary):
		return
	for nome in ordem:
		var d: Variant = (antigas as Dictionary).get(nome, null)
		if typeof(d) == TYPE_DICTIONARY:
			redes[nome] = CharacterProgress.de_dicionario(nome, d, nivel)
