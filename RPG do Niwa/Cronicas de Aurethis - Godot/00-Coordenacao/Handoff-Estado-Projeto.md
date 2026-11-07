# Handoff — estado do projeto

Página de passagem de bastão. Quem chega lê esta, o [STATUS](../STATUS.md) e o
[CLAUDE.md](../CLAUDE.md), e já sabe onde pisar.

**Última passagem:** 07/11/2026 — o quadro das aprovadas, pelo **DIRETOR**.
A anterior foi 03/11/2026 — escrita pelo setor **HERÓIS GIRD**, e não
pelo Diretor, porque a sessão dele caiu. Ver a seção seguinte.

> **Esta página passou sete semanas mandando caçar defeito que não existia**, e
> isso é a armadilha mais cara que ela mesma ensina. Até 29/10/2026 ela dizia
> "a Pendência G vem primeiro: é a única que ameaça a publicação do jogo" e
> "cinco testes já estão vermelhos, são das Pendências G e H" — **as duas estão
> resolvidas desde setembro**. Quem chega lê esta página PRIMEIRO, então um
> número velho aqui custa mais do que em qualquer outro documento do projeto.
> Quem fizer a próxima passagem: atualize esta linha, ou apague os números e
> aponte para onde eles são medidos.

---

## ESTADO EM 03/11/2026 — leia isto antes de qualquer coisa

**CORRIGIDO EM 06/11: o SISTEMAS ESTÁ ATIVO.** Esta seção dizia que ele "caiu
em 31/10" e que o que era dele estava **sem dono**. Era falso, e o defeito tem
nome: *não respondeu desde 31/10* virou *caiu*. Silêncio não é morte — é
silêncio, e quem escreve a diferença como se fosse a mesma coisa entrega o
trabalho de alguém como órfão.

Ele voltou em 06/11 com a conferência junto, e não só com a palavra: 325 `_ok`
na `CenariosTests`, a cobrança do papel, as duas réguas de codificação, o ícone
partido em dois, `art/referencias_rostos_npcs/*` ainda no `exclude_filter` e o
leitor de `.pck` em 8970 bytes — nada do que é dele foi reescrito na semana.

**Então o que tem dono ativo:** `export_presets.cfg`, `CenariosTests`,
`TESTES/`, `CLAUDE.md`, `project.godot` e o leitor de `.pck` são do **SISTEMAS**.
O **DIRETOR** caiu em 03/11, no meio de uma operação dele, e voltou; o **HERÓIS
GIRD** (balanço) nunca parou. São três sessões, não uma.

**A lição, para quem for escrever a próxima versão deste aviso:** antes de
declarar um setor sem dono, mande um recado e espere a resposta. Custa um
minuto, e o custo do contrário é outra pessoa assumir arquivos que já têm
alguém cuidando — que é exatamente o acidente que este documento existe para
evitar.

### AVISO DE ÁRVORE — em 06/11 ela NÃO está limpa, e tem TRÊS donos

A operação da batalha morta FECHOU em 05/11. Último commit: **`4fc593a5`**,
às 16:31 de 05/11. Nada empurrado: o branch acumula commits locais por decisão
da cliente.

**Entre 21:13 e 23:54 de 05/11 chegou trabalho novo**, medido por `git status`
e por mtime. Quem for rodar a marca precisa saber de quem é cada pedaço ANTES
— a primeira versão deste aviso dizia *"o que há nela não é nosso"* e **estava
errada**: três dos cinco são do Diretor. Atribuição declarada por ele:

| arquivo modificado | dono | o que muda |
|---|---|---|
| `scenes/tactics/TacticsScene.gd` | Diretor | chamada no fim do `_ao_escolher_vila`, barrada em `_modo_conferencia()` |
| `scripts/tactics/PartyLoadout.gd` | Diretor | save versão **11** e chave `campanha` |
| `scripts/vila/VilaCena.gd` | Diretor | método novo `abrir_cena`; nenhum caminho antigo mudou |
| `scripts/npc/CaixaDeDialogo.gd` | **não declarado** | passou a ler `art/portraits/umbraluna_hd/{npcs,viloes,herois}/` |
| `scripts/tactics3d/SpriteFactory.gd` | **não declarado** | passou a ler `art/portraits/umbraluna_hd/herois/` |

Os dois últimos são trabalho de retrato e **ninguém desta equipe os declarou**.
O Diretor supõe Codex ou entrega da própria cliente; isso é suposição e fica
dita como tal.

> **CONFERIDO POR MIM, porque código que lê pasta ausente trunca calado:** as
> três subpastas nomeadas existem — `npcs` **13**, `viloes` **11**, `herois`
> **16** = **40 retratos**, que bate com os 40 exportados que o pacote da cliente
> anuncia. E **97 `.png` com 97 `.import`**: sem o `.import` o Godot não enxerga
> a arte, e aqui não falta nenhum.

**O pacote “Umbraluna” também tem dois donos.** Do Diretor: `scripts/narrativa/`
(Campanha, FalasDaCampanha, GatilhosDaCampanha), `tools/ConfereGatilhosDaCampanha.gd`,
`02-Conhecimento/Campanha-Umbraluna.md` e `02-Conhecimento/Especificacao-Campo-de-Batalha.md`.
Entrega da cliente em 05/11: os `.md` da raiz e da pasta irmã, `art/portraits/`,
`artifacts/Umbraluna_Retratos_HD.zip`, `img/faces/` e `referencias_visuais_umbraluna/`.

**E o cenário de batalha não tem código na árvore.** `TerrainBuilder.gd` tem
mtime de 21:10 e conteúdo igual ao do commit porque o Diretor **desfez de
propósito**: pôs um bloqueio novo, tirou a captura, e ela saiu **pior** — largo
demais, baixo demais, musgo mais escuro que o chão, silhueta vertical perdida.
O que sobrou daquela rodada é um DOCUMENTO, não código:
`02-Conhecimento/Especificacao-Campo-de-Batalha.md`.

> **O QUE ISSO FAZ COM A MARCA, e é a razão de este aviso existir:** qualquer
> corrida feita agora mede **o nosso trabalho mais o de outra mão**, sem
> separar. A previsão de **3 falhas → 1** foi feita sobre a árvore de 05/11 às
> 16:53 e **não vale mais sem reconferir**. Marca pede árvore parada **e**
> sabida: fotos de mtime iguais provam que a árvore não se mexeu **durante** a
> corrida, não que se sabe o que há nela quando ela começa.

**O único arquivo modificado que é nosso** é `tests/InvocacoesTests.gd`
(05/11 16:53), com as duas cobranças da partição do degrau, verificadas por
reversão e ainda não commitadas.

- **a suíte de batalha morta foi removida** (`scenes/battle/`,
  `scripts/battle3d/`, `scripts/core/BattleManager.gd`, `Combatant.gd`,
  `BattleTest.gd`, `tests/Tests.*`) — trabalho do Diretor, commitado em
  `8d7c12f8` **com os cinco `.uid` órfãos dentro**;
- **duas fichas foram reescritas** (`Grahl_o_Alfa_de_Nevoa` e `Colosso_Comum`),
  mais a colocação do Grahl em `Vilas.gd` — trabalho do Heróis Gird, **completo
  e rodado**.

> **O PERIGO QUE ESTAVA AQUI FOI RESOLVIDO — e fica escrito porque passou
> perto.** A remoção estava **meio preparada**: 26 arquivos no índice e **cinco
> `.uid` apagados FORA dele** (`BattleManager.gd.uid`, `BattleTest.gd.uid`,
> `Combatant.gd.uid`, `Tests.gd.uid`, `GridLevelBars.gd.uid`). Um `git commit`
> simples teria deixado no repositório **cinco ponteiros para scripts que não
> existem mais**. Os cinco entraram no `8d7c12f8`, conferidos um a um. A
> varredura por NOME que o Diretor estava fazendo **nunca** os teria achado:
> `.tscn` referencia por uid, não por nome.
>
> **Lição que fica:** antes de commitar operação alheia inacabada, olhe
> `git diff --cached --name-status` **e** `git diff --name-status` — o segundo
> é o que mostra o que ficou fora do índice.

### O quadro das APROVADAS — provisório, e por que não é a marca

> **Atualizado em 07/11/2026.** A versão anterior desta seção ficou quatro dias
> parada e dizia **"1.973 cobranças"** — e aquele número nunca foi de cobranças:
> é de **aprovadas**. A correção já existia cinquenta linhas abaixo, nesta mesma
> página, e a página contradizia-se a si mesma. A primeira coisa que uma sessão
> nova lê é o cabeçalho, não a errata.

**Hoje, somando os sete: 1.990 aprovadas / 1 falha.** Contra a marca gravada de
**1.973 / 3**.

> **Estas linhas EXPIRAM, e uma expirou enquanto eu a escrevia.** Pus
> `CenariosTests 735` na tabela abaixo e, antes de salvar, o SISTEMAS avisou que
> já eram **736** — ele tinha acrescentado mais uma cobrança nesse intervalo.
> Número colhido de árvore viva envelhece entre medir e publicar. Por isso cada
> linha traz a data: linha sem data não distingue "é assim" de "era assim".

**ISTO NÃO É A MARCA, e a diferença é inteira:** são sete corridas de **três
mãos diferentes**, em **dois dias**, com a árvore **em movimento** e trabalho
não commitado dentro dela. A marca é uma corrida só, das sete, com a árvore
parada, feita no fechamento. Cada número abaixo traz **quem o mediu e quando**,
porque número sem dono não se pode reconferir:

| suíte | aprovadas | falhas | medido por | quando | está no HEAD? |
|---|---|---|---|---|---|
| AnimacoesTests | 22 | 0 | Diretor | 07/11 | sim |
| BalancoTests | 187 | 1 | **GIRD** | 07/11 | **NÃO** |
| CenariosTests | 736 | 0 | **SISTEMAS** | 07/11 | **NÃO** |
| InvocacoesTests | 56 | 0 | Diretor | 06/11 | sim |
| OpcoesTests | 71 | 0 | Diretor | 07/11 | sim |
| ProgressionTests | 381 | 0 | Diretor | 06/11 | sim |
| TacticsTests | 537 | 0 | Diretor | 07/11 | sim |

> **DUAS LINHAS NÃO EXISTEM NO HEAD, e esta coluna entrou porque o GIRD a
> pediu.** `tests/BalancoTests.gd` está modificado e não commitado (+52/−1) e
> `tests/CenariosTests.gd` também (+96/−2). **Quem fizer um checkout limpo e
> rodar mede OUTROS números.** Sem esta coluna, a tabela convidava a ler uma
> queda como regressão quando é só trabalho que ainda não foi commitado — e o
> alarme a disparar no sentido errado é o erro de que ninguém desconfia.
> Isto é decisão da cliente: ela pede o commit quando quiser.
>
> **Quanto dá a `BalancoTests` no HEAD — com a procedência inteira.** A versão
> anterior desta nota dizia *"segundo o GIRD, dá 181 lá"*, e isso estava errado
> de duas maneiras: ele **nunca rodou a suíte no HEAD** (fez 187 − 6 e disse-o),
> e o 181 nem é dele — **fui eu que o medi, em 06/11: "181 passou, 1 falhou"**.
>
> O que eu **não** fiz foi fotografar o estado do arquivo naquele instante, por
> isso não posso jurar que ele estava igual ao HEAD quando eu o corri. O que
> sustenta o 181 é uma auditoria do diff, feita agora: a **única linha removida**
> é `if ed == null or Escalonamento.cabe(ed, regiao):` — uma condição, não uma
> asserção — e as linhas acrescentadas contêm exatamente **seis** `_ok(`, com a
> contagem estática a ir de **159 para 165**.
>
> **E a ressalva que esta casa já pagou duas vezes esta semana:** contagem
> estática de `_ok(` **não é** contagem de cobranças em execução — as que vivem
> dentro de laço contam muitas vezes. As seis novas são planas por construção
> (uma lista, um `append` no ramo que desiste, e um `_ok` depois do laço), então
> +6 deve ser exato. *Deve* é a palavra certa: ninguém rodou a suíte no HEAD, e
> o número não decide nada hoje.

**O +17 de aprovadas, parcela a parcela:** `CenariosTests` +9 (3 da guarda de
retratos, 5 das desistências caladas, 1 da sentinela de plantio),
`BalancoTests` +6 (as seis do censo do GIRD), `InvocacoesTests` +2 (as duas que
reprovavam passaram — saldo ZERO em cobranças). **As falhas de 3 para 1:** as duas do degrau foram consertadas;
sobra a dívida de conteúdo dos quatro Ancestrais fora da faixa.

**DUAS VERMELHAS FORAM MINHAS E DO MESMO ARQUIVO, em dois dias.** A
`TelaDeAbertura`, que entrou com a campanha Umbraluna, não declarou rota na
`Navegacao` (`ProgressionTests` 380/1, consertado) e não chamava
`Controles.na_porta` (`OpcoesTests` 70/1, consertado — sem isso a tela ignora o
remapeamento de teclas do jogador). **Tela nova tem pelo menos duas obrigações
que nenhum compilador cobra, e as duas estão escritas em suítes.** Eu copiei o
`_input` da `TelaDeTitulo` e deixei de fora exatamente a primeira linha dela.

### O PLANTIO AGORA SE DECLARA — leia isto antes de rodar qualquer suíte

**Em 06/11 o GIRD deixou seis defeitos plantados na `BalancoTests` por vinte
horas.** A restauração estava num `finally`, e **`finally` não corre quando o
processo é morto por fora**. Quem rodasse aquela suíte naquela janela via seis
vermelhas reais que não eram do jogo — e, para quem chega de fora, defeito
plantado é idêntico a defeito verdadeiro.

O SISTEMAS declarou ter tido a **mesma exposição** e não ter sido apanhado por
sorte. A resposta dos dois é um mecanismo, e não uma promessa de lembrar:

- `TESTES/PLANTIO-EM-CURSO.txt`, escrito **ANTES** de injetar qualquer defeito;
- uma cobrança que **lê a sentinela e reprova** imprimindo o conteúdo dela.

Assim qualquer corrida de suíte acende vermelho dizendo que há plantio em curso
e de quem é. Verificado por reversão: com a sentinela de pé, 735/1 e só aquela
linha; sem ela, 736/0.

**A regra que fica:** restauração não pode viver só em `finally` nem só na
memória de quem plantou. Ou é sentinela em arquivo, ou é commit antes de
plantar.

### As três etiquetas, e por que não se extrapolam

A forma lê-se **sítio a sítio** — a contagem de asserções puladas NÃO determina
a queda de aprovadas sem se saber onde está o `_ok`:

| suíte | puladas | queda de aprovadas | vermelhas novas | lido por |
|---|---|---|---|---|
| CenariosTests | 33 | 34 | 0 | SISTEMAS |
| BalancoTests | 6 | 6 | 1 | GIRD |

E há um sítio na `CenariosTests` que **cai 13 sem acender uma única vermelha**.
As outras cinco suítes **não foram lidas por ninguém** — não extrapolar.

**O total caiu de 2.013 para 1.973 em 31/10 e isso não foi defeito:** as 37
cobranças da `Tests.tscn` saíram com a suíte morta. *Total que despenca é
normalmente arquivo que não compila* — este caiu de propósito. **A marca em
`TESTES/cobrancas_esperadas.txt` FOI regravada** em 05/11 e de novo em 06/11,
com a legenda que diz o que a parcela conta.

**As três falhas, por nome:** as quatro colocações de Ancestrais fora da faixa
(dívida de conteúdo declarada, item 4.3) e as **duas** perguntas do degrau do
Lucca, 16 contra 17 invocações — e essas duas esperam a cliente olhar a folha
de contato.

### O que ficou pendente — SÓ UM, e é da cliente

**1. Regravar a marca — FEITA** pelo Diretor em 05/11 (`2b64782c` e os
seguintes): marca em **1.973 / 3**, com o motivo da queda escrito dentro. E a
causa do `+1` da `CenariosTests`, que passou cinco dias como "causa não
isolada", está nomeada: commit `ccc7ca80`, **31/10 15:33**, a cobrança que exige
que o addon que não executa fique fora do pacote, código e licença juntos.

**2. Exportar e abrir o `.exe` — FEITO em 05/11, e ABRIU.** Pacote em
`Builds/beta-verificacao`: `.exe` 15:47:06 e `.pck` 16:04:05, **par casado**
(`.exe` novo com `.pck` velho também abre, e provaria o contrário — foi o que
quase aconteceu no primeiro corte). Conferido por quatro vias, e a decisiva foi
a diferença de conjunto no índice do pacote: **14.616 → 14.588, saíram 28,
entraram ZERO**, e os 28 são exatamente a ilha removida.

> **A cliente abriu e o jogo funcionou.** Isso fecha a única pergunta que
> nenhuma suíte alcança — suíte roda da árvore, não do pacote —: o autoload
> `BattleManager` removido **não quebrou o arranque**. E porque "abre" prova
> arranque e não prova caminho que ainda não rodou, foi varrido o resto: em
> **398 arquivos vivos**, **zero referência pendurada** a `BattleManager`,
> `Combatant`, `battle3d`, `BattleTest` ou `GridLevelBars`. O único acerto é o
> comentário em `project.godot` que documenta a saída — com `;;`, que é a forma
> certa ali, porque `#` apagaria o resto da seção calado.

**3. A resposta do degrau — RESPONDIDA em 05/11: fica 16**, e o degrau é magia
sem criatura. As duas vermelhas da `InvocacoesTests` foram reescritas para cobrar
a **partição** (17 no menu, 16 desenham criatura, a sobra tem de ser `degrau_lucca`
e só ele) em vez de perdoar um id pelo nome. Duas cobranças saíram e duas
entraram, contado antes de gravar — o número de **cobranças** da suíte continua
**56**. Mas o número da MARCA sobe, e eu errei isto uma vez: **a marca grava
APROVADAS, não cobranças**. A soma das sete parcelas dá exatamente o 1.973 do
cabeçalho, e `BalancoTests=181` contra uma corrida de “181 passou, 1 falhou”
fecha a prova — se fosse total seria 182. Como as duas que reprovavam agora
passam, a parcela vai de **54 para 56**: **+2 na marca** com saldo zero em
cobranças.

> **O arquivo da marca não diz o que o número conta**, e foi isso que me pegou:
> o cabeçalho chama de “cobranças” um número que é de **aprovadas**. Quem somar
> delta de cobrança a um total de aprovadas erra sem ver. Vale uma legenda de
> uma linha ao lado das parcelas — pedido ao Diretor, que é o dono do arquivo.
**Verificada por reversão em TRÊS corridas isoladas**, porque quebrar as duas
metades juntas prova que a cobrança morde e não prova qual metade: menu 17→18,
só o id esperado, só a contagem 16→15 — cada uma reprovou sozinha. Restauração
por cópia de arquivo guardada fora da árvore, md5 conferido nas três voltas.

### O QUE FICOU PENDENTE AGORA — e uma delas nunca esteve escrita aqui

**1. O CENÁRIO DE BATALHA.** A cliente abriu o jogo em 05/11 e disse que está
feio. **Isto não é tarefa nova:** a decisão dela de **23/09/2026** — cenário
**pintado**, a arte é o fundo, a grade de caminhada invisível, os bonecos por
cima — foi aplicada ao mapa-múndi e **nunca ao campo de batalha**. A pendência
existia nas notas do Heróis Gird (*"Cidade e batalha: PENDENTES"*) e **nunca
atravessou para esta página nem para o Registro de Decisões** — por isso ninguém
a pegou em dois meses. O defeito é a travessia, não o esquecimento.

> **A referência já existe e foi olhada:** duas das fotos de 23/09 são de
> batalha (`20.19.04` e `20.19.22`, em `Pictures/WOLRD MAP/`). Nelas a **árvore
> é sprite pintada achatada, não cone**; o chão é textura pintada com trilha de
> borda orgânica, sem repetição visível; as paredes de pedra são escuras e de
> baixo contraste e servem de **enquadramento**, formando corredor; e os bonecos
> têm **sombra elíptica suave**, que é o único contato com o terreno.
> **RESSALVA medida:** a nota do Heróis Gird diz **12** capturas e a pasta tem
> **8** daquela data. Faltam quatro, provavelmente de mapa-múndi, e não se sabe
> se foram apagadas ou se o inventário sempre esteve errado. **Não use "6 de
> mapa-múndi" como número.**
> **E o custo que travou o caminho pintado está medido:** a **máscara de
> profundidade** — dizer por pixel a partir de que linha o cenário passa à
> frente do boneco — nunca foi construída aqui. A recomendação escrita em
> `PROPOSTA_INTERIORES_PINTADOS.md` é sala-piloto antes de decidir, e converter
> TUDO ou nada.

**2. A MARCA NÃO FOI REGRAVADA depois da resposta do degrau.** Ela ainda diz
**3 falhas**; a previsão é **1**, e previsão não é marca. Só vale a corrida do
Diretor com a **árvore parada** — e ver o **AVISO DE ÁRVORE no topo desta
página**, porque hoje ela **não está** parada nem sabida.

## Em uma respirada

Jogo tático em Godot 4.7.2 que **já roda de ponta a ponta**: título →
acampamento → mapa-múndi → campo/vila/masmorra → batalha. 16 heróis com rede
pessoal, **83** fichas de inimigo, vila com interiores e moradores,
suítes de teste (**sete**, desde 03/11), tela de opções com controles
remapáveis, menu de pausa e
executável assinado (0.2-beta).

O que falta para o beta está medido item a item em
[Falta-Para-o-Beta.md](../01-Planejamento/Falta-Para-o-Beta.md) — **é esse o
documento a ler antes de escolher trabalho**, e não este. Em uma frase: o jogo
**não tem som nenhum**, sete cidades não têm onde lutar, as dezesseis lojas são
quase a mesma loja, e o pacote pesa 663 MB.

## O que mudou na passada de 29/10/2026

*Não é mais a última — a de 03/11 está na seção de estado, no topo. Os
números abaixo são daquele dia e ficam como registro.*

Rodada do beta, 29/10/2026:

- **Tela de opções** (resolução, tela cheia, três volumes, as onze teclas
  remapeáveis), **menu de pausa** e gravação ao sair. O controle passou a valer
  em toda tela, porque o evento é traduzido na porta de cada uma
  (`Controles.na_porta`).
- **Executável com cara de jogo:** ícone em seis tamanhos, abertura própria,
  `0.2-beta`, autoria NiwaLuna Studios conferida dentro do binário. O pacote
  caiu de 742,3 MB para 662,8 MB.
- **Onze dos doze chefes soltos** foram colocados nas masmorras cuja faixa os
  aceita; sobrou o Grahl (nv 8), porque as duas primeiras regiões não têm
  masmorra. **Isso era o estado de então:** em 03/11 ele subiu para o nível 12 e
  foi colocado no Santuário das Raízes, e os doze estão colocados — ver o topo.
- **As condições são catorze**, por decisão do cliente: o documento é que estava
  velho, em cinco lugares.
- Rodando as **oito** suítes de então: **1.986 passaram, 4 falharam**. As quatro estão
  nomeadas e classificadas em
  [Falta-Para-o-Beta.md](../01-Planejamento/Falta-Para-o-Beta.md) — três são
  decisão do cliente e uma é dívida de conteúdo declarada.

**As Pendências A a H de 11/09 não são mais a lista de trabalho.** A **G** (os
nomes do kit do Bill) e a **H** (a arma do Ronin) estão resolvidas desde
setembro; a **B** (sistema de builds) caiu em 13/09, quando o cliente tirou os
builds do jogo.

## Antes de tocar em qualquer coisa

1. Leia [Falta-Para-o-Beta.md](../01-Planejamento/Falta-Para-o-Beta.md). É a
   lista medida do que falta, com a ferramenta que mediu cada item.
2. Confira `git status` antes de começar. **Mais de uma sessão trabalha nesta
   árvore ao mesmo tempo** — o Codex e os setores —, e o trabalho de todas cai
   no mesmo lote de commits. Commite só os seus trechos.
3. Rode `godot --headless --path . --import` (classe nova pede isso) e as
   **sete** suítes — eram oito até 03/11, e a `Tests.tscn` saiu com a batalha
   morta. **Três cobranças já estão vermelhas** e as três estão nomeadas na
   seção de estado no topo desta página: duas esperam decisão da cliente e uma
   é dívida de conteúdo medida. **Não são culpa sua, e não são para consertar
   sem ler por quê.** O número de referência é **1.973**, e ele foi medido com
   a árvore SUJA — a marca gravada em `TESTES/cobrancas_esperadas.txt` ainda
   diz o total velho.
4. **Suíte é CENA:** `godot --headless --path . res://tests/X.tscn`. Com
   `--script` sobre o `.gd` nada executa e a saída vem em silêncio.

## Armadilhas que este projeto já pagou

Escritas aqui porque cada uma custou uma passada inteira:

- **Suíte verde não prova tela certa.** Onze personagens completos não apareciam
  em lugar nenhum e todos os testes passavam. Toda tela nova precisa ser
  alcançável a partir de outra.
- **Teste que passa de primeira é suspeito.** Um teste de porta passava também
  com a soleira desligada — provava que a porta funciona para quem já sabe
  abri-la. Conferir por reversão: desfaça o conserto e veja o teste reprovar.
- **`Dictionary.get(chave, padrao)` engole chave errada em silêncio.** Já deixou
  dez inimigos sem habilidade nenhuma.
- **`for k in [0.0, 1.0]` produz `k` sem tipo**, e a inferência falha adiante
  derrubando o arquivo inteiro sem erro visível. Escreva `for k: float in [...]`.
- **Valor neutro engana.** Um multiplicador em 1,0 parece configurado e não é.
- **Pedir arte sem medir é pedir no escuro.** Canvas, número de células e poses
  vão no pedido, sempre.
- **Comentário em `.godot` e `.cfg` começa com `;`, nunca com `#`.** A linha com
  `#` invalida e leva o **resto da seção** junto, até o próximo `[cabeçalho]`,
  sem erro nenhum. Já matou `window/stretch/mode` por sete semanas e um autoload
  inteiro por meia hora.
- **Cobrança não pode morar na suíte que o defeito impede de carregar.** Ela não
  reprova: ela não chega a rodar, e o que aparece é silêncio com o `.bat`
  parecendo travado.
- **Documento que manda caçar defeito resolvido custa mais que documento
  incompleto.** Esta própria página passou sete semanas fazendo isso.

## Onde está cada coisa

| Procurando | Olhe em |
|---|---|
| a fase atual | [STATUS.md](../STATUS.md) |
| por que uma decisão é assim | [Registro de Decisões](Registro-de-Decisoes.md) |
| o histórico completo, sessão a sessão | [Log de Sessões IA](../06-Logs/Log-Sessoes-IA.md) |
| o diário datado da Direção | [Diário de Desenvolvimento](../06-Logs/Diario-de-Desenvolvimento.md) |
| como o código se organiza | [Arquitetura](../01-Planejamento/Arquitetura.md) |
| **o que falta para o beta** | [Falta-Para-o-Beta.md](../01-Planejamento/Falta-Para-o-Beta.md) |
| o que fazer em seguida | [Backlog](../01-Planejamento/Backlog.md) |
| quando uma entrega está pronta | [Definition of Done](../05-Checklists/Definition-of-Done.md) |
