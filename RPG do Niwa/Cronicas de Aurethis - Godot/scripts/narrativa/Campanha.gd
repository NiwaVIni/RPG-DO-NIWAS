class_name Campanha
extends RefCounted

## O estado da campanha **Umbraluna: A Outra Margem** — onde a história está.
##
## Entrou em 05/11/2026, a partir do pacote que a cliente entregou
## (`UMBRALUNA_PACOTE_COMPLETO.md`). É a PRIMEIRA peça da integração, e é a
## primeira de propósito: capítulo, missão secundária e final são escolhas que
## têm de sobreviver a fechar o jogo, e tudo o mais da campanha — fala que muda
## depois de um capítulo, porta que abre, chefe que já falou — pergunta a este
## estado antes de decidir o que mostrar. Sem ele, o resto seria texto solto.
##
## ## Por que mora no mesmo save, e não num arquivo próprio
##
## `PartyLoadout` já disse isto sobre o mundo e vale igual aqui: dois arquivos
## de save é como dois sistemas de progressão nascem, mesmo quando os dados não
## se sobrepõem. Um dia um grava e o outro não, e o jogador perde metade do que
## fez sem erro nenhum na tela. Então a campanha entra em `user://loadout.json`
## sob a chave `campanha`, do mesmo jeito que o mundo entra sob `mundo`.
##
## ## Save antiga abre, e abre com a campanha NÃO COMEÇADA
##
## `de_dicionario(null)` devolve um estado zerado, e zerado quer dizer "esta
## pessoa nunca viu a Umbraluna". Isso não é tolerância a erro: é o requisito
## escrito no pacote. Quem salvou antes de 05/11 jogou um jogo em que a
## campanha não existia, e abrir o save dele não pode fingir que ele assistiu à
## abertura nem que recusou algum final.
##
## ## O que este arquivo NÃO faz
##
## Não guarda texto. Fala mora em tabela `const` de GDScript, pela razão que o
## `Falas.gd` registra: id errado numa tabela é erro de compilação, que aparece
## em dois minutos; id errado num JSON é uma caixa vazia no meio de uma
## conversa, descoberta por quem estiver jogando. Aqui ficam só os IDENTIFICADORES
## e o estado deles.

## Os oito capítulos, na ordem do pacote. O id é estável e curto porque ele vai
## para o save: renomear um id depois quebra o save de quem já jogou, e o
## título em português é o que muda quando a revisão de texto passar.
const CAPITULOS := [
	"c1_linha_que_falta",
	"c2_debaixo_do_ferro",
	"c3_pomar_de_duas_chuvas",
	"c4_muralha_por_dentro",
	"c5_mare_que_lembra",
	"c6_rainha_do_outro_lado",
	"c7_cancao_sem_voz",
	"c8_outra_aurethis",
]

## As cinco missões secundárias. Os ids espelham os do documento de diálogos
## (SQ01..SQ05) para a conferência entre texto e código ser um `grep`, e não
## uma leitura.
const MISSOES := [
	"sq01_lanterna",
	"sq02_mapa",
	"sq03_pomar",
	"sq04_fogo",
	"sq05_carta",
]

## Estados de uma missão secundária. `NAO_VISTA` não é guardado: missão que não
## está no dicionário é missão que o jogador nunca encontrou, e gravar o
## "nada" encheria o save de linhas que não dizem coisa alguma.
const MISSAO_ABERTA := "aberta"
const MISSAO_FECHADA := "fechada"

## As duas saídas de cada missão secundária, na ordem em que o pacote as
## escreve. São PALAVRAS e não números porque elas viram sufixo de id de
## conversa (`sq03_pomar_fim_plantar`): a escolha e a fala que ela produz usam
## o mesmo texto, e isso é o que impede as duas listas de se separarem.
##
## Nenhuma missão tem três saídas, e nenhuma tem uma só. Onde o pacote dá uma
## conclusão única apesar da escolha — a `sq01` e a `sq04` —, a escolha continua
## sendo guardada: ela muda a VILA depois (o garoto ilumina o mapa da mina, as
## termas esfriam ou não), e não a fala de fechamento.
const ESCOLHAS_DA_MISSAO := {
	"sq01_lanterna": ["deixar", "trazer"],
	"sq02_mapa": ["ambas", "conhecida"],
	"sq03_pomar": ["plantar", "consumir"],
	"sq04_fogo": ["termas", "ponte"],
	"sq05_carta": ["guardar", "destruir"],
}

## Os três finais. O pacote é explícito em que eles NÃO são bom/neutro/mau, e o
## nome do id evita essa leitura de propósito — quem for ler o save não vai
## encontrar um "final_bom" para comparar com os outros.
const FINAL_PORTA_ABERTA := "porta_aberta"
const FINAL_MAPA_RASGADO := "mapa_rasgado"
const FINAL_MARGEM_UNICA := "margem_unica"
const FINAIS := [FINAL_PORTA_ABERTA, FINAL_MAPA_RASGADO, FINAL_MARGEM_UNICA]

## A abertura já foi vista (ou pulada). Guardado porque o pacote exige que ela
## seja PULÁVEL, e porque uma abertura de quatro a seis minutos que volta a
## tocar toda vez que o jogo abre é a primeira coisa que faz alguém desinstalar.
var abertura_vista := false

## Os capítulos FECHADOS, em ordem de fechamento. Lista e não número: a ordem é
## informação (quem fechou o terceiro antes do segundo fez outra coisa), e um
## contador não distingue "fechei dois" de "fechei o primeiro e o quinto".
var capitulos_fechados: Array[String] = []

## id da missão secundária -> `{"estado": ..., "escolha": ...}`. Só entra quem
## o jogador encontrou.
##
## O par mora num dicionário só, e não em dois dicionários com a mesma chave,
## pela razão que este arquivo já aplica ao `capitulo_atual`: dois lugares que
## falam da mesma missão é um lugar que um dia vai discordar do outro — e o
## jeito que ele discorda aqui seria uma missão fechada sem escolha, que não
## sabe qual conclusão mostrar.
##
## `escolha` fica vazia enquanto a missão está aberta.
var missoes := {}

## O final escolhido, ou vazio enquanto a história não chegou lá.
var final_escolhido := ""

## As cenas de campanha que o jogador JÁ VIU, por id da `FalasDaCampanha`.
##
## Entrou em 05/11/2026, junto com o disparo das cenas, e precisa existir por um
## motivo só: sem ela, a cena de um capítulo volta a tocar a cada vez que o
## jogador pisa no lugar dela. Entrar numa vila duas vezes é a coisa mais comum
## que se faz num mapa-múndi — a loja fica lá —, e uma conversa de vinte caixas
## que recomeça em cada visita é a primeira coisa que faz alguém pular tudo e
## parar de ler a história.
##
## É um CONJUNTO, guardado como lista porque JSON não tem conjunto. Cabe tudo
## aqui: cena de chegada, cena de pós-batalha e epílogo. Um conceito só, em vez
## de um campo por tipo de cena — e nenhuma delas é "capítulo fechado", que é
## outro fato e tem a sua própria lista.
var cenas_vistas: Array[String] = []


## A campanha já começou? Começar é ver a abertura — é o único evento que não
## se alcança por engano.
func comecou() -> bool:
	return abertura_vista


## O capítulo em que o grupo está, de 1 a 8, ou 0 quando a campanha não começou
## e 9 quando os oito fecharam.
##
## Derivado e não guardado. Guardar o capítulo ATUAL ao lado da lista de
## fechados seria o mesmo fato escrito duas vezes, e dois lugares que dizem a
## mesma coisa é um lugar que um dia vai discordar do outro.
func capitulo_atual() -> int:
	if not abertura_vista:
		return 0
	return capitulos_fechados.size() + 1


## Fecha um capítulo. Devolve `false` sem mexer em nada quando o id não existe
## ou quando ele já estava fechado — chamar duas vezes é o que acontece quando
## um evento dispara de novo depois de um carregamento, e isso não pode
## empurrar a história para a frente.
func fechar_capitulo(id: String) -> bool:
	if not CAPITULOS.has(id) or capitulos_fechados.has(id):
		return false
	capitulos_fechados.append(id)
	return true


func capitulo_fechado(id: String) -> bool:
	return capitulos_fechados.has(id)


## O estado de uma missão secundária. Missão que o jogador nunca encontrou
## devolve vazio, que é diferente de aberta e diferente de fechada.
func estado_da_missao(id: String) -> String:
	var m: Variant = missoes.get(id, null)
	if typeof(m) != TYPE_DICTIONARY:
		return ""
	return String((m as Dictionary).get("estado", ""))


## A escolha com que a missão foi fechada, ou vazio — tanto para missão aberta
## quanto para missão que o jogador nunca viu. Quem for mostrar a conclusão
## precisa olhar o ESTADO antes: vazio aqui não distingue as duas coisas.
func escolha_da_missao(id: String) -> String:
	var m: Variant = missoes.get(id, null)
	if typeof(m) != TYPE_DICTIONARY:
		return ""
	return String((m as Dictionary).get("escolha", ""))


func abrir_missao(id: String) -> bool:
	if not MISSOES.has(id) or missoes.has(id):
		return false
	missoes[id] = {"estado": MISSAO_ABERTA, "escolha": ""}
	return true


## Fecha a missão com uma escolha. Recusa, sem mexer em nada, a missão que não
## está aberta e a escolha que não é das duas desta missão.
##
## A escolha é OBRIGATÓRIA mesmo onde as duas saídas têm a mesma fala de
## fechamento: é ela que a vila vai ler depois. Fechar sem escolher deixaria
## uma missão terminada cuja consequência ninguém consegue calcular.
func fechar_missao(id: String, escolha: String) -> bool:
	if estado_da_missao(id) != MISSAO_ABERTA:
		return false
	var opcoes: Array = ESCOLHAS_DA_MISSAO.get(id, [])
	if not opcoes.has(escolha):
		return false
	missoes[id] = {"estado": MISSAO_FECHADA, "escolha": escolha}
	return true


func cena_vista(id: String) -> bool:
	return cenas_vistas.has(id)


## Marca uma cena como vista. Devolve `false` quando ela já estava marcada, e é
## essa resposta que diz a quem chamou "não toque de novo" — a mesma forma do
## `fechar_capitulo`, e pelo mesmo motivo: evento que dispara duas vezes depois
## de um carregamento não pode mexer na história duas vezes.
func ver_cena(id: String) -> bool:
	if id.is_empty() or cenas_vistas.has(id):
		return false
	cenas_vistas.append(id)
	return true


## Escolhe o final. Só vale com os oito capítulos fechados: o pacote põe a
## escolha DEPOIS da sequência final, e um final escolhido no meio da história
## deixaria as vilas reagindo a um desfecho que ninguém viveu.
func escolher_final(id: String) -> bool:
	if not FINAIS.has(id) or capitulos_fechados.size() < CAPITULOS.size():
		return false
	final_escolhido = id
	return true


func para_dicionario() -> Dictionary:
	return {
		"abertura_vista": abertura_vista,
		"capitulos_fechados": capitulos_fechados.duplicate(),
		"missoes": missoes.duplicate(),
		"final_escolhido": final_escolhido,
		"cenas_vistas": cenas_vistas.duplicate(),
	}


## Nunca falha. Chave faltando, tipo errado, id de capítulo que deixou de
## existir depois de uma revisão do roteiro — tudo cai no começo, campo a
## campo, em vez de derrubar o carregamento inteiro. É a mesma regra que o
## `ProgressoMundo` já segue, e pelo mesmo motivo: um save que não abre é pior
## que um save que abre com menos.
##
## O caso que justifica a checagem um a um é o CAPÍTULO QUE SUMIU. Se o roteiro
## for reescrito e um capítulo deixar de existir, um save que o lista daria um
## `capitulo_atual` à frente do que o jogador pode jogar — a história continuaria
## de um ponto que não tem mais cena, sem erro nenhum na tela.
static func de_dicionario(d: Variant) -> Campanha:
	var c := Campanha.new()
	if typeof(d) != TYPE_DICTIONARY:
		return c
	var dic: Dictionary = d

	c.abertura_vista = bool(dic.get("abertura_vista", false))

	var fechados: Variant = dic.get("capitulos_fechados", [])
	if typeof(fechados) == TYPE_ARRAY:
		for v: Variant in fechados:
			var id := String(v)
			if CAPITULOS.has(id) and not c.capitulos_fechados.has(id):
				c.capitulos_fechados.append(id)

	## Missão fechada com escolha que não existe mais volta ABERTA, e não
	## fechada sem escolha: a conclusão dela depende da escolha, e uma missão
	## fechada que não sabe como terminou é um buraco que ninguém consegue
	## preencher jogando. Aberta, o jogador escolhe de novo.
	var ms: Variant = dic.get("missoes", {})
	if typeof(ms) == TYPE_DICTIONARY:
		for k: Variant in (ms as Dictionary).keys():
			var id := String(k)
			if not MISSOES.has(id):
				continue
			var bruto: Variant = (ms as Dictionary)[k]
			if typeof(bruto) != TYPE_DICTIONARY:
				continue
			var estado := String((bruto as Dictionary).get("estado", ""))
			if not [MISSAO_ABERTA, MISSAO_FECHADA].has(estado):
				continue
			var escolha := String((bruto as Dictionary).get("escolha", ""))
			var opcoes: Array = ESCOLHAS_DA_MISSAO.get(id, [])
			if estado == MISSAO_FECHADA and not opcoes.has(escolha):
				estado = MISSAO_ABERTA
				escolha = ""
			if estado == MISSAO_ABERTA:
				escolha = ""
			c.missoes[id] = {"estado": estado, "escolha": escolha}

	## O final só sobrevive ao carregamento se os oito capítulos sobreviveram
	## com ele. Um save com final e sem capítulos é save de roteiro antigo, e
	## aceitar o final sozinho poria o jogo no epílogo de uma história que a
	## árvore de hoje não conta.
	var fim := String(dic.get("final_escolhido", ""))
	if FINAIS.has(fim) and c.capitulos_fechados.size() == CAPITULOS.size():
		c.final_escolhido = fim

	## Cena que não existe mais é descartada, e o pior que isso causa é uma
	## cena VIVA tocar uma vez a mais. O contrário — guardar id desconhecido —
	## não causa nada, mas enche o save de linhas que ninguém sabe ler.
	var vistas: Variant = dic.get("cenas_vistas", [])
	if typeof(vistas) == TYPE_ARRAY:
		for v: Variant in vistas:
			var id := String(v)
			if FalasDaCampanha.existe(id) and not c.cenas_vistas.has(id):
				c.cenas_vistas.append(id)

	return c
