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
## Esquiva (Tico): a fracao dos golpes fisicos que ele desvia.
const ESQUIVA_DESVIO := 0.15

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
	## Esta conta cobrou MAT/MDF em vez de ATK/DEF.
	##
	## Fica no golpe porque quem mede do lado de fora nao tem como saber: o
	## `elemento` e PROXY e nao a bandeira — golpe fisico com elemento
	## cairia na coluna errada. Entrou em 27/10/2026 porque a divisao da regua
	## de balanco (fisico contra magico) virou base de decisao do cliente, e
	## decisao tomada sobre aproximacao NAO DECLARADA e como um fator de rampa
	## entra na arvore sem ninguem ter decidido.
	var magico: bool = false
	var elemento: String = Elements.FISICO
	var alvo: TacticalUnit = null
	var matou: bool = false
	## Quanto o ATACANTE recupera com este golpe. Sai dos traços Sede
	## (vida) e Rapina (MP); zero para todo mundo mais. Fica no golpe, e
	## não aplicado direto, porque quem manda na ordem das coisas na tela é
	## a cena — e ela precisa mostrar o dano antes de mostrar a devolução.
	var devolve_hp: float = 0.0
	var devolve_mp: float = 0.0
	## Este golpe veio de habilidade que NAO ataca (apoio ou cura).
	##
	## Existe porque a cena precisava distinguir bencao de golpe absorvido, e
	## "dano == 0" nao distingue: os dois chegam com zero. Quem sabe a diferenca
	## e quem escolheu a habilidade, entao o dado vem de la em vez de ser
	## adivinhado aqui.
	var apoio: bool = false
	## O que este golpe PENDUROU no alvo, ou "". E o que a cena mostra no lugar
	## da pose de dano.
	var condicao: String = ""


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
	var chance := clampf(c, ACERTO_MINIMO, ACERTO_MAXIMO)
	## Esquiva (Tico): quinze por cento dos golpes que entrariam, nao entram. Vem
	## DEPOIS do teto e do piso de proposito: se viesse antes, o teto de 0,99 comia
	## o traco inteiro contra quem ataca de cima e pelas costas, que e justamente
	## quando desviar mais importa. So pega golpe fisico porque magia nem rola
	## acerto (`resolver`), e a IA le esta mesma funcao para planejar.
	if alvo.tem_traco(Identidades.ESQUIVA):
		chance *= 1.0 - ESQUIVA_DESVIO
	return chance


static func chance_critico(atacante: TacticalUnit, orient: String) -> float:
	var c := CRITICO_BASE + atacante.luk * CRITICO_POR_SORTE
	## Sorte do Tolo (Lucca): doze pontos fixos, em qualquer ângulo. É o
	## único traço que soma em vez de multiplicar, e isso é de propósito —
	## ele vale para quem NÃO investiu em sorte, que é o ponto da piada.
	if atacante.tem_traco(Identidades.SORTE_DO_TOLO):
		c += 0.12
	## Pelas costas o crítico quase dobra. É a recompensa por manobrar.
	if orient == "costas":
		c *= 1.8
	## O teto sobe para a Sorte do Tolo: com o teto comum, os doze pontos dela
	## batiam nele cedo e o traco deixava de crescer com a sorte. Ate 12/09/2026
	## a Sombra Fiel do Reger dividia este teto; saiu com ele virando mago branco.
	var teto := CRITICO_MAXIMO
	if atacante.tem_traco(Identidades.SORTE_DO_TOLO):
		teto = 0.55
	return clampf(c, 0.0, teto)


## Resolve um golpe ofensivo. `poder` multiplica o ataque (1.0 = golpe básico).
## `magico` troca ATK/DEF por MAT/MDF.
static func resolver(grid: BattleGrid, atacante: TacticalUnit, alvo: TacticalUnit,
		poder: float = 1.0, magico: bool = false, rng: RandomNumberGenerator = null,
		elemento: String = Elements.FISICO) -> Golpe:
	var r := rng if rng != null else _rng_padrao()
	var g := Golpe.new()
	g.alvo = alvo
	## ANTES do retorno por erro: golpe que nao acertou tambem tem tipo, e
	## quem conta por tipo precisa dele para nao perder a tentativa.
	g.magico = magico
	## Aqui morava Brasa Viva, que trocava o elemento do golpe comum do Bradesko.
	## Saiu com o traco em 11/09/2026: elementos ficaram fora do jogo e o traco
	## dele virou Conta Longa, que mexe em alcance e movimento, na ficha.
	var elem := elemento
	g.elemento = elem
	g.fator_elemental = alvo.resistencia_a(elem)
	## Aqui morava Gelo Eterno (Niwa), que cortava metade da resistencia de quem
	## resistia. Saiu em 12/09/2026: sem resistencia no jogo (ADR-015) ele nunca
	## disparava, e o traco dela virou Corte Seguinte, que mora em
	## `TacticsBattle._aplicar`, no abate - e nao aqui, na conta do golpe.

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
	## Vento (Ronin, desde 11/09/2026): atacar de baixo deixa de cobrar preco. O
	## bônus de atacar de CIMA continua valendo — o traço tira a punicao, nao a
	## recompensa, e é o que deixa o Lancer jogar pelo terreno baixo que o resto
	## do grupo evita. Era do Gabideus, e trocou de lugar com o Contragolpe: um
	## tanque de retaliacao com traco de mobilidade e um Lancer com traco de
	## revide estavam, os dois, com o traco do outro.
	if atacante.tem_traco(Identidades.VENTO):
		g.vantagem_altura = maxi(0, g.vantagem_altura)

	## Magia não erra por posição: ela é lançada, não desferida. Manter o acerto
	## garantido evita o pior padrão de RPG tático, que é gastar MP em nada.
	g.acertou = magico or r.randf() < chance_acerto(grid, atacante, alvo)
	if not g.acertou:
		return g

	var ofensa := atacante.mat if magico else atacante.atk
	var defesa := alvo.mdf if magico else alvo.def
	## Muralha (Kobbin): quarenta por cento de defesa a mais enquanto ele
	## NÃO tiver andado neste turno. É uma escolha real todo turno — chegar
	## onde precisa ou valer o dobro onde já está —, e é disso que sai o
	## jeito de jogá-lo.
	if alvo.tem_traco(Identidades.MURALHA) and not alvo.andou:
		defesa *= 1.40
	var bruto := ofensa * poder - defesa * PESO_DEFESA

	bruto *= 1.0 + float(g.vantagem_altura) * BONUS_ALTURA_DANO
	if g.pelas_costas:
		bruto *= 1.0 + BONUS_COSTAS_DANO
	elif g.pelo_flanco:
		bruto *= 1.0 + BONUS_COSTAS_DANO * 0.5

	g.critico = r.randf() < chance_critico(atacante, orient)
	if g.critico:
		bruto *= CRITICO_MULTIPLICADOR

	bruto *= _multiplicador_de_traco(grid, atacante, alvo, magico)
	bruto *= 1.0 + r.randf_range(-VARIACAO, VARIACAO)
	## A resistencia entra por ultimo, sobre o total ja formado. Aplicar antes
	## faria o piso de dano minimo apagar a diferenca entre resistir e nao.
	bruto *= g.fator_elemental
	## E a REDUCAO (Proteção e Barreira, 24/09/2026) entra na mesma fila, pelo
	## mesmo motivo: ela é um corte sobre o dano JÁ FORMADO. Escrita como bônus
	## de defesa, ela cortaria uma fração diferente contra cada inimigo — medido:
	## de ×2,20 a ×5,15 de Guarda para dar os mesmos 50%.
	bruto *= Condicoes.fator_de_reducao(alvo, magico)
	g.dano = maxf(DANO_MINIMO, round(bruto))

	## Sede (Léo) e Rapina (Alan) leem o dano JÁ FORMADO. Calcular sobre o
	## bruto faria a devolução ignorar resistência e defesa, e aí bater em
	## quem resiste renderia tanto quanto bater em quem não resiste.
	if atacante.tem_traco(Identidades.SEDE):
		g.devolve_hp = maxf(1.0, roundf(g.dano * 0.15))
	if atacante.tem_traco(Identidades.RAPINA):
		g.devolve_mp = maxf(1.0, roundf(g.dano * 0.12))
	return g


## Multiplicador de dano vindo dos traços, do atacante e do alvo juntos.
##
## Separado de `resolver` porque são cinco regras independentes e cada uma
## precisa do seu porquê escrito; enfiadas no meio da conta, viravam uma
## sequência de multiplicações sem nome. Devolve 1.0 para quem não tem traço,
## que é quase todo mundo em campo.
static func _multiplicador_de_traco(grid: BattleGrid, atacante: TacticalUnit,
		alvo: TacticalUnit, magico: bool) -> float:
	var m := 1.0

	## Primeiro Sangue (Lu): 25% a mais em quem ainda está inteiro. Ela
	## é quem ABRE a troca, e o traço só rende se ela chegar primeiro.
	if atacante.tem_traco(Identidades.PRIMEIRO_SANGUE) and alvo.hp >= alvo.max_hp:
		m *= 1.25

	## Caçador (Thauan): 30% a mais em quem já está abaixo da metade. O
	## contrário exato da Lu, de propósito — os dois no mesmo grupo
	## cobrem a troca inteira, um no começo e outro no fim.
	if atacante.tem_traco(Identidades.CACADOR) and alvo.hp_ratio() < 0.5:
		m *= 1.30

	## Rocha (Juka): 20% a menos de tudo que for físico. Magia passa
	## inteira, e é essa a fraqueza que impede o traço de ser gratuito.
	if alvo.tem_traco(Identidades.ROCHA) and not magico:
		m *= 0.80

	## Guarda Estendida (MV): 15% a menos para QUEM ESTIVER COLADO NELA.
	##
	## O único traço que age sobre outra pessoa, e por isso o único que
	## muda a formação do grupo inteiro: com ela em campo, andar espalhado
	## passa a custar caro. A própria MV não se cobre — ela protege quem
	## está ao lado, não a si mesma.
	if grid != null and alvo.is_ally:
		for d in BattleGrid.CARDEAIS:
			var vizinho := grid.ocupante(alvo.cell + d)
			if vizinho != null and vizinho.is_alive() \
				and vizinho.tem_traco(Identidades.CANTICO_FIRME):
				m *= 0.85
				break

	return m


## O dano que um golpe DEVE render, sem rolar dado nenhum.
##
## Existe porque a IA precisava saber quanto vale bater em alguém, e até aqui
## ela refazia a conta por fora, com a metade das regras. O que ela ignorava não
## era detalhe: **elemento**. Um inimigo com habilidade de brasa pontuava alto
## contra quem era IMUNE a brasa, gastava o MP e a recarga, e tirava zero. Do
## lado de quem joga isso não se lê como IA fraca — lê-se como jogo quebrado,
## porque o número que aparece na tela é "Imune" e o bicho insiste.
##
## Também ignorava a MURALHA do alvo, o bônus de flanco e os cinco traços de
## `_multiplicador_de_traco`. Duas contas de dano num jogo de dano é uma a mais:
## qualquer regra nova nasce certa numa e errada na outra, e a que fica errada é
## sempre a que ninguém olha.
##
## O que fica de fora é só o que é SORTE: a variação de ±8%, o crítico e o
## teste de acerto. Planejar em cima do valor esperado é o certo — uma IA que
## conta com crítico está apostando, não decidindo.
static func dano_esperado(grid: BattleGrid, atacante: TacticalUnit,
		alvo: TacticalUnit, poder: float = 1.0, magico: bool = false,
		elemento: String = Elements.FISICO) -> float:
	var elem := elemento
	var fator := alvo.resistencia_a(elem)
	if fator <= 0.01:
		return 0.0

	var ofensa := atacante.mat if magico else atacante.atk
	var defesa := alvo.mdf if magico else alvo.def
	if alvo.tem_traco(Identidades.MURALHA) and not alvo.andou:
		defesa *= 1.40
	## A mesma REDUCAO da conta de verdade, aqui na prévia: se as duas
	## discordarem, a IA passa a decidir com um número que a batalha não usa.
	var bruto := (ofensa * poder - defesa * PESO_DEFESA) * Condicoes.fator_de_reducao(alvo, magico)

	var alt := vantagem_altura(grid, atacante, alvo)
	if atacante.tem_traco(Identidades.VENTO):
		alt = maxi(0, alt)
	bruto *= 1.0 + float(alt) * BONUS_ALTURA_DANO

	var orient := orientacao(atacante, alvo)
	if orient == "costas":
		bruto *= 1.0 + BONUS_COSTAS_DANO
	elif orient == "flanco":
		bruto *= 1.0 + BONUS_COSTAS_DANO * 0.5

	bruto *= _multiplicador_de_traco(grid, atacante, alvo, magico)
	bruto *= fator
	return maxf(DANO_MINIMO, round(bruto))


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
## Tira uma fracao da vida ATUAL do alvo. Sem atributo, sem erro e sem critico:
## e a Lich, e o que ela cobra e proporcao, nao forca.
## APOIO PURO: a habilidade não mexe em vida nem em Ânima, e entrega só a
## condição que ela pendura.
##
## Antes, toda guarda do elenco era `tipo "mp"` com poder baixo, e devolvia um
## pingo de Ânima junto — o que fazia doze habilidades fora do Reger curarem
## alguma coisa, ainda que pouca. Um tipo próprio diz a intenção em vez de
## escondê-la num número pequeno.
static func resolver_apoio(alvo: TacticalUnit) -> Golpe:
	var g := Golpe.new()
	g.alvo = alvo
	g.acertou = true
	return g


static func resolver_fracao(alvo: TacticalUnit, fracao: float) -> Golpe:
	var g := Golpe.new()
	g.alvo = alvo
	g.acertou = true
	g.dano = maxf(DANO_MINIMO, floor(alvo.hp * fracao))
	return g


static func resolver_cura_fixa(alvo: TacticalUnit, quanto: float) -> Golpe:
	var g := Golpe.new()
	g.alvo = alvo
	g.acertou = true
	g.cura = maxf(1.0, round(minf(quanto, alvo.max_hp - alvo.hp)))
	return g
