class_name Bestiario
extends RefCounted

## As regras de balanceamento do bestiário: quanto cada inimigo VALE e que
## função ele cumpre em campo.
##
## Existe porque a recompensa estava digitada à mão, e digitada igual. Todo
## inimigo comum dava 12 de EXP, todo elite 23, todo ancestral 38 — a mesma
## recompensa para bichos que custam esforços completamente diferentes de
## derrubar. Medido contra um golpe de referência de nível 8:
##
##   Trapaceiro Comum ......  2 golpes  →  12 EXP
##   Geleiforme Comum ......  3 golpes  →  12 EXP
##   Eco Comum .............  4 golpes  →  12 EXP
##   Guardião de Pedra ..... 11 golpes  →  12 EXP
##
## Cinco vezes e meia o trabalho pelo mesmo pagamento. Não é um número mal
## escolhido: é a ausência de qualquer relação entre esforço e recompensa, que
## é o que faz o jogador aprender a evitar os inimigos interessantes.
##
## Aqui a recompensa é CALCULADA da ficha do próprio bicho, e um teste confere
## que o `.tres` bate com a conta. Assim ninguém pode desafinar a tabela em
## silêncio depois — e um inimigo novo já nasce valendo o que custa.

## --- A régua ------------------------------------------------------------------
##
## Tudo é medido contra um personagem de referência NO NÍVEL DO PRÓPRIO INIMIGO.
## Usa a curva BASE de `BuildLibrary`, sem multiplicador de build, de propósito:
## é uma RÉGUA, não uma simulação. Multiplicar por uma build faria a recompensa
## do bestiário inteiro depender de quem o jogador escolheu levar.
##
## A régua acompanha o nível do bicho, e não um nível fixo, porque senão um
## elite de nível 12 sai valendo um absurdo só por estar acima do medidor.

static func atk_ref(nivel: int) -> float:
	return BuildLibrary.base_de("atk", maxi(1, nivel))


static func mat_ref(nivel: int) -> float:
	return BuildLibrary.base_de("mat", maxi(1, nivel))


static func def_ref(nivel: int) -> float:
	return BuildLibrary.base_de("def", maxi(1, nivel))


static func agi_ref(nivel: int) -> float:
	return BuildLibrary.base_de("agi", maxi(1, nivel))


## --- Esforço e ameaça ---------------------------------------------------------

## Quanto passa da guarda deste inimigo, pela MELHOR das duas vias.
##
## Físico e mágico, e fica o maior. Isso não é folga de conta: o grupo tem cinco
## corpos e escolhe com o que bater, então a dificuldade real de um bicho é a da
## melhor resposta a ele, não a da pior.
##
## Foi isto que revelou o pior número do bestiário. O Guardião de Pedra Elite tem
## 90 de guarda contra um Golpe de referência de 46,8: passam 4 pontos por
## golpe, e derrubá-lo custaria **setenta e oito** ataques físicos. Pela via
## mágica são doze. O bicho não está quebrado — ele é uma parede que se responde
## com magia —, mas nada na tela diz isso, e um grupo montado só no braço
## simplesmente não consegue vencer. O papel `tanque` agora existe para dizer.
static func passa(ed: EnemyData) -> float:
	var fisico := atk_ref(ed.level) - ed.def * TacticalCombat.PESO_DEFESA
	var magico := mat_ref(ed.level) - ed.mdf * TacticalCombat.PESO_DEFESA
	return maxf(TacticalCombat.DANO_MINIMO, maxf(fisico, magico))


## Quanto dano BRUTO é preciso despejar para derrubar este inimigo.
##
## Não é o HP dele: é o HP dividido pela fração do golpe que atravessa a guarda.
## É por isso que a defesa é o atributo que mais encarece um inimigo, e é o que a
## tabela antiga ignorava por completo — todo comum dava 12, do bicho de papel ao
## bloco de pedra.
static func esforco(ed: EnemyData) -> float:
	return ed.mhp * atk_ref(ed.level) / passa(ed)


## Quanto este inimigo tira do grupo por rodada.
##
## A agilidade entra MULTIPLICANDO porque agilidade é frequência: quem age mais
## vezes machuca mais vezes. Sem isso o Trapaceiro — frágil e rápido — sairia
## valendo quase nada, quando na prática é ele quem obriga a mudar de plano.
static func ameaca(ed: EnemyData) -> float:
	var golpe := maxf(ed.atk, ed.mat) - def_ref(ed.level) * TacticalCombat.PESO_DEFESA
	return maxf(1.0, golpe) * maxf(0.25, ed.agi / agi_ref(ed.level))


## Quanto este inimigo pesa numa batalha, somando as duas coisas.
##
## O 6 na ameaça sai de uma conta simples: o grupo tem cinco corpos e o inimigo
## tem um, então uma rodada de dano RECEBIDO vale perto de meia dúzia de rodadas
## de dano dado. Sem esse peso, um bicho que só tem vida valeria o mesmo que um
## que mata alguém, e a decisão de "em quem eu bato primeiro" sumiria da
## recompensa.
const PESO_AMEACA := 6.0


static func peso(ed: EnemyData) -> float:
	return esforco(ed) + ameaca(ed) * PESO_AMEACA


## O divisor que transforma peso em EXP.
##
## Calibrado para o ritmo: com ele o encontro de abertura de Vaelthar (cinco
## bichos) rende cerca de 56 de EXP contra os 120 que o nível 8 cobra para virar
## 9 — **duas a três batalhas por nível** no começo. Mais rápido e a rede se abre
## sozinha sem o jogador escolher nada; mais devagar e os BP nunca chegam.
const DIVISOR_EXP := 24.0

## Chefe vale mais do que a ficha dele diz. Um chefe é o fim de um trecho, e o
## jogador precisa sentir que a subida veio dali — não do caminho até lá.
const BONUS_CHEFE := 1.6


static func exp_de(ed: EnemyData) -> int:
	var bruto := peso(ed) / DIVISOR_EXP
	if ed.is_boss:
		bruto *= BONUS_CHEFE
	if papel_de(ed) == RARO:
		bruto *= BONUS_RARO
	return maxi(1, int(round(bruto)))


## --- MP: o defeito que deixou oito habilidades mortas -------------------------
##
## Toda família do bestiário tem uma habilidade desenhada em `TacticalSkillbook`,
## e todas custam MP (de 5 a 14). Todo inimigo tinha `mmp = 0`. Como
## `TacticsBattle.pode_usar` recusa quem não tem MP, **nenhum inimigo do jogo
## jamais usou a habilidade dele** — oito truques desenhados, nenhum disparado
## uma vez em nenhuma batalha. Nada acusava: a IA caía no ataque básico, calada.
##
## A conta aqui dá MP para TRÊS usos. Três é escolha de desenho: o bicho mostra o
## truque, repete, e depois vira um inimigo comum. Um que pudesse conjurar a
## batalha inteira não teria arco nenhum, e aguentar os primeiros turnos não
## valeria nada.
const USOS_DE_HABILIDADE := 3


## A habilidade que este bicho realmente leva para o campo: a do PAPEL
## quando existe uma, senão a da família.
##
## O papel ganha do sangue: um Eco que cura é um curandeiro antes de ser um
## Eco. Se fosse ao contrário, criar um suporte exigiria uma família nova só
## para ele, e o bestiario cresceria por fora em vez de por dentro.
static func habilidade_de(ed: EnemyData) -> TacticalSkill:
	var propria := TacticalSkillbook.do_inimigo(ed.enemy_name)
	if propria != null:
		return propria
	var s := TacticalSkillbook.do_papel(papel_de(ed))
	return s if s != null else TacticalSkillbook.da_familia(ed.family)


## --- Item na mao do bicho (cliente, 23/09/2026) ------------------------------
##
## A ADR-018 dizia "so o Reger cura". Em 23/09 o cliente reabriu isso para ITEM:
## pode haver item que cura HP, e qualquer um pode usar — heroi ou inimigo —,
## DESDE QUE SEJA PLAUSIVEL. "Golem de pedra nao usa item; mago inimigo usa."
##
## A resposta e da FICHA (`EnemyData.usa_item`), e nao de uma lista aqui dentro:
## uma lista em codigo e o lugar onde o bicho novo nasce sem resposta e ninguem
## percebe. A suite cobra que todo bicho responda, e que a familia inteira
## responda igual — corpo e da familia, nao do individuo.
const RESPOSTA_SIM := "sim"
const RESPOSTA_NAO := "nao"


static func usa_item(ed: EnemyData) -> bool:
	return ed != null and ed.usa_item == RESPOSTA_SIM


static func respondeu_sobre_item(ed: EnemyData) -> bool:
	return ed != null and ed.usa_item in [RESPOSTA_SIM, RESPOSTA_NAO]


## O que cada familia LEVA na bolsa, por id de `Inventory.CATALOGO`.
##
## Cada familia leva o frasco que combina com o que ela e: quem veio do mar leva
## comida, quem vive de estrada leva erva, e o chefe afogado leva o balsamo caro
## que o jogador ainda nao comprou. So aparecem aqui as SEIS familias que a
## ficha diz que usam item — as outras dezoito nao tem linha nenhuma.
##
## QUANTOS frascos nao esta escrito aqui: sai do PAPEL, em `itens_de` — um para
## o bicho comum, dois para mini-chefe e chefe. Repetir a quantidade por familia
## faria a mesma regra viver em seis lugares.
const ITENS_DO_BICHO := {
	"Afogados": ["provisao"],
	"Coroa Afogada": ["balsamo_de_aurethis"],
	"Contramestre": ["erva_vaelthar"],
	"Ossada": ["erva_vaelthar"],
	"Salteadores da Enseada": ["erva_vaelthar"],
	"Trapaceiros das Sombras": ["erva_vaelthar"],
	## O Vigia de Bronze (02/10/2026) e a SETIMA, e entrou por obrigacao da ficha
	## e nao por escolha de sabor: das quatro linhagens novas do fim do jogo, ele
	## e a unica com mao e cabeca, logo `usa_item = "sim"` — e o teste cobra que
	## toda familia que usa item carregue alguma coisa. Erva, e nao balsamo: o
	## balsamo e o frasco caro que o jogador ainda nao comprou, e continua
	## reservado ao chefe afogado.
	"Vigia de Bronze": ["erva_vaelthar"],
}

## Quantos frascos o bicho leva, pelo papel dele. Chefe e mini-chefe levam dois:
## sao encontros longos, e um frasco so seria um suspiro no meio de vinte turnos.
const FRASCOS_DO_PAPEL := 1
const FRASCOS_DE_CHEFE := 2


## O que ESTE bicho leva para o campo. Vazio para quem nao usa item, mesmo que
## a familia dele apareca na tabela: a plausibilidade manda.
## `tabela` existe para o TESTE: a de verdade nasce vazia (os numeros esperam o
## cliente), e com ela vazia a regra "quem nao usa item nao leva item" passaria
## sem nunca ser exercida — o valor neutro que engana. O jogo nunca passa este
## argumento.
static func itens_de(ed: EnemyData, tabela: Dictionary = ITENS_DO_BICHO) -> Array[String]:
	var saida: Array[String] = []
	if not usa_item(ed) or not tabela.has(ed.family):
		return saida
	var quantos := FRASCOS_DE_CHEFE if papel_de(ed) in [MINI_CHEFE, CHEFE] else FRASCOS_DO_PAPEL
	for id: Variant in tabela[ed.family]:
		if not Inventory.CATALOGO.has(String(id)):
			continue
		for _i in range(quantos):
			saida.append(String(id))
	return saida


## --- Os degraus de uma familia -----------------------------------------------
##
## Cliente, 22/09/2026 (faixas de evolucao): a mesma criatura aparece em tres
## degraus — Comum, Elite e Ancestral —, e cada um tem de PARECER o degrau
## seguinte, e nao tres fichas com o mesmo nome. O degrau sai do nome, que e
## como o bestiario ja se organiza.
##
## O prefixo DEGRAU_ nao e enfeite: "comum" tambem e nome de PAPEL, logo abaixo,
## e uma constante COMUM solta aqui colidia com a de la e derrubava o arquivo
## inteiro — e, com ele, todas as suites.
const DEGRAU_COMUM := "comum"
const DEGRAU_ELITE := "elite"
const DEGRAU_ANCESTRAL := "ancestral"


static func degrau_de(ed: EnemyData) -> String:
	if ed == null:
		return DEGRAU_COMUM
	var n := ed.enemy_name.to_lower()
	if n.ends_with("elite"):
		return DEGRAU_ELITE
	if n.contains("ancestral"):
		return DEGRAU_ANCESTRAL
	return DEGRAU_COMUM


## O que o ELITE ganha alem da ficha maior: uma MAGIA.
##
## O degrau do meio era o unico sem nada proprio — mesma habilidade do Comum,
## numeros maiores. Quem tem papel magico, suporte ou tanque ja recebia magia
## pelo papel; o Elite de papel comum ou rapido nao recebia nada, e a evolucao
## da familia parava de ser visivel exatamente no meio dela.
const MAGIA_DO_ELITE := "estouro_arcano"


## Todas as habilidades do bicho: a do PAPEL, se houver, mais as da família.
##
## O suporte mantém a do papel na frente — um Eco que cura tem de curar antes
## de tudo, senão o papel volta a ser etiqueta na ficha.
static func habilidades_de(ed: EnemyData) -> Array[TacticalSkill]:
	var saida: Array[TacticalSkill] = []
	## A própria vem na frente de tudo: ela é o que separa este bicho dos irmãos
	## de ficha igual.
	var propria := TacticalSkillbook.do_inimigo(ed.enemy_name)
	if propria != null:
		saida.append(propria)
	var p := TacticalSkillbook.do_papel(papel_de(ed))
	if p != null:
		saida.append(p)
	for s: TacticalSkill in TacticalSkillbook.todas_da_familia(ed.family):
		saida.append(s)
	## E as magias do papel por último: elas ampliam o repertório, não substituem
	## o que o bicho já era.
	var ids := {}
	for s: TacticalSkill in TacticalSkillbook.magias_do_papel(papel_de(ed)):
		saida.append(s)
		ids[s.id] = true
	## O degrau ELITE conjura, mesmo quando o papel dele nao conjura nada. Ver
	## `degrau_de` para o porque.
	if degrau_de(ed) == DEGRAU_ELITE and ids.is_empty():
		var extra := TacticalSkillbook.magia(MAGIA_DO_ELITE)
		if extra != null:
			saida.append(extra)
	return saida


## MP dimensionado pela habilidade MAIS CARA, e não pela primeira.
##
## Com duas habilidades por família isso passou a importar: dimensionar pela
## barata deixaria a cara inalcançável, e o bicho carregaria um truque que
## nunca poderia usar — que é pior do que não ter.
static func mp_de(ed: EnemyData) -> float:
	var caro := 0.0
	for s: TacticalSkill in habilidades_de(ed):
		caro = maxf(caro, s.custo_mp)
	if caro <= 0.0:
		return 0.0
	return ceilf(caro * float(USOS_DE_HABILIDADE))


## --- Papéis -------------------------------------------------------------------
##
## A função que o bicho cumpre no campo, e não o que ele é. Serve a duas coisas:
## a tela dizer ao jogador com o que ele está lidando, e a suíte de balanço poder
## cobrar de cada papel o que aquele papel promete — tanque tem de ser duro,
## rápido tem de chegar antes, mágico tem de ferir pela magia.
const COMUM := "comum"
const RAPIDO := "rapido"
const TANQUE := "tanque"
const MAGICO := "magico"
const SUPORTE := "suporte"
const RARO := "raro"
const MINI_CHEFE := "mini_chefe"
const CHEFE := "chefe"

const PAPEIS := [COMUM, RAPIDO, TANQUE, MAGICO, SUPORTE, RARO, MINI_CHEFE, CHEFE]

## O raro paga muito e dura pouco: é o encontro que recompensa reconhecer o bicho
## e concentrar fogo nele antes que a batalha acabe sozinha.
const BONUS_RARO := 8.0

const NOMES := {
	COMUM: "Comum", RAPIDO: "Rápido", TANQUE: "Tanque", MAGICO: "Mágico",
	SUPORTE: "Suporte", RARO: "Raro", MINI_CHEFE: "Mini-chefe", CHEFE: "Chefe",
}

## O que cada papel PROMETE. É isto que a suíte de balanço cobra — sem uma
## promessa escrita, "está balanceado" vira opinião.
const PROMESSAS := {
	TANQUE: "aguenta pelo menos o dobro de golpes do comum da mesma leva",
	RAPIDO: "anda ou age antes do comum da mesma leva",
	MAGICO: "fere mais pelo Dom que pelo Golpe",
	SUPORTE: "não ganha a luta sozinho: cura os outros e bate pouco",
	RARO: "cai rápido e paga muito",
	CHEFE: "sozinho, é páreo para o grupo inteiro",
}


static func papel_de(ed: EnemyData) -> String:
	var p := String(ed.papel)
	if PAPEIS.has(p):
		return p
	## ESTE RAMO PEGA PAPEL ESCRITO COM VALOR QUE NÃO EXISTE, e só isso.
	##
	## A versão anterior desta nota dizia "o bestiário inteiro tem papel escrito,
	## então um vazio aqui é `.tres` desatualizado". Não tem, e não precisa: das
	## 83 fichas, 18 não trazem a linha `papel`, porque `papel` é `@export` com
	## valor inicial `"comum"` (`EnemyData.gd:46`) e o Godot omite do `.tres` todo
	## campo igual ao padrão do recurso. Nessas 18, `ed.papel` não é vazio — é a
	## string `"comum"`, que está no `PAPEIS`, e o `if` de cima devolve antes de
	## chegar aqui. Ausência da chave é o padrão escrito de outra forma.
	##
	## Medido em 30/10/2026, e o zero tem controle positivo: corrida da
	## `BalancoTests` com a árvore limpa imprime ZERO destes avisos; plantando
	## `papel = "bobagem"` numa ficha, ela imprime o aviso com o nome dela. A nota
	## velha fez alguém (eu) afirmar que 18 fichas estavam desatualizadas, e o que
	## estava desatualizado era a nota.
	push_warning("Bestiario: papel ausente ou desconhecido em '%s' ('%s')" % [
		ed.enemy_name, p])
	return COMUM


static func nome_do_papel(papel: String) -> String:
	return String(NOMES.get(papel, papel))


## Quantos golpes de referência este inimigo aguenta. É o número em que a suíte
## de balanço fala, porque é o número que o jogador sente.
static func golpes_para_cair(ed: EnemyData) -> int:
	return maxi(1, int(ceil(ed.mhp / passa(ed))))
