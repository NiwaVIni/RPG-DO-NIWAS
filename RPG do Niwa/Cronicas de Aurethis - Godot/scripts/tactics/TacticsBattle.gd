class_name TacticsBattle
extends RefCounted

## Árbitro da batalha tática: ordem de turno, o que a unidade da vez pode fazer,
## e o resultado de cada ação.
##
## Regra de arquitetura que vale para o arquivo inteiro: aqui NADA espera
## animação. Uma ação é resolvida na hora e o resultado sai por sinal. Quem
## segura o tempo, treme a tela e mostra o número é a cena. É isso que permite
## rodar uma batalha completa sem janela — os testes dependem disso.

signal fase_mudou(nova: int)
signal turno_iniciou(u: TacticalUnit)
signal turno_terminou(u: TacticalUnit)
signal rodada_iniciou(numero: int)
signal unidade_moveu(u: TacticalUnit, caminho: Array)
signal golpe_resolvido(atacante: TacticalUnit, g: TacticalCombat.Golpe)
signal unidade_caiu(u: TacticalUnit)
signal exp_ganho(u: TacticalUnit, quanto: int, subiu: int)
signal aviso(texto: String)
signal batalha_terminou(vitoria: bool)

enum Fase {
	PREPARO,
	MOVER,      ## jogador escolhendo tile de destino
	MENU,       ## jogador escolhendo ação
	ALVO,       ## jogador escolhendo alvo/área
	RESOLVENDO, ## cena animando; entrada travada
	INIMIGO,
	FIM,
}

var grid: BattleGrid = null
var mapa: Dictionary = {}
var rng := RandomNumberGenerator.new()

var fase: int = Fase.PREPARO
var rodada: int = 0

## Ordem de ação da rodada corrente. Consumida da frente para trás.
var ordem: Array[TacticalUnit] = []
var atual: TacticalUnit = null

var aliados: Array[TacticalUnit] = []
var inimigos: Array[TacticalUnit] = []

## Bolsa compartilhada do grupo. Ver Inventory para o porque de ser uma so.
var inventario: Inventory = null

## Alcance recalculado ao entrar em MOVER. Guardado porque o cursor consulta a
## cada tile e refazer Dijkstra a cada quadro seria desperdício.
var alcance: GridPathfinder.Alcance = null

## Tiles secretos já disparados, para não repetir a descoberta.
var _segredos_achados: Dictionary = {}


func _init(semente: int = 0) -> void:
	if semente != 0:
		rng.seed = semente
	else:
		rng.randomize()


## --- Montagem ---

func iniciar(mapa_id: String, lista_aliados: Array, lista_inimigos: Array) -> void:
	mapa = TerrainMaps.obter(mapa_id)
	grid = BattleGrid.new()
	grid.carregar(mapa["mapa"])

	aliados.clear()
	inimigos.clear()
	_segredos_achados.clear()
	if inventario == null:
		inventario = Inventory.inicial()

	_posicionar(lista_aliados, mapa["aliados"], aliados)
	_posicionar(lista_inimigos, mapa["inimigos"], inimigos)

	## Cada lado encara o outro na largada, para a primeira leitura da tela já
	## dizer quem é quem sem depender de cor de time.
	for u in aliados:
		u.facing = Vector2i(0, -1)
	for u in inimigos:
		u.facing = Vector2i(0, 1)

	rodada = 0
	fase = Fase.PREPARO
	_nova_rodada()


func _posicionar(lista: Array, pontos: Array, destino: Array[TacticalUnit]) -> void:
	for i in range(lista.size()):
		var u: TacticalUnit = lista[i]
		var alvo: Vector2i = pontos[i] if i < pontos.size() else Vector2i.ZERO
		## Se o ponto de entrada estiver ocupado ou for inválido (mapa editado
		## sem mexer nos spawns), procura o tile livre mais perto em vez de
		## empilhar duas unidades no mesmo lugar.
		if not grid.livre(alvo):
			alvo = _tile_livre_perto(alvo)
		grid.colocar(u, alvo)
		destino.append(u)


func _tile_livre_perto(origem: Vector2i) -> Vector2i:
	for raio in range(1, maxi(grid.width, grid.height)):
		for dy in range(-raio, raio + 1):
			var folga := raio - absi(dy)
			for dx in [-folga, folga]:
				var c := origem + Vector2i(dx, dy)
				if grid.livre(c):
					return c
	return origem


## --- Ciclo de turno ---

func _nova_rodada() -> void:
	rodada += 1
	ordem.clear()
	var vivos_agora: Array[TacticalUnit] = []
	for u in aliados + inimigos:
		if u.is_alive():
			vivos_agora.append(u)
	## Mais ágil age antes. Empate resolve pelo nome, para a ordem ser estável
	## entre execuções e os testes não ficarem à mercê de ordenação instável.
	vivos_agora.sort_custom(func(a, b):
		if a.agi == b.agi:
			return a.unit_name < b.unit_name
		return a.agi > b.agi)
	ordem = vivos_agora
	rodada_iniciou.emit(rodada)
	_proxima_unidade()


func _proxima_unidade() -> void:
	if _checar_fim():
		return
	## Pula quem morreu depois que a ordem foi montada.
	while not ordem.is_empty() and not ordem[0].is_alive():
		ordem.pop_front()
	if ordem.is_empty():
		_nova_rodada()
		return

	atual = ordem[0]
	atual.iniciar_turno()
	turno_iniciou.emit(atual)

	if atual.is_ally:
		_recalcular_alcance()
		_mudar_fase(Fase.MOVER)
	else:
		_mudar_fase(Fase.INIMIGO)


## Encerra o turno da unidade da vez e passa adiante.
func avancar_turno() -> void:
	if fase == Fase.FIM:
		return
	if atual != null:
		atual.encerrar_turno()
		turno_terminou.emit(atual)
	if not ordem.is_empty():
		ordem.pop_front()
	_proxima_unidade()


func _mudar_fase(nova: int) -> void:
	if fase == nova:
		return
	fase = nova
	fase_mudou.emit(nova)


func _recalcular_alcance() -> void:
	alcance = GridPathfinder.varrer(grid, atual)


## --- Movimento ---

func pode_mover() -> bool:
	return atual != null and not atual.moved and fase == Fase.MOVER


func tiles_de_movimento() -> Array[Vector2i]:
	if alcance == null:
		return [] as Array[Vector2i]
	return alcance.paradas


## Valida e executa. Devolve o caminho percorrido (vazio se o destino é inválido)
## para a cena saber por onde animar a caminhada.
func mover_para(destino: Vector2i) -> Array[Vector2i]:
	if not pode_mover():
		return [] as Array[Vector2i]
	if destino == atual.cell:
		## Ficar parado é escolha legítima: gasta o movimento e abre o menu.
		atual.moved = true
		_mudar_fase(Fase.MENU)
		return [atual.cell] as Array[Vector2i]
	if not alcance.paradas.has(destino):
		return [] as Array[Vector2i]

	var rota := GridPathfinder.caminho(alcance, atual.cell, destino)
	if rota.is_empty():
		return [] as Array[Vector2i]

	## Encara a direção em que estava andando ao chegar — é a leitura que o
	## jogador espera quando não há inimigo óbvio para virar.
	var anterior: Vector2i = rota[rota.size() - 2] if rota.size() >= 2 else atual.cell
	grid.colocar(atual, destino)
	atual.olhar_para(destino + (destino - anterior))
	atual.moved = true

	unidade_moveu.emit(atual, rota)
	_checar_segredo(destino)
	_mudar_fase(Fase.MENU)
	return rota


## Volta ao começo do turno. Só funciona antes de agir — depois de bater, o
## movimento está gasto de verdade.
func cancelar_movimento(origem: Vector2i, facing_antigo: Vector2i) -> bool:
	if atual == null or atual.acted or fase != Fase.MENU:
		return false
	grid.colocar(atual, origem)
	atual.facing = facing_antigo
	atual.moved = false
	_recalcular_alcance()
	_mudar_fase(Fase.MOVER)
	return true


## --- Ações ---

## A habilidade ja vem resolvida na unidade (build nos aliados, familia nos
## inimigos). Continua como funcao porque a IA e o HUD chamam por aqui, e um dia
## isso pode virar uma lista.
## Todas as habilidades da unidade. Inimigo e codigo antigo continuam tendo uma
## so; o aliado que investiu na rede pode ter varias.
func habilidades_de(u: TacticalUnit) -> Array[TacticalSkill]:
	if u == null:
		return [] as Array[TacticalSkill]
	if not u.skills.is_empty():
		return u.skills
	return ([u.skill] as Array[TacticalSkill]) if u.skill != null else ([] as Array[TacticalSkill])


func habilidade_de(u: TacticalUnit) -> TacticalSkill:
	return u.skill if u != null else null


## Tres condicoes: existir, ter MP e nao estar em recarga. A recarga e o que
## impede a habilidade forte de virar o unico botao do jogo.
func pode_usar(u: TacticalUnit, s: TacticalSkill) -> bool:
	if s == null or u == null:
		return false
	if u.mp < s.custo_mp:
		return false
	return u.pronta(s)


## Motivo de nao poder usar, em texto. O HUD mostra isso ao lado do item
## desabilitado — item cinza sem explicacao e o pior tipo de menu.
func motivo_bloqueio(u: TacticalUnit, s: TacticalSkill) -> String:
	if s == null or u == null:
		return ""
	if not u.pronta(s):
		return "recarga %d" % u.recarga_de(s.id)
	if u.mp < s.custo_mp:
		return "sem MP"
	return ""


## Tiles onde o ataque básico pode mirar.
func tiles_de_ataque(u: TacticalUnit = null) -> Array[Vector2i]:
	var quem := u if u != null else atual
	if quem == null:
		return [] as Array[Vector2i]
	return GridPathfinder.anel(grid, quem.cell, 1, quem.attack_range)


func tiles_de_habilidade(s: TacticalSkill, u: TacticalUnit = null) -> Array[Vector2i]:
	var quem := u if u != null else atual
	if quem == null or s == null:
		return [] as Array[Vector2i]
	return GridPathfinder.anel(grid, quem.cell, s.alcance_min, s.alcance_max)


## Se o tile é um alvo aceitável para esta habilidade (tem quem precisa ter).
func alvo_valido(s: TacticalSkill, c: Vector2i, u: TacticalUnit = null) -> bool:
	var quem := u if u != null else atual
	if quem == null:
		return false
	var ocupa := grid.ocupante(c)
	var modo := s.alvo if s != null else "inimigo"
	match modo:
		"inimigo":
			return ocupa != null and ocupa.is_alive() and ocupa.is_ally != quem.is_ally
		"aliado":
			return ocupa != null and ocupa.is_alive() and ocupa.is_ally == quem.is_ally
		"tile":
			return grid.dentro(c)
	return false


## Ataque básico. Devolve o golpe já resolvido (ou null se o alvo não serve).
func atacar(destino: Vector2i) -> TacticalCombat.Golpe:
	if atual == null or atual.acted:
		return null
	var alvo := grid.ocupante(destino)
	if alvo == null or not alvo.is_alive() or alvo.is_ally == atual.is_ally:
		return null
	if not tiles_de_ataque().has(destino):
		return null

	atual.olhar_para(destino)
	var g := TacticalCombat.resolver(grid, atual, alvo, 1.0, false, rng, Elements.FISICO)
	_aplicar(atual, g)
	atual.acted = true
	atual.moved = true
	_mudar_fase(Fase.RESOLVENDO)
	return g


## Habilidade. Devolve um golpe por alvo atingido — a cena percorre a lista para
## animar cada número.
func usar_habilidade(s: TacticalSkill, centro: Vector2i) -> Array:
	var saida: Array = []
	if atual == null or atual.acted or s == null:
		return saida
	if not pode_usar(atual, s):
		aviso.emit("MP insuficiente")
		return saida
	if not tiles_de_habilidade(s).has(centro):
		return saida
	if not alvo_valido(s, centro):
		return saida

	## Levanta quem seria atingido ANTES de cobrar qualquer coisa. Sem esta
	## passagem, conjurar em cima do nada gastava MP, queimava o turno e devolvia
	## lista vazia — e a cena, sem golpe nenhum para animar, nunca chegava a
	## encerrar o turno. O jogo travava de vez.
	var atingidos: Array[TacticalUnit] = []
	for c in GridPathfinder.area(grid, centro, s.forma, s.tamanho):
		var quem := grid.ocupante(c)
		if quem == null or not quem.is_alive():
			continue
		var aliado_meu := quem.is_ally == atual.is_ally
		if s.tipo == "cura" or s.tipo == "mp":
			if aliado_meu:
				atingidos.append(quem)
		elif not aliado_meu:
			atingidos.append(quem)

	if atingidos.is_empty():
		aviso.emit("Nada ao alcance dali.")
		return saida

	atual.gastar_mp(s.custo_mp)
	atual.iniciar_recarga(s)
	atual.olhar_para(centro)

	for c in GridPathfinder.area(grid, centro, s.forma, s.tamanho):
		var alvo := grid.ocupante(c)
		if alvo == null or not alvo.is_alive():
			continue
		var mesmo_time := alvo.is_ally == atual.is_ally
		if s.tipo == "cura" or s.tipo == "mp":
			## Apoio só pega o próprio time — mirar num inimigo com Bálsamo é
			## erro de mira, não uma jogada.
			if not mesmo_time:
				continue
			var gc: TacticalCombat.Golpe
			if s.tipo == "mp":
				gc = TacticalCombat.resolver_mp(alvo, s.poder)
			elif s.eh_item:
				gc = TacticalCombat.resolver_cura_fixa(alvo, s.poder)
			else:
				gc = TacticalCombat.resolver_cura(atual, alvo, s.poder, rng)
			_aplicar(atual, gc)
			saida.append(gc)
			continue
		## Fogo amigo fica de fora no protótipo: a leitura da área ainda não é
		## clara o bastante para punir o jogador por um tile mal escolhido.
		if mesmo_time:
			continue
		var g: TacticalCombat.Golpe
		if s.tipo == "dano":
			## Item: valor fixo, sem atributo no meio.
			g = TacticalCombat.resolver_fixo(alvo, s.poder, s.elemento, rng)
		else:
			g = TacticalCombat.resolver(grid, atual, alvo, s.poder, s.tipo == "magico", rng, s.elemento)
		_aplicar(atual, g)
		saida.append(g)

	atual.acted = true
	atual.moved = true
	_mudar_fase(Fase.RESOLVENDO)
	return saida


## Usa um item da bolsa. Reaproveita `usar_habilidade`, entao alcance, area e
## validacao de alvo seguem exatamente as mesmas regras — e o item nao vira um
## caminho paralelo com bugs proprios.
func usar_item(id: String, centro: Vector2i) -> Array:
	var saida: Array = []
	if inventario == null or not inventario.tem(id):
		return saida
	var s := Inventory.como_habilidade(id)
	if s == null:
		return saida
	var golpes := usar_habilidade(s, centro)
	## So consome se algo aconteceu. `usar_habilidade` ja garante que nada foi
	## gasto quando a lista volta vazia.
	if not golpes.is_empty():
		inventario.consumir(id)
	return golpes


## Tiles onde um item pode ser usado.
func tiles_de_item(id: String, u: TacticalUnit = null) -> Array[Vector2i]:
	var s := Inventory.como_habilidade(id)
	return tiles_de_habilidade(s, u) if s != null else [] as Array[Vector2i]


## Aguardar: fecha o turno sem agir. Existe para o jogador poder segurar posição.
func aguardar() -> void:
	if atual == null:
		return
	atual.encerrar_turno()
	_mudar_fase(Fase.RESOLVENDO)


func _aplicar(autor: TacticalUnit, g: TacticalCombat.Golpe) -> void:
	if g == null or g.alvo == null:
		return
	if g.mp > 0.0:
		g.alvo.recuperar_mp(g.mp)
	elif g.cura > 0.0:
		g.alvo.curar(g.cura)
	elif g.acertou:
		g.alvo.receber_dano(g.dano)
		if not g.alvo.is_alive():
			g.matou = true
	golpe_resolvido.emit(autor, g)

	if g.matou:
		grid.remover(g.alvo)
		unidade_caiu.emit(g.alvo)
		if autor.is_ally and g.alvo.exp_reward > 0:
			var subiu := autor.ganhar_exp(g.alvo.exp_reward)
			exp_ganho.emit(autor, g.alvo.exp_reward, subiu)


## --- Segredos ---

## Detalhes que recompensam quem repara no cenário. Nenhum é necessário para
## vencer, e nenhum some se o jogador não achar — só não repete.
func _checar_segredo(c: Vector2i) -> void:
	var segredos: Dictionary = mapa.get("segredos", {})
	if not segredos.has(c) or _segredos_achados.has(c):
		return
	_segredos_achados[c] = true
	match String(segredos[c]):
		"laje_solta":
			atual.recuperar_mp(atual.max_mp)
			aviso.emit("A laje cede. Algo antigo devolve o fôlego.")
		"veio_dagua":
			atual.curar(atual.max_hp * 0.25)
			aviso.emit("A água ainda corre viva sob as ruínas.")


func segredos_achados() -> int:
	return _segredos_achados.size()


## --- Fim ---

func vivos(lista: Array) -> Array:
	return lista.filter(func(u): return u.is_alive())


func _checar_fim() -> bool:
	if vivos(inimigos).is_empty():
		_mudar_fase(Fase.FIM)
		batalha_terminou.emit(true)
		return true
	if vivos(aliados).is_empty():
		_mudar_fase(Fase.FIM)
		batalha_terminou.emit(false)
		return true
	return false


func terminou() -> bool:
	return fase == Fase.FIM
