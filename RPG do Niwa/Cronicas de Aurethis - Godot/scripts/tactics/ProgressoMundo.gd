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
## Quanto vencer um campo repõe. **ZERO desde 02/10/2026**, com o desgaste.
##
## Era 2. Com HP e MP atravessando a porta da batalha, devolver provisão por
## vitória desfazia o desgaste pela porta dos fundos: o grupo gastava a cura na
## luta e ganhava a cura de volta por ter vencido. Das três travas que impediam
## o desgaste, esta é a que não está em `UnitFactory` e por isso é a que se
## esquece — é a economia desfazendo o que o combate cobrou.
##
## Provisão agora só se COMPRA, e isso liga a dificuldade ao dinheiro de
## propósito (decisão do cliente, 02/10/2026, junto com o nível médio).
const PROVISAO_POR_VITORIA := 0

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

## Onde o boneco PAROU na pintura do mapa-múndi, em coordenada da arte.
##
## Entrou em 10/11/2026 e fecha um buraco maior do que parecia: a posição
## andada não era "gravada tarde" — **não era guardada em lado nenhum**. Ela
## vivia só na `MundoScreen`, e o `abrir()` punha o boneco em cima da âncora da
## região, todas as vezes. Quem andasse meia hora pela pintura e fechasse o
## jogo não perdia "o último trecho": voltava ao ponto de partida da região.
##
## `Vector2(-1, -1)` quer dizer SEM POSIÇÃO — save antigo, ou grupo que nunca
## pisou no mapa —, e aí vale a âncora da região, como antes. O valor não é um
## palpite: é o mesmo que a `MundoScreen` já usava como "ainda não sei onde".
const SEM_POSICAO := Vector2(-1.0, -1.0)
var pos_mundo := SEM_POSICAO
var vencidos: Array[String] = []
var provisoes := PROVISAO_INICIAL
var moedas := MOEDAS_INICIAIS
## id de `Inventory.CATALOGO` -> quantidade. O que foi comprado nas lojas.
var bolsa := {}
## O que ja foi achado nas masmorras e nao volta: bau aberto e chefe vencido,
## pelo id de `Vilas` ("bau:<id>", "chefe:<id>").
var achados: Array[String] = []

## --- O DESGASTE: o que atravessa a porta da batalha --------------------------
##
## nome do herói -> {"hp": fração, "mp": fração}, cada uma entre 0 e 1. Quem não
## está aqui entra CHEIO, que é o estado de quem nunca lutou.
##
## ## Por que FRAÇÃO, e não o número de pontos
##
## É a decisão de desenho desta peça, e ela resolve sozinha três problemas que
## de outra forma seriam três conferências na borda:
##
## 1. **Nunca passa do máximo.** Guardando pontos, bastaria o jogador trocar uma
##    armadura por outra que desse menos Vida para o guardado ficar ACIMA do
##    novo máximo — e um herói com 240 de 200 é ficha quebrada. Com fração isso
##    é impossível por construção: 0,8 de qualquer máximo é 80% dele.
## 2. **Subir de nível não cura nem pune.** Esta é a escolha que o diretor pediu
##    que fosse ESCRITA, e não efeito colateral: ao subir de nível, o herói
##    mantém a FRAÇÃO. Quem terminou a masmorra com 60% de ânima continua com
##    60% depois de subir, com mais pontos absolutos porque o pote cresceu.
##    Guardar pontos faria subir de nível piorar a situação relativa (o mesmo
##    número num pote maior), e zerar o desgaste no nível faria do nível uma
##    poção. Nenhum dos dois é o que o cliente pediu.
## 3. **É a mesma grandeza da proposta.** O balanceamento fechou o nível médio
##    com "60% de ânima e 91% de vida ao fim de seis lutas". Guardar a fração é
##    guardar exatamente o que foi medido e aprovado; guardar pontos obrigaria a
##    converter nos dois sentidos toda vez que alguém quisesse conferir.
var desgaste := {}

## Quanto do PERDIDO volta entre uma luta e a seguinte — o nível MÉDIO fechado
## pelo cliente em 02/10/2026.
##
## **A VIDA e a ÂNIMA voltam em proporções DIFERENTES, e isto não é engano.**
## O nome da regra na proposta é "médio (os dois, meia volta)", e o briefing que
## chegou até aqui dizia "metade do que se perdeu volta". Mas a tabela que o
## cliente aprovou saiu do instrumento do balanceamento
## (`scripts/previews/_prova_desgaste.gd`), e lá a regra média é
## `{"hp": 0.5, "mp": 0.25}`: metade da vida perdida, um QUARTO da ânima.
##
## São os números que produziram o resultado aprovado — 60% de ânima e 91% de
## vida ao fim de seis lutas, com curandeiro; 66% e 83% sem. Devolver metade da
## ânima também faria o grupo terminar bem acima dos 60%, ou seja, com menos
## pressão do que o cliente escolheu ao olhar aquela linha da tabela. O nome
## arredondou; a medição é que vale.
##
## O severo (nada volta) fazia o grupo parar na luta 5,6 de 6 e chegar ao chefe
## com 13% de vida — chegar morto com um passo a mais. O brando (só MP)
## terminava em 82% e 100%: lembrete, não pressão.
## **SEVERA desde 11/10/2026** (cliente: "agora decida o desgaste severo",
## depois de aprovar a severa em 10/10 e de a estalagem paga fechar o buraco do
## acampamento). Nada volta entre uma luta e a seguinte: o que sobrou é o que
## entra na próxima. Eram 0,5 e 0,25 — a regra média, que devolvia metade do
## buraco de vida e um quarto do de ânima.
##
## O nome, desta vez, diz o que a regra faz: zero é zero. Compare com o médio,
## em que "meia volta" valia para a vida e um quarto para a ânima — ver o
## parágrafo acima e `nome-da-regra-nao-e-a-regra`.
const VOLTA_DE_VIDA := 0.0
const VOLTA_DE_ANIMA := 0.0

## O CHÃO: ninguém sai de uma luta guardado abaixo disto.
##
## Existe porque a severa, sozinha, é uma ARMADILHA e não uma dificuldade: com
## fator zero quem termina caído reentra com 0 de vida, perde de novo, e como
## moeda só vem de vitória não há como pagar a estalagem. O jogo trancaria sem
## tela de derrota, sem aviso e sem saída.
##
## É `maxf(piso, o que sobrou)`, para todo mundo e não só para o caído: uma
## linha, conferível, e quem está acima do chão continua guardando exatamente
## o que lhe sobrou — que é a severa inteira.
##
## Os números são MEDIDOS e não escolhidos: ver `tools/MedeDescidaReal.gd` e o
## relatório de 11/10. O critério foi o MENOR chão em que o grupo ainda vence,
## porque é vencendo que ele compra o descanso.
##
## ## O CHÃO DE ÂNIMA É UM ORÇAMENTO, E ISSO FOI ESCOLHIDO (cliente, 12/10/2026)
##
## Medido antes de decidir: numa descida de seis lutas, o chão **levanta a ânima
## da Lu em 6 de 6 lutas e a do Juka em 5,7 de 6; a do Bill e a do Mirim, em
## nenhuma.** Para quem gasta muito, o chão não é rede de emergência que dispara
## numa hora ruim: é **o orçamento de ânima por luta** — "você tem 30% do seu
## pote, sempre". Um teto de consumo com nome de piso.
##
## Isso significa que **há duas experiências de desgaste rodando ao mesmo
## tempo**, e quem decide qual se aplica a cada herói é a TAXA DE GASTO dele, não
## o tamanho do pote (o chão é fração, então já é proporcional ao pote). Quem
## queima 30% ou mais por luta vive no chão; quem queima pouco carrega a severa
## inteira. É a pendência de 02/10 — potes variando 3,2 vezes — reaparecendo por
## outra porta.
##
## **O cliente olhou esse quadro e escolheu mantê-lo**, em 12/10/2026. Não é
## efeito colateral tolerado: é regra. O que estava errado antes era o silêncio,
## porque regra que ninguém escolheu é a que volta a morder daqui a um mês.
##
## Esta seção é DECLARAÇÃO e não tem cobrança própria — o que se pode cobrar
## (`maxf`, o chão que não devolve nada a quem está acima dele, e a noite do
## grupo arrasado caber na renda de uma descida) já está em
## `tests/CenariosTests.gd`. Dizer que a intenção tem teste quando ela não tem
## seria pior do que não dizer nada.
##
## **E não se tira o chão de ânima achando que é limpeza**: medido em 11/10, sem
## ele as derrotas DOBRAM (de 3 para 6 em 18). O que ele protege é o placar — a
## vida fica em 30% com ou sem ele.
const PISO_DE_VIDA := 0.30
const PISO_DE_ANIMA := 0.30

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
		## Um bau de uma provisao dizia "1 provisões". O defeito e velho; so
		## ficou legivel quando a palavra parou de sair quebrada.
		ganhos.append("%d %s" % [qtd, "provisão" if qtd == 1 else "provisões"])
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

## O que sobrou do herói, para a próxima batalha montá-lo assim. Vazio = cheio.
func desgaste_de(nome: String) -> Dictionary:
	var d: Variant = desgaste.get(nome, null)
	return (d as Dictionary) if typeof(d) == TYPE_DICTIONARY else {}


## Guarda o fim de uma batalha: o que sobrou é o que entra na próxima.
##
## **SEVERA COM CHÃO, desde 11/10/2026.** O nome completo da regra importa,
## porque "severa" sozinha promete o absoluto e a regra não é absoluta:
##
##     nada volta ACIMA DO CHÃO; abaixo dele, sobe até o chão.
##
## Em conta: `maxf(PISO, fração que sobrou)`. Quem termina com 40% de vida
## recomeça com 40% — nada voltou. Quem termina com 10%, ou caído, recomeça
## com `PISO_DE_VIDA`. Não há regra própria para o caído: o chão já o cobre.
##
## Era o MÉDIO até 10/10/2026 — `VOLTA_DE_VIDA` 0,5 e `VOLTA_DE_ANIMA` 0,25,
## metade do buraco de vida e um QUARTO do de ânima, com o caído levantando em
## 50% e 55%. Aquele texto está morto; se encontrar a frase "metade do perdido
## volta" em algum arquivo, ela é dele e está errada agora.
##
## Os quatro números desta regra estão FIXADOS em `tests/CenariosTests.gd`, na
## cobrança dos exemplos deste comentário.
func guardar_desgaste(unidades: Array) -> void:
	for u: TacticalUnit in unidades:
		if u == null or not u.is_ally or u.unit_name == "":
			continue
		desgaste[u.unit_name] = {
			"hp": maxf(PISO_DE_VIDA, _depois_da_volta(u.hp, u.max_hp, VOLTA_DE_VIDA)),
			"mp": maxf(PISO_DE_ANIMA, _depois_da_volta(u.mp, u.max_mp, VOLTA_DE_ANIMA)),
		}


func _depois_da_volta(agora: float, maximo: float, volta: float) -> float:
	if maximo <= 0.0:
		return 1.0
	var sobrou := clampf(agora / maximo, 0.0, 1.0)
	return clampf(sobrou + (1.0 - sobrou) * volta, 0.0, 1.0)


## O ACAMPAMENTO devolve tudo (cliente, 02/10/2026: o nível médio inclui o
## acampamento entre masmorras).
##
## É o respiro que separa uma descida da seguinte: o desgaste pesa DENTRO da
## masmorra, e sair dela limpa a conta. Sem isto o jogo acumularia para sempre e
## a vigésima descida começaria perdida — que é o severo, e o cliente não o
## escolheu.
func descansar() -> void:
	desgaste.clear()


func para_dicionario() -> Dictionary:
	## A posição vai como DOIS números e não como `Vector2`: o save é JSON, e
	## `JSON.stringify` de um `Vector2` devolve a representação de texto do
	## Godot, que volta como String e não como posição. Dois floats atravessam.
	return {"pos_mundo_x": pos_mundo.x, "pos_mundo_y": pos_mundo.y,
		"regiao": regiao, "vencidos": vencidos, "provisoes": provisoes,
		"moedas": moedas, "bolsa": bolsa.duplicate(), "achados": achados.duplicate(),
		"esferas_compradas": esferas_compradas.duplicate(),
		"compras_de_equipamento": compras_de_equipamento.duplicate(),
		"comprados": comprados.duplicate(true),
		"desgaste": desgaste.duplicate(true)}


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

	## Save anterior a 10/11 não tem as duas chaves, e a ausência das duas é
	## exatamente SEM_POSICAO — o jogador volta à âncora da região, que é o que
	## aquele save sempre fez. Uma chave só, sem a outra, também cai em
	## SEM_POSICAO: meia posição não é posição.
	if dic.has("pos_mundo_x") and dic.has("pos_mundo_y"):
		var px := float(dic["pos_mundo_x"])
		var py := float(dic["pos_mundo_y"])
		## `is_finite` barra o NaN e o infinito que um save corrompido traria —
		## um NaN aqui poria o boneco fora de qualquer pintura e ele nunca mais
		## apareceria na tela, sem erro nenhum no log.
		if is_finite(px) and is_finite(py) and px >= 0.0 and py >= 0.0:
			p.pos_mundo = Vector2(px, py)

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
			if Lojas.pode_vender(item) and item != Lojas.PROVISAO \
					and typeof(q) in [TYPE_INT, TYPE_FLOAT] and int(q) > 0:
				p.bolsa[item] = mini(int(q), BOLSA_MAXIMA_POR_ITEM)

	## Save de antes do desgaste (02/10/2026) nao tem `desgaste`: o grupo entra
	## CHEIO, que e o estado de quem nunca lutou. Quem salvou antes desta regra
	## nao pode ser punido pela migracao — ele guardou um jogo em que o recurso
	## nao atravessava a porta, e abrir o save nao pode cobrar dele um desgaste
	## que ele nunca sofreu.
	##
	## Cada fracao e conferida uma a uma, no mesmo espirito do resto deste
	## carregamento: heroi que saiu do elenco, chave com texto no lugar de numero
	## ou fracao fora de 0..1 sao descartados em silencio e aquele heroi entra
	## cheio. Uma fracao de 1,4 guardada por engano poria o heroi em campo com
	## mais vida do que o maximo dele.
	var dsg: Variant = dic.get("desgaste", {})
	if typeof(dsg) == TYPE_DICTIONARY:
		for k4: Variant in (dsg as Dictionary):
			var quem := String(k4)
			var par: Variant = (dsg as Dictionary)[k4]
			if typeof(par) != TYPE_DICTIONARY:
				continue
			var guardado := {}
			for campo: String in ["hp", "mp"]:
				var v: Variant = (par as Dictionary).get(campo, null)
				if typeof(v) in [TYPE_INT, TYPE_FLOAT]:
					guardado[campo] = clampf(float(v), 0.0, 1.0)
			if not guardado.is_empty():
				p.desgaste[quem] = guardado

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
