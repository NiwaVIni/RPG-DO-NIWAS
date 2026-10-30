# Definition of Done

O que faz uma entrega estar pronta neste projeto. Vale para toda fase, todo
processo, e para as duas IAs.

---

## As três condições

Uma entrega só vale quando **as três** valem ao mesmo tempo.

### 1. O projeto importa sem erro

```bash
godot --path . --headless --import
```

Nenhum erro de script novo. Um `.gd` que caiu por inferência de tipo não
aparece como falha de teste — aparece aqui.

### 2. As suítes passam

```bash
godot --headless --path . tests/Tests.tscn
godot --headless --path . tests/TacticsTests.tscn
godot --headless --path . tests/ProgressionTests.tscn
godot --headless --path . tests/BalancoTests.tscn
godot --headless --path . tests/CenariosTests.tscn
```

Ou `TESTES/TESTAR.bat`, que é o roteiro de conferência do cliente.

### 3. Existe prova visual ou numérica

Uma captura pelo harness (`--snap <caminho>`, guardada em `capturas/`) ou uma
saída de ferramenta. **Afirmar sem mostrar não conta como entrega.**

---

## As duas regras que separam teste de teatro

### Teste conferido por reversão

**Um teste só conta depois de reprovar com o conserto desfeito.** Desfaça a
correção, rode o teste, veja-o ficar vermelho, refaça a correção. Teste que passa
antes e depois não testa nada.

**Teste que passa de primeira é suspeito.** Verifique se ele não está provando
algo trivialmente verdadeiro — um teste de porta que chamava `entrar_em` direto
passava até com a soleira desligada.

### Suíte verde não prova tela certa

Já aconteceu, neste projeto:

- **onze personagens completos** que não apareciam em lugar nenhum, com todos os
  testes passando;
- **as 16 árvores** prontas, testadas, verdes e invisíveis, porque ninguém
  chamava `obter(quem)`;
- uma **prova de layout que aprovava telas vazias**;
- a **Muralha morta** — o efeito era aplicado e não mudava nada mensurável.

Mudou tela? Captura. Mudou efeito? Medição. **Toda tela nova precisa ser
alcançável a partir de outra tela.**

---

## Antes de dizer que terminou

- `[ ]` importa sem erro
- `[ ]` as **oito** suítes verdes — `Tests`, `CenariosTests`, `TacticsTests`,
  `ProgressionTests`, `BalancoTests`, `InvocacoesTests`, `AnimacoesTests`
  e `OpcoesTests`. Suíte é CENA: `godot --headless --path . tests/X.tscn`,
  nunca `--script` (por `--script` não roda cobrança nenhuma e o silêncio
  parece verde)
- `[ ]` teste novo conferido por reversão
- `[ ]` prova visual ou numérica guardada em `capturas/`
- `[ ]` nenhuma decisão fechada foi alterada sem confirmação do cliente
- `[ ]` contradição encontrada foi **registrada**, não resolvida por conta própria
- `[ ]` `git add` com caminho nomeado — nunca `-A`, nunca `.`
- `[ ]` `STATUS.md` atualizado se a fase ou o estado mudou
- `[ ]` linha no [Changelog](../06-Logs/Changelog.md)
- `[ ]` checklist do processo atualizado

---

## O que nunca é "pronto"

- Um efeito que existe mas nunca é escolhido. **Existir e ser escolhido são
  perguntas diferentes.**
- Uma tela que ninguém alcança.
- Um número sem procedência. De onde veio: vídeo, simulação, captura?
- Um valor neutro deixado sem comentário — ausência de comentário não distingue
  "decidido" de "esquecido".
