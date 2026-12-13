# Tela de pré-batalha — o que muda, e o briefing errado que veio antes

13/12/2026. Este arquivo nasceu errado, foi cancelado, e renasceu com o
pedido certo depois da decisão da cliente. As duas partes ficam.

## O pedido aprovado

A tela `scripts/ui/BattlePrepScreen.gd` **já existe e está ligada**
(`TacticsScene.gd:481`, rota em `Navegacao.gd:62`). Não se constrói nada
nova. O que entra são **três coisas**, medidas pelo Sistemas arquivo a
arquivo:

| | |
|---|---|
| Lv | **falta** |
| barra de EXP | **falta** |
| HP e MP como `atual / máximo`, com barra | **falta** — hoje só o máximo |

`TelaEstilo.barra()` já existe, então a terceira não nasce do zero.
Retrato, nome, ATT e DEF **já estão** e ficam como estão.

**Mantém-se o que a nossa tela tem e o vídeo não:** a presteza e o
`1º Nome` em cada linha. A ordem exibida É a ordem da vez, numerada — é
isso que responde "quem começa" sem texto de ajuda. Se o espaço apertar
com os números novos, o que cede é o detalhe, não a ordem.

## Por que a cliente mudou o pedido dela de 13/09

Em 13/09/2026 ela pediu "apenas apareça quem eu irei levar para a batalha",
e a tela foi feita assim — corretamente. Em 13/12 ela escolheu acrescentar
os números, com um motivo que mudou no meio do caminho:

**o descanso foi para a estalagem e é pago** (`Descanso.gd:9`,
`EstalagemPainel`). O grupo **pode chegar ferido**. Então `atual / máximo`
carrega informação real em vez de decoração, e resolve o problema de
descobrir tarde que alguém está com a vida baixa.

## A parte errada, guardada de propósito

A primeira versão deste arquivo mandava **construir a tela do zero**,
afirmando que "não existe nada parecido no nosso jogo". Falso: ela existe,
está ligada, e foi pedido da própria cliente.

A busca foi por `pre_batalha`, `escolher_equipe`, `selecao_de_equipe`,
`PreBatalha` — **nomes inventados por quem procurou, e em português**. O
arquivo está em inglês. Mesmo erro, mesmo dia, que produziu o
[briefing dos números de dano](Briefing-Gird-Numeros-de-Dano.md).

**E um segundo defeito, no instrumento:** o comando publicado aqui e no
chat usava `grep -rln "a|b|c"` **sem `-E`**, e `|` cru em BRE é literal —
esse comando não acharia nada, existisse ou não. Medido: `grep -c "alfa|beta"`
dá **0**, `grep -c "alfa\|beta"` dá **2**. As chamadas realmente executadas
usaram `\|` e alcançavam; o que estava quebrado era a **prova distribuída**.

**A regra que fica:** comando publicado como evidência tem de rodar como
está escrito, senão quem confere mede outra coisa — e uma régua que não
pode discordar não prova ausência nenhuma.
