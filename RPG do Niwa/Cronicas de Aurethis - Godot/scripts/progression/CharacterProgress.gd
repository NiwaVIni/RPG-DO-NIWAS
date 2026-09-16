class_name CharacterProgress
extends RefCounted

## A rede de UM personagem: o que ele comprou na roda dele, e mais nada.
##
## Até 13/09/2026 isto era um "slot de build": cada herói tinha dois, cada slot
## guardava uma build (o papel equipado) e uma trilha (por onde se entrava na
## rede genérica), e o jogador escolhia qual entrava em campo. O cliente mandou
## tirar o sistema de builds inteiro, reafirmando a ADR-004: sem build, sem slot,
## sem trilha. O que fica é o que a ADR sempre pediu — cada herói tem UMA roda
## própria, e o investimento nela é a única coisa que o jogador constrói.
##
## O corpo (curva, mobilidade, alcance, paleta) é da identidade, em
## `Identidades.PERFIL`, e a âncora (resistência e habilidade extra) também. Nada
## disso mora aqui.
##
## A `trilha` sobrevive só como detalhe INTERNO da rede genérica, a de quem não é
## do elenco (a cobaia dos testes, ferramentas antigas). Para os dezesseis ela
## não faz nada: o setor deles é o próprio nome. Não é escolha de ninguém.

var nome: String = ""
var trilha: String = NodeCatalog.TRILHA_PADRAO
var nivel: int = 8
var adquiridos: Array[String] = []


static func inicial(quem: String, qual_nivel: int,
		qual_trilha := NodeCatalog.TRILHA_PADRAO) -> CharacterProgress:
	var p := CharacterProgress.new()
	p.nome = quem
	p.trilha = qual_trilha if NodeCatalog.TRILHAS.has(qual_trilha) else NodeCatalog.TRILHA_PADRAO
	p.nivel = maxi(1, qual_nivel)
	p.semear()
	return p


## Põe o personagem no ponto de partida: o núcleo mais o nó de entrada da roda.
## Os dois são de graça — sem eles, nenhum nó teria vizinho adquirido e a rede
## inteira começaria inalcançável.
func semear() -> void:
	var g := _grafo()
	adquiridos = [NodeCatalog.NUCLEO, g.entrada_da_trilha(_setor())]



## A roda DESTA pessoa.
##
## Aqui e onde as dezesseis arvores pessoais entram no jogo de verdade. O
## `UnitFactory` nao le grafo nenhum — quem traduz no comprado em numero e em
## habilidade e este arquivo, em `bonus()` e `habilidades()`.
##
## Todo personagem do elenco possui uma roda propria. O fallback generico so e
## usado por ferramentas antigas que nao informam um nome.
func _grafo() -> ProgressionGraph:
	return ProgressionGraph.obter(nome)


## Descarta o que a roda desta pessoa nao reconhece.
##
## Um save feito antes das arvores pessoais guarda ids da roda GENERICA
## (`guerreiro_arcano_2_1`), e a roda pessoal usa outro namespace
## (`Kobbin_2_1`). Sem saneamento o estrago e silencioso e duplo: `bonus()` nao
## acha efeito nenhum naqueles ids (o personagem perde o que comprou) e
## `pontos_gastos` cobra zero por eles (o personagem ganha os pontos de volta
## sem devolver os nos). Ficaria com BP de graca e ficha vazia, sem aviso.
##
## Entao o que nao existe sai, e se a entrada sumir junto a rede volta a
## semente. Perder progresso de um save antigo e ruim; ficar com progresso que
## nao existe e pior, porque nao da para ver.
func sanear() -> void:
	var g := _grafo()
	var limpos: Array[String] = []
	for id in adquiridos:
		if g.existe(id):
			limpos.append(id)
	adquiridos = limpos
	if not adquiridos.has(NodeCatalog.NUCLEO):
		adquiridos.append(NodeCatalog.NUCLEO)
	if not adquiridos.has(_entrada()):
		adquiridos.append(_entrada())

## --- Pontos ------------------------------------------------------------------

func pontos_totais() -> int:
	return NodeCatalog.pontos_totais(nivel)


## Só conta o que foi COMPRADO. Núcleo e nó de entrada custam zero, então o
## cálculo já os ignora sozinho.
func pontos_gastos() -> int:
	var g := _grafo()
	var n := 0
	for id in adquiridos:
		if id != _entrada():
			n += g.custo(id)
	return n


func pontos() -> int:
	return maxi(0, pontos_totais() - pontos_gastos())


## O SETOR desta pessoa na roda dela.
##
## Na roda pessoal o setor e o proprio nome — ela tem um so, dando a volta
## inteira. Só a rede genérica, de quem não é do elenco, usa a trilha.
func _setor() -> String:
	return nome if NodeCatalog.tem_grid_pessoal(nome) else trilha


func _entrada() -> String:
	return _grafo().entrada_da_trilha(_setor())


## --- Mexer na rede -----------------------------------------------------------

func tem(id: String) -> bool:
	return adquiridos.has(id)


## Compra um nó. Devolve o motivo da recusa, ou string vazia se deu certo — a
## tela mostra esse texto direto, sem precisar reinterpretar nada.
func adquirir(id: String) -> String:
	var g := _grafo()
	var motivo := g.motivo_bloqueio(id, adquiridos, pontos())
	if motivo != "":
		return motivo
	adquiridos.append(id)
	return ""


## Devolve tudo e recomeça do zero. É a válvula que impede o jogador de ficar
## preso a uma escolha ruim — e o motivo de a tela poder ser generosa com
## caminhos sem virar uma armadilha.
func redefinir() -> void:
	semear()


## Está intocada? Uma rede nova só tem o núcleo e a entrada.
func vazio() -> bool:
	return pontos_gastos() == 0


## Linha de uma frase para a tela de grupo e para a ficha.
func resumo() -> String:
	if vazio():
		return "rede intocada"
	return "%d BP gastos" % pontos_gastos()


## --- O que a rede rendeu -----------------------------------------------------

## Soma de todos os nós de atributo adquiridos: stat -> total.
func bonus() -> Dictionary:
	var g := _grafo()
	var soma := {}
	for id in adquiridos:
		var e: Dictionary = g.no(id).get("efeito", {})
		if not e.has("stat"):
			continue
		var s := String(e["stat"])
		soma[s] = int(soma.get(s, 0)) + int(e["valor"])
	return soma


func bonus_de(stat: String) -> int:
	return int(bonus().get(stat, 0))


## Ids de habilidade concedidos pela rede, na ordem em que aparecem na tabela.
func habilidades() -> Array[String]:
	var g := _grafo()
	var saida: Array[String] = []
	for id in g.ordem:
		if not adquiridos.has(id):
			continue
		var e: Dictionary = g.no(id).get("efeito", {})
		if e.has("skill"):
			saida.append(String(e["skill"]))
	return saida


func passivas() -> Array[String]:
	var g := _grafo()
	var saida: Array[String] = []
	for id in g.ordem:
		if not adquiridos.has(id):
			continue
		var e: Dictionary = g.no(id).get("efeito", {})
		if e.has("passiva"):
			saida.append(String(e["passiva"]))
	return saida


func tem_passiva(id: String) -> bool:
	for atual: String in passivas():
		if atual == id:
			return true
		var info: Dictionary = NodeCatalog.PASSIVAS.get(atual, {})
		if String(info.get("efeito_base", "")) == id:
			return true
	return false


## --- Persistência ------------------------------------------------------------

## Só os nós. A trilha vai junto apenas para quem não tem roda própria, porque
## só ali ela decide alguma coisa.
func para_dicionario() -> Dictionary:
	var d := {"nos": adquiridos}
	if not NodeCatalog.tem_grid_pessoal(nome):
		d["trilha"] = trilha
	return d


## Reconstrói a partir do save. Nó que não existe mais (tabela editada depois do
## save) é descartado em silêncio: perder um nó é muito melhor que não conseguir
## abrir a tela.
##
## Save antigo ainda traz "build" (e às vezes "trilha") dentro do dicionário. A
## "build" é ignorada — o sistema saiu —, e a leitura não falha por causa dela.
static func de_dicionario(quem: String, d: Dictionary, qual_nivel: int) -> CharacterProgress:
	var p := inicial(quem, qual_nivel, String(d.get("trilha", NodeCatalog.TRILHA_PADRAO)))
	var g := p._grafo()
	var lidos: Array[String] = []
	for id in d.get("nos", []):
		var s := String(id)
		if g.existe(s) and not lidos.has(s):
			lidos.append(s)
	if lidos.is_empty():
		return p
	## O núcleo e a entrada entram de volta mesmo que faltem no arquivo — sem
	## eles a rede fica sem raiz e nada mais é alcançável.
	if not lidos.has(NodeCatalog.NUCLEO):
		lidos.append(NodeCatalog.NUCLEO)
	var entrada := p._entrada()
	if not lidos.has(entrada):
		lidos.append(entrada)
	p.adquiridos = lidos
	return p
