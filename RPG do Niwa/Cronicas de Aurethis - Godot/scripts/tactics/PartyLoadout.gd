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

## Quantos slots cada personagem tem. Dois é o que o jogo pede hoje; o código
## abaixo não assume o número em lugar nenhum, então subir para três é só mudar
## aqui e alargar a fita da tela de preparação.
const SLOTS := 2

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

## nome do personagem -> Array[CharacterProgress] de tamanho SLOTS.
## Preenchido sob demanda: personagem que nunca foi editado não ocupa espaço.
var slots: Dictionary = {}
## nome do personagem -> índice do slot que entra em campo.
var ativos: Dictionary = {}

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

var arsenal: Dictionary = {}
var armas: Dictionary = {}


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
static func sugestao() -> PartyLoadout:
	var l := PartyLoadout.new()
	l.nivel = 8
	l.exp_total = TacticalUnit.exp_para_nivel(l.nivel)
	l.arsenal = Armory.inicial()
	var padrao := {
		"Lu": ["vanguarda", "guerreiro_arcano"],
		"Thauan": ["baluarte", "guardiao"],
		"Alan": ["lamina", "errante"],
		"Vicent": ["cinza", "guerreiro_arcano"],
		"Lucca": ["vigilia", "guardiao"],
		"Bill": ["lamina", "errante"],
		"Kobbin": ["baluarte", "guardiao"],
		"Ronin": ["vanguarda", "guardiao"],
		"Reger": ["lamina", "errante"],
		"Tico": ["vigilia", "guerreiro_arcano"],
		"Juka": ["baluarte", "guardiao"],
		"Bradesko": ["vanguarda", "errante"],
		"MV": ["cantico", "guerreiro_arcano"],
		"Léo": ["lamina", "guerreiro_arcano"],
		"Gabideus": ["punho", "errante"],
		"Niwa": ["raiz", "guardiao"],
	}
	## A lista sai de `Identidades`, e não de um vetor escrito à mão aqui:
	## personagem novo passa a existir sozinho, sem ninguém lembrar de vir
	## atualizar este arquivo.
	for nome in Identidades.nomes():
		if padrao.has(nome):
			l.elenco.append(String(nome))
	## O grupo inicial de campo é ESCRITO, e não fatiado do elenco: `nomes()`
	## vem em ordem alfabética, e fatiar dali daria os cinco primeiros do
	## alfabeto em vez de cinco funções que se completam.
	for nome in ["Lu", "Thauan", "Alan", "Vicent", "Lucca"]:
		if l.elenco.has(nome) and l.ordem.size() < EM_CAMPO:
			l.ordem.append(nome)
	for nome in l.elenco:
		var d: Array = padrao[nome]
		## O slot 1 já vem montado para haver o que jogar. O slot 2 nasce com a
		## MESMA build e a mesma trilha de propósito: um segundo slot que já
		## viesse diferente seria uma escolha que o jogo fez pelo jogador.
		for i in range(SLOTS):
			l.slots_de(nome)[i] = CharacterProgress.inicial(
				nome, String(d[1]), l.nivel, String(d[0]))
		l.ativos[nome] = 0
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


## Põe `id` na mão de `nome`. A que estava lá volta para o baú.
##
## Recusa em silêncio quando não há a arma em estoque — e é o certo: a tela
## só oferece o que existe, então um `false` aqui significa que duas telas
## discordaram, e não que o jogador fez algo errado.
func equipar(nome: String, id: String) -> bool:
	if not elenco.has(nome) or not Armory.tem(id):
		return false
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


## Tira a arma da mão e devolve ao baú. O personagem volta para a arma de
## identidade — nunca fica desarmado, porque unidade sem arma no tabuleiro
## lê como sprite quebrado, e não como escolha.
func desequipar(nome: String) -> bool:
	var antiga := arma_de(nome)
	if antiga == "":
		return false
	arsenal[antiga] = estoque(antiga) + 1
	armas.erase(nome)
	return true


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


## --- Slots -------------------------------------------------------------------

## Os slots de um personagem, criados na hora se ainda não existirem. Devolver
## sempre uma lista completa (e nunca `null`) é o que permite à tela e à fábrica
## de unidades tratarem "nunca editou nada" como caso normal.
func slots_de(nome: String) -> Array:
	if not slots.has(nome):
		var lista := []
		for _i in range(SLOTS):
			lista.append(CharacterProgress.inicial(
				nome, NodeCatalog.TRILHA_PADRAO, nivel))
		slots[nome] = lista
	var lista2: Array = slots[nome]
	## O nível do grupo pode ter mudado desde o save; os BP totais saem dele,
	## então precisa acompanhar.
	for p: CharacterProgress in lista2:
		p.nivel = nivel
	return lista2


func slot_de(nome: String, i: int) -> CharacterProgress:
	var lista := slots_de(nome)
	return lista[clampi(i, 0, lista.size() - 1)]


func slot_ativo(nome: String) -> int:
	return clampi(int(ativos.get(nome, 0)), 0, SLOTS - 1)


func definir_slot_ativo(nome: String, i: int) -> bool:
	if i < 0 or i >= SLOTS:
		return false
	ativos[nome] = i
	return true


## --- Compatibilidade ---------------------------------------------------------
##
## O resto do jogo (fábrica de unidades, batalha, tela da rede) pergunta "qual é
## a build/progressão deste personagem" e não precisa saber que existem slots.
## Estas duas respondem sempre pelo slot ativo.

func progresso_de(nome: String) -> CharacterProgress:
	return slot_de(nome, slot_ativo(nome))


func build_de(nome: String) -> String:
	return progresso_de(nome).build


func atribuir(nome: String, build_id: String) -> bool:
	if not BuildLibrary.BUILDS.has(build_id):
		return false
	if not progresso_de(nome).definir_build(build_id):
		return false
	if not elenco.has(nome):
		elenco.append(nome)
	## Só entra em campo se ainda houver vaga. Antes, atribuir uma build
	## empurrava a pessoa para o tabuleiro sem perguntar — o que fazia a
	## tela da rede mudar quem entra na batalha, coisa que ela não deve
	## decidir.
	if not ordem.has(nome) and ordem.size() < EM_CAMPO:
		ordem.append(nome)
	return true


func remover(nome: String) -> void:
	ordem.erase(nome)
	elenco.erase(nome)
	slots.erase(nome)
	## A arma volta ao baú: perder o personagem não pode consumir o item.
	desequipar(nome)
	ativos.erase(nome)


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

func salvar() -> Error:
	var f := FileAccess.open(caminho_ativo, FileAccess.WRITE)
	if f == null:
		return FileAccess.get_open_error()
	var redes := {}
	for nome in slots.keys():
		var lista := []
		for p: CharacterProgress in slots[nome]:
			lista.append(p.para_dicionario())
		redes[String(nome)] = lista
	f.store_string(JSON.stringify({
		"versao": 6, "ordem": ordem, "elenco": elenco, "nivel": nivel,
		"exp_total": exp_total,
		"slots": redes, "ativos": ativos,
		"arsenal": arsenal, "armas": armas,
		"mundo": mundo.para_dicionario(),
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

	## Save anterior à versão 4 não tem arsenal: o jogador daquele save nunca
	## teve arma nenhuma para perder, então recebe o baú inicial inteiro e
	## todo mundo continua com a arma de identidade.
	l._ler_arsenal(dados)

	## O mapa-mundi. Save de antes dele — ou com a chave estragada — comeca a
	## campanha do zero em vez de derrubar o carregamento: `de_dicionario` trata
	## chave faltando, tipo errado e regiao que nao existe mais, um caso por vez.
	l.mundo = ProgressoMundo.de_dicionario(dados.get("mundo", null))

	if dados.has("slots"):
		l._ler_slots(dados)
	else:
		l._migrar_de_v1(dados)
	return l


func _ler_arsenal(dados: Dictionary) -> void:
	var bau: Variant = dados.get("arsenal", null)
	if typeof(bau) != TYPE_DICTIONARY:
		arsenal = Armory.inicial()
		return
	for id in (bau as Dictionary).keys():
		## Arma que saiu do catálogo some do baú em vez de virar linha morta
		## na tela de equipamento.
		if Armory.tem(String(id)):
			arsenal[String(id)] = int((bau as Dictionary)[id])
	var mao: Variant = dados.get("armas", {})
	if typeof(mao) != TYPE_DICTIONARY:
		return
	for nome in (mao as Dictionary).keys():
		var id2 := String((mao as Dictionary)[nome])
		if Armory.tem(id2):
			armas[String(nome)] = id2


func _ler_slots(dados: Dictionary) -> void:
	var redes: Dictionary = dados.get("slots", {})
	for nome in redes.keys():
		var lista: Variant = redes[nome]
		if typeof(lista) != TYPE_ARRAY:
			continue
		var destino := slots_de(String(nome))
		for i in range(mini(SLOTS, (lista as Array).size())):
			var d: Variant = lista[i]
			if typeof(d) == TYPE_DICTIONARY:
				destino[i] = CharacterProgress.de_dicionario(String(nome), d, nivel)
	var quais: Dictionary = dados.get("ativos", {})
	for nome in quais.keys():
		definir_slot_ativo(String(nome), int(quais[nome]))


## Save anterior aos slots: a build morava num dicionário à parte e havia uma
## progressão só. Vira o slot 1; o slot 2 nasce como cópia, para o jogador achar
## o que tinha exatamente onde deixou e ganhar o segundo de brinde.
func _migrar_de_v1(dados: Dictionary) -> void:
	var builds: Dictionary = dados.get("builds", {})
	var redes: Dictionary = dados.get("progressao", {})
	for nome in ordem:
		var id := String(builds.get(nome, BuildLibrary.PADRAO))
		if not BuildLibrary.BUILDS.has(id):
			id = BuildLibrary.PADRAO
		var destino := slots_de(nome)
		var d: Variant = redes.get(nome, null)
		if typeof(d) == TYPE_DICTIONARY:
			destino[0] = CharacterProgress.de_dicionario(nome, d, nivel, id)
		else:
			destino[0] = CharacterProgress.inicial(
				nome, NodeCatalog.TRILHA_PADRAO, nivel, id)
		for i in range(1, SLOTS):
			destino[i].copiar_de(destino[0])
		ativos[nome] = 0
