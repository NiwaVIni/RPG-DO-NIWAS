class_name NodeCatalog
extends RefCounted

## A tabela da rede de progressão. **É o único arquivo que se edita para mudar
## nomes, habilidades, custos ou o desenho da rede.** Nada abaixo daqui inventa
## conteúdo: `ProgressionGraph` só lê o que está escrito neste arquivo.
##
## Os `id` são o que o save usa (`user://loadout.json`). Troque o `nome` à
## vontade; mudar um `id` invalida o save de quem já tinha aquele nó.
##
## ## Desenho da rede
##
## Anéis concêntricos, não uma árvore. A diferença importa: numa árvore, escolher
## um ramo fecha os outros para sempre. Aqui os nós de um mesmo anel são vizinhos
## entre si, então dá para dar a volta e entrar no setor de outro arquétipo sem
## desfazer nada. É isso que sustenta a liberdade de misturar estilos — o
## arquétipo diz por onde se COMEÇA, não onde se termina.
##
##   anel 0  núcleo, um nó só, já adquirido
##   anel 1  três nós por setor    custo 1
##   anel 2  quatro nós por setor  custo 1
##   anel 3  cinco nós por setor   custo 2
##   anel 4  cinco nós por setor   custo 2
##   anel 5  três nós por setor    custo 3, é onde ficam os capstones
##
## São 20 nós por setor, 61 na rede. Somando tudo, um setor inteiro custa 36 BP
## e no nível 8 se tem 12: a rede é maior do que dá para comprar de propósito.
## Rede que se completa deixa de ser escolha e vira lista de compras.
##
## As posições são calculadas em coordenadas polares a partir do anel e do índice
## dentro do anel. Não há nenhuma coordenada escrita à mão — mexer no número de
## nós de um anel reacomoda tudo sozinho.

## --- Tipos de nó -------------------------------------------------------------

const FISICO := "fisico"
const MAGIA := "magia"
const DEFESA := "defesa"
const SUPORTE := "suporte"
const MOBILIDADE := "mobilidade"
const ESPECIAL := "especial"

## Cor e rótulo por tipo. A cor é a mesma no nó, na linha e no painel lateral —
## é o que deixa o jogador ler a rede sem legenda depois dos primeiros minutos.
const TIPOS := {
	FISICO: {"nome": "Físico", "cor": Color(0.92, 0.42, 0.34)},
	MAGIA: {"nome": "Magia", "cor": Color(0.56, 0.52, 0.94)},
	DEFESA: {"nome": "Defesa", "cor": Color(0.42, 0.74, 0.92)},
	SUPORTE: {"nome": "Suporte", "cor": Color(0.44, 0.86, 0.62)},
	MOBILIDADE: {"nome": "Mobilidade", "cor": Color(0.96, 0.80, 0.34)},
	ESPECIAL: {"nome": "Especial", "cor": Color(0.94, 0.62, 0.86)},
}


## --- Habilidades -------------------------------------------------------------

## Formato de `TacticalSkill.criar`, com um `tipo_no` a mais que só a rede usa.
## Trocar o `nome` aqui troca em toda a interface e em toda a batalha.
##
## O vocabulário é fechado, e sair dele produz habilidade que não funciona:
##   forma     "unico" | "cruz" | "losango" | "linha"   (`GridPathfinder`)
##   alvo      "inimigo" | "aliado" | "tile"
##   tipo      "fisico" | "magico" | "cura"
##   elemento  as sete constantes de `Elements`
##   fx        "cura" | "chama" | "gelo" | "eco" | "terra" | "arco"  (`BattleFX`)
const HABILIDADES := {
	## --- Fio Rúnico: bate e conjura pela mesma mão --------------------------
	"estocada_gravada": {
		"id": "estocada_gravada", "nome": "Estocada Gravada", "tipo_no": FISICO,
		"descricao": "Entra na guarda pela runa gasta no fio da lâmina.",
		"custo_mp": 6.0, "alcance_min": 1, "alcance_max": 2,
		"forma": "unico", "tamanho": 1, "alvo": "inimigo", "tipo": "fisico",
		"poder": 1.30, "recarga": 1, "elemento": Elements.FISICO,
		"fx": "arco", "cor": Color(0.94, 0.72, 0.52),
	},
	"lamina_crescente": {
		"id": "lamina_crescente", "nome": "Lâmina Crescente", "tipo_no": FISICO,
		"descricao": "Golpe ascendente que abre a guarda de quem aparar.",
		"custo_mp": 12.0, "alcance_min": 1, "alcance_max": 1,
		"forma": "unico", "tamanho": 1, "alvo": "inimigo", "tipo": "fisico",
		"poder": 1.55, "recarga": 2, "elemento": Elements.FISICO,
		"fx": "arco", "cor": Color(0.96, 0.56, 0.40),
	},
	"chama_runica": {
		"id": "chama_runica", "nome": "Chama Rúnica", "tipo_no": MAGIA,
		"descricao": "Acende a runa gravada no chão sob o alvo.",
		"custo_mp": 13.0, "alcance_min": 2, "alcance_max": 4,
		"forma": "unico", "tamanho": 1, "alvo": "inimigo", "tipo": "magico",
		"poder": 1.45, "recarga": 2, "elemento": Elements.BRASA,
		"fx": "chama", "cor": Color(0.98, 0.62, 0.30),
		"condicao": "queimadura",
	},
	"selo_partido": {
		"id": "selo_partido", "nome": "Selo Partido", "tipo_no": MAGIA,
		"descricao": "Quebra o selo no chão e o estouro sobe em volta.",
		"custo_mp": 16.0, "alcance_min": 2, "alcance_max": 4,
		"forma": "losango", "tamanho": 1, "alvo": "tile", "tipo": "magico",
		"poder": 1.25, "recarga": 3, "elemento": Elements.BRASA,
		"fx": "chama", "cor": Color(0.99, 0.52, 0.34),
	},
	"corte_astral": {
		"id": "corte_astral", "nome": "Corte Astral", "tipo_no": FISICO,
		"descricao": "Um talho que continua depois do alcance da lâmina.",
		"custo_mp": 15.0, "alcance_min": 1, "alcance_max": 2,
		"forma": "linha", "tamanho": 2, "alvo": "tile", "tipo": "fisico",
		"poder": 1.05, "recarga": 2, "elemento": Elements.SOMBRA,
		"fx": "arco", "cor": Color(0.72, 0.62, 0.96),
		"condicao": "veneno",
	},
	"juizo_rubro": {
		"id": "juizo_rubro", "nome": "Juízo Rubro", "tipo_no": ESPECIAL,
		"descricao": "A runa inteira se descarrega de uma vez, em cruz.",
		"custo_mp": 26.0, "alcance_min": 1, "alcance_max": 3,
		"forma": "cruz", "tamanho": 1, "alvo": "tile", "tipo": "magico",
		"poder": 1.60, "recarga": 4, "elemento": Elements.BRASA,
		"fx": "chama", "cor": Color(1.0, 0.46, 0.28),
	},

	## --- Alicerce: segura a linha e sustenta quem está atrás ----------------
	"postura_firme": {
		"id": "postura_firme", "nome": "Postura Firme", "tipo_no": DEFESA,
		"descricao": "Planta os dois pés e desconta o próximo baque.",
		"custo_mp": 8.0, "alcance_min": 0, "alcance_max": 0,
		"forma": "unico", "tamanho": 1, "alvo": "aliado", "tipo": "cura",
		"poder": 0.60, "recarga": 2, "elemento": Elements.TERRA,
		"condicao": "guarda",
		"fx": "terra", "cor": Color(0.46, 0.70, 0.94),
	},
	"martelo_de_pedra": {
		"id": "martelo_de_pedra", "nome": "Martelo de Pedra", "tipo_no": FISICO,
		"descricao": "Desce o peso todo e o chão responde junto.",
		"custo_mp": 11.0, "alcance_min": 1, "alcance_max": 1,
		"forma": "unico", "tamanho": 1, "alvo": "inimigo", "tipo": "fisico",
		"poder": 1.40, "recarga": 2, "elemento": Elements.TERRA,
		"fx": "terra", "cor": Color(0.78, 0.66, 0.46),
	},
	"foco_vital": {
		"id": "foco_vital", "nome": "Foco Vital", "tipo_no": SUPORTE,
		"descricao": "Concentra a própria ânima e recompõe o corpo.",
		"custo_mp": 11.0, "alcance_min": 0, "alcance_max": 2,
		"forma": "unico", "tamanho": 1, "alvo": "aliado", "tipo": "cura",
		"poder": 0.95, "recarga": 1, "elemento": Elements.LUZ,
		"condicao": "foco",
		"fx": "cura", "cor": Color(0.56, 0.94, 0.70),
	},
	"guarda_interna": {
		"id": "guarda_interna", "nome": "Guarda Interna", "tipo_no": DEFESA,
		"descricao": "Fecha a postura e devolve fôlego a quem está ao lado.",
		"custo_mp": 10.0, "alcance_min": 0, "alcance_max": 1,
		"forma": "cruz", "tamanho": 1, "alvo": "tile", "tipo": "cura",
		"poder": 0.55, "recarga": 2, "elemento": Elements.TERRA,
		"fx": "cura", "cor": Color(0.52, 0.80, 0.94),
	},
	"eco_curativo": {
		"id": "eco_curativo", "nome": "Eco Curativo", "tipo_no": SUPORTE,
		"descricao": "Um refrão curto que alcança todo o grupo por perto.",
		"custo_mp": 18.0, "alcance_min": 0, "alcance_max": 3,
		"forma": "losango", "tamanho": 1, "alvo": "tile", "tipo": "cura",
		"poder": 0.70, "recarga": 3, "elemento": Elements.ECO,
		"condicao": "bencao",
		"fx": "cura", "cor": Color(0.62, 0.92, 0.86),
	},
	"abrigo_de_luz": {
		"id": "abrigo_de_luz", "nome": "Abrigo de Luz", "tipo_no": ESPECIAL,
		"descricao": "Abre um teto de luz largo o bastante para a linha inteira.",
		"custo_mp": 28.0, "alcance_min": 0, "alcance_max": 3,
		"forma": "losango", "tamanho": 2, "alvo": "tile", "tipo": "cura",
		"poder": 0.85, "recarga": 4, "elemento": Elements.LUZ,
		"fx": "cura", "cor": Color(0.94, 0.94, 0.68),
	},

	## --- Andança: chega antes, corta fundo e sai ----------------------------
	"passo_veloz": {
		"id": "passo_veloz", "nome": "Passo Veloz", "tipo_no": MOBILIDADE,
		"descricao": "Avança e golpeia antes de o pé assentar.",
		"custo_mp": 7.0, "alcance_min": 1, "alcance_max": 3,
		"forma": "unico", "tamanho": 1, "alvo": "inimigo", "tipo": "fisico",
		"poder": 0.95, "recarga": 1, "elemento": Elements.FISICO,
		"fx": "arco", "cor": Color(0.98, 0.86, 0.44),
	},
	"corte_de_orvalho": {
		"id": "corte_de_orvalho", "nome": "Corte de Orvalho", "tipo_no": FISICO,
		"descricao": "A lâmina sai molhada e o corte esfria por dentro.",
		"custo_mp": 10.0, "alcance_min": 1, "alcance_max": 2,
		"forma": "unico", "tamanho": 1, "alvo": "inimigo", "tipo": "fisico",
		"poder": 1.20, "recarga": 1, "elemento": Elements.GELO,
		"fx": "gelo", "cor": Color(0.66, 0.90, 0.98),
	},
	"pulso_arcano": {
		"id": "pulso_arcano", "nome": "Pulso Arcano", "tipo_no": MAGIA,
		"descricao": "Solta a carga acumulada em anel ao redor do alvo.",
		"custo_mp": 14.0, "alcance_min": 2, "alcance_max": 4,
		"forma": "losango", "tamanho": 1, "alvo": "tile", "tipo": "magico",
		"poder": 1.15, "recarga": 2, "elemento": Elements.ECO,
		"fx": "eco", "cor": Color(0.58, 0.66, 0.98),
	},
	"sopro_frio": {
		"id": "sopro_frio", "nome": "Sopro Frio", "tipo_no": MAGIA,
		"descricao": "Uma faixa de ar parado que congela o que atravessa.",
		"custo_mp": 17.0, "alcance_min": 1, "alcance_max": 3,
		"forma": "linha", "tamanho": 3, "alvo": "tile", "tipo": "magico",
		"poder": 1.10, "recarga": 3, "elemento": Elements.GELO,
		"condicao": "lentidao",
		"fx": "gelo", "cor": Color(0.72, 0.92, 1.0),
	},
	"impacto_etereo": {
		"id": "impacto_etereo", "nome": "Impacto Etéreo", "tipo_no": ESPECIAL,
		"descricao": "Atravessa a guarda como se ela não estivesse ali.",
		"custo_mp": 20.0, "alcance_min": 1, "alcance_max": 3,
		"forma": "cruz", "tamanho": 1, "alvo": "tile", "tipo": "magico",
		"poder": 1.35, "recarga": 3, "elemento": Elements.SOMBRA,
		"condicao": "fragilidade",
		"fx": "eco", "cor": Color(0.90, 0.60, 0.94),
	},
	"sombra_dupla": {
		"id": "sombra_dupla", "nome": "Sombra Dupla", "tipo_no": ESPECIAL,
		"descricao": "Dois cortes no mesmo lugar, e só um deles se ouve.",
		"custo_mp": 24.0, "alcance_min": 1, "alcance_max": 4,
		"forma": "unico", "tamanho": 1, "alvo": "inimigo", "tipo": "fisico",
		"poder": 1.85, "recarga": 4, "elemento": Elements.SOMBRA,
		"fx": "arco", "cor": Color(0.62, 0.56, 0.86),
	},

	## --- As habilidades PESSOAIS -------------------------------------------
	##
	## Tres por pessoa, uma por degrau da arvore dela: a assinatura barata no
	## anel 2, a de meio no 3, e o remate no 5. Nenhuma e compartilhada — e o
	## que faz uma arvore nao ser a outra pintada de outra cor.
	##
	## O elemento e o `fx` saem da identidade (`Identidades.gd`), nao do gosto:
	## Ymira congela porque ela e de GELO, e Sable queima porque ela e de BRASA.
	## Uma habilidade pessoal cujo elemento nao bate com a ficha seria o mesmo
	## defeito que a arma desenhada que nao bate com a etiqueta.
	##
	## O MP foi escolhido contra o MP REAL do elenco no nivel 8, medido: vai de
	## 45 (Garrik, Orin, Kael, Brenna, Pyrrhus, Rook) a 124 (Ondina). O remate
	## mais caro custa 26 e cabe no menor bolso do grupo com folga. Habilidade
	## que o dono nao pode pagar e no comprado que nunca vira jogada — foi
	## assim que `mmp = 0` passou despercebido em oito familias de inimigo.
	##
	## As CONDICOES usadas aqui sao so as sete que `Condicoes.TABELA` ja tem.
	## A primeira versao inventou `cegueira`, `silencio` e `congelamento`, e as
	## tres reprovaram no teste que proibe habilidade pedindo condicao
	## inexistente — um erro silencioso de verdade: a habilidade funciona e so
	## nao faz a metade que o texto dela promete.
	##
	## `congelamento` NAO existe, e o nome que ficou no lugar dela e a licao:
	## `pes_de_gelo`. Perder o turno esta fora do sistema de condicoes de
	## proposito (ver o cabecalho de `Condicoes.gd`), entao o gelo da Ymira cobra
	## em MOVIMENTO e a unidade continua agindo. O nome mudou junto porque
	## `congelamento` prometia o que a condicao nao faz.

	## Garrik
	"garrik_escudo_de_aurethis": {
		"id": "garrik_escudo_de_aurethis", "nome": "Escudo de Aurethis", "tipo_no": DEFESA,
		"descricao": "Planta o escudo, e o baque seguinte bate nele em vez de em quem esta atras.",
		"custo_mp": 9.0, "alcance_min": 0, "alcance_max": 1,
		"forma": "unico", "tamanho": 1, "alvo": "aliado", "tipo": "cura",
		"poder": 0.55, "recarga": 2, "elemento": Elements.TERRA,
		"fx": "terra", "cor": Color(0.46, 0.70, 0.94),
		"condicao": "guarda",
	},
	"garrik_investida_de_ferro": {
		"id": "garrik_investida_de_ferro", "nome": "Investida de Ferro", "tipo_no": FISICO,
		"descricao": "Empurra com o escudo antes de a lamina chegar.",
		"custo_mp": 15.0, "alcance_min": 1, "alcance_max": 1,
		"forma": "unico", "tamanho": 1, "alvo": "inimigo", "tipo": "fisico",
		"poder": 1.45, "recarga": 2, "elemento": Elements.TERRA,
		"fx": "terra", "cor": Color(0.86, 0.62, 0.40),
	},
	"garrik_juramento_de_pedra": {
		"id": "garrik_juramento_de_pedra", "nome": "Juramento de Pedra", "tipo_no": ESPECIAL,
		"descricao": "O que ele jurou proteger para de sangrar por um instante.",
		"custo_mp": 24.0, "alcance_min": 0, "alcance_max": 2,
		"forma": "cruz", "tamanho": 1, "alvo": "tile", "tipo": "cura",
		"poder": 0.70, "recarga": 4, "elemento": Elements.TERRA,
		"fx": "terra", "cor": Color(0.52, 0.78, 0.62),
		"condicao": "guarda",
	},

	## Orin
	"orin_encontrao": {
		"id": "orin_encontrao", "nome": "Encontrao", "tipo_no": FISICO,
		"descricao": "Todo o peso do corpo atras de uma placa de aco.",
		"custo_mp": 8.0, "alcance_min": 1, "alcance_max": 1,
		"forma": "unico", "tamanho": 1, "alvo": "inimigo", "tipo": "fisico",
		"poder": 1.25, "recarga": 1, "elemento": Elements.TERRA,
		"fx": "terra", "cor": Color(0.72, 0.66, 0.52),
	},
	"orin_muro_vivo": {
		"id": "orin_muro_vivo", "nome": "Muro Vivo", "tipo_no": DEFESA,
		"descricao": "Ele fecha a passagem, e a passagem fica fechada.",
		"custo_mp": 14.0, "alcance_min": 0, "alcance_max": 0,
		"forma": "unico", "tamanho": 1, "alvo": "aliado", "tipo": "cura",
		"poder": 0.50, "recarga": 2, "elemento": Elements.TERRA,
		"fx": "terra", "cor": Color(0.46, 0.74, 0.90),
		"condicao": "guarda",
	},
	"orin_pedra_angular": {
		"id": "orin_pedra_angular", "nome": "Pedra Angular", "tipo_no": ESPECIAL,
		"descricao": "A pedra que segura o arco inteiro. Tirem ela e o resto desce.",
		"custo_mp": 23.0, "alcance_min": 1, "alcance_max": 2,
		"forma": "losango", "tamanho": 1, "alvo": "tile", "tipo": "fisico",
		"poder": 1.55, "recarga": 4, "elemento": Elements.TERRA,
		"fx": "terra", "cor": Color(0.62, 0.58, 0.48),
	},

	## Kael
	"kael_guarda_aberta": {
		"id": "kael_guarda_aberta", "nome": "Guarda Aberta", "tipo_no": DEFESA,
		"descricao": "Oferece o flanco de proposito, para quem morder pagar.",
		"custo_mp": 9.0, "alcance_min": 0, "alcance_max": 0,
		"forma": "unico", "tamanho": 1, "alvo": "aliado", "tipo": "cura",
		"poder": 0.45, "recarga": 2, "elemento": Elements.FISICO,
		"fx": "arco", "cor": Color(0.90, 0.72, 0.46),
	},
	"kael_revide": {
		"id": "kael_revide", "nome": "Revide", "tipo_no": FISICO,
		"descricao": "O golpe que ele guardou desde que apanhou.",
		"custo_mp": 15.0, "alcance_min": 1, "alcance_max": 1,
		"forma": "unico", "tamanho": 1, "alvo": "inimigo", "tipo": "fisico",
		"poder": 1.50, "recarga": 2, "elemento": Elements.FISICO,
		"fx": "arco", "cor": Color(0.94, 0.56, 0.38),
	},
	"kael_golpe_de_misericordia": {
		"id": "kael_golpe_de_misericordia", "nome": "Golpe de Misericordia", "tipo_no": ESPECIAL,
		"descricao": "Termina o que a paciencia dele comecou.",
		"custo_mp": 25.0, "alcance_min": 1, "alcance_max": 2,
		"forma": "unico", "tamanho": 1, "alvo": "inimigo", "tipo": "fisico",
		"poder": 1.85, "recarga": 4, "elemento": Elements.FISICO,
		"fx": "arco", "cor": Color(1.0, 0.44, 0.30),
	},

	## Brenna
	"brenna_estocada_longa": {
		"id": "brenna_estocada_longa", "nome": "Estocada Longa", "tipo_no": FISICO,
		"descricao": "A haste alcanca antes de o outro decidir avancar.",
		"custo_mp": 8.0, "alcance_min": 1, "alcance_max": 2,
		"forma": "unico", "tamanho": 1, "alvo": "inimigo", "tipo": "fisico",
		"poder": 1.30, "recarga": 1, "elemento": Elements.FISICO,
		"fx": "arco", "cor": Color(0.88, 0.80, 0.56),
	},
	"brenna_varredura": {
		"id": "brenna_varredura", "nome": "Varredura", "tipo_no": FISICO,
		"descricao": "Gira a lanca rente ao chao e derruba a linha da frente.",
		"custo_mp": 15.0, "alcance_min": 1, "alcance_max": 1,
		"forma": "cruz", "tamanho": 1, "alvo": "tile", "tipo": "fisico",
		"poder": 1.20, "recarga": 2, "elemento": Elements.FISICO,
		"fx": "arco", "cor": Color(0.92, 0.72, 0.44),
	},
	"brenna_lanca_do_alvorecer": {
		"id": "brenna_lanca_do_alvorecer", "nome": "Lanca do Alvorecer", "tipo_no": ESPECIAL,
		"descricao": "O primeiro sangue do dia, cobrado de uma vez so.",
		"custo_mp": 24.0, "alcance_min": 1, "alcance_max": 3,
		"forma": "linha", "tamanho": 2, "alvo": "tile", "tipo": "fisico",
		"poder": 1.60, "recarga": 4, "elemento": Elements.FISICO,
		"fx": "arco", "cor": Color(0.98, 0.86, 0.52),
	},

	## Fenn
	"fenn_meia_lua": {
		"id": "fenn_meia_lua", "nome": "Meia-Lua", "tipo_no": FISICO,
		"descricao": "Um corte curvo que sai de onde ninguem estava olhando.",
		"custo_mp": 8.0, "alcance_min": 1, "alcance_max": 1,
		"forma": "unico", "tamanho": 1, "alvo": "inimigo", "tipo": "fisico",
		"poder": 1.28, "recarga": 1, "elemento": Elements.FISICO,
		"fx": "arco", "cor": Color(0.90, 0.50, 0.54),
	},
	"fenn_repique": {
		"id": "fenn_repique", "nome": "Repique", "tipo_no": FISICO,
		"descricao": "Dois toques da mesma lamina antes de o pe voltar ao chao.",
		"custo_mp": 14.0, "alcance_min": 1, "alcance_max": 1,
		"forma": "unico", "tamanho": 1, "alvo": "inimigo", "tipo": "fisico",
		"poder": 1.48, "recarga": 2, "elemento": Elements.FISICO,
		"fx": "arco", "cor": Color(0.94, 0.44, 0.48),
	},
	"fenn_danca_curva": {
		"id": "fenn_danca_curva", "nome": "Danca Curva", "tipo_no": ESPECIAL,
		"descricao": "Ele atravessa o grupo inteiro e a lamina nao para.",
		"custo_mp": 23.0, "alcance_min": 1, "alcance_max": 2,
		"forma": "cruz", "tamanho": 1, "alvo": "tile", "tipo": "fisico",
		"poder": 1.50, "recarga": 4, "elemento": Elements.FISICO,
		"fx": "arco", "cor": Color(0.96, 0.38, 0.44),
	},

	## Pyrrhus
	"pyrrhus_estocada_quente": {
		"id": "pyrrhus_estocada_quente", "nome": "Estocada Quente", "tipo_no": FISICO,
		"descricao": "A ponta da rapieira sai da guarda ja acesa.",
		"custo_mp": 9.0, "alcance_min": 1, "alcance_max": 2,
		"forma": "unico", "tamanho": 1, "alvo": "inimigo", "tipo": "fisico",
		"poder": 1.30, "recarga": 1, "elemento": Elements.BRASA,
		"fx": "chama", "cor": Color(0.98, 0.66, 0.34),
		"condicao": "queimadura",
	},
	"pyrrhus_faisca": {
		"id": "pyrrhus_faisca", "nome": "Faisca", "tipo_no": MAGIA,
		"descricao": "O aco raspa o aco, e o que salta pega fogo.",
		"custo_mp": 15.0, "alcance_min": 1, "alcance_max": 3,
		"forma": "unico", "tamanho": 1, "alvo": "inimigo", "tipo": "magico",
		"poder": 1.40, "recarga": 2, "elemento": Elements.BRASA,
		"fx": "chama", "cor": Color(1.0, 0.58, 0.26),
		"condicao": "queimadura",
	},
	"pyrrhus_incendio_curto": {
		"id": "pyrrhus_incendio_curto", "nome": "Incendio Curto", "tipo_no": ESPECIAL,
		"descricao": "Queima rapido, e queima tudo que estiver perto.",
		"custo_mp": 25.0, "alcance_min": 1, "alcance_max": 3,
		"forma": "losango", "tamanho": 1, "alvo": "tile", "tipo": "magico",
		"poder": 1.55, "recarga": 4, "elemento": Elements.BRASA,
		"fx": "chama", "cor": Color(1.0, 0.46, 0.22),
		"condicao": "queimadura",
	},

	## Vex
	"vex_corte_faminto": {
		"id": "vex_corte_faminto", "nome": "Corte Faminto", "tipo_no": FISICO,
		"descricao": "A lamina negra pede, e ele deixa.",
		"custo_mp": 9.0, "alcance_min": 1, "alcance_max": 1,
		"forma": "unico", "tamanho": 1, "alvo": "inimigo", "tipo": "fisico",
		"poder": 1.32, "recarga": 1, "elemento": Elements.SOMBRA,
		"fx": "eco", "cor": Color(0.62, 0.34, 0.62),
	},
	"vex_sangria": {
		"id": "vex_sangria", "nome": "Sangria", "tipo_no": FISICO,
		"descricao": "O corte nao fecha enquanto ele estiver olhando.",
		"custo_mp": 15.0, "alcance_min": 1, "alcance_max": 1,
		"forma": "unico", "tamanho": 1, "alvo": "inimigo", "tipo": "fisico",
		"poder": 1.42, "recarga": 2, "elemento": Elements.SOMBRA,
		"fx": "eco", "cor": Color(0.72, 0.28, 0.48),
		"condicao": "veneno",
	},
	"vex_ceifa": {
		"id": "vex_ceifa", "nome": "Ceifa", "tipo_no": ESPECIAL,
		"descricao": "Um arco so, e o que estava em pe deixa de estar.",
		"custo_mp": 26.0, "alcance_min": 1, "alcance_max": 2,
		"forma": "cruz", "tamanho": 1, "alvo": "tile", "tipo": "fisico",
		"poder": 1.62, "recarga": 4, "elemento": Elements.SOMBRA,
		"fx": "eco", "cor": Color(0.56, 0.20, 0.44),
	},

	## Kiri
	"kiri_punhalada": {
		"id": "kiri_punhalada", "nome": "Punhalada", "tipo_no": FISICO,
		"descricao": "Perto o bastante para ouvir a respiracao do outro.",
		"custo_mp": 8.0, "alcance_min": 1, "alcance_max": 1,
		"forma": "unico", "tamanho": 1, "alvo": "inimigo", "tipo": "fisico",
		"poder": 1.35, "recarga": 1, "elemento": Elements.SOMBRA,
		"fx": "eco", "cor": Color(0.58, 0.52, 0.78),
	},
	"kiri_passo_de_sombra": {
		"id": "kiri_passo_de_sombra", "nome": "Passo de Sombra", "tipo_no": FISICO,
		"descricao": "Some de um lado, e a adaga aparece do outro.",
		"custo_mp": 14.0, "alcance_min": 1, "alcance_max": 2,
		"forma": "unico", "tamanho": 1, "alvo": "inimigo", "tipo": "fisico",
		"poder": 1.50, "recarga": 2, "elemento": Elements.SOMBRA,
		"fx": "eco", "cor": Color(0.48, 0.42, 0.72),
	},
	"kiri_noite_curta": {
		"id": "kiri_noite_curta", "nome": "Noite Curta", "tipo_no": ESPECIAL,
		"descricao": "Apaga a luz do tile, e quem fica sem ver nao mira.",
		"custo_mp": 23.0, "alcance_min": 1, "alcance_max": 3,
		"forma": "losango", "tamanho": 1, "alvo": "tile", "tipo": "magico",
		"poder": 1.45, "recarga": 4, "elemento": Elements.SOMBRA,
		"fx": "eco", "cor": Color(0.40, 0.34, 0.66),
		"condicao": "cegueira",
	},

	## Wren
	"wren_estalo": {
		"id": "wren_estalo", "nome": "Estalo", "tipo_no": FISICO,
		"descricao": "O chicote chega antes do som que ele faz.",
		"custo_mp": 8.0, "alcance_min": 1, "alcance_max": 2,
		"forma": "unico", "tamanho": 1, "alvo": "inimigo", "tipo": "fisico",
		"poder": 1.26, "recarga": 1, "elemento": Elements.FISICO,
		"fx": "arco", "cor": Color(0.72, 0.86, 0.66),
	},
	"wren_laco": {
		"id": "wren_laco", "nome": "Laco", "tipo_no": FISICO,
		"descricao": "Prende o pe de quem ia sair andando.",
		"custo_mp": 14.0, "alcance_min": 1, "alcance_max": 3,
		"forma": "unico", "tamanho": 1, "alvo": "inimigo", "tipo": "fisico",
		"poder": 1.35, "recarga": 2, "elemento": Elements.FISICO,
		"fx": "arco", "cor": Color(0.60, 0.84, 0.58),
		"condicao": "lentidao",
	},
	"wren_vendaval": {
		"id": "wren_vendaval", "nome": "Vendaval", "tipo_no": ESPECIAL,
		"descricao": "O couro corta o ar em volta dela inteira.",
		"custo_mp": 23.0, "alcance_min": 1, "alcance_max": 2,
		"forma": "cruz", "tamanho": 1, "alvo": "tile", "tipo": "fisico",
		"poder": 1.48, "recarga": 4, "elemento": Elements.FISICO,
		"fx": "arco", "cor": Color(0.52, 0.90, 0.62),
	},

	## Rook
	"rook_tiro_medido": {
		"id": "rook_tiro_medido", "nome": "Tiro Medido", "tipo_no": FISICO,
		"descricao": "Ela espera o vento parar. O vento sempre para.",
		"custo_mp": 9.0, "alcance_min": 2, "alcance_max": 4,
		"forma": "unico", "tamanho": 1, "alvo": "inimigo", "tipo": "fisico",
		"poder": 1.34, "recarga": 1, "elemento": Elements.FISICO,
		"fx": "arco", "cor": Color(0.74, 0.68, 0.44),
	},
	"rook_flecha_dupla": {
		"id": "rook_flecha_dupla", "nome": "Flecha Dupla", "tipo_no": FISICO,
		"descricao": "Duas hastes na mesma corda, e as duas acertam.",
		"custo_mp": 15.0, "alcance_min": 2, "alcance_max": 4,
		"forma": "unico", "tamanho": 1, "alvo": "inimigo", "tipo": "fisico",
		"poder": 1.52, "recarga": 2, "elemento": Elements.FISICO,
		"fx": "arco", "cor": Color(0.66, 0.62, 0.38),
	},
	"rook_chuva_de_flechas": {
		"id": "rook_chuva_de_flechas", "nome": "Chuva de Flechas", "tipo_no": ESPECIAL,
		"descricao": "Ela mira o chao, e o chao e maior que qualquer um.",
		"custo_mp": 24.0, "alcance_min": 2, "alcance_max": 5,
		"forma": "losango", "tamanho": 1, "alvo": "tile", "tipo": "fisico",
		"poder": 1.40, "recarga": 4, "elemento": Elements.FISICO,
		"fx": "arco", "cor": Color(0.58, 0.72, 0.44),
	},

	## Ondina
	"ondina_corte_de_mare": {
		"id": "ondina_corte_de_mare", "nome": "Corte de Mare", "tipo_no": FISICO,
		"descricao": "O sabre entra molhado e sai congelando.",
		"custo_mp": 10.0, "alcance_min": 1, "alcance_max": 2,
		"forma": "unico", "tamanho": 1, "alvo": "inimigo", "tipo": "magico",
		"poder": 1.32, "recarga": 1, "elemento": Elements.GELO,
		"fx": "gelo", "cor": Color(0.52, 0.82, 0.90),
	},
	"ondina_ressaca": {
		"id": "ondina_ressaca", "nome": "Ressaca", "tipo_no": MAGIA,
		"descricao": "A agua volta, e leva junto quem estava na beira.",
		"custo_mp": 16.0, "alcance_min": 2, "alcance_max": 4,
		"forma": "linha", "tamanho": 2, "alvo": "tile", "tipo": "magico",
		"poder": 1.42, "recarga": 2, "elemento": Elements.GELO,
		"fx": "gelo", "cor": Color(0.40, 0.74, 0.88),
		"condicao": "lentidao",
	},
	"ondina_mare_alta": {
		"id": "ondina_mare_alta", "nome": "Mare Alta", "tipo_no": ESPECIAL,
		"descricao": "A mare sobe no campo inteiro, e ela nao pergunta.",
		"custo_mp": 26.0, "alcance_min": 2, "alcance_max": 4,
		"forma": "losango", "tamanho": 1, "alvo": "tile", "tipo": "magico",
		"poder": 1.58, "recarga": 4, "elemento": Elements.GELO,
		"fx": "gelo", "cor": Color(0.34, 0.66, 0.92),
		"condicao": "lentidao",
	},

	## Ymira
	"ymira_lasca": {
		"id": "ymira_lasca", "nome": "Lasca", "tipo_no": MAGIA,
		"descricao": "Uma agulha de gelo. Ela nunca erra o mesmo alvo duas vezes.",
		"custo_mp": 10.0, "alcance_min": 2, "alcance_max": 4,
		"forma": "unico", "tamanho": 1, "alvo": "inimigo", "tipo": "magico",
		"poder": 1.34, "recarga": 1, "elemento": Elements.GELO,
		"fx": "gelo", "cor": Color(0.72, 0.88, 0.94),
	},
	"ymira_geada": {
		"id": "ymira_geada", "nome": "Geada", "tipo_no": MAGIA,
		"descricao": "O chao branqueia, e o pe de quem pisa gruda nele.",
		"custo_mp": 16.0, "alcance_min": 2, "alcance_max": 4,
		"forma": "cruz", "tamanho": 1, "alvo": "tile", "tipo": "magico",
		"poder": 1.38, "recarga": 2, "elemento": Elements.GELO,
		"fx": "gelo", "cor": Color(0.62, 0.84, 0.92),
		"condicao": "pes_de_gelo",
	},
	"ymira_inverno": {
		"id": "ymira_inverno", "nome": "Inverno", "tipo_no": ESPECIAL,
		"descricao": "O gelo dela nao derrete. Quem entra nele fica onde esta.",
		"custo_mp": 26.0, "alcance_min": 2, "alcance_max": 4,
		"forma": "losango", "tamanho": 1, "alvo": "tile", "tipo": "magico",
		"poder": 1.60, "recarga": 4, "elemento": Elements.GELO,
		"fx": "gelo", "cor": Color(0.54, 0.80, 0.96),
		"condicao": "pes_de_gelo",
	},

	## Sable
	"sable_labareda": {
		"id": "sable_labareda", "nome": "Labareda", "tipo_no": MAGIA,
		"descricao": "O cajado abre, e a brasa sai em lingua.",
		"custo_mp": 10.0, "alcance_min": 2, "alcance_max": 4,
		"forma": "unico", "tamanho": 1, "alvo": "inimigo", "tipo": "magico",
		"poder": 1.36, "recarga": 1, "elemento": Elements.BRASA,
		"fx": "chama", "cor": Color(1.0, 0.66, 0.30),
		"condicao": "queimadura",
	},
	"sable_asa_de_brasa": {
		"id": "sable_asa_de_brasa", "nome": "Asa de Brasa", "tipo_no": MAGIA,
		"descricao": "Ela nao voa. O que voa e o fogo que ela solta.",
		"custo_mp": 16.0, "alcance_min": 2, "alcance_max": 4,
		"forma": "linha", "tamanho": 2, "alvo": "tile", "tipo": "magico",
		"poder": 1.44, "recarga": 2, "elemento": Elements.BRASA,
		"fx": "chama", "cor": Color(0.98, 0.52, 0.24),
		"condicao": "queimadura",
	},
	"sable_forno": {
		"id": "sable_forno", "nome": "Forno", "tipo_no": ESPECIAL,
		"descricao": "O ar em volta fica quente demais para se respirar.",
		"custo_mp": 26.0, "alcance_min": 2, "alcance_max": 4,
		"forma": "losango", "tamanho": 1, "alvo": "tile", "tipo": "magico",
		"poder": 1.62, "recarga": 4, "elemento": Elements.BRASA,
		"fx": "chama", "cor": Color(1.0, 0.40, 0.20),
		"condicao": "queimadura",
	},

	## Nyla
	"nyla_lanca_de_luz": {
		"id": "nyla_lanca_de_luz", "nome": "Lanca de Luz", "tipo_no": MAGIA,
		"descricao": "Reta e longa. Chega antes de a sombra decidir.",
		"custo_mp": 10.0, "alcance_min": 2, "alcance_max": 5,
		"forma": "unico", "tamanho": 1, "alvo": "inimigo", "tipo": "magico",
		"poder": 1.36, "recarga": 1, "elemento": Elements.LUZ,
		"fx": "cura", "cor": Color(0.98, 0.94, 0.68),
	},
	"nyla_aurora": {
		"id": "nyla_aurora", "nome": "Aurora", "tipo_no": SUPORTE,
		"descricao": "A luz dela cura porque queima o que nao devia estar ali.",
		"custo_mp": 16.0, "alcance_min": 1, "alcance_max": 3,
		"forma": "cruz", "tamanho": 1, "alvo": "tile", "tipo": "cura",
		"poder": 0.75, "recarga": 2, "elemento": Elements.LUZ,
		"fx": "cura", "cor": Color(0.96, 0.92, 0.74),
	},
	"nyla_julgamento_claro": {
		"id": "nyla_julgamento_claro", "nome": "Julgamento Claro", "tipo_no": ESPECIAL,
		"descricao": "Nada fica escondido, e o que aparece paga.",
		"custo_mp": 26.0, "alcance_min": 2, "alcance_max": 5,
		"forma": "linha", "tamanho": 3, "alvo": "tile", "tipo": "magico",
		"poder": 1.58, "recarga": 4, "elemento": Elements.LUZ,
		"fx": "cura", "cor": Color(1.0, 0.98, 0.80),
	},

	## Sela
	"sela_estribilho": {
		"id": "sela_estribilho", "nome": "Estribilho", "tipo_no": MAGIA,
		"descricao": "A mesma frase, repetida ate virar ordem.",
		"custo_mp": 9.0, "alcance_min": 2, "alcance_max": 4,
		"forma": "unico", "tamanho": 1, "alvo": "inimigo", "tipo": "magico",
		"poder": 1.30, "recarga": 1, "elemento": Elements.ECO,
		"fx": "eco", "cor": Color(0.82, 0.72, 0.94),
	},
	"sela_contracanto": {
		"id": "sela_contracanto", "nome": "Contracanto", "tipo_no": SUPORTE,
		"descricao": "Ela canta por cima do medo, e quem ouve conjura melhor.",
		"custo_mp": 15.0, "alcance_min": 1, "alcance_max": 3,
		"forma": "cruz", "tamanho": 1, "alvo": "tile", "tipo": "cura",
		"poder": 0.68, "recarga": 2, "elemento": Elements.ECO,
		"fx": "eco", "cor": Color(0.76, 0.80, 0.96),
		"condicao": "foco",
	},
	"sela_coro_final": {
		"id": "sela_coro_final", "nome": "Coro Final", "tipo_no": ESPECIAL,
		"descricao": "Todo mundo que sobrou canta junto, e isso basta.",
		"custo_mp": 25.0, "alcance_min": 1, "alcance_max": 4,
		"forma": "losango", "tamanho": 1, "alvo": "tile", "tipo": "magico",
		"poder": 1.52, "recarga": 4, "elemento": Elements.ECO,
		"fx": "eco", "cor": Color(0.70, 0.66, 0.98),
	},

	## Tobias
	"tobias_pagina_marcada": {
		"id": "tobias_pagina_marcada", "nome": "Pagina Marcada", "tipo_no": MAGIA,
		"descricao": "Ele ja tinha lido isto. So nao lembrava onde.",
		"custo_mp": 9.0, "alcance_min": 2, "alcance_max": 4,
		"forma": "unico", "tamanho": 1, "alvo": "inimigo", "tipo": "magico",
		"poder": 1.32, "recarga": 1, "elemento": Elements.ECO,
		"fx": "eco", "cor": Color(0.78, 0.84, 0.72),
	},
	"tobias_erro_util": {
		"id": "tobias_erro_util", "nome": "Erro Util", "tipo_no": MAGIA,
		"descricao": "Saiu errado, e saiu melhor. De novo.",
		"custo_mp": 15.0, "alcance_min": 2, "alcance_max": 4,
		"forma": "cruz", "tamanho": 1, "alvo": "tile", "tipo": "magico",
		"poder": 1.40, "recarga": 2, "elemento": Elements.ECO,
		"fx": "eco", "cor": Color(0.70, 0.88, 0.66),
	},
	"tobias_ultimo_capitulo": {
		"id": "tobias_ultimo_capitulo", "nome": "Ultimo Capitulo", "tipo_no": ESPECIAL,
		"descricao": "Ele fecha o livro, e a frase do outro nao chega ao fim.",
		"custo_mp": 26.0, "alcance_min": 2, "alcance_max": 4,
		"forma": "losango", "tamanho": 1, "alvo": "tile", "tipo": "magico",
		"poder": 1.56, "recarga": 4, "elemento": Elements.ECO,
		"fx": "eco", "cor": Color(0.62, 0.92, 0.70),
		"condicao": "silencio",
	},

}


## --- Arquétipos --------------------------------------------------------------

## Cada trilha ocupa um setor da rede e diz apenas onde o personagem COMEÇA. O
## `angulo` é em graus, medido do topo no sentido horário.
##
## Os `id` continuam com os nomes antigos porque o save guarda o id. O nome
## visível é o de cima.
const TRILHAS := {
	"guerreiro_arcano": {
		"nome": "Fio Rúnico", "angulo": 270.0,
		"resumo": "Bate e conjura pela mesma mão.",
		"cor": Color(0.86, 0.52, 0.62),
	},
	"guardiao": {
		"nome": "Alicerce", "angulo": 30.0,
		"resumo": "Segura a linha e sustenta quem está atrás.",
		"cor": Color(0.44, 0.72, 0.92),
	},
	"errante": {
		"nome": "Andança", "angulo": 150.0,
		"resumo": "Chega antes, corta fundo e sai.",
		"cor": Color(0.92, 0.78, 0.42),
	},
}

const TRILHA_PADRAO := "guerreiro_arcano"


## --- Passivas ----------------------------------------------------------------

## Só existem passivas com efeito REAL e conferível na batalha. Nada de
## "passiva decorativa": se aparece na rede, muda um número que o jogador
## consegue ver na ficha ou na caixa de descrição da habilidade.
##
## Quem aplica é `UnitFactory`. Passiva nova sem um ramo lá é passiva que não
## faz nada, e `ProgressionTests` reprova exatamente isso.
const PASSIVAS := {
	"economia": {
		"nome": "Sopro Contido",
		"descricao": "Toda habilidade custa 20% menos MP.",
	},
	"projecao": {
		"nome": "Projeção Longa",
		"descricao": "Todas as suas habilidades alcançam um passo a mais.",
	},
	"cadencia": {
		"nome": "Cadência",
		"descricao": "Toda habilidade fica pronta um turno antes.",
	},
	"reserva_funda": {
		"nome": "Reserva Funda",
		"descricao": "Ânima máxima 15% maior.",
	},
	"folego_longo": {
		"nome": "Fôlego Longo",
		"descricao": "Vigor máximo 12% maior.",
	},
	"couraca_batida": {
		"nome": "Couraça Batida",
		"descricao": "Guarda 12% maior.",
	},
	"foco_aceso": {
		"nome": "Foco Aceso",
		"descricao": "Arcano 12% maior.",
	},
	"sangue_frio": {
		"nome": "Sangue Frio",
		"descricao": "Sorte 15% maior, e com ela a chance de crítico.",
	},
}


## --- A rede ------------------------------------------------------------------

## Custo em pontos por anel.
const CUSTO_POR_ANEL := [0, 1, 1, 2, 2, 3]

## Distância entre anéis, em unidades de desenho. A tela normaliza depois.
const RAIO_ANEL := 92.0

## Quantos nós cada setor tem em cada anel.
const NOS_POR_SETOR := [0, 3, 4, 5, 5, 3]

## O conteúdo, setor por setor e anel por anel.
##
## Cada entrada é `[tipo, atributo, valor]` para nó de atributo, ou
## `["skill", id_da_habilidade]`, ou `["passiva", id_da_passiva]`.
## A ordem dentro do anel é a ordem angular, da borda esquerda do setor para a
## direita.
##
## Regra de leitura para quem for mexer: cada setor abre com atributos baratos,
## a primeira habilidade aparece no anel 2, a primeira passiva no anel 3, e o
## anel 5 é só capstone. Manter esse ritmo é o que faz os três setores custarem
## a mesma coisa e ainda assim jogarem diferente.
const SETORES := {
	"guerreiro_arcano": [
		[],
		[[FISICO, "atk", 3], [MAGIA, "mat", 3], [MAGIA, "mmp", 8]],
		[[FISICO, "atk", 4], ["skill", "estocada_gravada"], [MAGIA, "mat", 4], [DEFESA, "mhp", 20]],
		[[FISICO, "atk", 5], ["skill", "lamina_crescente"], [MAGIA, "mat", 5],
			["skill", "chama_runica"], ["passiva", "foco_aceso"]],
		[[FISICO, "atk", 6], [DEFESA, "mhp", 26], ["skill", "selo_partido"],
			[MAGIA, "mat", 7], ["passiva", "economia"]],
		[["skill", "corte_astral"], ["skill", "juizo_rubro"], ["passiva", "cadencia"]],
	],
	"guardiao": [
		[],
		[[DEFESA, "def", 3], [DEFESA, "mhp", 20], [SUPORTE, "mdf", 3]],
		[[DEFESA, "def", 4], ["skill", "postura_firme"], [SUPORTE, "mdf", 4], [DEFESA, "mhp", 24]],
		[[DEFESA, "def", 5], ["skill", "martelo_de_pedra"], [SUPORTE, "mmp", 10],
			["skill", "foco_vital"], ["passiva", "folego_longo"]],
		[[DEFESA, "mhp", 32], [DEFESA, "def", 6], ["skill", "guarda_interna"],
			[SUPORTE, "mdf", 7], ["passiva", "couraca_batida"]],
		[["skill", "eco_curativo"], ["skill", "abrigo_de_luz"], ["passiva", "reserva_funda"]],
	],
	"errante": [
		[],
		[[MOBILIDADE, "agi", 3], [FISICO, "luk", 3], [FISICO, "atk", 3]],
		[[MOBILIDADE, "agi", 4], [MOBILIDADE, "mobilidade", 1], ["skill", "passo_veloz"],
			[FISICO, "luk", 4]],
		[[MOBILIDADE, "agi", 5], ["skill", "corte_de_orvalho"], [FISICO, "atk", 4],
			["skill", "pulso_arcano"], ["passiva", "sangue_frio"]],
		[[MOBILIDADE, "agi", 6], [MOBILIDADE, "alcance", 1], ["skill", "sopro_frio"],
			[FISICO, "luk", 6], ["passiva", "projecao"]],
		[["skill", "impacto_etereo"], ["skill", "sombra_dupla"], [MOBILIDADE, "agi", 8]],
	],
}


## --- As DEZESSEIS arvores pessoais ------------------------------------------
##
## Ate aqui havia tres trilhas genericas e todo mundo escolhia uma delas: tres
## jeitos de jogar para dezesseis pessoas, e a identidade de cada uma
## (`Identidades.gd`) nao encostava na progressao dela.
##
## Agora cada pessoa tem a propria roda. As tres trilhas genericas continuam
## existindo e continuam sendo o caminho de quem NAO tem arvore propria — nada
## do que ja estava salvo se perde.
##
## ## O formato
##
## Mesma gramatica de `SETORES`, com uma diferenca: aqui o setor e UM so e ele
## ocupa os 360 graus em vez de 120. Por isso `ARVORE_ANEIS` e proprio — a roda
## pessoal e menor (16 nos contra 61) porque nao precisa caber tres estilos.
##
## ## Duas regras que o teste cobra, e por que elas existem
##
## **Nenhum atributo se repete dentro do mesmo anel.** A primeira versao usava
## dois atributos principais mais um preenchimento fixo de `mhp`, e em quem ja
## tinha `mhp` como secundario o anel saia com o MESMO no duas vezes. Dois nos
## identicos lado a lado nao sao escolha: sao um no com o preco dobrado.
##
## **Nenhuma arvore e igual a outra.** Cada uma tem quatro atributos proprios,
## na ordem da identidade, e tres habilidades que so ela tem.
##
## ## O orcamento
##
## `pontos_totais` da `4 + nivel` BP. O caminho mais curto do nucleo ao remate
## atravessa um no por anel: 1 + 1 + 2 + 2 + 3 = 9 BP, alcancavel no nivel 5. A
## arvore inteira custa 28, que so se paga la pelo nivel 24 — de proposito:
## arvore que se completa deixa de ser escolha e vira lista de compras.
const ARVORE_ANEIS := [0, 3, 4, 4, 3, 2]

const ARVORES := {
	"Garrik": [
		[],
		[[DEFESA, "def", 3], [DEFESA, "mhp", 18], [SUPORTE, "mdf", 3]],
		[[DEFESA, "def", 4], ["skill", "garrik_escudo_de_aurethis"], [DEFESA, "mhp", 22], [FISICO, "atk", 3]],
		[[DEFESA, "def", 5], ["skill", "garrik_investida_de_ferro"], [DEFESA, "mhp", 26], [SUPORTE, "mdf", 4]],
		[[DEFESA, "def", 6], [DEFESA, "mhp", 30], [FISICO, "atk", 4]],
		[["skill", "garrik_juramento_de_pedra"], [DEFESA, "def", 8]],
	],
	"Orin": [
		[],
		[[DEFESA, "def", 3], [DEFESA, "mhp", 18], [FISICO, "atk", 3]],
		[[DEFESA, "def", 4], ["skill", "orin_encontrao"], [DEFESA, "mhp", 22], [SUPORTE, "mdf", 3]],
		[[DEFESA, "def", 5], ["skill", "orin_muro_vivo"], [DEFESA, "mhp", 26], [FISICO, "atk", 4]],
		[[DEFESA, "def", 6], [DEFESA, "mhp", 30], [SUPORTE, "mdf", 4]],
		[["skill", "orin_pedra_angular"], [DEFESA, "def", 8]],
	],
	"Kael": [
		[],
		[[FISICO, "atk", 3], [DEFESA, "def", 3], [DEFESA, "mhp", 18]],
		[[FISICO, "atk", 4], ["skill", "kael_guarda_aberta"], [DEFESA, "def", 4], [ESPECIAL, "luk", 3]],
		[[FISICO, "atk", 5], ["skill", "kael_revide"], [DEFESA, "def", 5], [DEFESA, "mhp", 22]],
		[[FISICO, "atk", 6], [DEFESA, "def", 6], [ESPECIAL, "luk", 4]],
		[["skill", "kael_golpe_de_misericordia"], [FISICO, "atk", 8]],
	],
	"Brenna": [
		[],
		[[FISICO, "atk", 3], [MOBILIDADE, "agi", 3], [DEFESA, "mhp", 18]],
		[[FISICO, "atk", 4], ["skill", "brenna_estocada_longa"], [MOBILIDADE, "agi", 4], [ESPECIAL, "luk", 3]],
		[[FISICO, "atk", 5], ["skill", "brenna_varredura"], [MOBILIDADE, "agi", 5], [DEFESA, "mhp", 22]],
		[[FISICO, "atk", 6], [MOBILIDADE, "agi", 6], [ESPECIAL, "luk", 4]],
		[["skill", "brenna_lanca_do_alvorecer"], [FISICO, "atk", 8]],
	],
	"Fenn": [
		[],
		[[MOBILIDADE, "agi", 3], [FISICO, "atk", 3], [ESPECIAL, "luk", 3]],
		[[MOBILIDADE, "agi", 4], ["skill", "fenn_meia_lua"], [FISICO, "atk", 4], [DEFESA, "mhp", 18]],
		[[MOBILIDADE, "agi", 5], ["skill", "fenn_repique"], [FISICO, "atk", 5], [ESPECIAL, "luk", 4]],
		[[MOBILIDADE, "agi", 6], [FISICO, "atk", 6], [DEFESA, "mhp", 22]],
		[["skill", "fenn_danca_curva"], [MOBILIDADE, "agi", 8]],
	],
	"Pyrrhus": [
		[],
		[[FISICO, "atk", 3], [MAGIA, "mat", 3], [MOBILIDADE, "agi", 3]],
		[[FISICO, "atk", 4], ["skill", "pyrrhus_estocada_quente"], [MAGIA, "mat", 4], [DEFESA, "mhp", 18]],
		[[FISICO, "atk", 5], ["skill", "pyrrhus_faisca"], [MAGIA, "mat", 5], [MOBILIDADE, "agi", 4]],
		[[FISICO, "atk", 6], [MAGIA, "mat", 6], [DEFESA, "mhp", 22]],
		[["skill", "pyrrhus_incendio_curto"], [FISICO, "atk", 8]],
	],
	"Vex": [
		[],
		[[FISICO, "atk", 3], [ESPECIAL, "luk", 3], [MOBILIDADE, "agi", 3]],
		[[FISICO, "atk", 4], ["skill", "vex_corte_faminto"], [ESPECIAL, "luk", 4], [DEFESA, "mhp", 18]],
		[[FISICO, "atk", 5], ["skill", "vex_sangria"], [ESPECIAL, "luk", 5], [MOBILIDADE, "agi", 4]],
		[[FISICO, "atk", 6], [ESPECIAL, "luk", 6], [DEFESA, "mhp", 22]],
		[["skill", "vex_ceifa"], [FISICO, "atk", 8]],
	],
	"Kiri": [
		[],
		[[MOBILIDADE, "agi", 3], [ESPECIAL, "luk", 3], [FISICO, "atk", 3]],
		[[MOBILIDADE, "agi", 4], ["skill", "kiri_punhalada"], [ESPECIAL, "luk", 4], [SUPORTE, "mdf", 3]],
		[[MOBILIDADE, "agi", 5], ["skill", "kiri_passo_de_sombra"], [ESPECIAL, "luk", 5], [FISICO, "atk", 4]],
		[[MOBILIDADE, "agi", 6], [ESPECIAL, "luk", 6], [SUPORTE, "mdf", 4]],
		[["skill", "kiri_noite_curta"], [MOBILIDADE, "agi", 8]],
	],
	"Wren": [
		[],
		[[MOBILIDADE, "agi", 3], [FISICO, "atk", 3], [DEFESA, "mhp", 18]],
		[[MOBILIDADE, "agi", 4], ["skill", "wren_estalo"], [FISICO, "atk", 4], [SUPORTE, "mdf", 3]],
		[[MOBILIDADE, "agi", 5], ["skill", "wren_laco"], [FISICO, "atk", 5], [DEFESA, "mhp", 22]],
		[[MOBILIDADE, "agi", 6], [FISICO, "atk", 6], [SUPORTE, "mdf", 4]],
		[["skill", "wren_vendaval"], [MOBILIDADE, "agi", 8]],
	],
	"Rook": [
		[],
		[[FISICO, "atk", 3], [ESPECIAL, "luk", 3], [MOBILIDADE, "agi", 3]],
		[[FISICO, "atk", 4], ["skill", "rook_tiro_medido"], [ESPECIAL, "luk", 4], [SUPORTE, "mdf", 3]],
		[[FISICO, "atk", 5], ["skill", "rook_flecha_dupla"], [ESPECIAL, "luk", 5], [MOBILIDADE, "agi", 4]],
		[[FISICO, "atk", 6], [ESPECIAL, "luk", 6], [SUPORTE, "mdf", 4]],
		[["skill", "rook_chuva_de_flechas"], [FISICO, "atk", 8]],
	],
	"Ondina": [
		[],
		[[MAGIA, "mat", 3], [SUPORTE, "mdf", 3], [MAGIA, "mmp", 8]],
		[[MAGIA, "mat", 4], ["skill", "ondina_corte_de_mare"], [SUPORTE, "mdf", 4], [MOBILIDADE, "agi", 3]],
		[[MAGIA, "mat", 5], ["skill", "ondina_ressaca"], [SUPORTE, "mdf", 5], [MAGIA, "mmp", 10]],
		[[MAGIA, "mat", 6], [SUPORTE, "mdf", 6], [MOBILIDADE, "agi", 4]],
		[["skill", "ondina_mare_alta"], [MAGIA, "mat", 8]],
	],
	"Ymira": [
		[],
		[[MAGIA, "mat", 3], [MAGIA, "mmp", 8], [SUPORTE, "mdf", 3]],
		[[MAGIA, "mat", 4], ["skill", "ymira_lasca"], [MAGIA, "mmp", 10], [DEFESA, "mhp", 18]],
		[[MAGIA, "mat", 5], ["skill", "ymira_geada"], [MAGIA, "mmp", 12], [SUPORTE, "mdf", 4]],
		[[MAGIA, "mat", 6], [MAGIA, "mmp", 14], [DEFESA, "mhp", 22]],
		[["skill", "ymira_inverno"], [MAGIA, "mat", 8]],
	],
	"Sable": [
		[],
		[[MAGIA, "mat", 3], [MAGIA, "mmp", 8], [FISICO, "atk", 3]],
		[[MAGIA, "mat", 4], ["skill", "sable_labareda"], [MAGIA, "mmp", 10], [SUPORTE, "mdf", 3]],
		[[MAGIA, "mat", 5], ["skill", "sable_asa_de_brasa"], [MAGIA, "mmp", 12], [FISICO, "atk", 4]],
		[[MAGIA, "mat", 6], [MAGIA, "mmp", 14], [SUPORTE, "mdf", 4]],
		[["skill", "sable_forno"], [MAGIA, "mat", 8]],
	],
	"Nyla": [
		[],
		[[MAGIA, "mat", 3], [SUPORTE, "mdf", 3], [MAGIA, "mmp", 8]],
		[[MAGIA, "mat", 4], ["skill", "nyla_lanca_de_luz"], [SUPORTE, "mdf", 4], [DEFESA, "mhp", 18]],
		[[MAGIA, "mat", 5], ["skill", "nyla_aurora"], [SUPORTE, "mdf", 5], [MAGIA, "mmp", 10]],
		[[MAGIA, "mat", 6], [SUPORTE, "mdf", 6], [DEFESA, "mhp", 22]],
		[["skill", "nyla_julgamento_claro"], [MAGIA, "mat", 8]],
	],
	"Sela": [
		[],
		[[SUPORTE, "mdf", 3], [MAGIA, "mmp", 8], [MAGIA, "mat", 3]],
		[[SUPORTE, "mdf", 4], ["skill", "sela_estribilho"], [MAGIA, "mmp", 10], [DEFESA, "mhp", 18]],
		[[SUPORTE, "mdf", 5], ["skill", "sela_contracanto"], [MAGIA, "mmp", 12], [MAGIA, "mat", 4]],
		[[SUPORTE, "mdf", 6], [MAGIA, "mmp", 14], [DEFESA, "mhp", 22]],
		[["skill", "sela_coro_final"], [SUPORTE, "mdf", 8]],
	],
	"Tobias": [
		[],
		[[MAGIA, "mat", 3], [MAGIA, "mmp", 8], [ESPECIAL, "luk", 3]],
		[[MAGIA, "mat", 4], ["skill", "tobias_pagina_marcada"], [MAGIA, "mmp", 10], [SUPORTE, "mdf", 3]],
		[[MAGIA, "mat", 5], ["skill", "tobias_erro_util"], [MAGIA, "mmp", 12], [ESPECIAL, "luk", 4]],
		[[MAGIA, "mat", 6], [MAGIA, "mmp", 14], [SUPORTE, "mdf", 4]],
		[["skill", "tobias_ultimo_capitulo"], [MAGIA, "mat", 8]],
	],
}

## Nó do centro. Já vem adquirido para todo mundo: sem um ponto de partida
## comum, o primeiro nó de cada trilha não teria vizinho e nada seria
## desbloqueável.
const NUCLEO := "nucleo"

## Requisito extra dos capstones (anel 5): quantos nós do setor é preciso ter
## antes de encostar neles. Adjacência sozinha deixaria o capstone barato demais
## para quem chegasse pela borda de outro setor.
const EXIGENCIA_CAPSTONE := 5


## --- Rótulos -----------------------------------------------------------------

## Nome curto de cada atributo, para o painel do nó. Fica aqui e não no painel
## porque é texto de conteúdo, e todo texto de conteúdo mora neste arquivo.
const NOMES_DE_ATRIBUTO := {
	"mhp": "Vigor", "mmp": "Ânima", "atk": "Golpe", "def": "Guarda",
	"mat": "Arcano", "mdf": "Resguardo", "agi": "Presteza", "luk": "Sorte",
	"mobilidade": "Movimento", "alcance": "Alcance",
}


static func nome_de_atributo(stat: String) -> String:
	return String(NOMES_DE_ATRIBUTO.get(stat, stat))


static func cor_do_tipo(tipo: String) -> Color:
	var d: Variant = TIPOS.get(tipo, null)
	return Color(0.8, 0.8, 0.85) if d == null else Color(d["cor"])


static func nome_do_tipo(tipo: String) -> String:
	var d: Variant = TIPOS.get(tipo, null)
	return tipo if d == null else String(d["nome"])


static func trilhas() -> Array:
	return TRILHAS.keys()


static func nome_da_trilha(id: String) -> String:
	var d: Variant = TRILHAS.get(id, null)
	return id if d == null else String(d["nome"])


## Pontos que um personagem tem no total, pelo nível. Generoso o bastante para a
## primeira escolha acontecer logo, curto o bastante para ela custar algo.
static func pontos_totais(nivel: int) -> int:
	return 4 + maxi(1, nivel)
