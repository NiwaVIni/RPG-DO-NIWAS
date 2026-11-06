# Pacote completo — Umbraluna: A Outra Margem

Este documento reúne o elenco, a campanha, os diálogos, a direção dos retratos e o prompt de integração para Claude. Os retratos PNG prontos ficam em `art/portraits/umbraluna/`, com `manifest.json` e folhas de prévia.

## Conteúdo
- 1. Elenco existente e fontes do projeto
- 2. Bíblia da campanha Umbraluna
- 3. Diálogos completos
- 4. Direção dos retratos e arquivos de arte
- 5. Prompt para Claude

---

# 1. Elenco existente e fontes do projeto

**Escopo:** inventário fiel ao conteúdo encontrado no projeto em 05/11/2026. Este documento distingue dados estruturados no jogo de ideias narrativas antigas e de conteúdo ainda não definido. Não cria biografias ou relações ausentes nos arquivos.

## Resumo do que existe

- **16 heróis jogáveis** registrados como `CharacterData` em `data/characters/`.
- **10 chefes nomeados** descritos em `04-Desenvolvimento/Fase-5-Conteudo/Processo-Bestiario/Bestiario.md`, além de 83 recursos de inimigos/famílias em `data/enemies/`.
- **20 arquétipos visuais de moradores** catalogados em `scripts/npc/Moradores.gd`, com folhas em `art/npcs_generated/` e células em `art/importado/`.
- Diálogos de vila e moradores estão em `scripts/npc/Falas.gd`; posicionamento e IDs de conversa ficam em `scripts/npc/Vilas.gd`.
- A própria `01-Planejamento/Visao-do-Produto.md` marca como **[A DEFINIR]** o arco completo da campanha, o elenco de antagonistas e como os 10 chefes entram na história. O projeto também não contém biografias/vozes detalhadas para os 16 heróis ou chefes. `01-Planejamento/Narrativa-Inicial.md` se declara explicitamente texto antigo, mapa de seis regiões que não corresponde ao mundo atual, e não roteiro. Os nomes abaixo não devem ser tratados como enredo implementado sem confirmação.

## Os 16 heróis cadastrados

As fichas trazem nome, papel, arma, elemento, classe-base, perfil de atributos e IDs de habilidades. `CharacterData.gd` não tem campos de aparência, personalidade, passado ou relações.

| Herói | Papel (`role_name`) | Classe-base | Arma | Elemento | Perfil | Habilidades cadastradas |
|---|---|---|---|---|---|---|
| Alan | Machinista | Ladino | Pistola | Brasa | estável | `alan_tiro_rapido`, `alan_rajada_tatica` |
| Bill | Sage | Monge | Espada Curva | Físico | ofensivo | `bill_soco_rapido`, `bill_punho_mil_ventos` |
| Bradesko | Aritmético | Mago | Rapieira | Brasa | ofensivo | `bradesco_bola_fogo`, `bradesco_supernova` |
| Gabideus | Marauder de Retalhação | Clérigo | Chicote | Físico | ofensivo | `gabideus_cura`, `gabideus_luz_restauradora` |
| Juka | Atirador | Invocador | Rifle | Físico | ofensivo | `juka_disparo_incendiario`, `juka_barragem_ancestral` |
| Kobbin | Orador | Tanque | Megafone de Orador | Terra | estável | `kobbin_provocar`, `kobbin_muralha_inabalavel` |
| Leo | Paladino Muralha | Tanque | Espada Longa | Luz | estável | `leo_cancao_coragem`, `leo_sinfonia_caos` |
| Lu | Ladino | Guerreiro | Espada de Ferro | Físico | ofensivo | `lu_golpe_duplo`, `lu_furia_machado_duplo` |
| Lucca | Invocador | Clérigo | Grimório | Eco | estável | `lucca_cura_concentrada`, `lucca_julgamento_sagrado` |
| Mirim | Alquimista | Clérigo | Frascos | Neutro | estável | nenhum ID listado na ficha |
| MV | Cavaleiro Sagrado | Guerreiro | Florete | Luz | estável | `mv_cristal_fogo`, `mv_pacto_cristal` |
| Niwa | Samurai | Guerreiro | Katana | Físico | ofensivo | `niwa_golpe_lanca`, `niwa_retribuicao` |
| Reger | White Mage | Clérigo | Cajado de Luz | Luz | estável | `reger_chicotada`, `reger_danca_laminas` |
| Ronin | Lancer | Guerreiro | Lança | Físico | estável | `ronin_golpe_fendente`, `ronin_lamina_guardiao` |
| Thauan | Bardo de Suporte | Ladino | Violão | Eco | ofensivo | `thauan_acorde_certeiro`, `thauan_ultimo_refrao` |
| Tico | Monge | Monge | Punhos | Físico | estável | `tico_compasso_rapido`, `tico_compasso_acelerado` |

**Observação:** “classe” é a classe da ficha de sistema; “papel” é o campo de função individual. Há combinações intencionais ou que podem precisar de revisão narrativa (por exemplo, Lu usa classe Guerreiro e papel Ladino). Mantive os valores exatamente como estão nos recursos.

## Chefes e antagonistas de combate

O bestiário chama estes dez de chefes e documenta a pressão/tática de cada encontro. Ele não apresenta motivação, passado, falas ou conexão de campanha para eles; então são antagonistas de batalha documentados, não vilões narrativos completos.

| Chefe | Nível | Mecânica / desafio documentado |
|---|---:|---|
| Grahl, o Alfa de Névoa | 12 | fecha distância em um turno; não se resolve de longe |
| Kaelor, o Contramestre | 11 | chama capangas; focar primeiro no chefe é a resposta errada |
| Colosso Elite | 12 | resistente; só cai pela via mágica |
| Vhorn, o Rei-Vespa | 13 | veneno em área a cada turno; exige espalhar a formação |
| A Boca da Enseada | 14 | engole quem estiver na água; o terreno é parte do perigo |
| A Mãe-Esporo Antiga | 15 | cura as criaturas aliadas; precisa ser abatida antes delas |
| A Coroa Afogada | 16 | ressuscita uma vez cada corpo caído |
| O Cantor de Pedra | 18 | silencia; a luta depende de ataques físicos |
| Colosso Ancestral | 20 | versão mais forte do Colosso Elite, que também corre |
| Ysbra, a Wyrm Branca | 22 | resiste a gelo e brasa |

**Outros nomes de inimigos com identidade própria nos recursos:** Guardião de Veio, Timoneiro Afogado, Wyrm de Enxofre, Guardião de Pedra Ancestral, entre outros. O catálogo completo está nos `.tres` em `data/enemies/`; a maioria é família/variante de combate, não personagem com arco narrativo.

## Moradores e NPCs

`Moradores.gd` cataloga 20 arquétipos desenhados; são pessoas comuns, não aventureiros. Cada lugar reutiliza o arquétipo mais próximo do ofício/idade, mantendo o nome local e as falas. Portanto, o arquétipo visual e o nome de conversa podem ser diferentes.

| ID visual | Arquétipo | Sexo / idade |
|---|---|---|
| `npc_mercador` | Mercador | homem adulto |
| `npc_ferreiro` | Ferreiro | homem adulto |
| `npc_moradora` | Moradora | mulher adulta |
| `npc_menina_aldeia` | Menina da aldeia | mulher criança |
| `npc_herborista` | Herborista | mulher adulta |
| `npc_menino_aldeia` | Menino da aldeia | homem criança |
| `npc_guarda` | Guarda da vila | mulher adulta |
| `npc_padeiro` | Padeiro | homem adulto |
| `npc_ancia` | Anciã da vila | mulher idosa |
| `npc_pescador` | Pescador | homem adulto |
| `npc_menina_viajante` | Menina viajante | mulher criança |
| `npc_estalajadeira` | Estalajadeira | mulher adulta |
| `npc_agricultor` | Agricultor | homem adulto |
| `npc_arquivista` | Arquivista | mulher adulta |
| `npc_menino_mensageiro` | Menino mensageiro | homem criança |
| `npc_anciao` | Ancião da praça | homem idoso |
| `npc_costureira` | Costureira | mulher adulta |
| `npc_mineiro` | Mineiro | homem adulto |
| `npc_oleira` | Oleira | mulher adulta |
| `npc_carpinteiro` | Carpinteiro | homem adulto |

### Exemplos de NPCs com falas e pistas de mundo implementadas

As conversas existentes ensinam regras e histórias locais: travessias por barco, corda e lanterna; perigos de estradas, minas, ruínas e forjas; e rumores sobre atividade anormal. Exemplos identificados em `Falas.gd` e `Vilas.gd`:

- **Porto das Velas:** Mestra do cais, Barqueiro, Menina do balde, Velho do armazém, Vendedora do cais.
- **Campina do Sol:** Ferreira, Taberneiro, Guarda da praça, Merceeiro.
- **Passo das Caravanas:** Cartógrafo, Carroceira, Tropeiro.
- **Sentinela Rubra/Kernvalt:** Sargento, Recruta, Intendente, Comandante rubra e moradores ligados à fortaleza. Falas sugerem ameaça noturna e risco de traição interna (“Cai por dentro”).
- **Veio de Ferro/Corvan:** Capataz, Lanterneira, Garoto da carroça, Vendeiro da mina, Mãe do garoto. A mina encontrou algo abaixo e o pai do menino sumiu no veio profundo.
- **Pomar Alto:** Colhedor, Herborista, Menina do pomar, Quitandeira. Há raízes que se movem à noite e um castelo que compra toda a colheita sem explicar o motivo.
- **Águas Claras:** Moleiro, Pescador do rio, Dona da hospedaria/Aguadeiro.
- **Oásis de Tâmara, Pedra Clara, Terraços, Porto Aurora, Pinho Branco, Águas da Bruma, Enxofre Baixo, Terraços de Cinza e Lago de Vidro:** moradores e comerciantes comentam escassez, fenômenos locais, construções, minas, sentinelas, caldeiras e encomendas suspeitas. As falas estão organizadas por ID de conversa na tabela `Falas.CONVERSAS`.

Há também conversas internas de casas, hospedarias, fortalezas e lojas. Várias são intencionalmente cotidianas e dão pistas ambientais; o código deixa claro que elas não são missões nem arcos de personagem nesta versão.

## Figuras nomeadas em notas de arte e narrativa antiga

- **KishMaya (Kish):** nota de direção visual define líder de templo, delicada e imponente.
- **Amya:** nota de direção visual define estilo oriental tipo gueixa.
- **Rossi:** nota de direção visual define jovem nobre, filho de rei, firme e carismático.
- **Alladin:** nota define dançarino renomado do reino de Suna.
- **Iago:** nota define comerciante andarilho renomado, carregando mercadoria.

Essas descrições vêm de `REGISTRO_ANIMACOES_MIRIM_E_NPCS.md`, relacionado à direção/produção de arte. Não encontrei, no trecho inspecionado, cadastro equivalente dessas cinco figuras como personagens narrativos ativos em `Vilas.gd` ou conversas próprias em `Falas.gd`. Elas ficam aqui marcadas como **notas de arte**, não como NPCs de história confirmados.

`Narrativa-Inicial.md` também conserva um prólogo antigo com Ronin e Gabideus investigando uma névoa que duplica o Vale de Sonhar, além de nomes de lugares e personagens de apoio (Portomar, Vale Cinza, Aldeia do Junco, Cume Solitário; Dorian, Yssa, Bregor e Fael). O cabeçalho do próprio arquivo avisa que é material recuperado de uma fase anterior, descreve seis regiões incompatíveis com o mapa atual e **não é roteiro**. Não tomei esses nomes ou essa abertura como canon implementado.

## Onde conferir no projeto

- Heróis: `data/characters/*.tres`; campos definidos em `scripts/resources/CharacterData.gd`.
- Classes, magias e habilidades: `data/classes/`, `data/skills/`.
- Chefes e inimigos: `04-Desenvolvimento/Fase-5-Conteudo/Processo-Bestiario/Bestiario.md`, `data/enemies/*.tres`, posicionamento dos encontros em `scripts/npc/Vilas.gd`.
- Falas e NPCs posicionados: `scripts/npc/Falas.gd` e `scripts/npc/Vilas.gd`.
- Arquétipos e sprites de moradores: `scripts/npc/Moradores.gd`, `art/npcs_generated/`, `art/importado/`.
- História antiga e ressalvas de canon: `01-Planejamento/Narrativa-Inicial.md`.
- Direção de arte das cinco figuras: `REGISTRO_ANIMACOES_MIRIM_E_NPCS.md`.

---

# 2. Bíblia da campanha Umbraluna

**Versão de roteiro: proposta nova, 05/11/2026.** Escrita sobre o Godot existente: 16 personagens fixos, combate tático em grade, mundo paralelo/eco, vilas, bestiário e chefes já cadastrados. O roteiro não altera atributos, classes, nomes de heróis, mapas nem sprites atuais. Onde a história dá voz ou motivação a um chefe, isso é conteúdo novo proposto, pois a visão do produto marca campanha e antagonistas como “A DEFINIR”.

> **Título da campanha:** Umbraluna: A Outra Margem  
> **Frase de venda:** “Toda cidade tem uma sombra. Aurethis tem outra Aurethis.”  
> **Duração-alvo:** 40 h de rota principal + cinco arcos opcionais de aproximadamente 1 h cada = 45 h com conteúdo secundário. As horas incluem exploração, preparação, batalhas táticas, cenas e resolução; não são 40 h de diálogo em texto.

## 1. Premissa e regras do mistério

Há muito tempo, Aurethis e uma segunda versão do mesmo mundo coexistiam, separadas por uma fronteira chamada **Umbra**. Quando a lua de Aurethis escurece, a Umbra afina. O reino antigo tentou impedir a colisão dos mundos com o **Selo dos Dois Tempos**, feito de sete ressonâncias. O selo não destruiu o outro mundo: prendeu suas cidades, pessoas e memórias no lado de lá.

Agora, a mineração do Veio de Ferro e a forja de uma lente no Lago de Vidro reativaram a rede. O fenômeno parece uma invasão monstruosa, mas as criaturas e aparições são ecos que procuram reconstruir caminhos. Os dez chefes do bestiário guardam ou carregam ressonâncias diferentes. Alguns são perigosos; nenhum deles iniciou sozinho a ruptura.

**Antagonista mortal:** o **Primeiro Cartógrafo**, identidade apagada dos registros, fundador da antiga rede de mapas e selos. Ele não quer governar Aurethis: quer manter o selo fechado porque acredita que qualquer reabertura matará os dois mundos. Seu método — sacrificar memórias, vilas e criaturas da outra margem — é a crueldade que a campanha precisa enfrentar.

**Antagonista trágica:** **A Coroa Afogada**, consciência da rainha Maereth da Aurethis paralela. Ela quer libertar seu povo, mesmo que a sobreposição apague a Aurethis atual. Kaelor a serve por dívida; o Timoneiro Afogado tenta manter os mortos no mar para que não sejam usados como combustível pelo Cartógrafo.

**Virada central:** a outra Aurethis não é uma cópia falsa nem um futuro alternativo. É um mundo real, com habitantes vivos. Os “monstros” que os heróis enfrentam foram empurrados para cá como guardas, sobreviventes ou defesas. O Cartógrafo apagou essa distinção dos registros para que ninguém questionasse o custo do selo.

**Virada pessoal:** o grupo não é escolhido por profecia. Cada herói foi atraído pela Umbra por ter feito, em sua vida, uma escolha que rompeu uma repetição esperada. O laço do grupo é a soma de decisões próprias — não uma linhagem secreta ou destino que substitua a personalidade deles.

## 2. Elenco principal e uso dramático

Os papéis abaixo desenvolvem as fichas de combate existentes. Não alteram classe, arma ou habilidade. Voz e personalidade são propostas para este roteiro e podem ser refinadas com a autora.

- **Ronin:** ponto de vista inicial; observa padrões de movimento e identifica quando uma batalha está sendo “repetida”. A lança vira símbolo de proteger uma passagem sem possuir quem a atravessa.
- **Gabideus:** contraponto moral; sua cura não apaga luto nem devolve tudo ao estado anterior. É quem primeiro pergunta se os ecos têm vontade própria.
- **Alan:** entende os mecanismos do selo como uma máquina avariada; recusa a ideia de que consertar seja o mesmo que restaurar.
- **Bill:** procura uma resposta sábia e aprende a agir antes de ter certeza absoluta.
- **Bradesko:** traduz os intervalos entre os pulsos da Umbra em uma sequência numérica; erra quando tenta reduzir pessoas a variáveis.
- **Juka:** atirador que lê o campo de batalha; é o primeiro a perceber que os inimigos protegem alvos, não só atacam o grupo.
- **Kobbin:** usa a voz para manter o grupo unido; quando o eco repete suas palavras, precisa escolher o que vale a pena dizer de novo.
- **Leo:** muralha do grupo; descobre que defender todos sem ouvi-los pode virar outra forma de controle.
- **Lu:** impulsivo e direto; questiona a diferença entre cumprir uma missão e fazer a coisa certa.
- **Lucca:** invocador ligado ao Eco; reconhece que as entidades convocadas têm medo, memória e preferência.
- **Mirim:** alquimista que testa reagentes nas zonas de ruptura; suas notas tornam as pistas observáveis em vez de místicas.
- **MV:** cavaleiro sagrado cuja luz revela marcas apagadas; aprende que uma promessa não vale mais que o consentimento de quem a recebe.
- **Niwa:** samurai disciplinado; tenta cortar o fenômeno pela força e entende que precisão também pode significar parar.
- **Reger:** White Mage atento a padrões de cura; percebe que a Umbra transfere feridas entre lados.
- **Thauan:** bardo que guarda versões contraditórias das mesmas canções; a música oferece aos ecos um modo de responder.
- **Tico:** monge que sente os pulsos da ruptura pelo ritmo do chão; transforma o silêncio do Cantor em escuta.

Os 16 começam como fichas de elenco disponíveis para batalha conforme o sistema atual. A história apresenta a entrada deles por cenas curtas e encontros de campo, sem impor recrutamento permanente se o jogo já permite trocar personagens.

## 3. Personagens recorrentes de apoio

Todos aproveitam papéis já colocados em `Vilas.gd`; os nomes pessoais abaixo são **novos nomes propostos**. Se for preferível manter rótulos genéricos, o diálogo funciona usando só o nome de exibição atual.

- **Mestra do cais (Selane):** conhece a maré e dá a primeira pista de que os barcos voltam com carga diferente.
- **Cartógrafo do Passo:** seu mapa “velho” marca caminhos que ainda não existem. Não é o Primeiro Cartógrafo; é um descendente profissional que teme ser usado como bode expiatório.
- **Lanterneira de Corvan:** conhece o protocolo das minas e localiza os lampejos que vêm de baixo.
- **Mãe do garoto e o garoto da carroça:** o pai desapareceu no veio profundo; a família dá um rosto ao custo civil da investigação.
- **Comandante rubra e recruta:** a suspeita de traição na Sentinela Rubra vira conflito entre obedecer à cadeia de comando e proteger pessoas.
- **Herborista e menina do Pomar Alto:** uma planta cresce dos dois lados, mas lembra chuvas diferentes.
- **Dona das termas de Águas da Bruma:** vê a água aquecer com as pulsações da forja.
- **Vidreira e polidora de lentes do Lago de Vidro:** produzem as lentes necessárias para observar a Umbra sem abrir uma fenda.
- **Rossi, KishMaya, Amya, Alladin e Iago:** aparecem apenas se suas cenas/figuras já forem incorporadas pela equipe; as notas de arte não confirmam por si só que façam parte do elenco ativo. No pacote para Claude há instrução para não os posicionar em missão sem validar os recursos e IDs.

## 4. Prólogo cinematográfico animado — “A carta que chega molhada” (1h30)

### Sequência de abertura — 4 a 6 minutos, sem controle do jogador

**Imagem:** tela preta. Som de ondas e uma pena riscando papel. Um mapa de Aurethis é desenhado em tinta; uma segunda linha aparece por baixo, atravessa cidades e desaparece. Lua cheia; eclipse breve. Cada corte acompanha sete batidas graves.

**NARRADOR (voz baixa, sem revelar identidade):** “Um mapa não diz onde o mundo termina. Diz onde alguém teve medo de continuar.”

**Imagem:** a cidade espelhada está submersa sob um céu estrelado. Uma rainha com coroa rachada encara uma parede de luz. Ao fundo, um cartógrafo idoso apaga nomes de um livro.

**RAINHA MAERETH:** “Se fechar a porta, eles deixam de existir para você. Não para mim.”

**PRIMEIRO CARTÓGRAFO:** “Se eu a abrir, os dois lados se devoram.”

**RAINHA:** “Então pare de chamar o seu medo de mapa.”

**Imagem:** o cartógrafo encaixa sete placas em um astrolábio. A última placa tem o desenho de uma lua negra. Uma onda de luz passa pela cidade; pessoas e ruas somem do reflexo. O cartógrafo mantém os olhos abertos enquanto o restante do salão fica vazio.

**PRIMEIRO CARTÓGRAFO (sussurro):** “Perdoem-me por salvar o que consigo nomear.”

**Corte para o presente.** Um barco chega ao Porto das Velas sem tripulação. A água escorre para cima, de volta ao casco. Dentro há uma carta molhada, ainda legível: “NÃO FECHEM A PORTA OUTRA VEZ”.

A câmera encontra Ronin e Gabideus na doca. Ao longe, uma figura idêntica a um estivador entra numa rua e reaparece na mesma esquina, envelhecida.

**RONIN:** “Você viu?”

**GABIDEUS:** “Vi alguém voltar.”

**RONIN:** “Não. Vi alguém que ainda não chegou.”

**Controle do jogador.** Tutorial tático curto na doca: proteger civis de ecos de baixa ameaça, experimentar terreno e troca de personagem. Depois da luta, a água recua e revela uma segunda sombra do cais desenhada no fundo.

### Cena de encerramento do prólogo

**MESTRA DO CAIS:** “Esse barco não veio da tempestade. Veio de onde a tempestade ainda vai acontecer.”

**GABIDEUS:** “Tem gente do outro lado?”

**MESTRA:** “Se tivesse, o que você faria?”

**RONIN:** “Perguntaria por que mandaram a carta.”

## 5. Campanha principal — 40 horas

Cada capítulo mistura exploração nas regiões existentes, uma ou mais batalhas de história, retornos a vilas com diálogos alterados e uma cena de revelação. O roteiro deve reaproveitar mapas atuais; arenas novas só quando o conteúdo existente não comportar a cena.

| Capítulo | Tempo | Regiões/âncora existente | Virada e objetivo |
|---|---:|---|---|
| Prólogo | 1,5 h | Porto das Velas | Barco e carta da outra margem; a fenda começa no mar. |
| I. A linha que falta | 4,5 h | Porto das Velas, Campina do Sol, Passo das Caravanas | O mapa do cartógrafo mostra uma rota duplicada. Primeira placa do selo: proteger refugiados de ambos os lados. |
| II. Debaixo do ferro | 5 h | Veio de Ferro, Águas Claras | O pai do garoto desaparecido volta como um eco que reconhece o filho e não consegue atravessar. Descobre-se que a forja está sendo alimentada pela mineração. |
| III. O pomar de duas chuvas | 5 h | Pomar Alto e áreas de raízes | A Mãe-Esporo Antiga e Grahl defendem um corredor de evacuação. O grupo pode vencê-los, mas encontra marcas de abrigo atrás da arena. |
| IV. A muralha por dentro | 5 h | Sentinela Rubra, Enxofre Baixo, Terraços de Cinza | Há uma conspiração aparente; a comandante rubra não é traidora. Um intendente recebeu ordens do Primeiro Cartógrafo e apagou relatórios para evitar pânico. |
| V. A maré que lembra | 5 h | Porto Aurora, Águas da Bruma e mares | Kaelor convoca afogados para manter aberta uma rota de saída. A Boca da Enseada e o Timoneiro indicam que a Coroa Afogada não é a origem da ruptura. |
| VI. A rainha do outro lado | 5 h | observatórios e ruínas costeiras existentes | A Coroa Afogada fala diretamente com os heróis. Ela admite que quer sobrepor as margens, porque o selo está apagando seu povo. O grupo obtém a lente sem aceitar sua proposta. |
| VII. A canção sem voz | 5 h | Necropole das Areias, Lago de Vidro | O Cantor de Pedra protege uma inscrição removida dos registros. Bradesko, Thauan e Tico traduzem a pausa da música: o selo foi feito com memórias de uma população viva. |
| VIII. A outra Aurethis | 3,5 h | Forja/Geleira e caminho final | Ysbra, sentinela do frio e da brasa, guarda o último acesso. O Primeiro Cartógrafo revela-se no centro da rede e oferece a escolha entre sacrificar um lado ou arriscar a fusão consentida. |
| Epílogo | 0,5 h | retorno à vila escolhida | Cena varia conforme a decisão; NPCs reagem e o mundo conserva mudanças. |

**Total de rota principal: 40 h.** A soma é um alvo de produção, não promessa de tempo medido no build.
### Distribuição obrigatória dos dez chefes existentes

Para nenhum chefe ficar só citado no roteiro, esta é a rota proposta de batalhas. As regiões/arenas devem ser confirmadas e mapeadas a IDs reais na integração:

- Cap. I: **Colosso Elite** — sentinela da primeira placa, arena com cobertura e proteção mágica.
- Cap. III: **Grahl** e **Mãe-Esporo Antiga** — primeiro perseguidor, depois defesa das raízes/refugiados.
- Cap. IV: **Vhorn, o Rei-Vespa** — colmeia/reagentes na área vulcânica.
- Cap. V: **Kaelor** e **A Boca da Enseada** — duas batalhas distintas; reforços no navio e terreno de maré.
- Cap. VI: **A Coroa Afogada** — confronto após diálogo; vitória interrompe ressuscitações e encerra quando os focos forem desativados, não por execução.
- Cap. VII: **O Cantor de Pedra** e **Colosso Ancestral** — duas arenas; canto/silêncio primeiro, proteção dos focos depois.
- Cap. VIII: **Ysbra, a Wyrm Branca** — guarda o acesso final.

Total: os dez recursos marcados como chefe em `data/enemies/` aparecem em uma batalha da campanha. Não criar uma nova cópia dos chefes para o roteiro.

### Capítulo I — A linha que falta

**Cena na sala do mapa (Cartógrafo):**

**CARTÓGRAFO:** “Meu mapa não está errado. Está velho. Só que essa estrada não estava aqui ontem.”

**ALAN:** “Ou alguém ligou o mapa a uma máquina.”

**BRADESKO:** “Máquina não explica o desenho se mover.”

**MIRIM:** “Explica se o desenho estiver reagindo a uma substância.”

**RONIN:** “Então vamos descobrir o que a linha atravessa.”

Na batalha do Passo, a rota muda entre rodada e rodada. O grupo não precisa derrotar todo o eco: pode ocupar células de ressonância e escoltar civis. O objetivo revela que a Umbra copia o mapa com atraso.

### Capítulo II — Debaixo do ferro

Na mina, a Lanterneira entrega uma lanterna que pisca em código. Uma sequência leva os heróis a uma galeria bloqueada. A mãe do garoto pede que ninguém prometa trazer o pai de volta.

**MÃE:** “Não me prometa o impossível para eu ficar quieta.”

**GABIDEUS:** “Não vou prometer. Vou escutar o que ele consegue dizer.”

O pai aparece do outro lado de uma parede transparente, repete um gesto que o garoto fazia quando pequeno e aponta para a forja. A arena usa colunas e veios de minério que mudam a cobertura; vence-se interrompendo a extração, não abatendo o pai-eco.

**GAROTO:** “Ele falou meu nome?”

**GABIDEUS:** “Falou. Eu não sei se ouviu você também.”

O capítulo termina com uma carta da Sentinela Rubra autorizando a mineração. A assinatura é de um cargo antigo, não da comandante atual.

### Capítulo III — O pomar de duas chuvas

As árvores florescem e apodrecem ao mesmo tempo. A Herborista explica que uma raiz bebeu água das duas margens. A Mãe-Esporo Antiga cura outras criaturas; Grahl persegue quem entra no corredor. O combate pode ser resolvido abrindo uma rota de retirada e quebrando os focos da raiz. A opção mais violenta continua possível, mas a vila muda suas falas.

**MENINA DO POMAR:** “A árvore sabe que eu sou eu?”

**BILL:** “Talvez saiba que você voltou. Às vezes isso basta.”

**JUKA:** “As criaturas estão entre nós e alguma coisa atrás delas.”

Após a luta, uma gravação de voz da margem paralela implora que não destruam as sementes. O primeiro indício de que inimigos defendem civis muda o registro do bestiário.

### Capítulo IV — A muralha por dentro

Na Sentinela Rubra, as falas sobre “cair por dentro” alimentam suspeita. A equipe encontra documentos alterados no posto de reagentes. O intendente admite ter ocultado relatórios por ordem do Primeiro Cartógrafo, crendo que o pânico destruiria a defesa. Ele não controla a ruptura.

**COMANDANTE RUBRA:** “A muralha tem uma porta. A culpa não é de quem a vigia.”

**RECRUTA:** “Recebi duas ordens iguais. Uma veio de hoje. A outra chegou molhada, com a data de amanhã.”

**LEO:** “Então a gente guarda as pessoas, não o papel.”

O chefe da sequência é Vhorn, atraído por reagentes que a cidadela usa para manter a forja acesa. A formação precisa se espalhar; após a luta, o grupo consegue abrir o arquivo selado.

### Capítulo V — A maré que lembra

Nos portos, barcos de dois lados atracam no mesmo cais. Kaelor aparece como um comandante agressivo que chama capangas, mas recua quando percebe que o grupo protege um bote com refugiados. A batalha permite impedir reforços em vez de focar no chefe.

**KAELOR:** “Se eu parar de chamar os meus, eles somem. Você chama isso de escolha?”

**NIWA:** “Chamo de uma decisão que ainda é sua.”

A Boca da Enseada ataca em terreno inundado. O Timoneiro Afogado pede que parem de devolver os mortos à Coroa como combustível. Ele não é servo da rainha; está sabotando o Cartógrafo.

**TIMONEIRO:** “O mar não devolve ninguém. Só repete a última coisa que ouviu.”

### Capítulo VI — A rainha do outro lado

A lente do Lago de Vidro permite ver cenas simultâneas. A Coroa Afogada revela a cidade submersa e fala com os 16, reconhecendo uma pessoa diferente em cada reflexo, mas sem chamá-los de “escolhidos”. O grupo entende que as criaturas da Umbra são habitantes deslocados, sentinelas e ecos de mortos — não uma única espécie invasora.

**COROA AFogada:** “Ele ensinou vocês a chamar a minha casa de reflexo. É assim que se rouba um lugar sem deixar pegadas.”

**MV:** “Se abrirmos a passagem, o que acontece com a nossa gente?”

**COROA:** “Não sei.”

**REGER:** “Essa é a primeira resposta honesta que ouvimos dela.”

A rainha é uma antagonista real: seu plano de sobreposição destruiria vidas de ambos os lados. Os heróis recusam a fusão forçada, mas se comprometem a encontrar alternativa antes que a margem dela desapareça.

### Capítulo VII — A canção sem voz

O Cantor de Pedra silencia habilidades. Durante o combate, Thauan reconhece o refrão invertido; Tico usa o compasso do terreno para indicar a rodada em que o silêncio falha. A inscrição prova que o Primeiro Cartógrafo escolheu manter um mundo inteiro sem voz para proteger o outro.

**THAUAN:** “Essa música não quer ser cantada por nós.”

**TICO:** “Então a gente espera a pausa.”

**KOBBIN:** “E quando ela vier?”

**TICO:** “Dessa vez, ninguém fala por eles.”

Bradesko decifra que as sete ressonâncias podem ser sincronizadas sem arrancar as memórias de uma das populações — desde que os dois lados aceitem abrir a passagem ao mesmo tempo. O custo é real: não há garantia de que a geografia sobreviva intacta.

### Capítulo VIII — A outra Aurethis

Na geleira, Ysbra impede que a forja aqueça o portal por uma margem só. Ela resiste a gelo e brasa; o jogador deve alternar fontes de dano e deslocar a equipe. Após a batalha, Ysbra cede o caminho e conta por gestos que guarda a passagem para que ninguém atravesse sozinho.

O Primeiro Cartógrafo surge sem máscara. Sua identidade pessoal permanece deliberadamente desconhecida: o título é maior que o nome, e ele apagou o próprio rosto das crônicas. Tenta convencer os heróis de que restaurar o selo é a única solução.

**PRIMEIRO CARTÓGRAFO:** “Vocês viram o que atravessa. Não viram o que fica.”

**MIRIM:** “Vimos os dois lados. Você só mediu um.”

**ALAN:** “Sua máquina funciona. O preço é que foi escondido.”

**CARTÓGRAFO:** “Eu paguei.”

**GABIDEUS:** “E decidiu que os outros também pagariam.”

A última luta usa sete focos em grade. Em vez de reduzir a vida do chefe a zero, o jogador precisa ocupar focos e escolher quais proteger. A rainha aparece como voz, não como reforço de combate. A troca de personagens em campo é central: ninguém consegue manter sozinho a sincronização.

### Finais

1. **A Porta Aberta (final de cooperação):** o grupo sincroniza os focos e as duas populações consentem com uma travessia limitada. Parte da geografia muda; algumas famílias se reencontram, outras escolhem permanecer. O selo vira uma ponte vigiada por ambos os lados.
2. **O Mapa Rasgado (final de separação):** o grupo fecha a Umbra sem sacrificar memórias. As margens seguem separadas, mas os habitantes da outra Aurethis recebem uma última rota de evacuação. A carta inicial chega seca ao porto.
3. **A Margem Única (final de poder):** o grupo entrega o controle à Coroa ou ao Cartógrafo. Uma Aurethis prevalece e a outra vira memória. É o final mais fácil no combate final e o mais triste nas reações posteriores.

Os finais são escolhas com consequência, não “bom/neutro/mau”; incluir todas apenas se a infraestrutura de decisão persistente for viável.

## 6. Chefes: papel de trama, falas e ligação

Falas abaixo são propostas para retratos de diálogo. Preservar a ficha, ID e mecânica do chefe. Em inimigos sem boca humana, usar legenda, escrita, gesto ou voz filtrada; não redesenhar o sprite para forçar anatomia humanoide.

- **Grahl, o Alfa de Névoa (12):** protege a matilha e afasta o grupo de um abrigo paralelo. “Não sigo vocês. Estou mantendo vocês longe deles.”
- **Kaelor, o Contramestre (11):** mantém reforços para não perder tripulantes de um lado que está desaparecendo. “Matar o capitão não salva quem ainda está no porão.”
- **Colosso Elite (12):** sentinela sem fala, reagindo a magia; protege a placa da raiz.
- **Vhorn, o Rei-Vespa (13):** sente os reagentes de forja no ar; veneno em área obriga dispersão. “(asas em batida irregular; legenda: NÃO QUEIMEM A COLMEIA)”.
- **A Boca da Enseada (14):** fenômeno territorial que engole quem fica na água. Não é agente consciente confirmado.
- **A Mãe-Esporo Antiga (15):** cura o próprio ecossistema e não diferencia aldeões dos invasores. Voz por esporos: “RAIZ… CASA… NÃO CORTAR.”
- **A Coroa Afogada (16):** antagonista trágica; ressuscita corpos uma vez. “Eu não devolvo os mortos. Devolvo a última ordem deles.”
- **O Cantor de Pedra (18):** mantém a inscrição em silêncio. “Escutem a parte que a pedra não canta.”
- **Colosso Ancestral (20):** corre para impedir que um dos focos de sincronização seja ativado; não é o vilão final.
- **Ysbra, a Wyrm Branca (22):** guardiã da fronteira, resiste a gelo e brasa. “Duas chamas. Uma passagem. Escolham quem atravessa.”

As frases acima são linhas originais de roteiro; Claude deve implementar em conversa/cena e não substituir por ataques aleatórios repetidos.

## 7. Conteúdo secundário — +5 h

Cinco missões com duração-alvo de 55–65 min cada. Cada uma reutiliza NPC, regiões, batalha em grade e recompensa existentes. Se ainda não existir sistema de missão, as etapas devem ser registradas em estado de campanha persistente simples, sem começar outra arquitetura paralela.

### S1. O nome na lanterna — 1 h (Corvan)
**NPCs:** Lanterneira, garoto da carroça, mãe. **Passos:** decifrar três padrões de luz; batalhar na mina em que lâmpadas mudam alcance; encontrar o nome do pai gravado em uma parede da outra margem. **Revelação:** ele escolheu ficar para conduzir outras famílias até a saída e não pode ser resgatado à força. **Escolha:** deixar a lanterna como guia ou trazê-la. **Retorno:** o garoto passa a iluminar o mapa de mina; falas da mãe mudam. **Diálogo final:** “Não trouxe seu pai”, diz Gabideus. “Trouxe o caminho que ele abriu”, responde o garoto.

### S2. O mapa que não aceita tinta — 1 h (Passo das Caravanas)
**NPCs:** Cartógrafo e Carroceira. **Passos:** comparar três pontos do mapa que se deslocam; proteger a equipe de levantamento; decidir qual camada fica no mapa público. **Revelação:** o mapa do outro lado preserva aldeias removidas dos documentos do reino. **Recompensa narrativa:** atalhos e diálogos de pista; sem criar região nova. **Final:** o Cartógrafo escreve as duas versões lado a lado.

### S3. A colheita que lembra — 1 h (Pomar Alto)
**NPCs:** Herborista, Colhedor, Menina do pomar. **Passos:** localizar raízes que pulsam em turnos; conter uma criatura sem destruir suas sementes; preparar mistura com Mirim. **Revelação:** as maçãs guardam lembranças de chuva de outra margem. **Escolha:** consumir as sementes para cura ou plantá-las para um futuro recurso de cura na vila. **Final:** a menina reconhece a árvore pela sombra, não pelo fruto.

### S4. O fogo sob a neve — 1 h (Águas da Bruma / Pinho Branco)
**NPCs:** Zeladora das termas, Serrador, Tratadora de trenós. **Passos:** seguir a água quente até a forja; decidir como desviar vapor sem destruir as termas; batalha com inimigo de fogo e gelo alternando terreno. **Revelação:** a forja aquece porque o Cartógrafo transfere calor do mundo paralelo. **Recompensa:** moradores preservam as termas ou contam que elas esfriaram; a escolha afeta um bônus defensivo local.

### S5. A carta de amanhã — 1 h (Porto das Velas / Sentinela Rubra)
**NPCs:** Mestra do cais, Recruta, Comandante rubra. **Passos:** comparar três cartas com a mesma caligrafia e datas diferentes; escoltar o mensageiro; confrontar o autor de uma ordem futura. **Virada:** a ordem não foi escrita pelo traidor: é um aviso que os próprios heróis enviarão no final, se escolherem a porta aberta. **Escolha:** destruir a carta ou guardá-la. **Final:** no epílogo, uma das opções confirma o loop temporal; a outra deixa a autoria para o futuro.

## 8. Diálogos secundários reativos

Manter as linhas cotidianas existentes e acrescentar estados de história nos IDs originais; não substituir todo o texto de `Falas.gd`. Exemplos de variação antes/depois:

- **Menina do balde / Porto:** antes: “Todo mundo que chega olha para o mar. Quem é daqui olha para a estrada.” Depois do barco-reflexo: “Hoje olhei para a estrada. Ela olhou de volta.”
- **Cartógrafo / Passo:** antes: “O mapa na parede não está errado. Está velho.” Depois da lente: “Agora vejo as duas linhas. Não sei qual delas fui eu que desenhei.”
- **Mãe do garoto / Corvan:** antes: “Aqui dentro eu não consigo dizer para ele.” Depois da side quest: “Ele sabe onde o pai foi. Agora eu também.”
- **Comandante rubra:** antes: “Cai por dentro.” Após o arquivo: “A ordem veio de dentro da história. Isso não a torna justa.”
- **Herborista / Pomar:** antes: “Folha do santuário cura saudade.” Depois de preservar sementes: “Não cura. Ensina a lembrar sem arrancar a raiz.”
- **Zeladora / Águas da Bruma:** antes: “A fonte ficou mais quente depois da forja.” Após desligamento: “A água voltou a ser água. Parece pouco até você perdê-la.”
- **Vidreira / Lago de Vidro:** antes: “Para ver o quê, de tão longe?” Depois da lente: “Agora sei. E ainda prefiro vidro fosco.”
- **Velho do armazém:** antes: “Ganha-se lutando, gasta-se andando.” Depois de abrir passagem: “Dessa vez o barco trouxe gente de volta.”

Barks dos 16 heróis (pelo menos uma linha reativa por ato; aqui, falas de encerramento do cap. VI para inicialização):

- Ronin: “A linha termina aqui. A passagem, não.”
- Gabideus: “Não posso curar uma escolha que não me pertence.”
- Alan: “Dá para consertar a máquina. Primeiro precisamos perguntar quem quer ligá-la.”
- Bill: “A sabedoria também é saber quando perguntar.”
- Bradesko: “O cálculo fecha. As vidas, não.”
- Juka: “Tem alguém atrás da fileira. Não atirem.”
- Kobbin: “Se minha voz atravessa, que leve uma pergunta.”
- Leo: “Minha defesa não decide por vocês.”
- Lu: “Eu odeio uma missão sem alvo. Talvez seja esse o ponto.”
- Lucca: “O Eco não é uma ferramenta. Eu devia ter percebido antes.”
- Mirim: “A amostra está viva. Anotem antes de chamar de ingrediente.”
- MV: “Promessa sem consentimento é só ordem bonita.”
- Niwa: “Minha lâmina sabe parar.”
- Reger: “A ferida mudou de lado. A dor, não.”
- Thauan: “Essa canção precisa de uma pausa para outra voz entrar.”
- Tico: “O silêncio também tem compasso.”

## 9. Retratos — especificação e direção visual

**Retratos exportados:** 40 bustos PNG pixel art foram derivados das artes existentes do Godot: 16 heróis, 10 chefes, 13 NPCs importantes e uma silhueta simbólica do Primeiro Cartógrafo. Eles preservam o visual original e ainda precisam ser ligados às caixas de diálogo/menu pelo Claude. O inventário e a origem de cada arquivo estão em `art/portraits/umbraluna/manifest.json`. Para os 16 heróis, Claude deve usar sprites/arte atuais como referência de identidade, sem alterar rosto, cabelo, roupa, cores, proporções, arma ou adereços. Para chefes não humanoides, usar retrato do rosto/parte frontal fiel à silhueta existente e preservar a aparência bestial.

## 10. Salvaguardas para integração

- O projeto atualmente descreve missões/lojas/sistema de tarefas como fora do escopo original. Esta campanha expande o escopo: integrar com a arquitetura atual de diálogo, viagem e batalha; não criar um sistema paralelo sem antes verificar o ciclo e persistência existentes.
- Preservar as 16 fichas, ids de habilidades, grids de progressão, nomes de recursos de inimigo e regiões.
- Novo conteúdo deve ter IDs estáveis e chamadas locaisizáveis (PT-BR por ora), estados de capítulo, finais e side quests persistidos.
- Cena cinematográfica deve pular/avançar com input, ter versão acessível por texto/legendas e ceder controle ao jogador antes do tutorial de combate.
- Uma fala de chefe não pode depender de retrato humano se o sprite for criatura; use a arte do próprio bestiário.
- Antes de escrever os finais na save, crie/valide os estados em arquivo de dados e trate save antiga como campanha ainda não iniciada.
- Fazer integração incremental, revisar portraits in-game e executar verificações existentes do projeto após a implementação.

## 11. Fontes de continuidade no jogo

- `01-Planejamento/Visao-do-Produto.md` (eco paralelo; campanha/antagonistas marcados a definir; missões fora do escopo anterior).
- `01-Planejamento/Narrativa-Inicial.md` (rascunho antigo, explicitamente não roteiro; apenas fonte temática, não mapa vigente).
- `scripts/npc/Falas.gd`, `scripts/npc/Vilas.gd`, `scripts/npc/Moradores.gd` (falas, posições e moradores).
- `data/characters/*.tres`, `data/enemies/*.tres` e `04-Desenvolvimento/Fase-5-Conteudo/Processo-Bestiario/Bestiario.md` (elenco e mecânicas reais).
- A presença de uma personagem em nota de arte não prova que ela já esteja implementada como NPC de história.

---

# 3. Diálogos completos

Documento complementar a `UMBRALUNA_BIBLIA_CAMPANHA.md`. São linhas originais propostas, divididas por ID de evento. `M` = fala principal; `S` = fala secundária/reativa; `CHEFE` = abertura ou encerramento de combate. Usar a caixa e o retrato de conversa atuais do projeto; as falas não devem ser concatenadas em uma caixa única. Estados em maiúsculas são rótulos narrativos a criar/persistir.

## CIN_00_ABERTURA — pré-render / sequência animada

**NARRADOR:** Um mapa não diz onde o mundo termina. Diz onde alguém teve medo de continuar.

**RAINHA MAERETH:** Se fechar a porta, eles deixam de existir para você. Não para mim.

**PRIMEIRO CARTÓGRAFO:** Se eu a abrir, os dois lados se devoram.

**RAINHA:** Então pare de chamar o seu medo de mapa.

**PRIMEIRO CARTÓGRAFO:** Perdoem-me por salvar o que consigo nomear.

**NARRADOR:** Séculos depois, o mar devolveu uma carta escrita do outro lado.

[Plano do barco chegando ao Porto das Velas; ondas sobem pelo casco; corte ao reflexo duplicado; surge o título **UMBRALUNA: A OUTRA MARGEM**.]

## CIN_01_DOCAS — primeira cena jogável

**RONIN:** Você viu?

**GABIDEUS:** Vi alguém voltar.

**RONIN:** Não. Vi alguém que ainda não chegou.

**MESTRA DO CAIS:** Esse barco não veio da tempestade. Veio de onde a tempestade ainda vai acontecer.

**GABIDEUS:** Tem gente do outro lado?

**MESTRA:** Se tivesse, o que você faria?

**RONIN:** Perguntaria por que mandaram a carta.

[Início do tutorial tático. Após vitória, um segundo contorno de cais aparece sob a água.]

## M01_CARTOGRAFO — Passo das Caravanas

**CARTÓGRAFO:** O mapa na parede não está errado. Está velho. Só que esta linha apareceu hoje.

**ALAN:** A linha parece sair do papel.

**BRADESKO:** Não. Parece chegar nele.

**MIRIM:** A tinta reage a alguma coisa no ar. Não toquem.

**CARTÓGRAFO:** Já toquei. Vi a estrada antes de ela existir.

**RONIN:** E o que havia no fim dela?

**CARTÓGRAFO:** Uma vila com as janelas acesas. Nenhuma pessoa na rua.

**CARROCEIRA:** Então não subimos por ela até alguém saber quem está esperando.

**Pós-batalha — JUKA:** Eles não tentavam nos cercar. Estavam guardando a carroça.

**KOBBIN:** A gente aprende mais quando não ataca primeiro.

## M02_MINA — Veio de Ferro

**LANTERNEIRA:** Três piscadas: túnel seguro. Duas: volte. Quatro: não existe túnel.

**LU:** E cinco?

**LANTERNEIRA:** Cinco é alguém tentando me assustar.

**MÃE DO GAROTO:** Não diga que vai trazer o pai dele. Eu não quero uma promessa bonita.

**GABIDEUS:** Não vou prometer. Vou escutar o que ele consegue dizer.

**GAROTO:** A lanterna piscou o nome dele.

**RONIN:** Qual foi?

**GAROTO:** O meu. Ele está dizendo para eu ficar aqui.

**ALAN:** Ou alguém está repetindo uma memória dele.

**GABIDEUS:** Ainda assim, a escolha de ficar é dele.

**PAI-ECO (voz filtrada):** Não desçam. O ferro está segurando uma porta.

**MIRIM:** O veio está quente por dentro. Essa forja é alimentada daqui.

**Pós-batalha — MÃE:** Você não trouxe meu marido.

**GABIDEUS:** Não. O garoto ouviu a escolha dele.

**MÃE:** Então eu vou contar ao meu filho a verdade toda. Mesmo a parte que dói.

## M03_POMAR — raízes de duas margens

**HERBORISTA:** Esta folha cresce em dois solos e morre em nenhum. Não é cura. É uma pergunta.

**MENINA DO POMAR:** A árvore sabe que eu sou eu?

**BILL:** Talvez saiba que você voltou. Às vezes isso basta.

**JUKA:** Tem movimento atrás da raiz. Não está vindo para cá.

**GABIDEUS:** Então não ataquem até sabermos o que ela protege.

**CHEFE GRAHL:** Não sigo vocês. Estou mantendo vocês longe deles.

**CHEFE MÃE-ESPORO:** RAIZ… CASA… NÃO CORTAR.

**Pós-batalha — MENINA:** A árvore ficou quieta.

**MIRIM:** Ela está escutando. O silêncio não quer dizer que morreu.

## M04_SENTINELA — muralha e fogo azul

**RECRUTA:** Recebi duas ordens iguais. Uma veio de hoje. A outra chegou molhada, com a data de amanhã.

**COMANDANTE RUBRA:** A muralha tem uma porta. A culpa não é de quem a vigia.

**LEO:** Então guardamos as pessoas, não o papel.

**INTENDENTE:** Apaguei os relatórios. Disseram que o medo abriria a passagem.

**MV:** Quem disse?

**INTENDENTE:** Uma voz na forja. Não tinha rosto. Sabia o meu nome e uma coisa que ainda não fiz.

**NIWA:** Você obedeceria de novo?

**INTENDENTE:** Não, se vocês ficarem para ouvir a resposta.

**CHEFE VHORN:** (asas batem em três tempos; legenda) NÃO QUEIMEM A COLMEIA.

**Pós-batalha — COMANDANTE:** A ordem veio de dentro da história. Isso não a torna justa.

**RECRUTA:** Se o papel chegou amanhã, quem entrega o próximo?

## M05_MARE — Kaelor e a passagem dos afogados

**KAELOR:** Matar o capitão não salva quem ainda está no porão.

**LU:** Você podia ter começado explicando isso.

**KAELOR:** Eu chamei reforços. Ninguém escutou além das armas.

**NIWA:** Nós ouvimos agora. Afaste os seus do barco.

**KAELOR:** Se eu parar de chamar os meus, eles somem. Você chama isso de escolha?

**NIWA:** Chamo de uma decisão que ainda é sua.

**TIMONEIRO AFOGADO:** O mar não devolve ninguém. Só repete a última coisa que ouviu.

**GABIDEUS:** E quem está usando essa repetição?

**TIMONEIRO:** O homem que acendeu a forja. A rainha tenta salvar os vivos. Ele usa os mortos.

**CHEFE BOCA DA ENSEADA:** (a água fecha a arena; sem fala legível.)

**Pós-batalha — KAELOR:** Eu devia ter parado antes.

**RONIN:** Ainda pode decidir o que faz depois.

## M06_COROA — primeira conversa com Maereth

**COROA AFogada:** Ele ensinou vocês a chamar a minha casa de reflexo. É assim que se rouba um lugar sem deixar pegadas.

**MV:** Se abrirmos a passagem, o que acontece com a nossa gente?

**COROA:** Não sei.

**REGER:** Essa é a primeira resposta honesta que ouvimos dela.

**COROA:** Não me peça para esperar. No meu céu, as estrelas estão apagando uma por uma.

**GABIDEUS:** Não vamos escolher quem some sem ouvir esse povo.

**COROA:** Então venham ouvir. Mas se demorarem, não haverá ninguém para responder.

**KOBBIN:** A gente volta com uma resposta. Não com uma promessa vazia.

## M07_CANTOR — Necropole das Areias / inscrição

**CHEFE CANTOR:** Escutem a parte que a pedra não canta.

**THAUAN:** Essa canção não quer ser cantada por nós.

**TICO:** Então a gente espera a pausa.

**KOBBIN:** E quando ela vier?

**TICO:** Dessa vez, ninguém fala por eles.

**BRADESKO:** Sete focos. Nenhum é fonte; cada um fecha o circuito.

**ALAN:** A máquina não precisa de uma vítima. Precisa que os dois lados a liguem ao mesmo tempo.

**LUCCA:** E quem mora do outro lado precisa querer.

**Pós-batalha — THAUAN:** A inscrição diz “lembrar não é possuir”.

**BILL:** O primeiro Cartógrafo apagou essa linha.

## M08_YSBRA — passagem final

**YSBRA:** Duas chamas. Uma passagem. Escolham quem atravessa.

**MIRIM:** Não é um teste de dano. O gelo e a brasa estão mantendo a passagem estável.

**REGER:** Se apagarmos uma das duas fontes, o outro lado perde a margem.

**RONIN:** Então ninguém luta sozinho. Troquem quando eu chamar.

**Pós-batalha — YSBRA:** (inclina a cabeça para a fenda; legenda) NÃO ATRAVESSEM SEM RESPOSTA.

## M09_CARTOGRAFO_FINAL — câmara das sete ressonâncias

**PRIMEIRO CARTÓGRAFO:** Vocês viram o que atravessa. Não viram o que fica.

**MIRIM:** Vimos os dois lados. Você só mediu um.

**ALAN:** Sua máquina funciona. O preço é que foi escondido.

**CARTÓGRAFO:** Eu paguei.

**GABIDEUS:** E decidiu que os outros também pagariam.

**CARTÓGRAFO:** Eu vi uma cidade inteira desaparecer quando a porta abriu.

**COROA:** Você viu a cidade que escolheu salvar.

**CARTÓGRAFO:** Se abrirem, talvez não sobre mundo nenhum.

**THAUAN:** Então vamos perguntar aos dois mundos.

**RONIN:** Cada foco precisa de uma pessoa. Não há lugar para um herói sozinho.

**KOBBIN:** Pela primeira vez, a voz não vai mandar. Vai chamar.

[Durante a batalha, personagens podem ser trocados em campo para ativar focos. Ao fim, escolha em diálogo: PORTA ABERTA / MAPA RASGADO / MARGEM ÚNICA.]

## M10_EPILOGO — fala de fechamento por final

**PORTA ABERTA — MESTRA DO CAIS:** O barco tem dois nomes pintados no casco. Nenhum apagou o outro.

**MAPA RASGADO — CARTÓGRAFO:** Desenhei as duas margens. Desta vez deixei espaço para quem vier depois.

**MARGEM ÚNICA — MENINA DO POMAR:** A sombra da árvore ficou. Só não sei de quem ela era.

**RONIN, qualquer final:** A linha termina no mapa. Não na estrada.

### Falas adicionais de chefes para fechar a rota dos dez

- **Colosso Elite, início do cap. I:** (placas vibram; legenda em runas) “PASSAGEM SELADA. ABRIGO PRESERVADO.” Após a batalha, o colosso desliga a própria defesa e aponta para o abrigo.
- **Colosso Ancestral, cap. VII:** “A pedra lembra quem pediu que a porta fechasse.” Após a luta, a inscrição mostra que não foi a rainha quem acionou o selo.
- **A Coroa Afogada, início do cap. VI:** “Se eu deixar vocês passarem, o último bairro desaparece.” / **RONIN:** “Se nos impedir, quem fica do nosso lado?” / **COROA:** “Ninguém. Esse é o preço que ele escondeu.” Após vitória: “Eu ainda quero abrir a porta. Mas não vou chamar isso de consentimento.”
- **Ysbra, após a luta do cap. VIII:** “A passagem espera os dois lados. O último passo não é meu.”
- **Mãe-Esporo, ao liberar a trilha:** “CASA… DUAS CHUVAS… UMA RAIZ.”
- **Grahl, após proteger refugiados:** “Não sigo vocês. O cheiro de medo está atrás de mim.”
- **Kaelor, após conter os reforços:** “Pela primeira vez, o convés ficou quieto. Eu ainda os ouço.”
- **Boca da Enseada, encerramento:** sem fala articulada; a maré recua e revela o símbolo da Coroa no fundo.
- **Vhorn, após dispersar a formação:** “(asas em batida lenta; legenda) A CHAMA PASSOU.”
## Side quests — conversas de entrada, virada e conclusão

### SQ01_LANTERNA — O nome na lanterna

**LANTERNEIRA:** Pisca três vezes se o túnel é seguro. Hoje piscou cinco.

**MÃE:** Eu não vou pedir que o tragam. Só quero saber se ele escolheu ficar.

**GAROTO:** Se eu aprender o código, posso responder para ele?

**GABIDEUS:** Pode tentar. Eu fico aqui para ouvir com você.

**PAI-ECO:** Fiquem na luz. Eu vou guiar os outros.

**GAROTO:** Então não vou apagar a lanterna.

**Conclusão — MÃE:** Não trouxe meu marido de volta.

**GAROTO:** Trouxemos o caminho dele.

### SQ02_MAPA — O mapa que não aceita tinta

**CARTÓGRAFO:** Toda vez que corrijo essa linha, outra estrada aparece.

**CARROCEIRA:** Talvez o mapa não queira ser corrigido. Talvez queira companhia.

**BRADESKO:** As coordenadas são incompatíveis. As duas, porém, levam a pessoas.

**Escolha:** publicar ambas as rotas ou manter só a rota conhecida.

**CARTÓGRAFO, ambas:** Pela primeira vez, meu mapa está incompleto de propósito.

**CARTÓGRAFO, conhecida:** Eu protegi a estrada. Não sei se protegi quem mora nela.

### SQ03_POMAR — A colheita que lembra

**HERBORISTA:** A fruta guarda a chuva da outra margem. Se a abrirmos, talvez percamos a semente.

**MENINA:** Se plantarmos, a árvore vai lembrar nós duas?

**MIRIM:** Não sei. Mas podemos deixar que ela tente.

**Escolha:** consumir sementes para cura imediata ou plantá-las para recurso futuro na vila.

**MENINA, plantar:** Então não é minha árvore. É nossa.

**MENINA, consumir:** A árvore ainda está aqui. A gente cuida dela até a próxima semente.

### SQ04_FOGO — O fogo sob a neve

**ZELADORA:** A fonte ferve quando a forja pulsa. Os velhos dizem que a montanha está com febre.

**SERRADOR:** Se fecharem o duto, minha ponte congela.

**MIRIM:** Posso desviar o vapor, mas preciso de alguém nos dois lados da válvula.

**Escolha:** preservar a termas ou o calor da ponte; batalha de terreno exige trocar posições.

**ZELADORA:** A água voltou a ser água. Parece pouco até você perdê-la.

### SQ05_CARTA — A carta de amanhã

**RECRUTA:** Chegou uma carta com a letra do nosso comandante e a data de amanhã.

**COMANDANTE:** Não escrevi isso.

**THAUAN:** A tinta ainda está fresca. A memória, não.

**Carta:** “Quando a porta abrir, não confie na primeira voz que chamar seu nome.”

**Escolha:** destruir/guardar a carta. Se guardada, o epílogo da Porta Aberta confirma que a letra é de Ronin; se destruída, o ciclo permanece sem prova.

**RONIN, epílogo:** Eu ainda não escrevi isso.

## Falas de retorno da vila — estados após capítulos

As falas abaixo são curtas para conversas livres de repetição. Alternar saudação + uma pista conforme o capítulo; não exibir todas no mesmo encontro.

- `selane_menina` / pós-prólogo: “Hoje olhei para a estrada. Ela olhou de volta.”
- `selane_velho` / pós-cap. V: “Dessa vez o barco trouxe gente de volta.”
- `marcos_cartografo` / pós-cap. VI: “Agora vejo as duas linhas. Não sei qual delas fui eu que desenhei.”
- `marcos_carroceira` / pós-cap. I: “Não subimos. Voltamos com três pessoas que estavam esperando do outro lado.”
- `corvan_lanterneira` / pós-SQ01: “Cinco piscadas. Não é perigo. É resposta.”
- `corvan_garoto` / pós-SQ01: “A luz está acesa. Eu sei que ele sabe.”
- `corvan_mae` / pós-cap. II: “Agora eu conto a verdade inteira. Mesmo a parte que dói.”
- `kernvalt_sargento` / pós-cap. IV: “Quatro soldados, um fogo e nenhuma ordem escondida.”
- `kernvalt_recruta` / pós-SQ05: “A próxima carta ainda não chegou. Hoje isso é uma boa notícia.”
- `pomar_alto_2` / pós-SQ03: “A raiz não cura saudade. Ensina a lembrar sem arrancar.”
- `aguas_bruma_1` / pós-SQ04: “A fonte voltou a esfriar. A montanha está respirando.”
- `lago_de_vidro_2` / pós-cap. VI: “Agora sei o que a lente mostra. Ainda prefiro vidro fosco.”
- `terracos_cinza_2` / pós-cap. IV: “A torre piscou uma vez. Era só o fogo.”
- `enxofre_baixo_3` / pós-cap. IV: “Eu vi o fogo azul de novo. Desta vez, todo mundo olhou.”

## Linhas curtas dos heróis em acampamento (rodízio por capítulo)

Exibir no máximo um par por descanso para evitar flood. Escolher os heróis em equipe; não atribuir fala a herói fora da formação.

1. **Ronin / Gabideus:** “Você ainda acha que a gente volta ao começo?” / “A gente volta ao lugar. Não ao mesmo começo.”
2. **Alan / Mirim:** “A lente vibra quando troco a bobina.” / “Ou a bobina vibra quando a lente olha para ela.”
3. **Bill / Bradesko:** “O cálculo precisa de uma variável que não conhecemos.” / “Então não chame a resposta de certeza.”
4. **Juka / Kobbin:** “A retaguarda está limpa.” / “Diga isso sem gritar e talvez continue limpa.”
5. **Leo / MV:** “Eu consigo segurar a porta.” / “Não significa que deve decidir quem passa.”
6. **Lu / Niwa:** “Você sempre espera o último segundo?” / “Só quando o primeiro não é meu.”
7. **Lucca / Reger:** “O Eco me respondeu com medo.” / “Então não invoque. Pergunte.”
8. **Thauan / Tico:** “A música termina antes da nota.” / “É ali que o outro lado entra.”
9. **Mirim / Juka:** “Não toque no reagente.” / “Eu estava olhando.” / “É assim que começa.”
10. **Kobbin / Gabideus:** “Todo mundo quer uma resposta.” / “Às vezes o que precisam é de espaço para responder.”

## Regras de implementação editorial

- Converter os rótulos `Mxx`, `SQxx`, `CIN_xx` em IDs estáveis; manter nomes já existentes em `Vilas.gd` quando a fala for do NPC atual.
- Cada linha é um balão de personagem; falas entre colchetes são direção de cena, não texto exibido.
- Adicionar `estado_do_mundo` e `capitulo_atual` com valores serializados; ler status sem quebrar saves antigas.
- Batalhas que hoje não aceitam objetivo alternativo podem manter a condição de vitória atual e mostrar a meta narrativa como camada de diálogo, sem reescrever as regras de combate.
- Falas dos três finais não devem aparecer antes da escolha. Linhas de boss precisam de fallback sem retrato caso o sistema de diálogo ainda não aceite retrato de inimigo.

---

# 4. Direção dos retratos e arquivos de arte

**Status:** 40 retratos PNG em 512×512 foram exportados em `art/portraits/umbraluna/` a partir dos retratos do elenco/bestiário gerados pelo próprio Godot e dos sprites frontais de NPC já existentes. São imagens em pixel art, derivadas do projeto, sem redesenhar identidades. O Primeiro Cartógrafo aparece como silhueta anônima derivada do arquétipo encapuzado, pois o projeto não tinha arte própria dele. Prévia e inventário estão junto dos arquivos.

## Direção de arte comum

- Retrato frontal ou três quartos, cabeça e ombros, leitura clara em caixa de diálogo e menu de status.
- Ilustração de personagem fantasia original, consistente com a arte já existente no projeto; não imitar personagem ou marca de outra obra.
- Usar a arte/sprite do personagem do projeto como referência principal. Preservar rosto, cabelo, idade aparente, roupa, paleta, proporções, arma e adereços. Não substituir identidade por interpretação genérica.
- Composição centrada, expressão legível, luz suave que separe silhueta do fundo; fundo simples contextual em baixa saturação ou transparente se a interface aceitar alpha.
- PNG quadrado 512×512 ou tamanho compatível com o painel existente após inspeção da UI. Sem texto, moldura, letras, marcas d'água ou UI desenhada dentro da imagem.
- Arte final deve parecer da mesma coleção; fixar paleta, enquadramento, contraste e pincel/line-art após primeiro piloto aprovado internamente. Gerar cada retrato como tarefa separada; não pedir contact sheet que embaralhe identidades.

## Heróis — 16 retratos para conversa e status

Para **cada** item abaixo: localizar o personagem em `data/characters/<Nome>.tres`, encontrar sua arte/sprite real no projeto e usar esse visual como referência obrigatória. Se a referência não mostra o rosto com clareza suficiente, parar e marcar para revisão; não inventar cabelo/rosto.

| Arquivo sugerido | Personagem | Ancoragem visual segura (do resource) |
|---|---|---|
| `alan.png` | Alan | Machinista, pistola, elemento Brasa |
| `bill.png` | Bill | Sage, espada curva, Físico |
| `bradesko.png` | Bradesko | Aritmético, rapieira, Brasa |
| `gabideus.png` | Gabideus | Marauder de Retalhação, chicote, Físico |
| `juka.png` | Juka | Atirador, rifle, Físico |
| `kobbin.png` | Kobbin | Orador, megafone, Terra |
| `leo.png` | Leo | Paladino Muralha, espada longa, Luz |
| `lu.png` | Lu | Ladino, espada de ferro, Físico |
| `lucca.png` | Lucca | Invocador, grimório, Eco |
| `mirim.png` | Mirim | Alquimista, frascos, Neutro |
| `mv.png` | MV | Cavaleiro Sagrado, florete, Luz |
| `niwa.png` | Niwa | Samurai, katana, Físico |
| `reger.png` | Reger | White Mage, cajado de luz, Luz |
| `ronin.png` | Ronin | Lancer, lança, Físico |
| `thauan.png` | Thauan | Bardo de Suporte, violão, Eco |
| `tico.png` | Tico | Monge, punhos, Físico |

## Chefes — 10 retratos de inimigo para cenas e bestiário

Usar arte de combate/bestiário já existente como referência. Os retratos são da **criatura que existe**; não humanizar nem mudar espécie/silhueta. Enquadrar olhos/cabeça/face frontal reconhecível. Se o inimigo não possuir rosto humano, usar frente da criatura e expressão legível. Filtro de diálogo pode usar moldura própria do jogo fora do PNG.

| Arquivo | Identidade | Nota para retrato |
|---|---|---|
| `grahl_o_alfa_de_nevoa.png` | Grahl, o Alfa de Névoa | manter anatomia e paleta do Alfa de Névoa existente; névoa discreta |
| `kaelor_o_contramestre.png` | Kaelor, o Contramestre | seguir fielmente recurso/arte atual do contramestre; capangas ficam fora do retrato |
| `colosso_elite.png` | Colosso Elite | pedra/silhueta do sprite, sem rosto humano inventado |
| `vhorn_o_rei_vespa.png` | Vhorn, o Rei-Vespa | rosto frontal de vespa conforme sprite/bestiário |
| `a_boca_da_enseada.png` | A Boca da Enseada | enquadrar a abertura/forma viva do recurso; não dar face humana |
| `a_mae_esporo_antiga.png` | A Mãe-Esporo Antiga | face/estrutura do organismo conforme bestiário, esporos discretos |
| `a_coroa_afogada.png` | A Coroa Afogada | preservar forma de chefe; coroa e água só se presentes na arte de origem |
| `o_cantor_de_pedra.png` | O Cantor de Pedra | criatura/rocha segundo sprite, marcas sonoras sem texto |
| `colosso_ancestral.png` | Colosso Ancestral | forma e paleta do recurso; pode parecer maior que elite |
| `ysbra_a_wyrm_branca.png` | Ysbra, a Wyrm Branca | rosto frontal da Wyrm existente; gelo/brasa apenas luz ambiente sutil |

## NPCs importantes — retratos para falas de história

Retratar as **pessoas existentes em `Vilas.gd`**; selecionar a arte mais próxima em `Moradores.LISTA`/`art/npcs_generated/` e manter esse arquétipo reconhecível. Não substituir os sprites. Se o sistema do jogo usa os nomes funcionais como nome na caixa, o arquivo pode seguir ID do diálogo.

- `mestra_do_cais.png` — `selane_mestra`, mulher adulta no cais.
- `cartografo.png` — `marcos_cartografo`, profissional com mapa/caneta, adulto.
- `carroceira.png` — `marcos_carroceira`, viajante adulta.
- `lanterneira.png` — `corvan_lanterneira`, adulta com lanterna.
- `mae_do_garoto.png` — `corvan_mae`, mulher adulta.
- `garoto_da_carroca.png` — `corvan_garoto`, menino, manter aparência infantil.
- `comandante_rubra.png` — comandante do forte; usar arte de guarda feminina adulta.
- `recruta_rubra.png` — jovem guarda/mensageiro; aparência baseada no sprite de guarda existente.
- `herborista.png` — `pomar_alto_2`, adulta com sinais discretos de trabalho botânico.
- `menina_do_pomar.png` — `pomar_alto_3`, criança, não envelhecer.
- `zeladora_das_termas.png` — `aguas_bruma_1`, trabalhadora adulta.
- `vidreiro.png` — `lago_de_vidro_1`, artesão adulto.
- `polidora_de_lentes.png` — `lago_de_vidro_2`, artesã adulta.

## Prompt base para cada imagem

> Use case: stylized-concept. Asset type: retrato de rosto/ombros para diálogo e menu de RPG tático. Input image: arte original do projeto do personagem indicado; use-a como referência de identidade, não copie outro personagem. Primary request: produzir um retrato original limpo, legível em tamanho pequeno, cabeça e ombros, expressão coerente com a ficha, preservar todos os traços identificadores visíveis. Composition: rosto centrado, leve ângulo três quartos, sem cortar queixo/topo, fundo simples de baixa distração. Style: casar com as artes já entregues do projeto; manter uma única direção visual em toda a coleção. Output: PNG 512×512, sem texto, sem lettering, sem moldura, sem logo, sem watermark. Avoid: redesign, roupa/arma nova, mudança de idade/gênero/etnia, alteração de cabelo, redesign humanoide de monstro, mosaico/contact sheet, múltiplas cabeças, mãos cobrindo o rosto, fundo detalhado que prejudique a UI.

Os retratos derivados estão em `art/portraits/umbraluna/herois/`, `viloes/` e `npcs/`; as folhas de prévia estão na raiz da pasta e o `manifest.json` lista nome, tipo, caminho e resolução. São prontos para integração como bustos pixel art. Se uma versão pintada/ilustrada for desejada depois, use o briefing acima como direção, mantendo os sprites originais como referência e sem sobrescrevê-los.

---

# 5. Prompt para Claude

Você está trabalhando no projeto existente:
`C:\Users\Jennifer\Documents\Codex - Project\RPG do Niwa\Cronicas de Aurethis - Godot`

## Leia estes documentos antes de editar

1. `UMBRALUNA_BIBLIA_CAMPANHA.md` — trama, capítulos de 40 h, NPCs, chefes, finais e cinco side quests (+5 h).
2. `UMBRALUNA_DIALOGOS_COMPLETOS.md` — cenas, linhas de diálogo, estados, IDs propostos e falas de retorno.
3. `PROMPTS_RETRATOS_UMBRALUNA.md` — direção de arte e briefing dos retratos.
4. `DOSSIE_ELENCO_HEROIS_VILOES_NPCS.md` — elenco real e fontes do projeto.

## Objetivo

Integrar a campanha **Umbraluna: A Outra Margem** ao RPG tático existente, começando pela cena cinematográfica de abertura e seguindo pelo prólogo, capítulos, diálogos, missões secundárias, retratos e finais. Não entregue apenas um plano: faça a implementação concreta no projeto e deixe as mudanças salvas.

## Restrições de identidade e continuidade

- Existem exatamente **16 heróis jogáveis já definidos**. Preserve nomes, fichas, classes, armas, elementos, habilidades, progressão, sprites e IDs. Não crie, substitua, funda nem renomeie herói.
- Use os dez chefes existentes e suas fichas/mecânicas: Grahl, Kaelor, Colosso Elite, Vhorn, Boca da Enseada, Mãe-Esporo Antiga, Coroa Afogada, Cantor de Pedra, Colosso Ancestral e Ysbra. Não transforme monstros em humanos nem troque recursos de combate.
- Use os NPCs, regiões, cidades e sprites já cadastrados. Mapeie cada cena para os IDs reais em `MundoMapa.gd`, `Vilas.gd` e recursos de combate. Se um nome do documento for de rascunho antigo ou não existir no build, não crie uma vila paralela: substitua pelo lugar existente mais coerente e registre a adaptação.
- A narrativa inicial de seis regiões é rascunho antigo. O mundo ativo é o mapa atual do projeto. Não copie nomes de locais antigos como se já estivessem implementados.
- Os arcos e falas de Umbraluna são conteúdo novo proposto, pois a campanha e antagonistas estavam marcados `[A DEFINIR]`. Não afirme que já eram canon aprovado.

## Passos de implementação

1. Faça uma inspeção breve das cenas de início, ciclo de mapa/combate, save, `scripts/npc/Falas.gd`, `scripts/npc/Vilas.gd`, `scripts/ui/CharacterPortrait.gd`, menus de status, assets e fluxo de cenas. Reaproveite os padrões atuais; evite reescrever sistemas que já funcionam.
2. Implemente uma abertura cinematográfica de 4–6 minutos com planos/legendas/áudio visual ou animações usando recursos existentes quando possível. Deve ser pulável, legível sem áudio, apresentar título e devolver controle ao tutorial tático do Porto das Velas.
3. Adicione diálogos por evento com IDs estáveis, preservando conversas e NPCs preexistentes. Cada balão mantém o nome do falante e o retrato correto. Fala de chefe deve aceitar retrato de criatura ou fallback apropriado.
4. Implemente progressão persistente para capítulos, escolhas de side quest e finais. Save antiga deve continuar carregável com campanha não iniciada. Use mecanismo existente se houver; caso contrário, modele estados serializados pequenos no padrão do projeto.
5. Integre 8 capítulos principais e 5 side quests ao ciclo atual. O tempo-alvo 40+5 h é de jogo completo, não duração de texto. Não crie regiões sem mapa ou arte. Não prometa conteúdo de gameplay que não esteja implementado.
6. Dê reatividade de diálogo nas vilas após capítulos e side quests; limitar repetições conforme o documento. Preservar falas cotidianas que ensinam travessia e história local.
7. Os **40 retratos HD** estão em `art/portraits/umbraluna_hd/` (16 heróis, 11 antagonistas incluindo a silhueta simbólica do Primeiro Cartógrafo, e 13 NPCs), com originais preservados em `art/portraits/umbraluna/`. A seleção do status já prioriza os arquivos HD em `scripts/tactics3d/SpriteFactory.gd`; a caixa de diálogo já resolve retratos por nome e aceita `retrato` explícito em `scripts/npc/CaixaDeDialogo.gd`. Confira `manifest_hd.json` e as prévias. Preserve esses caminhos e não duplique nem substitua as artes. As imagens são pixel art ampliadas com recorte transparente, sem redesenhar identidades. O Cartógrafo permanece uma silhueta simbólica. Se a campanha introduzir outros falantes, use o campo `retrato` ou acrescente aliases ao resolvedor.
8. Apresente os três finais como escolhas após a sequência final. Reações das vilas e texto devem refletir o final escolhido. Se uma consequência exigir sistema inexistente e não puder ser implementada de forma segura, mantenha a escolha narrativa explícita e registre a limitação.
9. Atualize documentação de conteúdo/IDs para refletir o que entrou e o que ficou pendente. Não altere a bíblia para ocultar lacunas.

## Critérios de conclusão

- Jogo continua carregando e o fluxo inicial abre a cena Umbraluna, que pode ser pulada.
- Nenhum herói, recurso de inimigo, mapa ou sprite original foi removido/substituído.
- Diálogos do prólogo, história, chefes, missões e finais estão conectados a estados e eventos do jogo; sem caixas vazias nem IDs órfãos.
- Retornos de NPC variam após os estados documentados; escolhas persistem após save/load.
- Retratos disponíveis aparecem no painel de conversa e status com enquadramento legível; faltantes são listados por nome.
- No relatório final, forneça arquivos alterados, cenas/eventos conectados, recursos de retrato criados, limitações e o que não está integrado. Não diga “40 horas implementadas” só porque existe um roteiro: distinga roteiro integrado de duração comprovada.
- Não adicione nem execute testes automatizados sem solicitação explícita. Não apague assets antigos; crie novos arquivos versionados.
