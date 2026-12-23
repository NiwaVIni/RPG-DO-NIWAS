class_name Navegacao
extends RefCounted

## De onde se chega a cada tela do jogo.
##
## Existe por um defeito que este projeto já teve duas vezes, e da segunda vez
## por completo: **tela pronta que ninguém alcança.** Foram onze personagens
## acabados sem lugar nenhum que os mostrasse, e depois um mapa-múndi inteiro —
## doze regiões, rotas, viagem funcionando — que nada chamava. Nos dois casos o
## trabalho estava certo, testado e invisível.
##
## O que faltava não era teste de tela: era alguém dizer, em algum lugar
## verificável, **por onde se entra**. Enquanto isso morava só no `TacticsScene`,
## a única maneira de descobrir que uma tela estava órfã era abrir o jogo e
## procurar por ela — e ninguém procura pelo que não sabe que existe.
##
## ## Como isto é cobrado
##
## `_teste_toda_tela_e_alcancavel` NÃO lê esta tabela e confere os nomes dela.
## Ele **descobre as telas varrendo o código** (todo `class_name` que estende
## `CanvasLayer`) e exige que cada uma descoberta tenha entrada aqui. A ordem
## importa: a tabela é a resposta, a varredura é a pergunta.
##
## Consequência, e é o ponto: **a próxima tela que alguém escrever quebra o
## teste sozinha**, sem ninguém lembrar de acrescentá-la a lista nenhuma. Foi a
## lição que a Divisão 5 pagou hoje — o instrumento só acha defeito onde ele
## olha, e uma lista escrita à mão só olha para o que já se sabia.
##
## ## O formato
##
## `de` é a tela (ou o estado do jogo) de onde se chega. `como` é o gesto do
## jogador. `porta` é o sinal ou método que faz a passagem — o nome real, para
## quem for procurar achar.
##
## `""` em `de` quer dizer que a tela é a RAIZ: ela não é alcançada por outra
## porque é por onde o jogo começa. Exatamente uma tela pode ser raiz, e o
## teste cobra isso — duas raízes significa que uma delas está órfã e ninguém
## percebeu.
##
## ## A raiz mudou em 03/10/2026
##
## Era o `TacticsHUD`: o jogo abria DENTRO de uma batalha, com a interface de
## combate montada e o acampamento por cima. Quem abria o executável pela
## primeira vez não via o nome do jogo nem sabia se havia partida salva.
##
## Agora a raiz é a `TelaDeTitulo`, e as duas rotas que dependiam disso foram
## corrigidas junto: o acampamento vem do título, e o `TacticsHUD` vem da
## PREPARAÇÃO — que é de onde ele sempre veio de verdade, porque é confirmar
## quem entra em campo que monta a batalha. A tabela antiga dizia que o
## acampamento vinha do combate, o que descrevia a ordem em que as telas foram
## escritas e não a ordem em que o jogador as encontra.
const ROTAS := {
	"TelaDeTitulo": {
		"de": "", "como": "o jogo abre",
		"porta": "TacticsScene._abrir_titulo",
	},
	"FaixaDeRumo": {
		"de": "MundoScreen", "como": "sozinha, no alto, enquanto o jogador anda",
		"porta": "TacticsScene._atualizar_rumo",
	},
	"TelaFimDaDemo": {
		"de": "VilaHUD", "como": "o Capítulo I fecha (só no pacote da demo)",
		"porta": "TacticsScene._fechar_o_capitulo",
	},
	"TelaDeCreditos": {
		"de": "TelaDeTitulo", "como": "“CRÉDITOS” no menu",
		"porta": "TacticsScene._abrir_creditos",
	},
	"CampScreen": {
		"de": "TelaDeTitulo", "como": "“Continuar” ou “Novo jogo”",
		"porta": "TacticsScene._ao_escolher_no_titulo",
	},
	"TacticsHUD": {
		"de": "BattlePrepScreen", "como": "confirmar quem vai para a batalha",
		"porta": "TacticsScene._ao_confirmar_preparacao",
	},
	"ProgressionScreen": {
		"de": "CampScreen", "como": "botão “Rede de habilidades”",
		"porta": "CampScreen.abrir_rede",
	},
	"ArmoryScreen": {
		"de": "CampScreen", "como": "botão “Trocar arma”",
		"porta": "CampScreen.abrir_armas",
	},
	"MundoScreen": {
		"de": "CampScreen", "como": "botão “Mapa do mundo”",
		"porta": "CampScreen.abrir_mundo",
	},
	"BattlePrepScreen": {
		"de": "MundoScreen", "como": "escolher uma batalha da região",
		"porta": "MundoScreen.entrar_no_campo",
	},
	"VilaHUD": {
		"de": "MundoScreen", "como": "escolher o povoado da região",
		"porta": "MundoScreen.entrar_na_vila",
	},
	## DUAS PORTAS, UMA LINHA. A tabela guarda um `de` por tela, e estas duas se
	## alcançam de mais de um lugar: as opções abrem do título E da pausa, e a
	## pausa abre de qualquer tela de jogo. Fica declarado o caminho que o
	## jogador encontra PRIMEIRO — a tela de título, que é a raiz — e o outro
	## está dito no `como`. O que o teste cobra é que não haja tela solta; o que
	## esta linha promete é que existe um caminho, e esse caminho existe.
	"MenuDePausa": {
		"de": "CampScreen",
		"como": "tecla da pausa (F10 ou Start), ou Esc em combate sem seleção",
		"porta": "TacticsScene._pedir_pausa",
	},
	"TelaDeOpcoes": {
		"de": "TelaDeTitulo", "como": "opção “Opções” — e também pelo menu de pausa",
		"porta": "TacticsScene._ao_abrir_opcoes_do_titulo",
	},
	## O prólogo da Umbraluna entra ENTRE o título e o acampamento, e só na
	## primeira vez — quando `Campanha.comecou()` ainda é falso. Quem continua
	## um save anterior a 06/11 também passa por aqui, porque aquele save é de
	## um jogo em que a campanha não existia.
	##
	## Esta linha entrou porque a `ProgressionTests` reprovou: eu commitei a
	## tela sem rota, e a suíte disse o nome dela em voz alta — "sem rota:
	## TelaDeAbertura". Fica registado que a cobrança funcionou e eu é que não
	## a tinha corrido.
	"TelaDeAbertura": {
		"de": "TelaDeTitulo",
		"como": "“Novo jogo”, ou “Continuar” com a campanha ainda não começada",
		"porta": "TacticsScene._tocar_abertura",
	},
}

## A raiz: a tela por onde o jogo entra.
const RAIZ := ""


static func tem(tela: String) -> bool:
	return ROTAS.has(tela)


static func de(tela: String) -> String:
	return String((ROTAS.get(tela, {}) as Dictionary).get("de", RAIZ))


static func porta(tela: String) -> String:
	return String((ROTAS.get(tela, {}) as Dictionary).get("porta", ""))


## As telas declaradas, em ordem estável.
static func telas() -> Array:
	return ROTAS.keys()


## Todas as telas que se alcançam a partir da raiz, andando pelas rotas.
##
## É a mesma pergunta que `MundoMapa.regioes_trancadas` faz sobre o mundo, e
## pelo mesmo motivo: um grafo de navegação pode ter cada aresta certa e mesmo
## assim deixar um pedaço solto. Declarar que a tela X vem de Y não prova nada
## se ninguém chega a Y.
static func alcancaveis() -> Array[String]:
	var raizes: Array[String] = []
	for tela: String in ROTAS:
		if de(tela) == RAIZ:
			raizes.append(tela)
	var vistas: Array[String] = raizes.duplicate()
	var fila: Array[String] = raizes.duplicate()
	while not fila.is_empty():
		var atual: String = fila.pop_front()
		for tela: String in ROTAS:
			if de(tela) == atual and not vistas.has(tela):
				vistas.append(tela)
				fila.append(tela)
	return vistas
