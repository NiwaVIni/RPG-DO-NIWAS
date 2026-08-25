class_name TacticsAI
extends RefCounted

## Decide o turno de uma unidade inimiga.
##
## Não é uma IA profunda de propósito. O que ela precisa entregar é LEGIBILIDADE:
## o jogador tem que conseguir prever o inimigo bem o bastante para planejar, e
## ser punido quando planeja mal. Uma IA imprevisível num tático não é difícil,
## é injusta. Então ela pontua todos os destinos alcançáveis por critérios que o
## jogador consegue ver na tela — distância, altura, costas do alvo, HP do alvo —
## e escolhe o melhor.

## Plano fechado de um turno. A cena executa na ordem: anda, depois age.
class Plano extends RefCounted:
	var destino: Vector2i = Vector2i.ZERO
	## "atacar", "habilidade" ou "aguardar"
	var acao: String = "aguardar"
	var alvo: Vector2i = Vector2i.ZERO
	var habilidade: TacticalSkill = null


## Pesos da pontuação. Ficam juntos para dar para afinar o comportamento inteiro
## sem caçar número no meio do algoritmo.
const PESO_PODER_ATACAR := 100.0
const PESO_DANO := 1.0
const PESO_MATAR := 60.0
const PESO_COSTAS := 12.0
const PESO_ALTURA := 8.0
## Cada passo de distância até o alvo mais próximo, quando não dá para atacar.
const PESO_APROXIMAR := -2.0


static func decidir(b: TacticsBattle, u: TacticalUnit) -> Plano:
	var plano := Plano.new()
	plano.destino = u.cell

	var alvos := b.vivos(b.aliados) if not u.is_ally else b.vivos(b.inimigos)
	if alvos.is_empty():
		return plano

	var alcance := GridPathfinder.varrer(b.grid, u)
	## Ficar parado é sempre uma opção avaliada, não um fallback silencioso.
	var destinos: Array[Vector2i] = alcance.paradas.duplicate()
	if not destinos.has(u.cell):
		destinos.append(u.cell)

	var skill := b.habilidade_de(u)
	var pode_skill := b.pode_usar(u, skill)

	## O SUPORTE decide antes de todo mundo.
	##
	## Um curandeiro que é avaliado pelo mesmo laço dos outros nunca cura:
	## a pontuação inteira é sobre ATACAR, e a cura não soma nada nela. Ele
	## sairia com uma habilidade de cura na ficha e passaria a batalha
	## dando socos — o papel existiria só na etiqueta.
	if pode_skill and skill.tipo == "cura":
		var socorro := _plano_de_cura(b, u, skill)
		if socorro != null:
			return socorro

	var melhor_nota := -INF
	for destino in destinos:
		var avaliacao := _avaliar(b, u, destino, alvos, skill if pode_skill else null)
		var nota: float = avaliacao["nota"]
		if nota > melhor_nota:
			melhor_nota = nota
			plano.destino = destino
			plano.acao = String(avaliacao["acao"])
			plano.alvo = avaliacao["alvo"]
			plano.habilidade = avaliacao["habilidade"]

	return plano


## O turno de quem cura: acha o companheiro mais machucado ao alcance e remenda.
##
## Devolve `null` quando não vale a pena, e aí o curandeiro cai no comportamento
## normal e vai bater em alguém. É de propósito: um suporte que fica parado
## esperando alguém se machucar é um inimigo que não faz nada, e inimigo que não
## faz nada é pior que inimigo fácil.
##
## `LIMIAR_DE_CURA` existe para ele não gastar o remendo num arranhão. Curar
## alguém com 95% de vida queima o MP dos três usos e não muda nada na luta — e
## deixa o jogador achando que o bicho é burro, que é pior do que ele ser fraco.
const LIMIAR_DE_CURA := 0.72

static func _plano_de_cura(b: TacticsBattle, u: TacticalUnit,
		skill: TacticalSkill) -> Plano:
	## O "meu time" visto de dentro: se `u` é inimigo, os companheiros dele são
	## os inimigos do jogador. Um laço só serve aos dois lados.
	var meu_time := b.vivos(b.inimigos) if not u.is_ally else b.vivos(b.aliados)
	var feridos: Array[TacticalUnit] = []
	for quem: TacticalUnit in meu_time:
		if quem.hp / maxf(1.0, quem.max_hp) <= LIMIAR_DE_CURA:
			feridos.append(quem)
	if feridos.is_empty():
		return null

	var alcance := GridPathfinder.varrer(b.grid, u)
	var destinos: Array[Vector2i] = alcance.paradas.duplicate()
	if not destinos.has(u.cell):
		destinos.append(u.cell)

	var origem := u.cell
	var melhor: Plano = null
	var melhor_nota := 0.0
	for destino: Vector2i in destinos:
		u.cell = destino
		for alvo: TacticalUnit in feridos:
			var d := BattleGrid.distancia(destino, alvo.cell)
			if d < skill.alcance_min or d > skill.alcance_max:
				continue
			## A nota é o BURACO na barra, e não a vida que falta em pontos: um
			## tanque com 400 de vida a 80% teria buraco maior que um frágil a
			## 20%, e o curandeiro socorreria o errado.
			var buraco := 1.0 - alvo.hp / maxf(1.0, alvo.max_hp)
			## Ficar parado desempata: mover para curar expõe o curandeiro sem
			## necessidade quando o alvo já estava ao alcance.
			var nota := buraco * 100.0 + (4.0 if destino == origem else 0.0)
			if nota > melhor_nota:
				melhor_nota = nota
				melhor = Plano.new()
				melhor.destino = destino
				melhor.acao = "habilidade"
				melhor.alvo = alvo.cell
				melhor.habilidade = skill
	u.cell = origem
	return melhor


## Quanto vale terminar o turno neste tile. Simula o ataque a partir dali sem
## rolar dados: usa o dano ESPERADO (chance de acerto vezes dano médio), senão a
## IA ficaria refém da sorte na hora de escolher onde pisar.
static func _avaliar(b: TacticsBattle, u: TacticalUnit, destino: Vector2i,
		alvos: Array, skill: TacticalSkill) -> Dictionary:
	var saida := {
		"nota": 0.0, "acao": "aguardar",
		"alvo": destino, "habilidade": null,
	}

	## A posição precisa ser fingida para as contas de costas e altura saírem
	## certas — elas dependem de onde o atacante está, não de onde ele estava.
	var origem := u.cell
	var facing_antigo := u.facing
	u.cell = destino

	var altura_bonus := float(b.grid.altura(destino)) * PESO_ALTURA
	var melhor := 0.0
	var perto := 9999

	for alvo in alvos:
		var d := BattleGrid.distancia(destino, alvo.cell)
		perto = mini(perto, d)

		## Ataque básico
		if d >= 1 and d <= u.attack_range:
			var nota := _nota_golpe(b, u, alvo, 1.0, false) + PESO_PODER_ATACAR
			if nota > melhor:
				melhor = nota
				saida["acao"] = "atacar"
				saida["alvo"] = alvo.cell
				saida["habilidade"] = null

		## Habilidade
		if skill != null and d >= skill.alcance_min and d <= skill.alcance_max:
			## Habilidade de area tambem e centrada no alvo: mirar no tile vazio ao
			## lado so faria sentido com fogo amigo, que o prototipo nao tem.
			var centro: Vector2i = alvo.cell
			var nota_s := 0.0
			for c in GridPathfinder.area(b.grid, centro, skill.forma, skill.tamanho):
				var atingido := b.grid.ocupante(c)
				if atingido == null or not atingido.is_alive():
					continue
				if atingido.is_ally == u.is_ally:
					continue
				nota_s += _nota_golpe(b, u, atingido, skill.poder, skill.tipo == "magico")
			if nota_s > 0.0:
				nota_s += PESO_PODER_ATACAR
				if nota_s > melhor:
					melhor = nota_s
					saida["acao"] = "habilidade"
					saida["alvo"] = centro
					saida["habilidade"] = skill

	u.cell = origem
	u.facing = facing_antigo

	saida["nota"] = melhor + altura_bonus + float(perto) * PESO_APROXIMAR
	return saida


static func _nota_golpe(b: TacticsBattle, u: TacticalUnit, alvo: TacticalUnit,
		poder: float, magico: bool) -> float:
	## Encara o alvo antes de medir: o bônus de costas depende da direção do
	## golpe, e a IA só fica coerente se medir o que ela realmente vai fazer.
	u.olhar_para(alvo.cell)

	var chance := 1.0 if magico else TacticalCombat.chance_acerto(b.grid, u, alvo)
	var ofensa := u.mat if magico else u.atk
	var defesa := alvo.mdf if magico else alvo.def
	var bruto := maxf(TacticalCombat.DANO_MINIMO, ofensa * poder - defesa * TacticalCombat.PESO_DEFESA)

	var alt := TacticalCombat.vantagem_altura(b.grid, u, alvo)
	bruto *= 1.0 + float(alt) * TacticalCombat.BONUS_ALTURA_DANO

	var orient := TacticalCombat.orientacao(u, alvo)
	if orient == "costas":
		bruto *= 1.0 + TacticalCombat.BONUS_COSTAS_DANO

	var nota := bruto * chance * PESO_DANO
	if orient == "costas":
		nota += PESO_COSTAS
	## Terminar o alvo vale muito mais que arranhar dois: uma unidade a menos é
	## um turno a menos do outro lado, para sempre.
	if bruto >= alvo.hp:
		nota += PESO_MATAR
	return nota
