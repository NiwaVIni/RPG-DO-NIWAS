# Pedido ao Codex — caminhada de 8 quadros com corrida (16 heróis) e os 5 NPCs da história

Pedido do cliente (22/09/2026). A caminhada ainda parece rígida e deslizando. A regra de 13/09 continua valendo: gente só com arte desenhada. Então os quadros de heróis e NPCs vêm de você, e o motor (velocidade casada com a passada, transições, corrida) fica com a sessão ANIMAÇÕES.

Referência: os quadros de vídeo de Arc the Lad III que o cliente já mandou. A comparação é quadro a quadro.

## 1. Os 16 heróis — caminhada e corrida

- **Caminhada:** 8 quadros por ciclo, nesta ordem: contato → recuo (down) → passagem → elevação (up), primeiro com uma perna, depois com a outra.
- **Direções:** no mínimo 4 (frente, costas, perfil e as diagonais de frente/costas quando der). Os lados opostos saem por espelho. O ideal são 8.
- **Movimento secundário:** braços em oposição às pernas, leve balanço de quadril e ombro e um sobe-desce pequeno do corpo, que já vai desenhado no quadro.
- **Corrida:** ciclo próprio, com 8 quadros por direção. Corpo inclinado para frente, passada mais longa e um quadro com os dois pés no ar. Não é a caminhada acelerada.
- **Parada:** 1 quadro de desaceleração (o pé de trás chegando) antes de voltar ao parado.
- **Formato:** mesma roupa e mesma estatura de hoje, resolução HD (quadro de 256x320, pé em y=304), fundo transparente e sem sombra pintada.
- **Arquivos:** uma folha por herói em `art/herois_movimento_aprovacao/09-22/`, com o nome `<heroi>-andar-8q.png` e `<heroi>-correr-8q.png`. Uma linha por direção, 8 colunas.
- **Pendência antiga que isto resolve:** a passagem lateral do MV (`CODEX_PEDIDO_PASSAGEM_LATERAL_MV.md`).

## 2. Os 5 NPCs centrais (não jogáveis)

- **Poses:** parado com respiração, caminhada de 8 quadros no mesmo padrão acima e gestos de conversa (3 ou 4 quadros).
- **Rosto:** ajustável, com a cabeça numa camada ou em quadros separados, para trocar depois.
- **Fotos de referência dos rostos:** ficam em `art/referencias_rostos_npcs/`, FORA do git, porque são fotos de pessoas reais. O traço é estilizado, no mesmo desenho dos heróis, e não um retrato fotográfico.

| NPC | Conceito do cliente |
|---|---|
| **KishMaya (Kish)** | Estilo oriental. Líder de um templo muito famoso, quase uma deusa. Visual delicado, mas muito imponente. |
| **Amya** | Estilo oriental, como uma gueixa. Uma das mais importantes e famosas do lugar. |
| **Rossi** | Jovem nobre de alta classe, filho de rei. NÃO é mimado: é legal e carismático, mas firme. Postura e roupa de realeza. |
| **Alladin** | Dançarino renomado de um reino (qual reino será revelado depois). Movimento leve, com passos de dança na caminhada e nos gestos. |
| **Iago** | Comerciante andarilho muito renomado. Visual de viajante carregando mercadorias, mas com prestígio. |

- **Estilo:** mistura do futurista com o medieval e essência mágica, como o resto do elenco.
- **Arquivos:** `art/npcs_historia/<nome>-folha.png`.

## Quando chegar

A ANIMAÇÕES recorta em HD e liga os quadros ao motor novo de caminhada. O Diretor manda a captura ao cliente.
