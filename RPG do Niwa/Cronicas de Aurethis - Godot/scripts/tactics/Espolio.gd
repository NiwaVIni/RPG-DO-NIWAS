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


## --- O que o CHEFE deixa ao cair ---------------------------------------------
##
## O fim da batalha pergunta a esta tabela o que o chefe derrubado deixou, e o
## que vier vai para o bau, para a bolsa de esferas ou para a bolsa de itens
## (`PartyLoadout.receber_espolio`). Chefe que nao esteja aqui deixa "nada", e
## isso continua sendo resposta legitima, como no roubo aqui de cima.
##
## Chave: o `enemy_name` do chefe. Valor: lista de ids — de `Inventory.CATALOGO`,
## de `Armory` (arma, armadura ou acessorio) ou de `Esferas`.
##
## A lista foi APROVADA pelo cliente em 22/09/2026, inteira. A regra que a
## escreveu: a peca combina com o que o chefe E — quem afoga deixa algo de agua,
## quem e de pedra deixa placa —, e as esferas abaixo vem ALEM das tres de
## Habilidade que todo chefe ja deixa por `Esferas.de_inimigo`.
##
## Duas pecas so existem aqui: a Coroa Afogada e a Lamina de Geada nao entram em
## balcao nenhum (`Armory.so_de_chefe`). E o que faz o chefe valer a ida.
const DE_CHEFE := {
	"Grahl, o Alfa de Nevoa": ["bota_de_estrada", "esfera_velocidade"],
	"Kaelor, o Contramestre": ["carabina_ferro", "esfera_forca"],
	"Colosso Elite": ["cota_de_malha", "esfera_defesa"],
	"Vhorn, o Rei-Vespa": ["anel_de_cobre", "anel_de_cobre", "esfera_velocidade"],
	"A Boca da Enseada": ["manto_de_eco", "esfera_magia"],
	"A Mae-Esporo Antiga": ["broche_de_foco", "esfera_magia"],
	"A Coroa Afogada": ["coroa_afogada", "esfera_defesa"],
	"O Cantor de Pedra": ["cajado_runico", "esfera_magia", "esfera_magia"],
	"Colosso Ancestral": ["couraca_de_placas", "esfera_defesa"],
	"Ysbra, a Wyrm Branca": ["lamina_de_geada", "esfera_habilidade", "esfera_habilidade"],
}


## O que este chefe deixa. Vazio para quem nao e chefe, e para chefe que ainda
## nao esta na tabela.
static func do_chefe(ed: EnemyData) -> Array[String]:
	var saida: Array[String] = []
	if ed == null or not DE_CHEFE.has(ed.enemy_name):
		return saida
	for id: Variant in DE_CHEFE[ed.enemy_name]:
		var s := String(id)
		if Inventory.CATALOGO.has(s) or Armory.existe(s) or Esferas.eh_esfera(s):
			saida.append(s)
	return saida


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
