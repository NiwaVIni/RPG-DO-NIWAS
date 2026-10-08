# Lote B — especificação visual, trechos VI e VII

**Frente:** Balanceamento · **Data:** 06/10/2026 · **Para:** Animações, via Diretor.
**Eu não escrevo em `tools/bicho_especies.py`.** Isto é dado.

**Correção: são DEZ espécies, não oito.** Eu disse oito quando propus os lotes e
contei as quatro **famílias** em vez das espécies. Trecho VI tem cinco e o VII tem
cinco. Dez mais os dez do Lote A fecha as vinte — aritmética que eu devia ter feito
na primeira vez.

Sementes **264 a 273**, continuando de 263.

---

## As duas tabelas, e a que faltou no Lote A

`bicho_especies.py` tem **duas**:

1. **`ESPECIES`** (linha 38) — o desenho. É o que eu especifiquei nos dois lotes.
2. **`INIMIGOS`** (linha 412) — liga o **`enemy_name` exato da ficha** ao id da
   espécie. **Sem ela a espécie existe e ninguém a encontra.**

O meu documento do Lote A trazia só a primeira. A falta é minha e já mandei os dez
pares em separado. Aqui estão os **vinte e três** num lugar só, com os nomes lidos
dos `.tres` e não digitados de cabeça:

```python
## Lote A — trechos IV e V
"Manto de Areia": "bicho_manto_areia",
"Garganta de Duna": "bicho_garganta_duna",
"Serpe de Areia": "bicho_serpe_areia",
"Dorso de Gesso": "bicho_dorso_gesso",
"Ossada Lacrada": "bicho_ossada_lacrada",
"Lanceiro de Bronze": "bicho_lanceiro_bronze",
"Fundidor Cego": "bicho_fundidor_cego",
"Arauto do Enxofre": "bicho_arauto_enxofre",
"Boticario de Enxofre": "bicho_boticario_enxofre",
"Wyrm de Enxofre": "bicho_wyrm_enxofre",
## Lote B — trechos VI e VII
"Nodulo de Ferrugem": "bicho_nodulo_ferrugem",
"Agulha de Mina": "bicho_agulha_mina",
"Guardiao de Veio": "bicho_guardiao_veio",
"Pustula de Oxido": "bicho_pustula_oxido",
"Bigorna Cega": "bicho_bigorna_cega",
"Borralho Andante": "bicho_borralho_andante",
"Fagulha Tecida": "bicho_fagulha_tecida",
"Boca de Fornalha": "bicho_boca_fornalha",
"Vidro Chorado": "bicho_vidro_chorado",
"Geleiforme Nutriz": "bicho_geleiforme_nutriz",
## As três fúngicas de 12 a 15 (ver ESPECIES_FUNGICAS_12_A_15.md)
"Coifa Parda": "bicho_coifa_parda",
"Trombeta Surda": "bicho_trombeta_surda",
"Orelha de Pau": "bicho_orelha_de_pau",
```

> **Os nomes sem acento são de propósito** — `Boticario`, `Nodulo`, `Pustula`,
> `Guardiao`. As fichas foram gravadas assim e a chave tem de bater com o `.tres`.
> Quem "consertar" o acento aqui faz o bicho deixar de ser achado, e **nada acusa**:
> é a mesma forma do `_cor` que trunca em silêncio em vez de recusar.

---

## O encanamento da passada, conferido antes de escrever

`PASSADA_PADRAO` em `bicho_pincel.py:50` — bípede 0,62, quadrúpede 0,55, colosso
0,38, **fungo 0,5**. O `fungo` passou a ler a chave
(`esp.get("passada", PASSADA_PADRAO["fungo"])`, `bicho_corpos2.py:669`). Então a
**Pústula de Óxido deste lote tem passada que funciona** — era a única das vinte que
esperava esse conserto.

Dos dez daqui, **cinco declaram passada**: dois colossos, três quadrúpedes e o
fungo. Os quatro amorfos e o alado não têm perna que balança, e já está medido no
`MAPA_PASSADA_POR_PLANO.md`.

---

## Trecho VI — Geleira (19 a 22)

Família **Ferro Doente** (corpo `#754d38`, borda `#d18552`, olho `#b8f0db`) e
**Guardiões de Pedra** (corpo `#807d73`, borda `#b8b3a1`, olho `#b3f2d9`).

### `bicho_nodulo_ferrugem` — Nódulo de Ferrugem (comum, nv 19)

```python
"bicho_nodulo_ferrugem": _e(
    "amorfo", 0.80, semente=264, material="gosma", largura=1.12,
    bolhas=[(-0.20, 0.52, 0.09), (0.18, 0.60, 0.07), (0.02, 0.32, 0.06)],
    cores={"corpo": "#754d38", "miolo": "#a9663f", "bolha": "#d18552",
           "olho": "#b8f0db", "pupila": "#1e2a24", "pseudopode": "#63412f"}),
```

Amorfo de `gosma` e não de `pedra`: ferrugem úmida escorre, e é isso que separa ele
do Guardião de Veio, que é a mesma paleta em corpo duro. As bolhas são os nódulos do
nome.

### `bicho_agulha_mina` — Agulha de Mina (rápido, nv 20)

```python
"bicho_agulha_mina": _e(
    "alado", 0.62, semente=265, material="quitina", asa="membrana", voo=0.44,
    cranio=0.064, envergadura=0.52, orelha=False, largura=0.82,
    cores={"corpo": "#6b4530", "ventre": "#8a5739", "cabeca": "#754d38",
           "focinho": "#5a3927", "asa": "#43291d", "osso_asa": "#d18552",
           "olho": "#b8f0db", "pupila": "#14201a", "presa": "#e8d8c4",
           "orelha": "#5a3927", "perna": "#5a3927"}),
```

`voo=0.44` é o mais alto do bestiário (o Morcego Sanguíneo é 0,32) e
`envergadura=0.52` contra 0,46 dele: ela é o rápido nv 20 e tem de parecer que chega
antes. `material="quitina"` — brilho 0,30, textura faixa — porque agulha de mina é
casca metálica fina, não pelo. Sem orelha: é inseto, não morcego.

### `bicho_guardiao_veio` — Guardião de Veio (mágico, nv 21)

```python
"bicho_guardiao_veio": _e(
    "colosso", 1.45, semente=266, material="pedra", largura=0.95, passada=0.36,
    cranio=0.078,
    cores={"corpo": "#6a7066", "perna": "#73706a", "braco": "#8c8980",
           "cabeca": "#6e6b64", "mao": "#8c8980", "ombreira": "#b8b3a1",
           "pe": "#63605a", "olho": "#b3f2d9", "entulho": "#d18552"}),
```

**O `entulho` é da cor da ferrugem (`#d18552`), não da pedra** — e é a única coisa
dele que não vem da paleta dos Guardiões. Ele guarda um veio de ferro doente; o que
cai dele é minério, e é isso que diz ao jogador em que masmorra ele está sem precisar
de texto.

### `bicho_pustula_oxido` — Pústula de Óxido (mágico, nv 21)

```python
"bicho_pustula_oxido": _e(
    "fungo", 0.70, semente=267, material="fungo", passada=0.46, chapeu=0.58,
    chapeu_alto=1.05, lamela=False, largura=1.12,
    pintas=[(-0.26, 0.30, 0.16), (0.28, 0.24, 0.13), (0.00, 0.46, 0.11)],
    cores={"corpo": "#8a5739", "talo": "#99643f", "chapeu": "#a9663f",
           "pinta": "#d18552", "olho": "#b8f0db", "lamela": "#7a4e33",
           "braco": "#8a5739", "pe": "#6b4530"}),
```

**É a que esperava o conserto do `fungo`, e agora anda.** Passada 0,46, mais solta
que as três do Santuário (0,42 / 0,38 / 0,30) porque ela é agi 20 contra 12, 10 e 8.
`lamela=False` e pintas grandes: pústula tem bolha por cima, não lâmina por baixo —
e isso a separa da Coifa Parda e da Orelha de Pau, que têm lamela.

### `bicho_bigorna_cega` — Bigorna Cega (tanque, nv 22)

```python
"bicho_bigorna_cega": _e(
    "colosso", 1.35, semente=268, material="pedra", largura=1.38, passada=0.28,
    cranio=0.072,
    cores={"corpo": "#5e4436", "perna": "#523a2d", "braco": "#6b4d3c",
           "cabeca": "#4a3429", "mao": "#6b4d3c", "ombreira": "#d18552",
           "pe": "#423026", "olho": "#8a7a70", "entulho": "#a9663f"}),
```

**A mais alta e a mais larga das vinte, e a passada mais curta (0,28)** — é o tanque
que anda 2 casas, e foi com ela que eu expliquei a ideia da passada no documento
original. Crânio 0,072, o menor de todos: é bigorna, o corpo é o peso.

**Olho em `#8a7a70`, cinza e opaco, e não o verde da família** — ela é *cega*, e usei
a mesma solução do Fundidor Cego: a cegueira entra pela cor, não por chave nova.

> **Eu tinha escrito `#42302680` aqui, com oito dígitos, pela segunda vez hoje.** Já
> corrigido acima para `#423026`. O `_cor` de `bicho_pincel.py` lê só três pares: os
> dois últimos sumiriam calados e a cor sairia opaca sem nada acusar.
>
> **Deixo o aviso e não o valor errado.** Pensei em manter a linha visível como lição,
> mas valor errado dentro de bloco que alguém vai colar é pior que lição boa — quem
> copia não lê a nota de rodapé.

---

## Trecho VII — Fim (22 a 24)

Família **Forja Viva** (corpo `#4d3838`, borda `#ff8f3d`, olho `#ffdb6b`) e
**Geleiformes** (corpo `#70adc7`, borda `#d1f5ff`, olho `#ffffff`).

### `bicho_borralho_andante` — Borralho Andante (comum, nv 22)

```python
"bicho_borralho_andante": _e(
    "quadrupede", 0.80, semente=269, material="pedra", cranio=0.096,
    lombo=0.58, comprimento=0.56, largura=1.06, orelha=False, passada=0.72,
    cores={"corpo": "#585450", "ventre": "#6b4a3a", "cabeca": "#56403e",
           "focinho": "#3e2e2e", "olho": "#ffdb6b", "pupila": "#1a0f08",
           "cauda": "#ff8f3d", "pata": "#ff8f3d", "presa": "#f0ddc4",
           "orelha": "#3e2e2e"}),
```

**Cauda e patas na cor da brasa (`#ff8f3d`) e o corpo em carvão (`#4d3838`)** — é um
monte de borralho que anda: escuro por cima, aceso onde toca o chão e onde se mexe.
Passada 0,72, longa, porque é quadrúpede e o quadrúpede padrão é 0,55.

### `bicho_fagulha_tecida` — Fagulha Tecida (rápido, nv 22)

```python
"bicho_fagulha_tecida": _e(
    "quadrupede", 0.58, semente=270, material="pelo", cranio=0.082,
    lombo=0.48, comprimento=0.62, largura=0.84, orelha=True, passada=0.86,
    cores={"corpo": "#8a3a18", "ventre": "#ff8f3d", "cabeca": "#9c4420",
           "focinho": "#6b2c12", "olho": "#ffdb6b", "pupila": "#1a0f08",
           "cauda": "#ffb45c", "pata": "#ffc878", "presa": "#fff0d4",
           "orelha": "#6b2c12"}),
```

**A passada mais longa das vinte (0,86)** e a mais baixa e comprida do lote (0,58 de
altura, 0,62 de comprimento): é a mais rápida do bestiário e a silhueta tem de dizer
isso antes da barra. Corpo mais claro e mais aceso que o Borralho — ela é a fagulha,
ele é a brasa apagando.

### `bicho_boca_fornalha` — Boca de Fornalha (mágico, nv 23)

```python
"bicho_boca_fornalha": _e(
    "quadrupede", 1.10, semente=271, material="pedra", cranio=0.124,
    lombo=0.66, comprimento=0.50, largura=1.18, orelha=False, passada=0.56,
    cores={"corpo": "#33241e", "ventre": "#ff6b1f", "cabeca": "#3e2e2e",
           "focinho": "#ff8f3d", "olho": "#ffdb6b", "pupila": "#2a1206",
           "cauda": "#5e4442", "pata": "#56403e", "presa": "#ffe8b4",
           "orelha": "#3e2e2e"}),
```

**Crânio 0,124, o maior do lote e maior que o do lobo (0,098)** — o nome é *boca*, e
é a cabeça que tem de ler grande. O focinho e o ventre são os únicos acesos
(`#ff8f3d`, `#ff6b1f`): visto de perfil, parece uma fornalha aberta andando. Passada
0,56, quase o padrão: ele é mágico, não corre.

### `bicho_vidro_chorado` — Vidro Chorado (raro, nv 24)

```python
"bicho_vidro_chorado": _e(
    "amorfo", 0.52, semente=272, material="gosma", largura=0.78,
    bolhas=[(-0.14, 0.44, 0.07), (0.12, 0.54, 0.06)],
    cores={"corpo": "#b8d4d8", "miolo": "#ff8f3d", "bolha": "#e8f4f6",
           "olho": "#ffdb6b", "pupila": "#2a1206", "pseudopode": "#9cc0c6"}),
```

**O menor dos vinte (0,52) de propósito: é o raro, e o jogador tem de notar que
achou algo pequeno.** `gosma` com brilho 0,40 é o material mais perto de vidro
derretido, já que `vidro` não existe na tabela — mesma escolha que eu fiz com `pedra`
no lugar de `areia`.

**O miolo é brasa dentro de um corpo claro** (`#ff8f3d` em `#b8d4d8`): é vidro que
ainda não esfriou, e o calor por dentro é a única coisa que o liga à Forja Viva,
porque o corpo dele é o contrário da família.

### `bicho_geleiforme_nutriz` — Geleiforme Nutriz (suporte, nv 23)

```python
"bicho_geleiforme_nutriz": _e(
    "amorfo", 1.05, semente=273, material="gosma", largura=1.22,
    bolhas=[(-0.22, 0.58, 0.11), (0.20, 0.48, 0.09), (0.00, 0.34, 0.08)],
    cores={"corpo": "#70adc7", "miolo": "#d1f5ff", "bolha": "#a8dcea",
           "olho": "#ffffff", "pupila": "#2a4450", "pseudopode": "#5e94ac"}),
```

**Toda a paleta vem dos Geleiformes, sem desvio nenhum, e é o ponto dela.** Ela é a
única do trecho VII que não é de fogo: o jogador que aprendeu a reconhecer geleia
azul no trecho I encontra a mesma cor na masmorra final, maior (1,05 e 1,22 de
largura, contra 0,80 do Geleiforme Comum) e curando os outros. As três bolhas grandes
são o que ela carrega para remendar.

---

## O que eu peço antes de vocês fecharem o lote

1. **Gravar as 23 entradas do `INIMIGOS`**, não só as do `ESPECIES`. Foi a minha
   falta no Lote A.
2. **Uma captura da Bigorna Cega e da Fagulha Tecida juntas.** São os dois extremos
   da passada das vinte — 0,28 e 0,86 — e se a diferença não for óbvia na imagem, o
   valor não está chegando ou a amplitude está sendo abafada por `_amp`.
3. **Confirmar que a Pústula de Óxido anda.** Ela era a única das vinte que esperava
   o conserto do `fungo`, e é o caso em que a chave e o plano novo se encontram pela
   primeira vez.

Com este lote, as 23 espécies estão especificadas. O que sobra do meu lado é olhar as
capturas: os quatro Vigias de Bronze (`metal` em corpo inteiro) e esses dois extremos
de passada.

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
