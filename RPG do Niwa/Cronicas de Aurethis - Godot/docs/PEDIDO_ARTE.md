# Pedido de arte — o que falta para fechar as animações dos dezesseis

Estado em 02/09/2026. Este arquivo é o pedido; a referência visual de quem é
cada um está em `capturas/_elenco/referencia_pedido.png`.

## O buraco, em uma frase

Sete linhas de sprite fecham tudo: **cinco personagens não têm quadro de queda**
e **dois não têm quadro de magia com efeito**. Não é possível resolver com o que
existe, e vale dizer por que antes de pedir.

As folhas `art/codex_hd_sprites` têm dezesseis linhas, e doze estão em uso. As
quatro que sobram são de personagens femininas, e os cinco que precisam de queda
são homens — vestir o corpo de outra pessoa para ganhar um quadro trocaria um
defeito por um pior. Já foi tentado construir a queda girando o quadro de dano
noventa graus: a proporção batia, os pés assentavam, e mesmo assim estava errado,
porque a luz do desenho continua vindo de cima e denuncia a rotação. O cliente
reprovou, e a tentativa está documentada em `tools/corta_folhas.py`.

## O que pedir

### Cinco LINHAS INTEIRAS, 13 poses cada

| personagem | elemento · arma | traço | o que a arte atual mostra |
|---|---|---|---|
| **Kobbin** | Terra · espada de ferro | Muralha | cavaleiro de azul e ouro, capa vermelha, escudo azul com estrela |
| **Ronin** | Físico · espada longa | Contragolpe | cabelo laranja espetado, lenço vermelho, braços nus, lâmina larga |
| **Bill** | Físico · espada curva | Passo Leve | cabelo roxo escuro, armadura negra, capa vermelha, lâmina roxa |
| **Gabideus** | Físico · chicote | Vento | bandana e lenço azul-esverdeados, braços nus, calção branco |
| **Lucca** | Eco · livro | Sorte do Tolo | óculos, capa verde, carrega um LIVRO aberto |

### Dois quadros de MAGIA avulsos

| personagem | o problema |
|---|---|
| **Lu** | cavaleiro louro de escudo com cruz. A magia dele hoje é a pose parada, sem faísca nenhuma |
| **Bradesco** | duelista de cabelo preto e lâmina azul. Mesmo caso |

Se for mais fácil gerar linha inteira do que quadro avulso, gere linha inteira
para os dois também — o recortador aproveita o resto.

## Formato, medido nas folhas que já existem

| | valor |
|---|---|
| fundo | **branco opaco**, sem transparência |
| folha | 4 personagens por folha, 1536×1024 (uma é 1717×916 e funciona igual) |
| banda por personagem | 152 a 211 px de altura (mediana 181) |
| altura do corpo em pé | ~146 px (mediana medida) |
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
12. **derrota (caído no chão, corpo horizontal, visto de cima)**
13. vitória

## Três armadilhas que este projeto já pagou

**1. Vão entre poses.** Onde duas poses encostam, o recortador junta as duas numa
célula só. Aconteceu com a vespa do bestiário: duas vespas saíram numa imagem e a
pose de magia sumiu. Mínimo de 12 px de branco entre uma pose e a seguinte.

**2. Rastro do golpe colado no corpo.** Se o rastro da lâmina se soltar do
personagem, o recortador o trata como uma pose própria e todas as poses seguintes
saem deslocadas — nas linhas atuais isso acontece em quase todas, e o mapa de
cada linha teve de ser escrito à mão. O rastro deve TOCAR o corpo.

**3. Sombra no chão.** As folhas antigas trazem uma elipse escura sob os pés e as
HD não trazem. Tanto faz qual, mas que seja **a mesma escolha nas sete linhas**,
senão metade do elenco fica com sombra e metade não.

## Quando a arte chegar

Ponha as folhas em `art/codex_hd_sprites/` e me avise. O caminho já existe:

1. acrescento as linhas a `HD_ESCOLHIDOS` em `tools/corta_folhas.py`;
2. confiro peça por peça na tira ampliada, porque a ordem real nunca bate com a
   ordem prometida quando há rastro solto;
3. reaponto os heróis em `ArteImportada.ARQUETIPO_DE_HEROI`;
4. rodo o corte, o `--import` do Godot e as cinco suítes.

O que fecha quando isso entrar: **queda desenhada nos dezesseis** e **magia com
efeito nos dezesseis** — hoje faltam cinco da primeira e duas da segunda.
