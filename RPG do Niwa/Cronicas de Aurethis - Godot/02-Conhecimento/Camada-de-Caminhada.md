# Camada de caminhada — onde se anda no mapa-múndi

**Decidido pelo cliente em 10 e 25 de outubro de 2026. Escrito em 25/10.**

Este documento existe porque a procedência vivia só no código, e quem decide não
lê código. O que está aqui é decisão; o que está no código é execução.

---

## O que o cliente pediu

Palavras dele, em 08/10/2026:

> *"eu não posso de forma alguma andar no meio do mar com meu personagem não
> posso atravessar os caminhos fora a estrada"*

**São duas metades** e foi preciso confirmar a segunda, porque a leitura literal
— andar **só** na estrada — muda o que o mapa-múndi é. Confirmada em 25/10:

> *"Pode barrar fora da estrada, desenhe as estradas que faltarem"*

---

## O que existe hoje

**Um PNG por bioma**, ao lado da arte, em `art/world_maps_conceitos/v1/`, com
**três tons** lidos por `MascaraDoMundo`:

| tom | valor | significa |
|---|---|---|
| preto | 0 | **fecha** — mar, cânion, lava |
| cinza | **160** | terreno — **barrado pela regra da estrada** |
| branco | 255 | **estrada** |

O tom do terreno é **160** e não um valor qualquer: é o meio exato da faixa
entre os cortes 128 e 192, em byte. Ver "o defeito de um byte", abaixo.

**Números por bioma**, lidos pela via do jogo:

| bioma | fecha | estrada | regiões ligadas |
|---|---|---|---|
| valeclaro | 9,8% | 6,0% | 7 de 7 |
| ambar | 18,8% | 6,3% | 6 de 6 |
| fiordes | 13,8% | 6,2% | 6 de 6 |
| veu_rubro | 19,6% | 6,0% | 6 de 6 |

**Largura da estrada: 2 células**, e ela foi **medida na arte do cliente** — a
mediana das corridas de traço nas quatro pinturas. Os quatro convergirem no
mesmo número é resultado, não escolha: é a espessura com que ele desenha trilha.

---

## Por que a camada existe, e não a detecção por cor

A detecção automática por cor **funciona em um mapa de quatro**:

| bioma | o que a cor acha | por quê |
|---|---|---|
| valeclaro | 15,6% | o mar é azul e a terra não |
| **ambar** | **0,1%** | estrada rgb(181,129,79) e duna rgb(198,149,99) são o mesmo arenito |
| **veu_rubro** | **0,0%** | o que barra é o basalto, que é a mesma cor do chão andável |
| fiordes | 34,0% | **fecha a floresta junto com o mar** — conífera escura responde "azul e escuro" |

O contraste que decide: no Âmbar **a cor acha 0,1% e a camada fecha 18,8%**.

---

## A malha de estradas é MÍNIMA, por decisão

**Decisão do cliente, 25/10/2026, tomada com as duas capturas na frente:**

> *"A mínima mesmo, foi depois de ver as imagens"*

Antes de ver as imagens ele havia dito *"use a malha cheia nos quatro"*. **As
duas frases ficam registradas**: houve troca de ideia informada, não hesitação.

**O que a mínima significa, e não é defeito:**
- **caminho único entre cada par de cidades.** Ir de A a C passa por B, e voltar
  é refazer o trecho. **Não há atalho nem volta por fora.**
- **a estrada pintada no centro dos Fiordes fica de fora da malha.** Ela é
  visível e não se anda nela. Isso é a mínima funcionando.

**A alternativa foi medida e recusada**, não esquecida — o medidor continua no
projeto. A malha cheia daria 8 a 11% do mapa em estrada, com rotas alternativas,
**e o mapa ficaria teiado**: em dois dos quatro biomas ela não aproveita traçado
novo nenhum, só acrescenta chão andável.

**Se o cliente mudar de ideia**, a troca custa uma corrida do gerador: a escolha
é uma bandeira (`--cheia`) e nada mais muda — nem leitura, nem movimento, nem
cobrança.

---

## O que a camada NÃO resolve

- **retoque à mão continua sendo o acabamento.** Três já foram feitos (rio
  gelado dos Fiordes, poço do oásis, respingo em pedra sombreada) e outros vão
  aparecer;
- **os Fiordes são o mapa mais frágil** — a regra que o gera depende de textura,
  que é contínua, então uma repintura mexe muito nele. **Mas só se o gerador for
  rodado de novo:** camada no disco não muda quando a arte muda;
- **o traçado automático de estrada falhou** e não foi usado. Um detector por
  contraste local acendeu 28% a 34% de cada mapa — achava **claridade**, não
  estrada — e ainda assim não ligava duas cidades. A malha é traçada por caminho
  mais barato entre regiões, com o preço da célula dizendo se ela parece estrada.

---

## O defeito de um byte, e por que ele importa

Em 25/10 as quatro camadas foram gravadas com o terreno em **127** contra um
corte de leitura em **128**. O jogo lia **o terreno inteiro como parede** —
**100% fechado nos quatro** — e **a suíte estava verde**.

O verde não era descuido. Eram **três mecanismos corretos somando num ponto
cego**: andar não mudava, porque a regra da estrada já barra o terreno; as
guardas da derivação **pulam camada pintada**, por decisão e com razão; e
**nenhuma cobrança olhava o terreno**.

**Quem pegou foi a captura.** Nenhum número viu.

Donde três regras que ficam:
1. **Guarda que impede a gravação vale mais que cobrança que denuncia depois.**
   O gerador recusa gravar camada com terreno 0%.
2. **Gerador não lê o próprio produto sem conferir.** Ele lia a camada que
   gravava, então um erro virava entrada da rodada seguinte e se perpetuava. Com
   o tom em 160 a releitura é idempotente e a guarda recusa o degenerado — a
   camada do fechado continua sendo a fonte **porque é autoral e corrigida à
   mão**, e derivá-la da pintura jogaria fora os retoques.
3. **Critério de cobrança se escolhe pelo que sobrevive ao defeito.** A primeira
   cobrança media "terreno aberto fora da estrada" e **o defeito elimina terreno
   aberto** — ela pulava os quatro biomas e passava verde com o defeito de pé. O
   critério que serve é o **teto do fechado**: camada sadia fecha 9,8 a 19,6%, a
   degenerada fechava 94%.

---

## As cobranças que guardam isto

- **as quatro pinturas têm camada LIDA do arquivo (4 de 4)** — sem ela, mover ou
  renomear um arquivo faria o jogo **voltar a derivar por cor em silêncio**;
- **nenhuma camada fecha mais da metade do mapa** — o teto de 50%, guarda e não
  medida;
- **as quatro distinguem estrada de terreno**;
- **da primeira região se alcançam todas as outras a pé**, pela estrada;
- **nenhuma região cai em célula fechada** — necessária e **não suficiente**:
  ela testa o ponto, não o acesso. Quem responde pelo acesso é a conectividade.

---

# 26/10/2026 — A estrada deixou de ser parede, e três derivações que não existem

## A queixa, e a troca de ideia informada do cliente

Em 25/10 ele disse *"não posso atravessar os caminhos fora a estrada"*, e
`MundoScreen._caminhavel()` passou a exigir `na_estrada()`. Em 26/10, **depois de
jogar**: *"ao tentar andar no mapa eu fico agarrado na cidade, adicione um
comando para eu entrar na cidade porém deixe eu passar por cima dela livremente
mas mantenha sem poder subir montanhas ou andar nos rios fora dos caminhos
corretos"*.

As duas frases ficam lado a lado, como a malha cheia → mínima: é troca de ideia
**informada**, não hesitação. E a leitura foi decidida por medida, não por gosto —
se a estrada continuasse sendo a única coisa andável, a frase sobre montanha e rio
seria *redundante*, porque fora da estrada já barrava tudo, montanha e rio
inclusive. Ele só precisa pedir "mantenha montanha e rio" num mundo em que o resto
passa a andar.

Os números que fecharam a leitura:

| o que | medida |
|---|---|
| a casa das 25 regiões | **estrada nas 25**, abre nas 25, anda nas 8 direções |
| um jogador que segura uma direção | chegou ao vizinho em **0 de 50 trechos** |
| do traço que ele PINTOU, quanto virou fita | **9,6 / 10,6 / 9,8 / 11,6 %** (piso) |
| da fita gravada, quanto tem traço embaixo | **51,9 / 52,0 / 53,5 / 54,7 %** (teto) |

Ele seguiu com os olhos a estrada que desenhou e bateu em parede invisível, porque
**a estrada que anda quase não é a estrada que ele desenhou**. A cidade nunca foi
parede: a parede era a fita. Depois da mudança, o andarilho burro vai a **27 de 50**.

## A leitura é por BANDA, e não por corte

O tom não é mais comparado com corte: ele vai para o **centro mais próximo** de uma
tabela declarada. Tolerância de **±22** em vez de **±1**, e um byte de erro deixa de
mudar de classe.

| tom | classe | anda? | o que é |
|---|---|---|---|
| 0 | MAR | não | mar, cânion, lava |
| 50 | MONTANHA | não | pedido de 26/10 |
| 100 | RIO | não | rio fora de travessia |
| 160 | TERRENO | **sim** | aberto, fora da estrada |
| 210 | TRAVESSIA | **sim** | ponte e vau |
| 255 | ESTRADA | **sim** | a rota pintada |

É **tabela e não rampa**: 160 cai entre RIO e TRAVESSIA na reta dos tons e ainda
assim é TERRENO, porque 160 é exatamente o tom que o gravador de 25/10 escreveu —
escolhendo este centro, todo arquivo já gravado continua significando o mesmo, sem
repintura e sem migração. Conferido: fechado 9,8 / 18,8 / 13,8 / 19,6 % e estrada
6,0 / 6,3 / 6,2 / 6,0 %, **idênticos** aos do corte.

## Os três NEGATIVOS, que é por isto que este trecho existe

Negativo mora em documento e não em mensagem de setor, porque **positivo alguém
reencontra; negativo alguém "corrige" por parecer que ninguém tentou**.

### 1. A montanha NÃO deriva destas quatro pinturas

Três sinais, medidos sobre o terreno que hoje anda, em p10 / mediana / p90:

| sinal | valeclaro | âmbar | fiordes | véu rubro |
|---|---|---|---|---|
| brilho | 50 / 95 / 155 | 82 / 149 / 212 | 59 / 116 / 212 | 53 / 89 / 141 |
| cinzice | 8 / 31 / 64 | 35 / 80 / 112 | 5 / 14 / 41 | 16 / 39 / 78 |
| textura | 19 / 28 / 43 | 20 / 35 / 47 | 24 / 42 / 56 | 17 / 26 / 42 |

**As faixas se sobrepõem em tudo.** Nenhum limiar separa montanha de duna, de mata
ou de basalto. A armadilha prevista — *montanha nevada responde "claro como
estrada"* — **nem chegou a ser testada**, porque o sinal morre antes dela. Caminhos
que restam: o cliente pinta a máscara, ou se pinta à mão com captura olhada. Não há
terceiro que se saiba medir. Ferramenta: `tools/MedeClassesNovas.gd`.

### 2. O rio é quase só CONTABILIDADE

A água de dentro — candidata a RIO — **já fecha hoje**, é `mascara == 0`:
**612 / 2021 / 175 / 3295** células. Chamá-la de RIO muda o rótulo e não o mundo.
O pedido só tem efeito onde há água **ABERTA**: Valeclaro **1915** células (7,8 % do
mapa, é o vau), Âmbar **0**, Véu Rubro **0**.

**O 6380 dos Fiordes foi RECUSADO**, e por regra e não por conveniência: ele veio de
dominância de azul, que é o detector que esta casa **já provou errado ali** — é a
conífera respondendo azul, a mesma que a textura teve de separar em 21/10. Filtro
aplicado nos dois lados, não só no resultado incômodo.

Então **"não andar nos rios" já está satisfeito em três dos quatro mapas**, e o único
rio aberto é o vau do Valeclaro, **aberto de propósito** e escrito no `DEMO.bat`.
Fechá-lo revoga decisão antiga, precisa da palavra do cliente, e precisa de travessia
desenhada — senão parte o Valeclaro em dois.

### 3. A travessia NÃO deriva da estrada

A ideia era boa e é falsa: ponte e vau seriam onde a fita cruza o rio. Medido,
células de fita sobre fechado: **0 nos quatro**. O traçado **nunca pagou
`CUSTO_PONTE`**. Ponte e vau não têm de onde ser derivados hoje.

## O portão é o ALAGAMENTO, e o 27 NÃO é portão

Dos 23 trechos que o andarilho não atravessou, **23 TÊM caminho e 0 não têm**. O
mundo é inteiro em todos os pares. Logo **27 de 50 mede o instrumento, não o mundo** —
e portão que mede o instrumento *sobe sozinho* quando alguém melhora o instrumento,
sem o mundo ter mudado.

- **portão**: alagamento de **quatro** vizinhos — diagonal passa por fresta de uma
  célula, e fresta de uma célula não é caminho — ligando as casas de todas as regiões
  do bioma. Hoje: **0 pares sem caminho**;
- **piso declarado, não portão**: o andarilho burro em **27 de 50**. Não pode
  regredir, e **não vira critério de aceitação**.

## As seis recusas, antes de gravar qualquer PNG

| | recusa |
|---|---|
| a | tom que não seja **exatamente** um centro da tabela — e a releitura é **do disco, por `MascaraDoMundo._ler_camada`**, não da `Image` em memória |
| b | andável (terreno + travessia + estrada) **abaixo de 40 %** do mapa |
| c | casa de alguma região em célula **fechada** |
| d | bioma com rio e **zero travessia** |
| e | classe pedida que saiu **vazia nos quatro** |
| f | **conectividade**: da casa de uma região não se alcançam as casas de todas as outras do bioma — e a recusa **nomeia as cidades que ficaram fora** |

A (a) relê do disco porque *gerador não lê o próprio produto sem conferir*: entre a
`Image` e o jogo há gravação em PNG e há o caminho de importação, e é no meio que tom
escorrega. **Verde que vem da memória é verde de quem não olhou o produto.**

A (f) é a mais importante das seis e foi a última a entrar. As outras cinco conferem
**célula e classe**; nenhuma confere se o mundo é **um mundo só**. Uma serra fechada
de ponta a ponta passa nas cinco e entrega cidade ilhada com a casa abertinha — é a
família das 20 de 25 regiões secas, em que cada conferência individual passava.

## O comando de entrar já existia, e a dica é que falhou

Medido por **evento de verdade** (`InputEventAction` de `ui_accept` por
`Input.parse_input_event`), e não por chamada direta de `confirmar()`: o sinal sai
(`entrar_na_vila`). E **chegar perto não entra sozinho** — antes do evento, nenhum
sinal; depois, o sinal.

Então o pedido *"adicione um comando para eu entrar na cidade"* é um comando que **já
existe**, e isso não é "já estava certo": é a **dica tendo falhado**. Doze pixels no pé
da tela, enquanto ele estava ocupado descobrindo que não conseguia andar. O convite tem
de aparecer **junto do ponto do lugar**, onde a placa já é desenhada; o rodapé fica, mas
deixa de ser o único que diz.

## `na_estrada()` saiu do caminho quente — e é aí que defeito dorme

Varrido por campo: depois da mudança, **nenhum consumidor de jogo** chama
`na_estrada()`. Sobram captura e bancada. Ela fica de pé **de propósito**, porque
`_caminhavel()` separa *onde é estrada* de *o que fora dela significa* — se um dia andar
fora dela tiver de custar algo, o lugar é **tempo ou encontro, nunca parede**. Chave que
para de ser usada é onde o defeito dorme: está declarada aqui para não ser reencontrada
como morta.

## A ausência que foi varrida: ninguém cobra a estrada pintada fora da malha

Registrado em 27/10/2026 porque **"ninguém cobra isso" é exatamente o tipo de
afirmação que alguém reafirma de memória dois meses depois**, sem varrer de novo.

A malha mínima deixa de fora a grande maioria do traço que o cliente pintou — a
fita cobre 9,6 / 10,6 / 9,8 / 11,6 % dele, e isso é **piso**. A pergunta era se
alguma cobrança trata esse descarte como defeito. **Não trata.**

Varrido por três termos em `tests/`: `fitas_nao_usadas`, `_fitas` e "traço
pintado". **Zero ocorrências.** Nenhuma suíte reprova por traço pintado ficar
fora da fita gravada.

E está **certo assim**, por dois motivos que vale separar:

1. a malha é mínima **por decisão do cliente de 25/10/2026**, tomada com as duas
   capturas dos Fiordes na frente. Descartar traço é o que a decisão dele faz,
   não um acidente a ser cobrado;
2. desde 26/10/2026 **o terreno anda**, e a estrada deixou de ser parede. Enquanto
   a fita era a única coisa andável, o traço descartado era dívida grave — o
   jogador seguia com os olhos a estrada que desenhou e batia em parede
   invisível. Com o terreno andando, o traço fora da fita deixou de custar
   caminho a quem joga, e virou só pintura que a rota não aproveitou.

**O que mudaria isso:** se um dia andar fora da estrada passar a custar tempo ou
encontro — e esse é o lugar declarado para o custo, nunca parede —, então traço
pintado fora da fita volta a ter consequência de jogo, e aí a ausência desta
cobrança passa a ser dívida. Até lá, ela é intencional e está escrita aqui para
não ser reencontrada como esquecimento.
