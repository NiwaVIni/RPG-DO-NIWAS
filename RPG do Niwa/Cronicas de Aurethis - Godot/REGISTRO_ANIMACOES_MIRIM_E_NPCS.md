# Registro — as animações que faltam para o Mirim e para os 5 NPCs de história

Escrito em 30/09/2026 pela sessão ANIMAÇÕES, a pedido do Diretor. É **registro em
palavras**: nada de arte aqui, e nada implementado. O que este documento faz é
dizer, para cada animação que falta, **qual pose, qual vista, quantos quadros, em
que folha e em que número de célula ela entra**, e o que dela depende do rosto
chegar.

Ler junto: `CODEX_PEDIDO_CAMINHADA_8Q_E_NPCS.md`, que é o pedido de arte já
aberto. Este registro não o substitui — ele diz o que ainda não estava escrito
com número.

## Como o motor numera as células (para que o pedido saia sem ambiguidade)

Toda célula vive em `art/importado/<arquétipo>_<número>.png`, em **256×320 com o
pé em y=304** e fundo transparente. A vista sai da linha: `LINHA_DA_VISTA` em
`ArteImportada.gd` é **0 frente, 2 perfil (olhando para a DIREITA), 3 costas** —
a linha 1 (esquerda) não se recorta, porque o campo espelha o perfil. São,
portanto, **três vistas desenhadas**, não quatro.

| Faixa | O que é | Conta |
|---|---|---|
| 0–13 | as nove células do elenco e as cinco de contato do morador | número fixo |
| 100–195 | a folha completa do Mirim | `100 + folha*16 + linha*4 + coluna` |
| 200–215 | a caminhada de 4 quadros dos catorze | `200 + linha*4 + coluna` |
| 300–331 | o ciclo de **andar** de 8 quadros (22/09) | `300 + linha*8 + n` |
| 340–371 | o ciclo de **correr** de 8 quadros | `340 + linha*8 + n` |
| 380–383 | o quadro de **freio** | `380 + linha` |

Duas coisas técnicas que mandam no pedido, e que valem estar escritas antes das
tabelas:

- **A placa é uma só, com alpha ligado/desligado.** O boneco é um `Sprite3D`
  com `ALPHA_CUT_DISCARD` e billboard cheio (`UnitSprite3D.gd:318`). Não existe
  meia-transparência: véu, capa translúcida e borda esfumada somem ou viram
  serrilha. Quem precisar de tecido vazado precisa dele **opaco ou pontilhado**.
- **A passada é medida do desenho, não escolhida.** `passada_em_casas` mede, no
  quadro de contato de perfil, a largura ocupada pelos dois pés menos um pé, e
  esse número é o que casa a velocidade com a passada. O valor é preso entre
  **0,55 e 1,25 casa**. Quadro de contato em que o pé não aparece devolve o piso
  0,55 — e o boneco troca de desenho quase duas vezes mais do que devia. Isso
  atinge a Amya diretamente (ver a seção dela).

---

## 1. O Mirim

O Mirim é o único dos dezesseis com **folha completa de movimento**: seis folhas
4×4 do Codex (andar, correr, guarda, itens, pistola, queda/vitória), recortadas
em **72 células de 256×320**, três vistas por folha. Ele é também o único com
**vitória desenhada** (célula 183/191/195) — a comemoração dele não deve nada a
ninguém.

### 1.1 O que falta desenhar

| Falta | Poses | Vistas | Quadros | Onde entra | O que o motor faz hoje |
|---|---|---|---|---|---|
| Ciclo de **andar** de 8 quadros | contato → recuo → passagem → elevação, uma perna e depois a outra | 3 | **24** (8 por vista) | células `300 + linha*8 + n` | toca os 4 quadros desenhados dele com cada desenho segurado dois quadros (`PASSO_PARA_FOLHA_DE_QUATRO`): 0,0,1,1,2,2,3,3 |
| Ciclo de **correr** de 8 quadros | corpo inclinado, passada longa, um quadro com os dois pés no ar | 3 | **24** | células `340 + linha*8 + n` | usa 3 dos 4 quadros da folha de corrida dele (coluna 3 nunca entra: células 119, 127, 131) |
| **Freio** | o pé de trás chegando, um quadro só | 3 | **3** | células `380 + linha` | reaproveita `andar_a` ou `andar_b`, escolhido pela fase do ciclo, segurado 0,10 s |

**Total mínimo: 51 células novas.** Nada disso depende de rosto: é corpo, e o
rosto dele já está desenhado e aprovado desde 13/09.

**Diagonais (só se o cliente quiser as 8 direções do pedido de 22/09).** Seriam
mais 4 vistas × (8 andar + 8 correr) + 4 freios = **68 células**, e um aviso
técnico: a numeração atual **não cabe**. `300 + linha*8` com quatro linhas ocupa
300–331, e a corrida começa em 340; linhas 4 a 7 colidiriam. Oito direções pedem
base nova antes da arte chegar. Não estou propondo mexer — estou registrando que
o pedido, se vier, vem com essa consequência.

### 1.2 O que já está DESENHADO e o jogo nunca mostra

Isto é o contrário de uma falta, e por isso é o achado mais útil desta seção:
existe arte paga do Mirim que nunca aparece na tela.

| Desenho | Células | Por que não aparece | O que destravaria |
|---|---|---|---|
| A folha da **pistola** inteira (mirar, disparar, baixar, recarregar) | 164–179, 12 células | o cliente decidiu que o ataque básico dele é o frasco arremessado | uma habilidade que use a arma de fogo, ou a decisão de que a folha fica fora |
| **Beber o tônico** | 151, 159, 163 | o item de cura existe desde 23/09, mas o boneco sempre *arremessa*: não há gesto para o item usado em si mesmo | ligar a pose ao item de alvo próprio — é código, e o código do item é de outro setor |
| **Ajoelhar** e **levantar** | 180 e 182, 188 e 190, 192 e 194 | não existe evento de quase-queda nem de reviver | um estado de "vida crítica" ou um revive; hoje não há nenhum dos dois |
| A linha **esquerda** das seis folhas | 24 células não recortadas | de propósito: o perfil espelha | nada. Não é falta |

### 1.3 A célula que ele não tem, e os quinze têm

Os outros quinze têm um desenho do corpo **envolto na própria aura**, que é a
célula da magia. O Mirim não: a magia dele é o frasco. Todo brilho que ele faz é
efeito do motor (`BattleFX`), nenhum é desenho. Fica registrado como escolha, e
não como defeito — se o cliente quiser aura desenhada para ele, é 1 pose × 3
vistas = **3 células**, e ela entraria como sétima folha.

### 1.4 O que NÃO falta (para ninguém pedir de novo)

Vitória desenhada (é o único que tem), boneco chibi do mapa-múndi (doze células
em `art/mundo_herois/`, já desenhadas — o que falta ali é **ligar**, e é de
outro setor), parado, respiro, guarda, defesa, dano, esquiva, derrota, preparo,
ataque, conjura e uso de item: todos com célula própria.

---

## 2. Os 5 NPCs de história

**Corpo desenhado: nenhum existe.** Zero células, zero folhas. O que existe é a
referência do rosto: cinco fotos de 22/09/2026 em `art/referencias_rostos_npcs/`
(`kishmaya.jpg`, `amya.jpg`, `iago.jpg`, `rossi.jpg`, `alladin.jpg`), **fora do
git**, porque são fotos de pessoas reais. O traço é estilizado, no desenho do
elenco, e não retrato fotográfico. Nada neste projeto é copiado de jogo nenhum:
nem desenho, nem som, nem texto.

Eles **não são moradores**. `Moradores.gd` é explicitamente "gente comum, não
aventureiros", e `ArteImportada.arquetipo_de` reconhece um aliado pelo `id` do
morador guardado em `palette_key`. Um NPC de história precisa de um `id` que seja
o próprio arquétipo da arte (`npc_kishmaya`, `npc_amya`, `npc_rossi`,
`npc_alladin`, `npc_iago`) e de um lugar onde esse `id` seja cadastrado. Isso é
código, vem depois da arte, e fica registrado aqui só para o nome do arquivo já
sair certo na folha.

### 2.1 O que cada um dos cinco precisa, igual para todos

| Animação | Poses | Vistas | Quadros | Onde entra |
|---|---|---|---|---|
| **Caminhada**, no padrão de 22/09 | contato, recuo, passagem, elevação, com as duas pernas | 3 | **24** (8 por vista) | `300 + linha*8 + n` |
| **Freio** | o pé de trás chegando | 3 | **3** | `380 + linha` |
| **Parado com respiração** | 1 quadro de parado + 1 de respiro | 3 | **6** | o parado cai em 0/1/2; o respiro **não tem número hoje** — é derivada de código |
| **Gestos de conversa** | 3 ou 4 quadros (falar, apontar/ofertar, escutar) | 3 | **9 a 12** | **não existe número nenhum.** Sugestão a registrar: `400 + linha*4 + n` |

**Por NPC: 42 a 45 células. Pelos cinco: 210 a 225 células.**

Duas observações que mudam o tamanho do pedido, e por isso ficam escritas:

- **Há um caminho mais barato para eles aparecerem.** A vila já toca uma
  caminhada desenhada de **três quadros por direção** (a dos vinte moradores):
  nove células por pessoa — `0` passagem de frente, `1` de costas, `2` de
  perfil, `3` contato A de perfil, `9` contato B de perfil, `10`/`11` contato
  A/B de frente, `12`/`13` contato A/B de costas. Com nove células o NPC **anda
  na vila hoje**, sem código novo. As 24 do ciclo de oito são o padrão que o
  cliente pediu em 22/09 para o elenco; se ele quiser os cinco em cena antes da
  arte grande, nove por pessoa resolvem.
- **Correr não está sendo pedido.** Nenhuma cena escrita põe um NPC de história
  correndo. Se o roteiro der uma perseguição a algum deles, entram 24 células de
  corrida (`340 + linha*8 + n`) e não estão contadas acima.

### 2.2 Gesto de conversa: o que falta é os dois lados

Vale ser exato, porque aqui falta arte **e** falta motor. `Dialogo.gd` não toca
pose nenhuma: hoje o NPC fica **parado** enquanto a caixa de texto fala. Então o
gesto de conversa é a única animação desta lista que, mesmo com a arte na mão,
ainda não teria onde tocar. A arte é pedido ao Codex; ligar a pose à caixa de
diálogo é trabalho desta sessão, e eu o faço quando a arte chegar.

### 2.3 O que depende do rosto chegar, e o que não depende

**Não depende:** a caminhada, o freio, a cadência, a passada medida, o gesto de
conversa como movimento de corpo. Tudo isso é silhueta e perna, e pode ser
desenhado e medido com o rosto ainda por definir.

**Depende, e é caro se for feito na ordem errada:** o rosto aparece na cabeça de
**todas** as células daquela pessoa — as 24 da caminhada, as 3 do freio, as 6 do
parado e as 12 do gesto. Trocar o rosto depois significa mexer em 45 desenhos.
O pedido de 22/09 já previu isso ("rosto ajustável, com a cabeça numa camada ou
em quadros separados"), e aqui registro a consequência técnica de cada uma das
duas saídas:

- **Cabeça em camada, entregue na folha** (é a que recomendo): a cabeça fica numa
  camada própria do arquivo do Codex, mas a célula que chega ao jogo é **achatada
  com o rosto dentro**. Trocar o rosto é reexportar as 45 células, não redesenhar
  nenhuma. O motor não muda.
- **Cabeça em placa separada no jogo**: aí o motor muda, e muda para pior. O
  boneco é **uma placa só**, com billboard cheio e alpha binário. Uma segunda
  placa para a cabeça pede ponto de encaixe do pescoço escrito na folha, ordem
  de desenho própria, e o billboard aplicado duas vezes — a cabeça gira em torno
  de um eixo e o corpo de outro, e num giro de 45° ela sai do lugar. Só faria
  sentido se o cliente quiser trocar de rosto **em tempo de jogo**, o que ninguém
  pediu.

**E o perfil precisa de rosto próprio.** Rosto desenhado só de frente não se
espelha para o perfil. São **três rostos por pessoa** (frente, perfil, costas —
este último é nuca e penteado), e é isso que a foto de referência tem de
sustentar.

### 2.4 O que é exclusivo de cada um, em movimento

O conceito de cada um já está na tabela do pedido de 22/09. O que segue é o que
**o movimento** tem de resolver em cada caso — é isto que ainda não estava
registrado.

**KishMaya (Kish)** — líder de templo, quase uma deusa: delicada e imponente.
Imponência é postura de **parado**, e aí está o problema: para quem usa a folha
de morador o parado **é o quadro de passagem da caminhada**, ou seja, o corpo no
meio de uma passada. Uma figura solene não pode ficar em pé com as pernas
cruzando. Ela é a única dos cinco que precisa de um **parado desenhado separado
da caminhada**: 1 pose × 3 vistas = 3 células a mais. Traje longo: pelo alpha
binário, véu e manga vazada não passam — opacos ou pontilhados.

**Amya** — estilo oriental, como uma gueixa. É o caso que a medição pega: o traje
longo **esconde os pés**, e `passada_em_casas` mede a passada exatamente na
largura dos pés no quadro de contato. Traje fechado devolve o piso de 0,55 casa,
e ela passaria a trocar de desenho quase duas vezes mais do que a passada real —
o pé (que não se vê) escorregando por dentro da barra. Duas saídas, e a folha tem
de dizer qual: **o quadro de contato mostra o pé saindo da barra**, ou a passada
dela vem escrita à mão e o motor deixa de medir. Passos curtos e ombro quieto são
o movimento dela; o balanço fica na barra do traje, e isso vai desenhado no
quadro.

**Rossi** — jovem nobre, filho de rei, firme e carismático, não mimado. O
movimento é postura: coluna reta, passada regular, sem o gingado dos moradores.
Se tiver capa, ela **não pode ser translúcida** (alpha binário) e, de perfil,
passa na frente do corpo — a capa tem de estar no mesmo desenho da célula, não
numa camada por cima no jogo. Gesto de conversa dele é o mais usado dos cinco se
ele guiar diálogo de corte: vale desenhar os 4 quadros, não 3.

**Alladin** — dançarino renomado do reino de **Suna** (nome fechado em
30/09/2026). É o único cuja **caminhada não é a caminhada**: o cliente pediu
passos de dança no andar e nos gestos. Consequência prática: o ciclo de oito dele
não é o contato→recuo→passagem→elevação genérico, é coreografia, e os oito
quadros têm de fechar em laço sem parecer que ele tropeça ao repetir. Os 3 ou 4
gestos de conversa dele pedem um a mais, de dança parada. Reino de Suna não
existe em código ainda; entra com os NPCs.

**Iago** — comerciante andarilho renomado, carregando mercadoria. A carga muda o
movimento secundário inteiro: o pedido de 22/09 pede "braços em oposição às
pernas", e ele **não pode** ter isso — as mãos estão ocupadas. O balanço dele
sai do quadril e do ombro, e a carga tem de oscilar no contratempo do passo,
senão a mercadoria parece pregada nas costas. A silhueta com carga também é mais
larga que a do elenco: o recorte tem de caber em 256 de largura com o pé ainda
em y=304.

---

## 3. Resumo em números

| Quem | Células que faltam | Depende do rosto? |
|---|---|---|
| Mirim | **51** (24 andar + 24 correr + 3 freio); +3 se quiser aura desenhada; +68 se quiser 8 direções | não |
| Cada NPC de história | **42 a 45**; ou **24** pelo caminho barato (9 da caminhada de morador + 6 parado/respiro + 9 a 12 gestos) | só a cabeça das células; ver 2.3 |
| Os cinco NPCs | **210 a 225** | idem |

## 4. Perguntas abertas — nenhuma delas implementada

Ficam aqui como perguntas, e não como decisão. Nada disso entra em código antes
de o cliente responder.

1. A folha da pistola do Mirim (12 células desenhadas) fica fora do jogo, ou
   ganha uma habilidade?
2. O Mirim tem aura desenhada, ou o brilho dele continua sendo só efeito?
3. Os cinco NPCs entram pelo caminho barato (9 células, andam hoje) ou já no
   padrão de oito quadros?
4. Oito direções, ou as três vistas de sempre? A resposta muda a numeração antes
   de a arte chegar.
5. A Amya mostra o pé no quadro de contato, ou a passada dela vem escrita à mão?
