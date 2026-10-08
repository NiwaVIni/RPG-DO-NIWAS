# Especificação visual: as três espécies fúngicas (12 a 15)

**Frente:** Balanceamento · **Data:** 06/10/2026 · **Para:** Animações, via Diretor.
**Eu não escrevo em `tools/bicho_especies.py`.** Isto é dado; a gravação é de quem
é dono do gerador.

As três fichas já existem em `data/enemies/`: Coifa Parda (comum, nv 12), Trombeta
Surda (mágico, nv 14) e Orelha de Pau (tanque, nv 15), todas da família **Fungos
da Mata**. A paleta de família `inimigo_fungos_da_mata` já existe — estas cores são
de **espécie**, e saem dela para as três não virarem a mesma mancha.

Sementes 184, 185 e 186, continuando a sequência da família (Chapéu Cinzento 181,
Mãe-Esporo 182, Sopro de Mofo 183).

---

## Antes dos dados: um terceiro bloqueio, e ele é destas três

Fui conferir o encanamento antes de declarar `passada`, e o estado é este:

| plano | lê `esp["passada"]`? | onde |
|---|---|---|
| `bipede` | **sim**, default 0,62 | `bicho_corpos.py:146` |
| `quadrupede` | **sim**, default 0,55 | `bicho_corpos2.py:86` |
| `colosso` | **sim agora**, default 0,38 | `bicho_corpos2.py`, em `colosso()` |
| `fungo` | **sim** (ligado em 06/10) | `bicho_corpos2.py:669` |

Duas coisas que corrigem o que estava dito:

1. **O `colosso` já foi ligado.** Não está pendente — o comentário de vocês no
   próprio trecho descreve o conserto e diz que foi verificado injetando
   `passada=0.28` no Colosso e no Guardião de Pedra. Confirmo pelo código.
2. **O plano `fungo` NÃO lia a chave quando escrevi isto, e passou a ler no mesmo dia**
   — `bicho_corpos2.py:669` faz hoje `esp.get("passada", PASSADA_PADRAO["fungo"])`, e
   **os três valores abaixo funcionam**. O parágrafo original fica corrigido e não
   apagado, porque ele registra por que os três foram declarados mesmo quando não
   serviam: o plano sai do que o bicho é, não do que o gerador suporta. Era assim: na
   pose `andar` ele faz um gingado (`_seno(fase) * 0.10 * _amp(esp)`) e um balanço
   de braço por cosseno; `passada` não aparece. Então os três valores abaixo
   ~~nascem mortos até alguém ligar a chave no `fungo`~~ (resolvido), do mesmo jeito que os
   quatro do colosso nasciam.

**Declaro os três de qualquer jeito, e não troquei o plano de nenhum para fugir da
espera.** As três são fungo com chapéu e talo — é o que elas são. Trocar para
`bipede` só porque o bípede já lê a chave seria mentir sobre o bicho para agradar o
gerador, e é exatamente o que o Diretor pediu para não fazer.

E uma conferência que vale para as 70: **nenhuma espécie declara `passada` hoje**
(`grep -c passada tools/bicho_especies.py` → 0). O conserto do colosso ainda não
tem o que ler. A dívida das 50 velhas continua inteira e não é desta rodada.

---

## As três espécies, como dados

A forma é a do `_e(plano, altura, **kw)`, e usei **só kwargs que o plano `fungo` já
aceita** nas duas espécies fúngicas existentes — `semente`, `chapeu`,
`chapeu_alto`, `lamela`, `largura`, `pintas`, `cores`. Não inventei chave nova.

### `bicho_coifa_parda` — Coifa Parda (comum, nv 12)

| campo | valor |
|---|---|
| plano | `fungo` |
| altura | **0,88** × herói |
| largura | 1,00 |
| material | fúngico, carne de cogumelo úmida (implícito no plano) |
| passada | **0,42** |
| chapeu | 0,40 · chapeu_alto 0,46 · lamela `True` |

```python
"bicho_coifa_parda": _e(
    "fungo", 0.88, semente=184, passada=0.42, chapeu=0.38, chapeu_alto=0.72, largura=0.92,
    lamela=True,
    pintas=[(-0.28, 0.22, 0.12), (0.26, 0.32, 0.10), (0.00, 0.44, 0.08)],
    cores={"corpo": "#a89177", "talo": "#bda78a", "chapeu": "#6e5a44",
           "pinta": "#d8c6ab", "olho": "#3a2c1e", "lamela": "#9c8669",
           "braco": "#b09977", "pe": "#93806a"}),
```

**Por quê assim.** É o degrau entre o Chapéu Cinzento (0,80) e a Mãe-Esporo (1,10):
o jogador tem de ver o mesmo cogumelo crescido, não outro bicho. "Parda" é a cor —
puxei o chapéu para um marrom fechado (`#6e5a44`) contra o cinza-areia do Chapéu
Cinzento (`#8a8478`), que é a única diferença de leitura que importa a essa
distância. Olho escuro e sem brilho: ela não conjura.

### `bicho_trombeta_surda` — Trombeta Surda (mágico, nv 14)

| campo | valor |
|---|---|
| plano | `fungo` |
| altura | **1,15** × herói |
| largura | 0,86 |
| material | fúngico, oco, parede fina como couro seco |
| passada | **0,38** |
| chapeu | 0,30 · chapeu_alto 0,95 · lamela `False` |

```python
"bicho_trombeta_surda": _e(
    "fungo", 1.15, semente=185, passada=0.38, chapeu=0.30, chapeu_alto=0.95,
    lamela=False, largura=0.86,
    pintas=[(-0.16, 0.58, 0.07), (0.14, 0.66, 0.06)],
    cores={"corpo": "#3e3a42", "talo": "#6b6058", "chapeu": "#2e2a28",
           "pinta": "#8a8076", "olho": "#cfe0b8", "lamela": "#4a423c",
           "braco": "#625850", "pe": "#4e4640"}),
```

**Por quê assim.** É a mais alta das três e a mais estreita: um funil de boca para
cima, quase preto, `chapeu_alto` em 0,95 para o chapéu virar tubo em vez de guarda-
chuva. **`lamela=False` é de propósito** e é a única das três sem lâmina por baixo —
trombeta não tem lamela, tem veia lisa, e isso dá à família três silhuetas
distinguíveis de longe em vez de três chapéus. O olho é o único claro (`#cfe0b8`),
porque ela é a mágica: é o que o jogador procura quando escolhe em quem bater
primeiro.

### `bicho_orelha_de_pau` — Orelha de Pau (tanque, nv 15)

| campo | valor |
|---|---|
| plano | `fungo` |
| altura | **0,95** × herói |
| largura | **1,30** |
| material | fúngico endurecido, lenhoso — casca, não carne |
| passada | **0,30** |
| chapeu | 0,52 · chapeu_alto 0,18 · lamela `True` |

```python
"bicho_orelha_de_pau": _e(
    "fungo", 0.95, semente=186, passada=0.30, chapeu=0.52, chapeu_alto=0.18,
    lamela=True, largura=1.30,
    pintas=[(-0.36, 0.26, 0.14), (0.34, 0.30, 0.12), (0.02, 0.38, 0.10)],
    cores={"corpo": "#6b6154", "talo": "#6a5339", "chapeu": "#4a3a28",
           "pinta": "#c6b094", "olho": "#f0c060", "lamela": "#d9c7a8",
           "braco": "#846a4c", "pe": "#5e4a34"}),
```

**Por quê assim.** É o tanque, e a leitura tem de dizer isso antes de o jogador ler
a barra: **a mais larga (1,30) e a mais achatada (`chapeu_alto` 0,18)** — uma
prateleira saindo do tronco, não um guarda-chuva. A lamela clara por baixo
(`#d9c7a8`) contra o chapéu quase preto é o contraste que faz a borda aparecer de
longe, e é ela que diz "isto é grosso". Olho âmbar (`#f0c060`), o mesmo da
Mãe-Esporo, porque os dois são os corpos grandes da família.

---

## O contraste entre as três, que é o ponto

| | altura | largura | chapeu_alto | lamela | chapéu |
|---|---|---|---|---|---|
| Coifa Parda | 0,88 | 1,00 | 0,46 | sim | marrom fechado |
| Trombeta Surda | **1,15** | **0,86** | **0,95** | **não** | quase preto |
| Orelha de Pau | 0,95 | **1,30** | **0,18** | sim | quase preto, borda clara |

Alta e fina, média e redonda, baixa e larga. Nenhuma das três precisa da cor para
ser distinguida — é o que a regra das duas repetições de silhueta cobra, e aqui
está gasta em zero: três silhuetas para três espécies.

---

## As outras dezessete: quanto levam

**O plano, a altura e a passada das vinte já estão declarados** em
`BESTIARIO_15_A_24.md`, da rodada passada. O que falta por espécie é o mesmo que
está acima: **as 8 ou 9 cores, os kwargs de forma do plano, a semente e as
pintas** — cerca de doze valores cada.

Dezessete espécies em cinco planos diferentes (`bipede`, `quadrupede`, `colosso`,
`amorfo`, `serpente`), e cada plano aceita kwargs próprios que eu tenho de conferir
na espécie existente antes de usar, como fiz aqui. **Uma rodada de trabalho**, e eu
prefiro entregar em **dois lotes por trecho** a entregar tudo de uma vez:

1. **Lote A — trechos IV e V, nove espécies** (Areia Cantante, Ossada Lacrada,
   Vigia de Bronze, Wyrm de Enxofre). Dá para o ANIMAÇÕES começar enquanto eu
   escrevo o resto.
2. **Lote B — trechos VI e VII, oito espécies** (Ferro Doente, Forja Viva,
   Guardião de Veio, Geleiforme Nutriz).

Duas coisas que eu peço antes do Lote A, e as duas são de vocês:

- **a chave `passada` ligada no plano `fungo`**, senão as três de hoje ficam de
  enfeite;
- **confirmação de que `_e` aceita `passada=`** na prática e não só na forma. Pelo
  código aceita (`_e` faz `d.update(kw)`), mas **nenhuma espécie declara a chave
  hoje**, então nenhuma linha de gerador já passou por esse caminho. Primeira vez
  que uma chave é usada é onde o defeito mora — foi assim com o `SO_GERADOR`.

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
