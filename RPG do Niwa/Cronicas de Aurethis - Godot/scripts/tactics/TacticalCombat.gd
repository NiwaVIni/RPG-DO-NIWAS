class_name TacticalCombat
extends RefCounted

## As contas de um golpe. Isolado em estático de propósito: dá para testar todas
## as regras sem grade, sem cena e sem janela.
##
## A ideia de design: posição tem que valer tanto quanto atributo. Por isso o
## terreno alto e o ataque pelas costas mexem em acerto E em dano — é o que
## transforma "andar até lá" numa decisão em vez de um trâmite.

## Chance base de acertar antes de qualquer modificador.
const ACERTO_BASE := 0.90
const ACERTO_MINIMO := 0.35
const ACERTO_MAXIMO := 0.99

## Cada degrau de vantagem de altura. Vale nos dois sentidos: atacar de baixo
## para cima é pior na mesma medida.
const BONUS_ALTURA_ACERTO := 0.06
const BONUS_ALTURA_DANO := 0.08
## Teto para não virar exploit numa arena de 3 degraus.
const ALTURA_MAXIMA_CONTADA := 2

## Pelas costas. Pelo flanco vale metade.
const BONUS_COSTAS_ACERTO := 0.12
const BONUS_COSTAS_DANO := 0.30

const CRITICO_BASE := 0.04
const CRITICO_POR_SORTE := 0.004
const CRITICO_MAXIMO := 0.35
const CRITICO_MULTIPLICADOR := 1.6

## O quanto a defesa corta do ataque. Abaixo de 1.0 para o dano nunca zerar
## contra alvos muito defensivos — chatice clássica de RPG tático.
const PESO_DEFESA := 0.6
const DANO_MINIMO := 1.0

const VARIACAO := 0.08


## Resultado de um golpe, já resolvido. A cena lê isto para animar.
class Golpe extends RefCounted:
	var acertou: bool = false
	var critico: bool = false
	var pelas_costas: bool = false
	var pelo_flanco: bool = false
	var vantagem_altura: int = 0
	var dano: float = 0.0
	var cura: float = 0.0
	## Restauracao de MP, usada pelos itens de essencia.
	var mp: float = 0.0
	## Multiplicador de resistencia aplicado. 1.0 = neutro, 0.0 = imune.
	var fator_elemental: float = 1.0
	var elemento: String = Elements.FISICO
	var alvo: TacticalUnit = null
	var matou: bool = false


## -1 = alvo está de costas para quem ataca (o pior caso para o alvo).
## Compara a direção do golpe com a direção que o alvo encara.
static func orientacao(atacante: TacticalUnit, alvo: TacticalUnit) -> String:
	var vinda := alvo.cell - atacante.cell
	if vinda == Vector2i.ZERO:
		return "frente"
	## Direção dominante do golpe, na mesma métrica cardeal do `facing`.
	var golpe := Vector2i(signi(vinda.x), 0) if absi(vinda.x) >= absi(vinda.y) else Vector2i(0, signi(vinda.y))
	if golpe == alvo.facing:
		return "costas"
	if golpe == -alvo.facing:
		return "frente"
	return "flanco"


## Degraus de vantagem do atacante, já limitados.
static func vantagem_altura(grid: BattleGrid, atacante: TacticalUnit, alvo: TacticalUnit) -> int:
	var d := grid.altura(atacante.cell) - grid.altura(alvo.cell)
	return clampi(d, -ALTURA_MAXIMA_CONTADA, ALTURA_MAXIMA_CONTADA)


static func chance_acerto(grid: BattleGrid, atacante: TacticalUnit, alvo: TacticalUnit) -> float:
	var c := ACERTO_BASE
	c += (atacante.agi - alvo.agi) * 0.008
	c += float(vantagem_altura(grid, atacante, alvo)) * BONUS_ALTURA_ACERTO
	match orientacao(atacante, alvo):
		"costas":
			c += BONUS_COSTAS_ACERTO
		"flanco":
			c += BONUS_COSTAS_ACERTO * 0.5
	return clampf(c, ACERTO_MINIMO, ACERTO_MAXIMO)


static func chance_critico(atacante: TacticalUnit, orient: String) -> float:
	var c := CRITICO_BASE + atacante.luk * CRITICO_POR_SORTE
	## Pelas costas o crítico quase dobra. É a recompensa por manobrar.
	if orient == "costas":
		c *= 1.8
	return clampf(c, 0.0, CRITICO_MAXIMO)


## Resolve um golpe ofensivo. `poder` multiplica o ataque (1.0 = golpe básico).
## `magico` troca ATK/DEF por MAT/MDF.
static func resolver(grid: BattleGrid, atacante: TacticalUnit, alvo: TacticalUnit,
		poder: float = 1.0, magico: bool = false, rng: RandomNumberGenerator = null,
		elemento: String = Elements.FISICO) -> Golpe:
	var r := rng if rng != null else _rng_padrao()
	var g := Golpe.new()
	g.alvo = alvo
	g.elemento = elemento
	g.fator_elemental = alvo.resistencia_a(elemento)

	## Imunidade corta antes de qualquer conta: nao ha por que rolar acerto para
	## um golpe que nao pode machucar. O golpe ainda "acerta" para a cena poder
	## mostrar a etiqueta de Imune, que e a informacao que interessa.
	if g.fator_elemental <= 0.01:
		g.acertou = true
		g.dano = 0.0
		return g

	var orient := orientacao(atacante, alvo)
	g.pelas_costas = orient == "costas"
	g.pelo_flanco = orient == "flanco"
	g.vantagem_altura = vantagem_altura(grid, atacante, alvo)

	## Magia não erra por posição: ela é lançada, não desferida. Manter o acerto
	## garantido evita o pior padrão de RPG tático, que é gastar MP em nada.
	g.acertou = magico or r.randf() < chance_acerto(grid, atacante, alvo)
	if not g.acertou:
		return g

	var ofensa := atacante.mat if magico else atacante.atk
	var defesa := alvo.mdf if magico else alvo.def
	var bruto := ofensa * poder - defesa * PESO_DEFESA

	bruto *= 1.0 + float(g.vantagem_altura) * BONUS_ALTURA_DANO
	if g.pelas_costas:
		bruto *= 1.0 + BONUS_COSTAS_DANO
	elif g.pelo_flanco:
		bruto *= 1.0 + BONUS_COSTAS_DANO * 0.5

	g.critico = r.randf() < chance_critico(atacante, orient)
	if g.critico:
		bruto *= CRITICO_MULTIPLICADOR

	bruto *= 1.0 + r.randf_range(-VARIACAO, VARIACAO)
	## A resistencia entra por ultimo, sobre o total ja formado. Aplicar antes
	## faria o piso de dano minimo apagar a diferenca entre resistir e nao.
	bruto *= g.fator_elemental
	g.dano = maxf(DANO_MINIMO, round(bruto))
	return g


## Cura escala com MAT para o Clérigo continuar ganhando com nível.
static func resolver_cura(lancador: TacticalUnit, alvo: TacticalUnit, poder: float,
		rng: RandomNumberGenerator = null) -> Golpe:
	var r := rng if rng != null else _rng_padrao()
	var g := Golpe.new()
	g.alvo = alvo
	g.acertou = true
	var bruto := lancador.mat * poder
	bruto *= 1.0 + r.randf_range(-VARIACAO * 0.5, VARIACAO * 0.5)
	g.cura = maxf(1.0, round(bruto))
	return g


static func _rng_padrao() -> RandomNumberGenerator:
	var r := RandomNumberGenerator.new()
	r.randomize()
	return r


## Dano de valor FIXO, usado pelos itens. Nao escala com atributo de proposito:
## uma pedra explode igual na mao de qualquer um, e e isso que faz dela uma
## saida de emergencia para quem nao tem poder de ataque.
static func resolver_fixo(alvo: TacticalUnit, quanto: float, elemento: String,
		rng: RandomNumberGenerator = null) -> Golpe:
	var r := rng if rng != null else _rng_padrao()
	var g := Golpe.new()
	g.alvo = alvo
	g.acertou = true
	g.elemento = elemento
	g.fator_elemental = alvo.resistencia_a(elemento)
	if g.fator_elemental <= 0.01:
		g.dano = 0.0
		return g
	var bruto := quanto * g.fator_elemental * (1.0 + r.randf_range(-VARIACAO, VARIACAO))
	g.dano = maxf(DANO_MINIMO, round(bruto))
	return g


## Restauracao de MP. Devolvida como Golpe para a cena tratar todo resultado de
## acao pelo mesmo caminho.
static func resolver_mp(alvo: TacticalUnit, quanto: float) -> Golpe:
	var g := Golpe.new()
	g.alvo = alvo
	g.acertou = true
	g.mp = minf(quanto, alvo.max_mp - alvo.mp)
	return g


## Cura de valor fixo (itens), sem escalar com MAT.
static func resolver_cura_fixa(alvo: TacticalUnit, quanto: float) -> Golpe:
	var g := Golpe.new()
	g.alvo = alvo
	g.acertou = true
	g.cura = maxf(1.0, round(minf(quanto, alvo.max_hp - alvo.hp)))
	return g
