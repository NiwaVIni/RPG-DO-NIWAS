class_name GatilhosDaCampanha
extends RefCounted

## ONDE cada cena da campanha acontece — a ponte entre o roteiro da Umbraluna e
## os lugares que o jogo já tem.
##
## Entrou em 05/11/2026. A `Campanha` guarda em que ponto a história está e a
## `FalasDaCampanha` guarda o que se diz; faltava a terceira pergunta, que é a
## única que o motor sabe responder sozinho: **o jogador acabou de chegar num
## lugar — tem cena devida aqui?**
##
## ## Os oito lugares são REAIS, e foram conferidos um a um
##
## O pacote é explícito em que as arenas e regiões "devem ser confirmadas e
## mapeadas a IDs reais na integração", e a salvaguarda §10 proíbe inventar
## lugar novo. Então nenhum id abaixo foi escolhido por parecer bonito: cada um
## existe em `Vilas.VILAS`, e em quatro deles o NPC que FALA na cena também já
## existia antes da Umbraluna — o Cartógrafo é `marcos_cartografo`, a
## Lanterneira é `corvan_lanterneira`, o Intendente da Sentinela é
## `kernvalt_guarda_loja`, e o Garoto da carroça é `corvan_garoto`.
##
## Três ids saem do próprio texto do pacote, que nomeia o lugar: "A lente do
## Lago de Vidro" (VI), "Necropole das Areias" (VII) e a geleira da forja
## (VIII).
##
## ## Por que a regra de disparo é a CHEGADA, e não o capítulo atual
##
## A primeira versão disparava a cena quando o lugar fosse o do
## `capitulo_atual()`. Ela trava: `capitulo_atual()` anda quando um capítulo
## FECHA, capítulo fecha na batalha dele, e a batalha dos capítulos ainda não
## está roteada (ver a seção seguinte). Com aquela regra, a cena do capítulo I
## tocaria e as outras sete nunca tocariam — e o defeito apareceria como
## silêncio, não como erro.
##
## A regra que ficou usa só o que existe hoje: **a cena de um capítulo toca
## quando o jogador chega ao lugar dela, uma vez, e desde que as cenas dos
## capítulos anteriores já tenham tocado.** A ordem continua sendo respeitada,
## sem depender de nada que ainda não foi construído, e o modo de falhar é uma
## cena que ESPERA — nunca uma cena que toca na hora errada.
##
## ## Por que NÃO existe aqui um mapa de vitória
##
## As cenas de pós-batalha (`m01_cartografo_pos` e as outras seis) não são
## disparadas por este arquivo, e isso é decisão medida, não esquecimento.
##
## O caminho óbvio seria "quando o chefe do capítulo cair, toca a cena de
## fechamento". Fui olhar onde os dez chefes estão colocados hoje, em
## `Vilas.VILAS`, e eles estão — mas não onde o pacote propõe:
##
## | chefe | capítulo no pacote | onde ele está hoje |
## |---|---|---|
## | `Colosso_Elite` | I, no Passo | `santuario_raizes` |
## | `Vhorn_o_Rei_Vespa` | IV, área vulcânica | `santuario_raizes` |
## | `Colosso_Ancestral` | VII, Necrópole | `cidadela_cinza` |
## | `A_Mae_Esporo_Antiga` | III | `santuario_raizes` |
## | `A_Boca_da_Enseada`, `Kaelor_o_Contramestre`, `A_Coroa_Afogada` | V e VI | `observatorio_mares` |
## | `O_Cantor_de_Pedra` | VII | `necropole_areias` |
## | `Ysbra_a_Wyrm_Branca` | VIII | `forja_geleira` |
##
## Ligar a cena ao chefe faria a fala de fechamento do capítulo I — que é sobre
## o Passo das Caravanas — tocar dentro do Santuário das Raízes. A alternativa,
## disparar em QUALQUER vitória no lugar, faria a cena de fechamento tocar
## quando o jogador matasse um bicho de ronda qualquer.
##
## O que falta não é código: é a decisão de rota, que o próprio pacote deixa
## para confirmação e que muda a dificuldade de três masmorras. **Cena que
## espera é consertável; cena que toca no lugar errado é um defeito que o
## jogador lê como história.**
##
## E o segundo motivo, que vale dizer junto: hoje a batalha de uma VILA não
## volta para a vila. Só masmorra volta (`TacticsScene._voltar_a_masmorra`, que
## só guarda a volta quando `Vilas.e_masmorra`); vila devolve ao mapa-múndi.
## Quatro dos oito lugares de capítulo são vila, então metade das cenas de
## pós-batalha não teria onde acontecer mesmo com a rota decidida.

## O Porto das Velas, onde o prólogo entrega o controle ao jogador.
const LUGAR_DAS_DOCAS := "selane_docas"

## Capítulo -> id do lugar onde a cena dele acontece.
const LUGAR_DO_CAPITULO := {
	"c1_linha_que_falta": "marcos_posto",
	"c2_debaixo_do_ferro": "corvan_bocamina",
	"c3_pomar_de_duas_chuvas": "pomar_alto",
	"c4_muralha_por_dentro": "kernvalt_guarda",
	"c5_mare_que_lembra": "observatorio_mares",
	"c6_rainha_do_outro_lado": "lago_de_vidro",
	"c7_cancao_sem_voz": "necropole_areias",
	"c8_outra_aurethis": "forja_geleira",
}


## Missão secundária -> o lugar onde ela COMEÇA.
##
## Duas delas (`sq04_fogo` e `sq05_carta`) acontecem em dois lugares, e o
## pacote escreve os dois: "Águas da Bruma / Pinho Branco" e "Porto das Velas /
## Sentinela Rubra". Aqui fica só o PRIMEIRO, porque esta tabela responde a uma
## pergunta só — onde a missão é oferecida. O segundo lugar é onde ela
## continua, e continuar ainda não existe (ver o fim deste arquivo).
##
## Duas missões começam num lugar que também é de capítulo: a `sq02_mapa` no
## `marcos_posto` (capítulo I) e a `sq01_lanterna` no `corvan_bocamina`
## (capítulo II). Não há disputa: o capítulo tem prioridade na chegada, e a
## missão só é oferecida numa visita em que não haja capítulo devido — na
## prática, na segunda vez que o jogador entra. Isso sai de graça da ordem em
## que `TacticsScene._cena_da_campanha` pergunta, e não de uma regra à parte.
const LUGAR_DA_MISSAO := {
	"sq01_lanterna": "corvan_bocamina",
	"sq02_mapa": "marcos_posto",
	"sq03_pomar": "pomar_alto",
	"sq04_fogo": "aguas_bruma",
	"sq05_carta": "selane_docas",
}


## A missão que começa neste lugar, ou vazio.
static func missao_do_lugar(lugar: String) -> String:
	for missao: Variant in LUGAR_DA_MISSAO.keys():
		if String(LUGAR_DA_MISSAO[missao]) == lugar:
			return String(missao)
	return ""


## A missão que deve ser OFERECIDA ao chegar em `lugar`, ou vazio.
##
## Vazio quando o lugar não oferece missão nenhuma, e também quando o jogador
## já a encontrou — aberta ou fechada. Encontrar é um evento de uma vez só;
## quem chama abre a missão e toca `cena_de_inicio`.
static func missao_de_chegada(lugar: String, campanha: Campanha) -> String:
	if campanha == null:
		return ""
	var missao := missao_do_lugar(lugar)
	if missao.is_empty():
		return ""
	if not campanha.estado_da_missao(missao).is_empty():
		return ""
	if FalasDaCampanha.cena_de_inicio(missao).is_empty():
		return ""
	return missao


## Missão -> o morador com quem ela se FECHA (id do diálogo dele em `Vilas`).
##
## Não é sempre quem a abre, e não é sempre no mesmo lugar. A `sq05_carta`
## começa no Porto das Velas, pela boca da Mestra do cais, e fecha com o
## **Recruta**, na Sentinela Rubra — o pacote escreve "Porto das Velas /
## Sentinela Rubra" justamente porque ela atravessa os dois. As outras quatro
## fecham com quem as abriu.
##
## Os cinco ids foram conferidos contra `Vilas.VILAS` — o contêiner inteiro, e
## não `ordem()`, porque três destes moradores vivem em interiores.
const DONO_DA_MISSAO := {
	"sq01_lanterna": "corvan_lanterneira",
	"sq02_mapa": "marcos_cartografo",
	"sq03_pomar": "pomar_alto_2",
	"sq04_fogo": "aguas_bruma_1",
	"sq05_carta": "kernvalt_recruta",
}


## A missão que este morador está esperando fechar, ou vazio.
##
## Só devolve missão ABERTA: fechada já não tem o que perguntar, e não
## encontrada ainda não foi oferecida. É isto que impede o painel de escolha de
## reabrir a decisão depois de tomada.
static func missao_a_fechar(dialogo_id: String, campanha: Campanha) -> String:
	if campanha == null:
		return ""
	for missao: Variant in DONO_DA_MISSAO.keys():
		if String(DONO_DA_MISSAO[missao]) != dialogo_id:
			continue
		var id := String(missao)
		if campanha.estado_da_missao(id) != Campanha.MISSAO_ABERTA:
			return ""
		if FalasDaCampanha.opcoes_da_missao(id).is_empty():
			return ""
		return id
	return ""


## O capítulo que acontece neste lugar, ou vazio quando o lugar não é de
## capítulo nenhum — que é o caso da grande maioria dos lugares do jogo.
static func capitulo_do_lugar(lugar: String) -> String:
	for capitulo: Variant in LUGAR_DO_CAPITULO.keys():
		if String(LUGAR_DO_CAPITULO[capitulo]) == lugar:
			return String(capitulo)
	return ""


## A cena que o jogador deve ver ao chegar em `lugar`, ou vazio.
##
## Vazio é a resposta normal: o jogo tem 59 lugares e oito deles têm cena. As
## três razões de vazio são diferentes e nenhuma é erro — lugar que não é de
## capítulo, cena já vista, e capítulo anterior ainda não visto.
static func cena_de_chegada(lugar: String, campanha: Campanha) -> String:
	if campanha == null:
		return ""
	## O fim do prólogo vem ANTES de tudo. A conversa das docas é a cena em que
	## o jogador recebe o controle pela primeira vez, e ela acontece no mesmo
	## Porto das Velas onde a `sq05_carta` começa. Sem esta linha, quem chegasse
	## ao porto conheceria a missão da carta antes de saber que uma carta
	## chegou.
	if lugar == LUGAR_DAS_DOCAS and campanha.comecou() 			and not campanha.cena_vista(FalasDaCampanha.CENA_DAS_DOCAS):
		return FalasDaCampanha.CENA_DAS_DOCAS
	var capitulo := capitulo_do_lugar(lugar)
	if capitulo.is_empty():
		return ""
	var cena := FalasDaCampanha.cena_do_capitulo(capitulo)
	if cena.is_empty() or campanha.cena_vista(cena):
		return ""
	if not _anteriores_vistos(capitulo, campanha):
		return ""
	return cena


## Todas as cenas dos capítulos ANTES deste já foram vistas?
##
## Varre `Campanha.CAPITULOS`, que é a ordem do roteiro, e para no capítulo
## pedido. Um capítulo sem cena na tabela não bloqueia ninguém: ele não tem o
## que ser visto, e tratá-lo como pendente travaria a campanha inteira numa
## lacuna de texto.
static func _anteriores_vistos(capitulo: String, campanha: Campanha) -> bool:
	for antes: Variant in Campanha.CAPITULOS:
		var id := String(antes)
		if id == capitulo:
			return true
		var cena := FalasDaCampanha.cena_do_capitulo(id)
		if not cena.is_empty() and not campanha.cena_vista(cena):
			return false
	## Capítulo que não está em `Campanha.CAPITULOS` não tem "anteriores", e
	## chegar aqui quer dizer que as duas tabelas discordam.
	return false


## --- O que falta nas missões secundárias ---
##
## A missão ABRE e a conversa de entrada toca. Ela não FECHA, e o motivo é
## outro dos dois dos capítulos: fechar exige a ESCOLHA, e escolher exige uma
## tela de duas opções que o jogo não tem — a caixa de diálogo é linear, e os
## únicos painéis com seleção são a loja e a estalagem, que escolhem item.
##
## Os PASSOS também não existem: decifrar três padrões de luz, proteger a
## equipe de levantamento, conter a criatura sem destruir as sementes. Cada
## missão é uma hora de jogo no pacote, e o que está montado aqui é o começo e
## o fim dela.
##
## Por isso a escolha NÃO foi ligada à conversa de entrada. Oferecer as duas
## opções logo depois do "olá" transformaria uma missão de uma hora em duas
## caixas de texto, e o pior disso não é ser pouco: é PARECER pronto. Uma
## missão que se abre e espera é uma pendência visível; uma missão que se abre,
## pergunta e fecha em dez segundos é uma missão que alguém vai marcar como
## feita.
