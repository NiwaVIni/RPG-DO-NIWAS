# Especificação dos Interiores

**Data:** 30/09/2026 · **Origem:** as fotos de referência que o cliente mandou em
23/09/2026 · **Estado:** especificação escrita ANTES de desenhar, a pedido do
cliente, porque o que ele apontou não foi a execução — foi a leitura.

> **A regra que vale acima de tudo o que está escrito aqui:** desta referência
> saem **proporção, valor de luz, densidade e paleta**. Não sai forma, textura,
> objeto, arranjo literal nem nome. Cada peça citada é desenhada em código, do
> zero, como já é o resto do jogo. Ver ADR-002.

---

## 1. A foto que serve de medida

Das doze fotos que o cliente mandou, **uma** é interior: uma loja vista de cima,
com atendente, estante de mercadoria, barris, caixotes e balcão. Ela é a régua
deste documento. As outras onze são mapa-múndi (seis), rua de cidade (três) e
batalha (duas).

Ela foi **medida**, não olhada. Os números abaixo saíram de contagem de pixel
sobre a própria imagem (589 × 536), em valor de tela:

| Medida | Referência | A nossa sala hoje |
|---|---|---|
| Luminância mediana do quadro | **0,26** | 0,28 |
| Saturação mediana do quadro | **0,15** | **0,58** |
| Saturação no percentil 90 | 0,34 | 0,80 |
| Quanto do quadro passa de 0,6 de luz | **4,1 %** | 1,8 % |
| Parede | lum **0,32** / sat 0,13 | lum 0,31 / sat **0,48** |
| Piso | lum **0,18 a 0,28** / sat 0,22 | lum 0,30 / sat **0,60** |
| Móvel | lum 0,24 a 0,31 | — |

**O que os números dizem, em uma frase:** o cômodo da referência é quase
monocromático e a parede é mais clara que o chão; o nosso acerta o brilho e erra
a cor por **quatro vezes** de saturação, com parede e chão no mesmo valor.

E daí sai a regra que resume o interior inteiro:

> **A única coisa colorida na tela é a gente.** Cenário em cinza-oliva,
> personagem em laranja, vermelho e verde-água. É esse contraste que faz o
> jogador olhar para quem importa. Não é gosto: é o que a medição mostra.

---

## 2. A referência, elemento por elemento

Dezoito coisas aparecem nela. Uma linha cada, na ordem em que o olho as pega:

1. **Parede de reboco** claro e fosco, com mancha de umidade — é a superfície
   mais clara do cômodo.
2. **Faixa de pedra irregular** nas quinas e ao pé da parede, onde o reboco
   acabou.
3. **Papéis pregados** na parede, retangulares, claros, tortos, sem alinhamento
   entre si.
4. **Placa de madeira escrita**, pendurada, menor que os papéis e mais escura.
5. **Dois barris** encostados na parede, aduelas largas, o tampo à vista porque
   a lente está alta.
6. **Estante de madeira** de quatro prateleiras, encostada na parede da direita,
   mais alta que qualquer pessoa.
7. **Mercadoria cheia** na estante: potes, jarras, frascos, caixas — sem vão
   entre as peças.
8. **Etiquetas claras** na borda de cada prateleira, pequenas e repetidas.
9. **Fundo da estante escuro**, quase preto — é o buraco de sombra que faz a
   mercadoria clara se destacar.
10. **Balcão** baixo junto à parede esquerda, com um caixa em cima.
11. **Atendente sentado** atrás do balcão.
12. **Papelada e um livro** largados no tampo do balcão.
13. **Divisória** de madeira e vidro ao lado do balcão, meio transparente.
14. **Vaso com planta** de folha larga no canto de baixo, a única coisa verde.
15. **Três caixotes de ripa** empilhados no canto direito, **tortos**, cada um
    num ângulo diferente.
16. **Saco de pano** no chão, encostado nos caixotes.
17. **Piso de lajota irregular contínuo** — pedra pequena, junta escura, sem
    desenho de grade.
18. **Sombra oval escura** debaixo de cada pessoa e de cada móvel.

---

## 3. A câmera

| Item | Valor | Por quê |
|---|---|---|
| Inclinação | **50° a 55°** abaixo da horizontal | é o ângulo em que se vê o TAMPO do barril e do caixote e ainda se vê a FACE da estante. Mais alto vira planta baixa; mais baixo esconde o chão, que é metade do cômodo. |
| Projeção | perspectiva curta | a referência tem fuga, mas fraca: as linhas do fundo quase não convergem. |
| Enquadramento | **o cômodo inteiro, sem seguir ninguém** | a sala cabe no quadro; câmera que segue faz a sala escorregar. Já era a regra da casa e continua. |
| Borda do quadro | **cheia até os quatro lados** | na referência nunca se vê o fim do cenário nem vazio preto em volta. O que corta a sala é a moldura da tela, não o fim da geometria. |
| Altura visível | a parede do fundo toma **o terço de cima** do quadro | sem teto: a parede sobe e o quadro corta. |

---

## 4. Proporção — a medida é a pessoa

O personagem tem **1 H** e ocupa **24 % da altura do quadro**. Tudo é medido em H:

| Peça | Altura | Observação |
|---|---|---|
| caixote | **0,45 H** | dois empilhados batem no peito |
| saco | 0,30 H | |
| balcão | **0,55 H** | tampo na cintura |
| barril | **0,75 H** | tampo no ombro |
| vaso com planta | 0,70 H | |
| **estante** | **2,1 H** | passa da cabeça; é a peça que dá a altura do cômodo |
| pé-direito | 2,6 H | a parede acaba fora do quadro |

**O erro da nossa sala está aqui, e não no móvel:** hoje uma célula do piso é
mais larga do que o personagem é alto. Na referência a célula livre vale cerca
de **0,6 H**. Com célula grande demais, seis móveis encostados nas paredes
deixam o meio da sala vazio — e sala vazia lê como depósito, não como loja.

Conserto: **o piso perde a grade**. É a grade desenhada no chão que dá tamanho
aparente à célula. Chão contínuo de lajota pequena tira a régua do olho, e aí o
personagem volta a mandar na escala.

---

## 5. Densidade

| | Referência | A nossa sala hoje |
|---|---|---|
| Objetos à vista | **18** | 6 |
| Área aparente | ~6 × 5 células | 7 × 6 células |
| Objetos por célula | **0,6** | 0,14 |
| Células de parede ocupadas | **quase todas** | metade |
| Chão livre | uma faixa de passagem | **o meio inteiro** |

**Regras de densidade:**

- Toda célula encostada na parede tem alguma coisa, **ou** tem de propósito um
  vão que a passagem usa.
- Peça nunca fica sozinha: barril chama saco, caixote chama caixote.
- O meio da sala é **caminho**, não praça — de uma a duas células de largura.
- Peça pequena (saco, cesto, papel, etiqueta) não conta como móvel: ela é o que
  tira o ar de móvel arrumado em fileira.

---

## 6. Paleta, tirada da própria imagem

Cor de tela (não linear). Saturação máxima **0,22** em qualquer superfície de
cenário:

| Superfície | Cor | Luminância |
|---|---|---|
| reboco de parede | `#54534a` | 0,32 |
| pedra de quina | `#413e37` | 0,25 |
| lajota do piso | `#33312c` | 0,19 |
| junta do piso | `#22211c` | 0,13 |
| madeira de móvel | `#463f34` | 0,25 |
| aro de metal | `#4a4a45` | 0,28 |
| pano de saco | `#565045` | 0,31 |
| louça e papel (o mais claro) | `#8a8779` | 0,53 |
| fundo de estante (o mais escuro) | `#16161a` | 0,08 |

**Só três famílias são claras:** o papel, a louça e a luz que entra. Todo o
resto vive entre 0,13 e 0,32. Nada de cenário passa de 0,55.

---

## 7. Textura

**Parede** — reboco fosco com mancha larga e de baixo contraste; a variação é de
valor, nunca de matiz. Faixa de pedra irregular no rodapé e nas quinas, com
pedra de cerca de 0,25 da célula.

**Piso** — lajota irregular **contínua**: pedra de 0,3 a 0,4 da célula, formato
variado, junta escura e torta. O que está proibido é a grade — quadrado repetido
do tamanho da célula, junta reta, a mesma pedra carimbada.

**Madeira** — fibra reta e apagada; as ripas do caixote são vãos de verdade, e
não linha desenhada.

---

## 8. Luz e sombra

- **Uma** fonte clara, de cima e um pouco à frente; o resto é ambiente baixo.
- **Sem sombra projetada comprida.** A referência não tem sombra de móvel
  esticada no chão.
- **Sombra de contato oval** debaixo de tudo o que toca o chão — pessoa, barril,
  caixote, vaso. Escura (0,08) e curta.
- **Canto escurece.** O valor cai do meio do cômodo para os cantos; é isso que
  fecha a sala sem precisar de teto.
- O fundo da estante é o buraco preto do quadro, e é obrigatório: sem ele a
  mercadoria clara não tem contra o quê se destacar.

---

## 9. O kit de peças e as regras de composição

Peças reutilizáveis, para que as casas fiquem coerentes entre si. As marcadas
com ✔ já existem em `MoveisInterior`; as outras são desta rodada.

| Peça | Altura | Onde entra |
|---|---|---|
| `armario` `mesa` `barril` `vaso` `cesto` `banco` `cama` `arca` ✔ | 0,5 a 1,0 H | já existem |
| `estante_alta` | 2,1 H | encostada na parede, uma por sala |
| `caixotes` | 0,45 a 0,85 H | canto, sempre dois ou três, cada um torto |
| `balcao` | 0,55 H | junto de quem atende |
| `sacaria` | 0,30 H | ao pé de outra peça, nunca sozinha |
| `tonel` | 0,75 H | em par, encostado na parede |
| `planta` | 0,70 H | um canto por sala, no máximo |

**Regras de composição, na ordem em que se aplicam:**

1. **Encosta.** Móvel grande nasce na parede. Peça solta no meio do cômodo só se
   for mesa ou balcão.
2. **Nunca sozinho.** Toda peça grande leva uma pequena ao pé.
3. **Uma alta por sala.** A estante (ou o armário) é uma só: duas brigam.
4. **O caminho fica.** Da porta até quem fala há sempre passagem de uma célula.
5. **Torto é só de canto.** Caixote e cesto saem do eixo até 20°; móvel
   encostado na parede nunca — móvel torto na parede lê como casa saqueada.
6. **A sala se identifica pelo que se repete.** Loja repete mercadoria; taberna
   repete tonel e banco; corpo da guarda repete arca e arma.

---

## 10. As rodadas

O cliente pediu ciclo de captura, comparação e conserto. Cada rodada tem foto em
`capturas/`, comparação escrita com a referência e as **três** maiores
diferenças corrigidas — só essas.

| Rodada | O que se conserta | Prova |
|---|---|---|
| 1 | paleta e material, piso contínuo, densidade | `capturas/interiores_r1/` |
| 2 | o que a foto da rodada 1 mostrar | `capturas/interiores_r2/` |
| 3 | idem | `capturas/interiores_r3/` |

A sala da vez é o **Armazém do cais** (`selane_armazem`), porque é a nossa que
mais se parece com o que a foto mostra: quem atende, mercadoria e volume.
