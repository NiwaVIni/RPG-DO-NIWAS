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
## ser editável na mão. Nada aqui é derivado: se o arquivo diz que Brenna está no
## slot 2 com Vigília, Brenna entra curando, e o jogo não discute.

const CAMINHO := "user://loadout.json"

## Quantos slots cada personagem tem. Dois é o que o jogo pede hoje; o código
## abaixo não assume o número em lugar nenhum, então subir para três é só mudar
## aqui e alargar a fita da tela de preparação.
const SLOTS := 2

## Para onde o loadout é lido e gravado. É `static var` e não constante para os
## testes poderem apontar para um arquivo descartável: uma suíte que grava no
## save de verdade apaga a party do jogador toda vez que roda.
static var caminho_ativo := CAMINHO

## Ordem de entrada em campo. Casa com os pontos de entrada do mapa.
var ordem: Array[String] = []
var nivel: int = 8

## nome do personagem -> Array[CharacterProgress] de tamanho SLOTS.
## Preenchido sob demanda: personagem que nunca foi editado não ocupa espaço.
var slots: Dictionary = {}
## nome do personagem -> índice do slot que entra em campo.
var ativos: Dictionary = {}


## Sugestão inicial: cinco personagens cobrindo cinco funções diferentes.
## É um ponto de partida para ter o que jogar, não uma recomendação — trocar
## tudo isso é exatamente o que o sistema existe para permitir.
static func sugestao() -> PartyLoadout:
	var l := PartyLoadout.new()
	l.nivel = 8
	l.ordem = ["Brenna", "Rook", "Sable", "Ondina", "Tobias"]
	var padrao := {
		"Brenna": ["vanguarda", "guerreiro_arcano"],
		"Rook": ["baluarte", "guardiao"],
		"Sable": ["lamina", "errante"],
		"Ondina": ["cinza", "guerreiro_arcano"],
		"Tobias": ["vigilia", "guardiao"],
	}
	for nome in l.ordem:
		var d: Array = padrao[nome]
		## O slot 1 já vem montado para haver o que jogar. O slot 2 nasce com a
		## MESMA build e a mesma trilha de propósito: um segundo slot que já
		## viesse diferente seria uma escolha que o jogo fez pelo jogador.
		for i in range(SLOTS):
			l.slots_de(nome)[i] = CharacterProgress.inicial(
				nome, String(d[1]), l.nivel, String(d[0]))
		l.ativos[nome] = 0
	return l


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
	if not ordem.has(nome):
		ordem.append(nome)
	return true


func remover(nome: String) -> void:
	ordem.erase(nome)
	slots.erase(nome)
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
		"versao": 2, "ordem": ordem, "nivel": nivel,
		"slots": redes, "ativos": ativos,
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
	for nome in dados.get("ordem", []):
		l.ordem.append(String(nome))
	if l.ordem.is_empty():
		return sugestao()

	if dados.has("slots"):
		l._ler_slots(dados)
	else:
		l._migrar_de_v1(dados)
	return l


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
