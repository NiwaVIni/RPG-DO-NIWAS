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

## 0-bis. Decisões fechadas em 29/10/2026 (rodada do beta)

Respostas do cliente, e o que cada uma mudou no código. Quem esbarrar nelas
aplica.

| Decisão | Onde bate no código |
|---|---|
| Autoria do executável: **NiwaLuna Studios** | `export_presets.cfg`: `company_name` e `copyright="© 2026 NiwaLuna Studios"`. Primeira vez que o nome existe no projeto |
| Versão do beta: **0.2-beta** | `project.godot:config/version`; o `.exe` leva `0.2.0.0` nas duas versões, forma diferente de propósito |
| **As condições são CATORZE**; o documento é que estava velho | `Condicoes.TABELA` fica; cinco documentos corrigidos e o `Glossario.md` ganhou as sete linhas que faltavam. A vermelha do `TacticsTests` fechou |
| Os chefes soltos **se colocam** | 11 dos 12 nas quatro masmorras cuja faixa os aceita (`Vilas.gd`). O Grahl (nv 8) sobrou: as duas primeiras regiões não têm masmorra |
| Montanha: pintar onde a arte tem montanha | só o Véu Rubro tem montanha pintada; os outros três ficam em zero **por motivo medido**, não por pendência |

**E uma decisão do cliente que eu NÃO executei ao pé da letra, declarada aqui
para quem for conferir:** ele mandou baixar o nível de A Boca da Enseada e do
Rompe-Cais. Não baixei, porque o `level` do inimigo só muda o rótulo e a
`ofensa_da_campanha` — a ficha é absoluta no `.tres`. Baixar deixaria os dois
com a mesma vida e o mesmo ataque dizendo um número menor. O objetivo dele
(nome e lugar combinando) foi cumprido pondo os dois na masmorra do mar, que já
hospedava chefe acima da faixa pela isenção da régua. Ver `01-Planejamento/
Falta-Para-o-Beta.md`, item 4.2.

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
| **O desgaste é MÉDIO** (02/10/2026): HP e MP atravessam a porta da batalha. **A conta é sobre o BURACO, não sobre o que sobrou:** `sobrou + (1 − sobrou) × volta`, com `VOLTA_DE_VIDA := 0.5` e `VOLTA_DE_ANIMA := 0.25`. Volta **metade do buraco de vida e um quarto do buraco de ânima**. Quem termina com 40% recomeça com **70% de vida e 55% de ânima**. Dizer "metade da vida" erra do mesmo jeito que "metade do perdido" errava — troca a fração-do-buraco pela fração-do-total. Medido pelo caminho real: 59% de ânima e 90% de vida ao fim de seis lutas com curandeiro | **IMPLEMENTADO desde 03/10.** `ProgressoMundo.guardar_desgaste`, `UnitFactory._aplicar_desgaste` (aplicado UMA vez antes do `return u`, e não nas seis restaurações), save **v10** com migração do v9 (chave ausente = cheio), descanso ao sair do acampamento. Guardado como FRAÇÃO e não em pontos, o que dissolve por construção a armadura de máximo rebaixado e o nível novo |
| **`PROVISAO_POR_VITORIA` vai a ZERO** (02/10/2026): provisão só se compra | `ProgressoMundo.gd:44`, aplicado na linha 144. Liga a dificuldade ao dinheiro — o preço do Aure em cada cidade passa a ser botão de dificuldade, e a lista de lojas das 16 cidades ainda espera o cliente |
| **Todos os 16 ficam com a comemoração NOVA** (06/10/2026), a arte entregue pelo Codex | `ArteImportada.VITORIA_DESENHADA`. O Mirim era o único com vitória desenhada própria, do pacote original dele; ela fica **aposentada por decisão**, não por descuido. Nenhuma exceção escrita para ele |
| **A tela de título ganha a arte do cliente** (06/10/2026), entregue por ele direto ao setor SISTEMAS | `art/telas/titulo.png`, montada por `scripts/ui/TelaDeTitulo.gd`. A arte veio com o **menu pintado dentro** ("NOVO JOGO", "CONTINUAR", "OPÇÕES" na pedra). O menu pintado foi apagado da imagem e um menu de verdade entrou no mesmo canto: menu pintado mostraria "CONTINUAR" sem partida salva, que é a mesma mentira que saiu da tela em 02/10. A entrega original fica ao lado em `art/telas/titulo_origem.webp` — é a única cópia de onde se refaz. **"OPÇÕES" não entrou**: a tela de opções não existe, e botão que não leva a lugar nenhum é o defeito que a `Navegacao` existe para pegar, do avesso. Entra quando a tela existir. Há **reserva**: com a arte ausente a tela monta em rótulos de fonte e não quebra (conferido apontando a constante para um arquivo inexistente) |

**Resíduo medido na tela de título (06/10, medida minha).** Apagar o menu pintado deixou um rastro fraco do dourado na linha de cima do primeiro item. Medido no canto esquerdo da captura `capturas/tres/8b_titulo_arte_sem_save.png`: a faixa do fantasma dá média 4,2/255 e pico 16,3/255, contra 2,0 e 3,8 de média nas faixas vizinhas limpas. A 1x — que é o que o jogador vê — **eu não enxergo nada**, e confirmei olhando a captura sem mexer no brilho. A 1,6x aparece um brilho morno, sem letra legível. A 3,2x dá para ver que ali houve texto. Fica registrado porque claro sobre fundo quase preto aparece mais do que a porcentagem sugere: se alguém jogar com o brilho alto e reclamar de uma mancha, é isto, e não defeito novo.

### Estrutura de setores, a partir de 08/10/2026 — TRÊS sessões

**Decisão do cliente em 08/10/2026: a equipe passa de cinco sessões para três.**

| sessão | o que é dela |
|---|---|
| **DIRETOR** | Coordena, revisa, mantém este arquivo, roda a corrida oficial e fala com o cliente. |
| **SISTEMAS** | Integração: **mapa-múndi, cenas, navegação**, bolsa, som, limpeza de código, importação de arte entregue pelo cliente. |
| **HERÓIS GIRD** | **Classes, balanço, bichos e progressão** — fichas, faixas, colocação em masmorra, perícias, EXP. |

**Arte e animação NOVA ficam SEM DONO.** Não são de ninguém e não se redistribuem:
estão marcadas **"parado, espera o cliente"** em toda a lista de pendências abaixo.
A parte **mecânica** de arte sobrevive e é do SISTEMAS — importar uma imagem que o
cliente mande, pelo caminho medido em `tools/ImportaArteDoTitulo.gd`. **Escolher
cor, pose ou forma, não.**

**Arquivo grande tem um dono por vez.** Hoje: `TacticsScene.gd`, `MundoCena.gd`,
`MundoScreen.gd`, `Navegacao.gd`, `Escalonamento.gd` e `VilaCena.mapa_de_batalha()`
são do **SISTEMAS**; `BalancoTests.gd`, `data/enemies/` e `scripts/npc/Vilas.gd`
(colocação de bicho, baú e NPC) são do **HERÓIS GIRD**.

**Arquivos que ficaram órfãos com o encerramento** — `ComemoracoesDosHerois.gd`,
`SpriteFactory.gd`, `ArteImportada.gd`, `TerrainBuilder.gd`, `MoveisInterior.gd`.
**"Sem dono" quer dizer "pergunte ao diretor antes", nunca "livre".** Formulação do
SISTEMAS, adotada: a regra de dono depende de saber quem é o dono, e um arquivo sem
dono não vira terra de ninguém.

#### Redistribuição das duas frentes encerradas (08/10/2026)

Feita a partir dos relatórios finais das duas sessões, não de memória minha.

**→ SISTEMAS (integração, mapa-múndi, cenas, navegação)**

| herdado | estado |
|---|---|
| **A luz da batalha** | **Maior efeito visual por menor esforço de toda a herança.** `02-Conhecimento/Luz-da-Batalha.md` tem o número medido e o passo a passo, e **ninguém aplicou**. A cena está fria: calor **−0,022** contra alvo **+0,10 a +0,15**. O conserto é a cor da luz fria — **um parâmetro**. A bandeira `--sem-hud` e as capturas limpas já existem |
| **Passo 4 do briefing** | vinheta de canto · sombra assada no pé da parede (`TerrainBuilder`) · objetos de rua por regra (`MobiliaRua`). Nenhum começado |
| **As 26 salas**, *se o cliente aprovar* | 12 das 38 já têm ilha central; 26 precisam de uma célula no mapa. **Mexe em colisão** |
| `scripts/ui/MundoScreen.gd` | volta a ser deles: o conserto do chibi acabou e está commitado |
| **A poção bebida do Mirim** | a arte existe (células 151, 159, 163) e nunca aparece porque o jogo não distingue item usado em si mesmo. **É gancho de item, não desenho** |
| **O texto do `_:` silencioso** | escrito e segurado; soltar em `Especificacao-Interiores.md` com a correção de que as três cobranças de catálogo já existem e estão verdes |

**→ HERÓIS GIRD (classes, balanço, bichos, progressão)**

| herdado | estado |
|---|---|
| `scripts/npc/Vilas.gd` | colocação de bicho, baú e NPC. **A mobília de interior dentro dele é arte e está parada** |
| **Arauto × Boticário** | **vigia, não tarefa.** Separam-se por proporção e continuam na mesma família de verde-oliva. *O risco não é o par — é que ninguém mais faz varredura cega: se alguém mexer na cor de um dos dois, a regressão não dispara teste nenhum* |
| **As 50 espécies antigas sem `passada`** | dívida inteira. **Não há número para copiar** — os treze declarados cobrem só as novas |
| `--luz` | `python tools/gera_bichos.py --luz [--so X]`. **Só vale dentro do mesmo plano**, não prevê confusão (silhueta vem antes da cor), e mede o PNG — ficha mudada sem gerar devolve o número velho |
| **O teste sequencial** | método disponível, **não executável**: exige quem olhe sem ter visto as previsões, e as três sessões estão contaminadas |

**→ SEM DONO — "parado, espera o cliente"**

Interiores pintados (`PROPOSTA_INTERIORES_PINTADOS.md`) · os dois pilotos de cena
pintada, com planta numerada e fichas de pintura prontas, esperando as imagens do
cliente · a altura nas arenas pintadas, nunca respondida · a proposta das fúngicas
(chapéu roxo, prateleira clara), **fora da árvore** · perna legível de frente nos
bichos · a escala de passada dos colossos (0,28-0,36 é estreita demais; medido, só
a ponta se vê) · o `_amp` do fungo, fora **de propósito** · os corpos dos 5 NPCs e
as poses que faltam ao Mirim · os pedidos antigos ao Codex · a folha da pistola do
Mirim (12 células, zero uso) e ajoelhar/levantar (6 células) · **as 5 falhas de
folha e pose: se alguma voltar, não há quem conserte.**

#### Cinco armadilhas que a herança carrega

1. **Duas salas estão com o ofício no CENTRO e as outras 36 não** —
   `terracos_cinza_casa_peneira` e `pinho_branco_casa_resina`. **São os pilotos, e
   a inconsistência é a prova.** Quem olhar as 38 vai achar que é descuido.
2. **As 26 salas não entram limpo em gaveta nenhuma.** A execução é cena
   (SISTEMAS), **mas o julgamento é de arte** e não é cobrável por teste. *Se for
   entregue sem isso, saem 26 mapas verdes e ninguém olha a tela.* Vai junto a
   seção 9 da `Especificacao-Interiores.md` e a folha `capturas/piloto_mo3/tres.png`.
3. **Os 81 arquivos de freio das 27 espécies antigas.** Quem reverter `art/bichos`
   achando que é ruído faz o freio do colosso e do fungo voltar a sair inteiro — e
   **isso não reprova nada**, porque a cobrança compara o desenho com a tabela, e a
   tabela continuaria certa.
4. **`corpo` não é o bicho.** Em bípede, colosso e fungo ele pinta só o tronco; no
   cogumelo manda o `chapeu`. Tabela de distância de `corpo` mede uma chave, não a
   aparência.
5. **Arte nova do Codex sem `.import` NÃO EXISTE em jogo e não falha em lugar
   nenhum.** Rode `--import` antes de concluir qualquer coisa sobre o desenho.

#### Histórico

- **30/08/2026 — cinco divisões.**
- **30/09/2026 — SISTEMAS criado**, BALANCEAMENTO (depois HERÓIS GIRD) em classes e
  inimigos, ANIMAÇÕES e SPRITES/DESIGNER MAPS nas frentes de arte.
- **08/10/2026 — DESIGNER MAPS e ANIMAÇÕES ENCERRADAS por decisão do cliente.** Não
  se reabrem e não entram em briefing futuro. O que elas deixaram está redistribuído
  abaixo; o que era arte nova parou.

---

## 1. Visão geral

| | |
|---|---|
| Engine | **Godot 4.7.2** (`config/features=("4.7", "Forward Plus")`) |
| Versão do jogo | `0.1-alpha` (tag `alpha-0.1` já exportada) |
| Cena principal | `scenes/tactics/TacticsScene.tscn` — abre na **tela de título**; só entra direto no combate nos modos de captura e conferência |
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
| 5 — Conteúdo | 🔄 83 fichas de bicho com arte gerada; história não escrita |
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

**Bestiário** — `scripts/tactics/Bestiario.gd`, 83 fichas em `data/enemies/`,
arte gerada por código em `art/bichos/`. Contadas por papel em 30/10/2026:
18 comuns, 16 mágicos, 12 rápidos, 12 mini-chefes, 10 chefes, 7 tanques,
5 suportes e 3 raros. As 18 comuns não têm a linha `papel` escrita no `.tres`
porque `"comum"` é o padrão de `EnemyData` e o Godot omite campo igual ao
padrão — ausência ali é o padrão e não ficha velha, e é por isso que a conta
sai de `Bestiario.papel_de` e não de um `grep`.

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

**~~As 5 masmorras estão fora da faixa~~ — RESOLVIDO em 07/10.** A troca
aterrissou: **26 dos 30 encontros** mudaram, líder e escolta, e hoje a medida dá
**0 líderes fora da faixa, 0 pares região+ficha repetidos, 0 encontros sujos de
30**. O texto abaixo fica como história, e o número dele estava errado por outro
motivo: os "15" vinham da régua que lia só o líder (ver a seção do líder contra o
grupo). Contando a lista de combate eram **26 de 30**, e por colocações, **41**.

*Como era:* 15 bichos, sempre o mesmo padrão:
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
cliente mandou (KishMaya, Amya, Rossi, Alladin, Iago). Rossi agora tem folhas
de caminhada, repouso e gestos em `art/npcs_historia/`; ainda falta integrar a
arte às cenas/animações. Os corpos dos outros quatro ainda não foram desenhados
(`CODEX_PEDIDO_CAMINHADA_8Q_E_NPCS.md`). Alladin também está sem reino definido.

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
- ~~**Tela de título / menu inicial.**~~ **FEITO e commitado em `12181ebd`.**
  `TelaDeTitulo.gd` é a raiz da `Navegacao`, com a arte do cliente e o menu de
  verdade por cima do pintado. A frase antiga — "o jogo abre dentro de uma
  batalha" — era verdade até 06/10 e deixou de ser.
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

### O cliente jogou em 08/10/2026 e apontou cinco coisas

Fala dele, não minha leitura dela. Distribuído no mesmo dia; nada commitado.

| # | O que ele disse | Onde mora | Dono |
|---|---|---|---|
| 1 | Não pode andar no mar nem fora da estrada | `scripts/mundo/MapaMundo.gd` `caminhavel()`, `scripts/mundo/MundoCena.gd` `_pode_pisar()` | SISTEMAS |
| 2 | As cidades têm de ser a arte do Codex, trocando tudo | `Cidades/` (112 PNGs, 16 vilas) | SISTEMAS, só levantamento |
| 3 | Só entrar em casa interagindo com a porta | `scripts/vila/VilaCena.gd:687-690` | SISTEMAS |
| 4 | IA dos inimigos mais inteligente | `scripts/tactics/TacticsAI.gd` | HERÓIS GIRD |
| 5 | Cenário de batalha está fora da proposta | `scripts/tactics3d/TerrainBuilder.gd` + arte que não existe | SISTEMAS (medição) / **sem dono** (pintura) |

**O item 1 já estava escrito.** A regra de andar só pelos caminhos foi feita em
30/09/2026 por pedido igual, e está nos dois arquivos citados. Então o defeito
não é ausência de regra: é regra que não pega no caminho que o jogo usa. É a
mesma família de *medir o líder não é medir a luta* — a função certa existindo e
o caminho real não passando por ela.

**O item 2 é arte entregue e nunca ligada.** `Cidades/` tem 112 PNGs cobrindo as
16 vilas, e `grep -rn "Cidades/" --include=*.gd --include=*.tscn` devolve **zero**.
A peça que bloqueia é a **máscara de profundidade**, que `PROPOSTA_INTERIORES_PINTADOS.md`
registra como nunca construída nenhuma vez — é o que impede dar prazo. *Arquivo
entregue não é lote aplicado*, pela segunda vez no mês.

**O item 4 é a quinta roupa da cascata com galho padrão errado.**
`scenes/tactics/TacticsScene.gd:2170`, `_aplicar_visual_do_golpe`, sai por `return`
em MP (2173), cura (2178), erro (2185) e imunidade (2199); **todo o resto cai na
2205**, que é `apanhar()` mais estouro laranja mais número. O Duende
(`NodeCatalog.gd:1366`) é `poder: 0.0` com `condicao: "barreira"`: acerta, não cura,
não devolve MP — então o aliado faz a pose de dano e leva um "0". E o conserto não
é um `if`: **`TacticalCombat.Golpe` não tem campo de condição**, logo a função não
tem como saber que houve buff. Falta um dado, não um galho. Vale para as sete
condições, não só para o Duende. Igual a `MoveisInterior.gd:137`, onde peça
desconhecida virava arca calada.

**Nenhuma das sete suítes pegou nenhum dos cinco.** 540/508/375/159/37/56/18,
1693 cobranças, zero falhas, tudo exit 0 — e cinco defeitos que o cliente vê em
uma sessão de jogo. É o registro mais caro do dia: *suíte verde protege o que ela
consegue reprovar*. Cada conserto desta rodada leva cobrança na mesma passada.

**O item 5 está partido em dois de propósito.** A metade medível — densidade de
props (1 objeto a cada 3 células), câmera 35° a 40°, boneco a ~14% do quadro,
todos escritos em `02-Conhecimento/Guia-de-Estilo-Cenarios.md` §4, §5 e §6 — é
trabalho de hoje. A metade que troca geometria por fundo pintado precisa de arte
que não está na árvore, e **arte não tem dono desde a redução de 08/10/2026**.
Essa metade está com o cliente, não parada por falta de trabalho.


#### DECISÃO DO CLIENTE, 08/10/2026: para que serve uma batalha

Palavras dele: *"As batalhas tem que fazer o jogador pensar, tem que fazer o
jogador querer farmar leveis e habiliidades."*

Veio depois de eu lhe mostrar a medição: **0% de vitória do lado inimigo em 810
batalhas**, grupo terminando com **91% a 97% da vida**, e — no cenário novo
`scripts/previews/_prova_foco_ferido.gd` — **o grupo entrando com 50% de vida e
terminando com 63%**, vencendo 100% das 21 células inclusive entrando a 10% com
dois heróis caindo.

**A causa medida não é a IA nem a ficha do bicho: a cura do grupo rende mais que
o dano do bando.** Por isso ninguém fica ferido tempo suficiente para o foco
pesar nem para o item de 35% disparar. E a ânima não é o gargalo — 50% de vida
com ânima cheia e com 40% dão número idêntico.

**O que a frase dele exige, na minha tradução (a confirmar com ele número por
número):**

1. **"Fazer pensar" exige que dê para perder.** Luta que se ganha a −4 de nível
   com dois heróis caídos não tem decisão dentro dela — qualquer escolha leva ao
   mesmo fim.
2. **"Querer farmar níveis" exige que estar abaixo do nível doa.** Enquanto −4
   ganhar 100%, subir de nível é decoração.
3. **"Querer farmar habilidades" exige que o ataque básico não baste.** Se a luta
   se resolve batendo, a rede de esferas é museu.

**O eixo único onde isso se decide é cura/rodada contra dano-do-bando/rodada.**
Enquanto a cura ganhar, nenhum dos três é alcançável por nenhuma via. Pedido ao
HERÓIS GIRD: medir a razão por trecho e **propor** o alvo, com teto declarado do
lado de cima (exigente, não injusto). **Nada implementado antes da confirmação
dele** — direção dada com número não dado é exatamente quando se prende a decisão
errada.

**Alavanca mais forte e de outro dono:** `scripts/tactics/ProgressoMundo.gd`
devolve metade do buraco de vida e um quarto do de ânima entre lutas. É o que faz
uma sequência de lutas cobrar caro, e é do SISTEMAS — proposta que o toque passa
por mim.


#### O que a apuração dos cinco achou, e é maior que os cinco

**Existem DOIS mapas-múndi, e a regra do mar foi escrita no que o jogador não
pisa.** `scripts/mundo/MundoCena.gd` é a ilha 3D andada casa a casa: a regra de
30/09 está lá e **funciona** — 105 de 864 células pisáveis, 12,2% do mapa, nada
de água nem de campo. `scripts/ui/MundoScreen.gd` é o mapa **pintado**, e é o que
o jogador alcança (`scripts/ui/Navegacao.gd:73-83` o declara, com as duas portas);
ali o boneco é um `Vector2` que anda por `heroi += dir * VELOCIDADE * delta` e é
limitado **só pela borda da pintura**, sem perguntar nada a terreno. O `MundoCena`
só nasce por `--demo-tela ilha` (`scenes/tactics/TacticsScene.gd:611`), que é
gancho de captura.

**Isto é falha minha, e não do setor.** Em 30/09 eu reportei ao cliente que a
restrição estava feita. Estava escrita, e na cena errada. Ele repetiu a mesma
frase oito dias depois. *Conserto certo no lugar errado* é irmão de
*medir o líder não é medir a luta*: lá a régua lia a chave errada, aqui a regra
foi parar na cena errada — e nos dois a suíte verde não mentiu, ela cobria o
lugar que ninguém usa.

Conserto aprovado: **máscara de pisável derivada da própria pintura** por cor, para
o que bloqueia bater com o que se vê. Duas condições minhas: limiar declarado com
a contagem dos pixels duvidosos, e **conectividade das 16 regiões** (todas em
célula pisável, e caminho de cada uma a todas as outras). Máscara derivada pode
ficar perfeita na captura e cortar um pixel de estrada — andar no mar é feio,
vila inalcançável é jogo travado. E o corolário gravado junto à função: *a máscara
sai da pintura, então se a pintura mudar a máscara mente, e mente calada.*

**O defeito do Duende eram 16 habilidades, medidas e não estimadas.** Com o
defeito plantado de volta, a cobrança listou **22 golpes mudos em 16 habilidades**
— Kobbin, Bill, Léo, Gabideus, Thauan, Tico, Niwa, Lucca e uma do bestiário —
todas fazendo o aliado dar pose de dano ao receber bênção. O Duende aparece duas
vezes porque pega o grupo. São as sete condições inteiras, de bênção e de
maldição. **O cliente relatou uma.**

**As 112 pinturas das cidades não entram na tela como estão.** Todas **1536×1024,
razão 1,5000** contra o 16:9 do jogo. Para caber corta-se **15,6% da altura** —
e só a altura: para 16:9 com 1024 de altura precisaria de 1820 px de largura e
há 1536, logo cortar largura *afasta* da proporção. Mesmo cortada, 1536 é 1,2× de
1280, fator quebrado, e `02-Conhecimento/Guia-de-Estilo-Cenarios.md` §5 pede
múltiplo inteiro porque fator quebrado faz a imagem cintilar ao girar a câmera.
E o achado maior: 112 = **16 vilas × 7 lugares nomeados**, o que não é cenário de
vila mas **outro modelo de navegação**, com transição entre telas que o jogo não
tem. Três perguntas ao cliente: a arte sai de novo em 16:9 ou alguém corta; sete
telas por vila ou a vila contínua de hoje; e **quem decide o corte**, que é
julgamento de arte e arte não tem dono.

**REGRA NOVA DA CASA, e ela nasceu de um susto, não de uma ideia.** A cobrança das
18 habilidades de condição nasceu furada: mirava só a casa de quem conjura, e
**seis das dezoito não eram lançadas** — saíam como "sem golpe nenhum" enquanto as
outras doze davam verde. Só apareceu porque a cobrança **conta quantos casos
exerceu**. Então: *toda cobrança nova nasce com a linha que conta quantos casos
ela exerceu — inclusive, e principalmente, a que você acabou de escrever.* A
guarda contra cobrança vazia não é para o mundo do futuro; é para a cobrança de
agora. Três vezes pagou hoje.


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
- Bestiário: 10.519 arquivos em `art/bichos/`, as 83 fichas.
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

**A régua da faixa mede o LÍDER; quem luta é o GRUPO (achado de 06/10, conferido
por mim no código).** `scripts/tactics/Escalonamento.gd:134` lê uma chave só —
`(b as Dictionary).get("bicho", "")`. Mas `VilaCena._comecar_encontro` monta a
batalha com `b.get("grupo", ...)` e é `grupo` que vai no `encontrou_inimigo.emit`:
entram em campo até quatro bichos, e a régua mede um. Os **"15 encontros fora da
faixa" de 30/09 são 26 de 30** contando a lista de combate. O caso que fecha: o
chefe da Necrópole, trecho IV, escoltado por **Ossada Rasa nível 3** — três dos
quatro bonecos na tela nunca medidos por nada. Quarto traje do mesmo erro da
rodada: contar palavras não é medir o que roda; ler rótulo de classe não é ler a
ficha montada; ler o nome da regra não é ler a regra; **medir o líder não é medir
a luta**. Achado do HERÓIS GIRD, conserto do SISTEMAS (o arquivo é deles), e abre
pela medição, não pelo conserto.

**CORREÇÃO AO COMMIT `12181ebd`: o pódio ALTERNA. A mensagem daquele commit diz
que não, e está errada.** Ela foi escrita às 17h de 06/10 com a medição que havia;
a medição foi desfeita no mesmo dia, pelo próprio autor, e o commit já estava
empurrado. Fica aqui porque mensagem de commit não se reescreve depois do push —
e porque apagar o erro apagaria junto a lição.

O que aconteceu: a gravação da `FolhaComemoracoes` tem **130 quadros**, e o laço
do pódio segura a pose A por `PODIO_A` = 0,95 s = **57 quadros**. Em 14 dos 16
heróis a coreografia acaba tarde demais e a fita FECHA antes da primeira troca.
Ler "zero ocorrências de `vitoria_b` em 130 quadros" e concluir "não alterna" é
**medir numa janela que não contém o fenômeno**.

*Conferido por mim, por fora, no `capturas/comemoracoes/quadros.json`, e o modelo
explica os 16 sem exceção:* a pose A começa no fim da coreografia (`duracao` × 60)
e troca 56 quadros depois. Gabideus (coreografia 1,06 s) troca no quadro 120 e
mostra **10** quadros de `vitoria_b`; Tico (1,20 s) troca no 129 e mostra **1**.
Para os outros 14 a troca cairia entre os quadros 133 e 151 — todos **depois** do
fim da fita. O Mirim, que foi o caso em que a conclusão errada se apoiou, trocaria
no 133. Nenhum contraexemplo.

A margem de 0,05 em `_laco_do_podio` (`UnitSprite3D.gd:1246-1250`) fica como
**suspeita morta**, não pendente: não havia o que ela explicasse.

*Fechado por OBSERVAÇÃO na mesma noite, 16 de 16:* com a janela da
`FolhaComemoracoes` subida de 130 para **200 quadros**, todos os 16 mostram
`vitoria` ×56 → `vitoria_b` ×33 → `vitoria` de novo — duas trocas cada, nenhum
herói sem a segunda pose na tela. E os números batem com o laço escrito pelo lado
de dentro: 56 é `PODIO_A` (0,95 s) e 33 é `PODIO_B` (0,55 s). O Mirim é o único
com a primeira pose em 90 quadros, **previsto antes de medir** porque a
coreografia dele termina em `vitoria` e emenda com a pose A. A constante `QUADROS`
leva agora o porquê escrito em cima dela: a janela tem de cobrir a coreografia
mais longa (Reger, 95 quadros) MAIS o laço inteiro (57 + 33). Armadilha
documentada onde o próximo vai tropeçar nela, não só no relatório.

**O que daquela mensagem CONTINUA verdadeiro:** o achado dos `.import` ausentes
(a arte do Codex não existia em jogo) e a linha do respiro (sem ela `vitoria` e
`vitoria_b` caem no mesmo desenho). E a crítica à cobrança continua de pé como
observação de projeto — ela compara os dois desenhos, não a sequência da tela —
mas ela **não estava escondendo defeito vivo**.

**A lição nova, que é a mais cara da rodada:** nenhuma das duas medidas bastava
sozinha. A gravação registra o NOME da pose, então antes do conserto do respiro
ela mostraria `vitoria_b` do mesmo jeito, com o desenho idêntico — **gravação
sozinha nunca teria pego o defeito original**. E a comparação de textura sozinha
nunca prova que a tela troca. Juntas provam as duas coisas. Uma medida que não
pode falhar pelo defeito que você procura não é medida.

**COBRANÇA QUE MORRE NO SUCESSO (achado do SISTEMAS, 06/10) — a regra mais cara
da rodada.** Nas palavras deles: *"cobrança que só tem dentes enquanto o mundo
está errado não é cobrança, é termômetro."*

A primeira versão da cobrança da régua comparava **o que a régua acha com o que o
campo tem** — 15 contra 41. No dia em que a troca das masmorras aterrissasse e o
mundo ficasse limpo, ela passaria a comparar **zero com zero**, e a régua poderia
voltar a ler só o líder sem que nada acendesse. Ela ia morrer no sucesso do outro
setor. Foi pega **antes de existir**, raciocinando sobre o dia em que o mundo
estaria certo.

Os três consertos, e o terceiro é o mais sutil:
1. `Escalonamento.lista_de_combate(encontro)` virou pergunta pública — *"quem
   entra em campo neste encontro"*, resposta que não depende de nível nenhum e
   continua cobrável com o mundo inteiro limpo.
2. Guarda contra cobrança vazia: uma linha conta quantos encontros **têm escolta**
   (hoje 14). Se virar zero, acende — a cobrança vigiando a própria relevância.
3. **Saiu o caso escrito à mão** do "Ossada Rasa escolta o chefe da Necrópole":
   ele deixaria a suíte vermelha no dia em que alguém consertasse exatamente
   aquela colocação — **cobrança que pune o conserto**. Virou propriedade: todo
   escolta fora da faixa aparece, dizendo quem escolta, qualquer que seja. (Nota
   minha: era justamente o caso que escolhi para contar ao cliente, por ser o mais
   fácil de entender. **Exemplo bom de narrativa, exemplo péssimo de cobrança** —
   são coisas diferentes e eu tinha misturado as duas.)

**As cinco cobranças vazias da rodada, que são o mesmo animal de ângulos
diferentes:** a que lia a altura antes de `_process` rodar (nasceu vazia); a do
título, que comparava duas ausências sem save no disco (vazia por falta de
cenário); a não verificável de fora do próprio arquivo (vazia por construção); a
que comparava textura e não a sequência da tela (media a coisa errada); e esta,
que só teria dentes enquanto o mundo estivesse errado. **Cobre o mecanismo, não o
estado** — é o que faz uma cobrança sobreviver ao conserto de outro setor.

**A SEXTA, e a pior: a cobrança TAUTOLÓGICA.** Pega pelo SISTEMAS na mesma noite,
durante a própria reversão. A cobrança de contagem derivava a expectativa de
`lista_de_combate` — **a própria função sob cobrança**. Com o defeito plantado as
duas pontas passavam a enxergar 15 e a linha ficava **verde sobre o defeito**.
Não é cobrança vazia: é cobrança que **se move junto com o erro**, e por isso
ficaria verde para sempre. Conserto: a expectativa lê a chave `grupo` **direto no
teste**, de fora da função. *Expectativa que passa pelo código sob teste não é
expectativa.* E o que a pegou não foi raciocínio — foi a **reversão**: o teto
tinha sido medido, o modelo fechava, e só o plantio mostrou que a linha não
acendia. **Medir não é ver reprovar.**

Reversão fechada nos dois sentidos: com o defeito, reprovam três das quatro
cobranças (a lista de combate, a contagem e o escolta mudo); com o conserto,
passam as quatro. BalancoTests **157/0**.

**OS QUATRO SINAIS DE UM TOTAL DE SUÍTE (fechado em 06/10 pelo SISTEMAS).**
Nenhum dos quatro é "deu tudo certo", e os quatro pedem a mesma reação: comparar
com a corrida anterior e ir atrás da diferença **antes** de relatar.

| sinal | o que é |
|---|---|
| total que **DESPENCA** | arquivo que não compila |
| total **AUSENTE** | processo que caiu depois de imprimir |
| total que **CAI com zero falhas** | bloco que sumiu e levou as vermelhas junto |
| total que **SOBE sem você ter escrito nada** | **outro setor no seu arquivo** |

O quarto é novo e nasceu de um caso real: o HERÓIS GIRD viu BalancoTests ir de 155
para 157 entre duas corridas suas sem ter tocado em nada, foi atrás da causa antes
de relatar, e achou 101 linhas que o SISTEMAS havia escrito em `tests/BalancoTests.gd`.
Nas palavras do SISTEMAS: *"investigar um número que melhorou é mais difícil que
investigar um que piorou — ninguém procura causa para boa notícia."*

**A regra de dono de arquivo é de não ESCREVER no alheio sem avisar, não só de não
apagar.** (Reformulação do SISTEMAS, melhor que a minha.) Acrescentar não é mais
inocente que trocar: foi acrescentar que fez o número do outro setor mudar sozinho.
Antes de pôr cobrança numa suíte que já existe, confira de quem é o arquivo. A falha
original foi **minha**: mandei escrever a cobrança e não atribuí o arquivo nem avisei
o dono. A cobrança ficou onde estava — mudá-la de lugar seria trabalho só para provar
um ponto — e `tests/BalancoTests.gd` passou a ter dono declarado.

**DUAS REGRAS NOVAS DE REVERSÃO (DESIGNER MAPS, 06/10).**

1. **Confira a unicidade do texto PLANTADO, não só a da âncora.** A âncora de ida e
   a âncora de volta são textos diferentes, e só uma costuma ser conferida. Caso
   real: `"bigorna"` era única na ida, mas o texto plantado `Vector2i(6, 2):
   "alambique",` passou a existir **duas** vezes, porque a célula (6,2) também é
   alambique legítimo noutra sala. O roteiro parou, gritou e não escreveu.
2. **Comparação por sha exige escrita que preserve a quebra de linha.** Um roteiro
   Python que regrava o arquivo inteiro convertendo LF em CRLF faz o sha acusar
   diferença onde não há — e o git normaliza e esconde, então o diff fica limpo e o
   susto vem só do sha. Prima da armadilha de quebra de linha mista.

**E a regra do "pare e me chame" foi REESCRITA, porque estava mal escrita:**

> Quando a volta travar, prossiga sozinho **se a saída ESTREITA o alcance** — âncora
> mais específica, conferida única, em arquivo de dono único e seu. **Pare e chame o
> diretor se a saída ALARGA** — arquivo inteiro, trecho de outro setor, ou âncora que
> você não consegue provar única. Relate assim que voltar, nos dois casos.

O propósito da regra sempre foi impedir que alguém **alargue o estrago** tentando se
salvar. Estreitar não é desviar dela. E há um custo do outro lado que eu não tinha
pesado: defeito plantado de pé, com três setores gravando, contamina a investigação
de todos — esperar nem sempre é o seguro.

**CAMINHO QUE NUNCA RODOU + QUE TRUNCA EM VEZ DE RECUSAR = defeito eterno em
suíte verde.** Três casos num dia só, todos no gerador de bichos (06/10):

1. **A chave `passada`**: `grep -c passada tools/bicho_especies.py` dava **zero**.
   Nenhuma das 70 espécies declarava. O conserto do colosso tinha sido provado
   injetando o dicionário na mão — o caminho que o jogo usa nunca tinha rodado.
   Provado depois de verdade: `passada=0.28` declarada numa espécie, gerada com
   `--so`, PNG no disco com 40 px contra os 54 do padrão.
2. **O material `metal` como corpo**: existe na tabela (`contraste 1.30, brilho
   0.45`, o mais brilhante dos dezesseis) mas só tinha coberto ombreira e roupa,
   nunca um corpo inteiro. Captura exigida **antes** de aceitar, a pedido do
   próprio setor.
3. **Cor de oito dígitos**: `bicho_pincel.py:84`, `_cor` lê só os índices 0, 2 e
   4. Oito dígitos **não dão erro** — os dois últimos são descartados em silêncio.
   Quem escrevesse alfa teria a intenção perdida sem uma linha acender.

A forma do perigo é a mesma nos três: **a função não recusa o que não entende,
ela trunca.** Recusar é barulhento; truncar é silencioso. *A primeira vez que uma
chave é usada é onde o defeito mora.*

**AS QUATRO FORMAS DE INFERIR EM VEZ DE OLHAR** (fechadas em 06/10, quando três
setores erraram o mesmo mapa de três jeitos diferentes e o quarto é do HERÓIS GIRD):

| forma | o caso |
|---|---|
| por **contagem** | *(minha)* 34 funções, 3 leem a chave, logo "faltam vários". Nunca abri uma. O certo era **um**. |
| por **agrupamento** | *(ANIMAÇÕES)* mediram certo que o `fungo` não lê, e o puseram no balaio dos sem-perna. A medida respondia *"o plano lê?"*; a pergunta que decidia era *"o plano **deveria** ler?"* — anatomia, não código. |
| por **rótulo** | *(HERÓIS GIRD)* "plano estranho" virou "plano sem perna" sem abrir os seis. Custou um valor não declarado. |
| por **instrumento próprio não medido** | *(HERÓIS GIRD)* confiaram num regex escrito dois minutos antes; ele casava "perna" em comentário e o "pode" de "pseudopode", e apontou **quatro** bloqueios falsos. |

Quem desempatou foi quem **abriu o arquivo**: `bicho_corpos2.py:656` tem o
comentário `# perninhas` e a linha 659 anima a perna com `0.5` cravado — o `fungo`
tem perna e deve ler a chave. O que salvou o quarto caso não foi desconfiar do
código: **foi o tamanho do resultado.** Quatro bloqueios de uma vez era grande
demais para ser verdade. *Resultado grande demais é sinal*, irmão de *total que
sobe sozinho*.

**E "NADA MUDOU" NÃO É CRITÉRIO DE ACEITAÇÃO.** Eu exigi "zero arquivos sujos em
`art/bichos`" como prova de que o conserto não estragava nada — e com isso proibi
conserto legítimo por construção: a condição seria satisfeita justamente pela
versão que não conserta. O quadro de **freio** é definido como meia passada, e em
oito espécies (colosso e fungo) ele saía **inteiro**, porque esses planos
ignoravam a chave. A arte commitada é que estava errada; a tabela única de padrão
por plano não cria o desvio, **revela**. Regra: *"nada mudou" é evidência quando a
mudança não devia tocar aquilo — nunca é critério por si só.*

**SUÍTE QUE NÃO MUDA QUANDO O MUNDO MUDA (achado do HERÓIS GIRD, 06/10).** A troca
das masmorras alterou **26 dos 30 encontros** — tirou bicho de nível 3 escoltando
chefe no trecho IV e bicho de nível 5 da masmorra final — e **CenariosTests ficou
em 540 antes e 540 depois**. Nas palavras deles: *"uma suíte que não muda quando o
mundo muda não estava medindo o mundo."* Só foi visível porque o **540 de partida
tinha sido declarado antes de tocar em nada** — sem ele, 540 depois seria "tudo
verde, deu certo".

**A REGRA NOVA, e ela é o INVERSO da cobrança que morre no sucesso:** *quando um
conserto grande aterriza, o que agora passa a ser cobrável que antes não era?* Lá,
o mundo ficar certo **matava** o teste; aqui, o mundo ficar certo **permitiu o teste
nascer**. Cobrar "zero fora da faixa" antes da troca teria nascido vermelho pelos
15, e por isso ninguém escreveu — o SISTEMAS cobrou só o mecanismo, de propósito e
com o motivo no comentário. Entre as duas decisões certas sobrou um buraco: **nada
na árvore reprovava masmorra povoada fora da faixa**, e os 26 encontros podiam
regredir em silêncio. **Conserto grande abre vaga de cobrança, e a vaga fecha se
ninguém olhar.** Cobrança acrescentada em `BalancoTests.gd` (159/0), com guarda
contra cobrança vazia.

*Corolário, e é a parte operacional — sem ele a regra é só uma boa frase:* **a vaga
fica mais barata exatamente no minuto DEPOIS do conserto**, porque é quando alguém
tem o mundo certo na frente e ainda sabe qual era o número errado e por quê. Meia
hora depois isso já está só no documento, e documento é mais caro de reconstituir
do que parece. Por isso o teste vem na mesma passada que o conserto, não na rodada
seguinte.

*Padrão novo para mensagem de falha, tirado da que eles escreveram:* ela diz **onde**
(nomeia o encontro, não só o lugar) e **quantos casos a cobrança estava exercendo**
("63 colocações em 5 lugares"). Quem chegar com aquilo vermelho daqui a seis meses
sabe onde procurar sem abrir o arquivo, e a guarda contra cobrança vazia aparece
impressa na própria falha em vez de escondida numa linha à parte.

Estado da troca: 0 líderes fora da faixa, 0 pares região+ficha repetidos, 0
encontros sujos de 30. Duas linhas deixadas de fora **de propósito, por serem do
cliente**: `cinza_colosso` continua Colosso_Comum nv 5 (mini-chefe, isento de
faixa, não deixa nada fora — mexer seria decidir no lugar dele) e `raizes_sentinela`
ficou com o Guardião de Pedra Elite em vez da Vespa Rainha, que mudaria a **forma**
da masmorra. O mundo fica coerente agora e a mudança continua barata depois.

**O CASO DIFÍCIL SÓ GENERALIZA NUM SENTIDO (erro meu de desenho de experimento,
06/10).** Mandei escolher **o caso mais difícil** para o piloto das salas E escrevi
de antemão que, se ele aparecesse sem ler, *"a proposta está morta"*. As duas coisas
não se sustentam juntas:

> **O caso difícil ACERTAR generaliza para os fáceis. O caso difícil FALHAR não
> generaliza para nada.**

Montei um experimento que podia **confirmar** e não podia **refutar**, e mesmo assim
declarei o fracasso dele como refutação. Obedecida a minha definição, uma proposta
boa seria enterrada **com foto de prova na mão**. O setor rodou um segundo piloto em
vez de relatar o enterro. *Regra: quando se escolhe o caso difícil, resultado negativo
EXIGE um segundo caso antes de qualquer conclusão — um caso difícil que falha mede o
caso, não a ideia.* É irmão do aviso que eu mesmo tinha dado sobre o resultado (c)
(instrumento quebrado ≠ proposta reprovada), um degrau acima.

**O ACHADO DO PILOTO: não é altura, é VALOR CLARO.**

| peça centrada | resultado |
|---|---|
| **mó** (caso difícil) | aparece, não some, não esmaga — e lê como **laje cinzenta com um toco**. O disco não lê como disco. |
| **alambique** (caso fácil) | lê na hora: pança escura, pescoço torto, **quatro frascos claros na frente**. A sala diz que ali se fabrica algo. |

O que separa os dois é que o alambique carrega **a única mancha clara do cômodo**, e
o olho vai nela antes de identificar o objeto. A mó é cinza sobre cinza sobre cinza —
igual à bigorna. **Centrar funciona; centrar sem acento de valor claro, não.** Mesma
lição da sala modelo, onde dois avisos de parede entraram porque com um só a mancha
clara se escondia dentro da estante. O conserto é mais barato que o plano original:
dar o claro a quem não tem (farinha ou grão na mó — material que a própria peça
justifica), não redesenhar o kit.

*Terceiro piloto, 06/10 — o caso difícil PASSOU, e agora generaliza.* Com farinha
sobre a pedra e dois sacos no pé, a mó lê. Foto das três lado a lado em
`capturas/piloto_mo3/tres.png`. **Observação minha, e ela confirma a regra em vez de
enfraquecê-la: o que lê é a FARINHA, não a mó.** O disco continua não lendo como
disco — mas a sala diz "aqui se mói grão", que era o alvo. Se fosse a peça que
carregasse a leitura, a mó sozinha teria bastado. Conclusão para o kit: **cada ofício
precisa de um claro próprio, e a peça cinzenta pode continuar cinzenta.** Dois
cuidados do desenho: a farinha é material que a mó **justifica** (não enfeite claro
pendurado para passar em teste), e os sacos ficam **em pé, com volume** — farinha
derramada seria pano rente ao piso, a família que já comeu o tapete e a sombra. A mó
alcança celeiro, moinho, silo e peneira, e as quatro são de grão.

**COMANDO ENCADEADO DEPOIS DE UM QUE FALHOU PRODUZ EVIDÊNCIA FALSA COM CARA DE BOA**
(DESIGNER MAPS, 06/10). O roteiro que escrevia a farinha falhou por acento em literal
de bytes; os comandos seguintes rodaram assim mesmo e devolveram **"540 passou, 0
falhou" e uma foto novinha da sala INALTERADA** — prova fresca de uma coisa que não
tinha acontecido. O que pegou não foi o log: foi **a foto estar idêntica à anterior**.
Mais uma para a família *"resultado que não mudou é sinal"*.


Duas salas ficaram trocadas na árvore (`terracos_cinza_casa_peneira` e
`pinho_branco_casa_resina`), 540/0 nas duas vezes e nenhuma pior que antes — não se
desfaz o que não piorou enquanto a decisão não vem. Foto em
`capturas/piloto_mo/mo_vs_alambique.png`.

**QUATRO INSTRUMENTOS PRÓPRIOS FALHARAM EM UMA NOITE, E OS QUATRO RESPONDERAM COM
FIRMEZA (06-07/10).** Nenhum se denunciou; três foram pegos pelo **tamanho do
resultado** e um porque a cor não apareceu na tela.

| instrumento | o que respondeu | como foi pego |
|---|---|---|
| regex de "perna" | 4 planos bloqueados | casava "perna" em comentário e o "pode" de "pseudopode"; **4 de uma vez era demais para ser verdade** |
| buscador de cor livre | **`#b83098` — magenta** | cogumelo magenta é escandaloso |
| tabela de distância de cor | ranking de risco | a cor trocada **não apareceu** na miniatura |
| normalizador de nomes | "SEM PAR" para a Orelha de Pau | come preposições; a ficha existia |

***Um instrumento que erra barulhento é um instrumento que se pode usar.*** O
perigo não é a taxa de erro: é responder com confiança. E o buscador de cor não
tinha bug — **maximizar distância numa paleta cheia sempre aterrissa no vazio, e o
vazio está vazio porque nada pertence ali.** Quem escrever um desses de novo recebe
magenta de novo.

**A TABELA DE COR MEDIA `corpo`, QUE NÃO É O BICHO.** Em **bípede** e **colosso**,
`corpo` pinta só o tronco — `cabeca`, `braco`, `perna`, `mao`, `pe`, `ombreira` e
mais vinte são chaves separadas. Em **quadrúpede** e **serpente**, `corpo` cobre
quase tudo. No **fungo**, toda chamada é `cor.get("<chave>", cor["corpo"])` e as
quatro espécies declaram todas: **`corpo` tem área ZERO nelas** — o chapéu domina,
de 57% a 74%.

Prova de campo: das oito cores trocadas, **as três que funcionaram são duas
quadrúpedes e uma serpente** (deslocamento de luminância +18,6 · +21,9 · −16,1); as
cinco que não eram bípedes e colossos (+3,3 · −2,2 · −2,5 · +1,6 · **+0,1**). Zero
exceções.

**E o pior não foi o erro de grau — foi a INVERSÃO DE ORDEM.** O par entregue como
"o fraco" (Orelha × Pústula, `corpo` 0,084) é na verdade o **mais seguro** (chapéu
0,420). O risco real era Orelha × Trombeta, que passou despercebido. *Instrumento
que erra por fator constante ainda serve, porque a ordem se mantém. **Instrumento
que inverte a ordem é pior que nenhum**: nenhum te deixa olhar; um que inverte te
manda olhar para o lugar errado com confiança.*

**Conserto em curso:** ferramenta que mede a **luminância média do bicho DESENHADO**,
lida do PNG com a silhueta recortada pelo alfa, reaproveitando a mesma conta dos oito
deslocamentos — *mede o que se vê, não o que se declarou*. O aviso vai **dentro** da
ferramenta: "a tabela de `corpo` mede uma chave, não o bicho". **A ferramenta existe
para ninguém precisar saber isso de cor.**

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
3. ~~A peça própria por ofício nos interiores~~ — **FECHADA pelo cliente em
   06/10**, com as palavras "libera a peça por ofício". As doze peças já estão
   no kit; a segunda metade (uma por sala nas 38, nenhuma em mais de quatro,
   cobrada por teste) está liberada para o DESIGNER MAPS. **Não confundir com
   "interiores pintados", que continua aberta** — aquilo é a
   `PROPOSTA_INTERIORES_PINTADOS.md`, pintura por cima com colisão e porta.

**O item de cura deixa de ser último recurso** com o desgaste médio: a ADR-024
diz que ele cura menos que a magia e é emergência, e agora usar item em toda
luta passa a ser a jogada certa. A régua dos 55% continua verdadeira; o espírito
da ADR deixa de ser. Ninguém mexe na ADR sem o cliente.

Moeda (**Aure**), reino do Alladin (**Suna**), o capstone do Mirim e a natureza
da batalha comum (**desgaste**) saíram desta lista em 30/09. **O nível do
desgaste (MÉDIO) e a provisão a zero saíram em 02/10** — ver a seção 0.

### A camada de caminhada já tem contrato, 10/10/2026 — falta só o cliente

A decisão continua aberta (camada pintada ou derivação por cor), mas o **como**
deixou de ser suposição. O SISTEMAS me entregou o contrato em três linhas e eu
aceitei; está escrito aqui porque decisão sem especificação volta a ser
discussão quando o cliente responde.

1. **Formato e resolução.** Um PNG por bioma ao lado da pintura,
   `art/mundo/<bioma>_caminho.png`, um canal lido com corte em 128 — escuro =
   fechado, claro = caminhável. Qualquer tamanho funciona (a classe reduz), mas
   o tamanho certo é **181×135**, que é a própria grade; a arte é 1448×1086,
   **exatamente 8×** disso, então dá para pintar por cima e exportar em 1/8 sem
   resto. Tamanho diferente **avisa** em vez de recusar — o pintor erra uma vez
   e a mensagem resolve.
2. **Como entra.** `mascara(bioma)` tenta o arquivo **antes** da derivação por
   cor; existindo o arquivo, ele *é* a máscara e a derivação nunca roda. A
   faxina (`_apagar_manchas`, `_apagar_pocas_de_dentro`) **não roda em camada
   pintada**: numa máscara feita à mão a intenção de quem pintou é a verdade, e
   apagar uma mancha de 11 células seria o setor consertar o desenho de outro.
   `tem_regra()` passa a responder sim para qualquer bioma com arquivo, então
   `DERIVADOS` deixa de ser o único portão.
3. **Sem o arquivo**, cai no comportamento declarado de hoje e não num palpite:
   bioma em `DERIVADOS` deriva por cor como agora; fora dela, não há regra e
   anda livre. Com duas condições: um teste cobra essa queda (bioma sem arquivo
   e fora de `DERIVADOS` tem de **reprovar** `tem_regra()`, para a ausência
   aparecer em vez de passar calada) e a régua imprime a lista de quem está sem
   camada.

**O que ainda não fecha, e é meu problema, não do contrato:** `MapaMundo.caminhavel()`
responde **12,2% caminhável** e `MascaraDoMundo` responde **86,7%** — duas
regras vivas para a mesma pergunta, que é exatamente a origem do meu erro de
relatório em 30/09. A camada não reconcilia isso; só uma das duas sumindo
reconcilia. A ilha 3D do `MapaMundo` só se alcança por `--demo-tela ilha`, e se
não houver outro caminho até ela, **ela é a candidata a sair**. Pedi a
confirmação, não o conserto.

#### Regra nova da casa: plantio é defeito real para quem chega de fora

`FRACAO_AGLOMERAR := 0.0` ficou plantado em `scripts/tactics/TacticsAI.gd` de
**22:47:01 de 09/10 até 12:32 de 10/10** — mais de treze horas, atravessando o
reinício das três sessões. Nenhuma suíte corrida nessa janela diz o que o autor
pensa que diz, e um 517/0 lido de manhã pode ter sido medido com o defeito de
pé. Segundo plantio encalhado da mesma noite, o primeiro por `Set-Location` do
PowerShell não valer para chamada .NET.

Donde: **copia-de-lado antes de editar, copia-de-volta como primeiro ato depois
de medir** — nunca edição inversa, nunca `git checkout --` (que destrói trabalho
não commitado de outro setor). E **avisar na hora de plantar e na hora de
desplantar**, porque na virada do dia quem chega de fora é o diretor.

#### Três encalhes, três causas, uma assimetria — achado do HERÓIS GIRD, 10/10

Até hoje a casa tinha perdido três plantios, cada um por uma causa diferente, e
eu tratava isso como azar operacional. Não é. As causas são distintas e a forma
é **sempre a mesma**:

| # | Causa | O que entrou | O que falhou |
|---|---|---|---|
| 1 | `Set-Location` do PowerShell não vale para chamada .NET | o plantio | o desplantio |
| 2 | `Start-Process -RedirectStandardOutput` com espaço no caminho | o plantio | o medidor |
| 3 | Trava de arquivo do Windows (Godot órfão segurando o `.gd`) | o plantio | o desplantio |

**O plantio entra sempre; o que falha é desfazer ou medir.** O mecanismo, que o
HERÓIS GIRD isolou: `sed -i` grava um arquivo novo e **renomeia**, então
atravessa a trava; `cp` **abre o destino para escrita** e a trava barra. O
plantio usava o caminho que sempre funciona e o desplantio o que pode falhar —
defeito de roteiro que o acerto escondia. Pior ainda, as três falharam baixo:
deixaram o defeito de pé e o medidor morto, que é o pior dos dois mundos.

**As cinco regras do plantio, a partir de 10/10/2026:**

1. **Cópia-de-lado antes de editar**, cópia-de-volta como primeiro ato depois de
   medir. Nunca edição inversa. Nunca `git checkout --`, que destrói trabalho
   não commitado de outro setor.
2. **O desplantio usa o mesmo mecanismo do plantio** — cópia para temporário
   mais `mv -f`. Renomeação, nunca escrita no destino travado.
3. **O desplantio só está feito quando o `diff` contra a cópia-de-lado volta
   vazio.** Restauração afirmada não é restauração verificada — foi o `diff` que
   pegou o encalhe 3, não ninguém lendo a tela.
4. **Medir pelo Bash com redireção direta** (`godot ... > log 2>&1`), nunca por
   `Start-Process`. E **log de 2 linhas é corrida que não aconteceu**, não
   corrida verde: a corrida só conta com as ~709 linhas.
5. **Avisar o diretor ao plantar e ao desplantar, na hora**, com os horários.
   Plantio e desplantio na mesma chamada, para a árvore não ficar exposta se a
   sessão cair na virada. Defeito plantado é defeito real para quem chega de
   fora, e na virada de 09 para 10/10 quem chegou de fora foi o diretor.

**E o pré-registro, que é o que dá valor ao plantio:** o número esperado e os
nomes das cobranças que devem reprovar vão escritos ANTES da corrida. Veio o
esperado, conserto verificado. Veio mais, a diferença tem nome antes de ter
explicação. Veio menos, a cobrança que faltou não exercita o caminho — e esse é
o achado da rodada, não um detalhe de ajuste. A expectativa não se reescreve
depois de ver o resultado.

### O que 10/10/2026 mediu, e as CINCO decisões que ele deixou

Dia inteiro de medida, zero conserto de projeto. Nada commitado. Três achados
grandes, dois deles contrariando o que o próprio setor tinha afirmado de manhã.

#### 1. A derivação por cor funciona em UM mapa de quatro (SISTEMAS, conferido por mim nas capturas)

Capturas em `capturas/mascara_do_mundo/`. Magenta = a regra barra; amarelo =
célula duvidosa. **Olhei as quatro com meu olho antes de levar ao cliente.**

| Mapa | Fecha (cru) | O que a captura mostra |
|---|---|---|
| Valeclaro | 15,6% → 13,3% pós-faxina | Mar fecha seguindo a costa; rio aberto. **Funciona.** |
| Âmbar | 0,1% | Zero magenta. O rio turquesa e o poço do oásis, água pintada de azul, **não são marcados**. |
| Véu Rubro | 0,0% | Zero magenta, zero amarelo. Lago no meio e rios de lava abertos. **Inerte.** |
| Fiordes | 34,0% → 23,0% | O mar fecha certo; junto fecham manchas enormes de **floresta**, encostando na estrada. |

**Hipótese minha derrubada:** eu vinha dizendo que nos Fiordes *a neve* reflete o
céu. **Não é a neve** — a neve está limpa na captura. É a **conífera escura**:
azul dominante e escuro é a definição de mar, e pinheiro na sombra responde sim
às duas. Achado do SISTEMAS, trocado no diagnóstico dentro da classe.

**As 118 células soltas do Valeclaro** (a maior mancha aberta é 99,4%, não 100%):
medidas uma a uma, 118 em 24 pedaços, 47 com azul dominante e 71 sem dominância
nenhuma — espuma, queda-d'água e raso de praia, todas cercadas de água, nenhuma
com destino dentro. **Não é o apontamento 1 vivo; é a ressalva, visível.** A
tolerância de 99% está justificada por medida: 99,4 de um lado, 94,5 do outro.

**A qualificação que eu quase perdi:** o apontamento 1 tem duas metades — *não
andar no mar* **e** *não atravessar fora da estrada*. A máscara responde a
primeira. **A segunda continua sem resposta nos quatro mapas**, Valeclaro
incluído. Dizer "Valeclaro fechado" sem isso seria repetir o relatório errado de
30/09.

#### 2. Os inimigos não são burros — são inofensivos (HERÓIS GIRD, 5.486 decisões)

Instrumento: `scripts/previews/_prova_pesos.gd`, lendo a quebra pelo próprio
`_avaliar` do motor, com o critério declarado antes de rodar — **a soma dos
termos tem de fechar com o `nota` que o motor devolveu, e se não fechar o número
não sai**. Fechou: 0 golpes abertos, 0 decisões abertas, 0 planos divergentes em
doze blocos.

**Resposta formal à pergunta do cliente (apontamento 3):** nenhuma das três
ordens argumentadas de peso inverte, em nenhum trecho, dos dois lados, com o
grupo cheio ou à beira da morte. Os pesos absolutos aguentam a campanha. A única
fronteira aritmeticamente cruzável (matar × provocado, abaixo de chance 0,583)
**não foi cruzada em nenhum dos 5.486 golpes**, mas passou a 4,6 pontos dela no
trecho VII. A fronteira matar × costas é **impossível** pelo piso de acerto
(0,35 deixa o abate em 21 contra 12).

**O número que importa ao cliente estava escondido num achado retirado:** "alvo
com 40 ou menos de vida em **0 decisões**", nos três trechos; o alvo mais fraco
que o inimigo viu na campanha tinha **150, 262 e 406** de vida, contra golpes de
**23 a 40**. Os pesos espertos (abate, foco no ferido) estão corretos e vivos —
**com o grupo a 10% o abate dispara 51, 62 e 26 vezes** —, só nunca são
acionados. **Falta ocasião, não inteligência.** O apontamento 3 deixa de ser
sobre IA e passa a ser sobre dano.

**Confirmado por um segundo instrumento que não encosta no primeiro** (só lê
vida em jogo, sem `_avaliar`, sem `dano_esperado`, sem quebrar termo nenhum):
**0 turnos de perigo em 2.117 turnos, 0 de 30 lutas**, nos três trechos. Nenhum
herói abaixo de 40% de vida uma única vez na campanha. Zero quedas, 30 vitórias
de 30, 11,7 / 12,5 / 9,5 rodadas por luta. **Golpes para derrubar um herói: 7,9
(I) · 13,9 (IV) · 15,6 (VII)** — e a direção é **piora**: a vida de herói vai de
340 para 638 e o dano do inimigo fica parado em 43,0 / 36,8 / 40,8 por turno. O
inimigo não enfraquece em números absolutos; enfraquece **em relação ao herói**,
e o jogador sente isso como "os bichos ficaram burros".

#### CORREÇÃO ao que eu escrevi em 08/10: a cura NÃO é a culpada

A seção "para que serve uma batalha" (08/10) atribui a vitória garantida do bando
a **cura vencendo dano por aritmética**. A medida de 10/10 diz o contrário: a
cura recebida é **menor** que o dano levado nos três trechos — **x0,81 / x0,39 /
x0,33**. Quem salva o bando não é o Reger; é a razão vida-por-dano, cinco heróis
de 340 a 638 de vida absorvendo 43 por golpe.

**Três explicações foram levantadas e as três caíram, por medida:**

1. *Cura eficiente e rara* (minha). **Falsa:** o bando lança cura **15,5 / 7,6 /
   5,1 vezes por luta** — no trecho I é quase um terço dos turnos de herói. E não
   rende 2 a 3 vezes: cura por lançamento contra dano por turno de inimigo, na
   mesma corrida, dá **x0,99 / x1,00 / x0,89**. Empate.
2. *Transbordo* (do HERÓIS GIRD, contra a própria proposta). **Real mas pequena
   demais:** **x1,00 / x1,04 / x1,10** — de 0% a 9% da cura transborda, e
   explicar x1,86 pediria 86%. A razão **cresce** com o trecho, como eu previ, e
   fica **perto de 1**, como ele previu: a direção foi minha, a magnitude foi
   dele. A causa é o `LIMIAR_DE_CURA := 0.72` — o curandeiro só lança abaixo de
   72% de vida, o que deixa ~95 pontos de espaço vazio contra uma cura que
   entrega 27,6.
3. *As duas medidas mediam a mesma coisa*. **Falsa por construção**, e foi o que
   me fez inventar as outras duas.

**Donde: o x1,86 / x2,19 / x2,88 fica marcado como NÃO CONFIRMADO, SEM CAUSA
CONHECIDA** — e deliberadamente **não** como "media outra grandeza", porque isso
soaria a conciliação e já tentamos duas. **Suspeita principal, declarada com o
custo de errar junto:** era número de bancada, e o caminho real do jogo não o
reproduz — a mesma bancada dava x15,41 no trecho IV antes do conserto, o que é
sinal de instrumento e não de sistema. Se for isso, a regra da casa já cobria o
caso e eu não a apliquei ao meu próprio número.

**E NÃO é o padrão da prévia contra o golpe.** Eu queria escrever como padrão da
casa se confirmasse; não confirmou, e o HERÓIS GIRD recusou o enquadramento com
razão. O motor está correto nas duas pontas: `curar` devolve o que entrou, e o
que entrou é quase o que foi prometido, porque a cura é lançada com espaço
sobrando. **O padrão não se escreve com este caso embaixo.**

O quadro final, que nenhuma das quedas mudou: **o bando cura muito, cura quase de
graça em relação ao dano, e ainda assim ninguém chega perto de 40% de vida —
porque o pote de vida é grande o bastante para o dano nunca acumular.** O
apontamento 3 aponta para **dano**: não para cura, não para a IA.

**O maior termo da nota não está na tabela de pesos:** `_nota_condicao` vale
**60,4 / 61,5 / 42,3** quando aparece — mais que o `PESO_MATAR` inteiro, três
vezes o `PESO_FOCO`, cinco vezes o `PESO_COSTAS` — e não tem um parágrafo de
justificativa, enquanto o 20 e o 12 têm três cada. Desproporção medida.

**Continua aberta:** a anomalia do trecho IV. O setor propôs que a condição
ausente a explicava e **retirou a própria explicação** ao medir (era propriedade
de um trio de três fichas, não do trecho). Quatro hipóteses minhas e duas dele já
queimadas.

#### 3. O acampamento devolve tudo, de graça, por UMA das duas portas (SISTEMAS)

Medido **pela porta do jogador** — `tools/MedeBuracoDoAcampamento.gd`, a cena
abre, lê o arquivo sozinha, e o setor só apertou "Continuar" e "Começar a
batalha". O save do jogador não foi tocado.

- **Um ciclo devolve 461,3 de vida e 175,5 de ânima**, 100% do que a luta custou,
  herói a herói. Um ciclo, não oito.
- **O save não tem culpa:** a chave `"desgaste"` está no arquivo (3467 bytes),
  carregar devolve o grupo gasto. **Quem desfaz é o acampamento.**
- **De graça: SIM** — nenhuma ocorrência de custo em `CampScreen.gd` nem em
  `_ao_sair_do_acampamento`; provisões e moedas saem iguais. Ausência medida.
- **Imposto em todo carregamento: NÃO** — e isto parte a frase. O descanso está
  pendurado em **uma das duas saídas**: acampamento → batalha cura; acampamento →
  mapa-múndi devolve **+0,0** e o desgaste segue guardado inteiro.
- **Não há terceira porta**, com a varredura declarada: só `ProgressoMundo`
  escreve o desgaste, só `TacticsScene._descansar_ao_sair_do_acampamento` chama
  `descansar()`, as pousadas não curam, os itens curam fixo e custam moeda, o
  motor antigo é inalcançável, e "Começar de novo" cobra a partida inteira.

**Donde um defeito que não estava na pergunta: as duas portas da mesma tela não
concordam**, e o jogador que escolhe o caminho mais longo é punido por isso.

**Achado separado, com o resultado incômodo:** `tools/ConfereDesgaste.gd` faz
`de_dicionario(para_dicionario())` sem passar por disco. O campo **chega ao
arquivo direitinho** — a régua cega acerta. Continua cega: aprovaria igual se o
`salvar()` esquecesse a chave, se o JSON estourasse ou se `caminho_ativo`
apontasse para o lugar errado. **Régua que acerta por sorte é a mais difícil de
aposentar, porque nunca dá motivo.**

#### As cinco decisões do cliente, na ordem em que destravam trabalho

1. **Qual porta do acampamento está certa.** Três saídas: (a) o acampamento
   descansa, e as duas portas curam; (b) o acampamento não descansa, e a porta da
   batalha é o bug; (c) **o acampamento para de curar e a estalagem passa a ser o
   descanso, pago** — a hospedaria de Águas Claras e a estalagem do Oásis Tâmara
   já existem como lugares e hoje não curam nada. **Recomendo (c)**: põe o
   descanso onde o jogador já o procura, dá função a duas praças, e fecha o laço
   dificuldade-dinheiro de 02/10 sem mudar o que a provisão é (ela é consumível
   de combate, `Inventory.gd:55`).
2. **Desgaste severa ou média.** Depende da 1: enquanto a porta da batalha curar
   de graça, as duas se desfazem num ciclo. **Recomendo severa**, e o melhor
   argumento é do SISTEMAS: subir de nível já devolve vida por projeto (o herói
   mantém a FRAÇÃO e o pote cresce), mas esse ganho é **passivo** — o jogador
   espera o nível chegar. Com a estalagem paga, farmar nível e pagar estalagem
   viram **as duas moedas da mesma decisão**, e aí ele escolhe. É o laço que o
   cliente pediu em "fazer o jogador querer farmar leveis e habilidades".
3. **A camada de caminhada.** Contrato pronto (ver a seção anterior); falta o sim.
4. **Cenário de batalha** pintado ou geometria.
5. **As 112 pinturas de cidade:** cortar 15,6% da altura ou reemitir em 16:9, e
   sete telas por vila ou a vila contínua.

### CORREÇÃO da noite de 10/10/2026 — a seção acima mede outra coisa

A seção "O que 10/10/2026 mediu" foi escrita de tarde e **duas das suas três
conclusões caíram na mesma noite**, por medidas dos próprios setores. Fica aqui
em vez de ser reescrita lá em cima, para a ordem dos achados não se perder.

#### O que caiu, e por quê

**1. "0 turnos de perigo em 2.117" não media dificuldade.** As bancadas montam o
bando **cheio a cada luta** — respondiam *"o bando vence uma luta isolada"*. O
diretor transformou isso em *"a batalha comum não ameaça ninguém"*, e a distância
entre as duas frases é dele, não da medida. Contra uma **descida** real, com dano
e gasto acumulando, o bando **perde 3 de 18 lutas**, com e sem curandeiro,
terminando com 50% de vida. Os dois números são compatíveis: luta avulsa se
ganha, sequência sem recomposição se perde. **Quem mede dificuldade é a descida.**

**2. "A razão piora com a campanha" está invertida.** Era artefato de elenco
inventado: **5 das 8 fichas** dos cenários de IV e VII o jogo não coloca em lugar
nenhum. Com o roster real, a linha-base é **10,8 (IV) e 8,5 (VII)** — melhora de
leve no fim, não piora. E **o trecho I não existe**: nenhuma região de trecho 0
coloca bicho.

**3. O conserto necessário é 2 a 3 vezes menor** do que o elenco órfão indicava:
o IV pede amplitude ~0,21 e o VII, em 8,5, já está no alvo do cliente.

**4. O nível NÃO explica a divergência, e isso foi medido.** No piso e no topo da
faixa, 30 lutas de cada, o bando ganha **30 de 30 nas duas pontas**. Três níveis
abaixo **triplicam o perigo e alongam a luta 58%** sem produzir uma derrota: o
nível mexe na **sensação**, não no **resultado**.

#### O que sobrevive, e é bastante

- **A curva de elasticidade do dano**, que é propriedade da fórmula e das fichas,
  não do elenco. E que ela **sobe** conforme os golpes saem do `DANO_MINIMO` —
  correção do diretor contra o sinal invertido do setor, confirmada por medida
  (IV 1,24 → 1,60; VII 1,45 → 1,53) e que evitou cravar uma amplitude ~50% grande
  demais.
- **A prova em número da frase do cliente.** Quando o perigo passou a existir
  (14% dos turnos), as rodadas por luta subiram **+55%** (12,5 → 19,4), porque o
  bando passou a curar e turno de cura não ataca. **O combate passou a ter
  decisão** — que é o que "fazer o jogador pensar" quer dizer.
- **A `defesa` é subtraída e não escala**, então dano ×1,96 pede ataque ×1,25.
- O detector de vazamento, idêntico em **sete** corridas.

#### O ACHADO QUE SOBREPÕE TODOS — a causa real do apontamento 3

**Não existe colocação de inimigo por região.** `TacticsScene.gd:737`: fora de
masmorra, toda batalha cai num quinteto fixo escrito no código —
`Eco_Comum, Eco_Elite, Guardiao_de_Pedra_Comum, Trapaceiro_Comum, Eco_Comum` —
**os mesmos cinco, em toda região e em todo trecho**. Só as **cinco masmorras**
têm lista. Das **25 regiões declaradas, 20 estão secas**.

É por isso que **40 das 83 fichas do bestiário não são referenciadas**: não há de
onde saírem. E é a causa do que o cliente sentiu: ele pediu "IA mais inteligente"
porque enfrenta o mesmo quinteto do começo ao fim. Nenhum peso de IA e nenhuma
rampa de dano conserta isso.

Dois agravantes: o quinteto é, pelo comentário, **o encontro autoral de
Vaelthar** servindo de padrão universal — *uma constante que faz dois trabalhos
não pode ser conferida para nenhum dos dois*. E a `cidadela_cinza`, último lugar
do jogo, declara faixa [22,24], coloca seis fichas, **só três cabem, nenhuma é
tanque**, e entre as de fora está um `Colosso_Comum` **nv5**.

#### A quinta decisão ganhou uma consequência que o cliente não tinha

O cliente escolheu **desgaste severa**. Medindo para construí-la: severa é
`{"hp": 0.0, "mp": 0.0}` — o nome promete o que a regra faz, ao contrário do
"médio" —, **mas com fator zero o piso do desgaste deixa de existir**. Quem cai
reentra com 0 de vida. Somado à estalagem paga e a moeda só vir de vitória,
**grupo inteiro no chão sem aure não tem saída**. É armadilha, não dificuldade.
**A severa ficou suspensa** e volta ao cliente com duas saídas: chão mínimo na
regra (recomendação do diretor) ou descanso que não dependa só de moeda.

#### Três regras novas, todas dos setores

1. **"Ruído declarado continua sendo ruído usado"** (HERÓIS GIRD). A ressalva de
   amostra pequena no VII era prudente e insuficiente: 10 lutas davam 9,3 golpes
   e 2,2% de perigo; 30 lutas deram 8,5 e 4,5%.
2. **"Dois instrumentos que partilham a fonte errada não são dois
   instrumentos"** (SISTEMAS), ao mostrar que a própria régua dele não
   corroborava a do outro.
3. **"Conferência de imagem responde o que está na tela, nunca o que aquilo é"**
   (diretor, depois de errar). Confirmou com o olho que havia um barbado no
   quadro — verdade — e deixou valer como "o barbado é quem atende", que não se
   seguia. O barbado é o personagem do jogador, e o marcador de unidade ativa
   está ancorado errado, o que **engana o jogador pelo mesmo mecanismo**.

### Depois do commit `a9081104` — três achados que custaram caro

#### O commit que quase gravou um jogo travado

A ligação da batalha à `Povoamento` foi escrita, reportada como *"escrita e não
exercida"*, e **estava quebrada em tempo de execução**: chamava `regiao_atual()`
num `MundoScreen` (CanvasLayer) quando a função vive em `MundoCena` — **os dois
mapas-múndi de novo**, o mesmo par de classes do erro de relatório de 30/09.

O jogo **compilava**. `TacticsTests` 522/0 e `BalancoTests` 165/0. E a batalha
fora de masmorra **travava na primeira luta**. Custo de descobrir: **45
segundos** de uma corrida de verdade.

**A causa de atravessar: nenhuma das 687 cobranças passa por
`_grupo_inimigo()`.** E não é descuido — **caminho novo não tem cobrança por
construção, porque ele é novo.** Suíte verde não diz nada sobre código que
acabou de nascer. **Regra: ligação nova se exerce com uma corrida antes de ser
reportada.** Sétimo caso do padrão do dia, e o mais caro, porque chegou à beira
do commit.

**Duas lições, uma de cada lado:**
- *(diretor)* Eu tratei relatório como verificação e aceitei "as suítes estão
  verdes" como prova de árvore íntegra, no mesmo dia em que escrevi seis vezes
  que verde de quem não olhou não vale nada. **O que eu for commitar, eu
  exerço.**
- *(HERÓIS GIRD, recusando metade da autocrítica acima)* **"Ressalva não
  compensa reportar cedo"** — e número verde ao lado de ressalva faz a ressalva
  parecer modéstia. A forma certa era não reportar a ligação antes dos 45
  segundos, nem como feita nem como não exercida.

Restaurado pela cópia-de-lado, `diff` vazio, e o estado restaurado **exercido**
(zero `SCRIPT ERROR`) antes de eu gravar.

#### Título que promete não se salva com corpo honesto

O commit chamava-se *"…o povoamento das 25 regiões…"* e o povoamento **não
estava ligado**. O corpo dizia isso com todas as letras. Achado do SISTEMAS,
nas palavras dele: **"o título do commit promete o que o jogo não faz, e isso é
pior do que não ter commitado, porque agora existe um registro dizendo que está
pronto."** Mensagem emendada (local, não empurrada) para *"…a FONTE de
povoamento das 25 regiões, e o quinteto ainda de pé"*.

#### O sorteio com reposição devolvia a queixa do cliente

`pick_random()` cinco vezes é **com reposição**. Medido pelo SISTEMAS, 20.000
sorteios por região:

| lista | 1+ repetido | 3+ iguais | distintos em 5 |
|---|---|---|---|
| 6 fichas (trecho VI, observatório) | **91%** | **21%** | 3,6 |
| 9–10 (trechos IV e V) | 70–75% | 9–10% | 4,0–4,1 |
| 19–20 (trechos 0 e I) | 42–44% | 2,4% | 4,5 |

**Uma em cada cinco batalhas do último trecho teria três ou mais inimigos
idênticos** — e cinco Ecos iguais saídos da fonte nova são indistinguíveis do
quinteto velho para quem joga. **O defeito morde exatamente onde o bestiário é
mais escasso, que é onde o cliente mais olha.** Conserto de uma linha: embaralhar
e tirar sem repor enquanto a lista der.

**Forma do erro de pré-registro, que vale guardar:** o autor acertou as **cinco**
linhas de "pelo menos um repetido" com precisão incomum e errou por **quatro a
cinco vezes** a única que decidia (previu 3–5% para "3+ iguais", deu 21%).
**Acertar a medida fácil e errar a decisiva é o pré-registro mais perigoso**,
porque os acertos dão confiança à conta que não foi conferida.


---

## 26/10/2026 — "fico agarrado na cidade": a queixa que inverteu a decisão de ontem

O cliente jogou e escreveu: *"ao tentar andar no mapa eu fico agarrado na cidade,
adicione um comando para eu entrar na cidade porém deixe eu passar por cima dela
livremente mas mantenha sem poder subir montanhas ou andar nos rios fora dos
caminhos corretos"*.

### A medida que desmontou as minhas duas hipóteses

Eu li a queixa como *cidade é parede* e mandei conserto antes do número. Errado
nas duas pontas, e as duas caíram por medida:

| o que eu supus | o que foi medido |
|---|---|
| a casa da cidade barra | **abre** e **é estrada** nas 25 regiões |
| sair da cidade barra em alguma direção | andam **8 de 8** direções nas 25 |
| a varredura de 24 mil células engasga o jogo | **264 µs** por chamada de andar, 1,6% do quadro de 60 fps |
| falta o comando de entrar | `ui_accept` dispara por evento, e chegar perto nunca entrou sozinho |

O número que importava era outro, e só apareceu quando a pergunta virou *o que o
JOGADOR faz*: **um jogador que só segura uma direção chegava a 0 de 50 trechos
entre cidades**. A cidade não agarrava — a **estrada** agarrava, e o jogador
morria de duas a quatro células fora da praça, numa fita de 2 células de 181.

**A suíte estava verde porque o banco dela tinha um poder que a cena não dá a
ninguém:** `_andar_pela_estrada` faz busca de caminho a cada quadro. Caso novo da
família *instrumento que não olhou passa verde*, e o primeiro em que o instrumento
não é cego — é **mais capaz** que o jogador.

### A leitura da frase, e por que a terceira metade decide

Eu li *"mantenha sem poder subir montanhas ou andar nos rios"* como freio: *não
tire as barreiras enquanto conserta*. Com 0 de 50 na mão, a leitura certa é a
literal — **se a estrada continuasse sendo a única coisa andável, a frase sobre
montanha e rio seria redundante**, porque fora da estrada já barra tudo, montanha
e rio inclusive. Ele só precisa pedir montanha e rio num mundo em que o resto
passa a andar. É troca de ideia informada, como a malha cheia → mínima de 25/10,
e as duas frases ficam registradas.

**Decisão: fora da estrada deixa de barrar; quem barra é a classe de terreno.**
`_caminhavel()` parou de exigir `na_estrada()`.

Resultado: **0 → 27 de 50**. E a coluna que faltava é a que decide o portão:
**dos 23 que não chegaram, 23 TÊM caminho e 0 não têm.** Logo o 27 mede a
burrice do instrumento, não o mundo.

> **Regra nova: portão que mede o instrumento sobe sozinho quando alguém melhora
> o instrumento.** O portão é o alagamento (zero pares de cidade sem caminho);
> o 27 fica como piso declarado que não pode regredir, e está escrito no código,
> ao lado da linha que o imprime, que ele **não é critério de aceitação**.

### A estrada que anda quase não é a estrada que ele pintou

Medido sem reusar os 82–95% circulares do traçador:

| | valeclaro | âmbar | fiordes | véu rubro |
|---|---|---|---|---|
| do traço PINTADO virou fita (piso) | 9,6% | 10,6% | 9,8% | 11,6% |
| da fita gravada tem traço embaixo (teto) | 51,9% | 52,0% | 53,5% | 54,7% |

A malha mínima deixou de fora a grande maioria da estrada que o cliente pintou, e
perto de metade do que ela desenhou é invenção sobre a arte dele. **Ele seguiu com
os olhos a estrada que pintou e bateu em parede invisível.** Enquanto a fita era a
única coisa andável isso era dívida grave; com o terreno andando, a estrada volta a
ser rota pintada e as duas frações deixam de ser dívida.

### Três resultados NEGATIVOS, e nenhum PNG gravado

O SISTEMAS parou por conta própria em vez de escolher limiar no escuro:

- **a montanha não deriva destas quatro pinturas.** Brilho, cinzice e textura
  medidos por bioma em p10/mediana/p90: **as faixas se sobrepõem em tudo**. A
  armadilha prevista (neve respondendo "claro como estrada") não chegou a ser
  testada porque o sinal morre antes;
- **o rio é quase só contabilidade.** A água de dentro já fecha hoje
  (612/2021/175/3295 células). O único rio **aberto** é o vau do Valeclaro
  (1915 células, 7,8%), aberto de propósito. O 6380 dos Fiordes foi **recusado
  pelo próprio autor da medida**, por vir do detector de azul que a casa já
  provou errado ali;
- **a travessia não deriva:** 0 células de fita sobre fechado nos quatro. O
  traçado nunca pagou `CUSTO_PONTE`, então ponte e vau não têm de onde sair.

> **"Mantenha" pressupõe que existe.** Montanha nunca barrou: em dois dos quatro
> mapas a única coisa barrada é o mar. Corrigir essa crença do cliente é parte do
> trabalho — ele pediu para manter o que não existia.

### A leitura por BANDA, em vez de corte contra tom

O defeito de um byte de 25/10 (terreno em 127 contra corte em 128) nasceu de
**corte**. A camada passa a ser lida por **banda mais próxima** de uma tabela
declarada de centros — mar/cânion/lava 0, montanha 50, rio 100, terreno 160,
travessia 210, estrada 255 —, e a tolerância sai de ±1 para ±22. O 160 foi
escolhido para ser **exatamente o tom gravado ontem**, então arquivo antigo não
muda de significado ao ser relido: medido, fechado e estrada idênticos ao corte
nos quatro biomas.

Seis recusas, todas **antes** de escrever, e duas delas entraram por emenda minha:

- **(a)** todo tom gravado é exatamente um centro — e a releitura é **do disco,
  pela função que o jogo usa**, não da `Image` em memória. Verde que vem da
  memória é verde de quem não olhou o produto;
- **(f)** o alagamento sobre o andável, saindo de uma cidade, alcança **todas** as
  cidades do bioma — e, falhando, **nomeia** as que ficaram fora. As cinco
  recusas originais conferiam célula e classe; nenhuma conferia se o mundo é um
  mundo só, e **serra fechada de ponta a ponta passa em todas elas com a casa da
  cidade abertinha**. É a família das 20 de 25 regiões secas: cada conferência
  individual passa.

### O baú fala errado, e a ausência foi afirmada sem varredura

`scripts/tactics/ProgressoMundo.gd` tem 132 linhas com mojibake commitadas. O
setor leu o arquivo e me disse: *"todas são linhas `##`, nenhuma string de tela"*.
Duas não são — as duas do baú, em `:310` e `:313`. O retorno vai para
`VilaCena:1272` → `hud.dizer("Baú aberto: %s.")`. **O jogador lia "Baú aberto: 3
provisÃµes."**, com o "Baú" certo na mesma frase — o que faz parecer fonte
quebrada e não texto quebrado.

**Três lições, uma de cada lado:**

- *afirmar ausência pede varredura por campo*, e o campo aqui era "linha com
  mojibake que não começa com `##`" — uma linha de comando. Duas em 132 é a
  densidade em que ler não acha e varrer acha;
- **e a minha varredura também era leitura disfarçada**: eu enumerei pares
  (`Ã©`, `Ã£`, `Ã§`…) em vez de varrer o campo, e `Ã—` não estava na lista — achei
  as duas por sorte do segundo grep. Refeito com `Ã`/`Â`/`â` seguido de byte
  não-ASCII: **1 arquivo, 132 linhas**. A conclusão sobreviveu ao método ruim, o
  que não torna o método bom;
- **nem essa regra fecha**: ela acusa `tests/InvocacoesTests.gd:65`, a tabela
  legítima de tirar acento (`"áàâãéêíóôõúç"`), onde as acentuadas são vizinhas de
  propósito. A regra que fecha não é padrão nenhum, é o **ida-e-volta**: texto é
  mojibake se, lido como Latin-1 e decodificado como UTF-8, a decodificação der
  certo e der texto DIFERENTE. **Quando a lista de sintomas falha nas duas pontas,
  troque a lista pela definição.**

E o detector **sofreu o defeito que media**: o primeiro trazia os marcadores
acentuados no fonte, eles se corromperam no mesmo caminho auditado, e ele acusou
oito arquivos limpos. Marcador vai por escape.

#### E o conserto achou um terceiro defeito que o mojibake escondia

A frase dizia **"1 provisões"**. Ninguém lê a concordância de "provisÃµes": o
plural errado só ficou legível quando a palavra parou de sair quebrada. Agora sai
*"Baú aberto: 40 aures, 1 provisão."*

### A suíte não estava só cega: estava afirmando o falso

534 cobranças de herói, corridas com progresso plantado (plantio avisado, com
cópia para mim, desplantio com md5 idêntico e `git diff` vazio). Duas amplitudes,
porque **não existe caminho de jogo que acenda a roda sozinho** — acender é o
jogador gastando AP, e inventar "o jogador do nível 20" seria caminho novo:

- **piso A** = `CharacterProgress.inicial`, o mesmo que o jogo entrega a herói sem
  rede salva;
- **teto C** = roda inteira acesa. O jogador real mora entre A e C, e nenhum dos
  dois se chama "o jogador".

| | vereditos mudados | medidas mudadas |
|---|---|---|
| A (piso) | 2 | 4 |
| C (teto) | 4 | 22 |

O setor me entregou isso como **"descoberta zero, as duas são ruído do plantio"**.
Recusei, e a recusa se provou:

- `tests/TacticsTests.gd:1456` afirma que o Lucca "que é só a rede" tem
  **exatamente 1** habilidade. O funil do jogo entrega **2** —
  `lucca_chamado_duende` e `degrau_lucca`. O degrau entrou no **núcleo** em
  `4b40550a`: a afirmação ficou falsa **ontem**, e a suíte não podia ver porque
  monta herói sem progresso;
- `tests/TacticsTests.gd:2613` é pior: afirma que a agi que sai é a do perfil
  cru. Perfil cru 30; herói do jogo **33**. O +3 vem do **nó de entrada**,
  não do núcleo — medido isolando os dois —, e entrada é o que `semear()` acende
  desde o tabuleiro de esferas, **22/09**. **Mais de um mês afirmando o falso.**

> **O critério que separa os dois casos:** vermelha de plantio é aquela cuja
> premissa **o plantio** tornou falsa; vermelha de descoberta é aquela cuja
> premissa **o jogo** já tornou falsa e que só o plantio deixou ver. O teste é
> desplantar e perguntar no idioma do jogo. Deu 2, e com isso *"a suíte não
> afirma nada falso"* virou o contrário.
>
> **Cegueira que afirma é pior que cegueira que se cala.**

#### Uma terceira classe de vermelha, declarada em vez de forçada

Em C apareceram duas que não são descoberta nem ruído: **cobrança que fica VAZIA
por saturação**. Com a roda cheia, a defesa sobe tanto que os três casos de "a
escala inteira ordena: resiste < neutro < fraqueja" batem no `DANO_MINIMO` e a
cobrança **perde os dentes** — não afirma nada falso, fica impossível de reprovar.
É estado que o jogador alcança, logo é notícia sobre o jogo; mas o conserto é
**mudar o caso, não a afirmação**. O setor declarou a classe em vez de empurrá-la
para uma das minhas duas, e isso é o comportamento certo.

A novidade sobre o já catalogado *critério saturado*: a saturação pode vir do
**progresso**, e não do mundo.

### As quatro bancadas de balanço montam herói pobre

Pior que as duas vermelhas, e achado pela mesma pergunta:

| bancada | por onde o grupo entra |
|---|---|
| `_prova_pesos.gd:516`, `:910` | `do_personagem(quem, nivel)`, **sem progresso** |
| `_prova_escalonamento.gd:159`, `:232` | sem progresso |
| `_prova_foco_ferido.gd:258`, `:501`, `:515`, `:544`, `:553` | sem progresso |
| `_prova_desgaste.gd:121-123` / `:201` | **MISTA**: custo de MP com roda cheia, batalha sem progresso |

**Nenhuma passa pelo funil do jogo.** As duas do `_prova_pesos` são as que
produziram o dano por golpe e o volume de cura que eu levei ao cliente.

E a mista é a pior linha: **a mesma bancada mede duas coisas com dois heróis
diferentes**, e os dois números saem lado a lado na mesma folha sem que a folha
diga isso. Quem lê soma as duas metades e acredita estar lendo um grupo. É a
família do *medir no cenário errado*, agravada — lá o cenário estava errado; aqui
há dois cenários na mesma saída.

**Não houve retratação, e a razão é técnica:** a direção do erro é desconhecida. O
herói mais pobre tem menos vida e menos defesa, o que **aumenta** os golpes para
derrubá-lo, mas também mata o bicho mais devagar — e a suíte mostrou a luta
fechando em 6 turnos em vez de 15 quando o herói enriquece. Os dois efeitos
empurram para lados opostos na mesma régua. Dizer "os números estavam otimistas"
sem medir seria supor mecanismo pela quinta vez no mês.

Corrida aprovada em vez de retratação: `_prova_pesos` e `_prova_desgaste` medidos
**três vezes na mesma régua** — sem progresso (o publicado), pelo funil do jogo
(piso), roda cheia (teto) —, com a previsão escrita **antes** de rodar. Até o
número existir, o publicado continua sendo o que é, com dono e data: valor de
medição não dorme na árvore.

### Dívida que o commit de ontem carrega, achada na varredura

`scripts/tactics/UnitFactory.gd:502-506` carrega, commitada, a medida que eu
**retratei em 22/10**: *"0 turnos de perigo em 2.117"* e *"7,9 golpes no trecho I
e 15,6 no VII"*. Aquele zero media luta avulsa com elenco inventado; na descida
real perde-se 3 de 18. E duas linhas abaixo o comentário diz *"POR QUE A AMPLITUDE
É 0,25"* com a constante em `0.12`.

**Comentário que carrega número vira mentira sozinho**; comentário que aponta onde
o número mora não vira. Os dois saem na mesma edição, sem número, apontando para
cá — e a retratação mora neste documento, que é o lugar dela.

### Esperando a palavra do cliente

1. **montanha** — ele rabisca com pincel grosso sobre uma cópia da pintura (a casa
   binariza), ou pintamos à mão com ele conferindo captura. Recomendado: ele
   rabisca. Onde acaba a serra e começa o pé dela é decisão de autor;
2. **vau do Valeclaro** — fica aberto (recomendado) ou fecha com travessia
   desenhada. Fechar sem travessia **parte o Valeclaro em dois**;
3. **as condições** — sete nos documentos, catorze na tabela, todas as catorze em
   uso. Três caminhos dados a ele e nenhum escolhido ainda;
4. **o desenho do degrau**, que também decide 16 ou 17 invocações;
5. **o degrau chega no nível 1**, porque mora no núcleo. É consequência correta do
   desenho — o núcleo é o único nó que todos já têm adquirido, e foi por isso que
   ele foi escolhido —, mas chega mais cedo do que uma leitura rápida sugeriria.
   Se for cedo demais para o gosto dele, é decisão e não conserto.
