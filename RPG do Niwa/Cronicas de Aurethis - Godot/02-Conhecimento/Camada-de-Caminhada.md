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
