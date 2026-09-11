class_name Identidades
extends RefCounted

## Quem cada um dos dezesseis É, independentemente da build que o jogador
## escolher para ele.
##
## O sistema tinha uma lacuna que só apareceu quando o elenco cresceu: a build
## decidia TUDO — números, arma, chapéu, habilidade, paleta. Duas pessoas na
## mesma build eram o mesmo personagem com nome diferente, e trocar de build
## apagava a identidade de quem já estava em campo. O jogador pediu o oposto
## com todas as letras: cada um com arma própria, habilidade própria e um jeito
## de jogar próprio, **mesmo que eu faça uma build diferente para ele**.
##
## Então a divisão passou a ser:
##
##   * **build** — o que a pessoa FAZ nesta batalha: a curva de atributos, o
##     papel na formação, o alcance, a mobilidade. Isso o jogador troca.
##   * **identidade** (este arquivo) — quem ela É: a arma que empunha, o
##     adereço que a distingue de longe, a habilidade de assinatura que ela
##     sempre sabe, e um traço que muda o jeito de jogá-la. Isso não se troca.
##
## Três regras que este arquivo tem de respeitar, e que `ProgressionTests`
## cobra uma por uma:
##
##   1. **Nada se repete.** Arma, adereço, id de assinatura e traço são únicos
##      entre os dezesseis. Dois personagens iguais em qualquer um desses
##      campos é falha de teste, não questão de gosto.
##   2. **Todo traço muda um número visível.** Traço que não altera dano,
##      alcance, movimento, defesa, MP ou chance de crítico é enfeite, e
##      enfeite descrito como mecânica é mentira para quem joga.
##   3. **A assinatura entra na lista de habilidades ANTES das da rede**, e
##      nunca é substituída pela da build. É o que garante que o personagem
##      continue reconhecível numa build que não é a dele.

## --- Traços ------------------------------------------------------------------
##
## Os ids abaixo são consumidos em dois lugares: `UnitFactory` (o que mexe na
## ficha na hora de montar) e `TacticalCombat` (o que só se sabe no momento do
## golpe). Quem for acrescentar traço precisa escrever o efeito num dos dois —
## a tabela sozinha não faz nada.

const PRIMEIRO_SANGUE := "primeiro_sangue"
const PASSO_LEVE := "passo_leve"
const MURALHA := "muralha"
const CONTRAGOLPE := "contragolpe"
const SOMBRA_FIEL := "sombra_fiel"
const LONGO_ALCANCE := "longo_alcance"
const MARE := "mare"
const ROCHA := "rocha"
const BRASA_VIVA := "brasa_viva"
const CACADOR := "cacador"
const RAPINA := "rapina"
const CANTICO_FIRME := "cantico_firme"
const SORTE_DO_TOLO := "sorte_do_tolo"
const SEDE := "sede"
const VENTO := "vento"
const GELO_ETERNO := "gelo_eterno"


## --- Quem se LE como curandeiro --------------------------------------------

## Quem possui cura direta forte. Thauan e Healer de suporte, mas foi definido
## sem cura direta; por isso nao entra nesta lista apesar da categoria.
##
## A lista existe porque o criterio nao esta em numero nenhum da ficha: esta no
## desenho. Aberta a folha dos dezesseis lado a lado, dois saltam — `heroi_03`,
## de armadura branca e dourada com uma haste de cabeca alada, e `heroi_12`, de
## placa dourada e maos abertas, sem arma na mao. Os outros catorze empunham
## lamina, arco ou cajado de ataque.
##
## Isso vira REGRA, e nao gosto, porque o teste cobra os dois lados:
##
##   * quem esta aqui tem de ter cura de forca cheia na arvore (`poder >= 1.0`);
##   * e quem NAO esta aqui nao pode ter nenhuma.
##
## A segunda metade e a que importa. Cura espalhada por meia dezena de arvores
## faz o curandeiro deixar de ser uma escolha de formacao — e faz o desenho
## mentir, porque ai qualquer um cura e ninguem parece curar. As guardas e os
## escudos continuam sendo `tipo: "cura"` de forca baixa em varias arvores: isso
## e ANTEPARO, e nao remendo, e a diferenca esta no numero.
##
## Nomes, e nao classes: quem muda de build continua sendo quem e.
const CURANDEIROS := ["Reger"]

## Forca a partir da qual um `tipo: "cura"` conta como cura de verdade, e nao
## como guarda. Todo anteparo do jogo fica em 0,95 ou menos; toda cura, em 1,0
## ou mais. O vao entre os dois nao e coincidencia — e onde a regra mora.
const CURA_DE_VERDADE := 1.0


const HEROIS := {
	"Lu": {
		"arma": "lanca", "adereco": "elmo_crista",
		"traco": PRIMEIRO_SANGUE, "traco_nome": "Primeiro Sangue",
		"traco_texto": "Bate 25% mais forte em quem ainda está com a vida cheia.",
		"assinatura": {
			"id": "furo_de_linha", "nome": "Furo de Linha", "elemento": Elements.FISICO,
			"descricao": "A lança entra pelo vão da formação e alcança quem está atrás.",
			"custo_mp": 7.0, "alcance_min": 1, "alcance_max": 2, "recarga": 1,
			"forma": "linha", "tamanho": 2, "alvo": "tile", "tipo": "fisico",
			"poder": 1.10, "fx": "corte", "cor": Color(0.86, 0.88, 0.94),
		},
	},
	"Bill": {
		"arma": "espada_curva", "adereco": "faixa",
		"traco": PASSO_LEVE, "traco_nome": "Passo Leve",
		"traco_texto": "Escombro, água e mato custam um passo só, como chão limpo.",
		"assinatura": {
			"id": "corte_de_passagem", "nome": "Corte de Passagem", "elemento": Elements.FISICO,
			"descricao": "Um talho dado de raspão, sem parar de andar.",
			"custo_mp": 5.0, "alcance_min": 1, "alcance_max": 1, "recarga": 0,
			"forma": "unico", "tamanho": 1, "alvo": "inimigo", "tipo": "fisico",
			"poder": 1.05, "fx": "corte", "cor": Color(0.80, 0.92, 0.86),
		},
	},
	"Kobbin": {
		"arma": "espada_ferro", "adereco": "elmo_fechado",
		"traco": MURALHA, "traco_nome": "Muralha",
		"traco_texto": "Segurando a posição sem andar no turno, a defesa sobe 40%.",
		"assinatura": {
			"id": "queda_de_martelo", "nome": "Queda de Martelo", "elemento": Elements.TERRA,
			"descricao": "O martelo desce e a laje racha em volta de quem levou.",
			"custo_mp": 9.0, "alcance_min": 1, "alcance_max": 1, "recarga": 2,
			"forma": "cruz", "tamanho": 1, "alvo": "tile", "tipo": "fisico",
			"poder": 1.15, "fx": "terra", "cor": Color(0.76, 0.68, 0.52),
		},
	},
	"Ronin": {
		"arma": "espada_longa", "adereco": "elmo_alado",
		"traco": CONTRAGOLPE, "traco_nome": "Contragolpe",
		"traco_texto": "Revida metade do dano em quem o acerta colado.",
		"assinatura": {
			"id": "guarda_alta", "nome": "Guarda Alta", "elemento": Elements.FISICO,
			"descricao": "Espera o golpe vir e responde por cima dele.",
			"custo_mp": 8.0, "alcance_min": 1, "alcance_max": 1, "recarga": 1,
			"forma": "unico", "tamanho": 1, "alvo": "inimigo", "tipo": "fisico",
			"poder": 1.30, "fx": "corte", "cor": Color(0.92, 0.94, 1.00),
		},
	},
	"Reger": {
		"arma": "adagas", "adereco": "capuz",
		"traco": SOMBRA_FIEL, "traco_nome": "Sombra Fiel",
		"traco_texto": "Pelas costas, a chance de crítico dobra outra vez.",
		"assinatura": {
			"id": "duas_luas", "nome": "Duas Luas", "elemento": Elements.SOMBRA,
			"descricao": "Duas lâminas entrando no mesmo instante, uma de cada lado.",
			"custo_mp": 7.0, "alcance_min": 1, "alcance_max": 1, "recarga": 1,
			"forma": "unico", "tamanho": 1, "alvo": "inimigo", "tipo": "fisico",
			"poder": 1.40, "fx": "corte", "cor": Color(0.62, 0.48, 0.86),
		},
	},
	"Tico": {
		"arma": "cajado_luz", "adereco": "diadema",
		"traco": LONGO_ALCANCE, "traco_nome": "Longo Alcance",
		"traco_texto": "Toda habilidade dela alcança uma casa a mais.",
		"assinatura": {
			"id": "toque_distante", "nome": "Toque Distante", "elemento": Elements.LUZ,
			"descricao": "A luz atravessa o campo e fecha a ferida de longe.",
			"custo_mp": 9.0, "alcance_min": 0, "alcance_max": 4, "recarga": 1,
			"forma": "unico", "tamanho": 1, "alvo": "aliado", "tipo": "cura",
			"poder": 1.35, "fx": "cura", "cor": Color(0.86, 0.96, 0.80),
		},
	},
	"Vicent": {
		"arma": "sabre", "adereco": "coroa_de_conchas",
		"traco": MARE, "traco_nome": "Maré",
		"traco_texto": "Recupera 8% do MP no começo de cada turno dela.",
		"assinatura": {
			"id": "ressaca", "nome": "Ressaca", "elemento": Elements.GELO,
			"descricao": "A água volta com força e leva quem estiver junta.",
			"custo_mp": 11.0, "alcance_min": 1, "alcance_max": 3, "recarga": 2,
			"forma": "losango", "tamanho": 1, "alvo": "tile", "tipo": "magico",
			"poder": 1.05, "fx": "gelo", "cor": Color(0.52, 0.82, 0.96),
		},
	},
	"Juka": {
		"arma": "rifle", "adereco": "elmo_de_barra",
		"traco": ROCHA, "traco_nome": "Rocha",
		"traco_texto": "Sofre 20% menos de todo dano físico.",
		"assinatura": {
			"id": "tiro_de_ruptura", "nome": "Tiro de Ruptura", "elemento": Elements.FISICO,
			"descricao": "Apoia o rifle no ombro e dispara contra a junta da armadura.",
			"custo_mp": 8.0, "alcance_min": 2, "alcance_max": 4, "recarga": 2,
			"forma": "unico", "tamanho": 1, "alvo": "inimigo", "tipo": "fisico",
			"poder": 1.20, "fx": "impacto", "cor": Color(0.72, 0.74, 0.78),
		},
	},
	"Bradesko": {
		"arma": "rapieira", "adereco": "chifres",
		"traco": BRASA_VIVA, "traco_nome": "Brasa Viva",
		"traco_texto": "O ataque comum dele conta como Brasa, e não como físico.",
		"assinatura": {
			"id": "corte_ardente", "nome": "Corte Ardente", "elemento": Elements.BRASA,
			"descricao": "O gume sai quente e o corte continua queimando.",
			"custo_mp": 8.0, "alcance_min": 1, "alcance_max": 1, "recarga": 1,
			"forma": "unico", "tamanho": 1, "alvo": "inimigo", "tipo": "fisico",
			"poder": 1.25, "fx": "chama", "cor": Color(1.00, 0.52, 0.22),
		},
	},
	"Thauan": {
		"arma": "violao", "adereco": "chapeu_pena",
		"traco": CACADOR, "traco_nome": "Caçador de Ecos",
		"traco_texto": "Bate 30% mais forte em quem já está abaixo de metade da vida, como um refrão final.",
		"assinatura": {
			"id": "acorde_medido", "nome": "Acorde Medido", "elemento": Elements.ECO,
			"descricao": "Dedilha uma nota seca que atravessa o campo e quebra a concentração do alvo.",
			"custo_mp": 6.0, "alcance_min": 2, "alcance_max": 4, "recarga": 1,
			"forma": "unico", "tamanho": 1, "alvo": "inimigo", "tipo": "magico",
			"poder": 1.15, "fx": "eco", "cor": Color(0.88, 0.78, 0.54),
		},
	},
	"Alan": {
		"arma": "pistola", "adereco": "chapeu_aba",
		"traco": RAPINA, "traco_nome": "Rapina",
		"traco_texto": "Recupera 12% do dano causado em MP.",
		"assinatura": {
			"id": "disparo_rapina", "nome": "Disparo Rapina", "elemento": Elements.BRASA,
			"descricao": "Um tiro curto que rouba calor do alvo e devolve fôlego ao atirador.",
			"custo_mp": 9.0, "alcance_min": 2, "alcance_max": 4, "recarga": 1,
			"forma": "unico", "tamanho": 1, "alvo": "inimigo", "tipo": "fisico",
			"poder": 1.10, "fx": "chama", "cor": Color(1.00, 0.62, 0.28),
		},
	},
	"MV": {
		"arma": "florete", "adereco": "veu_longo",
		"traco": CANTICO_FIRME, "traco_nome": "Cântico Firme",
		"traco_texto": "Aliados colados nela sofrem 15% menos dano.",
		"assinatura": {
			"id": "nota_sustentada", "nome": "Nota Sustentada", "elemento": Elements.ECO,
			"descricao": "Uma nota só, segurada até quem está por perto respirar de novo.",
			"custo_mp": 10.0, "alcance_min": 0, "alcance_max": 2, "recarga": 2,
			"forma": "losango", "tamanho": 1, "alvo": "tile", "tipo": "cura",
			"poder": 1.00, "fx": "cura", "cor": Color(0.80, 0.90, 1.00),
		},
	},
	"Lucca": {
		"arma": "livro", "adereco": "oculos_redondos",
		"traco": SORTE_DO_TOLO, "traco_nome": "Sorte do Tolo",
		"traco_texto": "Chance de crítico 12 pontos maior, em qualquer golpe.",
		"assinatura": {
			"id": "pagina_errada", "nome": "Página Errada", "elemento": Elements.ECO,
			"descricao": "Lê o trecho que não devia e alguma coisa acontece.",
			"custo_mp": 10.0, "alcance_min": 1, "alcance_max": 4, "recarga": 2,
			"forma": "losango", "tamanho": 1, "alvo": "tile", "tipo": "magico",
			"poder": 1.05, "fx": "eco", "cor": Color(0.72, 0.76, 0.98),
		},
	},
	"Léo": {
		"arma": "lamina_negra", "adereco": "mascara_de_osso",
		"traco": SEDE, "traco_nome": "Sede",
		"traco_texto": "Cura 15% de todo dano que causa.",
		"assinatura": {
			"id": "ceifa", "nome": "Ceifa", "elemento": Elements.SOMBRA,
			"descricao": "A foice roda rente ao chão e leva tudo que está colado.",
			"custo_mp": 10.0, "alcance_min": 0, "alcance_max": 0, "recarga": 2,
			"forma": "cruz", "tamanho": 1, "alvo": "tile", "tipo": "fisico",
			"poder": 0.95, "fx": "corte", "cor": Color(0.58, 0.42, 0.70),
		},
	},
	"Gabideus": {
		"arma": "chicote", "adereco": "galhada",
		"traco": VENTO, "traco_nome": "Vento",
		"traco_texto": "Anda uma casa a mais e não sofre penalidade por atacar de baixo.",
		"assinatura": {
			"id": "laco_longo", "nome": "Laço Longo", "elemento": Elements.FISICO,
			"descricao": "O açoite chega onde o braço não chega.",
			"custo_mp": 6.0, "alcance_min": 2, "alcance_max": 3, "recarga": 1,
			"forma": "unico", "tamanho": 1, "alvo": "inimigo", "tipo": "fisico",
			"poder": 1.10, "fx": "corte", "cor": Color(0.78, 0.86, 0.62),
		},
	},
	"Niwa": {
		"arma": "cajado_torto", "adereco": "capuz_de_pele",
		"traco": GELO_ETERNO, "traco_nome": "Gelo Eterno",
		"traco_texto": "A magia dela ignora metade da resistência de quem resiste.",
		"assinatura": {
			"id": "sopro_do_norte", "nome": "Sopro do Norte", "elemento": Elements.GELO,
			"descricao": "O frio que vem de onde ninguém mais mora.",
			"custo_mp": 12.0, "alcance_min": 2, "alcance_max": 4, "recarga": 2,
			"forma": "linha", "tamanho": 3, "alvo": "tile", "tipo": "magico",
			"poder": 1.10, "fx": "gelo", "cor": Color(0.66, 0.90, 1.00),
		},
	},
}


static func tem(nome: String) -> bool:
	return HEROIS.has(nome)


static func de(nome: String) -> Dictionary:
	return HEROIS.get(nome, {})


## A arma de identidade de CINCO personagens mudou em 25/08/2026, e vale saber
## por quê antes de mexer nela de novo.
##
## Kobbin carregava martelo, Bradesko machado, Vicent tridente, Léo foice e MV
## harpa. A folha de dezesseis heróis que o cliente entregou é toda de
## espadachins e não desenha nenhuma dessas cinco armas. A escolha foi entre
## deixar cinco de dezesseis como bonecos gerados ao lado de onze desenhados, ou
## casar a arma de identidade com o desenho.
##
## Ficou o desenho, porque o cliente disse duas vezes que os personagens estavam
## feios e nenhuma vez que sentia falta de um tridente. O que se perdeu foi
## variedade de arma PESSOAL; as doze equipáveis do `Armory` continuam inteiras,
## e é lá que a variedade mora agora.
##
## Reverter é uma linha por personagem aqui, mais tirar o nome dele de
## `ArteImportada.ARQUETIPO_DE_HEROI`.
static func arma(nome: String, padrao: String) -> String:
	var d := de(nome)
	return String(d.get("arma", padrao)) if not d.is_empty() else padrao


static func adereco(nome: String, padrao: String) -> String:
	var d := de(nome)
	return String(d.get("adereco", padrao)) if not d.is_empty() else padrao


static func traco(nome: String) -> String:
	return String(de(nome).get("traco", ""))


static func traco_nome(nome: String) -> String:
	return String(de(nome).get("traco_nome", ""))


static func traco_texto(nome: String) -> String:
	return String(de(nome).get("traco_texto", ""))


## A habilidade de assinatura, já pronta. Devolve `null` para quem não estiver
## na tabela — inimigos e qualquer nome que apareça de fora.
static func assinatura(nome: String) -> TacticalSkill:
	var d := de(nome)
	if d.is_empty() or not d.has("assinatura"):
		return null
	return TacticalSkill.criar(d["assinatura"])


static func nomes() -> Array[String]:
	var saida: Array[String] = []
	for n in HEROIS.keys():
		saida.append(String(n))
	saida.sort()
	return saida
