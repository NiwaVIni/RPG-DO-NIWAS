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
## Quem saiu e quem entrou, nesta ordem. A tela usa para animar a troca.
signal substituicao_feita(saiu: TacticalUnit, entrou: TacticalUnit)

## Uma condição começou ou cobrou o seu preço. A cena usa para escrever o nome
## na tela e piscar a cor. `dano` vem zero quando é só o anúncio de que a
## condição pegou.
signal condicao_tocou(u: TacticalUnit, id: String, dano: float)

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

## O banco: gente do elenco que não entrou no tabuleiro e pode ser chamada
## no meio da luta. São unidades completas, já montadas com o slot de build
## que estava ativo — a troca escolhe QUEM entra, nunca COMO ele entra.
##
## Ficam fora do `grid` e fora de `ordem`: não têm turno, não são alvo, não
## contam para o alcance de ninguém. Só existem para serem chamadas.
var banco: Array[TacticalUnit] = []

## Uma troca por turno, e por que isto precisou virar uma variável.
##
## Antes de 11/09/2026 o limite saía de graça: quem entrava chegava com
## `moved`/`acted` marcados, e `pode_substituir` recusava a segunda troca ao ver
## a unidade já gasta. Tirado o pedágio do turno, o limite foi junto — e o
## teste pegou na hora.
##
## O buraco não era estético. `substituir` chama `iniciar_turno` em quem entra,
## e `iniciar_turno` GIRA AS RECARGAS. Encadeando trocas, o jogador descontaria
## uma recarga de cada pessoa do banco dentro de um único turno, e traria de
## volta a primeira com a assinatura pronta. A troca é uma jogada; um moedor de
## recarga é outra coisa.
var _trocou_no_turno := false

## Todo o EXP derrubado nesta batalha, some quem der o golpe final.
##
## Existe porque a recompensa ia SÓ para quem matou, e o nível do jogo é do
## grupo: premiar o carrasco fazia o jogador dar o último golpe sempre com o
## mesmo personagem por um bônus que nem existe. Aqui a batalha guarda o
## total, e quem grava é a cena, no fim.
var exp_da_batalha: int = 0

## Bolsa compartilhada do grupo. Ver Inventory para o porque de ser uma so.
var inventario: Inventory = null


## O que a VITÓRIA rende, somado dos inimigos derrubados: EXP, AP, moedas,
## esferas e o que o chefe deixou (cliente, 22/09/2026).
##
## Contado aqui no fim, e não a cada abate, porque nada disto depende de quem
## deu o golpe — a mesma razão de `exp_da_batalha` existir. A cena entrega tudo
## ao grupo com `PartyLoadout.receber_espolio`.
func espolio_da_vitoria() -> Dictionary:
	var saida := {"exp": 0, "ap": 0, "moedas": 0, "esferas": {}, "itens": []}
	for u: TacticalUnit in inimigos:
		if u.is_alive() or not (u.source is EnemyData):
			continue
		var ed := u.source as EnemyData
		saida["exp"] = int(saida["exp"]) + Bestiario.exp_de(ed)
		saida["ap"] = int(saida["ap"]) + NodeCatalog.ap_de_inimigo(ed)
		saida["moedas"] = int(saida["moedas"]) + Economia.moedas_de(ed)
		var caidas := Esferas.de_inimigo(ed)
		for tipo: String in caidas:
			Esferas.guardar(saida["esferas"], tipo, int(caidas[tipo]))
		(saida["itens"] as Array).append_array(Espolio.do_chefe(ed))
	return saida

## Alcance recalculado ao entrar em MOVER. Guardado porque o cursor consulta a
## cada tile e refazer Dijkstra a cada quadro seria desperdício.
var alcance: GridPathfinder.Alcance = null

## A casa em que o turno da unidade começou. Com o andar livre, `andou` é
## "terminou fora daqui", e não "deu algum passo" — decisão do cliente
## (13/09/2026): quem volta exatamente para a origem ainda pode trocar e ainda
## conta como parado para a Muralha.
var origem_do_turno := Vector2i.ZERO

## Tiles secretos já disparados, para não repetir a descoberta.
var _segredos_achados: Dictionary = {}


func _init(semente: int = 0) -> void:
	if semente != 0:
		rng.seed = semente
	else:
		rng.randomize()


## --- Montagem ---

func iniciar(mapa_id: String, lista_aliados: Array, lista_inimigos: Array,
	lista_banco: Array = []) -> void:
	mapa = TerrainMaps.obter(mapa_id)
	grid = BattleGrid.new()
	grid.carregar(mapa["mapa"])

	aliados.clear()
	inimigos.clear()
	banco.clear()
	exp_da_batalha = 0
	_segredos_achados.clear()
	if inventario == null:
		inventario = Inventory.inicial()

	_posicionar(lista_aliados, mapa["aliados"], aliados)
	_posicionar(lista_inimigos, mapa["inimigos"], inimigos)

	## Cada um encara o oponente mais perto na largada, para a primeira leitura
	## da tela já dizer quem é quem e para onde a briga aponta.
	##
	## Era ponto cardeal fixo — aliados `(0,-1)`, inimigos `(0,1)` — e num mapa
	## em que os dois lados entram por cantos, e não por bordas opostas, metade
	## do elenco começava de costas para a briga.
	for u in aliados:
		if not encarar_oposicao(u):
			u.facing = Vector2i(0, -1)
	for u in inimigos:
		if not encarar_oposicao(u):
			u.facing = Vector2i(0, 1)

	## O banco entra depois de posicionar, e de propósito NUNCA passa por
	## `_posicionar`: quem está no banco não ocupa casa nenhuma. Colocar e
	## tirar do grid seria mais curto de escrever e deixaria um rastro de
	## ocupação fantasma nas casas de entrada.
	for u in lista_banco:
		var b: TacticalUnit = u
		b.facing = Vector2i(0, -1)
		banco.append(b)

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
	##
	## A PRESSA (Fada, cliente 24/09/2026) entra ANTES da velocidade, e não como
	## um empurrão nela: quem carrega a marca vai para a frente da fila inteira,
	## e entre os apressados a ordem continua sendo a Presteza. É o que faz "o
	## grupo age antes de todos os inimigos" acontecer de verdade.
	##
	## Foi assim, e não mexendo em AGI, porque mexer em AGI já foi medido neste
	## projeto e não mudou nada: 17,6 turnos contra 17,6 em cem batalhas (ver a
	## `lentidao` em `Condicoes`). A agilidade só ORDENA, e ordem é grossa demais
	## para um empurrão percentual — então o jeito de mudar a ordem é mudar a
	## ordem.
	vivos_agora.sort_custom(func(a, b):
		var a_corre: bool = a.tem_condicao("pressa")
		var b_corre: bool = b.tem_condicao("pressa")
		if a_corre != b_corre:
			return a_corre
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
	_cobrar_condicoes(atual)
	## Veneno pode matar. Se matou, este turno não acontece — e a batalha pode
	## até ter acabado, então a conferência é refeita antes de entregar a vez.
	if not atual.is_alive():
		ordem.pop_front()
		_proxima_unidade()
		return
	## Ninguém é virado ao acordar. Já foi, e estava errado: a unidade termina o
	## turno com a direção que o JOGADOR escolheu em `Estado.ENCARAR`, e girar
	## ela de volta para o inimigo mais perto no começo do turno seguinte apagava
	## essa escolha sem avisar — inclusive a escolha de deixar as costas para um
	## inimigo e a frente para outro, que é uma jogada legítima.
	##
	## A IA se vira sozinha ao atacar; quem não age fica olhando para onde parou.

	## O turno é MONTADO antes de ser anunciado, e a ordem é o conserto.
	##
	## Estava ao contrário: o sinal saía primeiro e o alcance era calculado
	## depois. Quem escuta `turno_iniciou` é a cena, que pinta o tapete azul na
	## mesma linha — então ela pintava o que existia naquele instante, que era o
	## alcance da unidade ANTERIOR, calculado a partir da casa dela. O cliente
	## filmou o resultado: "Turno de Lucca" escrito na tela e o azul do outro
	## lado do campo, em volta de outra pessoa.
	##
	## Nada disso dava erro. O jogo pintava um alcance legítimo — só que de
	## quem já tinha jogado. É o modo de falha que este projeto mais paga: a
	## resposta tem a forma certa e responde outra pergunta.
	##
	## A fase entra junto pelo mesmo motivo. `pode_mover()` exige `Fase.MOVER`,
	## e anunciar antes de mudar a fase faz a cena montar a tela de movimento
	## num instante em que o movimento ainda está fechado.
	##
	## Regra que fica: **sinal anuncia estado pronto.** Um sinal emitido no meio
	## da montagem obriga todo mundo que escuta a saber em que meio ele foi
	## emitido, e ninguém sabe.
	## A janela de troca reabre a cada turno, e fecha na primeira troca dele.
	_trocou_no_turno = false

	if atual.is_ally:
		_recalcular_alcance()
		_mudar_fase(Fase.MOVER)
	else:
		_mudar_fase(Fase.INIMIGO)
	turno_iniciou.emit(atual)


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
	## Só roda no começo do turno, na troca e no cancelar — os três com a unidade
	## na casa em que o turno dela começou.
	origem_do_turno = atual.cell


## --- Movimento ---

## ANDAR LIVRE na área azul (pedido do cliente, 13/09/2026).
##
## Era um destino só: escolher a casa, andar, e o menu abria com o movimento
## gasto. Agora a unidade anda quantas vezes quiser dentro do alcance do COMEÇO
## do turno, com o menu aberto ou não, até AGIR — atacar, habilidade, item ou
## aguardar. É o que se vê no Arc the Lad: o herói passeia pelo azul e o turno
## só fecha na ação.
##
## A área não é recalculada ao andar: andar três casas e depois mais três não
## pode valer seis.
func pode_mover() -> bool:
	return atual != null and not atual.acted and (fase == Fase.MOVER or fase == Fase.MENU)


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
	if not alcance.paradas.has(destino) or not grid.livre(destino):
		return [] as Array[Vector2i]

	## De onde ela ESTÁ, por dentro da área do começo do turno.
	var rota := GridPathfinder.caminho_na_area(grid, atual, destino, alcance)
	if rota.is_empty():
		return [] as Array[Vector2i]

	grid.colocar(atual, destino)
	## Chegar NÃO vira ninguém.
	##
	## Já virou duas vezes por conta própria aqui: primeiro para a frente do
	## último passo, depois para o oponente mais perto. As duas eram o motor
	## decidindo uma coisa que decide dano — golpe pelas costas — e as duas
	## foram lidas pelo cliente como bonecos girando sozinhos.
	##
	## A direção passou a ser escolhida em `Estado.ENCARAR`, no fim do turno, por
	## quem joga. Andar leva a unidade para outra casa e a deixa olhando para
	## onde ela já estava olhando.
	atual.moved = true
	## Este é o Único lugar do jogo em que uma unidade ANDA por vontade própria.
	##
	## `andou` fala de onde ela TERMINOU, não de quantos passos deu: voltar
	## exatamente à casa de origem reabre a troca e devolve a Muralha (cliente,
	## 13/09/2026).
	atual.andou = destino != origem_do_turno

	unidade_moveu.emit(atual, rota)
	_checar_segredo(destino)
	_mudar_fase(Fase.MENU)
	return rota


## Volta ao começo do turno. Só funciona antes de agir — depois de bater, o
## movimento está gasto de verdade.
func cancelar_movimento(origem: Vector2i, facing_antigo: Vector2i) -> bool:
	if atual == null or atual.acted or (fase != Fase.MENU and fase != Fase.MOVER):
		return false
	grid.colocar(atual, origem)
	atual.facing = facing_antigo
	atual.moved = false
	atual.andou = false
	_recalcular_alcance()
	_mudar_fase(Fase.MOVER)
	return true


## Fecha o menu e volta a andar DE ONDE ESTÁ, sem desfazer nada. É o Esc do
## menu com o andar livre. Não recalcula a área e não passa por
## `iniciar_turno`, que gira as recargas.
func voltar_a_andar() -> bool:
	if atual == null or atual.acted or fase != Fase.MENU:
		return false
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


## Todas as habilidades que a unidade PODE usar agora — MP e recarga conferidos.
##
## A IA usava `habilidade_de`, que devolve uma só. Com o bestiario ganhando um
## segundo golpe por família, uma só significaria que metade do conteúdo novo
## nunca sairia da ficha.
func habilidades_usaveis(u: TacticalUnit) -> Array[TacticalSkill]:
	var saida: Array[TacticalSkill] = []
	if u == null:
		return saida
	for s: TacticalSkill in u.skills:
		if pode_usar(u, s):
			saida.append(s)
	return saida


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
	_contragolpear(alvo, atual)
	atual.acted = true
	atual.moved = true
	_mudar_fase(Fase.RESOLVENDO)
	return g


## UMA AÇÃO POR TURNO, E SÓ — inclusive a defensiva e o item.
##
## Cliente, 23/09/2026, perguntado com todas as letras: habilidade de guarda,
## escudo, bênção e uso de item encerram o turno igual ao ataque. **Não é
## defeito, e não deve ser "consertado".**
##
## Fica escrito aqui, no arquivo que marca `acted`, porque é aqui que alguém
## tentaria abrir a exceção — um `if s.tipo == "apoio"` de uma linha que deixa a
## guarda de graça parece inofensivo e muda o jogo inteiro: com defesa grátis,
## todo turno vira "guarda e ataca", e a escolha que o tabuleiro existe para
## cobrar desaparece.
##
## Ver ADR-025 em `00-Coordenacao/Registro-de-Decisoes.md`.
##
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
	## Quantos alvos devolveram a magia neste lançamento (ver o REFLEXO mais
	## abaixo). Contado aqui fora porque a devolução é UM golpe, somado, e não
	## um por alvo.
	var refletidas := 0
	var atingidos: Array[TacticalUnit] = []
	for c in GridPathfinder.area(grid, centro, s.forma, s.tamanho):
		var quem := grid.ocupante(c)
		if quem == null or not quem.is_alive():
			continue
		var aliado_meu := quem.is_ally == atual.is_ally
		if s.eh_apoio():
			if aliado_meu:
				atingidos.append(quem)
		elif not aliado_meu or s.fogo_amigo:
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
		if s.eh_apoio():
			## Apoio só pega o próprio time — mirar num inimigo com Bálsamo é
			## erro de mira, não uma jogada.
			if not mesmo_time:
				continue
			var gc: TacticalCombat.Golpe
			if s.tipo == "apoio":
				gc = TacticalCombat.resolver_apoio(alvo)
			elif s.tipo == "mp":
				gc = TacticalCombat.resolver_mp(alvo, s.poder)
			elif s.enche_vida:
				gc = TacticalCombat.resolver_cura_fixa(alvo, alvo.max_hp)
			elif s.eh_item:
				gc = TacticalCombat.resolver_cura_fixa(alvo, s.poder)
				## O frasco do BICHO sai do bolso dele aqui. O do jogador sai da
				## bolsa do grupo, que é de quem abriu o menu — dois lugares
				## diferentes porque são duas bolsas diferentes.
				if not atual.is_ally:
					atual.gastar_item(s.id)
			else:
				gc = TacticalCombat.resolver_cura(atual, alvo, s.poder, rng)
			_aplicar(atual, gc)
			## LIMPA antes de pendurar a condicao da propria habilidade: a cancao tira o
			## que e ruim e depois deixa o que ela da. So as ruins saem — a bencao que
			## o aliado ja tinha fica, e e isso que separa limpar de apagar.
			if s.limpa and alvo.is_alive():
				var tiradas := alvo.limpar_condicoes(true)
				if tiradas > 0:
					aviso.emit("%s se livrou de %d condicao(oes)." % [alvo.unit_name, tiradas])
			## A bênção só pega em quem continua de pé: pendurar +20% de ataque
			## num corpo caído ficaria escrito no HUD e não valeria nada.
			if s.condicao != "" and alvo.is_alive():
				aplicar_condicao(alvo, s.condicao, _poder_de_condicao(atual, s),
					s.condicao_turnos)
				## A CENA precisa saber o que foi pendurado, senao o alvo faz a
				## pose de DANO com um "0" na cara — que e o que o Duende fazia
				## ate 08/10/2026. Marcado aqui porque aqui e o unico lugar que
				## conhece a habilidade; `TacticalCombat` so ve numeros.
				gc.condicao = s.condicao
			## Marcado FORA do `if` da condicao: cura tambem e apoio, e a cena
			## usa este campo para saber que nao houve ataque.
			gc.apoio = true
			saida.append(gc)
			continue
		## Fogo amigo fica de fora no protótipo: a leitura da área ainda não é
		## clara o bastante para punir o jogador por um tile mal escolhido.
		if mesmo_time and not s.fogo_amigo:
			continue
		## REFLEXO (Carbúnculo, cliente 24/09/2026). A regra aprovada, inteira:
		##
		## 1. só magia de DANO mirada em quem tem a marca — cura e apoio nem
		##    chegam nesta altura da função;
		## 2. reflete UMA vez: a devolução é resolvida direto contra quem lançou,
		##    sem voltar por este caminho, então não há laço nem quando os dois
		##    lados estão protegidos;
		## 3. em área, cada protegido devolve a PARCELA dele, e as parcelas são
		##    somadas num golpe só;
		## 5. o protegido não sofre NADA daquela magia — nem a condição que ela
		##    penduraria, porque o `continue` passa por cima das duas coisas.
		if s.tipo == "magico" and alvo.tem_condicao("reflexo"):
			refletidas += 1
			aviso.emit("%s refletiu a magia de %s." % [alvo.unit_name, atual.unit_name])
			continue
		## RAJADA: `golpes` disparos de uma vez, cada um levando `poder/golpes`.
		## A soma dos quatro e o dano da habilidade — o total nao mudou; o que
		## mudou foi a estatistica, porque cada disparo rola o proprio acerto e o
		## proprio critico. Errar tudo fica raro, acertar tudo tambem, e um
		## critico aparece quatro vezes mais facil.
		##
		## Cada disparo entra em `saida` como um golpe seu, e nao somado num so:
		## e o que faz a cena desenhar os quatro tiros que o jogador pediu para
		## ver, e o que faz o HUD contar quantos pegaram.
		var quantos := maxi(1, s.golpes)
		var poder_por_tiro := s.poder / float(quantos)
		var acertou_algum := false
		var g: TacticalCombat.Golpe = null
		for _tiro in range(quantos):
			if not alvo.is_alive():
				break
			if s.fracao_da_vida > 0.0:
				g = TacticalCombat.resolver_fracao(alvo, s.fracao_da_vida)
			elif s.tipo == "dano":
				## Item: valor fixo, sem atributo no meio.
				g = TacticalCombat.resolver_fixo(alvo, poder_por_tiro, s.elemento, rng)
			else:
				g = TacticalCombat.resolver(grid, atual, alvo, poder_por_tiro,
					s.tipo == "magico", rng, s.elemento)
			_aplicar(atual, g)
			acertou_algum = acertou_algum or g.acertou
			saida.append(g)
		## Condição só pega se o golpe ACERTOU e não matou. Envenenar quem errou
		## seria o pior dos dois mundos — a habilidade falha e cobra assim mesmo —
		## e envenenar um cadáver escreve um ícone que ninguém vai ver expirar.
		##
		## Numa rajada basta UM disparo ter pegado: quatro tiros em que o
		## primeiro acerta e os outros passam de raspao ainda acertaram o alvo.
		if s.condicao != "" and acertou_algum and alvo.is_alive():
			aplicar_condicao(alvo, s.condicao, _poder_de_condicao(atual, s),
				s.condicao_turnos)
		if s.rouba and acertou_algum:
			_roubar(atual, alvo)

	## E agora a magia refletida volta, num golpe só, contra quem a lançou.
	##
	## 4. o dano é RECALCULADO aqui, contra a defesa mágica de quem lançou, e não
	##    copiado do que o protegido sofreria: copiar faria um mago frágil
	##    refletido por um tanque devolver um número que não existe em lugar
	##    nenhum da conta.
	##
	## O golpe entra em `saida` como qualquer outro, para a cena animar o número
	## em cima do lançador — reflexo mudo é o jogador achando que o jogo errou.
	if refletidas > 0 and atual.is_alive():
		var devolvido := TacticalCombat.resolver(grid, atual, atual,
			s.poder * float(refletidas), true, rng, s.elemento)
		_aplicar(atual, devolvido)
		saida.append(devolvido)

	## A provocação vale mesmo que o golpe erre: ela é o GRITO, e não o corte.
	## Errar a lâmina arremessada e por isso não puxar ninguém faria a jogada
	## depender de dado justamente na hora em que o jogador está pedindo
	## garantia — que é o que um tanque compra quando abre mão do turno.
	if s.provoca > 0:
		atual.provocando = maxi(atual.provocando, s.provoca)

	atual.acted = true
	atual.moved = true
	_mudar_fase(Fase.RESOLVENDO)
	return saida


## Tira do bolso do alvo e poe na bolsa do grupo.
##
## So o LADO DO JOGADOR rouba. Inimigo que roubasse precisaria de um lugar para
## guardar, e esse lugar nao existe — a bolsa e do grupo. Sem esta linha, um
## inimigo com a habilidade tiraria item do grupo e o item sumiria do jogo.
func _roubar(quem: TacticalUnit, de_quem: TacticalUnit) -> void:
	if not quem.is_ally or inventario == null:
		return
	var id := Espolio.do_alvo(de_quem)
	if id.is_empty():
		aviso.emit("%s nao tinha nada no bolso." % de_quem.unit_name)
		return
	inventario.guardar(id)
	aviso.emit("%s roubou %s." % [quem.unit_name,
		String(Inventory.CATALOGO[id]["nome"])])


## De quanto é o poder da condição que esta unidade pendura.
##
## MAT, e não o poder da habilidade: veneno e queimadura são dano por turno, e
## se escalassem pelo `poder` da habilidade, uma habilidade forte envenenaria
## forte e cobraria duas vezes pela mesma escolha. Escalar por MAT liga o veneno
## à build de quem envenena — investir em magia melhora o veneno — e mantém o
## `poder` significando uma coisa só: o golpe direto.
##
## Para MODIFICADOR o número é ignorado (o fator está na tabela), e está certo
## que seja: bênção que escala viraria bênção que só o mago vale a pena lançar.
func _poder_de_condicao(autor: TacticalUnit, _s: TacticalSkill) -> float:
	return autor.mat


## Usa um item da bolsa. Reaproveita `usar_habilidade`, entao alcance, area e
## validacao de alvo seguem exatamente as mesmas regras — e o item nao vira um
## caminho paralelo com bugs proprios.
func usar_item(id: String, centro: Vector2i) -> Array:
	var saida: Array = []
	if inventario == null or not inventario.tem(id):
		return saida
	var s := item_de(id)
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
	var s := item_de(id, u)
	return tiles_de_habilidade(s, u) if s != null else [] as Array[Vector2i]


## Casas a mais que o Braço de Boticário (Mirim) dá aos itens da bolsa.
const ARREMESSO_CASAS := 2

## O item como habilidade NA MÃO DE QUEM USA. É a única porta para isso: a mira
## da cena, a lista de tiles e o uso passam todos por aqui, e o traço vale igual
## nos três. Se a mira lesse `Inventory.como_habilidade` direto, o jogador veria
## o frasco alcançar uma casa e a batalha aceitaria três.
##
## Só `alcance_max` cresce. O mínimo fica onde o item diz: a erva continua
## podendo ir em quem a segura.
func item_de(id: String, u: TacticalUnit = null) -> TacticalSkill:
	var s := Inventory.como_habilidade(id)
	var quem := u if u != null else atual
	if s != null and quem != null and quem.tem_traco(Identidades.ARREMESSO):
		s.alcance_max += ARREMESSO_CASAS
	return s


## Aguardar: fecha o turno sem agir. Existe para o jogador poder segurar posição.
func aguardar() -> void:
	if atual == null:
		return
	atual.encerrar_turno()
	_mudar_fase(Fase.RESOLVENDO)


## Contragolpe (Ronin): quem tem o traço revida METADE do dano em quem o
## acertou de perto.
##
## Três condições, e as três são o que impede o traço de virar um moedor:
## ele tem de ter sobrevivido ao golpe, o atacante tem de estar COLADO (uma
## casa), e a resposta vale só contra o ataque básico. Quem quiser bater nele
## de graça tem o caminho aberto: atacar de longe, ou gastar uma habilidade.
##
## O contragolpe NÃO contra-golpeia de volta — chamar `_aplicar` direto, e
## não `atacar`, é o que corta a recursão. Dois Kaels lado a lado se
## revidariam para sempre.
func _contragolpear(quem: TacticalUnit, contra: TacticalUnit) -> void:
	if quem == null or contra == null:
		return
	if not quem.is_alive() or not contra.is_alive():
		return
	if not quem.tem_traco(Identidades.CONTRAGOLPE):
		return
	var d := absi(quem.cell.x - contra.cell.x) + absi(quem.cell.y - contra.cell.y)
	if d > 1:
		return
	quem.olhar_para(contra.cell)
	var g := TacticalCombat.resolver(grid, quem, contra, 0.5, false, rng, Elements.FISICO)
	_aplicar(quem, g)


## Roda o relógio das condições de `u` e entrega o dano delas.
##
## O dano de condição não passa por `TacticalCombat.resolver`: não há atacante,
## não há acerto, não há costas. Passa pelo mesmo `receber_dano` e pela mesma
## queda, porque morrer de veneno tem de ser morrer igual.
func _cobrar_condicoes(u: TacticalUnit) -> void:
	if u == null or not u.is_alive():
		return
	## A lista é lida ANTES de girar: depois de girar, a condição que acabou já
	## saiu, e o anúncio do último tique nunca apareceria.
	var antes: Array[String] = []
	for a: Condicoes.Ativa in u.condicoes:
		antes.append(a.id)
	var dano := u.girar_condicoes()
	for id: String in antes:
		condicao_tocou.emit(u, id, dano if Condicoes.receita(id).get(
			"familia", "") == Condicoes.DANO else 0.0)
	if dano <= 0.0:
		return
	u.receber_dano(dano)
	if not u.is_alive():
		grid.remover(u)
		unidade_caiu.emit(u)
		_checar_fim()


## Pendura uma condição em quem está numa casa, e anuncia. É por aqui que as
## habilidades da rede vão envenenar, queimar e abençoar.
func aplicar_condicao(alvo: TacticalUnit, id: String, poder: float,
		turnos := -1) -> bool:
	if alvo == null or not alvo.aplicar_condicao(id, poder, turnos):
		return false
	condicao_tocou.emit(alvo, id, 0.0)
	aviso.emit("%s: %s" % [alvo.unit_name, Condicoes.nome_de(id)])
	return true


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
		## Sede (Léo) e Rapina (Alan). O golpe só CALCULA a devolução;
		## quem entrega é aqui, junto com o dano, para os dois números
		## saírem da mesma rodada de contas e nunca ficarem fora de passo.
		if g.devolve_hp > 0.0 and autor.is_alive():
			autor.curar(g.devolve_hp)
		if g.devolve_mp > 0.0 and autor.is_alive():
			autor.recuperar_mp(g.devolve_mp)
	golpe_resolvido.emit(autor, g)

	if g.matou:
		grid.remover(g.alvo)
		unidade_caiu.emit(g.alvo)
		## Corte Seguinte (Niwa): derrubar anda TODAS as recargas dela um turno.
		##
		## Tres consequencias que estao aqui de proposito:
		## - Inclui a do golpe que acabou de derrubar: `usar_habilidade` chama
		##   `iniciar_recarga` ANTES dos tiros, entao a recarga dele ja esta correndo
		##   quando o abate chega, e anda junto. O corte que derruba volta mais cedo.
		## - E por abate, nao por acao: uma area que derruba dois anda dois. O teto
		##   e natural - recarga zerada sai da lista e nao desce mais.
		## - Veneno que mata no turno do inimigo NAO conta: esse dano passa por
		##   `_cobrar_condicoes`, que nao sabe quem envenenou.
		if autor.tem_traco(Identidades.CORTE_SEGUINTE) and autor.is_alive():
			autor.girar_recargas()
		if autor.is_ally and g.alvo.exp_reward > 0:
			exp_da_batalha += g.alvo.exp_reward
			## A unidade em campo ainda recebe, para a barra dela andar na
			## hora e o número subir na tela. Isso é encenação: o que fica
			## guardado é `exp_da_batalha`, que a cena soma à bolsa do grupo.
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
	## O EFEITO é do id; o TEXTO é do campo. Os dois segredos são reusados
	## nos seis mapas, e a frase escrita para uma ruína ("sob as ruínas")
	## ficava mentindo dentro de uma geleira. O mapa pode substituir a frase
	## sem que ninguém precise inventar um efeito novo só para ter o texto
	## certo.
	var textos: Dictionary = mapa.get("textos_de_segredo", {})
	var id := String(segredos[c])
	match id:
		"laje_solta":
			atual.recuperar_mp(atual.max_mp)
			aviso.emit(String(textos.get(id,
				"A laje cede. Algo antigo devolve o fôlego.")))
		"veio_dagua":
			atual.curar(atual.max_hp * 0.25)
			aviso.emit(String(textos.get(id,
				"A água ainda corre viva por baixo.")))


func segredos_achados() -> int:
	return _segredos_achados.size()


## --- Substituição em campo ---------------------------------------------------

## Pedido do cliente: trocar quem está em campo no meio da luta, "sempre
## respeitando a forma de selecionar o slot de build".
##
## Só no COMEÇO do turno, antes de andar e antes de agir. **É esta janela, e
## só ela, que impede a troca de virar um turno de graça** — se fosse possível
## andar, atacar e só então trocar, o jogador agiria com um, sumiria com ele, e
## no turno seguinte o outro agiria inteiro.
##
## Vale saber porque a regra já foi paga duas vezes. Havia também um segundo
## freio: quem entrava chegava sem turno. Ele era redundante — a janela sozinha
## já fecha o buraco — e o cliente mandou tirá-lo em 11/09/2026. A janela fica.
## A troca está aberta enquanto a unidade da vez ainda não ANDOU nem AGIU.
##
## Isto era inalcançável, e vale escrever por quê, porque o defeito é do tipo
## que nenhum teste de unidade pega: a condição era `fase == Fase.MOVER` e
## `not atual.moved`. Só que o único lugar do jogo que oferece "Trocar" é o
## MENU DE AÇÕES, e para o menu abrir a unidade precisa passar por
## `mover_para` — que muda a fase para `MENU` e marca `moved`. **As duas
## condições falhavam exatamente no único instante em que alguém podia
## perguntar por elas.** O item ficava cinza para sempre, com a nota "no início
## do turno" descrevendo um estado que o jogador não tinha como alcançar.
##
## Agora a pergunta é sobre o que a unidade FEZ, e não sobre em que tela o
## jogador está. `andou` é falso para quem escolheu ficar na própria casa —
## que é justamente quem ainda pode ceder o lugar — e verdadeiro para quem
## caminhou, porque aí o substituto apareceria no fim de uma caminhada que não
## foi dele.
func pode_substituir() -> bool:
	if atual == null:
		return false
	if fase != Fase.MOVER and fase != Fase.MENU:
		return false
	if not atual.is_ally or not atual.is_alive():
		return false
	if atual.andou or atual.acted:
		return false
	if _trocou_no_turno:
		return false
	return not vivos(banco).is_empty()


## Quem está disponível para entrar. Morto no banco continua morto: o banco
## não ressuscita ninguém, só guarda.
func candidatos_de_troca() -> Array[TacticalUnit]:
	var saida: Array[TacticalUnit] = []
	for u in banco:
		if u.is_alive():
			saida.append(u)
	return saida


## Troca a unidade da vez por uma do banco, na MESMA casa.
##
## **Quem entra NÃO perde o turno.** Chega com o turno inteiro, na casa e na
## direção de quem saiu, e joga: anda e age como se a rodada fosse dele desde
## o começo.
##
## Era o contrário até 11/09/2026 — `moved`, `andou` e `acted` entravam
## marcados, e a fase ia direto para `RESOLVENDO`. A decisão do cliente é que a
## troca é uma JOGADA, e não um menu com pedágio: pagar um turno para pôr a
## pessoa certa no lugar certo fazia a troca ser quase sempre a pior opção, e
## um recurso que nunca compensa é conteúdo morto.
##
## O buraco que o pedágio tapava continua tapado por `pode_substituir`: a troca
## só abre com a unidade da vez ainda intacta. Ninguém age e troca no mesmo
## turno.
##
## O que a troca NÃO faz: não cura, não limpa recarga, não mexe em slot de
## build e não dá nem tira BP. A rede se monta fora da batalha, e continua
## assim — senão a troca viraria a porta dos fundos para reconfigurar tudo no
## meio da luta.
func substituir(entra: TacticalUnit) -> bool:
	if not pode_substituir() or entra == null:
		return false
	if not entra.is_alive() or not banco.has(entra):
		return false

	var sai := atual
	var casa := sai.cell
	var olhar := sai.facing

	grid.remover(sai)
	banco.erase(entra)
	grid.colocar(entra, casa)
	entra.facing = olhar
	## `iniciar_turno` zera `moved`, `acted` e `andou`, gira as recargas e
	## aplica o que o começo de turno aplica. É exatamente o que acontece com
	## quem chega a vez pela fila — e é esse o ponto: entrar por troca não é
	## um estado especial, é começar o turno.
	entra.iniciar_turno()

	## A posição na lista de aliados é preservada, e não só por capricho: a
	## tela desenha os cartões nessa ordem, e um cartão que pula de lugar a
	## cada troca faz o jogador perder de vista quem é quem.
	var i := aliados.find(sai)
	if i >= 0:
		aliados[i] = entra
	else:
		aliados.append(entra)
	banco.append(sai)

	## Na fila da rodada, quem entrou OCUPA o lugar de quem saiu — não é
	## apagado dela. `avancar_turno` remove a fila pela frente
	## (`ordem.pop_front()`), então tirar `sai` daqui faria o turno
	## seguinte engolir a unidade errada: some quem trocou e some também
	## quem vinha depois dela.
	var j := ordem.find(sai)
	if j >= 0:
		ordem[j] = entra

	## Fecha a janela ANTES de anunciar: quem escuta `substituicao_feita` pode
	## perguntar `pode_substituir()` na mesma linha, e a resposta tem de já ser
	## a definitiva. Sinal anuncia estado pronto — a mesma regra do começo de
	## turno, paga aqui pelo mesmo motivo.
	_trocou_no_turno = true
	substituicao_feita.emit(sai, entra)
	atual = entra

	## A fase ia para `RESOLVENDO`, que é o "acabou, passa adiante" — coerente
	## com quem entrava sem turno. Agora quem entra TEM turno, então a fase é a
	## mesma de qualquer aliado no começo da vez dele: `MOVER`, com o alcance
	## recalculado para a casa em que ele acabou de aparecer. Sem o recálculo o
	## jogador veria o alcance de MOVIMENTO de quem saiu.
	_recalcular_alcance()
	_mudar_fase(Fase.MOVER)
	return true


## --- Fim ---

## A oposção VIVA de quem pergunta: inimigos, se é aliado; aliados, se não é.
func oposicao_de(u: TacticalUnit) -> Array:
	return vivos(inimigos if u.is_ally else aliados)


## Vira `u` para o oponente vivo mais perto. Devolve falso se não houver nenhum.
##
## Isto existe porque o cliente apontou que os bonecos pareciam **seguir a
## câmera**. O sprite é uma placa que encara a câmera de propósito — é o que faz
## um desenho de quatro direções funcionar num mundo 3D —, mas QUAL dos quatro
## desenhos aparece depende do `facing`, e o `facing` estava preso em ponto
## cardeal: aliados sempre `(0,-1)`, inimigos sempre `(0,1)`. Girando a câmera,
## a única coisa que mudava era o desenho, e sem ninguém nunca olhar para lado
## nenhum a leitura que sobrava era a de bonecos girando junto com o observador.
##
## Agora todo mundo encara quem tem de encarar, e a placa continua de frente
## para a câmera. As duas coisas são independentes e as duas estão certas.
##
## A distância é de GRADE (Manhattan) e não em linha reta: a briga acontece em
## casas, e o vizinho de casa é quem ameaça, mesmo que outro esteja mais perto
## na diagonal.
func encarar_oposicao(u: TacticalUnit) -> bool:
	if u == null or not u.is_alive():
		return false
	var alvo: TacticalUnit = null
	var perto := 1 << 30
	for o: TacticalUnit in oposicao_de(u):
		var d: int = absi(o.cell.x - u.cell.x) + absi(o.cell.y - u.cell.y)
		if d < perto:
			perto = d
			alvo = o
	if alvo == null:
		return false
	u.olhar_para(alvo.cell)
	return true


func vivos(lista: Array) -> Array:
	return lista.filter(func(u): return u.is_alive())


func _checar_fim() -> bool:
	if vivos(inimigos).is_empty():
		_mudar_fase(Fase.FIM)
		batalha_terminou.emit(true)
		return true
	if vivos(aliados).is_empty():
		## O banco conta para a derrota. Perder com gente sentada esperando
		## seria o jogo desistindo por você — então, se o tabuleiro esvaziou
		## mas ainda há quem lutar, alguém entra sozinho.
		if not vivos(banco).is_empty():
			_chamar_do_banco()
			return false
		_mudar_fase(Fase.FIM)
		batalha_terminou.emit(false)
		return true
	return false


## Entrada de emergência: o tabuleiro ficou vazio e o banco não. Chama o
## primeiro vivo para o ponto de entrada do mapa, ou para o tile livre mais
## perto dele se estiver ocupado.
func _chamar_do_banco() -> void:
	var prontos := vivos(banco)
	if prontos.is_empty():
		return
	var u: TacticalUnit = prontos[0]
	banco.erase(u)
	var pontos: Array = mapa.get("aliados", [])
	var casa: Vector2i = pontos[0] if not pontos.is_empty() else Vector2i.ZERO
	if not grid.livre(casa):
		casa = _tile_livre_perto(casa)
	grid.colocar(u, casa)
	u.facing = Vector2i(0, -1)
	aliados.append(u)
	substituicao_feita.emit(null, u)
	aviso.emit("%s entra no lugar de quem caiu." % u.unit_name)


func terminou() -> bool:
	return fase == Fase.FIM
