# Handoff — estado do projeto

Página de passagem de bastão. Quem chega lê esta, o [STATUS](../STATUS.md) e o
[CLAUDE.md](../CLAUDE.md), e já sabe onde pisar.

**Última passagem:** 29/10/2026 — rodada do beta.

> **Esta página passou sete semanas mandando caçar defeito que não existia**, e
> isso é a armadilha mais cara que ela mesma ensina. Até 29/10/2026 ela dizia
> "a Pendência G vem primeiro: é a única que ameaça a publicação do jogo" e
> "cinco testes já estão vermelhos, são das Pendências G e H" — **as duas estão
> resolvidas desde setembro**. Quem chega lê esta página PRIMEIRO, então um
> número velho aqui custa mais do que em qualquer outro documento do projeto.
> Quem fizer a próxima passagem: atualize esta linha, ou apague os números e
> aponte para onde eles são medidos.

---

## Em uma respirada

Jogo tático em Godot 4.7.2 que **já roda de ponta a ponta**: título →
acampamento → mapa-múndi → campo/vila/masmorra → batalha. 16 heróis com rede
pessoal, **83** fichas de inimigo, vila com interiores e moradores, **oito**
suítes de teste, tela de opções com controles remapeáveis, menu de pausa e
executável assinado (0.2-beta).

O que falta para o beta está medido item a item em
[Falta-Para-o-Beta.md](../01-Planejamento/Falta-Para-o-Beta.md) — **é esse o
documento a ler antes de escolher trabalho**, e não este. Em uma frase: o jogo
**não tem som nenhum**, sete cidades não têm onde lutar, as dezesseis lojas são
quase a mesma loja, e o pacote pesa 663 MB.

## O que mudou na última passada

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
  masmorra.
- **As condições são catorze**, por decisão do cliente: o documento é que estava
  velho, em cinco lugares.
- Rodando as **oito** suítes: **1.986 passaram, 4 falharam**. As quatro estão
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
3. Rode `godot --headless --path . --import` (classe nova pede isso) e as oito
   suítes. **Quatro cobranças já estão vermelhas** e as quatro estão nomeadas no
   documento acima: três esperam decisão do cliente e uma é dívida de conteúdo
   medida. **Não são culpa sua, e não são para consertar sem ler por quê.**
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
