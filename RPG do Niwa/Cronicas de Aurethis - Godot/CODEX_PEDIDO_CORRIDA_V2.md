# Pedido ao Codex — corrida de cinco heróis, com a roupa deles

A entrega de 23/09/2026 (`art/herois_movimento_aprovacao/09-22/`) foi aceita e
ligada ao jogo em **onze** heróis: Alan, Bill, Bradesko, Gabideus, Juka, Kobbin,
Lu, Mirim, Reger, Thauan e Tico. Obrigado — o ciclo de oito fases é o que o
motor pedia, e as quatro direções vieram certas.

**Cinco ficaram de fora porque o personagem não é o mesmo da caminhada
aprovada.** Decisão do cliente (23/09/2026), depois de ver os pares lado a lado
em `capturas/corrida/os_16_andar_vs_correr.png`. Ligados assim, eles trocariam
de cabelo ou de roupa no instante em que começassem a correr.

| herói | na caminhada aprovada | na corrida entregue |
|---|---|---|
| **Niwa** (`niwa-correr-8q.png`) | cabelo preso em rabo de cavalo; óculos redondos de aro fino; quimono azul com lapela dourada | cabelo solto e esvoaçante; óculos escuros de lente cheia; faixa e padrão do quimono diferentes |
| **Lucca** (`lucca-correr-8q.png`) | chapéu de bruxo; manto vermelho com dourado; cristais verdes | sem chapéu; manto verde |
| **Léo** (`leo-correr-8q.png`) | escudo branco com emblema, na mão esquerda | sem escudo |
| **Ronin** (`ronin-correr-8q.png`) | roupa escura com cachecol azul-esverdeado e lança | armadura prateada de placas |
| **MV** (`mv-correr-8q.png`) | capa AZUL sobre a armadura | capa cinza |

## O que precisa

- As mesmas cinco folhas, no mesmo formato da entrega que deu certo: atlas
  2048x1280, oito colunas por quatro linhas (frente, perfil esquerdo, perfil
  direito, costas), célula de 256x320, oito fases de corrida própria.
- **A roupa, o cabelo e os adereços são os da folha de caminhada de cada um**
  (`art/herois_movimento_aprovacao/03-16/<heroi>-andar-v1.png`, e
  `01-alan`/`02-mirim` para os dois de fora). Se a corrida precisar mexer em
  alguma peça — capa que voa, cachecol que estica —, ela mexe; mas continua
  sendo a mesma peça, da mesma cor.
- Mesma estatura da caminhada. Na entrega anterior o boneco veio de 27% a 47%
  maior, e a Arte teve de reduzir folha por folha
  (`tools/recorta_corrida_herois.py`, que faz o recorte e deixa o relatório em
  `recorte-corrida.json`).
- Pé na linha **304** da célula, e não na borda de baixo (319).
- Alfa **binário** (o campo usa recorte por alfa; meio-termo é descartado), sem
  halo em volta da figura e sem restos da célula vizinha no atlas — a última
  entrega trazia de 3 a 747 pixels soltos por herói.
- Gravar como `<heroi>-correr-8q-v2.png` na mesma pasta. A v1 não se apaga.

## Enquanto não chega

Os cinco correm com a folha de ANDAR em cadência de corrida — é o que o motor
faz sozinho quando não existe folha própria (`UnitSprite3D.pose_do_ciclo`), e a
auditoria de movimento acusa isso como AVISO, de propósito.
