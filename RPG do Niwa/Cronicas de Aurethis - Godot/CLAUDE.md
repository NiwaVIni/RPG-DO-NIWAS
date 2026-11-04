# CLAUDE.md — memória do projeto

**Nova entrega de arte (23/09/2026):** leia [Corrida dos 16 heróis](00-Coordenacao/Entrega-Corrida-16-Herois-20260923.md). As folhas aprovadas estão em `art/herois_movimento_aprovacao/09-22/` e aguardam recorte, ligação ao motor e teste da ANIMAÇÕES.

**Porto das Velas — testado (15/09/2026):** a cena `scenes/previews/PortoContinuo.tscn` reproduz a referência do Codex (7 destinos, efeitos) com os 16 heróis e os 20 moradores; os 8 cenários de [CLAUDE_PORTO_DAS_VELAS_TESTES.md](CLAUDE_PORTO_DAS_VELAS_TESTES.md) passaram (`tests/porto_continuo_test.gd` 79/0, GIFs em `capturas/porto/`). Resultado por cenário em [Entrega-Porto-das-Velas](00-Coordenacao/Entrega-Porto-das-Velas.md). Escala (adulto da altura da porta da Casa) mantida por decisão do cliente em 15/09/2026.

**Novo herói integrado (13/09/2026):** Mirim, Alquimista, substituiu o Vicent e o elenco voltou a 16 — ver ADR-018. Leia [CLAUDE_MIRIM_ALQUIMISTA.md](CLAUDE_MIRIM_ALQUIMISTA.md). As seis folhas de `art/herois_movimento_aprovacao/02-mirim/` estão recortadas por `tools/recorta_mirim.py` em `art/importado/mirim_alquimista_*` e ligadas em `ArteImportada.FOLHA_COMPLETA`; cadastro, roda, save e testes feitos. Alan aprovado visualmente pelo usuário; recorte e integração dele ainda não pedidos.

**Entrega de invocações do Lucca (13/09/2026):** leia [CLAUDE_INVOCACOES_LUCCA.md](CLAUDE_INVOCACOES_LUCCA.md). As 16 folhas estão em `art/invocacoes_generated/originais/`. Regra explícita do usuário: invocação entra no campo, executa uma habilidade, sai e então encerra o turno do Lucca. Integração pendente.

Contexto que uma nova sessão precisa para não pedir tudo de novo. Leia isto,
depois [STATUS.md](STATUS.md), depois as **Pendências A a H** em
[Registro de Decisões](00-Coordenacao/Registro-de-Decisoes.md).

**As decisões abaixo estão fechadas. Não altere nem questione nenhuma sem
confirmação explícita do cliente.**

---

## Visão geral

**Crônicas de Aurethis** — RPG tático por turnos com batalha em grade, inspirado
em **Arc the Lad III (PS1)**. Visual retrô: personagens 2D em billboard sobre
cenário 3D low-poly de aparência PS1, montado por código. **Sprites autorais —
nada copiado do original.**

---

## Stack técnica

| Item | Valor |
|---|---|
| Engine | **Godot 4.7.2 stable**, Forward Plus |
| Linguagem | GDScript tipado |
| Cena principal | `scenes/tactics/TacticsScene.tscn` |
| Autoload | **um só**: `BattleManager` |
| Viewport | 1920×1080, `stretch/mode=canvas_items`, `aspect=expand` |

**Pastas** (a numeração `00-` a `99-` é documentação; o resto é Godot):

```
scripts/core/         regra base de combate
scripts/tactics/      o coração tático — grade, IA, habilidades, identidades, mundo
scripts/progression/  grid de nós por herói
scripts/tactics3d/    câmera, HUD, terreno, sprites, material PSX
scripts/battle3d/ ui/ npc/ vila/ mundo/
data/characters|classes|enemies|skills/
scenes/  tests/  tools/  art/  capturas/  addons/
```

**Plugins:** `psx_style` (os shaders que o jogo usa de verdade),
`ps1_shader_mixer` (único habilitado, só editor), `psx_visuals_gd4`
(**desligado de propósito** — o `AutoApply` quebra em `Sprite3D` uma vez por
quadro). Detalhe em [Plugins-Instalados](02-Conhecimento/Plugins-Instalados.md).

---

## Convenções de código

O que não é óbvio olhando os arquivos:

- **Tabulação**; tipagem estática sempre que der.
- **Português nos nomes de coisa nova do domínio, inglês onde já existe.**
  `Condicoes` e `Identidades` convivem com `TacticalUnit` e `BattleGrid` — e
  está certo assim; renomear custa mais do que a consistência vale.
- **Comentário `##` explica o porquê, nunca o quê.** Número medido vai com a
  procedência (vídeo, simulação, captura).
- **Regra pura em `RefCounted`, dado de domínio em tabela/recurso.** Regra pura
  não importa nada de cena — é o que permite rodar tudo em `--headless`.
- Tabela que a IA edita fica em `const` no `.gd` (diff se revisa); tabela que o
  designer edita fica em `.tres`.
- **Sinal sobe, chamada desce.** Dependência entra por injeção. Nada de
  `get_node("../..")`.
- **Filho de `Container` nunca recebe `position`/`size` à mão.**
- `SurfaceTool` é o padrão para malha estática. `MultiMesh` só para repetição em
  massa — **sem culling por instância**.
- **`git add` com caminho nomeado. Nunca `-A`, nunca `.`** — duas IAs na mesma
  árvore.

**Três armadilhas que este projeto já pagou:**

1. `for k in [0.0, 1.0]` produz `k` **sem tipo** e derruba o arquivo inteiro em
   silêncio. Use `for k: float in [...]`.
2. `Dictionary.get(chave, padrao)` engole chave errada — já deixou dez inimigos
   sem habilidade nenhuma.
3. **Valor neutro parece configuração.** Um multiplicador em 1,0 pode ser
   decisão ou esquecimento; escreva qual.

Detalhe: [GDScript-Convenções](02-Conhecimento/GDScript-Convencoes.md).

---

## Decisões de design já fechadas

### Os 16 heróis

| # | Nome | Categoria | Especialidade |
|---|---|---|---|
| 1 | Alan | DPS Ranged | Machinista |
| 2 | Bill | Healer | Sage — proteção, pouca cura |
| 3 | Bradesko | DPS Mágico | Aritmético |
| 4 | Gabideus | Tank | Marauder — tank de retaliação |
| 5 | Juka | DPS Ranged | Ranger |
| 6 | Kobbin | DPS Ranged | Orador |
| 7 | Léo | Tank | Paladino — tank muralha |
| 8 | Lu | DPS Físico | Ladino |
| 9 | Lucca | DPS Mágico | Invocador |
| 10 | MV | DPS Físico | Cavaleiro Sagrado |
| 11 | Niwa | DPS Físico | Samurai |
| 12 | Reger | Healer | White Mage — cura massiva |
| 13 | Ronin | DPS Físico | Lancer |
| 14 | Thauan | Healer | Bardo — só buffs e debuffs |
| 15 | Tico | DPS Físico | Monge |
| 16 | Mirim | Alquimista | Alquimista — itens e arremesso, **não cura** (ADR-018, na vaga do Vicent; categoria própria, decisão do cliente em 14/09) |

- **Arma, adereço, assinatura e traço são únicos por herói.** Há teste que cobra.
- **Nomes existentes ficam como estão.** `Hanz` e `Mirin` são nomes antigos e
  não voltam. Cuidado: **Mirim** (com M, o Alquimista de 13/09/2026) é outra
  pessoa e é nome vivo.
- No código a tabela viva é `NodeCatalog.CLASSE_DO_GRID` + `CATEGORIA_DO_GRID`,
  que bate com esta. `data/characters/*.tres` **não bate** — ver Pendência C.

### Sistema de habilidades

- Grid de progressão **individual por herói**, estilo Sphere Grid / License Board.
- **Não existe sistema de builds.** Cada herói tem identidade fixa dentro da sua
  categoria.
- Tipos de nó: atributo (permanente), ativa, passiva e **nó marco**.
- **A curva de atributos é da PESSOA** (ADR-013): `Identidades.PERFIL` tem um
  perfil por herói, derivado da especialidade. Nada que o jogador escolha muda
  a curva de alguém.
- **Os elementos saíram do jogo** (ADR-015). Ninguém tem resistência elemental,
  nem herói nem monstro. A máquina continua de pé e testada, sem ser alimentada:
  a única exceção que o cliente manteve são **as invocações do Lucca**.
- Progressão majoritariamente linear, **25 a 35 nós por herói** (hoje: 32 em anéis).
- É um **grafo com pré-requisitos**; o tabuleiro é só camada de UI.
- Toda habilidade diz `ATIVA` ou `PASSIVA` e explica o efeito para quem nunca
  jogou. O recurso mágico chama-se **Ânima** — nunca "MP" na tela.

### Sistema de batalha

- **O grid e o layout de batalha NÃO se alteram.** Foram medidos no vídeo.
- **A câmera não gira** (ADR-011). Quina única, grade retilínea na tela. Quem
  vira é o personagem, pelo `facing`. Nenhum caminho de jogo escreve no ângulo —
  nem tecla, nem enquadramento de golpe, nem animação ociosa.
- Troca de personagem no meio da batalha: manter a lógica como está, com **uma
  única mudança — quem entra em campo NÃO perde o turno**.
- A troca não cura, não limpa recarga e não reconfigura a árvore em campo.
- **Nomes dos personagens já existentes: manter.**

### Estilo visual

- **Referência única: Arc the Lad III (PS1).** Não usar mais Final Fantasy
  Resonance nem The Adventures of Elliot.
- Proporção SD/chibi (2–2,5 cabeças, 105–115 px em pé), sombreamento chapado
  (cel-shading simples), contorno consistente. **A arma não define a escala do
  corpo.**
- Canvas **128×160 px** por pose; 9 estados ativos, até 13 nas folhas expandidas,
  em 3 vistas.
- **Sprites autorais** — replicar a linguagem visual, **nunca** copiar assets.
- **Todo sprite novo segue o mesmo canvas, paleta, contorno e sombreamento dos
  que já existem.**
- Arte importada se pole e integra; **não** virar modelo 3D moderno.

### Mapa-múndi

- **4 biomas:** Floresta, Deserto, Planície e Montanha Nevada.
- Cada bioma com silhueta de terreno distinta, reconhecível de longe.
- Bloqueios visuais de passagem entre biomas (ponte quebrada, portão, barreira
  de gelo). **A lógica de desbloqueio é definida pelo cliente, não pela IA.**
- Destino bloqueado continua visível na interface, com o motivo.

### Nomes de classe

Devem ser **originais**, do universo do jogo — sem nomes de classe de Final
Fantasy ou de outros JRPGs conhecidos. **Esta regra hoje contradiz a tabela dos
16 acima** (que usa Sage, Ranger, White Mage, Dark Knight, Lancer…) — ver
Pendência E.

---

## Status atual

### Implementado em código

- Godot 4.7.2 jogável de ponta a ponta: acampamento → mapa-múndi → campo/vila →
  batalha. ~49.800 linhas em 120 arquivos `.gd`.
- **Combate tático completo:** grade, alcance, terreno, 7 elementos, 14 condições
  temporárias, recarga, ordem de turno, IA, animações.
  <!-- Eram "7 condições" até 29/10/2026, e a tabela tinha catorze desde antes
  disso. Uma cobrança do `TacticsTests` ficou VERMELHA semanas perguntando qual
  dos dois estava velho, porque ancorar em catorze "porque é o que tem" seria a
  tabela escrevendo o próprio gabarito. O cliente decidiu em 29/10: o documento
  estava velho. As catorze são veneno, queimadura, bênção, guarda, fragilidade,
  foco, lentidão, cegueira, silêncio, pés de gelo, proteção, barreira, reflexo e
  pressa. -->
- **16 heróis** carregados por `Identidades.gd` e `UnitFactory.gd`, com arte
  importada, recorte, folhas de contato e ferramentas de conferência.
- **Grids pessoais** ligados ao `ProgressionGraph`, com 32 nós em anéis e formato
  próprio por herói. A tela da árvore chega à ficha.
- **Mapa-múndi:** **25 regiões** em **4 macrobiomas**, 20 campos, 28 rotas,
  provisões e meios de travessia. (Eram 12 regiões num mapa só até 09/2026.)
- **Vila:** ruas, fachadas, interiores mobiliados com paleta medida no vídeo,
  porta que abre, **16 vilas, 38 interiores, 5 masmorras e 102 moradores**,
  sistema de diálogo.
- **Bestiário:** **83 fichas** em famílias, com balanço medido.
- **Tela de opções** (resolução, tela cheia, três volumes, onze teclas
  remapeáveis), menu de pausa e executável assinado — 29/10/2026.
- **7 suítes de teste** e ferramentas de captura (eram 8 até 03/11/2026, quando a
  `Tests` saiu com o sistema de batalha morto que ela cobrava). Medido em 29/10/2026:
  **1.986 passaram, 4 falharam** — as quatro nomeadas e classificadas em
  `01-Planejamento/Falta-Para-o-Beta.md`.
  <!-- Esta linha dizia "5 suítes ... 1237 passaram, 0 falharam", medido em
  11/09/2026, e ficou sete semanas assim. É o arquivo que toda sessão lê antes
  de qualquer coisa, então é a frase velha de maior alcance do projeto: quem
  obedecesse rodaria cinco de oito e chamaria de verde. Conte com
  `ls tests/*.tscn` em vez de confiar neste número. -->

### Ainda é conceito, documento ou parcialmente integrado

### NPCs autorais importados em 12/09/2026

Foi colocado um primeiro pacote de 20 NPCs autorais em `art/npcs_generated/` (folhas completas) e em `art/importado/` (240 células 128×160 com alpha, 12 por NPC). O detalhamento dos IDs, a ordem das poses e o manifesto estão em `art/npcs_generated/AVISO_CLAUDE.md` e `cells-manifest.json`. A arte está pronta para revisão visual no Godot; os moradores ainda usam `SpriteFactory` até o mapeamento de arquétipos ser feito.

**Confirmação para Claude:** os sprites foram enviados e estão disponíveis no projeto. Consulte também `CLAUDE_NPCS_ENVIADOS.md`.

**NPC de história — Rossi:** as folhas atuais em `art/npcs_historia/` são `rossi-folha-v2.png` (caminhada, 8 quadros × 4 direções) e `rossi-parado-conversa-v2.png` (repouso e gestos, 4 quadros de cada por direção). A v2 corrige a aparência conforme a referência mais recente: pele clara e cabelo curto liso. Veja `art/npcs_historia/LEIA-ME.md`. Arte ainda não integrada às cenas/animações.

- **A arte própria do bestiário.** É o maior item em aberto. Com a câmera
  afastada, Alcateia e Cardume voltam a ser o mesmo bicho. Os 10 chefes vêm
  primeiro.
- **Efeitos de habilidade que só têm nome e descrição:** invocação, algumas
  condições além das 7, reflexo, alteração de ordem de turno, efeitos
  persistentes.
- **Os 4 macrobiomas** não existem como camada — hoje há 12 regiões e 4 meios de
  travessia.
- **O ciclo de campanha** não está inteiramente fechado com todas as telas
  alcançáveis.
- **A história:** arco da campanha, antagonistas e papel dos 10 chefes —
  `[A DEFINIR]`.

### Onde o código contradiz as decisões acima

Encontradas em 11/09/2026, **registradas e não alteradas**. Detalhe e o trabalho
de cada uma em [Registro de Decisões](00-Coordenacao/Registro-de-Decisoes.md).

| | O que diverge | Estado |
|---|---|---|
| ~~B~~ | o sistema de builds decidia a curva de todo o elenco | resolvida 11/09 (ADR-013); slots, build e trilha saíram do jogo em 13/09 (ADR-004) |
| ~~G~~ | o kit do Bill era o Sage de Final Fantasy XIV | resolvida pelo Codex (ver STATUS.md) |
| **D** | Os 4 macrobiomas pedidos não têm camada no código. | **com o Codex** |
| ~~A~~ | a troca custava o turno | resolvida 11/09 |
| ~~C~~ | as fichas `.tres` diziam as classes antigas | resolvida 11/09 |
| ~~E~~ | nomes originais × tabela dos 16 | resolvida: a tabela manda (ADR-012) |
| ~~F~~ | `Bradesco` × `Bradesko` | resolvida: arquivo com K, ids com C (saves) |
| ~~H~~ | Ronin com espada na ficha e lança no desenho | resolvida 11/09 |

**Builds fora do jogo (13/09/2026):** cada herói tem uma rede só
(`PartyLoadout.progresso_de`, save versão 8), e a tela antes da batalha mostra só
quem vai. Não reintroduzir slot, build ou trilha sem pedido explícito.

---

## Pendências / próximos passos

Aguardando o cliente — nada disso é decisão de IA:

1. ~~**Pendência B**~~ — resolvida: os perfis vieram pela ADR-013 e as builds
   saíram em 13/09/2026.

Trabalho liberado, em ordem:

2. **Arte própria do bestiário**, os 10 chefes primeiro.
3. **Implementar e testar os efeitos** que hoje só têm nome, priorizando os que
   mudam a estratégia de verdade.
4. **Terminar o polimento** da arte importada dos 16 — polir, não refazer.
5. **Consolidar os 4 macrobiomas** (depende de D) e marcar as vilas nas 12
   regiões.
6. **Fechar o ciclo de campanha** com todas as telas alcançáveis.
7. **Manter as suítes verdes** e produzir captura para toda mudança de layout,
   sprite, grid ou cenário.

---

## Como se entrega neste projeto

1. `godot --path . --headless --import` sem erro de script novo.
2. **As 7 suítes verdes, rodadas por CENA** (`res://tests/<X>.tscn`). Rodar por
   `--script` no `.gd` não executa suíte nenhuma e devolve SILÊNCIO, que é
   indistinguível de verde. As sete: `TacticsTests`, `ProgressionTests`,
   `BalancoTests`, `CenariosTests`, `AnimacoesTests`, `InvocacoesTests`,
   `OpcoesTests`.

   Eram oito até 03/11/2026. A `Tests` saiu junto com o sistema de batalha morto
   que ela cobrava — e **a marca CAIU de propósito**, de 2.013 para 1.976. Total
   que cai é normalmente a assinatura de arquivo que não compila; quando cai por
   decisão, o motivo vai escrito na marca, senão o próximo fechamento lê o alarme
   como defeito.
3. **Prova visual ou numérica.** Afirmar sem mostrar não conta como entrega.
4. **Teste conferido por reversão** — desfaz o conserto e vê reprovar. Teste que
   passa antes e depois não testa nada.
5. **Bancada se lê pelo LOG, nunca pelo código de saída.** As bancadas de
   `scripts/previews/` e `tools/` chamam `quit()` na última linha. Erro de
   execução no meio não faz o processo sair com erro: ele **pendura**, porque o
   `quit()` ficou depois da linha que estourou — e um processo pendurado que
   alguém mata por fora devolve **saída 0**. Medido em 30/10/2026: um censo que
   morreu no primeiro bicho, com log de dez linhas terminando em `SCRIPT ERROR`,
   reportou saída 0 ao ser morto. Confira a ÚLTIMA LINHA do log e o número que
   você foi buscar; a ausência dele é a prova, não o código de saída.

6. **A expectativa tem de TOCAR O DADO**, e há **duas** famílias de não tocar.
   Todas as instâncias abaixo foram medidas em 30/10/2026, uma em cada suíte e uma
   de cada autor.

   **(a) A expectativa não lê o dado.** A cobrança do ícone conferia
   `contains(".ico")` — que aceita qualquer caminho — e depois `file_exists` de um
   **literal escrito no teste**, nunca o caminho que o `.cfg` declara. Não tem
   relação com o sujeito existir: ela simplesmente julga outra coisa. Conserto:
   **ler o valor declarado**.

   **(b) O sujeito sai da população e o verde fica mais fácil.** A cobrança não
   reprova — ela **perde o que media**, com o placar igual. É a mesma doença em
   três escalas:
   - **um sujeito**: ficha de papel torto sai da lista do `_do_papel`, e a
     cobrança do rápido passa sobre **onze** em vez de doze;
   - **um arquivo**: `_ok(not get_file_as_string(X).contains(Y))` fica verde quando
     **X desaparece** — medido com sonda: arquivo ausente dá 0 caracteres e `not
     contains` devolve `true`;
   - **uma pasta**: `DirAccess.open` devolve nulo em silêncio, a lista sai vazia, e
     "nenhum violou" é verdade sobre **zero** arquivos.

   **A regra curta, que cobre o caso que ainda não aconteceu:** toda cobrança que
   **seleciona a própria população** precisa **dizer quantos selecionou**.

   **E o conserto são DUAS cobranças, não uma guarda.** "O arquivo sumiu" e "o
   texto proibido voltou" pedem consertos diferentes, então não podem sair pela
   mesma vermelha — uma linha que cobre as duas é correta e **não é acionável**.
   Mesma coisa no `.cfg`: "o caminho declarado não existe" não é "o ícone não é
   `.ico`".

   **O teste de uma cobrança suspeita, na forma operacional:** *em que estado do
   mundo esta linha ficaria VERMELHA?* Se não houver estado nenhum, ela não cobra.
   E o caso do arquivo ausente é o **limite** dessa pergunta: havia estado, só que
   era o estado em que **o sujeito não existe** — e esse é o que ninguém imagina ao
   escrever. Mesma pergunta, de outro lado: *a afirmação é verdadeira nos DOIS
   estados?* A versão antiga de `TacticsTests:1519` era verde com o arquivo real de
   152.979 bytes **e** verde com o arquivo ausente de 0 — e afirmação verdadeira
   nos dois estados é a definição de cobrança que não cobra nada. É a regra da
   classe no sufixo da mensagem, aplicada ao **predicado** em vez de ao texto.

   **E confira que a guarda mede o arquivo que você pensa:** faça a guarda
   imprimir o tamanho e confronte com uma leitura por outro caminho. Dois
   instrumentos dando o mesmo número (152.979 nos dois) é o que prova o alvo.

   E a melhor forma disso não é contar, é **nomear**: quando existe uma lista de
   exceções, ela é o **controle positivo** da varredura — aqueles arquivos *têm* de
   ser alcançados, e reprovar diz qual faltou. Piso chapado (`> 40`) passa com a
   varredura meio quebrada; alvo nomeado não.

   **Exceção que o filtro já pula é exceção MORTA** — dispensa da regra quem a
   regra nunca alcançaria, e faz a lista parecer trabalhar mais do que trabalha.
   Medido: 3 das 6 exceções da `OpcoesTests` eram assim. Não se apagam: viram
   **arame de tropeço** (cobra-se que continuem fora do alcance), e no dia em que
   uma passar a ler tecla, a linha reprova e a dispensa é decidida de novo.

**Suíte verde não prova tela certa.** Já houve onze personagens completos que não
apareciam em lugar nenhum, 16 árvores prontas e invisíveis, e uma prova de layout
que aprovava telas vazias.

**TÍTULO FALSO É DEFEITO, não estilo — e se troca sem pedir aval.** Varrer número
velho por padrão não alcança isso: título não é número. Um cabeçalho que afirma o
que a própria seção derruba **pesa mais que o parágrafo**, porque é o que
sobrevive à leitura rápida — quem lê só os títulos leva a afirmação inteira e
nenhuma das ressalvas. Medido em 30/10/2026: o item 5.1 manteve por horas o
título "a magia do meio da campanha é fraca" enquanto o corpo dele já media a
lançadora derrubando em 7,1 golpes.

**E o antigo não se apaga: fica citado num bloco de retratação, com a razão.**
Retirar um título falso sem dizer que ele existiu faz o próximo leitor achar que
ninguém se enganou. O custo de apagar não é a mentira — é a **confiança indevida**:
documento sem retratação parece ter sempre estado certo, e quem o lê passa a
confiar mais do que deveria em todo o resto dele.

**A doença não é tamanho, é DENSIDADE DE RETRATAÇÃO.** Seção corrigida três vezes
carrega três camadas de histórico vivo, e o leitor atravessa todas antes do estado
atual. O conserto é pôr o **estado atual no topo**, em uma tela, antes da
cronologia — histórico é justamente a parte que envelhece.

Medido em 30/10/2026, e a primeira versão desta regra estava escrita pela
variável errada: eu havia dito "cronologia longa", e a varredura mostrou que
tamanho não prediz nada — as duas seções maiores depois do 5.1 (159 e 100 linhas)
**já abrem pela conclusão**. O 5.1 era singular por ter acumulado **três
pré-registros e três retratações no mesmo dia**. *Varredura que acha um caso e não
acha outro igual é varredura que mediu a coisa errada.*

7. **Recusa que vem com uma RAZÃO: a razão é afirmação separada, e precisa de
   medida separada.** *(Raiz comum com a regra 9: duas afirmações apresentadas
   como uma unidade, herdando credibilidade uma da outra. Aqui o que se herda é a
   AUTORIDADE — a inferência pega emprestada a força da medida ao lado. A pergunta
   de detecção é: **a razão foi medida?**)* Em três dias, três frases caíram no projeto — todas elas
   afirmações sobre **mecanismo** escritas ao lado de uma conclusão **medida**, no
   mesmo parágrafo e no mesmo tom. Quem lê não distingue as duas, e a parte certa
   protege a errada da conferência:

   - *"a magia do meio é fraca e piora com investimento"* → a lançadora derruba em
     7,1 golpes, melhor que o físico do trecho;
   - *"nenhum caminho de jogo lê o `Escalonamento`"* → lê, em região sem colocação
     à mão; a conclusão sobre as seis colocações continuava certa;
   - *"subir o `level` levantaria a ofensa"* → falso para quatro das cinco fichas,
     porque a rampa **satura** em 16 e elas estão em 20 indo para 22.

   **"Não mexa nisso" pode estar certo e o "porque" errado** — e nos três casos o
   erro do mecanismo deixou a recusa MAIS forte, não mais fraca. Então medir a
   razão não é zelo: é o que impede a recusa de cair junto com ela quando alguém
   finalmente conferir.

8. **Verificador mecânico cobre dano de FERRAMENTA, não erro de DIGITAÇÃO.** As
   réguas destes dias (byte de controle, UTF-8 válido, controle Unicode, fim de
   linha, tamanho) pegam barra comida, codificação torta e arquivo truncado. Não
   pegam `sO` com O maiúsculo num parágrafo que o cliente lê. São **duas
   conferências** e nenhuma substitui a outra: a mecânica roda sempre, a releitura
   é obrigatória em texto que sai para fora.

9. **"X em Y" exige que X e Y varram o MESMO conjunto.** *(Raiz comum com a
   regra 7; aqui o que se herda é a POPULAÇÃO — o segundo número pega emprestado
   o recorte do primeiro. A pergunta de detecção é: **os dois números varrem o
   mesmo conjunto?**)*

   Medido em 03/11/2026: o documento dizia `scenes/battle/ (1.826 em 6)`. As duas
   metades estavam certas e de conjuntos diferentes — **1.826 é a soma dos dois
   `.gd`** (485 + 1.341) e **6 é todos os arquivos da pasta**, inclusive os dois
   `.tscn` que faltavam nas linhas e os dois `.uid` gerados pelo motor. Não
   faltaram 16 linhas: faltou o mesmo recorte nos dois lados.

   **E a forma compacta é a que esconde a mistura**, porque não sobra espaço para
   escrever o recorte. Passamos três dias achando população errada entre
   documentos, entre ferramentas e entre cobranças — e esta estava dentro de um
   parêntese de cinco palavras. **Número com população implícita não precisa de
   distância nenhuma para divergir de si mesmo.**

   Conserto: o recorte vai no **cabeçalho da tabela**, uma vez, e todos os números
   abaixo obedecem — não ao lado de cada número, onde ninguém o repete inteiro.

10. **Referência cruzada morta não dá erro em lugar nenhum** — ela faz o leitor
   inventar um lugar. Varrer as referências internas contra as seções que existem
   é parte do fecho de qualquer documento, não zelo extra. Em 03/11 apareceram
   duas num documento só, e **uma delas já estava no HEAD**: foi copiada do texto
   existente sem conferir para onde apontava, que é a forma de
   *"a linha copiada deixa a razão"* aplicada a referência em vez de a constante.

   E o `grep` de linha não acha a referência quando a frase **quebra de linha** —
   ver a nota sobre régua menor que a coisa medida, na regra 6.

**Encontrou contradição entre decisão e código? Registra e pergunta. Não escolhe
qual está certa.**

Detalhe: [Definition of Done](05-Checklists/Definition-of-Done.md).

---

## Mapa da documentação

| Procurando | Vá para |
|---|---|
| a fase atual | [STATUS.md](STATUS.md) |
| por que uma decisão é assim | [Registro de Decisões](00-Coordenacao/Registro-de-Decisoes.md) |
| os termos do jogo | [Glossário](00-Coordenacao/Glossario.md) |
| o que vai para o Codex e o que vem para cá | [Roteamento de IAs](00-Coordenacao/Roteamento-de-IAs.md) |
| como o código se organiza | [Arquitetura](01-Planejamento/Arquitetura.md) |
| o que fazer em seguida | [Backlog](01-Planejamento/Backlog.md) |
| a engine e as convenções | [02-Conhecimento/](02-Conhecimento/) |
| as regras de desenho | [Referências Visuais](02-Conhecimento/Referencias-Visuais.md) |
| a fase e o processo de um trabalho | [04-Desenvolvimento/](04-Desenvolvimento/) |
| o histórico completo | [06-Logs/](06-Logs/) |

**Ronin HD v2 (15/09/2026):** nove sprites 512x640 em art/importado/ronin_hd_v2, baseados em ronin_final_* para preservar cabelo escuro. Ler CLAUDE_RONIN_HD_TESTE.md; Diretor deve conferir poses, escala e movimentação antes de ativar no importador.


**Ronin definitivo aprovado (15/09/2026):** usar art/importado/ronin_definitivo_hd/ronin_hd_v2_0.png até _8.png como fonte oficial. A versão anterior foi preservada em art/importado_backup_ronin_antes_definitivo_20260915.

