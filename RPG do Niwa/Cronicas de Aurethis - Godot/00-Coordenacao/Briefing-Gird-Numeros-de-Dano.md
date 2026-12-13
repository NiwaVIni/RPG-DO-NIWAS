# CANCELADO — "números de dano flutuantes"

Escrito em 13/12/2026 e **cancelado no mesmo dia**. Fica como registro do
erro, não como pedido.

## O que este arquivo pedia

Que o Heróis Gird construísse o número de dano flutuante sobre o alvo,
"porque nós não temos nada disso".

## Por que foi cancelado

**Já existe, e com mais cuidado do que o pedido tinha.** Conferido na fonte:

- `scenes/tactics/TacticsScene.gd:2629` — `BattleFX.numero(fx, pos, str(int(g.dano)), ...)`, cor quente, laranja e fonte maior no crítico
- `:2575` — cura em verde, `+%d`
- `:2570` — ânima em azul, `+%d MP`
- `scripts/tactics3d/BattleFX.gd:16` — `Label3D` com salto, queda, pausa e desvanecimento

As três armadilhas que o briefing avisava já estavam pagas: usa `g.dano`
do golpe resolvido e não a prévia; cura e ânima têm sinal e cor próprios;
o número sobe `1.3` sobre a posição com `no_depth_test`. E há cobrança:
`AnimacoesTests._teste_apoio_nao_chega_como_golpe_de_dano`, nascida de um
defeito real de 08/10.

## A causa do erro, que é o que vale guardar

A busca foi `grep -rln "dano_flutuante|numero_de_dano|DamageNumber|mostrar_dano"`
— **quatro nomes inventados por quem procurou**. Esta casa chamou de
`numero`. Procurar o CONCEITO (`Label3D`, `flutuante`, `popup`) acha em
segundos.

No mesmo dia o mesmo erro produziu o
[briefing da tela de pré-batalha](Briefing-Sistemas-Tela-Pre-Batalha.md),
também cancelado.

**A regra:** o gatilho não é o assunto, é a FORMA da frase. "Não há", "não
existe", "nenhum" — toda afirmação de ausência exige varredura por conceito
e pelos USOS, em inglês e em português, nunca pelo nome imaginado.

## O que sobrou, e é decisão da cliente

O número mostra `g.dano` **calculado**; `receber_dano` devolve o
**aplicado**. Alvo com 3 de vida levando 50 vê "50" e a barra perde 3.
Não é defeito — quase todo JRPG mostra a força do golpe —, mas **não está
escrito em lugar nenhum que foi escolha**. Se a cliente quiser o número
batendo com a barra, a troca é uma linha: usar o retorno de `receber_dano`
em vez de `g.dano`.
