# Memória de continuidade — Crônicas de Aurethis

Este arquivo resume o contexto que uma nova sessão do Claude Code precisa
preservar. As decisões marcadas como fechadas só devem ser alteradas com
confirmação explícita do autor.

## Visão geral do projeto

`Crônicas de Aurethis` é um RPG tático por turnos, com movimentação em grade,
alcance, terreno, efeitos elementais, habilidades e troca de personagens em
batalha. A apresentação combina personagens 2D pequenos em billboard com
cenários 3D simples de aparência PS1. A referência de sensação e escala é
Arc the Lad III; todo conteúdo, arte, nomes e código do projeto devem continuar
originais.

## Stack técnica

- Godot 4.7.2, GDScript tipado; cena principal: `scenes/tactics/TacticsScene.tscn`.
- Combate: `scripts/core/`, `scripts/tactics/` e `scripts/tactics3d/`.
- Progressão: `scripts/progression/` (`NodeCatalog`, `ProgressionGraph`,
  `CharacterProgress`).
- Dados: `data/characters/`, `data/enemies/`, `data/skills/`.
- Mundo e regiões: `scripts/mundo/` e `scripts/tactics/TerrainMaps.gd`, com
  mapa-múndi navegável, rotas, vilas e travessia.
- NPCs e vilas: `scripts/npc/` e `scripts/vila/`.
- Arte importada: `art/importado/`; ferramentas de folhas e conferência em
  `tools/`.
- O visual PS1 em tempo de jogo vem dos shaders/materials próprios em
  `addons/psx_style` e `scripts/tactics3d/PSXMaterial.gd`. `ps1_shader_mixer`
  é apenas ferramenta de editor.

## Convenções de código

- GDScript usa tabulação, tipagem estática sempre que possível e nomes novos do
  domínio em português; nomes existentes em inglês permanecem compatíveis.
- Comentários `##` explicam o motivo de uma decisão, não repetem a linha de
  código.
- Dados de domínio ficam em tabelas/recursos e regras puras ficam em classes
  `RefCounted`, para poderem ser testadas sem abrir a janela.
- A comunicação entre cenas segue “sinal sobe, chamada desce”; dependências são
  injetadas pelo pai. Filhos não procuram pais com `get_node("../..")`.
- Filhos de `Container` não recebem `position`/`size` manualmente; use
  containers, `size_flags` e layout responsivo.
- `SurfaceTool` é o padrão para malha estática gerada por código; `MultiMesh`
  é reservado para repetição em massa, lembrando que não há culling por instância.
- Antes de entregar uma mudança, importar o projeto sem erros, rodar as suítes
  relevantes e produzir prova visual ou numérica. `TESTAR.bat` é o roteiro de
  conferência técnica.
- Ao versionar, usar `git add` com caminhos nomeados; não usar `git add -A` ou
  `git add .` na árvore compartilhada.

## Decisões de design já fechadas

### Elenco fixo

Os 16 heróis são identidades distintas. Categoria é a função de combate e
especialidade/identidade é o arquétipo principal:

| Herói | Categoria | Especialidade/identidade |
|---|---|---|
| Alan | DPS Ranged | Machinista |
| Bill | Healer | Sage focado em proteções, com menos curas |
| Bradesko | DPS Mágico | Aritmético |
| Gabideus | Tank | Marauder Tank de Retaliação |
| Juka | DPS Ranged | Ranger |
| Kobbin | DPS Ranged | Orador |
| Léo | Tank | Paladino Tank Muralha |
| Lu | DPS Físico | Ladino |
| Lucca | DPS Mágico | Invocador |
| MV | DPS Físico | Cavaleiro Sagrado |
| Niwa | DPS Físico | Samurai |
| Reger | Healer | White Mage, cura massiva |
| Ronin | DPS Físico | Lancer |
| Thauan | Healer | Bardo Healer, apenas buffs e debuffs |
| Tico | DPS Físico | Monge |
| Vicent | Tank | Dark Knight Tank de ataque |

No código, os nomes canônicos são `Bradesko`, `Gabideus`, `Léo` e `Thauan`.
`Hanz` é nome antigo e não deve voltar a aparecer. Arma, adereço, assinatura e
traço de identidade são únicos por herói.

### Habilidades e progressão

- Cada herói tem um grid individual, isolado dos demais, inspirado na mecânica
  de progressão por nós adjacentes do Sphere Grid de FFX.
- Não existe sistema de builds: a identidade e o caminho de habilidades são do
  próprio herói; não criar slots ou papéis alternativos sem confirmação.
- Os nós devem representar atributos, habilidades ativas e passivas, com
  escolhas progressivas e habilidades fortes mais afastadas do núcleo.
- As habilidades precisam indicar claramente se são `ATIVA` ou `PASSIVA` e
  explicar o efeito para novos jogadores. `Ânima` é o nome do recurso de MP.
- A habilidade de assinatura do herói permanece reconhecível mesmo quando a
  progressão for expandida.

### Troca em batalha

O jogador pode substituir personagens durante a batalha, respeitando o slot do
herói que entra. Quem entra ocupa a mesma casa e **não perde o turno**: a troca
não consome a ação/turno atual. A rede de habilidades não é reconfigurada no
meio da luta.

### Direção visual dos sprites

- Personagens 2D/billboard pequenos sobre cenário 3D simples, com sensação de
  diorama tático PS1.
- Referência de escala e leitura: Arc the Lad III; não copiar assets, poses,
  personagens, nomes ou composição.
- Canvas-base atual: `128x160 px` por pose, corpo compacto/chibi de cerca de
  2–2,5 cabeças e aproximadamente 105–115 px de altura em pé. A arma não pode
  definir a escala do corpo.
- Contorno escuro limpo, paleta limitada e contrastada, sombreamento
  retrô-polido, arma legível e sombra oval pequena aplicada na cena.
- O conjunto ativo trabalha com nove estados principais; as folhas expandidas
  de design organizam até 13 poses (idle, costas, perfis, caminhada, guarda,
  ataque, magia, dano, derrota e vitória). Não mudar o formato sem adaptar o
  importador e a animação.
- A arte importada deve ser polida e integrada; não transformar os heróis em
  modelos 3D modernos.

### Mapa-múndi e biomas

O mapa-múndi tem quatro macrobiomas fechados: **floresta, deserto, planície e
montanha nevada**. A passagem entre eles é bloqueada por terreno/rotas naturais
e liberada por progressão e capacidade de travessia; destinos bloqueados devem
continuar visíveis na interface com o motivo do bloqueio. No código atual essa
regra é expressa pelo sistema mais detalhado de regiões, campos e meios
(`a_pe`, `barca`, `corda`, `tunel`), que deve ser mantido coerente com os quatro
macrobiomas quando o mapa for consolidado.

## Status atual

Implementado no código:

- Projeto Godot 4.7.2 jogável, com combate tático em grade, câmera, HUD,
  alcance, terreno, dano, elementos, condições, IA, animações e testes.
- 16 heróis cadastrados e carregados por `Identidades.gd`/`UnitFactory.gd`;
  sprites importados e ferramentas de recorte, folhas de contato e conferência.
- Grids pessoais ligados ao `ProgressionGraph`; `NodeCatalog.gd` contém perfis,
  formatos e nós de cada herói. Bill possui uma lista ampliada de ações Sage,
  adaptadas ao combate por turnos.
- Mapa-múndi navegável com 12 regiões, 20 campos, rotas, provisões, quatro
  meios de travessia, vilas, moradores e diálogos. A cena de vila reutiliza o
  terreno/câmera/sprites do jogo.
- Bestiário com 60 fichas (50 criaturas e 10 chefes), 24 famílias e testes de
  balanço; a maior parte da arte própria de monstros ainda não existe.
- Testes e ferramentas de captura em `tests/` e `tools/`; `TESTAR.bat` descreve
  as cinco suítes e as folhas de conferência.

Ainda é conceito, documentação ou parcialmente integrado:

- O design aprovado pede ausência de builds, mas o código ainda contém
  `BuildLibrary`, `CharacterProgress.build`, dois slots e telas de preparação.
  Essa arquitetura precisa ser reconciliada com a decisão fechada antes de ser
  tratada como definitiva.
- A troca ainda marca a unidade que entra como `moved/acted` em
  `TacticsBattle.gd`; portanto o comportamento implementado diverge da regra
  fechada de não perder o turno.
- Os quatro macrobiomas pedidos não estão representados como uma camada única
  no código; hoje existem regiões/campos mais granulares e quatro meios de
  travessia.
- A arte dos dez chefes e de várias famílias de monstros continua pendente;
  há silhuetas/recoloração procedurais provisórias.
- A lista documentada de habilidades é maior que os efeitos realmente
  suportados por `TacticalSkill`/`TacticalCombat`; invocação, algumas condições,
  reflexos, ordem de turno e efeitos persistentes precisam de implementação e
  teste antes de serem considerados prontos.

## Pendências / próximos passos

1. Corrigir a implementação da troca para que quem entra mantenha o turno,
   atualizar HUD/ordem de turno e cobrir o caso com teste.
2. Retirar ou redesenhar o fluxo de builds/slots conforme a decisão “sem builds”;
   preservar somente o que for necessário para saves antigos, se confirmado.
3. Consolidar os quatro macrobiomas no mapa-múndi e documentar exatamente qual
   capacidade/progresso libera cada fronteira entre eles.
4. Implementar e testar os efeitos de habilidades que hoje só têm nome e
   descrição, priorizando os nós que alteram a estratégia real.
5. Finalizar a arte própria dos monstros, sobretudo os dez chefes, e continuar o
   polimento dos sprites/poses que ainda usam queda ou magia sintética.
6. Completar o ciclo de campanha: acampamento → mapa-múndi → vila/campo →
   preparação coerente → batalha → recompensa, com todas as telas alcançáveis.
7. Manter as suítes verdes e produzir captura visual para cada mudança de
   layout, sprite, grid ou cenário.

