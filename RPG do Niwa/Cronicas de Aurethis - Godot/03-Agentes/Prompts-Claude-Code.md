# Prompts padrão — Claude Code

O Claude Code **escreve código, mede e prova**. Ver
[Roteamento de IAs](../00-Coordenacao/Roteamento-de-IAs.md).

## Abertura de sessão

```
Leia, nesta ordem: CLAUDE.md, STATUS.md e
00-Coordenacao/Registro-de-Decisoes.md (inclusive as Pendências A a F).

Rode `git status` antes de tocar em qualquer coisa: a árvore costuma estar
suja, com trabalho do Codex não commitado.

Não altere decisão fechada. Se encontrar contradição entre decisão e código,
REGISTRE como pendência e pergunte — não escolha qual está certa.
```

## Tarefa de código

```
[ABERTURA]

Tarefa: <o que precisa passar a acontecer, em uma frase>
Fase/Processo: <onde isso vive em 04-Desenvolvimento>

Restrições:
- não mexer no grid nem no layout de batalha (ADR-006)
- não inventar atributo novo (ADR-009)
- regra pura em RefCounted, sem importar nada de cena
- `git add` com caminho nomeado, nunca -A nem .

Entrega:
1. `godot --path . --headless --import` sem erro de script novo
2. as **oito** suítes verdes — `Tests`, `CenariosTests`, `TacticsTests`,
  `ProgressionTests`, `BalancoTests`, `InvocacoesTests`, `AnimacoesTests`
  e `OpcoesTests`. Suíte é CENA: `godot --headless --path . tests/X.tscn`,
  nunca `--script` (por `--script` não roda cobrança nenhuma e o silêncio
  parece verde)
3. teste novo CONFERIDO POR REVERSÃO — desfaça o conserto e mostre o teste
   reprovando. Teste que passa antes e depois não testa nada.
4. prova visual ou numérica do que mudou (captura ou saída de ferramenta)

Ao terminar, atualize STATUS.md e 06-Logs/ conforme o caso.
```

## Tarefa de balanço ou número

```
[ABERTURA]

Meça, não opine. A resposta certa é uma tabela com o número medido e de onde
ele veio (simulação, vídeo, captura) — nunca uma afirmação sobre o que
"deveria" acontecer.

Se o efeito medido for nulo, diga que é nulo. Lentidão pendurada em AGI deu
17,6 turnos contra 17,6 em cem batalhas, e isso é o que fez a condição mudar
para alcance de movimento.

Use `tools/Simulacao.tscn`, `tools/MedirPoses.tscn`, `tools/MedirMP.tscn` e
`tests/BalancoTests.tscn`.
```

## Tarefa de tela ou layout

```
[ABERTURA]

SUÍTE VERDE NÃO PROVA TELA CERTA. Já houve onze personagens completos que não
apareciam em lugar nenhum, com todos os testes passando, e uma prova de layout
que aprovava telas VAZIAS.

Entrega obrigatória:
- captura da tela real pelo harness (--snap <caminho>), guardada em capturas/
- prova de que a tela é ALCANÇÁVEL a partir de outra tela
- filho de Container nunca recebe position/size à mão — só containers aninhados,
  size_flags e stretch_ratio
- nenhum painel tapa o alvo; nenhum número importante fica fora da tela
```

## Tarefa de arte importada

```
[ABERTURA]

Você NÃO desenha — isso é do Codex. Você recorta, importa, liga célula a pose,
mede e gera a folha de contato.

Cuidado com o que falha em silêncio:
- célula pedida que não existe: o quadro é RECONSTRUÍDO, não só recuado
- o gerador procedural sai em 64×80 e a arte desenhada em 128×160; misturar as
  duas resoluções na mesma tela já foi rejeitado pelo cliente
- passada de caminhada sai da ALTURA DO CORPO (3,5%), não de pixel fixo

Ferramentas: tools/corta_folhas.py, tools/FolhaElenco.tscn,
tools/FolhaPolimento.tscn, tools/MedirPoses.tscn.
```

## As armadilhas para citar no prompt quando couber

- `Dictionary.get(chave, padrao)` engole chave errada em silêncio — já deixou
  dez inimigos sem habilidade.
- `for k in [0.0, 1.0]` produz `k` sem tipo e derruba o arquivo inteiro sem erro
  visível. Use `for k: float in [...]`.
- Valor neutro (multiplicador em 1,0) parece configurado e não está.
- Teste que passa de primeira é suspeito.

## O que nunca pedir ao Claude Code

Decisão de design. Ela é do cliente. Encontrou uma bifurcação que muda o jogo?
Registra em [Registro de Decisões](../00-Coordenacao/Registro-de-Decisoes.md) e
pergunta.
