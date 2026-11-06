# Dossiê do elenco encontrado no projeto Godot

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


