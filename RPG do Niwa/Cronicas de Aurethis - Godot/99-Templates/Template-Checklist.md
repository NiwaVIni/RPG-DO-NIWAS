# Checklist — <processo>

**Estado:** ⬜ não começou · 🔄 em curso · ⚠️ entregue com dívida · ✅ concluída
**Atualizado em:** <dd/mm/aaaa>

Legenda: `[ ]` não começou · `[~]` em curso · `[x]` entregue e **conferido** ·
`[!]` reprovado · `[?]` aguarda o cliente

> Um item só vira `[x]` quando existe **prova** — captura, saída de ferramenta
> ou teste conferido por reversão. Afirmar não conta.

## Definição

O que faz este processo estar pronto, em uma frase:
<...>

## Etapas

- `[ ]` **1.** <o que tem que passar a acontecer>
  - prova: <qual captura, qual teste, qual número>
- `[ ]` **2.** <...>
  - prova: <...>
- `[ ]` **3.** <...>
  - prova: <...>

## O que NÃO faz parte deste processo

<Escrito de propósito. Ausência de linha não distingue "fora do escopo" de
"esquecido".>

## Bloqueios

| O que trava | Depende de | Estado |
|---|---|---|
| <item> | <pendência, decisão ou outro processo> | <...> |

## Antes de fechar

- `[ ]` `godot --path . --headless --import` sem erro de script novo
- `[ ]` **todas** as suítes verdes — conte-as em `tests/*.tscn` em vez de
  copiar um número daqui. Este template dizia "as 5 suítes" e foi copiado
  para checklists novos depois de já serem oito: **template com número
  dentro reproduz o número velho em cada arquivo que nasce dele**.
  Suíte é CENA (`godot --headless --path . tests/X.tscn`), nunca `--script`
- `[ ]` teste novo conferido por reversão
- `[ ]` prova visual ou numérica guardada em `capturas/`
- `[ ]` `STATUS.md` atualizado
- `[ ]` linha no Changelog (`06-Logs/Changelog.md`)
