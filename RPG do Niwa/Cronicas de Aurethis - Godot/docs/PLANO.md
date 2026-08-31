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
| Divisao 5 | arte da Ondina | 5,6% mais baixa de perfil — e a pose, nao o recorte; uniformizar seria refazer | pergunta aberta com o cliente |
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
| Ondina 5,6% | **Fica** | a ordem e polir, nao refazer; a causa e a pose |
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

**1042 testes, zero falhas.** Roteiro de conferencia: `TESTAR.bat` na raiz.

## A porta de entrada de quem chega de fora — 31/08/2026

`DEMONSTRACAO.bat` na raiz, irmao de `JOGAR.bat` e `TESTAR.bat` e diferente dos
dois de proposito. `TESTAR.bat` continua sendo a conferencia tecnica do cliente
— ele fala em "1042 testes", "folha de polimento", "a Ondina sai 5,6% mais baixa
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

**1. O tapete azul era de outra pessoa.** "Turno de Tobias" na tela e o azul do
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
