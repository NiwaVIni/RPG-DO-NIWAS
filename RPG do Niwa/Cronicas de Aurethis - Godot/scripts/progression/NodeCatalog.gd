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
	## Niwa congela porque ela e de GELO, e Alan queima porque ela e de BRASA.
	## Uma habilidade pessoal cujo elemento nao bate com a ficha seria o mesmo
	## defeito que a arma desenhada que nao bate com a etiqueta.
	##
	## O MP foi escolhido contra o MP REAL do elenco no nivel 8, medido: vai de
	## 45 (Kobbin, Juka, Ronin, Lu, Bradesko, Thauan) a 124 (Vicent). O remate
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
	## proposito (ver o cabecalho de `Condicoes.gd`), entao o gelo da Niwa cobra
	## em MOVIMENTO e a unidade continua agindo. O nome mudou junto porque
	## `congelamento` prometia o que a condicao nao faz.

	## Kobbin
	"kobbin_escudo_de_aurethis": {
		"id": "kobbin_escudo_de_aurethis", "nome": "Escudo de Aurethis", "tipo_no": DEFESA,
		"descricao": "Planta o escudo, e o baque seguinte bate nele em vez de em quem esta atras.",
		"custo_mp": 9.0, "alcance_min": 0, "alcance_max": 1,
		"forma": "unico", "tamanho": 1, "alvo": "aliado", "tipo": "cura",
		"poder": 0.55, "recarga": 2, "elemento": Elements.TERRA,
		"fx": "terra", "cor": Color(0.46, 0.70, 0.94),
		"condicao": "guarda",
	},
	"kobbin_investida_de_ferro": {
		"id": "kobbin_investida_de_ferro", "nome": "Investida de Ferro", "tipo_no": FISICO,
		"descricao": "Empurra com o escudo antes de a lamina chegar.",
		"custo_mp": 15.0, "alcance_min": 1, "alcance_max": 1,
		"forma": "unico", "tamanho": 1, "alvo": "inimigo", "tipo": "fisico",
		"poder": 1.45, "recarga": 2, "elemento": Elements.TERRA,
		"fx": "terra", "cor": Color(0.86, 0.62, 0.40),
	},
	"kobbin_juramento_de_pedra": {
		"id": "kobbin_juramento_de_pedra", "nome": "Juramento de Pedra", "tipo_no": ESPECIAL,
		"descricao": "O que ele jurou proteger para de sangrar por um instante.",
		"custo_mp": 24.0, "alcance_min": 0, "alcance_max": 2,
		"forma": "cruz", "tamanho": 1, "alvo": "tile", "tipo": "cura",
		"poder": 0.70, "recarga": 4, "elemento": Elements.TERRA,
		"fx": "terra", "cor": Color(0.52, 0.78, 0.62),
		"condicao": "guarda",
	},

	## Juka
	"juka_encontrao": {
		"id": "juka_encontrao", "nome": "Chamado: Basilisco", "tipo_no": FISICO,
		"descricao": "O rifle marca a presa e um basilisco espectral rompe sua armadura.",
		"custo_mp": 8.0, "alcance_min": 2, "alcance_max": 4,
		"forma": "unico", "tamanho": 1, "alvo": "inimigo", "tipo": "fisico",
		"poder": 1.25, "recarga": 1, "elemento": Elements.TERRA,
		"fx": "terra", "cor": Color(0.72, 0.66, 0.52),
	},
	"juka_muro_vivo": {
		"id": "juka_muro_vivo", "nome": "Eidolon Guardião", "tipo_no": DEFESA,
		"descricao": "Invoca um guardião de pedra para receber o próximo impacto.",
		"custo_mp": 14.0, "alcance_min": 0, "alcance_max": 0,
		"forma": "unico", "tamanho": 1, "alvo": "aliado", "tipo": "cura",
		"poder": 0.50, "recarga": 2, "elemento": Elements.TERRA,
		"fx": "terra", "cor": Color(0.46, 0.74, 0.90),
		"condicao": "guarda",
	},
	"juka_pedra_angular": {
		"id": "juka_pedra_angular", "nome": "Queda do Titã", "tipo_no": ESPECIAL,
		"descricao": "Materializa o punho de um titã sobre a formação inimiga.",
		"custo_mp": 23.0, "alcance_min": 2, "alcance_max": 4,
		"forma": "losango", "tamanho": 1, "alvo": "tile", "tipo": "fisico",
		"poder": 1.55, "recarga": 4, "elemento": Elements.TERRA,
		"fx": "terra", "cor": Color(0.62, 0.58, 0.48),
	},

	## Ronin
	"ronin_guarda_aberta": {
		"id": "ronin_guarda_aberta", "nome": "Guarda Aberta", "tipo_no": DEFESA,
		"descricao": "Oferece o flanco de proposito, para quem morder pagar.",
		"custo_mp": 9.0, "alcance_min": 0, "alcance_max": 0,
		"forma": "unico", "tamanho": 1, "alvo": "aliado", "tipo": "cura",
		"poder": 0.45, "recarga": 2, "elemento": Elements.FISICO,
		"fx": "arco", "cor": Color(0.90, 0.72, 0.46),
	},
	"ronin_revide": {
		"id": "ronin_revide", "nome": "Revide", "tipo_no": FISICO,
		"descricao": "O golpe que ele guardou desde que apanhou.",
		"custo_mp": 15.0, "alcance_min": 1, "alcance_max": 1,
		"forma": "unico", "tamanho": 1, "alvo": "inimigo", "tipo": "fisico",
		"poder": 1.50, "recarga": 2, "elemento": Elements.FISICO,
		"fx": "arco", "cor": Color(0.94, 0.56, 0.38),
	},
	"ronin_golpe_de_misericordia": {
		"id": "ronin_golpe_de_misericordia", "nome": "Golpe de Misericordia", "tipo_no": ESPECIAL,
		"descricao": "Termina o que a paciencia dele comecou.",
		"custo_mp": 25.0, "alcance_min": 1, "alcance_max": 2,
		"forma": "unico", "tamanho": 1, "alvo": "inimigo", "tipo": "fisico",
		"poder": 1.85, "recarga": 4, "elemento": Elements.FISICO,
		"fx": "arco", "cor": Color(1.0, 0.44, 0.30),
	},

	## Lu
	"lu_estocada_longa": {
		"id": "lu_estocada_longa", "nome": "Estocada Longa", "tipo_no": FISICO,
		"descricao": "A haste alcanca antes de o outro decidir avancar.",
		"custo_mp": 8.0, "alcance_min": 1, "alcance_max": 2,
		"forma": "unico", "tamanho": 1, "alvo": "inimigo", "tipo": "fisico",
		"poder": 1.30, "recarga": 1, "elemento": Elements.FISICO,
		"fx": "arco", "cor": Color(0.88, 0.80, 0.56),
	},
	"lu_varredura": {
		"id": "lu_varredura", "nome": "Varredura", "tipo_no": FISICO,
		"descricao": "Gira a lanca rente ao chao e derruba a linha da frente.",
		"custo_mp": 15.0, "alcance_min": 1, "alcance_max": 1,
		"forma": "cruz", "tamanho": 1, "alvo": "tile", "tipo": "fisico",
		"poder": 1.20, "recarga": 2, "elemento": Elements.FISICO,
		"fx": "arco", "cor": Color(0.92, 0.72, 0.44),
	},
	"lu_lanca_do_alvorecer": {
		"id": "lu_lanca_do_alvorecer", "nome": "Lanca do Alvorecer", "tipo_no": ESPECIAL,
		"descricao": "O primeiro sangue do dia, cobrado de uma vez so.",
		"custo_mp": 24.0, "alcance_min": 1, "alcance_max": 3,
		"forma": "linha", "tamanho": 2, "alvo": "tile", "tipo": "fisico",
		"poder": 1.60, "recarga": 4, "elemento": Elements.FISICO,
		"fx": "arco", "cor": Color(0.98, 0.86, 0.52),
	},

	## Bill
	"bill_meia_lua": {
		"id": "bill_meia_lua", "nome": "Meia-Lua", "tipo_no": FISICO,
		"descricao": "Um corte curvo que sai de onde ninguem estava olhando.",
		"custo_mp": 8.0, "alcance_min": 1, "alcance_max": 1,
		"forma": "unico", "tamanho": 1, "alvo": "inimigo", "tipo": "fisico",
		"poder": 1.28, "recarga": 1, "elemento": Elements.FISICO,
		"fx": "arco", "cor": Color(0.90, 0.50, 0.54),
	},
	"bill_repique": {
		"id": "bill_repique", "nome": "Repique", "tipo_no": FISICO,
		"descricao": "Dois toques da mesma lamina antes de o pe voltar ao chao.",
		"custo_mp": 14.0, "alcance_min": 1, "alcance_max": 1,
		"forma": "unico", "tamanho": 1, "alvo": "inimigo", "tipo": "fisico",
		"poder": 1.48, "recarga": 2, "elemento": Elements.FISICO,
		"fx": "arco", "cor": Color(0.94, 0.44, 0.48),
	},
	"bill_danca_curva": {
		"id": "bill_danca_curva", "nome": "Danca Curva", "tipo_no": ESPECIAL,
		"descricao": "Ele atravessa o grupo inteiro e a lamina nao para.",
		"custo_mp": 23.0, "alcance_min": 1, "alcance_max": 2,
		"forma": "cruz", "tamanho": 1, "alvo": "tile", "tipo": "fisico",
		"poder": 1.50, "recarga": 4, "elemento": Elements.FISICO,
		"fx": "arco", "cor": Color(0.96, 0.38, 0.44),
	},

	## Bradesko
	"bradesco_estocada_quente": {
		"id": "bradesco_estocada_quente", "nome": "Estocada Quente", "tipo_no": FISICO,
		"descricao": "A ponta da rapieira sai da guarda ja acesa.",
		"custo_mp": 9.0, "alcance_min": 1, "alcance_max": 2,
		"forma": "unico", "tamanho": 1, "alvo": "inimigo", "tipo": "fisico",
		"poder": 1.30, "recarga": 1, "elemento": Elements.BRASA,
		"fx": "chama", "cor": Color(0.98, 0.66, 0.34),
		"condicao": "queimadura",
	},
	"bradesco_faisca": {
		"id": "bradesco_faisca", "nome": "Faisca", "tipo_no": MAGIA,
		"descricao": "O aco raspa o aco, e o que salta pega fogo.",
		"custo_mp": 15.0, "alcance_min": 1, "alcance_max": 3,
		"forma": "unico", "tamanho": 1, "alvo": "inimigo", "tipo": "magico",
		"poder": 1.40, "recarga": 2, "elemento": Elements.BRASA,
		"fx": "chama", "cor": Color(1.0, 0.58, 0.26),
		"condicao": "queimadura",
	},
	"bradesco_incendio_curto": {
		"id": "bradesco_incendio_curto", "nome": "Incendio Curto", "tipo_no": ESPECIAL,
		"descricao": "Queima rapido, e queima tudo que estiver perto.",
		"custo_mp": 25.0, "alcance_min": 1, "alcance_max": 3,
		"forma": "losango", "tamanho": 1, "alvo": "tile", "tipo": "magico",
		"poder": 1.55, "recarga": 4, "elemento": Elements.BRASA,
		"fx": "chama", "cor": Color(1.0, 0.46, 0.22),
		"condicao": "queimadura",
	},

	## Léo
	"leo_corte_faminto": {
		"id": "leo_corte_faminto", "nome": "Réquiem Faminto", "tipo_no": FISICO,
		"descricao": "Uma nota grave acompanha a lâmina e cobra o primeiro compasso.",
		"custo_mp": 9.0, "alcance_min": 1, "alcance_max": 1,
		"forma": "unico", "tamanho": 1, "alvo": "inimigo", "tipo": "fisico",
		"poder": 1.32, "recarga": 1, "elemento": Elements.SOMBRA,
		"fx": "eco", "cor": Color(0.62, 0.34, 0.62),
	},
	"leo_sangria": {
		"id": "leo_sangria", "nome": "Lamento Rubro", "tipo_no": FISICO,
		"descricao": "O refrão permanece na ferida e prolonga sua dor.",
		"custo_mp": 15.0, "alcance_min": 1, "alcance_max": 1,
		"forma": "unico", "tamanho": 1, "alvo": "inimigo", "tipo": "fisico",
		"poder": 1.42, "recarga": 2, "elemento": Elements.SOMBRA,
		"fx": "eco", "cor": Color(0.72, 0.28, 0.48),
		"condicao": "veneno",
	},
	"leo_ceifa": {
		"id": "leo_ceifa", "nome": "Concerto da Ceifa", "tipo_no": ESPECIAL,
		"descricao": "O acorde final varre todos que cercam o palco.",
		"custo_mp": 26.0, "alcance_min": 1, "alcance_max": 2,
		"forma": "cruz", "tamanho": 1, "alvo": "tile", "tipo": "fisico",
		"poder": 1.62, "recarga": 4, "elemento": Elements.SOMBRA,
		"fx": "eco", "cor": Color(0.56, 0.20, 0.44),
	},

	## Reger
	"reger_punhalada": {
		"id": "reger_punhalada", "nome": "Punhalada", "tipo_no": FISICO,
		"descricao": "Perto o bastante para ouvir a respiracao do outro.",
		"custo_mp": 8.0, "alcance_min": 1, "alcance_max": 1,
		"forma": "unico", "tamanho": 1, "alvo": "inimigo", "tipo": "fisico",
		"poder": 1.35, "recarga": 1, "elemento": Elements.SOMBRA,
		"fx": "eco", "cor": Color(0.58, 0.52, 0.78),
	},
	"reger_passo_de_sombra": {
		"id": "reger_passo_de_sombra", "nome": "Passo de Sombra", "tipo_no": FISICO,
		"descricao": "Some de um lado, e a adaga aparece do outro.",
		"custo_mp": 14.0, "alcance_min": 1, "alcance_max": 2,
		"forma": "unico", "tamanho": 1, "alvo": "inimigo", "tipo": "fisico",
		"poder": 1.50, "recarga": 2, "elemento": Elements.SOMBRA,
		"fx": "eco", "cor": Color(0.48, 0.42, 0.72),
	},
	"reger_noite_curta": {
		"id": "reger_noite_curta", "nome": "Noite Curta", "tipo_no": ESPECIAL,
		"descricao": "Apaga a luz do tile, e quem fica sem ver nao mira.",
		"custo_mp": 23.0, "alcance_min": 1, "alcance_max": 3,
		"forma": "losango", "tamanho": 1, "alvo": "tile", "tipo": "magico",
		"poder": 1.45, "recarga": 4, "elemento": Elements.SOMBRA,
		"fx": "eco", "cor": Color(0.40, 0.34, 0.66),
		"condicao": "cegueira",
	},

	## Gabideus
	"gabideus_estalo": {
		"id": "gabideus_estalo", "nome": "Estalo Exorcista", "tipo_no": FISICO,
		"descricao": "O açoite consagrado rompe a presença que se agarra ao alvo.",
		"custo_mp": 8.0, "alcance_min": 1, "alcance_max": 2,
		"forma": "unico", "tamanho": 1, "alvo": "inimigo", "tipo": "fisico",
		"poder": 1.26, "recarga": 1, "elemento": Elements.FISICO,
		"fx": "arco", "cor": Color(0.72, 0.86, 0.66),
	},
	"gabideus_laco": {
		"id": "gabideus_laco", "nome": "Laço de Penitência", "tipo_no": FISICO,
		"descricao": "O círculo do chicote prende quem tenta escapar do julgamento.",
		"custo_mp": 14.0, "alcance_min": 1, "alcance_max": 3,
		"forma": "unico", "tamanho": 1, "alvo": "inimigo", "tipo": "fisico",
		"poder": 1.35, "recarga": 2, "elemento": Elements.FISICO,
		"fx": "arco", "cor": Color(0.60, 0.84, 0.58),
		"condicao": "lentidao",
	},
	"gabideus_vendaval": {
		"id": "gabideus_vendaval", "nome": "Círculo Exorcista", "tipo_no": ESPECIAL,
		"descricao": "Desenha no chão um rito que expulsa tudo ao redor.",
		"custo_mp": 23.0, "alcance_min": 1, "alcance_max": 2,
		"forma": "cruz", "tamanho": 1, "alvo": "tile", "tipo": "fisico",
		"poder": 1.48, "recarga": 4, "elemento": Elements.FISICO,
		"fx": "arco", "cor": Color(0.52, 0.90, 0.62),
	},

	## Thauan
	"thauan_tiro_medido": {
		"id": "thauan_tiro_medido", "nome": "Isca Sonora", "tipo_no": MAGIA,
		"descricao": "Uma nota curta desvia a atenção e abre o flanco do alvo.",
		"custo_mp": 9.0, "alcance_min": 2, "alcance_max": 4,
		"forma": "unico", "tamanho": 1, "alvo": "inimigo", "tipo": "magico",
		"poder": 1.24, "recarga": 1, "elemento": Elements.ECO,
		"fx": "eco", "cor": Color(0.74, 0.68, 0.44),
	},
	"thauan_flecha_dupla": {
		"id": "thauan_flecha_dupla", "nome": "Compasso Falso", "tipo_no": MAGIA,
		"descricao": "Finge a primeira batida para acertar pela direção oposta.",
		"custo_mp": 15.0, "alcance_min": 2, "alcance_max": 4,
		"forma": "unico", "tamanho": 1, "alvo": "inimigo", "tipo": "magico",
		"poder": 1.38, "recarga": 2, "elemento": Elements.ECO,
		"fx": "eco", "cor": Color(0.66, 0.62, 0.38),
	},
	"thauan_chuva_de_flechas": {
		"id": "thauan_chuva_de_flechas", "nome": "Cortina de Ruído", "tipo_no": ESPECIAL,
		"descricao": "Cobre uma área com som para atacar sem revelar a posição.",
		"custo_mp": 24.0, "alcance_min": 2, "alcance_max": 5,
		"forma": "losango", "tamanho": 1, "alvo": "tile", "tipo": "magico",
		"poder": 1.22, "recarga": 4, "elemento": Elements.ECO,
		"fx": "eco", "cor": Color(0.58, 0.72, 0.44),
	},

	## Vicent
	"vicent_corte_de_mare": {
		"id": "vicent_corte_de_mare", "nome": "Corte de Mare", "tipo_no": FISICO,
		"descricao": "O sabre entra molhado e sai congelando.",
		"custo_mp": 10.0, "alcance_min": 1, "alcance_max": 2,
		"forma": "unico", "tamanho": 1, "alvo": "inimigo", "tipo": "magico",
		"poder": 1.32, "recarga": 1, "elemento": Elements.GELO,
		"fx": "gelo", "cor": Color(0.52, 0.82, 0.90),
	},
	"vicent_ressaca": {
		"id": "vicent_ressaca", "nome": "Ressaca", "tipo_no": MAGIA,
		"descricao": "A agua volta, e leva junto quem estava na beira.",
		"custo_mp": 16.0, "alcance_min": 2, "alcance_max": 4,
		"forma": "linha", "tamanho": 2, "alvo": "tile", "tipo": "magico",
		"poder": 1.42, "recarga": 2, "elemento": Elements.GELO,
		"fx": "gelo", "cor": Color(0.40, 0.74, 0.88),
		"condicao": "lentidao",
	},
	"vicent_mare_alta": {
		"id": "vicent_mare_alta", "nome": "Mare Alta", "tipo_no": ESPECIAL,
		"descricao": "A mare sobe no campo inteiro, e ela nao pergunta.",
		"custo_mp": 26.0, "alcance_min": 2, "alcance_max": 4,
		"forma": "losango", "tamanho": 1, "alvo": "tile", "tipo": "magico",
		"poder": 1.58, "recarga": 4, "elemento": Elements.GELO,
		"fx": "gelo", "cor": Color(0.34, 0.66, 0.92),
		"condicao": "lentidao",
	},

	## Niwa
	"niwa_lasca": {
		"id": "niwa_lasca", "nome": "Lasca", "tipo_no": MAGIA,
		"descricao": "Uma agulha de gelo. Ela nunca erra o mesmo alvo duas vezes.",
		"custo_mp": 10.0, "alcance_min": 2, "alcance_max": 4,
		"forma": "unico", "tamanho": 1, "alvo": "inimigo", "tipo": "magico",
		"poder": 1.34, "recarga": 1, "elemento": Elements.GELO,
		"fx": "gelo", "cor": Color(0.72, 0.88, 0.94),
	},
	"niwa_geada": {
		"id": "niwa_geada", "nome": "Geada", "tipo_no": MAGIA,
		"descricao": "O chao branqueia, e o pe de quem pisa gruda nele.",
		"custo_mp": 16.0, "alcance_min": 2, "alcance_max": 4,
		"forma": "cruz", "tamanho": 1, "alvo": "tile", "tipo": "magico",
		"poder": 1.38, "recarga": 2, "elemento": Elements.GELO,
		"fx": "gelo", "cor": Color(0.62, 0.84, 0.92),
		"condicao": "pes_de_gelo",
	},
	"niwa_inverno": {
		"id": "niwa_inverno", "nome": "Inverno", "tipo_no": ESPECIAL,
		"descricao": "O gelo dela nao derrete. Quem entra nele fica onde esta.",
		"custo_mp": 26.0, "alcance_min": 2, "alcance_max": 4,
		"forma": "losango", "tamanho": 1, "alvo": "tile", "tipo": "magico",
		"poder": 1.60, "recarga": 4, "elemento": Elements.GELO,
		"fx": "gelo", "cor": Color(0.54, 0.80, 0.96),
		"condicao": "pes_de_gelo",
	},

	## Alan
	"alan_labareda": {
		"id": "alan_labareda", "nome": "Disparo de Brasa", "tipo_no": MAGIA,
		"descricao": "A pistola cospe uma brasa curta que gruda no alvo.",
		"custo_mp": 10.0, "alcance_min": 2, "alcance_max": 4,
		"forma": "unico", "tamanho": 1, "alvo": "inimigo", "tipo": "magico",
		"poder": 1.36, "recarga": 1, "elemento": Elements.BRASA,
		"fx": "chama", "cor": Color(1.0, 0.66, 0.30),
		"condicao": "queimadura",
	},
	"alan_asa_de_brasa": {
		"id": "alan_asa_de_brasa", "nome": "Linha Incendiária", "tipo_no": MAGIA,
		"descricao": "Dispara baixo e deixa a trilha quente riscar o campo.",
		"custo_mp": 16.0, "alcance_min": 2, "alcance_max": 4,
		"forma": "linha", "tamanho": 2, "alvo": "tile", "tipo": "magico",
		"poder": 1.44, "recarga": 2, "elemento": Elements.BRASA,
		"fx": "chama", "cor": Color(0.98, 0.52, 0.24),
		"condicao": "queimadura",
	},
	"alan_forno": {
		"id": "alan_forno", "nome": "Barragem de Calor", "tipo_no": ESPECIAL,
		"descricao": "Trava a mira e descarrega munição quente até o ar ondular.",
		"custo_mp": 26.0, "alcance_min": 2, "alcance_max": 4,
		"forma": "losango", "tamanho": 1, "alvo": "tile", "tipo": "magico",
		"poder": 1.62, "recarga": 4, "elemento": Elements.BRASA,
		"fx": "chama", "cor": Color(1.0, 0.40, 0.20),
		"condicao": "queimadura",
	},

	## Tico
	"tico_lanca_de_luz": {
		"id": "tico_lanca_de_luz", "nome": "Nota de Luz", "tipo_no": MAGIA,
		"descricao": "Uma nota clara atravessa a distância antes que a sombra responda.",
		"custo_mp": 10.0, "alcance_min": 2, "alcance_max": 5,
		"forma": "unico", "tamanho": 1, "alvo": "inimigo", "tipo": "magico",
		"poder": 1.36, "recarga": 1, "elemento": Elements.LUZ,
		"fx": "cura", "cor": Color(0.98, 0.94, 0.68),
	},
	"tico_aurora": {
		"id": "tico_aurora", "nome": "Coro da Aurora", "tipo_no": SUPORTE,
		"descricao": "O coro restaura quem o ouve e dissipa a noite ao redor.",
		"custo_mp": 16.0, "alcance_min": 1, "alcance_max": 3,
		"forma": "cruz", "tamanho": 1, "alvo": "tile", "tipo": "cura",
		"poder": 0.75, "recarga": 2, "elemento": Elements.LUZ,
		"fx": "cura", "cor": Color(0.96, 0.92, 0.74),
	},
	"tico_julgamento_claro": {
		"id": "tico_julgamento_claro", "nome": "Julgamento em Clave", "tipo_no": ESPECIAL,
		"descricao": "A nota sustentada revela tudo e pune o que estava oculto.",
		"custo_mp": 26.0, "alcance_min": 2, "alcance_max": 5,
		"forma": "linha", "tamanho": 3, "alvo": "tile", "tipo": "magico",
		"poder": 1.58, "recarga": 4, "elemento": Elements.LUZ,
		"fx": "cura", "cor": Color(1.0, 0.98, 0.80),
	},

	## MV
	"mv_estribilho": {
		"id": "mv_estribilho", "nome": "Chamado do Estribilho", "tipo_no": MAGIA,
		"descricao": "Repete a frase até um espírito de eco responder ao chamado.",
		"custo_mp": 9.0, "alcance_min": 2, "alcance_max": 4,
		"forma": "unico", "tamanho": 1, "alvo": "inimigo", "tipo": "magico",
		"poder": 1.30, "recarga": 1, "elemento": Elements.ECO,
		"fx": "eco", "cor": Color(0.82, 0.72, 0.94),
	},
	"mv_contracanto": {
		"id": "mv_contracanto", "nome": "Pacto do Contracanto", "tipo_no": SUPORTE,
		"descricao": "Um segundo espírito canta por cima do medo e fortalece a conjuração.",
		"custo_mp": 15.0, "alcance_min": 1, "alcance_max": 3,
		"forma": "cruz", "tamanho": 1, "alvo": "tile", "tipo": "cura",
		"poder": 0.68, "recarga": 2, "elemento": Elements.ECO,
		"fx": "eco", "cor": Color(0.76, 0.80, 0.96),
		"condicao": "foco",
	},
	"mv_coro_final": {
		"id": "mv_coro_final", "nome": "Coro de Eidolons", "tipo_no": ESPECIAL,
		"descricao": "Todos os espíritos pactuados respondem ao mesmo tempo.",
		"custo_mp": 25.0, "alcance_min": 1, "alcance_max": 4,
		"forma": "losango", "tamanho": 1, "alvo": "tile", "tipo": "magico",
		"poder": 1.52, "recarga": 4, "elemento": Elements.ECO,
		"fx": "eco", "cor": Color(0.70, 0.66, 0.98),
	},

	## Lucca
	"lucca_pagina_marcada": {
		"id": "lucca_pagina_marcada", "nome": "Versículo Marcado", "tipo_no": MAGIA,
		"descricao": "Recita a passagem que condena a fraqueza do inimigo.",
		"custo_mp": 9.0, "alcance_min": 2, "alcance_max": 4,
		"forma": "unico", "tamanho": 1, "alvo": "inimigo", "tipo": "magico",
		"poder": 1.32, "recarga": 1, "elemento": Elements.ECO,
		"fx": "eco", "cor": Color(0.78, 0.84, 0.72),
	},
	"lucca_erro_util": {
		"id": "lucca_erro_util", "nome": "Salmo Reparador", "tipo_no": SUPORTE,
		"descricao": "A leitura recompõe a carne como quem corrige uma linha do texto.",
		"custo_mp": 15.0, "alcance_min": 1, "alcance_max": 4,
		"forma": "cruz", "tamanho": 1, "alvo": "tile", "tipo": "cura",
		"poder": 1.05, "recarga": 2, "elemento": Elements.LUZ,
		"fx": "cura", "cor": Color(0.78, 0.92, 0.72),
	},
	"lucca_ultimo_capitulo": {
		"id": "lucca_ultimo_capitulo", "nome": "Último Rito", "tipo_no": ESPECIAL,
		"descricao": "Fecha o livro sagrado e encerra a conjuração do inimigo.",
		"custo_mp": 26.0, "alcance_min": 2, "alcance_max": 4,
		"forma": "losango", "tamanho": 1, "alvo": "tile", "tipo": "magico",
		"poder": 1.56, "recarga": 4, "elemento": Elements.ECO,
		"fx": "eco", "cor": Color(0.62, 0.92, 0.70),
		"condicao": "silencio",
	},

	## --- As habilidades da SEGUNDA passada das arvores -------------------------
	##
	## Trinta e duas de uma vez: duas por pessoa, porque cada arvore passou de
	## tres habilidades para CINCO. O criterio de escrita foi um so, e o cliente
	## disse com todas as letras: **a habilidade tem de sair da arma que a pessoa
	## carrega.** Quem tem escudo ganha coisa de escudo; quem tem arco, de arco.
	##
	## E onde o DESENHO manda mais que a etiqueta, manda o desenho. Lu e Tico
	## sao as duas do elenco que se leem como curandeiras a olho — armadura
	## branca e dourada, haste de cabeca alada, mao aberta — e as duas ganharam
	## cura propria aqui. Tico ja curava; Lu nao curava nada, e a arvore dela
	## era so haste. Continua sendo haste tambem: ela e paladina, nao clériga, e
	## as duas metades convivem na mesma roda de proposito.
	##
	## Duas armas estavam ESQUECIDAS pela propria arvore de quem as carrega — o
	## sabre da Vicent e o florete da MV, que tinham cinco habilidades de agua
	## e de canto e nenhuma de lamina. As duas ganharam a delas aqui.

	## Kobbin — espada de ferro e escudo de brasao
	"kobbin_broquel_erguido": {
		"id": "kobbin_broquel_erguido", "nome": "Broquel Erguido", "tipo_no": DEFESA,
		"descricao": "Ergue o escudo acima da cabeca, e quem esta colado cabe embaixo.",
		"custo_mp": 16.0, "alcance_min": 0, "alcance_max": 0,
		"forma": "cruz", "tamanho": 1, "alvo": "tile", "tipo": "cura",
		"poder": 0.35, "recarga": 3, "elemento": Elements.TERRA,
		"fx": "terra", "cor": Color(0.50, 0.72, 0.94),
		"condicao": "guarda",
	},
	"kobbin_ferro_batido": {
		"id": "kobbin_ferro_batido", "nome": "Ferro Batido", "tipo_no": FISICO,
		"descricao": "A lamina desce no mesmo lugar ate a placa ceder.",
		"custo_mp": 20.0, "alcance_min": 1, "alcance_max": 1,
		"forma": "unico", "tamanho": 1, "alvo": "inimigo", "tipo": "fisico",
		"poder": 1.50, "recarga": 3, "elemento": Elements.FISICO,
		"fx": "arco", "cor": Color(0.86, 0.80, 0.66),
		"condicao": "fragilidade",
	},

	## Juka — arma de fogo pesada e cobertura
	"juka_escudo_lancado": {
		"id": "juka_escudo_lancado", "nome": "Pacto Bélico", "tipo_no": FISICO,
		"descricao": "Dois disparos selam o alvo para a criatura invocada.",
		"custo_mp": 14.0, "alcance_min": 2, "alcance_max": 3,
		"forma": "unico", "tamanho": 1, "alvo": "inimigo", "tipo": "fisico",
		"poder": 1.25, "recarga": 2, "elemento": Elements.TERRA,
		"fx": "terra", "cor": Color(0.74, 0.78, 0.84),
	},
	"juka_baluarte": {
		"id": "juka_baluarte", "nome": "Círculo de Invocação", "tipo_no": DEFESA,
		"descricao": "Abre um círculo de pedra onde o eidolon protege os aliados.",
		"custo_mp": 20.0, "alcance_min": 0, "alcance_max": 1,
		"forma": "losango", "tamanho": 1, "alvo": "tile", "tipo": "cura",
		"poder": 0.40, "recarga": 3, "elemento": Elements.TERRA,
		"fx": "terra", "cor": Color(0.56, 0.76, 0.90),
		"condicao": "guarda",
	},

	## Ronin — espada longa
	"ronin_talho_largo": {
		"id": "ronin_talho_largo", "nome": "Talho Largo", "tipo_no": FISICO,
		"descricao": "O arco da lamina longa nao para no primeiro.",
		"custo_mp": 14.0, "alcance_min": 1, "alcance_max": 1,
		"forma": "linha", "tamanho": 2, "alvo": "tile", "tipo": "fisico",
		"poder": 1.15, "recarga": 2, "elemento": Elements.FISICO,
		"fx": "arco", "cor": Color(0.94, 0.72, 0.50),
	},
	"ronin_lamina_erguida": {
		"id": "ronin_lamina_erguida", "nome": "Lamina Erguida", "tipo_no": FISICO,
		"descricao": "Levanta a espada inteira e desce com o peso do corpo atras.",
		"custo_mp": 22.0, "alcance_min": 1, "alcance_max": 1,
		"forma": "unico", "tamanho": 1, "alvo": "inimigo", "tipo": "fisico",
		"poder": 1.70, "recarga": 3, "elemento": Elements.FISICO,
		"fx": "arco", "cor": Color(0.98, 0.62, 0.38),
	},

	## Lu — a haste alada, e a luz que vem com ela
	"lu_bencao_do_alvorecer": {
		"id": "lu_bencao_do_alvorecer", "nome": "Bencao do Alvorecer",
		"tipo_no": SUPORTE,
		"descricao": "Encosta a cabeca da haste em quem caiu, e o dia comeca de novo.",
		"custo_mp": 14.0, "alcance_min": 0, "alcance_max": 2,
		"forma": "unico", "tamanho": 1, "alvo": "aliado", "tipo": "cura",
		"poder": 1.10, "recarga": 1, "elemento": Elements.LUZ,
		"fx": "cura", "cor": Color(0.96, 0.92, 0.66),
	},
	"lu_estandarte": {
		"id": "lu_estandarte", "nome": "Estandarte", "tipo_no": SUPORTE,
		"descricao": "Finca a haste no chao, e quem enxerga o topo dela bate mais forte.",
		"custo_mp": 20.0, "alcance_min": 0, "alcance_max": 1,
		"forma": "losango", "tamanho": 1, "alvo": "tile", "tipo": "cura",
		"poder": 0.30, "recarga": 3, "elemento": Elements.LUZ,
		"fx": "cura", "cor": Color(1.00, 0.88, 0.58),
		"condicao": "bencao",
	},

	## Bill — a lamina curva
	"bill_fio_torto": {
		"id": "bill_fio_torto", "nome": "Fio Torto", "tipo_no": FISICO,
		"descricao": "A curva entra rasa e sai funda, e a ferida nao fecha sozinha.",
		"custo_mp": 13.0, "alcance_min": 1, "alcance_max": 1,
		"forma": "unico", "tamanho": 1, "alvo": "inimigo", "tipo": "fisico",
		"poder": 1.35, "recarga": 2, "elemento": Elements.SOMBRA,
		"fx": "arco", "cor": Color(0.72, 0.56, 0.86),
		"condicao": "veneno",
	},
	"bill_lua_cheia": {
		"id": "bill_lua_cheia", "nome": "Lua Cheia", "tipo_no": FISICO,
		"descricao": "A meia-lua fecha o circulo, e ninguem colado fica de fora.",
		"custo_mp": 20.0, "alcance_min": 0, "alcance_max": 0,
		"forma": "losango", "tamanho": 1, "alvo": "tile", "tipo": "fisico",
		"poder": 1.20, "recarga": 3, "elemento": Elements.SOMBRA,
		"fx": "arco", "cor": Color(0.66, 0.50, 0.88),
	},

	## Bradesko — o estoque, que so sabe ir reto
	"bradesco_bote_reto": {
		"id": "bradesco_bote_reto", "nome": "Bote Reto", "tipo_no": FISICO,
		"descricao": "Uma linha so, e ela atravessa os dois.",
		"custo_mp": 14.0, "alcance_min": 1, "alcance_max": 2,
		"forma": "linha", "tamanho": 2, "alvo": "tile", "tipo": "fisico",
		"poder": 1.15, "recarga": 2, "elemento": Elements.BRASA,
		"fx": "chama", "cor": Color(1.00, 0.66, 0.36),
	},
	"bradesco_gume_branco": {
		"id": "bradesco_gume_branco", "nome": "Gume Branco", "tipo_no": FISICO,
		"descricao": "O estoque sai da bainha ja claro demais para se olhar.",
		"custo_mp": 21.0, "alcance_min": 1, "alcance_max": 1,
		"forma": "unico", "tamanho": 1, "alvo": "inimigo", "tipo": "fisico",
		"poder": 1.60, "recarga": 3, "elemento": Elements.BRASA,
		"fx": "chama", "cor": Color(1.00, 0.84, 0.60),
		"condicao": "queimadura",
	},

	## Léo — a lamina negra
	"leo_fio_de_luto": {
		"id": "leo_fio_de_luto", "nome": "Acorde de Luto", "tipo_no": FISICO,
		"descricao": "A vibração grave encontra a falha da armadura antes da lâmina.",
		"custo_mp": 15.0, "alcance_min": 1, "alcance_max": 1,
		"forma": "unico", "tamanho": 1, "alvo": "inimigo", "tipo": "fisico",
		"poder": 1.40, "recarga": 2, "elemento": Elements.SOMBRA,
		"fx": "arco", "cor": Color(0.56, 0.44, 0.66),
		"condicao": "fragilidade",
	},
	"leo_lamina_muda": {
		"id": "leo_lamina_muda", "nome": "Silêncio entre Notas", "tipo_no": FISICO,
		"descricao": "Interrompe o compasso e deixa o alvo sem voz para responder.",
		"custo_mp": 20.0, "alcance_min": 1, "alcance_max": 1,
		"forma": "unico", "tamanho": 1, "alvo": "inimigo", "tipo": "fisico",
		"poder": 1.50, "recarga": 3, "elemento": Elements.SOMBRA,
		"fx": "arco", "cor": Color(0.48, 0.38, 0.58),
		"condicao": "silencio",
	},

	## Reger — o par de adagas
	"reger_gume_duplo": {
		"id": "reger_gume_duplo", "nome": "Gume Duplo", "tipo_no": FISICO,
		"descricao": "Duas maos, dois fios, e o intervalo entre eles nao existe.",
		"custo_mp": 12.0, "alcance_min": 1, "alcance_max": 1,
		"forma": "unico", "tamanho": 1, "alvo": "inimigo", "tipo": "fisico",
		"poder": 1.30, "recarga": 1, "elemento": Elements.SOMBRA,
		"fx": "arco", "cor": Color(0.70, 0.58, 0.92),
	},
	"reger_carteada": {
		"id": "reger_carteada", "nome": "Carteada", "tipo_no": FISICO,
		"descricao": "Joga po de tijolo com a mao esquerda e usa a direita.",
		"custo_mp": 18.0, "alcance_min": 1, "alcance_max": 1,
		"forma": "cruz", "tamanho": 1, "alvo": "tile", "tipo": "fisico",
		"poder": 1.05, "recarga": 3, "elemento": Elements.SOMBRA,
		"fx": "arco", "cor": Color(0.60, 0.52, 0.80),
		"condicao": "cegueira",
	},

	## Gabideus — o chicote
	"gabideus_chibata": {
		"id": "gabideus_chibata", "nome": "Flagelo Purificador", "tipo_no": SUPORTE,
		"descricao": "A ponta consagrada alcança um aliado e arranca dele a dor.",
		"custo_mp": 12.0, "alcance_min": 1, "alcance_max": 3,
		"forma": "unico", "tamanho": 1, "alvo": "aliado", "tipo": "cura",
		"poder": 1.10, "recarga": 1, "elemento": Elements.LUZ,
		"fx": "cura", "cor": Color(0.86, 0.94, 0.66),
	},
	"gabideus_rodopio": {
		"id": "gabideus_rodopio", "nome": "Liturgia do Círculo", "tipo_no": SUPORTE,
		"descricao": "O açoite fecha um círculo sagrado que ampara quem está dentro.",
		"custo_mp": 19.0, "alcance_min": 0, "alcance_max": 0,
		"forma": "losango", "tamanho": 1, "alvo": "tile", "tipo": "cura",
		"poder": 0.82, "recarga": 3, "elemento": Elements.LUZ,
		"fx": "cura", "cor": Color(0.78, 0.92, 0.64), "condicao": "bencao",
	},

	## Thauan — o violão
	"thauan_flecha_farpada": {
		"id": "thauan_flecha_farpada", "nome": "Nota Envenenada", "tipo_no": MAGIA,
		"descricao": "A nota entra no ouvido e fica ecoando onde machuca.",
		"custo_mp": 13.0, "alcance_min": 2, "alcance_max": 4,
		"forma": "unico", "tamanho": 1, "alvo": "inimigo", "tipo": "magico",
		"poder": 1.12, "recarga": 2, "elemento": Elements.ECO,
		"fx": "eco", "cor": Color(0.80, 0.84, 0.54),
		"condicao": "veneno",
	},
	"thauan_tiro_de_cobertura": {
		"id": "thauan_tiro_de_cobertura", "nome": "Ritmo de Fuga", "tipo_no": SUPORTE,
		"descricao": "Marca uma rota falsa com batidas secas e desaparece pela outra.",
		"custo_mp": 18.0, "alcance_min": 3, "alcance_max": 5,
		"forma": "linha", "tamanho": 2, "alvo": "tile", "tipo": "magico",
		"poder": 0.95, "recarga": 3, "elemento": Elements.ECO,
		"fx": "eco", "cor": Color(0.88, 0.82, 0.60),
	},

	## Vicent — o sabre, que a arvore dela tinha esquecido
	"vicent_sabre_de_espuma": {
		"id": "vicent_sabre_de_espuma", "nome": "Sabre de Espuma", "tipo_no": FISICO,
		"descricao": "A curva do sabre puxa agua atras dela e corta com as duas.",
		"custo_mp": 14.0, "alcance_min": 1, "alcance_max": 1,
		"forma": "unico", "tamanho": 1, "alvo": "inimigo", "tipo": "fisico",
		"poder": 1.35, "recarga": 1, "elemento": Elements.GELO,
		"fx": "gelo", "cor": Color(0.60, 0.88, 0.98),
	},
	"vicent_vaga_que_leva": {
		"id": "vicent_vaga_que_leva", "nome": "Vaga que Leva", "tipo_no": MAGIA,
		"descricao": "A agua sobe pela fileira inteira e volta com peso a mais.",
		"custo_mp": 24.0, "alcance_min": 1, "alcance_max": 3,
		"forma": "linha", "tamanho": 2, "alvo": "tile", "tipo": "magico",
		"poder": 1.15, "recarga": 3, "elemento": Elements.GELO,
		"fx": "gelo", "cor": Color(0.44, 0.76, 0.94),
		"condicao": "lentidao",
	},

	## Niwa — o cajado torto
	"niwa_estilhaco": {
		"id": "niwa_estilhaco", "nome": "Armadura de Estilhaços", "tipo_no": DEFESA,
		"descricao": "Reveste o corpo de gelo e faz o próximo golpe quebrar na superfície.",
		"custo_mp": 18.0, "alcance_min": 2, "alcance_max": 4,
		"forma": "unico", "tamanho": 1, "alvo": "aliado", "tipo": "cura",
		"poder": 0.42, "recarga": 2, "elemento": Elements.GELO,
		"fx": "gelo", "cor": Color(0.74, 0.92, 1.00), "condicao": "guarda",
	},
	"niwa_mudez_branca": {
		"id": "niwa_mudez_branca", "nome": "Bastião Branco", "tipo_no": DEFESA,
		"descricao": "Ergue uma muralha de neve compacta para segurar a linha.",
		"custo_mp": 26.0, "alcance_min": 2, "alcance_max": 4,
		"forma": "losango", "tamanho": 1, "alvo": "tile", "tipo": "cura",
		"poder": 0.55, "recarga": 3, "elemento": Elements.GELO,
		"fx": "gelo", "cor": Color(0.82, 0.94, 1.00), "condicao": "guarda",
	},

	## Alan — pistola de brasa
	"alan_bafo": {
		"id": "alan_bafo", "nome": "Estouro de Pólvora", "tipo_no": MAGIA,
		"descricao": "O tiro abre curto, quente e largo, como uma lufada de forja.",
		"custo_mp": 17.0, "alcance_min": 1, "alcance_max": 3,
		"forma": "cruz", "tamanho": 1, "alvo": "tile", "tipo": "magico",
		"poder": 1.10, "recarga": 2, "elemento": Elements.BRASA,
		"fx": "chama", "cor": Color(1.00, 0.72, 0.40),
		"condicao": "queimadura",
	},
	"alan_ferro_em_brasa": {
		"id": "alan_ferro_em_brasa", "nome": "Projétil Incandescente", "tipo_no": MAGIA,
		"descricao": "A bala sai branca de calor e enfraquece a guarda do alvo.",
		"custo_mp": 24.0, "alcance_min": 2, "alcance_max": 4,
		"forma": "unico", "tamanho": 1, "alvo": "inimigo", "tipo": "magico",
		"poder": 1.55, "recarga": 3, "elemento": Elements.BRASA,
		"fx": "chama", "cor": Color(1.00, 0.50, 0.22),
		"condicao": "fragilidade",
	},

	## Tico — o cajado de luz. A curandeira do elenco, agora com o kit inteiro.
	"tico_mao_que_fecha": {
		"id": "tico_mao_que_fecha", "nome": "Cadência que Fecha", "tipo_no": SUPORTE,
		"descricao": "A canção encontra o ritmo da respiração e fecha a ferida.",
		"custo_mp": 18.0, "alcance_min": 0, "alcance_max": 3,
		"forma": "unico", "tamanho": 1, "alvo": "aliado", "tipo": "cura",
		"poder": 1.45, "recarga": 1, "elemento": Elements.LUZ,
		"fx": "cura", "cor": Color(0.92, 0.98, 0.78),
	},
	"tico_manto_de_manha": {
		"id": "tico_manto_de_manha", "nome": "Manto de Manha", "tipo_no": SUPORTE,
		"descricao": "O coro cai em volta como um manto, e quem ouve aguenta mais.",
		"custo_mp": 28.0, "alcance_min": 0, "alcance_max": 3,
		"forma": "losango", "tamanho": 1, "alvo": "tile", "tipo": "cura",
		"poder": 1.00, "recarga": 3, "elemento": Elements.LUZ,
		"fx": "cura", "cor": Color(1.00, 0.98, 0.84),
		"condicao": "guarda",
	},

	## MV — o florete, que a arvore dela tambem tinha esquecido
	"mv_floreio": {
		"id": "mv_floreio", "nome": "Floreio do Familiar", "tipo_no": FISICO,
		"descricao": "O familiar acompanha os três toques da rapieira e conclui o pacto.",
		"custo_mp": 13.0, "alcance_min": 1, "alcance_max": 1,
		"forma": "unico", "tamanho": 1, "alvo": "inimigo", "tipo": "fisico",
		"poder": 1.25, "recarga": 1, "elemento": Elements.ECO,
		"fx": "eco", "cor": Color(0.86, 0.92, 1.00),
	},
	"mv_desafinada": {
		"id": "mv_desafinada", "nome": "Avatar Dissonante", "tipo_no": MAGIA,
		"descricao": "Invoca um espírito dissonante que embaralha os sentidos ao redor.",
		"custo_mp": 22.0, "alcance_min": 1, "alcance_max": 3,
		"forma": "losango", "tamanho": 1, "alvo": "tile", "tipo": "magico",
		"poder": 1.10, "recarga": 3, "elemento": Elements.ECO,
		"fx": "eco", "cor": Color(0.72, 0.86, 0.98),
		"condicao": "cegueira",
	},

	## Lucca — o grimorio
	"lucca_nota_de_rodape": {
		"id": "lucca_nota_de_rodape", "nome": "Oração Marginal", "tipo_no": SUPORTE,
		"descricao": "Uma prece curta escrita à margem restaura quem foi esquecido.",
		"custo_mp": 17.0, "alcance_min": 2, "alcance_max": 4,
		"forma": "unico", "tamanho": 1, "alvo": "aliado", "tipo": "cura",
		"poder": 1.25, "recarga": 2, "elemento": Elements.LUZ,
		"fx": "cura", "cor": Color(0.82, 0.92, 0.98),
	},
	"lucca_indice_remissivo": {
		"id": "lucca_indice_remissivo", "nome": "Cânone de Luz", "tipo_no": SUPORTE,
		"descricao": "Uma passagem leva à outra até que toda a formação seja abençoada.",
		"custo_mp": 26.0, "alcance_min": 1, "alcance_max": 4,
		"forma": "cruz", "tamanho": 1, "alvo": "tile", "tipo": "cura",
		"poder": 0.90, "recarga": 3, "elemento": Elements.LUZ,
		"fx": "cura", "cor": Color(0.78, 0.86, 1.00), "condicao": "bencao",
	},

}


## Nomes e funcoes definitivos das tecnicas pessoais. Os ids antigos ficam
## intactos para saves; este bloco corrige o que o jogador ve e o que a tecnica
## faz em combate conforme a identidade oficial dos dezesseis.
const AJUSTES_DE_IDENTIDADE := {
	## Alan — Machinista
	"alan_labareda": {"nome": "Disparo de Brasa", "descricao": "Munição elemental calibrada para um único alvo."},
	"alan_asa_de_brasa": {"nome": "Mina Incendiária", "descricao": "Planta uma carga que risca uma linha de fogo no campo."},
	"alan_bafo": {"nome": "Estouro de Pólvora", "descricao": "Uma ferramenta de dispersão abre fogo em área curta."},
	"alan_forno": {"nome": "Barragem de Calor", "descricao": "Descarrega toda a câmara sobre a área marcada."},
	"alan_ferro_em_brasa": {"nome": "Projétil Perfurante", "descricao": "A bala superaquecida quebra a proteção do alvo."},

	## Bill — Sage de barreiras
	"bill_meia_lua": {"nome": "Kardia", "descricao": "Vincula Bill a um aliado; seus ataques passam a sustentar o alvo marcado.", "tipo_no": SUPORTE, "alvo": "aliado", "tipo": "cura", "poder": 0.15, "elemento": Elements.LUZ, "fx": "cura", "condicao": "bencao"},
	"bill_repique": {"nome": "Dosis", "descricao": "Disparo mágico dos nouliths que também ativa o vínculo de Kardia.", "tipo_no": MAGIA, "tipo": "magico", "elemento": Elements.LUZ, "fx": "cura", "condicao": ""},
	"bill_fio_torto": {"nome": "Eukrasian Diagnosis", "descricao": "Restaura pouco Vigor e ergue uma barreira forte sobre um aliado.", "tipo_no": DEFESA, "alvo": "aliado", "tipo": "cura", "poder": 0.30, "elemento": Elements.LUZ, "fx": "cura", "condicao": "guarda"},
	"bill_danca_curva": {"nome": "Haima", "descricao": "Aplica camadas sucessivas de barreira que se renovam ao serem rompidas.", "tipo_no": DEFESA, "forma": "unico", "tamanho": 1, "alvo": "aliado", "tipo": "cura", "poder": 0.35, "elemento": Elements.LUZ, "fx": "cura", "condicao": "guarda"},
	"bill_lua_cheia": {"nome": "Panhaima", "descricao": "Distribui barreiras em camadas por toda a formação aliada.", "tipo_no": DEFESA, "alvo": "tile", "tipo": "cura", "poder": 0.40, "elemento": Elements.LUZ, "fx": "cura", "condicao": "guarda"},

	## Bradesko — Aritmetico
	"bradesco_estocada_quente": {"nome": "Divisor de Fogo", "descricao": "Aplica uma fórmula ígnea ao alvo divisível.", "tipo_no": MAGIA, "tipo": "magico"},
	"bradesco_faisca": {"nome": "Múltiplo Arcano", "descricao": "Multiplica a centelha pelo valor mágico do alvo."},
	"bradesco_bote_reto": {"nome": "Fórmula Prima", "descricao": "Uma progressão numérica atravessa a linha inimiga.", "tipo_no": MAGIA, "tipo": "magico"},
	"bradesco_incendio_curto": {"nome": "Teorema do Cataclismo", "descricao": "Resolve a equação e incendeia toda a área."},
	"bradesco_gume_branco": {"nome": "Resto Zero", "descricao": "Encerra o cálculo com dano mágico concentrado.", "tipo_no": MAGIA, "tipo": "magico"},

	## Gabideus — Marauder Tank de Retalhacao
	"gabideus_estalo": {"nome": "Golpe Retaliador", "descricao": "Marca quem atacou para receber o revide do marauder.", "tipo_no": FISICO, "tipo": "fisico", "alvo": "inimigo", "condicao": "fragilidade"},
	"gabideus_laco": {"nome": "Provocação do Marauder", "descricao": "Prende a atenção do inimigo e sustenta a linha.", "tipo_no": DEFESA, "tipo": "cura", "alvo": "aliado", "poder": 0.35, "condicao": "guarda"},
	"gabideus_chibata": {"nome": "Machado Vingativo", "descricao": "Um ataque pesado reservado para quem feriu o grupo.", "tipo_no": FISICO, "tipo": "fisico", "alvo": "inimigo", "poder": 1.55, "elemento": Elements.FISICO, "fx": "arco", "condicao": ""},
	"gabideus_vendaval": {"nome": "Frenesi de Retalhação", "descricao": "Gira a arma e retalia contra todos ao redor.", "tipo_no": FISICO, "tipo": "fisico", "alvo": "tile", "condicao": ""},
	"gabideus_rodopio": {"nome": "Sangue por Sangue", "descricao": "Transforma a dor recebida em guarda e força para revidar.", "tipo_no": DEFESA, "tipo": "cura", "alvo": "aliado", "poder": 0.45, "condicao": "guarda"},

	## Juka — Ranger
	"juka_encontrao": {"nome": "Flecha de Ruptura", "descricao": "Um disparo preciso encontra a junta da armadura.", "tipo_no": FISICO, "tipo": "fisico", "elemento": Elements.FISICO, "fx": "arco", "condicao": "fragilidade"},
	"juka_muro_vivo": {"nome": "Armadilha Entrincheirada", "descricao": "Prepara o terreno e dificulta o avanço inimigo.", "tipo_no": MOBILIDADE, "tipo": "fisico", "alvo": "tile", "condicao": "lentidao"},
	"juka_escudo_lancado": {"nome": "Disparo Duplo", "descricao": "Duas flechas alcançam o mesmo ponto fraco.", "tipo_no": FISICO, "tipo": "fisico", "elemento": Elements.FISICO, "fx": "arco"},
	"juka_pedra_angular": {"nome": "Chuva do Caçador", "descricao": "Satura a área marcada com projéteis do ranger.", "tipo_no": ESPECIAL, "tipo": "fisico", "elemento": Elements.FISICO, "fx": "arco", "condicao": ""},
	"juka_baluarte": {"nome": "Cobertura do Ranger", "descricao": "Mantém fogo de cobertura para proteger a formação.", "tipo_no": SUPORTE, "tipo": "cura", "alvo": "tile", "poder": 0.30, "condicao": "guarda"},

	## Kobbin — Orador
	"kobbin_escudo_de_aurethis": {"nome": "Voz de Comando", "descricao": "Uma ordem firme fortalece a guarda do aliado.", "tipo_no": SUPORTE, "tipo": "cura", "alvo": "aliado", "condicao": "guarda"},
	"kobbin_investida_de_ferro": {"nome": "Discurso Incisivo", "descricao": "Palavras afiadas quebram a confiança do inimigo.", "tipo_no": SUPORTE, "tipo": "magico", "alvo": "inimigo", "condicao": "fragilidade"},
	"kobbin_broquel_erguido": {"nome": "Debate Irrefutável", "descricao": "Controla o centro do campo com uma afirmação impossível de ignorar.", "tipo_no": SUPORTE, "tipo": "magico", "alvo": "tile", "condicao": "lentidao"},
	"kobbin_juramento_de_pedra": {"nome": "Palavra de União", "descricao": "Reúne os aliados sob uma única convicção.", "tipo_no": SUPORTE, "tipo": "cura", "alvo": "tile", "poder": 0.45, "condicao": "bencao"},
	"kobbin_ferro_batido": {"nome": "Argumento Final", "descricao": "A conclusão atinge a fraqueza do alvo à distância.", "tipo_no": ESPECIAL, "tipo": "magico", "alvo": "inimigo", "elemento": Elements.ECO, "fx": "eco", "condicao": ""},

	## Leo — Paladino Tank Muralha
	"leo_corte_faminto": {"nome": "Escudo Sagrado", "descricao": "Luz e aço reduzem o próximo impacto sobre um aliado.", "tipo_no": DEFESA, "tipo": "cura", "alvo": "aliado", "poder": 0.35, "elemento": Elements.LUZ, "fx": "cura", "condicao": "guarda"},
	"leo_sangria": {"nome": "Provocação Radiante", "descricao": "O brilho obriga o inimigo a encarar a muralha.", "tipo_no": DEFESA, "tipo": "magico", "condicao": "fragilidade"},
	"leo_fio_de_luto": {"nome": "Golpe do Juramento", "descricao": "Um ataque sagrado que pune quem ameaça a formação.", "tipo_no": FISICO, "tipo": "fisico", "elemento": Elements.LUZ, "fx": "cura", "condicao": ""},
	"leo_ceifa": {"nome": "Bastião de Luz", "descricao": "Ergue proteção sagrada em torno da linha de frente.", "tipo_no": DEFESA, "tipo": "cura", "alvo": "tile", "poder": 0.45, "elemento": Elements.LUZ, "fx": "cura", "condicao": "guarda"},
	"leo_lamina_muda": {"nome": "Sentinela Absoluta", "descricao": "O paladino se torna a muralha que ninguém atravessa.", "tipo_no": ESPECIAL, "tipo": "cura", "alvo": "aliado", "poder": 0.60, "elemento": Elements.LUZ, "fx": "cura", "condicao": "guarda"},

	## Lu — Ladino
	"lu_estocada_longa": {"nome": "Punhalada Oportuna", "descricao": "Ataca no instante em que o alvo expõe o flanco."},
	"lu_varredura": {"nome": "Varredura Baixa", "descricao": "Corta os pés da formação e dificulta a perseguição.", "condicao": "lentidao"},
	"lu_bencao_do_alvorecer": {"nome": "Passo Furtivo", "descricao": "Some do campo de visão e reaparece na abertura.", "tipo_no": MOBILIDADE, "tipo": "fisico", "alvo": "inimigo", "poder": 1.25, "elemento": Elements.SOMBRA, "fx": "eco", "condicao": ""},
	"lu_lanca_do_alvorecer": {"nome": "Golpe pelas Costas", "descricao": "Concentra todo o dano no ponto cego do inimigo.", "elemento": Elements.SOMBRA, "fx": "eco"},
	"lu_estandarte": {"nome": "Fumaça de Retirada", "descricao": "Cobre a área e quebra a mira de quem tenta seguir.", "tipo_no": MOBILIDADE, "tipo": "magico", "alvo": "tile", "elemento": Elements.SOMBRA, "fx": "eco", "condicao": "cegueira"},

	## Lucca — Invocador
	"lucca_pagina_marcada": {"nome": "Chamado de Ifrit", "descricao": "Abre o grimório e materializa uma chama ancestral.", "elemento": Elements.BRASA, "fx": "chama"},
	"lucca_erro_util": {"nome": "Fada Restauradora", "descricao": "Invoca uma fada que oferece recuperação auxiliar aos aliados.", "poder": 0.75},
	"lucca_nota_de_rodape": {"nome": "Chamado de Garuda", "descricao": "A entidade do vento alcança o alvo distante.", "tipo_no": MAGIA, "tipo": "magico", "alvo": "inimigo", "elemento": Elements.ECO, "fx": "eco"},
	"lucca_ultimo_capitulo": {"nome": "Último Chamado", "descricao": "Uma invocação colossal encerra o pacto sobre a área."},
	"lucca_indice_remissivo": {"nome": "Círculo dos Eidolons", "descricao": "Todos os pactos respondem à mesma página do grimório.", "tipo_no": ESPECIAL, "tipo": "magico", "alvo": "tile", "elemento": Elements.ECO, "fx": "eco", "condicao": ""},

	## MV — Cavaleiro Sagrado
	"mv_estribilho": {"nome": "Estocada Consagrada", "descricao": "A lâmina canaliza luz contra um único inimigo.", "tipo_no": FISICO, "tipo": "fisico", "elemento": Elements.LUZ, "fx": "cura"},
	"mv_contracanto": {"nome": "Guarda da Fé", "descricao": "O juramento fortalece quem luta ao seu lado.", "tipo_no": SUPORTE, "tipo": "cura", "alvo": "tile", "poder": 0.35, "elemento": Elements.LUZ, "fx": "cura", "condicao": "bencao"},
	"mv_floreio": {"nome": "Floreio Sagrado", "descricao": "Três golpes rápidos traçam um selo de luz.", "elemento": Elements.LUZ, "fx": "cura"},
	"mv_coro_final": {"nome": "Julgamento Solar", "descricao": "A sentença sagrada cai sobre toda a área.", "elemento": Elements.LUZ, "fx": "cura"},
	"mv_desafinada": {"nome": "Sentença Profana", "descricao": "A cavaleira condena o inimigo que rompeu seu voto.", "elemento": Elements.LUZ, "fx": "cura", "condicao": "fragilidade"},

	## Niwa — Samurai
	"niwa_lasca": {"nome": "Corte Iaijutsu", "descricao": "A katana sai da bainha e atinge antes do primeiro passo.", "tipo_no": FISICO, "tipo": "fisico", "elemento": Elements.FISICO, "fx": "arco", "condicao": ""},
	"niwa_geada": {"nome": "Postura Hissatsu", "descricao": "Um corte controlado domina o espaço em volta do samurai.", "tipo_no": FISICO, "tipo": "fisico", "elemento": Elements.FISICO, "fx": "arco", "condicao": "lentidao"},
	"niwa_estilhaco": {"nome": "Estilhaço de Katana", "descricao": "Uma sequência curta quebra a guarda do alvo.", "tipo_no": FISICO, "tipo": "fisico", "alvo": "inimigo", "poder": 1.45, "elemento": Elements.FISICO, "fx": "arco", "condicao": "fragilidade"},
	"niwa_inverno": {"nome": "Setsugekka", "descricao": "Três formas do samurai convergem em um único remate.", "tipo_no": ESPECIAL, "tipo": "fisico", "elemento": Elements.FISICO, "fx": "arco", "condicao": ""},
	"niwa_mudez_branca": {"nome": "Muga do Vazio", "descricao": "Silencia a intenção antes de executar o corte final.", "tipo_no": FISICO, "tipo": "fisico", "alvo": "inimigo", "poder": 1.65, "elemento": Elements.FISICO, "fx": "arco", "condicao": ""},

	## Reger — White Mage de cura massiva
	"reger_punhalada": {"nome": "Cure", "descricao": "Restaura intensamente um aliado.", "tipo_no": SUPORTE, "tipo": "cura", "alvo": "aliado", "poder": 1.30, "elemento": Elements.LUZ, "fx": "cura", "condicao": ""},
	"reger_passo_de_sombra": {"nome": "Regen", "descricao": "Uma bênção contínua sustenta o aliado ferido.", "tipo_no": SUPORTE, "tipo": "cura", "alvo": "aliado", "poder": 1.00, "elemento": Elements.LUZ, "fx": "cura", "condicao": "bencao"},
	"reger_gume_duplo": {"nome": "Holy", "descricao": "Concentra luz branca contra o inimigo.", "tipo_no": MAGIA, "tipo": "magico", "alvo": "inimigo", "elemento": Elements.LUZ, "fx": "cura", "condicao": ""},
	"reger_noite_curta": {"nome": "Medica", "descricao": "Uma onda de magia branca cura toda a área.", "tipo_no": SUPORTE, "tipo": "cura", "alvo": "tile", "poder": 1.25, "elemento": Elements.LUZ, "fx": "cura", "condicao": ""},
	"reger_carteada": {"nome": "Benediction", "descricao": "A maior cura do White Mage devolve um aliado à luta.", "tipo_no": ESPECIAL, "tipo": "cura", "alvo": "aliado", "poder": 1.85, "elemento": Elements.LUZ, "fx": "cura", "condicao": ""},

	## Ronin — Lancer
	"ronin_guarda_aberta": {"nome": "Guarda do Dragão", "descricao": "Firma a haste antes de preparar o salto.", "condicao": "guarda"},
	"ronin_revide": {"nome": "Salto", "descricao": "Avança pelo alto e cai sobre o alvo."},
	"ronin_talho_largo": {"nome": "Varredura de Lança", "descricao": "A haste longa atravessa uma linha de inimigos."},
	"ronin_golpe_de_misericordia": {"nome": "Mergulho Dracônico", "descricao": "O lancer desce com todo o peso da investida."},
	"ronin_lamina_erguida": {"nome": "Estocada Celeste", "descricao": "Um impulso vertical rompe a defesa do inimigo.", "condicao": "fragilidade"},

	## Thauan — Bardo Healer de buffs e debuffs
	"thauan_tiro_medido": {"nome": "Acorde de Coragem", "descricao": "A canção fortalece um aliado sem restaurar vida.", "tipo_no": SUPORTE, "tipo": "cura", "alvo": "aliado", "poder": 0.10, "condicao": "bencao"},
	"thauan_flecha_dupla": {"nome": "Balada Lenta", "descricao": "O compasso pesado reduz o avanço inimigo.", "tipo_no": SUPORTE, "tipo": "magico", "condicao": "lentidao"},
	"thauan_flecha_farpada": {"nome": "Réquiem Debilitante", "descricao": "A melodia expõe a defesa de quem a escuta.", "tipo_no": SUPORTE, "tipo": "magico", "condicao": "fragilidade"},
	"thauan_chuva_de_flechas": {"nome": "Hino da Formação", "descricao": "Um refrão coletivo concede foco aos aliados na área.", "tipo_no": SUPORTE, "tipo": "cura", "alvo": "tile", "poder": 0.10, "condicao": "foco"},
	"thauan_tiro_de_cobertura": {"nome": "Marcha de Proteção", "descricao": "O ritmo defensivo concede guarda sem curar ferimentos.", "tipo_no": SUPORTE, "tipo": "cura", "alvo": "tile", "poder": 0.10, "condicao": "guarda"},

	## Tico — Monge
	"tico_lanca_de_luz": {"nome": "Palma Radiante", "descricao": "Um golpe de palma descarrega o chakra no inimigo.", "tipo_no": FISICO, "tipo": "fisico", "alvo": "inimigo", "alcance_min": 1, "alcance_max": 1, "elemento": Elements.LUZ, "fx": "cura"},
	"tico_aurora": {"nome": "Mantra do Chakra", "descricao": "Centraliza a respiração e fortalece quem luta perto.", "tipo_no": SUPORTE, "tipo": "cura", "alvo": "tile", "poder": 0.25, "condicao": "bencao"},
	"tico_mao_que_fecha": {"nome": "Punho Demolidor", "descricao": "O impacto concentrado quebra a guarda do alvo.", "tipo_no": FISICO, "tipo": "fisico", "alvo": "inimigo", "poder": 1.55, "elemento": Elements.FISICO, "fx": "arco", "condicao": "fragilidade"},
	"tico_julgamento_claro": {"nome": "Chakra Explosivo", "descricao": "Libera o chakra acumulado em uma sequência de golpes.", "tipo_no": ESPECIAL, "tipo": "fisico", "elemento": Elements.FISICO, "fx": "arco", "condicao": ""},
	"tico_manto_de_manha": {"nome": "Sete Formas", "descricao": "Encadeia posturas e atinge todos ao redor.", "tipo_no": FISICO, "tipo": "fisico", "alvo": "tile", "poder": 1.35, "elemento": Elements.FISICO, "fx": "arco", "condicao": ""},

	## Vicent — Dark Knight Tank ofensivo
	"vicent_corte_de_mare": {"nome": "Corte Sombrio", "descricao": "A espada negra troca segurança por pressão ofensiva.", "tipo_no": FISICO, "tipo": "fisico", "elemento": Elements.SOMBRA, "fx": "eco"},
	"vicent_ressaca": {"nome": "Dreno Abissal", "descricao": "Uma onda sombria enfraquece a linha inimiga.", "elemento": Elements.SOMBRA, "fx": "eco", "condicao": "fragilidade"},
	"vicent_sabre_de_espuma": {"nome": "Lâmina Negra", "descricao": "Um golpe pesado alimentado pela própria escuridão.", "elemento": Elements.SOMBRA, "fx": "eco"},
	"vicent_mare_alta": {"nome": "Noite Viva", "descricao": "A sombra cobre a área e fortalece a guarda do Dark Knight.", "tipo_no": DEFESA, "tipo": "cura", "alvo": "tile", "poder": 0.35, "elemento": Elements.SOMBRA, "fx": "eco", "condicao": "guarda"},
	"vicent_vaga_que_leva": {"nome": "Onda das Trevas", "descricao": "Converte a defesa acumulada em um ataque de linha.", "tipo_no": ESPECIAL, "tipo": "magico", "elemento": Elements.SOMBRA, "fx": "eco", "condicao": ""},
}


static func habilidade_do_grid(id: String) -> Dictionary:
	if id.begins_with("bill_sage_"):
		var chave := id.trim_prefix("bill_sage_")
		for item: Array in SAGE_HABILIDADES_BILL:
			if String(item[0]) == chave:
				var nome := String(item[1])
				var passiva := nome in ["Maim and Mend", "Maim and Mend II", "Addersgall", "Somnatic Oath", "Physis Mastery", "Addersting", "Offensive Magic Mastery", "Offensive Magic Mastery II", "Enhanced Healing Magic", "Enhanced Zoe", "Enhanced Soteria", "Enhanced Swiftcast", "Magick Mastery", "Eukrasian Prognosis Mastery", "Enhanced Physis II"]
				if passiva:
					var efeitos := {
						"Maim and Mend": "Aumenta em 10% o dano e a restauração das ações.",
						"Maim and Mend II": "Aumenta em 30% o dano e a restauração das ações.",
						"Addersgall": "Gera 1 carga de Addersgall automaticamente a cada 20 segundos.",
						"Somnatic Oath": "Aumenta a potência de Dosis, Phlegma e Eukrasian Diagnosis.",
						"Physis Mastery": "Melhora Physis para Physis II.",
						"Addersting": "Concede carga de Addersting quando uma barreira é absorvida.",
						"Offensive Magic Mastery": "Melhora Dosis, Phlegma e Eukrasian Diagnosis.",
						"Offensive Magic Mastery II": "Melhora as versões II e Dyskrasia.",
						"Enhanced Healing Magic": "Aumenta curas e a força das barreiras.",
						"Enhanced Zoe": "Reduz o tempo de recarga de Zoe.",
						"Enhanced Soteria": "Reduz o tempo de recarga de Soteria.",
						"Enhanced Swiftcast": "Reduz o tempo de recarga de Swiftcast.",
						"Magick Mastery": "Aumenta a potência das magias ofensivas e de barreira.",
						"Eukrasian Prognosis Mastery": "Melhora Eukrasian Prognosis.",
						"Enhanced Physis II": "Estende a duração do bônus de recuperação de vida."
					}
					return {"nome": nome, "descricao": "PASSIVA — %s" % String(efeitos.get(nome, "Aprimora a especialidade Sage.")), "categoria": "Passiva", "tipo_no": SUPORTE, "tipo": "passiva", "condicao": ""}
				var suporte := nome in ["Diagnosis", "Kardia", "Prognosis", "Egeiro", "Physis", "Eukrasian Diagnosis", "Eukrasian Prognosis", "Soteria", "Druochole", "Kerachole", "Ixochole", "Zoe", "Pepsis", "Physis II", "Taurochole", "Haima", "Rhizomata", "Holos", "Panhaima", "Krasis", "Pneuma", "Psyche", "Eukrasian Prognosis II", "Philosophia", "Esuna", "Rescue"]
				var descricoes := {
					"Dosis": "Dispara magia contra um inimigo. Se Kardia estiver ativo, também restaura a vida do aliado vinculado.",
					"Diagnosis": "Cura a vida de um aliado; é a cura direta básica do Sage.",
					"Kardia": "Vincula Bill a um aliado. As magias ofensivas de Bill passam a restaurar a vida desse alvo.",
					"Prognosis": "Cura Bill e os aliados próximos ao mesmo tempo.",
					"Egeiro": "Revive um aliado derrotado com uma pequena quantidade de vida.",
					"Physis": "Recupera vida gradualmente de Bill e dos aliados próximos por alguns turnos.",
					"Phlegma": "Explosão mágica contra um alvo e inimigos próximos; pode curar o alvo de Kardia.",
					"Eukrasia": "Prepara a próxima magia para receber o efeito Eukrasian, transformando-a em uma versão aprimorada.",
					"Eukrasian Diagnosis": "Cura um aliado e cria uma barreira que absorve dano por alguns turnos.",
					"Eukrasian Prognosis": "Cura a formação e coloca uma barreira mágica em todos os aliados próximos.",
					"Eukrasian Dosis": "Aplica dano mágico contínuo ao inimigo; a duração é renovada com ataques compatíveis.",
					"Soteria": "Aumenta bastante a cura recebida pelo alvo de Kardia durante a duração.",
					"Icarus": "Move Bill rapidamente até um inimigo ou aliado selecionado.",
					"Druochole": "Cura um aliado e recupera parte do MP de Bill usando uma carga de Addersgall.",
					"Dyskrasia": "Libera dano mágico em área ao redor de Bill.",
					"Kerachole": "Reduz o dano sofrido pela equipe e recupera vida gradualmente.",
					"Ixochole": "Cura Bill e todos os aliados próximos, recuperando também parte do MP.",
					"Zoe": "Aumenta em 50% a potência da próxima cura de Bill.",
					"Pepsis": "Remove barreiras Eukrasian dos aliados e converte seus efeitos em cura imediata.",
					"Physis II": "Recupera vida continuamente e aumenta a quantidade restaurada pelas curas.",
					"Taurochole": "Cura um aliado e reduz o dano que ele recebe por alguns turnos.",
					"Toxikon": "Dispara dano em linha e pode recuperar a vida dos alvos sob Kardia.",
					"Haima": "Cria uma barreira forte em um aliado; cada camada absorvida gera uma nova proteção.",
					"Rhizomata": "Concede imediatamente uma carga de Addersgall.",
					"Holos": "Cura a equipe, cria barreira e reduz o dano recebido por alguns turnos.",
					"Panhaima": "Protege toda a equipe com várias camadas de barreira que se renovam quando quebradas.",
					"Krasis": "Aumenta em 20% a vida recuperada por curas no alvo.",
					"Pneuma": "Ataque mágico em linha que causa dano e cura Bill e os aliados atingidos.",
					"Psyche": "Dano mágico em área contra os inimigos próximos.",
					"Philosophia": "Aumenta a potência das curas e restaura vida após as magias de Bill atingirem a equipe.",
					"Repose": "Coloca um inimigo para dormir; o efeito termina quando ele sofre dano.",
					"Esuna": "Remove um efeito negativo de um aliado.",
					"Lucid Dreaming": "Recupera MP gradualmente para que Bill continue usando suas proteções.",
					"Swiftcast": "Torna a próxima magia instantânea.",
					"Surecast": "Permite conjurar sem ser interrompido por empurrões ou efeitos semelhantes.",
					"Rescue": "Puxa um aliado para perto de Bill, útil para salvar alguém fora de posição."
				}
				return {"nome": nome, "descricao": "ATIVA — %s" % String(descricoes.get(nome, "Usa o poder dos nouliths para apoiar a equipe ou atacar inimigos.")), "categoria": "Ativa", "tipo_no": DEFESA if suporte else MAGIA, "tipo": "cura" if suporte else "magico", "alvo": "aliado" if suporte else "inimigo", "poder": 0.35, "elemento": Elements.LUZ, "fx": "cura" if suporte else "brilho", "condicao": "guarda" if suporte else ""}
	var base: Dictionary = HABILIDADES.get(id, {}).duplicate(true)
	base.merge(AJUSTES_DE_IDENTIDADE.get(id, {}), true)
	return base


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
const CUSTO_POR_ANEL := [0, 1, 1, 1, 2, 2, 3]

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


## --- As arvores pessoais -----------------------------------------------------
##
## Ate aqui havia tres trilhas genericas e todo mundo escolhia uma delas: tres
## jeitos de jogar para dezesseis pessoas, e a identidade de cada uma
## (`Identidades.gd`) nao encostava na progressao dela.
##
## Agora cada pessoa tem a propria roda. As tres trilhas genericas continuam
## existindo apenas para compatibilidade com saves antigos e ferramentas; nenhum
## personagem do elenco usa a roda generica.
##
## ## O formato
##
## Mesma gramatica de `SETORES`, com uma diferenca: aqui o setor e UM so e ele
## ocupa os 360 graus em vez de 120. Por isso `ARVORE_ANEIS` e proprio: cada
## pessoa tem 32 nos compraveis mais a Semente central.
##
## ## A segunda passada: a roda cresceu, e cresceu em HABILIDADE
##
## Eram 16 nos e TRES habilidades por pessoa. Agora sao 32 nos compraveis e
## CINCO tecnicas. O pedido do cliente foi de tamanho, mas o que faltava nao era
## so no de atributo: com tres
## habilidades, duas delas chegavam tarde e a terceira era o remate, entao a
## roda inteira se resumia a "compre atributo ate poder comprar o remate". Os
## dois nos novos sao os dois que dao jogada: um no anel 4 e outro dividindo o
## anel 5 com o remate — ou seja, o anel 5 passou a ser uma ESCOLHA entre dois
## fechos, e nao uma fila de um item so.
##
## O anel a anel ficou: 5; 6; 6; 6; 5; 4, com tecnicas pessoais nos aneis 2 a
## 6 e passivas da classe nos tres aneis finais.
##
## ## Tres regras que o teste cobra, e por que elas existem
##
## **Nenhum atributo se repete dentro do mesmo anel.** A primeira versao usava
## dois atributos principais mais um preenchimento fixo de `mhp`, e em quem ja
## tinha `mhp` como secundario o anel saia com o MESMO no duas vezes. Dois nos
## identicos lado a lado nao sao escolha: sao um no com o preco dobrado.
##
## **Nenhuma arvore e igual a outra.** Cada uma tem quatro atributos proprios,
## na ordem da identidade, e cinco habilidades que so ela tem.
##
## **E toda habilidade sai da ARMA de quem a aprende.** E a regra que o cliente
## pediu com todas as letras, e ela nao e enfeite de texto: e o que faz a roda
## contar a mesma historia que o desenho do personagem. Quem carrega escudo
## aprende coisa de escudo. Ver o bloco de habilidades da segunda passada.
##
## ## O orcamento
##
## `pontos_totais` da `4 + nivel` BP. O caminho mais curto do nucleo ao remate
## atravessa um no por anel: 1 + 1 + 1 + 2 + 2 + 3 = 10 BP, alcancavel no
## nivel 6. A arvore inteira custa muito mais do que o BP normal de campanha:
## completar tudo nao e o objetivo, montar uma identidade de combate e.
const ARVORE_ANEIS := [0, 5, 6, 6, 6, 5, 4]
## Bill recebe a lista completa de ações do Sage. Os anéis extras mantêm cada
## ação visível como um nó próprio; o requisito de nível do jogo original não
## é aplicado ao grid.
const ARVORE_ANEIS_BILL := [0, 12, 12, 12, 12, 12, 12, 12, 12, 12, 12]
const CUSTO_POR_ANEL_BILL := [0, 1, 1, 1, 2, 2, 3, 3, 4, 4, 5]
const SAGE_HABILIDADES_BILL := [
	["dosis", "Dosis"], ["diagnosis", "Diagnosis"], ["kardia", "Kardia"],
	["prognosis", "Prognosis"], ["egeiro", "Egeiro"], ["physis", "Physis"],
	["phlegma", "Phlegma"], ["eukrasia", "Eukrasia"], ["eukrasian_diagnosis", "Eukrasian Diagnosis"],
	["eukrasian_prognosis", "Eukrasian Prognosis"], ["eukrasian_dosis", "Eukrasian Dosis"],
	["soteria", "Soteria"], ["icarus", "Icarus"], ["druochole", "Druochole"],
	["dyskrasia", "Dyskrasia"], ["kerachole", "Kerachole"], ["ixochole", "Ixochole"],
	["zoe", "Zoe"], ["pepsis", "Pepsis"], ["physis_ii", "Physis II"],
	["taurochole", "Taurochole"], ["toxikon", "Toxikon"], ["haima", "Haima"],
	["dosis_ii", "Dosis II"], ["phlegma_ii", "Phlegma II"], ["eukrasian_dosis_ii", "Eukrasian Dosis II"],
	["rhizomata", "Rhizomata"], ["holos", "Holos"], ["panhaima", "Panhaima"],
	["dosis_iii", "Dosis III"], ["phlegma_iii", "Phlegma III"], ["eukrasian_dosis_iii", "Eukrasian Dosis III"],
	["dyskrasia_ii", "Dyskrasia II"], ["eukrasian_dyskrasia", "Eukrasian Dyskrasia"],
	["toxikon_ii", "Toxikon II"], ["krasis", "Krasis"], ["pneuma", "Pneuma"],
	["psyche", "Psyche"], ["eukrasian_prognosis_ii", "Eukrasian Prognosis II"],
	["philosophia", "Philosophia"], ["repose", "Repose"], ["esuna", "Esuna"],
	["lucid_dreaming", "Lucid Dreaming"], ["swiftcast", "Swiftcast"], ["surecast", "Surecast"],
	["rescue", "Rescue"], ["main_mend", "Maim and Mend"], ["main_mend_ii", "Maim and Mend II"],
	["addersgall", "Addersgall"], ["somat_oath", "Somnatic Oath"], ["physis_mastery", "Physis Mastery"],
	["addersting", "Addersting"], ["offensive_magic_mastery", "Offensive Magic Mastery"],
	["offensive_magic_mastery_ii", "Offensive Magic Mastery II"], ["enhanced_healing_magic", "Enhanced Healing Magic"],
	["enhanced_zoe", "Enhanced Zoe"], ["enhanced_soteria", "Enhanced Soteria"], ["enhanced_swiftcast", "Enhanced Swiftcast"],
	["magick_mastery", "Magick Mastery"], ["eukrasian_prognosis_mastery", "Eukrasian Prognosis Mastery"],
	["enhanced_physis_ii", "Enhanced Physis II"]
]

## Os dezesseis personagens jogaveis tem uma roda privada. As rodas nunca
## compartilham nos, arestas, BP ou habilidades.
const PERSONAGENS_COM_GRID := [
	"Kobbin", "Juka", "Ronin", "Lu", "Bill", "Bradesko", "Léo",
	"Reger", "Gabideus", "Thauan", "Vicent", "Alan", "MV", "Lucca",
	"Tico", "Niwa",
]

## Compatibilidade com ferramentas que ainda exibem a antiga separacao em duas
## levas. O elenco atual nao tem personagens adiados.
const PERSONAGENS_ADIADOS := []

const ARVORES := {
	"Kobbin": [
		[],
		[[DEFESA, "def", 3], [DEFESA, "mhp", 18], [SUPORTE, "mdf", 3], [FISICO, "atk", 3]],
		[[DEFESA, "def", 4], ["skill", "kobbin_escudo_de_aurethis"], [DEFESA, "mhp", 22],
			[SUPORTE, "mdf", 4], [FISICO, "atk", 4]],
		[[DEFESA, "def", 5], ["skill", "kobbin_investida_de_ferro"], [DEFESA, "mhp", 26],
			[SUPORTE, "mdf", 5], [FISICO, "atk", 5]],
		[[DEFESA, "def", 6], ["skill", "kobbin_broquel_erguido"],
			[DEFESA, "mhp", 30], [SUPORTE, "mdf", 6]],
		[["skill", "kobbin_juramento_de_pedra"], ["skill", "kobbin_ferro_batido"],
			[DEFESA, "def", 8]],
	],
	"Juka": [
		[],
		[[DEFESA, "def", 3], [DEFESA, "mhp", 18], [FISICO, "atk", 3], [SUPORTE, "mdf", 3]],
		[[DEFESA, "def", 4], ["skill", "juka_encontrao"], [DEFESA, "mhp", 22],
			[FISICO, "atk", 4], [SUPORTE, "mdf", 4]],
		[[DEFESA, "def", 5], ["skill", "juka_muro_vivo"], [DEFESA, "mhp", 26],
			[FISICO, "atk", 5], [SUPORTE, "mdf", 5]],
		[[DEFESA, "def", 6], ["skill", "juka_escudo_lancado"],
			[DEFESA, "mhp", 30], [FISICO, "atk", 6]],
		[["skill", "juka_pedra_angular"], ["skill", "juka_baluarte"], [DEFESA, "def", 8]],
	],
	"Ronin": [
		[],
		[[FISICO, "atk", 3], [DEFESA, "def", 3], [DEFESA, "mhp", 18], [ESPECIAL, "luk", 3]],
		[[FISICO, "atk", 4], ["skill", "ronin_guarda_aberta"], [DEFESA, "def", 4],
			[DEFESA, "mhp", 22], [ESPECIAL, "luk", 4]],
		[[FISICO, "atk", 5], ["skill", "ronin_revide"], [DEFESA, "def", 5],
			[DEFESA, "mhp", 26], [ESPECIAL, "luk", 5]],
		[[FISICO, "atk", 6], ["skill", "ronin_talho_largo"],
			[DEFESA, "def", 6], [DEFESA, "mhp", 30]],
		[["skill", "ronin_golpe_de_misericordia"], ["skill", "ronin_lamina_erguida"],
			[FISICO, "atk", 8]],
	],
	"Lu": [
		[],
		[[FISICO, "atk", 3], [MOBILIDADE, "agi", 3],
			[DEFESA, "mhp", 18], [ESPECIAL, "luk", 3]],
		[[FISICO, "atk", 4], ["skill", "lu_estocada_longa"], [MOBILIDADE, "agi", 4],
			[DEFESA, "mhp", 22], [ESPECIAL, "luk", 4]],
		[[FISICO, "atk", 5], ["skill", "lu_varredura"], [MOBILIDADE, "agi", 5],
			[DEFESA, "mhp", 26], [ESPECIAL, "luk", 5]],
		[[FISICO, "atk", 6], ["skill", "lu_bencao_do_alvorecer"],
			[MOBILIDADE, "agi", 6], [DEFESA, "mhp", 30]],
		[["skill", "lu_lanca_do_alvorecer"], ["skill", "lu_estandarte"],
			[FISICO, "atk", 8]],
	],
	"Bill": [
		[],
		[[MOBILIDADE, "agi", 3], [FISICO, "atk", 3],
			[ESPECIAL, "luk", 3], [DEFESA, "mhp", 18]],
		[[MOBILIDADE, "agi", 4], ["skill", "bill_meia_lua"], [FISICO, "atk", 4],
			[ESPECIAL, "luk", 4], [DEFESA, "mhp", 22]],
		[[MOBILIDADE, "agi", 5], ["skill", "bill_repique"], [FISICO, "atk", 5],
			[ESPECIAL, "luk", 5], [DEFESA, "mhp", 26]],
		[[MOBILIDADE, "agi", 6], ["skill", "bill_fio_torto"],
			[FISICO, "atk", 6], [ESPECIAL, "luk", 6]],
		[["skill", "bill_danca_curva"], ["skill", "bill_lua_cheia"], [MOBILIDADE, "agi", 8]],
	],
	"Bradesko": [
		[],
		[[FISICO, "atk", 3], [MAGIA, "mat", 3], [MOBILIDADE, "agi", 3], [DEFESA, "mhp", 18]],
		[[FISICO, "atk", 4], ["skill", "bradesco_estocada_quente"], [MAGIA, "mat", 4],
			[MOBILIDADE, "agi", 4], [DEFESA, "mhp", 22]],
		[[FISICO, "atk", 5], ["skill", "bradesco_faisca"], [MAGIA, "mat", 5],
			[MOBILIDADE, "agi", 5], [DEFESA, "mhp", 26]],
		[[FISICO, "atk", 6], ["skill", "bradesco_bote_reto"],
			[MAGIA, "mat", 6], [MOBILIDADE, "agi", 6]],
		[["skill", "bradesco_incendio_curto"], ["skill", "bradesco_gume_branco"],
			[FISICO, "atk", 8]],
	],
	"Léo": [
		[],
		[[FISICO, "atk", 3], [ESPECIAL, "luk", 3],
			[MOBILIDADE, "agi", 3], [DEFESA, "mhp", 18]],
		[[FISICO, "atk", 4], ["skill", "leo_corte_faminto"], [ESPECIAL, "luk", 4],
			[MOBILIDADE, "agi", 4], [DEFESA, "mhp", 22]],
		[[FISICO, "atk", 5], ["skill", "leo_sangria"], [ESPECIAL, "luk", 5],
			[MOBILIDADE, "agi", 5], [DEFESA, "mhp", 26]],
		[[FISICO, "atk", 6], ["skill", "leo_fio_de_luto"],
			[ESPECIAL, "luk", 6], [MOBILIDADE, "agi", 6]],
		[["skill", "leo_ceifa"], ["skill", "leo_lamina_muda"], [FISICO, "atk", 8]],
	],
	"Reger": [
		[],
		[[MOBILIDADE, "agi", 3], [ESPECIAL, "luk", 3],
			[FISICO, "atk", 3], [SUPORTE, "mdf", 3]],
		[[MOBILIDADE, "agi", 4], ["skill", "reger_punhalada"], [ESPECIAL, "luk", 4],
			[FISICO, "atk", 4], [SUPORTE, "mdf", 4]],
		[[MOBILIDADE, "agi", 5], ["skill", "reger_passo_de_sombra"], [ESPECIAL, "luk", 5],
			[FISICO, "atk", 5], [SUPORTE, "mdf", 5]],
		[[MOBILIDADE, "agi", 6], ["skill", "reger_gume_duplo"],
			[ESPECIAL, "luk", 6], [FISICO, "atk", 6]],
		[["skill", "reger_noite_curta"], ["skill", "reger_carteada"], [MOBILIDADE, "agi", 8]],
	],
	"Gabideus": [
		[],
		[[MOBILIDADE, "agi", 3], [FISICO, "atk", 3], [DEFESA, "mhp", 18], [SUPORTE, "mdf", 3]],
		[[MOBILIDADE, "agi", 4], ["skill", "gabideus_estalo"], [FISICO, "atk", 4],
			[DEFESA, "mhp", 22], [SUPORTE, "mdf", 4]],
		[[MOBILIDADE, "agi", 5], ["skill", "gabideus_laco"], [FISICO, "atk", 5],
			[DEFESA, "mhp", 26], [SUPORTE, "mdf", 5]],
		[[MOBILIDADE, "agi", 6], ["skill", "gabideus_chibata"],
			[FISICO, "atk", 6], [DEFESA, "mhp", 30]],
		[["skill", "gabideus_vendaval"], ["skill", "gabideus_rodopio"], [MOBILIDADE, "agi", 8]],
	],
	"Thauan": [
		[],
		[[FISICO, "atk", 3], [ESPECIAL, "luk", 3],
			[MOBILIDADE, "agi", 3], [SUPORTE, "mdf", 3]],
		[[FISICO, "atk", 4], ["skill", "thauan_tiro_medido"], [ESPECIAL, "luk", 4],
			[MOBILIDADE, "agi", 4], [SUPORTE, "mdf", 4]],
		[[FISICO, "atk", 5], ["skill", "thauan_flecha_dupla"], [ESPECIAL, "luk", 5],
			[MOBILIDADE, "agi", 5], [SUPORTE, "mdf", 5]],
		[[FISICO, "atk", 6], ["skill", "thauan_flecha_farpada"],
			[ESPECIAL, "luk", 6], [MOBILIDADE, "agi", 6]],
		[["skill", "thauan_chuva_de_flechas"], ["skill", "thauan_tiro_de_cobertura"],
			[FISICO, "atk", 8]],
	],
	"Vicent": [
		[],
		[[MAGIA, "mat", 3], [SUPORTE, "mdf", 3], [MAGIA, "mmp", 8], [MOBILIDADE, "agi", 3]],
		[[MAGIA, "mat", 4], ["skill", "vicent_corte_de_mare"], [SUPORTE, "mdf", 4],
			[MAGIA, "mmp", 10], [MOBILIDADE, "agi", 4]],
		[[MAGIA, "mat", 5], ["skill", "vicent_ressaca"], [SUPORTE, "mdf", 5],
			[MAGIA, "mmp", 12], [MOBILIDADE, "agi", 5]],
		[[MAGIA, "mat", 6], ["skill", "vicent_sabre_de_espuma"],
			[SUPORTE, "mdf", 6], [MAGIA, "mmp", 14]],
		[["skill", "vicent_mare_alta"], ["skill", "vicent_vaga_que_leva"], [MAGIA, "mat", 8]],
	],
	"Niwa": [
		[],
		[[MAGIA, "mat", 3], [MAGIA, "mmp", 8], [SUPORTE, "mdf", 3], [DEFESA, "mhp", 18]],
		[[MAGIA, "mat", 4], ["skill", "niwa_lasca"], [MAGIA, "mmp", 10],
			[SUPORTE, "mdf", 4], [DEFESA, "mhp", 22]],
		[[MAGIA, "mat", 5], ["skill", "niwa_geada"], [MAGIA, "mmp", 12],
			[SUPORTE, "mdf", 5], [DEFESA, "mhp", 26]],
		[[MAGIA, "mat", 6], ["skill", "niwa_estilhaco"],
			[MAGIA, "mmp", 14], [SUPORTE, "mdf", 6]],
		[["skill", "niwa_inverno"], ["skill", "niwa_mudez_branca"], [MAGIA, "mat", 8]],
	],
	"Alan": [
		[],
		[[MAGIA, "mat", 3], [MAGIA, "mmp", 8], [FISICO, "atk", 3], [SUPORTE, "mdf", 3]],
		[[MAGIA, "mat", 4], ["skill", "alan_labareda"], [MAGIA, "mmp", 10],
			[FISICO, "atk", 4], [SUPORTE, "mdf", 4]],
		[[MAGIA, "mat", 5], ["skill", "alan_asa_de_brasa"], [MAGIA, "mmp", 12],
			[FISICO, "atk", 5], [SUPORTE, "mdf", 5]],
		[[MAGIA, "mat", 6], ["skill", "alan_bafo"], [MAGIA, "mmp", 14], [FISICO, "atk", 6]],
		[["skill", "alan_forno"], ["skill", "alan_ferro_em_brasa"], [MAGIA, "mat", 8]],
	],
	"Tico": [
		[],
		[[MAGIA, "mat", 3], [SUPORTE, "mdf", 3], [MAGIA, "mmp", 8], [DEFESA, "mhp", 18]],
		[[MAGIA, "mat", 4], ["skill", "tico_lanca_de_luz"], [SUPORTE, "mdf", 4],
			[MAGIA, "mmp", 10], [DEFESA, "mhp", 22]],
		[[MAGIA, "mat", 5], ["skill", "tico_aurora"], [SUPORTE, "mdf", 5],
			[MAGIA, "mmp", 12], [DEFESA, "mhp", 26]],
		[[MAGIA, "mat", 6], ["skill", "tico_mao_que_fecha"],
			[SUPORTE, "mdf", 6], [MAGIA, "mmp", 14]],
		[["skill", "tico_julgamento_claro"], ["skill", "tico_manto_de_manha"],
			[MAGIA, "mat", 8]],
	],
	"MV": [
		[],
		[[SUPORTE, "mdf", 3], [MAGIA, "mmp", 8], [MAGIA, "mat", 3], [DEFESA, "mhp", 18]],
		[[SUPORTE, "mdf", 4], ["skill", "mv_estribilho"], [MAGIA, "mmp", 10],
			[MAGIA, "mat", 4], [DEFESA, "mhp", 22]],
		[[SUPORTE, "mdf", 5], ["skill", "mv_contracanto"], [MAGIA, "mmp", 12],
			[MAGIA, "mat", 5], [DEFESA, "mhp", 26]],
		[[SUPORTE, "mdf", 6], ["skill", "mv_floreio"],
			[MAGIA, "mmp", 14], [MAGIA, "mat", 6]],
		[["skill", "mv_coro_final"], ["skill", "mv_desafinada"], [SUPORTE, "mdf", 8]],
	],
	"Lucca": [
		[],
		[[MAGIA, "mat", 3], [MAGIA, "mmp", 8], [ESPECIAL, "luk", 3], [SUPORTE, "mdf", 3]],
		[[MAGIA, "mat", 4], ["skill", "lucca_pagina_marcada"], [MAGIA, "mmp", 10],
			[ESPECIAL, "luk", 4], [SUPORTE, "mdf", 4]],
		[[MAGIA, "mat", 5], ["skill", "lucca_erro_util"], [MAGIA, "mmp", 12],
			[ESPECIAL, "luk", 5], [SUPORTE, "mdf", 5]],
		[[MAGIA, "mat", 6], ["skill", "lucca_nota_de_rodape"],
			[MAGIA, "mmp", 14], [ESPECIAL, "luk", 6]],
		[["skill", "lucca_ultimo_capitulo"], ["skill", "lucca_indice_remissivo"],
			[MAGIA, "mat", 8]],
	],
}


## A classe vem dos recursos em `data/characters`. Ela manda nos atributos e
## nas passivas da roda; as cinco tecnicas pessoais continuam contando a arma,
## o elemento e a personalidade de cada heroi.
const CLASSE_DO_GRID := {
	"Alan": "Machinista", "Bill": "Sage", "Bradesko": "Aritmético",
	"Gabideus": "Marauder de Retalhação", "Juka": "Ranger", "Kobbin": "Orador",
	"Léo": "Paladino Muralha", "Lu": "Ladino", "Lucca": "Invocador",
	"MV": "Cavaleiro Sagrado", "Niwa": "Samurai", "Reger": "White Mage",
	"Ronin": "Lancer", "Thauan": "Bardo de Suporte", "Tico": "Monge",
	"Vicent": "Dark Knight Ofensivo",
}

const CATEGORIA_DO_GRID := {
	"Alan": "DPS Ranged", "Bill": "Healer", "Bradesko": "DPS Mágico",
	"Gabideus": "Tank", "Juka": "DPS Ranged", "Kobbin": "DPS Ranged",
	"Léo": "Tank", "Lu": "DPS Físico", "Lucca": "DPS Mágico",
	"MV": "DPS Físico", "Niwa": "DPS Físico", "Reger": "Healer",
	"Ronin": "DPS Físico", "Thauan": "Healer", "Tico": "DPS Físico",
	"Vicent": "Tank",
}

## Cada perfil e individual. A passiva e `[efeito real, nome, descricao]`:
## assim o efeito continua testado e a identidade mostrada nao e generica.
const PERFIS_DE_IDENTIDADE := {
	"Alan": {"stats": ["atk", "agi", "luk", "alcance", "mobilidade", "mhp", "def", "mdf"], "passivas": [["projecao", "Mira Calibrada", "Tiros alcançam um passo a mais."], ["cadencia", "Recarga Rápida", "Ferramentas ficam prontas um turno antes."], ["sangue_frio", "Engrenagem Crítica", "Sorte e crítico 15% maiores."]]},
	"Bill": {"stats": ["mdf", "mmp", "mat", "def", "mhp", "alcance", "agi", "luk"], "passivas": [["couraca_batida", "Barreira Noulith", "Guarda 12% maior."], ["reserva_funda", "Éter Preventivo", "Ânima máxima 15% maior."], ["economia", "Diagnóstico Preciso", "Proteções custam 20% menos MP."]]},
	"Bradesko": {"stats": ["mat", "mmp", "luk", "mdf", "alcance", "agi", "mhp", "def"], "passivas": [["foco_aceso", "Fórmula Exata", "Arcano 12% maior."], ["economia", "MP Divisível", "Cálculos custam 20% menos MP."], ["projecao", "Alcance Calculado", "Fórmulas alcançam um passo a mais."]]},
	"Gabideus": {"stats": ["def", "mhp", "atk", "mdf", "luk", "agi", "mmp", "mobilidade"], "passivas": [["couraca_batida", "Retalhação", "Guarda 12% maior para sobreviver ao revide."], ["folego_longo", "Carne de Aço", "Vigor máximo 12% maior."], ["cadencia", "Contra-ataque Pronto", "Retaliações ficam prontas um turno antes."]]},
	"Juka": {"stats": ["atk", "agi", "luk", "alcance", "mobilidade", "mhp", "def", "mdf"], "passivas": [["projecao", "Olho de Águia", "Disparos alcançam um passo a mais."], ["sangue_frio", "Ponto Fraco", "Sorte e crítico 15% maiores."], ["cadencia", "Passo do Caçador", "Técnicas ficam prontas um turno antes."]]},
	"Kobbin": {"stats": ["luk", "agi", "mdf", "alcance", "mmp", "mat", "mhp", "def"], "passivas": [["projecao", "Voz que Alcança", "Discursos alcançam um passo a mais."], ["economia", "Fôlego de Tribuna", "Falas custam 20% menos MP."], ["sangue_frio", "Palavra Certeira", "Sorte e crítico 15% maiores."]]},
	"Léo": {"stats": ["def", "mhp", "mdf", "mat", "atk", "mmp", "luk", "agi"], "passivas": [["couraca_batida", "Muralha Sagrada", "Guarda 12% maior."], ["folego_longo", "Juramento Inabalável", "Vigor máximo 12% maior."], ["reserva_funda", "Graça de Reserva", "Ânima máxima 15% maior."]]},
	"Lu": {"stats": ["agi", "luk", "atk", "mobilidade", "alcance", "mhp", "def", "mdf"], "passivas": [["sangue_frio", "Ataque Furtivo", "Sorte e crítico 15% maiores."], ["cadencia", "Mãos Ligeiras", "Técnicas ficam prontas um turno antes."], ["projecao", "Alcance de Ladino", "Truques alcançam um passo a mais."]]},
	"Lucca": {"stats": ["mat", "mmp", "mdf", "alcance", "luk", "mhp", "agi", "def"], "passivas": [["reserva_funda", "Pacto Profundo", "Ânima máxima 15% maior."], ["projecao", "Vínculo Distante", "Invocações alcançam um passo a mais."], ["foco_aceso", "Avatar Desperto", "Arcano 12% maior."]]},
	"MV": {"stats": ["atk", "mdf", "mhp", "mat", "def", "luk", "agi", "mmp"], "passivas": [["folego_longo", "Voto Sagrado", "Vigor máximo 12% maior."], ["couraca_batida", "Armadura Consagrada", "Guarda 12% maior."], ["cadencia", "Sentença Rápida", "Golpes sagrados ficam prontos um turno antes."]]},
	"Niwa": {"stats": ["atk", "luk", "agi", "def", "mhp", "mdf", "mobilidade", "mmp"], "passivas": [["sangue_frio", "Iaijutsu", "Sorte e crítico 15% maiores."], ["cadencia", "Zanshin", "Técnicas ficam prontas um turno antes."], ["folego_longo", "Espírito Bushido", "Vigor máximo 12% maior."]]},
	"Reger": {"stats": ["mat", "mmp", "mdf", "alcance", "mhp", "luk", "agi", "def"], "passivas": [["reserva_funda", "Fonte Branca", "Ânima máxima 15% maior."], ["economia", "Cura Eficiente", "Curas custam 20% menos MP."], ["projecao", "Milagre Distante", "Curas alcançam um passo a mais."]]},
	"Ronin": {"stats": ["atk", "mhp", "agi", "alcance", "def", "luk", "mobilidade", "mdf"], "passivas": [["projecao", "Haste Longa", "Saltos e estocadas alcançam um passo a mais."], ["cadencia", "Impulso Dracônico", "Técnicas ficam prontas um turno antes."], ["folego_longo", "Pernas de Aço", "Vigor máximo 12% maior."]]},
	"Thauan": {"stats": ["mdf", "luk", "agi", "mmp", "alcance", "mat", "mhp", "mobilidade"], "passivas": [["projecao", "Palco Amplo", "Canções alcançam um passo a mais."], ["cadencia", "Ritmo Acelerado", "Canções ficam prontas um turno antes."], ["economia", "Refrão Econômico", "Canções custam 20% menos MP."]]},
	"Tico": {"stats": ["atk", "agi", "mhp", "luk", "def", "mobilidade", "mdf", "mmp"], "passivas": [["cadencia", "Formas Encadeadas", "Técnicas ficam prontas um turno antes."], ["sangue_frio", "Chakra Preciso", "Sorte e crítico 15% maiores."], ["folego_longo", "Corpo Temperado", "Vigor máximo 12% maior."]]},
	"Vicent": {"stats": ["def", "mhp", "atk", "mdf", "mat", "mmp", "luk", "agi"], "passivas": [["couraca_batida", "Armadura Abissal", "Guarda 12% maior."], ["folego_longo", "Sangue Sombrio", "Vigor máximo 12% maior."], ["foco_aceso", "Poder das Trevas", "Arcano 12% maior."]]},
}

## Dezesseis assinaturas geometricas. Nao sao skins da mesma circunferencia:
## numero de lobos, torcao por anel, proporcao e cisalhamento mudam o contorno
## e tambem o caminho visual das arestas.
const FORMATOS_DE_GRID := {
	"Kobbin": {"nome": "Bastiao", "lobos": 3, "amp": 0.10, "torcao": 0.02,
		"rot": 0.00, "sx": 0.92, "sy": 1.12, "cis": 0.00, "fase": 0.0},
	"Juka": {"nome": "Mira de Cerco", "lobos": 4, "amp": 0.13, "torcao": 0.16,
		"rot": 0.35, "sx": 1.08, "sy": 0.94, "cis": 0.00, "fase": 0.4},
	"Ronin": {"nome": "Lamina Vertical", "lobos": 2, "amp": 0.08, "torcao": 0.05,
		"rot": 0.00, "sx": 0.72, "sy": 1.28, "cis": 0.08, "fase": 1.2},
	"Lu": {"nome": "Ponta de Lanca", "lobos": 3, "amp": 0.17, "torcao": -0.08,
		"rot": 0.00, "sx": 0.82, "sy": 1.20, "cis": -0.12, "fase": 1.57},
	"Bill": {"nome": "Meia-Lua", "lobos": 1, "amp": 0.16, "torcao": 0.13,
		"rot": 0.85, "sx": 1.04, "sy": 0.94, "cis": 0.18, "fase": 0.0},
	"Bradesko": {"nome": "Labareda", "lobos": 5, "amp": 0.15, "torcao": 0.20,
		"rot": 0.15, "sx": 0.92, "sy": 1.08, "cis": 0.10, "fase": 0.7},
	"Léo": {"nome": "Foice Sombria", "lobos": 1, "amp": 0.20, "torcao": -0.18,
		"rot": -0.65, "sx": 1.12, "sy": 0.90, "cis": -0.22, "fase": 1.8},
	"Reger": {"nome": "Adagas Gemeas", "lobos": 2, "amp": 0.18, "torcao": 0.24,
		"rot": 0.75, "sx": 0.82, "sy": 1.14, "cis": 0.00, "fase": 0.2},
	"Gabideus": {"nome": "Espiral do Chicote", "lobos": 3, "amp": 0.12, "torcao": 0.34,
		"rot": -0.20, "sx": 1.05, "sy": 0.98, "cis": 0.14, "fase": 2.1},
	"Thauan": {"nome": "Acorde", "lobos": 6, "amp": 0.10, "torcao": -0.11,
		"rot": 0.52, "sx": 1.16, "sy": 0.86, "cis": 0.00, "fase": 0.3},
	"Vicent": {"nome": "Mare", "lobos": 3, "amp": 0.14, "torcao": -0.27,
		"rot": 1.05, "sx": 1.18, "sy": 0.86, "cis": -0.10, "fase": 1.0},
	"Alan": {"nome": "Tambor de Revolver", "lobos": 6, "amp": 0.15, "torcao": 0.10,
		"rot": 0.00, "sx": 1.00, "sy": 1.00, "cis": 0.00, "fase": 0.0},
	"Tico": {"nome": "Aurora", "lobos": 7, "amp": 0.10, "torcao": 0.19,
		"rot": -0.25, "sx": 1.02, "sy": 1.06, "cis": 0.00, "fase": 1.4},
	"MV": {"nome": "Constelacao", "lobos": 5, "amp": 0.12, "torcao": -0.31,
		"rot": 0.42, "sx": 0.95, "sy": 1.08, "cis": 0.16, "fase": 2.4},
	"Niwa": {"nome": "Floco de Gelo", "lobos": 6, "amp": 0.18, "torcao": 0.00,
		"rot": 0.00, "sx": 1.00, "sy": 1.00, "cis": 0.00, "fase": 1.57},
	"Lucca": {"nome": "Grimorio", "lobos": 4, "amp": 0.08, "torcao": -0.05,
		"rot": 0.78, "sx": 1.16, "sy": 0.90, "cis": 0.00, "fase": 0.0},
}


static func classe_do_grid(quem: String) -> String:
	return String(CLASSE_DO_GRID.get(quem, "Aventureiro"))


static func categoria_do_grid(quem: String) -> String:
	return String(CATEGORIA_DO_GRID.get(quem, ""))


static func nome_do_formato(quem: String) -> String:
	var perfil: Dictionary = FORMATOS_DE_GRID.get(quem, {})
	return String(perfil.get("nome", "Roda"))

static func aneis_do_grid(quem: String) -> Array:
	return ARVORE_ANEIS_BILL if quem == "Bill" else ARVORE_ANEIS

static func custo_do_anel(quem: String, anel: int) -> int:
	var tabela: Array = CUSTO_POR_ANEL_BILL if quem == "Bill" else CUSTO_POR_ANEL
	return int(tabela[anel]) if anel >= 0 and anel < tabela.size() else int(tabela[-1])


static func posicao_pessoal(quem: String, anel: int, indice: int, quantidade: int) -> Vector2:
	var perfil: Dictionary = FORMATOS_DE_GRID.get(quem, {})
	var a := TAU * float(indice) / float(quantidade)
	a += float(perfil.get("rot", 0.0)) + float(perfil.get("torcao", 0.0)) * float(anel)
	var onda := sin(float(perfil.get("lobos", 0)) * a + float(perfil.get("fase", 0.0)))
	var raio := RAIO_ANEL * float(anel) * (1.0 + float(perfil.get("amp", 0.0)) * onda)
	var p := Vector2(sin(a) * float(perfil.get("sx", 1.0)),
		-cos(a) * float(perfil.get("sy", 1.0))) * raio
	p.x += p.y * float(perfil.get("cis", 0.0))
	return p


## Monta os 32 nos ao redor da Semente. As cinco tecnicas pessoais sao
## reaproveitadas em aneis progressivamente mais fundos; todo o restante vem
## do perfil da classe, sem repetir o mesmo atributo dentro de um anel.
static func conteudo_pessoal(quem: String, anel: int) -> Array:
	var aneis: Array = aneis_do_grid(quem)
	if not ARVORES.has(quem) or anel <= 0 or anel >= aneis.size():
		return []
	if quem == "Bill":
		var lista: Array = []
		var inicio := (anel - 1) * 12
		for i in range(12):
			var k := inicio + i
			if k < SAGE_HABILIDADES_BILL.size() and i % 2 == 0:
				lista.append(["skill", "bill_sage_%s" % String(SAGE_HABILIDADES_BILL[k][0])])
			else:
				var stat: String = String(["mdf", "mmp", "def", "mhp", "mat", "luk"][i % 6])
				lista.append([_tipo_do_atributo(stat), stat, _valor_do_atributo(stat, anel)])
		return lista
	var perfil: Dictionary = PERFIS_DE_IDENTIDADE[quem]
	var habilidades: Array = []
	for antigo_anel: Array in ARVORES[quem]:
		for spec: Array in antigo_anel:
			if spec.size() >= 2 and String(spec[0]) == "skill":
				habilidades.append(spec.duplicate(true))

	var saida: Array = []
	var indice_habilidade := anel - 2
	if indice_habilidade >= 0 and indice_habilidade < habilidades.size():
		saida.append(habilidades[indice_habilidade])
	if anel >= 4:
		var passivas: Array = perfil["passivas"]
		var passiva: Array = passivas[anel - 4]
		saida.append(["passiva", passiva[0], passiva[1], passiva[2]])

	var usados := {}
	var prioridades: Array = perfil["stats"]
	var cursor := (anel - 1) * 2
	while saida.size() < int(ARVORE_ANEIS[anel]):
		var stat := String(prioridades[cursor % prioridades.size()])
		cursor += 1
		if usados.has(stat):
			continue
		usados[stat] = true
		saida.append([_tipo_do_atributo(stat), stat, _valor_do_atributo(stat, anel)])
	return saida


static func _tipo_do_atributo(stat: String) -> String:
	if stat in ["atk", "luk"]:
		return FISICO if stat == "atk" else ESPECIAL
	if stat in ["mat", "mmp"]:
		return MAGIA
	if stat in ["mhp", "def"]:
		return DEFESA
	if stat in ["agi", "mobilidade", "alcance"]:
		return MOBILIDADE
	return SUPORTE


static func _valor_do_atributo(stat: String, anel: int) -> int:
	if stat == "mhp":
		return 14 + anel * 6
	if stat == "mmp":
		return 5 + anel * 3
	if stat in ["mobilidade", "alcance"]:
		return 1
	return 2 + anel


static func tem_grid_pessoal(quem: String) -> bool:
	return PERSONAGENS_COM_GRID.has(quem) and ARVORES.has(quem)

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
