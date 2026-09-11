# Checklist — Nova Feature

Para qualquer coisa nova que entre no jogo.

## Antes de escrever a primeira linha

- `[ ]` Isto está dentro de alguma fase e processo de
  [`04-Desenvolvimento/`](../04-Desenvolvimento/)? Se não está, **é escopo novo
  e precisa do cliente.**
- `[ ]` Alguma decisão fechada manda nisto? Ver
  [Registro de Decisões](../00-Coordenacao/Registro-de-Decisoes.md).
- `[ ]` Isto contradiz alguma decisão fechada? Se contradiz: **registra e
  pergunta.** Não escolhe.
- `[ ]` Isto depende de alguma das Pendências A a F?
- `[ ]` Isto precisa de atributo novo? **Não invente** (ADR-009) — pergunte.
- `[ ]` Isto mexe no grid ou no layout de batalha? **Não mexa** (ADR-006) sem
  pedido explícito.
- `[ ]` Quem mais precisa saber? Ver as travessias obrigatórias em
  [Ordem de Desenvolvimento](../01-Planejamento/Ordem-de-Desenvolvimento.md).

## Ao desenhar a solução

- `[ ]` A regra é pura e vive em `RefCounted`, sem importar nada de cena?
- `[ ]` A cena só lê a regra e desenha?
- `[ ]` Sinal sobe, chamada desce? Nenhum `get_node("../..")`?
- `[ ]` A dependência entra por injeção, e não por busca?
- `[ ]` Filho de `Container` sem `position`/`size` à mão?
- `[ ]` Dado de domínio em tabela/recurso, separado da regra?
- `[ ]` Geometria por `SurfaceTool` (ou `MultiMesh`, sabendo que não há culling
  por instância)?

## Ao escrever

- `[ ]` Tabulação, tipagem estática, `for k: float in [...]`
- `[ ]` Nenhum `Dictionary.get(chave, padrao)` lendo chave que pode não existir
  sem conferência
- `[ ]` Valor neutro (1,0 / 0,0 / branco) comentado como "de propósito", quando
  for de propósito
- `[ ]` Comentário `##` explicando o **porquê**, com a procedência de todo número
  medido

## Ao testar

- `[ ]` Teste novo em `tests/`, rodando em `--headless`
- `[ ]` **Conferido por reversão** — desfaz o conserto, vê reprovar
- `[ ]` Se é efeito de jogo: **medido** na simulação, não só aplicado
- `[ ]` Se é tela: **capturada**, e alcançável a partir de outra tela
- `[ ]` Se é arte: conferida na **folha de contato**, nunca na captura do jogo
- `[ ]` A captura fotografa o **pior** caso, não o primeiro

## Antes de entregar

- `[ ]` [Definition of Done](Definition-of-Done.md) inteira
- `[ ]` Checklist do processo atualizado
- `[ ]` `STATUS.md` atualizado, se a fase mudou
- `[ ]` Linha no [Changelog](../06-Logs/Changelog.md)
- `[ ]` `git add` com caminho nomeado
