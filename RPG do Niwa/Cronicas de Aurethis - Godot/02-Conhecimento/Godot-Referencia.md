# Godot — referência do projeto

**Versão: 4.7.2 stable.** Documentação oficial: <https://docs.godotengine.org/en/stable/>

Escreva contra o ramo 4.7. Resposta de 3.x costuma estar errada em sinal,
tipagem e `Container`.

## Configuração do projeto

Fonte: `project.godot`.

| Chave | Valor |
|---|---|
| `config/name` | `Crônicas de Aurethis` |
| `run/main_scene` | `res://scenes/tactics/TacticsScene.tscn` |
| `config/features` | `4.7`, `Forward Plus` |
| Autoload | **um só** — `BattleManager` (`scripts/core/BattleManager.gd`) |
| Viewport | 1920×1080 |
| `window/stretch/mode` | `canvas_items` |
| `window/stretch/aspect` | `expand` |

> `canvas_items` + `expand` faz o HUD acompanhar o tamanho da janela **sem
> esticar o texto** — é o que faz a mesma tela servir monitor e celular.

## Shader globals — o visual PS1

Definidos em `project.godot` e lidos pelos shaders do projeto:

| Global | Valor | O que faz |
|---|---|---|
| `psx_snap_distance` | 0,025 | o tremor de vértice do PS1 |
| `psx_affine_strength` | 1,0 | mapeamento afim de textura (a distorção característica) |
| `psx_bit_depth` | 5 | profundidade de cor |
| `psx_fog_near` / `psx_fog_far` | 13,0 / 26,0 | névoa por distância |
| `psx_fog_color` | 0,35 / 0,33 / 0,45 | a cor da névoa |
| `precision_multiplier` | 1,0 | **valor neutro — parece configurado e não está** |

## Comandos

```bash
godot --path . --headless --import              # importar sem abrir a janela
godot --headless --path . tests/Tests.tscn      # rodar uma suíte
godot --headless --path . tools/FolhaElenco.tscn # gerar uma folha de contato
godot --headless --path . tools/FolhaPolimento.tscn -- --vista perfil --zoom 5
```

Os `.bat` da raiz (`JOGAR`, `TESTAR`, `DEMONSTRACAO`, `VILA`) embrulham esses
comandos e procuram o executável em `%LOCALAPPDATA%\Microsoft\WinGet\Links\godot.exe`
quando `godot` não está no PATH.

## O que o manual manda, e vale aqui

### Cena e acoplamento
> "If at all possible, you should design scenes to have no dependencies."

- Sinal sobe, chamada desce. Filho não busca pai por `get_node("../..")`.
- Dependência entra por injeção — o pai atribui, o filho não procura.
- Hierarquia por dependência lógica: *remover o pai implica remover os filhos?*
- `_get_configuration_warnings()` para peça que exige montagem externa.

### Interface
> Filhos de `Container` "give up their own positioning ability."

- **Nunca** definir `position` ou `size` à mão em filho de container — é
  ignorado ou desfeito no próximo redimensionamento.
- Layout responsivo se faz **aninhando containers**, com `size_flags` e
  `stretch_ratio`. Não com âncora dentro de container.
- Disponíveis: `HBox`/`VBox`, `Grid`, `Margin`, `Panel`, `Scroll`, `Center`,
  `AspectRatio`, `Flow`, `Split`, `Tab`, `Foldable`.

### Geometria por código
| Ferramenta | Quando |
|---|---|
| `SurfaceTool` | **o padrão aqui** — malha montada uma vez, gera normal e índice sozinho |
| `ArrayMesh` | o mais rápido e o mais verboso; só se o perfil pedir |
| `ImmediateMesh` | só se a geometria mudar todo quadro |
| `MeshDataTool` | só quando o algoritmo precisa de aresta ou face |

Nada disso roda na GPU: geração de geometria é **CPU** no Godot.

### Repetição em massa
`MultiMesh` desenha milhares de cópias numa chamada só — serve para vegetação e
detalhe de cenário. A limitação que decide o uso: **não há culling por
instância**. O conjunto inteiro é desenhado ou não é; divida por região se o mapa
crescer.

### Animação 2D
- `AnimatedSprite2D` + `SpriteFrames` para quadro puro.
- `AnimationPlayer` quando o quadro muda junto com posição, escala ou cor.
- `play()` **não vale no mesmo instante** — só no próximo processamento. Se outra
  propriedade mudar junto, chame `advance(0)` logo depois, senão pisca.

### Transparência em 3D
- `Sprite3D` e `Label3D` usam quad transparente: **não projetam sombra**, mesmo
  com Cast Shadow ligado. É por isso que a sombra dos heróis é um oval desenhado
  na cena.
- A ordenação de transparência quebra quando eles se sobrepõem. Saídas:
  **Alpha Cut** (perde suavidade, ordena certo) ou **Opaque Pre-Pass** (mantém a
  suavidade e ainda sombreia, mas não resolve tudo).
- Texto pequeno ao longe pede mipmap ou fonte MSDF.

## Plugins

Ver [Plugins-Instalados.md](Plugins-Instalados.md).
