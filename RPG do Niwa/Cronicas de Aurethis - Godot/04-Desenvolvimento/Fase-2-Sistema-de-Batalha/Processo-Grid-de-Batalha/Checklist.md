# Checklist — Grid de Batalha

**Fase 2 — Sistema de batalha** · **Estado: ✅ concluída** · atualizado em 11/09/2026

> **ADR-006: o grid e o layout de batalha atuais estão aprovados e não se
> alteram.** Foram medidos no vídeo de referência. Quem mexer aqui sem pedido
> explícito está desfazendo trabalho conferido.

## Definição

Está pronto quando a grade decide a jogada: alcance, terreno, posição e
elemento importam mais que número bruto.

## Etapas

- `[x]` **1.** Grade com células, ocupação e bloqueio.
  - prova: `BattleGrid.gd`; `tests/TacticsTests.gd`
- `[x]` **2.** Movimento com alcance e caminho.
  - prova: `GridPathfinder.gd`
- `[x]` **3.** Alcance de habilidade com mínimo, máximo e forma
  (único, losango, linha, área).
  - prova: `TacticalSkill.gd`
- `[x]` **4.** Terreno com efeito real sobre a jogada.
  - prova: `TerrainMaps.gd`; `tests/CenariosTests.gd`
- `[x]` **5.** Os 7 elementos com matriz de fraqueza
  (Imune 0,0 · Forte 0,55 · Neutro 1,0 · Fraco 1,55).
  - prova: `Elements.gd`
- `[x]` **6.** Mira de área desenhada como contorno, com dono visível na tela.
  - prova: captura da mira, fotografando o **pior** caso e não o primeiro
- `[x]` **7.** Layout medido no vídeo de referência.
  - prova: `docs` de layout no [Diário](../../../06-Logs/Diario-de-Desenvolvimento.md); `scripts/ui/_prova_layout.gd`
- `[x]` **8.** O boneco fica preso ao **chão**, e não à tela.
  - prova: captura em `capturas/`
- `[x]` **9.** **A câmera não gira** (ADR-011, 11/09/2026): saíram as teclas
  Q/E, o giro do golpe e o passeio ocioso. Quem vira é o personagem.
  - prova: `capturas/_camera_parada_20260911/`; teste que lê o fonte e cobra as
    três rotações pelo nome, mais a dica na tela

## O que NÃO faz parte deste processo

A ordem de turno (Processo-Turnos), a substituição (Processo-Troca-de-Personagem)
e os efeitos de habilidade ainda não implementados (Fase 5).

## Armadilhas conhecidas

- **A prova de layout já aprovou telas vazias.** Uma captura que não verifica o
  que está dentro dela não é prova.
- Capturar o primeiro caso em vez do pior esconde exatamente o defeito que a
  captura existia para pegar.
