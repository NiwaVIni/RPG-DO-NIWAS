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
| 14 | Thauan | Healer | Bardo — só buffs e debuffs |
| 15 | Tico | DPS Físico | Monge |
| 16 | Vicent | Tank | Dark Knight — tank de ataque |

**Nenhuma repetição entre os 16:** arma, adereço, assinatura e traço são únicos
por pessoa, e existe teste que cobra isso.

**Nomes existentes ficam como estão.** `Hanz` e `Mirin` são nomes antigos e não
voltam. No código, a tabela viva e correta é `NodeCatalog.CLASSE_DO_GRID` mais
`CATEGORIA_DO_GRID`.

---

## ADR-004 — Progressão por grid individual, sem builds
**Estado:** FECHADA · **em conflito com o código — ver Pendência B**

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
**Estado:** FECHADA · **parcialmente implementada — ver Pendência D**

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

# Pendências — aguardam decisão do cliente

Estas **não são decisões**. São contradições encontradas entre o que foi fechado
e o que está no código, registradas em 11/09/2026 sem que nada fosse alterado.

## Pendência A — a troca em campo faz o contrário do que foi decidido

`scripts/tactics/TacticsBattle.gd`, função `substituir`: quem entra recebe
`moved = true` e `acted = true` — **perde o turno**, contra a ADR-005. O arquivo
traz uma justificativa escrita defendendo esse custo ("é o que a impede de ser
sempre a melhor jogada"). Uma das duas está errada.

**Pergunta ao cliente:** inverto o código para cumprir a ADR-005?

## Pendência B — o sistema de builds existe no código

A ADR-004 diz que não há builds. O código tem `BuildLibrary.gd`,
`TacticalBuild.gd`, `CharacterProgress.build` e telas de troca de build em
`ProgressionScreen.gd` e `PartyLoadout.gd`. Pior: a regra nº 6 do documento de
equipe antigo diz o oposto — *"Classes foram abolidas. Quem define a função é a
build escolhida pelo jogador."*

**Complicador técnico:** `Bestiario.gd` usa as curvas-base do `BuildLibrary`
para escalar os 60 inimigos. Arrancar a classe sem substituir a curva quebra o
balanço inteiro do bestiário.

**Pergunta ao cliente:** retiro o fluxo de builds, preservando só a curva-base
como tabela de números?

## Pendência C — duas camadas de classe discordando entre si

`NodeCatalog.CLASSE_DO_GRID` bate 100% com a ADR-003. Mas
`data/characters/*.tres` — carregado de verdade pelo `UnitFactory.gd` — traz as
8 classes antigas e contradiz a tabela em **11 dos 16**:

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

**Pergunta ao cliente:** atualizo os `.tres` para a ADR-003, ou o campo
`role_name` deixou de ter uso e some?

## Pendência D — os quatro macrobiomas não existem como camada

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

## Pendência F — grafias divergentes em arquivo

Nome exibido **Bradesko** (com k) em `Identidades.gd`, `NodeCatalog.gd` e no
campo `character_name`. Mas o arquivo é `data/characters/Bradesco.tres` (com c)
e os ids de habilidade são `bradesco_bola_fogo` e `bradesco_supernova`.

**Pergunta ao cliente:** uniformizo para `k`, ou a regra "nomes existentes ficam
como estão" congela também os nomes de arquivo e os ids?
