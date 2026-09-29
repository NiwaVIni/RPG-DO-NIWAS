# Invocações de apoio do Lucca — o que medi antes de codar

Resposta ao `BRIEFING_INVOCACOES_DE_APOIO.md`. **Nada aplicado.** Três dos quatro
efeitos esbarram em decisões que o projeto já tomou, e um deles esbarra numa
medição que já existe. Preciso de resposta antes de escrever código.

---

## 1. O achado que muda o pedido: "−50% de dano" não cabe onde o senhor imagina

O sistema de condições tem **duas famílias, e só duas**: DANO (tira vida por
turno) e MODIFICADOR (multiplica um atributo). Isso está escrito no topo do
`Condicoes.gd` e já fez o projeto **negar** dois pedidos parecidos: silêncio
como "bloqueia magia" e congelamento como "perde o turno".

Protect e Shell são um **multiplicador sobre o dano recebido**, que é uma
terceira coisa. A tentação é escrever como MODIFICADOR de Guarda/Ânimo — e isso
**não funciona**, porque o dano é `ataque × poder − defesa × peso`. Medi contra
a Lu no nível 12:

| Inimigo | Dano normal | Com Guarda ×1,2 | Com Guarda ×2,0 | Guarda que cortaria 50% |
|---|---|---|---|---|
| Eco Comum | 1 | 1 | 1 | nem ×20 corta |
| Capanga de Porão | 56 | 52 | 32 | **×2,20** |
| Colosso Elite | 103 | 98 | 79 | **×3,15** |
| Ysbra, a Wyrm Branca | 199 | 195 | 175 | **×5,15** |

Ou seja: **o mesmo bônus de Guarda corta uma fração diferente contra cada
inimigo**. Não existe número de Guarda que signifique "metade do dano".

**O que proponho:** uma terceira família na `Condicoes`, `REDUCAO` — um fator
sobre o dano recebido, separado por físico e mágico. Ela é genérica como as
outras duas (não é "uma regra que só existe num lugar"), e o motor já multiplica
o dano no fim da conta em dois pontos parecidos: o fator elemental e o dos
traços. Protect e Shell entram ali.

**Pergunta 1:** posso abrir essa terceira família? Se a resposta for não, Golem e
Duende não podem prometer "50%" — e aí eles viram bônus de Guarda/Ânimo, que é
outro efeito, com outro texto.

---

## 2. A Fada: "pressa" é o efeito que o projeto já mediu e descartou

Agir mais cedo é mexer na agilidade. Isso já foi tentado e **medido**, e está
escrito no `Condicoes.gd`: a Lentidão nasceu mexendo em AGI e rendeu **17,6
turnos contra 17,6** em cem batalhas — 733 aplicações sem diferença nenhuma. Foi
por isso que ela foi movida para o movimento.

O motivo é estrutural: a agilidade só ordena a rodada, e ordem é grossa — num
campo de quatro ou cinco, mexer um quinto da AGI quase nunca troca alguém de
lugar. Uma Pressa feita assim seria enfeite: acende o ícone e não muda nada.

**Pergunta 2:** o que a Fada deve fazer? Três caminhos honestos:

- **(a) Pressa de verdade:** o grupo age antes de TODOS os inimigos na próxima
  rodada. Muda a ordem de forma visível, e é o que "pressa" promete. Custa mexer
  na montagem da rodada, não nas condições.
- **(b) Ela fica como está** (bênção: +20% de ataque), e a "pressa" não entra.
- **(c) Ela vira a que dá +1 casa de movimento ao grupo** — a leitura de
  "rápido" que este jogo de grade já usa na Lentidão.

E some a dúvida do briefing (se a Fada acumula pressa e bênção): nas opções (a) e
(c) ela troca de efeito, como o Duende.

---

## 3. A regra do reflexo, escrita antes de codar

Como o senhor pediu. Proponho assim:

1. **Só reflete magia que causa DANO e que foi mirada em quem tem o reflexo.**
   Cura e apoio não refletem: ninguém lança cura no inimigo, e refletir apoio não
   quer dizer nada.
2. **Reflete UMA vez.** A magia devolvida não pode ser refletida de novo, mesmo
   que o lançador também tenha reflexo. Sem esta linha existe laço infinito.
3. **Magia em área:** cada aliado protegido devolve **a parcela dele**, somada
   num só golpe contra o lançador. Três protegidos devolvem três parcelas — é o
   que o jogador espera ao ver três escudos acesos.
4. **O dano devolvido é recalculado** contra a defesa mágica de quem lançou, e
   não copiado. Copiar faria um mago frágil refletido num tanque devolver um
   número que não existe em lugar nenhum.
5. **O aliado protegido não sofre nada** daquela magia — nem a condição que ela
   pendurava.
6. **A IA precisa saber.** Um inimigo que lança magia num grupo com reflexo está
   se matando; se a IA não enxergar isso, o reflexo vira dano grátis e o encontro
   fica bobo. Vou fazer a IA evitar o alvo protegido, como ela já evita bater em
   quem é imune.
7. **A tela tem de contar:** efeito próprio na hora do rebote e uma linha de
   aviso ("Fulano refletiu a magia de Beltrano"). Reflexo mudo é o jogador achando
   que o jogo errou a conta.

**Pergunta 3:** esta regra está aprovada, em especial o item 3 (área somando
parcelas) e o item 6 (a IA passa a desviar)?

---

## 4. Forma e alcance: o que acontece com a mira

Hoje as quatro miram uma área (cruz ou losango) a até 4 casas. "Todos os
aliados" torna a mira sem sentido — não há o que escolher.

**Proponho:** as quatro deixam de pedir alvo e passam a valer no grupo inteiro,
onde quer que ele esteja. A forma some da mira e o texto passa a dizer "todo o
grupo". É o que o cliente descreveu, e some com a decisão de posicionamento que
hoje existe nelas.

---

## 5. Preço — a proposta

O Lucca tem 120 de Ânima. Hoje:

| Invocação | Ânima hoje | Recarga hoje | O que fazia |
|---|---|---|---|
| Duende | **8** | 1 | bênção numa cruz pequena |
| Carbúnculo | 20 | 3 | foco numa cruz pequena |
| Fada | 22 | 3 | bênção num losango |
| Golem | 26 | 4 | guarda num losango grande |

Com efeito no grupo inteiro por 3 turnos, proponho:

| Invocação | Ânima | Recarga | Por quê |
|---|---|---|---|
| **Golem** (−50% físico) | 28 | 4 | o preço já era de habilidade de grupo |
| **Duende** (−50% mágico) | **26** | **4** | era 8 com recarga 1 — cabia em todo turno. Mantido assim, seria a melhor habilidade do jogo pelo preço de uma piscada |
| **Fada** (o que for decidido) | 24 | 4 | — |
| **Carbúnculo** (reflexo) | **34** | **5** | é o mais forte dos quatro: anula e devolve. Duas por batalha, e nunca duas seguidas |

Com isso o Lucca cabe **quatro apoios grandes** numa batalha cheia de Ânima, e
não pode manter os quatro efeitos ligados o tempo todo — que é o que os
transformaria em "estado normal do grupo" em vez de decisão de turno.

---

## O que preciso, em uma linha

1. Abro a terceira família (`REDUCAO`) para Protect e Shell existirem de verdade?
2. A Fada faz o quê — pressa de verdade (muda a ordem), fica como está, ou vira movimento?
3. A regra do reflexo está aprovada como escrita, com a IA desviando?
4. As quatro deixam de mirar e passam a valer no grupo inteiro?
5. Os preços acima servem?
