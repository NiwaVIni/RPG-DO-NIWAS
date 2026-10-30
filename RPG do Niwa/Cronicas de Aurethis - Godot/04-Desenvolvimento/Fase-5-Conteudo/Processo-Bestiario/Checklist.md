# Checklist — Bestiário

**Fase 5 — Conteúdo** · **Estado: 🔄 em curso** · atualizado em 11/09/2026

As fichas estão ao lado, em [Bestiario.md](Bestiario.md). **São 83 em
29/10/2026** — conte com `ls data/enemies/*.tres` em vez de confiar num
número escrito aqui; este dizia 60 por seis semanas.

## Definição

Está pronto quando cada bicho é reconhecível **pela silhueta, a 30 pixels, com a
cor já ilegível** — e a conta de recompensa fecha.

## Etapas

- `[x]` **1.** **83 fichas** em famílias (eram 60 quando este item foi
  escrito; 23 entraram depois).
  - prova: `data/enemies/` (60 `.tres`); `Bestiario.gd`
- `[x]` **2.** O bestiário passou de 27 para 60, e seis lobos deixaram de ser um
  só.
  - prova: `tools/FolhaBestiario.tscn`, `tools/FolhaFamiliasNovas.tscn`
- `[x]` **3.** Escala por nível, com curva-base própria.
  - prova: `Bestiario.gd`
- `[x]` **4.** EXP e balanço **medidos**, não afirmados.
  - prova: `tests/BalancoTests.gd`; `tools/AfinarBestiario.tscn`
- `[x]` **5.** Teto de três famílias por forma emprestada — para o empréstimo
  não virar seis bichos iguais.
  - prova: teste em `tests/`
- `[x]` **6.** Duas jogadas por bicho, para o combate não virar troca de tapas.
  - prova: `TacticsAI.gd`; `tools/Simulacao.tscn`
- `[~]` **7.** **A arte própria.** É o item mais caro em aberto:
  - `[ ]` os **10 chefes** — vêm primeiro, porque chefe sem silhueta própria é o
    que mais se nota
  - `[ ]` as famílias que ainda usam silhueta emprestada
  - `[ ]` substituir a recoloração procedural provisória
- `[ ]` **8.** Nenhuma família compartilhando silhueta com outra.
  - prova futura: `tools/FolhaFormas.tscn`

## Por que a arte é o gargalo

Com a câmera afastada o suficiente para a cor morrer, **Alcateia e Cardume
voltam a ser o mesmo bicho**. Isso é arte que precisa ser desenhada, e nenhum
número no código diz o contrário.

O que dá para fazer sem desenhar nada é **escolher bem o empréstimo** — e vale
dizer quais são bons e quais não são. Empréstimos ruins já registrados:
chapéu num bicho de pedra, um leviatã emprestando forma de lobo, e o Cantor de
Pedra usando corpo de golem quando deveria ser mais alto e mais fino.

## O que NÃO faz parte deste processo

O texto e a história dos chefes (`[A DEFINIR]`, depende da narrativa), e a IA de
combate (Fase 2).

## Armadilhas conhecidas

- **`Dictionary.get(chave, padrao)` já deixou dez inimigos sem habilidade
  nenhuma**, em silêncio, porque a chave estava errada e o padrão respondeu.
- **A silhueta é o requisito, não o acabamento.** A trinta pixels, com a cor
  ilegível, o que fica é a proporção.
- Duas silhuetas já foram escritas sem nunca terem sido vistas. Toda forma nova
  sai fotografada antes de entrar.
- `Bestiario.gd` usa as curvas-base do `BuildLibrary` — mexer nelas por causa da
  Pendência B mexe no balanço dos 60.
