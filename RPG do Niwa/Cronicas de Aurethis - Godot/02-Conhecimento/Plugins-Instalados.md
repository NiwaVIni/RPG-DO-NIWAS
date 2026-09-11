# Plugins instalados

Três addons na pasta `addons/`. **Nenhum traz arte, som, texto ou personagem** —
são shaders e painéis de editor. Licenças e origem completas em
[TERCEIROS.md](../TERCEIROS.md), que é o arquivo que vai junto no pacote de
distribuição.

| Addon | Habilitado? | O que faz de fato |
|---|---|---|
| `psx_style` | **não é plugin de editor, mas é o que o jogo usa** | os shaders de tremor de vértice, mapeamento afim e luz por vértice. `PSXMaterial.gd` os carrega por caminho, direto |
| `ps1_shader_mixer` | **sim** — único em `[editor_plugins]` | painel de mistura com prévia. Só editor, nenhum autoload, não toca em nada em tempo de jogo |
| `psx_visuals_gd4` | **não — desligado de propósito** | suíte de shaders e painel de ajuste. Fora da lista de plugins e sem os autoloads |

## Por que o `psx_visuals_gd4` está desligado

É bug real, não preferência de estilo — e está escrito aqui para ninguém
"consertar" ligando de volta:

- **`PsxVisualsGd4AutoApply`** percorre a árvore e assume que todo
  `GeometryInstance3D` tem a propriedade `.mesh`. No primeiro `Sprite3D` que
  entra em cena — e este jogo usa `Sprite3D` em efeito e em retrato — ele quebra
  com `Invalid access to property 'mesh'`, **uma vez por quadro**. Além disso
  trocaria o material de tudo, atropelando a paleta.
- **`PsxVisualsGd4AutoLoad`** desenha o dithering num `CanvasLayer` de camada
  −128, que fica **atrás** do SubViewport onde o mundo é renderizado. Não teria
  efeito nenhum ali.

Os arquivos e o `LICENSE` ficam na pasta porque o painel ainda serve para
experimentar valores à mão. **Se um dia for ligado, o `AutoApply` precisa de
checagem de tipo antes.**

## O visual PS1 em tempo de jogo

Não vem de plugin: vem de `addons/psx_style` mais
`scripts/tactics3d/PSXMaterial.gd`, ajustados pelos shader globals do
`project.godot` (`psx_snap_distance`, `psx_affine_strength`, `psx_bit_depth`,
`psx_fog_*`). Ver [Godot-Referencia.md](Godot-Referencia.md).

## Antes de instalar qualquer coisa nova

1. Licença compatível com publicação comercial, com o aviso de copyright
   acompanhando o jogo.
2. **Sem arte, som, fonte ou texto** — só código e shader.
3. Registrar em [TERCEIROS.md](../TERCEIROS.md) **e** nesta página, com o motivo
   de estar ligado ou desligado.
4. Se registrar autoload, dizer aqui o que ele faz — hoje o projeto tem **um só**
   (`BattleManager`), e isso é de propósito.
