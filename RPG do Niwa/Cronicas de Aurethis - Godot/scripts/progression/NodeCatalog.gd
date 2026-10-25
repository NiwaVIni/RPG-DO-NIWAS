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
		"id": "leo_corte_faminto", "nome": "Estocada de Freio", "tipo_no": FISICO,
		"descricao": "Nao e para ferir, e para parar: a ponta entra na coxa de quem vinha correndo e o passo seguinte dele encolhe.",
		"custo_mp": 9.0, "alcance_min": 1, "alcance_max": 1,
		"forma": "unico", "tamanho": 1, "alvo": "inimigo", "tipo": "fisico",
		"poder": 1.32, "recarga": 1, "elemento": Elements.LUZ,
		"fx": "eco", "cor": Color(0.62, 0.34, 0.62),
	},
	## ATENÇÃO: esta ficha é SOBREPOSTA. `AJUSTES_DE_IDENTIDADE` tem uma segunda
	## definição de `leo_sangria`, e é ela que vale em jogo — `habilidade_do_grid`
	## faz `base.merge(AJUSTES_DE_IDENTIDADE, true)`. A de lá tem alcance 2-4,
	## poder 0.90, elemento Luz e **`provoca: 2`**; esta aqui tem alcance 1-1,
	## poder 1.42 e condição veneno, e **nada disto chega ao campo**.
	##
	## O aviso existe porque a ausência de aviso já enganou: em 10/10/2026 eu
	## afirmei ao Diretor que nenhum herói concedia provocação depois de ler só
	## esta definição. A linha parece completa, e é isso que engana — quem lê daqui
	## não tem sinal de que existe uma segunda palavra sobre o mesmo id.
	"leo_sangria": {
		"id": "leo_sangria", "nome": "Lâmina Arremessada", "tipo_no": FISICO,
		"descricao": "A unica coisa que ele alcanca longe. Solta a lamina, ela vai, e volta para a mao.",
		"custo_mp": 15.0, "alcance_min": 1, "alcance_max": 1,
		"forma": "unico", "tamanho": 1, "alvo": "inimigo", "tipo": "fisico",
		"poder": 1.42, "recarga": 2, "elemento": Elements.LUZ,
		"fx": "eco", "cor": Color(0.72, 0.28, 0.48),
		"condicao": "veneno",
	},
	"leo_ceifa": {
		"id": "leo_ceifa", "nome": "Clemência", "tipo_no": ESPECIAL,
		"descricao": "O tanque que cura, que e o que separa o paladino de todo o resto da linha de frente.",
		"custo_mp": 26.0, "alcance_min": 1, "alcance_max": 2,
		"forma": "cruz", "tamanho": 1, "alvo": "tile", "tipo": "fisico",
		"poder": 1.62, "recarga": 4, "elemento": Elements.LUZ,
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
		"poder": 1.36, "recarga": 1, "elemento": Elements.FISICO,
		"fx": "chama", "cor": Color(1.0, 0.66, 0.30),
		"condicao": "queimadura",
	},
	"alan_asa_de_brasa": {
		"id": "alan_asa_de_brasa", "nome": "Linha Incendiária", "tipo_no": MAGIA,
		"descricao": "Dispara baixo e deixa a trilha quente riscar o campo.",
		"custo_mp": 16.0, "alcance_min": 2, "alcance_max": 4,
		"forma": "linha", "tamanho": 2, "alvo": "tile", "tipo": "magico",
		"poder": 1.44, "recarga": 2, "elemento": Elements.FISICO,
		"fx": "chama", "cor": Color(0.98, 0.52, 0.24),
		"condicao": "queimadura",
	},
	"alan_forno": {
		"id": "alan_forno", "nome": "Barragem de Calor", "tipo_no": ESPECIAL,
		"descricao": "Trava a mira e descarrega munição quente até o ar ondular.",
		"custo_mp": 26.0, "alcance_min": 2, "alcance_max": 4,
		"forma": "losango", "tamanho": 1, "alvo": "tile", "tipo": "magico",
		"poder": 1.62, "recarga": 4, "elemento": Elements.FISICO,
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

	## Léo — a espada clara
	"leo_fio_de_luto": {
		"id": "leo_fio_de_luto", "nome": "Manto do Juramento", "tipo_no": FISICO,
		"descricao": "Ergue a lamina e a luz abre em volta: todo mundo que estava atras dele amanhece coberto.",
		"custo_mp": 15.0, "alcance_min": 1, "alcance_max": 1,
		"forma": "unico", "tamanho": 1, "alvo": "inimigo", "tipo": "fisico",
		"poder": 1.40, "recarga": 2, "elemento": Elements.LUZ,
		"fx": "arco", "cor": Color(0.56, 0.44, 0.66),
		"condicao": "fragilidade",
	},
	"leo_lamina_muda": {
		"id": "leo_lamina_muda", "nome": "Lâmina Perfurante", "tipo_no": FISICO,
		"descricao": "Entra e torce antes de sair. O corte nao fecha sozinho.",
		"custo_mp": 20.0, "alcance_min": 1, "alcance_max": 1,
		"forma": "unico", "tamanho": 1, "alvo": "inimigo", "tipo": "fisico",
		"poder": 1.50, "recarga": 3, "elemento": Elements.LUZ,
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
		"poder": 1.10, "recarga": 2, "elemento": Elements.FISICO,
		"fx": "chama", "cor": Color(1.00, 0.72, 0.40),
		"condicao": "queimadura",
	},
	"alan_ferro_em_brasa": {
		"id": "alan_ferro_em_brasa", "nome": "Projétil Incandescente", "tipo_no": MAGIA,
		"descricao": "A bala sai branca de calor e enfraquece a guarda do alvo.",
		"custo_mp": 24.0, "alcance_min": 2, "alcance_max": 4,
		"forma": "unico", "tamanho": 1, "alvo": "inimigo", "tipo": "magico",
		"poder": 1.55, "recarga": 3, "elemento": Elements.FISICO,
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
	## As duas ultimas protecoes do Bill, que moram no anel 7 dele. Entram aqui
	## na base porque `AJUSTES_DE_IDENTIDADE` e camada de correcao, e nao lugar
	## de tecnica que nunca existiu embaixo.
	"bill_crescente_dobrado": {
		"id": "bill_crescente_dobrado", "nome": "Crescente Dobrado", "tipo_no": DEFESA,
		"descricao": "A lamina passa duas vezes no mesmo arco e deixa duas cascas de guarda, uma sob a outra.",
		"custo_mp": 24.0, "alcance_min": 1, "alcance_max": 3,
		"forma": "unico", "tamanho": 1, "alvo": "aliado", "tipo": "cura",
		"poder": 0.75, "recarga": 4, "elemento": Elements.FISICO,
		"fx": "cura", "cor": Color(0.82, 0.90, 0.86), "condicao": "guarda",
	},
	"bill_lua_nova": {
		"id": "bill_lua_nova", "nome": "Anteparo de Lua Nova", "tipo_no": DEFESA,
		"descricao": "O gume some no escuro e a formacao inteira amanhece coberta.",
		"custo_mp": 30.0, "alcance_min": 0, "alcance_max": 3,
		"forma": "cruz", "tamanho": 2, "alvo": "tile", "tipo": "cura",
		"poder": 0.95, "recarga": 5, "elemento": Elements.FISICO,
		"fx": "cura", "cor": Color(0.74, 0.84, 0.92), "condicao": "guarda",
	},
	"lucca_indice_remissivo": {
		"id": "lucca_indice_remissivo", "nome": "Cânone de Luz", "tipo_no": SUPORTE,
		"descricao": "Uma passagem leva à outra até que toda a formação seja abençoada.",
		"custo_mp": 26.0, "alcance_min": 1, "alcance_max": 4,
		"forma": "cruz", "tamanho": 1, "alvo": "tile", "tipo": "cura",
		"poder": 0.90, "recarga": 3, "elemento": Elements.LUZ,
		"fx": "cura", "cor": Color(0.78, 0.86, 1.00), "condicao": "bencao",
	},

	## --- As ONZE invocacoes novas do Lucca -----------------------------------
	##
	## O cliente pediu em 12/09/2026 a lista INTEIRA do Summoner de Tactics, com
	## os nomes dela, e que cada esper deixasse um efeito. Cinco das dezesseis ja
	## moravam aqui com outro nome e viraram Ifrit, Sylph, Fada, Golem e Aion;
	## estas onze sao as que faltavam.
	##
	## A regra que decide os numeros e a da fonte: alcance 4 para todas, area de
	## losango 1 para as de "efeito 3" e losango 2 para as de "efeito 4", e o
	## preco em anima sobe junto com o poder. As DEZ condicoes do jogo saem uma
	## por invocacao — tres boas nas que miram aliado, sete ruins nas que miram
	## inimigo — e as seis restantes nao levam condicao nenhuma de proposito:
	## sao as de poder puro, e dar efeito a todas apagaria a diferenca entre
	## escolher o esper certo e escolher o mais caro.
	##
	## TRES NOMES NAO SAO OS DA FONTE, e a diferenca entre eles e o resto da
	## lista e a que decide a ADR-002. Ifrit, Shiva, Titan, Golem, Carbunculo,
	## Bahamut, Odin, Leviata, Salamandra, Sylph, Fada, Lich e Ciclope sao
	## mitologia e folclore de dominio publico — ninguem e dono deles. Moogle,
	## Ramuh e Zodiark sao invencao da Square, e so esses tres eram risco de
	## publicacao. O cliente autorizou a troca em 12/09/2026:
	##
	##   Moogle  -> Duende  (o pequeno que ajuda a casa, do folclore iberico)
	##   Ramuh   -> Perun   (o deus eslavo do trovao, velho e de cajado)
	##   Zodiark -> Aion    (a divindade greco-romana do tempo sem fim, que a
	##                       arte antiga desenha DENTRO da roda do zodiaco — e
	##                       "Zodiac" era justamente o nome dela no PS1)
	##
	## Os papeis ficaram identicos: quem trocou de nome nao trocou de numero.
	"lucca_chamado_duende": {
		"id": "lucca_chamado_duende", "nome": "Duende", "tipo_no": SUPORTE,
		"descricao": "Um duende atravessa a linha aliada soprando po de cristal.",
		"custo_mp": 8.0, "alcance_min": 1, "alcance_max": 4,
		"forma": "cruz", "tamanho": 1, "alvo": "tile", "tipo": "cura",
		"poder": 0.45, "recarga": 1, "elemento": Elements.LUZ,
		"fx": "cura", "cor": Color(0.96, 0.88, 0.72), "condicao": "bencao",
	},
	"lucca_chamado_shiva": {
		"id": "lucca_chamado_shiva", "nome": "Morana", "tipo_no": MAGIA,
		"descricao": "Poeira de Diamante: o ar congela antes de tocar o chao.",
		"custo_mp": 16.0, "alcance_min": 2, "alcance_max": 4,
		"forma": "losango", "tamanho": 1, "alvo": "tile", "tipo": "magico",
		"poder": 1.05, "recarga": 2, "elemento": Elements.GELO,
		"fx": "gelo", "cor": Color(0.66, 0.88, 0.98), "condicao": "pes_de_gelo",
	},
	"lucca_chamado_perun": {
		"id": "lucca_chamado_perun", "nome": "Perun", "tipo_no": MAGIA,
		"descricao": "Raio do Julgamento: o clarao vem antes do trovao.",
		"custo_mp": 16.0, "alcance_min": 2, "alcance_max": 4,
		"forma": "losango", "tamanho": 1, "alvo": "tile", "tipo": "magico",
		"poder": 1.05, "recarga": 2, "elemento": Elements.ECO,
		"fx": "eco", "cor": Color(0.86, 0.84, 0.52), "condicao": "cegueira",
	},
	"lucca_chamado_titan": {
		"id": "lucca_chamado_titan", "nome": "Titan", "tipo_no": MAGIA,
		"descricao": "Ira de Gaia: o punho arrebenta o chao sob os pes do inimigo.",
		"custo_mp": 20.0, "alcance_min": 2, "alcance_max": 4,
		"forma": "losango", "tamanho": 1, "alvo": "tile", "tipo": "magico",
		"poder": 1.15, "recarga": 3, "elemento": Elements.TERRA,
		"fx": "terra", "cor": Color(0.78, 0.64, 0.42), "condicao": "fragilidade",
	},
	"lucca_chamado_carbunculo": {
		"id": "lucca_chamado_carbunculo", "nome": "Carbunculo", "tipo_no": SUPORTE,
		"descricao": "Luz de Rubi: a joia acende e o arcano dos aliados pesa mais.",
		"custo_mp": 20.0, "alcance_min": 0, "alcance_max": 4,
		"forma": "cruz", "tamanho": 1, "alvo": "tile", "tipo": "cura",
		"poder": 0.30, "recarga": 3, "elemento": Elements.LUZ,
		"fx": "cura", "cor": Color(0.92, 0.52, 0.62), "condicao": "foco",
	},
	"lucca_chamado_lich": {
		"id": "lucca_chamado_lich", "nome": "Lich", "tipo_no": MAGIA,
		"descricao": "Trevas Descendentes: o que desce nao e golpe, e apodrecimento.",
		"custo_mp": 26.0, "alcance_min": 2, "alcance_max": 4,
		"forma": "losango", "tamanho": 1, "alvo": "tile", "tipo": "magico",
		"poder": 1.20, "recarga": 3, "elemento": Elements.SOMBRA,
		"fx": "eco", "cor": Color(0.52, 0.46, 0.62), "condicao": "veneno",
	},
	"lucca_chamado_salamandra": {
		"id": "lucca_chamado_salamandra", "nome": "Salamandra", "tipo_no": MAGIA,
		"descricao": "Fogo Draconico: a chama mais bruta que o pacto tem.",
		"custo_mp": 28.0, "alcance_min": 2, "alcance_max": 4,
		"forma": "losango", "tamanho": 1, "alvo": "tile", "tipo": "magico",
		"poder": 1.45, "recarga": 3, "elemento": Elements.BRASA,
		"fx": "chama", "cor": Color(0.98, 0.46, 0.28),
	},
	"lucca_chamado_leviata": {
		"id": "lucca_chamado_leviata", "nome": "Leviata", "tipo_no": MAGIA,
		"descricao": "Maremoto: a onda cobre a maior area do jogo.",
		"custo_mp": 32.0, "alcance_min": 2, "alcance_max": 4,
		"forma": "losango", "tamanho": 2, "alvo": "tile", "tipo": "magico",
		"poder": 1.25, "recarga": 4, "elemento": Elements.GELO,
		"fx": "gelo", "cor": Color(0.42, 0.72, 0.92), "condicao": "lentidao",
	},
	"lucca_chamado_odin": {
		"id": "lucca_chamado_odin", "nome": "Wotan", "tipo_no": MAGIA,
		"descricao": "Zantetsuken: uma lamina so, do ceu ao chao.",
		"custo_mp": 34.0, "alcance_min": 2, "alcance_max": 4,
		"forma": "losango", "tamanho": 2, "alvo": "tile", "tipo": "magico",
		"poder": 1.55, "recarga": 4, "elemento": Elements.FISICO,
		## FISICO aqui quer dizer NEUTRO: Zantetsuken nao tem elemento na fonte.
		## O `fx` pega emprestado o da terra porque a lamina desce ate o chao, e
		## porque `BattleFX` so desenha seis sabores — inventar um setimo por
		## causa de uma invocacao seria acabamento virando regra.
		"fx": "terra", "cor": Color(0.72, 0.74, 0.80),
	},
	"lucca_chamado_bahamut": {
		"id": "lucca_chamado_bahamut", "nome": "Ladon", "tipo_no": ESPECIAL,
		"descricao": "Megaflare: o sopro do dragao nao pertence a elemento nenhum.",
		"custo_mp": 40.0, "alcance_min": 2, "alcance_max": 4,
		"forma": "losango", "tamanho": 2, "alvo": "tile", "tipo": "magico",
		"poder": 1.75, "recarga": 5, "elemento": Elements.FISICO,
		"fx": "chama", "cor": Color(0.86, 0.72, 0.98),
	},
	"lucca_chamado_ciclope": {
		"id": "lucca_chamado_ciclope", "nome": "Ciclope", "tipo_no": ESPECIAL,
		"descricao": "Pavor Final: area menor e golpe mais pesado.",
		"custo_mp": 38.0, "alcance_min": 2, "alcance_max": 4,
		"forma": "losango", "tamanho": 1, "alvo": "tile", "tipo": "magico",
		"poder": 1.70, "recarga": 4, "elemento": Elements.TERRA,
		"fx": "terra", "cor": Color(0.66, 0.56, 0.44),
	},

}


## Nomes e funcoes definitivos das tecnicas pessoais. Os ids antigos ficam
## intactos para saves; este bloco corrige o que o jogador ve e o que a tecnica
## faz em combate conforme a identidade oficial dos dezesseis.
##
## Vale para a GRAFIA tambem, e por isso os ids do Bradesko sao `bradesco_*`
## com C enquanto o nome dele se escreve com K. Ja foi levantado como
## inconsistencia em 11/09/2026 e a decisao foi deixar como esta: id de no e
## chave de SAVE, e `CharacterProgress` descarta em silencio o no cujo id sumiu.
## Renomear os cinco ids apagaria as cinco tecnicas dele de todo save existente
## sem uma linha de erro. O arquivo da ficha foi renomeado para `Bradesko.tres`,
## porque esse ninguem carrega por caminho — o diretorio e varrido.
const AJUSTES_DE_IDENTIDADE := {
	## Alan — Machinista. A fonte põe o machinista como dano FÍSICO à distância,
	## de arma de fogo e ferramenta; a ficha dele já dizia "Físico/Veneno". As
	## cinco estavam como `magico` de elemento Brasa, contra as duas coisas —
	## viraram físicas, e o veneno da ficha passou a existir na roda.
	##
	## O medidor de calor da fonte não tem par no motor, e não foi inventado um:
	## o lugar dele na identidade já está ocupado pelo traço Rapina, que devolve
	## 12% do dano em MP. Por isso o anel 2 é a única técnica de recarga zero do
	## elenco — é o tiro repetido da fonte traduzido para turno, e é o que gira
	## o traço. O anel 6 é escolha de verdade: área que sangra ao longo dos
	## turnos contra um alvo e um número grande. O poder da área caiu de 1,62
	## para 1,45 porque ela passou a queimar também.
	"alan_labareda": {"nome": "Tiro em Cadência", "descricao": "Um disparo seco e rápido, o primeiro da sequência da oficina. Barato e sem recarga: é o tiro que abre o turno.", "tipo_no": FISICO, "tipo": "fisico", "alvo": "inimigo", "forma": "unico", "tamanho": 1, "alcance_min": 2, "alcance_max": 4, "custo_mp": 8.0, "poder": 1.20, "recarga": 0, "elemento": Elements.FISICO, "condicao": ""},
	"alan_asa_de_brasa": {"nome": "Broca de Ar", "descricao": "A broca gira presa ao cano e fura a placa de uma vez. Dano puro e pesado, sem truque nenhum.", "tipo_no": FISICO, "tipo": "fisico", "alvo": "inimigo", "forma": "unico", "tamanho": 1, "alcance_min": 2, "alcance_max": 3, "custo_mp": 16.0, "poder": 1.55, "recarga": 2, "elemento": Elements.FISICO, "condicao": ""},
	"alan_bafo": {"nome": "Dispersor Tóxico", "descricao": "Um leque de carga suja que fica no ar e entra por onde der.", "tipo_no": FISICO, "tipo": "fisico", "alvo": "tile", "forma": "cruz", "tamanho": 1, "alcance_min": 1, "alcance_max": 3, "custo_mp": 17.0, "poder": 1.05, "recarga": 2, "elemento": Elements.FISICO, "condicao": "veneno"},
"alan_forno": {"nome": "Fogo Cruzado", "descricao": "Marca a área e despeja a câmara inteira até o ar ondular.", "tipo_no": ESPECIAL, "tipo": "fisico", "alvo": "tile", "forma": "losango", "tamanho": 1, "alcance_min": 2, "alcance_max": 4, "custo_mp": 26.0, "poder": 1.45, "recarga": 4, "elemento": Elements.FISICO, "condicao": "queimadura"},

	"alan_ferro_em_brasa": {"nome": "Bala Calibrada", "descricao": "Um tiro só, medido com calma, do lugar mais longe que ele alcança.", "tipo_no": FISICO, "tipo": "fisico", "alvo": "inimigo", "forma": "unico", "tamanho": 1, "alcance_min": 2, "alcance_max": 5, "custo_mp": 22.0, "poder": 1.70, "recarga": 3, "elemento": Elements.FISICO, "condicao": ""},

	## Bill — Sage, e a metade da classe que a fonte chama de anteparo. As cinco
	## de baixo estavam com o nome literal das acoes do Sage de Final Fantasy
	## XIV, o que a ADR-002 proibe; o papel fica, o nome sai.
	##
	## SEIS das sete sao protecao e UMA e ataque, por decisao do cliente. O
	## ataque nao e enfeite: e ele que faz o vinculo do anel 2 valer alguma
	## coisa, porque o vinculo so rende quando o Bill acerta alguem. Fora da
	## roda ele ainda tem a assinatura (Corte de Passagem), entao nao fica sem
	## resposta com uma tecnica ofensiva so.
	##
	## NENHUMA CHEGA A 1,0, e isso e regra com teste: `CURA_DE_VERDADE` e 1,0 e
	## o Bill nao esta em `Identidades.CURANDEIROS`. O teto de um anteparo dele
	## e 0,95 — que e onde o remate para, de proposito. A instrucao do cliente
	## ("cura vira escudo") e a regra que ja estava no codigo dao no mesmo
	## numero, e e por isso que o Bill nunca vira um segundo Reger.
	##
	## Todas saem da ESPADA CURVA, que e a arma da identidade dele: o anteparo
	## do Bill nao e magia de luz, e o gume passando na frente de quem ele
	## protege. Dai o conjunto de luas.
	"bill_meia_lua": {"nome": "Meia-Lua de Guarda", "descricao": "Risca uma meia-lua na frente de um aliado e deixa a marca acesa: enquanto ela durar, todo golpe que o Bill acertar vira guarda em quem foi marcado.", "tipo_no": SUPORTE, "alcance_min": 1, "alcance_max": 3, "forma": "unico", "tamanho": 1, "alvo": "aliado", "tipo": "apoio", "poder": 0.0, "custo_mp": 8.0, "recarga": 1, "elemento": Elements.FISICO, "fx": "escudo", "condicao": "guarda"},
	"bill_fio_torto": {"nome": "Fio Torto", "descricao": "Um corte de esguelha que nao fere ninguem: para no ar e endurece diante de um aliado.", "tipo_no": DEFESA, "alcance_min": 1, "alcance_max": 3, "forma": "unico", "tamanho": 1, "alvo": "aliado", "tipo": "apoio", "poder": 0.0, "custo_mp": 16.0, "recarga": 2, "elemento": Elements.FISICO, "fx": "escudo", "condicao": "guarda"},
	"bill_repique": {"nome": "Repique", "descricao": "A lamina bate de chapa e volta pelo mesmo caminho. E o unico ataque da roda dele, e e o que acende a marca da Meia-Lua.", "tipo_no": FISICO, "alcance_min": 1, "alcance_max": 2, "forma": "unico", "tamanho": 1, "alvo": "inimigo", "tipo": "fisico", "poder": 1.30, "custo_mp": 12.0, "recarga": 1, "elemento": Elements.FISICO, "condicao": ""},
	## As duas do anel 7 nascem ja certas la embaixo, em `HABILIDADES`. Ainda
	## assim passam por aqui: ha teste que cobra que TODA tecnica da roda tenha
	## linha na identidade oficial, e e essa linha que alguem le para saber o
	## que a tecnica e sem descer ate a tabela base.
	"bill_crescente_dobrado": {"nome": "Crescente Dobrado", "descricao": "A lamina passa duas vezes no mesmo arco e deixa duas cascas de guarda, uma sob a outra. E a protecao mais forte que ele poe em uma pessoa so.", "tipo": "apoio", "fx": "escudo"},
	"bill_lua_nova": {"nome": "Anteparo de Lua Nova", "descricao": "O gume some no escuro e a formacao inteira amanhece coberta. E o maior anteparo do jogo, e nao fecha ferida nenhuma: cura e do Reger.", "tipo": "apoio", "fx": "escudo"},

	## Bradesko — Aritmetico
	## Bradesko — Aritmetico. A fonte define a classe pelo CUSTO: ela conjura de
	## graca e sem tempo de carga, escolhe alvo por uma condicao numerica, e paga
	## isso sendo a pior de atributos e a mais lenta do jogo.
	##
	## Duas coisas da fonte nao cabem no motor, e nenhuma das duas foi fingida na
	## descricao: nao ha conta por nivel, e NAO HA FOGO AMIGO — `TacticsBattle`
	## filtra aliado de golpe de area, entao "acerta todo mundo que se encaixa"
	## e impossivel aqui.
	##
	## O que sobra da identidade, e sobra o suficiente, e o perfil de custo: tudo
	## dele e barato e largo, o numero por acerto e baixo, e a recarga e longa. O
	## calculo nao custa MP, custa TEMPO. E o unico golpe grande que ele tem pede
	## alcance 1-2 — para usar o melhor que sabe, o mago mais frouxo do time
	## precisa entrar na distancia da rapieira.
	##
	## O Teorema DIVIDE a maior area do jogo com o Chamado do Fim do Lucca, e
	## isso e a comparacao que da identidade aos dois: mesmo losango 2, e o
	## Bradesko cobra 18 MP por 0,95 de poder enquanto o Lucca cobra 40 por 1,70.
	## Um cobre o campo toda hora e mal arranha; o outro limpa, uma vez.
	##
	## O kit era inteiro de fogo, cinco tecnicas com queimadura. Elementos sairam
	## do jogo por decisao do cliente em 11/09/2026 (so as invocacoes do Lucca
	## tem), entao sai o fogo e fica a conta.
	"bradesco_estocada_quente": {"nome": "Conta dos Primos", "descricao": "A magia cai em todo mundo do campo cujo nível é primo — amigo ou inimigo. Ele não mira: escolhe a regra.", "tipo_no": MAGIA, "tipo": "magico", "alvo": "tile", "forma": "regra_nivel_primo", "tamanho": 0, "alcance_min": 0, "alcance_max": 0, "custo_mp": 10.0, "poder": 1.00, "recarga": 2, "elemento": Elements.FISICO, "condicao": "", "fogo_amigo": true},
	"bradesco_faisca": {"nome": "Múltiplo de Três", "descricao": "A magia cai em todo mundo do campo cujo nível é múltiplo de três, dos dois lados. Antes de usar, conte os seus.", "tipo_no": MAGIA, "tipo": "magico", "alvo": "tile", "forma": "regra_nivel_3", "tamanho": 0, "alcance_min": 0, "alcance_max": 0, "custo_mp": 12.0, "poder": 1.10, "recarga": 2, "elemento": Elements.FISICO, "condicao": "", "fogo_amigo": true},
	"bradesco_bote_reto": {"nome": "Múltiplo de Quatro", "descricao": "A magia cai em todo mundo do campo cujo nível é múltiplo de quatro, dos dois lados. A mesma conta que derruba o inimigo pode derrubar o grupo.", "tipo_no": MAGIA, "tipo": "magico", "alvo": "tile", "forma": "regra_nivel_4", "tamanho": 0, "alcance_min": 0, "alcance_max": 0, "custo_mp": 14.0, "poder": 1.20, "recarga": 3, "elemento": Elements.FISICO, "condicao": "", "fogo_amigo": true},
	"bradesco_incendio_curto": {"nome": "Múltiplo de Cinco", "descricao": "A magia cai em todo mundo do campo cujo nível é múltiplo de cinco, dos dois lados. A regra mais rara, e por isso a que bate mais.", "tipo_no": MAGIA, "tipo": "magico", "alvo": "tile", "forma": "regra_nivel_5", "tamanho": 0, "alcance_min": 0, "alcance_max": 0, "custo_mp": 16.0, "poder": 1.35, "recarga": 3, "elemento": Elements.FISICO, "condicao": "", "fogo_amigo": true},
	"bradesco_gume_branco": {"nome": "Medida da Altura", "descricao": "A magia cai em todo mundo que está numa casa de altura múltipla de três. Quem sobe para ganhar vantagem entra na conta.", "tipo_no": MAGIA, "tipo": "magico", "alvo": "tile", "forma": "regra_altura_3", "tamanho": 0, "alcance_min": 0, "alcance_max": 0, "custo_mp": 16.0, "poder": 1.30, "recarga": 3, "elemento": Elements.FISICO, "condicao": "", "fogo_amigo": true},

	## Gabideus — Marauder Tank de Retalhacao
	## Gabideus — Marauder, o tanque que aguenta e devolve. Duas coisas estavam
	## erradas no kit anterior, e as duas pela mesma raiz: uma tecnica se chamava
	## "Machado Vingativo" e outra "Provocacao do Marauder" — mas ele empunha
	## CHICOTE, e "Marauder" e rotulo de classe vazando para dentro do golpe.
	##
	## O Warrior da fonte racha com peso; o Gabideus alcanca, PRENDE e estala de
	## volta. E a mesma classe lida pela arma que ele tem na mao.
	##
	## A RETALIACAO NAO ESTA ESCRITA EM DESCRICAO NENHUMA, e isso e de proposito:
	## o motor nao converte dano sofrido em dano causado, entao prometer isso no
	## texto seria mentir para quem joga. Ela esta na FORMA do kit — ele e o
	## unico que QUER estar cercado: puxa com o laco, se planta com a guarda, e
	## a area dele bate em tudo que esta colado. Quem o cerca e quem apanha. O
	## revide de verdade veio pelo traco, que passou a ser o Contragolpe.
	"gabideus_estalo": {"nome": "Laçada de Aviso", "descricao": "O açoite estala de longe e chama a briga para ele. Bate pouco: o que ele compra é a atenção de quem levou.", "tipo_no": FISICO, "tipo": "fisico", "alvo": "inimigo", "forma": "unico", "tamanho": 1, "alcance_min": 1, "alcance_max": 3, "custo_mp": 8.0, "poder": 1.00, "recarga": 1, "elemento": Elements.FISICO, "condicao": "", "provoca": 2},
	"gabideus_laco": {"nome": "Fúria de Couro", "descricao": "Ele solta a raiva que estava segurando e o próximo golpe sai mais forte. Não cura nada: é só força.", "tipo_no": ESPECIAL, "tipo": "apoio", "alvo": "aliado", "forma": "unico", "tamanho": 1, "alcance_min": 0, "alcance_max": 0, "custo_mp": 10.0, "poder": 0.0, "recarga": 3, "elemento": Elements.FISICO, "fx": "apoio", "condicao": "bencao"},
	"gabideus_chibata": {"nome": "Couro Tensionado", "descricao": "Ele se planta e endurece antes de levar. A guarda é só nele, e quem bater de perto ainda leva o revide.", "tipo_no": DEFESA, "tipo": "apoio", "alvo": "aliado", "forma": "unico", "tamanho": 1, "alcance_min": 0, "alcance_max": 0, "custo_mp": 12.0, "poder": 0.0, "recarga": 3, "elemento": Elements.FISICO, "fx": "escudo", "condicao": "guarda"},
	"gabideus_vendaval": {"nome": "Rodada de Açoite", "descricao": "Gira o chicote na altura da cintura e acerta todos em volta de uma vez.", "tipo_no": FISICO, "tipo": "fisico", "alvo": "tile", "forma": "cruz", "tamanho": 1, "alcance_min": 1, "alcance_max": 2, "custo_mp": 23.0, "poder": 1.45, "recarga": 4, "elemento": Elements.FISICO, "condicao": ""},
	"gabideus_rodopio": {"nome": "Açoite de Tormenta", "descricao": "O golpe mais pesado do chicote, dado inteiro num alvo só. Não devolve vida: só cobra.", "tipo_no": FISICO, "tipo": "fisico", "alvo": "inimigo", "forma": "unico", "tamanho": 1, "alcance_min": 1, "alcance_max": 2, "custo_mp": 20.0, "poder": 1.70, "recarga": 3, "elemento": Elements.FISICO, "fx": "arco", "condicao": ""},

	## Juka — Ranger
	## Juka — Atirador, lido pelo Sky Pirate de Tactics (decisao do cliente em
	## 11/09/2026; era "Ranger", que nao existe em nenhuma das duas fontes).
	## "A pirate who sails the open sky, free from all laws and obligations. He
	## never lets a mark escape" — uma combinacao de ladino e machinista, de
	## ataque alto, esquiva de 25% e a maior velocidade do jogo.
	##
	## Tres habilidades da fonte traduzem direto e estao abaixo: o tiro que
	## aleija a perna, o que aleija o braco, e a rajada. As outras duas sao a
	## esquiva alta virada em jogada e o roubo.
	##
	## O ROUBO entrou antes de existir o que roubar, a pedido do cliente. O
	## caminho inteiro funciona hoje — acerta, pergunta o bolso do alvo a
	## `Espolio`, poe na bolsa do grupo — e a tabela e que nasce vazia. Ver o
	## cabecalho de `Espolio.gd` para o porque de nao ser um campo de enfeite.
	"juka_encontrao": {"nome": "Tiro na Perna", "descricao": "O tiro entra na coxa e tira o passo: o alvo continua de pé, mas não chega a lugar nenhum.", "tipo_no": FISICO, "tipo": "fisico", "alvo": "inimigo", "forma": "unico", "tamanho": 1, "alcance_min": 2, "alcance_max": 4, "custo_mp": 8.0, "poder": 1.15, "recarga": 1, "elemento": Elements.FISICO, "fx": "impacto", "condicao": "lentidao"},
	"juka_muro_vivo": {"nome": "Tiro no Braço", "descricao": "Acerta o braço armado. O alvo continua de pé, mas passa a errar a mira e bate quase pela metade.", "tipo_no": FISICO, "tipo": "fisico", "alvo": "inimigo", "forma": "unico", "tamanho": 1, "alcance_min": 2, "alcance_max": 4, "custo_mp": 13.0, "poder": 1.20, "recarga": 2, "elemento": Elements.FISICO, "fx": "impacto", "condicao": "cegueira"},
	"juka_escudo_lancado": {"nome": "Saque de Couraça", "descricao": "O tiro arranca a proteção do alvo. Sem ela, todo golpe seguinte entra mais fundo.", "tipo_no": FISICO, "tipo": "fisico", "alvo": "inimigo", "forma": "unico", "tamanho": 1, "alcance_min": 2, "alcance_max": 3, "custo_mp": 12.0, "poder": 1.00, "recarga": 3, "elemento": Elements.FISICO, "fx": "impacto", "condicao": "fragilidade"},
	"juka_pedra_angular": {"nome": "Saque de Estrada", "descricao": "O tiro serve para abrir a bolsa alheia: acertou, o que o alvo carregava passa a ser do grupo.", "tipo_no": ESPECIAL, "tipo": "fisico", "alvo": "inimigo", "forma": "unico", "tamanho": 1, "alcance_min": 2, "alcance_max": 3, "custo_mp": 14.0, "poder": 1.20, "recarga": 3, "elemento": Elements.FISICO, "fx": "impacto", "rouba": true, "condicao": ""},
	"juka_baluarte": {"nome": "Rajada", "descricao": "Quatro tiros no mesmo fôlego, cada um levando um quarto do estrago. Cada tiro acerta por conta própria — é raro errar tudo, e o crítico aparece quatro vezes mais fácil.", "tipo_no": FISICO, "tipo": "fisico", "alvo": "inimigo", "forma": "unico", "tamanho": 1, "alcance_min": 2, "alcance_max": 4, "custo_mp": 20.0, "poder": 1.75, "recarga": 3, "golpes": 4, "elemento": Elements.FISICO, "fx": "impacto", "condicao": ""},

	## Kobbin — Orador
	## --- Kobbin, o orador ---------------------------------------------------
	##
	## "A warrior skilled in the art of rhetoric. Speechcraft allows the orator
	## to influence the behavior of enemies and allies through the power of
	## spoken words." A lista da fonte tem DEZ falas e nenhuma delas causa dano:
	## o Orador nao ataca, ele mexe no que os outros conseguem fazer.
	##
	## Quatro das dez sao o coracao da classe, e caem inteiras neste motor.
	## Praise e Intimidate mexem em BRAVERY, que ali e o quanto o golpe fisico
	## rende; Preach e Enlighten mexem em FAITH, que e o quanto a magia rende.
	## Aqui isso ja existe com outro nome — `atk` e `mat` —, entao as quatro
	## viram duas condicoes boas no aliado e duas ruins no inimigo, sem inventar
	## regra nenhuma. Insult (Berserk) fecha o kit pela mesma porta: raiva que
	## abre a guarda e `fragilidade`.
	##
	## O QUE NAO VEIO, e por que: Entice converte inimigo em aliado e este jogo
	## nao tem troca de lado; Stall zera a CT e nao ha CT; Mimic Darlavon poe
	## para dormir e Condemn mata no relogio — perder o turno e morte por
	## contador estao fora do sistema de condicoes de proposito (ver
	## `Condicoes.gd`); Defraud rende gil, que e da bolsa e nao da roda.
	##
	## Tres numeros vem da fonte e nao de gosto: **alcance 3** (todas as dez
	## falam a tres casas), **alvo unico** (todas sao "efeito 1" — uma voz, uma
	## pessoa) e **recarga curta** (todas sao "Speed: Now", quer dizer, saem no
	## ato). E a assimetria tambem e dela: na fonte o elogio da +4 de Bravery e
	## a ameaca tira 20. Aqui sai igual — as bencoes dele empurram 20%, e os
	## castigos cortam 45%. O Kobbin e muito melhor estragando o inimigo do que
	## melhorando o amigo, e isso e a classe, nao um desequilibrio.
	"kobbin_escudo_de_aurethis": {"nome": "Elogio Público", "descricao": "Diz em voz alta, para todos ouvirem, o que o outro fez de melhor. Quem e elogiado na frente da tropa bate mais forte no turno seguinte.", "tipo_no": SUPORTE, "tipo": "apoio", "alvo": "aliado", "forma": "unico", "tamanho": 1, "alcance_min": 1, "alcance_max": 3, "custo_mp": 8.0, "poder": 0.0, "recarga": 2, "elemento": Elements.ECO, "fx": "apoio", "condicao": "bencao"},
	"kobbin_investida_de_ferro": {"nome": "Ameaça Velada", "descricao": "Nao grita: conta baixinho o que costuma acontecer com quem insiste. O inimigo passa a errar a mira, e o braco dele sai quase pela metade.", "tipo_no": SUPORTE, "tipo": "magico", "alvo": "inimigo", "forma": "unico", "tamanho": 1, "alcance_min": 1, "alcance_max": 3, "custo_mp": 10.0, "poder": 0.55, "recarga": 2, "elemento": Elements.ECO, "fx": "eco", "condicao": "cegueira"},
	"kobbin_broquel_erguido": {"nome": "Prédica", "descricao": "Explica ao aliado a natureza do milagre ate ele acreditar de verdade. Fe que se entende vira arcano que pesa.", "tipo_no": SUPORTE, "tipo": "apoio", "alvo": "aliado", "forma": "unico", "tamanho": 1, "alcance_min": 1, "alcance_max": 3, "custo_mp": 12.0, "poder": 0.0, "recarga": 2, "elemento": Elements.ECO, "fx": "apoio", "condicao": "foco"},
	"kobbin_juramento_de_pedra": {"nome": "Argumento Frio", "descricao": "Logica seca e doutrina de gente grande, ditas na hora errada: a conjuracao do alvo perde a conviccao e sai pela metade.", "tipo_no": SUPORTE, "tipo": "magico", "alvo": "inimigo", "forma": "unico", "tamanho": 1, "alcance_min": 1, "alcance_max": 3, "custo_mp": 14.0, "poder": 0.60, "recarga": 2, "elemento": Elements.ECO, "fx": "eco", "condicao": "silencio"},
	"kobbin_ferro_batido": {"nome": "Impropério", "descricao": "A fala mais baixa do megafone, e a mais cara. Quem perde a cabeca avanca sem guarda — e e ai que o resto da tropa entra.", "tipo_no": ESPECIAL, "tipo": "magico", "alvo": "inimigo", "forma": "unico", "tamanho": 1, "alcance_min": 1, "alcance_max": 3, "custo_mp": 16.0, "poder": 0.85, "recarga": 3, "elemento": Elements.ECO, "fx": "eco", "condicao": "fragilidade"},

	## Leo — Paladino Tank Muralha
	## --- Leo, o paladino ----------------------------------------------------
	##
	## Paladin existe nos DOIS sites, entao vale o de XIV pela regra do cliente.
	## E a linha que decide o kit e a da propria Square: "To be a paladin is to
	## protect, and those who choose to walk this path will become the iron
	## foundation upon which the party's defense is built."
	##
	## O que faz o paladino de XIV NAO ser mais um muro e que ele e o unico
	## tanque que cuida dos outros com as proprias maos: Divine Veil poe uma
	## casca em todo o grupo, Clemency e uma cura de verdade, e Cover chama para
	## si o dano que ia no companheiro. Um kit so de "guarda em mim mesmo"
	## descreveria o Gladiator, que e o que ele era antes de virar paladino.
	##
	## O kit antigo tinha TRES habilidades de guarda e nada mais: protegia
	## sempre do mesmo jeito, e um turno dele era igual ao outro. Ficou com uma
	## so — a de grupo, que e a da fonte — e o espaco foi para o que ele nao
	## tinha: freio, alcance, cura e um golpe que fecha.
	##
	## O QUE NAO VEIO: Cover manda o dano do aliado para ele, e este motor nao
	## sabe redirecionar golpe; Shield Bash atordoa, e perder o turno esta fora
	## do sistema de condicoes (ver `Condicoes.gd`) — virou freio de movimento,
	## que e o que um empurrao faz numa grade. Sheltron, Sentinel e Bulwark sao
	## a mesma guarda repetida com numeros diferentes, e uma basta.
	##
	## A CURA DELE PARA EM 0,80 de proposito. Clemency e famosa por ser cura de
	## tanque que cura de verdade, e por isso ela ficou alta; mas a linha do
	## curandeiro e do Reger, e paladino que curasse igual apagaria a escolha de
	## quem entra em campo.
	##
	## O `fx` das duas que batem virou "terra" e "arco". Estava "cura" nas tres,
	## herdado — um golpe no inimigo saia com o brilho de cura em cima dele.
	"leo_corte_faminto": {"nome": "Clarão do Juramento", "descricao": "A lâmina ergue a luz e ela voa até três casas. É a única magia do paladino, e o jeito de ele ferir quem não chega perto.", "tipo_no": MAGIA, "tipo": "magico", "alvo": "inimigo", "forma": "unico", "tamanho": 1, "alcance_min": 1, "alcance_max": 3, "custo_mp": 10.0, "poder": 1.20, "recarga": 2, "elemento": Elements.LUZ, "fx": "terra", "condicao": ""},
	"leo_sangria": {"nome": "Lâmina Arremessada", "descricao": "A unica coisa que ele alcanca longe. Solta a lamina, ela vai, e volta para a mao — e a muralha deixa de ser inutil contra quem se recusa a chegar perto.", "tipo_no": FISICO, "tipo": "fisico", "alvo": "inimigo", "forma": "unico", "tamanho": 1, "alcance_min": 2, "alcance_max": 4, "custo_mp": 8.0, "poder": 0.90, "recarga": 2, "elemento": Elements.LUZ, "fx": "arco", "condicao": "", "provoca": 2},
	"leo_fio_de_luto": {"nome": "Manto do Juramento", "descricao": "Ergue a lamina e a luz abre em volta: todo mundo que estava atras dele amanhece coberto. E a fala inteira da classe em uma habilidade so.", "tipo_no": DEFESA, "tipo": "apoio", "alvo": "tile", "forma": "cruz", "tamanho": 1, "alcance_min": 0, "alcance_max": 2, "custo_mp": 14.0, "poder": 0.0, "recarga": 4, "elemento": Elements.LUZ, "fx": "escudo", "condicao": "guarda"},
	"leo_ceifa": {"nome": "Clemência", "descricao": "Estende o juramento sobre um aliado a ate tres casas, e o golpe seguinte nele entra raso. Nao fecha ferida, que isso e do Reger: o paladino protege quem o corpo dele nao alcanca.", "tipo_no": SUPORTE, "tipo": "apoio", "alvo": "aliado", "forma": "unico", "tamanho": 1, "alcance_min": 1, "alcance_max": 3, "custo_mp": 16.0, "poder": 0.0, "recarga": 3, "elemento": Elements.LUZ, "fx": "escudo", "condicao": "guarda"},
	"leo_lamina_muda": {"nome": "Lâmina Perfurante", "descricao": "Entra e torce antes de sair. O corte nao fecha sozinho, e continua cobrando por tres turnos — o unico dano dele que trabalha enquanto ele segura a posicao.", "tipo_no": ESPECIAL, "tipo": "fisico", "alvo": "inimigo", "forma": "unico", "tamanho": 1, "alcance_min": 1, "alcance_max": 1, "custo_mp": 18.0, "poder": 1.60, "recarga": 4, "elemento": Elements.LUZ, "fx": "terra", "condicao": "veneno"},

	## Lu — Ladino
	## --- Lu, a ladina ------------------------------------------------------
	##
	## Rogue existe nos dois sites, entao vale o de XIV pela regra do cliente. E
	## a linha que decide o kit e a de "Core mechanics", nao a de historia:
	## "Rogues prefer stealth and surprise while fighting, delivering
	## harder-hitting attacks when fighting from behind their enemies."
	##
	## SURPRESA E COSTAS ja sao regra deste motor, e e por isso que a classe cai
	## bem aqui sem inventar nada: `TacticalCombat.orientacao` ja da bonus a quem
	## bate pelas costas, e o traco dela — Primeiro Sangue, 25% a mais em quem
	## esta com a vida cheia — ja e a abertura de emboscada. O kit foi escrito em
	## cima dessas duas coisas em vez de repeti-las: nenhuma habilidade aqui
	## "da bonus de costas", porque o jogo inteiro ja da, e uma que desse de novo
	## seria a mesma regra cobrada duas vezes.
	##
	## O QUE NAO VEIO: Hide some do campo de visao, e este jogo nao tem furtivi-
	## dade — a unidade esta na grade ou nao esta; Leg Sweep atordoa, e perder o
	## turno esta fora do sistema de condicoes, virou freio; Trick Attack so sai
	## de dentro do Hide, entao aqui ela e simplesmente o maior golpe do kit e
	## quem quiser o numero cheio que va pelas costas, como a fonte manda.
	##
	## E ROUBAR NAO E DELA, de proposito. Mug rende item na fonte e o motor ja
	## sabe roubar (`TacticalSkill.rouba`, feito para o Juka) — mas roubo e a
	## identidade do Atirador, e dois gatunos no mesmo elenco nao sao dois
	## gatunos, sao um repetido. Da Mug ficou o OUTRO efeito dela, que e o que
	## importa numa grade: o alvo passa a receber mais dano de todo mundo.
	"lu_estocada_longa": {"nome": "Punhalada Oportuna", "descricao": "Entra no instante em que o alvo expoe o flanco, e sai antes de ele fechar. Barata e sem recarga longa: e com ela que a rodada dela comeca.", "tipo_no": FISICO, "tipo": "fisico", "alvo": "inimigo", "forma": "unico", "tamanho": 1, "alcance_min": 1, "alcance_max": 1, "custo_mp": 5.0, "poder": 1.20, "recarga": 1, "elemento": Elements.FISICO, "fx": "arco", "condicao": ""},
	"lu_varredura": {"nome": "Punhal Arremessado", "descricao": "Solta um punhal de longe em quem tentou fugir dela. Bate pouco, e é o único golpe dela que não precisa encostar.", "tipo_no": FISICO, "tipo": "fisico", "alvo": "inimigo", "forma": "unico", "tamanho": 1, "alcance_min": 2, "alcance_max": 4, "custo_mp": 8.0, "poder": 0.90, "recarga": 1, "elemento": Elements.FISICO, "fx": "arco", "condicao": ""},
	"lu_bencao_do_alvorecer": {"nome": "Mão Leve", "descricao": "O corte e o bolso no mesmo gesto: acertou, o que o alvo carregava passa a ser do grupo.", "tipo_no": FISICO, "tipo": "fisico", "alvo": "inimigo", "forma": "unico", "tamanho": 1, "alcance_min": 1, "alcance_max": 1, "custo_mp": 10.0, "poder": 1.10, "recarga": 3, "elemento": Elements.FISICO, "fx": "arco", "condicao": "", "rouba": true},
	"lu_lanca_do_alvorecer": {"nome": "Roda de Punhais", "descricao": "Gira no lugar com as duas laminas abertas e pega todo mundo que estava colado. E o turno em que estar cercada deixa de ser problema e vira conta.", "tipo_no": FISICO, "tipo": "fisico", "alvo": "tile", "forma": "cruz", "tamanho": 1, "alcance_min": 0, "alcance_max": 0, "custo_mp": 14.0, "poder": 1.00, "recarga": 3, "elemento": Elements.FISICO, "fx": "arco", "condicao": ""},
	"lu_estandarte": {"nome": "Golpe Traiçoeiro", "descricao": "O maior numero do kit dela, e ele fica maior ainda pelas costas — o bonus nao esta escrito aqui porque o jogo ja o da a quem chega por tras. Com Primeiro Sangue em cima de um alvo intacto, e o golpe de abertura mais pesado do elenco.", "tipo_no": ESPECIAL, "tipo": "fisico", "alvo": "inimigo", "forma": "unico", "tamanho": 1, "alcance_min": 1, "alcance_max": 1, "custo_mp": 16.0, "poder": 1.90, "recarga": 4, "elemento": Elements.SOMBRA, "fx": "eco", "condicao": "fragilidade"},

	## Lucca — Invocador
	## Lucca — Invocador, lido pelo Summoner de Tactics a pedido do cliente.
	## "A warrior who may Summon the most powerful of spirits". A regua da fonte
	## e clara e esta inteira aqui: ALCANCE 4, AREA GRANDE, CUSTO ALTO, e cada
	## esper fazendo UMA coisa so e diferente das outras — dano de um elemento,
	## cura, anteparo, ou um estado. Vida e ataque baixos, magia e MP altos: ele
	## tem 120 de MP, o maior do elenco, e e o unico que pode pagar isto.
	##
	## ELE E O UNICO DO JOGO COM ELEMENTO, e isso e decisao do cliente (ADR-015):
	## elementos sairam de todo o resto, e ficaram de pe so nas invocacoes. Os
	## cinco chamados tem cinco elementos diferentes de proposito — e o que faz
	## "invocar" parecer invocar, e nao lancar a mesma magia cinco vezes.
	##
	## Nenhuma cura dele chega a 1,0: o Lucca nao esta em `Identidades.CURANDEIROS`
	## e o chamado de cura para em 0,75. Invocador que curasse como curandeiro
	## apagaria a escolha de formacao que a lista existe para proteger.
	## --- Lucca, o invocador -------------------------------------------------
	##
	## Dezesseis invocacoes, com os nomes da fonte, na ordem em que a roda as
	## entrega. Cinco delas sao ids antigos do Clerigo reaproveitados: a base
	## deles ainda descreve a versao de padre, e por isso o ajuste aqui vem
	## INTEIRO. As onze novas ja nascem certas la embaixo e so precisam de nome
	## e descricao.
	## --- As QUATRO de apoio, refeitas em 24/09/2026 --------------------------
	##
	## O cliente trocou o que as quatro fazem: elas deixam de ser apoio generico
	## e passam a valer no GRUPO INTEIRO por tres turnos, sem mirar area nenhuma
	## (`forma: "grupo"`, alcance 0 — o Lucca conjura de onde estiver).
	##
	## O DUENDE troca de efeito: ele nao deixa mais o braco mais firme (quem quer
	## isso passa a usar a Fada) e vira a defesa contra MAGIA. E o preco dele sobe
	## de 8 para 26, com recarga de 1 para 4: com metade do dano magico no grupo
	## por tres turnos, oito de anima e um turno de espera fariam dele a melhor
	## habilidade do jogo pelo custo de uma piscada.
	##
	## Nota de nome: na fonte, Protect e o fisico e Shell e o magico, e o cliente
	## escreveu os dois trocados. Ele confirmou que manda o EFEITO que descreveu:
	## Golem corta o fisico, Duende corta o magico.
	"lucca_chamado_duende": {"nome": "Duende", "descricao": "Po de Cristal. O duende sopra um veu fino sobre o grupo inteiro e a magia inimiga chega pela metade. Nao fecha ferida, que isso e do Reger.", "tipo": "apoio", "alvo": "tile", "forma": "grupo", "tamanho": 0, "alcance_min": 0, "alcance_max": 0, "poder": 0.0, "custo_mp": 26.0, "recarga": 4, "elemento": Elements.ECO, "fx": "escudo", "condicao": "barreira"},
	"lucca_chamado_shiva": {"nome": "Morana", "descricao": "Geada Fina. O ar congela antes de tocar o chão e cai em cheio sobre a área. É gelo e só gelo: dano, sem truque.", "condicao": ""},
	"lucca_chamado_perun": {"nome": "Perun", "descricao": "Trovão de Perun. O raio desce sobre a área inteira de uma vez. É trovão e só trovão: dano, sem truque.", "condicao": ""},
	"lucca_pagina_marcada": {"nome": "Surt", "descricao": "Chão em Brasa. A fera de fogo cai sobre a área e queima todo mundo dentro dela. É fogo e só fogo: dano, sem truque.", "tipo_no": MAGIA, "tipo": "magico", "alvo": "tile", "forma": "losango", "tamanho": 1, "alcance_min": 2, "alcance_max": 4, "custo_mp": 16.0, "poder": 1.05, "recarga": 2, "elemento": Elements.BRASA, "fx": "chama", "condicao": ""},
	"lucca_nota_de_rodape": {"nome": "Sylph", "descricao": "Sopro Calado. O espirito do ar entra pela boca de quem conjura, e a magia do alvo passa a sair pela metade. E a resposta do Lucca a um mago inimigo.", "tipo_no": MAGIA, "tipo": "magico", "alvo": "tile", "forma": "losango", "tamanho": 1, "alcance_min": 2, "alcance_max": 4, "custo_mp": 18.0, "poder": 0.90, "recarga": 2, "elemento": Elements.ECO, "fx": "eco", "condicao": "silencio"},
	"lucca_chamado_titan": {"nome": "Titan", "descricao": "Chão Partido. O punho arrebenta o chão sob os pés do inimigo e acerta todo mundo em volta. É terra e só terra: dano, sem truque.", "condicao": ""},
	## O CARBUNCULO faz o que a fonte sempre disse que ele fazia. A descricao
	## antiga registrava a falta — "reflexo este jogo nao tem" —, e agora tem: a
	## regra dos sete itens esta em `TacticsBattle.usar_habilidade`. E a mais
	## cara das quatro (34 de anima, recarga 5) porque e a unica que ANULA e
	## DEVOLVE: duas por batalha, e nunca duas seguidas.
	"lucca_chamado_carbunculo": {"nome": "Carbunculo", "descricao": "Brilho da Joia. A joia abre um espelho em volta do grupo: a magia que mirar em qualquer um volta inteira para quem a lancou.", "tipo": "apoio", "alvo": "tile", "forma": "grupo", "tamanho": 0, "alcance_min": 0, "alcance_max": 0, "poder": 0.0, "custo_mp": 34.0, "recarga": 5, "elemento": Elements.LUZ, "fx": "escudo", "condicao": "reflexo"},
	## A FADA troca a bencao pela PRESSA: na rodada seguinte o grupo inteiro age
	## antes de todos os inimigos. A marca dura UM turno de proposito — ela vale
	## por uma rodada, e cai quando cada um age.
	##
	## Ela NAO mexe em agilidade, e isso e a licao mais cara deste arquivo: AGI
	## ja foi medida aqui e nao mudou nada (17,6 turnos contra 17,6 em cem
	## batalhas, ver a `lentidao` em `Condicoes`). Quem quer mudar a ordem muda a
	## ordem, na montagem da rodada.
	"lucca_erro_util": {"nome": "Fada", "descricao": "Po de Asa. Asas de vidro passam raso pela formacao e o grupo inteiro sai na frente: na proxima rodada todos agem antes de qualquer inimigo.", "tipo_no": SUPORTE, "tipo": "apoio", "alvo": "tile", "forma": "grupo", "tamanho": 0, "alcance_min": 0, "alcance_max": 0, "poder": 0.0, "custo_mp": 24.0, "recarga": 4, "elemento": Elements.LUZ, "fx": "apoio", "condicao": "pressa"},
	## O GOLEM deixa de somar Guarda e passa a cortar METADE do dano fisico. A
	## diferenca nao e de numero, e de natureza: Guarda e um bonus de defesa, e a
	## defesa entra numa SUBTRACAO — medido, o mesmo bonus corta fracao diferente
	## contra cada inimigo (de x2,20 a x5,15 para dar os mesmos 50%). Metade e
	## metade contra qualquer um, e isso e a familia REDUCAO em `Condicoes`.
	"lucca_ultimo_capitulo": {"nome": "Golem", "descricao": "Parede Viva. O colosso senta no meio do campo e o grupo inteiro passa a aparar: o dano fisico chega pela metade enquanto ele estiver de pe.", "tipo_no": DEFESA, "tipo": "apoio", "alvo": "tile", "forma": "grupo", "tamanho": 0, "alcance_min": 0, "alcance_max": 0, "poder": 0.0, "custo_mp": 28.0, "recarga": 4, "elemento": Elements.TERRA, "fx": "escudo", "condicao": "protecao"},
	"lucca_chamado_lich": {"nome": "Lich", "descricao": "Metade. O que desce não é golpe, é apodrecimento: cada inimigo na área perde metade da vida que ainda tem. Nunca mata sozinha.", "condicao": "", "fracao_da_vida": 0.5},
	"lucca_chamado_salamandra": {"nome": "Salamandra", "descricao": "Lingua de Fogo. Sem truque e sem condicao: e a chama mais bruta que o pacto tem, e existe para o turno em que nao ha nada a preparar."},
	"lucca_chamado_leviata": {"nome": "Leviata", "descricao": "Maremoto. A onda cobre a maior area do jogo e leva o chao dos pes de quem estava em pe. Bate menos que Salamandra por causa do tamanho — treze casas contra cinco."},
	"lucca_chamado_odin": {"nome": "Wotan", "descricao": "Corte do Ceu. Uma lamina so, do ceu ao chao, e a area inteira dentro do corte. Nao carrega elemento nem condicao: e o corte limpo."},
	"lucca_chamado_bahamut": {"nome": "Ladon", "descricao": "Sopro Rei. O sopro do dragao nao pertence a elemento nenhum e bate igual em tudo que estiver na area. Ate aqui, a pagina mais cara que da para repetir numa batalha."},
	"lucca_chamado_ciclope": {"nome": "Ciclope", "descricao": "Olho Unico. Area menor e golpe mais pesado: e a pagina que se abre quando UM alvo precisa cair agora, e nao quando o campo precisa ser limpo."},
	"lucca_indice_remissivo": {"nome": "Aion", "descricao": "Hora Parada. A ultima pagina, e a mais cara do jogo: sessenta de anima de uma vez, sobre a maior area, com o maior poder. O Lucca cabe duas por batalha, e e isso que a torna uma decisao.", "tipo_no": ESPECIAL, "tipo": "magico", "alvo": "tile", "forma": "losango", "tamanho": 2, "alcance_min": 2, "alcance_max": 4, "custo_mp": 60.0, "poder": 2.10, "recarga": 6, "elemento": Elements.LUZ, "fx": "eco", "condicao": ""},

	## MV — Cavaleiro Sagrado
	## --- MV, a cavaleira sagrada --------------------------------------------
	##
	## Holy Knight nao existe em XIV — o paladino de la ja e do Leo —, entao a
	## fonte e a de Tactics inteira: "focuses on swords and techniques that deal
	## heavy damage from afar".
	##
	## A lista Holy Sword tem SEIS golpes e cinco deles couberam, um por anel. O
	## sexto, Chant, e exclusivo do Delita na propria fonte e nao e da Agrias.
	## Entao o kit dela nao e uma selecao minha: e a lista, na ordem em que a
	## fonte a vende (100, 400, 500, 700 e 800 de JP), com o poder subindo junto.
	##
	## DUAS COISAS DA FONTE MANDAM NOS NUMEROS, e sao as duas que fazem esta
	## classe nao ser "mago de armadura":
	##
	## 1. TODOS OS CINCO SAO FISICOS. Na fonte o dano e "Physical Attack x (N +
	##    Weapon Strength)" — a luz sai pela espada e cobra da forca do braco,
	##    nao do arcano. Ela e a unica do elenco que bate longe com ATQ, e e isso
	##    que a separa do Reger e do Lucca, que alcancam longe com MAT.
	## 2. TODOS SAO DE ALCANCE. Nenhum e de encostar. "Heavy damage from afar" e
	##    a frase inteira da classe, e um Holy Sword de alcance 1 seria um
	##    Cavaleiro comum com nome bonito.
	##
	## AS CONDICOES SAO AS DA FONTE onde o motor tinha como, e sao tres em cinco:
	## Silence virou `silencio`, igual; Stop — parar no lugar — virou
	## `pes_de_gelo`, que e a resposta que este projeto ja deu para "nao se
	## move"; Doom, que mata no relogio, virou `veneno`, que e a contagem
	## regressiva que existe aqui. KO mata na hora e Confusion troca o lado de
	## quem joga: as duas estao fora do sistema por decisao mais velha que esta
	## passada, entao a Estrela do Norte ficou sem condicao e com o maior numero
	## de alvo unico, e a Ruina Divina levou `cegueira` — mente turva nao mira.
	##
	## `fx` "arco" nos cinco, e nao "cura": o kit antigo usava o efeito de cura
	## em golpe de inimigo, e o brilho verde caia em cima de quem estava levando.
	"mv_estribilho": {"nome": "Gume da Sentença", "descricao": "A luz sai pela espada e cai a tres casas de distancia. Quem levou continua agindo e para de andar — o preco do juizo e ficar onde esta.", "tipo_no": FISICO, "tipo": "fisico", "alvo": "tile", "forma": "losango", "tamanho": 1, "alcance_min": 1, "alcance_max": 3, "custo_mp": 8.0, "poder": 1.15, "recarga": 2, "elemento": Elements.LUZ, "fx": "arco", "condicao": "pes_de_gelo"},
	"mv_contracanto": {"nome": "Corte de Expiação", "descricao": "Na fonte ele anuncia a hora da morte do alvo. Aqui a sentenca vem devagar: o corte nao fecha e cobra por tres turnos.", "tipo_no": FISICO, "tipo": "fisico", "alvo": "inimigo", "forma": "unico", "tamanho": 1, "alcance_min": 1, "alcance_max": 3, "custo_mp": 12.0, "poder": 1.35, "recarga": 2, "elemento": Elements.LUZ, "fx": "arco", "condicao": "veneno"},
	"mv_floreio": {"nome": "Astro Guia", "descricao": "O golpe que na fonte simplesmente mata. Aqui nao mata de graca — leva o maior numero de alvo unico que ela tem, e nenhuma condicao junto: e so a estocada, inteira.", "tipo_no": FISICO, "tipo": "fisico", "alvo": "inimigo", "forma": "unico", "tamanho": 1, "alcance_min": 1, "alcance_max": 3, "custo_mp": 14.0, "poder": 1.65, "recarga": 3, "elemento": Elements.LUZ, "fx": "arco", "condicao": ""},
	"mv_coro_final": {"nome": "Trovão Votivo", "descricao": "Puxa o trovao do ceu pela ponta da lamina e abre em area. A conjuracao de quem estava embaixo sai pela metade pelos dois turnos seguintes.", "tipo_no": ESPECIAL, "tipo": "fisico", "alvo": "tile", "forma": "losango", "tamanho": 1, "alcance_min": 1, "alcance_max": 3, "custo_mp": 18.0, "poder": 1.50, "recarga": 3, "elemento": Elements.LUZ, "fx": "arco", "condicao": "silencio"},
	"mv_desafinada": {"nome": "Queda dos Céus", "descricao": "Na fonte ela sai nas quatro direcoes e cobre cinco casas — aqui e uma LINHA aberta a frente, que e a mesma ideia numa grade que ja sabe desenhar linha. O maior golpe dela, e o unico que pega fila inteira.", "tipo_no": ESPECIAL, "tipo": "fisico", "alvo": "tile", "forma": "linha", "tamanho": 3, "alcance_min": 1, "alcance_max": 4, "custo_mp": 22.0, "poder": 1.75, "recarga": 4, "elemento": Elements.LUZ, "fx": "arco", "condicao": "cegueira"},

	## Niwa — Samurai
	## --- Niwa, a samurai ----------------------------------------------------
	##
	## Samurai existe nos dois sites, entao vale o de XIV. E o que organiza a
	## classe la nao e uma frase de descricao, e a mecanica: os tres Sen se
	## chamam Setsu, Getsu e Ka — NEVE, LUA e FLOR — e o golpe maior da classe,
	## Midare Setsugekka, e os tres gastos de uma vez. O kit segue esse fio:
	## abre com a neve, fecha com os tres.
	##
	## Ficha conferida: ATQ 44, o MAIOR do elenco ate aqui, MAT 23 e MP 53. Os
	## cinco sao fisicos, e custam pouco porque a anima dela e curta.
	##
	## O QUE NAO VEIO, e por que: o medidor de Kenki e o de Sen nao existem aqui
	## — e o que os substitui e a RECARGA, que ja cobra "espere para usar o
	## grande". Por isso Guren, Senei, Ogi Namikiri e Zanshin, que sao todos
	## "o golpe grande que gasta medidor", couberam num golpe grande so. Yaten
	## e Gyoten deslocam quem usa, e este motor nao move ninguem por habilidade.
	## Meditate e Muralha do Kobbin com outro nome — ficar parado para ganhar —,
	## e duas pessoas com o mesmo truque sao uma repetida.
	##
	## O Terceiro Olho e o unico turno dela que nao bate, e existe pelo mesmo
	## motivo da Finta da Lu: DEF 26 nao sobrevive a uma batalha feita so de
	## avancar. Na fonte ele reduz o proximo golpe e cura devagar (Tengentsu),
	## que aqui e guarda e uma cura pequena nela mesma.
	"niwa_lasca": {"nome": "Primeiro Floco", "descricao": "O corte mais curto da escola, e o primeiro que se ensina. Barato e sem recarga longa: a primeira marca abre a sequencia, e as outras duas ainda estao por vir.", "tipo_no": FISICO, "tipo": "fisico", "alvo": "inimigo", "forma": "unico", "tamanho": 1, "alcance_min": 1, "alcance_max": 1, "custo_mp": 6.0, "poder": 1.20, "recarga": 1, "elemento": Elements.FISICO, "fx": "arco", "condicao": ""},
	"niwa_geada": {"nome": "Talho Carmim", "descricao": "O corte que floresce vermelho. A lamina sai da bainha a duas casas, e o corte fica aberto sangrando por tres turnos.", "tipo_no": FISICO, "tipo": "fisico", "alvo": "inimigo", "forma": "unico", "tamanho": 1, "alcance_min": 1, "alcance_max": 2, "custo_mp": 10.0, "poder": 1.05, "recarga": 2, "elemento": Elements.FISICO, "fx": "arco", "condicao": "veneno"},
	"niwa_estilhaco": {"nome": "Olhar Sereno", "descricao": "Ve o golpe antes de ele sair e deixa o corpo onde ele nao vai cair. Nao ataca: e o turno em que ela deixa de ser o alvo mais facil do campo.", "tipo_no": DEFESA, "tipo": "apoio", "alvo": "aliado", "forma": "unico", "tamanho": 1, "alcance_min": 0, "alcance_max": 0, "custo_mp": 8.0, "poder": 0.0, "recarga": 3, "elemento": Elements.FISICO, "fx": "escudo", "condicao": "guarda"},
	"niwa_inverno": {"nome": "Leque de Cinco Cortes", "descricao": "A lamina desenha um circulo inteiro em volta dela e pega todo mundo que estava colado. E o que a tira de um cerco.", "tipo_no": FISICO, "tipo": "fisico", "alvo": "tile", "forma": "cruz", "tamanho": 1, "alcance_min": 0, "alcance_max": 0, "custo_mp": 14.0, "poder": 1.15, "recarga": 3, "elemento": Elements.FISICO, "fx": "arco", "condicao": ""},
	"niwa_mudez_branca": {"nome": "Três Marcas", "descricao": "As tres marcas gastas num corte so. Na fonte e critico garantido; aqui e o maior numero de alvo unico do elenco, e a recarga mais longa de uma lamina.", "tipo_no": ESPECIAL, "tipo": "fisico", "alvo": "inimigo", "forma": "unico", "tamanho": 1, "alcance_min": 1, "alcance_max": 2, "custo_mp": 18.0, "poder": 2.00, "recarga": 5, "elemento": Elements.FISICO, "fx": "arco", "condicao": ""},

	## Reger — White Mage de cura massiva
	## --- Reger, o mago branco -----------------------------------------------
	##
	## White Mage existe nos dois sites, entao vale o de XIV: "healers without
	## peer, possessed of the power to deliver comrades from the direst of
	## afflictions — even the icy grip of death itself."
	##
	## Ele e o UNICO nome em `Identidades.CURANDEIROS`, e e isso que decide o
	## kit: sao tres curas contra duas ofensas, e as tres passam a linha de 1,0
	## que ninguem mais pode passar. Ficha conferida: MAT 43, MP 120 — a maior
	## anima do elenco, empatada com o Lucca —, DEF 25.
	##
	## O KIT ANTIGO JA TINHA OS NOMES CERTOS E OS NUMEROS ERRADOS. Os ajustes so
	## trocavam nome e tipo, e o resto vinha da base, que e a de um ladino de
	## adagas: "Cure" curava a UMA casa de distancia, "Holy" era golpe de
	## encostar, "Benediction" era uma cruz, e "Regen" dava +20% de ATAQUE — que
	## e o que a condicao `bencao` faz, e nao e regeneracao. Tudo agora vem
	## escrito por inteiro, sem herdar nada da base.
	##
	## Os nomes tambem sairam. Cure, Medica, Regen e Benediction sao nomes de
	## magia da Square, e a ADR-002 emendada deixa folclore e dominio publico e
	## nao o que a empresa inventou. "Bencao" tambem nao podia ficar: ja e o nome
	## da condicao de +20% de ataque, e o menu mostraria duas "Bencaos" que fazem
	## coisas diferentes.
	##
	## O QUE NAO VEIO: Raise, porque este motor nao traz ninguem de volta
	## (`TacticsBattle` diz com todas as letras: "nao ressuscita ninguem").
	## Regen, porque cura ao longo do tempo seria uma terceira familia de
	## condicao e `Condicoes` so tem DANO e MODIFICADOR, de proposito. E a linha
	## de lirios, porque medidor nao existe — a recarga faz esse papel.
	##
	## A CURA EM AREA PARA EM 1,00 contra 0,85 da Fada do Lucca, mesma forma,
	## mesmo alcance, e custa MENOS. Com 0,85 as duas seriam a mesma habilidade
	## com dois donos, e a regra de que a cura de verdade e do Reger seria so
	## uma frase.
	"reger_punhalada": {"nome": "Cura", "descricao": "A primeira coisa que um mago branco aprende, e a que ele mais usa. Alcanca quatro casas e passa da linha que so ele pode passar.", "tipo_no": SUPORTE, "tipo": "cura", "alvo": "aliado", "forma": "unico", "tamanho": 1, "alcance_min": 1, "alcance_max": 4, "custo_mp": 10.0, "poder": 1.20, "recarga": 1, "elemento": Elements.LUZ, "fx": "cura", "condicao": ""},
	"reger_passo_de_sombra": {"nome": "Luz que Fere", "descricao": "O ataque de quem nao tem ninguem para curar neste turno. Bate pouco na hora e continua queimando por tres turnos — ele nao precisa voltar ao alvo para o dano seguir.", "tipo_no": MAGIA, "tipo": "magico", "alvo": "inimigo", "forma": "unico", "tamanho": 1, "alcance_min": 2, "alcance_max": 4, "custo_mp": 8.0, "poder": 0.80, "recarga": 1, "elemento": Elements.LUZ, "fx": "eco", "condicao": "veneno"},
	"reger_gume_duplo": {"nome": "Clarão Santo", "descricao": "A luz abre em volta DELE, e nao a distancia: e a resposta do curandeiro a quem chegou perto demais. Quem estava colado para de andar, e a linha de tras respira.", "tipo_no": MAGIA, "tipo": "magico", "alvo": "tile", "forma": "losango", "tamanho": 1, "alcance_min": 0, "alcance_max": 0, "custo_mp": 16.0, "poder": 1.00, "recarga": 3, "elemento": Elements.LUZ, "fx": "eco", "condicao": "pes_de_gelo"},
	"reger_noite_curta": {"nome": "Cura em Círculo", "descricao": "Cai no meio da formacao e fecha todo mundo que estiver ali. Cura em area de curandeiro de verdade: mais que a Fada do Lucca, e mais barata.", "tipo_no": SUPORTE, "tipo": "cura", "alvo": "tile", "forma": "losango", "tamanho": 1, "alcance_min": 1, "alcance_max": 4, "custo_mp": 20.0, "poder": 1.00, "recarga": 3, "elemento": Elements.LUZ, "fx": "cura", "condicao": ""},
	"reger_carteada": {"nome": "Graça Plena", "descricao": "Devolve a vida inteira de um aliado de uma vez. A recarga mais longa dele: é o turno em que alguém estava a um golpe de cair e deixou de estar.", "tipo_no": ESPECIAL, "tipo": "cura", "alvo": "aliado", "forma": "unico", "tamanho": 1, "alcance_min": 1, "alcance_max": 4, "custo_mp": 30.0, "poder": 1.00, "recarga": 5, "elemento": Elements.LUZ, "fx": "cura", "condicao": "", "enche_vida": true},

	## Ronin — Lancer
	## --- Ronin, o lanceiro ------------------------------------------------
	##
	## Lancer e a classe que em XIV vira Dragoon, e existe nos dois sites; vale o
	## de XIV. A linha que decide o kit: "they descend upon the enemy with every
	## ounce of their bodies behind the blow. It is this PENETRATIVE power that
	## characterizes the dragoon."
	##
	## Ficha conferida: HP 312, MP 49, ATQ 43, DEF 29, AGI 20. Anima curta, entao
	## nada aqui passa de 16.
	##
	## O AEREO JA ESTA NO TRACO, e por isso o kit nao repete: Vento da uma casa a
	## mais de movimento e tira a penalidade de atacar de baixo. O que faltava era
	## o que so a lanca tem — ALCANCE DE HASTE e PERFURACAO. Por isso o golpe
	## barato dele alcanca duas casas, coisa que espada nenhuma do elenco faz, e a
	## Lanca Perfurante atravessa uma fila.
	##
	## O SALTO CAI INTEIRO NESTE MOTOR, e e o unico golpe de deslocamento da fonte
	## que cai: na fonte ele sobe, bate e "returns you to your original position
	## after the attack is made". Como o motor nao move ninguem por habilidade, um
	## golpe a distancia que deixa o Ronin onde estava e EXATAMENTE o Jump — nao
	## uma aproximacao dele. Elusive Jump e Winged Glide, que movem de verdade,
	## ficaram fora.
	##
	## O kit antigo tinha a Guarda do Dragao (guarda nele mesmo). Saiu: Dragoon
	## nao tem acao defensiva propria, e o turno dele e bater. Lance Charge e
	## Battle Litany, que aumentam dano e critico do proprio golpe, nao cabem numa
	## habilidade que acerta outra pessoa — a condicao pende em quem apanha.
	"ronin_guarda_aberta": {"nome": "Estocada Certeira", "descricao": "O primeiro movimento da haste, e o mais barato. Alcanca duas casas: o inimigo que achou que estava fora do alcance de uma arma branca estava errado.", "tipo_no": FISICO, "tipo": "fisico", "alvo": "inimigo", "forma": "unico", "tamanho": 1, "alcance_min": 1, "alcance_max": 2, "custo_mp": 5.0, "poder": 1.15, "recarga": 1, "elemento": Elements.FISICO, "fx": "arco", "condicao": ""},
	"ronin_revide": {"nome": "Salto", "descricao": "Sobe, cai sobre o alvo com o peso inteiro e volta para onde estava. Bate de longe sem sair da linha — e por isso nao abre a formacao.", "tipo_no": FISICO, "tipo": "fisico", "alvo": "inimigo", "forma": "unico", "tamanho": 1, "alcance_min": 2, "alcance_max": 4, "custo_mp": 10.0, "poder": 1.40, "recarga": 3, "elemento": Elements.FISICO, "fx": "arco", "condicao": ""},
	"ronin_talho_largo": {"nome": "Lança Perfurante", "descricao": "A ponta nao para no primeiro. Atravessa a fila inteira a frente dele, que e o poder que a fonte diz que define a classe.", "tipo_no": FISICO, "tipo": "fisico", "alvo": "tile", "forma": "linha", "tamanho": 3, "alcance_min": 1, "alcance_max": 1, "custo_mp": 12.0, "poder": 1.10, "recarga": 2, "elemento": Elements.FISICO, "fx": "arco", "condicao": ""},
	"ronin_golpe_de_misericordia": {"nome": "Estocada Rasgante", "descricao": "Entra torcendo e deixa a ferida aberta por tres turnos. Pelas costas entra mais fundo, como qualquer golpe deste jogo — e a fonte diz que e dali que ela deve vir.", "tipo_no": FISICO, "tipo": "fisico", "alvo": "inimigo", "forma": "unico", "tamanho": 1, "alcance_min": 1, "alcance_max": 2, "custo_mp": 12.0, "poder": 1.20, "recarga": 2, "elemento": Elements.FISICO, "fx": "arco", "condicao": "veneno"},
	"ronin_lamina_erguida": {"nome": "Queda da Serpe", "descricao": "Salta alto e desce em fogo sobre o alvo e sobre quem estiver em volta dele. O golpe maior do lanceiro, e o unico de area que cai a distancia.", "tipo_no": ESPECIAL, "tipo": "fisico", "alvo": "tile", "forma": "losango", "tamanho": 1, "alcance_min": 2, "alcance_max": 4, "custo_mp": 16.0, "poder": 1.60, "recarga": 4, "elemento": Elements.BRASA, "fx": "chama", "condicao": "queimadura"},

	## Thauan — Bardo Healer de buffs e debuffs
	## --- Thauan, o bardo -----------------------------------------------------
	##
	## Bard existe nos dois sites, entao vale o de XIV: os bardos vem dos arqueiros
	## que "cantavam no calor da batalha para fortalecer os companheiros". A
	## arma do Thauan e um violao, entao o kit e a METADE que canta; o arco fica
	## com a fonte.
	##
	## AS TRES CANCOES DE APOIO SAO `tipo: "mp"`, E NAO CURA. Decisao do cliente
	## em 12/09/2026: so o Reger tem magia de cura. `mp` segue pelo mesmo ramo de
	## apoio (so o proprio time, condicao aplicada igual) e devolve MP em PONTOS
	## fixos — com poder 0,10 isso e nada. Ou seja: a cancao da a condicao e nao
	## fecha ferida nenhuma, que e exatamente o que um bardo de suporte deve fazer
	## numa equipe em que curar e oficio de outro.
	##
	## O que veio da fonte: Mage's Ballad e Wanderer's Minuet (o grupo bate mais),
	## The Warden's Paean (tira o mal de um aliado, ou o protege se nao houver
	## nada para tirar), Troubadour (o grupo apanha menos), as mordidas (dano que
	## segue) e Apex Arrow (a linha grande). NAO veio: Repelling Shot move quem usa;
	## Nature's Minne aumenta cura recebida, que e cura; a Soul Voice e medidor.
	##
	## O Refrao Final fecha com o traco dele, Cacador de Ecos, que ja se descreve
	## "como um refrao final": 30% a mais em quem esta abaixo de metade da vida.
	"thauan_tiro_medido": {"nome": "Balada de Coragem", "descricao": "O refrao que a tropa canta junto. Quem esta na cruz em volta do alvo bate vinte por cento mais forte, e ninguem ganha vida com isso: a cancao anima, nao fecha ferida.", "tipo_no": SUPORTE, "tipo": "apoio", "alvo": "tile", "forma": "cruz", "tamanho": 1, "alcance_min": 0, "alcance_max": 3, "custo_mp": 8.0, "poder": 0.0, "recarga": 2, "elemento": Elements.ECO, "fx": "apoio", "condicao": "bencao"},
	"thauan_flecha_dupla": {"nome": "Acorde Dissonante", "descricao": "A nota errada de proposito, tocada na cara de quem nao devia ouvir. Bate pouco na hora e continua doendo por tres turnos.", "tipo_no": MAGIA, "tipo": "magico", "alvo": "inimigo", "forma": "unico", "tamanho": 1, "alcance_min": 2, "alcance_max": 4, "custo_mp": 10.0, "poder": 1.00, "recarga": 2, "elemento": Elements.ECO, "fx": "eco", "condicao": "veneno"},
	"thauan_flecha_farpada": {"nome": "Hino da Sentinela", "descricao": "Tira o mal de um aliado: veneno, queimadura, cegueira, tudo que e ruim sai, e o que era bom fica. Depois deixa guarda no lugar. Nao cura vida.", "tipo_no": SUPORTE, "tipo": "apoio", "alvo": "aliado", "forma": "unico", "tamanho": 1, "alcance_min": 0, "alcance_max": 4, "custo_mp": 12.0, "poder": 0.0, "recarga": 3, "elemento": Elements.ECO, "fx": "escudo", "condicao": "guarda", "limpa": true},
	"thauan_chuva_de_flechas": {"nome": "Cantiga de Muralha", "descricao": "Um ritmo firme que a formacao inteira acompanha. Todo mundo no losango apanha menos pelos tres turnos seguintes.", "tipo_no": SUPORTE, "tipo": "apoio", "alvo": "tile", "forma": "losango", "tamanho": 1, "alcance_min": 0, "alcance_max": 3, "custo_mp": 18.0, "poder": 0.0, "recarga": 4, "elemento": Elements.ECO, "fx": "escudo", "condicao": "guarda"},
	"thauan_tiro_de_cobertura": {"nome": "Refrão Final", "descricao": "O acorde que atravessa a fila inteira a frente dele. E o maior golpe do bardo, e com o Cacador de Ecos entra ainda mais fundo em quem ja estava caindo.", "tipo_no": ESPECIAL, "tipo": "magico", "alvo": "tile", "forma": "linha", "tamanho": 3, "alcance_min": 1, "alcance_max": 4, "custo_mp": 20.0, "poder": 1.45, "recarga": 4, "elemento": Elements.ECO, "fx": "eco", "condicao": ""},

	## Tico — Monge
	## --- Tico, o monge ------------------------------------------------------
	##
	## Monk existe nos dois sites, entao vale o de XIV: os monges "dominam os
	## centros de poder do corpo, o chakra", e com isso fazem o que nenhum corpo
	## faz. Decisao do cliente em 12/09/2026: monge completo. Ficha conferida:
	## ATQ 43, HP 298, DEF 28, AGI 26, MP 60 — um lutador, nao uma curandeira.
	##
	## O KIT ANTIGO ERA UMA CURANDEIRA DE LUZ COM NOMES DE MONGE POR CIMA. Os
	## ajustes trocavam nome e tipo, e o alcance vinha da base de magia: o Punho
	## Demolidor alcancava tres casas, o Chakra Explosivo saia de duas a cinco
	## casas de distancia, e a Sete Formas, que "atinge todos ao redor", caia a
	## tres casas dele. A Palma Radiante tinha `fx` de cura escrito no ajuste, e
	## o brilho verde caia no inimigo. Agora tudo vem por inteiro: punho e punho,
	## e o alcance e o do braco (o traco da ficha ainda soma o dele por cima).
	##
	## O MANTRA SAIU. Na fonte ele aumenta a cura recebida, e cura e do Reger
	## (decisao do cliente). No lugar entrou Riddle of Earth, o monge que planta
	## os pes e apanha menos — `tipo: "mp"` com poder 0,10, sem fechar ferida.
	##
	## O QUE NAO VEIO: as tres formas (Macaco, Raptor, Coeurl) sao um ciclo de
	## estados, e o chakra e medidor — a recarga faz o papel dos dois aqui.
	## Thunderclap move quem usa. Perfect Balance e Masterful Blitz sao o jogo de
	## medidor por inteiro; deles ficou o golpe final, no Chute Tornado.
	"tico_lanca_de_luz": {"nome": "Punho do Macaco", "descricao": "O primeiro golpe da primeira forma: rapido, barato e sem recarga longa. E com ele que a sequencia do monge comeca.", "tipo_no": FISICO, "tipo": "fisico", "alvo": "inimigo", "forma": "unico", "tamanho": 1, "alcance_min": 1, "alcance_max": 1, "custo_mp": 5.0, "poder": 1.15, "recarga": 1, "elemento": Elements.FISICO, "fx": "terra", "condicao": ""},
	"tico_aurora": {"nome": "Postura da Terra", "descricao": "Planta os pes, fecha a guarda e deixa o golpe vir. Nao cura: e o turno em que o monge decide apanhar menos em vez de bater.", "tipo_no": DEFESA, "tipo": "apoio", "alvo": "aliado", "forma": "unico", "tamanho": 1, "alcance_min": 0, "alcance_max": 0, "custo_mp": 8.0, "poder": 0.0, "recarga": 3, "elemento": Elements.FISICO, "fx": "escudo", "condicao": "guarda"},
	"tico_mao_que_fecha": {"nome": "Punho Demolidor", "descricao": "Entra onde a armadura cede e deixa o estrago trabalhando por dentro: o alvo continua perdendo vida por três turnos.", "tipo_no": FISICO, "tipo": "fisico", "alvo": "inimigo", "forma": "unico", "tamanho": 1, "alcance_min": 1, "alcance_max": 1, "custo_mp": 12.0, "poder": 1.40, "recarga": 2, "elemento": Elements.FISICO, "fx": "terra", "condicao": "veneno"},
	"tico_julgamento_claro": {"nome": "Quebra-Rocha", "descricao": "Bate o punho no chao e a onda pega todo mundo que estava colado nele. E o que tira o monge de um cerco.", "tipo_no": FISICO, "tipo": "fisico", "alvo": "tile", "forma": "cruz", "tamanho": 1, "alcance_min": 0, "alcance_max": 0, "custo_mp": 14.0, "poder": 1.15, "recarga": 3, "elemento": Elements.FISICO, "fx": "terra", "condicao": ""},
	"tico_manto_de_manha": {"nome": "Chute Tornado", "descricao": "O golpe final da sequência: gira o corpo inteiro num chute só, num alvo só. O maior número do monge, e a recarga mais longa.", "tipo_no": ESPECIAL, "tipo": "fisico", "alvo": "inimigo", "forma": "unico", "tamanho": 1, "alcance_min": 1, "alcance_max": 1, "custo_mp": 16.0, "poder": 1.80, "recarga": 5, "elemento": Elements.FISICO, "fx": "terra", "condicao": ""},

	## --- Mirim, o alquimista ------------------------------------------------
	##
	## Chemist so existe no Tactics, entao vale o de Tactics: a classe dos itens.
	## Mirim entra na vaga do Vicent (ADR-017) por decisao do cliente em
	## 13/09/2026, que fechou tres coisas antes do kit:
	##   - SEM CURA. O nucleo da fonte e Pocao, X-Pocao, Pena de Fenix e
	##     Auto-Pocao, e cura e so do Reger. Fica a metade que nao fecha ferida.
	##   - MP, como os outros. Os frascos sao da mochila dele e custam anima e
	##     recarga; nenhum item da bolsa do grupo e gasto.
	##   - O ataque basico e o frasco arremessado. Ele era "so dano bruto, sem
	##     condicao" ate 30/09/2026; hoje o frasco arremessado E o veiculo do
	##     status, e a condicao e o ponto dele.
	##
	## ATENCAO: o paragrafo que estava aqui descrevia os cinco nos como eteres e
	## limpezas subindo na ordem de preco da fonte. ISSO ACABOU EM 30/09/2026,
	## quando o cliente fez dele o DEBUFFER — quatro dos cinco passaram a mirar o
	## inimigo, e o bloco logo abaixo conta a troca. O que sobrou daquele desenho
	## e uma linha so, o `mirim_eter`.
	##
	## O que continua valendo daquele paragrafo, porque e do motor e nao do kit:
	## em `tipo: "mp"` o `poder` e MP ABSOLUTO (`TacticalCombat.resolver_mp`), e
	## por isso o Eter comeca a UMA casa — em si mesmo, um frasco de 6 que
	## devolve 20 seria anima infinita.
	##
	## O motor limpa todas as condicoes ruins de uma vez (`limpar_condicoes`),
	## entao Antidoto, Colirio e Erva do Eco da fonte sao UMA coisa so — e ela
	## e a assinatura dele, em `Identidades`, e nao um no da roda.
	##
	## fx "frasco" nao tem ramo em `BattleFX.habilidade` de proposito: cai no
	## clarao com anel, e nao na coluna branca de "cura", que diria na tela
	## que o frasco fecha ferida.
	##
	## O QUE NAO VEIO: as quatro pocoes, a Pena de Fenix e a Auto-Pocao (cura e
	## do Reger; e o jogo nao ressuscita). Arremessar Itens virou o TRACO dele
	## (alcance dos itens da bolsa), e nao habilidade. Beijo de Donzela e Agulha
	## de Ouro curam sapo e pedra, que nao existem aqui. Troca de equipamento,
	## Salvaguarda e Cacador de Tesouro nao tem sistema em batalha — e o roubo
	## ja e a identidade do Juka.
	"mirim_eter": {"id": "mirim_eter", "nome": "Éter", "descricao": "Um frasco azul jogado na mao de quem conjura. Devolve vinte de anima. Nao fecha ferida.", "tipo_no": SUPORTE, "tipo": "mp", "alvo": "aliado", "forma": "unico", "tamanho": 1, "alcance_min": 1, "alcance_max": 3, "custo_mp": 6.0, "poder": 20.0, "recarga": 2, "elemento": Elements.FISICO, "fx": "frasco", "cor": Color(0.52, 0.74, 0.98), "condicao": ""},
	## --- O MIRIM E O DEBUFFER (cliente, 30/09/2026) -------------------------
	##
	## Ordem do cliente: "de ao Mirim as habilidades de debuff". O kit que estava
	## aqui NAO era isso, e a medida e do instrumento
	## (`scripts/previews/_medir_cura_e_status.gd`): SETE tecnicas montadas, ZERO
	## penduravam status ruim. Dois eteres, um elixir e tres limpezas, tudo
	## virado para o PROPRIO time. Ele era um sacristao de frascos.
	##
	## As QUATRO abaixo passam a mirar o INIMIGO. Tres saem porque eram
	## repeticao, e nao porque faltou espaco:
	##   - Remedio e Agua Benta eram LIMPEZA, e limpeza e a ASSINATURA dele
	##     (Antidoto, em `Identidades`). Era a mesma coisa tres vezes. O que se
	##     perde de verdade e a limpeza em AREA.
	##   - Eter Concentrado era o Eter com numero maior.
	## O `mirim_eter` do anel 2 FICA, e e a unica coisa que ele ainda faz pelo
	## time: a fonte e a classe dos frascos, e alquimista que nao da anima
	## nenhuma nao tem kit. Anima em quantidade mora na bolsa (Essencia Clara,
	## 45) — o mesmo desenho da ADR-024, em que o item entrega e o heroi nao.
	##
	## ## POR QUE TODO FRASCO E `fisico`
	##
	## Frasco arremessado nao e conjuracao: sai do braco dele, e o traco e Braco
	## de Boticario. Sendo `fisico`, o kit NAO morre sob `silencio` e NAO volta
	## na cara pelo `reflexo` do Carbunculo — vidro de fuligem ricocheteando num
	## espelho de magia seria o motor vazando para dentro da ficcao.
	##
	## ## OS STATUS SAO DE FAMILIA `MODIFICADOR`, E ISSO E DE PROPOSITO
	##
	## Medido: imunidade elemental zera a FATIA de veneno e queimadura
	## (`Condicoes.fatia_de_dano`) e nao encosta em `MODIFICADOR`. Um debuffer
	## feito de veneno apagaria contra chefe imune a sombra; um feito de
	## cegueira, silencio e fragilidade vale contra qualquer um — e vale sem
	## depender da decisao de imunidade, que ainda esta com o cliente. Veneno
	## tambem ja e do Thauan (Acorde Dissonante).
	##
	## Cada uma presta um servico que nenhuma outra presta: fuligem tira o soco
	## (defensivo, em area), breu cala o conjurador (cirurgico, num alvo) e
	## ferrugem abre a guarda para o time bater (ofensivo, em area).
	##
	## ## OS IDS NAO DIZEM MAIS O NOME DA HABILIDADE — LEIA ANTES DE SE CONFUNDIR
	##
	## `mirim_remedio` e o Frasco de Fuligem. `mirim_agua_benta` e o Frasco de
	## Breu. `mirim_eter_concentrado` e o Frasco de Ferrugem. `mirim_elixir` e o
	## Frasco de Vitriolo. Nenhum desses ids descreve o que a tecnica faz hoje.
	##
	## Foi de proposito: o id e CHAVE DE SAVE. Ele aparece em
	## `CharacterProgress.adquiridos`, e trocar o id aposentaria o no na rede de
	## quem ja jogou — o heroi perderia a tecnica que estava acesa. E o mesmo
	## motivo pelo qual as do Bill se chamam `bill_meia_lua` sendo guarda, as do
	## Lucca `lucca_ultimo_capitulo` sendo o Golem, e as do Bradesko `bradesco_*`
	## sendo contas de nivel.
	##
	## Efeito colateral que enganou a conferencia de 30/09/2026: como o id nao
	## mudou, a regeracao da folha NAO produz PNG novo — so o manifesto e o
	## LEIA-ME trocam de nome. Diff sem PNG e o esperado, e nao sinal de que o
	## gerador deixou de rodar.
	##
	## (Este aviso mora AQUI, e nao no `LEIA-ME.md` da pasta de arte: aquele
	## arquivo e gerado inteiro pelo `gera_animacoes_habilidades.py`, e nota
	## escrita a mao nele morre na proxima regeracao.)
	##
	## `fx` continua "frasco": `AnimacoesHabilidade.familia_de_desenho` manda
	## frasco para o desenho de frasco, e apoio sem isso cai num generico sem
	## desenho (ADR-022).
	"mirim_remedio": {"id": "mirim_remedio", "nome": "Frasco de Fuligem", "descricao": "Estoura uma nuvem de fuligem oleosa no meio deles. Quem respira aquilo nao acha mais o alvo: o soco sai pela metade.", "tipo_no": SUPORTE, "tipo": "fisico", "alvo": "tile", "forma": "losango", "tamanho": 1, "alcance_min": 1, "alcance_max": 3, "custo_mp": 12.0, "poder": 0.45, "recarga": 3, "elemento": Elements.FISICO, "fx": "frasco", "cor": Color(0.42, 0.40, 0.48), "condicao": "cegueira"},
	"mirim_agua_benta": {"id": "mirim_agua_benta", "nome": "Frasco de Breu", "descricao": "Breu quente na boca de quem conjura. A palavra sai grossa, e a magia sai pela metade.", "tipo_no": SUPORTE, "tipo": "fisico", "alvo": "inimigo", "forma": "unico", "tamanho": 1, "alcance_min": 1, "alcance_max": 3, "custo_mp": 12.0, "poder": 0.50, "recarga": 3, "elemento": Elements.FISICO, "fx": "frasco", "cor": Color(0.58, 0.56, 0.70), "condicao": "silencio"},
	"mirim_eter_concentrado": {"id": "mirim_eter_concentrado", "nome": "Frasco de Ferrugem", "descricao": "Agua-forte destilada tres vezes. Come a couraca de quem esta no losango e deixa a guarda aberta para o resto do grupo.", "tipo_no": SUPORTE, "tipo": "fisico", "alvo": "tile", "forma": "losango", "tamanho": 1, "alcance_min": 1, "alcance_max": 3, "custo_mp": 18.0, "poder": 0.55, "recarga": 4, "elemento": Elements.FISICO, "fx": "frasco", "cor": Color(0.86, 0.45, 0.45), "condicao": "fragilidade"},
	## O CAPSTONE SUBSTITUIU UM RESTAURO DE 999 DE MP, e a troca foi pensada —
	## aprovada pelo cliente em 30/09/2026, e nao esquecimento de quem passou
	## por aqui.
	##
	## Aqui morava a Quintessencia: enchia a anima INTEIRA de um aliado e
	## limpava tudo de cima dele. Ela saiu por duas razoes, e a segunda e a que
	## pesa:
	##   1. anima em quantidade mora na BOLSA (Essencia Clara, 45), que e o
	##      mesmo desenho que a ADR-024 deu para a cura — o item entrega, o
	##      heroi nao. Um capstone que faz o servico de um item comprado nao e
	##      capstone.
	##   2. um debuffer cujo melhor no ajuda o PROPRIO time nao e um debuffer.
	##      O remate de cada heroi e onde a identidade dele fica mais nitida, e
	##      o do Mirim estava dizendo "sacristao".
	##
	## O que entra no lugar e CONTROLE, e nao mais um corte de atributo: pes de
	## gelo derruba o andar a 0,35 no LOSANGO 2 — a maior area que ele alcanca,
	## a mesma do Chamado do Fim do Lucca e do Teorema do Bradesko. A formacao
	## inimiga para onde estava, e quem escolhe o terreno passa a ser o grupo.
	## E vale contra qualquer chefe: `MODIFICADOR` nao passa por resistencia.
	"mirim_elixir": {"id": "mirim_elixir", "nome": "Frasco de Vitríolo", "descricao": "O frasco guardado para o pior momento. A poca se espalha e endurece nos pes de quem pisou: a formacao inteira fica onde estava.", "tipo_no": ESPECIAL, "tipo": "fisico", "alvo": "tile", "forma": "losango", "tamanho": 2, "alcance_min": 1, "alcance_max": 3, "custo_mp": 26.0, "poder": 0.70, "recarga": 5, "elemento": Elements.FISICO, "fx": "frasco", "cor": Color(0.66, 0.88, 0.98), "condicao": "pes_de_gelo"},
}


## A tabela de habilidades com a camada de identidade JÁ APLICADA.
##
## `HABILIDADES` é a base e `AJUSTES_DE_IDENTIDADE` é a correção por cima dela:
## é o segundo que decide o nome que o jogador lê. Quem varrer só o primeiro vê
## 77 nomes que não existem mais e não vê nenhum dos que existem.
##
## Foi exatamente o que aconteceu com `CatalogoDeHabilidades`: ele listava
## `HABILIDADES` cru, e a busca por nome não achava "Mina Incendiária" nem
## nenhuma outra renomeada. O defeito é o mesmo que aquela classe foi escrita
## para impedir — uma tabela existindo fora da lista de quem procura —, só que
## desta vez a tabela que faltava era uma CAMADA da tabela já listada.
##
## Monta na hora, e isso é de propósito: uma cópia guardada divergiria da base
## em silêncio no dia em que alguém editasse uma das duas. Os chamadores são
## ferramenta e teste, e nenhum está em laço de quadro.
static func habilidades_do_grid() -> Dictionary:
	var saida := {}
	for id: String in HABILIDADES:
		saida[id] = habilidade_do_grid(id)
	## Um ajuste pode nomear um id que a base não tem. A entrada passa a ser a
	## própria correção, e continua tendo de ser achável pelo nome.
	for id_ajuste: String in AJUSTES_DE_IDENTIDADE:
		if not saida.has(id_ajuste):
			saida[id_ajuste] = habilidade_do_grid(id_ajuste)
	return saida


static func habilidade_do_grid(id: String) -> Dictionary:
	## O DEGRAU não está na tabela: ele é CALCULADO do kit de quem o usa (ver
	## abaixo). Entra por aqui para que toda a interface e toda a batalha o
	## achem pelo mesmo caminho das outras.
	var dono := heroi_do_degrau(id)
	if dono != "":
		return degrau_de(dono)
	var base: Dictionary = HABILIDADES.get(id, {}).duplicate(true)
	base.merge(AJUSTES_DE_IDENTIDADE.get(id, {}), true)
	return base


## --- O DEGRAU DE CUSTO ZERO (cliente, 12/10/2026) -----------------------------
##
## ## Por que existe
##
## Com o desgaste severo, ficar sem ânima passou a ser a experiência normal do
## fim de uma descida. E **nenhuma das 261 habilidades do jogo custa zero** —
## 184 aqui nos kits, 77 no livro de papéis de bicho. Então a ânima acabar não
## enfraquece o herói: **apaga o kit inteiro de uma vez**. O Mirim seco deixa de
## ser alquimista e vira um boneco que dá socos; o Reger seco leva junto a cura
## do grupo. Não existe o degrau barato de reserva que o gênero costuma ter.
##
## O degrau é esse degrau: **uma habilidade de custo zero por herói, no núcleo
## do tabuleiro** — que já vem adquirido por todos, então ninguém compra nada.
##
## ## Os números NÃO são escolhidos: são derivados
##
## Dezesseis números a dedo precisariam de uma régua separada, e régua separada
## drena do conteúdo com o tempo. Aqui a conta **é** a fonte:
##
##   referência  a habilidade mais barata do próprio herói que não cura e que
##               DIFERE DO ATAQUE BÁSICO em alcance, elemento, área ou condição
##   poder       `DEGRAU_FRACAO` do poder dela
##   recarga     a dela MAIS UM, com piso `DEGRAU_RECARGA_MINIMA`
##   o resto     herdado inteiro — forma, alvo, alcance, elemento, condição, fx
##
## **"A mais barata que DIFERE", e não "a mais barata":** o degrau não concorre
## com a habilidade de onde veio, concorre com o **ataque básico**, que é grátis,
## imediato e vale poder 1,0 (`TacticsBattle.atacar`). Diferir só em FORÇA faria
## o degrau perder para o soco por construção, qualquer que fosse a fração —
## medido: pela mais barata simples, o da Lu, do Tico e do Niwa era soco pior com
## outro nome. Pela que difere, os dezesseis fazem algo que o soco não faz.
##
## **A recarga é o freio, e a invariante é ela:** o degrau é SEMPRE mais raro que
## a habilidade paga de onde veio. **Pagar compra frequência.** Sem isso, cortar
## o poder pela metade não freia nada quando o valor da habilidade é a condição —
## 55% do dano, 100% da cegueira, todo turno. O piso de 2 morde num caso real: a
## referência do Alan tem recarga ZERO, e sem ele o degrau dele sairia de graça e
## repetível, que é o pior caso possível.
##
## Teto na recarga foi considerado e RECUSADO: qualquer teto faz o degrau de quem
## já tem referência lenta EMPATAR com ela, e empate é o fim da invariante. E o
## peso do "+1" é relativo, não absoluto — Juka paga +100%, Mirim +33%: quem já
## era lento paga menos, não mais.
##
## **Nenhum degrau cura**, e isso é regra e não gosto: cura de graça numa luta de
## 16 a 22 rodadas é sustentação infinita, e o desgaste de vida deixaria de
## existir. A seleção pula `tipo == "cura"`.
const DEGRAU_PREFIXO := "degrau_"
const DEGRAU_FRACAO := 0.55
const DEGRAU_RECARGA_MINIMA := 2
## A faixa em que `poder` é multiplicador e não valor absoluto. O Éter do Mirim
## marca `poder` 20,0, que é ânima devolvida: sem este corte, o degrau dele sairia
## com poder 11.
const DEGRAU_PODER_MINIMO := 0.30
const DEGRAU_PODER_MAXIMO := 3.00

## O nome e a descrição de cada degrau — a única parte escrita à mão, porque é
## texto que o jogador lê. Cada um ecoa a habilidade de onde o degrau veio, em
## tom mais humilde: é a assinatura do herói a meia força.
const DEGRAU := {
	"Lu": {"id": "degrau_lu", "nome": "Faca de Sobra",
		"descricao": "A lâmina que ela não aponta para ninguém importante."},
	"Bill": {"id": "degrau_bill", "nome": "Toque de Repique",
		"descricao": "Um repique curto, só para lembrar que ele está ali."},
	"Reger": {"id": "degrau_reger", "nome": "Fagulha do Ofício",
		"descricao": "O resto de luz que fica na mão depois do trabalho."},
	"Mirim": {"id": "degrau_mirim", "nome": "Frasco Rachado",
		"descricao": "O frasco que vazou no bolso. Ainda estoura, e ainda cega."},
	"Kobbin": {"id": "degrau_kobbin", "nome": "Sussurro de Esquina",
		"descricao": "Meia ameaça dita baixo, e o outro já não enxerga direito."},
	"Juka": {"id": "degrau_juka", "nome": "Tiro de Aviso",
		"descricao": "Passa raspando na perna. Serve mais para atrasar que para ferir."},
	"Ronin": {"id": "degrau_ronin", "nome": "Ponta Seca",
		"descricao": "A ponta sem impulso, só o alcance do braço estendido."},
	"Bradesko": {"id": "degrau_bradesko", "nome": "Conta de Padaria",
		"descricao": "A conta rápida, feita de cabeça, que ainda assim fecha em cima de todos."},
	"Léo": {"id": "degrau_leo", "nome": "Lasca do Juramento",
		"descricao": "Uma lasca da lâmina jurada, atirada sem cerimônia."},
	"Gabideus": {"id": "degrau_gabideus", "nome": "Ponta da Corda",
		"descricao": "Só a ponta da laçada, jogada para marcar distância."},
	"Thauan": {"id": "degrau_thauan", "nome": "Corda Solta",
		"descricao": "Uma corda desafinada de propósito. Incomoda mais do que soa."},
	"Alan": {"id": "degrau_alan", "nome": "Tiro de Sobra",
		"descricao": "O último da cadência, disparado sem mirar duas vezes."},
	"MV": {"id": "degrau_mv", "nome": "Risco da Sentença",
		"descricao": "O risco no chão antes da sentença. Já congela os pés de quem leu."},
	"Tico": {"id": "degrau_tico", "nome": "Cutucão",
		"descricao": "Nem soco nem golpe: um cutucão sujo, com o que estiver na unha."},
	"Niwa": {"id": "degrau_niwa", "nome": "Talho Raso",
		"descricao": "Corte raso que não derruba ninguém, mas abre o que não fecha sozinho."},
	"Lucca": {"id": "degrau_lucca", "nome": "Página Rasgada",
		"descricao": "Meia página do pacto. Vem o que couber nela, e vai embora logo."},
}


## O id do degrau deste herói, ou "" se ele não tem.
static func degrau_id(quem: String) -> String:
	var d: Variant = DEGRAU.get(quem, null)
	return "" if d == null else String((d as Dictionary)["id"])


## De quem é este id de degrau, ou "" se não for um.
static func heroi_do_degrau(id: String) -> String:
	if not id.begins_with(DEGRAU_PREFIXO):
		return ""
	for quem: String in DEGRAU:
		if degrau_id(quem) == id:
			return quem
	return ""


## EM QUE esta habilidade difere do ataque básico (poder 1,0, físico, custo
## zero, alcance 1, alvo único, sem condição). Vazia quer dizer "é o soco com
## outro nome".
static func difere_do_soco(h: Dictionary) -> Array[String]:
	var dif: Array[String] = []
	if int(h.get("alcance_max", 1)) > 1:
		dif.append("alcance")
	if h.get("elemento", Elements.FISICO) != Elements.FISICO:
		dif.append("elemento")
	if String(h.get("forma", "unico")) != "unico" or int(h.get("tamanho", 1)) > 1:
		dif.append("area")
	if String(h.get("condicao", "")) != "":
		dif.append("condicao")
	return dif


## A habilidade de onde o degrau deste herói é derivado. Vazia se não houver.
static func referencia_do_degrau(quem: String) -> Dictionary:
	var melhor := {}
	for anel in range(0, 6):
		for item: Variant in conteudo_pessoal(quem, anel):
			var par := item as Array
			if par.size() < 2 or String(par[0]) != "skill":
				continue
			var h := habilidade_do_grid(String(par[1]))
			if h.is_empty() or String(h.get("tipo", "")) == "cura":
				continue
			var p := float(h.get("poder", 0.0))
			if p < DEGRAU_PODER_MINIMO or p > DEGRAU_PODER_MAXIMO:
				continue
			if difere_do_soco(h).is_empty():
				continue
			if melhor.is_empty() or float(h["custo_mp"]) < float(melhor["custo_mp"]):
				melhor = h
	return melhor


## O degrau montado: a referência inteira, com custo zero, poder cortado,
## recarga subida, e nome e descrição próprios.
static func degrau_de(quem: String) -> Dictionary:
	var ficha: Variant = DEGRAU.get(quem, null)
	if ficha == null:
		return {}
	var ref := referencia_do_degrau(quem)
	if ref.is_empty():
		push_error("NodeCatalog: %s não tem referência para o degrau." % quem)
		return {}
	var d := ref.duplicate(true)
	d["id"] = String((ficha as Dictionary)["id"])
	d["nome"] = String((ficha as Dictionary)["nome"])
	d["descricao"] = String((ficha as Dictionary)["descricao"])
	d["custo_mp"] = 0.0
	d["poder"] = snappedf(float(ref.get("poder", 0.0)) * DEGRAU_FRACAO, 0.01)
	d["recarga"] = maxi(DEGRAU_RECARGA_MINIMA, int(ref.get("recarga", 1)) + 1)
	return d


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

## A HABILIDADE custa o dobro do nó de atributo do mesmo anel (cliente,
## 19/09/2026: "que os jogadores tenham que batalhar para conseguir avançar").
##
## Antes daqui, as cinco técnicas de um herói custavam 10 BP somadas, e o grupo
## entra em campo no nível 8 com 12: tudo estava comprado antes da primeira
## luta. O atributo continua barato de propósito — ele é o que se compra
## enquanto a próxima técnica não cabe, e é o que faz a espera render alguma
## coisa em vez de ser só espera.
const MULTIPLICADOR_DE_HABILIDADE := 2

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
## A roda do Bill e a unica mais funda que as outras quinze, e ela cabe na
## ADR-004 por um no: os aneis 1 a 6 sao os mesmos dos demais (32 nos, cobrados
## por `ProgressionTests` em todo personagem), mais a Semente da 33, e o teto da
## decisao e 35. Sobram DOIS — e e por isso que a profundidade propria dele e um
## anel de dois, e nao dois aneis.
##
## Antes daqui morava a lista inteira das acoes do Sage de Final Fantasy XIV,
## 61 nomes literais, e os dez aneis de doze nos existiam para caber nela. Isso
## era a Pendencia G: violava a ADR-002 (nenhum nome de Final Fantasy entra no
## projeto, que e o que permite publicar o jogo) e a ADR-004 (25 a 35 nos por
## heroi) ao mesmo tempo, e era a causa das unicas tres falhas da suite — as
## cinco tecnicas de verdade do Bill ficavam orfas, a arvore fechava 97 de 121
## e todo anel repetia atributo.
##
## A classe continua sendo a da tabela; o que saiu foi o NOME copiado. O kit
## abaixo e o mesmo papel lido pela arma dele, que e espada curva: o anteparo do
## Bill nao e magia de luz, e o gume passando na frente de quem ele protege.
## Quantas TECNICAS cada anel entrega, para quem nao segue a regra comum.
##
## A regra comum e uma por anel a partir do segundo, e o ultimo anel leva a
## sobra. Ela aguenta cinco tecnicas, aguentou as sete do Bill, e NAO aguenta as
## dezesseis do Lucca: pela sobra, o anel 6 dele receberia doze invocacoes de
## uma vez e viraria um anel de treze nos onde o desenho pede quatro. Como
## `posicao_pessoal` distribui os nos pelo tamanho do que chega, a roda deixaria
## de ser a roda.
##
## Entao quem tem lista longa diz onde ela cai. A soma tem de bater com o numero
## de tecnicas da pessoa, e cada anel tem de sobrar espaco para atributo — os
## nos de forca, arcano e guarda sao o motivo de a roda existir, e uma roda so
## de magia seria uma lista de compras.
const HABILIDADES_POR_ANEL := {
	## Quatro, quatro, tres, tres, duas. As baratas em baixo e as caras em cima,
	## que e a ordem em que a fonte as vende.
	"Lucca": [0, 0, 4, 4, 3, 3, 2],
}

## Os dezesseis personagens jogaveis tem uma roda privada. As rodas nunca
## compartilham nos, arestas, BP ou habilidades.
const PERSONAGENS_COM_GRID := [
	"Kobbin", "Juka", "Ronin", "Lu", "Bill", "Bradesko", "Léo",
	"Reger", "Gabideus", "Thauan", "Alan", "MV", "Lucca",
	"Tico", "Niwa", "Mirim",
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
	## A ORDEM aqui e o que decide o anel de cada tecnica: a lista e achatada e
	## lida em sequencia a partir do anel 2. Cinco, como os outros quinze
	## (cliente, 16/09/2026): o Sage de XIV sem cura — marca, escudo, ataque e
	## as duas cascas.
	"Bill": [
		[],
		[[MOBILIDADE, "agi", 3], [FISICO, "atk", 3],
			[ESPECIAL, "luk", 3], [DEFESA, "mhp", 18]],
		[[MOBILIDADE, "agi", 4], ["skill", "bill_meia_lua"], [FISICO, "atk", 4],
			[ESPECIAL, "luk", 4], [DEFESA, "mhp", 22]],
		[[MOBILIDADE, "agi", 5], ["skill", "bill_fio_torto"], [FISICO, "atk", 5],
			[ESPECIAL, "luk", 5], [DEFESA, "mhp", 26]],
		[[MOBILIDADE, "agi", 6], ["skill", "bill_repique"],
			[FISICO, "atk", 6], [DEFESA, "mhp", 30]],
		[["skill", "bill_crescente_dobrado"], ["skill", "bill_lua_nova"],
			[MOBILIDADE, "agi", 8]],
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
	## Mesma correcao da Niwa: estes literais so pintam a roda, e eram de ladino
	## (agilidade e sorte), herdados do Reger de adagas. O perfil dele entrega
	## arcano e anima, e a roda agora tem essa cor. Nenhuma tecnica mudou de anel.
	"Reger": [
		[],
		[[MAGIA, "mat", 3], [MAGIA, "mmp", 3],
			[FISICO, "atk", 3], [SUPORTE, "mdf", 3]],
		[[MAGIA, "mat", 4], ["skill", "reger_punhalada"], [MAGIA, "mmp", 4],
			[FISICO, "atk", 4], [SUPORTE, "mdf", 4]],
		[[MAGIA, "mat", 5], ["skill", "reger_passo_de_sombra"], [MAGIA, "mmp", 5],
			[FISICO, "atk", 5], [SUPORTE, "mdf", 5]],
		[[MAGIA, "mat", 6], ["skill", "reger_gume_duplo"],
			[MAGIA, "mmp", 6], [FISICO, "atk", 6]],
		[["skill", "reger_noite_curta"], ["skill", "reger_carteada"], [MAGIA, "mat", 8]],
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
	## Mesma correcao de Niwa, Reger e Tico: estes literais so pintam a roda. Eram
	## arcano e anima, herdados do Vicent mago do mar; o perfil dele e de tanque
	## (defesa, vida, ataque). Nenhuma tecnica mudou de anel.
	## Os nos de atributo desta lista NAO viram no de verdade — quem manda neles
	## e o perfil da pessoa —, mas a CONTAGEM deles pinta a roda
	## (`ProgressionScreen._cor_da_roda`). Eram MAGIA, herdados da Niwa maga de
	## gelo, e a roda de uma samurai de ATQ 44 saia roxa de arcano. Viraram os
	## atributos que o perfil dela de fato entrega. Nenhuma tecnica mudou de anel.
	"Niwa": [
		[],
		[[FISICO, "atk", 3], [ESPECIAL, "luk", 3], [MOBILIDADE, "agi", 3], [DEFESA, "mhp", 18]],
		[[FISICO, "atk", 4], ["skill", "niwa_lasca"], [ESPECIAL, "luk", 4],
			[MOBILIDADE, "agi", 4], [DEFESA, "mhp", 22]],
		[[FISICO, "atk", 5], ["skill", "niwa_geada"], [ESPECIAL, "luk", 5],
			[MOBILIDADE, "agi", 5], [DEFESA, "mhp", 26]],
		[[FISICO, "atk", 6], ["skill", "niwa_estilhaco"],
			[ESPECIAL, "luk", 6], [MOBILIDADE, "agi", 6]],
		[["skill", "niwa_inverno"], ["skill", "niwa_mudez_branca"], [FISICO, "atk", 8]],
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
	## Mesma correcao da Niwa e do Reger: estes literais so pintam a roda. Eram
	## arcano e anima, herdados da Tico curandeira; o perfil dela entrega forca e
	## agilidade. Nenhuma tecnica mudou de anel.
	"Tico": [
		[],
		[[FISICO, "atk", 3], [SUPORTE, "mdf", 3], [MOBILIDADE, "agi", 8], [DEFESA, "mhp", 18]],
		[[FISICO, "atk", 4], ["skill", "tico_lanca_de_luz"], [SUPORTE, "mdf", 4],
			[MOBILIDADE, "agi", 10], [DEFESA, "mhp", 22]],
		[[FISICO, "atk", 5], ["skill", "tico_aurora"], [SUPORTE, "mdf", 5],
			[MOBILIDADE, "agi", 12], [DEFESA, "mhp", 26]],
		[[FISICO, "atk", 6], ["skill", "tico_mao_que_fecha"],
			[SUPORTE, "mdf", 6], [MOBILIDADE, "agi", 14]],
		[["skill", "tico_julgamento_claro"], ["skill", "tico_manto_de_manha"],
			[FISICO, "atk", 8]],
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
	## O Lucca e o unico que nao entrega UMA tecnica por anel: sao dezesseis
	## invocacoes, e a repartição delas esta em `HABILIDADES_POR_ANEL`. Os
	## nos de atributo continuam aqui e continuam MAGIA na maioria — e esta
	## contagem, e nao um campo a parte, que pinta a roda dele de arcano.
	"Lucca": [
		[],
		[[MAGIA, "mat", 3], [MAGIA, "mmp", 8], [ESPECIAL, "luk", 3], [SUPORTE, "mdf", 3]],
		[["skill", "lucca_chamado_duende"], ["skill", "lucca_chamado_shiva"],
			["skill", "lucca_chamado_perun"], ["skill", "lucca_pagina_marcada"],
			[MAGIA, "mat", 4], [MAGIA, "mmp", 10]],
		[["skill", "lucca_nota_de_rodape"], ["skill", "lucca_chamado_titan"],
			["skill", "lucca_chamado_carbunculo"], ["skill", "lucca_erro_util"],
			[MAGIA, "mat", 5], [MAGIA, "mmp", 12]],
		[["skill", "lucca_ultimo_capitulo"], ["skill", "lucca_chamado_lich"],
			["skill", "lucca_chamado_salamandra"],
			[MAGIA, "mat", 6], [MAGIA, "mmp", 14]],
		[["skill", "lucca_chamado_leviata"], ["skill", "lucca_chamado_odin"],
			["skill", "lucca_chamado_bahamut"], [MAGIA, "mat", 7]],
		[["skill", "lucca_chamado_ciclope"], ["skill", "lucca_indice_remissivo"],
			[MAGIA, "mat", 8]],
	],
	## Literais que so pintam a roda: anima, sorte, resistencia e agilidade,
	## o que o perfil de suporte fragil dele entrega. Os eteres na base, o
	## Elixir no remate.
	"Mirim": [
		[],
		[[MAGIA, "mmp", 8], [ESPECIAL, "luk", 3], [SUPORTE, "mdf", 3], [MOBILIDADE, "agi", 3]],
		[[MAGIA, "mmp", 10], ["skill", "mirim_eter"], [ESPECIAL, "luk", 4],
			[SUPORTE, "mdf", 4], [MOBILIDADE, "agi", 4]],
		[[MAGIA, "mmp", 12], ["skill", "mirim_remedio"], [ESPECIAL, "luk", 5],
			[SUPORTE, "mdf", 5], [MOBILIDADE, "agi", 5]],
		[[MAGIA, "mmp", 14], ["skill", "mirim_agua_benta"],
			[ESPECIAL, "luk", 6], [SUPORTE, "mdf", 6]],
		[["skill", "mirim_eter_concentrado"], ["skill", "mirim_elixir"],
			[MAGIA, "mmp", 16]],
	],
}


## A classe vem dos recursos em `data/characters`. Ela manda nos atributos e
## nas passivas da roda; as cinco tecnicas pessoais continuam contando a arma,
## o elemento e a personalidade de cada heroi.
const CLASSE_DO_GRID := {
	"Alan": "Machinista", "Bill": "Sage", "Bradesko": "Aritmético",
	"Gabideus": "Marauder de Retalhação", "Juka": "Atirador", "Kobbin": "Orador",
	"Léo": "Paladino Muralha", "Lu": "Ladino", "Lucca": "Invocador",
	"MV": "Cavaleiro Sagrado", "Niwa": "Samurai", "Reger": "White Mage",
	"Ronin": "Lancer", "Thauan": "Bardo de Suporte", "Tico": "Monge",
	"Mirim": "Alquimista",
}

const CATEGORIA_DO_GRID := {
	"Alan": "DPS Ranged", "Bill": "Healer", "Bradesko": "DPS Mágico",
	"Gabideus": "Tank", "Juka": "DPS Ranged", "Kobbin": "DPS Ranged",
	"Léo": "Tank", "Lu": "DPS Físico", "Lucca": "DPS Mágico",
	"MV": "DPS Físico", "Niwa": "DPS Físico", "Reger": "Healer",
	"Ronin": "DPS Físico", "Thauan": "Suporte", "Tico": "DPS Físico",
	"Mirim": "Alquimista",
}

## Cada perfil e individual. A passiva e `[efeito real, nome, descricao]`:
## assim o efeito continua testado e a identidade mostrada nao e generica.
const PERFIS_DE_IDENTIDADE := {
	"Alan": {"stats": ["atk", "agi", "luk", "alcance", "mobilidade", "mhp", "def", "mdf"], "passivas": [["projecao", "Mira Calibrada", "Tiros alcançam um passo a mais."], ["cadencia", "Recarga Rápida", "Ferramentas ficam prontas um turno antes."], ["sangue_frio", "Engrenagem Crítica", "Sorte e crítico 15% maiores."]]},
	"Bill": {"stats": ["mdf", "mmp", "mat", "def", "mhp", "alcance", "agi", "luk"], "passivas": [["couraca_batida", "Barreira de Gume", "Guarda 12% maior."], ["reserva_funda", "Éter Preventivo", "Ânima máxima 15% maior."], ["economia", "Diagnóstico Preciso", "Proteções custam 20% menos MP."]]},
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
	"Mirim": {"stats": ["mmp", "luk", "mdf", "alcance", "agi", "mat", "mhp", "mobilidade"], "passivas": [["economia", "Receita Enxuta", "Frascos custam 20% menos MP."], ["reserva_funda", "Bolsa Funda", "Ânima máxima 15% maior."], ["cadencia", "Destilação Rápida", "Frascos ficam prontos um turno antes."]]},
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
	"Mirim": {"nome": "Alambique", "lobos": 2, "amp": 0.14, "torcao": -0.26,
		"rot": 1.10, "sx": 0.88, "sy": 1.10, "cis": -0.06, "fase": 0.9},
}


static func classe_do_grid(quem: String) -> String:
	return String(CLASSE_DO_GRID.get(quem, "Aventureiro"))


static func categoria_do_grid(quem: String) -> String:
	return String(CATEGORIA_DO_GRID.get(quem, ""))


static func nome_do_formato(quem: String) -> String:
	var perfil: Dictionary = FORMATOS_DE_GRID.get(quem, {})
	return String(perfil.get("nome", "Roda"))

static func aneis_do_grid(quem: String) -> Array:
	return ARVORE_ANEIS

static func custo_do_anel(quem: String, anel: int) -> int:
	var tabela: Array = CUSTO_POR_ANEL
	return int(tabela[anel]) if anel >= 0 and anel < tabela.size() else int(tabela[-1])


## O custo de UM nó: o do anel, e o dobro se ele ensina uma técnica.
static func custo_do_no(quem: String, anel: int, ensina_habilidade: bool) -> int:
	var base := custo_do_anel(quem, anel)
	return base * MULTIPLICADOR_DE_HABILIDADE if ensina_habilidade else base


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
	var perfil: Dictionary = PERFIS_DE_IDENTIDADE[quem]
	var habilidades: Array = []
	for antigo_anel: Array in ARVORES[quem]:
		for spec: Array in antigo_anel:
			if spec.size() >= 2 and String(spec[0]) == "skill":
				habilidades.append(spec.duplicate(true))

	var saida: Array = []
	## De qual tecnica ate qual, neste anel.
	##
	## Regra comum: uma por anel a partir do segundo. O ANEL ALEM DO SEXTO leva
	## o que sobrou da lista, e nao uma tecnica so — hoje isso vale para o Bill
	## e para mais ninguem: a roda dele tem um anel 7 de dois nos, e as duas
	## ultimas protecoes dele moram ali juntas. Escrito pela SOBRA, e nao pelo
	## nome dele, de proposito — quem amanha ganhar um anel extra ja cai nesta
	## regra sem precisar de outro `if`.
	##
	## Quem tem lista longa demais para uma por anel traz a propria reparticao
	## em `HABILIDADES_POR_ANEL`, e ai ela manda: pela sobra, as dezesseis
	## invocacoes do Lucca cairiam doze juntas no ultimo anel.
	var primeira := anel - 2
	var depois_da_ultima := primeira + 1
	var reparticao: Array = HABILIDADES_POR_ANEL.get(quem, [])
	if not reparticao.is_empty():
		primeira = 0
		for anterior in range(anel):
			primeira += int(reparticao[anterior])
		depois_da_ultima = primeira + int(reparticao[anel])
	elif anel == aneis.size() - 1:
		depois_da_ultima = habilidades.size()
	for i in range(maxi(primeira, 0), mini(depois_da_ultima, habilidades.size())):
		saida.append(habilidades[i])
	## A lista de passivas tem tres e acaba no anel 6. Sem esta guarda, o
	## primeiro anel alem do sexto le fora do vetor.
	if anel >= 4:
		var passivas: Array = perfil["passivas"]
		if anel - 4 < passivas.size():
			var passiva: Array = passivas[anel - 4]
			saida.append(["passiva", passiva[0], passiva[1], passiva[2]])

	var usados := {}
	var prioridades: Array = perfil["stats"]
	var cursor := (anel - 1) * 2
	## `aneis`, e nao `ARVORE_ANEIS`: quem tem roda propria precisa que o
	## preenchimento pare no tamanho DELE.
	while saida.size() < int(aneis[anel]):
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


## Quem entra em campo SÓ com as habilidades da rede, mais o Atacar que todo
## mundo tem. Cliente, 22/09/2026: o Lucca é as dezesseis invocações e um ataque
## básico, e nada mais — nem a assinatura de identidade (Página Errada), nem a
## habilidade da âncora. Um feitiço solto no meio das invocações apagava o que
## faz dele um invocador: cada turno dele é chamar alguém.
const SO_HABILIDADES_DA_REDE := ["Lucca"]


static func so_habilidades_da_rede(quem: String) -> bool:
	return SO_HABILIDADES_DA_REDE.has(quem)


## Com que habilidade quem é SÓ A REDE chega ao campo.
##
## O cliente pegou isto jogando em 23/09/2026: o Lucca entrava na batalha sem
## invocação nenhuma. Todo mundo chega com duas habilidades de graça — a
## assinatura da identidade e a da âncora —, e a regra de 22/09 tirou as duas
## dele sem pôr nada no lugar: até o jogador gastar esfera na roda, o menu dele
## tinha só o Atacar.
##
## Então ele chega com o DUENDE, a invocação mais barata do pacto ("a única que
## cabe em todo turno"). É a assinatura dele em tudo menos no nome, e continua
## sendo invocação — que é o que o cliente pediu.
const HABILIDADE_INICIAL := {"Lucca": "lucca_chamado_duende"}


static func habilidade_inicial(quem: String) -> String:
	return String(HABILIDADE_INICIAL.get(quem, ""))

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


## --- A rede no estilo do tabuleiro de esferas --------------------------------
##
## Cliente, 22/09/2026, confirmado ao Diretor: a progressão passa a ser a do
## FFX. A batalha dá **AP**, o AP vira **níveis de grid** (um por passo no
## tabuleiro), e o nó só acende quando se gasta nele uma **esfera** do tipo
## certo (ver `Esferas`). Isto SUBSTITUI o BP por nível de 19/09.
##
## Por que dois recursos, e não um: com só o AP, a rede voltaria a ser uma
## barra que se enche sozinha; com só as esferas, o jogador iria direto ao
## melhor nó da roda. Juntos, andar custa batalha e acender custa o que caiu do
## bicho certo — as duas perguntas que o tabuleiro do FFX faz.
##
## O nível do GRUPO continua existindo e continua mandando na curva base da
## ficha (`BuildLibrary.base_de`). Ele só não manda mais na rede.

## Cada passo do tabuleiro custa um nível de grid, e todo nó custa um passo.
const CUSTO_EM_NIVEIS := 1

## Com quantos níveis cada herói começa. Quatro é o caminho do núcleo até a
## primeira técnica da roda: a primeira decisão acontece antes da primeira
## batalha, que é o que ensina o sistema.
const NIVEIS_DE_GRID_INICIAIS := 4

## AP do primeiro nível de grid, e quanto cada nível seguinte fica mais caro.
##
## Calibrado com o encontro de abertura de Vaelthar, que rende perto de 56 AP:
## a primeira batalha dá um nível e sobra, e o décimo já custa 84. É a curva
## "um pouco difícil" que o cliente pediu em 19/09 — a rede inteira de um herói
## (cerca de trinta nós) pede umas quarenta batalhas, e nenhuma delas é de graça.
const AP_DO_PRIMEIRO_NIVEL := 30
const AP_A_MAIS_POR_NIVEL := 6


## O AP que ESTE inimigo deixa. É o mesmo peso que decide o EXP dele: um bicho
## que dá trabalho ensina mais, e manter duas medidas separadas daria um
## bestiário em que o número certo depende de qual tabela se olha.
static func ap_de_inimigo(ed: EnemyData) -> int:
	return Bestiario.exp_de(ed)


## Quanto AP, no total, para ter `quantos` níveis de grid ganhos.
static func ap_para_niveis(quantos: int) -> int:
	var n := maxi(0, quantos)
	return n * AP_DO_PRIMEIRO_NIVEL + AP_A_MAIS_POR_NIVEL * (n * (n - 1)) / 2


## Quantos níveis de grid esta bolsa de AP já rendeu. Teto de 200 pelo mesmo
## motivo do nível: bolsa corrompida não pode virar laço infinito.
static func niveis_de_grid(ap_total: int) -> int:
	var n := 0
	while n < 200 and ap_total >= ap_para_niveis(n + 1):
		n += 1
	return n


## --- Legado: o BP que a rede usava até 19/09 ---------------------------------
##
## Fica de pé só para MIGRAR save antigo (`CharacterProgress.de_dicionario`):
## o que o jogador tinha em BP guardado vira nível de grid, para ninguém perder
## progresso na travessia. Nada no jogo cobra BP desde 22/09/2026.
static func pontos_totais(nivel: int) -> int:
	return 1 + maxi(1, nivel)
