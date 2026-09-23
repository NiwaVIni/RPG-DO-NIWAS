# Proposta: escalonamento dos inimigos por região

Só proposta, **nada implementado** (ordem do Diretor, 22/09/2026).

## A regra que não se quebra

> O inimigo escala pela progressão **esperada**, nunca por uma cópia do nível do
> jogador. Quem upou acima do esperado tem de sentir que está mais forte.

Em uma linha de código isso é a diferença entre `nivel_do_bicho = f(regiao)` e
`nivel_do_bicho = party.nivel + k`. A segunda forma (a de Oblivion) apaga a
recompensa de jogar bem: o jogador luta cem batalhas e encontra exatamente os
mesmos inimigos, só que com números maiores. A primeira (a de FFX e a dos
Final Fantasy táticos) deixa a região ser um lugar: entrar cedo dói, voltar
depois é passeio — e o passeio é o prêmio.

## Como fica a tabela

O nível de cada bicho já é um campo da ficha (`EnemyData.level`) e as regiões já
existem em `MundoMapa`. A proposta é amarrar os dois com uma tabela **por
região**, e não por capítulo — o mundo é aberto por barca e salvo-conduto, e o
jogador escolhe a ordem.

| Trecho | Regiões | Nível esperado do grupo | Nível dos bichos | Chefe |
|---|---|---|---|---|
| I — Costa | Porto das Velas, Campina do Sol | 8–11 | 5–9 | 8 (Grahl) |
| II — Enseada | Águas Claras, Observatório das Marés | 11–14 | 9–13 | 11 e 14 |
| III — Raízes | Pomar Alto, Santuário das Raízes, Vigília Verde | 13–16 | 12–16 | 15 e 16 |
| IV — Areias | Oásis de Tamara, Pedra Clara, Passo das Caravanas, Necrópole | 16–19 | 15–19 | 18 |
| V — Bronze | Palácio do Sol de Bronze, Terraços da Nascente | 18–21 | 18–21 | 20 |
| VI — Geleira | Porto da Aurora, Pinho Branco, Águas de Bruma, Veio de Ferro | 20–23 | 20–23 | 22 (Ysbra) |
| VII — Fim | Mosteiro-Fortaleza, Forja sob a Geleira | 22–25 | 23–26 | a definir |

**Os bichos ficam 1 a 3 níveis ABAIXO do topo da faixa esperada.** É de propósito:
o jogador que seguiu o roteiro ganha as batalhas comuns com folga e apanha do
chefe. O chefe é quem cobra o nível cheio.

## A vantagem de quem upou bem (o que isso vale em número)

Com a curva atual (`BuildLibrary.base_de`, expoente da ficha) e a defesa dos
bichos, dois níveis de grupo acima do esperado valem, num encontro do trecho:

| Situação | Golpes para derrubar o bicho comum | Turnos até o grupo cair |
|---|---|---|
| 3 níveis abaixo do esperado | 4–5 | 6 |
| no esperado | 3 | 10 |
| 3 níveis acima | 2 | 16 |
| 6 acima (grindou de verdade) | 1–2 | não cai |

Ou seja: **upar bem encurta a batalha pela metade, e isso aparece no primeiro
turno** — que é o pedido. Nenhum bicho ganha vida por o jogador ter subido.

## Faixas de evolução (formas, ataques, IA)

Hoje cada família tem três degraus (Comum, Elite, Ancestral) e o papel decide o
truque. A proposta acrescenta o que muda em cada degrau, para que a família
pareça a mesma criatura crescendo, e não três fichas com o mesmo nome:

| Degrau | Onde aparece | Forma | Ataques | IA |
|---|---|---|---|---|
| **Comum** | trecho de origem | desenho base | golpe básico + 1 do papel | avança no mais perto |
| **Elite** | dois trechos à frente | mesmo desenho, paleta escurecida e +15% de tamanho | ganha a magia do papel (dano, cura ou barreira) | escolhe alvo pelo menor Resguardo; recua quando abaixo de 30% de vida |
| **Ancestral** (mini-chefe) | último trecho da região | segunda pose própria, aura | ganha uma assinatura da família | age em dupla: chama o Comum para a frente e conjura por trás |
| **Chefe** | fim do trecho | folha própria | assinatura única + as três magias | muda de padrão abaixo de 50% de vida |

**A mudança de padrão do chefe** é a única peça realmente nova aqui, e é a que
faz o encontro ter dois atos: acima de 50% ele usa a assinatura no grupo; abaixo,
passa a mirar quem cura e a fechar a guarda. É barato de fazer (a IA já escolhe
alvo por nota) e é o que mais muda a sensação do encontro.

## O que eu faria primeiro, se o cliente aprovar

1. A tabela de níveis por região (é só dado, e o teste de balanço já cobra papel
   e faixa de golpes).
2. O segundo padrão do chefe abaixo de 50%.
3. As faixas de Elite/Ancestral (paleta e tamanho já existem no gerador).

## O que preciso do cliente

1. A divisão em sete trechos bate com o roteiro dele?
2. O trecho VII (Mosteiro e Forja) fecha a campanha ou tem mais coisa depois?
3. Ele quer que o jogador possa entrar cedo numa região e apanhar (proposta
   atual), ou prefere que a rota seja travada até o nível esperado?
