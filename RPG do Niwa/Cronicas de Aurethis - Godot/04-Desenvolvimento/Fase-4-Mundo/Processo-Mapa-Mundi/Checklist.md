# Checklist — Mapa-Múndi

**Fase 4 — Mundo** · **Estado: 🔄 em curso** · atualizado em 11/09/2026

## Definição

Está pronto quando o jogador olha o mapa, entende onde pode ir, entende por que
não pode ir ao resto, e chega lá.

## Etapas

- `[x]` **1.** Mapa navegável com regiões e campos: **25 regiões em 4
  macrobiomas, 20 campos, 28 rotas** (medido em `MundoMapa`, 29/10/2026;
  eram 12 regiões num mapa só quando este item foi escrito).
  - prova: `MundoMapa.gd`; `tools/FolhaMundo.tscn`
- `[x]` **2.** Rotas entre campos, com custo.
  - prova: `MundoMapa.gd`
- `[x]` **3.** Quatro meios de travessia: `a_pe`, `barca`, `corda`, `tunel`.
  Só `a_pe` é grátis; os outros três se ganham.
  - prova: `MundoMapa.gd`; `ProgressoMundo.gd`
- `[x]` **4.** Provisões e progresso de mundo.
  - prova: `ProgressoMundo.gd`
- `[x]` **5.** Tela do mapa com os nomes das regiões, alcançável pelo
  acampamento e pela tecla `M`.
  - prova: `scripts/ui/MundoScreen.gd`; captura
- `[x]` **6.** A ilha deixou de ser uma lista e virou geografia: praia, mata,
  falésia, costa com três águas, luz de dia e nuvens.
  - prova: `tools/gera_ilha.py`; `scripts/mundo/`; capturas
- `[x]` **7.** Marcar as vilas — **16 vilas, 38 interiores e 5 masmorras**,
  todas colocadas e ligadas às regiões (medido em `Vilas`, 29/10/2026).
  - depende de: [Processo-Cidades](../Processo-Cidades/Checklist.md)
- `[ ]` **8.** Passada de câmera e luz nos campos já entregues, com a régua de
  proporção da referência.
- `[?]` **9.** **Os quatro macrobiomas.** Ver Pendência D.

## Pendência D — os 4 macrobiomas não existem como camada

**A ADR-008 pede** quatro macrobiomas: Floresta, Deserto, Planície e Montanha
Nevada, cada um com silhueta distinta, e bloqueio visível entre eles.

**O código tem** 25 regiões, 20 campos e os meios de travessia — um sistema mais
granular, que funciona, mas **sem a camada dos quatro**. Não é um erro: é um
nível de detalhe diferente do pedido, que nunca foi reconciliado.

**As perguntas ao cliente:**
1. ~~Como as 12 regiões se agrupam nos 4 macrobiomas?~~ RESPONDIDO: são 25
   regiões, já agrupadas nos 4 macrobiomas em `MundoMapa.MACROBIOMAS`.
2. O que destrava cada fronteira entre biomas? **A lógica de desbloqueio é
   decisão do cliente, não da IA** (ADR-008).
3. O bloqueio se expressa pelo meio de travessia que já existe (barca, corda,
   túnel), ou por um elemento visual novo em cima disso?

## O que NÃO faz parte deste processo

A silhueta de terreno de cada bioma ([Processo-Biomas](../Processo-Biomas/Checklist.md))
e o que existe dentro da vila ([Processo-Cidades](../Processo-Cidades/Checklist.md)).

## Armadilhas conhecidas

- **Tela que ninguém alcança é trabalho que não existe.** A tela do mapa ficou
  pronta e órfã até alguém ligá-la ao acampamento. Hoje há teste que encontra
  tela órfã sozinho — use-o.
- A busca por nome já teve uma lista escrita à mão pela metade. Lista paralela
  ao dado real diverge em silêncio.
