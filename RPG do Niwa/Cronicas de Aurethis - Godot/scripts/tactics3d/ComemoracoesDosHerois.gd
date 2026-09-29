class_name ComemoracoesDosHerois
extends RefCounted

## Uma comemoração de vitória PRÓPRIA para cada um dos dezesseis (cliente,
## 24/09/2026).
##
## ## O que havia antes, medido
##
## `UnitSprite3D.TEMPOS_DA_VITORIA` alternava "vitoria" e "vitoria_b" — e em
## quinze dos dezesseis as duas caem na MESMA célula da folha
## (`ArteImportada.POSE_PARA_COLUNA`: as duas vão para `FRENTE`, que é o desenho
## de parado). Ou seja: a comemoração era o boneco em pé, igual para todo mundo,
## com um ritmo de trocas que não trocava imagem nenhuma. Só a Mirim tinha
## célula própria (`FOLHA_COMPLETA`, [5, 3]).
##
## ## O que é exclusivo aqui, e o que não é
##
## O DESENHO continua sendo o que existe: as nove células da folha de cada herói
## (frente, costas, perfil, perfil B, guarda, golpe, dano, derrota e a célula da
## aura) mais a folha HD de caminhada. Gente só entra no jogo com arte
## desenhada — o gerador é de bicho —, então não há pose nova inventada para
## ninguém aqui.
##
## O que é exclusivo é a COREOGRAFIA: que células, em que ordem, por quanto
## tempo, de que vista, com que deslocamento do corpo e com que efeito. É a
## mesma gramática do golpe e da entrada em campo, onde o peso vem do tempo e do
## deslocamento e não de um desenho novo. Dezesseis gestos diferentes saem daí:
## o Niwa embainha de costas, o Léo crava a espada, o Lucca deixa o livro
## escapar, o Tico dá dois socos no ar, o Reger reza.
##
## Se o cliente quiser a vitória DESENHADA — uma célula de comemoração por
## herói, nas três vistas —, isso é pedido de arte ao Codex, e esta tabela passa
## a apontar para ela sem mudar de forma: troca-se o nome da pose e mais nada.
##
## ## Como se lê um passo
##
##   pose     nome de pose do jogo (ver `ArteImportada.POSE_PARA_COLUNA`)
##   seg      quanto ele fica na tela
##   vista    "frente", "perfil", "perfil_e" (espelhado) ou "costas"
##   sobe     quanto o corpo sobe no meio do passo, em unidades de mundo
##   lado     quanto ele avança na direção para a qual está olhando
##   esmaga   achatamento da placa no meio do passo (peso, impulso)
##   fx       um nome de `BattleFX.comemoracao`
##   brilho   clarão na própria placa, de 0 a 1
##
## `podio` são as duas poses que ficam alternando DEPOIS da coreografia, até o
## jogador fechar a tela de vitória. Existe porque a tela não fecha mais sozinha
## (24/09/2026): sem o laço, o vencedor congelaria num quadro, e uma tela parada
## com dezesseis bonecos imóveis lê como jogo travado.

const FACING_DA_VISTA := {
	"frente": Vector2i(0, 1),
	"costas": Vector2i(0, -1),
	"perfil": Vector2i(1, 0),
	"perfil_e": Vector2i(-1, 0),
}


## As nove imagens que a folha de um herói tem, e que são o vocabulário desta
## tabela inteira. Medidas, não supostas (sonda das células, 24/09/2026):
##
##   parado de FRENTE, de COSTAS e de PERFIL, e a passagem de perfil    4
##   guarda, golpe, aura, dano e o corpo caído                          5
##
## A parte que decide a escrita dos roteiros: guarda, golpe, aura, dano e caído
## são a MESMA imagem em qualquer vista — a folha não os desenha por lado. Só o
## parado e a caminhada mudam de desenho quando o corpo vira. Então quem quiser
## quatro imagens diferentes num gesto tem de misturar as duas famílias: virar o
## corpo durante uma guarda não troca nada, e alternar guarda e golpe dá dois.
##
## O Lucca é o único com oito em vez de nove: na folha dele a aura é a mesma
## célula da guarda. O roteiro dele não usa aura por isso, e não por gosto.
## A Mirim tem dez, com célula de vitória própria (`FOLHA_COMPLETA`, [5, 3]).
const ROTEIROS := {
	## Lu — espada de ferro, soldado de linha. Recolhe, estoca, guarda e encara:
	## o gesto mais direto do elenco, para o personagem mais direto.
	"lu_final": {
		"cor": Color(0.86, 0.88, 0.94),
		"podio": ["defesa", "parado"],
		"passos": [
			{"vista": "perfil", "pose": "parado", "seg": 0.20, "lado": -0.08},
			{"vista": "perfil", "pose": "ataque", "seg": 0.24, "lado": 0.30,
				"esmaga": Vector2(1.08, 0.94), "fx": "corte"},
			{"vista": "perfil", "pose": "defesa", "seg": 0.34, "lado": -0.06},
			{"vista": "frente", "pose": "parado", "seg": 0.28, "sobe": 0.06},
			{"vista": "frente", "pose": "defesa", "seg": 0.34, "sobe": 0.08, "fx": "anel"},
		],
	},
	## Bill — Passo Leve. Sai do chão, cruza no ar na passagem da caminhada e
	## aterrissa. É o único que comemora SAINDO do lugar.
	"bill_final": {
		"cor": Color(0.80, 0.92, 0.86),
		"podio": ["defesa", "parado"],
		"passos": [
			{"vista": "frente", "pose": "parado", "seg": 0.18, "sobe": 0.28,
				"esmaga": Vector2(0.92, 1.10), "mantem": true},
			{"vista": "perfil", "pose": "andar_b", "seg": 0.26, "sobe": 0.52,
				"lado": 0.24, "mantem": true},
			{"vista": "perfil", "pose": "parado", "seg": 0.24,
				"esmaga": Vector2(1.14, 0.86), "fx": "poeira"},
			{"vista": "perfil", "pose": "defesa", "seg": 0.26},
			{"vista": "frente", "pose": "defesa", "seg": 0.34, "fx": "faiscas"},
		],
	},
	## Kobbin — megafone. Não tem arma para erguer: ele GRITA, primeiro para o
	## grupo, de lado, depois para quem está olhando. O som sai em ondas.
	"kobbin_final": {
		"cor": Color(0.94, 0.86, 0.62),
		"podio": ["magia", "defesa"],
		"passos": [
			{"vista": "perfil", "pose": "parado", "seg": 0.22},
			{"vista": "perfil", "pose": "magia", "seg": 0.45, "fx": "acordes"},
			{"vista": "frente", "pose": "magia", "seg": 0.50, "sobe": 0.06,
				"fx": "acordes", "brilho": 0.5},
			{"vista": "frente", "pose": "defesa", "seg": 0.32},
		],
	},
	## Ronin — lança. Um passo à frente, crava a haste no chão e assume a guarda
	## alta. O peso está no esmagamento e na poeira, e não num desenho de
	## impacto que a folha não tem.
	"ronin_hd_v2": {
		"cor": Color(0.92, 0.94, 1.00),
		"podio": ["defesa", "parado"],
		"passos": [
			{"vista": "perfil", "pose": "andar_b", "seg": 0.20, "lado": 0.18},
			{"vista": "perfil", "pose": "ataque", "seg": 0.20,
				"esmaga": Vector2(1.12, 0.88), "fx": "poeira"},
			{"vista": "perfil", "pose": "defesa", "seg": 0.44},
			{"vista": "frente", "pose": "parado", "seg": 0.26},
			{"vista": "frente", "pose": "defesa", "seg": 0.32, "fx": "anel"},
		],
	},
	## Reger — o único que cura (ADR-018). A vitória dele é uma prece: nada de
	## arma, a cabeça de lado para o alto, as cruzes subindo e um clarão no fim.
	"reger_final": {
		"cor": Color(0.96, 0.92, 0.70),
		"podio": ["magia", "parado"],
		"passos": [
			{"vista": "perfil", "pose": "parado", "seg": 0.26},
			{"vista": "frente", "pose": "magia", "seg": 0.65, "sobe": 0.08,
				"fx": "cruzes", "brilho": 0.6},
			{"vista": "frente", "pose": "defesa", "seg": 0.34},
			{"vista": "frente", "pose": "parado", "seg": 0.32, "fx": "clarao"},
		],
	},
	## Tico — punhos e Esquiva. Dois socos no ar, curtos, um pulo no lugar e a
	## guarda de volta. São os passos mais rápidos da tabela, de propósito.
	"tico_final": {
		"cor": Color(0.94, 0.88, 0.74),
		"podio": ["defesa", "parado"],
		"passos": [
			{"vista": "perfil", "pose": "ataque", "seg": 0.14, "lado": 0.16, "fx": "corte"},
			{"vista": "perfil", "pose": "defesa", "seg": 0.12, "lado": -0.10},
			{"vista": "perfil", "pose": "ataque", "seg": 0.14, "lado": 0.18, "fx": "corte"},
			{"vista": "perfil", "pose": "andar_b", "seg": 0.22, "sobe": 0.22},
			{"vista": "frente", "pose": "parado", "seg": 0.24, "esmaga": Vector2(1.06, 0.95)},
			{"vista": "frente", "pose": "defesa", "seg": 0.34, "fx": "estilhacos"},
		],
	},
	## Juka — rifle e traço Rocha. Descarrega de lado, baixa a arma e encosta a
	## coronha no chão de frente: o corpo AFUNDA no passo do apoio, em vez de
	## subir. É o único que termina mais baixo do que começou.
	"juka_final": {
		"cor": Color(0.72, 0.74, 0.78),
		"podio": ["defesa", "parado"],
		"passos": [
			{"vista": "perfil", "pose": "ataque", "seg": 0.20, "esmaga": Vector2(1.06, 0.95)},
			{"vista": "perfil", "pose": "defesa", "seg": 0.28},
			{"vista": "perfil", "pose": "parado", "seg": 0.24},
			{"vista": "frente", "pose": "defesa", "seg": 0.26, "sobe": -0.05,
				"esmaga": Vector2(1.10, 0.90), "fx": "poeira"},
			{"vista": "frente", "pose": "parado", "seg": 0.34},
		],
	},
	## Bradesko — rapieira e Corte Ardente. Saudação de esgrima: o corte sai, o
	## corpo recolhe na passagem, a lâmina volta à frente do rosto e a chama
	## sobe por ela.
	"bradesko_final": {
		"cor": Color(1.00, 0.52, 0.22),
		"podio": ["defesa", "parado"],
		"passos": [
			{"vista": "perfil", "pose": "ataque", "seg": 0.20, "lado": 0.24, "fx": "corte"},
			{"vista": "perfil", "pose": "andar_b", "seg": 0.18, "lado": -0.12},
			{"vista": "perfil", "pose": "defesa", "seg": 0.26},
			{"vista": "frente", "pose": "defesa", "seg": 0.34, "fx": "coluna"},
			{"vista": "frente", "pose": "parado", "seg": 0.32},
		],
	},
	## Thauan — violão e Caçador de Ecos. Dedilha de perfil, o som sai em anéis,
	## e só no fim ele se vira para quem está olhando.
	"thauan_final": {
		"cor": Color(0.88, 0.78, 0.54),
		"podio": ["magia", "parado"],
		"passos": [
			{"vista": "perfil", "pose": "parado", "seg": 0.22, "lado": 0.06},
			{"vista": "perfil", "pose": "magia", "seg": 0.48, "fx": "acordes"},
			{"vista": "perfil", "pose": "defesa", "seg": 0.26, "lado": -0.06},
			{"vista": "frente", "pose": "magia", "seg": 0.44, "fx": "acordes"},
		],
	},
	## Alan — pistola e traço Rapina. Dispara, ergue o cano, sopra e só então
	## encara. O tempo mais longo dele é o do cano no alto: é o que faz o gesto
	## ler como pistoleiro e não como mais um ataque.
	"alan_final": {
		"cor": Color(1.00, 0.62, 0.28),
		"podio": ["defesa", "parado"],
		"passos": [
			{"vista": "perfil", "pose": "ataque", "seg": 0.16, "lado": 0.12, "fx": "corte"},
			{"vista": "perfil", "pose": "defesa", "seg": 0.34, "sobe": 0.08},
			{"vista": "perfil", "pose": "parado", "seg": 0.26, "fx": "faiscas"},
			{"vista": "frente", "pose": "parado", "seg": 0.22},
			{"vista": "frente", "pose": "defesa", "seg": 0.32},
		],
	},
	## MV — Luz de Amparo, a guarda que protege os outros. A comemoração dele é
	## o escudo abrindo: um passo à frente, clarão, anel, e a lâmina baixando.
	"mv_final": {
		"cor": Color(0.96, 0.90, 0.62),
		"podio": ["defesa", "magia"],
		"passos": [
			{"vista": "perfil", "pose": "andar_b", "seg": 0.20, "lado": 0.14},
			{"vista": "frente", "pose": "magia", "seg": 0.55, "sobe": 0.06,
				"fx": "clarao", "brilho": 0.7},
			{"vista": "frente", "pose": "magia", "seg": 0.32, "fx": "anel"},
			{"vista": "frente", "pose": "defesa", "seg": 0.34},
		],
	},
	## Lucca — Sorte do Tolo e Página Errada. A única comemoração com um ERRO
	## dentro: as páginas escapam, ele leva o susto (única vez que a célula de
	## DANO aparece numa vitória), corre atrás e recupera o livro. O traço dele é
	## esse, e a vitória é o lugar em que ele pode aparecer sem custo.
	##
	## Sem aura: na folha dele a aura é a mesma imagem da guarda, então pedi-la
	## seria um quadro que não troca nada.
	"lucca_invocador_v2": {
		"cor": Color(0.72, 0.76, 0.98),
		"podio": ["defesa", "parado"],
		"passos": [
			{"vista": "frente", "pose": "defesa", "seg": 0.24, "fx": "paginas"},
			{"vista": "frente", "pose": "dano", "seg": 0.24, "lado": -0.12,
				"esmaga": Vector2(0.94, 1.06)},
			{"vista": "perfil", "pose": "andar_b", "seg": 0.22, "lado": 0.20},
			{"vista": "frente", "pose": "parado", "seg": 0.26},
			{"vista": "frente", "pose": "defesa", "seg": 0.36, "fx": "faiscas"},
		],
	},
	## Léo — Ronda do Juramento. Um passo, crava a espada longa no chão e fica
	## de guarda sobre ela: o juramento é o tempo PARADO depois do impacto, e
	## por isso ele tem o passo mais longo da tabela.
	"leo_final": {
		"cor": Color(0.96, 0.90, 0.62),
		"podio": ["defesa", "parado"],
		"passos": [
			{"vista": "perfil", "pose": "andar_b", "seg": 0.22, "lado": 0.16},
			{"vista": "perfil", "pose": "ataque", "seg": 0.18, "sobe": -0.03,
				"esmaga": Vector2(1.12, 0.88), "fx": "poeira"},
			{"vista": "perfil", "pose": "defesa", "seg": 0.50},
			{"vista": "perfil", "pose": "parado", "seg": 0.24},
			{"vista": "frente", "pose": "defesa", "seg": 0.40, "fx": "coluna"},
		],
	},
	## Gabideus — chicote e Contragolpe. Dois estalos, com um recuo entre eles:
	## o chicote é a única arma do elenco que volta antes de bater de novo.
	"gabideus_final": {
		"cor": Color(0.78, 0.86, 0.62),
		"podio": ["defesa", "parado"],
		"passos": [
			{"vista": "perfil", "pose": "ataque", "seg": 0.16, "lado": 0.26, "fx": "corte"},
			{"vista": "perfil", "pose": "parado", "seg": 0.18, "lado": -0.12},
			{"vista": "perfil", "pose": "ataque", "seg": 0.16, "lado": 0.20, "fx": "estilhacos"},
			{"vista": "perfil", "pose": "andar_b", "seg": 0.20, "lado": -0.10},
			{"vista": "frente", "pose": "defesa", "seg": 0.36},
		],
	},
	## Niwa — katana e Corte Seguinte. O corte sai, ele VIRA DE COSTAS e
	## embainha; só depois se volta para o jogador. É a única vez em todo o jogo
	## em que alguém comemora de costas, e é o gesto que o personagem-título
	## merecia ter.
	"niwa_final": {
		"cor": Color(0.86, 0.88, 0.92),
		"podio": ["defesa", "parado"],
		"passos": [
			{"vista": "perfil", "pose": "ataque", "seg": 0.20, "lado": 0.24, "fx": "corte"},
			{"vista": "perfil", "pose": "defesa", "seg": 0.22},
			{"vista": "costas", "pose": "parado", "seg": 0.46, "fx": "faiscas"},
			{"vista": "frente", "pose": "parado", "seg": 0.24},
			{"vista": "frente", "pose": "defesa", "seg": 0.32, "fx": "clarao"},
		],
	},
	## Mirim — a única com célula de vitória DESENHADA (`FOLHA_COMPLETA`,
	## [5, 3]). Aqui a coreografia serve ao desenho, e não o contrário: o frasco
	## sai, brilha, e a pose própria dela é que segura o fim.
	"mirim_alquimista": {
		"cor": Color(0.62, 0.86, 0.40),
		"podio": ["vitoria", "parado"],
		"passos": [
			{"vista": "frente", "pose": "usar_a", "seg": 0.24},
			{"vista": "frente", "pose": "usar_b", "seg": 0.30, "fx": "faiscas"},
			{"vista": "perfil", "pose": "parado", "seg": 0.20},
			{"vista": "frente", "pose": "vitoria", "seg": 0.55, "sobe": 0.10, "fx": "anel"},
		],
	},
}


static func tem(arquetipo: String) -> bool:
	return ROTEIROS.has(arquetipo)


static func passos(arquetipo: String) -> Array:
	if not ROTEIROS.has(arquetipo):
		return []
	return (ROTEIROS[arquetipo] as Dictionary)["passos"]


static func podio(arquetipo: String) -> Array:
	if not ROTEIROS.has(arquetipo):
		return []
	return (ROTEIROS[arquetipo] as Dictionary)["podio"]


static func cor(arquetipo: String) -> Color:
	if not ROTEIROS.has(arquetipo):
		return Color(1.0, 0.92, 0.58)
	return (ROTEIROS[arquetipo] as Dictionary)["cor"]


## Quanto a coreografia inteira dura, sem o laço do pódio.
static func duracao(arquetipo: String) -> float:
	var total := 0.0
	for p: Dictionary in passos(arquetipo):
		total += float(p["seg"])
	return total
