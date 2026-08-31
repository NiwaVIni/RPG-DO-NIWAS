# Plano em curso — quadro da Direção

Documento vivo. A Direção atualiza a cada passada e a cada pausa. Se este
arquivo discordar de `EQUIPE.md`, `EQUIPE.md` manda: aqui é estado, lá é regra.

Estrutura vigente: **cinco divisões e uma direção** (30/08/2026).
Cadência: pausa a cada ~60 min, no primeiro ponto de entrega seguro.

## Legenda

`[ ]` não começou · `[~]` em curso · `[x]` entregue e conferido · `[!]` reprovado pela Direção

---

## Ordem dos blocos

A ordem não é por importância, é por **dependência**: cada bloco entrega o que
o seguinte precisa para não trabalhar no escuro.

| Bloco | Divisão | Por que vem aqui |
|---|---|---|
| 1 | **Balanço** | as 16 árvores são a maior dívida do projeto, e elas decidem que habilidade existe — o que a Divisão 5 vai ter de animar |
| 2 | **Personagens** | polimento da arte importada e as animações das habilidades que o bloco 1 definiu |
| 3 | **Mundo** | onde ficam as vilas e por onde se entra nelas — sem isso a Divisão 4 não tem lugar para pôr NPC |
| 4 | **NPCs** | sistema de diálogo e a cena de vila, no lugar que o bloco 3 marcou |
| 5 | **Layout de Batalha** | fecha lendo tudo que os quatro blocos criaram, e paga a dívida do alinhamento de arma |

---

## Bloco 1 — Divisão 2, Balanço

- [x] **1.1** As 16 árvores pessoais. Hoje há 59 nós genéricos e nenhuma árvore própria. Cada árvore respeita a identidade fixa da pessoa (`Identidades.gd`) e não repete nó de outra.
- [x] **1.2** Teste que cobra: nenhuma árvore igual a outra; toda árvore alcançável com o BP que o ritmo de 2 batalhas/nível entrega.
- [x] **1.3** Revisar Armas contra as árvores: arma e nó não podem dar o mesmo bônus pelo mesmo preço.
- [x] **1.4** Conferir que toda habilidade nova tem MP para ser usada (a falha de `mmp = 0` não pode voltar).

**Conversa obrigatória:** com Personagens (1.1 → toda habilidade nova vira um pedido de animação); com Layout (1.1 → a tela da árvore precisa caber 16 desenhos diferentes).

## Bloco 2 — Divisão 5, Personagens

- [ ] **2.1** (depois do 2.2 — ordem invertida em 30/08: polir sem folha de contato é polir no escuro) Polir a arte importada das duas folhas: pés no chão, altura consistente, contorno limpo, ruído de compressão removido. **Polir, não refazer.**
- [x] **2.2** Folha de contato ampliada de todos os 16 lado a lado — é onde se julga, nunca na captura do jogo.
- [x] **2.3** Animações que faltam: magia, dano e vitória. Golpe já está medido do vídeo e não se mexe.
- [ ] **2.4** Animação para as habilidades que o bloco 1 criou.

**Conversa obrigatória:** com Balanço (2.4); com Layout (2.1 → âncora dos pés e qual retrato o HUD lê); com NPCs (mesma mão: escala, paleta, contorno).

## Bloco 3 — Divisão 3, Mundo

- [ ] **3.1** Marcar as vilas nas 12 regiões: quantas, onde, e o que cada uma é.
- [ ] **3.2** Ponto de entrada de vila — como se sai do mapa-múndi e se entra na cena de vila.
- [ ] **3.3** Passada de câmera e luz nos campos já entregues, com a régua de proporção do bloco de referência.

**Conversa obrigatória:** com NPCs (3.1 e 3.2); com Layout (3.3 → câmera não esconde painel).

## Bloco 4 — Divisão 4, NPCs

- [ ] **4.1** Sistema de diálogo: caixa em camada, nome de quem fala, indicador de "há mais texto", máquina de escrever com pulo por botão, pausa por código de controle.
- [ ] **4.2** Cena de vila/hub navegável, no ponto que o bloco 3 marcou.
- [ ] **4.3** Elenco de NPCs: arte, identidade e fala. Mesma mão dos 16.
- [ ] **4.4** Teste: toda fala tem dono, toda vila tem saída, nenhum diálogo prende o jogador.

Fora desta rodada, por decisão do cliente: loja, missão, entregador de tarefa.

**Conversa obrigatória:** com Mundo (4.2); com Personagens (4.3); com Balanço (4.3 → NPC não promete recompensa que a conta não paga).

## Bloco 5 — Divisão 1, Layout de Batalha

- [ ] **5.1** Alinhamento da arma no HUD — dívida herdada da frente antiga.
- [ ] **5.2** Tela da árvore de habilidades para os 16 desenhos do bloco 1.
  **A chave ja esta definida e conferida:** `ProgressionGraph.obter(u.unit_name)`.
  As chaves de `NodeCatalog.ARVORES` sao exatamente `Identidades.nomes()`; nome
  desconhecido cai na roda generica sem quebrar. Nao precisa de tabela de
  traducao nem de tratamento de erro.
- [ ] **5.3** Conferir que toda tela nova é **alcançável** a partir de outra tela. Já houve onze personagens completos que não apareciam em lugar nenhum.
- [ ] **5.4** Passada de leitura: nenhum painel tapa o alvo, nenhum número importante fica fora da tela.

**Conversa obrigatória:** com todas. Layout é quem lê o trabalho dos outros quatro.

---

## Registro de pausas

| # | Quando | O que foi feito | O que testar |
|---|---|---|---|
| 1 | 30/08/2026 | Bloco 1 inteiro (16 arvores, 48 habilidades, 3 testes novos). Bloco 2.2 (folha de contato). Conserto da IA de habilidade em si mesma. | abrir `capturas/folha_polimento.png`; rodar as 5 suites; ver que a tela de arvore ainda mostra a roda GENERICA — as 16 nao estao ligadas |

---

## Pedidos pendentes à Direção

Mudança em arquivo compartilhado que uma divisão pediu e a Direção ainda não
aplicou. Vazio é bom sinal.

| De | Arquivo | O que muda | Estado |
|---|---|---|---|
| Divisao 5 (ex-codigo) | `TacticsAI.gd`, `TacticsTests.gd`, `Simulacao.gd` | IA passa a pontuar habilidade usada em si mesma; teste e contador de escolha | na arvore, verde — aguarda o cliente autorizar commit |
| Divisao 5 | arte da Ondina | 5,6% mais baixa de perfil — e a pose, nao o recorte; uniformizar seria refazer | pergunta aberta com o cliente |
| ~~Divisao 5~~ | ~~`tests/TacticsTests.gd`~~ | teste: nenhuma tabela de tempos do `UnitSprite3D` pode render uma imagem so (4 tabelas, por iteracao) | APLICADO em 30/08, conferido por reversao (48 casos) |
| Divisao 1 | tela da arvore (5.2) | as 16 arvores existem e passam nos testes, mas ninguem chama `obter(quem)` — invisiveis no jogo | na fila, bloco 5 |
| Direcao | ciclo de jogo | acampamento -> mapa-mundi -> preparacao: a tela existe e ninguem a chama | pergunta aberta com o cliente |

---

## Atribuicao das sessoes — 30/08/2026

| Sessao | Divisao | Bloco | Estado |
|---|---|---|---|
| `OS 16` | 2 — Balanco | 1 (as 16 arvores) | despachado |
| `Cronicas de Aurethis` | 5 — Personagens | 2, itens 2.1–2.3 | despachado |
| `cronicas-de-aurethis-8e` | Direcao | confere, junta, pausa | em curso |

O item 2.4 (animacao das habilidades novas) so abre quando o Bloco 1 entregar a
lista de habilidades. Blocos 3, 4 e 5 seguem em fila.

---

## Decisoes da Direcao — 30/08/2026, delegadas pelo cliente

O cliente delegou as quatro perguntas abertas e mandou prosseguir. Testa
**amanha as 10h**. Roteiro de teste: `TESTAR.bat` na raiz do projeto.

| Pergunta | Decisao | Razao |
|---|---|---|
| Commitar | **Sim** — `830c14b5`, 982 verdes | tres divisoes na mesma arvore sem commit e risco sem beneficio |
| Mapa-mundi | **Ligar**: acampamento -> mundo -> preparacao | tela que ninguem alcanca e trabalho que nao existe |
| Ondina 5,6% | **Fica** | a ordem e polir, nao refazer; a causa e a pose |
| Folha de arte nova | **Nao por agora** — FX proprio primeiro | pedir desenho antes de ver o que o FX resolve e pedir no escuro |

Passada em curso: `OS 16` -> Divisao 1 (5.2 tela da arvore + 5.3 mapa-mundi
alcancavel). `Cronicas de Aurethis` -> Divisao 5 (2.4 gramatica de remate + FX
por elemento nos seis remates que colidem).
