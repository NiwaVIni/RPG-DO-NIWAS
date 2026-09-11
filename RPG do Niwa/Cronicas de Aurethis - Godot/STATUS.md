# STATUS — onde o projeto está agora

> Atualizado em **11/09/2026**. Este arquivo responde a uma pergunta só:
> *em que fase o projeto está?* Se ele estiver desatualizado, o resto da
> documentação também está. Atualize-o em toda pausa.

## Fase atual

# ▶ FASE 5 — CONTEÚDO

Com **dívidas abertas nas Fases 2, 3 e 4** que não bloquearam a Fase 5, mas
precisam ser pagas antes da Fase 6.

---

## Quadro das seis fases

| Fase | Estado | O que falta para fechar |
|---|---|---|
| **1 — Pré-produção** | ✅ concluída | — |
| **2 — Sistema de batalha** | ⚠️ funcionando, com 1 dívida | a troca em campo faz o contrário da decisão fechada (ver Pendência A) |
| **3 — Progressão** | ⚠️ funcionando, com 1 dívida | o sistema de builds ainda existe no código contra a decisão "sem builds" (Pendência B) |
| **4 — Mundo** | 🔄 em curso | os 4 macrobiomas não existem como camada; vilas marcadas em poucas das 12 regiões |
| **5 — Conteúdo** | 🔄 **em curso — é aqui que se está** | arte própria do bestiário (10 chefes + famílias); habilidades documentadas que ainda não têm efeito implementado |
| **6 — Polimento** | ⬜ não começou | — |

Legenda: ⬜ não começou · 🔄 em curso · ⚠️ entregue com dívida · ✅ concluída

---

## O que está em curso nesta fase

| Processo | Estado |
|---|---|
| `Processo-Sprites-16-Herois` | 🔄 os 16 têm arte importada e recortada; polimento e poses de evento em andamento |
| `Processo-Habilidades-por-Heroi` | 🔄 as 16 árvores existem e passam nos testes; parte dos efeitos ainda é só nome e descrição |
| `Processo-Bestiario` | 🔄 60 fichas (50 criaturas + 10 chefes) com números e testes de balanço; **a arte própria é o item mais caro e ainda não existe** |

---

## As três pendências que travam o fechamento

**A — Troca em batalha contradiz a decisão fechada.**
Decisão: quem entra em campo **não** perde o turno. Código
(`scripts/tactics/TacticsBattle.gd`, função `substituir`): quem entra recebe
`moved = true` e `acted = true`, ou seja, perde o turno — e há uma justificativa
escrita no arquivo defendendo esse comportamento. Aguarda decisão do cliente.

**B — "Não existe sistema de builds", mas o código tem.**
`BuildLibrary.gd`, `TacticalBuild.gd`, `CharacterProgress.build` e as telas de
troca em `ProgressionScreen.gd`/`PartyLoadout.gd`. Complicador: `Bestiario.gd`
usa as curvas-base do `BuildLibrary` para escalar os 60 inimigos — arrancar a
classe sem substituir a curva quebra o balanço inteiro.

**C — Duas camadas de classe discordando.**
`NodeCatalog.CLASSE_DO_GRID` bate 100% com a tabela fechada dos 16.
`data/characters/*.tres` ainda traz as 8 classes antigas e contradiz a tabela em
11 dos 16 (Niwa como "Tanque", Léo como "Bardo/Suporte", MV como "Invocador"…).
As duas são carregadas em tempo de jogo.

Detalhe e histórico de cada uma: [Registro de Decisões](00-Coordenacao/Registro-de-Decisoes.md).

---

## Saúde técnica

| Medida | Valor |
|---|---|
| Engine | Godot 4.7.2 |
| Linhas de GDScript | ~49.800 em 120 arquivos |
| Suítes de teste | 5 (`Tests`, `TacticsTests`, `BalancoTests`, `CenariosTests`, `ProgressionTests`) |
| Último total conferido | 1159 testes, zero falhas |
| Branch | `arte/resolucao-2x-e-poses-de-evento` |
| Árvore de trabalho | **suja** — mudanças do Codex não commitadas |
