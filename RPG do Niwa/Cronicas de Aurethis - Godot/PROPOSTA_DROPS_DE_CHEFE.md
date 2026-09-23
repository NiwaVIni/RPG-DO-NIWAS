# Proposta: o que cada chefe deixa ao cair

Para o cliente aprovar. **Nada disto está aplicado**: `Espolio.DE_CHEFE` continua
vazia, e o caminho já funciona (a batalha pergunta a ela, o que vier vai para o
baú, para a bolsa de esferas ou para a bolsa de itens). Aprovada a lista, é
escrever as dez linhas e nada mais muda.

## A régua que usei

1. **Um chefe deixa UMA peça e esferas.** A peça é a lembrança do encontro; as
   esferas são o que faz o jogador voltar à rede logo depois de vencer.
2. **A peça combina com o que o chefe É**, não com o nível dele — quem afoga
   deixa algo de água, quem é de pedra deixa placa.
3. **Esfera de Habilidade só de chefe, mini-chefe e raro.** É ela que abre
   técnica. O chefe já deixa 3 pela regra geral (`Esferas.de_inimigo`); a lista
   abaixo é o que vem ALÉM disso.
4. **Nada que cure** (ADR-018).
5. Onde escrevi *(peça nova)*, o item ainda não existe no `Armory` — se o
   cliente aprovar, eu crio com a mesma régua de pontos por grau.

## A lista

| Chefe | Nível | Deixa | Por quê |
|---|---|---|---|
| Grahl, o Alfa de Névoa | 8 | `bota_de_estrada` + 1 Esfera de Velocidade | O primeiro chefe: a matilha corre, e o prêmio é andar mais |
| Kaelor, o Contramestre | 11 | `carabina_ferro` + 1 Esfera de Força | Arma de gente do porto, no capítulo do porto |
| Colosso Elite | 12 | `cota_de_malha` + 1 Esfera de Defesa | Ele é a parede; o prêmio é virar parede |
| Vhorn, o Rei-Vespa | 13 | `anel_de_cobre` ×2 + 1 Esfera de Velocidade | O enxame é rapidez, não peso |
| A Boca da Enseada | 14 | `manto_de_eco` + 1 Esfera de Magia | Sobreviver ao que engole vira resguardo |
| A Mãe-Esporo Antiga | 15 | `broche_de_foco` + 1 Esfera de Magia | O esporo é veneno mágico; o prêmio conjura |
| A Coroa Afogada | 16 | *(peça nova)* Coroa Afogada, acessório grau 3 + 1 Esfera de Defesa | A coroa do chefe na cabeça de quem o venceu |
| O Cantor de Pedra | 18 | `cajado_runico` + 2 Esferas de Magia | A nota que silencia vira foco |
| Colosso Ancestral | 20 | `couraca_de_placas` + 1 Esfera de Defesa | A peça mais pesada do jogo, do chefe mais pesado |
| Ysbra, a Wyrm Branca | 22 | *(peça nova)* Lâmina de Geada, arma grau 4 + 2 Esferas de Habilidade | O último: a única arma grau 4 além do Fio de Aurethis |

## O que isso faz com a economia

- Dez chefes deixam, somados, **cerca de 40 esferas** (30 pela regra geral, ~11
  pela lista). Uma árvore inteira de um herói pede ~31 esferas, das quais 5 de
  Habilidade — então vencer todos os chefes fecha **uma** rede, não dezesseis.
- As duas peças novas seriam as únicas fora do balcão, o que dá ao chefe uma
  recompensa que **não se compra**. Se o cliente preferir, troco as duas por
  peças já existentes e nenhum código muda.

## O que preciso do cliente

1. A lista acima serve?
2. Pode haver equipamento que só cai de chefe (as duas peças novas), ou tudo
   tem de estar à venda em alguma cidade?
