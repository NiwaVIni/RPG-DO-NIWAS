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

---

# 29/10/2026 — Montanha, vau e passo: o que a pintura tinha e o que não tinha

## O MOTIVO de montanha = 0 em três dos quatro mapas

Não é pendência. É **motivo**, e está fechado.

Olhei as quatro pinturas inteiras antes de marcar uma célula:

| mapa | o que a pintura mostra | montanha |
|---|---|---|
| Valeclaro | costa, falésia e platô florestado | **0 — não há montanha pintada** |
| Âmbar | cânion e mesas de rocha; a parede **é** o relevo do mapa inteiro | **0** |
| Fiordes | rocha por toda parte, com os caminhos **talhados** nela | **0** |
| Véu Rubro | uma **caldeira** com lago de lava e flancos íngremes | **1.263 células** |

Pintar parede onde a arte não tem relevo seria decidir como três mapas se jogam,
escondido dentro de uma tarefa de camada. "Montanha barra" pressupõe montanha, e
três dos quatro mapas não têm.

**E uma correção que chegou antes do número sair daqui:** eu havia dito DOIS
cones no Véu Rubro. É **um**. Ampliando a faixa de baixo, o "segundo cone" é
encosta com campo de enxofre e duas fumarolas, ao lado da vila mineira.

## A regra: a estrada ganha, mas a mão não se apoia nisso

`ESTRADA GANHA DE MONTANHA` — o padrão, porque é o único que não parte o mundo
por acidente, e porque casa com a frase do cliente: estrada atravessando serra
**é** um passo de montanha, e passo é caminho correto.

**Mas marcar por cima da estrada seria pedir à regra para desfazer o que a mão
fez.** Por isso o raio da caldeira para antes do portão da estrada, em
(0,235 · 0,317), lido na grade. A diferença entre *"a regra conserta"* e *"a mão
não erra"* é a mesma diferença entre teste que passa e código certo.

A inversão (`--montanha-ganha`) existe só para **provar** a recusa (f): com a
estrada ganhando, a fita sempre fura a serra e a guarda não teria como reprovar.

## A travessia: FIDELIDADE À ARTE, e não conectividade

Sondei doze pontes pintadas nos quatro mapas e perguntei à camada o que havia
embaixo de cada uma:

| mapa | ponte | embaixo |
|---|---|---|
| Âmbar | aqueduto — três pontos ao longo do vão | **fechado** |
| Âmbar | ponte do rio, a leste | **fechado** |
| Âmbar | ponte do riacho, sul | aberto |
| Valeclaro | as duas pontes de pedra | abertas |
| Fiordes | ponte de pedra e passarela do porto | abertas |
| Véu Rubro | as três pontes sobre lava | abertas (duas já eram estrada) |

**A promessa falsa existia num mapa só: o Âmbar.** A arte mostra um aqueduto
atravessando o cânion e o jogo recusava a passagem. Marcadas **96 células** de
travessia, saídas do `rio` (2.021 → 1.925).

A razão **não** é conectividade: ela já estava em zero inalcançáveis, e o
andarilho ficou nos mesmos **27 de 50 com 0 sem caminho** antes e depois. A razão
é **fidelidade à arte** — impedir que o jogo desminta a própria pintura. Quem vê
um aqueduto de pedra espera atravessá-lo.

## Os nomes `mar` e `rio` são herança do primeiro mapa

Terceira vez na rodada que o nome mente sobre a regra. Leia-se:

- **`mar`** = *fechado que **encosta na borda** do mapa*;
- **`rio`** = *fechado que **não encosta** na borda*.

Os nomes vieram de água porque o primeiro mapa era de água. Hoje eles rotulam
**lava** no Véu Rubro e **cânion de rocha** no Âmbar. O comportamento está certo
— os dois fecham — e a **contabilidade** é que está errada.

Os identificadores **não foram trocados**: isso mexeria em save e em camada já
gravada. O que mudou foi este parágrafo, onde as classes são definidas. Se um dia
alguém pedir "quero atravessar lava de barco", a camada vai dizer que já é mar, e
alguém implementaria a coisa errada pela razão certa.

## Dois instrumentos que falharam, e o que cada um ensinou

### 1. O detector de pontes: 115 candidatas, nenhuma ponte

Escrevi um detector que varre só o fechado atrás de célula que pareça traço, e
exige que a mancha encoste em dois lados abertos. Ele devolveu **115** nos quatro
mapas — número redondo, com ferramenta e critério declarado.

A captura mostrou o verde **todo em cima da espuma das ondas** no Valeclaro, e as
duas pontes verdadeiras, visíveis a olho nu, **não marcadas**. No Véu Rubro eram
manchas de brilho de lava, de até 104 células.

**Instrumento que mede a coisa errada passa verde e produz número publicável.**
Os 115 teriam entrado no documento como fato, com ferramenta e tudo, e ninguém
conferiria depois. O que o substituiu foi a leitura à mão na grade, com a margem
declarada: doze pontos podem estar uma ou duas células fora, e o que sustenta a
conclusão do Âmbar é que **três pontos separados ao longo do vão** deram fechado —
consistente com cânion largo, não com erro de leitura.

### 2. O gravador comendo o próprio produto, agora PERDENDO informação

Rodar o gravador uma segunda vez **apagava a montanha**. Ele re-derivava tudo da
máscara **binária**, onde montanha é só "fechado" — e fechado volta como `mar` ou
`rio`. A montanha do Véu Rubro sumiu para `mar 3.204 / rio 2.853`, e a recusa (e)
reprovou dizendo "montanha ficou VAZIA", **o que era verdade pelo motivo errado**.

É o gerador lendo o próprio produto outra vez, só que agora **perdendo**
informação em vez de propagá-la. Conserto: o que já está gravado como montanha ou
travessia é **preservado**, e o rabisco só **acrescenta**.

E a recusa (e) passou a valer **só quando há rabisco de montanha**: sem rabisco,
montanha zero é o estado declarado de três mapas, e ela reprovava o Âmbar por não
ter o que ele não devia ter.

## A linha colada nasceu de novo, três vezes, no mesmo dia

No mesmo dia em que as 45 linhas coladas foram desfeitas, **três novas apareceram**
— duas minhas e uma de outro setor —, pelo caminho já diagnosticado: barra
invertida no fim de linha dentro de literal de string Python é engolida junto com
a quebra. Desfeitas na mesma passada.

A regra fechada: **conteúdo com barra no fim de linha só se escreve por literal
cru (`r'''...'''`) ou montando com `chr(92)`**; e se confere depois de gravar, com
a varredura de tabulação no meio da linha.

**AS TRÊS DE HOJE FORAM DE QUEM CONHECIA A CAUSA.** Duas minhas e uma do Diretor
— esta última escrita **depois** de ele receber a regra do literal cru e
responder *"a regra do literal cru está aceita e vale para os três"*. Escreveu a
regra, concordou com a regra e quebrou a regra na mesma rodada; eu fiz o mesmo
duas vezes, consertando o defeito.

Daí a regra de verdade, que não é sobre a barra: **a regra recém-aprendida é a
que mais quebra, porque quem acabou de aprendê-la acha que já está obedecendo.**
A conferência depois de gravar não é redundância para quem conhece a causa —
conhecer a causa foi exatamente o que as três de hoje tinham em comum.

**E o par do dia, nos dois sentidos:** um instrumento que mediu a coisa errada e
passou verde (espuma de onda contada como ponte, 115 delas), e um que reprovou
**dizendo a verdade pelo motivo errado** ("montanha ficou VAZIA" era fato; a causa
era o gravador re-derivar da máscara binária). Verde falso e vermelho falso no
mesmo dia. Os dois estão aqui para a próxima pessoa não confiar na cor.

