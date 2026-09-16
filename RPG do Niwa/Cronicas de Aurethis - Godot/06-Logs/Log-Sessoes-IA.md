> **O que é este arquivo.** Era `docs/EQUIPE.md`, movido para cá em 11/09/2026.
> É o **registro cronológico das sessões de IA** — o que cada frente/divisão
> pediu, fez e mediu, passada a passada, desde 25/08/2026.
>
> As primeiras 143 linhas são as regras da equipe e o estilo de código daquela
> época. Boa parte delas continua valendo e foi promovida a documento próprio:
> [GDScript-Convenções](../02-Conhecimento/GDScript-Convencoes.md),
> [Definition of Done](../05-Checklists/Definition-of-Done.md) e
> [Registro de Decisões](../00-Coordenacao/Registro-de-Decisoes.md).
>
> **Onde este arquivo e o Registro de Decisões discordarem, o Registro manda.**
> Em especial: a regra dura nº 6 abaixo diz que as classes foram abolidas e que
> a build define a função. Isso foi **superado** pela ADR-004, que determina que
> não existe sistema de builds. Ver a Pendência B.

---

# Equipe de trabalho — divisão de frentes

Documento de referência para TODA frente que trabalha neste projeto. Leia
inteiro antes de tocar em qualquer arquivo.

## Cabeça do projeto

A sessão principal do Claude Code é a cabeça: ela distribui, é dona dos
arquivos compartilhados, resolve conflito entre frentes e faz a junção final.
Nenhuma frente fala com outra frente diretamente — tudo passa pela cabeça.

Existe além disso a frente **Auditoria**, que não escreve código nenhum: ela
confere se o que foi entregue bate com o que foi pedido, e reporta faltas.

## As frentes e o que cada uma possui

Cada frente é **dona exclusiva** dos arquivos da sua coluna. Editar arquivo de
outra frente é o único erro que não se corrige depois — as frentes rodam em
paralelo no mesmo diretório, e duas escritas no mesmo arquivo se atropelam em
silêncio.

| Frente | Assunto | Arquivos que POSSUI |
|---|---|---|
| **A — Rede** | grade de habilidades, progressão, BP | `scripts/progression/*`, `scripts/tactics/BuildLibrary.gd`, `scripts/tactics/TacticalBuild.gd`, `tests/ProgressionTests.gd` |
| **B — Layout** | HUD, menus, painéis, telas | `scripts/tactics3d/TacticsHUD.gd`, `StatusPanel.gd`, `TileOverlay.gd`, `scripts/ui/*` |
| **C — Cenários** | terreno, mapas, câmera, luz | `scripts/tactics3d/TerrainBuilder.gd`, `LowPoly.gd`, `TacticsCamera.gd`, `PSXMaterial.gd`, `RetroTexture.gd`, `scripts/tactics/TerrainMaps.gd` |
| **D — Personagens** | desenho e animação das unidades | `scripts/tactics3d/SpriteFactory.gd`, `CharacterModel3D.gd`, `Pixel.gd`, `UnitSprite3D.gd`, `CharacterAtlas.gd`, `BattleFX.gd`, `tools/Folha*.gd` |
| **E — Auditoria** | conferência | não escreve nada; só lê e reporta |

### Arquivos compartilhados — SÓ a cabeça edita

Ninguém mais toca nestes. Se a sua frente precisa de mudança neles, descreva a
mudança no relatório final e a cabeça aplica:

- `scenes/tactics/TacticsScene.gd` e `.tscn` — a cena que amarra tudo
- `project.godot`
- `scripts/tactics/TacticalUnit.gd`, `TacticsBattle.gd`, `TacticalCombat.gd`,
  `UnitFactory.gd`, `Identidades.gd`, `GridPathfinder.gd`, `BattleGrid.gd`
- `tests/TacticsTests.gd`
- `data/**` (os `.tres`)

## Regras duras, herdadas do cliente e não negociáveis

1. **Nada da pasta antiga de RPG Maker além dos `.md`.** `img/`, `audio/` e
   `js/plugins/` vieram de instalação de procedência não confirmada.
2. **Nenhum asset de Chrono Cross, de Arc the Lad III ou de Final Fantasy X.**
   Nem personagem, nome, sprite, ícone, cenário, retrato, texto ou logo.
   Proporção, escala e ritmo podem ser estudados; forma e nome, não.
3. **O jogo pode ser publicado.** Tudo original, limpo, estável, apresentável.
4. **Nunca deixar falha real com a desculpa de ser "segredo" ou "detalhe".**
5. **Não criar atributos novos sem perguntar.** O mapeamento é fixo:
   Força→ATK, Defesa→DEF, Magia→MAG, Resistência→RES.
6. **Classes foram abolidas.** Quem define a função é a build escolhida pelo
   jogador. Por cima disso existe a identidade fixa de cada um dos 16
   (`scripts/tactics/Identidades.gd`) — arma, adereço, assinatura e traço, que
   a build nunca troca.
7. **Nenhuma repetição entre os 16.** Arma, adereço, assinatura e traço são
   únicos por pessoa, e há teste que cobra isso.

## O que o manual do Godot 4.7 manda, e vale para todos

Fonte: <https://docs.godotengine.org/en/stable/> — ramo 4.7, que é a versão
deste projeto (4.7.2.stable).

### Cena e acoplamento
> "If at all possible, you should design scenes to have no dependencies."

- **Sinal sobe, chamada desce.** O filho emite sinal; o pai chama método do
  filho. Filho não busca o pai por `get_node("../..")`.
- Dependência entra por injeção: o pai atribui a referência, o filho não a
  procura. Isso é o que permite testar a peça fora da cena.
- Hierarquia por dependência lógica, não por posição no espaço. A pergunta é:
  "remover o pai implica remover os filhos?"
- `_get_configuration_warnings()` para peça que exige montagem externa.

### Interface (Frente B em especial)
> Filhos de `Container` "give up their own positioning ability."

- **Nunca** definir `position` ou `size` à mão em filho de container: é
  ignorado ou desfeito no próximo redimensionamento.
- Layout responsivo se faz **aninhando containers**, com `size_flags` e
  `stretch_ratio` — não com âncora dentro de container.
- Containers disponíveis: `HBox`/`VBox`, `Grid`, `Margin`, `Panel`, `Scroll`,
  `Center`, `AspectRatio`, `Flow`, `Split`, `Tab`, `Foldable`.

### Geometria por código (Frentes C e D)
- `ArrayMesh` — o mais rápido para malha estática, e o mais verboso.
- `SurfaceTool` — interface amigável, gera normal e índice sozinho, um pouco
  mais lento. **É o padrão certo aqui**, porque a malha é montada uma vez.
- `ImmediateMesh` — só se a geometria mudar todo quadro; reconstrói sempre.
- `MeshDataTool` — só quando o algoritmo precisa de aresta ou face.
- Nada disso roda na GPU: geração de geometria é CPU no Godot.

### Repetição em massa (Frente C)
- `MultiMesh` desenha milhares de cópias numa chamada só. Serve para vegetação
  e detalhe de cenário.
- Limitação que decide o uso: **não há culling por instância**. O conjunto
  inteiro é desenhado ou não é. Divida por região se o mapa crescer.

### Animação 2D (Frente D)
- `AnimatedSprite2D` + `SpriteFrames` para quadro puro; `AnimationPlayer`
  quando o quadro muda junto com posição, escala ou cor.
- `play()` não vale no mesmo instante — só no próximo processamento. Se outra
  propriedade mudar junto, chame `advance(0)` logo depois, senão pisca.

### Transparência em 3D (Frentes B e D)
- `Sprite3D` e `Label3D` usam quad transparente: **não projetam sombra**,
  mesmo com Cast Shadow ligado.
- Ordenação de transparência quebra quando eles se sobrepõem. Saídas: modo
  **Alpha Cut** (perde suavidade, ordena certo) ou **Opaque Pre-Pass**
  (mantém a suavidade e ainda sombreia, mas não resolve tudo).
- Texto pequeno ao longe pede mipmap ou fonte MSDF.

## Estilo de código deste projeto

- **Tabulação**, nunca espaço.
- Tipagem estática sempre que der: `var x := 0.0`, `func f(a: int) -> void:`.
  Atenção: `for k in [-1.0, 0.0, 1.0]` produz `k` SEM tipo, e a inferência
  falha adiante derrubando o arquivo inteiro em silêncio. Escreva
  `for k: float in [...]`.
- `Dictionary.get(chave, padrao)` devolve o padrão sem reclamar quando a chave
  está errada. Já causou dez inimigos sem habilidade neste projeto. Ao ler
  tabela por chave, confira que a chave existe.
- Comentário `##` explica **por que**, não o que. O que já está no código.
- Português nos nomes de coisa nova do domínio; inglês onde já existe.

## Definição de pronto

Uma frente só entrega quando as três coisas valem:

1. `godot --headless --path . --import` não imprime erro de script novo.
2. As três suítes passam:
   ```
   godot --headless --path . tests/ProgressionTests.tscn
   godot --headless --path . tests/TacticsTests.tscn
   godot --headless --path . tests/Tests.tscn
   ```
3. Existe **prova visual ou numérica** do que mudou — uma captura pelo
   harness (`--snap <caminho>`) ou uma saída de ferramenta. Afirmar sem
   mostrar não conta como entrega.

---

# Decisões do cliente — 25/08/2026

Duas respostas diretas do cliente, que passam a valer sobre qualquer coisa
escrita acima e sobre qualquer decisão anterior de frente.

## 1. As dezesseis árvores do documento são o contrato

Perguntado se a rede única compartilhada podia ficar, o cliente escolheu
**"16 árvores completas do documento"** — as de `docs/Arvores_BP_Completas.md`,
com T1 a T4 mais a assinatura T5, 256 nós e 404 BP por personagem.

Isto é o maior item do projeto inteiro, e o motivo está na auditoria da
Frente A: os traços de T3 pedem mecânicas que o combate hoje não tem —
acúmulo por golpe recebido, esquiva, veneno e queimadura com escala,
invocação, reflexo de dano, controle da ordem de turno. **Sem a mecânica, o
nó entra na rede e não faz nada** — e o teste `_teste_todo_no_rende_numero_medido`
reprova cada nó que não move um número, que é o comportamento correto.

A ordem de trabalho é portanto: primeiro as mecânicas no combate, depois os
nós que dependem delas. Nunca o contrário.

## 2. Substituição de personagem durante a batalha

Palavras do cliente: *"Eu quero poder substituir os personagens durante a
batalha quando eu quiser, sempre respeitando a forma de selecionar o slot de
build"*.

Consequências que valem para todas as frentes:

- O elenco é de **16**, não de 5. `PartyLoadout.ordem` hoje faz dois
  trabalhos ao mesmo tempo — quem evolui e quem nasce no tabuleiro — e essa
  é a razão de onze personagens não aparecerem em lugar nenhum. As duas
  listas têm de ser separadas.
- Quem entra em campo entra com **o slot de build que estiver ativo** para
  aquela pessoa. A troca **não pode** virar um jeito de gastar BP no meio da
  luta: a rede é montada fora da batalha, e continua assim.
- Toda tela que lista o grupo tem de aguentar **16 nomes**, não 5.
- Todo mapa precisa de pontos de partida suficientes, e de casa livre onde a
  unidade que entra no meio da luta possa nascer.

---

# Reorganização — 25/08/2026

O cliente redesenhou a equipe. São **oito frentes**, não cinco, e a divisão
mudou de eixo: antes era por ARQUIVO, agora é por ASSUNTO. As três novas
(Balanceamento de Inimigos, Balanceamento da Árvore, Armas) tratam de coisas
que antes ninguém era dono, e por isso ficaram sem dono de verdade.

A cabeça continua sendo a sessão principal. O cliente autorizou explicitamente
que ela faça o trabalho das frentes sozinha — *"mesmo que você esteja
trabalhando sozinho, quero que aja como líder técnico/artístico coordenando
frentes separadas"*. Então o que muda não é quem digita: é que **cada passada é
por uma frente só, com teste próprio e conferência visual própria**, e nenhuma
passada começa antes de a anterior estar verde.

## As oito frentes

| # | Frente | Assunto | Estado |
|---|---|---|---|
| 1 | **Coordenação** | visão geral, junção, qualidade | em curso |
| 2 | **Cenários** | tamanho, rotas, gargalos, elevação | 6 mapas entregues |
| 3 | **Layout de Batalha** | HUD, menus, cursor, alcance, alvo | entregue; falta alinhamento de arma |
| 4 | **Inimigos e Protagonistas** | HP/ATK/DEF/XP/BP, papéis, chefes | **não começou** |
| 5 | **Modelos/Sprites** | billboard 2D em cena 3D, silhueta | entregue |
| 6 | **Árvore de Habilidades** | BP, nós, liberdade de build | 59 nós; faltam as 16 árvores |
| 7 | **Animações** | golpe, magia, dano, vitória | golpe medido do vídeo; resto simples |
| 8 | **Armas** | variedade, aparência, troca visível | **entregue nesta passada** |

## As perguntas do líder

Toda entrega passa por estas seis antes de ser considerada pronta. Não é
formalidade: cada uma já reprovou coisa neste projeto.

1. isso parece RPG tático retrô bem trabalhado?
2. combina em escala e linguagem sem copiar nada?
3. está bonito? — *julgado em folha de contato ampliada, nunca na captura do jogo*
4. está funcional? — *suíte verde, e a suíte tem de medir a coisa certa*
5. está divertido? — *há decisão, ou só um caminho certo?*
6. melhora a experiência do jogador?

## Regras que saíram desta passada

- **Arma equipável tem de ter desenho PRÓPRIO.** Duas armas que compartilham
  visual fazem trocar equipamento mudar o número sem mudar a tela. Cobrado por
  teste que compara os bytes do sprite, e não a etiqueta.
- **Julgue arma na folha de contato, não na captura do jogo.** Os arcos passavam
  na captura e eram uma fieira de pontos soltos na folha — corrente de
  bicicleta, não arco. Curva em pixel art é feita de poucos SEGMENTOS ligados,
  nunca de muitos pontos amostrados.
- **Erro de sintaxe em arquivo de teste TRAVA a suíte**, não a reprova: o script
  não carrega, a cena não chama `quit()`, e o processo fica pendurado sem
  imprimir nada. Suíte que "demora demais" é para ser investigada como erro de
  parse antes de qualquer outra hipótese.
- **Tela nova só existe se alguma tela LEVAR até ela.** O `PartyLoadout` separou
  elenco de campo há uma passada, e as três telas de fora da batalha continuaram
  lendo `ordem`: onze personagens tinham identidade, arma, traço e duas redes
  montadas, e não apareciam em lugar nenhum. O bug sobreviveu à correção dele.

## Frente 4 — Inimigos e Protagonistas (passada de 25/08/2026)

### O que a auditoria achou

| Defeito | Tamanho |
|---|---|
| **Nenhum inimigo jamais usou a habilidade dele** | 8 famílias, 8 truques desenhados, `mmp = 0` em todos e toda habilidade custa MP |
| **O EXP não ia a lugar nenhum** | `PartyLoadout.nivel` fixo em 8; BP = `4 + nivel`, então a rede nunca abria |
| **Recompensa desligada do esforço** | todo comum dava 12: Guardião de Pedra custa 5,5× o Trapaceiro pelo mesmo pagamento |
| **Guardião de Pedra Elite** | 78 golpes físicos para cair; só a magia o mata, e nada dizia isso |
| **Dois papéis inexistentes** | não havia nenhum suporte e nenhum raro no jogo |
| **Ecos "mágicos" davam porrada** | `atk` maior que `mat` nas três fichas da família |

### Regras que ficam

- **Recompensa se CALCULA, não se digita.** `Bestiario.exp_de` mede esforço
  (vida ÷ o que passa da guarda) e ameaça (dano × frequência). `BalancoTests`
  reprova qualquer `.tres` que não bata com a conta, pelo nome do bicho.
- **A régua mede pela MELHOR das duas vias, física e mágica.** O grupo escolhe
  com o que bater, então a dificuldade real é a da melhor resposta.
- **Papel é promessa, e promessa se cobra.** Tanque aguenta ≥ 2× o comum da
  leva; rápido é mais ágil; mágico fere mais pelo Dom; suporte bate menos e
  cura um pedaço que se sente; raro cai em ≤ 3 golpes e paga mais que qualquer
  comum. Está tudo em `Bestiario.PROMESSAS` e tudo é medido.
- **Etiqueta não é comportamento.** O suporte só existe porque `TacticsAI`
  ganhou um desvio próprio: a pontuação de turno é toda sobre atacar, e cura
  não soma nada nela.
- **Ritmo: 2 batalhas por nível** no começo (encontro de abertura paga 61, o
  nível 8→9 custa 120). Cobrado por teste, faixa de 1,5 a 4.

## Frente 5 — Modelos/Sprites: a arte desenhada entra (25/08/2026)

O cliente entregou duas folhas. **Elas não são folhas de sprite** — são
ilustrações DE folhas de sprite, e isso muda o trabalho:

- **sem canal alfa**: o quadriculado de transparência é pixel pintado;
- **sem grade regular**: 1536÷7 e 1024÷6 não são inteiros, e as células variam
  de 70 a 183 px de largura;
- **com ruído de compressão**: centenas de tons de quase-branco no fundo;
- efeitos soltos (faísca, onda sonora, flecha) saem como coluna própria e
  empurram todo o resto de lugar.

Então o passo 2 das instruções ("recorte em células regulares") não pode ser
feito como está escrito. O recorte que funcionou:

1. **inundação a partir da borda** para achar o fundo — e não limiar global,
   porque o monge de túnica branca e a barba do mago são brancos também;
2. bandas por projeção de linha, e dentro de cada banda por projeção de coluna;
3. **descartar as menores por área** quando a linha dá mais células que o
   esperado: um corpo sempre tem mais tinta que uma faísca;
4. encaixar em 64×80 com os **pés no chão**, corpo a 56 px (bicho a 50, chefe a
   62), reduzindo com Lanczos.

### As regras que ficam

- **Arte desenhada ganha; onde não existir, o gerador responde.** Nada foi
  apagado — o gerador é o único caminho para os dez personagens que a folha não
  cobre, para as doze armas equipáveis, e para qualquer bicho novo.
- **A arma equipada derruba a arte desenhada.** A folha traz a arma pintada no
  corpo. Se o jogador põe um martelo no besteiro, a folha mostraria a besta —
  então quem equipa volta para o boneco gerado, que sabe desenhar as doze. É um
  degrau visível, e é preferível à tela mentir sobre o que a pessoa segura.
- **O retrato NÃO cede**: cara não muda quando se troca de espada.
- **Arte importada não passa pelo pós-processamento** (contorno, realce,
  assentar). Aplicados sobre arte que já tem contorno e volume, só engrossam a
  borda e lavam a cor.
- **Mipmaps são gerados no código, não nas opções de importação**, para os dois
  caminhos saírem iguais sem depender de um `.import` que alguém pode regravar.

### Cobertura

| | coberto | gerado |
|---|---|---|
| Famílias do bestiário | **8 de 8** | — |
| Elenco | 6 de 16 | 10 |

Os dois pares frouxos do bestiário, ditos por escrito: **vespa → Espíritos
Elementais** e **morcego → Wyrms**. Nenhum é o desenho ideal para aquela
família; são o melhor par disponível na folha.

### Os dezesseis, cobertos (25/08/2026, segunda folha)

O cliente entregou mais duas folhas, com 16 heróis. A primeira tem alfa de
verdade; a segunda repete o problema da anterior (quadriculado pintado) **e mais
um**: a sombra do personagem é uma **elipse cinza-clara pintada**, que sobrevivia
ao limiar de 228 e punha cada herói de pé numa plataforma branca. Limiar de 200
naquela folha resolve, e a inundação a partir da borda continua protegendo o
branco de dentro do desenho (a camisa do corsário, a armadura clara).

Três filtros foram precisos para separar corpo de efeito:

1. largura acima de 2,2× a mediana do próprio herói;
2. preenchimento acima de 82% da caixa (uma aura é mancha; um corpo tem ar
   entre os braços e as pernas);
3. **altura abaixo de 40 linhas** — foi o único que pegou os dois borrões que
   sobraram, porque uma aura perde alfa no reamostramento.

**Cobertura agora: 16 de 16 no elenco, 8 de 8 no bestiário.**

### O conflito que a folha criou, e como foi resolvido

Cinco personagens tinham arma que a folha não desenha em ninguém — Kobbin
(martelo), Vicent (tridente), Bradesco (machado), Léo (foice) e MV (harpa). A
folha dos heróis é toda de espadachins.

Trocar os cinco por "espada longa" e "espada curva" reprovou na hora, num teste
que já existia: **as dezesseis armas pessoais têm de ser todas diferentes**, e é
regra do cliente. A saída foi desenhar quatro lâminas novas em vez de repetir —
`sabre`, `rapieira`, `florete` e `lamina_negra` —, cada uma se separando das
outras por uma coisa que se conta de longe: fio único, espessura, copo fechado,
fita, gume vermelho.

O que se perdeu: martelo, machado, tridente, foice e harpa como armas
**pessoais**. As doze equipáveis do `Armory` continuam inteiras, e é lá que a
variedade de arma mora agora. Reverter é uma linha por personagem.

## Frente 7 — o golpe, contado em imagens

A pergunta que abriu a passada era minha, de uma sessão antes, e eu a tinha
respondido sem medir. Escrevi em `ArteImportada` que os três tempos de carga do
golpe caírem na mesma célula "não achata o golpe", porque o peso vem do tempo e
não do desenho. Era verdade para onze dos dezesseis. Para os outros cinco o
golpe inteiro tinha **uma imagem só**.

`tools/FolhaGolpe.tscn` existe para essa conta não voltar a ser opinião: ele lê
as tabelas de tempo do próprio `UnitSprite3D`, monta a folha de contato do golpe
e da magia, e **conta as imagens distintas por bytes**. Quem mostra uma imagem
só sai marcado e o processo termina com erro.

A causa não estava na animação, estava no RECORTE. Nas folhas os personagens
encostam: os dois perfis formam um "H" e o rastro de uma lâmina entra na pose
seguinte. O corte por coluna vazia devolvia o par colado como um recorte largo,
e o filtro que existia para matar auras apagava o par inteiro — as duas poses de
ação junto. Cinco heróis entraram no jogo sem nenhuma célula de ataque.

`tools/corta_folhas.py` (na época `corta_herois.py`) refaz o corte com a contagem de poses de cada bloco, e
grava cada célula já no índice canônico da pose, e não na posição em que ela
aparecia na folha. Três folhas com três layouts diferentes passaram a conviver
sem o jogo precisar saber de qual veio cada personagem.

Três coisas vieram de brinde nesse conserto:

- **A coluna da magia.** A célula da aura estava sendo jogada fora como sujeira.
  Agora ela é a pose `MAGIA`, e conjurar deixou de sair idêntico a bater.
- **O enquadre pelos PÉS.** Centrar a célula pela caixa inteira punha o meio no
  meio do rastro, e o corpo saía empurrado para o lado no quadro do impacto.
- **Poses de sobra.** Cada herói ganhou de seis a oito poses no lugar de quatro.

E dois ajustes na animação, os dois da mesma família do deslize que já tinha
sido tirado do ataque:

- **O balanço ocioso para durante uma pose presa.** Com ele ligado o corpo subia
  e descia durante os oito décimos do golpe, e a pose deixava de ler como
  segurada.
- **A câmera CHEGA antes de a arma subir** (`TacticsCamera.esperar_enquadre`).
  Com a espera fixa de 0,30 s ainda faltavam dezenove por cento do movimento
  quando o golpe começava, e o resto escorria por baixo das poses paradas.

Fica dito o que não foi resolvido: os cinco heróis da primeira folha e os oito
bichos não têm célula de aura, então para eles a magia continua usando o desenho
do golpe. E a arte desenhada oferece duas imagens de ação, não cinco — colapsar
cinco tempos em duas imagens seguradas é legítimo, colapsar em uma não era.

## Frente 7 — os dezesseis na folha dos dezesseis

O cliente olhou a captura e disse o que eu tinha deixado passar: **só alguns
personagens mudaram**. Estava certo. Cinco continuavam na folha antiga porque eu
tinha escolhido casar pela ARMA — quem empunha cajado recebe o corpo que empunha
cajado — e a folha nova é toda de gente de lâmina.

O critério estava errado, e o erro é de escala. Em campo o que se lê de um
personagem de quarenta pixels é a silhueta e o acabamento, não o objeto na mão.
O grupo saía com dois estilos misturados, e a diferença entre eles gritava mais
alto do que a arma de qualquer um. Agora é **um para um**: dezesseis
personagens, dezesseis heróis desenhados, nenhum repetido — e há teste cobrando
as duas coisas.

O que isso custa está dito: a etiqueta da arma na ficha de cinco deles (Gabideus,
Alan, Thauan, Tico e Niwa) não bate mais com o desenho. Não custa nada em tela,
porque o desenho da arma de identidade só chega a ser gerado quando não há arte
importada — e agora há, para os dezesseis.

### O recorte, terceira volta

Duas falhas novas apareceram ao trocar todo mundo de folha:

- **Um herói com os dois perfis na mesma célula.** A conta de poses FECHAVA e
  ainda assim estava errada: uma ponta de cachecol solta ocupava a vaga de uma
  pose e os dois perfis continuavam grudados do outro lado. O caco agora se
  reconhece pela TINTA e não pela largura — um cachecol solto tem quase a
  largura de um corpo e um décimo da tinta dele.
- **Sujeira DENTRO da célula certa.** Ponta de lança do vizinho, risco de aura.
  `limpar_cacos` apaga toda ilha de tinta menor que um doze avos do corpo. Como
  o enquadre é pelos pés, um caco baixo também deslocava o corpo no tile.

### Movimento fluido

A folha dá uma imagem por direção e o jogo pede duas. De lado ainda havia dois
perfis para alternar; **de frente e de costas não havia nada**, e o personagem
andava para a câmera como uma imagem parada deslizando no chão. Foi o defeito
que menos apareceu nas capturas, porque eu sempre olhava o perfil.

`ArteImportada.DERIVADA` resolve com o quadro de RESPIRO: o tronco desce um
pixel, as pernas ficam. Vale para `parado2`, `andar_a2`, `andar_b2` e `salto2`.
Nenhuma pose do golpe está nessa tabela — deformar o corpo no ataque é o que o
cliente rejeitou duas vezes.

O teste conta por bytes, nas TRÊS vistas, para os dezesseis.

### Trocar de personagem durante a batalha

Já existia e continua funcionando: menu da unidade → **Trocar**, no início do
turno, com os onze do banco, o preço dito em voz alta ("custa o turno de quem
sai") e a ficha completa de quem entra. O que mudou é que agora todo mundo na
lista aparece desenhado, e o retrato passou a pegar metade do corpo em vez de
42% — com rabo de cavalo alto e tricorne, o rosto ficava encostado na borda.

## Frente 7 — para onde cada um olha, e para onde as setas andam

Dois defeitos apontados na mesma mensagem, e o segundo é dos piores que passaram
por aqui.

### As setas só andavam num eixo

`TacticsCamera.direcao_de_tela` girava a seta pelo ângulo da câmera e depois
escolhia "o eixo em que o vetor girado é maior". Isso quebra exatamente no
ângulo em que o jogo vive: **a 45° as duas componentes de toda seta têm o mesmo
tamanho**, o desempate caía sempre no mesmo lado, e as quatro setas passavam a
andar em X:

```
cima -> (-1,0)   baixo   -> (1,0)
esq  -> (-1,0)   direita -> (1,0)
```

O cursor não conseguia sair da linha. De fora isso parece "as casas de
movimento estão na direção errada" — as casas estavam certas; o cursor é que não
alcançava metade delas. Agora o ângulo é arredondado ao quarto mais próximo com
o meio sempre para cima: mesma regra para as quatro entradas, quatro saídas
distintas em toda a volta. O teste varre 360° de cinco em cinco graus.

### Todo mundo encarando a câmera

O `facing` estava preso em ponto cardeal — aliados `(0,-1)`, inimigos `(0,1)` —
e nunca mudava fora do ataque. Como é o `facing` que escolhe QUAL das quatro
vistas o sprite mostra, a única coisa que mexia no desenho era girar a câmera, e
a leitura que sobrava era a de bonecos girando junto com o observador.

`TacticsBattle.encarar_oposicao` vira a unidade para o oponente vivo mais perto,
por distância de grade. É chamada na largada, no início de cada turno e ao
terminar de andar — este último substitui a linha que só sabia olhar para a
frente do passo e que deixava de costas quem contornava um obstáculo.

A placa continua encarando a câmera, que é o que faz um desenho de quatro
direções funcionar num mundo 3D. As duas coisas são independentes e as duas
estão certas.

### Caminhada com três quadros

O `passo` entrou ao lado do `respiro`: um desce o tronco, o outro desce as
pernas. Com os dois, andar tem três imagens em qualquer vista, contra as duas de
antes — e o teste cobra três, não duas.

### Para testar

`JOGAR.bat` e `TESTAR.bat` na raiz do projeto. Não é executável independente:
gerar um `.exe` que roda sem o Godot precisa dos *export templates* da 4.7.2,
que são um download separado de quase um giga.

## Frente 5 — resolução da arte e as poses de evento (25/08/2026)

Duas frentes numa passada, e a segunda só coube porque a primeira liberou
espaço. O pedido do cliente foi "textura melhor e mais animações".

### A resolução era jogada fora no RECORTE, não na folha

As quatro folhas trazem de 130 a 200 pixels de altura por pose. O recortador
antigo reduzia tudo para um corpo de 56 pixels dentro de uma célula de 64×80 —
quase três para um em área. O borrão em jogo nunca foi limite da arte
entregue; era limite do corte.

`tools/corta_folhas.py` substitui `corta_herois.py` e grava a **2×**: célula de
128×160, corpo de 112. Para a parte 1 dos heróis isso é praticamente o tamanho
nativo do desenho; para as outras três folhas ainda é redução. **Nada é
inventado por interpolação** — é detalhe que já estava na folha.

Passar de 2 não adianta: acima disso o LANCZOS passa a AUMENTAR o desenho, e
aumentar só multiplica pixel. A única linha que já é ampliação (o pedregulho,
que vem pequeno na folha) usa NEAREST até o múltiplo inteiro e só então LANCZOS
para baixo, senão a aresta chega lavada.

O que **não** mudou: o método de corte é o mesmo, linha por linha, porque ele
estava certo e foi caro de acertar. E o tamanho relativo de cada arquétipo foi
**medido das células antigas**, não re-derivado — os bichos comuns continuam
com 50/56 do corpo do elenco e o monolito continua maior.

### Dois defeitos que o corte novo denunciou

- **A vespa tinha NOVE poses, e o recortador forçava oito.** Sobrando uma, as
  duas primeiras (frente e costas) saíam coladas numa célula só, porque as asas
  se tocam e ali não há coluna vazia onde o corte se apoie. A nona célula era a
  de MAGIA, e ela sumia junto. O defeito se denunciou sozinho: a silhueta
  daquela linha não correlacionava com nada do gabarito — duas vespas lado a
  lado não têm a forma de uma.
- **O gerador e a arte desenhada não têm mais o mesmo tamanho de imagem.** Sem
  tratar isso, o personagem apareceria com o dobro da altura enquanto estivesse
  com a arte desenhada e voltaria ao normal ao equipar uma arma — porque aí quem
  responde é o gerador. Um personagem que muda de tamanho ao trocar de espada.
  `UnitSprite3D._assentar_placa` fixa a altura em MUNDO e deriva o `pixel_size`
  da textura; a suíte refaz a conta por fora.

### Onze poses para eventos que o jogo já resolvia e não desenhava

Nenhuma é enfeite: cada uma tem um evento com nome no código atrás dela.

| Evento | O que se via antes | O que se vê agora |
|---|---|---|
| Ataque erra | a palavra "Errou" e o alvo parado | o alvo SAI da linha do golpe |
| Crítico | um número maior e alaranjado | a varrida fica 0,43 s na tela |
| Muralha segura posição | nada — 40% de defesa invisível | postura de guarda até o turno dele |
| Usar item | o frasco se abria sozinho no ar | recolhe ao peito e ergue |
| Morrer | a célula de DANO enquanto afunda | a célula de DERROTA, desenhada |
| Rota longa | o mesmo passo de uma casa | corrida, com suspensão no ciclo |
| Subir degrau | caminhada no ar | escalada, com o corpo esticando |

A **derrota** é a única que ganhou desenho de verdade em vez de aproximação: as
oito famílias sempre vieram com um quadro de corpo caído na folha, e ele estava
no disco sem ninguém pedir.

### O que a folha de conferência achou: metade do elenco não reagia

Montar a `FolhaEventos` expôs um defeito bem maior que as poses novas, e mais
antigo que elas. Contagem das células por herói:

    herois 00-07 (parte 1):  frente costas perfil perfil_b guarda golpe DANO magia
    herois 08-15 (parte 2):  frente costas perfil perfil_b guarda golpe      magia
    herois 11, 13, 15:       frente costas perfil perfil_b       golpe      magia

**Nenhum dos oito heróis da parte 2 tem célula de dano, e nenhum dos dezesseis
tem célula de queda.** A cadeia de recuo mandava os dois casos para a célula de
FRENTE. Em jogo: MV, Vicent, Reger, Thauan, Tico, Niwa, Juka e Léo apanhavam **em
pé, de braços ao lado do corpo, encarando a câmera** enquanto o número vermelho
subia — a reação mais frequente do jogo inteiro, ausente para metade do elenco.
E dez dos dezesseis morriam na mesma imagem, de pé.

Ninguém tinha visto porque a suíte cobrava que a textura EXISTISSE, e ela
existia: era a de parado. Não se cobrava que ela fosse **diferente** da de
parado, que é a única coisa que faz uma reação existir. O teste novo reprova com
os nomes na tela.

O conserto: quando a célula pedida não existe e a pose é de reação, o quadro é
**reconstruído** em vez de só recuar (`ArteImportada.SOCORRO`). Apanhar comprime
o corpo 12% e alarga 10%; cair comprime até o corpo ficar mais **largo que
alto**.

A queda não usa fator fixo, e a primeira tentativa errou justamente aí:
comprimir a 52% derrubava quem já partia de um quadro curvado (o Kobbin vira um
corpo caído perfeito) e deixava quem partia de um quadro ereto **de pé, só
menor** — a MV morria encolhendo. O que faz um corpo ler como caído não é ser
menor, é ser mais largo que alto. Então o alvo é a PROPORÇÃO (1,55) e o fator sai
dela: 0,72 para quem já está curvado, 0,34 para quem está ereto, e os dois chegam
deitados.

Isto é aproximação, e o conserto de verdade é **um quadro desenhado de dano e um
de queda para os dezesseis**. Enquanto ele não vem, o corpo ao menos reage. Para
MV, Niwa e Léo — que também não têm guarda — a compressão parte da pose
neutra e é a mais fraca das dezesseis; é o teto do que dá para fazer sem
desenho novo.

A **esquiva** também foi refeita depois da conferência. A primeira versão mandava
as três vistas para o perfil, com um argumento que parecia bom — esquivar é tirar
o tronco do caminho, e o tronco mais estreito é o de perfil. A folha mostrou o
que o argumento não previa: um personagem de frente **virava de lado por quatro
décimos de segundo e voltava**, o que lê como pirueta. Trocar de vista é a coisa
mais visível que este sistema faz (as três vistas são desenhos diferentes, não
ângulos do mesmo), e nenhuma pose de meio segundo paga esse preço. Hoje a esquiva
mantém a vista e agacha; quem carrega o gesto é o recuo no mundo.

O limite honesto: **correr e escalar quase não mudam o desenho desenhado.** As
folhas dos heróis não trazem quadro de corrida nem de escalada, então lá as duas
caem em perfis e o que as separa é a cadência. Para a escalada isso foi
compensado com estiramento da placa — seis por cento, só na subida —, que é a
mesma ferramenta da agachada de partida e funciona nas duas fontes. Para a
corrida não há compensação, e a `FolhaEventos` mostra o tamanho da aproximação.

### Para conferir

    godot --headless --path . res://tools/FolhaEventos.tscn

Responde a uma pergunta só: **este gesto se distingue do parado a olho nu?** É a
pergunta que importa porque o modo de uma pose nova falhar não é errar bonito —
é não acontecer, caindo calada no "parado". Cada personagem aparece em duas
linhas, desenhado e gerado, porque é nas poses novas que os dois mais divergem.

## Frente 7 — a câmera gira sozinha, e virar vira decisão do jogador

Relato do cliente: *"quando eu giro a câmera todos giram também"*. Estava certo, e
a causa era um acerto virando defeito.

`UnitSprite3D._atualizar_giro` comparava o `facing` da unidade com a direção em
que a câmera olhava. Geometricamente isso é o correto — quem está de costas para
você mostra as costas, e andando em volta dele você passa pelo perfil e chega ao
rosto. Só que num jogo de grade a câmera não *anda em volta*: ela salta noventa
graus de uma vez, no meio do turno, a pedido de quem joga. O que se via então não
era o observador mudando de lugar. Era o campo inteiro girando o corpo junto.

A escolha da vista virou uma tabela fixa de quatro entradas — `VISTA_DO_FACING` —
indexada só pelo `facing`. Girar a câmera não mexe num pixel de ninguém.

**O preço, dito com todas as letras:** com a câmera girada, o desenho deixa de
bater com o ângulo real de observação. Quem olha para o norte mostra as costas
mesmo que você esteja vendo o campo pelo norte. É a troca que o cliente pediu:
um desenho estável, que se lê como postura, no lugar de um desenho exato, que se
lia como o campo girando.

### O passo `Estado.ENCARAR`

Virar deixou de ser coisa do motor. Terminada a ação, o turno do jogador tem mais
um passo: a casa encarada fica pintada de vermelho, o rodapé pergunta *"Para onde
olhar?"*, as setas viram, Enter confirma, Esc mantém como estava. O ponteiro
também responde — apontar vira, clicar confirma.

Isso existe porque a direção **vale** nas regras: golpe pelas costas é mais forte.
Um valor que decide dano estava sendo escolhido pelo motor, virando quem acabou de
agir para o inimigo mais perto. Escolher sozinho um número que decide dano é tirar
do jogador uma decisão que é dele.

E `TacticsBattle._proxima_unidade` deixou de virar a unidade ao acordar. Parecia
serviço e era apagamento: a escolha de deixar as costas para o inimigo fraco e o
rosto para o forte é uma jogada legítima, e ela era desfeita antes de poder ser
usada. A IA continua se virando sozinha ao atacar; quem não age fica olhando para
onde parou.

### Conferência

`--demo-tela encarar` cai direto na pergunta; `--girar N` dá N passos de câmera
antes da foto. As duas capturas em `capturas/_frente7/` são a mesma cena em dois
ângulos, com os mesmos bonecos no mesmo desenho — é a prova em imagem.

Dois testes travam isso: a tabela precisa cobrir os quatro lados com quatro
desenhos distintos, e `_atualizar_giro` não pode voltar a consultar a câmera (lido
do fonte de propósito — não se prova por chamada que uma função *não* olha para
algo, e a regressão aqui seria justamente alguém reintroduzindo a consulta achando
que corrige o ângulo).

### Adendo — o facing por tabela reabriu o problema da vista (25/08/2026)

A frente 6 trocou `_atualizar_giro` por uma tabela const (`VISTA_DO_FACING`),
indexada só pelo `facing` da unidade. Pedido do dono: girar a câmera não pode
girar o elenco. Efeito colateral que ninguém tinha como prever de fora da
frente de arte:

**A vista PERFIL passou de rara a metade das direções.** Na conta velha, com a
câmera no ângulo padrão, nenhum dos quatro cardeais caía perto do perpendicular
e o perfil quase não aparecia em jogo. Agora leste e oeste o usam sempre.

Isso transformou um defeito adormecido em defeito constante. O `RECUO` era uma
lista só, sem vista, e para o dano ela terminava em GUARDA ou FRENTE — duas
células desenhadas DE FRENTE. Medindo os dezesseis: **onze deles, ao apanhar de
perfil ou de costas, trocavam para uma célula frontal.** O personagem levava a
pancada, girava para encarar a câmera e voltava meio segundo depois. É o mesmo
erro que a esquiva cometia, agora com o gatilho puxado o tempo todo.

Conserto: `RECUO_POR_VISTA`. O dano recua primeiro para o desenho que MANTÉM A
DIREÇÃO (perfil para perfil, costas para costas) e só depois para o resto. Todos
os dezesseis têm perfil e costas, então na prática ninguém gira mais.

A derrota está escrita ao contrário de propósito — procura a célula de DANO
antes da célula da vista. Um corpo comprimido a menos da metade da altura já não
tem direção legível; o que ainda se lê é a POSTURA de origem, e uma célula de
dano, já curvada, vira um corpo caído muito melhor que uma de perfil em pé.

### E um teste que não testava nada

A primeira versão do teste dessa regra chamava `_coluna_existente` na mão,
passando a vista. Ele passava — **inclusive com o conserto revertido**, porque
quem tinha deixado de passar a vista era `textura()`, e o teste nunca chegava
lá. Um teste que REPRODUZ o caminho em vez de PERCORRÊ-LO não prova nada; só
documenta a opinião de quem o escreveu.

Por isso a decisão de qual célula usar saiu de dentro de `textura()` e virou
`ArteImportada.resolver()`, que os dois chamam. Hoje o teste reprova com os
dezesseis nomes na tela quando o conserto sai — conferido revertendo.

A regra geral que fica: **todo teste de visual tem de ser verificado revertendo
o conserto.** Foi assim que o defeito do dano apareceu (a suíte cobrava que a
textura existisse, e ela existia: era a de parado) e foi assim que este teste
foi pego mentindo.

## Frente 6 — a IA para de bater em quem é imune, e passa a enxergar perigo

### Duas contas de dano, e a errada era a que ninguém olhava

`TacticsAI._nota_golpe` refazia a conta de dano por fora, com metade das regras.
O que ficava de fora não era detalhe:

- **elemento.** Um inimigo com habilidade de brasa pontuava alto contra quem é
  IMUNE a brasa. Gastava o MP, gastava a recarga, e tirava zero. Do lado de quem
  joga isso não se lê como IA fraca — lê-se como jogo quebrado, porque a tela
  escreve "Imune" e o bicho insiste na mesma coisa no turno seguinte.
- a **Muralha** do alvo (quarenta por cento de defesa a mais);
- o bônus de **flanco**;
- os cinco traços de `_multiplicador_de_traco`.

Agora existe `TacticalCombat.dano_esperado`, que é a conta do jogo menos o que é
sorte — a variação de ±8%, o crítico e o teste de acerto. A IA usa essa. Um teste
roda quatrocentos golpes de verdade e confere que a média cai onde o esperado
diz, com folga de 20% para o crítico.

Um efeito lateral que vale nomear: **o abate agora é pesado pela chance de acerto.**
Com 40% de acerto, "esse golpe mata" é uma aposta, não um abate, e a IA que corria
atrás dela deixava de fazer a jogada certa por causa de uma que dá errado seis
vezes em dez.

### O mapa de ameaça

A IA pontuava só o que ela CONSEGUIA fazer, nunca o que iam fazer com ela. Um
bicho com dez de vida caminhava para o meio de quatro heróis por dois pontos de
aproximação. Não lê como IA agressiva; lê como IA que não está jogando.

`_mapa_de_ameaca` soma, por tile, o dano que cada oponente vivo consegue despejar
ali no próximo turno — onde ele chega, e de onde ele bate. O risco entra na nota
como FRAÇÃO da vida que resta, não em pontos: trinta de dano é um arranhão num
colosso e é a morte num trapaceiro, e a mesma linha tem de servir aos dois.

Duas aproximações assumidas: o dano é medido com a unidade onde ela está agora, e
não em cada tile candidato; e supõe-se todo oponente capaz de atacar de qualquer
tile que alcance. As duas erram para MAIS perigo, e uma IA que superestima o risco
erra para o lado cauteloso — que é o lado em que o erro não parece burrice.

`PESO_AMEACA` é 45 contra os 100 de `PESO_PODER_ATACAR`, e a proporção é a regra
de design, travada por teste: atacar continua ganhando de recuar em quase toda
situação. Um inimigo que foge sempre que apanha é pior de enfrentar que um
inimigo burro, porque transforma cada luta em perseguição. O que este peso compra
é só o caso extremo — quem está a um golpe de cair para de se enfiar no meio de
quatro.

### O que NÃO foi medido

Que a IA ficou mais difícil de vencer. Os testes provam que ela deixou de fazer
duas coisas erradas e passou a considerar uma coisa nova; nenhum deles mede taxa
de vitória em partida cheia, e eu não vou afirmar o que não medi.

### Adendo 2 — duas tautologias no teste da resolução (25/08/2026)

A frente 6 afiou a regra da reversão numa forma melhor, depois de pegar um
teste próprio que passava verde com o conserto revertido:

> **Um teste que exercita o caminho com o valor NEUTRO da operação não exercita
> o caminho.** Multiplicar por 1, somar 0, filtrar com lista vazia — a linha
> roda e não decide nada.

Virei a regra contra os meus. O teste da invariante mais importante desta frente
— "arte desenhada e boneco gerado ocupam o mesmo tamanho em campo" — era vazio:

    altura × (PIXEL / (altura / A))  =  PIXEL × A

A altura se CANCELA. `_altura_em_mundo` devolvia uma constante, a asserção
comparava duas constantes iguais, e passava para qualquer par de texturas.
Passaria também com `_assentar_placa` apagada inteira, porque o teste
recalculava a fórmula do lado dele em vez de chamar o `UnitSprite3D`.

Conserto, o mesmo do `resolver()`: a conta saiu de `_assentar_placa` e virou
`UnitSprite3D.escala_da_placa()`, que os dois chamam. E entrou uma terceira
asserção comparando as DUAS resoluções entre si — a única coisa que um
`pixel_size` fixo não consegue satisfazer.

**E aí eu escrevi a segunda tautologia, uma hora depois da primeira.** A
asserção nova do pé usava `offset × pixel_size`, que abre em
`(CHAO − A/2) × k × PIXEL / k` — o `k` se cancela outra vez. Ela deu 0,6552 na
versão certa e 0,6552 na quebrada, e passou verde contra o `pixel_size` fixo. Só
apareceu porque fui conferir a reversão asserção por asserção em vez de olhar a
linha do total.

A medida honesta é a BORDA DE BAIXO da placa, `(offset − altura/2) × pixel_size`:
ela subtrai meia altura de TEXTURA antes de converter, e é aí que a resolução
entra na conta e deixa de se cancelar. −0,0728 na versão certa contra −0,8008 na
quebrada.

Hoje as três asserções reprovam quando o `pixel_size` volta a ser fixo,
conferido revertendo.

**O que fica:** a regra do valor neutro é fácil de concordar e difícil de
aplicar — eu a violei duas vezes no mesmo teste depois de escrevê-la. O que pega
de verdade não é a regra, é o procedimento: reverter o conserto e ler ASSERÇÃO
POR ASSERÇÃO, nunca a linha do total. Um teste com três asserções em que duas
são tautologias reporta "3 ok" igualzinho a um teste bom.

## Frente 6 — condições temporárias, a mecânica que faltava antes dos nós

A ordem de trabalho registrada era **primeiro as mecânicas que faltam no combate,
depois os nós que dependem delas**. A mecânica que faltava era esta: o combate
sabia tirar vida, curar vida e gastar MP, e acabava aí. Metade das habilidades
desenhadas em `docs/Arvores_BP_Completas.md` — veneno, queimadura, buff de
ataque, debuff de defesa — não tinha onde encostar.

`Condicoes` tem **duas famílias, e só duas**: `DANO` tira uma fatia no começo do
turno de quem carrega; `MODIFICADOR` multiplica um atributo enquanto dura. Tudo
que as árvores pedem cabe nessas duas, e resistir a uma terceira é o que mantém a
coisa legível — uma condição que faz algo especial é uma regra que só existe num
lugar, e regra que só existe num lugar é a que ninguém lembra de conferir.

Sete condições, e cada uma com fonte: Veneno, Queimadura, Bênção, Guarda,
Fragilidade, Foco, Lentidão. **Um teste cobra que nenhuma seja órfã** — condição
sem habilidade que a aplique é conteúdo morto, e pior que não existir, porque dá
a impressão de um sistema maior do que o que está jogado.

### Decisões que valem estar escritas

- **Perder o turno ficou de fora de propósito.** Paralisia e congelamento são as
  únicas que mudam a ordem de jogo em vez do resultado de uma conta, e um turno
  roubado é a coisa mais frustrante que um tático faz com quem joga. Se entrar,
  entra com desenho próprio e com uma forma de o jogador ver que vem.
- **Reaplicar renova, não empilha.** Dois venenos virariam quatro e a conta
  deixaria de caber na cabeça de quem joga.
- **Atributo efetivo no campo, base guardada à parte.** Há 143 lugares no projeto
  lendo `atk`/`def`/`mat`/`mdf`/`agi` direto; trocar todos por chamada de método
  seria uma reescrita grande com ganho nenhum e a certeza de esquecer algum. O
  empurrão é aplicado no campo e recalculado sobre a base — nunca somando e
  subtraindo, que acumularia erro e deixaria o atributo sem voltar ao que era.
- **Veneno escala por MAT, não pelo poder da habilidade.** Se escalasse pelo
  poder, uma habilidade forte envenenaria forte e cobraria duas vezes pela mesma
  escolha.
- **Imunidade vale para a condição também.** Sem isso o veneno seria a porta dos
  fundos que fura o sistema de elementos inteiro.
- **As condições aparecem na ficha**, com nome e turnos restantes. Texto e não
  ícone: seis condições em quadradinhos de doze pixels viram seis borrões que o
  jogador decora ou ignora.

A IA conta a condição no plano (`_nota_condicao`) — sem isso ela trataria Sopro
Frio como uma magia de gelo fraca e jogaria fora a metade da habilidade que só
aparece depois. Repetir condição já ativa vale 15%: pouco, mas não zero, ou a IA
travaria quando o único alvo ao alcance já estivesse marcado.

### O que NÃO foi feito

Os números não foram **balanceados por medição**. As sete condições e as sete
habilidades que as carregam usam valores escolhidos por proporção, não por
partida simulada. As habilidades que ganharam condição ficaram mais fortes e não
tiveram o `poder` reduzido em troca.

## Frente 6 — medindo o balanço em vez de afirmar

Eu tinha escrito aqui que os números das condições **não foram balanceados por
medição**. Uma pendência declarada só vale se alguém constrói o instrumento que a
fecha, então: `tools/Simulacao.gd`.

Ele joga N batalhas com a IA nos dois lados e compara dois braços — a mesma
rodada, as mesmas sementes, os mesmos personagens, e a única diferença sendo a
condição. Não mede se a IA é boa; mede se uma mudança de conteúdo desloca o
resultado.

```
godot --headless --path . res://tools/Simulacao.tscn -- --n 100 --skill sopro_frio
```

### O que ele achou, em cem batalhas de cada

| habilidade | condição | com | sem | efeito |
|---|---|---|---|---|
| Corte Astral | Veneno | 12,8 turnos | 13,8 | **−7%** |
| Chama Rúnica | Queimadura | 14,6 | 15,0 | −2,7% |
| Impacto Etéreo | Fragilidade | 17,4 | 17,5 | −0,6% |
| Sopro Frio | Lentidão (AGI) | 17,6 | 17,6 | **zero** |

**Lentidão era conteúdo morto.** Setecentas e trinta e três aplicações em cem
batalhas, e nem um décimo de turno de diferença. Nem cortando 50% de AGI em vez
de 20%. O motivo é estrutural e vale saber antes de pendurar qualquer condição
em agilidade: aqui AGI só ordena a rodada e entra na chance de acerto a 0,008 por
ponto. Ordem é grossa — num campo de quatro, tirar um quinto de AGI quase nunca
troca alguém de lugar — e o resto é pequeno demais para se sentir.

Passou a cortar **movimento**, que é o que "lento" quer dizer numa grade e o que
o jogador vê na tela no mesmo instante, sem comparar duas rodadas. Piso de uma
casa: lentidão que prende no lugar seria perder o turno pela porta dos fundos.
Mesma medição, depois: **16,1 contra 17,6 — o maior efeito dos quatro.**

### Dois erros de método que o instrumento me ensinou

1. **A primeira rodada media a coisa errada.** Grupo com a build padrão, e
   nenhuma das sete condições apareceu em sessenta batalhas — porque as
   habilidades que as carregam moram na REDE, e um grupo que não comprou aqueles
   nós nunca as tem. O relatório dizia "condição não aparece" e o que estava
   sendo medido era "ninguém comprou a habilidade".
2. **Os dois braços eram o mesmo braço.** O controle arrancava a condição
   escrevendo em `NodeCatalog.HABILIDADES`, que é `const`: a escrita não pegava, e
   as duas rodadas saíam décimo por décimo idênticas. Eu quase li isso como "a
   condição não muda nada". **Igualdade perfeita demais entre dois braços não é
   resultado; é sintoma de que os dois braços são o mesmo braço.**

### O que continua sem medida

**Fragilidade rende 0,6%** e ficou como está. O motivo aparente é a fórmula: a
defesa entra multiplicada por `PESO_DEFESA` (0,6), então −20% de DEF vira −12% do
termo subtraído, que é uma fatia pequena do dano total. Está registrado como
número, não como opinião — e mexer nisso é mexer na fórmula de dano, que é
decisão maior do que uma condição.

E o instrumento **não diz se o jogo está balanceado para uma pessoa**. Uma pessoa
vê a tela inteira, lembra do turno passado e joga pelo terreno; a IA pontua um
turno por vez. A taxa daqui é sinal de deslocamento, não veredito de dificuldade.

## Limpeza — o que fica no repositorio e o que nao fica (25/08/2026)

O dono autorizou apagar arquivo inutil, e foram 60 MB. Vale a regra que sobrou,
mais do que a lista.

**`capturas/` guarda so o que uma ferramenta REGENERA.** Sobraram as folhas de
contato (`folha_*.png`) e duas capturas citadas por nome em `EQUIPE.md`. Saíram
134 capturas avulsas — comparacoes antes/depois de layouts ja resolvidos, tiras
de orbita de camera, provas de tela de frentes fechadas. Todas eram prova de uma
discussao que ja acabou, e nenhuma era regeneravel: quem as tirou tirou a mao.

O criterio nao e nostalgia, e uso: uma captura que ninguem cita e que nenhuma
ferramenta refaz e um arquivo que ninguem vai abrir de novo e que todo mundo tem
medo de apagar.

**`art/importado_1x/` guarda so os OITO gabaritos de bicho.** Eram 182 arquivos;
174 nao eram lidos por nada. Os `ALVO` do cortador ja estao medidos e escritos
como constantes, e os herois nao passam pela conferencia de ordem — entao as
celulas 1x deles nao serviam a nada alem de parecer importantes.

**Tambem saiu:** `scripts/core/TurnQueue.gd`, cuja unica mencao no projeto
inteiro era a propria declaracao `class_name` (o `BattleManager` diz, em
comentario, que nao ha ordem de turno fixa — a fila morreu com o sistema de
Stamina); 11 arquivos `.import` orfaos na raiz, apontando para PNGs que ja nao
existiam; e ~30 `*.log` de depuracao.

**O que NAO saiu, e por que:** `BattleTest.gd`, `_prova_layout.gd` e
`ConfereElenco.gd` pareciam orfaos numa varredura por referencia, e nao sao —
os tres sao `extends SceneTree`, rodados por `godot --headless --script`. Nao
ter quem os referencie e o normal deles. Foi por isso que a varredura automatica
nao decidiu nada sozinha: **"ninguem referencia" e uma pergunta, nao uma
resposta.**

## As poses foram MEDIDAS em jogo (25/08/2026)

A frente 6 construiu um simulador para fechar uma pendencia declarada dela, e
achou conteudo morto no proprio trabalho do dia: a lentidao cortava AGI,
disparava 733 vezes em cem batalhas e deslocava o resultado em ZERO. Copiei o
instrumento para a pergunta equivalente aqui — `tools/MedirPoses.tscn`.

A justificativa das onze poses novas era a frase *"nenhuma e enfeite: cada uma
tem um evento com nome no codigo atras dela"*. **Isso era afirmacao, nao
medicao.** Um evento pode ter nome, ter teste verde e nunca acontecer numa
partida; a suite prova que o desenho existe e difere do parado, e nao pode
provar que o jogo chega a pedi-lo.

200 batalhas, IA dos dois lados, 6767 turnos:

| pose | por batalha | contexto |
|---|---|---|
| escalada (sobe degrau) | **7,16** | 40% dos movimentos |
| derrota (unidade caiu) | **4,00** | toda batalha |
| golpe esticado (critico) | **2,84** | 13,4% dos acertos |
| corrida (rota >= 4 casas) | **1,88** | 10,4% dos movimentos |
| esquiva (golpe errou) | **0,72** | 3,4% dos golpes |
| guarda (Muralha) | **0** | — |
| usar item | **0** | — |

Cinco das sete aparecem, e a escalada — que eu tinha tratado como caso de borda
e quase nao compensei no desenho — e a MAIS frequente das sete. O estiramento da
placa na subida, que entrou como remendo para a arte desenhada, acabou sendo o
detalhe mais visto.

### As duas linhas zeradas nao sao a mesma coisa

**`usar item` e ponto cego do medidor, nao conteudo morto.** A IA nao tem acao
de item; item e acao de menu, e quem abre menu e gente. Essa linha so se decide
jogando de verdade. Registrar zero aqui como "pose morta" seria o mesmo erro que
o dia inteiro combateu: a checagem devolve o resultado por um motivo que nao e o
que se esta medindo.

**`guarda` e achado.** Sob esta IA, quem tem Muralha nunca termina o turno na
casa em que comecou — 1198 turnos, zero. A pose nao aparece em partida jogada
pela maquina.

E aqui eu quase escrevi mais do que o instrumento mostra. A primeira versao do
relatorio afirmava que a unidade *fica parada e mesmo assim nao conta como
guarda*, apontando para `atacar()` e `usar_habilidade()`, que fazem
`atual.moved = true` sem ninguem sair do lugar — o que, com o traco valendo
`not alvo.moved`, faria atacar parado cancelar o bonus. **A medicao nao mostra
isso**: como a IA nunca fica parada, as duas causas ficam indistinguiveis. E
leitura de codigo, e esta registrada como SUSPEITA para a frente de combate
confirmar, nao como resultado.

## Frente 6 — a Muralha estava morta, e nenhum teste podia saber

A frente de arte mediu a frequência das poses em 200 batalhas e uma delas deu
zero: a postura de guarda, que depende do traço MURALHA do Kobbin. 1198 turnos
dele, nenhum em guarda. A leitura de código dela levantou a suspeita; a medição
não conseguia distinguir as causas, e ela registrou isso como suspeita em vez de
achado. Estava certa nos dois pontos.

### O que estava quebrado

`moved` significava duas coisas ao mesmo tempo:

- **"o movimento desta rodada foi gasto"** — que é o que fecha o turno, e é
  gasto por atacar, por conjurar e por Aguardar;
- **"a unidade mudou de casa"** — que é o que o traço precisa saber.

A Muralha lia `not moved`. Como o inimigo ataca DEPOIS do turno do Kobbin, e
`moved` já é verdadeiro nessa altura, **o bônus nunca estava ligado na hora em
que precisava estar.** Pior: *Aguardar* — o comando cujo propósito inteiro é
segurar posição — também o cancelava. O traço que define o jeito de jogar o
personagem valia zero em cem por cento das batalhas.

Agora são dois campos. `andou` só vira verdadeiro em `mover_para`, o único lugar
do jogo em que uma unidade anda por vontade própria, e só zera em
`iniciar_turno` — precisa continuar valendo durante os turnos dos outros, que é
quando a Muralha é lida.

### Por que a suíte não pegava

Havia um teste chamado "Muralha (Kobbin) defende mais parado que andando", e ele
passava. Ele fazia `parado.moved = false` e `andou.moved = true` **na mão**.

Escrever o estado à mão pula exatamente a parte que estava quebrada. O teste
perguntava o que a fórmula faz com `moved`, e nunca perguntava se `moved`
significa o que o traço precisa que ele signifique. Reescrito: um Kobbin
**Aguarda** e o outro **anda**, pelos métodos que o jogo usa. Conferido por
reversão — com `not alvo.moved` de volta, ele reprova.

É a terceira vez no mesmo dia que a mesma família de defeito aparece: uma
checagem que devolve o resultado esperado por um motivo que não é o que se está
medindo.

### E a IA precisava saber que o traço existe

Consertado o traço, faltava a IA usá-lo. `_desconto_de_ficar` não é um bônus
escrito à mão para quem tem MURALHA — ele **pergunta à conta de dano** quanto a
unidade levaria parada e quanto levaria depois de andar, e usa a razão. Qualquer
regra futura que dependa de ter andado entra sozinha. Para o Kobbin dá 0,25–0,29;
para o resto do elenco e todo o bestiário dá 1,0.

Junto veio uma linha pequena que faltava: **empate fica parado.** Sem ela, um
tile que pontua exatamente igual ao de origem ganhava só por vir antes na lista,
e a unidade andava para o lado sem ganhar nada — andar tem custo invisível, e um
bando se remexendo sem motivo é como uma IA parece burra mesmo escolhendo bem.

### Medido depois

Em 25 batalhas, 231 turnos do Kobbin: **31 terminados sem sair da casa, todos os
31 com inimigo ao alcance.** Antes eram zero em 719.

E a mesma medição mostra o tamanho do defeito antigo: rodando o medidor de poses
da frente de arte, "parado de fato" dá 85 e "sem `moved`" dá 29. A diferença de
56 turnos é exatamente o Kobbin parado atacando — parado, e sem o bônus.

### Adendo — o zero da guarda era defeito de regra, e a roster muda tudo

Duas correcoes no `MedirPoses` depois que a frente 6 leu o relatorio.

**1. O medidor lia o campo errado, e o jogo tambem.** A suspeita que eu tinha
registrado como leitura de codigo — `moved` conflacionando "andou" com "gastou o
movimento" — procedia, e era pior: **AGUARDAR tambem marcava `moved`**, ou seja,
o comando cujo proposito inteiro e segurar posicao cancelava o bonus da Muralha.
Como o inimigo ataca depois do turno do Kobbin, quando `moved` ja era verdadeiro
por qualquer motivo, **o traco valia zero em 100% das batalhas** — para a IA e
para o jogador humano igual.

A frente 6 separou um campo `andou`, que so vira verdadeiro em `mover_para`.
`TacticalCombat` e `TacticsScene._marcar_guarda` passaram a le-lo, e o medidor
tambem.

O sinal que denuncia esse tipo de defeito esta agora fixo no relatorio: a guarda
e medida DUAS vezes, pela regra (`not andou`) e pela grade (mesma casa no fim e
no comeco). **Os dois numeros tem de bater.** Com o campo antigo davam 29 contra
85 — os 56 de diferenca eram o Kobbin parado ATACANDO, contado como se tivesse
andado. Hoje dao o mesmo numero. As duas linhas nao medem a pose: medem uma a
outra.

**2. Um roster so e uma resposta errada com cara de certa.** O mesmo jogo, a
mesma IA e a mesma pose dao resultados opostos conforme quantos inimigos entram:

| pose | 3 x 4 (em desvantagem) | 3 x 3 (parelho) |
|---|---|---|
| escalada | 7,17 | 9,98 |
| corrida | 1,86 | 4,08 |
| golpe critico | 2,98 | 5,61 |
| derrota | 4,00 | 3,04 |
| esquiva | 0,74 | 1,04 |
| **guarda** | **0** | **1,22** |

Em desvantagem numerica o tanque passa a batalha perseguindo e nunca segura
posicao. A diferenca entre "conteudo morto" e "pose comum" estava so na roster.
Por isso o instrumento passou a rodar os DOIS cenarios e mostrar a faixa, em vez
de escolher um: uma pose que aparece num roster e some noutro e informacao sobre
o jogo, nao ruido a ser resolvido tirando a media.

## Frente 6 — ninguém gira, a troca ficou alcançável, e o bestiário tem duas jogadas

### Girar: o que ainda girava era o movimento

A câmera já não virava ninguém — provado por captura nos quatro ângulos
(`capturas/_giro/g0..g3.png`: mesmo campo, 90° de diferença por foto, desenhos
idênticos). O que sobrava girando era o passo:

- `UnitSprite3D._virar_para_passo` **foi removida.** Virava a cada passo, e num
  caminho que contorna obstáculo isso era o personagem rodopiando entre quatro
  desenhos enquanto anda.
- `mover_para` **não vira mais ao chegar.** Já virou duas vezes por conta própria
  ali — primeiro para a frente do último passo, depois para o oponente mais
  perto. As duas eram o motor decidindo uma coisa que decide dano.

A direção agora muda em um lugar só: `Estado.ENCARAR`, no fim do turno, por quem
joga. A única exceção é o próprio ataque, que vira para o alvo — é a ação, e o
passo de escolher a direção vem logo depois dela.

O teste que dizia "depois de andar continua encarando" foi reescrito para cobrar
o contrário, que é a regra de agora. Deixá-lo passando por acaso — andar na
direção de quem se encara mantém o produto escalar positivo — seria um teste
mentindo sobre o que garante.

### A troca em campo era inalcançável

`pode_substituir` exigia `fase == Fase.MOVER` e `not moved`. O único lugar do
jogo que oferece "Trocar" é o menu de ações, e para o menu abrir a unidade passa
por `mover_para` — que muda a fase para `MENU` e marca `moved`. **As duas
condições falhavam exatamente no único instante em que alguém podia perguntar por
elas.** O item ficava cinza para sempre, com a nota "no início do turno"
descrevendo um estado inalcançável.

Agora a pergunta é sobre o que a unidade FEZ, e não sobre em que tela o jogador
está: aberta enquanto não tiver `andou` nem `acted`. Fecha depois de caminhar,
porque aí o substituto apareceria no fim de uma caminhada que não foi dele.

Havia teste, e ele passava — chamava `pode_substituir` logo no início do turno,
com a fase certa por acidente, sem nunca percorrer o menu. **Quinta aparição no
mesmo dia da mesma família: uma checagem que devolve o resultado esperado por um
motivo que não é o que se está medindo.** O novo percorre o caminho do jogador.

### Bestiário: duas jogadas por família

Cada família tinha um truque só, e todo bicho dela usava aquele truque a batalha
inteira. `TacticalSkillbook.SEGUNDO` dá a cada uma a segunda, montada para que a
escolha exista: **um de perto e um de longe**, ou **um em alvo único e um em
área**. Duas habilidades que servem à mesma situação são uma só com dois nomes —
e há teste cobrando que nenhum par cubra a mesma faixa de alcance com a mesma
forma.

O MP passou a ser dimensionado pela habilidade **mais cara**, não pela primeira:
dimensionar pela barata deixaria a cara inalcançável, e o bicho carregaria um
truque que nunca poderia usar.

A IA precisou aprender a escolher — usava `habilidade_de`, que devolve uma só.
Agora pontua todas as utilizáveis por tile e por alvo.

Quatro famílias ganharam condição no golpe (Wyrm queima, Trapaceiro envenena,
Espírito atrasa, Geleiforme fragiliza) e três das novas também. Medido em 40
batalhas contra Eco + Trapaceiro + Wyrm: Lentidão 350, Fragilidade 156,
Queimadura 50, Veneno 40. Antes o bestiário não aplicava condição nenhuma.

## Frente C — o mundo: vinte campos, doze regioes, quatro meios (25/08/2026)

Pedido do dono: mapa-mundi, um castelo, ~20 cenarios variados, ligacoes entre
eles e mecanicas de travessia. Referencias: Arc the Lad III, Grandia 3, FF7.

### O que ja existia, e o que nao existia

Existiam SEIS campos em `TerrainMaps` e SEIS biomas no `TerrainBuilder`. **Nao
existia mapa-mundi nem ligacao entre cenarios**: os campos eram avulsos,
escolhidos por id. Ligacao e travessia sao sistema novo, nao dado novo — e foi
por isso que a frente de combate foi consultada ANTES de comecar, e nao depois.

### Os catorze campos novos

Cada um continua respondendo a mesma pergunta de sempre: **que escolha o
jogador faz no primeiro turno?** Um campo que nao faz pergunta e decoracao.

Foram desenhados com `tools/confere_campos.py`, que espelha as regras de
`CenariosTests` fora do Godot. Nao substitui a suite — o campo so entra depois
de passar LA —, mas cada volta pelo motor custa quarenta segundos e um campo de
vinte linhas erra cinco vezes antes de fechar. O laco rapido achou, entre
outros, uma escarpa em que o topo era ILHA: usei `2` e `3` como parede
decorativa esquecendo que altura e PISO CAMINHAVEL, entao o cume existia e
ninguem chegava nele.

### A regra do bioma mudou, e uma falha calada foi fechada

Era `biomas.size() == ORDEM.size()`: um bioma proprio por campo. Fazia sentido
com seis; com vinte, obrigaria vinte paletas e — pior — proibiria a coisa certa,
que e dois campos da mesma regiao parecerem a mesma regiao. Hoje a regra e que a
paleta EXISTA, e a distincao entre campos continua sendo cobrada onde ela
importa: o perfil de terreno.

E entrou a checagem que faltava: `TerrainBuilder._escolher_bioma` cai no bioma
padrao quando o id nao existe, **em silencio**. Um bioma escrito errado montava
a geleira com as cores de ruina e nada avisava. Conferido revertendo.

### O mundo

Doze regioes, treze rotas, quatro meios de travessia. Das referencias veio uma
metade de cada:

- **Arc the Lad III** — nao se anda livre: escolhe-se um destino e paga-se a
  viagem. Casa com um tatico, onde cada passo dentro do combate e contado.
- **FF7** — o mundo abre por CAPACIDADE, nao por permissao. Dai vem o `meio`.

A diferenca deliberada para o FF7: la o meio e um veiculo da historia; aqui ele
e ganho VENCENDO UM CAMPO. Assim a progressao do mundo e a mesma coisa que a
progressao do jogo, e nao existe estado "tenho o barco e nao lutei nada".

    barca  <- vencer porto (Selane, o inicio)
    corda  <- vencer escarpa (Kernvalt, alcancavel a pe)
    tunel  <- vencer cripta (Castelo, alcancavel por corda)

### O teste que justifica o sistema sozinho

Um grafo com portoes esconde um defeito melhor que qualquer outra estrutura
deste projeto: **se o meio que abre uma regiao so puder ser ganho DENTRO dela, o
mundo tranca — em silencio.** O jogo roda, a regiao existe, a tela desenha o
ponto, e ninguem nunca chega la. Nao da para ver isso lendo a tabela de rotas.

`MundoMapa.regioes_trancadas` simula a campanha inteira: alcanca o que da, vence
tudo que alcancou, ve se abriu mais, repete ate parar. Conferido revertendo —
pondo o `tunel` para ser ganho na Mina, que so se alcanca por tunel, o teste
reprova com "inalcancaveis: corvan".

### Onde o progresso mora

No mesmo `user://loadout.json` do `PartyLoadout`, sob a chave `mundo`, a pedido
da frente de combate: dois arquivos de save e como dois sistemas de progressao
nascem. E com a mesma tolerancia — chave faltando, tipo errado e **regiao que
sumiu do mundo** caem no comeco da campanha, um caso por vez.

A provisao NAO foi para o `Inventory`, e a sugestao de por la era boa. O motivo
de nao ir: o `Inventory` e a bolsa de BATALHA, e tudo que entra nele vira opcao
do menu de item via `como_habilidade`. Uma provisao de estrada apareceria no
meio do combate como algo para usar num inimigo.

### Para conferir

    godot --headless --path . res://tools/FolhaMundo.tscn

Sai em `capturas/folha_mundo.png` mais o mundo escrito no terminal. A cor da
rota e o meio; o numero dentro do ponto e quantas batalhas a regiao tem. O teste
prova que o mundo ABRE; a imagem e o unico jeito de julgar se ele e bem
desenhado — se tudo depende de um gargalo, se metade das regioes e folha de
arvore, se a ordem faz sentido geografico.

### A tela do mapa-mundi (25/08/2026)

`scripts/ui/MundoScreen.gd`. Desenha o grafo, lista as batalhas da regiao e os
destinos, e devolve por sinal o que o jogador escolheu. **Nao decide nada**: a
regra de quem pode viajar para onde mora em `ProgressoMundo.destinos()`, porque
se a tela decidisse a mesma pergunta teria duas respostas no projeto.

A decisao de interface que importa: **destino que o grupo ainda nao alcanca
aparece assim mesmo, apagado e com o MOTIVO escrito.** Nao e enfeite. Um mapa
que esconde o que ainda nao da para alcancar nao e um mapa, e um corredor — o
jogador nao tem como saber que existe um lugar do outro lado do canal, e muito
menos que precisa de uma barca. Esconder tambem apagaria a unica coisa que da
sentido a vencer o Porto de Selane. E a mesma regra que o menu de batalha ja
segue ("item desabilitado sempre diz POR QUE"), e vale mais aqui, onde a
distancia entre ver e poder e a progressao inteira.

Rota cujo meio o grupo ainda nao tem sai fina e translucida no grafo: da para
ver que o caminho existe sem ele parecer disponivel.

Entrou na `scripts/ui/_prova_layout.gd` junto com as outras telas — passa em
1280x720, 1920x1080 e 720x1280. E a tela com mais texto variavel do jogo (nome
de regiao, nome de rota e o motivo de cada destino fechado, tudo numa coluna
que encolhe), entao era a que mais precisava da prova.

**Ainda nao esta ligada ao fluxo do jogo.** Ela abre, desenha, viaja e emite
`entrar_no_campo`, mas ninguem a chama ainda: quem amarra acampamento →
preparacao → batalha e cena compartilhada, e a ligacao vai junto com a proxima
passada.

## Frente 6 — existir e ser escolhido são perguntas diferentes

Dei ao bestiário um segundo golpe por família, escrevi um teste cobrando que os
dois existem e que cobrem situações diferentes, e o teste passou. Depois medi.

`tools/Simulacao.gd` ganhou um contador do que a IA **escolhe** em campo, e uma
linha que denuncia o que foi oferecido e nunca usado. Em 40 batalhas contra
quatro famílias:

```
OFERECIDA E NUNCA ESCOLHIDA: Fechar, Bote Torto
```

### "Fechar" era um buraco estrutural

O laço de pontuação da IA percorre os **oponentes**. Uma habilidade que a unidade
usa em si mesma — o Guardião de Pedra se blindando — nunca encontrava um alvo
contra quem ser pontuada, então nunca valia nada, então nunca era escolhida.
Vale para qualquer buff próprio que entre no futuro, não só para esta.

Corrigido com um ramo próprio em `_avaliar`, que vale menos que atacar de
propósito (55% do peso de atacar): um tanque que passa a batalha se blindando é
tão sem graça de enfrentar quanto um que só bate. Ela ganha quando bater não é
opção. Depois do conserto: **40 usos onde havia zero.**

O teste novo foi conferido por reversão — desligado o ramo, ele reprova com
"escolheu aguardar".

### "Bote Torto" continua quase morto, e a causa é boa

Foi de 0 para 1 uso. A causa não é a habilidade: é que o Trapaceiro **agora evita
o corpo a corpo**, porque o mapa de ameaça o ensinou a não se enfiar no alcance
de quem bate mais forte que ele. Um ladino frágil preferir a distância é
comportamento certo — o que ficou errado foi dar a ele uma habilidade que só
funciona colado.

Fica registrado como número, não consertado por palpite. Trocar o alcance dela
ou o peso da ameaça é ajuste de design, e mexer nos dois às cegas apagaria a
única coisa que a medição diz com clareza.

### O que o instrumento não responde

Foi escrito no cabeçalho dele, seguindo a regra que veio da frente de cenários:
ele conta turnos, vitórias e escolhas, e é só isso que sabe. Não diz se a batalha
é divertida, se a animação lê, nem se o jogador entende por que perdeu. **Verde
ali não é licença para não jogar.**

---

# Reorganização — 30/08/2026: cinco divisões e um diretor

O cliente refez a estrutura de novo. Saem as oito frentes por assunto; entram
**cinco divisões e uma direção**. A mudança de eixo é de comunicação, não de
trabalho: antes nenhuma frente falava com outra e tudo passava pela cabeça.
Agora **as divisões conversam entre si e devem conversar** — o que passa pela
direção é a entrega, não a dúvida.

## A Direção (D0)

A direção é a única que fala com o cliente. Todas as cinco divisões reportam a
ela e nenhuma reporta ao cliente direto.

O que a direção faz, e só ela:

1. **Confere** cada entrega contra as seis perguntas do líder (abaixo). Entrega
   que não passa volta para a divisão com o defeito nomeado, não com elogio.
2. **É dona dos arquivos compartilhados.** Divisão que precisa de mudança neles
   descreve a mudança no relatório; a direção aplica.
3. **Resolve conflito** quando duas divisões querem a mesma coisa de formas
   incompatíveis. A decisão vira regra escrita aqui, não acordo verbal.
4. **Faz a junção final** e roda a suíte inteira antes de qualquer pausa.
5. **Marca a pausa** de ~60 minutos e entrega ao cliente o que testar.

A direção é executada pela sessão principal do Claude Code, que faz uma passada
por divisão em sequência — autorização do cliente de 25/08/2026, mantida.
Nenhuma passada começa antes de a anterior estar verde.

### As seis perguntas (herdadas, inalteradas)

1. isso parece RPG tático retrô bem trabalhado?
2. combina em escala e linguagem sem copiar nada?
3. está bonito? — *julgado em folha de contato ampliada, nunca na captura*
4. está funcional? — *suíte verde, e a suíte tem de medir a coisa certa*
5. está divertido? — *há decisão, ou só um caminho certo?*
6. melhora a experiência do jogador?

## As cinco divisões

As três frentes que ficaram fora da lista do cliente foram **absorvidas** por
quem mais se encaixa, e a razão está escrita: nenhuma fica sem dono.

| # | Divisão | Assunto | Absorveu |
|---|---|---|---|
| **1** | **Layout de Batalha** | HUD, menus, cursor, alcance, alvo, leitura da tela em combate | — |
| **2** | **Balanço** | inimigos e protagonistas, HP/ATK/DEF/EXP/BP, papéis, chefes | **Árvore de Habilidades** e **Armas** |
| **3** | **Mundo** | terreno, mapas táticos, mapa-múndi, regiões, travessia, câmera de cenário, luz | — |
| **4** | **NPCs** | gente que não luta: arte, identidade e o sistema de diálogo | — |
| **5** | **Personagens** | os 16: sprite, retrato, silhueta, polimento da arte importada | **Animações** |

**Por que Árvore e Armas foram para Balanço.** As três tratam da mesma coisa
vista de ângulos diferentes: a economia de escolha do jogador. Um nó de árvore
que dá +8 ATK e uma arma que dá +8 ATK são o mesmo número disputando o mesmo
espaço, e o EXP do bicho é o que paga os dois. Separá-las foi o que deixou
`mmp = 0` em oito famílias de inimigo sem ninguém notar.

**Por que Animações foi para Personagens.** Animação aqui não é sistema, é
desenho: são quadros do mesmo boneco. Quem desenha a pose parada é quem tem de
desenhar a pose de golpe, ou os pés saem do lugar entre uma e outra.

### Divisão 1 — Layout de Batalha

Possui: `scripts/tactics3d/TacticsHUD.gd`, `StatusPanel.gd`, `TileOverlay.gd`,
`scripts/ui/*`.

Pendência herdada: **alinhamento da arma no HUD** (frente 3 antiga).

Regra que continua valendo: filho de `Container` não recebe `position` nem
`size` à mão. Layout responsivo é aninhamento de container com `size_flags`.

### Divisão 2 — Balanço

Possui: `scripts/tactics/Bestiario.gd`, `scripts/progression/*`,
`scripts/tactics/BuildLibrary.gd`, `TacticalBuild.gd`, `data/**` dos bichos,
`tests/BalancoTests.gd`, `tests/ProgressionTests.gd`, e — acrescentado em
30/08/2026 — `scripts/tactics/Condicoes.gd`. Condicao e economia de escolha
como qualquer outro numero; o arquivo tinha ficado sem dono na lista original,
e arquivo sem dono e o que gera pedido de permissao no meio do trabalho.

Pendência herdada, e é a maior do projeto: **as 16 árvores de habilidade**. Há
59 nós genéricos; nenhuma árvore pessoal.

Regras que já custaram caro e não se renegociam:
- recompensa se **calcula** (`Bestiario.exp_de`), não se digita;
- a régua mede pela **melhor** das duas vias, física e mágica;
- papel é promessa e promessa se **cobra** por teste (`Bestiario.PROMESSAS`);
- **etiqueta não é comportamento**: papel novo precisa de desvio em `TacticsAI`;
- ritmo alvo: 2 batalhas por nível, faixa aceita de 1,5 a 4.

### Divisão 3 — Mundo

Possui: `scripts/tactics3d/TerrainBuilder.gd`, `LowPoly.gd`, `TacticsCamera.gd`,
`PSXMaterial.gd`, `RetroTexture.gd`, `scripts/tactics/TerrainMaps.gd`, e as
telas de mapa-múndi.

Estado: 20 campos, 12 regiões, 4 meios de travessia, tela de mapa entregue.

Regras de geometria: `SurfaceTool` é o padrão (malha montada uma vez).
`MultiMesh` para vegetação, lembrando que **não há culling por instância** — o
conjunto inteiro desenha ou não desenha, então divida por região.

### Divisão 4 — NPCs

Território novo: não existe NPC, nem diálogo, nem cena fora de batalha no
projeto hoje. Possuirá `scripts/npc/*`, `scenes/vila/*`, `data/dialogos/*`.

Escopo aprovado: **arte + sistema de diálogo**, com uma cena de vila/hub
navegável. Loja e missão ficam fora desta rodada.

O que a pesquisa de RPGs de PS1 já fixou como convenção a seguir:
- **caixa de diálogo em camada acima do cenário**, borda visível, fundo opaco
  ou levemente translúcido — a leitura vem antes do efeito;
- **nome de quem fala identificado** na caixa (convenção desde Final Fantasy II,
  1988) — sem isso o jogador perde o fio numa roda de três NPCs;
- **indicador de "há mais texto"** — o triângulo do Dragon Quest II. Sem ele o
  jogador não sabe se aperta ou se a fala acabou;
- **efeito de máquina de escrever com avanço por botão**: o texto entra letra a
  letra, mas quem lê rápido pula a animação e vê o bloco inteiro. Nunca prender
  o leitor rápido na animação;
- **pausa por código de controle** dentro da fala (ordem de 15 quadros para um
  quarto de segundo) para dar ritmo, não para atrasar.

Isso é convenção de gênero, não asset de ninguém: forma da caixa, fonte e
moldura são desenho original deste projeto.

### Divisão 5 — Personagens

Possui: `scripts/tactics3d/SpriteFactory.gd`, `CharacterModel3D.gd`, `Pixel.gd`,
`UnitSprite3D.gd`, `CharacterAtlas.gd`, `BattleFX.gd`, `tools/Folha*.gd`.

Pendência herdada: **animações** — golpe está medido do vídeo; magia, dano e
vitória continuam simples.

Ordem do cliente para a arte importada: **polir o que já tem**, não refazer.
As duas folhas entregues são ilustrações DE folhas de sprite (sem alfa, sem
grade regular, com ruído de compressão) — o recorte por inundação de borda está
descrito na seção de 25/08 e continua sendo o caminho.

Regras que ficam: arte desenhada ganha, o gerador cobre o resto; arma equipada
derruba a arte desenhada e volta para o boneco gerado; **o retrato não cede**.

## Como se commita — regra de 30/08/2026

**`git add` só com caminhos nomeados. Nunca `git add -A` nem `git add .`**

A árvore é usada por mais de uma sessão ao mesmo tempo. Um `add -A` levou
trabalho de duas outras divisões dentro de um commit chamado "5.2", mais uma
sonda que a Direção tinha deixado de fora de propósito. Nada quebrou — estava
tudo verde —, mas o commit passou a mentir sobre o que é, e quem for procurar
essa mudança daqui a um ano vai procurar no lugar errado.

Quando isso acontecer: **não reescrever histórico.** Numa árvore que outras
sessões estão usando, reescrever custa a todo mundo agora para economizar a uma
pessoa depois. Corrige-se com um commit seguinte que separa o que dá para
separar, e diz-se o que aconteceu.

## Arquivos compartilhados — só a Direção edita

- `scenes/tactics/TacticsScene.gd` e `.tscn`
- `project.godot`
- `scripts/tactics/TacticalUnit.gd`, `TacticsBattle.gd`, `TacticalCombat.gd`,
  `UnitFactory.gd`, `Identidades.gd`, `GridPathfinder.gd`, `BattleGrid.gd`
- `tests/TacticsTests.gd`

## Como as divisões conversam entre si

Novo nesta reorganização, e é o ponto do cliente: **dúvida não sobe, atravessa**.
A divisão que tem dúvida consulta diretamente a divisão dona do assunto. O que
sobe para a direção é o resultado, e o pedido de mudança em arquivo alheio.

Os pares que já se sabe que precisam conversar, e sobre o quê:

| Par | O contrato entre elas |
|---|---|
| Personagens ↔ Layout | onde ficam os pés do sprite, e qual retrato o HUD lê |
| Balanço ↔ Layout | que número a tela precisa mostrar para a escolha ter sentido |
| Balanço ↔ Personagens | habilidade nova exige animação; animação sem número é enfeite |
| Mundo ↔ Layout | a câmera não pode esconder o painel, e o painel não pode tapar o alvo |
| Mundo ↔ NPCs | onde as vilas ficam no mapa, e como se entra nelas |
| NPCs ↔ Personagens | o NPC e o herói têm de ser da mesma mão: escala, paleta, contorno |
| NPCs ↔ Balanço | o que o NPC promete de recompensa tem de existir na conta |

Regra dura: **conversa não autoriza escrita**. Combinar com a divisão vizinha
não dá permissão de editar o arquivo dela. O pedido vai no relatório.

## Cadência de pausa — acordo de 30/08/2026

A cada **~60 minutos** a direção para no **primeiro ponto de entrega seguro**
depois disso. Ponto seguro é: o jogo abre, a suíte roda verde, e nenhum arquivo
está pela metade. Nunca parar no meio de um arquivo só porque deu a hora.

Em cada pausa a direção entrega:
1. o que cada divisão fez na hora;
2. **o que testar**, passo a passo, e o que deve aparecer na tela;
3. o que ficou pendente e por quê.

O trabalho só recomeça quando o cliente mandar.

## Referência: Arc the Lad III

O cliente pediu que tudo se baseie nos modelos de Arc the Lad III. A regra 2 do
projeto continua de pé e não conflita com isso, desde que se entenda o que
"basear" significa aqui:

**Entra:** proporção do boneco na tela, escala do personagem contra o cenário,
altura e ângulo da câmera tática, ritmo de turno, densidade de informação no
HUD, leitura de grade, cadência de fala.

**Não entra:** sprite, retrato, cenário, ícone, nome, texto, logo, trilha, nome
de habilidade, nome de item, nome de região. Nada de Arc the Lad III, Chrono
Cross ou Final Fantasy X, nem redesenhado por cima.

O motivo é o mesmo de sempre: **o jogo pode ser publicado.**

## Divisão 5 — 2.2, a folha onde a arte se julga (e o 2.1 medido nela)

`tools/FolhaPolimento.gd` — os dezesseis ampliados sobre uma régua. As outras
folhas perguntam "cada um é diferente do outro?" e "este gesto se distingue do
parado?". Esta pergunta a do item 2.1: **pisam na mesma linha e têm a mesma
altura?** — e responde com número, não com impressão.

```
godot --headless --path . res://tools/FolhaPolimento.tscn -- --vista perfil --zoom 5
```

### O que ela achou

**Pés: os dezesseis a zero.** Em frente, perfil e costas. O recortador já ancora
pelos pés, então essa parte do 2.1 estava feita antes de eu chegar — e agora há
como provar, em vez de supor.

**Altura: uma exceção.** Vicent sai 5,6% mais baixa de perfil. É desenho, não
recorte (a pose dela é encolhida); fica registrado como decisão de arte, não
como defeito de corte.

**Contorno: sujo nos dezesseis, e agora limpo.** De 5 a 27 cacos soltos e de 52 a
103 pixels de franja fantasma por herói. Corrigido em `corta_folhas.py` com
`limpar_franja`, e o resultado é **zero em todas as três vistas**.

### Três iterações perdidas pelo mesmo erro, e ele é meu

O conserto certo levou quatro tentativas, e as três primeiras falharam sempre
pela mesma razão. Vale escrito porque é a regra do dia aplicada a mim:

1. **Limpei antes de reamostrar.** Rodei o corte inteiro e a medição voltou
   idêntica ao pixel. `encaixar` reescala, e reamostrar INVENTA meio alfa: eu
   estava limpando o que seria jogado fora. **A última palavra sobre a borda tem
   de vir depois da última reamostragem.**
2. **Limiar diferente nos dois lados.** O disco dizia zero fantasma e a folha
   dizia cinquenta. O limpador usava 200/255 e a folha usava 0,9.
3. **Vizinhança diferente nos dois lados** — duas vezes, na franja e na ilha. O
   limpador liga diagonais, a folha não ligava. Um par de pixels preso ao corpo
   pela quina era corpo para um e caco solto para o outro.

Nos três casos eu cheguei a suspeitar do importador do Godot antes de desconfiar
de mim. A regra que fica: **quando dois instrumentos meus discordam, o primeiro
suspeito é a definição, não o mundo.** E o corolário do dia continua valendo —
número idêntico depois de uma mudança é sinal de que a mudança não está no
caminho.

### O que a folha não responde

Se a arte é BOA. Ela mede alinhamento, escala e sujeira de borda, que são
propriedades geométricas. Não diz se o rosto lê, se a paleta combina, nem se a
silhueta é reconhecível a quarenta pixels. **Verde ali não é licença para não
olhar a imagem.**

## Divisão 5 — 2.3: três gestos que estavam parados, e o instrumento que não olhava

Antes de animar, contei. Imagens DISTINTAS por bytes, nos dezesseis e nas três
vistas:

```
magia    4 poses na tabela  ->  2 imagens
dano     2 poses            ->  1 imagem
vitória  1 pose             ->  1 imagem
```

A tabela de tempos da magia gastava quatro passos e o olho via dois. O "segundo
quadro, mais brando" do dano era o primeiro de novo. E a comemoração era um
boneco parado **três segundos** — o último quadro de uma batalha ganha, o
momento mais importante do jogo e o mais imóvel.

**Ter pose na tabela e ter imagem na tela são coisas diferentes**, e só a
contagem separa as duas.

### O conserto não inventa desenho

Quando duas poses caem na mesma célula, a segunda ganha quadro derivado —
`respiro` desce o tronco, `passo` desce as pernas. Foi assim que a caminhada
ganhou o terceiro quadro, e é a mesma gramática. `conjura_b`, `magia_b`,
`dano_b` e o novo `vitoria_b` entraram em `DERIVADA`.

Dois consertos de fundo vieram junto:

- **O socorro estava achatando o par.** Quando falta a célula de dano — oito dos
  dezesseis —, `SOCORRO` sobrescrevia a derivada, e `dano` e `dano_b` viravam a
  mesma imagem. O socorro existe para quem não tem o desenho ter alguma reação;
  achatando os dois quadros num só, devolvia o defeito que veio consertar. Agora
  o segundo quadro recebe `cambaleio_b`, a versão branda: o corpo voltando.
- **Os tempos do dano viraram tabela** (`TEMPOS_DO_DANO`). Eram dois
  `definir_pose` soltos dentro de `apanhar()`, e é exatamente por isso que o
  defeito sobreviveu — a folha de conferência lê as tabelas, e o que está escrito
  à mão dentro de uma função está fora do alcance dela.

Depois: **magia 4/4, dano 2/2, vitória 2/2**, no pior caso dos dezesseis.

### O instrumento só acha defeito onde ele olha

`FolhaGolpe` cobria golpe e magia. Dano e vitória estavam fora do alcance dela, e
foi por isso que "vitória é uma imagem só" viveu sob conferência verde. Ela passou
a ler as **quatro** tabelas, iterando uma lista em vez de duas variáveis com nome
fixo — era essa a razão de acrescentar um gesto exigir mexer em três lugares.

E o alarme foi calibrado depois de sair errado: a primeira versão comparava as
imagens com o número de PASSOS e gritava em todo mundo, porque o golpe tem cinco
tempos e duas células de arte, e a vitória alterna dois quadros de propósito.
Passou a comparar com as poses distintas. **Alarme que dispara sempre é alarme
que se aprende a ignorar**, e aí ele deixa de servir no dia em que houver defeito.

`golpe 2/5` fica documentado no cabeçalho como esperado e por quê — a folha do
cliente tem uma célula de guarda e uma de golpe, e os cinco tempos são medidos do
vídeo e não se mexe.

## Divisão 5 — os seis remates que se confundiam, separados e medidos

Três famílias elementais inteiras — `chama`, `gelo` e `eco` — dividiam **o mesmo
ramo** em `BattleFX.habilidade`: mesmas formas, mesmos tempos, e só a cor
mudando. Com a rede crescendo, isso virou seis remates de seis pessoas diferentes
acendendo a mesma figura na mesma cor, em **24% dos esquadrões possíveis**
(1056 de 4368).

O conserto é de FORMA, não de cor — cor sozinha não separa nada em quarenta
pixels vistos de cima. Duas camadas:

1. **Cada família ganhou o seu gesto.** Brasa sobe (clarão alto, faíscas longas);
   gelo vem do chão (estilhaços e anéis rentes, nada na altura do peito); eco se
   espalha (só anéis em cascata, sem nenhum sólido — som não tem corpo, e a
   ausência de estilhaço é metade do que o separa).
2. **Dentro de um par que colide, a assinatura troca o sentido do movimento.**
   O incêndio do Bradesco é rasteiro; o forno do Alan sobe. A maré da Vicent
   sobe; o inverno da Niwa prende os pés. O coro da MV abre; o capítulo do
   Lucca **fecha** — é o único efeito do jogo que converge, e é por isso que ele
   não se confunde com nada: tudo o mais abre.

### Por que a identidade vive no FX e não na pose

Contei: **quinze dos dezesseis remates são área centrada num tile, e um só toca
corpo.** Nos quinze, o que o olho lê é o chão. A passada de pose é de duas
famílias de gesto mais um gesto próprio para o remate do Ronin — **15/1**, escrito
no código, porque sem a contagem a economia parece preguiça.

### O instrumento, e as quatro vezes que ele mentiu antes de servir

`tools/FolhaRemate.tscn` fotografa os dois de um par nos mesmos instantes e conta
quanto do que foi pintado eles não compartilham. Hoje: **81%, 91% e 74%** no pior
instante de cada par, contra um mínimo de 55%. Conferido por reversão — apontando
os dois do par de gelo para o mesmo efeito, cai para **1%** e reprova.

Chegar lá custou quatro erros, e os quatro são o mesmo erro:

1. **`SubViewport` com mundo próprio nunca desenhou.** Rodou, imprimiu 7%, 13% e
   15%, e os números pareciam plausíveis. A folha saiu transparente: eu media
   ruído entre dois quadros vazios. Se tivesse lido só o relatório, teria ido
   consertar um efeito que não tinha defeito.
2. **`await RenderingServer.frame_post_draw`** devolvia textura vazia. O
   `Snapshot` do projeto usa `process_frame` e funciona há meses — quando existe
   um caminho provado na casa, usar outro precisa de motivo.
3. **Raiz `Node` em vez de `Node3D`.** Sob um `Node` comum os `MeshInstance3D`
   não entram no mundo: a cena roda, nada dá erro, e a foto sai vazia. Achado
   fazendo **um** quadro numa cena de três linhas — quando um instrumento
   complicado não vê nada, o caminho é o instrumento mais simples possível, não
   mais uma hipótese.
4. **`blit_rect` falha calado com formatos diferentes**, e a folha saía em
   branco enquanto os números já estavam certos.

E, no fim, a calibragem: **o denominador media o palco.** Dividindo pela tela
inteira, um anel rasteiro contra uma coluna que sobe dava 5%, porque 90% do
quadro é fundo idêntico. Foi a folha em imagem que denunciou — os seis estavam
óbvios lado a lado enquanto o relatório dizia que não separavam. **Quando a
imagem e o número discordam assim, é o número que está respondendo outra
pergunta.**

## Divisão 5 — 2.4, a gramática de remate (e o mago que o ladino não era)

A metade que faltava do 2.4: o gesto de quem lança. Ao ir fazê-la, apareceu um
defeito de fundo que vale mais que a tarefa.

**`conjurar()` era chamada para TODA habilidade**, e metade delas é física. A
Ceifa do Léo, a Chuva de Flechas do Thauan, a Dança Curva do Bill — todas se
recolhiam sobre a arma baixa e ABRIAM os braços no alto, que é o gesto de quem
conjura. **Um ladino ceifando com pose de mago**, e ninguém tinha reparado porque
nenhum teste olha para qual animação toca.

Três gestos agora, e a contagem 15/1 explica por que três bastam: quinze dos
dezesseis remates são área centrada num tile, e neles o olho lê o chão.

| gesto | quando | total | assinatura |
|---|---|---|---|
| `conjurar` | habilidade mágica | 0,84 s | recolhe e abre |
| `varrer` | habilidade **física** | 1,02 s | **+27%** sobre o golpe |
| `misericordia` | só o remate do Ronin | 0,94 s | **pausa de 0,50 s** = 2,8× o preparo do golpe |

Os tempos do golpe medido no vídeo **não mudaram**: `TEMPOS_DA_VARREDURA` é outra
tabela, e a ordem do cliente sobre `TEMPOS_DO_GOLPE` continua intacta.

### Um bug que eu quase introduzi

A cena esperava **0,34 s** antes de soltar o efeito — um número escrito à mão,
casado com `conjurar()`. Com três gestos de durações diferentes isso vira um
número certo para um caso e errado para dois: na Misericórdia o golpe só sai aos
0,62 s, e o efeito teria estourado quase trinta centésimos **antes de a arma
descer**. Agora o instante é somado da própria tabela, então quem mexer num tempo
não precisa lembrar de vir mexer aqui.

### O que isto NÃO entrega, dito antes de perguntarem

`varredura 2/5` na folha de conferência: a varredura usa **as mesmas duas células
desenhadas** que o golpe. O que a separa é só o tempo — 27% mais longa, com a
varrida sustentada. Isso é o que "polir, não refazer" compra, e é honesto chamar
pelo nome: **dois remates físicos de pessoas diferentes têm o mesmo desenho e o
mesmo ritmo.** O que os separa é o efeito no chão, que é onde a identidade foi
colocada de propósito.

A Misericórdia é a exceção que lê sozinha, e não por sorte: meio segundo de arma
erguida e imobilidade é 2,8 vezes o preparo do golpe comum. **A pausa é o gesto** —
é o que separa executar de bater.
