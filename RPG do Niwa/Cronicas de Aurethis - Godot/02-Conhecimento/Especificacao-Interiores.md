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

Peças reutilizáveis, para que as casas fiquem coerentes entre si. A lista viva é
`MoveisInterior.TIPOS`; esta tabela é o que cada família faz, e se confere
contra ela.

| Família | Peças | Onde entra |
|---|---|---|
| **base** | `armario` `mesa` `barril` `vaso` `cesto` `banco` `cama` `arca` `trono` `mesa_comprida` | o móvel comum de qualquer cômodo |
| **loja** (30/09) | `estante_alta` `caixotes` `balcao` `tonel` `sacaria` | o que diz que ali se guarda e se vende |
| **ofício** (06/10) | `tear` `rede` `bigorna` `forno` `alambique` `mo` `bancada` `tina` `ervas` `armas` `sino` `poco` | o que diz QUAL é a casa |

> **Correção de 07/10.** Esta tabela listava uma peça `planta` que **nunca
> existiu** em `MoveisInterior`, e não listava nenhuma das doze de ofício, que
> já estavam no código. Documento que descreve peça inexistente é pior que
> documento incompleto: manda alguém usar um nome que cai no `_:` do `montar` e
> vira uma arca, calado.

**Regras de composição, na ordem em que se aplicam:**

1. **Encosta.** Móvel grande nasce na parede. Peça solta no meio do cômodo só se
   for mesa, balcão ou **a peça de ofício** (regra 7).
2. **Nunca sozinho.** Toda peça grande leva uma pequena ao pé.
3. **Uma alta por sala.** A estante (ou o armário) é uma só: duas brigam.
   Nenhuma peça de ofício é alta, de propósito — elas ocupam a altura do meio.
4. **O caminho fica.** Da porta até quem fala há sempre passagem de uma célula.
5. **Torto é só de canto.** Caixote e cesto saem do eixo até 20°; móvel
   encostado na parede nunca — móvel torto na parede lê como casa saqueada.
6. ~~**A sala se identifica pelo que se repete.**~~ **MEDIDA E FALSA (06/10).**
   Era a regra em vigor, e foi ela que produziu o defeito: 35 das 38 salas
   repetindo arca, armário, banco, barril, caixotes, cesto, mesa, sacaria e
   tonel — a taberna com a mesma mobília da botica. **Repetir identifica o
   GÊNERO ("é um interior"), nunca o indivíduo.** Substituída pelas duas
   abaixo.
7. **Uma peça de ofício por sala, e nenhuma em mais de quatro salas.** O teto é
   o que faz o trabalho: sem ele, "toda sala tem uma" se satisfaz pondo a mesma
   peça nas 38. Com 38 salas e no máximo 4 cada, ficam forçados ao menos dez
   ofícios distintos em cena. Cobrado em `CenariosTests`, seção
   `[a peca por oficio]`.
8. **A peça de ofício ocupa o centro e carrega um acento CLARO.** As duas metades
   importam, e a segunda é a que decide. Medido em 06/10 com dois pilotos na
   mesma ilha central e na mesma câmera: a **mó** centrada continuou ilegível
   (pedra cinzenta sobre chão de pedra); o **alambique** centrado leu na hora, e
   a diferença entre eles eram os frascos de louça — a única coisa clara do
   cômodo. Acrescentada farinha à mó, o caso difícil passou. **O que lê é o
   acento, não a peça**: o disco continua não lendo como disco, e a sala mesmo
   assim diz "aqui se mói grão", que é o alvo. O claro tem de ser **material que
   a peça justifica**, e **com volume** — rente ao chão ele some (seção 12).

> **O que ainda falta na regra 8, e é decisão do cliente.** Doze salas já têm
> célula bloqueante no centro; as outras **26 não**, e pôr uma lá muda o mapa e
> a colisão. Enquanto ele não responder, as 26 ficam com a peça de ofício no
> anel da parede, onde ela é menos legível. A medição está em
> `capturas/piloto_mo3/tres.png`.

---

## 10. As rodadas, como aconteceram

A sala da vez foi o **Armazém do cais** (`selane_armazem`), por ser a nossa que
mais se parece com o que a foto mostra: quem atende, mercadoria e volume.

Cada rodada é uma foto em `capturas/interiores_rN/`, a medição dessa foto, as
**três** maiores diferenças escritas e só essas corrigidas. A folha com as sete
lado a lado está em `capturas/interiores_r5/folha_das_rodadas.png`.

**Antes (r0).** Assoalho de tábua laranja em grade, seis móveis nas paredes, o
meio vazio, a borda do cenário à vista no alto. Saturação mediana **0,58**.

**Rodada 1** — paleta dessaturada, piso contínuo de pedra, quinze peças e a
parede da sala de 2,4 para 3,6. *Resultado:* saturação caiu para 0,25, mas o
cômodo ficou escuro (mediana 0,16 contra 0,26 da foto), a laje do `passeio` tem
meia célula e **redesenhou a grade**, e nada era claro (0,8 % contra 4,1 %).

**Rodada 2** — pedra de Voronoi no lugar da laje, valores de textura corrigidos
pelo que a luz cobra, ambiente de 0,44 para 0,62. *Resultado:* luz mediana 0,22 e
parede em 0,30, mas móveis pretos (0,13 a 0,19 contra 0,24 a 0,31) e a família
clara ainda ausente.

**Rodada 3** — material emissivo fraco para a louça, madeira de caixote mais
clara, lente a 52° e 6,1 de distância. *Resultado:* a mercadoria apareceu, mas o
ângulo da foto **com a mira no chão** tirou a parede do quadro: sobrou um
tabuleiro de pedra visto de cima.

**Rodada 4** — mira meio corpo acima do piso e lente a 46°, papéis na parede,
caixote mais claro. *Resultado:* enquadramento certo, claro em 2,0 %, mas a
parede passou a 0,46 — mais clara que a foto e do que tudo mais.

**Rodada 5** — parede de volta a 0,36, barril e tonel mais claros, e metade do
contraste na pedra do chão, que tinha virado a coisa mais barulhenta do quadro.

**Ajuste final** — a lente de sala passou a acompanhar o tamanho do cômodo: a
distância medida para a sala de 7 × 6 cortava o grupo no salão de castelo, de
11 × 8.

### Onde a sala chegou

| Medida | Referência | Antes | Agora |
|---|---|---|---|
| Luminância mediana | 0,26 | 0,28 | **0,22** |
| Saturação mediana | 0,15 | 0,58 | **0,23** |
| Acima de 0,6 de luz | 4,1 % | 1,8 % | **1,8 %** |
| Piso | 0,18–0,28 | 0,30 | **0,27** |
| Parede | 0,32 | 0,31 | **0,34** |
| Móvel | 0,24–0,31 | — | **0,18–0,21** |
| Objetos à vista | 18 | 6 | **15** |

**O que ainda não chegou, dito com todas as letras:**

1. **A família clara está pela metade** — 1,8 % contra 4,1 %. Falta luz de
   janela caindo no chão e falta louça nas outras peças.
2. **O móvel ainda é mais escuro que o da foto.** O somatório entre a
   tonalização por face do `LowPoly` e a luz da cena come mais do que a conta
   previa.
3. **Não há sombra de contato** debaixo de ninguém — é o item 18 da lista da
   referência, e o único que nenhuma rodada tocou.
4. ~~Dezenove salas ainda são a planta antiga.~~ **Feito em 02/10** — eram 37,
   e não 19; ver a seção 11.
5. ~~O salão de castelo continua com o chão em grade.~~ **Feito em 02/10.**
6. **As salas se parecem demais entre si.** O que as separa hoje são as peças
   que alguém escreveu à mão — a cama, a mesa comprida, o trono — e o que as
   iguala é o enchimento, que sai de três listas de tema. Na foto de referência
   cada lugar tem um objeto que só ele tem. É o próximo passo se o cliente
   quiser que a taberna não pareça com a serraria.

---

## 11. As outras trinta e sete salas (02/10/2026)

O Armazém era a sala-modelo; as outras **37** — e não 19, que era a conta
antiga — foram adensadas contra esta mesma especificação.

**O método foi aditivo, de propósito.** Nenhuma sala foi redesenhada do zero:
toda célula bloqueada que já existia continua onde estava, com o móvel que
alguém escreveu à mão — o trono no meio da parede do salão, a cama do quarto, a
mesa comprida do refeitório. É nesses dados que mora a identidade de cada lugar,
e ela não estava em julgamento. O que se acrescentou foi densidade.

**O que cada sala ganhou, nesta ordem:**

1. **O anel** — as células encostadas na parede do fundo e das laterais.
2. **A fileira da frente** — móvel no primeiro plano, longe da coluna da porta.
   Foi o que mais mudou a leitura: sem ele, o cômodo começa a dois metros do
   nariz e o terço de baixo do quadro é chão limpo. Na foto de referência há
   caixote e barril no primeiro plano, e é isso que faz o jogador sentir que
   está *dentro*.
3. **Os nichos** — uma célula colada à parede lateral, que abre alcova.
4. **A ilha**, só nas salas de nove células ou mais de largura: duas peças
   soltas longe da parede. É o balcão da foto. Sem ela, a sala de 9 × 7 ficava
   com um 7 × 4 de pedra limpa no meio.

Densidade final: **0,37 a 0,40** peça por célula nas salas comuns e **0,32** nos
salões, contra 0,10 a 0,13 antes.

**Três consertos de material vieram junto, e os três saíram da captura do lote:**

- **A fruta do cesto** tinha 0,73 de saturação num cômodo que inteiro vive em
  0,15. Com o cesto espalhado por trinta e sete salas, ela virou a coisa mais
  colorida de quase todas — o contrário da regra.
- **A sacaria** saía pálida e angulosa: a peça era pintada de 0,32 no vértice
  mas usava o material do pano CLARO, de 0,55. Repetida quatro vezes por
  cômodo, lia como lasca de pedra encostada na parede.
- **A madeira ficou cinza.** A paleta neutra era o que a medição pedia, mas com
  ela banco e mesa passaram a ler como concreto. A madeira da foto tem 0,25 de
  saturação contra 0,13 da parede em que encosta: é a diferença de **matiz** que
  diz qual das duas superfícies é madeira.

**E o salão de castelo perdeu a grade.** Ele usa outra paleta e tinha ficado
para trás com tampa por tile — onze quadrados de chão em fileira, todos iguais,
com a junta preta entre eles. Virou `lajeado`: laje de cantaria em pano
contínuo, correndo a cada 2,3 unidades. O número quebrado é o ponto — a laje
fica maior que a célula e desalinhada dela, então a emenda anda pelo chão em vez
de carimbar o tabuleiro.

### O que o teste guarda

`tests/CenariosTests.gd`, `_teste_a_sala_da_foto()`: onze cobranças.

Sobre a paleta e o material, que valem para toda sala: saturação de cenário até
0,22; parede mais clara que o chão com folga de um quinto; o chão é um pano só;
nenhum tile ganha tampa própria.

Sobre a sala-modelo: ao menos 0,30 peça por célula; uma peça alta e não duas; e
da soleira se alcança todo o chão.

Sobre **as trinta e oito**: densidade mínima em todas; nenhuma com peça alta a
mais — e o limite **escala**, uma a cada 45 células, porque "uma alta por sala"
foi medido numa sala de 7 × 6 e o que a regra quer dizer é que duas brigam pelo
alto do *mesmo* quadro; de toda soleira se alcança todo o chão; e toda janela do
fundo tem chão onde a luz cair, em vez de bater nas costas de um armário.

Todas verificadas por reversão — com cada conserto desfeito, a cobrança
correspondente reprova.

E, desde 06/10, `_teste_a_peca_por_oficio()`, com mais **quatro**: toda sala
carrega ao menos uma peça de ofício; nenhuma peça de ofício aparece em mais de
quatro salas; todo nome de `OFICIOS` existe em `TIPOS` (sem isto a sala
referencia um ofício que o `montar` não conhece, a suíte continua verde e no
lugar da peça não aparece nada); e nenhum ofício é peça alta. As quatro também
verificadas por reversão, uma de cada vez, cada uma reprovando só pela sua
razão. Marca da suíte com tudo isto dentro: **540**.

> **O que nenhuma destas cobranças prova, e precisa ficar escrito.** Todas as
> quinze passavam no dia em que a folha de contato mostrou as nove salas
> indistinguíveis umas das outras. "A sala tem a peça" é cobrável por teste;
> "a sala LÊ como aquilo" só se resolve na captura, no tamanho em que o jogador
> vê — e o zoom mente a favor. Quando a regra for sobre o que o cenário
> **comunica**, a cobrança de dados é o piso, nunca o teto.
