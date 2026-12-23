class_name RumoDaCampanha
extends RefCounted

## PARA ONDE IR AGORA. A pergunta que o jogador novo fazia e o jogo não
## respondia (item 3.4 da lista do beta; fechado em 23/12/2026).
##
## Não guarda nada: tudo sai do que a `Campanha` já sabe — que cena foi vista,
## que capítulo fechou. Um segundo registro de "em que ponto estou" acabaria
## discordando do primeiro, que é a razão que a própria `Campanha` dá para o
## `capitulo_atual()` ser derivado.

const CENA_DA_CAMPINA := "cin02_campina"
const CENA_DA_CARROCEIRA := "cin02_carroceira"
const CENA_DA_ESTRADA := "cin03_estrada"
const CENA_DEPOIS_DA_ESTRADA := "cin03_estrada_pos"
const CENA_DO_PASSO := "m01_cartografo"
const CENA_DO_MIRANTE := "m01_mirante"
const CENA_DO_FECHO := "m01_fecho"
const CAPITULO_UM := "c1_linha_que_falta"

const CAMPINA := "ravena_praca"
const PASSO := "marcos_posto"


## {"texto", "regiao"}. `regiao` é onde o mapa-múndi põe o sinal; vazia quando
## o rumo é dentro do lugar em que já se está.
static func atual(c: Campanha) -> Dictionary:
	if c == null or not c.comecou():
		return {}
	if not c.cena_vista(CENA_DA_CAMPINA):
		return {"texto": "Saia do Porto e siga o Caminho da Enseada até a Campina do Sol.",
			"regiao": "campina_do_sol"}
	if not c.cena_vista(CENA_DEPOIS_DA_ESTRADA):
		return {"texto": "Fale com a Carroceira, na praça da Campina do Sol.",
			"regiao": "campina_do_sol"}
	if not c.capitulo_fechado(CAPITULO_UM):
		if not c.cena_vista(CENA_DO_PASSO):
			return {"texto": "Atravesse a guarita e procure o Cartógrafo no Passo das Caravanas.",
				"regiao": "campina_do_sol"}
		return {"texto": "Suba ao mirante, pela estrada no alto do Passo, e olhe a estrada nova.",
			"regiao": "campina_do_sol"}
	for capitulo: String in Campanha.CAPITULOS:
		if c.capitulo_fechado(capitulo):
			continue
		var regiao := MundoMapa.regiao_da_vila(
			String(GatilhosDaCampanha.LUGAR_DO_CAPITULO[capitulo]))
		if regiao == "":
			regiao = String(GatilhosDaCampanha.LUGAR_DO_CAPITULO[capitulo])
		var nome := String((MundoMapa.REGIOES.get(regiao, {}) as Dictionary).get("nome", ""))
		return {"texto": "Próximo capítulo: %s." % nome, "regiao": regiao} if nome != "" else {}
	return {}


## A Carroceira chega à Campina com a cena dela e fica fazendo a viagem: o Passo
## está noutra região do mapa, e a carroça é o caminho até ele antes do castelo.
static func visita_presente(id: String, c: Campanha) -> bool:
	if c == null or id != "campina_carroceira":
		return false
	return c.cena_vista(CENA_DA_CAMPINA)


static func ponto_ativo(id: String, c: Campanha) -> bool:
	if c == null or id != "mirante":
		return false
	return c.cena_vista(CENA_DO_PASSO) and not c.capitulo_fechado(CAPITULO_UM)
