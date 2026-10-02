# Integração de uma cena pintada: as camadas

**02/10/2026.** Como uma pintura entregue vira cena jogável. Vale para a cidade
e para a arena piloto, e para as que vierem depois.

---

## As quatro camadas, de trás para a frente

| | Camada | O que é | De onde vem |
|---|---|---|---|
| 1 | **Fundo pintado** | a cena inteira, chão, prédios, árvores, props | **pintura**, entregue pelo cliente |
| 2 | **Sprites** | grupo, moradores, bichos, baús abertos | código, como já é hoje |
| 3 | **Frente pintada** | o que passa **à frente** de quem anda: beiral, copa, viga, parapeito, barril do primeiro plano | **pintura**, entregue como PNG com transparência |
| 4 | **Interface** | caixa de fala, dica, nome do lugar | código, como já é hoje |

E, sem imagem nenhuma:

| | O que | Onde fica |
|---|---|---|
| — | **colisão** | continua saindo do mapa ASCII que já existe (`Vilas.gd`, `TerrainMaps.gd`) |
| — | **portas e gatilhos** | continuam saindo do mesmo lugar: `portas`, `entrada`, `saida`, `npcs` |
| — | **sombra oval** sob cada personagem | código, por sprite |

**Nada de dado se move.** A pintura substitui a *geometria*, não a planta. É por
isso que a base em perspectiva existe: ela é a projeção exata do mapa ASCII, e a
pintura feita por cima dela cai em cima da colisão sem ajuste manual.

---

## A camada da frente, e por que ela não é opcional

Num fundo chapado não existe "atrás": se o grupo anda por trás de um beiral, ele
é desenhado por cima dele e parece colado na parede. A camada 3 resolve o caso
comum — o que fica à frente **sempre** fica à frente, para qualquer posição do
grupo.

Ela cobre quase tudo: beiral, copa de árvore, viga, parapeito, barril do
primeiro plano. Fica de fora um caso só, o do objeto **alto e no meio do
caminho**, em que o grupo às vezes passa à frente e às vezes atrás — uma coluna,
um poste grosso. Para esses, duas saídas, da mais barata para a mais cara:

1. **Não ter nenhum**: a planta não põe objeto alto no meio da área andável. É a
   regra que a arena já segue (teto de 0,8 altura de pessoa).
2. **Recorte por linha de pé**: a peça vai para a camada da frente com uma
   **linha de corte** declarada em dados — "da linha Y para baixo, esta peça
   está à frente de quem pisa abaixo dela". Resolve coluna e poste com um número
   por peça.
3. **Máscara de profundidade**: uma segunda imagem, por pixel. É a solução
   completa, e é a única cujo custo eu ainda não sei estimar — por isso ela não
   entra no piloto.

**O piloto usa a 1 e a 2.** Se o cliente quiser a 3 depois, ela entra sem
desfazer nada do que estiver feito.

---

## O que a pintura precisa entregar

| Arquivo | O que é | Formato |
|---|---|---|
| `fundo.png` | a cena inteira | PNG opaco, do tamanho da base |
| `frente.png` | só o que passa à frente | PNG **com alfa**, do mesmo tamanho, alinhado pixel a pixel |

As duas **exatamente do mesmo tamanho** e no mesmo enquadramento. Se a frente
vier deslocada um pixel, o beiral descola da casa.

---

## Como a lente se comporta

A pintura é **maior que a tela** e **rola atrás do grupo**, presa nas bordas —
exatamente o que `MundoScreen` já faz no mapa-múndi, com `vista_da_arte()`,
zoom e trava de borda. É mecânica pronta e aprovada; a cena pintada reusa o
mesmo princípio em vez de inventar outro.

Quando a cena inteira couber na tela (é o caso da arena piloto, 1660 × 685), a
lente fica **parada** e a pintura aparece inteira, sem rolagem.

---

## Sombra oval: a regra

Sob **todo** sprite que toca o chão — grupo, morador, bicho, invocação. Oval
achatada, cor `#16161a`, alfa ~0,55, largura ~0,55 da largura do sprite, altura
~0,22 da largura. Ela **não** gira com a câmera e **não** projeta em parede: é
contato, não projeção.

É o item mais barato do guia inteiro e o de maior retorno — sem ele o sprite
flutua, com fundo pintado ou com geometria.

---

## O que fica de pé sem nenhuma pintura

Estas quatro melhorias valem para as cenas de hoje, em geometria, e são o
Passo 4:

1. sombra oval sob cada personagem;
2. ambiente e luz de preenchimento **quentes** em vez de azuis — é a causa
   medida de as cenas saírem frias, e é também o que faz a sombra projetada
   (que já está ligada) finalmente aparecer;
3. vinheta de canto;
4. props posicionados por regra: poste, placa, caixote e barril junto às paredes.

Nenhuma delas depende de arte nova, e todas melhoram a cena pintada também.
