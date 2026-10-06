# STATUS — o estado real do código

> Levantado em **29/09/2026**, lendo o projeto. Substitui a versão de 11/09/2026,
> que respondia só "em que fase estamos"; o quadro de fases continua aqui, no fim
> da seção 1.
>
> Tudo marcado com **[?]** é coisa que eu não pude confirmar lendo o código.
>
> **Revisto em 30/09/2026** com o comunicado do cliente: entrou o setor
> SISTEMAS, cinco decisões fecharam (abaixo) e ele relatou três defeitos novos
> (seção 6, itens 7 a 9).
>
> **Segunda revisão do mesmo dia**, depois dos commits `3b0f3a05` e `11525afc`:
> o Mirim virou debuffer de verdade, a moeda virou Aure, o Bill fechou sem
> mexer em nada dele, e apareceram dois defeitos que só a medição pegou — o
> `TESTAR.bat` mostrando verde que ninguém via, e o desgaste que o motor torna
> impossível por construção (seção 3).

---

## 0. Decisões fechadas em 30/09/2026

Não se discutem mais; quem esbarrar nelas aplica.

| Decisão | Onde bate no código |
|---|---|
| A moeda se chama **Aure**, plural **aures** | `Economia.NOME_DA_MOEDA` e `NOME_DA_MOEDA_PLURAL`; `BalancoTests.gd:522` prende o nome velho como placeholder e tem de cobrar o novo |
| O reino do Alladin se chama **Suna** | ainda não existe em código; entra com os NPCs de história. Equipamento pensado para lá: acessório e traje de dança (Velocidade e Sorte), leve de deserto, mercado de oásis |
| **Só o Reger usa magia de cura.** Os outros suportes fazem defesa e aumento de status | **já cumprido no jogo**, medido na unidade montada em 30/09: só o Reger devolve vida. O rótulo do Bill e a tabela-base é que estão velhos (seção 6, item 10) |
| **O Mirim é o debuffer**: frascos que causam status negativo | kit dele em `NodeCatalog`; falta responder o que ele faz contra chefe imune a status |
| O **Mirim é homem** ("o Mirim") e substituiu o Vicent de propósito | já vale em todo texto |
| Música **inspirada** em Chrono Cross, sem copiar: base acústica (violão, flauta, violino, percussão de mão) com eletrônico discreto | nada em código ainda (seção 4) |
| A batalha comum é de **DESGASTE**: raramente mata, mas cobra MP, item e posição. Chegar ao chefe inteiro é conquista, não o padrão | nada existe: hoje todo mundo entra cheio em toda luta (seção 3) |
| O capstone do Mirim deixou de ser a Quintessência (999 de MP) e virou o **Frasco de Vitríolo** | feito em `11525afc` |
| As **faixas das masmorras vêm antes** do escalonamento híbrido; o híbrido usa piso 1,00 e taxa 0,01 quando for aprovado | proposta commitada, nada implementado |
| **O desgaste é MÉDIO** (02/10/2026): HP e MP atravessam a porta da batalha e **metade do perdido volta** entre lutas, com acampamento entre masmorras. Medido: 60% de ânima e 91% de vida ao fim de seis lutas com curandeiro; 66% e 83% sem | nada implementado. Toca as SEIS restaurações de `UnitFactory` (124-125, 149-150, 268-269, 441, 476-477), o save (versão nova, com HP e MP por herói), o acampamento e a masmorra |
| **`PROVISAO_POR_VITORIA` vai a ZERO** (02/10/2026): provisão só se compra | `ProgressoMundo.gd:44`, aplicado na linha 144. Liga a dificuldade ao dinheiro — o preço do Aure em cada cidade passa a ser botão de dificuldade, e a lista de lojas das 16 cidades ainda espera o cliente |
| **Todos os 16 ficam com a comemoração NOVA** (06/10/2026), a arte entregue pelo Codex | `ArteImportada.VITORIA_DESENHADA`. O Mirim era o único com vitória desenhada própria, do pacote original dele; ela fica **aposentada por decisão**, não por descuido. Nenhuma exceção escrita para ele |
| **A tela de título ganha a arte do cliente** (06/10/2026), entregue por ele direto ao setor SISTEMAS | `art/telas/titulo.png`, montada por `scripts/ui/TelaDeTitulo.gd`. A arte veio com o **menu pintado dentro** ("NOVO JOGO", "CONTINUAR", "OPÇÕES" na pedra). O menu pintado foi apagado da imagem e um menu de verdade entrou no mesmo canto: menu pintado mostraria "CONTINUAR" sem partida salva, que é a mesma mentira que saiu da tela em 02/10. A entrega original fica ao lado em `art/telas/titulo_origem.webp` — é a única cópia de onde se refaz. **"OPÇÕES" não entrou**: a tela de opções não existe, e botão que não leva a lugar nenhum é o defeito que a `Navegacao` existe para pegar, do avesso. Entra quando a tela existir. Há **reserva**: com a arte ausente a tela monta em rótulos de fonte e não quebra (conferido apontando a constante para um arquivo inexistente) |

**Resíduo medido na tela de título (06/10, medida minha).** Apagar o menu pintado deixou um rastro fraco do dourado na linha de cima do primeiro item. Medido no canto esquerdo da captura `capturas/tres/8b_titulo_arte_sem_save.png`: a faixa do fantasma dá média 4,2/255 e pico 16,3/255, contra 2,0 e 3,8 de média nas faixas vizinhas limpas. A 1x — que é o que o jogador vê — **eu não enxergo nada**, e confirmei olhando a captura sem mexer no brilho. A 1,6x aparece um brilho morno, sem letra legível. A 3,2x dá para ver que ali houve texto. Fica registrado porque claro sobre fundo quase preto aparece mais do que a porcentagem sugere: se alguém jogar com o brilho alto e reclamar de uma mancha, é isto, e não defeito novo.

### Estrutura de setores, a partir de 30/09/2026

**DIRETOR** coordena, revisa e mantém este arquivo. **SISTEMAS** (novo) cuida da
integração: mapa-múndi, bolsa, navegação, som, limpeza de código — e enquanto ele
existir nenhum outro setor pega essas tarefas. **BALANCEAMENTO** cuida de classes
e inimigos. **ANIMAÇÕES** e **SPRITES** seguem nas frentes de arte. Arquivo grande
tem um dono por vez; hoje `TacticsScene.gd`, `MundoCena.gd`, `MundoScreen.gd`,
`Navegacao.gd` e a função `VilaCena.mapa_de_batalha()` são do SISTEMAS.

---

## 1. Visão geral

| | |
|---|---|
| Engine | **Godot 4.7.2** (`config/features=("4.7", "Forward Plus")`) |
| Versão do jogo | `0.1-alpha` (tag `alpha-0.1` já exportada) |
| Cena principal | `scenes/tactics/TacticsScene.tscn` — o jogo **abre direto no combate** |
| Autoload | `BattleManager` (só a batalha ANTIGA o usa — ver seção 7) |
| Resolução | 1920x1080, `stretch/aspect=expand` |
| Código | ~50.600 linhas de GDScript em `scripts/` + `tools/` |

### Pastas

```
scenes/       tactics/ (o jogo), battle/ (batalha antiga, morta), previews/
scripts/      tactics/ (regras), tactics3d/ (o que se vê), progression/,
              mundo/, vila/, npc/, ui/, resources/, core/, battle3d/, previews/
data/         characters/ (16) classes/ (8) enemies/ (60) skills/
tests/        7 suítes rodáveis + 4 arquivos .gd sem cena
tools/        ~40 ferramentas de conferência (folhas, fotos, auditorias)
art/          importado/ (heróis), bichos/ (7.207 arquivos), mundo_herois/,
              animacoes_habilidades_generated/, invocacoes/, npcs_generated/,
              referencias_rostos_npcs/ (fora do git — fotos de pessoas reais)
capturas/     provas visuais de cada rodada, inclusive cidades_do_mundo/
TESTES/       um .bat só: TESTAR.bat
00-..99-      documentação numerada
outputs/      75 MB de vídeo/áudio do trailer, fora do git
```

### Cenas

- `scenes/tactics/TacticsScene.tscn` — **a única cena que o jogo usa.** É o
  combate, e também o hospedeiro de vila, mapa-múndi, acampamento, rede e loja.
- `scenes/battle/BattleScene.tscn` e `BattleScene3D.tscn` — a batalha antiga.
  Nada do jogo as chama.
- `scenes/previews/PortoContinuo.tscn` — cena de conferência.

### Quadro das seis fases (herdado da versão anterior, revisto)

| Fase | Estado |
|---|---|
| 1 — Pré-produção | ✅ |
| 2 — Sistema de batalha | ✅ |
| 3 — Progressão | ✅ refeita em 22/09: tabuleiro de esferas no lugar do BP |
| 4 — Mundo | 🔄 o mundo andável existe mas **não está no caminho do jogador** |
| 5 — Conteúdo | 🔄 60 fichas de bicho com arte gerada; história não escrita |
| 6 — Polimento | ⬜ sem som, sem tela de título |

---

## 2. Pronto e funcionando de ponta a ponta

**Combate tático**
- `scripts/tactics/TacticsBattle.gd` (1.130 l.) — turno por Presteza, grade,
  andar livre na área azul até agir, uma ação por turno (ADR-025, inclusive para
  habilidade defensiva e item).
- `scripts/tactics/TacticalCombat.gd` — o dano. Crítico por Sorte (4% + 0,4%
  por ponto, teto 35%, ×1,8 pelas costas), elementos, e a família `REDUCAO`
  (fator sobre o dano RECEBIDO, físico e mágico separados; duas do mesmo lado
  multiplicam).
- `scripts/tactics/TacticsAI.gd` — a IA do bicho, inclusive usar item quando
  está abaixo de 35% de vida.
- `scripts/tactics/GridPathfinder.gd`, `BattleGrid.gd`, `Condicoes.gd`,
  `Elements.gd`, `Espolio.gd`.

**Câmera** — `scripts/tactics3d/TacticsCamera.gd` (1.164 l.). Braço com a
Camera3D filha. **Não gira mais**: o `girar(passos)` do jogador foi removido em
24/09; só sobrou `girar_conferencia`, que nenhuma parte do jogo chama. O passeio
ocioso só roda em `--demonstracao`.

**Troca em campo sem perder o turno** — `scripts/ui/TrocaEmCampo.gd`. Quem entra
chega com o que já estava ativo; a tela não mexe na rede.

**Rede de habilidades (tabuleiro de esferas)** — `scripts/progression/`:
`NodeCatalog.gd` (2.482 l., as 16 rodas), `Esferas.gd`, `CharacterProgress.gd`,
`ProgressionScreen.gd`, `NodeCanvas.gd`. AP da batalha vira passos no tabuleiro;
o nó só acende gastando uma esfera do tipo certo (Força, Magia, Defesa,
Velocidade, Habilidade). Cada herói tem uma roda com contorno próprio.

**Vila, casa, salão e masmorra** — `scripts/vila/VilaCena.gd` (1.282 l.) e
`scripts/npc/Vilas.gd` (2.641 l.). **59 lugares**: 16 praças de cidade, 38
interiores e **5 masmorras**. Caminhada contínua, portas, parede que some,
moradores que andam.

**Masmorra com bicho à vista** — dentro de `VilaCena.gd`: os bichos fazem ronda
(`_ronda`) e o toque abre a batalha (`encontrou_inimigo`), com trava para o mesmo
toque não disparar duas vezes.

**Inventário e equipamento** — `scripts/tactics/Armory.gd` + `PartyLoadout.gd` +
`scripts/ui/ArmoryScreen.gd`. Três lugares por herói: **Arma, Armadura e
Acessório**, na mesma régua de pontos por grau. Só a arma troca o desenho.

**Itens** — `scripts/tactics/Inventory.gd`. Bolsa do grupo. Item de cura existe e
é sempre mais fraco que a magia do mesmo nível de acesso (55%, cobrado por
teste). Quem pode usar item sai da ficha do bicho (`Bestiario.ITENS_DO_BICHO`).

**Loja e dinheiro** — `scripts/npc/Lojas.gd` + `scripts/tactics/Economia.gd` +
`scripts/vila/LojaPainel.gd`. O lojista é um morador com a chave `loja`. Preço
por cidade, com uma tabela-régua de reserva.

**Invocações do Lucca** — `scripts/tactics3d/Invocacoes.gd`, `InvocacaoCena.gd`,
`scripts/tactics/TacticalSkillbook.gd`. 16 habilidades, as quatro de apoio
(Carbúnculo reflete magia, Fada age antes dos inimigos, Golem −50% físico,
Duende −50% mágico) valendo 3 turnos no grupo inteiro sem mirar.

**Vitória** — `scripts/tactics3d/AnimacaoVitoria.gd` +
`ComemoracoesDosHerois.gd`. Fica na tela até o jogador fechar (Enter ou clique);
cada um dos 16 comemora com uma coreografia própria das células que já tem.

**Animações de habilidade desenhadas** — `scripts/tactics3d/AnimacoesHabilidade.gd`
+ `tools/gera_animacoes_habilidades.py`. 120 folhas saem do kit da engine
(`tools/DespejaKit.tscn`), e a suíte reprova sozinha quando a folha envelhece.

**Mirim, o debuffer** — `NodeCatalog` + `Condicoes.TABELA`. Quatro frascos que
penduram status no inimigo: Fuligem (cegueira em área), Breu (silêncio em alvo
único), Ferrugem (fragilidade em área) e Vitríolo (pés de gelo, o capstone).
Todos `fisico` com `fx: "frasco"` — frasco arremessado não morre no silêncio nem
volta no reflexo do Carbúnculo — e todos causam dano próprio, então nenhum vira
jogada morta contra quem não aceita status.

**Bestiário** — `scripts/tactics/Bestiario.gd`, 60 fichas em `data/enemies/`
(50 comuns + 10 chefes), arte gerada por código em `art/bichos/`.

**Escalonamento por região** — `scripts/tactics/Escalonamento.gd`. 25 regiões em
7 trechos; o bicho fica 1 a 3 níveis abaixo do topo esperado do grupo. O mundo é
aberto: entrar cedo e apanhar é escolha do jogador.

**Testes** — 7 suítes, **1.625 cobranças, zero falhas** (TacticsTests 496,
ProgressionTests 375, BalancoTests 136, CenariosTests 507, Tests 37,
InvocacoesTests 56, AnimacoesTests 18). `TESTES/TESTAR.bat` roda as sete na
opção 13.

---

## 3. Em andamento (incompleto)

**O mapa-múndi andado não está no caminho do jogador.** É o item mais grave
desta lista. `scripts/mundo/MundoCena.gd` + `MapaMundo.gd` existem, funcionam e
têm teste — mas `scenes/tactics/TacticsScene.gd:563` só os monta com
`--demo-tela ilha`. O jogo normal continua abrindo `scripts/ui/MundoScreen.gd`,
que é a **lista de doze regiões com um botão por destino**, exatamente a tela que
o mundo andado foi feito para substituir. *Falta:* trocar a porta em
`CampScreen`/`TacticsScene` e decidir o que acontece com a lista.

**A bolsa comprada não chega à batalha.** `scripts/npc/Lojas.gd:24` diz em
letras: o item comprado vai para `ProgressoMundo.bolsa`, e a batalha ainda monta
a própria bolsa com `Inventory.inicial`. *Falta:* ligar as duas.

**As 16 cidades estão sem nível e sem loja.** `capturas/cidades_do_mundo/` tem as
16 fotos na mesma escala e o `LEIA-ME.txt` com uma ficha por cidade; as linhas
`nivel:` e `loja:` estão em branco esperando o cliente. *Falta:* a resposta dele.

**O DESGASTE NÃO EXISTE, E NÃO É QUESTÃO DE NÚMERO.** O cliente decidiu em
30/09 que a batalha comum tem de cobrar recurso. Hoje ela não cobra nada, e a
causa não é o bicho bater pouco: `UnitFactory` faz `u.hp = u.max_hp` e
`u.mp = u.max_mp` em toda montagem (linhas 124–125, 149–150, 268–269), e
`ProgressoMundo` não guarda nem vida nem ânima. **Toda batalha começa com todo
mundo cheio.** Enquanto o recurso se restaura sozinho entre as lutas, nenhum
ajuste de dano cria desgaste. A pergunta da rodada é o que ATRAVESSA a porta da
batalha, e ela mexe em acampamento, masmorra, loja e save. Proposta pedida ao
BALANCEAMENTO; *falta:* a regra de carregar e de recuperar.

**As 5 masmorras estão fora da faixa**, 15 bichos, sempre o mesmo padrão:
masmorra de trecho avançado povoada com bicho de começo de jogo — santuário 3,
observatório 1, necrópole 4, forja 4, cidadela 3. Um caso a mais fica escondido
porque a isenção de mini-chefe o libera (`Colosso Comum`, nível 5, na cidadela
final). O BALANCEAMENTO monta a lista de troca e o DESIGNER MAPS aplica, porque
`Vilas.gd` é dele. É o primeiro passo antes de qualquer conversa de híbrido.

**O buraco do filtro de cura.** Em `UnitFactory` o filtro que impede não
curandeiro de curar roda ANTES de a roda entrar no kit (`:335` contra `:343`).
Hoje nada escapa porque nenhum nó de não-curandeiro é `tipo: "cura"` depois da
junção — mas um nó novo de cura em qualquer roda entraria sem o filtro ver. É a
mesma porta por onde o Bill curava. Conserto aprovado, com reversão.

**Corrida própria de cinco heróis.** Onze correm com folha de corrida; Niwa,
Lucca, Léo, Ronin e MV correm com a folha de CAMINHADA porque a corrida entregue
veio com outra roupa (`CODEX_PEDIDO_CORRIDA_V2.md`). *Falta:* o Codex refazer as
cinco folhas.

**Os 5 NPCs de história.** `art/referencias_rostos_npcs/` tem as fotos que o
cliente mandou (KishMaya, Amya, Rossi, Alladin, Iago). Corpo desenhado nenhum
existe ainda (`CODEX_PEDIDO_CAMINHADA_8Q_E_NPCS.md`). Alladin também está sem
reino definido.

**Masmorra fora da faixa.** `Escalonamento.fora_da_faixa(lugar)` existe para
achar o caso, e ele existe: masmorras com bicho de nível 3–4 dentro de uma faixa
de trecho III. *Falta:* passar a régua nas 5.

**Cenário pintado.** O mapa-múndi já é pintura com boneco por cima; cidade,
interior e campo de batalha ainda são geometria gerada por `TerrainBuilder.gd`.

---

## 4. Não iniciado

- **Som.** Nenhum `AudioStreamPlayer` em nenhum arquivo. Sem música, sem efeito.
  A direção já existe (30/09): inspirada em Chrono Cross **sem copiar**, base
  acústica — violão, flauta, violino, percussão de mão — com eletrônico discreto.
  O SISTEMAS monta a estrutura e os gatilhos com faixas provisórias autorais; os
  arquivos finais vêm perto do lançamento.
- **Tela de título / menu inicial.** `Navegacao.ROTAS` tem uma raiz só, e é o
  `TacticsHUD`: o jogo abre dentro de uma batalha.
- **História e roteiro.** `scripts/npc/Falas.gd:151` diz que as falas são
  provisórias de propósito — o cliente vai escrever.
- **Os 4 macrobiomas como camada** (dívida da Fase 4, herdada). [?] não achei
  nada que os represente além da trava de bioma em `MundoScreen`.
- **Save de campanha completo.** `ProgressoMundo.gd` e `Snapshot.gd` guardam
  parte (provisões, bolsa, moedas, rede); [?] não confirmei se existe um save que
  reabra o jogo onde parou.
- **Retrato de herói de verdade.** `scripts/ui/CharacterPortrait.gd` desenha um
  retrato-placeholder por código.

---

## 5. Os 16 heróis

Todos os 16 existem no jogo, todos têm roda privada
(`NodeCatalog.PERSONAGENS_COM_GRID`), ficha em `data/characters/` e sprite HD
(256x320) de caminhada e parado. Ninguém está adiado
(`PERSONAGENS_ADIADOS` está vazia).

| Herói | Classe | Categoria | No jogo | Sprite | Habilidades |
|---|---|---|---|---|---|
| Niwa | Samurai | DPS Físico | ✅ | HD — corrida pendente | 5 |
| Léo | Paladino Muralha | Tank | ✅ | HD — corrida pendente | 5 |
| Gabideus | Marauder de Retalhação | Tank | ✅ | HD completo | 5 |
| Kobbin | Orador | DPS Ranged | ✅ | HD completo | 5 |
| Juka | Atirador | DPS Ranged | ✅ | HD completo | 5 |
| Alan | Machinista | DPS Ranged | ✅ | HD completo | 5 |
| Ronin | Lancer | DPS Físico | ✅ | HD — corrida pendente | 5 |
| Lu | Ladino | DPS Físico | ✅ | HD completo | 5 |
| Tico | Monge | DPS Físico | ✅ | HD completo | 5 |
| MV | Cavaleiro Sagrado | DPS Físico | ✅ | HD — corrida pendente | 5 |
| Bill | Sage | Healer [rótulo velho: é anteparo, não cura] | ✅ | HD completo | 5 |
| Reger | White Mage | Healer | ✅ | HD completo | 5 |
| Bradesko | Aritmético | DPS Mágico | ✅ | HD completo | 5 |
| Lucca | Invocador | DPS Mágico | ✅ | HD — corrida pendente | **16** (invocações) |
| Thauan | Bardo de Suporte | Suporte | ✅ | HD completo | 5 |
| Mirim | Alquimista | Alquimista | ✅ | HD completo | 5 |

**109 habilidades** entram nas rodas (85 pessoais + as de kit compartilhadas), e
todas têm efeito de verdade no motor — não sobrou habilidade que seja só nome e
descrição, que era a dívida da Fase 5 registrada em 11/09. **Só o Reger cura com
magia** — medido na unidade montada em 30/09; o Bill é anteparo, apesar de a
categoria dele ainda dizer "Healer". O Lucca tem um ataque básico e invocações.

---

## 6. Bugs e problemas conhecidos

1. **`project.godot` com uma linha corrompida.** O comentário grudou na chave:
   `##canvas_items+expand:aHUDacompanha...##window/stretch/mode="canvas_items"`.
   Os espaços do comentário foram comidos e virou uma linha só. Funciona por
   acidente — a chave está no fim da linha —, mas é para consertar.
2. **Batalha vinda do mapa-múndi trava na tela de Vitória/Derrota.** O cliente
   viu, e decidiu (25/09/2026) que conserta depois. **Não mexer.**
3. **`MundoScreen.gd:97` aponta para `TESTES/MUNDO_LIVRE.bat`**, que não existe
   mais: os 12 .bat foram apagados e hoje há um só, `TESTES/TESTAR.bat`.
4. **`TrocaEmCampo.gd` fala de "dois slots de build" e de "BP"** no cabeçalho.
   As duas coisas foram abolidas (ADR-004 e o tabuleiro de esferas). O código
   está certo, o texto que o explica está velho.
5. **Prefixo `bradesco_` nas habilidades do Bradesko** (com C, o herói é com K).
   É pendência antiga assumida de propósito por causa de save antigo; continua
   incomodando quem procura.
7. **Mapa-múndi: o boneco atravessa montanha, mata e lago à vontade.** Relatado
   pelo cliente em 30/09, e confirmado no código: `MundoCena` (linha ~312) filtra
   por `grade.pisavel()`, e em `BattleGrid.TERRENOS` a "agua" é pisável com custo
   3, enquanto morro e mata são laje/musgo em altura 1–2 — com `DEGRAU_MAXIMO = 1`
   dá passagem. Só o "mar" (`=`) bloqueia. O pedido é andar **só pelos caminhos**.
   A água vadeável da BATALHA está certa e não se mexe: a restrição é do mundo.
8. **Nenhuma animação no fim da batalha, fora da masmorra.**
   `TacticsScene._ao_fim` chama `_animacao_de_vitoria()` dentro de
   `if not _volta_masmorra.is_empty()` — só quando a batalha veio de masmorra.
   Batalha normal e batalha do mapa-múndi acabam sem tela de vitória, e as 16
   comemorações ficam invisíveis no jogo normal. É o mesmo nó do item 2: desde
   24/09 a tela espera Enter ou clique, então quem não trata a entrada trava.
   O cliente liberou consertar isto junto com a ligação do mapa.
9. **Batalha de masmorra: "os personagens não andam".** Medido no jogo de
   verdade (Santuário das Raízes): o caminhar **não** está zerado — 5 aliados com
   12 a 20 paradas cada, e `BattleGrid.passagem_livre` deixa passar por cima de
   aliado. O que achei foi um TAMPÃO: `VilaCena.mapa_de_batalha()` põe os aliados
   nas casas a até 2 passos do encontro, e em corredor de 3 casas isso vira
   rolha — o Lu saiu com as quatro vizinhas ocupadas por aliados. **O cliente
   esclareceu em 30/09: o defeito é a PERNA** — "o boneco desliza com a perna
   parada". O tampão continua sendo defeito de desenho, mas é outro assunto. O
   ciclo de pernas sai da distância andada (`UnitSprite3D._fase_do_ciclo`), e
   `_ciclo_dist` só é alimentado pelos tweens dentro de `andar()`: corpo movido
   por qualquer outro caminho desliza por construção. Falta a tira comparando o
   mesmo herói na vila e na batalha, e saber se vale também para batalha normal —
   se valer, o conserto de `8fcd718b` só pegou vila e mundo.
   `tools/ConfereEncontro.gd` já acusa 1 falha no caminho: "vencer devolve o jogo
   para a masmorra".
10. **O Bill não cura — mas duas tabelas ainda dizem que sim.** Medido na
   unidade montada em 30/09 (roda cheia, nível 20): o único que devolve vida é o
   Reger. O kit do Bill é anteparo — `guarda` e dois golpes físicos. O que está
   velho é o texto em dois lugares: `NodeCatalog.HABILIDADES` ainda declara
   `"tipo": "cura"` em `bill_crescente_dobrado` (linha 940) e `bill_lua_nova`
   (948), e só `AJUSTES_DE_IDENTIDADE` (1147–1148) os corrige para `apoio`; e
   `CATEGORIA_DO_GRID["Bill"]` ainda diz `"Healer"`. O jogo está certo, a
   descrição dele não — e foi essa descrição que fez esta seção, na versão de
   29/09, afirmar que ele curava.
11. ~~O Mirim não tem debuff nenhum.~~ **Resolvido em `11525afc`**: 4 de 7
   técnicas penduram status, e os quatro frascos também causam dano por conta
   própria (0,45 a 0,70), então valem contra quem não aceita status. Os status
   escolhidos são todos da família MODIFICADOR de propósito — a família DANO tem
   a fatia multiplicada pela resistência da vítima e zera contra imune.
   Continua verdade que **nenhum bicho declara imunidade a status** hoje.
12. **A maior suíte passava e ninguém via.** `TacticsTests` dá todas as
   cobranças verdes e ZERO falhas, e o processo morre DEPOIS, no desligamento:
   segmentation fault (saída 139) e "Object was deleted while awaiting a
   callback", de coroutine pendurada quando a árvore sai. A queda levava o
   buffer do stdout junto e, como a opção 13 do `TESTAR.bat` canalizava a saída,
   a suíte aparecia EM BRANCO — parecendo sumida, estando verde. O .bat já está
   consertado (saída para arquivo, contagem lida do log). **O defeito continua
   aberto, mas agora está preso a uma linha de reprodução** (medido pelo
   SISTEMAS com `tools/CacaAwaitPendurado.gd`, que roda os testes por fora sem
   editar a suíte):
   - `_teste_tres_lugares_do_corpo` (índice 49), **sozinho e dentro da árvore**,
     derruba o motor. Fora da árvore, as 84 cobranças passam e a saída é 0. Os
     outros 83 testes, sozinhos, não caem.
   - Não é o `quit()` no mesmo quadro do `_ready`: 0, 5 e 30 quadros ociosos
     caem igual.
   - **Três hipóteses foram falseadas por medição, e as três pareciam boas:**
     os 69 `await` do `TacticsScene.gd` (hipótese MINHA, do diretor — a suíte
     nunca executa aquele arquivo, só o lê como texto); o `await` do
     `UnitSprite3D.andar()` (está dentro de um comentário); e
     `ArmoryScreen._seguir_selecao()`, chamado sem `await` na linha 334 — quatro
     variantes montadas à mão e nenhuma cai. Contar palavra não é medir o que
     roda, e esta é a terceira vez na rodada que isso aparece.
   - Fica **esperando a limpeza da batalha antiga**, porque o teste culpado monta
     exatamente o maquinário que a limpeza vai mexer (`ArmoryScreen`,
     `PartyLoadout`, tela). Se sobreviver à limpeza, a bissecção fina é feita
     replicando o corpo do teste numa ferramenta — não editando
     `tests/TacticsTests.gd`, que é instrumento de todos os setores.
   - De passagem: o padrão "`await get_tree().process_frame` dentro de método
     chamado sem `await`" existe em `ArmoryScreen.gd:334`,
     `BattlePrepScreen.gd:314` e `CampScreen.gd:210`. Não explica a queda, mas
     entra na lista da limpeza. Prova de conserto é o processo sair com 0.
13. **A batalha comum não tem desafio nenhum**: 100% de vitória em 810 batalhas
   medidas, com mais de 90% de vida sobrando. Hoje o único lugar onde o nível do
   grupo é testado é o chefe. Virou rodada própria (seção 3).
14. **Quase nenhum TODO/FIXME no código** — varri `scripts`, `tools`, `tests` e
   `scenes`: não há um `FIXME` nem um `HACK`. Os únicos marcadores são
   declarações de "isto é provisório de propósito" (falas, moradores, nome da
   moeda). Não é sinal de que não haja dívida; é sinal de que a dívida está nos
   comentários longos e não em etiquetas.

---

## 7. Dívidas técnicas

**As 38 salas se parecem demais entre si, e agora está contado.** Em 03/10 eu
levantei isso olhando nove capturas lado a lado — sem as legendas eu não saberia
dizer qual é a taberna e qual é a botica —, e DESIGNER MAPS confirmou que a
dívida já estava escrita na `Especificacao-Interiores.md` (seção 10, item 6) e a
contou: **22 tipos de peça nas 38 salas; SEIS aparecem em todas as 38** (arca,
barril, caixotes, sacaria, janela, avisos) e oito em 90% ou mais; 18 vocabulários
para 38 salas. O número que fecha o caso: **1 sala em 38 tem um objeto que só ela
tem** — o balcão do Armazém, que foi escrito à mão antes de o gerador assumir. A
causa: o adensamento preenche por três listas de tema (comércio, casa, oficina)
que compartilham quase todas as entradas, então "tema" não separa nada. A taberna
não tem caneca, a botica não tem frasco, a serraria não tem tora — nenhuma dessas
peças existe no kit. O conserto não é redesenhar: é acrescentar uma peça própria
por ofício e exigir que toda sala leve pelo menos uma que só ela tem, cobrável por
teste com a contagem acima como linha de base. **Espera o cliente.**

*Meio caminho andado em 06/10:* o kit ganhou **doze peças de ofício** em
`scripts/tactics3d/MoveisInterior.gd` (tear, rede, bigorna, forno, alambique, mó,
bancada, tina, ervas, armas, sino, poço), registradas em `TIPOS`, no `montar` e
numa constante `OFICIOS`. **Nenhuma das 38 salas referencia os tipos novos
ainda, de propósito**: o kit cresceu e a tela está idêntica à de antes, então o
commit não carrega nada pela metade. A outra metade — uma peça por sala, nenhuma
peça em mais de quatro salas, cobrada por teste — é que espera o cliente.

**O PADRÃO DAS TRÊS DE 02-03/10, que vale mais que os três consertos.** O tapete
(sombra de contato coplanar com o chão), a sombra do baú (rodapé empurrado para
fora da tela) e o espelho do mapa-múndi (`Rect2` de largura NEGATIVA não desenha,
e a sombra sobreviveu porque é outro desenho) são a MESMA família: **a peça
existe, o código está lá, a suíte não reclama, e a tela não mostra**. Três vezes
na mesma rodada é padrão, não azar. Em todos os três quem pegou foi a captura
olhada com olho, nunca a suíte.

**A batalha antiga inteira ainda está na árvore.** `scenes/battle/` +
`scripts/battle3d/` + `scripts/core/BattleManager.gd`/`Combatant.gd`/
`BattleTest.gd` — **~4.600 linhas** de um sistema de combate paralelo que o jogo
não chama. Pior: `BattleManager` é **autoload**, então carrega em toda execução,
e `tests/Tests.gd` (37 cobranças) testa esse motor morto em vez do vivo.
`scripts/ui/GridLevelBars.gd` também só serve a ele. [?] `Snapshot.gd`,
`Elements.gd` e `StatFormulas.gd` moram em `core/` e SÃO usados — a limpeza tem
de separar os dois.

**Arquivos grandes demais** (candidatos a quebrar):

| Arquivo | Linhas |
|---|---|
| `scenes/tactics/TacticsScene.gd` | **3.235** |
| `scripts/tactics3d/TerrainBuilder.gd` | 2.839 |
| `scripts/npc/Vilas.gd` | 2.641 |
| `scripts/progression/NodeCatalog.gd` | 2.482 |
| `scripts/tactics3d/ArteImportada.gd` | 1.977 |
| `scripts/tactics3d/SpriteFactory.gd` | 1.710 |
| `scripts/tactics3d/UnitSprite3D.gd` | 1.669 |
| `scripts/vila/VilaCena.gd` | 1.282 |

`Vilas.gd` e `NodeCatalog.gd` são quase só tabela, e isso é defensável.
`TerrainBuilder` e `TacticsScene` são código, e não são.

**4 arquivos de teste sem cena, logo nunca rodados:**
`tests/ArteMovimentoTests.gd`, `tests/ReferenceTextAudit.gd`,
`tests/RetiradaVicentTests.gd`, `tests/porto_continuo_test.gd`. Ou ganham
`.tscn` e entram no `TESTAR.bat`, ou saem.

**29 pastas de backup em `art/`** (`importado_backup_*`), de 06/09 a 23/09. O
git já guarda histórico; elas ocupam disco e confundem quem procura a arte atual.

**`scripts/tactics/BuildLibrary.gd` e `TacticalBuild.gd`** falam de builds, que
não existem mais desde 13/09. [?] confirmar se ainda são chamados.

**Id que não diz mais o nome da habilidade.** Os quatro frascos do Mirim
reaproveitaram os ids antigos: `mirim_remedio` hoje é o "Frasco de Fuligem",
`mirim_agua_benta` é o "Frasco de Breu". Foi a decisão certa — evitou lixo de
folha e save —, mas é a mesma armadilha do prefixo `bradesco_`: quem procurar
pelo nome não acha o id. Está escrito no `LEIA-ME` da pasta do Mirim.

**Testes tautológicos: três até agora.** O último prendia o nome da moeda
comparando `quanto(1)` com a própria constante — lia o mesmo valor dos dois
lados da igualdade e passava com qualquer nome, inclusive o placeholder que
devia ter saído. Os outros dois foram um total comparado com a própria constante
e um teste que passava porque a tabela nascia vazia. Não é coincidência: é o
vício mais fácil de cometer neste projeto, e o antídoto é a reversão — teste que
não reprova com o conserto desfeito não conta.

**`outputs/` com 75 MB** de vídeo e áudio do trailer, fora do git, esperando o
cliente dizer o que fazer.

---

## 8. Assets: placeholder x arte final

**Arte final (do cliente, recortada)**
- Os 16 heróis: caminhada e parado em HD 256x320, quatro direções, oito fases.
  Combate ainda em 1x. Cinco sem folha de corrida própria.
- 20 NPCs de vila recortados da folha original e ligados às vilas.
- As 5 fotos de rosto dos NPCs de história — **referência, não asset**: ficam
  fora do git e fora do jogo exportado porque são fotos de pessoas reais.

**Gerado por código** (é o asset definitivo, por decisão de 13/09: gente só com
arte desenhada, gerador só de bicho)
- Bestiário: 7.207 arquivos em `art/bichos/`, os 50 comuns + os chefes.
- 120 folhas de animação de habilidade, do kit da engine.
- Invocações, chibis do mapa-múndi (192x160), cenário (`TerrainBuilder`,
  `LowPoly`, `RetroTexture`, `Fachadas`, `MobiliaRua`, `MoveisInterior`).

**Placeholder declarado**
- `scripts/ui/CharacterPortrait.gd` — retrato desenhado por código.
- `scripts/npc/Moradores.gd` — moradores em 64x80 marcados como provisórios.
- `scripts/npc/Falas.gd` — falas provisórias até o cliente escrever a história.
- `Economia.NOME_DA_MOEDA` — "moeda".
- Nada de som.

---

## 9. Próximos passos, em ordem

**Antes de tudo, os três defeitos que o cliente relatou em 30/09** (seção 6,
itens 7, 8 e 9): a restrição de caminho no mapa-múndi, a animação de vitória em
toda batalha — junto com o travamento da tela — e o grupo empilhado na batalha de
masmorra. Estão com o SISTEMAS. A lista abaixo é a ordem depois deles, e é a
ordem que o cliente fixou no comunicado.

### Em curso agora (30/09, à noite)

Com o SISTEMAS: os três defeitos da seção 6 (itens 7, 8 e 9), nesta ordem, mais
o `await` pendurado (item 12) depois deles. Com o BALANCEAMENTO: a lista de
troca das 5 masmorras, o buraco do filtro de cura, e a proposta de desgaste.
Com o SPRITES: os interiores, pelo método de especificação escrita antes do
desenho, e a avaliação de fundo pintado. Com a ANIMAÇÕES: o registro das
animações que faltam, entregue.

### Polimento (conserta o que já existe)

1. **Ligar o mapa-múndi andado ao caminho do jogador.** É o maior desperdício
   vivo do projeto: um sistema completo, testado, que ninguém alcança sem linha
   de comando — e `Navegacao.gd` existe justamente porque esse defeito já
   aconteceu duas vezes. Uma porta em `CampScreen`, e a lista vira atalho de
   conferência.
2. **Arrancar a batalha antiga e o autoload `BattleManager`.** 4.600 linhas, um
   autoload inútil em toda execução, e 37 cobranças apontadas para o motor
   errado — reescrever `tests/Tests.gd` contra o motor vivo é ganho de verdade,
   não arrumação.
3. **Ligar a bolsa comprada à batalha e passar a régua nas 5 masmorras.** Os dois
   são fios soltos que o próprio código denuncia (`Lojas.gd:24` e
   `Escalonamento.fora_da_faixa`). Junto: consertar a linha do `project.godot` e
   os dois comentários velhos.

### Construção nova

4. **Tela de título e um fluxo de abrir o jogo.** Hoje o jogo começa dentro de
   uma batalha; quem abre o .exe sem explicação não entende o que está vendo. É
   pequeno e muda a primeira impressão inteira.
5. **Som.** Zero arquivos de áudio. Um passo, um golpe, um acerto crítico e um
   tema de batalha mudam mais a sensação de jogo do que qualquer sistema novo —
   e nada disso depende de resposta do cliente.

### Esperando o cliente (não são passos meus)

Nível e loja das 16 cidades (ele vai mandar o `LEIA-ME.txt` preenchido) ·
aprovação do escalonamento híbrido, que só entra depois das faixas · decisão
sobre interiores pintados · rostos dos 5 NPCs · as 5 folhas de corrida e os 5
corpos de NPC com o Codex · o que fazer com `outputs/`.

*(Saíram desta lista em 06/10: **se a vitória vai ser desenhada** — fechada, os
16 ficam com a comemoração nova; e **se a tela de título ganha arte** — fechada,
ele mandou a arte direto ao SISTEMAS.)*

*(Também fechada em 06/10, pelo cliente, assim que levantei: **"O Santuário do
Luar" é nome do JOGO**, não de capítulo. O subtítulo fica como está, pintado na
arte e repetido no letreiro de reserva. Substituiu "um RPG tático", que era
invenção do setor e não tinha origem em lugar nenhum.)*

**Três decisões NOVAS, que o desgaste abriu (02-03/10):**

1. **Os potes de ânima variam 3,2 vezes e o gasto não acompanha.** Lu e Juka
   gastam 35% do próprio pote por luta; o Reger gasta 5%. Enquanto a ânima se
   restaurava toda luta isso não aparecia; com ela atravessando a porta, a Lu
   seca em ~3 lutas e o Reger em ~20. Três saídas: nivelar os potes dos 16,
   tornar o custo proporcional ao pote, ou deixar assim de propósito. **Falha
   minha de resumo**: a ressalva estava na proposta e eu não a levei ao cliente
   junto com o nível e a provisão.
2. **O jogo ABRE no acampamento, e o acampamento descansa** — então sair do jogo
   e voltar cura tudo, e o desgaste guardado no save não impede. Ou o
   acampamento deixa de ser a porta de entrada, ou descansar passa a custar
   alguma coisa. Achado do SISTEMAS, escrito no código, sem escolha tomada.
3. **A peça própria por ofício nos interiores** (dívida da seção 7).

**O item de cura deixa de ser último recurso** com o desgaste médio: a ADR-024
diz que ele cura menos que a magia e é emergência, e agora usar item em toda
luta passa a ser a jogada certa. A régua dos 55% continua verdadeira; o espírito
da ADR deixa de ser. Ninguém mexe na ADR sem o cliente.

Moeda (**Aure**), reino do Alladin (**Suna**), o capstone do Mirim e a natureza
da batalha comum (**desgaste**) saíram desta lista em 30/09. **O nível do
desgaste (MÉDIO) e a provisão a zero saíram em 02/10** — ver a seção 0.
