# Pedido de arte — o que ainda melhoraria as animações dos dezesseis

Estado em 02/09/2026. Referência visual de quem é cada um:
`capturas/_elenco/referencia_pedido.png`. Estado completo das nove poses:
`capturas/_elenco/decidir.png`.

## Primeiro, o que NÃO falta mais

Este arquivo já pediu sete linhas inteiras. **Cinco delas deixaram de ser
necessárias**, e vale dizer como, porque a solução tem um custo que só aparece
escrito:

- **as cinco quedas** (Kobbin, Ronin, Bill, Gabideus, Lucca) passaram a usar
  corpos caídos DESENHADOS, emprestados de linhas HD que ninguém do elenco usa,
  com a cor trocada para a paleta de cada um — ver `QUEDA_EMPRESTADA` em
  `tools/corta_folhas.py`;
- **as duas magias sem efeito** (Lu, Bradesco) passaram a ser a pose neutra com
  o rastro órfão da própria linha devolvido por cima — ver `compor`.

Hoje **os dezesseis têm as nove poses no disco** e nada é inventado em tempo de
jogo.

## O que ainda melhoraria, em ordem de valor

### 1. Cinco quedas próprias — o único item com defeito visível

As cinco quedas são corpo de outra pessoa recolorido. Duas consequências:

- **Gabideus e Lucca dividem a mesma pose**, mudando só a cor. Num quadro que
  aparece por dois segundos quando alguém cai, passa; lado a lado, não.
- o corpo não tem o que distingue cada um: o **Ronin** tem braços nus e o corpo
  emprestado usa armadura; o **Lucca** usa óculos, que não aparecem.

Cinco quedas desenhadas resolvem os dois. É o que eu pediria primeiro.

### 2. Duas magias próprias — melhoria, não defeito

A magia da Lu e do Bradesco é a pose parada com um rastro colado por cima. Lê
como conjuração e usa arte do próprio personagem, mas o gesto é neutro: eles não
fazem nada com as mãos. Um quadro desenhado daria a eles o que o Kobbin tem — o
clarão dourado com pose própria.

### 3. Linhas HD para os cinco de arte antiga — o item mais caro e menos urgente

Kobbin, Ronin, Bill, Gabideus e Lucca ainda usam as folhas originais. Não é
defeito: a arte antiga deles tem magia FORTE (clarão dourado, meia-lua roxa,
redemoinho verde) que as linhas HD não trazem. Só vale pedir se você quiser o
elenco todo no mesmo acabamento.

## Formato, medido nas folhas que já existem

| | valor |
|---|---|
| fundo | **branco opaco**, sem transparência |
| folha | 4 personagens por folha, 1536×1024 (uma é 1717×916 e funciona igual) |
| banda por personagem | 152 a 211 px de altura (mediana 181) |
| altura do corpo em pé | ~146 px |
| poses por linha | **13**, da esquerda para a direita |
| vão entre poses | **mediana 25 px; nunca menos que 12** |

### A ordem das 13 poses

1. parado, de frente
2. parado, de frente (segundo quadro)
3. de costas
4. de perfil
5. de perfil (segundo quadro do mesmo lado)
6. caminhando A
7. caminhando B
8. preparo do ataque
9. impacto do ataque
10. **magia — precisa de efeito visível** (aura, faísca, rastro colorido)
11. dano (levando o golpe)
12. **derrota (corpo caído, horizontal, visto de cima)**
13. vitória

## Quatro armadilhas que este projeto já pagou

**1. Vão entre poses.** Onde duas poses encostam, o recortador junta as duas numa
célula só. Foi assim que a vespa do bestiário entrou no jogo com duas vespas
numa imagem e sem magia. Mínimo de 12 px de branco.

**2. Rastro do golpe colado no corpo.** Se o rastro se soltar, o recortador o
trata como pose própria e desloca todas as seguintes — foi o que fez o Niwa
conjurar parado e atacar conjurando. O rastro deve TOCAR o corpo.

**3. Sombra no chão.** As folhas antigas trazem elipse sob os pés e as HD não.
Tanto faz qual, desde que seja a mesma em todas as linhas do pedido.

**4. A queda tem de ser DESENHADA deitada.** Quatro tentativas de construí-la
transformando um quadro de pé foram reprovadas — girar o dano, achatar as
costas, girar as costas, montar em faixas. A terceira tinha corpo horizontal e
proporção idêntica à das quedas desenhadas, e mesmo assim estava errada: um
corpo ereto girado continua ereto, ombros alinhados e capa lisa. **Postura não
sai de rotação**, e nenhum número acusa isso — só o olho.

## Quando a arte chegar

Ponha as folhas em `art/codex_hd_sprites/` e me avise:

1. acrescento as linhas a `HD_ESCOLHIDOS` em `tools/corta_folhas.py`;
2. confiro peça por peça na tira ampliada, porque a ordem real nunca bate com a
   prometida quando há rastro solto;
3. reaponto os heróis em `ArteImportada.ARQUETIPO_DE_HEROI` e apago as entradas
   correspondentes de `QUEDA_EMPRESTADA`;
4. rodo o corte, o `--import` do Godot e as cinco suítes.
