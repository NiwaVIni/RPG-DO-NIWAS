> Era `docs/BESTIARIO.md`, movido em 11/09/2026. O que está em aberto está no
> [Checklist](Checklist.md) ao lado.

---

# O bestiário de Aurethis — 50 criaturas e 10 chefes

Este documento é o **desenho**: quem são os bichos, o que cada um faz em campo e
por que ele existe. Os números vivem em `data/enemies/*.tres` e são conferidos
por `tests/BalancoTests.tscn`; a arte é pedida em `docs/PEDIDO_ARTE.md`.

## A conta

|                        | antes | agora |
|------------------------|------:|------:|
| fichas de criatura     |    25 |    50 |
| fichas de chefe        |     2 |    10 |
| famílias               |     8 |    24 |

Chefe aqui não é "o comum com mais vida": **cada chefe tem família própria e um
par de golpes que só ele tem**. Um chefe que usa o truque do bicho comum não é
um chefe, é um comum grande — o bestiário antigo tinha exatamente esse defeito,
com os três Colossos dividindo `pisada` e `arremesso` com tudo mais.

## De onde vêm os bichos

Do folclore de ilha e de mar — afogados, cardume, esporo, alcateia — e do que a
própria Aurethis já tem no mapa: praia, mata, falésia, mina, enseada. O Manual
de Monstros do D&D serviu de **referência de tipos** (o que é um enxame, o que é
um construto, como se separa um morto-vivo de um espírito); nada de texto nem de
ficha foi copiado de lá, e não precisava ser: o grosso do bestiário clássico é
folclore de domínio público.

## As oito famílias que já existiam

| família | papel dominante | resiste | sofre | passo |
|---|---|---|---|---|
| Ecos | mágico | Eco (imune), Físico | Luz | 3 |
| Espíritos Elementais | mágico | Gelo | Brasa | 4 |
| Geleiformes | comum | Gelo (imune) | Brasa | 3 |
| Feras da Maré | rápido | Gelo, Brasa | Eco | 5 |
| Wyrms | mini-chefe | Brasa (imune) | Gelo | 4 |
| Guardiões de Pedra | tanque | Terra (imune), Físico | Gelo | 2 |
| Trapaceiros das Sombras | rápido | Sombra | Luz | 5 |
| Chefes (Colossos) | chefe | Físico, Terra | Eco | 3 |

## As oito famílias novas — 25 criaturas

**Vespário** · mata · passo 5 · resiste Brasa, sofre Gelo
Enxame que não fecha distância: ferroa e sai. O par de golpes dela é
`ferroada` (colado, veneno) e `zumbido` (área, lentidão).

| criatura | nível | papel |
|---|---:|---|
| Larva de Casca | 3 | comum |
| Vespa Batedora | 6 | rápido |
| Vespa Rainha | 13 | mini-chefe |

**Alcateia da Névoa** · mata alta · passo 6 · resiste Gelo, sofre Luz
O passo mais longo do bestiário. Existe para ensinar o jogador que recuar
não é sempre resposta.

| criatura | nível | papel |
|---|---:|---|
| Filhote Faminto | 2 | comum |
| Lobo da Névoa | 7 | rápido |
| Alfa de Névoa | 12 | mini-chefe |

**Asas da Falésia** · falésia · passo 5 · resiste Físico, sofre Eco
Voa: o alcance dela é 2 e o passo não respeita o desnível da falésia.

| criatura | nível | papel |
|---|---:|---|
| Morcego Sanguíneo | 4 | rápido |
| Estrige da Falésia | 9 | mágico |
| Grito de Asa | 11 | suporte |

**Afogados** · enseada · passo 2 · resiste Gelo (imune), Sombra; sofre Luz
Lentos e duros. São a parede que anda, e a única forma de perdê-los de vista
é subir.

| criatura | nível | papel |
|---|---:|---|
| Afogado Raso | 6 | comum |
| Afogado de Coral | 11 | tanque |
| Timoneiro Afogado | 15 | mini-chefe |

**Ossada** · mina · passo 4 · resiste Sombra, Físico; sofre Luz, Terra
Barata e numerosa: o encontro de Ossada é sempre de quatro ou mais.

| criatura | nível | papel |
|---|---:|---|
| Ossada Rasa | 3 | comum |
| Ossada Armada | 8 | comum |
| Ossada Coroada | 14 | mágico |

**Fungos da Mata** · mata baixa · passo 1 · resiste Terra, Sombra; sofre Brasa
Não anda quase nada e não precisa: o alcance de esporo é 4, e o mal dele
fica no chão depois que ele morre.

| criatura | nível | papel |
|---|---:|---|
| Chapéu Cinzento | 4 | comum |
| Sopro de Mofo | 10 | mágico |
| Mãe-Esporo | 13 | suporte |

**Cardume** · praia e raso · passo 5 · resiste Gelo (imune); sofre Brasa
Fraco sozinho, e nunca aparece sozinho.

| criatura | nível | papel |
|---|---:|---|
| Lambedor de Casco | 2 | comum |
| Bote Prateado | 7 | rápido |
| Peixe-Lanterna | 12 | raro |

**Salteadores da Enseada** · vila e estrada · passo 4 · resiste Físico; sofre Eco
Gente. São os únicos inimigos do jogo que usam arma de verdade, e os únicos
que o jogador podia ter sido.

| criatura | nível | papel |
|---|---:|---|
| Rapina | 5 | comum |
| Besteiro de Enseada | 9 | mágico |
| Capanga de Porão | 12 | tanque |
| Rompe-Cais | 16 | mini-chefe |

## Os dez chefes

Cada um com família própria, dois golpes próprios e uma tabela de resistência
própria. A ordem abaixo é a de nível, que é a ordem em que o jogo os apresenta.

| # | chefe | nível | o que ele cobra do jogador |
|---:|---|---:|---|
| 1 | Grahl, o Alfa de Névoa | 12 | fecha distância em um turno; não dá para resolver de longe |
| 2 | Kaelor, o Contramestre | 11 | chama capangas; matar o chefe primeiro é a resposta errada |
| 3 | Colosso Elite | 12 | a parede: só cai pela via mágica |
| 4 | Vhorn, o Rei-Vespa | 13 | veneno em área todo turno; obriga a espalhar a formação |
| 5 | A Boca da Enseada | 14 | engole quem estiver na água; o terreno é o inimigo |
| 6 | A Mãe-Esporo Antiga | 15 | cura os próprios bichos; tem de morrer antes deles |
| 7 | A Coroa Afogada | 16 | ressuscita o que já caiu, uma vez por corpo |
| 8 | O Cantor de Pedra | 18 | silencia: a batalha vira braço puro |
| 9 | Colosso Ancestral | 20 | tudo do Elite, e agora ele corre |
| 10 | Ysbra, a Wyrm Branca | 22 | a única que resiste a gelo E a brasa |

## O que a tela mostra hoje

Duas coisas foram feitas para as dezesseis famílias novas não chegarem ao campo
como cópias:

**Duas silhuetas procedurais novas.** `alcateia` (quadrúpede de perfil, corpo
deitado sobre quatro hastes) e `ossada` (esqueleto, com vão entre as costelas —
o único contorno do bestiário com fundo aparecendo no meio do peito). Existem
porque um teste cobra o teto de **três famílias por contorno**, e sem elas a
forma da Fera da Maré servia a cinco. O teto era a parte certa; afrouxá-lo teria
sido mover o número para caber no trabalho já feito.

**Retinta por família e por nível.** A folha de contato pegou o que nenhuma
suíte pegava: seis linhas seguidas com exatamente o mesmo lobo, porque Alcateia
e Cardume caem os dois em `mons_lobo` e a arte desenhada não varia por bicho.
Agora cada família emprestada recebe o matiz da paleta própria dela, com o
valor de cada pixel preservado (o sombreado mora no valor), e dentro da família
o nível clareia ou escurece dentro de uma faixa estreita.

## O que ainda falta

**O contorno.** Retinta separa cor, e cor é a primeira coisa que a distância
come. Quando a câmera afasta, a Alcateia e o Cardume voltam a ser o mesmo bicho
— porque são o mesmo desenho. **Nenhum dos dez chefes tem corpo próprio**, e um
chefe é o fim de um trecho inteiro visto de perto e sozinho.

O pedido está em `docs/PEDIDO_ARTE.md`, com as dezesseis folhas em ordem de
valor e no formato já medido: uma linha por criatura, nove poses — frente,
costas, perfil, perfil alternado, guarda, golpe, dano, derrota, magia.
