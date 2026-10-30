# Checklist — Grid de Habilidades

**Fase 3 — Progressão** · **Estado: ⚠️ entregue com dívida** ·
atualizado em 11/09/2026

O contrato das árvores, herói a herói, está ao lado em
[Arvores-BP-Completas.md](Arvores-BP-Completas.md).

> ⚠️ **Pendência B: a ADR-004 diz que não existe sistema de builds, e o código
> ainda tem um.** Leia antes de mexer.

## Definição

Está pronto quando cada herói cresce sendo quem é — um grid individual, isolado
dos outros, sem que exista nenhuma forma de transformá-lo em outra coisa.

## Etapas

- `[x]` **1.** Grid individual por herói, isolado dos demais.
  - prova: `ProgressionGraph.obter(nome)`; as chaves de `NodeCatalog.ARVORES`
    são exatamente `Identidades.nomes()`
- `[x]` **2.** Grafo de nós com pré-requisitos; o tabuleiro é só camada de UI.
  - prova: `ProgressionGraph.gd` (regra) vs `NodeCanvas.gd` (desenho)
- `[x]` **3.** Tipos de nó: atributo, ativa, passiva e nó marco.
  - prova: `NodeCatalog.gd`
- `[x]` **4.** 32 nós por herói em anéis — dentro da faixa de 25 a 35 pedida.
  - prova: `NodeCatalog.conteudo_pessoal`
- `[x]` **5.** As 16 árvores são **diferentes entre si**, com formato próprio
  por herói (roda, floco, grimório…).
  - prova: `FORMATOS_DE_GRID`; teste de que nenhuma árvore é igual a outra
- `[x]` **6.** Toda árvore é alcançável no ritmo de 2 batalhas por nível.
  - prova: `tests/ProgressionTests.gd`
- `[x]` **7.** Toda habilidade nova tem Ânima para ser usada — a falha de
  `mmp = 0` não pode voltar.
  - prova: `tests/BalancoTests.gd`
- `[x]` **8.** Arma e nó não dão o mesmo bônus pelo mesmo preço.
  - prova: revisão de `Armory.gd` contra as árvores
- `[x]` **9.** A tela da árvore pessoal chega à ficha do herói.
  - prova: captura; teste que encontra tela órfã
- `[?]` **10.** **Não existe sistema de builds.**
  - **estado atual: existe.** Ver Pendência B.

## Pendência B — o conflito, em detalhe

**A ADR-004 diz:** não existe sistema de builds; a identidade é do próprio herói.

**O código tem:** `BuildLibrary.gd`, `TacticalBuild.gd`,
`CharacterProgress.build`, e telas de troca de build em `ProgressionScreen.gd`
(6 pontos) e `PartyLoadout.gd`.

**E o documento de equipe antigo dizia o oposto**, como regra dura nº 6:
*"Classes foram abolidas. Quem define a função é a build escolhida pelo
jogador."* Ou seja: a decisão mudou, e o código ficou na versão anterior.

**O complicador técnico:** `Bestiario.gd` usa as **curvas-base** do
`BuildLibrary` (`base_de("atk", nivel)` e afins) para escalar os inimigos
(**83** fichas em 29/10/2026, e não 60).
Arrancar a classe inteira sem substituir essa curva **quebra o balanço do
bestiário todo**.

**A pergunta:** retiro o fluxo de builds — telas, troca, `CharacterProgress.build` —
preservando só a curva-base como tabela de números com outro nome?

## O que NÃO faz parte deste processo

Implementar o **efeito** das habilidades que os nós concedem. A lista
documentada é maior que o que o combate suporta, e isso é trabalho da Fase 5 —
ver [Processo-Habilidades-por-Heroi](../../Fase-5-Conteudo/Processo-Habilidades-por-Heroi/Checklist.md).

## Armadilhas conhecidas

- **As 16 árvores existiram por uma passada inteira sem ninguém chamar
  `obter(quem)`** — completas, testadas, verdes e invisíveis no jogo. Nó que
  existe e não é alcançável é trabalho que não existe.
- Habilidade forte precisa ficar **mais afastada do núcleo**; nó forte perto do
  centro apaga a progressão.
