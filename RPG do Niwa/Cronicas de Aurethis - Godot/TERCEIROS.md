# Componentes de terceiros

Tudo que não é escrito neste projeto está listado aqui, com licença e origem.
A licença MIT permite uso comercial, mas **exige que o aviso de copyright
acompanhe o jogo publicado** — por isso cada addon guarda o seu `LICENSE` na
própria pasta, e este arquivo tem que ir junto no pacote de distribuição.

Nada aqui contém arte, som, texto ou personagem. São apenas shaders e
ferramentas de editor.

> **Correção de 23/12/2026.** Este arquivo dizia que *todo* o conteúdo do
> jogo era gerado por código escrito no projeto. **Deixou de ser verdade** e
> ficou assim escrito por meses. Parte da arte — pinturas de cenário,
> retratos e folhas de personagem — foi produzida **com apoio de
> inteligência artificial (Codex)**, a partir de direção, referências e
> revisão humanas. Os sprites, modelos, paletas e efeitos restantes
> continuam gerados por código do projeto. A mesma informação aparece na
> tela de créditos do jogo, porque um aviso que só existe num arquivo do
> repositório não alcança quem joga.

| Componente | Origem | Licença | Para que serve |
|---|---|---|---|
| `addons/psx_visuals_gd4` | github.com/scolastico/psx_visuals_gd4 | MIT (© Joschua Becker) | Suíte de shaders e painel de ajuste no editor |
| `addons/psx_style` | github.com/expressobits/godot-psx-style | MIT (© MenacingMecha) | Shaders usados em jogo: tremor de vértice, mapeamento afim, luz por vértice |
| `addons/ps1_shader_mixer` | github.com/Juanrod99/Godot-PS1-Shader-Mixer | MIT (© Juanrod99) | Painel de mistura de efeitos com prévia, só no editor |

## O que está ligado e o que não está

Os shaders de `psx_style` são os que o jogo usa de verdade: `PSXMaterial` monta
todo material de personagem e de cenário a partir deles. Nenhum plugin de editor
é necessário para isso — os shaders são carregados por caminho, direto.

O **`psx_visuals_gd4` está desligado por completo**: fora da lista de
`[editor_plugins]` e sem os dois autoloads no `project.godot`. O motivo é um bug
real, não preferência de estilo:

- `PsxVisualsGd4AutoApply` percorre a árvore e assume que todo
  `GeometryInstance3D` tem a propriedade `.mesh`. No primeiro `Sprite3D` que
  entra em cena — e o jogo usa `Sprite3D` em efeito e em retrato — ele quebra
  com `Invalid access to property 'mesh'`, uma vez por quadro. Além disso ele
  trocaria o material de tudo, atropelando a paleta de cada build.
- `PsxVisualsGd4AutoLoad` desenha o dithering num `CanvasLayer` de camada -128,
  que fica atrás do SubViewport onde o mundo é renderizado — não teria efeito
  nenhum ali.

Os arquivos e o `LICENSE` continuam na pasta porque o painel do plugin ainda é
útil para experimentar valores à mão no editor. Se um dia for ligado, o
`AutoApply` precisa de uma checagem de tipo antes.

O `ps1_shader_mixer` continua habilitado: é só painel de editor, não registra
autoload e não toca em nada em tempo de jogo.

## De onde NÃO vem nada

Nenhum arquivo da instalação antiga de RPG Maker foi reaproveitado, com exceção
dos documentos `.md`. Os diretórios `img/`, `audio/` e `js/plugins/` daquela
pasta vieram com uma instalação de procedência não confirmada e estão fora deste
projeto por completo.
