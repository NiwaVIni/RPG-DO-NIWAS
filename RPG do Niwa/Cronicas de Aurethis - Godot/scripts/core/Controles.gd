class_name Controles
extends RefCounted

## ESTA CLASSE É ESTÁTICA, E NÃO UM AUTOLOAD, e o motivo é um defeito medido em
## 29/10/2026: como autoload, `Opcoes` não conseguia citá-la pelo nome. Um
## autoload que cita outro autoload na própria declaração não compila —
## "Identifier \"Controles\" not declared in the current scope" —, porque na
## hora em que o segundo é lido o primeiro ainda não entrou na tabela de nomes
## globais do analisador. O autoload nascia morto e o jogo abria sem opções.
##
## Como classe com `class_name`, o nome existe em tempo de leitura para todo
## mundo, inclusive para outro autoload. De quebra, o estado `static` sobrevive
## à remontagem da cena — e remontar a cena é justamente como o "voltar ao
## título" funciona, então as teclas do jogador atravessam essa volta.

## QUAL TECLA FAZ O QUÊ, num lugar só, e com o jogador podendo trocar.
##
## Até 29/10/2026 não havia nenhum. Medido antes de escrever uma linha:
## `project.godot` não tem seção `[input]` — nenhuma ação declarada, nem uma —
## e o jogo lê **código de tecla cru** em 108 lugares, espalhados por 14
## arquivos (`grep -rno "KEY_[A-Z0-9_]*" scripts scenes`). Botão de controle
## aparecia em UM lugar: a `MundoScreen`.
##
## ## Por que isto traduz em vez de migrar as 14 telas
##
## O caminho "certo de manual" seria declarar ações no `[input]` e trocar os 108
## `match e.keycode` por `evento.is_action_pressed(...)`. São 108 edições em
## código que já está medido, e cada uma pode errar calada: um `match` com um
## ramo trocado continua compilando, continua passando a suíte, e só aparece
## quando o jogador aperta aquela tecla naquela tela.
##
## Este arquivo faz o contrário: ele **troca o evento na porta**. A tela recebe
## `Controles.traduzir(evento)` antes de qualquer coisa, e o que chega ao `match`
## é sempre a tecla CANÔNICA do verbo — a de fábrica. Quem escolheu jogar com
## I/J/K/L aperta I, o tradutor entrega KEY_UP, e os 108 ramos continuam
## exatamente como estavam, sem ninguém reescrever um só.
##
## Custo: uma linha por tela. Ganho que não estava no pedido: o controle passa a
## funcionar em TODA tela que recebeu a linha, porque o botão também traduz para
## a tecla canônica. Antes, só o mapa-múndi ouvia um controle.
##
## ## O que NÃO foi medido, e está declarado para ninguém confundir
##
## **Não há controle nesta máquina.** A tabela de tradução é testada como função
## pura (`tests/OpcoesTests.gd`): dado o botão, sai a tecla certa. Que um
## controle físico de verdade produza esses botões é coisa que nenhum teste
## daqui viu. O manche analógico não está mapeado de propósito — ele não é
## botão, é eixo que chega dezenas de vezes por segundo, e inventar a borda
## ("passou da zona morta, então é um toque") sem um controle na mão para medir
## seria escrever defeito com cara de recurso. O direcional de setas (d-pad) é
## botão e está mapeado.
##
## ## Os atalhos de letra de cada tela continuam fixos
##
## R, M, B, Q, E, F e Tab fazem coisas próprias em telas próprias (abrir a rede,
## mapa, batalha, folhear personagem, seguir fronteira). Eles não entram na
## lista de troca: são atalhos de uma tela só, e o jogador que remapear "cima"
## para M não perde o mapa — porque o que chega à tela é a tecla canônica, e o
## ramo do M só dispara se nenhum verbo tiver tomado o M para si.

## Onde as escolhas do jogador moram. É a `Opcoes` quem grava o arquivo; aqui
## só se diz o que gravar — o mesmo arranjo da `PartyLoadout`, que não sabe
## desenhar tela e as telas não sabem gravar save.

## Os verbos do jogo, em ordem de tela.
##
## `canonica` é a tecla de fábrica, e é ela que sai do tradutor: trocar esta
## lista sem trocar os `match` das telas é o único jeito de quebrar isto, e é
## por isso que a suíte confere verbo por verbo que a canônica está entre as
## teclas de fábrica.
const VERBOS := [
	{
		"id": "cima", "nome": "Cima",
		"canonica": KEY_UP, "teclas": [KEY_UP, KEY_W],
		"botoes": [JOY_BUTTON_DPAD_UP],
	},
	{
		"id": "baixo", "nome": "Baixo",
		"canonica": KEY_DOWN, "teclas": [KEY_DOWN, KEY_S],
		"botoes": [JOY_BUTTON_DPAD_DOWN],
	},
	{
		"id": "esquerda", "nome": "Esquerda",
		"canonica": KEY_LEFT, "teclas": [KEY_LEFT, KEY_A],
		"botoes": [JOY_BUTTON_DPAD_LEFT],
	},
	{
		"id": "direita", "nome": "Direita",
		"canonica": KEY_RIGHT, "teclas": [KEY_RIGHT, KEY_D],
		"botoes": [JOY_BUTTON_DPAD_RIGHT],
	},
	{
		"id": "confirmar", "nome": "Confirmar",
		"canonica": KEY_ENTER, "teclas": [KEY_ENTER, KEY_KP_ENTER, KEY_SPACE],
		"botoes": [JOY_BUTTON_A],
	},
	{
		"id": "cancelar", "nome": "Voltar",
		"canonica": KEY_ESCAPE, "teclas": [KEY_ESCAPE, KEY_BACKSPACE],
		"botoes": [JOY_BUTTON_B],
	},
	{
		## A pausa tem tecla PRÓPRIA, e não é o Esc. O Esc abre a pausa só onde
		## não há nada para cancelar (ver `MenuDePausa`): em combate ele é o
		## "voltar" do menu de ações, e roubar isso dele seria trocar um gesto
		## que o jogador já aprendeu.
		"id": "pausa", "nome": "Pausa",
		"canonica": KEY_F10, "teclas": [KEY_F10],
		"botoes": [JOY_BUTTON_START],
	},
	{
		"id": "rede", "nome": "Ver a rede",
		"canonica": KEY_P, "teclas": [KEY_P],
		"botoes": [JOY_BUTTON_Y],
	},
	{
		"id": "centrar", "nome": "Centralizar a câmera",
		"canonica": KEY_C, "teclas": [KEY_C, KEY_HOME],
		"botoes": [JOY_BUTTON_RIGHT_STICK],
	},
	{
		"id": "aproximar", "nome": "Aproximar",
		"canonica": KEY_EQUAL, "teclas": [KEY_EQUAL, KEY_KP_ADD, KEY_PAGEUP],
		"botoes": [JOY_BUTTON_RIGHT_SHOULDER],
	},
	{
		"id": "afastar", "nome": "Afastar",
		"canonica": KEY_MINUS, "teclas": [KEY_MINUS, KEY_KP_SUBTRACT, KEY_PAGEDOWN],
		"botoes": [JOY_BUTTON_LEFT_SHOULDER],
	},
]

## Nomes de tecla em português, para a tela de opções. O que não está aqui sai
## pelo `OS.get_keycode_string`, que devolve "A", "F10", "Kp Add" — legível para
## letra e número, e é justamente nas teclas sem letra que ele fica ruim.
const NOME_DA_TECLA := {
	KEY_UP: "Seta ↑", KEY_DOWN: "Seta ↓", KEY_LEFT: "Seta ←", KEY_RIGHT: "Seta →",
	KEY_ENTER: "Enter", KEY_KP_ENTER: "Enter (num.)", KEY_SPACE: "Espaço",
	KEY_ESCAPE: "Esc", KEY_BACKSPACE: "Backspace", KEY_HOME: "Home",
	KEY_EQUAL: "=", KEY_MINUS: "−", KEY_KP_ADD: "+ (num.)",
	KEY_KP_SUBTRACT: "− (num.)", KEY_PAGEUP: "Page Up", KEY_PAGEDOWN: "Page Down",
	KEY_SHIFT: "Shift", KEY_TAB: "Tab",
}

const NOME_DO_BOTAO := {
	JOY_BUTTON_A: "A (baixo)", JOY_BUTTON_B: "B (direita)",
	JOY_BUTTON_X: "X (esquerda)", JOY_BUTTON_Y: "Y (alto)",
	JOY_BUTTON_START: "Start", JOY_BUTTON_BACK: "Select",
	JOY_BUTTON_DPAD_UP: "Direcional ↑", JOY_BUTTON_DPAD_DOWN: "Direcional ↓",
	JOY_BUTTON_DPAD_LEFT: "Direcional ←", JOY_BUTTON_DPAD_RIGHT: "Direcional →",
	JOY_BUTTON_LEFT_SHOULDER: "L1", JOY_BUTTON_RIGHT_SHOULDER: "R1",
	JOY_BUTTON_LEFT_STICK: "Manche E.", JOY_BUTTON_RIGHT_STICK: "Manche D.",
}

## verbo -> Array[int] de códigos de tecla.
## --- O MANCHE ESQUERDO -------------------------------------------------
##
## Ate 23/12/2026 o manche nao fazia NADA: `VERBOS` so lista `botoes`, e o
## direcional de um controle e botao, enquanto o manche e EIXO. Quem pegava
## o controle e empurrava o manche — que e o gesto que todo mundo tenta
## primeiro — nao via o boneco sair do lugar, e concluia que o controle nao
## funcionava.
##
## ## Zona morta COM HISTERESE, e nao um corte so
##
## Manche analogico nao volta a zero: ele descansa em 0,05 a 0,15, e o valor
## treme. Com um corte unico, a mao parada em cima do limite gera
## liga-desliga-liga dezenas de vezes por segundo — no menu isso e a seta a
## disparar sozinha. Entao sao DOIS limites: precisa de %s para ACENDER e so
## apaga abaixo de %s. A faixa entre os dois e onde o tremor morre.
##
## ## Por que 0,5 para acender e nao 0,2
##
## O manche tambem anda na diagonal. Com um limite baixo, empurrar para cima
## acende "cima" E "direita" ao menor desvio, e no menu o cursor pula duas
## casas num gesto so. 0,5 exige intencao: metade do curso.
const MANCHE_ACENDE := 0.5
const MANCHE_APAGA := 0.35

## Primeira repeticao demorada, as seguintes rapidas — o mesmo ritmo que o
## teclado do sistema usa, para a navegacao por manche e por seta parecerem
## a mesma coisa na mao de quem joga.
const MANCHE_ESPERA_MS := 420
const MANCHE_INTERVALO_MS := 110

## Qual verbo cada ponta de cada eixo aciona. O Y do manche e invertido em
## relacao a intuicao: empurrar para CIMA devolve valor NEGATIVO.
const MANCHE_VERBOS := {
	"esquerda": [JOY_AXIS_LEFT_X, -1.0],
	"direita": [JOY_AXIS_LEFT_X, 1.0],
	"cima": [JOY_AXIS_LEFT_Y, -1.0],
	"baixo": [JOY_AXIS_LEFT_Y, 1.0],
}

## Que verbos do manche estao ACESOS agora, e desde quando (ms). O estado e
## static de proposito, como o resto desta classe: ele atravessa a remontagem
## da cena no "voltar ao titulo", igual as teclas do jogador.
## A memoria de um evento so, para a traducao de eixo ser repetivel. Ver o
## comentario dentro de `traduzir`.
static var _ultimo_eixo_id: int = 0
static var _ultima_saida_eixo: InputEvent = null

static var _manche_aceso: Dictionary = {}
static var _manche_desde: Dictionary = {}
static var _manche_proximo: Dictionary = {}


static var _teclas: Dictionary = {}
## verbo -> Array[int] de botões de controle.
static var _botoes: Dictionary = {}


## Chamado pelo motor quando a classe é carregada. É o lugar do padrão agora
## que não há `_ready` para chamá-lo.
static func _static_init() -> void:
	padrao()


## Volta tudo para as teclas de fábrica.
static func padrao() -> void:
	_teclas.clear()
	_botoes.clear()
	for v: Dictionary in VERBOS:
		_teclas[String(v["id"])] = (v["teclas"] as Array).duplicate()
		_botoes[String(v["id"])] = (v["botoes"] as Array).duplicate()
	## O MANCHE TAMBEM VOLTA AO PADRAO. Sem isto, "voltar ao titulo" com o
	## manche empurrado deixava o verbo ACESO do outro lado — e, nas cobrancas,
	## um bloco contaminava o seguinte: a traducao devolvia o SOLTAR de um verbo
	## aceso em teste anterior, em vez do apertar que se pedia. Estado que
	## atravessa a remontagem da cena e vantagem desta classe; estado que
	## atravessa um "voltar ao padrao" e defeito.
	_manche_aceso.clear()
	_manche_desde.clear()
	_manche_proximo.clear()
	_ultimo_eixo_id = 0
	_ultima_saida_eixo = null


static func ids() -> Array[String]:
	var saida: Array[String] = []
	for v: Dictionary in VERBOS:
		saida.append(String(v["id"]))
	return saida


static func verbo(id: String) -> Dictionary:
	for v: Dictionary in VERBOS:
		if String(v["id"]) == id:
			return v
	return {}


static func nome(id: String) -> String:
	return String(verbo(id).get("nome", id))


static func canonica(id: String) -> int:
	return int(verbo(id).get("canonica", 0))


static func teclas(id: String) -> Array:
	return (_teclas.get(id, []) as Array).duplicate()


static func botoes(id: String) -> Array:
	return (_botoes.get(id, []) as Array).duplicate()


## Que verbo essa tecla aciona, ou "" se nenhum.
static func verbo_da_tecla(codigo: int) -> String:
	for id: String in _teclas:
		if (_teclas[id] as Array).has(codigo):
			return id
	return ""


static func verbo_do_botao(botao: int) -> String:
	for id: String in _botoes:
		if (_botoes[id] as Array).has(botao):
			return id
	return ""


## O NOME da tecla, para a tela de opções.
static func texto_da_tecla(codigo: int) -> String:
	if NOME_DA_TECLA.has(codigo):
		return String(NOME_DA_TECLA[codigo])
	var s := OS.get_keycode_string(codigo)
	return s if s != "" else "tecla %d" % codigo


static func texto_do_botao(botao: int) -> String:
	if NOME_DO_BOTAO.has(botao):
		return String(NOME_DO_BOTAO[botao])
	return "botão %d" % botao


## Como a linha do verbo aparece na tela de opções.
static func texto_do_verbo(id: String) -> String:
	var partes: Array[String] = []
	for t: int in teclas(id):
		partes.append(texto_da_tecla(t))
	for b: int in botoes(id):
		partes.append(texto_do_botao(b))
	return " · ".join(partes) if not partes.is_empty() else "—"


## O jogador escolheu uma tecla nova para o verbo. Devolve "" se deu, ou o
## MOTIVO em português se não deu — a tela mostra o motivo, porque recusa calada
## é o defeito que esta casa já pagou mais de uma vez.
##
## A tecla nova SUBSTITUI a lista do verbo: uma tecla por verbo é o que o
## jogador vê na tela e é o que ele espera depois de apertar. As alternativas de
## fábrica (W além da seta, Espaço além do Enter) existem para quem nunca
## abriu esta tela; quem abriu e escolheu, escolheu uma.
static func trocar_tecla(id: String, codigo: int) -> String:
	if not _teclas.has(id):
		return "Esse comando não existe."
	if codigo == 0:
		return "Essa tecla não serve."
	var dono := verbo_da_tecla(codigo)
	if dono == id:
		_teclas[id] = [codigo]
		return ""
	if dono != "":
		## Tirar a tecla de quem a tinha é o certo — duas coisas na mesma tecla
		## é o jogador apertando e vendo as duas acontecerem. Mas tirar a ÚLTIMA
		## tecla de um verbo deixaria o jogo sem como fazer aquilo, e "voltar"
		## sem tecla é jogador preso numa tela. Então recusa, dizendo qual é.
		var sobra := (_teclas[dono] as Array).duplicate()
		sobra.erase(codigo)
		if sobra.is_empty():
			return "Essa tecla é a única de “%s”." % nome(dono)
		_teclas[dono] = sobra
	_teclas[id] = [codigo]
	return ""


static func trocar_botao(id: String, botao: int) -> String:
	if not _botoes.has(id):
		return "Esse comando não existe."
	var dono := verbo_do_botao(botao)
	if dono == id:
		_botoes[id] = [botao]
		return ""
	if dono != "":
		var sobra := (_botoes[dono] as Array).duplicate()
		sobra.erase(botao)
		if sobra.is_empty():
			return "Esse botão é o único de “%s”." % nome(dono)
		_botoes[dono] = sobra
	_botoes[id] = [botao]
	return ""


## O EVENTO QUE A TELA VAI LER.
##
## Devolve o mesmo evento quando não há nada para traduzir — e isso é o caso
## comum, inclusive com as teclas de fábrica, porque a canônica se traduz em si
## mesma. Só quando o jogador trocou alguma coisa é que sai um evento novo.
##
## Cuidado que já custou um defeito em outro lugar deste projeto: o evento novo
## tem `physical_keycode` e `key_label` ZERADOS. A `MundoScreen` pergunta pelo
## `physical_keycode` para seguir a fronteira (F), e um evento traduzido que
## carregasse o código físico original faria duas coisas ao mesmo tempo: o verbo
## que o jogador pediu e o atalho da tela, com uma tecla só.
static func traduzir(evento: InputEvent) -> InputEvent:
	if evento is InputEventKey:
		var e := evento as InputEventKey
		var id := verbo_da_tecla(e.keycode)
		if id == "":
			return evento
		var alvo := canonica(id)
		if alvo == e.keycode:
			return evento
		var novo := InputEventKey.new()
		novo.keycode = alvo
		novo.pressed = e.pressed
		novo.echo = e.echo
		novo.shift_pressed = e.shift_pressed
		novo.ctrl_pressed = e.ctrl_pressed
		novo.alt_pressed = e.alt_pressed
		novo.meta_pressed = e.meta_pressed
		novo.device = e.device
		return novo
	if evento is InputEventJoypadButton:
		var b := evento as InputEventJoypadButton
		var id_b := verbo_do_botao(b.button_index)
		if id_b == "":
			return evento
		var tecla := InputEventKey.new()
		tecla.keycode = canonica(id_b)
		tecla.pressed = b.pressed
		tecla.echo = false
		tecla.device = b.device
		return tecla
	if evento is InputEventJoypadMotion:
		## TRADUCAO REPETIVEL PARA O MESMO EVENTO, e sem isto ela nao era.
		##
		## Achado do Diretor em 23/12/2026, horas depois de eu escrever isto: a
		## decisao do limiar MUDA ESTADO (e a histerese que precisa saber onde
		## estava), entao o primeiro que perguntasse CONSUMIA a travessia e o
		## segundo via "nada mudou". Uma tela com `_input` e `_unhandled_input`
		## perdia o toque no segundo, calada. Ele teve de por `SomDeInterface` a
		## ignorar eixo para contornar — ou seja, o meu defeito estava a espalhar
		## remendo pelas telas dos outros.
		##
		## A memoria de UM evento resolve: o motor entrega a MESMA instancia a
		## todos os ouvintes, entao perguntar duas vezes pelo mesmo evento devolve
		## a mesma resposta, e a travessia so e decidida uma vez. Funcao de
		## traducao tem de ser pergunta, nao consumo.
		var id_evento := evento.get_instance_id()
		if id_evento == _ultimo_eixo_id:
			return _ultima_saida_eixo if _ultima_saida_eixo != null else evento
		_ultimo_eixo_id = id_evento
		_ultima_saida_eixo = null
		## A BORDA: um empurrao vira UM toque. O evento de eixo chega muitas
		## vezes enquanto o manche se move, e traduzir cada um daria uma rajada
		## de teclas num gesto so. So a TRAVESSIA do limite vira tecla.
		##
		## Devolve o evento original quando nao houve travessia — e nao `null` —
		## porque quem chama poe o resultado direto no `match`, e `null` ali
		## derruba a tela. Evento de eixo que nenhuma tela entende e ignorado,
		## que e o que se quer.
		var m := evento as InputEventJoypadMotion
		for id: String in MANCHE_VERBOS:
			var par: Array = MANCHE_VERBOS[id]
			if int(par[0]) != m.axis:
				continue
			## DECIDE PELO VALOR DO EVENTO, e nao pelo eixo do aparelho.
			##
			## A primeira versao perguntava `manche_aceso(id)`, que le
			## `Input.get_joy_axis`. Funcionou na sonda por acidente de ORDEM: la o
			## evento tinha sido injetado antes, e o eixo ja estava movido. Um evento
			## traz o proprio valor — ignora-lo para ir perguntar ao aparelho e
			## responder a outra pergunta, e torna a traducao impossivel de conferir
			## nesta maquina, que nao tem controle.
			var antes := bool(_manche_aceso.get(id, false))
			var depois := manche_acenderia(id, m.axis_value * float(par[1]))
			if depois == antes:
				continue
			var k := InputEventKey.new()
			k.keycode = canonica(id)
			k.pressed = depois
			k.echo = false
			k.device = m.device
			_ultima_saida_eixo = k
			return k
	return evento


## QUEM AVISAR quando o jogador pedir pausa. O `TacticsScene` põe o método dele
## aqui no `_montar_hud`; as telas não sabem que isso existe, porque todas já
## chamam `na_porta` na primeira linha do tratamento de tecla.
##
## A alternativa era cada tela conhecer o menu de pausa e abri-lo, e aí abrir a
## pausa de uma tela nova dependeria de alguém LEMBRAR. Esta casa já pagou duas
## vezes por "tela pronta que ninguém alcança".
##
## É `Callable` e não sinal porque classe estática não tem instância para emitir.
## E é conferido com `is_valid()` antes de chamar: depois de "voltar ao título" a
## cena foi remontada, e o recado guardado aponta para um nó que já não existe —
## chamar um `Callable` morto derruba o jogo na primeira tecla.
static var ao_pedir_pausa := Callable()


## A PORTA de toda tela: traduz o evento e repara se o jogador pediu pausa.
##
## `traduzir` continua puro e é o que a suíte mede. Este devolve a mesma coisa e
## avisa — a separação existe para que o teste da tabela de teclas não dependa
## de sinal nenhum.
static func na_porta(evento: InputEvent) -> InputEvent:
	if _pediu_pausa(evento) and ao_pedir_pausa.is_valid():
		ao_pedir_pausa.call()
	return traduzir(evento)


static func _pediu_pausa(evento: InputEvent) -> bool:
	if evento is InputEventKey:
		var e := evento as InputEventKey
		return e.pressed and not e.echo and verbo_da_tecla(e.keycode) == "pausa"
	if evento is InputEventJoypadButton:
		var b := evento as InputEventJoypadButton
		return b.pressed and verbo_do_botao(b.button_index) == "pausa"
	return false


## Pergunta direta, para quem quer saber se o jogador pediu um verbo sem passar
## pelo `match` de tecla. A `VilaCena` e o mapa leem tecla SEGURADA, e tecla
## segurada não é evento: é `Input.is_key_pressed`, que não passa por tradutor
## nenhum. Então quem lê segurado pergunta aqui.
static func segurado(id: String) -> bool:
	for t: int in teclas(id):
		if Input.is_key_pressed(t as Key):
			return true
	for b: int in botoes(id):
		if Input.is_joy_button_pressed(0, b as JoyButton):
			return true
	## O MANCHE ENTRA AQUI, e e este o ponto que faz a caminhada funcionar sem
	## mexer numa unica tela: a vila e o mapa-mundi ja perguntam por aqui a cada
	## quadro. Ligar o manche no evento resolveria o menu e deixaria o boneco
	## parado, que e metade do pedido.
	if manche_aceso(id):
		return true
	return false


## O manche esta empurrado neste verbo, AGORA? Le o eixo direto e aplica a
## histerese: quem ja esta aceso so apaga abaixo do limite de baixo.
##
## Nao pergunta por evento nenhum — e consulta de estado, como
## `Input.is_key_pressed`. Por isso serve tanto a quem le por quadro quanto a
## quem quer saber "ainda esta empurrado?" depois de uma borda.
static func manche_aceso(id: String) -> bool:
	if not MANCHE_VERBOS.has(id):
		return false
	var par: Array = MANCHE_VERBOS[id]
	return manche_acenderia(id,
		Input.get_joy_axis(0, int(par[0]) as JoyAxis) * float(par[1]))


## A DECISAO DO LIMIAR, SEPARADA DA LEITURA DO EIXO — e a separacao existe por
## um motivo de verificacao, nao de estilo.
##
## Nao ha controle nesta maquina. `Input.parse_input_event` move o estado do
## motor de verdade (medido com `tools/_sonda_manche.gd`), mas so no quadro
## SEGUINTE: ele e enfileirado. Cobranca sincrona que injetasse e lesse na
## mesma linha veria o eixo em zero e passaria verde sobre nada — cobranca que
## nao pode reprovar.
##
## Com o limiar numa funcao PURA, zona morta, histerese e diagonal conferem-se
## com valores, sem motor e sem hardware. O que fica por conferir assim e so a
## leitura do eixo em si, e essa a sonda ja mediu.
##
## MUDA ESTADO, apesar do nome parecer pergunta: e aqui que o verbo acende e
## apaga, porque a histerese precisa de saber em que estado estava.
static func manche_acenderia(id: String, valor: float) -> bool:
	var limite: float = MANCHE_APAGA if bool(_manche_aceso.get(id, false)) \
		else MANCHE_ACENDE
	var agora := valor >= limite
	_marcar_manche(id, agora)
	return agora


## Guarda o estado e o relogio da repeticao. Separado de `manche_aceso` para
## a leitura por quadro e a borda por evento gravarem no MESMO lugar: dois
## estados paralelos divergiriam, e o menu veria uma seta presa.
static func _marcar_manche(id: String, aceso: bool) -> void:
	var antes := bool(_manche_aceso.get(id, false))
	if aceso == antes:
		return
	_manche_aceso[id] = aceso
	if aceso:
		_manche_desde[id] = Time.get_ticks_msec()
		_manche_proximo[id] = Time.get_ticks_msec() + MANCHE_ESPERA_MS
	else:
		_manche_desde.erase(id)
		_manche_proximo.erase(id)


## A REPETICAO EM MENU, que precisa de relogio e por isso nao cabe em evento.
##
## Godot manda `InputEventJoypadMotion` so quando o VALOR MUDA. Manche
## empurrado e parado no canto nao manda mais nada — entao nao ha fluxo de
## eventos onde pendurar a repeticao, e ela tem de ser batida por quem tem
## quadro. A tela chama isto no `_process` e nao precisa saber mais nada: o
## evento injetado entra pela mesma porta das teclas e cai no `match` que ja
## existe, que e a estrategia deste arquivo inteiro.
##
## LIMITE DECLARADO: injeta evento GLOBAL. Quem chamar isto numa tela que
## tambem le o manche por quadro recebe as duas coisas — o passo continuo E o
## toque repetido. Por isso quem anda (vila, mapa) NAO chama; so quem navega
## lista chama.
static func bombear() -> void:
	var agora := Time.get_ticks_msec()
	for id: String in MANCHE_VERBOS:
		if not manche_aceso(id):
			continue
		if agora < int(_manche_proximo.get(id, 0)):
			continue
		_manche_proximo[id] = agora + MANCHE_INTERVALO_MS
		var baixa := InputEventKey.new()
		baixa.keycode = canonica(id)
		baixa.pressed = true
		Input.parse_input_event(baixa)
		var alta := InputEventKey.new()
		alta.keycode = canonica(id)
		alta.pressed = false
		Input.parse_input_event(alta)


## O verbo de quem tem ESTA tecla como canônica. Pergunta à tabela de fábrica, e
## não ao que o jogador escolheu — é por isso que ela existe separada da
## `verbo_da_tecla`: depois de remapear "cima" para I, a seta ↑ não é mais tecla
## de verbo nenhum, mas continua sendo a CANÔNICA de "cima", e é por ela que o
## resto do código pergunta.
static func verbo_da_canonica(codigo: int) -> String:
	for v: Dictionary in VERBOS:
		if int(v["canonica"]) == codigo:
			return String(v["id"])
	return ""


## De que verbo esta tecla é alternativa DE FÁBRICA (o W de "cima", o Espaço de
## "confirmar"), ou "".
static func _de_fabrica(codigo: int) -> String:
	for v: Dictionary in VERBOS:
		if (v["teclas"] as Array).has(codigo):
			return String(v["id"])
	return ""


## TECLA SEGURADA, para quem lê a cada quadro em vez de por evento.
##
## A caminhada da vila e do mapa-múndi não são eventos: elas perguntam, em todo
## quadro, se a seta está apertada — e é essa diferença que faz o boneco andar
## contínuo em vez de dar um passo por toque. Tecla segurada NÃO passa por
## `na_porta`, então sem esta função o jogador que remapeasse as setas veria a
## tela de opções aceitar a troca e o boneco continuar obedecendo à seta antiga:
## a pior forma de recusa, a que não diz nada.
##
## Recebe a tecla DE FÁBRICA que o código já citava, e responde pelo verbo dela.
## Tecla que não é de verbo nenhum (o Shift da câmera) é perguntada direto.
static func canonica_segurada(codigo: int) -> bool:
	var id := verbo_da_canonica(codigo)
	if id != "":
		return segurado(id)
	var fab := _de_fabrica(codigo)
	if fab != "":
		## Alternativa de fábrica só vale enquanto continuar ligada ao MESMO
		## verbo: quem mudou "confirmar" para W não quer que W ande para cima.
		return verbo_da_tecla(codigo) == fab and Input.is_key_pressed(codigo as Key)
	return Input.is_key_pressed(codigo as Key)


static func para_dicionario() -> Dictionary:
	var t: Dictionary = {}
	var b: Dictionary = {}
	for id: String in _teclas:
		t[id] = (_teclas[id] as Array).duplicate()
	for id: String in _botoes:
		b[id] = (_botoes[id] as Array).duplicate()
	return {"teclas": t, "botoes": b}


## Lê o que foi gravado. Campo que falta fica no padrão — save de uma versão que
## não tinha um verbo não pode deixar esse verbo sem tecla nenhuma, que é
## jogador sem como confirmar.
static func de_dicionario(d: Dictionary) -> void:
	padrao()
	var t := d.get("teclas", {}) as Dictionary
	for id: String in t.keys():
		if not _teclas.has(id):
			continue
		var lista := _limpar(t[id])
		if not lista.is_empty():
			_teclas[id] = lista
	var b := d.get("botoes", {}) as Dictionary
	for id: String in b.keys():
		if not _botoes.has(id):
			continue
		_botoes[id] = _limpar(b[id])


## Arquivo editável na mão é arquivo que chega torto: lista com texto dentro,
## número quebrado, repetido. Sai inteiro ou sai vazio, e vazio cai no padrão.
static func _limpar(cru: Variant) -> Array:
	var saida: Array = []
	if not (cru is Array):
		return saida
	for item: Variant in cru as Array:
		if item is float or item is int:
			var n := int(item)
			if n > 0 and not saida.has(n):
				saida.append(n)
	return saida
