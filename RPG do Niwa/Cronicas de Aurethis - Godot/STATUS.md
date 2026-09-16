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
| **2 — Sistema de batalha** | ✅ concluída | — |
| **3 — Progressão** | ✅ concluída | — |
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

## As pendências

Nenhuma trava trabalho meu. **Sete das oito foram resolvidas em 11/09/2026**;
a que resta está com o Codex.

| | | Estado |
|---|---|---|
| **D** | os 4 macrobiomas não existem como camada no código | **com o Codex** |
| ~~A~~ | a troca em campo custava o turno | resolvida — ADR-005 cumprida |
| ~~B~~ | o sistema de builds decidia a curva de todo o elenco | resolvida — ADR-013; builds fora do jogo em 13/09 (ADR-004) |
| ~~C~~ | as fichas `.tres` diziam as oito classes antigas | resolvida |
| ~~E~~ | nomes originais contra a tabela dos 16 | resolvida — a tabela manda (ADR-012) |
| ~~F~~ | `Bradesco` com c, `Bradesko` com k | resolvida — arquivo com K, ids com C, por save |
| ~~G~~ | o kit do Bill era o Sage de Final Fantasy XIV | resolvida pelo Codex |
| ~~H~~ | Ronin com espada na ficha e lança no desenho | resolvida — três armas destrocadas |

Decisões novas do mesmo dia, todas no
[Registro de Decisões](00-Coordenacao/Registro-de-Decisoes.md): ADR-011 (a
câmera não gira), ADR-012 (a tabela dos 16 manda), ADR-013 (o corpo é da
pessoa), ADR-014 (o Sage é classe mágica).

## O balanço andou muito em 11/09/2026, e isso é de direção

A simulação de 120 batalhas, mesmo grupo e mesmas sementes, no correr do dia:

| momento | vitória do grupo | turnos |
|---|---|---|
| começo do dia | 10,0% | 46,5 |
| kits reescritos + elementos saindo das habilidades | 95,8% | 34,9 |
| perfis de atributo por pessoa (ADR-013) | 93,3% | 35,2 |
| resistências elementais removidas (ADR-015) | **85,0%** | 34,5 |

Cada linha foi isolada por reversão, então dá para saber de quem é cada salto. O
grande é o segundo, e não veio dos perfis. **O jogo terminou o dia bem mais
fácil do que começou**, e nenhuma dessas mudanças foi feita para mexer em
dificuldade — mexeram como efeito. Quem decide dificuldade precisa olhar.

O instrumento mede a mesma IA dos dois lados e não diz se a batalha é divertida.
É sinal de deslocamento, não veredito.

## Saúde técnica

| Medida | Valor |
|---|---|
| Engine | Godot 4.7.2 |
| Linhas de GDScript | ~49.800 em 120 arquivos |
| Suítes de teste | 5 (`Tests`, `TacticsTests`, `BalancoTests`, `CenariosTests`, `ProgressionTests`) |
| Testes, medidos em 11/09/2026 | **1237 passaram, 0 falharam** |
| Branch | `arte/resolucao-2x-e-poses-de-evento` |
| Árvore de trabalho | limpa — tudo commitado em 11/09/2026 |

### As 5 falhas, e a quem pertencem

Todas vieram do trabalho do Codex commitado em `11e829be`, nenhuma da
reorganização da documentação.

| Suíte | Falha |
|---|---|
| `ProgressionTests` (3) | as 5 habilidades do Bill estão órfãs; a árvore dele fecha 97 de 121; os anéis dele repetem atributo |
| `CenariosTests` (1) | 77 habilidades invisíveis para a busca por nome — a maioria do kit do Bill |
| `TacticsTests` (1) | Ronin: ficha diz `espada_longa`, desenho diz lança (Pendência H) |
