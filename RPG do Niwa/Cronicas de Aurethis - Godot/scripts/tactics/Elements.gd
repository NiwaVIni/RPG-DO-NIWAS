class_name Elements
extends RefCounted

## Os elementos e como cada corpo responde a eles.
##
## Existe para resolver uma pergunta de design: se magia nunca erra, o que
## impede o jogador de conjurar sempre? A resposta aqui é RESISTÊNCIA — o mesmo
## feitiço rende diferente conforme o alvo — somada à recarga da habilidade.
## As duas coisas são visíveis ANTES de gastar MP. Nenhuma delas é um dado
## escondido: o jogador que erra o elemento errou de olhos abertos, e isso é
## decisão, não azar.

const FISICO := "fisico"
const BRASA := "brasa"
const GELO := "gelo"
const TERRA := "terra"
const LUZ := "luz"
const SOMBRA := "sombra"
const ECO := "eco"

const TODOS := [FISICO, BRASA, GELO, TERRA, LUZ, SOMBRA, ECO]

## Nome de tela e cor de cada elemento, para o HUD não precisar de tabela própria.
const INFO := {
	FISICO: {"nome": "Físico", "cor": Color(0.86, 0.86, 0.90)},
	BRASA:  {"nome": "Brasa",  "cor": Color(1.00, 0.55, 0.25)},
	GELO:   {"nome": "Gelo",   "cor": Color(0.62, 0.88, 0.98)},
	TERRA:  {"nome": "Terra",  "cor": Color(0.76, 0.60, 0.36)},
	LUZ:    {"nome": "Luz",    "cor": Color(0.98, 0.92, 0.62)},
	SOMBRA: {"nome": "Sombra", "cor": Color(0.66, 0.48, 0.88)},
	ECO:    {"nome": "Eco",    "cor": Color(0.66, 0.72, 0.98)},
}

## Faixas de resistência. Fora desta escala o combate vira loteria: um alvo que
## anula um elemento faz o jogador guardar a habilidade em vez de usá-la, e uma
## fraqueza acima do dobro transforma acertar o elemento em botão de vitória.
const IMUNE := 0.0
const FORTE := 0.55
const NEUTRO := 1.0
const FRACO := 1.55

## Resistência que cada BUILD concede a quem a veste. Casa com a identidade:
## quem trabalha com brasa aguenta brasa e sofre com gelo.
const POR_BUILD := {
	"vanguarda": {TERRA: FORTE, SOMBRA: FRACO},
	"baluarte":  {FISICO: FORTE, TERRA: FORTE, ECO: FRACO},
	"lamina":    {SOMBRA: FORTE, LUZ: FRACO},
	"punho":     {ECO: FORTE, GELO: FRACO},
	"cinza":     {BRASA: FORTE, GELO: FRACO},
	"vigilia":   {LUZ: FORTE, SOMBRA: FORTE, FISICO: FRACO},
	"raiz":      {TERRA: FORTE, BRASA: FRACO},
	"cantico":   {ECO: FORTE, TERRA: FRACO},
}

## Resistência por família do bestiário.
const POR_FAMILIA := {
	"Ecos":               {ECO: IMUNE, LUZ: FRACO, FISICO: FORTE},
	"Espiritos Elementais": {GELO: FORTE, BRASA: FRACO},
	"Geleiformes":        {GELO: IMUNE, BRASA: FRACO},
	"Chefes":              {FISICO: FORTE, TERRA: FORTE, ECO: FRACO},
	"Guardioes de Pedra": {TERRA: IMUNE, FISICO: FORTE, GELO: FRACO},
	"Trapaceiros das Sombras": {SOMBRA: FORTE, LUZ: FRACO},
	"Wyrms":              {BRASA: IMUNE, GELO: FRACO},
	"Feras da Mare":      {GELO: FORTE, BRASA: FORTE, ECO: FRACO},

	## --- As dezesseis famílias novas ------------------------------------------
	##
	## Toda família TEM de estar aqui. Ausência não dá erro — `tabela_de_familia`
	## devolve um dicionário vazio, e vazio quer dizer "neutro a tudo", que é
	## exatamente o que um bicho sem identidade elemental parece. O bestiário
	## inteiro passaria a ter resistência e o bicho novo, não, sem uma linha de
	## aviso em lugar nenhum.
	##
	## Nenhuma família nova é imune a mais de um elemento, e toda uma tem pelo
	## menos uma fraqueza. Imunidade dupla sem fraqueza é o desenho que produz o
	## inimigo que o grupo errado simplesmente não consegue vencer.
	"Vespario":           {BRASA: FORTE, GELO: FRACO},
	"Alcateia da Nevoa":  {GELO: FORTE, LUZ: FRACO},
	"Asas da Falesia":    {FISICO: FORTE, ECO: FRACO},
	"Afogados":           {GELO: IMUNE, SOMBRA: FORTE, LUZ: FRACO},
	"Ossada":             {SOMBRA: FORTE, FISICO: FORTE, LUZ: FRACO, TERRA: FRACO},
	"Fungos da Mata":     {TERRA: FORTE, SOMBRA: FORTE, BRASA: FRACO},
	"Cardume":            {GELO: IMUNE, BRASA: FRACO},
	"Salteadores da Enseada": {FISICO: FORTE, ECO: FRACO},

	## Os chefes. Cada um herda a identidade da parentela e acrescenta UMA
	## coisa que a parentela não tem — é o que faz a luta contra o chefe cobrar
	## um ajuste em vez de repetir o que já funcionava contra os comuns.
	"Alcateia de Grahl":  {GELO: FORTE, FISICO: FORTE, LUZ: FRACO},
	"Contramestre":       {FISICO: FORTE, SOMBRA: FORTE, ECO: FRACO},
	"Rei Vespa":          {BRASA: FORTE, SOMBRA: FORTE, GELO: FRACO},
	"Boca da Enseada":    {GELO: IMUNE, FISICO: FORTE, BRASA: FRACO},
	"Mae Esporo":         {TERRA: IMUNE, SOMBRA: FORTE, BRASA: FRACO},
	"Coroa Afogada":      {GELO: IMUNE, SOMBRA: FORTE, LUZ: FRACO},
	"Cantor de Pedra":    {TERRA: IMUNE, FISICO: FORTE, ECO: FRACO},
	## Ysbra é a única do jogo forte contra gelo E brasa. O jogador chega nela
	## com o bestiário todo aprendido e descobre que as duas respostas de sempre
	## não servem — a fraqueza dela é Eco, que quase nada do grupo carrega.
	"Wyrm Branca":        {GELO: FORTE, BRASA: FORTE, ECO: FRACO},
}


static func nome(elemento: String) -> String:
	return String(INFO.get(elemento, INFO[FISICO])["nome"])


static func cor(elemento: String) -> Color:
	return INFO.get(elemento, INFO[FISICO])["cor"]


## Rótulo curto do que vai acontecer, para o HUD avisar antes do gasto.
static func rotulo(fator: float) -> String:
	if fator <= 0.01:
		return "Imune"
	if fator < 0.85:
		return "Resiste"
	if fator > 1.15:
		return "Fraqueza"
	return ""


static func cor_do_rotulo(fator: float) -> Color:
	if fator <= 0.01:
		return Color(0.62, 0.64, 0.70)
	if fator < 0.85:
		return Color(0.58, 0.78, 0.96)
	if fator > 1.15:
		return Color(1.00, 0.72, 0.34)
	return Color(0.86, 0.88, 0.92)


static func tabela_de_build(build_id: String) -> Dictionary:
	return (POR_BUILD.get(build_id, {}) as Dictionary).duplicate()


static func tabela_de_familia(familia: String) -> Dictionary:
	return (POR_FAMILIA.get(familia, {}) as Dictionary).duplicate()
