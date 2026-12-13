# Briefing para o Codex — as 135 poses de combate em HD

Escrito pelo Diretor em 13/12/2026. Para a cliente colar no Codex.

## Por que este pedido existe

Medi as folhas de `art/importado/`. A caminhada e o parado dos heróis já
estão em **256×320** desde 16/09. As poses de **combate** não: continuam em
**128×160**.

Consequência em jogo: o herói é desenhado com metade da resolução quando
entra na batalha. É a diferença mais visível contra a referência.

O cabeçalho padrão em `03-Agentes/Prompts-Codex.md` ainda manda
`canvas 128×160 px por pose` — **é essa linha que vinha mantendo o combate
em 1x**. Para este pedido ela está substituída abaixo. Quem for atualizar
aquele arquivo depois, atualize a linha lá também.

## O que está medido

| | |
|---|---|
| Folhas vivas que precisam | **15** |
| Poses de combate por folha | **9** (números 0 a 8) |
| Quadros no total | **135** |
| Já em HD | só `mirim_alquimista` (o 16º herói) |

As 15 folhas, pelo nome exato do arquivo — este é o mapa herói → arte que
`scripts/tactics3d/ArteImportada.gd` usa, não um palpite:

`kobbin_final` · `bill_final` · `lucca_invocador_v2` · `ronin_hd_v2` ·
`bradesko_final` · `reger_final` · `mv_final` · `juka_final` · `leo_final` ·
`lu_final` · `gabideus_final` · `alan_final` · `thauan_final` ·
`tico_final` · `niwa_final`

Atenção aos três nomes que **não** terminam em `_final`: Lucca é
`lucca_invocador_v2` e Ronin é `ronin_hd_v2`. Existem `lucca_final` e
`ronin_final` na pasta e **o jogo não os usa** — redesenhá-los é trabalho
jogado fora.

## As nove poses, pelo número

| nº | pose | |
|---|---|---|
| 0 | FRENTE | parado, de frente |
| 1 | COSTAS | parado, de costas |
| 2 | PERFIL | de lado |
| 3 | PERFIL_B | de lado, segunda passada |
| 4 | GUARDA | defendendo |
| 5 | GOLPE | atacando |
| 6 | DANO | levando o golpe |
| 7 | DERROTA | caído |
| 8 | MAGIA | conjurando |

Arquivo de saída: `<folha>_<nº>.png`, por exemplo `lu_final_5.png`.
Entregar em `art/importado/`, com o mesmo nome do arquivo 1x.

**Antes de sobrescrever, o conjunto 1x vai para uma pasta de backup datada**
(é o hábito deste projeto; já há várias `importado_backup_*`). Não apague
nada por conta própria.

## Cabeçalho do pedido

```
Projeto: Crônicas de Aurethis — RPG tático, Godot 4.7.2.
Referência visual: Arc the Lad III (PS1) — SOMENTE proporção, escala e ritmo.
NADA de forma, pose, nome, sprite, ícone ou composição de jogo existente.
Tudo autoral; o jogo será publicado.

Formato obrigatório:
- canvas 256×320 px por pose   <-- MUDOU: era 128×160
- corpo SD/chibi de 2 a 2,5 cabeças, 210–230 px de altura em pé
- A ARMA NÃO DEFINE A ESCALA DO CORPO
- contorno escuro limpo e consistente, sombreamento chapado (cel-shading simples)
- paleta limitada e contrastada; fundo transparente
- pés apoiados na linha de base da célula
```

A proporção do corpo é a mesma de antes; o que dobra é a resolução. A pose
em HD tem de dar o mesmo personagem que a de 128×160, não um redesenho com
outra silhueta — a caminhada HD já existe e é a referência de identidade de
cada um.

## Regra que não se quebra

A referência entra como **proporção, escala e ritmo**. Nada de forma, pose,
nome, sprite, ícone ou composição de jogo existente é copiado. O jogo vai
ser publicado, e já está público no GitHub.

## Como isto é conferido

Quando as folhas chegarem, a conferência é por captura em jogo, não por
olhar o arquivo: a pose certa, o pé assentado no chão da célula, e o
personagem reconhecível ao lado da caminhada HD. Folha velha já passou
despercebida neste projeto porque ninguém olhou a tela.
