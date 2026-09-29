extends Node

## A cena que a `AnimacaoVitoria` espera receber: so o que o contrato dela usa —
## o dicionario de sprites e o no dos efeitos. Existe para a foto da vitoria nao
## precisar abrir uma batalha inteira (ver `FotoDaVitoria`).

var _sprites: Dictionary = {}
var fx: Node3D = null
