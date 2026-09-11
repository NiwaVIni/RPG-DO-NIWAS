class_name CharacterProgress
extends RefCounted

## UM slot de build de um personagem. O jogador tem dois por cabeça e escolhe
## qual entra em campo antes da batalha.
##
## O slot guarda a build E a rede juntas, de propósito: se o slot guardasse só
## a rede, "salvar a build neste slot" não significaria nada — trocar de slot
## mudaria os nós mas deixaria o papel equipado igual, que é metade da decisão.
##
## Duas camadas, de propósito:
##
##   **build**   — o papel equipado (Vanguarda, Lâmina, Vigília...). Deforma a
##                 curva base inteira e decide paleta, resistência elemental e a
##                 habilidade principal. Trocar é instantâneo e não custa nada.
##   **trilha**  — por onde o personagem ENTRA na rede. Decide o nó inicial
##                 gratuito e mais nada: como os anéis da rede se fecham em
##                 volta, dá para acabar em qualquer setor partindo de qualquer
##                 trilha.
##
## A separação é o que sustenta a liberdade: a build responde "que função ele tem
## nesta batalha" e a rede responde "no que eu investi nele". Uma não tranca a
## outra.

var nome: String = ""
## Papel equipado neste slot. Deforma a curva de atributos, decide paleta,
## resistência elemental e a habilidade principal.
var build: String = BuildLibrary.PADRAO
var trilha: String = NodeCatalog.TRILHA_PADRAO
var nivel: int = 8
var adquiridos: Array[String] = []


static func inicial(quem: String, qual_trilha: String, qual_nivel: int,
		qual_build := BuildLibrary.PADRAO) -> CharacterProgress:
	var p := CharacterProgress.new()
	p.nome = quem
	p.build = qual_build if BuildLibrary.BUILDS.has(qual_build) else BuildLibrary.PADRAO
	p.trilha = qual_trilha if NodeCatalog.TRILHAS.has(qual_trilha) else NodeCatalog.TRILHA_PADRAO
	p.nivel = maxi(1, qual_nivel)
	p.semear()
	return p


## Põe o personagem no ponto de partida: o núcleo mais o primeiro nó da trilha.
## Os dois são de graça — sem eles, nenhum nó teria vizinho adquirido e a rede
## inteira começaria inalcançável.
func semear() -> void:
	var g := _grafo()
	adquiridos = [NodeCatalog.NUCLEO, g.entrada_da_trilha(_setor())]



## A roda DESTA pessoa.
##
## Aqui e onde as dezesseis arvores pessoais entram no jogo de verdade. O
## `UnitFactory` nao le grafo nenhum — quem traduz no comprado em numero e em
## habilidade e este arquivo, em `bonus()` e `habilidades()`. Trocar
## `obter()` por `obter(nome)` nestes cinco lugares e o que faz a arvore da
## pessoa deixar de ser tabela e virar ficha.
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
## inteira. A forma generica continua usando a trilha escolhida apenas para
## dados antigos; personagens atuais nunca atravessam para ela.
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


## Trocar de trilha zera a rede. Não é punição: como o nó de entrada é grátis e
## fica em outro setor, manter o investimento antigo faria a troca ser de graça
## e sem consequência nenhuma. A tela pede confirmação antes.
func definir_trilha(nova: String) -> bool:
	if not NodeCatalog.TRILHAS.has(nova):
		return false
	trilha = nova
	semear()
	return true


## Troca o papel equipado. Não mexe na rede: build e rede são camadas
## independentes, e é isso que permite testar o mesmo investimento em dois
## papéis diferentes sem gastar nada.
func definir_build(nova: String) -> bool:
	if not BuildLibrary.BUILDS.has(nova):
		return false
	build = nova
	return true


## Copia outro slot por cima deste. É o atalho para "quero variar a partir do
## que já montei" sem refazer a rede nó por nó.
func copiar_de(outro: CharacterProgress) -> void:
	if outro == null:
		return
	build = outro.build
	trilha = outro.trilha
	adquiridos = outro.adquiridos.duplicate()


## Está intocado? Um slot recém-criado só tem o núcleo e a entrada da trilha.
## A tela usa isto para escrever "vazio" em vez de fingir que há uma build.
func vazio() -> bool:
	return pontos_gastos() == 0


## Linha de uma frase para a tela de preparação e para o seletor de slot.
func resumo() -> String:
	var b: TacticalBuild = BuildLibrary.obter(build)
	var nome_build := build if b == null else b.nome
	if vazio():
		return "%s · rede intocada" % nome_build
	return "%s · %s · %d BP gastos" % [
		nome_build, NodeCatalog.nome_da_trilha(trilha), pontos_gastos()]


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

func para_dicionario() -> Dictionary:
	return {"build": build, "trilha": trilha, "nos": adquiridos}


## Reconstrói a partir do save. Nó que não existe mais (tabela editada depois do
## save) é descartado em silêncio: perder um nó é muito melhor que não conseguir
## abrir a tela.
static func de_dicionario(quem: String, d: Dictionary, qual_nivel: int,
		build_antiga := "") -> CharacterProgress:
	## `build_antiga` é a migração: saves anteriores aos slots guardavam a build
	## fora da progressão, num dicionário à parte.
	var qual_build := String(d.get("build", build_antiga))
	var p := inicial(quem, String(d.get("trilha", NodeCatalog.TRILHA_PADRAO)),
		qual_nivel, qual_build)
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
	var entrada := g.entrada_da_trilha(p.trilha)
	if not lidos.has(entrada):
		lidos.append(entrada)
	p.adquiridos = lidos
	return p
