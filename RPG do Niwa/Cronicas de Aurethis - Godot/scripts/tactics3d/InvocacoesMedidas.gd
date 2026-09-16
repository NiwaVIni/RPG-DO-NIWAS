## GERADO por tools/corta_invocacoes.py. Nao editar a mao: rode o script de novo.
##
## Tamanho de cada recorte e a linha do CHAO (pixels contados de baixo), que e
## onde o pe da criatura encosta. `InvocacaoCena` usa o chao para a placa
## nascer com o pe no tile, como os herois.
class_name InvocacoesMedidas
extends RefCounted

const MEDIDAS := {
	"duende": {"largura": 127, "altura": 130, "chao": 3, "porte": "pequeno"},
	"shiva": {"largura": 196, "altura": 183, "chao": 4, "porte": "medio"},
	"perun": {"largura": 155, "altura": 196, "chao": 4, "porte": "medio"},
	"ifrit": {"largura": 255, "altura": 244, "chao": 8, "porte": "medio"},
	"sylph": {"largura": 188, "altura": 156, "chao": 9, "porte": "pequeno"},
	"titan": {"largura": 286, "altura": 248, "chao": 6, "porte": "colosso"},
	"carbunculo": {"largura": 184, "altura": 167, "chao": 5, "porte": "pequeno"},
	"fada": {"largura": 172, "altura": 141, "chao": 7, "porte": "pequeno"},
	"golem": {"largura": 284, "altura": 257, "chao": 14, "porte": "colosso"},
	"lich": {"largura": 169, "altura": 187, "chao": 12, "porte": "medio"},
	"salamandra": {"largura": 298, "altura": 188, "chao": 8, "porte": "medio"},
	"leviata": {"largura": 222, "altura": 250, "chao": 5, "porte": "colosso"},
	"odin": {"largura": 205, "altura": 200, "chao": 5, "porte": "medio"},
	"bahamut": {"largura": 308, "altura": 255, "chao": 9, "porte": "colosso"},
	"ciclope": {"largura": 305, "altura": 261, "chao": 8, "porte": "colosso"},
	"aion": {"largura": 152, "altura": 187, "chao": 10, "porte": "medio"},
}
