# Backlog

Prioridade: **P0** bloqueia · **P1** próxima passada · **P2** na fila ·
**P3** quando sobrar tempo.
Estado: `[ ]` não começou · `[~]` em curso · `[x]` entregue e conferido ·
`[?]` aguarda o cliente

---

## P0 — aguardam decisão do cliente

Nenhuma destas é trabalho de IA. São perguntas abertas no
[Registro de Decisões](../00-Coordenacao/Registro-de-Decisoes.md).

- `[x]` **Pendência B** — RESOLVIDA em 13/09/2026, e não por decisão pendente:
  **o cliente tirou o sistema de builds** (ADR-004 aplicada). Não há mais slot,
  build nem trilha — cada herói tem uma rede de esferas própria, e a curva, a
  mobilidade e o alcance saem de `Identidades.PERFIL`. Esta linha ficou dezenove
  dias dizendo que a única coisa que travava trabalho era uma decisão que já
  tinha sido tomada.

### Com o Codex

- `[x]` **Pendência G** — RESOLVIDA. Os nomes do kit do Bill são próprios e em
  português desde 16/09/2026 (`Meia-Lua`, `Repique`, conferidos hoje em
  `NodeCatalog.gd:362` e `:370`). As 3 falhas que ela "causava" não existem
  mais.
- `[~]` **Pendência D** — o agrupamento das 12 regiões nos 4 macrobiomas.

### Resolvidas em 11/09/2026

- `[x]` **A** — a troca em campo não custa mais o turno; a janela de uma troca
  por turno virou explícita.
- `[x]` **C** — as 16 fichas `.tres` dizem a especialidade da ADR-003.
- `[x]` **E** — a tabela dos 16 manda sobre a regra de nomes originais (ADR-012).
- `[x]` **F** — o arquivo virou `Bradesko.tres`; os ids ficam com C, por save.
- `[x]` **H** — Ronin, Lu e Kobbin destrocaram as armas.
- `[x]` **A câmera não gira mais** (ADR-011), em cena nenhuma.

---

## P0.5 — as falhas de teste

Estado em **29/10/2026**, medido rodando as oito suítes uma a uma:
**1.986 passam, 4 falham** — e as quatro vermelhas dizem a própria classe na
mensagem (duas são perguntas declaradas ao cliente, duas são dívida de conteúdo
medida). O número abaixo, de 11/09, ficou sete semanas no documento:

> ~~Estado em 11/09/2026, depois dos consertos: **1218 passam, 3 falham.**~~

- `[~]` `ProgressionTests` (3) — as 5 técnicas do Bill órfãs; a árvore dele fecha
  97 de 121; os anéis repetem atributo. **Depende da Pendência G, com o Codex.**
- `[x]` `CenariosTests` — as 77 habilidades invisíveis para a busca por nome.
  Não era a Pendência G: `CatalogoDeHabilidades` lia `NodeCatalog.HABILIDADES`
  cru e não enxergava a camada `AJUSTES_DE_IDENTIDADE`, que é quem decide o nome
  que o jogador lê. Passou a procurar na tabela montada, com a base crua atrás
  para o nome antigo também achar. O índice foi de 69 para 222 nomes.
- `[x]` `TacticsTests` — Ronin com espada na ficha e lança no desenho.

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
| HERÓIS GIRD | `tests/TacticsTests.gd:3095-3116` — rever o teste do respiro: a Arte trocou "97% da área intacta" por "perda zero abaixo da cintura" ao entrar o Ronin novo (15/09/2026) | pedido do cliente, aguarda revisão |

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
