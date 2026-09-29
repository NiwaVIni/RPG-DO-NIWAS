class_name Condicoes
extends RefCounted

## Condições temporárias: veneno, queimadura, e os empurrões de atributo que a
## rede de progressão vai pendurar em habilidade.
##
## Não existia nada disso. O combate sabia tirar vida, curar vida e gastar MP, e
## acabava aí — então metade das habilidades desenhadas em
## `Processo-Grid-de-Habilidades/Arvores-BP-Completas.md` não tinha onde
## encostar: veneno, queimadura,
## buff de ataque, debuff de defesa, marca. A ordem de trabalho registrada era
## **primeiro as mecânicas que faltam no combate, depois os nós que dependem
## delas**, e esta é a mecânica que faltava.
##
## ## Duas famílias, e só duas
##
## `DANO` tira uma fatia no começo do turno de quem carrega. `MODIFICADOR`
## multiplica um atributo enquanto dura. Tudo que as árvores pedem cabe nessas
## duas, e resistir à tentação de uma terceira é o que mantém a coisa legível:
## uma condição que faz algo especial é uma regra que só existe num lugar, e
## regra que só existe num lugar é a que ninguém lembra de conferir.
##
## O que ficou de FORA de propósito, e não por esquecimento: perder o turno
## (paralisia, congelamento). Ela é a única que muda a ordem de jogo em vez do
## resultado de uma conta, e um turno roubado é a coisa mais frustrante que um
## tático pode fazer com quem joga. Se entrar, entra com desenho próprio e com
## uma forma de o jogador ver que vem — não de carona nesta passada.

## --- Como uma condição se comporta -------------------------------------------

const DANO := "dano"
const MODIFICADOR := "modificador"

## --- As duas famílias novas de 24/09/2026 -------------------------------------
##
## Até aqui só existiam DANO e MODIFICADOR, e o cabeçalho deste arquivo dizia
## por quê: condição que faz algo especial é regra que só existe num lugar, e
## regra que só existe num lugar é a que ninguém lembra de conferir. Foi assim
## que o projeto negou "silêncio bloqueia magia" e "congelamento perde o turno".
##
## O cliente pediu as quatro invocações de apoio do Lucca e eu medi antes de
## codar: **Protect e Shell não cabem em MODIFICADOR.** O dano é
## `ataque × poder − defesa × peso`, então o mesmo bônus de Guarda corta uma
## fração diferente contra cada inimigo — medido contra a Lu no nível 12, para
## cortar metade a Guarda teria de ir a ×2,20 contra o Capanga, ×3,15 contra o
## Colosso Elite e ×5,15 contra a Ysbra, e contra o Eco Comum nem ×20 corta.
## Não existe número de Guarda que signifique "metade do dano".
##
## REDUCAO é a resposta, e ela é GENÉRICA como as outras duas: um fator sobre o
## dano recebido, separado por físico e mágico. O motor já multiplica o dano no
## fim da conta em dois lugares (o fator elemental e o dos traços); esta entra na
## mesma fila, e qualquer condição futura que queira cortar dano usa esta família
## em vez de inventar a sua.
const REDUCAO := "reducao"

## MARCA é a família das condições que não mexem em conta NENHUMA: elas são uma
## bandeira que UM lugar do motor lê. É exatamente o que este arquivo passou dois
## meses recusando, e entra declarada, com o preço escrito:
##
##   * o efeito NÃO está aqui. Quem quiser saber o que `reflexo` faz tem de ir
##     ao `TacticsBattle`, e isso é uma regra a mais para lembrar de conferir;
##   * por isso a receita traz `lida_por`, dizendo em que arquivo a regra mora.
##     Marca sem `lida_por` é enfeite, e o teste reprova.
##
## Só entrou porque o efeito pedido não existe como número: "a magia volta para
## quem lançou" e "o grupo age antes dos inimigos" mudam o CAMINHO da ação e a
## ORDEM da rodada, e nenhuma das duas é um multiplicador.
const MARCA := "marca"


## Uma condição VIVA, pendurada numa unidade. O catálogo abaixo é a receita;
## isto é a porção servida, com o contador correndo.
class Ativa extends RefCounted:
	var id: String = ""
	var turnos: int = 0
	## Quem aplicou. Guardado porque o dano de veneno escala com o MAT de quem
	## envenenou, e não com o de quem está apodrecendo.
	var poder: float = 0.0

	func _init(_id: String, _turnos: int, _poder: float) -> void:
		id = _id
		turnos = _turnos
		poder = _poder


## --- O catálogo ---------------------------------------------------------------
##
## `familia`   DANO ou MODIFICADOR
## `turnos`    quantos turnos DA VÍTIMA a condição dura
## `elemento`  só para DANO: contra que resistência a fatia bate
## `fatia`     só para DANO: fração do poder de quem aplicou, por turno
## `stat`      só para MODIFICADOR: "atk" | "def" | "mat" | "mdf" | "agi"
## `fator`     só para MODIFICADOR: multiplicador do atributo (1.20 = +20%)
## `bom`       se é bênção ou castigo. Decide a cor e o lado do ícone.
const TABELA := {
	"veneno": {
		"nome": "Veneno", "familia": DANO, "turnos": 3,
		"elemento": Elements.SOMBRA, "fatia": 0.35, "bom": false,
		"cor": Color(0.62, 0.86, 0.40),
		"texto": "Perde vida no começo de cada turno.",
	},
	"queimadura": {
		"nome": "Queimadura", "familia": DANO, "turnos": 2,
		"elemento": Elements.BRASA, "fatia": 0.55, "bom": false,
		"cor": Color(1.00, 0.55, 0.25),
		"texto": "Queima por dois turnos, forte e curto.",
	},
	## Veneno e queimadura são o mesmo mecanismo com números trocados de
	## propósito: um dura mais e dói menos, o outro o contrário. É o que faz
	## escolher entre os dois ser uma decisão em vez de uma preferência.
	"bencao": {
		"nome": "Bênção", "familia": MODIFICADOR, "turnos": 3,
		"stat": "atk", "fator": 1.20, "bom": true,
		"cor": Color(1.00, 0.86, 0.45),
		"texto": "Ataque físico vinte por cento maior.",
	},
	"guarda": {
		"nome": "Guarda", "familia": MODIFICADOR, "turnos": 3,
		"stat": "def", "fator": 1.20, "bom": true,
		"cor": Color(0.45, 0.78, 0.95),
		"texto": "Defesa vinte por cento maior.",
	},
	"fragilidade": {
		"nome": "Fragilidade", "familia": MODIFICADOR, "turnos": 3,
		"stat": "def", "fator": 0.80, "bom": false,
		"cor": Color(0.86, 0.45, 0.45),
		"texto": "Defesa vinte por cento menor.",
	},
	"foco": {
		"nome": "Foco", "familia": MODIFICADOR, "turnos": 3,
		"stat": "mat", "fator": 1.20, "bom": true,
		"cor": Color(0.62, 0.58, 0.98),
		"texto": "Magia vinte por cento maior.",
	},
	## Lentidão mexe no MOVIMENTO, e não na agilidade. Nasceu mexendo em AGI —
	## que é a leitura de RPG de turno — e a simulação mostrou que era conteúdo
	## morto: 733 aplicações em cem batalhas e **17,6 turnos contra 17,6**, sem
	## diferença nenhuma. Nem a 50% de corte mudava.
	##
	## O motivo é estrutural, e vale saber antes de pendurar qualquer condição
	## em AGI: aqui a agilidade só ordena a rodada e entra na chance de acerto a
	## 0,008 por ponto. Ordem é grossa — num campo de quatro, tirar um quinto de
	## AGI quase nunca troca ninguém de lugar — e o resto é pequeno demais para
	## se sentir.
	##
	## Num jogo de GRADE, o que "lento" quer dizer é alcançar menos casas. Isso
	## o jogador vê na tela, no mesmo instante, sem precisar comparar duas
	## rodadas. Piso de uma casa: lentidão que prende no lugar seria perder o
	## turno pela porta dos fundos, que é justamente o que este arquivo se
	## recusa a fazer.
	"lentidao": {
		"nome": "Lentidão", "familia": MODIFICADOR, "turnos": 2,
		"stat": "move_range", "fator": 0.60, "bom": false,
		"cor": Color(0.55, 0.72, 0.90),
		"texto": "Alcança menos casas ao andar.",
	},
	## --- As tres da passada das arvores pessoais ----------------------------
	##
	## As dezesseis arvores trouxeram habilidades que precisavam de condicao, e a
	## primeira versao delas INVENTOU tres nomes que nao existiam aqui. As tres
	## voltaram pela arbitracao da Direcao, e duas voltaram mudadas — o registro
	## do que foi negado importa mais que o do que foi aceito.
	##
	## A regra que decidiu as tres: **so existem DANO e MODIFICADOR.** Uma
	## condicao que faz algo especial e uma regra que so existe num lugar, e
	## regra que so existe num lugar e a que ninguem lembra de conferir.
	"cegueira": {
		"nome": "Cegueira", "familia": MODIFICADOR, "turnos": 2,
		"stat": "atk", "fator": 0.55, "bom": false,
		"cor": Color(0.42, 0.40, 0.48),
		"texto": "Quem nao enxerga nao mira: ataque fisico quase pela metade.",
	},
	## `silencio` foi pedida como BLOQUEIO de magia e negada assim.
	##
	## Bloquear uma acao e a terceira familia disfarcada: seria a unica condicao
	## do jogo que impede em vez de piorar. Enfraquecer a magia diz a mesma coisa
	## — a voz nao sai inteira — sem abrir a porta que o projeto fechou.
	"silencio": {
		"nome": "Silencio", "familia": MODIFICADOR, "turnos": 2,
		"stat": "mat", "fator": 0.55, "bom": false,
		"cor": Color(0.58, 0.56, 0.70),
		"texto": "A conjuracao sai pela metade.",
	},
	## E esta e a que mais custou, porque o nome dela e a licao.
	##
	## Foi pedida como `congelamento`: perder o turno. NEGADO, e nao por gosto —
	## perder o turno esta fora deste sistema de proposito (ver o cabecalho), e
	## a decisao e mais velha que a passada que a pediu.
	##
	## O caminho legal ja estava escrito aqui do lado, na `lentidao`: prender no
	## lugar e `move_range` baixo, e `INTEIROS` garante que ele nunca chega a
	## zero. A unidade CONTINUA AGINDO — so nao anda.
	##
	## E o nome mudou junto, porque `congelamento` prometia o que a condicao nao
	## faz. `pes_de_gelo` diz exatamente o que acontece: se a Niwa congela, ela
	## congela os pes, nao o turno.
	"pes_de_gelo": {
		"nome": "Pes de Gelo", "familia": MODIFICADOR, "turnos": 2,
		"stat": "move_range", "fator": 0.35, "bom": false,
		"cor": Color(0.66, 0.88, 0.98),
		"texto": "Anda quase nada. Age normalmente.",
	},

	## --- As quatro do apoio do Lucca (cliente, 24/09/2026) ------------------
	##
	## Todas duram 3 turnos e são penduradas no GRUPO INTEIRO — as invocações
	## deixaram de mirar área. `fator_dano` é o multiplicador sobre o dano
	## recebido: 0,5 é metade, de verdade, e não um bônus de defesa fingindo.
	"protecao": {
		"nome": "Proteção", "familia": REDUCAO, "turnos": 3,
		"fator_dano": 0.5, "contra": "fisico", "bom": true,
		"cor": Color(0.85, 0.72, 0.42),
		"texto": "Sofre metade do dano físico.",
	},
	"barreira": {
		"nome": "Barreira", "familia": REDUCAO, "turnos": 3,
		"fator_dano": 0.5, "contra": "magico", "bom": true,
		"cor": Color(0.62, 0.74, 0.98),
		"texto": "Sofre metade do dano mágico.",
	},
	## O reflexo é o mais perigoso dos quatro, e a regra dele está inteira em
	## `TacticsBattle.usar_habilidade` — os sete itens que o cliente aprovou em
	## 24/09/2026: só magia de DANO mirada em quem tem a marca; reflete UMA vez;
	## em área cada protegido devolve a parcela dele; o dano é RECALCULADO contra
	## a defesa de quem lançou; o protegido não sofre nem a condição; a IA desvia;
	## e a tela anuncia.
	"reflexo": {
		"nome": "Reflexo", "familia": MARCA, "turnos": 3,
		"lida_por": "TacticsBattle.usar_habilidade", "bom": true,
		"cor": Color(0.76, 0.92, 0.86),
		"texto": "A magia que mirar nele volta para quem lançou.",
	},
	## PRESSA dura UM turno de propósito, e não três: ela vale por UMA rodada,
	## que é o que o cliente pediu. Pendurada no turno do Lucca, ela está de pé
	## quando a rodada seguinte é montada e cai quando cada um age.
	##
	## E ela NÃO mexe em agilidade. Isso já foi medido neste projeto e deu 17,6
	## turnos contra 17,6 em cem batalhas (ver a `lentidao` aqui em cima): a AGI
	## só ordena a rodada, e ordem é grossa demais para um empurrão percentual.
	## Aqui a ordem é trocada direto, na montagem da rodada.
	"pressa": {
		"nome": "Pressa", "familia": MARCA, "turnos": 1,
		"lida_por": "TacticsBattle._nova_rodada", "bom": true,
		"cor": Color(0.98, 0.90, 0.58),
		"texto": "Age antes de todos os inimigos na próxima rodada.",
	},
}
## Os atributos que uma condição pode empurrar. Fechado de propósito: a regra do
## projeto é que não se inventa atributo, e uma condição que mexesse em algo fora
## desta lista inventaria um pela porta dos fundos.
const STATS := ["atk", "def", "mat", "mdf", "agi", "move_range"]

## Atributos que são CONTAGEM e não número contínuo: arredondam para baixo e
## nunca chegam a zero. Meia casa de movimento não existe, e zero casas seria
## perder o turno com outro nome.
const INTEIROS := {"move_range": 1}


static func existe(id: String) -> bool:
	return TABELA.has(id)


static func receita(id: String) -> Dictionary:
	return TABELA.get(id, {})


static func nome_de(id: String) -> String:
	return String(TABELA.get(id, {}).get("nome", id))


static func cor_de(id: String) -> Color:
	return TABELA.get(id, {}).get("cor", Color(0.8, 0.8, 0.8))


static func eh_boa(id: String) -> bool:
	return bool(TABELA.get(id, {}).get("bom", false))


## O quanto o dano RECEBIDO por esta unidade é multiplicado pelas condições de
## família REDUCAO que ela carrega. 1,0 é "nada muda".
##
## `magico` decide contra qual metade a conta corre: a Proteção corta o físico e
## a Barreira corta o mágico, e nenhuma das duas corta a outra — quem quiser as
## duas leva as duas, que é a escolha de turno que o Lucca passa a ter.
##
## Duas reduções do MESMO lado se multiplicam (0,5 e 0,5 viram 0,25), e não se
## somam: somar chegaria a zero dano com duas condições, e dano zero é o alvo
## que não se pode matar.
static func fator_de_reducao(vitima: TacticalUnit, magico: bool) -> float:
	if vitima == null:
		return 1.0
	var contra := "magico" if magico else "fisico"
	var fator := 1.0
	for a: Ativa in vitima.condicoes:
		var r := receita(a.id)
		if String(r.get("familia", "")) != REDUCAO:
			continue
		if String(r.get("contra", "")) != contra:
			continue
		fator *= float(r.get("fator_dano", 1.0))
	return fator


## Em que arquivo mora a regra de uma MARCA. Vazio para quem não é marca — e
## marca sem isto é enfeite, porque ninguém acha o efeito dela.
static func lida_por(id: String) -> String:
	return String(receita(id).get("lida_por", ""))


static func eh_marca(id: String) -> bool:
	return String(receita(id).get("familia", "")) == MARCA


## O dano que uma condição de DANO tira neste turno, já com a resistência do
## alvo aplicada. Zero para quem é imune ao elemento dela — envenenar quem não
## sente sombra tem de custar o turno e não render nada, do mesmo jeito que
## queimar quem é imune a brasa.
static func fatia_de_dano(a: Ativa, vitima: TacticalUnit) -> float:
	var r := receita(a.id)
	if String(r.get("familia", "")) != DANO:
		return 0.0
	var fator: float = vitima.resistencia_a(String(r.get("elemento", Elements.FISICO)))
	if fator <= 0.01:
		return 0.0
	return maxf(1.0, round(a.poder * float(r.get("fatia", 0.0)) * fator))
