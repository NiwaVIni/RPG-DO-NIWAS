class_name ArteImportada
extends RefCounted

## A arte desenhada à mão, recortada das folhas que o cliente entregou.
##
## Até aqui TODO sprite do jogo era gerado por código em `SpriteFactory`. Isso
## resolvia um problema real — dezesseis pessoas × dezesseis poses × três vistas
## × doze armas são milhares de combinações que nenhuma folha desenhada cobre —
## e cobrava um preço óbvio na tela: os bonecos eram blocos de cor com braços.
##
## As folhas mudam isso onde elas alcançam. A regra de convivência é simples e
## está toda aqui:
##
##   **arte desenhada ganha sempre que existir; onde não existir, o gerador
##   continua respondendo.**
##
## Nada é apagado. O gerador continua sendo o único caminho para os dez
## personagens que a folha não cobre, para as armas equipáveis e para qualquer
## bicho novo — e continua sendo o que faz a troca de arma aparecer.
##
## O recorte é feito FORA do jogo (as células já estão em `art/importado/` no
## tamanho final, 64×80, com os pés no chão). Recortar em tempo de execução
## exigiria carregar duas imagens de 1536×1024 e fatiá-las a cada abertura, para
## um resultado que nunca muda.

const PASTA := "res://art/importado/"

## A pasta do BESTIÁRIO gerado: as folhas dos 50 inimigos comuns que
## `tools/gera_bichos.py` desenha por código (pedido do cliente, 17/09/2026).
##
## Pasta separada de propósito. `art/importado/` é o recorte das folhas que o
## cliente e o Codex DESENHARAM, e mil e cinquenta arquivos gerados dentro dela
## apagariam essa diferença — no dia de refazer um recorte, ninguém mais saberia
## o que veio de desenho e o que veio de código. O formato é idêntico (256×320,
## pé na linha 304, alfa binário), então nada mais no jogo muda.
const PASTA_BICHO := "res://art/bichos/"
const PREFIXO_BICHO := "bicho_"


## Onde moram as células deste arquétipo.
static func pasta_de(arquetipo: String) -> String:
	return PASTA_BICHO if arquetipo.begins_with(PREFIXO_BICHO) else PASTA


## Quem anda com folha de caminhada PRÓPRIA: os dezesseis da lista escrita e
## todo o bestiário gerado, que nasce com os doze quadros das três vistas.
##
## É função, e não mais um `has` na lista, porque cinquenta nomes de bicho
## dentro de `CAMINHADA_DESENHADA` transformariam uma lista que se lê numa
## lista que se rola — e a informação seria a mesma do prefixo.
static func anda_desenhado(arquetipo: String) -> bool:
	return CAMINHADA_DESENHADA.has(arquetipo) \
		or arquetipo.begins_with(PREFIXO_BICHO)

## --- O que a folha cobre ------------------------------------------------------
##
## Seis arquétipos de pessoa e oito de bicho. Os oito bichos cobrem as OITO
## famílias do bestiário — nenhuma fica de fora. Os seis arquétipos cobrem seis
## dos dezesseis do elenco, e os outros dez continuam gerados; é a lacuna mais
## visível deste sistema e está registrada em `06-Logs/Log-Sessoes-IA.md`.

## Personagem -> arquétipo da folha.
##
## O valor é o PREFIXO do arquivo, e não um apelido: `heroi_06` lê
## `art/importado/heroi_06_<coluna>.png`. Os monstros seguem o mesmo formato com
## `mons_`, e é assim que folhas de layouts diferentes convivem sem o código
## precisar saber de qual veio cada um.
##
## **Os dezesseis do elenco e os dezesseis heróis desenhados: um para um.**
##
## Não foi assim de primeira. O critério anterior era a ARMA — quem empunha
## espada longa recebe o corpo que empunha espada longa —, e por causa dele
## cinco personagens ficaram na folha antiga, onde havia besteiro, clériga, mago
## e bruto. A intenção era não mentir sobre o que a pessoa carrega.
##
## O erro estava em olhar para a arma e não para o CAMPO. Em jogo o grupo saía
## com dois estilos misturados: onze corpos acabados ao lado de cinco mais
## toscos, e a diferença entre eles saltava muito mais aos olhos do que a arma
## de qualquer um. O cliente viu na primeira captura e mandou trocar.
## DOZE dos dezesseis vestem corpos das folhas `art/codex_hd_sprites` (prefixo
## `heroi_hd_`), e nao das duas folhas originais.
##
## Os cinco primeiros — Juka, Lu, Thauan, Vicent e Tico — trocaram por pedido do
## cliente: quatro precisavam parecer homens e um precisava de outro visual.
## Editar os pixels da arte antiga foi tentado e reprovado; ela e
## anti-serrilhada, sem contorno separado do preenchimento, e todo corte de
## cabelo deixava franja ou comia braco.
##
## Os sete seguintes trocaram por outro motivo: **o quadro de queda**. Cada um
## foi pareado com a SUA propria linha HD, entao nao mudou de personagem, so de
## fidelidade. Antes disso oito dos dezesseis nao tinham DANO desenhado e
## NENHUM tinha DERROTA, e a `SOCORRO` logo abaixo inventava as duas deformando
## o quadro parado.
##
## Onde isso chegou:
##   DANO desenhado ....... os dezesseis
##   DERROTA .............. os dezesseis — doze desenhadas, quatro DEITADAS
##
## Bill, Gabideus, Lucca e Ronin nao tem queda desenhada e nao ha corpo HD livre
## para eles (as linhas deles foram para os cinco da primeira leva, e as tres
## que sobram sao femininas). A queda deles e construida pelo recortador,
## girando o quadro de dano noventa graus e achatando ate a proporcao de um
## corpo caido — ver `QUEDA_SINTETICA` em `tools/corta_folhas.py`.
##
## Isso nao e o mesmo que arte desenhada, e nao se pretende: e melhor que a
## `SOCORRO` logo abaixo, que deformava o quadro parado em tempo de jogo, e pior
## que uma queda que alguem tenha desenhado. O `SOCORRO` continua existindo para
## quem nao tiver celula, mas hoje nao sobra ninguem.
const ARQUETIPO_DE_HEROI := {
	## --- Folhas finais aprovadas/importadas em 06/09/2026 ---------------------
	"Kobbin": "kobbin_final",
	"Bill": "bill_final",
	"Lucca": "lucca_invocador_v2",
	## Folha nova do Codex (15/09/2026): armadura prateada e echarpe verde, o
	## mesmo corpo da caminhada desenhada — o `ronin_lancer_hd` era azul e
	## brigava com ela. Ver `tools/integra_ronin_v2.py`; a folha antiga fica no
	## disco.
	"Ronin": "ronin_hd_v2",
	"Bradesko": "bradesko_final",
	"Reger": "reger_final",
	"MV": "mv_final",
	"Juka": "juka_final",
	"Léo": "leo_final",

	## --- O corpo bate; a arma de identidade continua sendo outra --------------
	##
	## Estes cinco empunham cajado, arco ou chicote, e a folha dos dezesseis não
	## desenha nenhum dos três: ela é toda de gente de lâmina. Eles estavam na
	## folha ANTIGA por causa disso — lá havia besteiro, clériga, mago e bruto —
	## e o resultado em campo era um grupo de dois estilos misturados, com cinco
	## bonecos mais toscos ao lado de onze acabados.
	##
	## O cliente viu e mandou trocar: **os dezesseis usam esta folha.** O par foi
	## escolhido pelo que se lê de longe, que é o elemento e a silhueta, e não
	## pelo objeto na mão:
	"Lu": "lu_final",
	"Gabideus": "gabideus_final",
	"Alan": "alan_final",
	"Thauan": "thauan_final",
	"Tico": "tico_final",
	"Niwa": "niwa_final",
	## Na vaga do Vicent (13/09/2026). O primeiro herói com TODAS as poses
	## desenhadas nas quatro direções — ver `FOLHA_COMPLETA`.
	"Mirim": "mirim_alquimista",
	##
	## O que isso custa está dito e é pequeno: a **etiqueta** da arma na ficha
	## desses cinco não bate mais com o desenho. Não custa nada em tela, porque o
	## desenho da arma de identidade só chega a ser gerado quando NÃO há arte
	## importada — e agora há, para os dezesseis. Ver `Identidades`.
}

## As folhas desenhadas olhando para o OUTRO LADO.
##
## A convenção da casa é a que catorze das dezesseis folhas seguem: a célula de
## PERFIL é desenhada olhando para a DIREITA, e o campo espelha quando o
## personagem anda para a esquerda (`UnitSprite3D.VISTA_DO_FACING`). Duas
## folhas chegaram desenhadas ao contrário, e nada no código sabia disso.
##
## O efeito é o relato do cliente, palavra por palavra: "mando o Vicent para a
## esquerda e ele fica virado para a direita". Com a folha invertida o espelho
## trabalha ao contrário — acerta quando deveria errar e erra quando deveria
## acertar —, e o personagem encara o lado oposto do que se pediu nas DUAS
## direções. Não é um espelho que falta: é um espelho a mais.
##
## O Lucca tem o mesmo defeito e ninguém tinha reparado. Ele entra aqui junto,
## porque consertar só o que foi relatado deixaria o segundo caso esperando
## outra passada do cliente para ser achado.
##
## Por que uma tabela e não flipar os nove PNGs de cada um: o arquivo é do
## cliente. Se ele reentregar a folha, o arquivo volta ao que era e o defeito
## volta calado; a tabela continua valendo. E ela DIZ o que está acontecendo,
## que é a diferença entre um dado e um remendo.
## A unidade é a CÉLULA, e não a folha. Corrigido em 12/09/2026.
##
## A primeira versão desta tabela listava folhas e espelhava todas as células
## de perfil delas. Valia para o Vicent, cuja folha inteira olha para a
## esquerda. Não valia para as folhas desenhadas pose a pose: Kobbin e Niwa têm
## PARADO e DANO olhando para a esquerda e andar, guarda e ataque para a
## direita. Espelhar a folha inteira consertaria o fim do turno — que é o
## parado — e poria o golpe e a caminhada de costas.
##
## Cada valor é a lista de COLUNAS cujo desenho olha para a esquerda. Colunas
## de frente (guarda, ataque e dano do Reger, por exemplo) não entram: espelhar
## quem encara a câmera só troca a mão da arma.
##
## As leituras foram feitas no ARQUIVO CRU, olhando o corpo e a direção da
## arma e do golpe, e não o rosto — o rosto estilizado enganou três leituras
## neste mesmo dia. A relação "fora da tabela o jogo desenha o espelho do
## arquivo, dentro desenha o arquivo" foi MEDIDA por silhueta nos dezesseis.
const FOLHA_INTEIRA := [0, 1, 2, 3, 4, 5, 6, 7, 8, 9]
const PERFIL_INVERTIDO := {
	## O LUCCA SAIU desta tabela no mesmo dia em que entrou. Entrou por uma
	## leitura do rosto, que é estilizado e enganou; a leitura do corpo mostrou
	## que, com ele aqui, o Lucca mandado olhar para a esquerda CAMINHAVA para a
	## direita. O arquivo dele já seguia a convenção da casa. Olhe a caminhada,
	## e não o rosto, antes de pôr alguém nesta tabela.
	## Reger: parado e andar para a esquerda; o resto é de frente.
	"reger_final": [2, 3],
	## Kobbin e Niwa: só parado e dano. Andar, guarda e ataque já olham para a
	## direita no arquivo.
	"kobbin_final": [2, 6],
	"niwa_final": [2, 6],
}


## O que a ARTE mostra na mão, por arquétipo.
##
## Isto existe porque o agrupamento acima era só COMENTÁRIO, e comentário
## ninguém confere. Quando cinco heróis trocaram de corpo, a Lu continuou
## listada sob "a arma desenhada bate com a de identidade" enquanto o desenho
## novo dela passou a trazer espada e escudo — e o Vicent, par de lâminas no
## lugar do sabre. O texto mentiu por uma sessão inteira e nada acusou.
##
## Vira dado para poder ser cobrado: `TacticsTests` compara isto com a etiqueta
## de `Identidades` e exige que toda divergência esteja declarada logo abaixo.
## Repontar um herói sem mexer aqui quebra o teste — que é exatamente o ponto.
##
## Os valores foram LIDOS DO DESENHO, olhando a folha de contato, e não
## deduzidos do nome do arquétipo.
const ARMA_DESENHADA := {
	"heroi_00": "espada_ferro", "heroi_01": "espada_curva",
	"heroi_02": "espada_ferro", "heroi_04": "livro",
	"heroi_05": "espada_ferro", "heroi_06": "espada_longa",
	"heroi_07": "rapieira", "heroi_08": "adagas",
	"heroi_11": "florete", "heroi_13": "lamina_negra",
	"heroi_15": "lamina_negra",
	"heroi_hd_03": "adagas",
	"heroi_hd_04": "espada_ferro", "heroi_hd_05": "espada_ferro",
	"heroi_hd_06": "adagas", "heroi_hd_07": "espada_ferro",
	"heroi_hd_08": "rapieira", "heroi_hd_09": "adagas",
	"heroi_hd_12": "florete", "heroi_hd_14": "lamina_negra",
	"heroi_hd_15": "escudo", "heroi_hd_16": "lamina_negra",
	"juka_v3": "rifle",
	"juka_v4": "rifle",
	"niwa_final": "katana",
	"alan_final": "pistola",
	"juka_final": "rifle",
	"thauan_final": "violao",
	"bill_final": "cajado_luz",
	"lucca_final": "livro",
	"lucca_visivel": "livro",
	"lucca_invocador_v2": "livro",
	"mv_final": "florete",
	"tico_final": "punhos",
	"kobbin_final": "megafone",
	"lu_final": "espada_ferro",
	"reger_final": "cajado_luz",
	"bradesko_final": "adagas",
	"leo_final": "espada_longa",
	"gabideus_final": "machado",
	"ronin_final": "espada_longa",
	"ronin_alan_style": "espada_longa",
	"ronin_lancer_hd": "lanca",
	"ronin_hd_v2": "lanca",
	## A folha dele também desenha uma pistola, mas o cliente tirou a pistola do
	## kit: o que ele usa em campo são os frascos, e é o que as poses de ataque
	## ligadas em `FOLHA_COMPLETA` mostram.
	"mirim_alquimista": "frascos",
}

## Quem carrega na ficha uma arma que o desenho não mostra, e o que se ganhou
## em troca.
##
## Nenhuma destas custa em tela: o desenho da arma de identidade só chega a ser
## gerado quando NÃO há arte importada, e há para os dezesseis. O que custa é a
## ETIQUETA — quem lê a ficha da Lu vê "lança" e vê espada no campo.
##
## A alternativa seria trocar a arma de identidade destes sete para casar com o
## desenho. Sairia de graça em balanço, porque a etiqueta é chave de DESENHO e
## as estatísticas vêm do arsenal equipável. Mas sairia caro em coerência: o
## Thauan agora carrega violão; enquanto a folha final dele não existe, o
## gerador assume o corpo para a tela não mostrar uma arma antiga.
const DIVERGENCIA_ACEITA := {
	"Bill": "espada curva de ficha — a arte final mostra foco de sage/curandeiro tanque",
	"Bradesko": "rapieira de ficha — a arte final atual mostra adagas/arma dupla",
	"Gabideus": "chicote de ficha — a arte final atual mostra arma pesada",
}

## Família do bestiário -> arquétipo da folha.
##
## Seis casam de primeira. Dois são aproximações que eu escolhi e vale dizer
## quais: a **vespa** virou Espírito Elemental (é a única outra coisa que voa e
## lança projétil mágico) e o **morcego** virou Wyrm (asa e sopro). Nenhum dos
## dois é o desenho ideal para aquela família; são o melhor par disponível.
const ARQUETIPO_DE_FAMILIA := {
	"Geleiformes": "mons_pedregulho",
	"Espiritos Elementais": "mons_vespa",
	"Feras da Mare": "mons_lobo",
	"Wyrms": "mons_morcego",
	"Ecos": "mons_encapuzado",
	"Guardioes de Pedra": "mons_golem",
	"Trapaceiros das Sombras": "mons_assassino",
	"Chefes": "mons_monolito",

	## As dezesseis novas. Oito folhas desenhadas para vinte e quatro famílias,
	## então aqui também é empréstimo — e vale dizer quais são bons e quais não.
	##
	## Bons (a folha desenha o bicho certo): Vespário e Rei Vespa na vespa,
	## Alcateia e Grahl no lobo, Asas e Ysbra no morcego, Afogados e Coroa no
	## encapuzado, Ossada, Salteadores e Contramestre no assassino.
	##
	## Aproximações que eu escolhi e que não são o desenho certo: **Cardume no
	## lobo** (nada do acervo nada), **Fungos e Mãe-Esporo no pedregulho** (uma
	## pedra não tem chapéu), **Boca da Enseada no lobo** (é um leviatã) e
	## **Cantor de Pedra no golem** (o Cantor deveria ser mais alto e mais fino
	## que um golem). Estão pedidas em `Processo-Estilo-Visual/Pedido-de-Arte.md`.
	"Vespario": "mons_vespa",
	"Rei Vespa": "mons_vespa",
	"Alcateia da Nevoa": "mons_lobo",
	"Alcateia de Grahl": "mons_lobo",
	"Cardume": "mons_lobo",
	"Boca da Enseada": "mons_lobo",
	"Asas da Falesia": "mons_morcego",
	"Wyrm Branca": "mons_morcego",
	"Afogados": "mons_encapuzado",
	"Coroa Afogada": "mons_encapuzado",
	"Ossada": "mons_assassino",
	"Salteadores da Enseada": "mons_assassino",
	"Contramestre": "mons_assassino",
	"Fungos da Mata": "mons_pedregulho",
	"Mae Esporo": "mons_pedregulho",
	"Cantor de Pedra": "mons_golem",
}

## O bestiário GERADO: a folha de cada inimigo comum, por nome de ficha.
##
## Pedido do cliente (17/09/2026): cinquenta inimigos comuns variados, animados,
## no corpo dos heróis, e alguns maiores por serem monstros. São 52 fichas
## comuns — as oito nomeadas são chefe e continuam nas folhas por família — e
## 50 espécies, porque DUAS delas servem dois inimigos cada (o Eco e o
## Trapaceiro, Comum e Elite), que foi o que o cliente autorizou repetir.
##
## Este mapa vem ANTES do de família em `arquetipo_de`: quem tem folha própria
## não cai mais no empréstimo. As oito folhas `mons_*` continuam de pé para os
## chefes, e nenhuma delas foi apagada.
##
## A tabela é gerada por `tools/bicho_especies.py` e copiada aqui; o teste
## cobra os dois lados (toda ficha comum tem espécie, toda espécie tem célula).
const ARQUETIPO_DE_INIMIGO := {
	## Afogados
	"Afogado Raso": "bicho_afogado_raso",
	"Afogado de Coral": "bicho_afogado_coral",
	"Timoneiro Afogado": "bicho_timoneiro_afogado",
	## Alcateia da Nevoa
	"Alfa de Nevoa": "bicho_alfa_nevoa",
	"Filhote Faminto": "bicho_filhote_faminto",
	"Lobo da Nevoa": "bicho_lobo_nevoa",
	## Asas da Falesia
	"Estrige da Falesia": "bicho_estrige_falesia",
	"Grito de Asa": "bicho_grito_de_asa",
	"Morcego Sanguineo": "bicho_morcego_sanguineo",
	## Cardume
	"Bote Prateado": "bicho_bote_prateado",
	"Lambedor de Casco": "bicho_lambedor_casco",
	"Peixe-Lanterna": "bicho_peixe_lanterna",
	## Chefes
	"Colosso Ancestral": "bicho_colosso_ancestral",
	"Colosso Comum": "bicho_colosso",
	"Colosso Elite": "bicho_colosso_elite",
	## Ecos
	"Eco Ancestral": "bicho_eco_ancestral",
	"Eco Comum": "bicho_eco",
	"Eco Coral": "bicho_eco_coral",
	"Eco Elite": "bicho_eco",
	## Espiritos Elementais
	"Espirito Eolico": "bicho_espirito_eolico",
	"Espirito Glacial": "bicho_espirito_glacial",
	"Espirito Igneo": "bicho_espirito_igneo",
	"Espirito Telurico": "bicho_espirito_telurico",
	## Feras da Mare
	"Fera da Mare Ancestral": "bicho_fera_mare_ancestral",
	"Fera da Mare Comum": "bicho_fera_mare",
	"Fera da Mare Elite": "bicho_fera_mare_elite",
	## Fungos da Mata
	"Chapeu Cinzento": "bicho_chapeu_cinzento",
	"Mae-Esporo": "bicho_mae_esporo",
	"Sopro de Mofo": "bicho_sopro_de_mofo",
	## Geleiformes
	"Geleiforme Ancestral": "bicho_geleiforme_ancestral",
	"Geleiforme Comum": "bicho_geleiforme",
	"Geleiforme Elite": "bicho_geleiforme_elite",
	## Guardioes de Pedra
	"Guardiao de Pedra Ancestral": "bicho_guardiao_ancestral",
	"Guardiao de Pedra Comum": "bicho_guardiao_pedra",
	"Guardiao de Pedra Elite": "bicho_guardiao_elite",
	## Ossada
	"Ossada Armada": "bicho_ossada_armada",
	"Ossada Coroada": "bicho_ossada_coroada",
	"Ossada Rasa": "bicho_ossada_rasa",
	## Salteadores da Enseada
	"Besteiro de Enseada": "bicho_besteiro_enseada",
	"Capanga de Porao": "bicho_capanga_porao",
	"Rapina": "bicho_rapina",
	"Rompe-Cais": "bicho_rompe_cais",
	## Trapaceiros das Sombras
	"Trapaceiro Ancestral": "bicho_trapaceiro_ancestral",
	"Trapaceiro Comum": "bicho_trapaceiro",
	"Trapaceiro Dourado": "bicho_trapaceiro_dourado",
	"Trapaceiro Elite": "bicho_trapaceiro",
	## Vespario
	"Larva de Casca": "bicho_larva_de_casca",
	"Vespa Batedora": "bicho_vespa_batedora",
	"Vespa Rainha": "bicho_vespa_rainha",
	## Wyrms
	"Wyrm Ancestral": "bicho_wyrm_ancestral",
	"Wyrm Comum": "bicho_wyrm",
	"Wyrm Elite": "bicho_wyrm_elite",
}

## Famílias que rodam SÓ no gerador, de propósito e por escolha escrita.
##
## Cair no gerador é estado legítimo — `textura()` devolve nulo e o boneco
## desenhado por código assume. O problema nunca foi o estado; foi ele ser
## indistinguível de um esquecimento. Uma família que sumiu do mapa acima e uma
## família que nunca deveria estar nele produzem exatamente o mesmo silêncio.
##
## Esta lista existe para a escolha ficar DITA. No dia em que alguém quiser uma
## criatura só procedural, o nome entra aqui — e o teste em `BalancoTests` cobra
## que toda família esteja num lugar ou no outro.
##
## Eu tinha deixado este mapa fora daquele teste escrevendo "de propósito", que
## é a mesma frase que usei sobre o gerador pouco antes de descobrir que ninguém
## nunca tinha olhado para ele.
##
## As QUATRO de 02/10/2026 são o primeiro uso real da lista, e estão aqui porque
## o bestiário parava no nível 14 enquanto a campanha vai até 24: os trechos IV a
## VII não tinham um único bicho que não fosse chefe. Vinte fichas novas
## consertam a ficha; as vinte espécies de desenho são trabalho do dono do
## gerador, e até elas existirem estas quatro rodam procedurais — DITO aqui, em
## vez de virar um silêncio na tela que ninguém sabe se é escolha ou esquecimento.
const SO_GERADOR: Array[String] = [
	"Areia Cantante", "Vigia de Bronze", "Ferro Doente", "Forja Viva",
]

## --- As colunas da folha ------------------------------------------------------
##
## A coluna é a POSE, e não a posição na folha de origem. As três folhas
## importadas têm layouts diferentes — uma traz oito poses em duas sub-linhas,
## outra sete numa linha só, e três dos dezesseis heróis vêm com seis —, e quem
## resolve isso é o recortador, que grava cada célula já no índice desta lista.
## O jogo nunca precisa saber de qual folha o personagem veio.
##
##   0 frente · 1 costas · 2 perfil · 3 perfil alternado
##   4 guarda · 5 golpe · 6 dano · 7 derrota · 8 magia
const FRENTE := 0
const COSTAS := 1
const PERFIL := 2
const PERFIL_B := 3
const GUARDA := 4
const GOLPE := 5
const DANO := 6
const DERROTA := 7
## A célula em que o personagem está envolvido pela própria aura.
##
## Ela existia nas folhas desde o começo e eu a estava jogando fora: o
## recortador antigo tratava aura como sujeira e apagava a célula inteira. Era um
## desperdício duplo — a magia ficava sem imagem própria E o par de poses colado
## nela morria junto.
const MAGIA := 8

## Pose do jogo -> coluna da folha, por vista.
##
## As dezesseis poses do jogo não cabem em sete células, e não deveriam caber: as
## cinco do golpe foram medidas do vídeo de referência e existem para dar peso ao
## ataque. O que este mapa faz é escolher, para cada pose, a célula desenhada
## MENOS errada — e o `UnitSprite3D` continua aplicando por cima o deslocamento,
## a inclinação e o tempo de cada quadro, que é de onde vem a animação.
##
## `-1` quer dizer "esta pose não tem célula desenhada"; aí o gerador responde.
const POSE_PARA_COLUNA := {
	## Parado e andando: a diferença de quadro vem do balanço que o sprite já
	## aplica. Andar alterna as duas células de perfil, que é o único par de
	## quadros de caminhada que a folha oferece.
	"parado": {"frente": FRENTE, "costas": COSTAS, "perfil": PERFIL},
	## Os quadros SECUNDÁRIOS do gerador — os que ele intercala para o
	## movimento não picotar. A folha não tem par para eles, então cada um usa
	## a mesma célula do quadro principal; o balanço vertical e a inclinação que
	## o `UnitSprite3D` aplica continuam fazendo a diferença entre os dois.
	##
	## Estes cinco não estavam aqui e o teste os encontrou. Sem eles, cinco
	## poses caíam no boneco gerado no meio de uma animação desenhada, e o
	## personagem trocava de estilo dentro do próprio passo.
	"parado2": {"frente": FRENTE, "costas": COSTAS, "perfil": PERFIL},
	"andar_b2": {"frente": FRENTE, "costas": COSTAS, "perfil": PERFIL},
	"salto2": {"frente": FRENTE, "costas": COSTAS, "perfil": PERFIL_B},
	"magia_b": {"frente": GUARDA, "costas": GUARDA, "perfil": GUARDA},
	"dano_b": {"frente": DANO, "costas": DANO, "perfil": DANO},
	"andar_a": {"frente": FRENTE, "costas": COSTAS, "perfil": PERFIL},
	"andar_a2": {"frente": FRENTE, "costas": COSTAS, "perfil": PERFIL_B},
	"andar_b": {"frente": FRENTE, "costas": COSTAS, "perfil": PERFIL_B},
	"salto": {"frente": FRENTE, "costas": COSTAS, "perfil": PERFIL_B},
	## Os três tempos de carga do golpe usam a GUARDA. Ficarem todos na mesma
	## célula não achata o golpe: o que carrega a antecipação é a arma parada
	## no alto por 0,18 s, e esse tempo é do `UnitSprite3D`, não do desenho.
	"preparo": {"frente": GUARDA, "costas": GUARDA, "perfil": GUARDA},
	"preparo2": {"frente": GUARDA, "costas": GUARDA, "perfil": GUARDA},
	"ataque_a": {"frente": GUARDA, "costas": GUARDA, "perfil": GUARDA},
	## O impacto e o arremate usam o GOLPE, que é a célula com o rastro.
	"ataque": {"frente": GOLPE, "costas": GOLPE, "perfil": GOLPE},
	"golpe_fim": {"frente": GOLPE, "costas": GOLPE, "perfil": GOLPE},
	"golpe_volta": {"frente": GUARDA, "costas": GUARDA, "perfil": GUARDA},
	## Conjurar recolhe (guarda) e solta (MAGIA, a célula da aura). Antes as duas
	## metades caíam em guarda e golpe, e a magia saía idêntica a um ataque físico
	## — mesmo corpo, mesma arma, mesmo arco. Agora o que separa uma da outra não
	## é só o tempo: é o desenho.
	"conjura_a": {"frente": GUARDA, "costas": GUARDA, "perfil": GUARDA},
	"conjura_b": {"frente": MAGIA, "costas": MAGIA, "perfil": MAGIA},
	"magia": {"frente": MAGIA, "costas": MAGIA, "perfil": MAGIA},
	"dano": {"frente": DANO, "costas": DANO, "perfil": DANO},
	## Vitória não tem célula própria na folha. Cair na de frente é honesto:
	## o personagem em pé, olhando para o jogador. Inventar uma pose de festa
	## esticando o desenho de dano sairia como espasmo.
	"vitoria": {"frente": FRENTE, "costas": FRENTE, "perfil": FRENTE},
	"vitoria_b": {"frente": FRENTE, "costas": FRENTE, "perfil": FRENTE},

	## --- As poses de evento ---
	##
	## Seis eventos que o combate já resolvia e não desenhava: errar, segurar
	## posição, usar item, morrer, correr e subir degrau. Ver `SpriteFactory`,
	## onde estão as poses do lado do gerador, para o porquê de cada uma.
	##
	## A regra para escolher a célula é a mesma de sempre — a MENOS errada — e
	## aqui ela decide quase tudo sozinha, porque a folha tem nove células e a
	## maioria destes gestos não tem desenho próprio em nenhuma delas.

	## A DERROTA tem célula própria, e é a novidade real desta leva.
	##
	## As oito famílias do bestiário vêm com um quadro de corpo caído, e ele
	## estava no disco sem ninguém pedir: `cair()` usava a célula de DANO, então
	## todo bicho do jogo morria com a pose de "levei uma pancada e continuo em
	## pé" enquanto a placa afundava por baixo. O desenho existia desde a
	## primeira folha.
	##
	## Os dezesseis heróis NÃO têm essa célula — as duas folhas deles não trazem
	## quadro de queda —, e para eles o `RECUO` devolve DANO, que é o que se
	## tinha antes. Ou seja: os bichos melhoram e ninguém piora.
	"derrota": {"frente": DERROTA, "costas": DERROTA, "perfil": DERROTA},

	## Esquiva: a MESMA vista, com o corpo agachando. Quem carrega o gesto é o
	## recuo no mundo, e ele sai do `UnitSprite3D`.
	##
	## A primeira versão mandava as três vistas para o PERFIL, com um argumento
	## que parecia bom: esquivar é tirar o tronco do caminho, e o desenho de
	## tronco mais estreito é o de perfil. A folha de conferência mostrou o que o
	## argumento não previa — **um personagem de frente virava de lado por quatro
	## décimos de segundo e voltava.** Isso não lê como esquiva, lê como pirueta,
	## e é o mesmo defeito que a `vitoria` evita ao ficar na célula de frente.
	##
	## Trocar de vista é a coisa mais visível que este sistema sabe fazer: as
	## três vistas são desenhos diferentes, não ângulos do mesmo. Nenhuma pose
	## de meio segundo pode pagar esse preço.
	"esquiva": {"frente": FRENTE, "costas": COSTAS, "perfil": PERFIL},
	"esquiva_b": {"frente": FRENTE, "costas": COSTAS, "perfil": PERFIL},

	## Segurar posição: a GUARDA, que é exatamente o corpo pronto e parado.
	## O segundo quadro é o mesmo desenho respirando — quem segura a posição
	## fica ali um turno inteiro, e um quadro só congela.
	"defesa": {"frente": GUARDA, "costas": GUARDA, "perfil": GUARDA},
	"defesa2": {"frente": GUARDA, "costas": GUARDA, "perfil": GUARDA},

	## Usar item: recolhe na GUARDA e solta na célula de MAGIA.
	##
	## É o mesmo par que conjurar usa, e não por preguiça: a célula de magia é o
	## personagem envolvido pela própria aura, e é o único desenho da folha em
	## que alguma coisa emana do corpo. Uma poção fazendo efeito é isso. O que
	## separa item de feitiço aqui é o TEMPO — a tabela do item é bem mais
	## curta —, e é o mesmo critério que já separa o golpe da magia.
	"usar_a": {"frente": GUARDA, "costas": GUARDA, "perfil": GUARDA},
	"usar_b": {"frente": MAGIA, "costas": MAGIA, "perfil": MAGIA},

	## Correr: as mesmas duas células de perfil da caminhada.
	##
	## E é aqui que a folha desenhada perde para o gerador, o que vale admitir:
	## o gerador inclina o corpo para a frente e a corrida dele se distingue do
	## andar; a arte desenhada não tem quadro inclinado, então o que separa
	## correr de andar nela é só a CADÊNCIA — os quadros passam mais rápido e o
	## corpo cobre mais chão por segundo. É pouco, e é o que existe.
	"correr_a": {"frente": FRENTE, "costas": COSTAS, "perfil": PERFIL},
	"correr_b": {"frente": FRENTE, "costas": COSTAS, "perfil": PERFIL_B},
	"correr_ar": {"frente": FRENTE, "costas": COSTAS, "perfil": PERFIL_B},

	## Subir degrau: a mesma célula do salto, que é o perfil alternado.
	"escalar": {"frente": FRENTE, "costas": COSTAS, "perfil": PERFIL_B},
}

## A caminhada dos MORADORES, que é desenhada de verdade.
##
## A folha dos heróis tem um desenho por direção de frente e de costas, e o
## passo é DERIVADO (ver `DERIVADA_CHAPADA`). A dos moradores tem três quadros
## por direção — contato, passagem, contato —, e derivar em cima deles seria
## deformar arte que já anda. Então para eles cada pose do ciclo aponta para o
## quadro próprio, sem derivada nenhuma.
##
## Os índices 0, 1, 2 e 3 são os de sempre (passagem de frente, de costas, de
## perfil e o primeiro contato de perfil). Os contatos que a folha dos heróis não
## tem ganharam 9 a 13; ver `tools/recorta_npcs.py`.
##
## O ciclo par do `UnitSprite3D` é `andar_a, salto, andar_a2, andar_b` e o ímpar
## `andar_b, salto2, andar_b2, andar_a`. A tabela faz os dois lerem
## contato A, passagem, contato B, passagem — e passagem, contato B, passagem,
## contato A —, que é a caminhada inteira da folha em cada casa andada.
const PREFIXO_MORADOR := "npc_"
const MORADOR_PERFIL_B := 9
const MORADOR_FRENTE_A := 10
const MORADOR_FRENTE_B := 11
const MORADOR_COSTAS_A := 12
const MORADOR_COSTAS_B := 13
const _CONTATO_A := {"frente": MORADOR_FRENTE_A, "costas": MORADOR_COSTAS_A, "perfil": PERFIL_B}
const _PASSAGEM := {"frente": FRENTE, "costas": COSTAS, "perfil": PERFIL}
const _CONTATO_B := {"frente": MORADOR_FRENTE_B, "costas": MORADOR_COSTAS_B, "perfil": MORADOR_PERFIL_B}
const CAMINHADA_DE_MORADOR := {
	"andar_a": _CONTATO_A, "salto": _PASSAGEM, "andar_a2": _CONTATO_B, "andar_b": _PASSAGEM,
	"salto2": _CONTATO_B, "andar_b2": _PASSAGEM,
	"correr_a": _CONTATO_A, "correr_ar": _PASSAGEM, "correr_b": _CONTATO_B,
	"escalar": _PASSAGEM,
}

## O herói que chegou com a FOLHA COMPLETA de movimento.
##
## O Mirim (13/09/2026) veio em seis folhas 4x4 do Codex — andar, correr,
## guarda/defesa/dano/esquiva, itens, pistola, queda/vitória —, cada pose nas
## quatro direções. As tabelas de cima existem para socorrer folha de nove
## células: recuo, derivada chapada, passada fingida. Aplicadas aqui, elas
## deformariam arte que já anda de verdade. Então para ele cada pose do jogo
## aponta para o quadro desenhado, por vista, e só há derivada onde duas poses
## caem no MESMO quadro (é o que mantém a contagem de imagens distintas).
##
## Cada valor é `[folha, coluna]` ou `[folha, coluna, derivada]`. A célula no
## disco é `celula_completa(folha, linha, coluna)`; ver `tools/recorta_mirim.py`.
## Folhas: 0 andar · 1 correr · 2 guarda · 3 itens · 4 pistola · 5 queda.
## Linhas da folha: 0 frente · 1 esquerda · 2 direita · 3 costas — o perfil da
## casa é o que olha para a DIREITA (o campo espelha para a esquerda).
##
## O que ficou SEM uso, e por quê: a folha da pistola inteira (o cliente pôs o
## frasco como ataque básico), beber o tônico (o jogo não sabe se o item foi em
## si mesmo), ajoelhar e levantar (não há evento de quase-queda nem de reviver),
## o quarto quadro da corrida (o ciclo tem três poses) e a linha ESQUERDA.
const LINHA_DA_VISTA := {"frente": 0, "perfil": 2, "costas": 3}
## Uma pose autoral de vitória por herói (05/10/2026). As células 600 ficam
## em `art/importado/` para usar o mesmo carregamento e o mesmo tamanho das
## demais poses. A comemoração é frontal de propósito: o desenho é uma pose
## única, feita para ser lida no pódio independentemente do lado da batalha.
const VITORIA_DESENHADA := {
	"alan_final": 600, "bill_final": 600, "bradesko_final": 600,
	"gabideus_final": 600, "juka_final": 600, "kobbin_final": 600,
	"leo_final": 600, "lu_final": 600, "lucca_invocador_v2": 600,
	"mv_final": 600, "niwa_final": 600, "reger_final": 600,
	"ronin_hd_v2": 600, "thauan_final": 600, "tico_final": 600,
	"mirim_alquimista": 600,
}
const FOLHA_COMPLETA := {
	"mirim_alquimista": {
		"parado": [2, 0], "parado2": [2, 0, "respiro"],
		## Um passo por casa, como a `CAMINHADA_DESENHADA` dos catorze: contato A,
		## passagem no alto do arco, contato B na virada; a casa seguinte passa
		## pela OUTRA passagem e volta ao contato A. Antes o ciclo ímpar tocava a
		## folha de trás para frente (3, 2, 1, 0) e o mesmo pé pisava duas vezes.
		## Sem derivada nenhuma: as pernas são desenho.
		"andar_a": [0, 0], "salto": [0, 1], "andar_a2": [0, 1], "andar_b": [0, 2],
		"salto2": [0, 3], "andar_b2": [0, 3],
		"escalar": [0, 1],
		"correr_a": [1, 0], "correr_ar": [1, 1], "correr_b": [1, 2],
		## O ataque básico é o frasco arremessado: tira, arma o braço, solta.
		"preparo": [3, 0], "preparo2": [3, 1], "ataque_a": [3, 1, "passo"],
		"ataque": [3, 2], "golpe_fim": [3, 2, "respiro"], "golpe_volta": [2, 0],
		## As habilidades dele também são frascos: o mesmo gesto, no tempo da magia.
		"conjura_a": [3, 0], "conjura_b": [3, 1], "magia": [3, 2],
		"magia_b": [2, 0, "respiro"],
		"usar_a": [3, 0], "usar_b": [3, 2],
		"defesa": [2, 1], "defesa2": [2, 1, "respiro"],
		"dano": [2, 2], "dano_b": [2, 2, "respiro"],
		"esquiva": [2, 3], "esquiva_b": [2, 3, "passo"],
		"derrota": [5, 1],
		"vitoria": [5, 3], "vitoria_b": [5, 3, "respiro"],
	},
}


static func celula_completa(folha: int, linha: int, coluna: int) -> int:
	return 100 + folha * 16 + linha * 4 + coluna


## A CAMINHADA desenhada dos catorze (13/09/2026).
##
## As folhas do Codex em `art/herois_movimento_aprovacao/03-16/` trazem só a
## caminhada, nas quatro direções; o resto das poses continua nas nove células
## de sempre. `tools/recorta_caminhada_herois.py` grava cada quadro em 128x160,
## na estatura do parado, como `<arquetipo>_<200 + linha*4 + coluna>` — linha
## 0 frente, 2 perfil (olhando para a direita), 3 costas; coluna 0 contato A,
## 1 passagem, 2 contato B, 3 passagem.
##
## UM PASSO POR CASA. O ciclo par e o ímpar juntos tocam a passada inteira em
## duas casas, e a passagem cai em `salto`/`salto2`, que é o alto do arco: o
## corpo sobe quando as pernas se cruzam e desce quando o pé toca, na virada da
## casa. Tocar os quatro quadros numa casa só dava dois passos por casa, e o
## ciclo ímpar, que volta de trás para frente, repetia o mesmo pé duas vezes.
##
## Corrida: contato A, passagem, contato B — a folha de andar em cadência
## dobrada, porque não há folha de corrida para eles.
const CAMINHADA_BASE := 200
const CAMINHADA_DESENHADA := [
	"bill_final", "bradesko_final", "gabideus_final", "juka_final",
	"kobbin_final", "leo_final", "lu_final", "lucca_invocador_v2",
	"mv_final", "niwa_final", "reger_final", "ronin_lancer_hd", "ronin_hd_v2",
	"thauan_final", "tico_final",
	## O Alan foi o primeiro aprovado (folha 01-alan, xadrez pintado).
	"alan_final",
]
## O parado de quem tem caminhada desenhada: o quadro de passagem (coluna 1),
## e o `parado2` com o respiro de sempre. Ver `resolver`.
const PARADO_DA_CAMINHADA := {"parado": "", "parado2": "respiro"}
const COLUNA_DA_CAMINHADA := {
	"andar_a": 0, "salto": 1, "andar_a2": 1, "andar_b": 2,
	"salto2": 3, "andar_b2": 3,
	"escalar": 1,
	"correr_a": 0, "correr_ar": 1, "correr_b": 2,
}


static func celula_da_caminhada(vista: String, coluna: int) -> int:
	return CAMINHADA_BASE + int(LINHA_DA_VISTA[vista]) * 4 + coluna


## O CICLO DE OITO QUADROS (22/09/2026): contato → recuo → passagem → elevação,
## uma perna e depois a outra, com folha própria de corrida e um quadro de freio.
##
## Numeração: `300 + linha*8 + n` para andar, `340 + linha*8 + n` para correr e
## `380 + linha` para o freio, com as mesmas linhas de `LINHA_DA_VISTA`. Hoje só
## o bestiário (`tools/gera_bichos.py`) grava estas células; os heróis e os NPCs
## esperam a folha do Codex (`CODEX_PEDIDO_CAMINHADA_8Q_E_NPCS.md`) e, até ela
## chegar, `UnitSprite3D.pose_do_ciclo` traduz o quadro n para a folha de quatro
## que cada um já tem — o motor é o mesmo, só a arte muda.
const CICLO_ANDAR_BASE := 300
const CICLO_CORRER_BASE := 340
const FREIO_BASE := 380
const QUADROS_DO_CICLO := 8


static func celula_do_ciclo(correndo: bool, vista: String, n: int) -> int:
	return (CICLO_CORRER_BASE if correndo else CICLO_ANDAR_BASE) \
			+ int(LINHA_DA_VISTA[vista]) * QUADROS_DO_CICLO + n


static var _tem_ciclo := {}


## Se este arquétipo tem a folha de oito quadros (de andar, ou de correr).
static func tem_ciclo(arquetipo: String, correndo := false) -> bool:
	if arquetipo == "":
		return false
	var chave := "%s|%s" % [arquetipo, correndo]
	if not _tem_ciclo.has(chave):
		_tem_ciclo[chave] = ResourceLoader.exists(pasta_de(arquetipo) + "%s_%d.png" % [
			arquetipo, celula_do_ciclo(correndo, "perfil", 0)])
	return bool(_tem_ciclo[chave])


## A célula de uma pose do ciclo (`passo_N`, `corre_N`, `freio`), ou -1.
static func celula_da_pose_do_ciclo(pose: String, vista: String) -> int:
	if not LINHA_DA_VISTA.has(vista):
		return -1
	if pose == "freio":
		return FREIO_BASE + int(LINHA_DA_VISTA[vista])
	if pose.begins_with("passo_") or pose.begins_with("corre_"):
		var n := int(pose.substr(6))
		if n >= 0 and n < QUADROS_DO_CICLO:
			return celula_do_ciclo(pose.begins_with("corre_"), vista, n)
	return -1


static var _passada_medida := {}


## O comprimento de UM passo desenhado, em casas.
##
## É o número que casa a velocidade com a passada: o motor troca de quadro pela
## DISTÂNCIA andada e não pelo relógio, e um passo (meio ciclo) cobre exatamente
## esta distância. Se o boneco andasse uma casa por passo com um passo desenhado
## de 0,8 casa, o pé de apoio escorregaria 0,2 casa a cada pisada.
##
## Medido no quadro de contato de perfil: a largura ocupada pelos dois pés
## menos o comprimento de um pé (12% da altura), convertida pela escala da
## placa — uma casa vale 55 pixels da célula de 160 linhas.
static func passada_em_casas(arquetipo: String) -> float:
	if arquetipo == "":
		return 1.0
	if _passada_medida.has(arquetipo):
		return float(_passada_medida[arquetipo])
	var medida := 1.0
	var cel := celula_do_ciclo(false, "perfil", 0) if tem_ciclo(arquetipo) \
			else celula_da_caminhada("perfil", 0)
	var caminho := pasta_de(arquetipo) + "%s_%d.png" % [arquetipo, cel]
	if ResourceLoader.exists(caminho):
		var img := (load(caminho) as Texture2D).get_image()
		var r := img.get_used_rect()
		if r.size.y > 8:
			var faixa := maxi(2, int(r.size.y * 0.06))
			var x0 := img.get_width()
			var x1 := -1
			for y in range(r.end.y - faixa, r.end.y):
				for x in range(r.position.x, r.end.x):
					if img.get_pixel(x, y).a > 0.5:
						x0 = mini(x0, x)
						x1 = maxi(x1, x)
			if x1 > x0:
				var px_por_casa := 55.0 * float(img.get_height()) / 160.0
				var passo_px := float(x1 - x0) - float(r.size.y) * 0.12
				medida = clampf(passo_px / px_por_casa, 0.55, 1.25)
	_passada_medida[arquetipo] = medida
	return medida


## Quem anda com a passada DESENHADA: a folha completa do Mirim ou a caminhada
## dos catorze. As pernas dessas se medem pelo desenho, e não pelo tornozelo.
static func passada_desenhada(arq: String) -> bool:
	return FOLHA_COMPLETA.has(arq) or anda_desenhado(arq)


## Poses que NÃO têm célula própria e são DERIVADAS de outra.
##
## A folha dá uma imagem por direção, e o jogo pede duas: parado e `parado2`,
## `andar_a` e `andar_a2`. Sem quadro derivado os dois caíam na mesma célula, e
## o resultado era visível — **andando de frente ou de costas o personagem era
## uma imagem parada deslizando pelo chão**, porque de lado a folha oferece dois
## perfis e de frente não oferece nada.
##
## A derivada é o `respiro`: o tronco desce um pixel e as pernas ficam. É o
## truque mais velho da arte em pixel e funciona pelo mesmo motivo de sempre —
## o olho lê peso descendo, não lê um pixel.
##
## Um pixel, e só no tronco, de propósito. Deformar o corpo inteiro é o que o
## cliente rejeitou duas vezes no ataque, e o ataque continua sem nada disto:
## nenhuma pose do golpe está nesta tabela.
## As derivadas que valem SÓ de frente e de costas.
##
## De perfil a folha entrega dois desenhos distintos para a caminhada, e a
## caminhada acontece sozinha — mexer neles seria deformar arte boa. De frente e
## de costas ela entrega UM, e é aí que o corpo precisa de ajuda.
##
## Esta tabela é consultada antes da geral (ver `resolver`), e é a única coisa
## no arquivo que depende da vista. Vale a exceção: o defeito que ela conserta
## também só existe numa vista.
const DERIVADA_CHAPADA := {
	"andar_a": "passada_e",
	"andar_b": "passada_d",
	"correr_a": "passada_e",
	"correr_ar": "passada_d",
	## `salto` cai no mesmo quadro derivado de `andar_a2` se usar "respiro",
	## e dois quadros iguais no meio do ciclo devolvem metade do defeito. Com
	## "passo" as quatro imagens do ciclo de frente ficam distintas:
	## passada esquerda, pernas descendo, tronco descendo, passada direita.
	"salto": "passo",
}

const DERIVADA := {
	"parado2": "respiro",
	"andar_a2": "respiro",
	"andar_b2": "passo",
	"salto2": "respiro",
	## As poses de evento que caem na MESMA célula da pose vizinha precisam do
	## quadro derivado pelo mesmo motivo de sempre: sem ele, o par vira uma
	## imagem parada e o gesto não acontece.
	##
	## `defesa2` respira porque segurar posição dura um turno inteiro.
	## `esquiva_b` respira porque a volta ao eixo não pode ser um estalo.
	## `correr_a` e `correr_ar` são as duas metades do ciclo que caem no mesmo
	## perfil alternado — sem derivada, correr de frente seria uma imagem
	## deslizando, que foi exatamente o defeito que o `respiro` já consertou na
	## caminhada.
	## `salto` VOLTA para a tabela geral, e a licao vale o comentario.
	##
	## Eu o movi para `DERIVADA_CHAPADA` achando que so a vista de frente
	## precisava dele. De frente precisava mesmo — la ele divide celula com
	## `andar_a2` e "respiro" nos dois davam duas imagens iguais. Mas DE PERFIL
	## ele divide celula com `andar_a`, e tirando-o daqui os dois viraram a mesma
	## imagem: o perfil, que sempre funcionou, caiu de quatro quadros para tres.
	##
	## Consertar uma vista quebrando outra e o preco de uma tabela que depende da
	## vista. As duas entradas coexistem: esta vale no perfil, a de
	## `DERIVADA_CHAPADA` a substitui de frente e de costas.
	"salto": "recolher",
	"defesa2": "respiro",
	## As duas metades da esquiva ficam na mesma célula da pose parada — é o
	## preço de não trocar de vista. Então elas PRECISAM da derivada, senão o
	## desvio é o boneco parado deslizando para trás. `esquiva` agacha (tronco
	## desce) e `esquiva_b` se reergue pelas pernas.
	"esquiva": "respiro",
	"esquiva_b": "passo",
	"correr_a": "passo",
	"correr_ar": "respiro",

	## --- Os três gestos que a medição pegou parados ---
	##
	## Contei as imagens DISTINTAS que cada sequência mostra, por bytes, nos
	## dezesseis e nas três vistas. O resultado:
	##
	##   magia    4 poses na tabela  ->  2 imagens
	##   dano     2 poses            ->  1 imagem
	##   vitória  1 pose             ->  1 imagem
	##
	## Ou seja: a tabela de tempos da magia gastava quatro passos e o olho via
	## dois; o segundo quadro do dano era o primeiro de novo; e a comemoração
	## era um boneco parado três segundos. **Ter pose na tabela e ter imagem na
	## tela são coisas diferentes**, e só a contagem separa as duas.
	##
	## O conserto é o mesmo de sempre e não inventa desenho: quando duas poses
	## caem na MESMA célula, a segunda ganha um quadro derivado. `respiro` desce
	## o tronco, `passo` desce as pernas.
	"conjura_b": "respiro",
	"magia_b": "passo",
	"dano_b": "respiro",
	"vitoria_b": "respiro",
}

## Quando a célula pedida NÃO existe, o quadro é reconstruído em vez de só recuar.
##
## A cadeia de `RECUO` resolve o caso geral bem: golpe recua para guarda, guarda
## recua para perfil, e o personagem continua no estilo desenhado em vez de
## voltar a ser boneco gerado no meio da animação.
##
## Ela não resolve DUAS poses, e a conta é feia:
##
##   **dano**    — só os heróis 00 a 07 têm essa célula. Os oito da parte 2 não
##                 têm, e para eles `RECUO` devolvia a de FRENTE: **metade do
##                 elenco apanhava em pé, parado, de braços ao lado do corpo,
##                 encarando a câmera.** É a reação mais frequente do jogo
##                 inteiro e ela simplesmente não acontecia para oito pessoas.
##   **derrota** — NENHUM dos dezesseis tem. As duas folhas não trazem quadro
##                 de queda; só os bichos trazem. Então os heróis morriam na
##                 célula de dano (os oito primeiros) ou EM PÉ (os outros oito).
##
## Recuar mais fundo não conserta, porque não há para onde: o desenho não existe
## em folha nenhuma. Então aqui ele é CONSTRUÍDO a partir do que existe, pela
## mesma técnica que o `respiro` já usa e pelo mesmo motivo — é a diferença
## entre uma aproximação e nada.
##
## Isto é aproximação, e vale dizer em voz alta: o conserto de verdade é um
## quadro desenhado de dano e um de queda para os dezesseis. Enquanto ele não
## vem, o corpo ao menos reage.
const SOCORRO := {
	DANO: "cambaleio",
	DERROTA: "colapso",
}

## Quanto o corpo encolhe ao apanhar, e quanto ele alarga.
##
## Sete por cento. É pouco de propósito: `apanhar()` foi ajustado com o cliente
## para NÃO empurrar, NÃO achatar e NÃO piscar branco — a informação fica toda no
## desenho e o efeito todo no estouro alaranjado. Um esmagamento forte aqui
## desfaria essa decisão pela porta dos fundos.
##
## A diferença é que aquilo era movimento da PLACA e isto é um quadro parado: um
## corpo desenhado comprimido lê como corpo absorvendo pancada; uma placa
## achatando e voltando lê como interruptor. E, principalmente, isto só existe
## para quem não tem o desenho — quem tem continua com o desenho intacto.
const QUEDA_ALTURA := 0.88
const QUEDA_LARGURA := 1.10

## A queda não tem fator: ela tem PROPORÇÃO ALVO.
##
## Foi assim que a primeira tentativa errou, e o erro é instrutivo. Comprimir a
## 52% funcionava para quem partia de um quadro já agachado — o Kobbin, cuja
## célula de dano é um corpo curvado, virava um corpo caído perfeito. E não
## funcionava para quem partia de um quadro EM PÉ: a MV comprimida a 52%
## continuava de pé, só menor. Um personagem que morre encolhendo.
##
## O que faz um corpo ler como caído não é ele ser menor, é ele ser mais LARGO
## que alto. Então o alvo é a proporção, e o fator sai dela: a mesma conta
## devolve 0,56 para quem já está curvado e 0,33 para quem está ereto, e os dois
## chegam deitados.
##
## Os limites existem porque a conta sozinha exagera nos extremos — um corpo
## muito fino pediria uma compressão que vira mancha, e um bicho já deitado
## pediria compressão nenhuma quando ainda assim ele precisa CEDER um pouco.
const MORTE_ASPECTO := 1.55
const MORTE_LARGURA := 1.20
const MORTE_MIN := 0.34
const MORTE_MAX := 0.72

## Onde fica a cintura, em fração da altura do CORPO (e não da célula, que tem
## ar em cima). Acima disso é tronco e desce; abaixo é perna e fica.
const CINTURA := 0.55

## A altura de célula em que TODO número de pixel deste arquivo foi medido.
##
## As células passaram de 64×80 para 128×160 quando o recorte deixou de jogar
## fora a resolução da folha (ver `tools/corta_folhas.py`). Um deslocamento de
## "um pixel" continua escrito como um pixel, mas ele agora vale METADE do que
## valia na tela — e o respiro, que já era o menor movimento possível, sumiria.
##
## Então a unidade não é mais o pixel: é `1/80 da altura da célula`. `_passos`
## converte. Assim a mesma constante serve para as duas resoluções, e para a
## próxima, sem ninguém precisar lembrar de multiplicar.
const ALTURA_BASE := 80


## Quantos pixels DESTA célula valem `n` pixels da célula de referência.
static func _passos(img: Image, n: int) -> int:
	return maxi(1, int(round(float(n * img.get_height()) / float(ALTURA_BASE))))

## Cache de texturas já carregadas. As células são arquivos pequenos, mas
## `load()` a cada quadro de animação é ida ao disco trinta vezes por segundo.
static var _cache: Dictionary = {}


## O arquétipo desta unidade, ou vazio se a folha não cobre.
static func arquetipo_de(u: TacticalUnit) -> String:
	if u == null:
		return ""
	if u.is_ally:
		## Morador: o arquétipo é o próprio id dele em `Moradores`, que vai em
		## `palette_key` porque a vila troca o `unit_name` pelo nome da pessoa.
		if not Moradores.por_id(u.palette_key).is_empty():
			return u.palette_key
		return String(ARQUETIPO_DE_HEROI.get(u.unit_name, ""))
	## O inimigo guarda a família em `role_name`, mas agora com o papel colado
	## ("Ecos · Suporte"). A ficha de origem é a fonte confiável.
	var ed := u.source as EnemyData
	if ed == null:
		return ""
	## A folha PRÓPRIA do bicho ganha da folha da família. Os 52 inimigos comuns
	## têm a sua desde 17/09/2026; as oito fichas nomeadas (os chefes) não estão
	## no mapa e continuam no empréstimo por família, que é onde as oito folhas
	## `mons_*` desenhadas seguem servindo.
	var propria := String(ARQUETIPO_DE_INIMIGO.get(ed.enemy_name, ""))
	if propria != "":
		return propria
	return String(ARQUETIPO_DE_FAMILIA.get(ed.family, ""))


static func cobre(u: TacticalUnit) -> bool:
	return arquetipo_de(u) != ""


## Qual CÉLULA e qual quadro derivado esta pose e vista usam neste arquétipo.
##
## Devolve `{"coluna": int, "derivada": String}`, com coluna `-1` quando não há
## desenho. Não toca em disco de imagem nem em cache: é só a decisão.
##
## Está separada de `textura()` de propósito, e a razão é um teste que eu
## escrevi errado antes de acertar. A regra "ninguém troca de vista ao apanhar"
## precisa ser cobrada, e a primeira versão do teste chamava `_coluna_existente`
## direto, passando a vista na mão. Ele passava — inclusive com o conserto
## REVERTIDO, porque quem tinha deixado de passar a vista era `textura()`, e o
## teste nunca chegava lá. Um teste que reproduz o caminho em vez de percorrê-lo
## não prova nada; só documenta a opinião de quem o escreveu.
##
## Com a decisão num lugar só, cobrar esta função é cobrar o que o jogo faz.
static func resolver(arquetipo: String, pose: String, vista: String) -> Dictionary:
	var vazio := {"coluna": -1, "derivada": ""}
	if arquetipo == "":
		return vazio
	## Ciclo de oito quadros: a célula própria, sem derivada.
	var do_ciclo := celula_da_pose_do_ciclo(pose, vista)
	if do_ciclo >= 0:
		if ResourceLoader.exists(pasta_de(arquetipo) + "%s_%d.png" % [arquetipo, do_ciclo]):
			return {"coluna": do_ciclo, "derivada": ""}
		return vazio
	## Vitória desenhada ganha da pose antiga de frente e da folha completa do
	## Mirim; `vitoria_b` usa a derivada de respiro da mesma arte.
	##
	## A derivada é o conserto de 06/10/2026: a entrega devolvia a MESMA célula
	## para as duas poses, e o pódio dos dezesseis alterna justamente
	## `vitoria` e `vitoria_b` — dois nomes, um desenho, e o vencedor volta a
	## ficar congelado na tela de vitória. O comentário acima já descrevia o
	## respiro antes de o código fazê-lo.
	if VITORIA_DESENHADA.has(arquetipo) and pose in ["vitoria", "vitoria_b"]:
		return {"coluna": int(VITORIA_DESENHADA[arquetipo]),
			"derivada": "respiro" if pose == "vitoria_b" else ""}
	## Herói de folha completa: o quadro desenhado da própria pose, na própria
	## vista. Nenhum recuo e nenhuma derivada além das escritas na tabela.
	if FOLHA_COMPLETA.has(arquetipo) and LINHA_DA_VISTA.has(vista):
		var da_pose: Variant = (FOLHA_COMPLETA[arquetipo] as Dictionary).get(pose, null)
		if da_pose != null:
			var c: Array = da_pose
			var quadro := celula_completa(int(c[0]), int(LINHA_DA_VISTA[vista]), int(c[1]))
			if ResourceLoader.exists(pasta_de(arquetipo) + "%s_%d.png" % [arquetipo, quadro]):
				return {"coluna": quadro, "derivada": String(c[2]) if c.size() > 2 else ""}
	## Caminhada desenhada dos catorze: o quadro da folha, sem derivada.
	if anda_desenhado(arquetipo) and COLUNA_DA_CAMINHADA.has(pose) \
			and LINHA_DA_VISTA.has(vista):
		var passo := celula_da_caminhada(vista, int(COLUNA_DA_CAMINHADA[pose]))
		if ResourceLoader.exists(pasta_de(arquetipo) + "%s_%d.png" % [arquetipo, passo]):
			return {"coluna": passo, "derivada": ""}
	## PARADO em HD (cliente, 16/09/2026): quem tem caminhada desenhada fica
	## parado no quadro de PASSAGEM da própria folha de caminhada, nas quatro
	## direções — mesma roupa, mesma estatura e a resolução HD dela. O parado das
	## nove células não tinha fonte maior que a própria célula.
	if anda_desenhado(arquetipo) and PARADO_DA_CAMINHADA.has(pose) \
			and LINHA_DA_VISTA.has(vista):
		var quieto := celula_da_caminhada(vista, 1)
		if ResourceLoader.exists(pasta_de(arquetipo) + "%s_%d.png" % [arquetipo, quieto]):
			return {"coluna": quieto, "derivada": String(PARADO_DA_CAMINHADA[pose])}
	var mapa: Variant = POSE_PARA_COLUNA.get(pose, null)
	if mapa == null:
		return vazio
	var desejada := int((mapa as Dictionary).get(vista, -1))
	# Lucca's sheet includes a second drawn walking pose in cell 9.
	if arquetipo == "lucca_invocador_v2" and vista == "perfil":
		if pose in ["andar_a", "andar_a2", "correr_a"]:
			desejada = 3
		elif pose in ["andar_b", "andar_b2", "correr_b"]:
			desejada = 9
	## Morador andando: o quadro desenhado da folha dele, sem derivada.
	if arquetipo.begins_with(PREFIXO_MORADOR) and CAMINHADA_DE_MORADOR.has(pose):
		var quadro := int((CAMINHADA_DE_MORADOR[pose] as Dictionary).get(vista, -1))
		if quadro >= 0 and ResourceLoader.exists(pasta_de(arquetipo) + "%s_%d.png" % [arquetipo, quadro]):
			return {"coluna": quadro, "derivada": ""}
	if desejada < 0:
		return vazio
	var coluna := _coluna_existente(arquetipo, desejada, vista)
	if coluna < 0:
		return vazio
	## A derivada entra na CHAVE do cache: parado e `parado2` saem da mesma
	## célula e têm de virar duas texturas diferentes.
	## De frente e de costas, a caminhada usa a derivada FORTE. Ver
	## `DERIVADA_CHAPADA`: é onde a folha só tem uma imagem por direção.
	var derivada := String(DERIVADA.get(pose, ""))
	if vista != "perfil" and DERIVADA_CHAPADA.has(pose):
		derivada = String(DERIVADA_CHAPADA[pose])
	## Célula pedida ausente e pose de reação: reconstrói em vez de só recuar.
	## Ver `SOCORRO` — é o que impede metade do elenco de apanhar em pé.
	if coluna != desejada and SOCORRO.has(desejada):
		## O socorro NÃO pode apagar o segundo quadro.
		##
		## Ele sobrescrevia a derivada, e com isso `dano` e `dano_b` viravam a
		## mesma imagem para os oito heróis que não têm célula de dano — medido:
		## média de 1,5 imagens quando deviam ser 2, com o pior caso em 1. O
		## socorro existe para quem não tem o desenho ter ALGUMA reação; se ele
		## achata os dois quadros num só, devolve o defeito que veio consertar.
		##
		## Então o segundo quadro ganha a versão BRANDA do mesmo gesto, que é o
		## que o quadro de volta significa: o corpo já absorveu e está voltando.
		var socorro := String(SOCORRO[desejada])
		derivada = socorro + "_b" if derivada != "" and socorro == "cambaleio" \
				else socorro
	return {"coluna": coluna, "derivada": derivada}


## A textura desenhada para esta unidade nesta pose e vista, ou `null`.
##
## Devolver `null` é o caminho normal, e não um erro: dez dos dezesseis
## personagens não têm arte desenhada, e o gerador responde por eles.
static func textura(u: TacticalUnit, pose: String, vista: String) -> Texture2D:
	var arq := arquetipo_de(u)
	if arq == "":
		return null
	## Os catorze da `CAMINHADA_DESENHADA` andam pelas células de 128x160. O
	## `ArteMovimento` cortava a mesma folha na hora em 64x80: metade da
	## resolução, figura trocando de tamanho entre parado e andando, e o passo de
	## costas do Lucca e do MV sumindo no tornozelo.
	if not anda_desenhado(arq):
		var movimento := ArteMovimento.textura(arq, pose, vista)
		if movimento != null:
			return movimento

	## A ARMA EQUIPADA NÃO troca o desenho. Decisão do cliente em 13/09/2026.
	##
	## Até ali, quem equipava uma arma do arsenal voltava para o boneco gerado,
	## que sabia desenhar as doze armas — e o personagem trocava de estilo e de
	## resolução ao abrir o baú. O cliente mandou eliminar os bonecos gerados de
	## gente: herói e morador só aparecem desenhados. O preço é dito: a arma
	## equipada aparece na ficha e nos números, e o corpo continua com a arma
	## pintada na folha.
	var escolha := resolver(arq, pose, vista)
	var coluna := int(escolha.get("coluna", -1))
	if coluna < 0:
		return null
	var derivada := String(escolha.get("derivada", ""))
	var celula := "%s_%d" % [arq, coluna]
	var chave := celula if derivada == "" else "%s@%s" % [celula, derivada]
	## A TINTA entra na chave do cache.
	##
	## Sem isto, a primeira família a pedir a folha grava a versão dela e todas
	## as outras recebem aquela — o Cardume sairia cinza-lobo porque a Alcateia
	## chegou primeiro, e não haveria erro nenhum, só a cor errada calada. É o
	## mesmo acidente que o cache do `SpriteFactory` já sofreu com a arma.
	var tinta := tinta_de(u)
	if not tinta.is_empty():
		chave = "%s@t%s_%d" % [chave, (tinta["cor"] as Color).to_html(false),
			int(round(float(tinta["claro"]) * 100.0))]
	if _cache.has(chave):
		return _cache[chave]
	var caminho := pasta_de(arq) + celula + ".png"

	var origem := load(caminho) as Texture2D
	if origem == null:
		_cache[chave] = null
		return null
	## Mipmaps, e reconstruída como `ImageTexture` em vez de sair do importador.
	##
	## O mundo roda num SubViewport rebaixado e o personagem ocupa uns trinta
	## pixels do alvo. Sem mipmap, amostrar oitenta linhas em trinta pela regra
	## do vizinho mais próximo joga fora dois terços delas e o boneco desmancha.
	## É o mesmo tratamento que o sprite gerado recebe — e fazê-lo aqui, e não
	## nas opções de importação, garante que os dois caminhos saiam iguais sem
	## depender de um arquivo `.import` que alguém pode regravar sem querer.
	var img := origem.get_image()
	## A folha invertida é endireitada AQUI, antes de tudo.
	##
	## Antes das derivadas de propósito: `_passada` e `_passo` deslocam pixels
	## para os lados e recebem o sentido da passada por argumento. Endireitar
	## depois delas espelharia a passada junto e a perna da frente viraria a de
	## trás. Endireitando primeiro, todo o resto do arquivo trabalha com uma
	## convenção só.
	##
	## E só a vista de PERFIL: espelhar a de frente trocaria a mão da espada de
	## quem está encarando a câmera, que é defeito novo, não conserto.
	if vista == SpriteFactory.PERFIL \
			and coluna in (PERFIL_INVERTIDO.get(arq, []) as Array):
		var direita := Image.create_empty(img.get_width(), img.get_height(),
			false, img.get_format())
		direita.copy_from(img)
		direita.flip_x()
		img = direita
	if derivada == "respiro":
		img = _respirar(img)
	elif derivada == "passo":
		img = _passo(img)
	elif derivada == "recolher":
		img = _recolher(img)
	elif derivada == "passada_e":
		img = _passada(img, 1)
	elif derivada == "passada_d":
		img = _passada(img, -1)
	elif derivada == "cambaleio":
		img = _comprimir(img, QUEDA_ALTURA, QUEDA_LARGURA)
	elif derivada == "cambaleio_b":
		## Metade do caminho de volta: o corpo já se reergue.
		img = _comprimir(img, (QUEDA_ALTURA + 1.0) * 0.5, (QUEDA_LARGURA + 1.0) * 0.5)
	elif derivada == "colapso":
		img = _comprimir(img, _fator_de_queda(img), MORTE_LARGURA)
	## Retinta DEPOIS da derivada: as derivadas mexem em geometria (passo,
	## respiro, colapso) e nenhuma delas lê cor, então a ordem só muda quantos
	## pixels são percorridos. Antes seria retintar quadros que serão cortados.
	if not tinta.is_empty():
		img = _retintar(img, tinta["cor"], float(tinta["claro"]))
	img.generate_mipmaps()
	var tex := ImageTexture.create_from_image(img)
	_cache[chave] = tex
	return tex


## --- A folha emprestada não pode servir seis bichos iguais ---------------------
##
## ## O defeito que só a folha de contato pegou
##
## Vinte e quatro famílias e oito folhas desenhadas. As suítes ficaram verdes, o
## teste de registro passou, e a folha de contato mostrou o que nenhum número
## dizia: **seis linhas seguidas com exatamente o mesmo lobo**. A Alcateia e o
## Cardume caem os dois em `mons_lobo`, três fichas cada, e a arte desenhada não
## varia por bicho nenhum — mesma folha, mesmo pixel, seis vezes.
##
## É o mesmo defeito que `PALETAS_INIMIGO` já tinha consertado do lado do
## gerador ("dez inimigos chegavam ao campo com o MESMO contorno"), reaparecendo
## pelo lado da arte importada, onde ninguém estava olhando.
##
## ## O que isto conserta e o que NÃO conserta
##
## Conserta a COR: cada família emprestada recebe o matiz da paleta dela, e
## dentro da família o nível clareia ou escurece. Seis lobos idênticos viram um
## lobo cinza-névoa, um lobo prateado de raso, e cada um mais claro ou mais
## escuro que os irmãos.
##
## **Não conserta o contorno.** Continuam sendo oito silhuetas desenhadas, e
## quando a câmera afasta o suficiente para a cor morrer, a Alcateia e o Cardume
## voltam a ser o mesmo bicho. Isso é arte que precisa ser desenhada, está
## pedido em `Processo-Estilo-Visual/Pedido-de-Arte.md`, e não adianta nenhum
## número aqui dizer o
## contrário.
##
## ## Por que a cor sai da paleta do gerador
##
## Porque uma segunda tabela de cor divergiria da primeira em silêncio — o bicho
## sairia de um tom no sprite gerado e de outro na arte desenhada, conforme o
## jogador estivesse ou não com a arma de identidade. Uma fonte só.

## As oito famílias para quem a folha foi desenhada. Estas NÃO são retintadas:
## mexer nelas seria estragar arte que já está certa para consertar arte que
## está emprestada.
const FAMILIAS_COM_FOLHA_PROPRIA := [
	"inimigo_geleiformes", "inimigo_espiritos_elementais", "inimigo_feras_da_mare",
	"inimigo_wyrms", "inimigo_ecos", "inimigo_guardioes_de_pedra",
	"inimigo_trapaceiros_das_sombras", "inimigo_chefes",
]

## Quanto do matiz da família entra. Em 1.0 a folha vira uma silhueta chapada de
## uma cor só; em 0.0 nada muda. 0.72 foi escolhido para o desenho continuar
## legível — o sombreado mora no VALOR, e o valor não é tocado.
const FORCA_DA_TINTA := 0.72

## O nível clareia ou escurece dentro da família, e é o que separa a Larva da
## Rainha sem folha nova. Preso numa faixa estreita de propósito: passar disso
## e o bicho de nível baixo vira um borrão branco.
const NIVEL_NEUTRO := 8.0
const PASSO_DO_NIVEL := 0.016
const CLARO_MIN := 0.86
const CLARO_MAX := 1.14

## Abaixo desta saturação o pixel é considerado cinza e passa intacto. Ver
## `_retintar` — foi o número que a folha de contato cobrou.
const CINZA_MAXIMO := 0.14


## O tom desta unidade, ou vazio quando a folha já é dela.
static func tinta_de(u: TacticalUnit) -> Dictionary:
	if u == null or u.is_ally:
		return {}
	var chave := String(u.palette_key)
	if not chave.begins_with("inimigo_"):
		return {}
	if chave in FAMILIAS_COM_FOLHA_PROPRIA:
		return {}
	## Bicho com folha própria não se retinta. A tinta existe para a folha
	## EMPRESTADA não servir seis criaturas idênticas; a folha do bestiário
	## gerado já nasce na cor da espécie, e pintar por cima jogaria fora
	## justamente a variedade que o cliente pediu — o ferrão amarelo da vespa
	## viraria amarelo-família, e a lanterna do peixe perderia o miolo quente.
	if arquetipo_de(u).begins_with(PREFIXO_BICHO):
		return {}
	if not SpriteFactory.PALETAS_INIMIGO.has(chave):
		return {}
	var claro := clampf(1.0 - (float(u.level) - NIVEL_NEUTRO) * PASSO_DO_NIVEL,
		CLARO_MIN, CLARO_MAX)
	return {"cor": SpriteFactory.PALETAS_INIMIGO[chave]["corpo"] as Color,
		"claro": claro}


## Puxa a imagem para o matiz alvo PRESERVANDO O VALOR de cada pixel.
##
## O sombreado de uma folha desenhada mora inteiro no valor: as dobras, o
## volume, o contorno escuro. Trocar matiz e saturação e deixar o valor em paz é
## o que faz um lobo cinza virar um lobo azulado em vez de virar uma mancha.
##
## Trocar o valor junto foi a primeira versão, e ela apagava o desenho.
static func _retintar(origem: Image, cor: Color, claro: float) -> Image:
	var img := Image.create(origem.get_width(), origem.get_height(), false,
		origem.get_format())
	for y in range(origem.get_height()):
		for x in range(origem.get_width()):
			var c := origem.get_pixel(x, y)
			if c.a <= 0.004:
				continue
			## Pixel quase cinza fica INTEIRO como está — nem matiz nem
			## saturação.
			##
			## A primeira versão preservava só o matiz e ainda empurrava a
			## saturação para a da família. O resultado apareceu na folha de
			## contato: a sombra no chão, que é cinza com um fio de ruído de
			## matiz, virou uma mancha vermelha saturada debaixo de cada bicho.
			## Saturar um cinza não o aproxima da cor da família — ele revela o
			## matiz de ruído que estava invisível, e cada pixel revela um
			## diferente.
			##
			## O contorno preto, o branco do dente e a sombra são os três casos,
			## e nenhum deles é cor da família.
			var cinza := c.s <= CINZA_MAXIMO
			var s_novo: float = c.s if cinza else lerpf(c.s, cor.s, FORCA_DA_TINTA)
			var h_novo: float = c.h if cinza else cor.h
			var v_novo := clampf(c.v * claro, 0.0, 1.0)
			var novo := Color.from_hsv(h_novo, s_novo, v_novo, c.a)
			img.set_pixel(x, y, novo)
	return img


## O quadro de PASSO: o tronco onde estava, as pernas um pixel abaixo.
##
## É o respiro ao contrário, e existe para a caminhada ter TRÊS imagens em vez
## de duas. Com duas, andar de frente era o corpo alternando entre dois quadros
## quase iguais; com três, o ciclo é neutro → tronco desce → pernas descem, que
## é a leitura de peso passando de um pé para o outro.
##
## As pernas descendo alongam a passada em um pixel. Isso é deformação, e é por
## isso que está SÓ na caminhada: o ataque não deforma nada, e nenhuma pose do
## golpe entra na tabela de derivadas.
static func _passo(origem: Image) -> Image:
	var r := origem.get_used_rect()
	if r.size.y < 8:
		return origem
	var l := origem.get_width()
	var a := origem.get_height()
	var cintura: int = r.position.y + int(r.size.y * CINTURA)

	var d := _passos(origem, 1)
	var saida := Image.create_empty(l, a, false, origem.get_format())
	## Pernas primeiro, `d` pixels abaixo, e a cópia começa `d` ACIMA da cintura.
	##
	## Começava na própria cintura, e isso deixava `d` linhas vazias logo abaixo
	## dela — uma fresta transparente atravessando o corpo. Com `d` valendo um
	## pixel numa arte de cento e sessenta linhas ninguém viu por meses; a folha
	## de conferência da caminhada mostrou na primeira olhada, e o mesmo erro
	## estava na derivada nova, onde `d` é maior e o risco ficou grosso.
	##
	## Deslocar imagem é sempre a mesma conta: ou se traz o que entra pela borda,
	## ou se deixa buraco.
	saida.blit_rect(origem, Rect2i(0, cintura - d, l, a - cintura),
		Vector2i(0, cintura))
	## Tronco por cima, no lugar, misturando pelo alfa.
	saida.blend_rect(origem, Rect2i(0, r.position.y, l, cintura - r.position.y),
		Vector2i(0, r.position.y))
	return saida


## RECOLHER: as pernas SOBEM, e é o quadro do corpo no ar.
##
## É o `passo` ao contrário, e nasceu de uma medição que desmentiu a minha
## primeira explicação. O ciclo de caminhada tem quatro poses, e de perfil ele
## sempre mostrou TRÊS imagens: `salto` e `andar_a2` caem na mesma célula
## desenhada e dividiam a mesma derivada, o `respiro`. Eu tinha atribuído isso a
## uma mexida minha; não era — vinha de antes, e o teste antigo até documentava
## o número, cobrando "a caminhada tem três".
##
## Dar ao `salto` uma derivada própria resolveria com qualquer gesto, e é aí que
## a escolha importa: `passo` desce as pernas, e desço-as num quadro que
## representa o corpo NO AR. Recolher é o gesto certo — quem salta dobra as
## pernas para cima — e custa exatamente o mesmo que teria custado o gesto
## errado.
static func _recolher(origem: Image) -> Image:
	var r := origem.get_used_rect()
	if r.size.y < 8:
		return origem
	var l := origem.get_width()
	var a := origem.get_height()
	var cintura: int = r.position.y + int(r.size.y * CINTURA)
	var d := _passos(origem, 1)
	var saida := Image.create_empty(l, a, false, origem.get_format())
	## As pernas sobem `d`, e a cópia vai até `d` ALÉM do pé: sem isso o último
	## pixel do calcanhar some e o personagem fica sem salto do sapato.
	saida.blit_rect(origem, Rect2i(0, cintura, l, a - cintura),
		Vector2i(0, cintura - d))
	saida.blend_rect(origem, Rect2i(0, r.position.y, l, cintura - r.position.y),
		Vector2i(0, r.position.y))
	return saida


## A PASSADA: uma perna vai à frente, a outra fica para trás.
##
## É a peça que faltava, e o cliente disse com todas as letras: "faça meus
## personagens movimentarem as pernas quando andam". Andando de lado, a folha dá
## dois perfis desenhados e a caminhada acontece. Andando de FRENTE ou de
## COSTAS, a folha dá uma imagem só, e o `respiro` e o `passo` que a socorriam
## deslocam UM PIXEL — o suficiente para o corpo respirar, longe do suficiente
## para alguém ver perna se mexendo. O boneco lia como uma figura parada
## deslizando pelo chão, que é exatamente o defeito que os dois vieram consertar
## e consertaram só metade.
##
## Aqui a banda das pernas é cortada AO MEIO no eixo vertical, e as duas metades
## andam em sentidos opostos: uma desce e ABRE, a outra fica e FECHA. Duas
## pernas, alternando. `sentido` +1 e -1 dão os dois quadros do ciclo.
##
## O "e abre" é o conserto de 11/09/2026, e vale escrever o que estava errado
## antes: as duas metades só desciam. O deslocamento era puramente vertical e em
## bloco, então as pernas continuavam coladas uma na outra e o que se via era o
## corpo subindo e descendo — o mesmo efeito do `respiro`, que já existia. O
## cliente relatou isso como "os personagens não movimentam as pernas", e ele
## estava certo: a derivada mexia pixels sem desenhar um passo.
##
## O corte ao meio é grosseiro e funciona porque o corpo visto de frente é
## simétrico: a perna esquerda ocupa a metade esquerda do desenho e a direita a
## direita. De perfil isso seria falso — uma perna está na frente da outra — e é
## por isso que esta derivada NUNCA se aplica ao perfil (ver `resolver`).
##
## A passada sai da ALTURA DO CORPO, e não de um número de pixels.
##
## Comecei com dois pixels fixos e a folha de conferência mostrou o problema na
## hora: a arte desenhada tem célula de cento e sessenta linhas, então dois
## pixels são um e um quarto por cento do corpo — as pernas se mexiam, e
## ninguém veria. O boneco gerado tem oitenta, e nele os mesmos dois pixels
## valeriam o dobro. Número fixo em cima de duas resoluções diferentes acerta em
## nenhuma das duas.
##
## Três e meio por cento da altura do corpo é o que dá passo visível nas duas: uns
## cinco pixels na arte desenhada e três no gerado. O mínimo de dois existe para
## um sprite muito pequeno não perder o passo por arredondamento.
const PASSADA_FRACAO := 0.035
const PASSADA_MIN := 2

## Quanto a perna ABRE de lado, como fração da passada vertical.
##
## Esta constante não existia, e a falta dela era o defeito inteiro. A primeira
## versão de `_passada` descia a banda das pernas em BLOCO e não deslocava nada
## na horizontal: as duas pernas continuavam coladas, uma mais baixa que a
## outra. Isso não é uma passada — é um corpo mancando no lugar, e foi o que o
## cliente viu quando disse que os bonecos não mexem as pernas.
##
## O que faz uma caminhada ser lida de FRENTE é a perna abrir, não descer. De
## frente o passo aparece como a silhueta alargando e estreitando na altura dos
## pés: as pernas se afastam no contato e se fecham na passagem. A queda
## vertical sozinha some — o olho a lê junto com o balanço do tronco, que já
## estava lá.
##
## 0,55 da passada vertical sai da proporção do corpo, e não de gosto: num
## chibi de duas cabeças e meia a perna tem cerca de 45% da altura, e abrir o pé
## meia passada dá um ângulo de uns 12°, que é o passo de caminhada. Mais que
## isso vira marcha de desfile; menos volta a sumir.
const PASSADA_ABERTURA := 0.55

## Da cintura para baixo, quanto do deslocamento cada linha recebe.
##
## O bloco inteiro andava junto, e é por isso que a perna parecia uma peça
## deslizando: coxa e pé saíam na mesma direção e na mesma medida, como se a
## perna fosse rígida. Numa passada o quadril quase não anda e o pé anda tudo —
## é o joelho que come a diferença.
##
## A curva é quadrática (`t * t`), e não linear, pelo mesmo motivo: linear ainda
## move a coxa cedo demais. Com o quadrado, metade da perna se desloca menos de
## um quarto, e o pé leva o deslocamento inteiro.
const PASSADA_CURVA := 2.0

## A faixa de baixo que NÃO anda com a perna: a sombra de contato.
##
## As folhas trazem uma elipse escura pintada sob os pés. Ela é do CHÃO, não do
## corpo — e na primeira versão da abertura ela ia junto com a perna, o que
## punha um bloco preto deslizando para fora da silhueta a cada quadro. Sombra
## que anda com o pé não é sombra: é uma mancha presa no sapato.
##
## Dez por cento da altura do corpo, medido nas folhas. Varrendo as linhas de
## baixo para cima em Alan, Lu e Niwa, a largura opaca cresce até um máximo
## entre 3% e 8% da altura — é a elipse — e só então cai para a largura dos dois
## pés. Dez por cento cobre a elipse inteira nos três com folga, e fica bem
## abaixo do tornozelo, então a bota continua inteira dentro da parte que anda.
const PASSADA_SOMBRA := 0.10
const PASSADA_SOMBRA_MIN := 3

static func _passada(origem: Image, sentido: int) -> Image:
	var r := origem.get_used_rect()
	if r.size.y < 12 or r.size.x < 6:
		return origem
	var l := origem.get_width()
	var a := origem.get_height()
	var cintura: int = r.position.y + int(r.size.y * CINTURA)
	var meio: int = r.position.x + int(r.size.x * 0.5)
	var alto := a - cintura
	var px := maxi(PASSADA_MIN, int(round(float(r.size.y) * PASSADA_FRACAO)))

	var saida := Image.create_empty(l, a, false, origem.get_format())
	## Cada metade das pernas desce puxando a CÓPIA DE CIMA junto.
	##
	## Este é o ponto em que a primeira versão errou, e o erro era visível: eu
	## copiava a banda das pernas a partir da cintura e a colava `px` abaixo, o
	## que deixava `px` linhas vazias logo abaixo da cintura. Na folha de
	## conferência isso apareceu como um risco escuro atravessando o escudo, e a
	## minha primeira explicação — "é o tronco que subiu" — estava errada: o
	## risco continuava nos quadros em que o tronco não subia.
	##
	## Copiar a partir de `cintura - px` resolve sem tapar nada: o conteúdo desce
	## os mesmos `px` e a faixa de cima é preenchida pelo pedaço de corpo que
	## estava logo acima dela. Deslocar imagem é sempre isto — ou se traz o que
	## entra, ou se deixa buraco.
	## A abertura lateral. Positiva afasta do centro, negativa aproxima — é o
	## que faz a silhueta alargar no contato e fechar na passagem.
	var dx := maxi(1, int(round(float(px) * PASSADA_ABERTURA)))
	## O chão termina aqui: desta linha para baixo é a sombra pintada, e ela
	## fica exatamente onde está.
	var chao: int = r.position.y + r.size.y
	var sombra := maxi(PASSADA_SOMBRA_MIN,
		int(round(float(r.size.y) * PASSADA_SOMBRA)))
	var ate: int = maxi(cintura + 1, chao - sombra)

	var e_desce := sentido > 0
	## AS DUAS pernas abrem para fora, e é isso que faz o passo aparecer.
	##
	## A primeira versão desta abertura mandava a metade que desce para fora e a
	## outra para dentro, e o resultado foi medido em zero: as duas acabavam
	## indo para o MESMO lado, e o corpo inteiro transladava sem a silhueta
	## mudar de largura. Translação não é passo — é o boneco escorregando de
	## lado, que é o mesmo defeito com outra fantasia.
	##
	## De frente, o que o olho lê numa caminhada é a silhueta ABRINDO no contato
	## e FECHANDO na passagem. Então os dois quadros de contato (`passada_e` e
	## `passada_d`) abrem, e quem fecha são os quadros de passagem do ciclo —
	## `salto` e `andar_a2`, que usam `passo` e `respiro` e não mexem em x.
	##
	## `sentido` continua separando os dois contatos: ele decide qual perna
	## DESCE, que é o peso do corpo mudando de pé. Fora é −x na esquerda e +x na
	## direita.
	_meia_perna(saida, origem, 0, meio, cintura, ate, px, e_desce, -dx)
	_meia_perna(saida, origem, meio, l - meio, cintura, ate, px, not e_desce, dx)
	## E a sombra por último, intacta e da imagem original.
	saida.blend_rect(origem, Rect2i(0, ate, l, a - ate), Vector2i(0, ate))
	## E o tronco por cima, com um pixel de balanço no contratempo: o corpo sobe
	## quando a perna da frente estica. Sem ele a metade de cima fica rígida e a
	## caminhada lê como pernas mexendo debaixo de uma estátua.
	var bob := -maxi(1, px / 3) if sentido > 0 else 0
	saida.blend_rect(origem,
		Rect2i(0, r.position.y, l, cintura - r.position.y + absi(bob)),
		Vector2i(0, r.position.y + bob))
	return saida


## Uma perna: a banda de `x` a `x + larg`, da cintura para baixo, deslocada
## LINHA A LINHA — nada de mover o bloco inteiro.
##
## Cada linha recebe uma fração do deslocamento conforme desce: zero no quadril,
## tudo no pé, pela curva de `PASSADA_CURVA`. É o que transforma um retângulo
## deslizando numa perna que dobra.
##
## Copiar de `cintura - px` para `cintura` (e não o contrário) continua valendo,
## e o motivo está em `_passada`: o conteúdo desce e a faixa de cima é
## preenchida pelo pedaço de corpo que estava logo acima, em vez de ficar um
## rasgo vazio abaixo da cintura.
static func _meia_perna(saida: Image, origem: Image, x: int, larg: int,
		cintura: int, ate: int, px: int, desce: bool, dx: int = 0) -> void:
	if larg <= 0:
		return
	var a := origem.get_height()
	var altura := ate - cintura
	if altura <= 0:
		return
	for i in range(altura):
		## `t` é o quanto esta linha está para baixo dentro da perna: 0 no
		## quadril, 1 no pé.
		var t := float(i) / float(altura)
		var peso := pow(t, PASSADA_CURVA)
		var desloca_y := int(round(float(px) * peso)) if desce else 0
		var desloca_x := int(round(float(dx) * peso))
		var y_destino := cintura + i
		var y_origem := y_destino - desloca_y
		if y_origem < 0 or y_origem >= a:
			continue
		## A faixa horizontal é recortada para não sair da imagem: uma perna que
		## abre perto da borda perderia a fatia de fora, e perder fatia é como
		## um pé desaparece sem ninguém ver por quê.
		var x_destino := x + desloca_x
		var ini := maxi(x, x_destino)
		var fim := mini(x + larg, x_destino + larg)
		if fim <= ini:
			continue
		saida.blend_rect(origem,
			Rect2i(ini - desloca_x, y_origem, fim - ini, 1),
			Vector2i(ini, y_destino))


## Quanto este corpo precisa encolher para ficar DEITADO.
##
## Sai da proporção, e não de um número fixo — ver `MORTE_ASPECTO`. Quem já está
## curvado encolhe pouco; quem está ereto encolhe muito. Os dois chegam com a
## mesma silhueta larga e baixa, que é o que se lê como corpo no chão a trinta
## pixels de distância.
static func _fator_de_queda(img: Image) -> float:
	var r := img.get_used_rect()
	if r.size.y <= 0 or r.size.x <= 0:
		return MORTE_MAX
	var alvo := (float(r.size.x) * MORTE_LARGURA) / MORTE_ASPECTO
	return clampf(alvo / float(r.size.y), MORTE_MIN, MORTE_MAX)


## Comprime o corpo contra o chão, mantendo os PÉS onde estão.
##
## É o quadro que a folha não tem. Apanhar comprime pouco (0,93) e cair comprime
## muito (0,52), e os dois alargam junto — massa não some, ela se espalha. É a
## regra mais velha de animação, e é o que faz a compressão ler como peso em vez
## de o personagem ter encolhido.
##
## Ancorar pelos PÉS é o que importa aqui, e é o mesmo motivo pelo qual o
## recortador enquadra pelos pés: se a compressão fosse pelo centro, o corpo
## subiria do chão ao encolher e o morto ficaria flutuando meio tile acima do
## tabuleiro. O chão é a única linha que não pode se mexer.
##
## O alargamento é centrado no corpo e não na célula. São coisas diferentes
## sempre que o desenho não está no meio do quadro — que é o caso de toda pose
## de ação, onde a arma puxa a caixa para um lado.
static func _comprimir(origem: Image, fator_a: float, fator_l: float) -> Image:
	var r := origem.get_used_rect()
	if r.size.y < 8 or r.size.x < 4:
		return origem
	var l := origem.get_width()
	var a := origem.get_height()

	var corpo := origem.get_region(r)
	corpo.clear_mipmaps()
	var nova_a := clampi(int(round(float(r.size.y) * fator_a)), 4, a)
	var nova_l := clampi(int(round(float(r.size.x) * fator_l)), 4, l)
	## LANCZOS, e não vizinho mais próximo: isto é redução, e reduzir sem média
	## come linha sim, linha não. Num corpo de cem pixels reduzido à metade isso
	## apaga um braço inteiro.
	corpo.resize(nova_l, nova_a, Image.INTERPOLATE_LANCZOS)

	## Centro horizontal preservado, base preservada.
	var cx := r.position.x + r.size.x / 2
	var x := clampi(cx - nova_l / 2, 0, maxi(0, l - nova_l))
	var y := clampi(r.position.y + r.size.y - nova_a, 0, maxi(0, a - nova_a))
	var saida := Image.create_empty(l, a, false, origem.get_format())
	saida.blend_rect(corpo, Rect2i(0, 0, nova_l, nova_a), Vector2i(x, y))
	return saida


## O quadro de respiro: o tronco um pixel abaixo, as pernas onde estavam.
##
## Feito com `blend_rect` e não com `blit_rect`: blit copia também o vazio, e o
## vazio do tronco apagaria a primeira linha das pernas: o personagem perderia
## um pixel de coxa a cada quadro alternado, o que pisca.
static func _respirar(origem: Image) -> Image:
	var r := origem.get_used_rect()
	if r.size.y < 8:
		return origem
	var l := origem.get_width()
	var a := origem.get_height()
	var cintura: int = r.position.y + int(r.size.y * CINTURA)

	var d := _passos(origem, 1)
	var saida := Image.create_empty(l, a, false, origem.get_format())
	## Pernas primeiro, no lugar delas.
	saida.blit_rect(origem, Rect2i(0, cintura, l, a - cintura), Vector2i(0, cintura))
	## Tronco por cima, um pixel abaixo, misturando pelo alfa.
	saida.blend_rect(origem, Rect2i(0, r.position.y, l, cintura - r.position.y),
		Vector2i(0, r.position.y + d))
	return saida


## Quantas células a arte importada tem, por arquétipo. Serve à suíte: uma
## célula que sumiu do disco é o tipo de estrago que só aparece em jogo.
## A caixa da CABEÇA dentro da faixa de cima, ignorando o que só atravessa.
##
## Aparar pela caixa de tinta inteira parecia bastar e não bastava: uma lança
## erguida, uma pena de chapéu ou a ponta de uma capa entram na faixa da cabeça
## e a alargam para o dobro. O rosto então é reduzido para caber no quadro junto
## com a lança, e sai pequeno demais para se reconhecer quem é — que é a única
## coisa que um retrato precisa fazer.
##
## A diferença entre cabeça e travessia é quanta tinta cada COLUNA tem: a
## cabeça preenche a faixa quase toda, a pena do chapéu preenche dois pixels.
## Então a caixa é o trecho contínuo de colunas cheias em volta da mais cheia
## de todas — que é o meio do rosto na maioria dos dezesseis, e NÃO no Ronin.
##
## O Ronin foi o contraexemplo, e ele mostra que o raciocínio acima está certo
## pela metade. A lança dele é ERGUIDA: dentro da faixa da cabeça ela não
## atravessa em diagonal deixando dois pixels por coluna — ela desce reta, do
## topo ao pé da faixa, e por isso é a coluna MAIS cheia que existe ali. O pico
## caía nela, os vizinhos eram ar, e o retrato do Ronin no acampamento era uma
## tira vertical da lança. Nenhum teste acusou: o recorte funcionou, só
## recortou a coisa errada.
##
## O que separa um rosto de um mastro não é a altura da coluna, é a FORMA da
## caixa que sai dela. Medido nos dezesseis: quinze caixas têm altura entre
## 0,76 e 1,57 vez a largura — uma cabeça é quase quadrada — e a do Ronin tem
## CINCO vezes. Então a caixa alta e estreita é recusada, aquelas colunas são
## zeradas, e a busca recomeça no que sobrou.
const CABECA_ESBELTA := 2.2

## Quantas vezes desistir de um pico antes de devolver a faixa inteira. Três
## sobram: é preciso uma lança em cada mão e um cajado nas costas para gastar.
const CABECA_TENTATIVAS := 4


static func _caixa_da_cabeca(faixa: Image) -> Rect2i:
	var l := faixa.get_width()
	var a := faixa.get_height()
	var tinta := PackedInt32Array()
	tinta.resize(l)
	for x in range(l):
		var n := 0
		for y in range(a):
			if faixa.get_pixel(x, y).a > 0.02:
				n += 1
		tinta[x] = n

	for _tentativa in range(CABECA_TENTATIVAS):
		var pico := 0
		var cheio := 0
		for x in range(l):
			cheio += tinta[x]
			if tinta[x] > tinta[pico]:
				pico = x
		if cheio == 0:
			return faixa.get_used_rect()

		var minimo := maxi(1, tinta[pico] * 30 / 100)
		var e := pico
		while e > 0 and tinta[e - 1] >= minimo:
			e -= 1
		var d := pico
		while d < l - 1 and tinta[d + 1] >= minimo:
			d += 1

		## Altura: dentro dessas colunas, da primeira à última linha com tinta.
		var cima := a
		var baixo := -1
		for x in range(e, d + 1):
			for y in range(a):
				if faixa.get_pixel(x, y).a > 0.02:
					cima = mini(cima, y)
					baixo = maxi(baixo, y)
		if baixo < 0:
			return faixa.get_used_rect()

		var larg := d - e + 1
		var alt := baixo - cima + 1
		if alt <= larg * CABECA_ESBELTA:
			return Rect2i(e, cima, larg, alt)
		## Alta e estreita demais para ser cabeça: é haste. Some com ela e
		## procura de novo — o rosto continua ali, um pico abaixo.
		for x in range(e, d + 1):
			tinta[x] = 0

	return faixa.get_used_rect()


static func celulas_de(arquetipo: String) -> int:
	var n := 0
	for i in range(MAGIA + 1):
		if ResourceLoader.exists(pasta_de(arquetipo) + "%s_%d.png" % [arquetipo, i]):
			n += 1
	return n


## Para onde cada coluna recua quando o desenho dela não existe.
##
## Os dezesseis heróis não vieram todos com o mesmo número de células — alguns
## têm nove, outros só as quatro direções. Sem a cadeia, um herói de quatro
## células voltaria a ser um boneco gerado no instante em que atacasse, trocando
## de estilo no meio do golpe.
##
## A ordem de recuo é por PARENTESCO de pose, e não pelo número: golpe recua
## para guarda (as duas são de ação), guarda recua para perfil (corpo de lado),
## dano recua para frente. Recuar tudo para a frente faria o personagem
## encarar a câmera no meio de um ataque lateral.
const RECUO := {
	COSTAS: [FRENTE],
	PERFIL: [PERFIL_B, FRENTE],
	PERFIL_B: [PERFIL, FRENTE],
	## Três heróis vieram com uma pose de ação só, e ela é a estocada — o GOLPE.
	## A guarda deles recua para o perfil parado, que é exatamente o que uma
	## guarda é: o corpo de lado, antes de sair. Recuar guarda para golpe seria o
	## contrário, e o ataque começaria pelo fim.
	GUARDA: [PERFIL, PERFIL_B, FRENTE],
	GOLPE: [GUARDA, PERFIL, PERFIL_B, FRENTE],
	## O dano recua para a GUARDA antes da frente.
	##
	## Era só `[FRENTE]`, e a razão escrita na época era boa: "recuar tudo para a
	## frente faria o personagem encarar a câmera no meio de um ataque lateral" —
	## e para o dano encarar a câmera parecia certo, porque quem apanha se vira.
	##
	## O que essa razão não previu é que a folha da PARTE 2 não traz célula de
	## dano nenhuma. Não era um caso de borda: são oito dos dezesseis, e o que se
	## via era o personagem em pé, de braços ao lado do corpo, sorrindo para a
	## câmera enquanto o número vermelho subia. A guarda é um corpo TENSO, e um
	## corpo tenso comprimido (ver `SOCORRO`) lê como pancada; a pose neutra
	## comprimida lê como o boneco encolhendo.
	DANO: [GUARDA, FRENTE],
	DERROTA: [DANO, GUARDA, FRENTE],
	## A magia recua para o golpe antes de recuar para a guarda: as duas são pose
	## de ação, e o que a magia não pode virar é o personagem parado de frente
	## enquanto um feitiço sai dele.
	MAGIA: [GOLPE, GUARDA, PERFIL, PERFIL_B, FRENTE],
}


## O recuo do DANO e da DERROTA depende da VISTA. As outras poses não.
##
## Isto entrou depois que a escolha de vista deixou de ser relativa à câmera e
## passou a sair só do `facing` (`UnitSprite3D.VISTA_DO_FACING`). A conta velha
## quase nunca chegava ao perfil — com a câmera no ângulo padrão, nenhum dos
## quatro cardeais caía perto do perpendicular. Agora **metade das direções usa
## o perfil**, e uma vista que era rara virou o caso comum.
##
## Isso transformou um defeito adormecido em defeito frequente. `RECUO` é uma
## lista só, sem vista, e para o dano ela terminava em GUARDA ou FRENTE — duas
## células desenhadas DE FRENTE. Medindo os dezesseis: **onze deles, ao apanhar
## de perfil ou de costas, trocavam para uma célula frontal.** Ou seja, o
## personagem levava a pancada e girava para encarar a câmera, e voltava meio
## segundo depois.
##
## É o mesmo erro que a `esquiva` cometia e que já foi consertado lá: trocar de
## vista é a coisa mais visível que este sistema faz, porque as três vistas são
## desenhos DIFERENTES e não ângulos do mesmo. Uma reação de meio segundo não
## paga esse preço.
##
## Então o dano recua primeiro para o desenho que MANTÉM A DIREÇÃO, e só depois
## para o resto. Todos os dezesseis têm perfil e costas, então na prática
## nenhum gira mais.
##
## A derrota é o caso oposto e por isso está escrita ao contrário: ela procura a
## célula de DANO antes da célula da vista. Um corpo caído é comprimido a menos
## da metade da altura (ver `_comprimir`), e depois disso a direção do desenho
## já não se lê — o que ainda se lê é a POSTURA de origem, e uma célula de dano,
## que já está curvada, vira um corpo caído muito melhor do que uma de perfil em
## pé. Aqui vale trocar a vista por uma silhueta melhor; no dano, não.
const RECUO_POR_VISTA := {
	"frente": {
		DANO: [GUARDA, FRENTE],
		DERROTA: [DANO, GUARDA, FRENTE],
	},
	"costas": {
		DANO: [COSTAS, GUARDA, FRENTE],
		DERROTA: [DANO, COSTAS, GUARDA, FRENTE],
	},
	"perfil": {
		DANO: [PERFIL, PERFIL_B, GUARDA, FRENTE],
		DERROTA: [DANO, PERFIL, PERFIL_B, GUARDA, FRENTE],
	},
}


static func _coluna_existente(arquetipo: String, desejada: int, vista := "") -> int:
	if ResourceLoader.exists(pasta_de(arquetipo) + "%s_%d.png" % [arquetipo, desejada]):
		return desejada
	var cadeia: Array = RECUO.get(desejada, [FRENTE])
	var por_vista: Variant = RECUO_POR_VISTA.get(vista, null)
	if por_vista != null and (por_vista as Dictionary).has(desejada):
		cadeia = (por_vista as Dictionary)[desejada]
	for alternativa: int in cadeia:
		if ResourceLoader.exists(pasta_de(arquetipo) + "%s_%d.png" % [arquetipo, alternativa]):
			return alternativa
	## Nem a de frente existe: o arquétipo está no mapa e não no disco. Isso é
	## erro de verdade, e a suíte cobra.
	push_warning("ArteImportada: nenhuma célula para '%s'" % arquetipo)
	return -1


## O retrato do HUD, recortado da célula de FRENTE.
##
## Existe porque o corpo mudou e a cara não: o boneco na tela virava arte
## desenhada enquanto o rodapé continuava mostrando o busto gerado, dois
## desenhos do mesmo personagem lado a lado discordando um do outro. É o tipo de
## detalhe pequeno que faz o jogo inteiro parecer remendado.
##
## O recorte é o terço de cima da célula, ampliado para o quadro do retrato. Não
## é um busto desenhado de verdade — é a cabeça do sprite de perto, e a
## ampliação por vizinho mais próximo assume isso em vez de tentar disfarçar com
## interpolação, que só borraria.
##
## Aqui a arma equipada NÃO derruba o retrato: o busto é a cara da pessoa, e a
## cara não muda quando ela troca de espada.
static func retrato(u: TacticalUnit, lado: int) -> Texture2D:
	var arq := arquetipo_de(u)
	if arq == "":
		return null
	var chave := "ret_%s_%d" % [arq, lado]
	## O retrato leva a MESMA tinta do corpo.
	##
	## Sem isto o painel mostrava um lobo verde-mata ao lado de um lobo
	## cinza-névoa em campo — o mesmo bicho, duas cores, porque só o caminho do
	## corpo tinha sido retintado. Um retrato que não bate com quem está no
	## tabuleiro é pior que retrato nenhum: ele ensina o bicho errado.
	var tinta := tinta_de(u)
	if not tinta.is_empty():
		chave = "%s@t%s_%d" % [chave, (tinta["cor"] as Color).to_html(false),
			int(round(float(tinta["claro"]) * 100.0))]
	if _cache.has(chave):
		return _cache[chave]
	var caminho := pasta_de(arq) + "%s_%d.png" % [arq, FRENTE]
	if not ResourceLoader.exists(caminho):
		_cache[chave] = null
		return null
	var origem := load(caminho) as Texture2D
	if origem == null:
		_cache[chave] = null
		return null

	var img := origem.get_image()
	if not tinta.is_empty():
		img = _retintar(img, tinta["cor"], float(tinta["claro"]))
	## Acha o CORPO antes de recortar a cabeça.
	##
	## A célula é 64×80 com os PÉS fixos no chão, então o alto dela é vazio e a
	## altura da pessoa varia — o anão de túnica começa vinte linhas abaixo do
	## espadachim. Recortar o terço de cima da CÉLULA pegava ar e um fio de
	## cabelo, que foi exatamente o borrão branco que apareceu no rodapé.
	var corpo := img.get_used_rect()
	if corpo.size.x <= 0 or corpo.size.y <= 0:
		_cache[chave] = null
		return null
	## Metade do CORPO, a partir do topo dele.
	##
	## Começou em um terço, subiu para 42% quando a barba do mago saiu cortada
	## no meio, e agora está em 52% por causa dos DEZESSEIS. A folha nova tem
	## gente de rabo de cavalo alto, chapéu de tricorne e penacho: neles o topo
	## do corpo é cabelo, e o ROSTO, que é a coisa que o retrato existe para
	## mostrar, ficava encostado na borda de baixo ou cortado.
	##
	## Metade não pega tronco porque a proporção é compacta — a cabeça e o
	## cabelo já são quase metade da pessoa.
	var alto := maxi(8, corpo.size.y * 52 / 100)
	var janela := Rect2i(corpo.position.x, corpo.position.y, corpo.size.x, alto)
	var recorte := Image.create(janela.size.x, janela.size.y, false, img.get_format())
	recorte.blit_rect(img, janela, Vector2i.ZERO)
	## E apara de novo: dentro da faixa da cabeça as laterais costumam ser ar,
	## e sem aparar o rosto sai pequeno no meio de um quadro vazio.
	var usada := _caixa_da_cabeca(recorte)
	if usada.size.x > 0 and usada.size.y > 0:
		var apara := Image.create(usada.size.x, usada.size.y, false, img.get_format())
		apara.blit_rect(recorte, usada, Vector2i.ZERO)
		recorte = apara
	## Cabe no quadro pelo lado MAIOR, para nada ser cortado nem esticado.
	var k := float(lado) / float(maxi(recorte.get_width(), recorte.get_height()))
	## Vizinho mais próximo só serve para AMPLIAR.
	##
	## Enquanto a célula era 64×80, a cabeça tinha uns vinte e oito pixels e o
	## quadro do retrato tinha quarenta e oito: era sempre ampliação, e ali o
	## vizinho mais próximo é o certo — mantém a aresta dura em vez de disfarçar
	## com interpolação.
	##
	## Com a célula a 128×160 a cabeça passou a ser MAIOR que o quadro em boa
	## parte do elenco, e reduzir por vizinho mais próximo é outra coisa: ele
	## joga fora linha sim, linha não. Numa cara de cinquenta pixels isso come
	## um olho e deixa o outro, e o rosto no rodapé fica torto sem motivo
	## aparente. Reduzir é média — e é o único caso em que borrar de leve é o
	## comportamento certo.
	var filtro := Image.INTERPOLATE_NEAREST if k >= 1.0 else Image.INTERPOLATE_LANCZOS
	recorte.resize(maxi(1, int(recorte.get_width() * k)),
		maxi(1, int(recorte.get_height() * k)), filtro)

	var quadro := Image.create(lado, lado, false, Image.FORMAT_RGBA8)
	quadro.fill(Color(0, 0, 0, 0))
	quadro.blit_rect(recorte,
		Rect2i(0, 0, recorte.get_width(), recorte.get_height()),
		Vector2i((lado - recorte.get_width()) / 2, (lado - recorte.get_height()) / 2))
	var tex := ImageTexture.create_from_image(quadro)
	_cache[chave] = tex
	return tex
