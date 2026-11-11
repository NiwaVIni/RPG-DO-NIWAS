# O tamanho real de trocar o 3D por cidade pintada

Levantado em 11/11/2026, a pedido da cliente. **Tudo aqui é contado na árvore,
não estimado.** Onde eu não medi, está escrito que não medi.

---

## 1. O que já existe

### A arte — e ela é mais do que eu pensava

| | |
|---|---|
| pinturas em `Cidades/` | **112** |
| por cidade | **7 áreas** × 16 cidades |
| resolução | 1536×1024, lossy q90 desde 10/11 |
| **são todas EXTERIORES** | 1 das 112 tem nome de interior (`marcos_posto_04_oficina_das_rodas`) |

Os nomes batem com os ids do jogo (`selane_docas`, `pomar_alto`, …), e as 7 de
cada cidade são **lugares distintos**, não variações: *canal das cestas, pátio
das redes, rua dos armazéns, cais da lota, escadaria da maré, ponte dos
estaleiros, portão da maré*.

### O modelo do Codex — uma cidade pronta, de dezesseis

`art/areas_conectadas/porto_v2/cidade.json`, 20 KB, cobre **1 exterior + 4
interiores** e contém, para a área de fora:

- `walk_polygon` com **34 pontos** desenhados à mão sobre a pintura
- 3 câmeras, `route` com 12 pontos, 3 corredores de caminhada
- porta, raio de porta, posição de retorno, ponto de partida
- `water_polygon` com 8 pontos, 4 luzes, altura do sprite
- 4 portais e 6 conexões entre áreas

As regras disso estão traduzidas em `PortoModelo.gd` (721 linhas) e
`PortoContinuo.gd` (347).

> **CORRIGIDO EM 11/11:** esta linha dizia que as duas somavam *"1.068 linhas,
> sem desenho e sem nó"*. **Falso, e a metade errada era a que importava.** Só o
> `PortoModelo` é regra pura. O `PortoContinuo` **desenha** — duas camadas,
> oclusores, elenco real — e tem cena (`scenes/previews/PortoContinuo.tscn`),
> testada em 15/09 com 79/0 e GIFs. Eu li o nome da pasta (`previews/`) e
> concluí "é prévia, não desenha"; bastava abrir o arquivo. **O erro inflava o
> trabalho que faltava:** eu disse que era preciso construir a cena que desenha,
> e ela já existia.

### O 3D que sairia

`VilaCena` 1.587 + `VilaHUD` 147 + `TerrainBuilder` 3.197 + `TerrainMaps` 1.265
= **6.196 linhas**.

### O conteúdo que teria de migrar

| | |
|---|---|
| lugares em `Vilas.VILAS` | **59** |
| exteriores | 16 |
| **interiores** | **38** |
| masmorras | 5 |
| NPCs colocados | 102 |
| portas | 38 |
| bichos colocados | 40 |
| linhas de mapa ASCII | 529 |

---

## 2. A conta POR CIDADE

Para uma cidade sair do 3D e entrar na pintura:

1. **7 polígonos de caminhada**, um por área, à mão sobre a pintura. Pelo
   padrão do Porto, ~34 pontos cada → **~240 pontos por cidade**.
2. **7 conjuntos de câmera, rota, ponto de partida e retorno.**
3. **As ligações entre as 7 áreas** — o Porto tem 4 portais e 6 conexões para
   1 exterior + 4 salas; com 7 áreas o número cresce.
4. **Migrar o conteúdo daquela cidade** de coordenada de grade ASCII para
   coordenada de pintura (0..1): os NPCs, as portas, os baús, os bichos.
5. **Os 2 a 4 interiores dela** — e aqui está o buraco.

---

## 3. Os dois buracos que decidem o tamanho

### 3.1 Trinta e oito interiores sem pintura

As 112 são exteriores. Os 38 interiores do jogo — taberna, armazém, salão da
fortaleza, casa do forno, botica, serraria — **não têm arte pintada**. Existem
3 conceitos de interior em `art/cidades_conceitos/v1/`, de 14 imagens no total.

São três saídas, e nenhuma é minha:

- **pedir 38 pinturas de interior** (mesma proporção do que já foi feito: 112);
- **manter os interiores em 3D** e pintar só os exteriores — o jogo fica com
  duas linguagens visuais, e quem entra numa porta troca de mundo;
- **cortar os interiores** do beta e deixar as portas fechadas.

### 3.2 A batalha não tem fundo nenhum

Zero arte de fundo de batalha na árvore — procurei por `batalha`, `arena` e
`combate` em `art/`. O campo tático hoje é geometria gerada pelo
`TerrainBuilder` a partir do desenho ASCII, e esse desenho **é regra de jogo**:
o que custa quanto, o que bloqueia, quem está em cima de quê, cobrado por 17
asserções por campo na `CenariosTests`.

Então remover o 3D da batalha **não é trocar o fundo**: é substituir o sistema
que define a geografia da luta. E sem arte, não há o que pôr no lugar.

---

## 3.3 E O ACHADO QUE MUDA A CONTA: os dois conjuntos de arte NÃO são o mesmo

Fui abrir o `GUIA.md` e medir as imagens do Codex, e o modelo dele tem outra
forma:

| | o Codex (porto_v2) | o conjunto `Cidades/` |
|---|---|---|
| exterior | **1 pintura CONTÍNUA**, 2172×724 | **7 pinturas separadas**, 1536×1024 |
| como se anda | uma rua só; as câmeras **enquadram** pedaços dela | 7 telas distintas |
| interiores | **4 pinturas**, 1448×1086, existem | nenhuma |

O guia é explícito: *"Cais ↔ Mercado ↔ Rua dos Lares formam uma rua contínua.
As mesmas fachadas, o chão e a mureta permanecem nas mesmas coordenadas;
somente o enquadramento muda."* As três câmeras do `cidade.json` são
**enquadramentos de uma pintura só**, não três pinturas.

**Então as 112 não servem como estão para o modelo do Codex.** Ou se usa cada
uma como uma área fechada com transição na borda — que é outro jogo, com corte
entre telas —, ou se pede exteriores contínuos por cidade, que é arte nova.

**E o Porto tem os quatro interiores pintados** (`porto-estalagem`,
`porto-oficina`, `porto-botica`, `porto-casa`). Os outros quinze não têm
nenhum. Ou seja: a cidade que o Codex entregou está **completa**, e é a única.

---

## 4. O que eu NÃO medi

- **Quanto tempo leva desenhar um polígono de 34 pontos** sobre uma pintura.
  Não sei e não vou chutar. **Fui ver se o `EXPLORAR.html` era um editor: não
  é.** São 2,5 KB, só um visualizador com `canvas` — quem desenhou aqueles
  polígonos foi o **Codex**, não uma ferramenta do repositório. Isso é boa
  notícia e não má: significa que a autoria por cidade é **trabalho do Codex**,
  do mesmo tipo que ele já entregou uma vez, e não trabalho manual seu.
- **Se as 7 áreas de cada cidade se ligam entre si de forma óbvia** ou se a
  ligação é desenho caso a caso.
- Quanto do `VilaCena` é reaproveitável: ele faz muito mais que terreno —
  diálogo, loja, estalagem, baú, encontro, ronda de bichos. Essa parte não
  depende de 3D e provavelmente fica.

---

## 5. A leitura honesta

**A parte mais cara já está feita e é a arte:** 112 pinturas de exterior
existem, estão no jogo e a cliente aprovou a qualidade delas.

**O que falta não é o exterior — é o resto:** 38 interiores sem arte, a batalha
sem arte nenhuma, e ~240 pontos de polígono por cidade × 16.

**A decisão que destrava tudo não é técnica, é de formato:** as 112 pinturas
que já existem são 7 telas separadas por cidade, e o modelo do Codex pede UMA
pintura contínua por cidade. São dois jogos diferentes de andar — um com corte
entre telas, outro com rua contínua.

**Enquanto isso não for decidido, nenhum tamanho é confiável**, porque as duas
saídas têm custos de ordem diferente: usar o que existe é engenharia, pedir
contínuos é arte nova para 16 cidades.

---

# 6. A DECISÃO FOI TOMADA: rua contínua por cidade (11/11/2026)

A cliente escolheu o modelo do Codex — **uma pintura contínua por cidade**, com
as câmeras enquadrando pedaços dela, como no Porto das Velas. Isto fecha a
pergunta de formato e torna a conta abaixo possível.

## 6.1 O que o modelo do Codex JÁ resolve

`PortoModelo.gd` não é um esboço. Ele já implementa, em 721 linhas sem desenho:

- **piso e validade** — por onde se pode andar (`pisos`, `valido`)
- **caminho** — grafo e rota entre dois pontos (`nos`, `_grafo_de`, `caminho`)
- **portas** — portal, proximidade, entrar, sair, soleira
- **câmera** — qual enquadramento vale, e a troca entre eles
- **passo** — o andar, com velocidade por tipo de piso
- **moradores** — `vaguear` e `ponto_de_passeio`: o guia diz que *"o herói e os
  vinte moradores andam pelas mesmas regras"*
- **interagir**

É a parte difícil, e está feita e coberta por `tests/porto_continuo_test.gd`.

## 6.2 O que falta, UMA VEZ SÓ (não por cidade)

1. ~~A cena que DESENHA.~~ **JÁ EXISTIA** — ver a correção acima. O que faltava
   era ligá-la ao jogo, e isso foi feito em 11/11.
2. **Trazer do `VilaCena` o que não depende de terreno** — e é quase tudo o que
   o jogador faz: diálogo, loja, estalagem, baú, encontro de bicho, ronda. Nada
   disso usa o 3D; usa posição e colisão, que o modelo já dá.
3. **A máscara de profundidade** — dizer a partir de que linha o cenário passa
   à frente do boneco. É o que travou o caminho pintado em 23/09. Para o Porto,
   o Codex resolveu com `porto_oclusao.json`, que **já existe na árvore**.

## 6.3 E AGORA O NÚMERO, POR CIDADE

Medido, com a média das 16:

| por cidade | quantidade | quem faz |
|---|---|---|
| exterior contínuo | **1 pintura** (~2172×724) | arte |
| interiores | **2,4** (1448×1086) | arte |
| `cidade.json` | 1 (~20 KB: polígono ~34 pontos, câmeras, rota, portais) | **Codex** |
| máscara de oclusão | 1 (`*_oclusao.json`) | **Codex** |
| NPCs a reancorar | **6,4** | migração |
| portas a reancorar | **2,4** | migração |

**Nas dezesseis, descontando o Porto das Velas, que já está pronto:**

| | total | falta |
|---|---|---|
| exteriores contínuos | 16 | **15** |
| interiores pintados | 38 | **34** |
| `cidade.json` | 16 | **15** |
| máscaras de oclusão | 16 | **15** |
| NPCs a reancorar | 102 | **~92** |
| portas a reancorar | 38 | **~34** |

**49 pinturas novas** (15 exteriores + 34 interiores) é o número que manda. É
quase metade do que já foi feito em `Cidades/` (112), e aquilo não saiu em dois
dias.

## 6.4 O que fica de fora desta conta, e tem de ser dito

- **A batalha continua sem resposta.** Não há arte de arena, e o campo tático
  não é fundo: o desenho ASCII é regra, cobrada por 17 asserções por campo. A
  decisão de hoje é sobre **cidades**; a batalha é outra conversa.
- **As 112 pinturas que já existem não entram neste caminho.** Elas são sete
  telas separadas por cidade, e o modelo escolhido pede uma contínua. Não se
  perdem — ficam como o que já são: o mapa-múndi.
- **Não converti nada disto em dias.** Não sei quanto o Codex leva por cidade
  nem quanto a arte leva por pintura, e chutar seria pior que não dizer.

## 6.5 A ordem que eu recomendo

**Uma cidade inteira primeiro, da arte ao jogo, antes de pedir as outras
quinze.** O Porto das Velas já tem a arte e o `cidade.json`; o que falta nele é
só a cena que desenha e a migração do conteúdo. Fazer o Porto rodar DENTRO do
jogo responde, com uma cidade, perguntas que nenhuma estimativa responde: se a
máscara chega, se o passo parece certo, se 6 NPCs vagueando bastam para a praça
parecer viva.

E se a resposta for não, o custo foi uma cidade — não dezesseis.
