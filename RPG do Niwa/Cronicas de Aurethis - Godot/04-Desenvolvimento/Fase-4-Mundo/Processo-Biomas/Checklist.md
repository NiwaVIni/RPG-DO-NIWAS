# Checklist — Biomas

**Fase 4 — Mundo** · **Estado: 🔄 em curso** · atualizado em 11/09/2026

## Definição

Está pronto quando o jogador reconhece em que bioma está **de longe**, pela
silhueta do terreno, antes de ler qualquer nome na tela.

## Os quatro (ADR-008)

| Bioma | Silhueta | Estado |
|---|---|---|
| Floresta | `[A DEFINIR]` | 🔄 há mata, copa fechada e falésia implementadas |
| Planície | `[A DEFINIR]` | 🔄 há terreno aberto |
| Deserto | `[A DEFINIR]` | ⬜ não começou |
| Montanha Nevada | `[A DEFINIR]` | ⬜ não começou |

## Etapas

- `[x]` **1.** Terreno gerado por código, com material PS1 e névoa por distância.
  - prova: `TerrainBuilder.gd`, `LowPoly.gd`, `PSXMaterial.gd`
- `[x]` **2.** Vegetação e detalhe em massa por `MultiMesh`.
  - prova: `scripts/tactics3d/`
- `[x]` **3.** Praia, mata, falésia e costa com três águas — a ilha deixou de ser
  uma toalha verde, e a costa deixou de ser uma escada.
  - prova: capturas; `tools/gera_ilha.py` confere a própria ilha
- `[ ]` **4.** Silhueta própria e distinta para cada um dos 4 macrobiomas.
- `[ ]` **5.** Bloqueio visual de passagem entre biomas — ponte quebrada,
  portão, barreira de gelo.
- `[ ]` **6.** Destino bloqueado **continua visível na interface, com o motivo
  do bloqueio escrito**.
- `[?]` **7.** A lógica de desbloqueio. **É decisão do cliente, não da IA.**

## Bloqueios

| O que trava | Depende de |
|---|---|
| itens 4 a 7 | ~~**Pendência D**~~ — RESOLVIDA: são **25** regiões, agrupadas nos 4 macrobiomas em `MundoMapa.MACROBIOMAS` (medido em 29/10/2026) |

## O que NÃO faz parte deste processo

O grafo de rotas e travessia ([Processo-Mapa-Mundi](../Processo-Mapa-Mundi/Checklist.md)),
e o interior das vilas ([Processo-Cidades](../Processo-Cidades/Checklist.md)).

## Armadilha conhecida

**`MultiMesh` não tem culling por instância.** O conjunto inteiro é desenhado ou
não é. Se o mapa crescer, divida por região — senão a floresta inteira é
desenhada enquanto o jogador olha para o deserto.
