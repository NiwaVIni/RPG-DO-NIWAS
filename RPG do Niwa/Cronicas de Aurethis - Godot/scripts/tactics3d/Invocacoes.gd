class_name Invocacoes
extends RefCounted

## As dezesseis invocações do Lucca: qual criatura aparece para qual habilidade.
##
## A tabela vem de `art/invocacoes_generated/manifesto.json` (13/09/2026), com os
## nomes que o cliente trocou: Moogle virou DUENDE, Ramuh virou PERUN e Zodiark
## virou AION. Ela está escrita aqui, e não lida do JSON em tempo de jogo, porque
## o manifesto carrega prompts e um .zip e não é arquivo de jogo; o teste de
## `InvocacoesTests` confere a tabela contra o manifesto, então as duas não
## divergem caladas.
##
## Esta tabela só diz QUEM APARECE. Custo, alvo, forma, condição e poder
## continuam inteiros em `NodeCatalog`: a invocação é a encenação da habilidade,
## não uma habilidade nova.

const PASTA := "res://art/invocacoes/"
const POSES := 3

## id da habilidade -> criatura (nome do recorte em `art/invocacoes/`)
const POR_HABILIDADE := {
	"lucca_chamado_duende": "duende",
	"lucca_chamado_shiva": "shiva",
	"lucca_chamado_perun": "perun",
	"lucca_pagina_marcada": "ifrit",
	"lucca_nota_de_rodape": "sylph",
	"lucca_chamado_titan": "titan",
	"lucca_chamado_carbunculo": "carbunculo",
	"lucca_erro_util": "fada",
	"lucca_ultimo_capitulo": "golem",
	"lucca_chamado_lich": "lich",
	"lucca_chamado_salamandra": "salamandra",
	"lucca_chamado_leviata": "leviata",
	"lucca_chamado_odin": "odin",
	"lucca_chamado_bahamut": "bahamut",
	"lucca_chamado_ciclope": "ciclope",
	"lucca_indice_remissivo": "aion",
}

## Para que lado o PODER sai no desenho. As criaturas de "direita" soltam o
## golpe para a direita da folha (o sopro da Salamandra, o raio do Bahamut, a
## onda do Leviatã, o talho do Odin); quando o alvo fica à esquerda na tela, a
## placa espelha, senão o sopro sai de costas para o inimigo. As de "frente"
## conjuram de frente e nunca espelham: espelhar um rosto simétrico não ganha
## nada e troca de lado o que o desenho pôs de propósito.
const OLHA := {
	"duende": "direita", "ifrit": "direita", "salamandra": "direita",
	"leviata": "direita", "odin": "direita", "bahamut": "direita",
}


static func tem(skill_id: String) -> bool:
	return POR_HABILIDADE.has(skill_id)


static func criatura(skill_id: String) -> String:
	return String(POR_HABILIDADE.get(skill_id, ""))


static func olha_para_direita(criatura_id: String) -> bool:
	return String(OLHA.get(criatura_id, "frente")) == "direita"


static func caminho(criatura_id: String, pose: int) -> String:
	return "%s%s_%d.png" % [PASTA, criatura_id, pose]


static func textura(criatura_id: String, pose: int) -> Texture2D:
	var p := caminho(criatura_id, pose)
	if not ResourceLoader.exists(p):
		return null
	return load(p) as Texture2D


static func medidas(criatura_id: String) -> Dictionary:
	return InvocacoesMedidas.MEDIDAS.get(criatura_id, {})
