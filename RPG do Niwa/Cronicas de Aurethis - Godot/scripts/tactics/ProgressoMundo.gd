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
## Doze porque a rota mais cara do mundo custa 4 e a mais longa encadeia três
## trechos: com doze o jogador atravessa o mundo conhecido uma vez inteira sem
## repor, e precisa vencer alguma coisa antes da segunda volta.
const PROVISAO_INICIAL := 12
const PROVISAO_MAXIMA := 24
## Quanto vencer um campo repõe. Menos que a viagem média de propósito: repor
## mais do que se gasta transformaria a provisão em número decorativo.
const PROVISAO_POR_VITORIA := 2

var regiao := MundoMapa.INICIO
var vencidos: Array[String] = []
var provisoes := PROVISAO_INICIAL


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
			"pode": meios().has(m) and provisoes >= int(r["custo"]),
			## Por que NÃO pode, para a tela poder dizer em vez de só apagar.
			## Item cinza mudo é o jeito mais rápido de o jogador achar que o
			## jogo travou.
			"motivo": _motivo(m, int(r["custo"])),
		})
	return saida


func _motivo(meio: String, custo: int) -> String:
	if not meios().has(meio):
		return "Precisa de: %s" % String(MundoMapa.MEIOS[meio]["nome"])
	if provisoes < custo:
		return "Provisões: %d de %d" % [provisoes, custo]
	return ""


## Viaja para a região vizinha. Devolve falso e não cobra nada se não puder —
## a checagem e o gasto ficam juntos de propósito, para não existir caminho em
## que um acontece sem o outro.
func viajar(para: String) -> bool:
	for d: Dictionary in destinos():
		if String(d["para"]) == para and bool(d["pode"]):
			provisoes -= int(d["custo"])
			regiao = para
			return true
	return false


## Registra a vitória num campo. Repõe provisão e pode destravar um meio.
func vencer(campo: String) -> void:
	if not vencidos.has(campo):
		vencidos.append(campo)
	provisoes = mini(PROVISAO_MAXIMA, provisoes + PROVISAO_POR_VITORIA)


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
	return {"regiao": regiao, "vencidos": vencidos, "provisoes": provisoes}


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
	return p
