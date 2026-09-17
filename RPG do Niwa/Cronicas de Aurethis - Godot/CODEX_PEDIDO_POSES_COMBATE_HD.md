# Pedido ao Codex — poses de COMBATE em HD para os 15 heróis

Pedido do cliente (16/09/2026). A caminhada e o parado já estão em HD. As poses de combate (guarda, golpe, dano, magia, queda) continuam na resolução antiga (128×160): o traço perde nitidez quando o herói sai do parado para o ataque.

O **Mirim** já tem tudo isso em HD, e é o modelo a seguir: `art/herois_movimento_aprovacao/02-mirim/`. O recorte e o jogo já leem esse formato.

Estado atual de cada herói, com a caminhada HD na primeira coluna como referência de roupa e escala: `capturas/pedido_combate_hd/estado_atual.png`.

## Heróis

Ronin, Lu, Reger, Bradesko, Tico, Bill, Kobbin, Juka, Thauan, Alan, MV, Lucca, Léo, Gabideus e Niwa. O Mirim não entra.

Se não der para entregar todos de uma vez, a ordem é a da lista: os cinco primeiros têm defeito visível hoje (ver "Por herói").

## Formato — três folhas por herói, igual ao Mirim

Cada folha é 4×4: **4 linhas de direção** e **4 colunas de pose**.

- **Linhas, nesta ordem:** FRENTE, ESQUERDA (olhando para a esquerda), DIREITA (olhando para a direita), COSTAS.
- **Pasta:** `art/herois_movimento_aprovacao/03-16/`.

| Arquivo | Coluna 1 | Coluna 2 | Coluna 3 | Coluna 4 |
|---|---|---|---|---|
| `<nome>-guarda-dano-v1.png` | parado de combate (em guarda) | defesa (bloqueando) | dano (levando o golpe) | esquiva |
| `<nome>-golpe-magia-v1.png` | preparo (arma recolhida) | impulso (meio do golpe) | golpe (impacto) | magia (conjurando) |
| `<nome>-queda-vitoria-v1.png` | tombando | caído (deitado no chão) | vitória A | vitória B |

## Regras (cada uma veio de um defeito real)

1. **Resolução:** ~310 px por quadro, como as folhas de caminhada. Fundo transparente com alfa de verdade, sem xadrez pintado.
2. **Sem sombra pintada** embaixo dos pés, em nenhuma pose: o jogo desenha a sombra. (Tivemos de apagar sombra de Ronin, Léo e Gabideus.)
3. **Mesma estatura e mesma cabeça** em todas as poses e na caminhada. (O golpe do Ronin veio com a cabeça 25% menor, e ele encolhia ao atacar.)
4. **Pés na mesma linha** em todos os quadros de uma mesma linha da folha. Nada solto abaixo dos pés: um fiapo de pixel embaixo da guarda do Léo o deixava 29 px no ar.
5. **Efeitos dentro do quadro e encostados no corpo:** rastro, faísca, clarão. Nada cortado na borda. (O dano de Gabideus e Niwa veio com pedaço do rastro do golpe cortado.)
6. **Perfil de verdade** nas linhas ESQUERDA e DIREITA, com o corpo virado para o lado da linha. **Confira que as duas não estão trocadas.** (A caminhada do Gabideus veio trocada, e ele andava de costas para o passo.)
7. **Queda desenhada DEITADA.** Postura não sai de rotação: corpo em pé girado continua lendo como em pé.
8. **Poses no ar** (dano com recuo, salto, magia flutuando) podem sair do chão, mas **anote no LEIA-ME quais estão no ar**. O resto pisa na linha.
9. **Mesma roupa, arma e cabelo da caminhada HD** (1ª coluna da captura). Ronin: armadura prateada, echarpe verde e cabelo escuro.
10. **Dano:** o impacto vem da FRENTE do herói, de onde o inimigo bate.

## Por herói

- **Ronin:** golpe na mesma escala da guarda. É uma lança de verdade (estocada, salto e perfuração).
- **Lu, Reger e Bradesko:** hoje o combate foi desenhado de frente, mesmo quando o jogo pede perfil. Precisam de perfil de verdade nas linhas esquerda e direita.
- **Tico:** no dano, o impacto vem de trás; tem de vir da frente.
- **Gabideus:** conferir esquerda e direita (a caminhada veio trocada).
- **Todos:** conferir as regras 2 a 5.

## Entrega

Grave as três folhas por herói e um `LEIA-ME.md` na mesma pasta, dizendo quais quadros estão no ar. Não apague nada que já existe.

## Quando chegar

A Arte recorta em HD (256×320, pé na linha 304), com a mesma ferramenta das folhas do Mirim. Depois liga cada herói na tabela de folha completa, roda TacticsTests e AuditoriaMovimento e manda ao cliente a captura antes e depois.
