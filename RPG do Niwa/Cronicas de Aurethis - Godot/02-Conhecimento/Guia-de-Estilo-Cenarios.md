# Guia de Estilo dos Cenários

**02/10/2026.** Vale para **toda** cena: cidade, interior, campo de batalha,
masmorra e mapa-múndi. Os números saíram de contagem de pixel sobre as fotos de
referência do cliente — nenhum deles foi escolhido por gosto.

> **A regra acima de todas.** Daqui sai proporção, valor de luz, densidade e
> paleta. Não sai forma, textura, objeto, arranjo literal nem nome. Cada peça é
> desenhada do zero, em código ou em pintura autoral. Ver ADR-002.

---

## 1. Duas paletas, e não uma

A referência tem **dois regimes de cor**, e tratá-los como um foi o engano que
este guia existe para desfazer.

| | **PEDRA** (cidade, interior, masmorra) | **NATUREZA** (batalha, mapa-múndi) |
|---|---|---|
| Saturação mediana | **0,15 a 0,20** | **0,40 a 0,45** |
| Luminância mediana | 0,26 a 0,36 | 0,22 a 0,35 |
| Quadro acima de 0,6 de luz | **4 % a 9 %** | **2 % a 3 %** |
| Calor (R − B) | **+0,04 a +0,09** | **+0,10 a +0,15** |

**O que une as duas é o calor.** Não existe nada frio na referência — nem a
água. Qualquer cena que meça R − B negativo está errada, não importa o resto.

### Paleta PEDRA

| Superfície | Cor | Lum | Sat |
|---|---|---|---|
| muro de pedra, ao sol | `#938a7a` | 0,55 | 0,17 |
| calçada clara | `#786d5e` | 0,43 | 0,21 |
| fachada de alvenaria | `#665e53` | 0,37 | 0,18 |
| penhasco / pedra bruta | `#59554c` | 0,34 | 0,14 |
| reboco de parede (interior) | `#515147` | 0,32 | 0,13 |
| lajota de piso (interior) | `#3b372c` | 0,22 | 0,24 |
| madeira de móvel | `#3f3e35` | 0,24 | 0,15 |
| **telha de barro** | `#6f5540` | 0,35 | **0,42** |
| **telhado de ripa** | `#604b36` | 0,31 | **0,43** |
| **porta e viga de madeira** | `#705b45` | 0,37 | **0,39** |
| louça, papel, pano (o claro) | `#8a8779` | 0,53 | 0,08 |
| vão, fresta, sombra funda | `#16161a` | 0,08 | 0,06 |
| **água parada** | `#192e35` | **0,17** | 0,52 |

**Duas leituras que valem mais que a tabela.**
A primeira: a pedra é dessaturada, **mas a madeira e a telha não são** — elas
são o acento quente de uma cidade de pedra, em 0,39 a 0,43 de saturação. Tirar a
cor delas deixa a cidade cinza-morta.
A segunda: **a água é escura.** Na referência ela está em 0,17 de luz; a
saturação alta dela só funciona porque o valor é baixo. Água saturada e CLARA
vira uma faixa de neon — é o defeito número um da nossa cidade hoje
(sat 0,64, calor **−0,235**).

### Paleta NATUREZA

| Superfície | Cor | Lum | Sat |
|---|---|---|---|
| **terra batida (o mais claro)** | `#89774c` | **0,47** | 0,45 |
| terra de caminho, na sombra | `#7c6e4e` | 0,43 | 0,37 |
| copa de árvore | `#646c38` | 0,40 | 0,48 |
| capim | `#474c2a` | 0,29 | 0,45 |
| paredão de rocha, em mata | `#48492e` | 0,28 | 0,37 |
| mata vista do alto (mundo) | `#343925` | 0,22 | 0,35 |
| trilha vista do alto (mundo) | `#5c5f47` | 0,37 | 0,26 |
| mar | `#26302d` | 0,18 | 0,20 |

**O caminho de terra é a superfície mais clara da cena**, e é ele que guia o
olho pelo campo. O capim é **oliva**, nunca esmeralda. E repare: até a **rocha**
de uma arena de mata puxa para o verde-oliva — num cenário de natureza nada fica
cinza neutro.

---

## 2. Luz: sempre do mesmo lado

| Item | Regra |
|---|---|
| Direção | **de cima, da frente e da ESQUERDA** — `rotation_degrees (-48, -38, 0)`. Já é a do jogo, e não muda em cena nenhuma. |
| Cor do sol | quente, `#fff0d6`, energia ~1,0 |
| **Luz de preenchimento** | **quente e fraca**, `#e0d2bd` a 0,20. Hoje ela é **azul** (`#adc2f0`), e é a primeira causa de a cena medir fria. |
| **Ambiente** | **quente e baixo**, `#5e5447` a 0,30. Hoje é **azul** (`#66708f` a 0,36) — e o ambiente é o que pinta tudo o que está na sombra, ou seja, a maior parte do quadro. |
| Sombra projetada | ligada, curta e mole. Existe hoje, mas o ambiente alto a apaga: baixar o ambiente é o que a faz aparecer. |
| **Sombra de contato** | **obrigatória**: oval de núcleo chapado (`#121214`, alfa 0,66, borda esfumada em poucos pixels) sob **tudo** que toca o chão. **FEITA em 02/10** para gente e bicho: ela já existia no código e não aparecia — estava coplanar com o pano de chão contínuo. Mede-se pela razão entre a luz sob o pé e a do chão ao lado: era 1,00 (sombra nenhuma), ficou **0,77**. Ela não sobe com o corpo e encolhe para 0,58 quando o pé sai do chão. Falta ainda sob móvel e prop. |
| Vinheta | os cantos do quadro escurecem ~15 %. |
| Highlight | **de 4 % a 9 % do quadro** passa de 0,6 em cena de pedra, 2 % a 3 % em cena de natureza. Hoje a cidade tem **0,3 %**: sem highlight não há sol, e sem sol tudo lê como maquete. |

---

## 3. Sujeira

Nenhuma superfície é de uma cor só. O mínimo, por superfície:

- **variação de valor** de ±12 % entre peças vizinhas da mesma matéria (uma
  pedra mais clara que a outra, uma telha mais escura que a vizinha);
- **mancha larga** de umidade ou fuligem, de baixo contraste, sem matiz próprio;
- **junta escura e torta** — nunca reta, nunca do tamanho da célula;
- **desgaste onde se pisa**: o meio do degrau e da soleira é mais claro.

O que está proibido: a mesma peça carimbada no mesmo lugar de cada célula. Se o
olho acha a grade, a textura está errada — não importa quão boa ela seja de
perto.

---

## 4. Densidade mínima de props

| Cena | Mínimo | Obrigatórios |
|---|---|---|
| **Rua de cidade** | 1 objeto a cada 2 células de chão | poste, placa pendurada sobre a rua, caixote ou barril encostado na parede, árvore ou vaso, escada ou degrau, cerca junto à água |
| **Interior** | **0,30 peça por célula** (a referência tem 0,6) | 1 peça alta a cada 45 células, janela com chão livre embaixo, peça no primeiro plano, papel ou louça clara |
| **Campo de batalha** | 1 objeto a cada 3 células | árvore de copa cheia, moita, pedra solta, tronco caído — **nenhum deles do tamanho de uma pessoa** |
| **Masmorra** | 1 a cada 4 células | estalagmite, escombro, poça, tocha |

**Nada fica sozinho:** peça grande sempre leva uma pequena ao pé. **Nunca se vê
a borda do cenário:** o lugar continua para fora dos quatro lados do quadro, e
quem corta é a moldura da tela.

---

## 5. Câmera

| Cena | Inclinação | Distância | Observação |
|---|---|---|---|
| Rua de cidade | **55° a 62°** | mira meio corpo acima do chão | alta o bastante para ver a rua, baixa o bastante para ver a FACHADA |
| Interior | **46°** (medida na foto: 50–55°, corrigida pela mira alta) | 6,1, ou raio do cômodo × 1,32 | enquadra o cômodo, não segue ninguém |
| Campo de batalha | **35° a 40°** | segue a unidade da vez | rasa de propósito: aqui o que se lê é a ALTURA do terreno |
| Mapa-múndi | pintura em tela cheia | zoom 1,9 | sem lente 3D |

**Resolução.** O mundo é desenhado num `SubViewport` rebaixado por fator
**inteiro** (`stretch_shrink` de 1 a 4, alvo de 360 linhas). Fator quebrado dá
pixel retangular e a imagem cintila ao girar a câmera. Pintura entregue para
integração deve vir em **1280 × 720** ou múltiplo inteiro disso.

---

## 6. Escala — a medida é a pessoa

O personagem tem **1 H**, que são **1,31 unidades de mundo** e **~105 a 115 px**
de altura de sprite. Na tela ele ocupa:

| Cena | Altura do boneco no quadro |
|---|---|
| Rua de cidade | **~19 %** |
| Interior | **~24 %** |
| Campo de batalha | ~14 % |

| Peça | Altura | | Peça | Altura |
|---|---|---|---|---|
| **porta** | **1,4 H** | | balcão | 0,55 H |
| estante / armário | 2,1 H | | caixote | 0,45 H |
| barril, tonel | 0,75 H | | saco | 0,30 H |
| vaso com planta | 0,70 H | | pé-direito | 2,6 H |
| **pedra de arena** | **até 0,8 H** | | andar de prédio | 1,8 H |

**Duas armadilhas medidas, e as duas são de jogabilidade:**

1. **Porta menor que gente.** Os nossos vãos de fachada estão em ~0,6 H; a
   referência tem 1,4 H. Porta menor que quem entra por ela transforma a casa em
   maquete.
2. **Pedra que esconde o jogador.** Na Cidadela do Coração de Cinza a rocha
   chega a **3 H**. Nenhum obstáculo de arena pode passar de **0,8 H** — acima
   disso ele esconde um personagem, e o jogador perde a peça dele atrás do
   cenário.

---

## 7. O que este guia NÃO decide

- **Se o cenário vira pintura** ou continua geometria. Ver
  `PROPOSTA_INTERIORES_PINTADOS.md`; a decisão é do cliente.
- **A altura nas arenas** (relevo contra fundo plano) — pergunta aberta, com
  duas saídas a propor no Passo 3.
- **Onde moram as fotos de referência.** Elas estão fora da árvore, em
  `Pictures\WOLRD MAP\`, e continuam fora até o cliente dizer o contrário: são
  capturas de um jogo comercial, e deste guia só atravessam medidas e palavras.
