# Pedido ao Codex — caminhada de FRENTE e de COSTAS com passada visível

Decisão do cliente (16/09/2026): a movimentação precisa mexer as pernas corretamente em todas as direções. O perfil de todos os heróis já dá passada clara. De frente e de costas, estes seis quase não mostram o passo:

| Herói | Folha atual | Parecido contato A × contato B (metade de baixo) |
|---|---|---|
| MV | `mv-andar-v1.png` | frente 0,85 · costas **0,93** |
| Reger | `reger-andar-v1.png` | frente **0,89** · costas 0,83 |
| Lucca | `lucca-andar-v1.png` | frente 0,82 · costas 0,85 |
| Niwa | `niwa-andar-v1.png` | frente 0,76 · costas 0,86 |
| Juka | `juka-andar-v1.png` | frente **0,92** · costas 0,87 |
| Gabideus | `gabideus-andar-v1.png` | frente **0,92** · costas 0,85 |

Quanto mais perto de 1, mais os dois contatos são o mesmo desenho, ou seja, a perna não alterna. Nos de túnica ou capa longa (MV, Reger, Lucca, Niwa) a roupa cobre o passo; em Juka e Gabideus o pé quase não sai do lugar.

Captura dos quadros de hoje: `capturas/pedido_caminhada/frente_costas_hoje.png`.

## O que precisa

- A mesma folha de hoje (`art/herois_movimento_aprovacao/03-16/<nome>-andar-v1.png`), 4 linhas × 4 colunas: frente, esquerda, direita, costas; contato A, passagem, contato B, passagem.
- Só as linhas de FRENTE e COSTAS mudam: o pé da frente claramente adiante no contato A e o outro no contato B. Em túnica ou capa, a barra abre ou a bota aparece embaixo dela.
- Mesma roupa, mesma estatura, mesma resolução (~310 px por quadro), fundo transparente e sem sombra pintada.
- Gravar como `<nome>-andar-v2.png` na mesma pasta; a v1 não é apagada.

## Quando chegar

A Arte recorta em HD (`ESCALA_HD=2 python tools/recorta_caminhada_herois.py`), roda TacticsTests e AuditoriaMovimento e manda a captura ao cliente.
