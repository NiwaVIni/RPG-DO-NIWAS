# Lote A — especificação visual, trechos IV e V

**Frente:** Balanceamento · **Data:** 06/10/2026 · **Para:** Animações, via Diretor.
**Eu não escrevo em `tools/bicho_especies.py`.** Isto é dado.

**Correção antes de começar: são DEZ espécies, não nove.** Eu disse nove na mensagem
em que propus os lotes e contei errado — trecho IV tem cinco (quatro Areias
Cantantes mais a Ossada Lacrada) e trecho V tem cinco (quatro Vigias de Bronze mais
o Wyrm de Enxofre). Dez.

Nenhuma é plano `fungo`: cinco bípedes, dois colossos, dois serpentes e um amorfo —
**todas em planos que já leem `passada`, ou que não têm perna.** Este lote não espera
o conserto.

Sementes **254 a 263**, continuando de 253, que é a maior em uso.

---

## A gramática que eu usei, e o que eu NÃO inventei

Conferi o vocabulário antes de escrever, espécie por espécie do mesmo plano, porque
kwarg inventado é defeito que só aparece na imagem.

| plano | kwargs que eu uso | chaves de cor |
|---|---|---|
| `bipede` | material, largura, grossura, rosto, arma, ombreira, mat_ombreira, roupa, mat_roupa | corpo, cabeca, braco, perna, roupa, ombreira, olho, pupila, boca, arma, cabo, cinto, pe |
| `colosso` | material, largura, cranio | corpo, perna, braco, cabeca, mao, ombreira, pe, olho, entulho |
| `serpente` | material, ergue, cranio, orelha, barbatana, focinho | corpo, cabeca, focinho, olho, pupila, barbatana, presa, goela |
| `amorfo` | material, manto, maos, largura | corpo, manto, capuz, vao, olho, mao |

**Três coisas que faltam no gerador e que eu resolvi por dentro do vocabulário em vez
de pedir chave nova:**

1. **Não existe material `areia`.** A tabela de `bicho_pincel.py` tem dezesseis:
   pelo, pele, carne, escama, quitina, osso, pedra, metal, pano, couro, gosma, fungo,
   espirito, planta, agua, madeira. Usei **`pedra`** nas Areias Cantantes — textura
   `mancha`, brilho 0,02, que é o mais perto de grão seco. Não inventei `areia`.
2. **`metal` existe e nenhuma espécie usa como material de corpo** — só como
   `mat_ombreira` e `mat_roupa` na Ossada Armada. Os quatro Vigias de Bronze são os
   primeiros a usar `material="metal"` (contraste 1,30, brilho 0,45). **É a primeira
   vez que esse caminho roda**, e pelo que já aconteceu hoje com a chave `passada`,
   vale uma captura dos quatro antes de aceitar o lote.
3. **Não existe `arma="martelo"`.** As seis são adaga, besta, cajado, espada, lanca,
   machado. O Fundidor Cego é um fundidor e queria martelo; pus **`machado`**, que é a
   silhueta mais próxima. Se valer a pena abrir `martelo`, é pedido de vocês, não meu.

E uma que eu resolvi com cor em vez de chave: **o Fundidor Cego é cego, e não existe
`rosto="cego"`** — o único valor é `dentes`. Dei a ele `olho` e `pupila` **da mesma
cor** (`#cfc49a`): olho sem pupila é como o desenho diz cego sem precisar de kwarg.

---

## Trecho IV — Areias (15 a 18)

### `bicho_manto_areia` — Manto de Areia (comum, nv 15)

| plano | altura | largura | material | passada |
|---|---|---|---|---|
| `amorfo` | 0,95 | 1,08 | `pedra` | — (amorfo não tem perna) |

```python
"bicho_manto_areia": _e(
    "amorfo", 0.95, semente=254, material="pedra", manto=True, maos=True,
    largura=1.08,
    cores={"corpo": "#ccb885", "manto": "#ccb885", "capuz": "#ad9a68",
           "vao": "#3b3122", "olho": "#f5ebbd", "mao": "#e0d2a4"}),
```

**Uma inversão de propósito.** A paleta da família tem `olho` escuro (`#756138`),
porque na placa de batalha o olho fica sobre um corpo claro. Aqui ele fica dentro de
um capuz e um vão quase preto, então **usei a cor de borda da família (`#f5ebbd`) no
olho**. Se eu copiasse o olho da família, ele desapareceria. A família se reconhece
pelo corpo, que está idêntico.

### `bicho_garganta_duna` — Garganta de Duna (mágico, nv 16)

| plano | altura | largura | crânio | material | passada |
|---|---|---|---|---|---|
| `colosso` | 1,20 | 1,10 | 0,088 | `pedra` | **0,34** |

```python
"bicho_garganta_duna": _e(
    "colosso", 1.05, semente=255, material="pedra", largura=1.18, passada=0.34,
    cranio=0.145,
    cores={"corpo": "#d4a858", "perna": "#bca975", "braco": "#d3c08d",
           "cabeca": "#b8a469", "mao": "#d3c08d", "ombreira": "#e0cf9c",
           "pe": "#a89155", "olho": "#ffd98a", "entulho": "#8e7a4a"}),
```

Crânio pequeno (0,088 contra 0,094 do Colosso Comum) de propósito: o nome é
*garganta*, e o que tem de ler grande é o tronco, não a cabeça. Olho âmbar claro
porque ela conjura.

### `bicho_serpe_areia` — Serpe de Areia (rápido, nv 16)

| plano | altura | ergue | crânio | material | passada |
|---|---|---|---|---|---|
| `serpente` | 0,70 | 0,42 | 0,082 | `escama` | — (serpente não tem perna) |

```python
"bicho_serpe_areia": _e(
    "serpente", 0.70, semente=256, material="escama", ergue=0.42,
    cranio=0.082, orelha=False, barbatana=False, focinho=0.90,
    cores={"corpo": "#c9b47e", "cabeca": "#d3c08d", "focinho": "#b49f66",
           "olho": "#756138", "pupila": "#1e1810", "presa": "#f6f0dc",
           "goela": "#5a3f28"}),
```

**`barbatana=False` é a diferença dela contra os Wyrms**, que todos têm barbatana.
Ela nada em areia, não em água, e `ergue=0.42` é o mais baixo dos serpentes do jogo
(o Wyrm Comum é 0,62): ela corre rasa, como o papel rápido promete.

### `bicho_dorso_gesso` — Dorso de Gesso (tanque, nv 18)

| plano | altura | largura | crânio | material | passada |
|---|---|---|---|---|---|
| `colosso` | 1,30 | **1,34** | 0,080 | `pedra` | **0,30** |

```python
"bicho_dorso_gesso": _e(
    "colosso", 1.15, semente=257, material="pedra", largura=1.55, passada=0.30,
    cranio=0.062,
    cores={"corpo": "#e6e3d6", "perna": "#c4b791", "braco": "#e2d8b6",
           "cabeca": "#bfb188", "mao": "#e2d8b6", "ombreira": "#f0e8cc",
           "pe": "#b0a176", "olho": "#8a7340", "entulho": "#9c8d64"}),
```

É o tanque, e as três coisas que dizem isso antes da barra: **a mais larga do lote
(1,34)**, o crânio menor de todas (0,080) e a passada mais curta junto com a Bigorna.
Gesso é mais claro que areia — subi o corpo para `#d8cda8` contra o `#ccb885` da
família, que é o que separa ele da Garganta de Duna a distância de tela.

### `bicho_ossada_lacrada` — Ossada Lacrada (comum, nv 17)

| plano | altura | largura | grossura | material | passada |
|---|---|---|---|---|---|
| `bipede` | 1,02 | 1,00 | 0,96 | `osso` | **0,58** |

```python
"bicho_ossada_lacrada": _e(
    "bipede", 1.00, semente=258, material="osso", largura=0.84, passada=0.58,
    grossura=0.74, rosto="dentes", arma="adaga", ombreira=True,
    mat_ombreira="metal", roupa=True, mat_roupa="pano",
    cores={"corpo": "#b8b29e", "cabeca": "#c2bca8", "braco": "#b8b29e",
           "perna": "#aba590", "roupa": "#8a7c62", "ombreira": "#7d8189",
           "olho": "#66e5b8", "pupila": "#0d2a22", "boca": "#2a2620",
           "arma": "#b4bcc2", "cabo": "#4a3426", "cinto": "#3a2f24",
           "pe": "#9d9788"}),
```

**`mat_roupa="pano"` é o nome dela.** "Lacrada" é osso enfaixado; a Ossada Armada usa
`mat_roupa="metal"` e por isso lê como soldado. Mesma família, mesmo verde no olho
(`#66e5b8`, da paleta), silhueta diferente pelo pano. É a única do lote que usa item,
e a adaga em vez de espada é o que diz "não é a de armadura".

---

## Trecho V — Bronze (17 a 20)

### `bicho_lanceiro_bronze` — Lanceiro de Bronze (comum, nv 17)

| plano | altura | largura | grossura | material | passada |
|---|---|---|---|---|---|
| `bipede` | 1,06 | 1,00 | 0,94 | `metal` | **0,68** |

```python
"bicho_lanceiro_bronze": _e(
    "bipede", 1.18, semente=259, material="metal", largura=0.98, passada=0.68,
    grossura=1.02, arma="lanca", ombreira=True, mat_ombreira="metal",
    roupa=True, mat_roupa="metal",
    cores={"corpo": "#85703d", "cabeca": "#8f7a45", "braco": "#85703d",
           "perna": "#78642f", "roupa": "#e8dcb4", "ombreira": "#dbbd5c",
           "olho": "#faf5c7", "pupila": "#2a2410", "boca": "#1e1a0c",
           "arma": "#c9ab54", "cabo": "#4a3426", "cinto": "#3a2f24",
           "pe": "#6c5a2a"}),
```

Passada **0,68**, a mais longa do lote: ele é o único do bestiário com
`ALCANCE_BASICO = 2`, a lança, e marcha. Quem vê o passo já sabe que ele alcança de
longe antes de levar o primeiro golpe.

> **Revisado em 06/10 depois da captura: peitoral CLARO (`#e8dcb4`, em `metal`).** Na
> primeira versão ele e o Fundidor Cego saíam quase gêmeos — mesma paleta, mesma
> silhueta, e só a arma os separava. O jogador vê o bicho pequeno e de longe **antes**
> de ver a arma.
>
> O conserto não foi dar uma quebra a cada um, foi dar **quebras OPOSTAS**: este fica
> com o tronco mais claro que o corpo, o Fundidor com o tronco mais escuro. Assim eles
> se separam em miniatura e sem a arma. E as duas peças são o que cada ofício veste —
> placa polida e avental de fundição —, não enfeite pendurado para resolver o
> problema.

### `bicho_fundidor_cego` — Fundidor Cego (comum, nv 18)

| plano | altura | largura | grossura | material | passada |
|---|---|---|---|---|---|
| `bipede` | 1,00 | **1,06** | **1,04** | `metal` | **0,50** |

```python
"bicho_fundidor_cego": _e(
    "bipede", 1.00, semente=260, material="metal", largura=1.06, passada=0.50,
    grossura=1.04, arma="machado", ombreira=True, mat_ombreira="metal",
    roupa=True, mat_roupa="couro",
    cores={"corpo": "#7d6a3a", "cabeca": "#3a2c1e", "braco": "#7d6a3a",
           "perna": "#6e5c2c", "roupa": "#2a2018", "ombreira": "#c4a74e",
           "olho": "#cfc49a", "pupila": "#cfc49a", "boca": "#1e1a0c",
           "arma": "#b9a56a", "cabo": "#4a3426", "cinto": "#3a2f24",
           "pe": "#625226"}),
```

**Avental escuro (`#2a2018`) e cabeça escura (`#3a2c1e`) contra o corpo de bronze.**
Passada curta (0,50) contra o 0,68 do Lanceiro: ele procura o chão. É o mais grosso e
largo dos cinco bípedes, porque fundidor é corpo de oficina, não de tropa.

> **Revisado em 06/10 depois da captura, e uma ideia minha caiu aqui.** Eu tinha dado
> a ele `olho` e `pupila` da mesma cor, dizendo que era assim que o desenho falava
> "cego" sem chave nova. **Na imagem, nesse tamanho, a diferença são dois pixels** —
> ele lia igual aos outros três. Era boa no texto e falsa na tela, e só a captura
> pegou.
>
> O olho pálido sem pupila continua, mas agora sobre uma **cabeça escura**: pálido
> sobre escuro lê, pálido sobre bronze não lia. Cabeça escura mais avental dizem
> "fundidor cego" como conjunto.
>
> **Regra de parada, declarada antes da tentativa:** se não ler na próxima captura,
> eu paro. A cegueira passa a ser do nome e do comportamento, não do boneco, e isso é
> resposta legítima — não peço chave nova ao gerador por causa dela.

> **Eu tinha deixado duas cores com oito dígitos aqui e uma dúvida sobre alfa. A
> dúvida foi medida e a resposta é pior que "não aceita".** O `_cor` de
> `tools/bicho_pincel.py` faz `int(h[i:i+2], 16) for i in (0, 2, 4)` — lê **só três
> pares**. Oito dígitos **não dão erro**: os dois últimos são descartados em
> silêncio, a cor sai opaca e nada acusa. Já corrigido acima para `#453822` e
> `#625226`, que era a intenção.
>
> Vale guardar a forma do perigo: **a função não recusa o que não entende, ela
> trunca.** Recusar é barulhento; truncar é silencioso e passa em suíte verde.

### `bicho_arauto_enxofre` — Arauto do Enxofre (mágico, nv 19)

| plano | altura | largura | grossura | material | passada |
|---|---|---|---|---|---|
| `bipede` | 1,04 | 0,96 | 0,90 | `metal` | **0,62** |

```python
"bicho_arauto_enxofre": _e(
    "bipede", 1.24, semente=261, material="metal", largura=0.86, passada=0.62,
    grossura=0.78, arma="cajado", ombreira=False, roupa=True, mat_roupa="pano",
    cores={"corpo": "#7d7a38", "cabeca": "#8f7a45", "braco": "#85703d",
           "perna": "#78642f", "roupa": "#9c9a3e", "ombreira": "#dbbd5c",
           "olho": "#e8f08a", "pupila": "#2a2410", "boca": "#1e1a0c",
           "arma": "#c9ab54", "cabo": "#5a4a2a", "cinto": "#3a2f24",
           "pe": "#6c5a2a"}),
```

**`ombreira=False` e cajado** — é o único Vigia sem ombreira, e é o que separa o
mágico dos dois soldados a distância de tela. O pano amarelo-enxofre (`#9c9a3e`) é a
cor que a família não tem no corpo e que só os dois conjuradores carregam.

### `bicho_boticario_enxofre` — Boticário de Enxofre (suporte, nv 19)

| plano | altura | largura | grossura | material | passada |
|---|---|---|---|---|---|
| `bipede` | **0,96** | 0,94 | 0,88 | `metal` | **0,54** |

```python
"bicho_boticario_enxofre": _e(
    "bipede", 0.86, semente=262, material="metal", largura=1.02, passada=0.54,
    grossura=0.94, arma="adaga", ombreira=False, roupa=True, mat_roupa="pano",
    cores={"corpo": "#c8cc90", "cabeca": "#94804c", "braco": "#8a7544",
           "perna": "#7d6936", "roupa": "#b8b86a", "ombreira": "#dbbd5c",
           "olho": "#f2f6c0", "pupila": "#2a2410", "boca": "#1e1a0c",
           "arma": "#a89a74", "cabo": "#4a3426", "cinto": "#5a5230",
           "pe": "#705e2c"}),
```

**O menor e o mais fino dos cinco bípedes (0,96 e 0,88), e de propósito:** ele é o
suporte, bate menos que o comum da leva por regra cobrada, e o desenho tem de
concordar com a ficha. Adaga, não lança nem machado. Pano mais claro que o do Arauto
(`#b8b86a` contra `#9c9a3e`) para os dois conjuradores não virarem o mesmo boneco.
É o outro que usa item.

### `bicho_wyrm_enxofre` — Wyrm de Enxofre (rápido, nv 20)

| plano | altura | ergue | crânio | material | passada |
|---|---|---|---|---|---|
| `serpente` | 0,86 | 0,58 | 0,094 | `escama` | — (serpente não tem perna) |

```python
"bicho_wyrm_enxofre": _e(
    "serpente", 0.86, semente=263, material="escama", ergue=0.58,
    cranio=0.094, orelha=False, barbatana=True, focinho=0.85,
    cores={"corpo": "#9a9430", "cabeca": "#94763a", "focinho": "#7a5e28",
           "olho": "#ffdb5c", "pupila": "#1a1408", "barbatana": "#e68047",
           "presa": "#f6ece0", "goela": "#4a2e10"}),
```

**A barbatana fica na cor da família (`#e68047`) e o corpo vira enxofre.** É o jeito
de ele continuar sendo reconhecido como Wyrm: a barbatana laranja e o olho dourado
(`#ffdb5c`) são os dois sinais que o jogador aprendeu no Wyrm Comum; o corpo
olivado é a notícia nova. `ergue=0.58` fica entre o Comum (0,62) e a Serpe de Areia
(0,42).

---

## O que eu pedi, e o que a captura respondeu

Os três pedidos originais estão **todos respondidos**, e reescrevo a seção em vez de
apagá-la porque uma das respostas me desmentiu.

**1. A captura dos quatro Vigias — feita, e a minha previsão estava errada.** Eu
escrevi que `material="metal"` no corpo "pode sair espelhado demais", e ofereci
recuar para `couro`. **Saiu o contrário: chapado.** Com contraste 1,30 e brilho 0,45
o corpo lê como latão fosco ou madeira encerada, uniforme, sem quebra que diga placa.

A alternativa que eu tinha deixado pronta **resolveria o problema oposto ao que
existe**, e está descartada por isso — não por alguém ter recusado. Rede de segurança
preparada para o medo errado é pior que nenhuma, porque ela está lá, parece prudente
e alguém pode puxá-la por reflexo.

**E não mudamos o material.** Latão fosco é o que bronze é; mais contraste no `metal`
mudaria **todo bicho futuro de metal** para consertar um caso que é de dado meu e sai
de graça. Mudança larga para problema estreito é quase sempre a troca errada.

**2. O alfa de oito dígitos — respondido, e pior que "não aceita":** o `_cor` lê só
três pares e descarta os dois últimos **em silêncio**. Já corrigido no bloco do
Fundidor Cego.

**3. A `passada` chegando ao plano — o encanamento fechou**, e o `fungo` passou a ler
a chave. Mas **o teste que eu tinha pedido estava mal desenhado e eu o cancelei**:
comparar a passada de duas espécies diferentes não prova nada, porque largura e
grossura do corpo atravessam — medido pela frente de animações, o Boticário com 0,54
dá 43,5% de perna e o Fundidor com 0,50 dá 44,9%. Número maior não garante perna mais
longa **entre bichos distintos**.

O teste certo isola a variável: **a mesma espécie gerada com dois valores**, a Fagulha
Tecida com 0,86 e com 0,28, uma captura contra a outra. Se saírem iguais, a chave não
está chegando — e aí nenhum dos treze valores serve. Os treze continuam certos como
verdade de cada bicho; o que estava errado era o instrumento de conferir.

---

O **Lote B** está escrito em `ESPECIES_LOTE_B.md` — **dez espécies, não oito**, como
eu havia dito aqui. Com ele, as 23 estão especificadas.

---

## ⚠ O que as distâncias de cor deste documento medem — e onde elas NÃO valem

**Medido em 07/10/2026, depois de oito mudanças de cor e uma varredura cega.**

Toda distância citada aqui (os 0,191, os 0,281, a folga de 0,20) compara o valor da
chave **`corpo`** de duas espécies. **`corpo` não é o corpo inteiro.**

| plano | `corpo` cobre | a tabela vale? |
|---|---|---|
| `quadrupede`, `serpente` | quase tudo | **sim** |
| `bipede`, `colosso` | só o tronco — `cabeca`, `braco`, `perna`, `mao`, `pe`, `ombreira` são chaves separadas | **não** |
| `fungo` | **nada**, quando a espécie declara `chapeu` e `talo` — e as quatro declaram | **não** |

**A prova, e ela é de campo, não de raciocínio.** As oito cores trocadas deslocaram
a luminância do bicho desenhado assim: Borralho +18,6 · Wyrm +21,9 · Boca −16,1
(duas quadrúpedes e uma serpente, **as três resolveram**) contra Gesso +3,3 ·
Garganta −2,2 · Guardião −2,5 · Boticário +1,6 · **Arauto +0,1** (bípedes e
colossos, **nenhuma resolveu**). Sem exceção. A cor nova entrou e não apareceu.

**E no `fungo` a tabela não só erra de grau: ela INVERTE a ordem.** Orelha de Pau
contra Pústula de Óxido dá **0,084 por `corpo`** — eu a entreguei como o par mais
arriscado das três — e **0,420 pelo `chapeu`**, que é a massa que domina (57% a 74%
da área, calculado da elipse do chapéu contra a cápsula do talo). É o par mais
seguro dos quatro. Enquanto isso o risco verdadeiro, Orelha × Trombeta Surda, dá
0,155 por `corpo` e **0,091** pela média ponderada por área — e eu não o vi.

**Até existir a ferramenta que mede a luminância do PNG gerado**, estes números
respondem *"as duas espécies declaram cores de tronco parecidas?"* — que não é a
mesma pergunta que *"as duas se parecem na tela?"*. Em quadrúpede e serpente as
duas perguntas coincidem; nos outros três planos, não.

É a mesma família de [[medir o líder não é medir a luta]]: **medir o `corpo` não é
medir o bicho.**
