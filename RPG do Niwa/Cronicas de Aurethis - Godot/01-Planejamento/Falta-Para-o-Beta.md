# O que falta para o beta

**Levantado em 29/10/2026 pelo Diretor, com a árvore parada.** Pedido do
cliente: *"uma listagem completa do que está faltando para que eu lance um beta
do meu jogo, inclua todos os detalhes até mesmo os menores"*.

## Como ler esta lista

Cada item traz **o estado medido** e, quando existe, **a ferramenta que mediu**.
Onde eu não medi, está escrito `NÃO MEDIDO` — e isso não é enfeite: metade dos
erros deste projeto saiu de afirmação sem medida.

Três coisas que esta lista **não** é:

1. **Não é a Fase 6.** O [checklist de polimento](../04-Desenvolvimento/Fase-6-Polimento/Checklist.md)
   continua valendo e é mais exigente que um beta. Aqui é o mínimo para
   **outra pessoa jogar sem você por perto**.
2. **Não é ordem de execução.** A ordem recomendada está na seção 9.
3. **Não decide o escopo.** Isso é a seção 1, e é sua.

---

## 1. A pergunta que muda a lista inteira: que beta?

A mesma lista tem dois tamanhos, e a diferença não é pequena.

| | **A — beta fechado** | **B — beta público** |
|---|---|---|
| Quem joga | amigos, com você por perto ou no chat | qualquer um, sem você |
| Som | pode sair sem (avisando) | **não pode** |
| Ícone e nome do .exe | pode ficar o do Godot | **não pode** |
| Licenças de terceiros no pacote | recomendável | **obrigatório** (MIT) |
| História | pode não ter | precisa de alguma moldura |
| Opções, pausa, sair | pode faltar | **não pode faltar** |
| Itens bloqueantes hoje | **7** | **19** |

**Recomendo o A, agora, e o B depois.** O motivo é o item 2.1: o jogo é
**mudo**, e som não é acabamento, é metade da sensação de um RPG. Um beta
fechado com um aviso de "sem som ainda" é honesto; um beta público mudo é
julgado como jogo pronto e mudo.

Esta lista marca cada item com **[A]** (bloqueia até o beta fechado) ou
**[B]** (só bloqueia o público).

---

## 2. Bloqueio absoluto

### 2.1 [A] Som: não existe nenhum

**Medido:** zero `AudioStreamPlayer` em `scripts/` e `scenes/`, e zero arquivo
`.ogg`, `.wav` ou `.mp3` em `art/` e `data/`. O jogo não tem música, não tem
passo, não tem acerto de espada, não tem som de menu.

Existe áudio em `outputs/` (75 MB de vídeo e áudio do trailer), que está fora
do git e **não é usado pelo jogo**.

O menor pacote que muda isso:

- `[ ]` 1 música para a tela de título
- `[ ]` 1 música de mapa-múndi, 1 de cidade, 1 de batalha
- `[ ]` 6 efeitos: menu move, menu confirma, acerto físico, acerto mágico,
  cura, derrota
- `[x]` um controle de volume (entra na tela de opções, item 3.1)
  > **CONFERIDO 08/11 (GIRD):** JÁ ESTAVA FEITO, e ligado de verdade: `scripts/core/Opcoes.gd` cria os barramentos Mestre/Música/Efeitos no `AudioServer`. **Mas há UM arquivo de áudio na árvore inteira** — o controle funciona e não tem o que controlar até as músicas entrarem.

Decisão sua embutida: **de onde vem o som.** Comprado em pacote, feito por
alguém, ou gerado. O projeto nunca usou arte de terceiros (ver
[TERCEIROS.md](../TERCEIROS.md)) e som pago muda essa regra.

### 2.2 [A] As suas decisões — QUATRO RESPONDIDAS em 29/10

**RESPONDIDAS EM 29/10/2026, e o que cada uma destravou:**

| pergunta | resposta | efeito |
|---|---|---|
| autoria do `.exe` | **NiwaLuna Studios** | `company_name` e `copyright` gravados e conferidos caractere a caractere |
| versão do beta | **0.2-beta** | `project.godot` e as duas versões do `.exe` (0.2.0.0) |
| os 12 chefes | colocar, e baixar os dois do mar | 11 colocados; os dois do mar entraram **sem** baixar nível — ver 4.2 |
| as condições: 7 ou 14 | **o documento estava velho** | as 14 ficam; cinco documentos corrigidos e o Glossário ganhou as sete linhas que faltavam |

**AINDA ABERTAS:** montanha / vau / passo (em medição agora — o SISTEMAS parou
antes de pintar porque três dos quatro mapas **não têm montanha pintada**, e
isso muda a pergunta), o desenho do degrau (que decide 16 ou 17 invocações), o
Colosso Comum da Cidadela, e um botão ou dois para o dano dos bichos.

**E UMA QUE NASCEU E FECHOU NO MESMO DIA:** o Grahl, o Alfa de Névoa **era** o
único dos doze chefes sem casa possível, porque as duas primeiras regiões do
jogo não têm masmorra. **RESPONDIDA por você e FEITA em 03/11:** subiu para o
nível 12 e foi colocado no Santuário das Raízes, no encontro `raizes_alfa`,
junto do Alfa de Névoa comum — a alcateia é dele. Ver 4.2.

Nenhuma é trabalho de IA. Cada uma trava trabalho medido.

- `[ ]` **MONTANHA** — hoje montanha não barra em mapa nenhum. Medido pelo
  leitor do próprio jogo: `montanha=0` e `rio=0` nas quatro pinturas
  (`tools/CensoDaCamada.gd`). Você rabisca com pincel grosso sobre uma cópia de
  cada mapa (recomendado) ou pintamos e você confere.
- `[ ]` **VAU** — o vau de Valeclaro fica aberto (recomendado) ou o rio fecha.
  Ficou mais barato depois que sua arte mostrou uma ponte pintada no alto à
  direita de Valeclaro.
- `[ ]` **PASSO** — a estrada atravessa a serra (recomendado, pela sua frase
  "fora dos caminhos corretos") ou a serra corta a estrada, e aí quatro cidades
  de Valeclaro ficam inalcançáveis.
- `[ ]` **CONDIÇÕES** — sete (como hoje), catorze (dizendo quais), ou tirar as
  quatro solitárias e ficar em dez. Duas das cinco falhas de teste são esta
  pergunta.
- `[x]` **O DESENHO DO DEGRAU — RESPONDIDA em 05/11: fica 16, e o degrau é
  magia sem criatura.** Você olhou a folha de contato das dezesseis e decidiu
  que o degrau de custo zero **não chama criatura** — ele é magia de gelo em
  área. Então o número das invocações continua **16** e quem mudou foi a
  **cobrança**, que passou a contar só as que desenham criatura.
  As duas vermelhas da `InvocacoesTests` fecharam com isso, e **nenhuma ficha e
  nenhum valor de jogo mudou**: o degrau continua exatamente como estava.
  > **Como a cobrança ficou, porque isto importa mais que o número:** ela cobra
  > a **partição**, não uma lista de exceções — 17 no menu, 16 desenham criatura,
  > e a sobra tem de ser o degrau **e só ele**. Perdoar o degrau pelo nome
  > deixaria uma *segunda* habilidade sem criatura entrar amanhã sem reprovar
  > nada. E se a criatura do degrau voltar algum dia, as duas reprovam de novo —
  > dizendo que ela voltou, que é a pergunta certa naquele dia.
- `[x]` **O COLOSSO COMUM da Cidadela — RESPONDIDA em 03/11, e a FICHA foi
  reescrita, não só o rótulo.** Era nível 5 numa região de faixa [22,24]. Você
  leu a armadilha da proposta de só subir o nível e recusou a parede que não
  bate: a sua reclamação era sobre **ataque**, e o nível não governa o ataque
  base. Gravado: **nível 22, ataque 50 → 86, guarda mágica 20 → 34, vida
  300 → 725, experiência 29 → 42**. Defesa (24), magia (30) e agilidade (13)
  ficaram como estavam, porque curva nenhuma as pede. Ele aguenta **13 golpes**
  e **domina** a multidão da Cidadela: vida **2,69×** a mediana e dois dos três
  eixos de ataque e guarda. A guarda mágica subiu em vez da física porque é ela
  que muda quantos golpes ele aguenta — a física, medida, não muda nada.
  > **O QUE ESTA CAIXA DIZIA ATÉ 05/11 — retratado e não apagado:** que "vida
  > (300) e defesa (24) continuam as de nível 5", e que ele seria "um mini-chefe
  > que bate e morre rápido". **A vida é 725 e ele aguenta 13 golpes.** A frase
  > descrevia a proposta de só subir o nível, que você recusou no mesmo dia, e
  > ficou nesta página — marcada como respondida — afirmando que a entrega não
  > aconteceu. A defesa 24 era a única parte verdadeira. O "+12% de ofensa"
  > também era certo **sobre a rampa** e enganoso no lugar onde estava, porque o
  > ataque foi de 50 a 86 e não de 12%: número certo medindo outra coisa é mais
  > difícil de pegar que número errado, porque conferir o número não acusa.
- `[x]` **TIRAR O SISTEMA DE BATALHA MORTO DA ÁRVORE — RESPONDIDA em 03/11:
  sai inteiro, e saiu.** Você escolheu a opção mais larga, inclusive o
  **autoload**. O executado foi **4.669 linhas em 16 arquivos de código**, e não
  as 4.575 em 14 que esta caixa propunha: a proposta não contava os cinco
  `.uid` — ponteiros de uma linha que o motor gera — nem o
  `scripts/ui/GridLevelBars.gd`, que só servia à batalha antiga. A tabela do
  item 6.2 continua dizendo 4.575 em 14 **de propósito**: ela é medida de
  **antes** e não se corrige para o presente.
  As **37 cobranças** da `Tests.tscn` saíram junto, e é por isso que a marca do
  `TESTES/cobrancas_esperadas.txt` **caiu** de 2.013 para **1.973**. A queda vai
  gravada com o motivo ao lado, porque nesta casa total que despenca é a
  assinatura de arquivo que não compila levando o bloco inteiro junto — sem a
  linha, quem ler a queda caça um defeito que não existe.
  **O que nenhuma suíte prova:** autoload removido não quebra suíte, porque as
  suítes rodam da **árvore** e não do **pacote**. A única prova é o jogo abrir.
  Exportado em 05/11 para `Builds/beta-verificacao/`, com o destino passado na
  linha de comando: o `export_path` do preset aponta para a pasta da **alpha
  0.1 entregue**, e exportar pelo caminho declarado destruiria o artefato.
- `[ ]` **UM BOTÃO OU DOIS** para o dano dos bichos. Hoje é um só
  (`UnitFactory.RAMPA_OFENSA`), e ele move ataque e magia juntos. O defeito
  medido é só na magia do meio da campanha, e um botão não conserta uma metade
  sem estragar a outra.
  **Medido em 03/11, e muda a pergunta:** esse botão **não alcança 60% dos
  bichos**. A rampa só responde a nível entre 9 e 15; das 83 fichas, **20
  estão abaixo disso e 30 no teto**, e para essas 50 mudar o nível não muda a
  ofensa em nada. Isso é fato sobre a **ferramenta de ajuste**, não sobre o
  balanço — ver 4.3.

### 2.3 [x] O executável não tinha cara de jogo — FEITO em 29/10

**Medido:** `project.godot` não tem `config/icon` nem `boot_splash`. O
`.exe` sai com o ícone do Godot e a abertura mostra o logo do Godot.

- `[x]` ícone `.ico` com **seis tamanhos dentro** (256 a 16). Seis, e não um:
  quem reduz na barra de tarefas é o Windows, e ele reduz mal. A marca é
  desenhada por código (`tools/DesenhaMarca.gd`): sol de ouro atrás de duas
  serras, com a estrada descendo do passo — paisagem, porque a assinatura deste
  jogo é andar pelo mundo pintado;
- `[x]` imagem de abertura própria, com a cor de fundo declarada
  (`boot_splash/bg_color`). Sem essa terceira linha o Godot pinta cinza padrão e
  a marca aparece numa moldura clara;
- `[x]` `config/version="0.2-beta"`, e `0.2.0.0` nos dois campos do `.exe`;
- `[x]` autoria dentro do binário: **NiwaLuna Studios**, conferida lendo o
  `.exe` e procurando o texto em UTF-16LE, que é como o Windows guarda o recurso
  de versão. O `©` saiu inteiro.

**O desenho falhou duas vezes antes de ficar de pé, e as duas foram pegas por
captura olhada, não por suíte:** a 32 px a serra sumia (o cinza dela é quase o
fundo) e sobrava "um ponto e um risco amarelos"; e a abertura em 16:9 com a
mesma composição virou uma costura atravessando a tela, porque **paisagem não se
estica**. Agora a abertura é a marca centrada num fundo liso.

**`NÃO MEDIDO`, e está declarado:** ninguém VIU a abertura na tela. O `--snap`
dispara noventa quadros depois dela, e o splash roda antes do nosso código — o
que foi conferido é o `.png` e a configuração, não a tela. O mesmo vale para o
ícone reduzido: foram conferidos os seis tamanhos gerados, não o que o Windows
escolhe na barra. Para medir de verdade é preciso capturar a área de trabalho
durante o arranque, **na sua máquina e com a sua autorização.**

- `[x]` `export_path` ainda aponta para `../Builds/alpha-0.1/`
  > **CONFERIDO 08/11 (GIRD):** FEITO pelo Diretor em `24287528` — aponta agora para `../Builds/beta/`. A alpha de 18/09 (109.268.480 bytes) continua intacta.

### 2.4 [x] As licenças de terceiros não iam no pacote — FEITO em 29/10

**FEITO:** o `include_filter` passou a levar `TERCEIROS.md` e os três `LICENSE`
dos addons, com cobrança que reprova se algum sair. O aviso MIT agora acompanha
o jogo publicado, que é o que a própria licença exige e o que o `TERCEIROS.md`
já mandava.

**Medido:** o `exclude_filter` do export não exclui `TERCEIROS.md`, mas o
`export_filter` é `all_resources` e o `include_filter` é só `*.json` — e `.md`
não é recurso. Então **nem o `TERCEIROS.md` nem os três `LICENSE` dos addons
entram no jogo exportado.**

Os três addons são MIT, e o próprio `TERCEIROS.md` diz a regra: *"exige que o
aviso de copyright acompanhe o jogo publicado"*. Hoje não acompanha.

- `[x]` acrescentar ao `include_filter`: `TERCEIROS.md, addons/*/LICENSE`
  > **CONFERIDO 08/11 (GIRD):** JÁ ESTAVA FEITO. O `include_filter` do `export_presets.cfg` traz `TERCEIROS.md, addons/psx_style/LICENSE, addons/psx_visuals_gd4/LICENSE`.
- `[ ]` ou uma tela de créditos no jogo que inclua os três avisos (item 4.7)

### 2.5 [x] As fotos de pessoas reais estavam protegidas só por coincidência — FECHADO em 29/10

**FECHADO, e o diagnóstico mudou a forma do conserto.** Medidas as duas portas
separadamente: a do **git** já estava fechada por regra (`.gitignore:45`, e
`git ls-files` devolve zero arquivos rastreados). A do **pacote** estava aberta
e só não vazava por duas coincidências favoráveis: o `.gdignore` impedir a
importação e o `include_filter` ser `*.json`. **Coincidência não é proteção.**

Agora a pasta está no `exclude_filter` por nome, e há cobrança que reprova se
ela sair de lá — lendo o `export_presets.cfg` como **texto cru**, de propósito:
se a cobrança lesse por `ConfigFile`, um `#` no arquivo apagaria a proteção e a
cobrança **no mesmo instante**, as duas caladas (ver 3.1).

**Medido e está certo hoje:** `art/referencias_rostos_npcs/` tem as 5 fotos
(`alladin`, `amya`, `iago`, `kishmaya`, `rossi`), tem um `.gdignore`, e **zero**
arquivos `.import` — então o Godot nunca as importou e o export não pode
levá-las. A pasta também está fora do git.

**O problema é a fragilidade, não o estado.** A proteção inteira é um arquivo
oculto de zero byte, e:

- o `exclude_filter` do export **não** nomeia essa pasta;
- **nenhuma cobrança** confere que o `.gdignore` continua lá;
- quem apagar o arquivo sem saber não vê nada quebrar, e o defeito só aparece
  depois de publicar.

- `[x]` nomear `art/referencias_rostos_npcs/*` no `exclude_filter` (cinto e
  suspensório, custo zero)
  > **CONFERIDO 08/11 (GIRD):** JÁ ESTAVA FEITO — `art/referencias_rostos_npcs/*` está no `exclude_filter`. As fotos de pessoas reais não vão no pacote.
- `[ ]` uma cobrança que falhe se o `.gdignore` sumir ou se aparecer `.import`
  nessa pasta

---

## 3. Sem isto o jogador trava, se perde, ou não consegue sair

### 3.1 [x] Não existia tela de opções, nem pausa, nem como sair — FEITO em 29/10

**Medido:** `get_tree().quit()` aparece em **um** lugar só — a opção SAIR da
tela de título. `get_tree().paused` não aparece em lugar nenhum.
`fullscreen` não aparece em lugar nenhum.

Consequências que qualquer jogador encontra na primeira hora:

- começou uma batalha e quer parar? **Não há saída.** Esc na batalha cancela a
  seleção; não há menu, não há fuga (a função `fugir()` existe só em
  `scripts/core/BattleManager.gd`, que é a batalha **antiga e morta**).
- quer fechar o jogo? Alt+F4. E o que não foi salvo se perde (ver 3.5).
- quer jogar em tela cheia? Não tem como, a não ser maximizar a janela.
- quer baixar o volume? Não há volume (ver 2.1).

- `[x]` tela de opções alcançável do título **e** de dentro do jogo
  (`scripts/ui/TelaDeOpcoes.gd`): resolução, tela cheia, três volumes e as
  onze teclas, todas trocáveis;
- `[x]` menu de pausa com Continuar / Opções / Voltar ao título / Sair
  (`scripts/ui/MenuDePausa.gd`). Abre com F10 ou Start, e também com Esc em
  combate quando não há nada para cancelar — onde o Esc não fazia nada;
- `[x]` tela cheia, e a escolha sobrevive ao fechamento do jogo
  (`user://opcoes.json`);
- `[x]` "voltar ao título" sem fechar o jogo, gravando antes de sair.

**O que isto trouxe de brinde, e não estava pedido:** o controle passou a
funcionar em toda tela. O jogo lia botão de controle em UM lugar (o
mapa-múndi); agora o botão é traduzido na porta de cada tela
(`Controles.na_porta`) e vale em todas. **Não medido:** não há controle nesta
máquina — a tabela é testada como função pura, mas que um controle físico
produza esses botões, ninguém aqui viu.

**O que o conserto custou de descoberta, e vale mais que o conserto:** o
`[autoload]` do `project.godot` aceitou a declaração das `Opcoes` e o autoload
**não existia**. Comentário em `.godot`/`.cfg` começa com `;`, nunca com `#`: a
linha com `#` invalida e leva o **resto da seção** com ela, até o próximo
`[cabeçalho]`. É o mesmo dano do item 6.4 pela outra face — lá o comentário
comeu a chave da própria linha, aqui comeu o que vinha depois. O bloco de 11/09
passou despercebido por ser a última coisa da seção. Hoje há cobrança
(`ProgressionTests._teste_os_autoloads_declarados_existem`), e ela mora de
propósito numa suíte que NÃO cita `Opcoes`: a primeira versão dela morava na
suíte das opções, e lá ela não reprovava — sem o autoload aquela suíte não
compila e o Godot fica pendurado. **Cobrança não pode morar na suíte que o
defeito impede de carregar.**

### 3.2 [x] Os quatro castelos prometiam Enter e não faziam nada — FEITO em 29/10

**Medido em `MundoScreen.confirmar()`:** o Enter emite sinal para vila e para
masmorra. Para **castelo** ele grava a região, remonta a tela e **não emite
nada**, devolvendo sucesso. E o rótulo em cima do lugar diz
*"Enter / A: ficar em Castelo da Vigília Verde"* — um verbo que não faz nada.

São quatro: Castelo da Vigília Verde, Palácio do Sol de Bronze,
Mosteiro-Fortaleza da Aurora, Bastião das Fornalhas. Cada um tem dois campos de
batalha, que funcionam pelas teclas 1 e 2 — **a ação existe, o convite é que
está errado.**

- `[x]` o Enter entra na PRIMEIRA batalha do lugar — o que a tecla 1 já fazia —
  e o verbo virou "lutar em". Vale para os quatro castelos e para toda região
  de campo, que tinham o mesmo convite vazio;
- `[x]` onde não há vila, masmorra nem campo, o rótulo não oferece mais Enter:
  diz "Aqui só se passa.";
- `[x]` cobrança nova em `CenariosTests`: o convite aparece se e somente se o
  `confirmar()` tem o que emitir. A cobrança antiga comparava a frase com a
  regra e as duas podiam concordar numa mentira — era o caso.

É o mesmo defeito que já custou uma rodada: **tela que promete escolha que não
existe.**

### 3.3 [x] RETRATAÇÃO: o buraco do descanso não existe desde 10/10/2026

**Eu errei aqui, e o erro chegou ao cliente duas vezes** — nesta lista e no
`Demo/ROTEIRO-DE-JOGO.txt` de 28/10, que mandava ele não caçar esse defeito
porque já tinha nome. Eu escrevi de memória, sem rodar a régua.

**Medido em 29/10/2026**, com o instrumento que mediu o buraco original
(`tools/MedeBuracoDoAcampamento.gd`, rodado como `--script`):

    o que ESTA porta devolveu:  TOTAL  vida +0.0   anima +0.0

As duas portas devolvem zero. O cliente fechou as duas em 10/10 (decisão 5) e o
descanso virou serviço PAGO da estalagem (`scripts/tactics/Descanso.gd`), com
preço proporcional ao buraco. O que estava velho era a minha frase, não o jogo.

**A lição, e ela não é sobre descanso:** a régua que mediu um defeito continua
na árvore justamente para medir o DEPOIS. Eu tinha o instrumento e descrevi o
antes.

### 3.4 [A] Quem abre o jogo pela primeira vez não sabe o que fazer

Existe dica de rodapé em toda tela (medido: título, acampamento, mapa, cidade,
preparação, baú, troca em campo). O que **não** existe:

- `[x]` uma tela de controles — FEITO em 29/10: a seção CONTROLES da tela de
  opções lista os onze comandos com a tecla **e** o botão de cada um, e o
  jogador de controle lê ali que confirmar é A e ver a rede é Y;
- `[ ]` qualquer explicação de **por que** ele está lutando (ver 4.5)
- `[ ]` indicação de para onde ir primeiro. Num jogo novo só Porto das Velas e
  a volta dele abrem — os outros lugares dizem o motivo do bloqueio quando você
  chega perto, e isso funciona, mas ninguém diz "vá para cá".

### 3.5 [A] O jogo salva em quatro momentos, e nenhum é "quando você quer"

**Medido:** `salvar()` é chamado na vitória (espólio), na troca de arma, na
compra na loja e na tela de progressão. **Não** é chamado ao perder, nem ao
andar no mapa-múndi.

Então: andar meia hora pelo mapa e fechar o jogo perde o caminho andado (a
região fica gravada só na próxima gravação de outra coisa).

- `[x]` gravar ao sair do mapa-múndi (`TacticsScene._ao_fechar_mundo`, 29/10);
- `[x]` gravar ao sair do jogo pelo menu — as duas saídas da pausa ("voltar ao
  título" e "sair do jogo") gravam antes (`TacticsScene._gravar_partida`);
- `[ ]` decidir se existe "salvar" manual e quantos espaços de save (hoje é
  **um**, automático, em `user://loadout.json`, versão 10). **Continua sua
  decisão:** um espaço só significa que um jogo novo sobrescreve o antigo no
  primeiro salvamento, e isso é desenho de jogo, não defeito.

**O que já está certo e não precisa de trabalho:** o save migra de versões
antigas (há código de migração, inclusive a troca do Vicent pelo Mirim), e save
ilegível devolve a sugestão inicial em vez de travar.

---

## 4. Conteúdo que falta, com número

### 4.1 [x] Sete cidades não tinham onde lutar — SETE CAMPOS NOVOS em 29/10

**Medido (cobrança vermelha na suíte):** por bioma, as cidades com campo de
batalha são **4 de 4, 4 de 4, 1 de 4 e 0 de 4**. O trabalho parou no meio do
terceiro mapa. Sete cidades, portanto, são visita e loja e mais nada.

**FEITO: sete campos novos, um para cada cidade.** Medido depois: **27 mapas de
terreno, 27 usados, nenhuma cidade sem onde lutar.**

| cidade | campo | pergunta do primeiro turno |
|---|---|---|
| Porto da Aurora | **Docas da Aurora** | pago 3 para cortar a água gelada, ou dou a volta pelo passadiço? |
| Pinho Branco | **Pinhal Branco** | que corredor entre os troncos não é armadilha? (a neve funda custa 2) |
| Veio de Ferro | **Galeria do Veio** | subo os patamares pela altura, ou corro pelo fundo plano? |
| Enxofre Baixo | **Crosta de Enxofre** | a crosta que custa 2, ou a beira das poças que custa 3 e é curta? |
| Terraços Cinza | **Terraços de Cinza** | subo de frente ficando à vista, ou contorno pela beira estreita? |
| Lago de Vidro | **Lago de Vidro** | nenhuma — e é essa a resposta |
| Sentinela Rubra | **Base da Sentinela** | que brecha do muro eu tomo, sem poder trocar depois? |

**Não é sete vezes o mesmo campo.** A suíte cobra que nenhum par de campos
tenha o mesmo perfil de terreno, e os sete passam: um é o mais caro de
atravessar do jogo (as docas, 10 pontos de movimento contra 4 a 6 dos outros),
um é o único em que **os dois caminhos custam caro**, dois têm quatro alturas,
e um — o Lago de Vidro — **não pergunta nada de propósito**: não há coluna, nem
degrau, nem corredor. Num jogo em que todo campo cobra uma decisão no primeiro
turno, um campo que não cobra nada é o que faz o jogador sentir o que os outros
cobravam dele.

**O defeito que eu plantei e a cobrança pegou, porque ele é a regra do jogo
escrita de novo:** a Base da Sentinela saiu com o muro a **dois degraus** do
chão. Só se sobe **um** degrau por passo, então o campo nasceu PARTIDO — 42 de
75 casas alcançáveis, com os pontos de partida do meio ilhados. A minha régua
de autoria tinha dito "OK" porque conferia bloqueio e **não conferia altura**.
Consertei os dois: o muro e a régua.

**`--demo-campo <id>` entrou junto**, e era o que faltava para conferir campo
sem jogar até ele: fotografar um campo custava quatro telas, e campo que custa
quatro telas para fotografar é campo que ninguém confere. As sete capturas
estão em `capturas/campos/`.

### 4.2 [x] Doze chefes não estavam em lugar nenhum — ONZE COLOCADOS em 29/10

**Medido (cobrança vermelha):** 12 chefes e mini-chefes existem como ficha e
não estão colocados em nenhuma região. Cinco têm nome próprio — entre eles
`A_Boca_da_Enseada (nv 14)` e `Ysbra_a_Wyrm_Branca (nv 22)`. Jogando, você não
encontra nenhum dos doze.

**PROPOSTA MEDIDA, 29/10/2026** (`tools/OndeCabeOChefe.gd`). Não coloquei
nenhum: cinco têm nome próprio, e nome próprio é história, que é sua. O que a
ferramenta fez foi estreitar a escolha até uma linha por chefe — as regiões
cuja FAIXA contém o nível dele. Uma palavra sua em cada linha e eu coloco os
doze numa passada.

| chefe | nv | casa proposta | por quê |
|---|---|---|---|
| Grahl, o Alfa de Névoa | 8 → **12** | ~~Campina do Sol~~ → **Santuário das Raízes (FEITO em 03/11)** | era o primeiro chefe com nome, e a faixa só aceitava ele e o Porto, que é a praia inicial; em 03/11 subiu de nível e entrou no encontro `raizes_alfa` como dono da alcateia, em vez de ganhar a Campina |
| Kaelor, o Contramestre | 11 | Observatório dos Mares (masmorra) | contramestre é gente de navio |
| Alfa de Névoa | 12 | Santuário das Raízes (masmorra) | é a versão sem nome do Grahl; serve de escolta |
| Colosso Elite | 12 | Castelo da Vigília Verde | colosso guardando muralha, e o castelo tem dois campos |
| Vespa Rainha | 13 | Pomar Alto | vespa em pomar |
| Vhorn, o Rei-Vespa | 13 | Pomar Alto | o nomeado no mesmo pomar que a rainha |
| Wyrm Elite | 14 | Santuário das Raízes (masmorra) | |
| O Cantor de Pedra | 18 | Pedra Clara | o nome e o lugar são a mesma pedra |
| Fera da Maré Ancestral | 20 | Águas de Bruma | maré com água |
| Ysbra, a Wyrm Branca | 22 | Forja Geleira (masmorra) | wyrm branca em geleira |

**DOIS NÃO TÊM CASA, e é conflito de verdade, não esquecimento:**

- **A Boca da Enseada (nv 14)** e **Rompe-Cais (nv 16)** são nomes de mar, e as
  faixas que contêm esses níveis não têm nenhuma região de mar: 14 cai em Pomar
  Alto / Vigília Verde / Santuário das Raízes, e 16 cai em Oásis Tâmara / Pedra
  Clara / Passo das Caravanas / Necrópole das Areias — pomar, castelo, deserto e
  necrópole. **Ou o nível desce para a faixa do Porto e das Águas Claras, ou
  eles ficam onde o nível manda e o nome passa a não combinar com o lugar.** É
  decisão sua, e eu não escolho por você.

**Um aviso sobre a régua, porque ele quase me enganou:** `Escalonamento.cabe()`
diz que a Ysbra, de nível 22, **cabe no Porto das Velas** — a primeira praia do
jogo. Não é defeito: chefe é isento para CIMA de propósito. Mas "a régua
aceita" não é "é o lugar certo", e quem ler a primeira como se fosse a segunda
põe um chefe de 22 na primeira hora de jogo. A ferramenta imprime as duas
listas separadas por isso.

**FEITO, e com uma mudança de rota no meio que eu preciso declarar.**

Você escolheu "os 10, e baixe os 2 do mar". **Coloquei onze e não baixei
nenhum nível** — e os dois do mar foram os primeiros a entrar.

O seu pedido era fazer nome e lugar combinarem. Medindo para executar,
apareceram duas coisas:

1. **Chefe só se coloca à mão dentro de masmorra.** É o único lugar do jogo com
   lista escrita (`Vilas.bichos`); o resto deriva da faixa, e a lista derivada
   exclui chefe de propósito. São cinco masmorras, e é por isso que a tabela
   que eu te mandei falava em cidades que não podiam receber ninguém. **A
   tabela estava errada no mecanismo, não na faixa.**
2. **O Observatório dos Mares é a masmorra do mar, e ela aceita os dois.** Ela
   já hospedava a Coroa Afogada (nível 16) e o Timoneiro Afogado (15) com a
   faixa [9,13], pela isenção que a régua dá a chefe para cima. A Boca da
   Enseada (14) e o Rompe-Cais (16) entram do mesmo jeito, em casa, com nome e
   lugar combinando — **sem tocar em número nenhum.**

E **baixar o nível não os deixaria mais fracos.** A ficha do inimigo é absoluta
no `.tres`: o `level` muda só o rótulo e a `ofensa_da_campanha`. O Rompe-Cais
continuaria com 560 de vida e 118 de ataque dizendo "nível 12" — o número que
se lê e o bicho que se enfrenta viram duas afirmações diferentes, e só uma é
verificada. Ao lado dele, o Timoneiro que já mora lá tem 520 e 104.

**Se você quiser mesmo os dois mais fracos, isso é mexer na ficha** (vida,
ataque, defesa), não no rótulo — uma palavra e eu faço com os números à vista.

**Onde cada um ficou:**

| masmorra | faixa | quem entrou |
|---|---|---|
| Observatório dos Mares | [9,13] | Kaelor, o Contramestre (11) · A Boca da Enseada (14) · Rompe-Cais (16) · Fera da Maré Ancestral (20) |
| Santuário das Raízes | [12,15] | Colosso Elite (12) · Alfa de Névoa (12) · Vhorn, o Rei-Vespa **e** Vespa Rainha (13, no mesmo encontro) · Wyrm Elite (14) |
| Necrópole das Areias | [15,18] | O Cantor de Pedra (18) |
| Forja Geleira | [22,24] | Ysbra, a Wyrm Branca (22) |

Todos **parados**, em canto, longe da entrada e dos encontros que já existiam:
são encontros opcionais, de quem for procurar. A rainha e o rei das vespas
ficaram num encontro só — dois encontros de vespa a dez passos um do outro
leria como engano de cópia.

**Medido depois de colocar:** a régua de faixa passou de 63 para **87**
colocações e **nenhuma nova fora da faixa** — as seis do item 4.3 continuam
sendo exatamente as mesmas seis. E a vermelha dos chefes encolheu de **12 para
1**.

**O que sobrou: Grahl, o Alfa de Névoa (nv 8), e ele não tem casa possível.**
A faixa dele é [5,9], que é Porto das Velas e Campina do Sol — **e nenhuma das
duas tem masmorra.** As primeiras horas do jogo não têm lugar de colocar chefe
à mão. Três saídas, e a escolha é sua:

- `[x]` **ESCOLHIDA por você em 03/11 e FEITA:** o Grahl subiu para o nível 12
  e entrou no encontro `raizes_alfa` do Santuário, junto do `Alfa_de_Nevoa`
  comum — a alcateia é dele, a família da ficha se chama "Alcateia de Grahl".
  **Com a última ficha de chefe colocada, a vermelha dos chefes fecha.**
- `[ ]` deixá-lo fora até existir uma masmorra nas primeiras regiões;
- `[ ]` construir essa masmorra, que é rodada de conteúdo.

> **E ISSO NÃO FOI NEUTRO — a linha acima dizia "não muda a ficha" e estava
> INCOMPLETA. Corrigido em 03/11.** O nível 12 cai **dentro** da janela ativa
> da rampa de ofensa (9 a 15), então o fator foi de **1,0000 para 1,0514**:
> **+5,1% em ataque E em magia** (atk 76,0 → 79,9; mat 30,0 → 31,5). Vida,
> defesa, mdf, agilidade e sorte ficaram onde estavam.
>
> **O erro estava na CITAÇÃO da ressalva, não na ressalva.** O texto acima diz
> certo e completo — *"o `level` muda só o rótulo e a `ofensa_da_campanha`"* —
> e a linha do Grahl resumiu isso como "não muda a ficha", **perdendo um dos
> dois termos no caminho**. A forma compacta foi a que mentiu, e foi ela que
> teria ido à decisão. Medido com `tools/MedeRampaDeOfensa.gd`; ver 4.3.

> ## E A RESSALVA INTEIRA TEM UM ESCOPO QUE NINGUÉM ESCREVEU — medido em 03/11,
> depois de as duas subidas de nível quebrarem **cinco cobranças**.
>
> *"O `level` muda só o rótulo e a `ofensa_da_campanha"* é verdade sobre o
> **MOTOR** — `UnitFactory` lê o nível para montar a unidade e mais nada. E é
> **FALSA sobre a SUÍTE**: em `scripts/tactics/Bestiario.gd` o nível é o
> **gabarito** de quatro curvas de referência — `atk_ref`, `mat_ref`, `def_ref`
> e `agi_ref` — e por elas entra na EXP (`exp_de`), nos golpes que o bicho
> aguenta (`golpes_para_cair`) e na régua de agilidade.
>
> **Consequência, e ela inverte o sentido da mudança:** subir o nível **sobe as
> expectativas contra as quais a ficha é julgada, sem mexer na ficha**. A ficha
> fica **mais** incoerente, não menos — e as cinco vermelhas são isso, por
> nome: a EXP dos dois (Colosso 29 contra 16 esperados; Grahl 99 contra 74), a
> faixa de papel, o chefe mais barato pagando mais que o comum mais caro, a
> agilidade do Grahl (22 contra 26) e o Colosso aguentando **5 golpes onde a
> regra de mini-chefe pede 12**.
>
> **O Colosso é o caso que mais importa:** ele subiu para deixar de bater menos
> que a multidão, e passou a **morrer rápido demais** para um mini-chefe
> daquela faixa. O defeito não foi consertado — **trocou de eixo**.
>
> **NADA FOI AJUSTADO PARA CALAR AS CINCO.** Casar EXP, vida e agilidade com o
> nível novo é **reescrever a ficha**, e isso é conteúdo e é decisão sua. As
> duas saídas: reescrever as fichas inteiras para o nível novo, ou desfazer as
> subidas. As duas mudanças estão na árvore, **sem commit**, esperando.
>
> **E a forma do meu erro:** eu censei onde o `level` é **lido** e não onde ele é
> **gabarito** — que é exatamente a lição que este projeto já tinha escrito, com
> esse nome, e que eu repeti por dois dias sem aplicar.

### 4.3 [A] Seis colocações fora da faixa — e TRÊS naturezas diferentes dentro delas

> **ESTADO NOVO, 03/11: a vermelha caiu de SEIS colocações para QUATRO, e de
> cinco fichas para QUATRO.** Você decidiu subir o `Colosso_Comum` de 5 para
> 22, e com ele saem as **duas** colocações dele (`cinza_colosso` e
> `cinza_chefe`). **Sai também uma das três naturezas** — a dos 17 níveis
> abaixo do piso, que era a única com decisão de conteúdo pendente.
>
> O que sobra são os **quatro Ancestrais de nível 20 em faixa [22,24]**, todos a
> **dois** níveis do piso, e entre eles as duas naturezas que restam: dois
> **dominam** a região (rótulo e só) e dois **não** (`Geleiforme_Ancestral`,
> ficha fraca de verdade; `Guardiao_de_Pedra_Ancestral`, ficha forte na região
> errada). **E para esses quatro subir o nível não muda nada**, porque 20 e 22
> estão os dois no teto da rampa — ver a medida mais abaixo nesta seção.
>
> O parágrafo abaixo é o estado de 31/10 e fica como registro.

**Medido (cobrança vermelha, 31/10):** **seis colocações de CINCO fichas** — o
`Colosso_Comum` aparece **duas vezes**, em `cinza_colosso` e em `cinza_chefe`.
Ninguém havia contado as fichas: "seis colocações" foi repetido por dias como se
fosse seis bichos. Todas as cinco são `chefe` ou `mini_chefe`, e a isenção de
papel vale **só para cima** — logo falham exclusivamente por estarem ABAIXO do
piso. Não há nenhum bicho comum nesta vermelha.

Mais: seis fichas estão abaixo da primeira faixa do mundo, e as fichas do trecho
I estão em 3, 4, 10 e 11 contra uma faixa declarada de [5,9].

**E A FAIXA É UM MÊS MAIS NOVA QUE AS FICHAS.** Os cinco `level` entraram em
`7c56a260`, **22/08/2026**, todos no mesmo commit; a faixa [22,24] e a própria
região `cidadela_cinza` nasceram em `c291df9b`, **23/09/2026**. Não foi conteúdo
colocado errado contra uma faixa que existia: foi faixa desenhada por cima de
conteúdo que já estava lá, e que ela não encostou.

**A RAMPA DE OFENSA, MEDIDA EM 03/11 — e ela corrige a RAZÃO escrita abaixo.**
`UnitFactory.ofensa_da_campanha` é `1 + 0,12 × clamp((nível − 9) / 7, 0, 1)`, e
**satura nas duas pontas**. Medido com `tools/MedeRampaDeOfensa.gd` sobre as 83
fichas:

| zona | fichas | um nível a mais muda a ofensa |
|---|---|---|
| abaixo de 9 | **20 (24%)** | **nada** |
| ativa, 9 a 15 | 33 (40%) | 1,55% a 1,71% |
| 16 ou mais | **30 (36%)** | **nada** |

E o dano sobe mais que a ofensa, porque a conta subtrai a defesa: 1,71% de
ofensa viram **3,23% de dano** no nível 9, caindo a 2,70% no 15 — amplificação
de uns 1,9×, tirada de `TacticalCombat.dano_esperado` contra mdf 50,8.

> **AS DUAS FRASES ANDAM JUNTAS E NESTA ORDEM, porque separadas elas mentem:
> a rampa AGE em todas as fichas** — as 30 de nível 16+ recebem o fator cheio
> de 1,12 e as 20 de baixo recebem 1,00 — **e ela não RESPONDE a nível fora da
> janela.** O que é zero é a **sensibilidade** a uma mudança de nível, nunca o
> efeito. Ler "a rampa não faz nada para 60% do bestiário" levaria alguém a
> tirá-la, e ela está aplicada em todas.

**E ISSO DERRUBA A RAZÃO DA RECUSA ESCRITA LOGO ABAIXO, pela terceira vez em
três dias no mesmo parágrafo meu.** O texto diz que subir o `level` "levantaria
a ofensa". Medido ficha por ficha, para o conserto real de subir até caber em
[22,24]:

- os **quatro Ancestrais de nível 20**: 20 e 22 estão **os dois saturados**, logo
  a ofensa muda **0,0%**. Mexer neles não é "conteúdo pegando carona em conserto
  de rótulo": é conserto de rótulo **e nada mais**;
- o **`Colosso_Comum` de nível 5**: atravessa a rampa inteira indo a 22, e sobe
  **+12% de ofensa e +22,6% de dano**. Esse tem consequência de jogo.
  **Nota de 05/11:** este +12% é o efeito **da rampa** e ficou sendo lido como o
  que o Colosso ganhou. Não é: a ficha foi reescrita no mesmo dia e o ataque foi
  de **50 a 86**. O número está certo e mede outra coisa — ver a caixa dele em
  2.2.

**Das cinco fichas, UMA tem consequência e quatro são etiqueta.** O erro na
razão **fortalece** a recusa nos quatro e **concentra** a única decisão de
conteúdo no `Colosso_Comum`, que já era pergunta aberta no item 2.2.

**O padrão, nomeado pelo diretor, porque as três quedas têm a mesma forma:** as
três frases que caíram eram **afirmações sobre MECANISMO** escritas ao lado de
uma conclusão **certa** sobre o que fazer. A conclusão foi medida; o mecanismo
foi inferido e escrito **no mesmo tom e no mesmo parágrafo**, e quem lê não
distingue. *Quando a recusa de um conserto vem com uma razão, a razão é uma
afirmação separada e precisa de medida separada: "não mexa nisso" pode estar
certo e o "porquê" errado.*

**A constante em si está COERENTE** com o que este documento diz dela, e **não
há valor novo proposto** — não havia valor a escolher. O que a medida
acrescentou não é um número melhor: é o **tamanho da janela**.

**EU IA CONSERTAR ISTO HOJE E NÃO CONSERTEI, e o motivo está escrito dentro da
própria cobrança, por quem a escreveu.** O conserto óbvio — subir o `level` até
caber — **já foi recusado e medido**: a ficha do inimigo sai inteira e absoluta
do `.tres`, e o `level` entra em duas coisas só, o rótulo e a
`ofensa_da_campanha`, que multiplica ataque e magia. Subir o nível trocaria o
rótulo, **apagaria esta vermelha** e levantaria a ofensa, deixando vida,
defesa, mdf, agilidade e sorte onde estão — com o fator `RAMPA_OFENSA := 0.12`,
que já foi dito a você como **não decidido**. Seria conteúdo pegando carona num
conserto de rótulo.

> **ESTE PARÁGRAFO DIZIA "então ela fica de pé até a remedição da rampa".
> Estava ERRADO, e a correção é de 31/10, minha, do mesmo texto que eu havia
> escrito.** A rampa é **inocente** desta vermelha, por duas vias, e as duas se
> provam lendo código, sem medir número nenhum:
>
> 1. `Escalonamento.cabe()` compara `ed.level` **cru** contra a faixa da
>    região. A rampa não aparece nesse caminho — censo por duas ferramentas
>    independentes: o único uso funcional dela é multiplicar ataque e magia em
>    `UnitFactory:588-589`. **Qualquer valor da rampa dá a mesma vermelha.**
> 2. A recusa escrita no parágrafo acima vale para **qualquer** valor da
>    rampa, porque vida, defesa, mdf, agilidade e sorte ficam parados com
>    0,12, com 0,21 e com zero.
>
> **Pendência vizinha não é pré-requisito.** As duas afirmações eram
> verdadeiras separadas — a rampa **está** pendente, o conserto óbvio **está**
> recusado — e o "até" inventou causalidade entre dois fatos que só
> compartilham o assunto. Ninguém confere uma conjunção, porque as duas
> metades resistem à leitura. Custo real: a vermelha ficou parada atrás de
> uma medida que não desbloqueava nada.

**A classe da vermelha, agora, diz só o que está medido:** subir o nível está
recusado porque deixaria vida, defesa, mdf, agilidade e sorte parados, e o
conserto é decisão de conteúdo. **Sem prazo e sem pré-requisito**, e sem nomear
qual decisão — porque a natureza das seis ainda não foi classificada, e nomear
o conserto antes disso seria trocar um rótulo errado por outro.

O que a cobrança já mediu do que ela esconde: dos seis Ancestrais colocados,
três dominam a região em que estão; o Geleiforme está no trecho 6 e só
dominaria até o 3; e o Trapaceiro Ancestral não domina em trecho nenhum do
jogo.

**E UMA DAS SEIS JÁ ESTÁ CLASSIFICADA EM OUTRO LUGAR DESTE DOCUMENTO, o que eu
não sabia ao abrir a investigação:** o `Colosso_Comum` da Cidadela (nível 5 em
faixa [22,24]) é pergunta aberta a você na seção 2, com o destino já escrito
— *muda de nível ou sai*. Então esta vermelha empacota **duas naturezas** que o
documento já separava: um caso de 17 níveis abaixo do piso que é decisão sua, e
cinco Ancestrais a 2 níveis do piso que são outra conversa. A classificação das
seis fecha isso com a lista da própria cobrança.

**O ACHADO QUE EXPLICA A CATEGORIA INTEIRA, e não é nenhuma das três naturezas:
a faixa não PODE predizer força neste jogo.** `forja_geleira` e `cidadela_cinza`
têm a **mesma faixa [22,24]** e multidões com o dobro de diferença — mediana de
vida **525** contra **270**. Isso não é acidente dessas duas: o `level` do bicho
é **absoluto** no `.tres` e não governa vida, defesa, mdf, agilidade nem sorte.
Ele mexe no rótulo e na `ofensa_da_campanha`, e em mais nada. **Nível e força
estão desacoplados por projeto**, então a vermelha compara nível contra faixa de
nível, e o que o jogador sente é ficha contra ficha da multidão.

**As duas cobranças medem perguntas diferentes, e as duas ficam.** A da faixa
responde *"a colocação está coerente com o rótulo da região"*; a de domínio
(`tools/MedeDominioDoMiniChefe.gd`) responde *"o mini-chefe se impõe à multidão
de lá"*. Só a segunda fala do que o jogador sente. A primeira continua valendo,
porque pega incoerência de colocação, que é defeito real de outro tipo — e
**trocar a cobrança que reprova por outra que passa não se faz**, mesmo quando a
segunda é mais relevante.

**AS TRÊS NATUREZAS** (critério do domínio declarado antes de olhar ficha: vida
≥ 1,5× a mediana dos comuns colocados ali, **e** ≥ mediana em 2 de 3 entre atk,
def, mdf):

| bicho | região | vida | atk | def | mdf | veredito |
|---|---|---|---|---|---|---|
| `Wyrm_Ancestral` | cidadela_cinza | 640/270 | 141/86 | 83/38 | 70/34 | **domina** |
| `Colosso_Ancestral` | cidadela_cinza | 1000/270 | 160/86 | 96/38 | 83/34 | **domina** |
| `Geleiforme_Ancestral` | forja_geleira | 650/525 | 96/86 | 32/38 | 26/38 | **não** (1 de 3) |
| `Guardiao_de_Pedra_Ancestral` | forja_geleira | 576/525 | 102/86 | 147/38 | 75/38 | **não** (3 de 3, falha na vida) |

1. **Rótulo, e só** — `Wyrm_Ancestral` e `Colosso_Ancestral`: dois níveis abaixo
   do piso e **dominam** a região. Para esses dois a vermelha é o instrumento
   reclamando de dois níveis de rótulo. **Pode ser "não faço nada".**
2. **Ficha fraca de verdade** — `Geleiforme_Ancestral`: está **abaixo** da
   mediana em defesa e mdf, e continuaria 1 de 3 na outra região. Esse não se
   conserta mudando de lugar.
3. **Ficha forte na região errada** — `Guardiao_de_Pedra_Ancestral`: reprova
   **só** pela mediana de vida da `forja_geleira`. Posto em `cidadela_cinza`
   (mesma faixa) daria 2,13× na vida e 3 de 3 nos outros: **dominaria**.
4. E o `Colosso_Comum` (nível 5, **duas** colocações, 17 níveis abaixo do piso)
   já é pergunta aberta a você no item 2.2 — *muda de nível ou sai*.

**A MINHA PREVISÃO CAIU PELA METADE E A RAZÃO DELA CAIU INTEIRA.** Eu havia
escrito, antes de medir, que os quatro seriam inofensivos porque *"ficha de chefe
é desenhada acima do comum da faixa"*. Dois de quatro confirmaram a conclusão;
nenhum confirmou a razão. O `Guardiao_de_Pedra_Ancestral` está **3 de 3 acima**
do que fere e reprova mesmo assim: **acima da multidão em tudo que machuca e
curto no único eixo que faz a luta DURAR.**

**RECORTE, com o escopo igual ao da medida:** o `Escalonamento.cabe` **não entra
no caminho destas seis**, porque `forja_geleira` e `cidadela_cinza` são de
colocação **à mão** e ali a lista sai de `Vilas.bichos`. **Nas regiões derivadas
ele é regra de jogo viva** — é ele que decide quais bichos aparecem, via
`Povoamento.lista_de`, chamado por `scenes/tactics/TacticsScene.gd`. Eu havia
escrito a frase larga *"nenhum caminho de jogo lê o `Escalonamento`"* e ela é
**falsa**; ficou fora deste documento de propósito, porque afirmação larga com
conclusão estreita correta autorizaria enfraquecer uma regra que governa a
população derivada de vinte regiões.

### 4.4 [A] As dezesseis lojas são quase a mesma loja

**Medido em `scripts/npc/Lojas.gd`:** `nivel: NIVEL_A_DEFINIR` em **16 de 16**
cidades, `precos: {}` vazio em **16 de 16**, e todas vendem o mesmo
`ESTOQUE_COMUM` (erva, quatro esferas de atributo, dois peitorais, dois
acessórios) mais 1 a 3 itens próprios. Não há arma em balcão nenhum.

- `[ ]` o nível de cada uma das 16 cidades (é decisão sua: define o que cada
  lugar vende e quando)
- `[ ]` preços próprios, ou a decisão explícita de que preço é igual em todo
  lugar
- `[ ]` decidir se loja vende arma

### 4.5 [B] O jogo não tem história nenhuma dentro dele

**Medido:** nenhum prólogo, nenhuma abertura, nenhuma missão, nenhum fim.
`01-Planejamento/Narrativa-Inicial.md` existe, mas é texto resgatado da fase
RPG Maker e descreve um mapa de **seis** regiões — o jogo tem **25 regiões em
4 macrobiomas**, com 20 campos e 28 rotas (medido em `MundoMapa`). É intenção antiga, não estado do código.

A ausência de missão foi **sua decisão** e continua valendo. O que um beta
público pede não é missão, é **moldura**: por que estes dezesseis, contra o
quê, e o que acontece se vencerem.

- `[ ]` uma tela de abertura com três ou quatro parágrafos
- `[ ]` um fim: hoje vencer tudo não leva a nada
- `[ ]` decidir se o beta termina num ponto declarado ("o beta acaba aqui")

### 4.6 [A] Os moradores falam pouco

**Medido:** 102 NPCs, 102 conversas, nenhuma apontando para o vazio, nenhuma
órfã — e **164 linhas de fala no total**, isto é **1,6 linha por morador**.
Tecnicamente íntegro; de leitura, magro.

- `[ ]` três a quatro linhas por morador nas cidades que o beta cobre

### 4.7 [B] Não há créditos

- `[ ]` tela de créditos, com os três avisos MIT do item 2.4

### 4.8 [B] A arte que falta

- `[ ]` **112 telas de cidade pintada.** A cidade que se joga hoje é a de
  grade, com o mesmo pixel do combate. A cidade pintada foi decidida em
  23/09/2026 e não começou.
- `[ ]` **Arte própria do bestiário.** 83 fichas de bicho em `data/enemies/`;
  o backlog registra 10 chefes e várias famílias com silhueta emprestada ou só
  recoloração — de longe, Alcateia e Cardume voltam a ser o mesmo bicho.
- `[ ]` 5 rostos de NPC, 5 folhas de corrida, 5 corpos (frente de arte que
  parou em 08/10).
- `[ ]` **Combate em 1x contra caminhada em HD.** Desde 16/09 a caminhada e o
  parado estão em 256x320; o combate continua 1x. O checklist de polimento
  cobra "nenhuma mistura de 64×80 com 128×160 na mesma tela" — `NÃO MEDIDO` se
  hoje as duas aparecem juntas.
- `[ ]` Nome da estalajadeira do Oásis ("Contratadora de guias").

### 4.9 [B] Habilidade que só tem nome

**Medido:** 104 nós no catálogo. O backlog registra que a lista documentada é
maior do que o motor suporta — invocação, algumas condições, reflexo, ordem de
turno e efeitos persistentes. `NÃO MEDIDO` quantos dos 104 não têm efeito
nenhum em campo; é uma varredura que dá para fazer e não foi feita.

---

## 5. Balanço: o que já se sabe que está torto

### 5.1 [A] Habilidade distribuída por família, dano pago pelo atributo da ficha

> **O título anterior desta seção era "a magia do meio da campanha é fraca, e
> piora com investimento". Ele está FALSO e foi trocado em 30/10.** A magia do
> meio não é fraca: a lançadora do trecho IV derruba um herói em **7,1 golpes**,
> dentro do alvo do cliente e melhor que o físico do mesmo trecho (7,5). A linha
> fica escrita porque o número dela circulou, e retirar um título falso sem
> dizer que ele existiu faz o próximo leitor achar que ninguém se enganou.

**O QUE ESTÁ MEDIDO, em uma tela.** O resto desta seção é a cronologia, com os
três pré-registros e o que cada um derrubou.

1. **O mecanismo.** A habilidade vem da **família** e o dano é pago pelo
   **atributo da ficha** — e a família mistura papéis opostos. `canto_de_areia`
   (poder 0,95) na mão de uma ficha de `mat` 18 dá bruto **negativo**; sobe ao
   `DANO_MINIMO` e entrega 1. Vale nos dois sentidos: a lançadora também **soca
   no piso**, 6 golpes de 12.
2. **O tamanho.** No trecho IV, **219 dos 492 golpes** de inimigo são isso — e
   os 219 fecham, contados por outro instrumento, com os 44,5% no `DANO_MINIMO`.
3. **Não é o trecho nem a ficha: é o bando.** Os mesmos três bichos do VII
   lançam o feitiço de piso **zero** vezes contra um grupo e **57** contra outro.
   A IA do bicho reage ao bando, então toda medida aqui é condicional ao grupo.
4. **E há DOIS defeitos, não um, com consertos opostos.** `Manto_de_Areia` e
   `Fagulha_Tecida` só lançam quando não alcançam ninguém — **estão certos**, e
   o que custa caro neles é o alcance. `Dorso_de_Gesso` e `Borralho_Andante`
   lançam tendo golpe de 63 a 105 ao alcance. **Consertar "a IA" sem separar os
   dois pioraria exatamente o bicho que está certo.**

**NÃO MEDIDO, e declarado como tal:** o que separa o `Borralho_Andante` (95%) da
`Fagulha_Tecida` (11%), dois bichos da mesma célula. Papéis não separam. Fica
para depois da decisão do cliente, porque a decisão pode tornar a pergunta
irrelevante.

**Não há conserto proposto.** Tirar a habilidade da família, dar `mat`/`atk`,
mexer no alcance ou mexer no piso são decisões de conteúdo.

---

**Medido:** no meio da campanha a magia dos bichos derruba um herói em **20
golpes**, contra o seu alvo de uns 8 — e vai a **33** com a roda de
progressão cheia. As outras três metades (físico do meio, físico do fim, magia
do fim) estão no alvo ou perto: 7,5, 9,8 e 6,6.

**As duas explicações candidatas foram medidas e as duas caíram:** a razão
magia-contra-defesa-mágica é 1,59 no meio e 1,67 no fim, e a física é 1,47 a
1,74 — praticamente a mesma coisa. Não é bicho fraco nem herói defendendo
demais. **Não há mecanismo consertado; há o fato.**

A próxima medida é a coluna mágica repartida **por atacante**, porque há
indício de que bichos físicos do meio lançam magia fraca e afundam a média.

**PRÉ-REGISTRO DE 30/10, escrito antes de rodar o instrumento.** O que eu
espero, e o que me faria estar errado:

1. **A coluna mágica do meio NÃO é dominada pela lançadora.** Dos 492 golpes de
   bicho que acertaram no trecho IV, **335 foram mágicos (68%)**, e dos quatro
   bichos da área só a `Garganta_de_Duna` tem papel mágico. Quatro bichos em
   parte igual dariam a ela uns 123 golpes; 335 não cabem aí. Então eu espero
   que **pelo menos 40% dos golpes mágicos venham dos outros três**. (Isto é
   limite com hipótese de turnos iguais, não medida: se a lançadora sobrevive
   muito mais que os outros, o limite cai sozinho — e é o próprio instrumento
   que diz quantos turnos cada um teve.)
2. **E espero que a média da coluna esteja entre duas populações opostas:** a
   `Garganta_de_Duna` derrubando em bem **menos** de 20 golpes, e os outros em
   bem **mais**. Se for isso, o 20,0 é artefato de composição um nível abaixo da
   divisão que eu já tinha feito, e o conserto não é na magia: é em quem a
   lança.

**O que derruba as duas de uma vez:** se a `Garganta_de_Duna` ficar com a
maioria dos golpes mágicos **e** o dano por golpe dela estiver perto da média
da coluna. Aí a composição não explica nada e o defeito está na ficha da
lançadora ou na conta da magia — e as duas explicações que eu já enterrei
voltariam a ser as únicas candidatas.

**Vacuidade declarada:** repartir multiplica os baldes pequenos. Balde sem
golpe sai **SEM MEDIDA** e não zero, pela mesma `_regua_do_tipo` da coluna
inteira, e cada linha sai com a contagem de golpes do lado. Linha de três
golpes não é medida de nada, e isso vale contra mim também: se a coluna do
físico de algum bicho vier com punhado de golpes, ela não serve de prova de que
o físico dele está bem.

**SEGUNDO PRÉ-REGISTRO, 30/10, escrito antes de rodar a repartição por
HABILIDADE.** A pergunta mudou: o mecanismo do dano está medido, e o que sobrou
em aberto é a **escolha**. Mesma doença na ficha nos dois trechos, e **219
golpes de piso no IV contra 0 de 220 no VII**.

1. **`canto_de_areia` é de área, então `golpes/lançamento` vai dar acima de 1** —
   espero entre 1,5 e 3. Se der isso, os 159 golpes do `Dorso_de_Gesso` são uns
   50 a 100 lançamentos, e o número que importa passa a ser esse.
2. **No VII espero ZERO lançamentos de `baforada`** nas duas fichas físicas: a IA
   simplesmente não escolheu.
3. **E espero o `Dorso_de_Gesso` escolhendo `canto_de_areia` mais vezes que o
   próprio ataque básico**, que entrega uns 64 contra o 1 do feitiço.

**O que derruba a 2, e muda a pergunta inteira:** `baforada` aparecer com
**lançamentos acima de zero e zero golpes**. Aí a IA escolheu e o feitiço não
pegou ninguém — problema de área e alvo, não de escolha — e a próxima medida
deixa de ser a regra de decisão e passa a ser o alcance. O instrumento separa os
dois casos de propósito, porque uma tabela contada por golpe os confunde: as
duas sairiam como linha ausente.

**Vacuidade declarada:** balde com poucos lançamentos não mede preferência
nenhuma. Lançamento é contado antes de qualquer sorteio de acerto, e é por isso
que ele serve: a escolha da IA aconteceu antes.

**RESULTADO, 30/10 — e ele derruba a moldura, não só a previsão.** Corrida
`_prova_pesos.gd --grupo-de seco`, 584 linhas, zero erro de execução.

| célula | bicho / habilidade | escolhas | golpes | no piso | dano/golpe |
|---|---|---|---|---|---|
| IV calibração | `Dorso_de_Gesso` / `(ataque básico)` | **115** | 94 | 0 | 63,7 |
| IV calibração | `Dorso_de_Gesso` / `canto_de_areia` | 87 | 159 | **159** | **1,0** |
| IV calibração | `Manto_de_Areia` / `canto_de_areia` | 30 | 60 | **60** | **1,0** |
| IV calibração | `Garganta_de_Duna` / `canto_de_areia` | 30 | 56 | 0 | 64,0 |
| VII calibração | `Fagulha_Tecida` / `baforada` | **0** | — | — | — |
| VII calibração | `Borralho_Andante` / `baforada` | **0** | — | — | — |
| VII grupo antigo | `Fagulha_Tecida` / `baforada` | **35** | 45 | **45** | **1,0** |
| VII grupo antigo | `Borralho_Andante` / `baforada` | **22** | 45 | **45** | **1,0** |

**Não é o trecho e não é a ficha: é o GRUPO.** As quatro últimas linhas são os
mesmos três bichos, as mesmas fichas, as mesmas habilidades, o mesmo trecho. Só
o bando mudou — e o feitiço de piso passou de **zero escolhas** a **57**. Do lado
do inimigo nada varia, então a causa está do lado do herói.

Isso **não** desmente o número que foi ao cliente: "219 golpes de piso no IV
contra 0 de 220 no VII" continua verdadeiro, e as duas células eram de
calibração. O que morreu foi a leitura natural dele — *o trecho explica*.

**O pré-registro: uma acertou, duas caíram.** Golpes por lançamento deu 1,83 /
2,00 / 1,87, dentro da faixa prevista de 1,5 a 3 — logo os 159 golpes do Dorso
são **87 escolhas**, e lançamento é que é a grandeza da escolha. A segunda
acertou na calibração e caiu no grupo antigo. **A terceira caiu inteira:** eu
previ o Dorso preferindo o feitiço ao próprio ataque básico, e ele escolheu o
básico **115 vezes contra 87**. A IA não prefere o feitiço de piso; ela mistura.

**A consequência de método é maior que o item.** A IA do bicho **reage ao
bando**, então a população de golpes não é apenas de composição variável: ela é
**selecionada pelo próprio sujeito medido**. Toda medida por tipo, por atacante e
por habilidade é condicional ao bando, e nenhuma delas dizia isso.

**A próxima medida separa dois consertos opostos**, e é por isso que ela vale:
*escolheu porque a área pega mais de um* pede mexer na área ou no alvo;
*escolheu porque o básico não alcançava* pede mexer no alcance — e nesse caso o
feitiço de piso é o comportamento **certo** de um bicho sem opção, e o defeito
muda de lugar.

**Um defeito do próprio instrumento, achado na primeira corrida desta tabela e
já consertado:** o rótulo de tipo saía do balde, que só é gravado quando um
golpe sai. Em linha de zero golpes ele ainda era o `false` inicial, e `false`
impresso como "físico" é **padrão disfarçado de medida** — `anteparo_de_bruma`,
que é `tipo apoio` e não resolve golpe nenhum, saiu rotulada física. Eram **13
linhas**. Agora sai `SEM TIPO`.

**TERCEIRO PRÉ-REGISTRO, 30/10, antes de rodar a medida da ESCOLHA.** A coluna
nova é `c/bas`: de quantos lançamentos daquele feitiço o **ataque básico
alcançava alguém**. A condição é a do motor, copiada da própria IA
(`TacticsAI.gd:656`, `d >= 1 and d <= u.attack_range`), medida do tile de onde o
bicho age, depois do passo e antes da ação.

1. **Espero `c/bas` ALTO nos 87 lançamentos de `canto_de_areia` do
   `Dorso_de_Gesso`** — acima de dois terços. Ou seja: ele lança o feitiço de
   1 de dano **tendo** o básico de 63,7 ao alcance. Se for isso, a escolha é
   cega ao dano, e o conserto é na decisão ou na habilidade — não no alcance.
2. **Razão declarada antes do número:** a IA pontua habilidade com bônus de
   condição e de área (`_nota_condicao`, `_nota_apoio`), e `canto_de_areia`
   carrega `cegueira` e pega 1,8 alvos por lançamento. O meu palpite é que o
   bônus de condição paga mais que 62 pontos de dano.
3. **No VII espero a mesma coisa nas 57 escolhas do grupo antigo.** Se `c/bas`
   vier alto lá também, então a diferença entre os dois bandos **não** é
   alcance, e a pergunta anda de novo — passaria a ser o que no bando muda a
   PONTUAÇÃO, e o candidato óbvio vira quantos alvos a área pega.

**O que me derruba:** `c/bas` perto de ZERO. Aí o bicho não tinha a quem bater,
o feitiço de piso é o comportamento **certo** de quem não tem opção, o defeito
muda de lugar inteiro e passa a ser alcance — e, nesse caso, parte do item 5.1
deixa de ser defeito de balanço.

**Vacuidade declarada:** `c/bas` só vale sobre balde com lançamentos; linha de
poucas escolhas não mede preferência. E a coluna não diz **por que** a IA
preferiu — diz apenas se havia alternativa. Atribuir o motivo pede ler a
pontuação, que é outra medida.

**RESULTADO DA MEDIDA DA ESCOLHA, 30/10 — e ela NÃO escolhe entre os dois
consertos: diz que os dois existem, em bichos diferentes.**

| bicho / feitiço de piso | célula | lançamentos | com básico ao alcance |
|---|---|---|---|
| `Manto_de_Areia` / `canto_de_areia` | IV, os dois bandos | 30 + 30 | **0 e 0** |
| `Fagulha_Tecida` / `baforada` | VII grupo antigo | 35 | **4 (11%)** |
| `Dorso_de_Gesso` / `canto_de_areia` | IV, os dois bandos | 87 + 60 | **55 e 47 (63% e 78%)** |
| `Borralho_Andante` / `baforada` | VII grupo antigo | 22 | **21 (95%)** |

**As duas primeiras linhas são bichos CERTOS.** O `Manto_de_Areia` nunca tinha a
quem bater quando lançou — e no grupo antigo ele escolheu o básico 30 vezes,
todas com alcance. Repartição perfeita: bate quando alcança, lança quando não
alcança. Para ele o feitiço de piso é o comportamento correto de quem não tem
opção, e o que custa 1 de dano é o **alcance**, não a decisão.

**As duas últimas são o defeito.** O `Dorso_de_Gesso` lançou 1 de dano tendo o
próprio básico de 63,7 ao alcance **102 vezes** somando os dois bandos. O
`Borralho_Andante` fez o mesmo em 21 de 22, com `vidro_quente` de 105 no
repertório.

**Então a IA não é cega ao dano em geral — ela é cega em alguns bichos.** Dois
da mesma célula do VII fazem o oposto um do outro: 95% contra 11%. O que separa
os dois **não foi medido**, e papéis não separam (tanque, comum, comum, rápido).

**Consequência prática, e ela muda a decisão:** não há um conserto. Mexer no
alcance conserta o `Manto_de_Areia` e a `Fagulha_Tecida` e não toca no
`Dorso_de_Gesso`; mexer na decisão ou na habilidade conserta o `Dorso_de_Gesso`
e o `Borralho_Andante` e deixa o `Manto_de_Areia` **pior**, porque lhe tiraria a
única ação disponível quando não alcança ninguém.

**O pré-registro: a previsão 1 caiu como escrita.** Eu declarei `c/bas` acima de
dois terços para o `Dorso_de_Gesso` e deu **63%** — maioria, mas abaixo dos
66,7% que estavam escritos. A substância ficou de pé; o número previsto, não. A
previsão 3 rachou ao meio, e a racha é que é o achado.

**E o espelho apareceu no ataque básico, o que eu não esperava:**
`Garganta_de_Duna` / `(ataque básico)` dá **6 golpes de piso em 12** (4,7 de
média) e `Boca_de_Fornalha` / `(ataque básico)` dá **4 em 6** (3,7). Os
lançadores socam no piso pelo mesmo motivo que os físicos lançam no piso: o
atributo da ficha não paga a conta que a ação cobra.

### 5.2 Estado das cobranças

**Corrida de fechamento de 29/10, árvore parada: 1.986 cobranças, 4 falhas.**
(Em 28/10 eram 1.690 e 5.)

| suíte | passou | falhou | mudou porque |
|---|---|---|---|
| CenariosTests | 719 | 1 | +118: as onze do pacote, as duas do convite do mapa, e ~15 por campo dos **sete campos novos** |
| TacticsTests | 535 | 0 | +2: a das condições ficou verde, e entrou a âncora do Glossário |
| ProgressionTests | 384 | 0 | +7: os autoloads declarados existem mesmo |
| BalancoTests | 168 | 1 | igual |
| Tests | 37 | 0 | igual |
| InvocacoesTests | 54 | 2 | igual |
| AnimacoesTests | 22 | 0 | igual |
| **OpcoesTests** | **67** | 0 | **suíte nova**: controles, som, vídeo, disco e duas estruturais |

Das quatro falhas, **duas são pergunta sua** (as invocações, 16 contra 17, em
duas linhas) e **duas são dívida de conteúdo medida**: as 6 colocações fora da
faixa (4.3) e o Grahl, o único chefe que sobrou sem lugar (4.2). Nenhuma é
defeito solto.

**A marca do `TESTES/cobrancas_esperadas.txt` foi atualizada nesta corrida**,
com o motivo de cada total que mexeu escrito ao lado. Nenhum caiu.

---

## 6. Técnico e empacotamento

### 6.1 [x] O pacote levava arte que ninguém vê — TIRADA em 29/10, e o pacote é MUITO maior do que este item dizia

**Medido:** `art/` tem **563 MB**. O `exclude_filter` do export tira
documentação, `capturas/`, `outputs/`, `tests/`, `tools/`, `TESTES/` e as
pastas de backup — mas **não** tira:

| pasta | tamanho | quem usa |
|---|---|---|
| `art/cidades_conceitos` | 50 MB | **ninguém** |
| `art/areas_conectadas` | 47 MB | só `scripts/previews/` (cena de conferência) |
| `art/npcs_historia` | 9,1 MB | **ninguém** |
| `art/herois_vitoria` | 765 KB | **ninguém** |

- `[x]` acrescentar as quatro ao `exclude_filter`, ou pôr `.gdignore` nelas
  > **CONFERIDO 08/11 (GIRD):** JÁ ESTAVA FEITO — as quatro (`cidades_conceitos`, `areas_conectadas`, `npcs_historia`, `herois_vitoria`) estão no `exclude_filter`.
- `[x]` excluir `scenes/previews/*` também (hoje a cena de conferência do Porto
  vai no jogo publicado)
  > **CONFERIDO 08/11 (GIRD):** JÁ ESTAVA FEITO — `scenes/previews/*` está no `exclude_filter`.

`art/herois_movimento_aprovacao` (71 MB) **é usada pelo jogo** (`ArteImportada`
e `ArteMovimento`) — essa fica, apesar do nome.

**FEITO, E O ITEM ESTAVA ERRADO EM DUAS COISAS.**

Primeiro, a lista: o meu briefing ao setor mandou excluir três pastas que o
jogo USA — `herois_movimento_aprovacao`, `world_maps_conceitos` (as quatro
pinturas do mapa-múndi) e `importado` (os bonecos recortados). O setor mediu
referência por referência, recusou a lista e mandou a certa. **Uma delas este
documento já desmentia, em negrito, no parágrafo acima.** Excluir as três teria
publicado um jogo sem bonecos e sem mapa-múndi.

Segundo, e maior: **o pacote não tem 107 MB de excesso, ele tem 742 MB no
total.**

| | exe | pck | total |
|---|---|---|---|
| antes | 104,2 MB | 638,1 MB | **742,3 MB** |
| depois | 104,1 MB | 558,7 MB | **662,8 MB** |

Economia de **79,5 MB** — e não os 105,8 MB que as pastas pesam em disco,
porque **o pacote não leva o `.png`, leva a textura importada**: tamanho em
disco não prevê tamanho em pacote.

**E os 553,7 MB que sobraram não têm um culpado.** Mapeando cada textura de
volta à pasta de origem: `art/bichos` 97,8 · `herois_movimento_aprovacao` 55,8
· `importado` 36,5 · `npcs_generated` 24,1 · `world_maps_conceitos` 23,3 ·
`invocacoes_generated` 16,2 · `codex_hd_sprites` 13,7 · **e 286,4 MB espalhados
por pastas de menos de 5 MB cada**, num total de 126 pastas. Mais da metade do
pacote está em pastas pequenas, e tudo isso é arte que o jogo USA.

**Então o próximo corte não é mais faxina de filtro: é decisão de RESOLUÇÃO ou
de formato de textura, e isso é desenho.** Um beta de 663 MB é um beta que o
amigo baixa uma vez. O maior item isolado, `art/bichos` com 97,8 MB, é a arte
gerada por código do bestiário — essa se controla por parâmetro, não por
pincel.

- `[ ]` **decisão sua:** aceitar 663 MB no beta fechado, ou baixar resolução de
  textura antes de publicar

### 6.2 [A] Três cenas e um autoload mortos viajam no pacote

**CORREÇÃO DE 29/10, e ela muda a recomendação.** Eu chamei o `BattleManager` de
"autoload morto". Morto é o USO, não o código: a suíte `Tests.tscn` tem **37
cobranças vivas** rodando em cima dele. Tirar a linha do `[autoload]` derrubaria
as 37 de uma vez — e um total que despenca sem nenhuma falha aparecer é o
defeito que esta casa já batizou ("constante repetida derruba tudo").

**A ilha antiga, medida pasta por pasta:** `BattleManager.gd` (434 linhas),
`Combatant.gd` (178), `scripts/battle3d/` (1.811 em 14 arquivos),
`scenes/battle/` (1.826 em 6) e `tests/Tests.gd` (310). **4.559 linhas em 23
arquivos, e nada fora dela a referencia** — as duas únicas menções externas são
COMENTÁRIO, inclusive a do `MenuDePausa`, que cita o `fugir()` para explicar por
que a pausa não o oferece. As 37 cobranças são de mecânicas que o jogo de hoje
não tem (stamina, combo, carga elemental): nenhuma cobrança do jogo VIVO morre
se a ilha sair.

**Decisão: a ilha FICA na árvore e SAI do pacote.** Apagar 4.559 linhas é
mudança grande, irreversível e desnecessária para o beta; o que incomoda é o
peso do pacote, e isso o `exclude_filter` resolve sem apagar nada.

- `[x]` decidido por escrito por que ficam (é este parágrafo)
- `[x]` **o `exclude_filter` para `scenes/battle/*` e `scripts/battle3d/*`
  FICA SEM FAZER — fechado em 03/11 com a medida como razão, não por esquecimento**

**POR QUE A CAIXA FECHOU SEM SER FEITA.** Ela estava aberta com uma
justificativa que a medida contradiz, e as quatro razões ficam escritas para
ninguém reabrir pelo mesmo caminho:

1. **Peso não é razão.** As duas pastas somam **167 KB** (72 + 95) contra um
   `.pck` de **563 MB**: **0,03%**. O item dizia que "o que incomoda é o peso do
   pacote", e isso está errado por três ordens de grandeza.
2. **Superfície também não é razão**, e quem derruba é uma medida feita para
   outra coisa: o leitor de `.pck` escrito em 01/11 lista os **14.616 arquivos**
   do pacote **sem motor e sem chave nenhuma**. O pacote é legível por qualquer
   um, então tirar duas pastas não reduz superfície — reduz duas pastas de uma
   superfície inteiramente aberta.
3. **O custo está do lado errado.** Escrever a linha é trivial; **provar que não
   quebrou pede exportar e ABRIR o `.exe`**, porque dependência faltando de
   autoload quebra o jogo no arranque e **nenhuma suíte pega** — as suítes rodam
   da árvore, não do pacote. E essa conferência visual é sua, que é o recurso
   mais escasso que temos. Gastar um pedido seu por 0,03% é troca ruim.
4. **E deixaria a ilha pela METADE no pacote.** O `scripts/core/BattleManager.gd`
   é **autoload** e ficaria — e ele é a batalha antiga. Sairiam justamente as
   duas pastas que ninguém carrega, e ficaria a parte que o motor carrega no
   arranque. Conserto que tira o inerte e deixa o ativo.

A decisão antiga — *"a ilha FICA na árvore e SAI do pacote"* — continua válida
na primeira metade e **sem consequência prática** na segunda: a ilha só sai do
pacote se sair **inteira**, e isso é outra coisa, que virou pergunta sua no item
2.2.

**A ILHA, CONTADA COM O RECORTE NO CABEÇALHO** — porque "1.826 em 6" misturava
duas populações dentro de um parênteses de cinco palavras: contava **linhas**
sobre os `.gd` (485 + 1.341 = 1.826) e **arquivos** sobre tudo, inclusive os
`.uid`. *"X em Y" exige que X e Y varram o mesmo conjunto*, e a forma compacta é
justamente a que esconde isso, porque não sobra espaço para escrever o recorte.

*Linhas de `.gd` e `.tscn`; arquivos de código (os `.uid` ficam fora, são
ponteiros de uma linha gerados pelo motor); contados em 03/11.*

| componente | linhas | arquivos |
|---|---|---|
| `scenes/battle/` | 1.842 | 4 |
| `scripts/battle3d/` | 1.811 | 7 |
| **as duas pastas** | **3.653** | **11** |
| `scripts/core/BattleManager.gd` — autoload | 434 | 1 |
| `scripts/core/Combatant.gd` | 178 | 1 |
| `tests/Tests.gd` — 37 cobranças vivas | 310 | 1 |
| **a ilha inteira** | **4.575** | **14** |

Os **9 arquivos `.uid`** das duas pastas explicam o "23 arquivos" do parágrafo
acima: 11 + 9 + 3 = 23. Aquele número descreve **disco**, não código.

### 6.3 [x] 45 linhas estavam com a continuação colada — DESFEITAS em 29/10, e a CAUSA achada

**FEITO: 45 em 21 arquivos, nenhuma sobrou** (a varredura devolve zero em
`scripts`, `scenes`, `tests` e `tools`). Total das suítes idêntico, suíte por
suíte, antes e depois — era mudança de espaço, e tinha de ser invisível.

**E a causa não era o commit de 11/09: ele era um CASO.** Barra invertida no
fim de linha dentro de um literal de texto de Python escrito por heredoc é
engolida junto com a quebra, e a continuação do GDScript vira linha colada, com
saída válida e sem aviso. Provado nos bytes de três linhas escritas **ontem e
hoje** — o caminho que produz o dano continua em uso. A regra fechou: barra no
fim de linha só por literal cru, e se confere depois de gravar.

**E a regra foi quebrada no mesmo dia em que foi aceita, por quem a aceitou.**
Três linhas novas nasceram coladas em 29/10, depois de as 45 terem sido
desfeitas — duas de um setor e uma minha, na cobrança nova das condições. Todas
desfeitas na mesma passada. **A conferência depois de gravar não é redundância
para quem conhece a causa: as três de hoje são de gente que conhecia a causa.**

**Medido:** 45 linhas em 21 arquivos têm tabulação no meio, porque uma
expressão de várias linhas foi achatada numa só. Pior caso: `CenariosTests.gd`
(7 linhas) e `TacticsTests.gd` (6). Abri 12 das 45: todas com a mesma
assinatura, nenhuma é tabulação dentro de texto.

O código **compila e roda** — GDScript não se importa com o espaço. O que se
perdeu é leitura: linhas de 200 caracteres onde havia três.

Veio do commit `11e829be` de 11/09/2026 ("Salva projeto Godot completo"), que é
o mesmo commit do item 6.4. **É dano de ferramenta, não trabalho de ninguém.**

- `[x]` desfazer as 45, uma passada só
  > **CONFERIDO 08/11 (GIRD):** as 45 JÁ FORAM DESFEITAS. Medido pelo critério que este item declara (tabulação no meio da linha): **7 linhas em 5 arquivos**, e os cinco são do trabalho de campanha de 06-07/11 — `ConfereGatilhosDaCampanha` (3), `TacticsScene`, `FalasDaCampanha`, `GatilhosDaCampanha`, `VilaCena` (1 cada). **População nova, não as 45 antigas.**

### 6.4 [x] O `window/stretch/mode` estava morto desde 11/09 — resolvido em 29/10

**Medido:** `ProjectSettings` devolvia `disabled` enquanto o arquivo parecia
dizer `canvas_items`. O mesmo commit `11e829be` grudou um comentário de duas
linhas na chave, numa linha só, e o Godot passou a ler tudo como comentário.

**O estado atual é o certo, e por isso eu não religuei:** a interface se escala
sozinha desde 25/08 (`TelaEstilo.escala_de`, usada por 13 arquivos). Entre
25/08 e 11/09 o projeto tinha as duas coisas e a escala dobrava. Religar agora
dobraria de novo, e todo o arranjo das telas foi medido depois de 11/09.

Feito: a linha morta saiu e no lugar dela ficou o registro acima.
`ProjectSettings` devolve `disabled` antes e depois — zero mudança em
execução.

### 6.5 [B] Só existe pacote para Windows

**Medido:** um preset, `Windows Desktop`, sem assinatura (`codesign/enable=false`).

- `[ ]` decidir se o beta sai só para Windows (recomendado para o A)
- `[ ]` o `.exe` sem assinatura faz o Windows mostrar aviso de origem
  desconhecida — vale avisar quem receber

### 6.6 [x] O engasgo era SINCRONIA, não trabalho — DISSOLVIDO em 31/10

**O ITEM SAI DA LISTA, e sai por medida.** O jogo tem **ao menos o dobro de
folga** no quadro. O *"um quadro em dez custa o dobro do orçamento"* descrevia
quadro que perdeu um prazo de 60 Hz e esperou o seguinte — **não trabalho**.

Com a sincronia vertical desligada **pela API do Godot 4 e lida de volta** para
provar que pegou, o engasgo não diminui: **desaparece**. Zero de 420 quadros
acima do orçamento, nos dois modos, com o pior caso em **8,43 ms** contra 32,8.

**A prova não é o valor, é a VARIÂNCIA:** 420 quadros com **0,08 ms** entre a
mediana e o pior, nos dois modos. **Trabalho varia; cadência não.** Isso mostra
que esta ferramenta nunca mediu trabalho — e mostra sem depender de saber o que
o número é.

O resto desta seção é a cronologia, incluindo a inferência de 29/10 que ficou
**resolvida e invertida** e o enigma que ficou **não mensurável daqui**.

**Medido com `tools/MedeDesempenho.gd`**, batalha em campo, 420 quadros depois
de 60 de aquecimento:

> **CONDIÇÃO DESCONHECIDA — marcado em 31/10.** Os números abaixo podem estar
> certos; o que falta é saber **em que modo** foram tomados, e isso muda o que
> eles significam. A ferramenta instancia a cena e espera 480 quadros **sem
> avançar turno nenhum**: quem conduz é a cena, e isso depende de bandeira.
> Com `--demo-auto` a IA joga os dois lados e há decisão em todo quadro; com
> `--demo-ocioso` *ninguém age* e `TacticsAI.decidir` **nunca roda**. **"Batalha
> em campo" descreve os dois igualmente**, porque o ocioso também mostra um
> campo na tela — e a invocação não ficou escrita em documento nem em `.bat`.
>
> Isso **não** torna os números falsos: torna-os **inauditáveis**, e a distinção
> é a mesma que separa frase barrada de frase corrigida. E decide a pergunta
> aberta logo abaixo: se o rabo de 1 em 10 apareceu em **ocioso**, ele
> aconteceu com **zero chamadas da IA**, e aí `decidir` está absolvida de tudo
> — nem como palha ela entraria, porque não houve chamada para ser palha.
>
> **Já consertado na ferramenta, na mesma passada:** ela agora imprime a lista
> **crua e completa** das bandeiras recebidas e uma linha dizendo se houve
> turno de inimigo; e o aviso que dizia *"sem `--demo-*` vai medir a TELA DE
> TÍTULO"* e seguia rodando agora **recusa** — guarda que avisa e continua não
> é guarda. Medir o título continua possível, com `--medir-titulo` dito por
> extenso.
>
> A ironía, que fica registrada porque é a lição: a frase *"medida que não diz
> em que condição foi feita não se confere"* está **escrita naquele arquivo**,
> e foi por causa dela que o tamanho da janela passou a sair impresso. A
> própria medida a violava em outra dimensão. **Regra escrita não instala
> hábito.**

**A próxima corrida são DUAS**, e o desenho dispensa relógio novo dentro da
IA: `--demo-ocioso` é o **controle negativo perfeito** — mesma cena, mesmo
desenho, mesma câmera, **zero decisão**. A diferença entre as duas isola a IA
sem instrumento novo, e instrumento que já existe no produto não tem defeito
próprio para herdar.

| janela | mediana | 1 em 10 | 1 em 100 | pior |
|---|---|---|---|---|
| 1920×1080 | 15,97 ms | 33,02 | 35,99 | 37,40 |
| 1366×768 | 15,78 ms | 32,98 | 34,96 | 36,13 |
| 1024×600 | 15,82 ms | 31,95 | 35,24 | 38,64 |

**A mediana está boa e a cauda não.** ~63 quadros por segundo no meio, mas **um
quadro em dez custa o dobro do orçamento** (33 ms = 30 fps) e o pior centésimo
cai para 28. Isso não é lentidão geral: **é engasgo visível.**

**E duas medidas dizem onde o custo NÃO está:** as chamadas de desenho ficam
entre 597 e 627 o tempo todo, praticamente constantes, enquanto o tempo do
quadro DOBRA — se a cauda fosse desenho, elas subiriam junto. E o tempo é **o
mesmo** a 1920, 1366 e 1024: **quatro vezes menos pixel e o mesmo custo.** Custo
que não cai quando o pixel cai não está no pixel. As duas apontam para CPU, e o
candidato óbvio é a decisão da IA no turno — **não medido: isso é afirmação
sobre mecanismo, e o que existe é associação.** Quem fechar precisa cronometrar
`TacticsAI.decidir` separado.

**`[x]` A interface SOBREVIVE em tela pequena**, nas duas, olhada em captura
(`capturas/tela_1366x768.png` e `tela_1024x600.png`): a barra de dicas cabe
inteira, o cartão de HP/MP cabe, nada sai de quadro. **Um achado pequeno:** a
1366×768 o cartão do inimigo trunca a linha de papel — "Nv 6 Vespario · Ráp…".
Não some informação crítica, mas trunca.

**A RESSALVA QUE VALE MAIS QUE OS NÚMEROS: isto é uma RTX 2060.** Tudo acima é
**teto, não garantia** — responde "há folga NESTA máquina?", não "roda na do
jogador?". Um beta que faz 63 fps aqui pode engasgar num notebook de vídeo
integrado, e a cauda de 33 ms é exatamente o que piora lá.

- `[ ]` **você rodar o `.exe` e mandar os números da sua máquina** — a
  ferramenta imprime tudo numa tela
- `[ ]` tempo de abertura, carga entre telas e memória
- `[ ]` **controle de verdade**: o botão agora é traduzido em toda tela, mas
  **não há controle nesta máquina** — a tabela tem teste, o aperto não
- `[ ]` o que acontece se o jogo for fechado no meio de uma batalha

**TRÊS INSTRUMENTOS FALHARAM ANTES DESTES NÚMEROS SAÍREM, e dois teriam virado
número no relatório:**

1. **Cronômetro de fora:** 60 e 660 quadros, subtração, 16,5 ms por quadro —
   exatos 60 fps. Com `--disable-vsync`, **o mesmo número**. Desligar a
   sincronia e nada mudar quer dizer que o que estava sendo medido era
   **espera, não trabalho**. "60 fps com vsync" quer dizer "pelo menos 60",
   nunca "no máximo".
2. **A parte maior que o todo:** `Performance.TIME_PROCESS` deu 19,71 ms dentro
   de um quadro de 16,66 — **118% do inteiro**. Parte não pode ser maior que o
   todo, então o medidor não mede o que o nome sugere. Ficou impresso como dado
   cru **com** o aviso, e não entra em conclusão nenhuma.
3. **A pior:** a primeira corrida deu 36 chamadas de desenho e 758 primitivas.
   Isso não é batalha — **é a tela de título**, a tela mais leve do jogo. O
   relatório teria chamado a mais leve de "o desempenho do jogo". Com
   `--demo-auto` são 602 chamadas e 11.384 primitivas.

E uma quarta que só não virou número errado porque a ferramenta imprime a
condição ao lado: **`--resolution 1366x768` não pega** — o
`window/size/viewport_width=1920` do projeto ganha, e `--windowed` junto também
não resolve. Três resoluções "medidas" eram 1080p nas três. A medida passou a
redimensionar por dentro, com `DisplayServer.window_set_size`, **que é o que a
tela de opções faz** (item 3.1).

---

**RESULTADO, 30/10 — NÃO É A IA, e o 6.6 NÃO fecha: ele troca de pergunta.**

`TacticsAI.decidir` cronometrada com o relógio colado na chamada, **1.921
chamadas de inimigo em 140 lutas**, sete células:

| célula | n | mediana | p95 | pior | **> 16,7 ms** |
|---|---|---|---|---|---|
| I calibração | 114 | 2,38 | 3,85 | 7,57 | **0** |
| I grupo antigo | 190 | 1,82 | 2,78 | 3,77 | **0** |
| IV calibração | 392 | 2,78 | 4,52 | 5,73 | **0** |
| IV grupo antigo | 661 | 2,07 | 3,50 | 5,66 | **0** |
| VII calibração | 190 | 3,45 | **5,35** | 5,88 | **0** |
| VII grupo antigo | 237 | 2,57 | 4,84 | 6,17 | **0** |
| controle ≤nv9 | 137 | 2,03 | 3,08 | 3,44 | **0** |

**O argumento que decide não é o p95: são as frequências.** O rabo de tempo de
quadro acontece em **1 quadro de cada 10**. `decidir` passou do orçamento de
16,7 ms em **0 de 1.921 chamadas**. Dez por cento contra zero em mil novecentas
— não podem ser o mesmo fenômeno. **A suspeita "é a IA" está morta, e paramos
de repeti-la.**

**O que NÃO morre, e está escrito antes do número por exigência do diretor:**
morre *"a `decidir` é cara"*. Não morre *"alguma coisa no quadro é cara"*. O
engasgo continua existindo e agora está **sem suspeito**, que é pior que
suspeito errado, porque pergunta sem suspeito ninguém persegue.

**O pré-registro: a minha previsão caiu como escrita, em 1 das 7 células.** Eu
declarei p95 entre 1 e 5 ms e o VII calibração deu **5,35**. A substância — que
não é a IA — ficou de pé e foi confirmada por um argumento mais forte que o meu;
o número que eu escrevi antes, não. Pelo critério do diretor, seis células caem
em "a suspeita morre" e uma em "custa e não derruba".

**E a medida ensinou uma coisa sobre si mesma: a coluna "pior" é a menos
reprodutível.** Na primeira corrida o IV grupo antigo acusou **17,742 ms** de
pior caso; na segunda, **5,655** — mesma semente, mesmas decisões, ruído de
relógio. Mediana e p95 mal se mexeram (2,811 → 2,783; 4,559 → 4,522). **Se eu
tivesse rodado uma vez só, teria publicado que `decidir` estoura o orçamento.**

**Duas corridas separadas, como declarado:** esta é a cronometragem, com o
contador de triplas **inexistente** no código — não apenas desligado. A contagem
de triplas vai em corrida própria, porque uma ramificação no laço quente mudaria
o tempo que ela mesma mede.

**A PERGUNTA NOVA, nomeada como o diretor exigiu:** o custo está na CPU (chamadas
de desenho constantes, tempo idêntico em três resoluções), não está na decisão da
IA, e **`TIME_PROCESS` não serve de instrumento** — a própria ferramenta de 29/10
registra que ele já deu 118% do quadro, porque é suavizado entre quadros. Então
a próxima medida tem de ser um **relógio colado no trabalho da cena**, do mesmo
jeito que este foi colado na chamada da IA, e não mais um monitor da engine.

**A CONTAGEM DE TRIPLAS, e a previsão que caiu por uma ordem de grandeza.**
Corrida própria, com a bandeira ligada: média de **10 a 31 triplas avaliadas
por chamada**, mediana de 2 a 23, p95 de 34 a 97, pior 134. Eu havia previsto
**300 a 1.500**. Os testes de alcance derrubam quase tudo antes da avaliação: a
busca é **estreita**, não larga.

**E a queda fortalece a conclusão em vez de enfraquecê-la: 30 triplas não gastam
3 ms.** Daria uns 100 microssegundos por tripla, absurdo para um punhado de
contas de ponto flutuante. **O laço das triplas está fora.** Previsão que cai e
ainda aponta na mesma direção é mais informativa que previsão que acerta, porque
ela **elimina um mecanismo** em vez de confirmar um número — e o candidato que
eu nomeei antes de medir (a montagem dos `destinos`, que é busca de caminho e
nunca entrou na conta) sai daqui mais forte do que entrou.

**UMA RESSALVA ARITMÉTICA DO DIRETOR, e ela corrige o alcance da conclusão.**
"Zero de 1.921 passou de 16,7 ms" diz que `decidir` nunca estoura o orçamento
**sozinha**. Não diz que ela nunca **contribui** para um quadro estourado: 5,35
ms são 32% do orçamento, e num quadro que já estivesse em 12 ms por outro motivo
ela seria a palha. Então, com precisão:

- **sustentado:** `decidir` **não é a causa** do rabo — causa suficiente ela
  não é, e a frequência prova (1 em 10 contra 0 em 1.921);
- **NÃO medido, e esta frase não deve aparecer:** "`decidir` não tem nada a ver
  com o rabo".

**PERGUNTA ABERTA NOMEADA, que separa as duas:** *os quadros ruins coincidem com
turnos de inimigo?* Se o rabo de 1 em 10 cair **fora** dos turnos de inimigo,
`decidir` está inocente de tudo. Se coincidir, ela é co-autora de alguns, e
mexer nela volta a valer — não como causa, como **margem**.

**A sentinela do instrumento, verificada por reversão** (`BalancoTests`):
plantando `0` no lugar do `-1`, a suíte vai de **181/1 a 180/2** e a falha
imprime o valor que leu — **542**, triplas que as próprias batalhas da suíte
acumularam. Isso verifica duas coisas com uma vermelha: a sentinela reprova, e o
contador realmente conta quando ligado. Reposto por cópia de arquivo guardada
fora da árvore, bytes idênticos, e a suíte de volta em 181/1.

**AS QUATRO CORRIDAS, 31/10** — 420 quadros medidos após 60 de aquecimento,
janela 1920×1080, RTX 2060. `sincronia vertical` e `Engine.max_fps` saem
impressos pela ferramenta, lidos de volta do servidor:

| corrida | p50 | p90 | p99 | pior | **>16,7 ms** |
|---|---|---|---|---|---|
| ocioso, vsync **ligada** | 16,63 | 31,13 | 32,46 | 32,76 | **150 de 420** |
| auto, vsync **ligada** | 16,58 | 31,09 | 33,50 | 34,28 | **159 de 420** |
| ocioso, vsync **desligada** | 8,35 | 8,35 | 8,37 | **8,39** | **0 de 420** |
| auto, vsync **desligada** | 8,35 | 8,36 | 8,38 | **8,43** | **0 de 420** |

Controle positivo da contagem nas quatro: **420 de 420** acima de 1 ms. Sem ele,
um "0 de 420" não se distinguiria de contador morto — pedido do SISTEMAS, depois
de um leitor de `.pck` dele devolver "0 arquivos" por ler o layout errado.
**Zero que confirma a hipótese é o zero mais perigoso que existe.**

**O LIMITE QUE A MEDIDA SUSTENTA, e nada além dele:** nenhum dos 1.680 quadros
passou de um intervalo de ~120 Hz, logo o trabalho por quadro é **menor que 8,35
ms**. E 1000 / 8,35 = **119,8**, que é o próprio fps medido — então **o 8,35
também é cadência**, de uma segunda sincronia em ~120 Hz que não foi
identificada. O trabalho é menor que 8,35 e possivelmente **muito** menor.
Escrever "o jogo gasta 8,35 ms" seria repetir o erro do 16,63 em escala menor.

**A IA, que era a suspeita, está absolvida — e isso sobrevive a tudo porque é
comparação entre duas corridas na mesma condição.** Com vsync desligada, auto e
ocioso diferem em **0,04 ms** no pior caso. Com vsync ligada, tirar a IA inteira
move 37,9% para 35,7% — nove quadros em 420. E `TacticsAI.decidir` cronometrada
direto deu p95 de 2,8 a 5,4 ms e **0 estouros em 1.921 chamadas**. Os 6 quadros
acima do dobro que só aparecem no auto se leem como a **palha** que empurra um
quadro já na fronteira dos 16,67 — não como custo próprio.

> **A INFERÊNCIA DE 29/10 — RESOLVIDA E INVERTIDA, e deixada escrita porque
> guiou o desenho da ferramenta inteira.** O cabeçalho dizia: *"rodei de novo com
> `--disable-vsync` e deu 17,0 ms: o mesmo número. Desligar a sincronia não
> mudar nada quer dizer que o relógio de fora não estava medindo o jogo; estava
> medindo ESPERA."*
>
> Desligada pela API do 4, o número vai a **8,35** — não fica em 17. Logo
> **`--disable-vsync` nunca fez efeito**: é sintaxe do Godot 3, e o motor
> **aceitou a bandeira desconhecida sem reclamar**. Aquele "17,0" era com a
> sincronia ligada.
>
> **A conclusão de lá acabou CERTA e a prova dela era vazia.** *Acertar pela
> razão errada não conta* — e se a frase tivesse ficado sem conferência, ela
> sustentaria hoje uma conclusão verdadeira com uma prova oca, que é o modo de
> falha que nenhuma suíte pega. **Bandeira desconhecida aceita calada é irmã do
> campo que não existe aceito calado**, e é por isso que a leitura **de volta**
> (`window_get_vsync_mode`) torna esta medida confiável e a de 29/10 não.

**O QUE FICA SEM RESPOSTA, e NÃO é pendência nossa:** se o trabalho é menor que
8,4 ms, por que 150 de 420 quadros perdem um prazo de 16,67 com a sincronia
ligada? **Não mensurável daqui**, por dois motivos:

1. **Está fora do código do jogo.** O mesmo trabalho, sem vsync, nunca passou de
   8,43 — então o atraso não é nosso. O que sobra é o caminho de apresentação
   (swapchain, compositor, driver).
2. **E não informaria sobre a beta.** O próprio cabeçalho da ferramenta diz
   *"teto e não garantia: medido numa RTX 2060"*, e caminho de apresentação é
   justamente a parte que muda de máquina para máquina. Medir o compositor desta
   aqui não diz nada sobre a sua.

**E A FERRAMENTA SAIU CONSERTADA EM TRÊS PONTOS**, os três por defeito próprio
achado nesta passada: imprime a **lista crua e completa** das bandeiras recebidas
(imprimir só as conhecidas repetiria o defeito em escala menor); **conta** quadros
acima de cada corte com denominador e com quantos seriam esperados a 1 em 10
(antes só imprimia percentis, e percentil não diz quantos passaram de um corte);
e o aviso que dizia *"sem `--demo-*` vai medir a TELA DE TÍTULO"* e **seguia
rodando** agora **recusa** — guarda que avisa e continua não é guarda. Medir o
título continua possível, com `--medir-titulo` dito por extenso.

## 7. Documentos que dizem o que já não é verdade

Não é burocracia: quando alguém de fora lê o projeto, é por aqui que entra, e
cada frase errada custa uma rodada.

- `[ ]` **`01-Planejamento/Backlog.md`** (parado em 11/09). Põe como **P0** a
  "Pendência B — o sistema de builds", e **não há mais builds desde
  13/09/2026**. Dizia "1218 passam, 3 falham" (hoje 1.986 e 4). Dizia que a
  Pendência G causa as 3 falhas restantes — os nomes do kit do Bill foram
  trocados por nomes próprios em português (`Meia-Lua`, `Repique`), e a falha
  não existe mais. Cita o Vicent, que saiu em 13/09.
- `[ ]` **`04-Desenvolvimento/Fase-6-Polimento/Checklist.md`** — cobra "as 5
  suítes verdes"; são **sete**.
- `[ ]` **`STATUS.md`** — a tabela de visão geral diz que o jogo "**abre direto
  no combate**". Abre na **tela de título** desde que ela entrou. Diz
  `data/enemies/ (60)`; são **83** arquivos.
- `[ ]` **`01-Planejamento/Narrativa-Inicial.md`** — seis regiões contra 12. O
  documento já avisa isso no cabeçalho, o que é correto; fica na lista porque é
  o único texto de história do projeto e alguém vai tratá-lo como roteiro.

---

## 8. O que está bem, e por isso não aparece acima

Para a lista não parecer pior do que é:

- O ciclo fecha: título → acampamento → mapa → cidade/masmorra → preparação →
  batalha → espólio → acampamento. Tela órfã tem cobrança própria.
- Andar no mapa deixou de ficar preso: de **0 para 27 de 50** trechos entre
  cidades vizinhas, com as 23 que faltam tendo caminho por outro lado —
  nenhuma cidade isolada.
- 16 heróis com ficha, rede de esferas própria, arma e comemoração própria.
- 16 cidades, 38 interiores, 5 masmorras com 4 baús e 6 bichos cada, 25 lugares
  no mundo, 20 campos de batalha, 4 macrobiomas, 5 meios de travessia.
- 102 moradores com conversa, nenhuma apontando para o vazio.
- 83 fichas de bicho, 104 nós de habilidade, 8 classes.
- Save com migração de versão e com defesa contra arquivo ilegível.
- Nenhuma arte, som, texto ou personagem de terceiros no jogo — só três addons
  de shader MIT, e o item 2.4 é sobre o aviso, não sobre o uso.
- 1.986 cobranças, e as quatro vermelhas dizem a própria classe na mensagem.

---

## 9. A ordem que eu recomendo

**Primeiro o que depende de você**, porque o resto espera:

1. **Responda as sete do item 2.2.** São minutos para você e semanas para nós.
2. **Decida o escopo** (seção 1). Recomendo o beta fechado.
3. **Decida de onde vem o som** (2.1). É o item mais longo da lista e o mais
   caro de começar tarde.

**Depois, trabalho nosso, nesta ordem:**

4. Opções, pausa, sair, tela cheia (3.1). É o que impede alguém de jogar.
5. ~~Ícone, versão, nome do pacote (2.3) e o `exclude_filter` (6.1, 2.4, 2.5).~~
   **FEITO em 29/10/2026.** Ícone próprio com seis tamanhos, abertura, autoria
   e versão gravadas e **conferidas dentro do binário**; `exclude_filter` com
   as cinco pastas medidas; `TERCEIROS.md` e os três `LICENSE` viajando no
   pacote. O pacote foi de **742,3 MB para 662,8 MB**, e a meia hora prevista
   foi uma rodada inteira — porque três das pastas que a lista mandava excluir
   são usadas pelo jogo.
6. Os castelos (3.2). O descanso (3.3) saiu desta ordem: ele está
   **RETRATADO** — o buraco não existe desde 10/10/2026, medido em 29/10. Era
   um item que teria sido "consertado" sem nada estar quebrado.
7. As vermelhas de conteúdo que forem suas decisões (4.1, 4.2, 4.3).
8. Som entrando (2.1).
9. Falas (4.6) e tela de controles (3.4).
10. Medir o que nunca foi medido (6.6) **antes** de mandar para alguém.
11. A limpeza: 6.2, 6.3, e a passada nos documentos (seção 7).

**Fora do beta, de propósito:** as 112 telas de cidade pintada (4.8), a arte
própria do bestiário, a história completa (4.5) e a Fase 6 inteira. Nada disso
impede outra pessoa de jogar, e tentar fazer tudo junto é como esta lista
cresce para não terminar nunca.

---

## 10. O que eu não medi

Declarado para ninguém confundir silêncio com ausência:

- quantos dos 104 nós de habilidade não têm efeito em campo (4.9);
- se há mistura de 1x e HD na mesma tela (4.8);
- desempenho, carga, memória, tela pequena, controle, fechar no meio da
  batalha (6.6);
- se as 45 linhas do item 6.3 são **todas** dano (abri 12);
- quanto o pacote pesa de verdade depois da compressão — os 107 MB do item 6.1
  são tamanho de origem, não de download;
- se alguma das cobranças verdes já cobre algo desta lista. Eu li as cinco
  vermelhas; as 1.685 verdes, não — então um item daqui pode estar sendo
  cobrado por um teste que eu não abri.

**PRÉ-REGISTRO DA MEDIDA DA DECISÃO, 30/10, escrito antes de instrumentar.**
Duas medidas na mesma corrida: o tempo de `TacticsAI.decidir` separado do
quadro, e quantas triplas (tile de destino × alvo × habilidade) ela **avalia**
por chamada. Uma sozinha não decide: o tempo diz **se** custa, a contagem diz
se o custo é **largura de busca** — e são consertos diferentes.

**O critério do diretor, declarado por ele antes de eu medir:** p95 acima de
16,7 ms derruba quadro; acima de ~33 ms é engasgo visível; **abaixo de 5 ms a
suspeita morre** e paramos de dizer que é a IA. Entre 5 e 16,7 custa e não
derruba, e aí quem decide é a contagem.

**A minha previsão, separada da dele e contrária à suspeita corrente: p95 entre
1 e 5 ms — ou seja, a IA NÃO é a culpada do rabo de tempo de quadro.** A razão
vem do modelo de custo, escrita antes do número: `destinos` é da ordem de
algumas dezenas de tiles alcançáveis, `alvos` são no máximo seis heróis vivos e
o repertório medido dos bichos é de 2 a 4 habilidades. Isso dá centenas de
triplas por chamada, não dezenas de milhares, e cada tripla é um punhado de
contas de ponto flutuante.

**Previsão secundária:** entre 300 e 1.500 triplas avaliadas por chamada, e o
custo escalando com `destinos` muito mais que com o repositório.

**O que me derruba:** p95 acima de 16,7 ms. Nesse caso o palpite de todo mundo
estava certo e o meu modelo de custo subestimou alguma coisa — o candidato que
eu já nomeio é o cálculo dos próprios `destinos`, que é busca de caminho e não
entra na conta das triplas.

**Limite declarado da medida:** isto cronometra a função numa bancada sem
desenho, não na cena. Mede o custo de `decidir`, que é do que o critério trata;
não mede interação com renderização. E o contador roda em corrida **separada**
da cronometragem, porque uma ramificação a mais dentro do laço quente mudaria o
tempo que ela mesma mede.
