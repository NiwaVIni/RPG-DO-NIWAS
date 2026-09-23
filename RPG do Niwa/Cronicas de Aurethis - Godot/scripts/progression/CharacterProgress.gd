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
## O nível do GRUPO. Desde 22/09/2026 ele manda só na curva base da ficha; a
## rede anda com AP e esferas.
var nivel: int = 8
## Os nós ACESOS: cada um custou um passo e uma esfera.
var adquiridos: Array[String] = []
## Os nós por onde o tabuleiro PASSOU sem acender: custaram o passo e não a
## esfera. É o que permite atravessar um nó de atributo para chegar à técnica
## do outro lado — no FFX é andar sem ativar, e sem isso a roda obrigaria a
## acender tudo pelo caminho.
var visitados: Array[String] = []
## AP acumulado nas batalhas. Os níveis de grid saem dele (`pontos_totais`), e
## nunca são guardados soltos: número derivado não pode sair de sincronia.
var ap_total: int = 0
## A bolsa de esferas do GRUPO. É a mesma referência para as dezesseis redes —
## `PartyLoadout.progresso_de` a entrega. Vazia quer dizer progresso de fora do
## jogo (ferramenta, teste antigo): aí nada acende, e é a resposta certa.
var esferas: Dictionary = {}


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

## --- Níveis de grid ----------------------------------------------------------
##
## O nome `pontos` ficou: é o recurso que a tela conta e que o nó cobra. O que
## mudou em 22/09/2026 foi de onde ele vem — não mais do nível do grupo (BP),
## e sim do AP das batalhas, um por PASSO no tabuleiro.

func pontos_totais() -> int:
	return NodeCatalog.NIVEIS_DE_GRID_INICIAIS + NodeCatalog.niveis_de_grid(ap_total)


## Um passo por nó pisado, aceso ou não. Núcleo e entrada nascem pisados e não
## contam: sem eles a rede começaria sem raiz.
func pontos_gastos() -> int:
	var g := _grafo()
	var n := 0
	for id in pisados():
		if id != _entrada() and id != NodeCatalog.NUCLEO:
			n += g.custo(id)
	return n


func pontos() -> int:
	return maxi(0, pontos_totais() - pontos_gastos())


## Todo nó em que o tabuleiro já esteve: os acesos mais os atravessados. É a
## lista que decide alcance — anda-se a partir de onde já se pisou.
func pisados() -> Array[String]:
	var saida: Array[String] = adquiridos.duplicate()
	for id in visitados:
		if not saida.has(id):
			saida.append(id)
	return saida


## AP ganho numa batalha. Devolve quantos níveis de grid isso abriu, para a
## tela poder anunciar.
func ganhar_ap(quanto: int) -> int:
	if quanto <= 0:
		return 0
	var antes := pontos_totais()
	ap_total += quanto
	return maxi(0, pontos_totais() - antes)


## Quanto AP falta para o próximo nível de grid. A tela mostra; ninguém
## recalcula por fora.
func ap_para_o_proximo() -> int:
	var ganhos := NodeCatalog.niveis_de_grid(ap_total)
	return maxi(0, NodeCatalog.ap_para_niveis(ganhos + 1) - ap_total)


## Quantas esferas do tipo que ESTE nó pede o grupo tem agora.
func esferas_para(id: String) -> int:
	return Esferas.quantas(esferas, _grafo().esfera(id))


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


## Motivo pelo qual este nó não pode acender agora, em texto pronto para a
## tela, ou "" se pode. Junta as duas contas — o passo e a esfera —, porque o
## grafo conhece o tabuleiro e só este arquivo conhece a bolsa.
func motivo(id: String) -> String:
	var g := _grafo()
	if adquiridos.has(id):
		return "Já aceso."
	var bloqueio := g.motivo_bloqueio(id, pisados(), pontos() + (
		## Nó já atravessado não paga o passo de novo: ele já foi andado.
		g.custo(id) if visitados.has(id) else 0))
	if bloqueio != "" and bloqueio != "Já adquirido.":
		return bloqueio
	var qual := g.esfera(id)
	if qual != "" and Esferas.quantas(esferas, qual) <= 0:
		return "Precisa de uma %s." % Esferas.nome(qual)
	return ""


## Acende um nó: gasta o passo (se ainda não foi andado) e a esfera. Devolve o
## motivo da recusa, ou string vazia se deu certo — a tela mostra esse texto
## direto, sem precisar reinterpretar nada.
func adquirir(id: String) -> String:
	var recusa := motivo(id)
	if recusa != "":
		return recusa
	var qual := _grafo().esfera(id)
	if qual != "":
		Esferas.gastar(esferas, qual)
	visitados.erase(id)
	adquiridos.append(id)
	return ""


## O andar daria certo agora? A tela pergunta para oferecer a tecla só quando
## ela vai funcionar — oferecer e recusar é pior do que não oferecer.
func andar_daria(id: String) -> bool:
	if adquiridos.has(id) or visitados.has(id):
		return false
	return _grafo().motivo_bloqueio(id, pisados(), pontos()) == ""


## Anda até um nó vizinho SEM acender: gasta o passo e nenhuma esfera. É como
## se atravessa a roda para chegar a um nó distante quando falta a esfera dele.
func andar(id: String) -> String:
	var g := _grafo()
	if adquiridos.has(id) or visitados.has(id):
		return "Já passou por aqui."
	var bloqueio := g.motivo_bloqueio(id, pisados(), pontos())
	if bloqueio != "":
		return bloqueio
	visitados.append(id)
	return ""


## Devolve tudo e recomeça do zero: os passos voltam (são derivados) e as
## esferas gastas voltam para a bolsa do grupo. É a válvula que impede o
## jogador de ficar preso a uma escolha ruim — e o motivo de a tela poder ser
## generosa com caminhos sem virar uma armadilha.
##
## As esferas voltam INTEIRAS de propósito: cobrar de novo por um erro de
## percurso transformaria a válvula em multa, e o jogador simplesmente não a
## usaria.
func redefinir() -> void:
	var g := _grafo()
	for id in adquiridos:
		if id == NodeCatalog.NUCLEO or id == _entrada():
			continue
		var qual := g.esfera(id)
		if qual != "":
			Esferas.guardar(esferas, qual)
	visitados.clear()
	semear()


## Está intocada? Uma rede nova só tem o núcleo e a entrada.
func vazio() -> bool:
	return pontos_gastos() == 0


## Linha de uma frase para a tela de grupo e para a ficha.
func resumo() -> String:
	if vazio():
		return "rede intocada"
	return "%d passos dados" % pontos_gastos()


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
	var d := {"nos": adquiridos, "andados": visitados, "ap": ap_total}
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
	for id2 in d.get("andados", []):
		var s2 := String(id2)
		if g.existe(s2) and not lidos.has(s2) and not p.visitados.has(s2):
			p.visitados.append(s2)

	## O AP. Save da versão 8 e anteriores não tem: a rede daquele save andava
	## com BP do nível, e o jogador não pode perder o que já tinha na travessia.
	##
	## A conversão é um para um em PASSOS: os nós que ele já comprou continuam
	## acesos (e passam a contar como passos dados), e o BP que sobrava vira
	## nível de grid parado, pronto para o próximo passo. As esferas NÃO são
	## cobradas retroativamente — cobrar por nó já comprado apagaria a rede de
	## quem salvou ontem.
	if d.has("ap"):
		p.ap_total = maxi(0, int(d["ap"]))
	else:
		var bp_livre := NodeCatalog.pontos_totais(qual_nivel)
		for id3 in lidos:
			bp_livre -= g.custo_bp_legado(String(id3))
		## Os passos são os nós COMPRADOS: o núcleo e a entrada nascem pisados e
		## nunca custaram nada. Contar `lidos.size() - 2` erraria por dois no
		## save que não os traz escritos.
		var passos := 0
		for id4 in lidos:
			if String(id4) != NodeCatalog.NUCLEO and String(id4) != p._entrada():
				passos += 1
		var precisa := passos + maxi(0, bp_livre) - NodeCatalog.NIVEIS_DE_GRID_INICIAIS
		p.ap_total = NodeCatalog.ap_para_niveis(maxi(0, precisa))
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
