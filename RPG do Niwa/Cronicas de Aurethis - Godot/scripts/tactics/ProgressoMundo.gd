class_name ProgressoMundo
extends RefCounted

## Onde o grupo está no mundo, o que já venceu e quanta provisão tem.
##
## ## Por que a provisão NÃO mora no `Inventory`
##
## O primeiro desenho gastava item da bolsa para viajar, porque a bolsa já é do
## grupo e a frente de combate sugeriu ligar o mapa-múndi ao que o jogador já
## entende. A ideia é boa e o lugar é errado: o `Inventory` é a bolsa de
## BATALHA — tudo que entra nele vira opção do menu de item, via
## `Inventory.como_habilidade`. Uma provisão de estrada apareceria no meio do
## combate como algo para usar num inimigo.
##
## Então a provisão fica aqui, e a mecânica é a mesma que o jogador já conhece:
## um número que se gasta e se repõe. O que não se repete é o LUGAR.
##
## ## Onde isto é salvo
##
## No mesmo `user://loadout.json` do `PartyLoadout`, sob a chave `mundo`. Dois
## arquivos de save é como dois sistemas de progressão nascem, mesmo quando os
## dados não se sobrepõem — um dia um salva e o outro não, e o jogador perde
## metade. E, pelo mesmo motivo do `PartyLoadout`, ler daqui NUNCA pode falhar:
## um save antigo ou corrompido devolve o começo da campanha em vez de derrubar
## o jogo. Ver `de_dicionario`.

## Provisão com que a campanha começa, e teto.
##
## ## O que mudou em 22/09/2026
##
## A provisão DEIXOU de ser gasta para viajar, por decisão do cliente: agora a
## viagem é a pé, andando pela pintura do mapa, e travar a estrada por comida
## seria prender o jogador num canto do mundo por dinheiro. O número continua
## aqui, continua sendo comprado no balcão e continua sendo salvo — o que falta
## é dizer o que ele FAZ em batalha, e isso é do cliente: comida não pode fechar
## ferida (só o Reger cura, ADR-018).
##
## Doze era a conta da estrada: a rota mais cara custava 4 e a mais longa
## encadeava três trechos.
const PROVISAO_INICIAL := 12
const PROVISAO_MAXIMA := 24
## Quanto vencer um campo repõe. Desde que a viagem deixou de gastar provisão,
## este é o único jeito de ganhar uma sem comprar.
const PROVISAO_POR_VITORIA := 2

## Moedas, gastas nas lojas das vilas (ver `Lojas`). Sessenta compram dez
## provisoes ou duas essencias: o bastante para o jogador entrar numa loja e
## sair com alguma coisa antes da primeira vitoria, e pouco para esvaziar o balcao.
const MOEDAS_INICIAIS := 60
const MOEDAS_POR_VITORIA := 25
const MOEDAS_MAXIMAS := 9999
## Quanto de cada item a bolsa salva leva. O mesmo espirito de `Inventory`:
## item raro e decisao, item abundante e botao.
const BOLSA_MAXIMA_POR_ITEM := 9

var regiao := MundoMapa.INICIO
var vencidos: Array[String] = []
var provisoes := PROVISAO_INICIAL
var moedas := MOEDAS_INICIAIS
## id de `Inventory.CATALOGO` -> quantidade. O que foi comprado nas lojas.
var bolsa := {}
## O que ja foi achado nas masmorras e nao volta: bau aberto e chefe vencido,
## pelo id de `Vilas` ("bau:<id>", "chefe:<id>").
var achados: Array[String] = []

## --- O que se compra e nao e item de batalha ---------------------------------
##
## Esfera e equipamento comprados no balcao esperam AQUI ate o grupo voltar ao
## acampamento: `PartyLoadout.recolher_compras` os leva para a bolsa de esferas
## e para o bau. Ficam separados da `bolsa` porque a bolsa vira menu de item
## dentro da batalha, e uma esfera no menu de item seria algo para usar num
## inimigo.
var esferas_compradas := {}
var compras_de_equipamento := {}
## Quanto cada CIDADE ja vendeu: id da vila -> {item -> quantas}. E o que faz
## uma prateleira contada acabar (`Lojas.restam`).
var comprados := {}


## Quantas unidades deste item o grupo ja levou desta cidade.
func ja_comprou(cidade: String, item: String) -> int:
	var dela: Variant = comprados.get(cidade, {})
	return int((dela as Dictionary).get(item, 0)) if dela is Dictionary else 0


func anotar_compra(cidade: String, item: String) -> void:
	if cidade == "":
		return
	if not (comprados.get(cidade, null) is Dictionary):
		comprados[cidade] = {}
	comprados[cidade][item] = ja_comprou(cidade, item) + 1


static func inicial() -> ProgressoMundo:
	return ProgressoMundo.new()


## Os meios de travessia que o grupo tem agora.
func meios() -> Array[String]:
	return MundoMapa.meios_de(vencidos)


## As regiões alcançáveis a partir de onde o grupo está, com o que ele tem.
func destinos() -> Array:
	var saida: Array = []
	for r: Dictionary in MundoMapa.rotas_de(regiao):
		var m := String(r["meio"])
		saida.append({
			"para": r["para"], "nome": r["nome"], "meio": m,
			"custo": int(r["custo"]),
			## A provisão NÃO trava mais rota nenhuma (cliente, 22/09/2026): a
			## viagem passou a ser a pé, pela pintura do mapa, e o que decide é
			## só o MEIO — barca, salvo-conduto. O `custo` das rotas continua na
			## tabela do mundo como distância escrita, e não é mais cobrado.
			"pode": meios().has(m),
			## Por que NÃO pode, para a tela poder dizer em vez de só apagar.
			## Item cinza mudo é o jeito mais rápido de o jogador achar que o
			## jogo travou.
			"motivo": _motivo(m, int(r["custo"])),
		})
	return saida


func _motivo(meio: String, _custo: int) -> String:
	if not meios().has(meio):
		return "Precisa de: %s" % String(MundoMapa.MEIOS[meio]["nome"])
	return ""


## Viaja para a região vizinha. Devolve falso quando falta o MEIO — e é a única
## coisa que pode faltar desde 22/09/2026: a provisão não trava mais estrada.
func viajar(para: String) -> bool:
	for d: Dictionary in destinos():
		if String(d["para"]) == para and bool(d["pode"]):
			regiao = para
			return true
	return false


## Registra a vitória num campo. Repõe provisão e pode destravar um meio.
func vencer(campo: String) -> void:
	if not vencidos.has(campo):
		vencidos.append(campo)
	provisoes = mini(PROVISAO_MAXIMA, provisoes + PROVISAO_POR_VITORIA)
	moedas = mini(MOEDAS_MAXIMAS, moedas + MOEDAS_POR_VITORIA)


## A bolsa com que o grupo entra numa batalha: a de sempre (`Inventory.inicial`)
## mais o que foi comprado nas lojas.
func bolsa_de_batalha() -> Inventory:
	var inv := Inventory.inicial()
	for item: String in bolsa:
		inv.guardar(item, int(bolsa[item]))
	## A PROVISÃO entra como frasco (cliente, 23/09/2026): ela deixou de ser
	## gasta na estrada em 22/09 e virou a cura fraca do jogo. O contador do
	## mundo continua sendo onde ela mora fora da luta, e aqui ele vira item.
	if provisoes > 0:
		inv.guardar(Lojas.PROVISAO, provisoes)
	return inv


## Depois da batalha, o que sobrou da bolsa comprada. Gasta-se primeiro o que
## veio de graça: o comprado so diminui quando a batalha usou mais do que a bolsa
## inicial tinha. Espolio achado em campo nao entra na bolsa salva.
func acertar_bolsa(inv: Inventory) -> void:
	if inv == null:
		return
	## O que foi comido na batalha sai do contador do mundo.
	provisoes = mini(provisoes, inv.quantidade(Lojas.PROVISAO))
	for item: String in bolsa.keys():
		var resta := mini(int(bolsa[item]), inv.quantidade(item))
		if resta > 0:
			bolsa[item] = resta
		else:
			bolsa.erase(item)


## Abre um bau de masmorra: da o que ele guarda e o marca como aberto. Devolve
## o que o grupo ganhou, escrito, ou "" se o bau ja estava aberto. Provisao vai
## para as provisoes e moeda para a bolsa de moedas; o resto entra na bolsa,
## no mesmo teto da loja. Bau nunca guarda cura: so o Reger cura.
func abrir_bau(bau: Dictionary) -> String:
	var chave := "bau:" + String(bau.get("id", ""))
	if achados.has(chave):
		return ""
	achados.append(chave)
	var ganhos: Array[String] = []
	var din := int(bau.get("moedas", 0))
	if din > 0:
		moedas = mini(MOEDAS_MAXIMAS, moedas + din)
		## O nome da moeda sai de `Economia`, e nunca escrito na mao: o bau
		## dizia "12 moedas" enquanto a loja ao lado dizia "12 aures".
		ganhos.append(Economia.quanto(din))
	var item := String(bau.get("item", ""))
	var qtd := int(bau.get("qtd", 1))
	if item == Lojas.PROVISAO:
		provisoes = mini(PROVISAO_MAXIMA, provisoes + qtd)
		ganhos.append("%d provisões" % qtd)
	elif item != "" and Lojas.pode_vender(item):
		bolsa[item] = mini(int(bolsa.get(item, 0)) + qtd, BOLSA_MAXIMA_POR_ITEM)
		ganhos.append("%d× %s" % [qtd, Lojas.nome(item)])
	return ", ".join(ganhos)


func achou(chave: String) -> bool:
	return achados.has(chave)


func marcar(chave: String) -> void:
	if not achados.has(chave):
		achados.append(chave)


func venceu(campo: String) -> bool:
	return vencidos.has(campo)


## Os campos da região atual que ainda não foram vencidos.
func campos_pendentes() -> Array[String]:
	var saida: Array[String] = []
	if not MundoMapa.existe(regiao):
		return saida
	for campo: String in MundoMapa.REGIOES[regiao]["campos"]:
		if not vencidos.has(campo):
			saida.append(campo)
	return saida


## --- Serialização -------------------------------------------------------

func para_dicionario() -> Dictionary:
	return {"regiao": regiao, "vencidos": vencidos, "provisoes": provisoes,
		"moedas": moedas, "bolsa": bolsa.duplicate(), "achados": achados.duplicate(),
		"esferas_compradas": esferas_compradas.duplicate(),
		"compras_de_equipamento": compras_de_equipamento.duplicate(),
		"comprados": comprados.duplicate(true)}


## Nunca falha. Chave faltando, tipo errado, região que não existe mais depois
## de um redesenho do mundo — tudo cai no começo da campanha, campo a campo, em
## vez de derrubar o carregamento inteiro.
##
## O caso da REGIÃO QUE SUMIU é o que justifica a checagem uma a uma: se o mundo
## for redesenhado e uma região deixar de existir, um save que aponta para ela
## deixaria o grupo num lugar sem rotas — um jogo salvo que não anda mais, sem
## erro nenhum na tela.
static func de_dicionario(d: Variant) -> ProgressoMundo:
	var p := ProgressoMundo.new()
	if typeof(d) != TYPE_DICTIONARY:
		return p
	var dic: Dictionary = d

	var reg := String(dic.get("regiao", MundoMapa.INICIO))
	p.regiao = reg if MundoMapa.existe(reg) else MundoMapa.INICIO

	var lista: Variant = dic.get("vencidos", [])
	if typeof(lista) == TYPE_ARRAY:
		for c: Variant in lista:
			var campo := String(c)
			## Campo que não existe mais é descartado em silêncio; guardá-lo
			## faria `meios_de` conceder um meio por um campo fantasma.
			if TerrainMaps.existe(campo) and not p.vencidos.has(campo):
				p.vencidos.append(campo)

	var prov: Variant = dic.get("provisoes", PROVISAO_INICIAL)
	p.provisoes = clampi(int(prov) if typeof(prov) in [TYPE_INT, TYPE_FLOAT]
		else PROVISAO_INICIAL, 0, PROVISAO_MAXIMA)

	## Save de antes das lojas nao tem `moedas` nem `bolsa`: cai no comeco.
	var din: Variant = dic.get("moedas", MOEDAS_INICIAIS)
	p.moedas = clampi(int(din) if typeof(din) in [TYPE_INT, TYPE_FLOAT]
		else MOEDAS_INICIAIS, 0, MOEDAS_MAXIMAS)

	var sacola: Variant = dic.get("bolsa", {})
	if typeof(sacola) == TYPE_DICTIONARY:
		for k: Variant in sacola:
			var item := String(k)
			var q: Variant = sacola[k]
			## Item que saiu do catalogo, ou que passou a curar, e descartado:
			## guarda-lo poria na batalha algo que a loja nao venderia mais.
			if Lojas.pode_vender(item) and item != Lojas.PROVISAO 					and typeof(q) in [TYPE_INT, TYPE_FLOAT] and int(q) > 0:
				p.bolsa[item] = mini(int(q), BOLSA_MAXIMA_POR_ITEM)

	## Save de antes das masmorras novas nao tem `achados`: nada aberto ainda.
	var ach: Variant = dic.get("achados", [])
	if typeof(ach) == TYPE_ARRAY:
		for a: Variant in ach:
			if not p.achados.has(String(a)):
				p.achados.append(String(a))

	## Save de antes da economia de 22/09 nao tem compra guardada: nada pendente
	## e nenhuma prateleira gasta.
	var esf: Variant = dic.get("esferas_compradas", {})
	if typeof(esf) == TYPE_DICTIONARY:
		for k2: Variant in (esf as Dictionary):
			if Esferas.eh_esfera(String(k2)):
				p.esferas_compradas[String(k2)] = maxi(0, int((esf as Dictionary)[k2]))
	var eq: Variant = dic.get("compras_de_equipamento", {})
	if typeof(eq) == TYPE_DICTIONARY:
		for k3: Variant in (eq as Dictionary):
			if Armory.existe(String(k3)):
				p.compras_de_equipamento[String(k3)] = maxi(0, int((eq as Dictionary)[k3]))
	var comp: Variant = dic.get("comprados", {})
	if typeof(comp) == TYPE_DICTIONARY:
		for cidade: Variant in (comp as Dictionary):
			var dela: Variant = (comp as Dictionary)[cidade]
			if typeof(dela) != TYPE_DICTIONARY:
				continue
			for item2: Variant in (dela as Dictionary):
				p.anotar_compra(String(cidade), String(item2))
				p.comprados[String(cidade)][String(item2)] = maxi(
					0, int((dela as Dictionary)[item2]))
	return p
