# Checklist — Troca de Personagem

**Fase 2 — Sistema de batalha** · **Estado: ✅ concluída** ·
atualizado em 11/09/2026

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
- `[x]` **6.** **Quem entra NÃO perde o turno.**
  - prova: `substituir` chama `iniciar_turno()` e a fase vai para `MOVER`
- `[x]` **7.** HUD e ordem de turno refletindo que quem entrou ainda pode agir.
  - prova: o alcance é recalculado da casa nova antes de a fase mudar
- `[x]` **8.** Teste conferido por reversão cobrindo o item 6.
  - prova: com `moved`/`acted` de volta, três asserts reprovam
- `[x]` **9.** Uma troca por turno, explícita.
  - prova: `_trocou_no_turno`; sem ele a troca encadeia e gira recarga de todo
    o banco num turno só

## Como foi resolvido, em 11/09/2026

A ADR-005 pedia uma mudança só: quem entra não perde o turno. O código fazia o
contrário — `moved`, `andou` e `acted` entravam marcados — e trazia uma
justificativa escrita: sem esse pedágio, a troca viraria um turno de graça.

**O argumento já estava respondido antes de ser escrito.** Quem fecha esse
buraco é a JANELA, não o pedágio: `pode_substituir()` só abre a troca com a
unidade da vez ainda intacta, então ninguém age e troca no mesmo turno. O
pedágio era um segundo freio para um carro que já tinha parado.

Hoje `substituir` chama `iniciar_turno()` — o mesmo que acontece com quem recebe
a vez pela fila — e manda a fase para `MOVER`, com o alcance recalculado da casa
nova. Sem esse recálculo o jogador veria o alcance de movimento de quem saiu.

### O buraco que apareceu ao tirar o pedágio

O limite de **uma troca por turno** saía de graça do fato de quem entrava já
chegar gasto. Tirado o pedágio, o limite foi junto, e o teste pegou na hora.

Não era estético: `substituir` chama `iniciar_turno`, e `iniciar_turno` **gira
as recargas**. Encadeando trocas, o jogador desceria uma recarga de cada pessoa
do banco dentro de um turno só, e traria a primeira de volta com a assinatura
pronta. O limite virou explícito, em `_trocou_no_turno`, zerado no começo de
cada turno e marcado **antes** de `substituicao_feita` ser emitido — quem escuta
o sinal pode perguntar `pode_substituir()` na mesma linha.

## O que NÃO faz parte deste processo

Reconfigurar árvore de habilidades no meio da luta — isso está **proibido** pela
ADR-005, e é de propósito: senão a troca viraria a porta dos fundos para
reconfigurar tudo em campo.
