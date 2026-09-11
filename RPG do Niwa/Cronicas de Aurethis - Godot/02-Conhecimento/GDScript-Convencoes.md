# Convenções de GDScript

## Formatação

- **Tabulação**, nunca espaço.
- **Tipagem estática sempre que der:** `var x := 0.0`,
  `func f(a: int) -> void:`.
- Linha de comentário em torno de 80 colunas, acompanhando o que já está escrito.

## Nomes

- **Português nos nomes de coisa nova do domínio**, inglês onde já existe.
  `Condicoes`, `Identidades`, `Bestiario`, `MundoMapa` convivem com
  `TacticalUnit`, `BattleGrid`, `UnitFactory` — e está certo assim. Renomear o
  que já existe custa mais do que a consistência vale.
- `class_name` em PascalCase, um por arquivo, com o nome do arquivo.
- Constantes em `SCREAMING_SNAKE_CASE`; tabelas grandes como `const` de
  dicionário.
- Métodos e variáveis em `snake_case`. Prefixo `_` para o que é privado da cena.

## Comentários

**`##` explica o PORQUÊ, nunca o QUÊ.** O que já está no código.

```gdscript
## Lentidão mexe no MOVIMENTO, e não na agilidade. Nasceu mexendo em AGI —
## que é a leitura de RPG de turno — e a simulação mostrou que era conteúdo
## morto: 733 aplicações em cem batalhas e 17,6 turnos contra 17,6.
```

Esse comentário vale porque guarda uma **medição** que se perderia. Um que
dissesse "aplica a condição de lentidão" não valeria nada.

Quando um comentário guarda um número medido, escreva de onde o número veio —
vídeo, simulação, captura. Número sem procedência vira chute na próxima sessão.

## Arquitetura de arquivo

- **Dados de domínio em tabela/recurso; regra pura em classe `RefCounted`.**
  É o que permite testar sem abrir a janela.
- Tabela que a IA edita vive em `const` no `.gd` — um diff de dicionário se
  revisa, um `.tres` não.
- Tabela que o designer edita vive em `.tres`.
- **Regra pura não importa nada de cena.** Se um arquivo de `scripts/tactics/`
  precisar de um `Node3D`, a fronteira está no lugar errado.

## As três armadilhas que este projeto já pagou

### 1. `for` sem tipo derruba o arquivo inteiro, em silêncio

```gdscript
for k in [-1.0, 0.0, 1.0]:        # ✗ k sai SEM tipo
for k: float in [-1.0, 0.0, 1.0]: # ✓
```

A inferência falha adiante e o arquivo cai sem erro visível.

### 2. `Dictionary.get(chave, padrao)` engole chave errada

Devolve o padrão sem reclamar. **Já deixou dez inimigos sem habilidade nenhuma
neste projeto.** Ao ler tabela por chave, confira que a chave existe — ou tenha
um teste que confira.

### 3. Valor neutro parece configuração

Um multiplicador em `1.0`, uma cor em branco, uma força em `0.0` parecem
ajustados e não estão. Quando o valor neutro for legítimo, **escreva que é de
propósito** — ausência de comentário não distingue "decidido" de "esquecido".

## Testes

- Suíte nova em `tests/`, cena `.tscn` que roda em `--headless`.
- **Teste só conta depois de reprovar com o conserto desfeito.** Teste que passa
  antes e depois não testa nada.
- Teste que passa de primeira é suspeito: verifique se ele não está provando
  algo trivialmente verdadeiro. Um teste de porta que chama `entrar_em` direto
  prova que a porta funciona para quem já sabe abri-la — a única pessoa que não
  precisa de porta.
- Teste de tela precisa **medir a tela**, não o estado interno. Suíte verde não
  prova tela certa.

## Versionamento

- **`git add` com caminho nomeado.** Nunca `git add -A` nem `git add .` — mais
  de uma IA trabalha na mesma árvore, e o `-A` leva junto o trabalho inacabado
  da outra.
- Mensagem de commit no estilo do projeto: uma frase que diz **o que mudou de
  verdade**, não o arquivo tocado. `"A costa deixa de ser uma escada, e o mar
  ganha três águas"` diz mais que `"fix: terrain"`.
- Commits pequenos e frequentes. Três sessões na mesma árvore sem commit é risco
  sem benefício.

## Antes de entregar

Ver [Definition of Done](../05-Checklists/Definition-of-Done.md). Em resumo:
importar sem erro, as suítes verdes, e **prova visual ou numérica** do que
mudou.
