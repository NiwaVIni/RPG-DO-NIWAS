# Backlog

Prioridade: **P0** bloqueia · **P1** próxima passada · **P2** na fila ·
**P3** quando sobrar tempo.
Estado: `[ ]` não começou · `[~]` em curso · `[x]` entregue e conferido ·
`[?]` aguarda o cliente

---

## P0 — aguardam decisão do cliente

Nenhuma destas é trabalho de IA. São perguntas abertas no
[Registro de Decisões](../00-Coordenacao/Registro-de-Decisoes.md).

- `[?]` **Pendência A** — a troca em campo custa o turno, contra a ADR-005. Inverter?
- `[?]` **Pendência B** — o sistema de builds existe no código, contra a ADR-004. Retirar?
- `[?]` **Pendência C** — `data/characters/*.tres` contradiz a tabela dos 16 em 11 casos. Atualizar?
- `[?]` **Pendência D** — como as 12 regiões se agrupam nos 4 macrobiomas, e o que destrava cada fronteira?
- `[?]` **Pendência E** — nomes de classe originais, ou a tabela atual manda?
- `[?]` **Pendência F** — `Bradesko` com k ou `Bradesco` com c nos arquivos e ids?

---

## P1 — Fase 5, Conteúdo

- `[~]` **Arte própria do bestiário.** É o item mais caro em aberto. 10 chefes e
  várias famílias ainda usam silhueta emprestada ou recoloração procedural —
  com a câmera afastada, Alcateia e Cardume voltam a ser o mesmo bicho.
  → [Processo-Bestiario](../04-Desenvolvimento/Fase-5-Conteudo/Processo-Bestiario/Checklist.md)
- `[~]` **Efeitos de habilidade que só têm nome.** A lista documentada é maior
  que o que `TacticalSkill`/`TacticalCombat` suportam: invocação, algumas
  condições, reflexo, ordem de turno e efeitos persistentes.
  Prioridade para os nós que mudam a estratégia de verdade.
  → [Processo-Habilidades-por-Heroi](../04-Desenvolvimento/Fase-5-Conteudo/Processo-Habilidades-por-Heroi/Checklist.md)
- `[~]` **Polimento da arte importada dos 16.** Pés no chão, altura consistente,
  contorno limpo, ruído de compressão removido. **Polir, não refazer.**
- `[ ]` **Animação das habilidades novas.** Abre quando a lista de habilidades
  fechar.

---

## P2 — dívidas das fases 2, 3 e 4

- `[ ]` **Consolidar os 4 macrobiomas** no mapa-múndi, com o motivo de bloqueio
  visível na interface. Depende da Pendência D.
- `[ ]` **Fechar o ciclo de campanha** com todas as telas alcançáveis:
  acampamento → mapa-múndi → vila/campo → preparação → batalha → recompensa.
  Já houve tela pronta que ninguém alcançava.
- `[ ]` **Marcar as vilas nas 12 regiões** — quantas, onde, e o que cada uma é.
- `[ ]` **Alinhamento da arma no HUD** — dívida herdada.
- `[ ]` **Passada de câmera e luz** nos campos já entregues, com a régua de
  proporção da referência.
- `[ ]` **Passada de leitura:** nenhum painel tapa o alvo, nenhum número
  importante fica fora da tela.

---

## P3 — quando sobrar tempo

- `[ ]` **Limpar as 9 pastas de backup em `art/`** (`importado_backup_*`,
  datadas de 06 e 07/09). São 53 MB de `art/` e boa parte é backup. Confirmar
  com o cliente antes de apagar qualquer uma.
- `[ ]` **Consolidar `capturas/`** — 84 MB em 25 subpastas de sessão.
- `[ ]` Preencher [`Diagramas/`](Diagramas/).

---

## Perguntas antigas ainda sem resposta

Vinham do quadro da Direção e continuam abertas:

| De | Sobre | Estado |
|---|---|---|
| Divisão 5 | arte da Vicent 5,6% mais baixa de perfil — é a pose, não o recorte; uniformizar seria refazer | pergunta aberta |
| Divisão 5 | `TacticsAI.gd`, `TacticsTests.gd`, `Simulacao.gd` — IA pontuando habilidade usada em si mesma | verde na árvore, aguarda autorização de commit |

---

## Entregue

Registro curto do que saiu, para não se refazer por engano. O relato completo
está no [Diário de Desenvolvimento](../06-Logs/Diario-de-Desenvolvimento.md).

- `[x]` As 16 árvores pessoais, com teste de que nenhuma é igual a outra e todas
  são alcançáveis no ritmo de 2 batalhas por nível.
- `[x]` Folha de contato ampliada dos 16 lado a lado — é onde a arte se julga.
- `[x]` Animações de magia, dano e vitória. O golpe já estava medido do vídeo.
- `[x]` Mapa-múndi: 12 regiões, 20 campos, 4 meios de travessia, rotas e provisões.
- `[x]` Vila: ruas, fachadas, interiores mobiliados, porta que abre, 20 moradores.
- `[x]` Bestiário de 60 fichas em 24 famílias, com balanço medido.
- `[x]` Condições temporárias — as 7 da tabela.
- `[x]` A tela da árvore pessoal chegando à ficha do herói.
- `[x]` Teste que encontra tela órfã sozinho.
