# Checklist — Revisão

Para revisar o trabalho de uma sessão, sua ou de outra IA.

## Primeiro: o que mudou, de verdade?

- `[ ]` `git status` e `git diff` com caminho nomeado — a árvore costuma estar
  suja com trabalho de outra sessão
- `[ ]` Alguma mudança fora do que foi pedido? Por quê?
- `[ ]` Algum arquivo de outra sessão foi tocado por engano?
- `[ ]` Algum arquivo entrou no repositório sem querer? (já aconteceu: uma sonda
  `_arv.gd`, uma sonda de layout, 60 MB que ninguém lia)

## Contra as decisões fechadas

- `[ ]` Nenhuma decisão fechada foi alterada sem confirmação do cliente
- `[ ]` Nenhum atributo novo foi inventado
- `[ ]` O grid e o layout de batalha continuam intactos
- `[ ]` Nenhum nome de herói mudou; `Hanz` e `Mirin` não voltaram
- `[ ]` Arma, adereço, assinatura e traço continuam únicos por herói
- `[ ]` Nenhum asset de terceiros entrou
- `[ ]` Contradição encontrada foi **registrada como pendência**, não resolvida
  por conta própria

## Contra o código

- `[ ]` Regra pura continua sem importar cena
- `[ ]` Nenhum `get_node("../..")` novo
- `[ ]` Nenhum `position`/`size` à mão em filho de `Container`
- `[ ]` Nenhum `for k in [...]` sem tipo
- `[ ]` Nenhum `Dictionary.get` novo lendo chave sem conferência
- `[ ]` Comentário `##` explica o porquê, não repete a linha
- `[ ]` Número novo tem procedência escrita

## Contra os testes

- `[ ]` Todo teste novo foi **conferido por reversão** — e isso está dito no
  relato, não só afirmado
- `[ ]` Nenhum teste novo passa trivialmente
- `[ ]` Nenhum teste foi afrouxado para ficar verde
- `[ ]` Efeito novo foi **medido**, não só aplicado
- `[ ]` As **oito** suítes rodaram — `Tests`, `CenariosTests`, `TacticsTests`,
  `ProgressionTests`, `BalancoTests`, `InvocacoesTests`, `AnimacoesTests` e
  `OpcoesTests` — e o número total bate com o relato. Suíte é CENA
  (`tests/X.tscn`), nunca `--script`: por `--script` não roda cobrança
  nenhuma e o silêncio parece verde

## Contra a tela

- `[ ]` Existe captura do que mudou
- `[ ]` A captura mostra o **pior** caso
- `[ ]` Toda tela nova é alcançável a partir de outra
- `[ ]` Arte julgada na folha de contato, não na captura do jogo
- `[ ]` Nenhuma mistura de 64×80 com 128×160

## Contra a documentação

- `[ ]` `STATUS.md` reflete o estado real
- `[ ]` O checklist do processo foi atualizado
- `[ ]` Há linha no [Changelog](../06-Logs/Changelog.md)
- `[ ]` Decisão nova virou ADR; pendência nova virou Pendência

## As perguntas que pegam o que a lista não pega

1. **O que aqui pode falhar sem que ninguém perceba?**
2. **Este teste reprovaria se o conserto fosse desfeito?**
3. **Isto é alcançável pelo jogador?**
4. **Este número veio de onde?**
5. **Se isto está certo, por que o comentário antigo dizia o contrário?**
