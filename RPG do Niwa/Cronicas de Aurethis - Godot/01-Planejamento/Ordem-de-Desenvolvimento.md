# Ordem de Desenvolvimento

## A regra da ordem

A ordem **não é por importância, é por dependência**: cada etapa entrega o que a
seguinte precisa para não trabalhar no escuro.

## As seis fases

| Fase | Entrega | Estado |
|---|---|---|
| **1 — Pré-produção** | quem são os 16 e como o jogo se parece | ✅ concluída |
| **2 — Sistema de batalha** | a grade, os turnos, a troca em campo | ⚠️ entregue com dívida |
| **3 — Progressão** | o grid de habilidades por herói | ⚠️ entregue com dívida |
| **4 — Mundo** | mapa-múndi, biomas, cidades | 🔄 em curso |
| **5 — Conteúdo** | sprites, habilidades, bestiário | 🔄 **em curso** |
| **6 — Polimento** | leitura, ritmo, acabamento | ⬜ não começou |

Por que nessa ordem:

- **1 antes de tudo**, porque saber quem são os 16 decide o que se anima e o que
  se programa.
- **2 antes de 3**, porque um nó de árvore que dá "+20% de dano de área" não
  significa nada enquanto "dano de área" não existir.
- **3 antes de 5**, porque **as árvores decidem que habilidade existe** — e cada
  habilidade nova é um pedido de animação. Foi por isso que o bloco das 16
  árvores veio primeiro na passada de 30/08: é a maior dívida do projeto.
- **4 antes de 5 na parte de conteúdo de mundo**, porque sem saber onde ficam as
  vilas não há lugar para pôr NPC.
- **6 por último**, sempre, porque polir o que ainda vai mudar é trabalho jogado
  fora.

## A ordem dentro da fase atual (5 — Conteúdo)

```
 Processo-Habilidades-por-Heroi ──┐
   (o efeito real de cada nó)     ├──> Processo-Sprites-16-Herois
                                  │      (a animação de cada efeito)
 Processo-Bestiario ──────────────┘
   (a arte própria dos 60)
```

O item "animação das habilidades novas" só abre quando a lista de habilidades
estiver fechada. Pedir animação antes é pedir no escuro.

## As cinco travessias obrigatórias

Trabalho que não fecha dentro de um processo só. Quem toca um lado avisa o
outro:

| De | Para | Sobre |
|---|---|---|
| Progressão | Sprites | toda habilidade nova vira um pedido de animação |
| Progressão | Layout | a tela da árvore precisa caber 16 desenhos diferentes |
| Sprites | Layout | âncora dos pés e qual retrato o HUD lê |
| Mundo | Cidades/NPC | onde fica a vila e por onde se entra nela |
| Bestiário | Progressão | monstro não promete recompensa que a conta não paga |

## O que fica para depois, por decisão do cliente

Loja, sistema de missões e entregador de tarefas estão **fora desta rodada**.

## Histórico

O detalhe bloco a bloco, com datas, pausas e o que cada passada entregou, está
em [Diário de Desenvolvimento](../06-Logs/Diario-de-Desenvolvimento.md).
