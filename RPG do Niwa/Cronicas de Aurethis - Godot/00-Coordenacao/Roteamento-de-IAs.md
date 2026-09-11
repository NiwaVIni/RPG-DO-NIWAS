# Roteamento de IAs — o que vai para onde

Duas IAs trabalham neste projeto. Esta página existe porque mandar a tarefa para
a errada custa uma passada inteira.

## A regra em uma linha

**Codex desenha e gera arte. Claude Code escreve código, mede e prova.**

## Tabela de roteamento

| Tarefa | Vai para | Por quê |
|---|---|---|
| Sprites dos 16 heróis, poses novas, folhas de personagem | **Codex** | é quem desenha |
| Arte do bestiário, silhuetas de família, os 10 chefes | **Codex** | idem |
| Retratos, adereços, armas desenhadas | **Codex** | idem |
| Recorte de folha, importador de células, atlas | **Claude Code** | é código (`tools/corta_folhas.py`, `ArteImportada.gd`) |
| Regra de combate, dano, elemento, condição, IA | **Claude Code** | é lógica testável |
| Grid de progressão, nós, pré-requisitos | **Claude Code** | grafo com teste |
| Cena, câmera, HUD, layout de tela | **Claude Code** | é Godot |
| Geometria de cenário por código (`LowPoly`, `TerrainBuilder`) | **Claude Code** | é `SurfaceTool`, não desenho |
| Teste, medição, simulação, folha de conferência | **Claude Code** | é onde a prova nasce |
| Balanço numérico (EXP, curva, custo de nó) | **Claude Code** | mede-se, não se opina |
| Texto de habilidade, fala de NPC, nome de lugar | qualquer uma, **cliente aprova** | é conteúdo |
| Decisão de design | **nenhuma** — é do cliente | ver [Registro de Decisões](Registro-de-Decisoes.md) |

## Como o trabalho atravessa de uma para a outra

O ponto de contato é sempre um **arquivo**, nunca uma descrição:

- **Claude Code → Codex:** o pedido de arte sai escrito e medido em
  [Pedido-de-Arte.md](../04-Desenvolvimento/Fase-1-Pre-Producao/Processo-Estilo-Visual/Pedido-de-Arte.md),
  com canvas, número de células, poses e paleta. Pedir desenho sem medir é pedir
  no escuro, e este projeto já pagou por isso.
- **Codex → Claude Code:** a arte chega como folha em `art/importado/`. O
  recortador quebra em células e o importador liga às poses. Se a folha vier com
  outro número de células, é o importador que se adapta — o formato do canvas
  não muda sem passar pela ADR-007.

## Regras que valem para as duas

1. **Nada de asset de terceiros.** Nem sprite, nem ícone, nem retrato, nem nome.
2. **Não alterar decisão fechada.** Encontrou contradição? Registra como
   pendência e pergunta — não escolhe qual está certa.
3. **Não inventar atributo novo.** Ver ADR-009.
4. **Prova junto da entrega.** Captura ou saída numérica. Afirmar não conta.
5. **Ao versionar, `git add` com caminho nomeado.** Nunca `git add -A` nem
   `git add .` — mais de uma sessão trabalha na mesma árvore.
6. **A árvore é compartilhada.** Antes de mexer em arquivo que não é seu, veja
   se outra sessão está nele.

## Prompts prontos

- [Prompts-Codex.md](../03-Agentes/Prompts-Codex.md)
- [Prompts-Claude-Code.md](../03-Agentes/Prompts-Claude-Code.md)
