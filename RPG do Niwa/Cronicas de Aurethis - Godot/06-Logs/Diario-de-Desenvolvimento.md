> **O que é este arquivo.** Era `docs/PLANO.md`, movido para cá em 11/09/2026.
> É o **diário datado da Direção**: o quadro de blocos, as pausas, e o relato
> longo de cada passada — com o porquê de cada decisão técnica e os números
> medidos, de 25/08/2026 em diante.
>
> Para o resumo curto do que mudou por dia, veja o
> [Changelog](Changelog.md). Para o que está em aberto agora, veja o
> [Backlog](../01-Planejamento/Backlog.md) e o [STATUS](../STATUS.md).
>
> A ordem de trabalho vigente está em
> [Ordem de Desenvolvimento](../01-Planejamento/Ordem-de-Desenvolvimento.md) —
> os "blocos" citados abaixo são a nomenclatura antiga das mesmas etapas.

---

# Plano em curso — quadro da Direção

Documento vivo. A Direção atualiza a cada passada e a cada pausa. Se este
arquivo discordar de `EQUIPE.md`, `EQUIPE.md` manda: aqui é estado, lá é regra.

Estrutura vigente: **cinco divisões e uma direção** (30/08/2026).
Cadência: pausa a cada ~60 min, no primeiro ponto de entrega seguro.

## Legenda

`[ ]` não começou · `[~]` em curso · `[x]` entregue e conferido · `[!]` reprovado pela Direção

---

## Ordem dos blocos

A ordem não é por importância, é por **dependência**: cada bloco entrega o que
o seguinte precisa para não trabalhar no escuro.

| Bloco | Divisão | Por que vem aqui |
|---|---|---|
| 1 | **Balanço** | as 16 árvores são a maior dívida do projeto, e elas decidem que habilidade existe — o que a Divisão 5 vai ter de animar |
| 2 | **Personagens** | polimento da arte importada e as animações das habilidades que o bloco 1 definiu |
| 3 | **Mundo** | onde ficam as vilas e por onde se entra nelas — sem isso a Divisão 4 não tem lugar para pôr NPC |
| 4 | **NPCs** | sistema de diálogo e a cena de vila, no lugar que o bloco 3 marcou |
| 5 | **Layout de Batalha** | fecha lendo tudo que os quatro blocos criaram, e paga a dívida do alinhamento de arma |

---

## Bloco 1 — Divisão 2, Balanço

- [x] **1.1** As 16 árvores pessoais. Hoje há 59 nós genéricos e nenhuma árvore própria. Cada árvore respeita a identidade fixa da pessoa (`Identidades.gd`) e não repete nó de outra.
- [x] **1.2** Teste que cobra: nenhuma árvore igual a outra; toda árvore alcançável com o BP que o ritmo de 2 batalhas/nível entrega.
- [x] **1.3** Revisar Armas contra as árvores: arma e nó não podem dar o mesmo bônus pelo mesmo preço.
- [x] **1.4** Conferir que toda habilidade nova tem MP para ser usada (a falha de `mmp = 0` não pode voltar).

**Conversa obrigatória:** com Personagens (1.1 → toda habilidade nova vira um pedido de animação); com Layout (1.1 → a tela da árvore precisa caber 16 desenhos diferentes).

## Bloco 2 — Divisão 5, Personagens

- [ ] **2.1** (depois do 2.2 — ordem invertida em 30/08: polir sem folha de contato é polir no escuro) Polir a arte importada das duas folhas: pés no chão, altura consistente, contorno limpo, ruído de compressão removido. **Polir, não refazer.**
- [x] **2.2** Folha de contato ampliada de todos os 16 lado a lado — é onde se julga, nunca na captura do jogo.
- [x] **2.3** Animações que faltam: magia, dano e vitória. Golpe já está medido do vídeo e não se mexe.
- [ ] **2.4** Animação para as habilidades que o bloco 1 criou.

**Conversa obrigatória:** com Balanço (2.4); com Layout (2.1 → âncora dos pés e qual retrato o HUD lê); com NPCs (mesma mão: escala, paleta, contorno).

## Bloco 3 — Divisão 3, Mundo

- [ ] **3.1** Marcar as vilas nas 12 regiões: quantas, onde, e o que cada uma é.
- [ ] **3.2** Ponto de entrada de vila — como se sai do mapa-múndi e se entra na cena de vila.
- [ ] **3.3** Passada de câmera e luz nos campos já entregues, com a régua de proporção do bloco de referência.

**Conversa obrigatória:** com NPCs (3.1 e 3.2); com Layout (3.3 → câmera não esconde painel).

## Bloco 4 — Divisão 4, NPCs

- [ ] **4.1** Sistema de diálogo: caixa em camada, nome de quem fala, indicador de "há mais texto", máquina de escrever com pulo por botão, pausa por código de controle.
- [ ] **4.2** Cena de vila/hub navegável, no ponto que o bloco 3 marcou.
- [ ] **4.3** Elenco de NPCs: arte, identidade e fala. Mesma mão dos 16.
- [ ] **4.4** Teste: toda fala tem dono, toda vila tem saída, nenhum diálogo prende o jogador.

Fora desta rodada, por decisão do cliente: loja, missão, entregador de tarefa.

**Conversa obrigatória:** com Mundo (4.2); com Personagens (4.3); com Balanço (4.3 → NPC não promete recompensa que a conta não paga).

## Bloco 5 — Divisão 1, Layout de Batalha

- [ ] **5.1** Alinhamento da arma no HUD — dívida herdada da frente antiga.
- [ ] **5.2** Tela da árvore de habilidades para os 16 desenhos do bloco 1.
  **A chave ja esta definida e conferida:** `ProgressionGraph.obter(u.unit_name)`.
  As chaves de `NodeCatalog.ARVORES` sao exatamente `Identidades.nomes()`; nome
  desconhecido cai na roda generica sem quebrar. Nao precisa de tabela de
  traducao nem de tratamento de erro.
- [ ] **5.3** Conferir que toda tela nova é **alcançável** a partir de outra tela. Já houve onze personagens completos que não apareciam em lugar nenhum.
- [ ] **5.4** Passada de leitura: nenhum painel tapa o alvo, nenhum número importante fica fora da tela.

**Conversa obrigatória:** com todas. Layout é quem lê o trabalho dos outros quatro.

---

## Registro de pausas

| # | Quando | O que foi feito | O que testar |
|---|---|---|---|
| 1 | 30/08/2026 | Bloco 1 inteiro (16 arvores, 48 habilidades, 3 testes novos). Bloco 2.2 (folha de contato). Conserto da IA de habilidade em si mesma. | abrir `capturas/folha_polimento.png`; rodar as 5 suites; ver que a tela de arvore ainda mostra a roda GENERICA — as 16 nao estao ligadas |

---

## Pedidos pendentes à Direção

Mudança em arquivo compartilhado que uma divisão pediu e a Direção ainda não
aplicou. Vazio é bom sinal.

| De | Arquivo | O que muda | Estado |
|---|---|---|---|
| Divisao 5 (ex-codigo) | `TacticsAI.gd`, `TacticsTests.gd`, `Simulacao.gd` | IA passa a pontuar habilidade usada em si mesma; teste e contador de escolha | na arvore, verde — aguarda o cliente autorizar commit |
| Divisao 5 | arte da Vicent | 5,6% mais baixa de perfil — e a pose, nao o recorte; uniformizar seria refazer | pergunta aberta com o cliente |
| ~~Divisao 5~~ | ~~`tests/TacticsTests.gd`~~ | teste: nenhuma tabela de tempos do `UnitSprite3D` pode render uma imagem so (4 tabelas, por iteracao) | APLICADO em 30/08, conferido por reversao (48 casos) |
| Divisao 1 | tela da arvore (5.2) | as 16 arvores existem e passam nos testes, mas ninguem chama `obter(quem)` — invisiveis no jogo | na fila, bloco 5 |
| Direcao | ciclo de jogo | acampamento -> mapa-mundi -> preparacao: a tela existe e ninguem a chama | pergunta aberta com o cliente |

---

## Atribuicao das sessoes — 30/08/2026

| Sessao | Divisao | Bloco | Estado |
|---|---|---|---|
| `OS 16` | 2 — Balanco | 1 (as 16 arvores) | despachado |
| `Cronicas de Aurethis` | 5 — Personagens | 2, itens 2.1–2.3 | despachado |
| `cronicas-de-aurethis-8e` | Direcao | confere, junta, pausa | em curso |

O item 2.4 (animacao das habilidades novas) so abre quando o Bloco 1 entregar a
lista de habilidades. Blocos 3, 4 e 5 seguem em fila.

---

## Decisoes da Direcao — 30/08/2026, delegadas pelo cliente

O cliente delegou as quatro perguntas abertas e mandou prosseguir. Testa
**amanha as 10h**. Roteiro de teste: `TESTAR.bat` na raiz do projeto.

| Pergunta | Decisao | Razao |
|---|---|---|
| Commitar | **Sim** — `830c14b5`, 982 verdes | tres divisoes na mesma arvore sem commit e risco sem beneficio |
| Mapa-mundi | **Ligar**: acampamento -> mundo -> preparacao | tela que ninguem alcanca e trabalho que nao existe |
| Vicent 5,6% | **Fica** | a ordem e polir, nao refazer; a causa e a pose |
| Folha de arte nova | **Nao por agora** — FX proprio primeiro | pedir desenho antes de ver o que o FX resolve e pedir no escuro |

Passada em curso: `OS 16` -> Divisao 1 (5.2 tela da arvore + 5.3 mapa-mundi
alcancavel). `Cronicas de Aurethis` -> Divisao 5 (2.4 gramatica de remate + FX
por elemento nos seis remates que colidem).

---

# Consolidacao — 31/08/2026: uma sessao so

Por ordem do cliente, o trabalho das tres sessoes (`DIRECAO`, `OS 16`,
`Cronicas de Aurethis`) passa a correr **inteiro em `Cronicas de Aurethis`**.
As outras duas param. Este bloco existe para que quem continuar nao precise ler
conversa nenhuma: o estado esta aqui.

## A passada de 30-31/08, commit a commit

| Commit | O que e |
|---|---|
| `830c14b5` | as 16 arvores pessoais, 48 habilidades, a IA que enxerga habilidade em si mesma, o teste das 4 tabelas de animacao |
| `9a41aa6a` | 5.2 — a arvore pessoal chega na ficha (`CharacterProgress` pedia a roda generica em seis lugares) |
| `3ae5bbe0` | tira a sonda `_arv.gd` que entrou por engano |
| `ae7d4abd` | 5.3 — o botao do mapa, e o teste que varre o codigo atras de tela orfa |
| `d1931f60` | 5.3 aplicado — as tres conexoes em `TacticsScene.gd`, que e compartilhado |
| `9b19af74` | a regra de commit: `git add` so com caminho nomeado |
| `69545db1` | seis remates que acendiam a mesma figura na mesma cor |
| `5ec10a3d` | a prova de layout aprovava telas VAZIAS |
| `15ba9881` | a tecla M para o mapa, que o botao tinha esquecido |
| `ab46006e` | a gramatica de remate, e o ladino que ceifava com pose de mago |

**1159 testes, zero falhas.** Roteiro de conferencia: `TESTAR.bat` na raiz.

## A porta de entrada de quem chega de fora — 31/08/2026

`DEMONSTRACAO.bat` na raiz, irmao de `JOGAR.bat` e `TESTAR.bat` e diferente dos
dois de proposito. `TESTAR.bat` continua sendo a conferencia tecnica do cliente
— ele fala em "1159 testes", "folha de polimento", "a Vicent sai 5,6% mais baixa
de perfil", e nada disso e julgavel por quem nunca viu o projeto. Mostrar por
ele transforma uma demonstracao numa auditoria.

O novo abre um roteiro de dez minutos, em ordem, escrito para quem esta
MOSTRANDO: batalha primeiro, troca de personagem em campo, comemoracao, duas
arvores pessoais lado a lado, uma compra ao vivo, e o mapa do mundo no fim.

O que estava faltando por baixo era o save. `PartyLoadout.sugestao()` monta a
party na SEMENTE — nucleo mais no de entrada — e quem abrisse a arvore veria a
melhor tela do jogo com dezessete nos apagados e dois acesos.
`scripts/tactics/Demonstracao.gd` gasta os BP dos dois slots dos dezesseis e
**deixa uma reserva de 3 de proposito**: comprar um no na frente de quem
assiste explica a rede em cinco segundos, e uma arvore fechada nao tem o que
demonstrar.

O sinalizador `--demonstracao` grava em `user://loadout_demo.json`, o mesmo
desvio que a conferencia ja usava — o save do jogador nao e lido nem escrito.
Ele **nao** entra em `_modo_conferencia()`: naquela lista a IA assumiria o lado
do jogador, e nao haveria demonstracao nenhuma, so um video.

Nao gera `.exe`, e nao precisa: a demonstracao acontece na maquina do cliente,
onde o Godot ja esta. Os export templates 4.7.2 continuam ausentes (~1 GB de
download separado) e ficaram fora de escopo por decisao registrada.

## Os tres defeitos do video de 31/08, e o que cada um era

O cliente filmou dois minutos de batalha e apontou tres coisas. As tres eram
reais, e nenhuma das tres era o que parecia.

**1. O tapete azul era de outra pessoa.** "Turno de Lucca" na tela e o azul do
outro lado do campo. Nao era o calculo do alcance nem o desenho dele: era
ORDEM. `TacticsBattle._proxima_unidade` emitia `turno_iniciou` ANTES de chamar
`_recalcular_alcance()`, e a cena, que pinta ao ouvir o sinal, pintava o que
existia naquele instante — o alcance da unidade anterior, a partir da casa
dela. No primeiro turno da batalha nao havia alcance nenhum e nao aparecia
tapete. Regra que fica: **sinal anuncia estado pronto.**

**2. A camera girava de 45 em 45.** Metade dos angulos poe a grade de canto,
metade poe de frente — duas leituras do mesmo tabuleiro, alternando a cada
toque. E nada limitava a fila: oito toques viravam uma volta completa, que e o
que o video mostra. Agora e um quarto de volta por toque, um giro por vez, e os
quatro angulos sao todos de canto — a camera da referencia. Junto: o
enquadramento de golpe emprestava o angulo para olhar o ataque de lado e nunca
devolvia, entao depois de cada golpe o tabuleiro ficava torto para sempre.

**3. O cenario "piscando" era geometria, nao render.** A primeira hipotese era
culling de MultiMesh — `EQUIPE.md` avisa que ele nao tem culling por instancia.
**A hipotese estava errada, e medir foi o que mostrou:** uma sonda leu a caixa
de recorte de cada conjunto e todas cobriam suas instancias com folga. O defeito
era outro e mais simples: as ruinas soltas eram postas a `r + 3.5` do centro,
numero escolhido a mao, com colunas de ate 4 unidades acima do tabuleiro — e a
camera de jogo chega a 13,9 num campo em que aquilo da 12,0. A coluna ficava
ENTRE a lente e o campo em parte dos angulos. Agora quem monta cenario pergunta
a camera onde ela anda (`TacticsCamera.raio_maximo_de_orbita`), e a camera nao
recua para tras do anel numa tela estreita.

**A licao das tres juntas:** nenhuma aparecia num quadro parado. A primeira so
existe no instante entre o sinal e o calculo; a segunda so existe entre um
toque e o seguinte; a terceira aparece em um quarto de volta e some no proximo.
Toda captura do projeto e de um angulo so e de um instante so, e foi por isso
que as tres passaram por todas elas. **O que so existe no meio do movimento
precisa de instrumento que ande junto.**

## O que ficou pendente, e e o que a proxima passada pega

1. **O commit `ab46006e` carrega a correcao da sonda de ciclo**, que e da
   Direcao e nao da Divisao 5 — segundo `git add -A` da passada, depois da
   regra escrita. **Nao reescrever historico**; corrige-se com commit seguinte
   quando houver o que separar.
2. **Blocos 3 e 4 nao comecaram**: Mundo (vilas nas 12 regioes) e NPCs
   (sistema de dialogo, cena de vila, elenco). Sao a maior parte do que falta,
   e sao o que a passada seguinte pegou depois do `DEMONSTRACAO.bat`.
3. **A folha de arte nova** continua sendo pergunta aberta ao cliente, e a
   decisao foi ver primeiro o que o FX resolve — ver `69545db1`.

## As quatro licoes desta passada, que valem para as proximas

- **Existir e ser escolhido sao perguntas diferentes.** A habilidade estava no
  menu e era escolhida zero vezes em 40 batalhas; as 16 arvores passavam nos
  testes e nao apareciam no jogo; a tela do mapa existia e ninguem a chamava.
- **O instrumento so acha defeito onde ele olha.** A folha cobria golpe e
  magia, entao dano e vitoria viveram anos sob conferencia verde.
- **Lista escrita a mao so olha para o que ja se sabia.** Por isso o teste de
  telas orfas **varre o codigo** em vez de ter uma lista.
- **Quando dois instrumentos discordam, o primeiro suspeito e a definicao, nao
  o mundo.**

## O boneco preso ao chao, e nao a tela — 31/08/2026

Relato do cliente, depois de jogar: *"ainda esta girando os personagens... use o
mesmo movimento de Arc The Lad 3"*. E a segunda vez que a mesma queixa chega, e
da primeira o conserto foi o oposto do de agora. Vale escrever por que os dois
estao certos.

Em 25/08 a escolha da vista era camera-relativa e a camera saltava de **45 em 45
graus**. Com passo de 45 quatro desenhos cardeais nao quantizam: nao existe
desenho para a metade dos angulos, e o que se via era o campo trocando de vista
em lugares onde nao havia vista para trocar. A `VISTA_DO_FACING` fixa consertou
aquilo.

Em 31/08 a camera passou a saltar de **90 em 90** (o conserto do video anterior).
A tabela fixa deixou de ser necessaria no mesmo instante — e virou a causa: o
cenario girava um quarto de volta, o desenho de todos ficava identico, e em
relacao ao chao cada boneco parecia ter girado junto. Provado por captura antes
de mexer: `capturas/giro/antes_0.png` e `antes_1.png` sao a mesma cena com a
camera 90 graus adiante, e os seis bonecos saem pixel a pixel iguais.

**O que a referencia estabeleceu, e a surpresa dela.** Em Arc the Lad III a
camera de batalha **nao gira** — e uma quina so, fixa, e as resenhas da epoca
tratam isso como defeito (RPGamer: o angulo nunca pode ser rotacionado, e
personagens somem atras de predios). O L1+R1 que aparece nos guias e codigo de
depuracao, nao controle de jogo. O giro e recurso NOSSO, que a referencia nao
tem. O que se herda dela e uma frase: **o sprite e ancorado ao mundo.** La isso
sai de graca porque o observador nunca se move; aqui, com giro, a unica forma de
manter a mesma ancoragem e a vista acompanhar a quina.

A conta agora gira a CHAVE, e nao a tabela: `UnitSprite3D.facing_na_tela` aplica
`(x,z) -> (-z,x)` tantas vezes quanto quartos de volta a camera levou, e a
`VISTA_DO_FACING` continua a mesma tabela de quatro entradas ancorada em
`YAW_INICIAL`. Um passo de camera virou uma **permutacao** da tabela, e nao uma
interpolacao entre desenhos que nao existem — e por isso 90 graus funciona onde
45 nao funcionava.

Uma correcao importante ao caminho: o quarto de volta sai de `_yaw_jogador`, e
**nao** de `angulo_alvo()`. `focar_golpe` empresta o `_yaw_alvo` para um angulo
perpendicular ao ataque e `_passear` roda voltas inteiras; um desenho tirado dali
trocaria de vista no meio de cada golpe. Assentado de verdade e so o angulo que
o jogador escolheu.

**Mudanca visual, para o outro chat:** com a camera girada, o desenho de TODA
unidade em campo muda. Na quina padrao nada mudou. Consequencia de producao: o
perfil deixou de ser o caso de uma direcao especifica — uma pose julgada de
frente pode aparecer de perfil em campo. `capturas/giro/antes_1.png` contra
`depois_1.png` mostra a diferenca inteira.

## A vila, e o que so a captura pegou — 31/08/2026

Bloco 4 em pe: `scripts/npc/` (dados e caixa de fala), `scripts/vila/` (cena e
HUD), cinco povoados, catorze moradores, catorze conversas. A vila reusa
`BattleGrid`, `TerrainBuilder`, `TacticsCamera` e `UnitSprite3D` — a mesma arte
ASCII, o mesmo degrau, o mesmo boneco, o mesmo pixel. `MundoScreen.entrar_na_vila`
ja leva la, e `VilaHUD` esta em `Navegacao.ROTAS`.

Tres defeitos apareceram, e **nenhum dos tres era de estado**:

1. **A varredura de telas orfas tinha uma lista de pastas escrita a mao.** Ela
   olhava `scripts/ui`, `scripts/progression` e `scripts/tactics3d`, e a primeira
   tela a nascer fora dessas tres ficou invisivel para ela. E o defeito contra o
   qual o comentario do proprio `Navegacao` avisa uma pasta acima. Agora desce a
   arvore inteira a partir de `res://scripts`.
2. **A HUD do combate ficava por cima da praca.** Ela vive o jogo inteiro por
   baixo das telas, o que sempre funcionou porque toda tela ate hoje era um
   `CanvasLayer` opaco. A vila e um mundo 3D, e o painel de HP vazio aparecia em
   cima dela.
3. **A caixa de fala funcionava dentro de um retangulo de 0x0.** Datilografava,
   mostrava nome e indicador, e nao tinha um pixel na tela: `set_anchors_preset`
   sozinho escreveu ancoras por cima de deslocamentos zerados. O rodape tinha o
   irmao desse defeito, crescendo para fora da borda de baixo.

Os tres foram achados por CAPTURA, e os tres passariam por qualquer teste de
estado — em todos, o estado esta certo e o que esta errado e o retangulo. E a
mesma licao dos tres defeitos do video, dita de outro jeito: o que nao aparece
num quadro parado precisa de video, e o que nao aparece no estado precisa de
imagem.

Fora do escopo por decisao do cliente: loja e missao. Nao ha esboco delas no
codigo — codigo de loja desligado e codigo que ninguem testa e que alguem acha
ligado depois.

## O layout de batalha, medido no video da referencia — 31/08/2026

O cliente entregou um video de gameplay de Arc the Lad III e disse: e este o
layout de batalha que eu quero. O video foi aberto quadro a quadro (60 s,
25 fps, gravado em retrato e girado 90 graus para leitura), e o que ele mostra
nao era o que estava escrito no nosso codigo.

**A grade da referencia e RETILINEA na tela.** Colunas de pe, fileiras
deitadas, tiles de cerca de 200 por 118 pixels — um angulo de elevacao de uns
37 graus, sem diagonal nenhuma. O nosso campo era isometrico de canto, com
`YAW_INICIAL` em 45 graus, e o comentario que defendia esse 45 dizia que a zero
"o campo some na perspectiva". Era palpite, e o palpite estava errado.

Esta e a maior diferenca entre os dois campos, e e o que o cliente vinha
chamando de "o layout". A vista de canto obriga o jogador a converter toda seta
em diagonal antes de saber para onde o cursor vai; a retilinea faz a seta e a
fileira serem a mesma coisa.

O que mudou, e o numero de onde cada mudanca saiu:

| constante | era | virou | de onde |
| --- | --- | --- | --- |
| `TacticsCamera.YAW_INICIAL` | 45,0 | 0,0 | grade retilinea, medida |
| `TacticsCamera.PITCH_JOGO` | -42,0 | -37,0 | 118/200 px de tile |
| `TacticsCamera.DIST_JOGO` | 11,2 | 9,4 | cerca de 8 tiles de largura |
| `TacticsCamera.VIES_CENTRO` | 0,34 | 0,18 | a referencia centra em quem joga |
| `TacticsCamera.DESVIO_HUD` | 0,16 | 0,35 | a faixa virou opaca |
| `TerrainBuilder.DEGRAU` | 0,42 | 0,26 | parede de um degrau: 1/5 do tile |
| `TerrainBuilder.JUNTA` | 0,022 | 0,012 | linha de grade, nao fresta |
| `TileOverlay` movimento | azul claro | indigo escuro | tinge escurecendo |
| `TacticsHUD.ALTURA_PAINEL` | 0,21 | 0,165 | faixa mais fina |

**A faixa do rodape virou uma tira PRETA E OPACA de ponta a ponta**, sem
moldura e sem o retrato. A opacidade nao e gosto: a faixa passa por cima do
campo 3D e todo numero que o jogador consulta mora nela; com fundo translucido
o valor de HP ficava legivel ou nao conforme a camera andasse. O retrato
continua nas telas de fora do combate, e `RETRATO_NA_FAIXA` traz ele de volta
numa linha.

**O que NAO foi copiado.** Nenhum asset, sprite, retrato, fonte, icone, nome ou
textura da referencia entrou no projeto — nem os quadros extraidos do video,
que ficaram fora do repositorio de proposito. O que foi lido dali sao medidas
de camera e arranjo de interface, que e o que o cliente pediu. E a referencia
NAO gira a camera: uma quina so, fixa, tratada como defeito pelas resenhas da
epoca. O giro em Q/E continua sendo recurso nosso, e agora os quatro angulos
sao 0, 90, 180 e 270 — todos a mesma leitura retilinea.

Dois testes novos, os dois verificados por reversao: a quina de partida e
multipla de 90 (com 45 de volta, reprova), e a faixa de status e opaca (com
alfa 0,8, reprova). E um defeito real achado no caminho: `_ao_escolher_vila`
com id inexistente escondia o mapa-mundi e a HUD e so entao quebrava na
montagem, deixando um mundo vazio sem saida — agora recusa antes de esconder
qualquer coisa.

### O menu de acao saiu do canto — 31/08/2026

Segunda metade da mesma medicao. Na referencia o menu de comandos nasce AO LADO
de quem age; o nosso era um painel preso no canto superior direito. A diferenca
importa por um motivo so, e ele e de leitura: no canto, o jogador escolhe o
golpe olhando para um lugar e o alvo olhando para outro, e nada na tela liga a
caixa ao boneco. Ao lado, a caixa DIZ de quem e o turno sem escrever o nome.

`TacticsHUD.lugar_do_menu` e o novo dono da colocacao. E funcao PURA e estatica
de proposito: a posicao de uma caixa flutuante e a especie de coisa que so pode
estar errada em UM turno, e captura e sempre de um turno so. Sendo pura, o teste
varre a unidade pela tela inteira de 40 em 40 pixels e cobra tres garantias em
todo ponto — a caixa nao sai da tela, nao encosta no rodape, e nao cobre quem
age. Mais o recuo sem ancora (canto superior direito), a troca de lado, o
acompanhamento da altura e o caso da caixa mais alta que a area livre.

`TacticsScene._ponto_de_tela` faz a projecao, e e o inverso exato de
`_celula_sob`: `unproject_position` devolve pixel do SubViewport, que e MENOR
que a janela, e sem desfazer essa escala o menu ancorava encolhido para o canto
superior esquerdo. A ancora e refeita a CADA QUADRO enquanto o menu esta aberto,
porque `focar_unidade` move a camera por animacao — ancorar so na abertura punha
a caixa onde o boneco estava, nao onde ele ia parar.

**Dois defeitos que so a captura pegou**, os dois com a suite verde:

- **A altura reservada ao menu era mentira.** Eram 240 pixels fixos, e a lista de
  acoes tem nove itens. Um `Control` nunca fica menor que o proprio minimo: o
  painel crescia para baixo por conta propria, cobria a caixa de descricao
  inteira, e o calculo de posicao continuava achando que ele media 240. A altura
  passou a sair de `get_combined_minimum_size`, e o chao do menu passou a ser a
  faixa MAIS a descricao — as duas, porque escolher a habilidade sem poder ler o
  que ela faz e o mesmo que nao ter descricao.
- **Uma nota comprida emudecia o comando.** A nota pedia a largura inteira do
  texto como minima, e "Custa o turno de Alan." encolhia o nome do item ate
  "Tr". Ceder sempre tambem nao servia: por proporcao fixa, "MP 9" reservava um
  terco do painel que nao usa e quem encolhia era "Estocada Sombria". A regra
  ficou por tamanho (`NOTA_CURTA`): nota curta e PRECO e cabe inteira; nota longa
  e MOTIVO, cede largura e tem a caixa de descricao logo abaixo.

Em tela estreita — retrato de celular — o menu continua no canto. Ali o campo
util e uma tira, e uma caixa ao lado do boneco cobriria o tabuleiro inteiro.

**O que ficou de fora, e por que.** O terreno continua lendo como bloco
empilhado: o degrau baixou e ajudou, mas o chao da referencia e superficie
continua com textura de foto e o nosso e cubo com tampa. Isso e trabalho de arte
de cenario, e e a mesma pergunta ainda aberta das casas da vila — decisao do
cliente, nao minha.

## A vila com casas, e a roda que cresceu em habilidade — 01/09/2026

Duas perguntas da vila estavam abertas desde a rodada anterior, e as duas foram
respondidas com captura.

**O giro: passa.** Os moradores ficam presos ao chao e trocam de vista nas
quatro quinas, que era a segunda conferencia do conserto dos bonecos. Ganhou
gancho proprio (`--demo-tela vila --girar N`), porque prova que depende de
alguem sentar e apertar Q quatro vezes nao se repete.

**O bioma: era defeito, e nao gosto.** As casas da praca sairam como colunas
quebradas de ruina, e o motivo nao era falta de arte: a paleta `vila` existia em
`TerrainBuilder` desde que os biomas foram escritos e NUNCA foi usada.
`_escolher_bioma` so sabia perguntar a `TerrainMaps`, o catalogo dos CAMPOS,
onde vila nenhuma esta escrita — entao toda vila caia calada no bioma que
estivesse ativo. Nada dava erro; a suite ficava verde.

O conserto tem tres partes:

- `TerrainBuilder.definir_bioma`, que deixa a cena DIZER o bioma em vez de o
  construtor adivinhar. Bioma inexistente e recusado com aviso, e nao aceito em
  silencio — o silencio e que fez o defeito durar.
- Quatro paletas de POVOADO (`vila`, `porto`, `posto`, `mineiro`) e uma forma de
  bloqueio nova: `casa`. Parede de alvenaria embaixo, telhado de duas aguas com
  chamine e beiral em cima, em camadas separadas porque um `MultiMesh` tem um
  material so e casa de uma cor le como caixa. Casa nao estica em degrau alto —
  esticada 40% ela vira torre — e gira em QUARTOS de volta, e nao em vinte e
  quatro avos: pedra e arvore nao tem frente, casa tem.
- `TacticsCamera.DESVIO_SEM_FAIXA`. A vila herdava o desvio de olhar medido
  contra a tira preta do combate, que ela nao tem, e gastava o terco de baixo da
  tela escondendo a HUD de outra cena.

E o teste que faltava, em tres degraus. Os dois primeiros olham os DADOS — todo
bioma de vila existe, e o bloqueio dele e casa — e nenhum dos dois teria achado
o defeito, porque a tabela sempre esteve certa. O terceiro MONTA cada uma das
cinco vilas e pergunta ao terreno construido qual bioma ele usou. Com a linha de
injecao removida, as cinco reprovam.

### A roda: de 16 nos e tres habilidades para 21 e CINCO

O pedido do cliente foi de tamanho, mas o que faltava nao era no de atributo.
Com tres habilidades, duas chegavam tarde e a terceira era o remate: a roda
inteira se resumia a "compre atributo ate poder comprar o remate". Os dois nos
novos sao os dois que dao jogada — um no anel 4, e outro dividindo o anel 5 com
o remate, o que faz o ultimo anel virar uma ESCOLHA entre dois fechos.

Anel a anel: 4 atributos; 4 + 1 habilidade; 4 + 1; 3 + 1; 1 + 2. O caminho mais
curto ate o remate continua custando 9 BP — a roda ficou mais LARGA, e nao mais
funda, entao ninguem espera mais para ter a primeira jogada. A arvore inteira
passou de 28 BP para 36.

### As habilidades saem da ARMA, e a cura fica com quem parece curar

Trinta e duas habilidades novas, duas por pessoa, escritas sob um criterio so —
o que o cliente pediu com todas as letras: a habilidade tem de sair da arma que
a pessoa carrega. Quem tem escudo aprende coisa de escudo; quem tem arco, de
arco.

Duas armas estavam ESQUECIDAS pela arvore de quem as carrega. Vicent tem sabre e
tinha cinco habilidades de agua; MV tem florete e tinha cinco de canto. As duas
ganharam a delas.

E a cura. Aberta a folha dos dezesseis lado a lado, dois se leem como
curandeiros sem precisar de legenda: `heroi_03`, de armadura branca e dourada
com uma haste de cabeca alada, e `heroi_12`, de placa dourada e maos abertas,
sem arma. Sao Lu e Tico. Tico ja curava e ganhou o kit inteiro; Lu nao curava
NADA — a arvore dela era so haste — e ganhou as duas metades, porque ela e
paladina e nao clériga.

Isso virou regra em `Identidades.CURANDEIROS`, e o teste cobra os dois lados. O
que importa e o lado NEGATIVO: quem nao esta na lista nao pode ter cura de forca
cheia. Que Lu e Tico curem, qualquer olhada na tela mostra; que mais ninguem
cure e o que faz as duas serem uma escolha de formacao, e isso so aparece quando
o decimo primeiro personagem ganha uma cura "so para arredondar a arvore dele" e
ninguem nota. O corte e em `poder >= 1,0`: todo anteparo do jogo fica em 0,95 ou
menos, toda cura em 1,0 ou mais, e o vao entre os dois nao e coincidencia.

Instrumento novo: `tools/MedirMP.tscn` diz quanto MP cada um tem no nivel da
demonstracao. O teto de custo de uma habilidade e o MP de quem vai usa-la, e
chutar esse numero produz um no comprado que nunca vira jogada.

### Uma nota sobre trabalho simultaneo

No meio desta rodada o elenco inteiro foi renomeado por outra sessao no mesmo
repositorio (Brenna virou Lu, Garrik virou Kobbin, e assim os dezesseis). As
arvores que eu tinha acabado de gerar foram renomeadas junto, e as habilidades
novas ficaram com os prefixos antigos — trinta e duas orfas, que a suite acusou
na hora. O conserto foi alinhar ao nome NOVO, nunca desfazer o rename.


## A vila com movimento de verdade, e a porta que abre — 02/09/2026

Rodada tirada do video de gameplay que o cliente entregou (a segunda parte, 20
minutos). Do video saem MEDIDAS e MOLDES: proporcao, camera, ritmo, arranjo de
interface. Nao sai forma, nome nem asset — a regra 2 continua de pe, e a arte e
toda nova.

### O boneco virava errado, e era ligacao faltando

Relatado pelo cliente jogando: "quando me movo o personagem vira de forma
errada". `VilaCena` nunca atribuia `sprite.camera`. Sem camera, `UnitSprite3D`
desenha o facing CRU do mundo — certo fora de cena, errado dentro de uma que
gira. Depois de um Q o boneco desenhava como se a camera nao tivesse saido do
lugar. Nada acusava, porque o padrao sem camera e um valor valido.

A batalha faz a ligacao em dois lugares; a vila em nenhum. Ha teste agora, com
as duas metades — a ligacao e o efeito —, e ele MONTA as cinco vilas: teste de
tabela nao acha defeito de ligacao. Desfeito o conserto, reprova nos 19 bonecos.

### A caminhada, medida no video

Duas coisas erradas ao mesmo tempo. `_unhandled_input` descarta os eventos de
repeticao, entao segurar a seta dava UM passo; e o passo era `ir_para`, que
assenta o corpo na casa nova no mesmo quadro — teleporte com outro nome.

Agora a caminhada e lida a cada quadro pela tecla segurada, e o passo usa o
`andar()` que ja existia e so o combate usava, com um modo `encadeado` novo que
tira a agachada de partida e o amortecimento de chegada: emendadas casa a casa,
as duas engasgavam o boneco a cada tile. A camera segue o CORPO, quadro a
quadro, e nao a casa de destino.

**A VELOCIDADE nao mudou, e isso foi medido e nao chutado.** Fluxo optico e
rastreio de cenario no video dao ~12,7 px por quadro a 640x480, ou seja 380 px/s,
com um personagem de uns 70 px de altura: **cerca de 5 alturas de corpo por
segundo**. O nosso `VEL_PASSO` de 6,6 unidades/s sobre um boneco de 1,38 unidade
da 4,8. Ja batia. Mexer no numero para parecer trabalho teria PIORADO.

### A bolha de fala saiu do rodape

Na referencia a fala nasce ACIMA de quem fala, com rabicho apontando. A
diferenca nao e enfeite: numa praca de quatro moradores, a faixa do rodape
obriga o jogador a lembrar com quem apertou Enter.

`CaixaDeDialogo.lugar_da_bolha` e pura e estatica, entao o teste varre a tela de
40 em 40 pixels e cobra tres promessas em todos os pontos. A terceira e a que
ninguem lembra de escrever: **a bolha nao pode cobrir quem ela aponta**. Sem
ancora ela volta ao rodape — fala sem dono visivel ainda e fala.

### As casas abrem

Cinco interiores, um por povoado. Um interior e uma vila minuscula: mesma
tabela, mesmo construtor, mesma grade, mesma caixa. So muda o bioma, o tamanho e
a bandeira `dentro`. Uma "cena de interior" separada teria a propria camera, o
proprio boneco e a propria colisao, e o corte entre a rua e a casa seria o corte
entre dois jogos.

Bioma `interior` novo: piso de tabua (textura `RetroTexture.tabua`, com JUNTA —
a primeira tentativa reusou `casca`, que e fibra de tronco, e o chao saiu com
veios de trinta centimetros), movel como bloqueio, e o entorno `sala`.

O entorno `sala` foi tres capturas ate ficar de pe, e nenhuma delas era um teste:

1. `gruta` nao serve dentro de casa — o anel dela fica a `raio + 18`, o que numa
   sala de sete por seis vira um paredao no horizonte com o comodo flutuando.
2. A plataforma de sustentacao do campo de batalha e 2,2 unidades MAIOR que a
   grade: ela aparecia por fora das paredes e a taberna lia como uma MESA.
   Sala nao constroi plataforma nenhuma.
3. Houve um RODAPE, para tapar a espessura do assoalho quando a parede da frente
   some. A ideia estava certa e o resultado errado: o lado da frente e o mais
   PERTO da lente, e um vulto de um metro colado na camera comia o terco de
   baixo da tela — mais do que a parede escondia. Cenario perto da lente cobra
   caro por unidade.

A parede da frente some conforme a camera gira, que e o recorte da referencia.
`TerrainBuilder.parede_da_frente` e pura, e ha teste para as quatro quinas: errar
o SENTIDO aqui e silencioso — a sala continua fechada, so que o jogador passa a
ver o avesso dela.

Seis moradores novos dentro de casa, com falas provisorias ate a historia
chegar. Provisorio nao quer dizer vazio: cada uma diz do LUGAR e nenhuma diz de
enredo, e a regra e que quem esta dentro sabe algo que quem esta na rua nao sabe
— e o unico motivo pelo qual atravessar a porta e uma acao.

### O teste que passou de primeira, e por que isso era suspeito

O primeiro teste de porta chamava `entrar_em` direto e passava. Passava tambem
com a soleira DESLIGADA do passo: provava que a porta funciona para quem ja sabe
abri-la, que e a unica pessoa que nao precisa da porta. Refeito, ele ANDA ate a
soleira pela rota real e pisa nela. E ai reprovou — por defeito do proprio
teste, cuja rota atravessava um morador de pe no meio da praca.

1159 testes, zero falhas. Tres reversoes conferidas: sem o gatilho da soleira, o
grupo cai no mapa-mundi; com `sair` ignorando a pilha, ele nunca volta da sala;
com a volta fixada na entrada, ele reaparece do outro lado da praca.


### O interior refeito contra o video — 03/09/2026

O cliente olhou a primeira taberna e disse que estava longe: "preciso de todos
os detalhes da casa". Ele tinha razao, e o diagnostico e curto — o comodo era
uma caixa de madeira com quatro arcas iguais.

**A causa era arquitetural, e nao falta de capricho.** O cenario do jogo e
montado com `MultiMesh`: uma forma so, girada e escalada, repetida pelas
celulas. Isso e certo num campo de batalha, onde o que bloqueia passagem tem de
ser reconhecivel num relance. Dentro de casa a regra se inverte — um comodo em
que todo obstaculo tem a mesma forma nao e um comodo, e um deposito.

`MoveisInterior` e a resposta: cada movel e um no proprio, com malha e material
proprios. Oito pecas de chao (armario, mesa, barril, vaso, cesto, banco, cama,
arca) e quatro de parede (janela, quadro, prateleira, roupa pendurada), todas
desenhadas em codigo com o mesmo `LowPoly` do resto do jogo. Sao cinco a oito
por sala; o custo e irrelevante.

**As cores foram MEDIDAS no video, quadro a quadro:**

    chao            0,26 / 0,21 / 0,15
    movel escuro    0,15 / 0,13 / 0,08
    barril          0,18 / 0,15 / 0,14
    pano da mesa    0,55 / 0,53 / 0,44
    luz da janela   0,61 / 0,58 / 0,57

O que a tabela diz importa mais que os numeros: **o comodo e escuro, e so tres
coisas sao claras** — o pano, a louca e a janela. A paleta anterior tinha o chao
com o DOBRO do brilho da referencia, e por isso nada dentro dela conseguia se
destacar. O ambiente caiu de 0,86 para 0,44, e a janela virou fonte de luz de
verdade (`OmniLight3D` quente, com vidro emissivo que nao apaga junto com o
quarto).

**Quatro defeitos que so a captura pegou, nesta rodada:**

1. A soleira saiu VERDE — o terreno "musgo" herdava a cor de mato do cenario
   aberto, e virou grama dentro de casa.
2. A louca do armario ficava ATRAS da face do vao (z = -0,06 contra -0,02), e o
   movel saia como um bloco preto. A louca e a unica coisa clara da peca.
3. O movel era mais escuro que a parede em que encosta, e perdia a silhueta.
4. O assoalho listrava: 0,22 de variacao por tabua brigava com tudo em cima.
   Caiu para 0,10.

**E o enquadramento mudou de regra.** No campo a camera segue a UNIDADE, porque
o tabuleiro e maior que a tela. Um comodo cabe inteiro, e ai seguir a pessoa faz
a sala escorregar para cima e sobrar um terco de tela preta embaixo. `VIES_SALA`
0,88 e `DIST_SALA` 7,4: o quarto fica centrado e a pessoa anda dentro dele, que
e o que a referencia faz — la a camera de interior nao segue ninguem.

O teste novo cobra o que falha em silencio: movel em celula pisavel (o jogador
atravessa), celula bloqueada sem movel dito (parede invisivel), tipo escrito
errado (cai na arca padrao — a sala de arcas de volta), tapete em cima de movel,
e **toda sala tem janela**, que e a luz dela. Mais o giro para dentro nas quatro
bordas: armario de costas continua sendo armario, so que com a louca virada para
a parede.

1159 testes, zero falhas.
