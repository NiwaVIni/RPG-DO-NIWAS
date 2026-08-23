# Componentes de terceiros

Tudo que não é escrito neste projeto está listado aqui, com licença e origem.
A licença MIT permite uso comercial, mas **exige que o aviso de copyright
acompanhe o jogo publicado** — por isso cada addon guarda o seu `LICENSE` na
própria pasta, e este arquivo tem que ir junto no pacote de distribuição.

Nada aqui contém arte, som, texto ou personagem. São apenas shaders e
ferramentas de editor. Todo o conteúdo do jogo — modelos, texturas, paletas,
cenário, nomes, interface e efeitos — é gerado por código escrito no projeto.

| Componente | Origem | Licença | Para que serve |
|---|---|---|---|
| `addons/psx_visuals_gd4` | github.com/scolastico/psx_visuals_gd4 | MIT (© Joschua Becker) | Suíte de shaders e painel de ajuste no editor |
| `addons/psx_style` | github.com/expressobits/godot-psx-style | MIT (© MenacingMecha) | Shaders usados em jogo: tremor de vértice, mapeamento afim, luz por vértice |
| `addons/ps1_shader_mixer` | github.com/Juanrod99/Godot-PS1-Shader-Mixer | MIT (© Juanrod99) | Painel de mistura de efeitos com prévia, só no editor |

## O que está ligado e o que não está

Os shaders de `psx_style` são os que o jogo usa de verdade: `PSXMaterial` monta
todo material de personagem e de cenário a partir deles.

Os dois plugins de editor estão instalados e habilitados, mas os **autoloads do
`psx_visuals_gd4` ficam registrados desligados** de propósito:

- `PsxVisualsGd4AutoApply` troca o material de todo `GeometryInstance3D` que
  entra na árvore. Isso atropelaria os materiais próprios do jogo, que já
  carregam a paleta de cada build.
- `PsxVisualsGd4AutoLoad` desenha o dithering num `CanvasLayer` de camada -128,
  que fica atrás do SubViewport onde o mundo é renderizado — não teria efeito
  nenhum ali.

Os dois podem ser ligados pelo painel do plugin sem reinstalar nada.

## De onde NÃO vem nada

Nenhum arquivo da instalação antiga de RPG Maker foi reaproveitado, com exceção
dos documentos `.md`. Os diretórios `img/`, `audio/` e `js/plugins/` daquela
pasta vieram com uma instalação de procedência não confirmada e estão fora deste
projeto por completo.
