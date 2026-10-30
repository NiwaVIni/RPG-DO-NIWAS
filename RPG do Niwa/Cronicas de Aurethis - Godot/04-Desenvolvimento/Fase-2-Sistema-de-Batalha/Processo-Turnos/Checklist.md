# Checklist — Turnos

**Fase 2 — Sistema de batalha** · **Estado: ✅ concluída** · atualizado em 11/09/2026

## Definição

Está pronto quando a rodada tem ordem previsível, a ação custa o que deve custar
e a IA joga sem fazer bobagem visível.

## Etapas

- `[x]` **1.** Ordem de turno por agilidade.
  - prova: `TacticsBattle.gd`; `tests/TacticsTests.gd`
- `[x]` **2.** Uma unidade anda e age por turno (`moved` / `acted`).
  - prova: idem
- `[x]` **3.** Recarga de habilidade contada em turnos.
  - prova: `TacticalSkill.gd`
- `[x]` **4.** As 14 condições temporárias, com contagem de turno e aplicação no
  começo da rodada.
  - prova: `Condicoes.gd`; `tests/TacticsTests.gd`
- `[x]` **5.** IA que **para de bater em quem é imune** e enxerga perigo.
  - prova: `TacticsAI.gd`; `tools/Simulacao.tscn`
- `[x]` **6.** IA pontuando habilidade usada em si mesma (cura, buff).
  - prova: verde na árvore — **aguarda autorização de commit do cliente**
- `[x]` **7.** Balanço **medido** em vez de afirmado.
  - prova: `tests/BalancoTests.gd`; `tools/Simulacao.tscn`, cem batalhas

## O que NÃO faz parte deste processo

A troca em campo (processo ao lado), e os efeitos de habilidade que ainda só
têm nome (Fase 5).

## A lição que vale registrar

**Lentidão nasceu mexendo em AGI** — que é a leitura natural num RPG de turno — e
a simulação mostrou conteúdo morto: 733 aplicações em cem batalhas, e
**17,6 turnos contra 17,6**. Nem a 50% de corte mudava.

O motivo é estrutural: aqui a agilidade só ordena a rodada e entra na chance de
acerto a 0,008 por ponto. Ordem é grossa — num campo de quatro, tirar um quinto
de AGI quase nunca troca alguém de lugar.

**Num jogo de grade, "lento" quer dizer alcançar menos casas.** Foi para lá que
a condição foi. Vale como aviso antes de pendurar qualquer condição nova em AGI.

## Armadilhas conhecidas

- A **Muralha estava morta** e nenhum teste podia saber: o efeito existia, era
  aplicado, e não mudava nada mensurável. Efeito novo precisa de medição, não só
  de teste de que foi aplicado.
- **Existir e ser escolhido são perguntas diferentes.** Uma habilidade pode estar
  cadastrada, alcançável e nunca ser escolhida pela IA — e isso não aparece em
  nenhuma suíte verde.
