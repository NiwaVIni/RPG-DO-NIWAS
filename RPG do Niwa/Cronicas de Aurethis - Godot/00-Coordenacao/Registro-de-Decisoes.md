# Registro de Decisões

Decisões fechadas do projeto, uma por entrada. **Decisão fechada não se altera
nem se questiona sem confirmação explícita do cliente.**

Estado: `FECHADA` · `ABERTA` (aguarda o cliente) · `SUPERADA` (substituída por
outra, com o ponteiro para ela).

Molde para entradas novas: [Template-Decisao.md](../99-Templates/Template-Decisao.md).

---

## ADR-001 — A engine é Godot, e o RPG Maker sai do projeto
**Estado:** FECHADA · 11/09/2026

O projeto nasceu como um GDD para RPG Maker MZ e migrou para **Godot 4.7.2**.
Em 11/09/2026 o cliente determinou que o RPG Maker não faz mais parte do
projeto. Os dois documentos daquela fase — `GDD_Projeto_RPG.md` e
`Sistemas_Detalhados_e_Conteudo.md` — foram removidos. Continuam recuperáveis no
histórico do git. A parte que sobreviveu por não depender de engine é a
narrativa, resgatada em [Narrativa Inicial](../01-Planejamento/Narrativa-Inicial.md).

**Consequência:** nenhum documento novo deve citar RPG Maker, VisuStella,
notetag ou plugin de MZ.

---

## ADR-002 — A referência visual é Arc the Lad III, e é a única
**Estado:** FECHADA

Referência de escala, ritmo e leitura: **Arc the Lad III (PS1)**. Não se usa
mais Final Fantasy Resonance nem The Adventures of Elliot. **Proporção, escala e
ritmo podem ser estudados; forma, nome, pose, sprite, ícone, retrato e
composição, não.** Nenhum asset de Arc the Lad III, Chrono Cross ou Final
Fantasy entra no projeto.

**Consequência:** o jogo pode ser publicado. Tudo original.

### Emenda de 12/09/2026 — a régua para NOMES vindos de fonte externa

**Estado:** FECHADA · aprovada pelo cliente · **aplicada no código**

A regra acima dizia, sobre nome, apenas "nenhum asset de Final Fantasy entra".
Lida ao pé da letra ela reprova *Ifrit*, *Titã* e *Ciclope* — que são de mil
anos antes da Square — e, por ser larga demais, tende a ser ignorada em bloco
quando incomoda. Régua que ninguém aplica não protege nada.

A régua útil é a que separa por ORIGEM, e não por onde a pessoa viu o nome
primeiro:

> **Folclore, mitologia e domínio público: pode. Invenção da empresa: não.**

O caso que a fixou foi o Invocador (Lucca). Das dezesseis invocações, treze são
folclore — Ifrit, Shiva, Titã, Golem, Carbúnculo, Bahamut, Odin, Leviatã,
Salamandra, Sylph, Fada, Lich e Ciclope — e **três eram invenção da Square**.
Essas três trocaram:

| era | virou | por quê |
|---|---|---|
| Moogle | **Duende** | o pequeno que ajuda a casa, folclore ibérico |
| Ramuh | **Perun** | deus eslavo do trovão, velho e de cajado |
| Zodiark | **Aion** | divindade greco-romana do tempo sem fim, desenhada dentro da roda do zodíaco |

Nenhum número mudou: quem trocou de nome não trocou de papel, custo, poder,
área nem condição. Os ids internos acompanharam (`lucca_chamado_duende`,
`lucca_chamado_perun`); o Aion mora no id antigo `lucca_indice_remissivo`.

**O que continua valendo sem emenda:** forma, pose, sprite, ícone, retrato e
composição não se copiam de ninguém. A emenda é sobre NOME, e só.

O critério está escrito também em `NodeCatalog.gd`, junto do bloco das
invocações, para quem for buscar nomes em fonte externa da próxima vez não ter
de achar esta ADR primeiro.

---

## ADR-003 — O elenco é fixo: 16 heróis com identidade única
**Estado:** FECHADA

| # | Nome | Categoria | Especialidade |
|---|---|---|---|
| 1 | Alan | DPS Ranged | Machinista |
| 2 | Bill | Healer | Sage — proteção, pouca cura |
| 3 | Bradesko | DPS Mágico | Aritmético |
| 4 | Gabideus | Tank | Marauder — tank de retaliação |
| 5 | Juka | DPS Ranged | Ranger |
| 6 | Kobbin | DPS Ranged | Orador |
| 7 | Léo | Tank | Paladino — tank muralha |
| 8 | Lu | DPS Físico | Ladino |
| 9 | Lucca | DPS Mágico | Invocador |
| 10 | MV | DPS Físico | Cavaleiro Sagrado |
| 11 | Niwa | DPS Físico | Samurai |
| 12 | Reger | Healer | White Mage — cura massiva |
| 13 | Ronin | DPS Físico | Lancer |
| 14 | Thauan | Suporte | Bardo — só buffs e debuffs (era Healer; ADR-021) |
| 15 | Tico | DPS Físico | Monge |
| 16 | Mirim | Alquimista | Alquimista — itens e arremesso, não cura (ADR-018; era Vicent · Tank · Dark Knight) |

**Nenhuma repetição entre os 16:** arma, adereço, assinatura e traço são únicos
por pessoa, e existe teste que cobra isso.

**Nomes existentes ficam como estão.** `Hanz` e `Mirin` são nomes antigos e não
voltam. No código, a tabela viva e correta é `NodeCatalog.CLASSE_DO_GRID` mais
`CATEGORIA_DO_GRID`.

---

## ADR-004 — Progressão por grid individual, sem builds
**Estado:** FECHADA · **aplicada no código em 13/09/2026**, reafirmada pelo cliente

> 13/09/2026: saíram do jogo os dois slots por herói, a escolha de build e a de
> trilha (tela de preparação, acampamento, rede, troca em campo e save). Cada
> herói tem **uma rede**. O save passou à versão 8: save antigo fica com a rede
> do slot que estava ativo. A tela antes da batalha mostra só quem vai.

- Grid de progressão **individual por herói**, isolado dos demais, na mecânica
  de nós adjacentes do Sphere Grid / License Board.
- **Não existe sistema de builds.** A identidade é do próprio herói; não se cria
  slot nem papel alternativo.
- Tipos de nó: atributo (incremento permanente), habilidade ativa, passiva e nó
  marco (evolução importante).
- Progressão majoritariamente linear, **25 a 35 nós por herói**. O que está
  implementado hoje são 32 nós em anéis, dentro dessa faixa.
- É um **grafo de nós com pré-requisitos**; o tabuleiro visual é só camada de UI.
- Toda habilidade diz claramente se é `ATIVA` ou `PASSIVA` e explica o efeito
  para quem nunca jogou. O recurso mágico chama-se **Ânima**.

---

## ADR-005 — Troca em batalha não custa o turno
**Estado:** FECHADA · **em conflito com o código — ver Pendência A**

O jogador troca personagens no meio da batalha. A lógica existente se mantém,
com **uma única mudança: quem entra em campo NÃO perde o turno.** Quem entra
ocupa a mesma casa e respeita o slot de quem saiu. A troca não cura, não limpa
recarga e não reconfigura a rede de habilidades no meio da luta.

---

## ADR-006 — O layout e a grade de batalha não se alteram
**Estado:** FECHADA

O grid e o layout de batalha atuais foram medidos no vídeo de referência e estão
aprovados. Não se mexe neles sem pedido explícito.

---

## ADR-007 — Direção de sprite: canvas, proporção e acabamento
**Estado:** FECHADA

- Proporção SD/chibi: corpo de ~2 a 2,5 cabeças, ~105–115 px de altura em pé.
- **A arma não define a escala do corpo.**
- Canvas-base de `128×160 px` por pose.
- Sombreamento chapado (cel-shading simples), contorno escuro limpo e
  consistente, paleta limitada e contrastada, sombra oval pequena na cena.
- **Todo sprite novo segue o mesmo canvas, paleta, contorno e sombreamento dos
  sprites já existentes.**
- Nove estados principais no conjunto ativo; as folhas expandidas organizam até
  13 poses. Mudar o formato obriga a adaptar importador e animação.
- Arte importada se **pole e integra** — não se transforma os heróis em modelos
  3D modernos.

---

## ADR-008 — Mapa-múndi: quatro macrobiomas com bloqueio visível
**Estado:** FECHADA · **implementada em 16/09/2026 pela ADR-020** (os quatro macrobiomas são as pinturas do Codex)

Quatro biomas: **Floresta, Deserto, Planície e Montanha Nevada**. Cada um com
silhueta de terreno distinta, reconhecível de longe. A passagem entre eles é
bloqueada por elemento visual concreto (ponte quebrada, portão, barreira de
gelo). Destino bloqueado **continua visível na interface, com o motivo do
bloqueio**. **A lógica de desbloqueio é definida pelo cliente, não pela IA.**

---

## ADR-009 — Atributos são fixos; não se inventa atributo novo
**Estado:** FECHADA

O mapeamento é fixo: Força→ATK, Defesa→DEF, Magia→MAG/MAT, Resistência→RES/MDF.
Condição, nó ou arma que precise de um atributo novo é pergunta para o cliente,
não decisão da IA.

---

## ADR-010 — Prova antes de afirmação
**Estado:** FECHADA

Nenhuma entrega vale sem prova visual ou numérica. Um teste só conta depois de
**reprovar com o conserto desfeito**. Suíte verde não prova tela certa: já houve
onze personagens completos que não apareciam em lugar nenhum, e uma prova de
layout que aprovava telas vazias. Ver
[Definition of Done](../05-Checklists/Definition-of-Done.md).

---

## ADR-011 — A câmera não gira; quem vira é o personagem
**Estado:** FECHADA · 11/09/2026 · **aplicada no código**

O tabuleiro girava um quarto de volta por toque em Q/E, o golpe virava a câmera
para o eixo perpendicular ao ataque, e depois de alguns segundos parado a câmera
entrava num passeio que dava uma volta completa a cada 78 segundos. **As três
saíram.** A câmera fica numa quina só, `YAW_INICIAL`, com a grade retilínea na
tela.

**Por quê:** o giro era recurso nosso, não da referência. A nota antiga no
código observava que Arc the Lad III "não gira a câmera de jeito nenhum" e
tratava isso como defeito da época, a ser corrigido por nós. O cliente decidiu o
oposto: a falta era a leitura.

**O que isso proíbe:** nenhum caminho de jogo pode escrever no ângulo da câmera.
Nem tecla, nem enquadramento de golpe, nem animação ociosa.

**O que continua:** `girar_conferencia` é da ferramenta de captura, que precisa
fotografar as três vistas de um sprite. Nenhum caminho de jogo chega nela.
`quartos_do_jogador()` vale zero durante o jogo inteiro, e é isso que faz
`UnitSprite3D.vista_para` desenhar direto do `facing` — **o desenho muda quando a
pessoa vira, e só então.**

**Como se verifica:** `TacticsTests`, bloco "a camera NAO gira: quem vira e o
personagem". Ele lê o FONTE, porque nenhuma chamada consegue provar que uma
função NÃO faz uma coisa, e cobra as três rotações pelo nome mais a dica na tela.

---

## ADR-012 — A tabela dos 16 manda sobre a regra de nomes originais
**Estado:** FECHADA · 11/09/2026 · **encerra a antiga Pendência E**

A regra de nomes de classe originais e a tabela da ADR-003 se contradiziam: a
tabela usa Sage, Ranger, White Mage, Dark Knight, Paladino, Lancer, Samurai,
Monge, Ladino e Invocador. Perguntado, o cliente respondeu: **a tabela manda,
mantém tudo.**

**Consequência:** os rótulos de especialidade ficam como estão, no código e na
documentação. A regra de originalidade continua valendo para **nome de
habilidade** — e é por isso que a Pendência G (o kit do Bill copiado do Sage de
Final Fantasy XIV) continua aberta, e não foi encerrada junto com esta.

---

## ADR-013 — O corpo é da pessoa: os dezesseis perfis
**Estado:** FECHADA · 11/09/2026 · **aplicada no código** · encerra a Pendência B

A curva de atributos, a mobilidade, o alcance e a paleta saíam da **build** que
o jogador pendurava em cada herói. Agora saem de `Identidades.PERFIL`, uma
entrada por pessoa, derivada da especialidade da ADR-003.

**Por quê:** a ADR-004 já dizia "não existe sistema de builds; cada herói tem
identidade fixa". Um Paladino Muralha configurável como Lâmina não é um Paladino
Muralha — é um boneco com um menu em cima.

**Como isso não virou um rebalanceamento às cegas:** cada perfil foi ancorado na
build que a categoria já usava, e **nenhum valor sai do envelope das oito builds
medidas**. O que mudou foi quem recebe cada número, não a faixa de números.
Medido: com o perfil ligado, a taxa de vitória da simulação de 120 batalhas foi
de 95,8% para 93,3% e a duração de 34,9 para 35,2 turnos. Um empurrãozinho para
mais difícil, e nada perto de uma troca de jogo.

**O que sobrou da build é a ÂNCORA**, que é da pessoa e não se escolhe: ela
fornece a tabela de resistência elemental e a habilidade extra — conteúdo
escrito e testado, que inventar do zero seria trocar medição por palpite. Oito
âncoras para dezesseis pessoas significa que elas andam em pares, escolhidos:
Kobbin e Thauan dividem `cantico` porque os dois lutam com som.

**O que isso proíbe:** nenhum caminho pode fazer a curva de um herói depender de
algo que o jogador escolhe. A tela de trocar build, o botão e o atalho `B` foram
removidos junto — uma tela que promete decidir a curva e não decide nada é pior
que tela nenhuma.

**Como se verifica:** `TacticsTests`, blocos "a pessoa é quem manda, não a build"
e "o corpo é da pessoa: os dezesseis perfis". O segundo lê o envelope do próprio
`BuildLibrary`, então ele acompanha se alguém ajustar uma build amanhã.

---

## ADR-014 — O Sage é uma classe mágica, e as lâminas disparam
**Estado:** FECHADA · 11/09/2026 · **aplicada no código**

Correção do cliente sobre o perfil do Bill. Ele tinha saído como "o curandeiro
que aguenta" — corpo duro, guarda alta, alcance 1. Está errado pela classe: **o
Sage é uma classe mágica, e as lâminas que flutuam ao lado dele disparam.** O
dano dele é arcano e vem de longe.

**Consequência no perfil:** segundo maior arcano do elenco (1,30, atrás só do
Bradesko), alcance 2, e corpo de mago — vida 0,85 e guarda 0,80. O que sobra da
leitura de proteção é a resistência mágica no teto (1,25) e a ânima quase no
teto: ele aguenta MAGIA e sustenta anteparo, não aguenta pancada.

---

## ADR-015 — Os elementos saem do jogo, menos nas invocações do Lucca
**Estado:** FECHADA · 11/09/2026 · **aplicada no código**

Nenhum herói e nenhum monstro tem resistência elemental. A **única exceção que o
cliente manteve são as invocações do Lucca**, que continuam podendo ter
elemento.

**O que saiu:** `Elements.POR_BUILD` (a resistência dos heróis), `POR_FAMILIA`
(a do bestiário) e as duas funções que as serviam. `UnitFactory` parou de
preencher `resistencias` nos dois lados. `BalancoTests` parou de cobrar que toda
família tenha tabela elemental — cobrar uma promessa que o jogo não faz mais
manteria verde uma mentira.

**O que FICA de pé, e é de propósito:** o dicionário `resistencias` na unidade,
`resistencia_a()`, os sete elementos e o caminho de dano elemental em
`TacticalCombat`. A máquina inteira continua funcionando e continua testada —
ela só não é alimentada por ninguém por padrão. É assim que a exceção do Lucca
pode existir sem um sistema paralelo: quando a invocação dele tiver elemento,
basta preencher o dicionário dela.

**O campo `elemento` das habilidades também fica.** Sem resistência ele não
decide mais número nenhum; decide o FX e a cor, que é o que faz uma invocação de
gelo parecer de gelo.

**Medido:** tirar as resistências levou a simulação de 120 batalhas de 93,3%
para **85,0%** de vitória do grupo, com a duração praticamente igual (35,2 para
34,5 turnos). Ou seja: o elenco ganhava mais com as tabelas do que o bestiário —
e a remoção anda de volta na direção da dificuldade antiga.

**Como se verifica:** `TacticsTests`, bloco "resistencia elemental muda o dano".
Ele preenche o dicionário à mão e continua cobrando a conta — é o teste que
guarda a exceção do Lucca.

## ADR-016 — Herói e morador só com arte desenhada; a arma muda só na ficha
**Estado:** FECHADA · 13/09/2026 · **aplicada no código**

O cliente mandou uma imagem dos bonecos gerados por código e pediu que **todo
sprite de herói e de NPC seja o desenhado**, com os gerados eliminados. A
consequência foi perguntada com todas as letras — "a troca de arma deixa de
aparecer no boneco" — e a resposta foi **"Sim, a arma só muda na ficha"**.

**O que isso revoga:** a regra antiga escrita em `ArteImportada.textura`, pela
qual equipar uma arma que não fosse a de identidade derrubava a arte desenhada
e punha o boneco gerado no lugar, "para a tela não mentir sobre o que a pessoa
segura". A decisão nova aceita a divergência: o desenho mostra a arma de
identidade, e a arma equipada aparece na ficha e nos números.

**O que saiu:** do `SpriteFactory`, o gerador inteiro de gente (`_pessoa`,
`_busto`, `_arma`, `_adereco`, `_adereco_retrato`, `PALETAS` de gente,
`INCLINACAO_ARMA`, `SEM_ARMA`), junto com `CharacterModel3D` e as ferramentas
`FolhaModelos`, `FolhaArmas` e `FolhaAdereco`. Saíram também os adereços que
tinham entrado em 12/09 para o Léo paladino, a Niwa samurai, o Tico monge e o
Vicent cavaleiro sombrio (aro de juramento, katana, tranças, chapéu de palha,
gorjal). **O gerador de BICHO continua.**

**O que fica de pé:** `ArteImportada.PERFIL_INVERTIDO` (direção por célula),
`ARMA_DESENHADA` e `DIVERGENCIA_ACEITA`, que continuam cobrando que a arma de
IDENTIDADE da ficha bata com a arma desenhada na folha.

**Moradores:** os 20 desenhados substituíram a lista antiga, reconhecidos por
`palette_key`, com três quadros de caminhada por direção.

**Consequência a vigiar:** herói sem folha agora não tem desenho nenhum —
`sprite()` e `retrato()` dão `push_error` e devolvem nada. Todo herói novo
precisa chegar com arte.

## ADR-017 — O Vicent sai do projeto; um herói novo entra no lugar
**Estado:** FECHADA · 13/09/2026 · **aplicada; a vaga foi preenchida pelo Mirim (ADR-018)**

O cliente autorizou a exclusão do Vicent e está providenciando um herói novo
para a vaga, que ele envia quando estiver pronto. A remoção foi feita pelo
Codex às 10:39:13: os 18 arquivos `art/importado/vicent_final_*` e o Vicent em
`Identidades`, `ArteImportada` (mapa de arquétipos, tabela de direção por
célula) e `TacticsTests` (pino da direção).

**O que isso contraria por enquanto:** a ADR-003 fixa o elenco em 16. Até o
herói novo chegar o elenco tem 15, e isso é esperado, não defeito.

**O que ainda cita o Vicent e fica de pé até a vaga ser preenchida:** a roda
dele em `NodeCatalog` (da sessão das classes), o efeito dele em `BattleFX`, a
constante `MARE` do traço em `TacticalUnit` e a migração de save em
`PartyLoadout`. Refazer ou retirar esses pedaços é decisão que espera o herói
novo — ninguém mexe antes.

**Como proceder quando ele chegar:** folha no mesmo padrão (128×160, pé em 152,
alfa binário), direção conferida pela CAMINHADA e não pelo rosto, e as seis
suítes e a `FolhaFacing` antes de afirmar que entrou.

## ADR-018 — O Mirim, Alquimista, ocupa a vaga do Vicent
**Estado:** FECHADA · 13/09/2026 · aplicada · **alterada em 23/09/2026 pela ADR-024**

> **23/09/2026 — a regra "só o Reger cura" deixou de valer para ITEM.** O
> cliente decidiu que pode haver item que cura HP; ver ADR-024, no fim deste
> arquivo. Nada do que está escrito abaixo foi apagado: o kit do Mirim e a
> escolha de 13/09 continuam valendo como estão, e o que mudou é só o que a
> ADR-024 diz.

Decisão do cliente: o Mirim substitui o Vicent de vez, e o elenco volta a 16. As
folhas vieram do Codex (`art/herois_movimento_aprovacao/02-mirim/`, instruções em
`CLAUDE_MIRIM_ALQUIMISTA.md`). A classe de referência é o Chemist de Final Fantasy
Tactics — suporte por item e arremesso. Nada do kit Dark Knight do Vicent volta.

**O que o cliente escolheu (13/09/2026, perguntado pela sessão das classes):**
1. **Sem cura.** O Mirim fica com a metade da classe que não cura — éter devolve
   MP, antídoto e remédio limpam condição, frascos arremessados. A regra "só o
   Reger cura" continua fechada.
2. **Custo em MP**, como os outros heróis. Não se cria inventário novo.
3. **O ataque básico é arremessar frascos, "sem nenhum efeito adicional, somente
   dano bruto".** A pistola desenhada na folha não entra no kit.

**Como ficou:**
- `Identidades`: arma de identidade `frascos` (Frascos de Arremesso), adereço
  `cinto_de_frascos`, traço `ARREMESSO` — Braço de Boticário, itens da bolsa do
  grupo alcançam 2 casas a mais —, assinatura Antídoto (limpa condições, não
  devolve vida nem MP). Perfil de suporte frágil, âncora `vanguarda`.
- `NodeCatalog` (sessão das classes): classe "Alquimista", categoria própria
  **Alquimista** (era Healer; o cliente corrigiu em 14/09/2026: "Mirim é um
  alquimista, não Healer"), roda com Éter, Remédio, Água Benta, Éter Concentrado
  e Quintessência (id `mirim_elixir`; o nome "Elixir" saiu no polimento de nomes
  originais pedido pelo cliente).
- Arte: `tools/recorta_mirim.py` tira o xadrez pintado e recorta as seis folhas;
  `ArteImportada.FOLHA_COMPLETA` liga cada pose a um quadro desenhado por vista,
  para batalha e exploração (as duas usam `UnitSprite3D`).
- Save: versão 7. Save antigo com o Vicent em campo recebe o Mirim na mesma
  posição; sem o Vicent, o Mirim entra no banco. Arma do Vicent volta ao baú;
  progresso e equipamento dos outros quinze ficam intactos.

**O que isso muda na ADR-003:** a linha 16 era "Vicent · Tank · Dark Knight". Com
o Alquimista a vaga ganha categoria própria (**Alquimista**), e o elenco fica
com **dois tanques** (Léo e Gabideus) e **três Healer** (Bill, Reger e Thauan),
dos quais só o Reger cura.

**Limitação conhecida:** a IA não usa habilidade de apoio mirando aliado à
distância; numa batalha automática o Mirim só arremessa frasco.

**Correção no mesmo dia:** a caminhada do Mirim foi ligada com o ciclo ímpar
tocando a folha de trás para frente (o mesmo pé pisava duas vezes). A sessão de
animações trocou para um passo por casa, o mesmo da caminhada desenhada dos
outros catorze, com teste que reprova o vai-e-volta.

---

## ADR-019 — Andar livre na área azul; troca e Muralha contam pela casa de origem
**Estado:** FECHADA · aprovada pelo cliente em 13/09/2026 · **aplicada no código**

- O herói da vez anda pelas setas, casa a casa, **só dentro da área azul do
  começo do turno** (ela não cresce ao andar), quantas vezes quiser, até agir,
  usar item ou aguardar. Sem cursor de destino. Enter ou Esc abre o menu; no
  menu, Esc volta a andar.
- **Troca:** quem andou não troca, **a não ser que termine o movimento na casa
  de origem do turno** — aí a troca reabre.
- **Muralha:** voltar à casa de origem conta como parado. O que vale é **onde
  termina**, não o caminho.
- A IA inimiga continua escolhendo um destino só.

---
## ADR-020 — O mapa do mundo é o do Codex; cada região abre no castelo anterior

**Data:** 16/09/2026 · **Decidido por:** cliente · **Resolve:** Pendência D

O mapa-múndi que o jogo mostrava (um grafo de 12 pontos com Selane, Ravena,
Kernvalt...) foi recusado: o mapa tem de ser o que o Codex pintou em
`art/world_maps_conceitos/v1`.

- **Geografia:** as 4 pinturas são os 4 macrobiomas, na ordem da campanha:
  Costa de Valeclaro → Escarpas de Âmbar → Coroa dos Fiordes → Caldeiras do
  Véu Rubro. Cada uma tem 4 vilas e um castelo; há 5 dungeons. Os nomes são os
  do Codex, e os antigos saíram do jogo (lugares, batalhas e falas).
- **Trava:** cada macrobioma abre quando o castelo do anterior cai (vencer o
  campo `patio`, `salao` ou `geleira`). A barca continua abrindo o Observatório
  das Marés Afogadas a partir do Porto das Velas.
- **Batalhas:** os 20 campos que já existiam foram distribuídos pelos lugares
  pelo que cada um é. Fiordes e Véu Rubro ficaram com poucas batalhas até
  existirem campos novos.
- **Vilas por onde se anda:** as 16. As 5 que já tinham mapa foram religadas
  (Porto das Velas, Campina do Sol, Passo das Caravanas, Veio de Ferro,
  Sentinela Rubra) e as outras 11 foram feitas em 16/09/2026, cada uma com uma
  sala, moradores e falas, e com paleta do seu clima (`vila_deserto`,
  `vila_neve`, `vila_cinza`).
- **Tela:** `MundoScreen` desenha a pintura do macrobioma com os lugares
  marcados; Q e E folheiam as quatro; região fechada aparece escurecida com o
  castelo que falta vencer.

Cobrado em `CenariosTests._teste_mundo_do_codex`, verificado por reversão.

---

## ADR-021 — Habilidades fazem o que fazem na classe do Final Fantasy, sem cura fora do Reger

**Data:** 16–17/09/2026 · **Decidido por:** cliente

- **Efeito:** cada habilidade faz exatamente o que faz na classe de referência
  do Final Fantasy (XIV; Tactics quando a classe só existe lá).
- **Nomes:** continuam próprios. A ADR-002 se mantém, e o cliente confirmou isso
  explicitamente.
- **Quantidade:** 5 habilidades por herói, as mais marcantes da classe. As
  exceções aprovadas são o Lucca, com as 16 invocações, e o Bill, que fecha em 5
  com o fim do anel 7.
- **Cura:** "só o Reger cura" continua (confirmado ao Diretor em 16/09/2026),
  e a ADR-018 também: o Mirim não cura. Onde a classe do FF cura (Léo, Bill,
  Mirim, Lucca, Gabideus), a habilidade ganhou outro efeito. `enche_vida` existe
  só na Graça Plena do Reger.
- **Thauan:** categoria **Suporte** (era Healer).
- **Aritmético (Bradesko):** as habilidades acertam aliados também
  (`fogo_amigo`), como no FF Tactics.
- **Lich (Lucca):** tira uma fração da vida (`resolver_fracao`).

Aplicado pela sessão HERÓIS GIRD em 17/09/2026 e verificado por reversão.

---

# Pendências — aguardam decisão do cliente

Estas **não são decisões**. São contradições encontradas entre o que foi fechado
e o que está no código, registradas em 11/09/2026 sem que nada fosse alterado.

## ADR-022 — A animação de uma habilidade sai do kit, e não de uma lista escrita

**Data:** 17/09/2026 · **Decidido por:** cliente ("vamos ir pelo caminho dessas
animações pendentes"), desenho executado pela Direção.

**O defeito que criou esta decisão.** As 109 folhas de animação eram desenhadas a
partir de `CLAUDE_ANIMACOES_HABILIDADES.md`, uma lista escrita à mão. Quando a
ADR-021 refez os kits pela fonte do Final Fantasy, a lista não foi junto: vinte
folhas passaram a contar outra história — a "Varredura Baixa" da Lu virou
"Punhal Arremessado" de 2 a 4 casas, o "Laço de Puxada" do Gabideus virou
bênção em aliado, o "Estocada de Freio" do Léo virou magia — e **nenhuma suíte
reprovou**, porque a única conferência comparava a folha com a mesma lista
velha. Quem achou foi uma auditoria à mão.

- **Fonte única:** o kit de verdade é a engine. `tools/DespejaKit.tscn` despeja
  `NodeCatalog` (rodas) e `Identidades` (assinaturas) em
  `tools/kit_das_habilidades.json`, e `tools/gera_animacoes_habilidades.py` lê
  dali. Não existe mais lista de remendo nem lista de exceção no gerador.
- **A lista escrita vira impressão:** `--lista` reescreve a seção de habilidades
  de `CLAUDE_ANIMACOES_HABILIDADES.md` pelo kit, preservando a prosa escrita por
  gente. A linha de dados não se escreve mais à mão.
- **A regra de família mora no jogo:** `AnimacoesHabilidade.familia_de_desenho` e
  `area_de_desenho`. Ferramenta e suíte perguntam à mesma função.
- **O teste cobra sozinho:** `AnimacoesTests` compara nome, família, alvo, área e
  alcance de cada folha com a habilidade viva, nos dois sentidos (nenhuma
  habilidade sem folha, nenhuma folha sobrando). Verificado por reversão em
  seis desfazimentos, inclusive o que importa: mudar o kit e deixar a folha
  para trás reprova.
- **Arte nunca se apaga:** o que sai do jogo vai para
  `art/animacoes_habilidades_arquivo_20260917/` com o `manifesto_antes.json`.
- **A regra do cliente continua de pé:** só o Reger cura, e a arte de cura só
  aparece em quem cura de verdade — cobrado nos dois sentidos.
- **18/09/2026 — o bestiário entrou** (cliente, confirmado direto com a Direção):
  a assinatura de toda ficha de papel `chefe` e as três magias de papel ganham
  folha desenhada, 13 hoje. Quem entra é decidido pelo PAPEL da ficha, em
  `AnimacoesHabilidade.donos_com_folha` — a mesma lista para a ferramenta e para
  a suíte; chefe novo reprova até ter folha. Bicho não tem arma: o golpe físico
  sai do corpo (boca, punho de pedra, gancho, ferrão, tremor). A cura do bicho
  sobe como cura, mas em verde-oliva apagado, para o jogador não confundir com a
  luz do Reger. Golpe repetido usa ciclo curto (6 quadros), porque a batalha toca
  a folha uma vez por golpe — vale também para o Baluarte do Juka. Bicho comum e
  mini-chefe continuam no efeito procedural: não entraram no pedido.

---

## ~~Pendência A~~ — RESOLVIDA em 11/09/2026

`substituir` marcava quem entra com `moved`/`acted` e mandava a fase para
`RESOLVENDO`. Agora quem entra chama `iniciar_turno()` como qualquer um que
recebe a vez, e a fase vai para `MOVER` com o alcance recalculado da casa nova.
**Quem entra em campo não perde o turno**, como manda a ADR-005.

O argumento que o código fazia — sem o pedágio, a troca vira turno de graça —
estava respondido antes de ser escrito: `pode_substituir()` só abre a troca com
a unidade da vez ainda intacta, então ninguém age e troca no mesmo turno.

**Um buraco apareceu ao tirar o pedágio, e foi o teste que pegou:** o limite de
uma troca por turno saía de graça do fato de quem entrava já estar gasto. Sem
ele, dava para encadear trocas — e como `substituir` chama `iniciar_turno`, que
**gira as recargas**, o jogador desceria uma recarga de cada pessoa do banco
dentro de um turno só. O limite virou explícito (`_trocou_no_turno`).

## ~~Pendência B~~ — RESOLVIDA em 11/09/2026 pela ADR-013

O texto abaixo é o do dia em que ela foi aberta, guardado porque o complicador
técnico que ele descreve foi o que decidiu a forma da solução.

### Como estava

A ADR-004 diz que não há builds. O código tem `BuildLibrary.gd`,
`TacticalBuild.gd`, `CharacterProgress.build` e telas de troca de build em
`ProgressionScreen.gd` e `PartyLoadout.gd`. Pior: a regra nº 6 do documento de
equipe antigo diz o oposto — *"Classes foram abolidas. Quem define a função é a
build escolhida pelo jogador."*

**Complicador técnico:** `Bestiario.gd` usa as curvas-base do `BuildLibrary`
para escalar os inimigos (**83** fichas em 29/10/2026, e não 60). Arrancar a classe sem substituir a curva quebra o
balanço inteiro do bestiário.

**Pergunta ao cliente:** retiro o fluxo de builds, preservando só a curva-base
como tabela de números?

## ~~Pendência C~~ — RESOLVIDA em 11/09/2026

As 16 fichas `.tres` passaram a dizer a especialidade da ADR-003 em `role_name`
e a arma de identidade em `weapon`. As oito classes antigas saíram dos rótulos.
`class_data` continua apontando para `data/classes/`, porque é dela que saem os
atributos — mexer ali é a Pendência B, não esta.

Era assim que estava, e contradizia a tabela em **11 dos 16**:

| Herói | o `.tres` diz | a ADR-003 diz |
|---|---|---|
| Niwa | Tanque | Samurai / DPS Físico |
| Léo | Bardo/Suporte | Paladino / Tank |
| MV | Invocador | Cavaleiro Sagrado / DPS Físico |
| Lucca | Clérigo | Invocador / DPS Mágico |
| Vicent | Mago | Dark Knight / Tank |
| Kobbin | Tanque | Orador / DPS Ranged |
| Gabideus | Clérigo | Marauder / Tank |
| Tico | Bardo/Suporte | Monge / DPS Físico |
| Bill | Monge | Sage / Healer |
| Reger | Monge | White Mage / Healer |
| Thauan | Músico | Bardo / Healer |

Vale saber onde esse campo aparece: no jogo tático, `UnitFactory` sobrescreve
`role_name` com o nome da **build** — então o rótulo errado só era visível nas
cenas de batalha antigas (`scenes/battle/`). Ele passa a ser o certo nas duas.

## ~~Pendência D~~ — RESOLVIDA em 16/09/2026 pela ADR-020

A ADR-008 pede 4 macrobiomas. O código tem 12 regiões, 20 campos e 4 meios de
travessia (`a_pe`, `barca`, `corda`, `tunel`) — mais granular, e sem a camada
dos quatro.

**Pergunta ao cliente:** como as 12 regiões se agrupam nos 4 biomas, e o que
destrava cada fronteira?

## Pendência E — "nomes de classe originais" contra a tabela da ADR-003

A regra pede nomes de classe originais, sem JRPG conhecido. A tabela da ADR-003
usa *Sage, Ranger, White Mage, Dark Knight, Paladino, Lancer, Samurai, Monge,
Ladino, Invocador* — todos nomes correntes de JRPG. O código seguiu a tabela.

**Pergunta ao cliente:** a tabela manda e a regra cai, ou é para batizar as 16
especialidades com nomes do universo de Aurethis?

## ~~Pendência F~~ — RESOLVIDA em 11/09/2026, pela metade e de propósito

O arquivo virou `data/characters/Bradesko.tres`, com K. Era seguro: ninguém o
carrega por caminho, o diretório é varrido.

**Os ids `bradesco_*` ficam com C**, e isso não é desleixo. Id de nó é chave de
**save**, e `CharacterProgress` descarta em silêncio o nó cujo id sumiu da
tabela. Renomear os cinco apagaria as técnicas do Bradesko de todo save
existente sem uma linha de erro. A razão está escrita em `NodeCatalog.gd`, ao
lado da tabela, que é onde alguém vai olhar antes de "consertar" a grafia.

## ~~Pendência H~~ — RESOLVIDA em 11/09/2026, e cobrou duas fichas vizinhas

Ronin tinha `espada_longa` na ficha e lança no desenho. Pela ADR-003 ele é o
**Lancer**, então quem estava certo era o desenho.

Mas a arma de identidade é única entre os 16 — há teste que cobra —, e `lanca`
era da **Lu**, que é a Ladina e cuja arte desenha espada de ferro. E
`espada_ferro` era do **Kobbin**, que é o Orador e cuja arte desenha um
megafone. Três fichas paradas numa fila, cada uma segurando a arma da seguinte:

| Herói | ficha antes | desenho | ficha agora |
|---|---|---|---|
| Ronin | Espada Longa | lança | **Lança** |
| Lu | Lança | espada de ferro | **Espada de Ferro** |
| Kobbin | Espada de Ferro | megafone | **Megafone de Orador** |

O megafone não existia como arma: ganhou nome no `Armory` e desenho no gerador
— um cone que **abre** na ponta, que é a leitura, porque toda outra arma do
elenco afina. E duas divergências declaradas deixaram de existir.

## ~~Pendência G~~ — RESOLVIDA, e conferida de novo em 29/10/2026

**O texto abaixo é o registro do dia em que ela foi encontrada**, mantido
porque explica a regra. **Ela está fechada:** os nomes do kit do Bill são
próprios e em português — "Meia-Lua" e "Repique" entre eles, em
`NodeCatalog.gd:362` e `:370`. Conferido na fonte, e não aceito do documento.

**Esta pendência passou sete semanas descrita como "a única que ameaça a
publicação do jogo", já resolvida**, e o `Handoff` mandava lê-la primeiro. É o
defeito que o próprio projeto batizou: documento que manda caçar defeito
resolvido custa mais que documento incompleto.

---

**Encontrada em 11/09/2026 rodando as suítes**, e era a mais séria das sete
porque era a única que ameaçava a publicação do jogo.

`scripts/progression/NodeCatalog.gd` traz, para o Bill, **cerca de 40 nomes
copiados literalmente do job Sage de Final Fantasy XIV**: Kardia, Dosis,
Eukrasia, Eukrasian Diagnosis, Eukrasian Prognosis, Prognosis, Diagnosis,
Egeiro, Physis, Physis II, Phlegma, Soteria, Druochole, Kerachole, Ixochole,
Taurochole, Rhizomata, Holos, Haima, Panhaima, Krasis, Pneuma, Psyche, Pepsis,
Zoe, Philosophia — mais os traços Maim and Mend, Addersgall, Addersting,
Somnatic Oath, Enhanced Swiftcast, Magick Mastery — e ainda Esuna e Rescue, que
são de Final Fantasy em geral. São 63 ocorrências no arquivo.

**Isso contraria de frente:**
- a **ADR-002**, que proíbe nome de Final Fantasy no projeto, sem exceção;
- a regra de **nomes de classe e habilidade originais**;
- e o motivo pelo qual as duas existem: **o jogo poder ser publicado**.

A descrição em português foi escrita por cima, o que torna o problema menos
visível na tela — mas o nome exibido continua sendo o da Square Enix.

**Como isso apareceu:** três testes reprovando. `CenariosTests` acusa 77
habilidades invisíveis para a busca por nome, `ProgressionTests` acusa cinco
habilidades órfãs do Bill e a árvore dele fechando 97 de 121. Ou seja: além do
problema de direito, **esse kit também não está integrado** — é uma lista
paralela que não passa pelo mesmo caminho das outras quinze.

**Pergunta ao cliente:** rebatizo o kit inteiro do Bill com nomes do universo de
Aurethis? É trabalho de nomenclatura mais o conserto da integração, e resolve as
três falhas de teste junto.

---

## Pendência H — a ficha do Ronin diz espada, o desenho diz lança

`TacticsTests` reprova em "nenhuma arma diverge do desenho sem estar declarada":
**Ronin tem `espada_longa` na ficha e uma lança no desenho.**

Pela ADR-003, Ronin é o **Lancer** — então quem está certo é o desenho, e a
ficha é a camada velha. É a Pendência C aparecendo como falha de teste em vez
de só como divergência de tabela.

**Pergunta ao cliente:** corrijo a ficha do Ronin para lança junto com a
resposta da Pendência C?

---

## ADR-024 — Item de cura volta a existir, e é sempre pior que a magia
**Estado:** ABERTA · 23/09/2026 · decisão do cliente, dada à Direção · **números por aprovar**

O cliente reabriu o que a ADR-018 tinha fechado: **pode haver item que cura HP**.
A regra "só o Reger cura" continua valendo para HABILIDADE — nenhum herói
ganha cura no kit —, e passa a NÃO valer para item.

**A régua, nas palavras do cliente:** o item é *sempre* menos eficiente que a
magia de cura do mesmo nível de acesso. Ele é o último recurso, não a rotina —
"quem depende de item tem de sentir que está se virando sem o Reger, não que
achou um atalho".

**O que isso arrasta junto (mesma decisão, 23/09/2026):**

1. **Qualquer um pode usar item — herói ou inimigo —, desde que seja PLAUSÍVEL.**
   Golem de pedra não usa; mago inimigo usa. A resposta é um campo da ficha do
   bicho (`EnemyData.usa_item`), e não uma lista escrita dentro da IA: lista em
   código é o lugar onde o bicho novo nasce sem resposta e ninguém percebe.
   Existe teste cobrando que TODO bicho do bestiário responda.
2. **A IA usa item como último recurso:** só abaixo de um limiar de vida e só
   quando não tem magia de cura disponível.
3. **A provisão entra nesta régua como cura fraca.** Ela tinha parado de ser
   gasta na viagem em 22/09 e tinha ficado sem função nenhuma.

**O que ainda não está aplicado:** os NÚMEROS (quanto cada item cura, quanto
custa e quanto pesa no turno) foram propostos à Direção e esperam o aval do
cliente. Até lá, a estrutura existe e a tabela de itens que os bichos carregam
nasce VAZIA — o caminho funciona, e a resposta é "nenhum item", que é uma
resposta legítima e não um enfeite.

---

## ADR-025 — Uma ação por turno, e a ordem sai da velocidade
**Estado:** FECHADA · 23/09/2026 · decisão do cliente, jogando

Duas coisas que o cliente viu na partida dele e respondeu com todas as letras.

**1. Uma ação por turno, e só.** Habilidade DEFENSIVA (guarda, escudo, bênção)
e uso de ITEM encerram o turno igual ao ataque. *Não é defeito.* Fica escrito
aqui e no `TacticsBattle`, no ponto que marca `acted`, porque é ali que alguém
abriria a exceção: um `if s.tipo == "apoio"` de uma linha, que parece
inofensivo e muda o jogo inteiro — com defesa de graça, todo turno vira
"guarda e ataca" e a escolha que o tabuleiro cobra desaparece.

**2. O jogador NÃO escolhe quem começa a batalha.** A ordem sai da VELOCIDADE
de cada um. Isto já era assim no motor (`TacticsBattle._nova_rodada`: mais ágil
age antes, empate resolvido pelo nome para a ordem ser estável), e agora há
teste cobrando que continue: reordenar a party não muda quem abre a luta.

**O que ainda não foi localizado:** onde o cliente viu a escolha. A tela de
preparação só mostra a party e não reordena nada; o acampamento decide QUEM
entra, e a ordem dessa lista é o PONTO DE ENTRADA no mapa, não a vez de agir.
`PartyLoadout.trocar_posicao` existe e não é chamada por tela nenhuma — só por
teste. Se aparecer uma tela que deixe escolher, ela é o defeito, e o teste
acima reprova no mesmo instante.

## 30/10/2026 — O número do bestiário andou sozinho de 60 para 83

Achado ao conferir uma linha do `STATUS.md` que eu havia dito ao GIRD que era
minha para arrumar. A pasta `data/enemies/` tem **83 fichas**; o projeto dizia
**60**, "50 comuns + 10 chefes", em quatro lugares: `README.md`, `STATUS.md`
(três linhas) e o `Glossario.md`. Vinte e três bichos entraram no jogo em
semanas diferentes sem que nada obrigasse quem os acrescentou a tocar no texto.

O `STATUS.md` chegou a **discordar de si mesmo**: uma quarta linha dele já
dizia "40 das 83 fichas do bestiário". Documento grande não tem um número — tem
vários, e eles envelhecem em ritmos diferentes.

**A repartição medida**, por `Bestiario.papel_de` e não por `grep`: 18 comuns,
16 mágicos, 12 rápidos, 12 mini-chefes, 10 chefes, 7 tanques, 5 suportes, 3
raros. 28 famílias.

### Três menções a "60 fichas" ficaram de pé, de propósito

O comentário da própria `BalancoTests` sobre as "60 fichas antigas" que o
`AfinarBestiario` regravou, a medição do `BESTIARIO_15_A_24.md` ("39 das 60
fichas velhas") e o item fechado do `Backlog.md`. **Medida de estado passado não
envelhece**, e reescrevê-la apagaria o registro de uma rodada que aconteceu.

### A âncora nova, e as três formas que ela não tem

`BalancoTests._teste_o_documento_conta_as_fichas_certas`, 12 cobranças, verificada
por reversão nos dois modos de falhar (número errado: 180/1 → 179/2; assunto
reescrito até desaparecer: → 178/2, e ela recusa em vez de passar vazia).

Cada forma descartada foi descartada **por medida**:

- **varrer todo "N fichas"** reprovaria o certo — o `STATUS.md` fala de "5 das 8
  fichas dos cenários", "6 fichas (trecho VI)" e "15 bichos", recortes legítimos;
- **exigir só que o arquivo contenha o número** passa de leve: um `83` em
  qualquer parágrafo deixaria a linha errada de pé com o `60` nela;
- **fixar a frase inteira** — a primeira versão, escrita no mesmo dia — pune o
  conserto: reescrever a prosa sem mexer no número fica vermelho, e vermelho de
  redação ensina a desligar. A ressalva é do SISTEMAS e foi aceita.

O que sobrou: ancorar por **assunto da linha**, recortado por **nome de
arquivo**. O assunto tem de existir, a linha dele tem de carregar o número da
pasta, e a prosa em volta fica livre. O nome de arquivo é o que mantém as três
menções históricas fora do alcance.

### Linha ausente num `.tres` é o PADRÃO, não o vazio

Dezoito das 83 fichas não trazem a linha `papel`. Eu disse ao GIRD que isso era
o padrão do recurso; o SISTEMAS mediu por `grep`, achou os 18 e leu no
`Bestiario.papel_de` um comentário que dizia "o bestiário inteiro tem papel
escrito, então um vazio aqui é `.tres` desatualizado" — e concluiu, com razão
para quem lê aquela nota, que havia 18 fichas desatualizadas.

**Quem estava velho era a nota.** `papel` é `@export` com valor inicial
`"comum"` (`EnemyData.gd:46`), e o Godot omite do `.tres` todo campo igual ao
padrão do recurso. Nessas 18, `ed.papel` é a string `"comum"`, que está em
`PAPEIS` — o ramo do `push_warning` exige `not PAPEIS.has(p)` e é **inalcançável**
por ficha que apenas omite a chave. O comentário foi reescrito para dizer o que
o ramo realmente pega.

Medido, e o zero tem controle positivo: corrida limpa imprime **zero** avisos;
com `papel = "bobagem"` plantado numa ficha, o aviso acende com o nome dela.
Sem o controle, zero poderia ser `push_warning` que não chega ao stdout.

**Os dois caminhos erraram, e nenhum bastava sozinho:** eu fui à definição e
afirmei sem medir; o SISTEMAS foi ao dado e não leu a definição. Em `.tres` e
`.cfg`, ausência de linha pode ser o padrão, e só a definição conta qual dos
dois.

### E o typo no papel NÃO passa calado — mas por consequência, não por nome

O SISTEMAS pré-registrou a predição de que `papel = "bobagem"` acenderia o aviso
e deixaria a suíte **verde**, sustentada por três varreduras corretas: as dez
leituras de papel passam todas por `papel_de`, a única conferência de
pertinência mora dentro dele, e o menor papel tem três fichas, logo nenhum typo
isolado esvazia papel nenhum.

**Medido: 180/1 limpa, 178/3 com o plantio.** A predição morreu. Caíram
`BalancoTests:309` ("todo `.tres` bate com `Bestiario.mp_de` — Afogado de Coral
(36, devia ser 30)") e `BalancoTests:348` ("nenhum bicho está fora da faixa do
papel dele").

O achado vale mais que o placar: **o censo estava correto em tudo que afirmava e
a conclusão não seguia.** Essas duas cobranças não caem por LER o papel — caem
porque o papel virou a **expectativa de outra grandeza**. A 309 pergunta ao
papel qual MP a ficha devia ter; a 348, qual faixa de atributo vale. Lido como
comum, o Afogado de Coral continua com números de tanque, e são os *números* que
não batem.

**Censo de leitura não acha cobrança que cai por consequência.** A pergunta
"onde o papel é lido" tem dez respostas e todas passam pelo engolidor; a que
acha é "onde o papel decide o valor esperado de outra coisa". Toda afirmação de
"nenhuma cobrança cai" tem de varrer os USOS COMO GABARITO, e não as leituras.

**O que não foi medido:** se a guarda indireta vale para todo par de papéis. Um
typo entre dois papéis de números parecidos poderia não mover nem o `mp_de` nem
a faixa. O SISTEMAS vai escrever a cobrança direta na `CenariosTests` lendo
`ed.papel` — e ela **não tapa buraco**: troca uma guarda indireta de alcance
desconhecido por uma direta de alcance conhecido, e é isso que fica na nota dela.


## 30/10/2026 — Item 5.1: a manchete é falsa, e o mecanismo não é o que eu disse

A lista do beta dizia que a magia de meio de campanha era fraca. **É falsa**, e
quem mediu foi o HERÓIS GIRD, repartindo a coluna do trecho IV: a lançadora
mágica (Garganta de Duna, papel mágico) derruba em **7,1 golpes** — melhor que o
físico do mesmo trecho (7,5) e dentro do alvo do cliente. Os "20,0 de dano médio"
publicados eram **219 golpes de valor 1 somados com 116 de 68,8**.

O fecho que sustenta a repartição vem de um contador separado, que ninguém
tocou: 159 + 60 = **219**, e a linha de PISO contava 219 de 492 golpes no
`DANO_MINIMO` (44,5%).

### O mecanismo, corrigido — e a primeira versão era minha

Eu escrevi "magia de FAMÍLIA na mão de ficha FÍSICA". O GIRD foi buscar o
espelho e ele existe: `atolo` é **física**, poder 0,70, e na mão da Garganta
(mágica, atk 33,6) dá bruto **−4,3**, piso. No trecho VII a mesma coisa aparece
de novo, e mais limpa ainda: `vidro_quente` (física, poder 1,40) entrega
**100,4 e 103,5** nas duas fichas físicas e **22,0** na ficha mágica; `baforada`
(mágica) entrega **67,5** na mágica e **−6,4 / −4,2**, piso, nas duas físicas.

Então o mecanismo não é sobre magia. É: **a habilidade é distribuída por FAMÍLIA
e o dano é pago pelo atributo da FICHA, e a família mistura papéis opostos.** A
direção do estrago só depende de qual atributo a ficha tem.

### E defeito de ficha NÃO é defeito em jogo

Esta é a parte que impede a conclusão de crescer sozinha. O trecho VII tem a
**mesma** doença na ficha e **não produziu nada em jogo**: o piso do VII é
**0 de 220 golpes**, e a coluna mágica dele é **100% Boca de Fornalha** (109 de
109). Os dois do piso lançaram **zero** vez em 30 lutas. No IV, os dois do piso
lançaram 219.

As duas habilidades têm a mesma forma — losango, tamanho 1, alvo tile, tipo
mágico, recarga 2, mp 11 contra 12 — e as duas penduram condição. **Ninguém sabe
por que uma é lançada e a outra não, e não se chuta.** O que falta medir é a
ESCOLHA, e a medida está nomeada: repartir por HABILIDADE e não por atacante —
quantas vezes cada uma é lançada, por quem, com que dano.

### Duas ressalvas do próprio GIRD, contra ele mesmo

**O censo lê FICHA, não luta.** A ficha da Garganta promete 46,1 e 54,2; a
bancada mediu 68,8 entregues por golpe mágico. O censo fica de **27% a 49%
abaixo** do entregue, porque não tem multiplicador de traço nem redução de
condição. Número do censo é leitura de ficha; dano é do `_prova_pesos`.

**"159 golpes" não é "159 lançamentos".** `canto_de_areia` é de ÁREA, então um
lançamento rende vários golpes. Contar golpe e dizer lançamento é contar evento e
chamar de volume.

**O "piora com investimento" é PREVISÃO não medida**, e fica declarada como tal:
a previsão dele é que os 219 não mudam (já são negativos) e só a Garganta cai,
piorando a combinada por composição. Pede a corrida `--grupo-de roda`.

### O critério de aceitação do censo era inventado, e a invenção saiu de mim

O GIRD escreveu duas vezes que a aceitação seria "as 83 fichas saindo". O censo
percorre **sete** — os 4 do IV e os 3 do VII, lista própria em
`_censo_mat_mdf.gd:28-33`. Ele pegou o 83 de uma mensagem minha sobre
`data/enemies/` e o colou num instrumento que nunca iterou aquilo. **Número de
uma fonte aplicado a outra**, e ele virou critério de aceitação — que é o lugar
onde um número errado faz mais estrago, porque decide se a coisa está pronta.

Nenhum conserto de conteúdo foi proposto: **tirar a habilidade da família, dar
`mat`/`atk` à ficha, ou mexer no piso são decisões do cliente.**


## 30/10/2026 (mais tarde) — o 5.1 outra vez: quem escolhe o feitiço é o BANDO

A leitura que eu levei ao cliente horas antes está **falsificada**, e quem a
falsificou foi quem a mediu. O número não mudou; a explicação dele mudou.

Eu disse: o trecho VII tem a mesma doença de ficha do IV e **não produziu nada em
jogo** — piso 0 de 220 golpes contra 219 no IV. A medida continua verdadeira. A
leitura natural dela — *"o trecho explica"* — caiu numa terceira célula.

**Mesmos três bichos, mesmas fichas, mesmas habilidades, mesmo trecho, duas
réguas diferentes:**

| | `Fagulha Tecida / baforada` | `Borralho Andante / baforada` |
|---|---|---|
| grupo CALIBRAÇÃO | **zero** escolhas | **zero** escolhas |
| grupo ANTIGO | **35** escolhas (45 golpes, 45 no piso) | **22** escolhas (45 golpes, 45 no piso) |

Do lado do bicho nada muda entre as duas linhas. O que muda é **o bando que ele
enfrenta**. Logo a causa está do lado do HERÓI — posição, quantos estão no
alcance, quem está adjacente. **Trecho e ficha saem da lista de candidatos.**

### E isso é mais grave que o 5.1, porque é método

**A IA do bicho reage ao bando.** Então a população de golpes de uma corrida não é
só de composição variável: ela é **escolhida em função de quem está na frente**.
Toda medida por tipo, por atacante e por habilidade é **condicional ao bando**, e
nenhuma delas dizia isso. É um andar abaixo de "média sobre composição variável
não é régua": lá a mistura variava, aqui **a amostra é selecionada pelo próprio
sujeito medido**.

### O pré-registro: um acertou, dois caíram

1. **Acertou** — golpes por lançamento 1,83 / 2,00 / 1,87, dentro da faixa 1,5–3
   declarada antes. Logo os "159 golpes" do Dorso são **87 lançamentos**.
2. **Acertou na calibração e CAIU no grupo antigo** (é a célula acima).
3. **Caiu inteira** — a previsão era o Dorso escolhendo `canto_de_areia` mais que o
   ataque básico. Ele escolheu o **básico 115** contra **87** do feitiço. A IA não
   prefere o feitiço de piso: ela mistura, e o básico ganha na contagem.

### Um defeito na tabela, achado e consertado pelo autor dela

O rótulo de tipo saía de `bh["magico"]`, gravado **dentro** do laço dos golpes. Em
linha de ZERO golpes ele era o `false` do balde — e `false` impresso como
"fisico" é **padrão disfarçado de medida**. `anteparo_de_bruma`, que é `tipo
apoio` e não resolve golpe nenhum, saiu rotulada "fisico". Eram **13 linhas**
rotuladas erradas. Agora saem **SEM TIPO**.

### A próxima medida, aprovada

O que no bando faz a IA escolher o feitiço de piso: **quantos alvos a área pega**
e **se o alvo estava fora do alcance do básico**. Isso separa "escolheu por área"
de "escolheu porque o básico não alcançava" — e são **consertos opostos**.


## 30/10/2026 (fecho) — 5.1 não tem UM conserto: tem dois, com efeitos opostos

A medida da escolha, do HERÓIS GIRD, respondeu a pergunta que faltava — e a
resposta **não escolhe** entre os dois consertos. Ela diz que **os dois defeitos
existem**, em bichos diferentes, às vezes na mesma célula.

A régua é `c/bas`: de quantos lançamentos daquele feitiço o **ataque básico
alcançava alguém** (condição do próprio motor, `TacticsAI.gd:656`).

| bicho | feitiço | básico ao alcance | leitura |
|---|---|---|---|
| Manto de Areia | `canto_de_areia` | **0 de 30**, nos dois bandos | **CERTO.** No grupo antigo bateu 30 vezes com `c/bas` 30. Repartição perfeita: bate quando alcança, lança quando não alcança |
| Fagulha Tecida | `baforada` | **4 de 35** | mesmo caso |
| Dorso de Gesso | `canto_de_areia` | **55 de 87** e **47 de 60** | lançou por 1 de dano **tendo básico de 63,7 ao alcance**, 102 vezes |
| Borralho Andante | `baforada` | **21 de 22** | o mesmo, com `vidro_quente` de 105 no repertório |

**A IA não é cega ao dano em geral — ela é cega em ALGUNS bichos.** Dois da mesma
célula do VII fazem o oposto um do outro: 21 de 22 contra 4 de 35. **Ninguém sabe
o que separa os dois, e não se chuta.** Papel não separa (Dorso é tanque,
Borralho comum, Manto comum, Fagulha rápido).

### O espelho apareceu no ataque básico, e ninguém o esperava

`Garganta de Duna`, lançadora, dá **6 golpes de piso em 12** com o soco, 4,7 de
dano médio; `Boca de Fornalha`, **4 de 6**, 3,7. Os mágicos batendo no piso com o
soco, pelo mesmo motivo que os físicos lançam no piso com a magia: `atk` de ficha
mágica contra `def` de herói. **A doença é simétrica e não é "sobre magia".**

### A DECISÃO DO CLIENTE, e por que ela não pode ser uma só

- **Mexer no alcance** conserta o Manto e a Fagulha, e **não toca** no Dorso.
- **Mexer na decisão da IA ou na habilidade** conserta o Dorso e o Borralho, e
  torna o Manto **PIOR** — tiraria dele a única ação que ele tem quando não
  alcança ninguém.

Nenhum conserto proposto: continua decisão de conteúdo.

### O pré-registro, com a queda declarada pelo autor

A previsão 1 **caiu como escrita** e não foi arredondada a favor: o GIRD declarou
"acima de dois terços" e deu **63%** (55 de 87). A substância ficou de pé — é
maioria, e são 55 escolhas com alternativa de 63,7 de dano — mas **o número
escrito antes era 66,7% e não foi alcançado**. A previsão 3 **rachou ao meio**:
alta no Borralho (95%), baixa na Fagulha (11%) — e **é essa racha que é o
achado**.
