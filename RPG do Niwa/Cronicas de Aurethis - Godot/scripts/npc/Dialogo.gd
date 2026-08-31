class_name Dialogo
extends RefCounted

## Uma fala, compilada: o texto limpo e as pausas onde o ritmo pede.
##
## Isto é modelo puro. Não desenha caixa, não conta quadro e não escuta botão —
## quem faz isso é `CaixaDeDialogo`. A separação existe pelo mesmo motivo que
## separa `MundoMapa` da tela do mapa: as regras de uma fala precisam ser
## testáveis sem abrir janela, e o efeito de máquina de escrever é justamente a
## parte em que um erro de contagem passa despercebido a olho.
##
## ## O código de controle
##
## `{p}` dentro do texto é uma PAUSA. Vale um quarto de segundo — a ordem de 15
## quadros que a pesquisa de RPGs de PS1 fixou como convenção do gênero. Serve
## para ritmo, e não para atraso: é a vírgula que a caixa não tem.
##
##     "Você voltou.{p} Não achei que voltasse."
##
## A pausa **não** prende quem lê rápido. Pular a animação pula as pausas
## junto, porque prender o leitor rápido é o defeito que a convenção existe
## para evitar, e uma pausa que sobrevive ao pulo seria esse defeito de volta
## pela porta dos fundos.
##
## ## Por que compilar em vez de interpretar na hora
##
## A caixa avança por tempo, quadro a quadro. Procurar chaves no meio da string
## a cada quadro faria a mesma varredura sessenta vezes por segundo e, pior,
## deixaria o índice do caractere apontando para uma string que tem código de
## controle dentro — o que descasa "quantas letras já apareceram" de "quantas
## letras existem". Compilar uma vez resolve os dois.

## Quanto vale um `{p}`. Quinze quadros a 60 por segundo.
const PAUSA := 0.25

## O código, escrito uma vez só. Quem for acrescentar outro acrescenta aqui e
## em `_LIMPEZA`, e o teste cobra que os dois concordem.
const CODIGO_PAUSA := "{p}"


## O texto sem código nenhum: o que o jogador de fato lê.
##
## É este o texto que a caixa mede e que o pulo mostra inteiro. Ter uma função
## para isso, em vez de a caixa recortar por conta, é o que garante que medir e
## exibir usem a MESMA string — duas contagens do mesmo texto acabam
## discordando no dia em que um código novo entrar.
static func limpo(texto: String) -> String:
	return texto.replace(CODIGO_PAUSA, "")


## A fala em pedaços: cada pedaço é um trecho a datilografar e a pausa que vem
## depois dele.
##
## O último pedaço tem pausa zero — pausa no fim seria atraso puro, já que
## depois dela só existe esperar o botão.
static func pedacos(texto: String) -> Array[Dictionary]:
	var saida: Array[Dictionary] = []
	var partes := texto.split(CODIGO_PAUSA)
	for i in range(partes.size()):
		var trecho := String(partes[i])
		## Trecho vazio acontece de verdade — `"{p}{p}"` pede pausa dobrada, e
		## um texto que começa com `{p}` pede um respiro antes da primeira
		## letra. Guardar o vazio é o que faz as duas coisas funcionarem em vez
		## de a segunda pausa sumir calada.
		saida.append({
			"texto": trecho,
			"pausa": PAUSA if i < partes.size() - 1 else 0.0,
		})
	return saida


## Quantos segundos a fala inteira leva, à velocidade dada, sem ninguém pular.
##
## Existe para o teste, e o teste existe por um motivo concreto: uma fala longa
## demais é uma fala que ninguém espera terminar, e o jogador aprende a pular
## tudo — inclusive o que importa. Medir é a única forma de saber, porque ler o
## texto não dá noção de tempo nenhuma.
static func duracao(texto: String, por_letra: float) -> float:
	var t := float(limpo(texto).length()) * por_letra
	for pedaco: Dictionary in pedacos(texto):
		t += float(pedaco["pausa"])
	return t
