class_name Espolio
extends RefCounted

## O que cada inimigo carrega e pode ser ROUBADO em campo.
##
## ## Por que esta tabela nasce vazia, e por que isso nao e uma pendencia
##
## O roubo do Atirador entrou antes de existir o que roubar, a pedido do
## cliente, que vai preencher o espolio depois. A tentacao era escrever um campo
## `rouba: true` que nao fizesse nada e deixar para "quando houver itens" — e
## isso e exatamente o que o projeto chama de enfeite descrito como mecanica.
##
## Entao o caminho INTEIRO existe e funciona hoje: a habilidade acerta, pergunta
## a esta tabela o que o alvo carrega, e o que vier vai para a bolsa do grupo.
## Com a tabela vazia a resposta e "nada", a habilidade continua causando o dano
## dela e a batalha avisa que nao havia o que levar. Quando o cliente escrever a
## primeira linha aqui, o roubo comeca a render **sem tocar em mais nada**.
##
## ## Como preencher
##
## Chave: o nome da FAMILIA do bestiario, como em `Elements.POR_FAMILIA`.
## Valor: lista de ids do catalogo de `Inventory`. O primeiro que o grupo ainda
## puder carregar e o que sai.
##
##     "Salteadores da Enseada": ["erva_vaelthar", "pedra_brasa"],
##
## Familia ausente quer dizer bolso vazio, e isso e resposta legitima: nem todo
## bicho carrega alguma coisa, e um lobo nao tem bolso.
const POR_FAMILIA := {}


## O que este alvo tem no bolso, ou "" se nao tiver nada.
static func do_alvo(alvo: TacticalUnit) -> String:
	if alvo == null:
		return ""
	var familia := ""
	if alvo.source is EnemyData:
		familia = String((alvo.source as EnemyData).family)
	if familia.is_empty() or not POR_FAMILIA.has(familia):
		return ""
	for id: String in POR_FAMILIA[familia]:
		if Inventory.CATALOGO.has(id):
			return id
	return ""
