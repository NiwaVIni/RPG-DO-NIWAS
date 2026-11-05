# Handoff — estado do projeto

Página de passagem de bastão. Quem chega lê esta, o [STATUS](../STATUS.md) e o
[CLAUDE.md](../CLAUDE.md), e já sabe onde pisar.

**Última passagem:** 03/11/2026 — escrita pelo setor **HERÓIS GIRD**, e não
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

**AS DUAS OUTRAS SESSÕES DA EQUIPE NÃO EXISTEM MAIS.** O **SISTEMAS** caiu em
31/10 e o **DIRETOR** caiu em 03/11, no meio de uma operação dele. Sobrou o
**HERÓIS GIRD** (balanço). O que era deles está commitado até `f19cafa2` e **sem
dono ativo**: `export_presets.cfg`, `CenariosTests`, `TESTES/`, `CLAUDE.md`,
`project.godot` e o leitor de `.pck`.

### A árvore está LIMPA — a operação que estava no meio FECHOU em 05/11

Último commit meu: **`c4921b74`**, e os do Diretor em cima dele. Nada
empurrado: o branch acumula commits locais por decisão da cliente.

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

### A marca das cobranças, medida com a árvore suja

**1.973 cobranças, 3 falhas**, as sete suítes rodadas uma a uma em 03/11:

| suíte | passou | falhou |
|---|---|---|
| AnimacoesTests | 22 | 0 |
| BalancoTests | 181 | 1 |
| CenariosTests | 727 | 0 |
| InvocacoesTests | 54 | 2 |
| OpcoesTests | 71 | 0 |
| ProgressionTests | 381 | 0 |
| TacticsTests | 537 | 0 |

**O total CAIU de 2.013 e isso não é defeito:** as 37 cobranças da `Tests.tscn`
saíram com a suíte morta. *Total que despenca é normalmente arquivo que não
compila* — este caiu de propósito. **A marca em
`TESTES/cobrancas_esperadas.txt` ainda NÃO foi regravada**, porque era passo do
Diretor.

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

**3. A resposta do degrau** — **a única que resta**, depois de a cliente olhar
`capturas/folha_invocacoes.png` (1896×2152, as 16 criaturas × 3 poses). A mesma
resposta decide se as invocações são 16 ou 17, e duas das três falhas da suíte
esperam por ela.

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
