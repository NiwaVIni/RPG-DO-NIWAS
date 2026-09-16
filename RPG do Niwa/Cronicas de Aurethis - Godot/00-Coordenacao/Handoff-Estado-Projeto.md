# Handoff — estado do projeto

Página de passagem de bastão. Quem chega lê esta, o [STATUS](../STATUS.md) e o
[CLAUDE.md](../CLAUDE.md), e já sabe onde pisar.

**Última passagem:** 11/09/2026 — reorganização da documentação.

---

## Em uma respirada

Jogo tático em Godot 4.7.2 que **já roda de ponta a ponta**: acampamento →
mapa-múndi → campo/vila → batalha. 16 heróis com árvore pessoal, 60 inimigos,
vila com interiores e moradores, 5 suítes de teste. O que falta não é estrutura
— é **arte de monstro, efeito de habilidade e três contradições de design por
resolver**.

## O que mudou na última passada

Reorganização da documentação em 11/09/2026:

- A documentação saiu de `docs/` e passou para a estrutura numerada
  (`00-Coordenacao` a `99-Templates`).
- O RPG Maker saiu do projeto por decisão do cliente. Dois documentos removidos;
  a narrativa deles foi resgatada.
- Oito comentários em `.gd` que apontavam para `docs/...` foram atualizados.
  **Só comentário — nenhuma linha de lógica.**
- As contradições entre decisão fechada e código foram **registradas, não
  resolvidas**. São as Pendências A a H do
  [Registro de Decisões](Registro-de-Decisoes.md).
- Rodando as 5 suítes para conferir: **1213 passaram, 5 falharam**. As falhas
  revelaram a **Pendência G** — o kit do Bill usa ~40 nomes do Sage de Final
  Fantasy XIV — e a **Pendência H**, a arma do Ronin.

## Antes de tocar em qualquer coisa

1. Leia as **Pendências A a H**. A **G** vem primeiro: é a única que ameaça a
   publicação do jogo.
2. Confira `git status` antes de começar. Em 11/09/2026 o Codex trabalhava na
   mesma árvore, e o trabalho das duas sessões acabou no mesmo lote de commits.
3. Rode `godot --headless --path . --import` e as 5 suítes. **Cinco testes já
   estão vermelhos** — e são das Pendências G e H, não culpa sua.

## Armadilhas que este projeto já pagou

Escritas aqui porque cada uma custou uma passada inteira:

- **Suíte verde não prova tela certa.** Onze personagens completos não apareciam
  em lugar nenhum e todos os testes passavam. Toda tela nova precisa ser
  alcançável a partir de outra.
- **Teste que passa de primeira é suspeito.** Um teste de porta passava também
  com a soleira desligada — provava que a porta funciona para quem já sabe
  abri-la. Conferir por reversão: desfaça o conserto e veja o teste reprovar.
- **`Dictionary.get(chave, padrao)` engole chave errada em silêncio.** Já deixou
  dez inimigos sem habilidade nenhuma.
- **`for k in [0.0, 1.0]` produz `k` sem tipo**, e a inferência falha adiante
  derrubando o arquivo inteiro sem erro visível. Escreva `for k: float in [...]`.
- **Valor neutro engana.** Um multiplicador em 1,0 parece configurado e não é.
- **Pedir arte sem medir é pedir no escuro.** Canvas, número de células e poses
  vão no pedido, sempre.

## Onde está cada coisa

| Procurando | Olhe em |
|---|---|
| a fase atual | [STATUS.md](../STATUS.md) |
| por que uma decisão é assim | [Registro de Decisões](Registro-de-Decisoes.md) |
| o histórico completo, sessão a sessão | [Log de Sessões IA](../06-Logs/Log-Sessoes-IA.md) |
| o diário datado da Direção | [Diário de Desenvolvimento](../06-Logs/Diario-de-Desenvolvimento.md) |
| como o código se organiza | [Arquitetura](../01-Planejamento/Arquitetura.md) |
| o que fazer em seguida | [Backlog](../01-Planejamento/Backlog.md) |
| quando uma entrega está pronta | [Definition of Done](../05-Checklists/Definition-of-Done.md) |
