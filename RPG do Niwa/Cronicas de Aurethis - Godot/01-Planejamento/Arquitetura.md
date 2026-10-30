# Arquitetura

## A ideia que organiza tudo

**Regra pura embaixo, cena em cima.** A lógica de combate, progressão e mundo
vive em classes `RefCounted` que não sabem que existe uma janela. As cenas leem
essas classes e desenham. É o que permite rodar 1159 testes em `--headless` sem
abrir o Godot.

```
 ┌─────────────────────────────────────────────────────────┐
 │ CENAS         scenes/tactics/TacticsScene.tscn          │  o que se vê
 │               scenes/battle/  ·  scripts/vila/          │
 ├─────────────────────────────────────────────────────────┤
 │ APRESENTAÇÃO  scripts/tactics3d/  scripts/ui/           │  câmera, HUD, sprite,
 │               scripts/battle3d/   scripts/npc/          │  terreno, diálogo
 ├─────────────────────────────────────────────────────────┤
 │ REGRA PURA    scripts/tactics/  scripts/core/           │  testável sem janela
 │               scripts/progression/  scripts/mundo/      │
 ├─────────────────────────────────────────────────────────┤
 │ DADOS         data/characters/  data/classes/           │  recursos .tres e
 │               data/enemies/     data/skills/            │  tabelas em código
 └─────────────────────────────────────────────────────────┘
```

## As camadas, uma a uma

### Dados — `data/`
| Pasta | Conteúdo |
|---|---|
| `characters/` | 16 recursos `CharacterData` |
| `classes/` | 8 recursos `ClassData` (**camada legada — ver Pendência C**) |
| `enemies/` | 60 recursos `EnemyData` |
| `skills/` | `SkillDatabase.gd` |

Recursos `.tres` guardam o que o designer edita. Tabelas grandes que a IA edita
(identidades, nós, condições, bestiário) ficam em `const` dentro do `.gd` — é
mais fácil de revisar em diff do que um `.tres`.

### Regra pura — `scripts/core/`
`Combatant`, `StatFormulas`, `AttackTiers`, `FieldEffect`, `Snapshot`,
`BattleManager` (único autoload do projeto).

### Regra pura — `scripts/tactics/`
O coração tático.

| Classe | Responsabilidade |
|---|---|
| `TacticsBattle` | a batalha: ordem de turno, movimento, ação, substituição |
| `TacticalCombat` | resolve dano, elemento, condição |
| `TacticalUnit` | uma unidade em campo |
| `BattleGrid` + `GridPathfinder` | a grade e como se anda nela |
| `TerrainMaps` | os campos de batalha |
| `Elements` | os 7 elementos e a matriz de fraqueza |
| `Condicoes` | as 14 condições temporárias |
| `Identidades` | **arma, adereço, assinatura e traço de cada um dos 16** |
| `TacticalSkill` + `TacticalSkillbook` + `CatalogoDeHabilidades` | habilidades |
| `Armory` + `Inventory` | equipamento |
| `TacticsAI` | decisão do inimigo |
| `Bestiario` | escala os inimigos por nível (**83** fichas) |
| `UnitFactory` | monta unidade a partir de `data/` |
| `MundoMapa` + `ProgressoMundo` | regiões, rotas, travessia, progresso |
| `PartyLoadout` | quem está em campo e quem está no banco |
| `BuildLibrary` + `TacticalBuild` | **camada em conflito com a ADR-004 — ver Pendência B** |

### Regra pura — `scripts/progression/`
| Classe | Responsabilidade |
|---|---|
| `NodeCatalog` | o conteúdo dos nós: perfis, formatos de grid, classe e categoria de cada herói |
| `ProgressionGraph` | o grafo: nós, anéis, pré-requisitos, custo |
| `CharacterProgress` | o que cada herói já desbloqueou |
| `NodeCanvas` + `ProgressionScreen` | o tabuleiro visual — **só camada de UI** |

A chave que liga herói a árvore é `ProgressionGraph.obter(u.unit_name)`. As
chaves de `NodeCatalog.ARVORES` são exatamente `Identidades.nomes()`. Nome
desconhecido cai numa roda genérica sem quebrar — não é preciso tabela de
tradução.

### Apresentação — `scripts/tactics3d/`
Câmera (`TacticsCamera`), HUD (`TacticsHUD`, `StatusPanel`), terreno
(`TerrainBuilder`, `LowPoly`), sprites (`UnitSprite3D`, `CharacterAtlas`,
`SpriteFactory`, `ArteImportada`), material PS1 (`PSXMaterial`, `RetroTexture`,
`Pixel`), mobília de rua e de interior.

### Apresentação — `scripts/ui/`, `scripts/battle3d/`, `scripts/npc/`, `scripts/vila/`
Telas (acampamento, preparação, armaria, mapa-múndi, troca em campo), atores e
efeitos de batalha, diálogo e moradores, cena de vila.

## Cinco regras de estrutura que não se negociam

1. **Sinal sobe, chamada desce.** O filho emite sinal; o pai chama método do
   filho. Filho **não** busca pai com `get_node("../..")`.
2. **Dependência entra por injeção.** O pai atribui a referência. É o que permite
   testar a peça fora da cena.
3. **Cena sem dependência externa**, sempre que possível. Hierarquia por
   dependência lógica, não por posição no espaço.
4. **Filho de `Container` nunca recebe `position`/`size` à mão.** Layout
   responsivo se faz aninhando containers, com `size_flags` e `stretch_ratio`.
5. **Regra pura não importa nada de cena.** Se um arquivo de `scripts/tactics/`
   precisar de um `Node3D`, a fronteira está no lugar errado.

## Geração de geometria

Todo o cenário é montado por código, não modelado fora.

- **`SurfaceTool` é o padrão** — a malha é montada uma vez, e ele gera normal e
  índice sozinho.
- `MultiMesh` só para repetição em massa (vegetação, obstáculo de campo).
  **Não há culling por instância**: o conjunto inteiro é desenhado ou não é.
- Dentro de casa a regra se inverte: `MoveisInterior` dá **nó, malha e material
  próprios a cada móvel**, porque um cômodo onde todo obstáculo tem a mesma forma
  não é um cômodo, é um depósito.
- Geração de geometria é **CPU**. Nada disso roda na GPU no Godot.

## Testes e ferramentas

- `tests/` — **8 suítes** que rodam em `--headless`: `Tests`, `TacticsTests`,
  `BalancoTests`, `CenariosTests`, `ProgressionTests`, `AnimacoesTests`,
  `InvocacoesTests` e `OpcoesTests`. **Suíte é CENA:** `res://tests/X.tscn`; com
  `--script` sobre o `.gd` nada executa e a saída vem em silêncio.
- `tools/` — 22 ferramentas de captura que **fotografam o estado real do jogo**
  (folhas de elenco, golpe, armas, bestiário, moradores, mundo, polimento) e
  medidores (`MedirPoses`, `MedirMP`, `Simulacao`). É delas que sai a prova
  visual exigida pela [Definition of Done](../05-Checklists/Definition-of-Done.md).
- 3 scripts Python auxiliares: `corta_folhas.py`, `confere_campos.py`,
  `gera_ilha.py`.

## Diagramas

[`Diagramas/`](Diagramas/) — **[A DEFINIR]**, ainda vazia.
