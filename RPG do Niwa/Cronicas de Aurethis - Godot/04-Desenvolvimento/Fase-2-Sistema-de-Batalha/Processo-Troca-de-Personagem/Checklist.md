# Checklist — Troca de Personagem

**Fase 2 — Sistema de batalha** · **Estado: ⚠️ entregue com dívida** ·
atualizado em 11/09/2026

> ⚠️ **Este processo está em conflito aberto com a ADR-005.** Leia a Pendência A
> antes de mexer em qualquer coisa aqui.

## Definição

Está pronto quando trocar de personagem é uma **jogada tática**, e não um menu:
quem entra chega inteiro e pode agir no mesmo turno.

## Etapas

- `[x]` **1.** O jogador pode substituir personagens durante a batalha.
  - prova: `TacticsBattle.substituir`; sinal `substituicao_feita`
- `[x]` **2.** Quem entra ocupa a mesma casa de quem saiu.
  - prova: idem
- `[x]` **3.** Quem entra respeita o slot do herói que sai.
  - prova: `PartyLoadout.gd`
- `[x]` **4.** A troca **não** cura, **não** limpa recarga e **não** reconfigura
  a rede de habilidades no meio da luta.
  - prova: comentário e teste em `TacticsBattle.gd`
- `[x]` **5.** A troca está alcançável na interface.
  - prova: `scripts/ui/TrocaEmCampo.gd`
- `[!]` **6.** **Quem entra NÃO perde o turno.**
  - **estado atual: o código faz o contrário.**
- `[ ]` **7.** HUD e ordem de turno refletindo que quem entrou ainda pode agir.
  - bloqueado pelo item 6
- `[ ]` **8.** Teste conferido por reversão cobrindo o item 6.
  - bloqueado pelo item 6

## Pendência A — o conflito, em detalhe

**A ADR-005 diz:** quem entra em campo **não** perde o turno. Era a *única*
mudança pedida sobre a lógica que já existia.

**O código faz:** em `scripts/tactics/TacticsBattle.gd`, função `substituir`,
quem entra recebe `moved = true` e `acted = true` — ou seja, chega sem turno.

**E há uma justificativa escrita no arquivo defendendo isso:** que esse custo
"é o que a impede de ser sempre a melhor jogada", e que sem ele — podendo andar,
atacar e só então trocar — a substituição viraria um turno de graça.

O argumento do código é honesto e pode até estar certo do ponto de vista de
balanço. Mas **a decisão é do cliente, não do código.** Por isso nada foi
alterado: está registrado e aguardando resposta.

**A pergunta:** inverto o código para cumprir a ADR-005?

Se a resposta for sim, o trabalho é:
1. tirar `moved`/`acted` de quem entra em `substituir`;
2. conferir que `pode_substituir()` continua coerente (hoje a troca só abre
   enquanto a unidade da vez ainda não andou nem agiu);
3. atualizar HUD e ordem de turno;
4. teste conferido por reversão;
5. rodar a simulação de balanço para ver o que a troca de graça faz com a
   duração média das batalhas.

## O que NÃO faz parte deste processo

Reconfigurar árvore de habilidades no meio da luta — isso está **proibido** pela
ADR-005, e é de propósito: senão a troca viraria a porta dos fundos para
reconfigurar tudo em campo.
