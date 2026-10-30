# Checklist — Polimento

**Fase 6** · **Estado: ⬜ não começou** · atualizado em 11/09/2026

> Esta fase **não abre** enquanto as Fases 4 e 5 não fecharem. Polir o que ainda
> vai mudar é trabalho jogado fora.

## Definição

Está pronto quando alguém que nunca viu o jogo consegue jogá-lo sem que ninguém
explique nada, e nada na tela o atrapalha.

## Pré-requisitos para abrir esta fase

- `[ ]` Pendências A a F respondidas pelo cliente
- `[ ]` Fase 4 fechada — os 4 macrobiomas e as vilas marcadas
- `[ ]` Fase 5 fechada — arte do bestiário e efeitos de habilidade

## Etapas previstas

### Leitura de tela
- `[ ]` Nenhum painel tapa o alvo.
- `[ ]` Nenhum número importante fica fora da tela.
- `[ ]` Todo texto legível na menor resolução suportada — texto pequeno ao longe
  pede mipmap ou fonte MSDF.
- `[ ]` Alinhamento da arma no HUD (dívida herdada da Fase 5).

### Alcançabilidade
- `[ ]` **Toda tela alcançável a partir de outra.** O teste que encontra tela
  órfã roda e passa.
- `[ ]` O ciclo fecha inteiro: acampamento → mapa-múndi → vila/campo →
  preparação → batalha → recompensa → acampamento.

### Ritmo
- `[ ]` Duração média de batalha medida e aprovada.
- `[ ]` Curva de dificuldade medida contra o ritmo de 2 batalhas por nível.
- `[ ]` Nenhuma habilidade é conteúdo morto — existir e ser escolhido são
  perguntas diferentes.

### Acabamento visual
- `[ ]` Passada de câmera e luz em todos os campos, com a régua de proporção da
  referência.
- `[ ]` Paleta consistente entre campo, vila e interior.
- `[ ]` Nenhuma mistura de 64×80 com 128×160 na mesma tela.

### Entrada de quem chega de fora
- `[ ]` Quem abre o jogo pela primeira vez entende o que fazer.
- `[ ]` Toda fala tem dono; nenhum diálogo prende o jogador.

### Limpeza
- `[ ]` Pastas de backup em `art/` resolvidas (9 hoje) — **com confirmação do
  cliente**.
- `[ ]` `capturas/` consolidada.
- `[ ]` Nenhum arquivo no repositório que ninguém lê.

## Antes de fechar a fase

- `[ ]` `godot --path . --headless --import` sem erro
- `[ ]` as **oito** suítes verdes — `Tests`, `CenariosTests`, `TacticsTests`,
  `ProgressionTests`, `BalancoTests`, `InvocacoesTests`, `AnimacoesTests` e
  `OpcoesTests`. Eram cinco quando esta linha foi escrita; medido em
  29/10/2026 rodando `tests/*.tscn` uma a uma: **1.986 passam, 4 falham**,
  e as quatro vermelhas dizem a própria classe na mensagem.
- `[ ]` `TESTES/TESTAR.bat` percorrido inteiro pelo cliente
- `[ ]` [TERCEIROS.md](../../TERCEIROS.md) conferido para publicação
