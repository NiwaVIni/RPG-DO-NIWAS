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

## INSTRUMENTO DE MEDIDA DO ITEM 6.6 — conta quantas triplas
## (tile de destino x alvo x habilidade) esta IA AVALIA de verdade.
##
## POR QUE EXISTE: o rabo de tempo de quadro (1 em 10 ao dobro do orcamento)
## era atribuido a esta funcao sem ninguem ter medido. A cronometragem ja
## absolveu a `decidir` (p95 de 2,8 a 5,3 ms, ZERO estouros em 1.921
## chamadas). Esta contagem responde a outra metade: se o custo que existe e
## LARGURA DE BUSCA ou outra coisa. Tempo diz se custa; isto diz do que.
##
## POR QUE AQUI DENTRO E NAO NA BANCADA: contar de fora seria refazer a conta
## do laco, e conta refeita e PROXY — um proxy ja fabricou nesta casa uma
## assimetria que chegou a ser publicada. E uma copia da regra envelhece
## sozinha ate concordar consigo mesma e discordar do jogo.
##
## FICA INERTE: `-1` quer dizer NINGUEM MEDIU. Zero seria contagem plausivel,
## e valor inicial que parece medida e o disfarce que nenhuma revisao desfaz.
## So conta se alguem zerar de proposito. `BalancoTests` cobra que o valor em
## repouso seja -1, porque instrumentacao esquecida LIGADA num pacote e
## classico e um contador contando nao faz barulho nenhum.
##
## CONDICAO DE SAIDA, escrita aqui porque regra sobre um artefato mora no
## artefato: estas linhas saem quando o item 6.6 fechar com causa achada e o
## numero de triplas nao estiver mais citado em nenhum documento. Enquanto o
## numero estiver no `Falta-Para-o-Beta.md`, o instrumento que o mediu fica,
## senao o numero publicado deixa de ter como ser conferido.
static var triplas_avaliadas: int = -1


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

## Quanto pesa parar num tile que o outro lado alcança. O número é cobrado
## inteiro quando o perigo daquele tile empata com a vida que resta — ou seja,
## quando parar ali é morrer no turno seguinte.
##
## 45 contra os 100 de PESO_PODER_ATACAR, e a proporção é a regra de design:
## atacar continua ganhando de recuar em quase toda situação. Um inimigo que
## foge sempre que apanha é pior de enfrentar que um inimigo burro, porque
## transforma cada luta em perseguição. O que este peso compra é só o caso
## extremo: quem está a um golpe de cair para de se enfiar no meio de quatro.
const PESO_AMEACA := -45.0

## Quanto pesa, para a IA, o alvo estar PROVOCANDO.
##
## É somado por alvo, e o número foi escolhido contra os dois vizinhos dele:
## acima de `PESO_COSTAS` (12) para ganhar de um flanco bom, e ABAIXO de
## `PESO_MATAR` (60) de propósito. Provocação que fizesse o inimigo ignorar um
## abate garantido para bater no muro não leria como raiva, leria como burrice —
## e o jogador aprenderia a usar o Léo para proteger quem está a um golpe de
## morrer, que é o contrário de segurar dano.
const PESO_PROVOCADO := 35.0

## Quanto pesa o alvo já estar FERIDO. Multiplicado pela fração de vida que
## falta, somado por alvo: a 90% de vida vale 2, a 30% vale 14.
##
## É o que faz dois inimigos que alcançam o mesmo herói baterem nele em vez de
## um em cada — o cabeçalho de `_prova_escalonamento` já dizia, por escrito, que
## a IA "foca alvo" pior que gente.
##
## O GATILHO É A VIDA QUE FALTA, e não "levou dano nesta rodada". O motor não
## guarda a segunda coisa, e inventá-la pediria campo novo em `TacticalUnit`.
## Mas a escolha é melhor que o contorno: fração não precisa ser APAGADA. Curou,
## o bônus cai sozinho; encheu, zera. Uma marca de rodada que alguém esquecesse
## de limpar empilharia o bando no primeiro herói que apanhou, para sempre — a
## versão injusta chegando pela porta da implementação em vez da do design.
##
## 20, e a proporção é a regra: ABAIXO de `PESO_PROVOCADO` (35) de propósito.
## O jogador tem de poder PUXAR o foco — gritar com o Léo tira o bando de cima
## do ferido. Foco acima de provocação seria concentração sem resposta na tela,
## e o cabeçalho do arquivo chama isso de injusto, não de difícil. Abaixo de
## `PESO_MATAR` (60) pela mesma razão que a provocação: terminar alguém continua
## valendo mais que insistir no mais machucado.
##
## Contínuo e não degrau: a 90% de vida o bônus é quase nada. Sem isso, um
## arranhão transformaria o herói em alvo marcado, que é o que se quis evitar.
## EFEITO MEDIDO ABAIXO DA RESOLUCAO DA BANCADA (09/10/2026).
##
## `_prova_foco_ferido.gd`, 10 sementes, grupo entrando ferido nos tres trechos,
## contrato de movimento da cena: a diferenca entre este peso e zero chega a
## **+0,10 queda de 5**, contra um piso de ruido da propria regua de **0,30**
## (medido trocando as dez sementes). **A bancada nao enxerga o efeito.**
##
## Fica por LEGIBILIDADE, e nao por numero: o bando fechar em quem esta ferido e
## leitura que o jogador faz. O que sustenta o comportamento sao duas asserções
## em `TacticsTests`, verificadas por reversao — alvo com menos vida e preferido,
## e a provocacao ganha do foco. Elas afirmam o comportamento na situacao em que
## ele existe; a media da bancada dilui essa situacao ate ela desaparecer.
##
## **Duas coisas que NAO se deve fazer com esta constante**, e sao as duas
## tentacoes de quem abrir o arquivo e achar um peso sem efeito demonstrado:
##   APAGAR — as duas asserções reprovam, e o comportamento tem valor de leitura.
##   SUBIR ATE O NUMERO MEXER — a 400 a vida do grupo cai 7 pontos e o relatorio
##   fica apresentavel, mas 400 quebra a proporcao contra PESO_PROVOCADO (35) e o
##   jogador perde o direito de puxar o foco com o Leo. Afinar dificuldade aqui e
##   afinar no lugar errado: a razao cura/dano e x1,86 a x2,88, e e la que mora.
##
## Hipotese da inercia, nao medida: `PESO_MATAR` (60) ja dispara no heroi a 10%
## de vida, entao o foco chegaria tarde, na faixa que o abate ja cobre.
const PESO_FOCO := 20.0

## NAO SE AGLOMERAR: cada companheiro colado custa nota ao tile (09/10/2026).
##
## **Negativo e pequeno de proposito: isto e desempate, nao estrategia.** Seis
## pontos nao viram nada sozinhos — um golpe vale 39 a 51 nesta bancada. Eles
## decidem entre dois tiles que atacam o mesmo alvo pelo mesmo dano, e e so para
## isso que servem. Se fosse grande, o bando passaria o turno se espalhando em
## vez de brigar, que e a burrice oposta e mais visivel.
##
## **E so conta quando o outro lado tem area PRONTA PARA USAR.** Espalhar-se
## contra quem nao tem magia de area e superstiçao: custa posiçao e nao compra
## nada. "Tem no kit" nao basta — a pergunta e se da para lancar agora, e quem
## responde isso e `TacticsBattle.pode_usar`, que filtra as tres condicoes
## (existir, ter MP, nao estar em recarga). Eu conferi isso antes de usar a
## funcao, em vez de supor: se ela nao filtrasse MP e recarga, o bando se
## espalharia contra uma magia que o inimigo nao pode pagar.
##
## **A vizinhanca contada e `losango` de raio 1** — distancia de Manhattan 1 — e
## nao os oito vizinhos. E a forma que as magias de area deste bestiario de fato
## usam: `Esporo`, `Bafo` e `Estouro Arcano` sao todas `losango` tam 1, medido
## ficha por ficha. Contar a diagonal penalizaria uma posiçao que nenhuma area do
## jogo alcanca.
## **O LIMITE DA REGUA, escrito junto do numero e nao depois dele:** este termo
## so liga quando o outro lado tem area pronta para pagar. Na bancada, quem joga
## o grupo e a mesma IA, e ela pode quase nunca chegar nessa condiçao. No jogo e
## o cliente que **escolhe** quando ter area pronta. Entao a visibilidade deste
## comportamento depende do kit de quem joga, e a bancada nao representa quem
## joga — ele pode valer bem mais em partida real do que em qualquer numero que a
## gente produza, e o contrario tambem.
## FRACAO e nao pontos, e o nome mudou porque a coisa mudou (09/10/2026).
##
## A primeira versao era `PESO_AGLOMERAR := -6.0`, pontos fixos, e a bancada
## reprovou-a: no trecho I a luta ficou **50% mais longa** (16,8 para 25,2
## rodadas, nove vezes o piso de ruido) enquanto no VII o termo era desempate
## como eu queria.
##
## A causa e do meu desenho: `_nota_golpe` devolve dano **absoluto**, e o dano do
## jogo triplica na campanha — 9,7 por turno de bicho no trecho I contra 25,1 no
## VII. Seis pontos fixos sao fatia grande onde o dano e pequeno e fatia pequena
## onde e grande, ou seja **o desempate mordia mais onde havia menos o que
## desempatar**. E 25 rodadas na primeira masmorra nao e legibilidade, e enfado:
## derrota o proprio motivo do comportamento.
##
## Agora e fraçao da **AMEACA daquele tile** — o dano esperado que cai ali, que
## `_mapa_de_ameaca` ja calcula —, e nao do ataque que o tile rende. Doze por
## cento por companheiro colado, com teto de trinta e cinco por cento.
##
## **Por que a ameaca e nao o ataque, e isto responde a pergunta certa:** a
## primeira versao desta correçao usava o valor de ataque do tile, e aí o tile que
## **nao alcança ninguem** pagaria zero — ou seja, amontoar sairia de graça
## exatamente na aproximaçao, que e a rodada em que o bando mais se amontoa. Isso
## anularia metade do comportamento.
##
## A ameaca nao tem esse furo e diz a coisa certa: **quanto mais perigoso o tile,
## mais importa nao estar colado nele.** Ela existe na aproximaçao, porque magia
## de area alcança 2 a 4 casas; ela escala com o trecho, porque e dano; e ela e
## zero quando nada alcança aquele tile — e aí amontoar e de fato inofensivo, que
## e a resposta correta e nao um furo.
const FRACAO_AGLOMERAR := 0.12
const TETO_AGLOMERAR := 0.35

## --- O segundo ato do chefe --------------------------------------------------
##
## Cliente, 22/09/2026: abaixo de METADE da vida o chefe muda de padrão. Acima
## disso ele é o que sempre foi — bate em quem mais rende. Ferido, ele passa a
## caçar quem cura o outro lado e a fechar a própria guarda.
##
## É a peça que dá dois atos ao encontro sem pedir nada de novo ao motor: a IA
## já escolhe alvo por nota, e isto é mais uma parcela na mesma conta. Sem ela,
## um chefe com o dobro de vida é só o mesmo turno repetido mais vezes.
##
## 55 fica ACIMA de `PESO_MATAR` (60) por pouco? Não: fica abaixo. Terminar
## alguém continua valendo mais que perseguir o curandeiro — um chefe que
## ignorasse um herói prestes a cair para correr atrás do Reger jogaria pior, e
## o jogador sentiria isso como burrice, não como mudança de padrão.
const PESO_CHEFE_CACA_CURA := 55.0
## O quanto ele passa a valorizar erguer guarda quando está ferido. Somado ao
## proveito do apoio, faz o turno de defesa ganhar do ataque medíocre — e só
## dele: bicho comum ferido continua atacando.
const PESO_CHEFE_FECHA_GUARDA := 70.0
## Abaixo de que fração da vida o segundo padrão entra.
const CHEFE_FERIDO := 0.5


## Este é um CHEFE em segundo ato? Sai da ficha do bestiário (`is_boss`), e não
## de uma lista de nomes: chefe novo já nasce com os dois padrões.
static func chefe_ferido(u: TacticalUnit) -> bool:
	if u == null or u.is_ally or not (u.source is EnemyData):
		return false
	if not (u.source as EnemyData).is_boss:
		return false
	return u.max_hp > 0.0 and u.hp < u.max_hp * CHEFE_FERIDO


## Este alvo é quem levanta os outros? Sai do KIT dele, e não do nome: quem
## carrega cura é quem desfaz o trabalho do chefe, seja quem for.
static func cura_o_time(alvo: TacticalUnit) -> bool:
	if alvo == null:
		return false
	for s: TacticalSkill in alvo.skills:
		if s.tipo == "cura":
			return true
	return false


## ANDA A UNIDADE PELA VIA DA IA, e perde a Muralha ao andar.
##
## Devolve a rota andada, ou vazia quando nao havia caminho — quem chama decide
## o que fazer com ela (a cena anima, as bancadas ignoram).
##
## POR QUE ISTO EXISTE, 10/10/2026. `TacticsBattle.mover_para` e a via do
## JOGADOR: exige `pode_mover()` e que o destino esteja em `alcance.paradas`, e
## **recusa calada no turno da IA**. Por isso a cena move com `grid.colocar`
## direto. So que `mover_para` tambem e o **unico lugar do projeto que escrevia
## `andou`** (`TacticsBattle:376`), e `andou` e o que a MURALHA le
## (`TacticalCombat:188` e `:294`, +40% de defesa enquanto a unidade nao andou).
##
## Consequencia do que faltava: **unidade movida pela IA atravessava o tabuleiro
## inteiro e mantinha os +40%.** E pior que um bonus a mais — `_desconto_de_ficar`
## desconta o perigo "se ela ficar parada" mexendo em `andou`, ou seja a IA pagava
## um preco imaginario por ficar parada e decidia ficar parada mais vezes do que
## devia. O defeito era de defesa E de decisao.
##
## Alcance medido, nao suposto: `UnitFactory.do_inimigo` nao escreve `u.traco`,
## entao inimigo nao tem traco nenhum, e a Muralha e do **Kobbin**. O defeito
## mordia na batalha automatica e em toda bancada com o Kobbin no grupo.
##
## A SEMANTICA E A DO MOTOR, copiada de proposito: `andou` fala de onde a unidade
## TERMINOU e nao de quantos passos deu — voltar a casa de origem devolve a
## Muralha (cliente, 13/09/2026). Por isso a comparacao e contra a origem e nao
## um `true` chapado.
##
## UMA LIMITACAO DECLARADA, achada pelo teste que a cobra: a comparacao e contra
## a casa em que ESTA CHAMADA comecou, e nao contra a origem do TURNO. Para a via
## da IA as duas coincidem, porque a cena e as bancadas movem **uma vez por
## turno** — a unidade nunca sai e volta no mesmo turno. Se algum dia um chamador
## mover duas vezes, a origem do turno tem de entrar por parametro, e **nao pode
## sair de `b.origem_do_turno`**: aquele campo so e atualizado quando
## `atual.is_ally` (`TacticsBattle:285` chama `_recalcular_alcance` so para
## aliado), entao para inimigo ele guarda valor velho do ultimo turno de heroi.
##
## Por isso a cobranca desta funcao **nao** mede ida-e-volta: aquele caso e da
## via do jogador, onde ele e alcancavel, e ja tem cobranca propria ("na origem
## conta como parado"). Cobrar aqui um caso que esta via nao produz seria cobrar
## o que nao acontece.
##
## O QUE ELA NAO FAZ: nao toca `moved`. A cena marca `moved` fora do `if` e as
## bancadas marcam dentro, e essa divergencia esta registrada e adiada — resolver
## as duas coisas no mesmo passo esconderia qual delas o teste cobra.
##
## Esta funcao existe tambem porque a cobranca precisa ALCANCAR o conserto: com o
## movimento escrito cinco vezes em cinco arquivos, nenhum teste podia exercer o
## que a cena faz sem virar a sexta copia.
static func mover_pela_ia(b: TacticsBattle, u: TacticalUnit,
		destino: Vector2i) -> Array:
	if b == null or u == null:
		return []
	var origem := u.cell
	if destino == origem:
		return []
	var alcance := GridPathfinder.varrer(b.grid, u)
	var rota := GridPathfinder.caminho(alcance, origem, destino)
	if rota.is_empty():
		return []
	b.grid.colocar(u, destino)
	u.andou = u.cell != origem
	return rota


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

	## TODAS as habilidades utilizáveis, e não só a primeira.
	##
	## Cada família do bestiario ganhou um segundo golpe, montado para haver
	## ESCOLHA — um de perto e um de longe, ou um em alvo único e um em área.
	## Escolha só existe se quem decide enxerga as duas; com uma só, metade do
	## bestiario carregaria um truque que nunca sai da ficha.
	var repertorio := b.habilidades_usaveis(u)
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

	## O ITEM é o ÚLTIMO recurso, e nesta ordem (cliente, 23/09/2026): só quando
	## a vida já caiu abaixo do limiar E não há magia de cura para lançar. Posto
	## aqui, DEPOIS da cura, ele nunca rouba o turno de quem sabe curar — que é
	## a diferença entre "último recurso" e "atalho".
	var frasco := _plano_de_item(b, u)
	if frasco != null:
		return frasco

	var ameaca := _mapa_de_ameaca(b, u, alvos)
	## Quanto o perigo ENCOLHE se a unidade não sair do lugar. Um para quase
	## todo mundo; menor para quem tem MURALHA, que ganha quarenta por cento de
	## defesa por segurar posição.
	var desconto := _desconto_de_ficar(b, u, alvos)
	## Uma vez por decisao: ver `PESO_AGLOMERAR`.
	var area_contra := _o_outro_lado_tem_area(b, u)

	var melhor_nota := -INF
	for destino in destinos:
		var avaliacao := _avaliar(b, u, destino, alvos, repertorio,
			ameaca, desconto if destino == u.cell else 1.0, area_contra)
		var nota: float = avaliacao["nota"]
		## EMPATE FICA PARADO.
		##
		## Sem esta linha, um tile que pontua exatamente igual ao de origem
		## ganha só por vir antes na lista, e a unidade anda para o lado sem
		## ganhar nada. Parece detalhe e não é: andar tem CUSTO invisível —
		## quem anda perde a Muralha, e a leitura de tela vira um bando se
		## remexendo sem motivo, que é como uma IA parece burra mesmo quando
		## está escolhendo bem.
		var fica := is_equal_approx(nota, melhor_nota) and destino == u.cell
		if nota > melhor_nota or fica:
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

## Abaixo de que fração da vida o bicho apela para o frasco. Mais apertado que
## `LIMIAR_DE_CURA` de propósito: magia se lança por economia, item se bebe por
## desespero.
const LIMIAR_DE_ITEM := 0.35


## O plano de beber o próprio frasco, ou nulo quando não é o caso.
##
## Três perguntas, nesta ordem: ele TEM item no bolso (`itens_carregados`, que
## só existe para quem a ficha diz que usa), está ferido o bastante, e não tem
## magia de cura disponível. A terceira é a que faz do item um último recurso:
## enquanto houver Ânima para a cura, é a cura que sai.
static func _plano_de_item(b: TacticsBattle, u: TacticalUnit) -> Plano:
	if u.itens_carregados.is_empty():
		return null
	if u.hp / maxf(1.0, u.max_hp) > LIMIAR_DE_ITEM:
		return null
	for s: TacticalSkill in b.habilidades_usaveis(u):
		if s.tipo == "cura":
			return null

	var melhor: TacticalSkill = null
	for id: String in u.itens_carregados:
		var item := Inventory.como_habilidade(id)
		if item == null or item.tipo != "cura":
			continue
		if melhor == null or item.poder > melhor.poder:
			melhor = item
	if melhor == null:
		return null

	var plano := Plano.new()
	plano.destino = u.cell
	plano.acao = "habilidade"
	plano.alvo = u.cell
	plano.habilidade = melhor
	return plano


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


## De quanto dano cada tile do campo está sob risco, do ponto de vista de `u`.
##
## Para cada oponente vivo: onde ele consegue chegar, e de onde consegue bater.
## A soma disso, por tile, é o que o outro lado consegue despejar em quem parar
## ali no próximo turno.
##
## Isto existe porque a IA não tinha noção nenhuma de perigo. Ela pontuava só o
## que CONSEGUIA fazer, nunca o que iam fazer com ela, então um bicho com dez de
## vida caminhava para o meio de quatro heróis por dois pontos de aproximação.
## Não lia como IA agressiva; lia como IA que não está jogando.
##
## Duas aproximações assumidas, e o porquê de serem aceitáveis:
##
## 1. O dano é medido com `u` onde ele está AGORA, e não em cada tile candidato.
##    Medir por tile multiplicaria a conta pelo número de paradas por nada: o
##    que muda de um tile para outro é altura e orientação, e o que decide se
##    vale recuar é a ordem de grandeza, não o último ponto.
## 2. O oponente é suposto capaz de atacar de qualquer tile que alcance. Ele
##    pode estar sem MP para a habilidade ou preso atrás de alguém; o erro é
##    para MAIS perigo, e uma IA que superestima o risco erra para o lado
##    cauteloso, que é o lado em que o erro não parece burrice.
## O outro lado tem area PRONTA, agora? Calculado uma vez por decisao e nao por
## tile: sao duas varreduras do time inteiro e elas nao mudam entre tiles.
static func _o_outro_lado_tem_area(b: TacticsBattle, u: TacticalUnit) -> bool:
	var outros: Array = b.inimigos if u.is_ally else b.aliados
	for quem: TacticalUnit in outros:
		if quem == null or not quem.is_alive():
			continue
		for s2: TacticalSkill in b.habilidades_usaveis(quem):
			if s2 != null and s2.area_ativa():
				return true
	return false


static func _mapa_de_ameaca(b: TacticsBattle, u: TacticalUnit,
		alvos: Array) -> Dictionary:
	var mapa := {}
	for quem: TacticalUnit in alvos:
		var dano := TacticalCombat.dano_esperado(b.grid, quem, u, 1.0, false,
			Elements.FISICO)
		if dano <= 0.0:
			continue
		var alcance := GridPathfinder.varrer(b.grid, quem)
		var paradas: Array[Vector2i] = alcance.paradas.duplicate()
		if not paradas.has(quem.cell):
			paradas.append(quem.cell)
		## Os tiles batidos a partir de cada parada. Um dicionário como conjunto
		## porque as paradas se sobrepõem muito, e somar o mesmo inimigo três
		## vezes no mesmo tile o faria valer por três.
		var batidos := {}
		for parada: Vector2i in paradas:
			for dx in range(-quem.attack_range, quem.attack_range + 1):
				var sobra: int = quem.attack_range - absi(dx)
				for dy in range(-sobra, sobra + 1):
					if dx == 0 and dy == 0:
						continue
					batidos[parada + Vector2i(dx, dy)] = true
		for c: Vector2i in batidos.keys():
			mapa[c] = float(mapa.get(c, 0.0)) + dano
	return mapa


## A razão entre o dano que `u` levaria PARADO e o que levaria depois de andar.
##
## Isto existe por causa da MURALHA, e o caminho até aqui vale registrar. Uma
## simulação de 200 batalhas contou 1198 turnos do Kobbin e ZERO em postura de
## guarda: a IA sempre reposicionava. Havia duas leituras possíveis — ou a IA
## não entendia o traço, ou o traço só existia para quem joga — e as duas
## estavam certas ao mesmo tempo, porque o traço também estava quebrado.
##
## Consertado o traço, falta a IA saber que ele existe. E o jeito de saber não
## é um bônus escrito à mão para quem tem MURALHA: é PERGUNTAR à conta de dano
## quanto se leva nos dois estados. Assim qualquer regra futura que dependa de
## ter andado entra sozinha, sem ninguém vir somar um peso novo aqui.
##
## Devolve 1.0 quando ficar parado não muda nada, que é o caso de quase todo o
## elenco e de todo o bestiário.
static func _desconto_de_ficar(b: TacticsBattle, u: TacticalUnit,
		alvos: Array) -> float:
	if alvos.is_empty():
		return 1.0
	var lembrado := u.andou
	u.andou = false
	var parado := 0.0
	for o: TacticalUnit in alvos:
		parado += TacticalCombat.dano_esperado(b.grid, o, u, 1.0, false, Elements.FISICO)
	u.andou = true
	var andando := 0.0
	for o: TacticalUnit in alvos:
		andando += TacticalCombat.dano_esperado(b.grid, o, u, 1.0, false, Elements.FISICO)
	u.andou = lembrado
	if andando <= 0.0:
		return 1.0
	return clampf(parado / andando, 0.0, 1.0)


## Quanto vale terminar o turno neste tile. Simula o ataque a partir dali sem
## rolar dados: usa o dano ESPERADO (chance de acerto vezes dano médio), senão a
## IA ficaria refém da sorte na hora de escolher onde pisar.
static func _avaliar(b: TacticsBattle, u: TacticalUnit, destino: Vector2i,
		alvos: Array, repertorio: Array, ameaca: Dictionary = {},
		desconto := 1.0, area_contra := false) -> Dictionary:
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

	## Habilidade que a unidade usa em SI MESMA — se fechar, se abençoar.
	##
	## Estas eram invisíveis para a IA, e o buraco era estrutural: o laço de
	## pontuação percorre os ALVOS, que são os oponentes, e pula quem é do mesmo
	## time. Uma habilidade que se aplica em quem a lança nunca encontrava um
	## alvo para ser pontuada contra, então nunca valia nada, então nunca era
	## escolhida.
	##
	## Achado medindo, e não lendo: a simulação contou "Fechar" (o Guardião de
	## Pedra se blindando) como **oferecida e nunca escolhida** em quarenta
	## batalhas. O teste de tabela dizia que ela existia e que era diferente da
	## outra — e as duas coisas eram verdade. **Existir e ser escolhido são
	## perguntas diferentes.**
	##
	## Vale menos que atacar de propósito (`PESO_PODER_ATACAR * 0.55`): um
	## tanque que passa a batalha se blindando é tão sem graça de enfrentar
	## quanto um que só bate. Ela ganha quando bater não é opção — ninguém ao
	## alcance — ou quando a unidade está machucada.
	for skill: TacticalSkill in repertorio:
		if skill == null or skill.alvo != "aliado" or skill.alcance_max > 0:
			continue
		var proveito := 0.0
		if skill.tipo == "cura":
			proveito += (u.max_hp - u.hp) * skill.poder * 0.5
		if skill.condicao != "" and not u.tem_condicao(skill.condicao):
			proveito += _nota_condicao(u, u, skill)
		if proveito > 0.0:
			proveito += PESO_PODER_ATACAR * 0.55
			if proveito > melhor:
				melhor = proveito
				saida["acao"] = "habilidade"
				saida["alvo"] = destino
				saida["habilidade"] = skill

	## Apoio A DISTÂNCIA: a canção em quem está longe, o frasco jogado no
	## companheiro, a guarda estendida sobre quem apanha.
	##
	## Era o mesmo buraco da habilidade em si mesmo, uma casa adiante: o laço de
	## baixo só percorre OPONENTES, e o de cima só pega apoio de alcance zero.
	## Quem tinha apoio a distância — as canções do Thauan, os frascos do Mirim —
	## entrava na batalha automática e passava a luta inteira batendo, com o kit
	## inteiro na ficha e nunca usado.
	var meu_time := b.vivos(b.aliados) if u.is_ally else b.vivos(b.inimigos)
	for skill: TacticalSkill in repertorio:
		if skill == null or not skill.eh_apoio() or skill.alcance_max <= 0:
			continue
		for alvo_apoio: TacticalUnit in meu_time:
			var d_apoio := BattleGrid.distancia(destino, alvo_apoio.cell)
			if d_apoio < skill.alcance_min or d_apoio > skill.alcance_max:
				continue
			var proveito_apoio := 0.0
			for c in GridPathfinder.area(b.grid, alvo_apoio.cell, skill.forma, skill.tamanho):
				var quem_recebe := b.grid.ocupante(c)
				if quem_recebe == null or not quem_recebe.is_alive():
					continue
				if quem_recebe.is_ally != u.is_ally:
					continue
				proveito_apoio += _nota_apoio(quem_recebe, u, skill)
			if proveito_apoio <= 0.0:
				continue
			proveito_apoio += PESO_PODER_ATACAR * 0.55
			## Segundo ato: ferido, o chefe fecha a guarda antes de trocar
			## golpe. Só vale para a guarda — encher o campo de bênção com meia
			## vida não é mudar de padrão, é perder o turno.
			if chefe_ferido(u) and skill.condicao == "guarda":
				proveito_apoio += PESO_CHEFE_FECHA_GUARDA
			if proveito_apoio > melhor:
				melhor = proveito_apoio
				saida["acao"] = "habilidade"
				saida["alvo"] = alvo_apoio.cell
				saida["habilidade"] = skill

	## A conta do Aritmetico nao mira ninguem: cai em quem cumpre a regra, dos
	## dois lados. Vale a soma do que faz no inimigo MENOS o que faz no proprio
	## time — e so entra se o saldo for a favor.
	for skill: TacticalSkill in repertorio:
		if skill == null or not skill.forma.begins_with("regra_"):
			continue
		var saldo := 0.0
		for c in GridPathfinder.area(b.grid, destino, skill.forma, skill.tamanho):
			var quem_leva := b.grid.ocupante(c)
			if quem_leva == null or not quem_leva.is_alive():
				continue
			var nota_c := _nota_golpe(b, u, quem_leva, skill.poder,
				skill.tipo == "magico", skill.elemento)
			saldo += nota_c if quem_leva.is_ally != u.is_ally else -nota_c
		if saldo <= 0.0:
			continue
		saldo += PESO_PODER_ATACAR
		if saldo > melhor:
			melhor = saldo
			saida["acao"] = "habilidade"
			saida["alvo"] = destino
			saida["habilidade"] = skill

	for alvo in alvos:
		var d := BattleGrid.distancia(destino, alvo.cell)
		perto = mini(perto, d)

		## Ataque básico
		if d >= 1 and d <= u.attack_range:
			## O ataque básico entra como físico, que é o que `TacticsBattle` passa
			## ao resolver. Quem tem BRASA VIVA vira brasa dentro de
			## `dano_esperado`, no mesmo lugar em que vira no golpe de verdade.
			var nota := _nota_golpe(b, u, alvo, 1.0, false,
				Elements.FISICO) + PESO_PODER_ATACAR
			if nota > melhor:
				melhor = nota
				saida["acao"] = "atacar"
				saida["alvo"] = alvo.cell
				saida["habilidade"] = null

		## Habilidades — todas as utilizáveis, pontuadas separadamente. A que
		## render mais NESTE tile contra ESTE alvo é a que fica.
		for skill: TacticalSkill in repertorio:
			if skill == null or d < skill.alcance_min or d > skill.alcance_max:
				continue
			## DEPOIS do `continue`, de proposito: o que se quer e a tripla
			## AVALIADA e nao a possivel. Caso que o `continue` pula e caso NAO
			## contado, e foi assim que 20 de 25 regioes secas atravessaram meses
			## de verde nesta arvore.
			if triplas_avaliadas >= 0:
				triplas_avaliadas += 1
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
				nota_s += _nota_golpe(b, u, atingido, skill.poder,
					skill.tipo == "magico", skill.elemento)
				nota_s += _nota_condicao(u, atingido, skill)
			if nota_s > 0.0:
				nota_s += PESO_PODER_ATACAR
				if nota_s > melhor:
					melhor = nota_s
					saida["acao"] = "habilidade"
					saida["alvo"] = centro
					saida["habilidade"] = skill

	u.cell = origem
	u.facing = facing_antigo

	## O risco é lido como FRAÇÃO da vida que resta, e não em pontos de dano.
	## Trinta de dano é um arranhão num colosso e é a morte num trapaceiro, e a
	## mesma linha tem de servir aos dois. Fica preso em 1 para o tile que mata
	## não valer menos que o tile que mata duas vezes.
	var risco := minf(1.0,
		float(ameaca.get(destino, 0.0)) * desconto / maxf(1.0, u.hp))

	## AGLOMERACAO: quantos do proprio time ficariam colados neste tile. Conta
	## so se o outro lado tem area pronta — ver `PESO_AGLOMERAR`. `u` nao se
	## conta: ele E quem esta neste tile.
	var colados := 0
	if area_contra:
		for quem: TacticalUnit in (b.aliados if u.is_ally else b.inimigos):
			if quem == null or quem == u or not quem.is_alive():
				continue
			var d2: Vector2i = quem.cell - destino
			if absi(d2.x) + absi(d2.y) <= 1:
				colados += 1

	## A escala e a AMEACA crua do tile, em pontos de dano: ver `FRACAO_AGLOMERAR`.
	var desconto_aglomerar := minf(float(colados) * FRACAO_AGLOMERAR,
		TETO_AGLOMERAR) * float(ameaca.get(destino, 0.0))

	saida["nota"] = melhor + altura_bonus + float(perto) * PESO_APROXIMAR \
			+ risco * PESO_AMEACA - desconto_aglomerar
	saida["colados"] = colados
	saida["desconto_aglomerar"] = desconto_aglomerar
	return saida


## Quanto vale a condicao que esta habilidade pendura, neste alvo.
##
## Sem isto, a IA trata `Sopro Frio` como uma magia de gelo fraca e ignora que
## ela deixa o alvo lento por dois turnos — ou seja, escolhe pelo número que
## aparece agora e joga fora a metade da habilidade que aparece depois.
##
## Reaplicar em quem JÁ está com a condição vale QUASE nada, e não zero: o
## contador é renovado, o que tem algum valor. Mas envenenar um envenenado não
## pode competir com envenenar quem está limpo, e o jeito de garantir isso é
## descontar aqui em vez de proibir — proibir faria a IA travar quando o único
## alvo ao alcance já estivesse envenenado.
static func _nota_condicao(u: TacticalUnit, alvo: TacticalUnit,
		skill: TacticalSkill) -> float:
	if skill == null or skill.condicao == "":
		return 0.0
	var r := Condicoes.receita(skill.condicao)
	if r.is_empty():
		return 0.0
	var valor := 0.0
	if String(r.get("familia", "")) == Condicoes.DANO:
		## O dano de todos os turnos somado, já com a resistência do alvo: a
		## condição vale o que ela vai TIRAR, e contra quem resiste ela vale
		## menos, exatamente como o golpe direto.
		var por_turno: float = u.mat * float(r.get("fatia", 0.0)) \
				* alvo.resistencia_a(String(r.get("elemento", Elements.FISICO)))
		valor = por_turno * float(r.get("turnos", 1))
	else:
		## Empurrão de atributo: vale a distância entre o fator e 1, vezes um
		## valor de referência. Não dá para medir em pontos de dano sem simular
		## os turnos seguintes, e simular turnos futuros é justamente o tipo de
		## profundidade que torna a IA imprevisível para quem joga.
		valor = absf(float(r.get("fator", 1.0)) - 1.0) * 100.0
	if alvo.tem_condicao(skill.condicao):
		valor *= 0.15
	return valor


## Quanto um apoio vale EM QUEM RECEBE. Zero quando não muda nada — e zero é o
## que impede a IA de gastar o turno numa canção em quem já está coberto.
##
##   condição boa que o alvo ainda não tem   -> a nota da condição
##   limpeza                                 -> 40 por condição ruim que sai
##   MP de volta (`mp` com poder de verdade) -> o MP que realmente entra, se falta
##                                              ao menos um quarto da barra
##   cura                                    -> a vida que falta, abaixo do limiar
##
## As canções e posturas usam `tipo "mp"` com poder 0,10 só para serem apoio; o
## corte de um quarto da barra impede esse décimo de MP de valer alguma coisa.
const NOTA_POR_LIMPEZA := 40.0
const FALTA_MINIMA_DE_MP := 0.25

static func _nota_apoio(alvo: TacticalUnit, u: TacticalUnit, skill: TacticalSkill) -> float:
	var nota := 0.0
	if skill.condicao != "" and Condicoes.eh_boa(skill.condicao) \
			and not alvo.tem_condicao(skill.condicao):
		nota += _nota_condicao(u, alvo, skill)
	if skill.limpa:
		for a: Condicoes.Ativa in alvo.condicoes:
			if not Condicoes.eh_boa(a.id):
				nota += NOTA_POR_LIMPEZA
	if skill.tipo == "mp" and alvo.max_mp > 0.0 \
			and (alvo.max_mp - alvo.mp) / alvo.max_mp >= FALTA_MINIMA_DE_MP:
		nota += minf(skill.poder, alvo.max_mp - alvo.mp)
	if skill.tipo == "cura" and alvo.hp / maxf(1.0, alvo.max_hp) <= LIMIAR_DE_CURA:
		nota += (alvo.max_hp - alvo.hp) * skill.poder * 0.5
	return nota


static func _nota_golpe(b: TacticsBattle, u: TacticalUnit, alvo: TacticalUnit,
		poder: float, magico: bool, elemento := Elements.FISICO) -> float:
	## Encara o alvo antes de medir: o bônus de costas depende da direção do
	## golpe, e a IA só fica coerente se medir o que ela realmente vai fazer.
	u.olhar_para(alvo.cell)

	## A conta vem de `TacticalCombat.dano_esperado`, que é a MESMA usada para
	## resolver o golpe de verdade. Era refeita aqui, por fora e pela metade, e
	## a metade que faltava incluia o ELEMENTO: um inimigo de brasa pontuava
	## alto contra quem é imune a brasa, gastava MP e recarga, e tirava zero.
	## REFLEXO: lançar magia em quem está espelhado é bater em si mesmo, e a IA
	## tem de enxergar isso (item 6 da regra aprovada em 24/09/2026). Nota
	## NEGATIVA, e não zero: zero empataria com "não fazer nada", e num empate a
	## unidade ainda poderia escolher a magia por vir antes na lista. Assim ela
	## desvia de verdade — e o reflexo deixa de ser dano de graça para o jogador.
	if magico and alvo.tem_condicao("reflexo"):
		return -PESO_PODER_ATACAR

	var bruto := TacticalCombat.dano_esperado(b.grid, u, alvo, poder, magico, elemento)
	## Imune não vale nota nenhuma — nem a de aproximar, nem a de costas. Sem
	## este zero, bater no imune continuaria ganhando de não bater.
	if bruto <= 0.0:
		return 0.0

	var chance := 1.0 if magico else TacticalCombat.chance_acerto(b.grid, u, alvo)
	var orient := TacticalCombat.orientacao(u, alvo)

	var nota := bruto * chance * PESO_DANO
	if orient == "costas":
		nota += PESO_COSTAS
	## Terminar o alvo vale muito mais que arranhar dois: uma unidade a menos é
	## um turno a menos do outro lado, para sempre.
	##
	## E o abate só conta se o golpe REALMENTE fecha: com acerto de 40% isso é
	## uma aposta, não um abate, e a IA que corre atrás dela deixa de fazer a
	## jogada certa por causa de uma que dá errado seis vezes em dez.
	if bruto >= alvo.hp:
		nota += PESO_MATAR * chance
	## E quem gritou puxa o golpe para si. Somado aqui, no único lugar em que a
	## IA mede um alvo, vale igual para o ataque básico e para toda habilidade,
	## inclusive as de área — sem um segundo lugar para esquecer de conferir.
	if alvo.provocando > 0:
		nota += PESO_PROVOCADO
	## Concentrar fogo: o bando fecha em quem já está ferido. Ver `PESO_FOCO`.
	##
	## A guarda do `max_hp > 0` não é hipótese remota: ficha pela metade faria a
	## divisão devolver `nan`, e `nan` não acende nada — ele compara falso com
	## tudo, e o alvo simplesmente nunca seria escolhido. Defeito silencioso em
	## suíte verde. `chefe_ferido` se protege do mesmo jeito, logo acima.
	if alvo.max_hp > 0.0:
		nota += PESO_FOCO * clampf(1.0 - alvo.hp / alvo.max_hp, 0.0, 1.0)
	## Segundo ato: o chefe ferido caça quem cura. Ver `chefe_ferido`.
	if chefe_ferido(u) and cura_o_time(alvo):
		nota += PESO_CHEFE_CACA_CURA
	return nota
