# Sprites HD Expandidos para Cronicas de Aurethis

Use estes arquivos como a nova base visual dos 16 personagens principais:

- `herois_01_04_animacoes_expandidas.png`
- `herois_05_08_animacoes_expandidas.png`
- `herois_09_12_animacoes_expandidas.png`
- `herois_13_16_animacoes_expandidas.png`

Tambem existem versoes 2x pixel-perfect:

- `herois_01_04_animacoes_expandidas_2x_pixel_perfect.png`
- `herois_05_08_animacoes_expandidas_2x_pixel_perfect.png`
- `herois_09_12_animacoes_expandidas_2x_pixel_perfect.png`
- `herois_13_16_animacoes_expandidas_2x_pixel_perfect.png`

As mesmas imagens foram copiadas para o projeto Godot em:

`res://art/codex_hd_sprites/`

## Direcao Visual

Esses sprites devem substituir a sensacao de placeholder dos personagens atuais. O objetivo e manter o jogo com visual de PS1, mas com textura melhor, contorno mais limpo, sombras melhores, poses mais bonitas e leitura mais forte.

Manter obrigatoriamente:

- personagens pequenos;
- sprite 2D/billboard;
- escala de RPG tatico estilo Arc the Lad III;
- visual retro-polido;
- integracao com cenario isometrico;
- nada de personagem grande;
- nada de modelo full 3D moderno.

## Animacoes Incluidas

Cada linha representa um personagem. A ordem planejada por linha e:

1. idle frente 1;
2. idle frente 2;
3. costas;
4. lado esquerdo;
5. lado direito;
6. caminhada frente A;
7. caminhada frente B;
8. ataque preparacao;
9. ataque impacto;
10. magia/habilidade;
11. dano;
12. derrota;
13. vitoria/pronto.

Como a imagem e gerada artisticamente, ajustar o recorte visualmente se alguma celula tiver espacamento diferente.

## Como Importar no Godot

1. Importar as imagens em `res://art/codex_hd_sprites/`.
2. Configurar sem filtro/blur para preservar pixel art.
3. Recortar por personagem e pose.
4. Usar sprites como 2D/billboard nos personagens do campo.
5. Manter escala pequena dentro do tile.
6. Usar a versao normal se a imagem 2x ficar grande demais.
7. Usar a versao 2x se quiser mais nitidez/textura em telas modernas.

## Compatibilidade com o Projeto Atual

O projeto ja possui sprites separados em `res://art/importado/`, como:

- `heroi_00_0.png`, `heroi_00_1.png`, etc.;
- `pers_espadachim_0.png`, `pers_mago_0.png`, etc.;
- `mons_vespa_0.png`, `mons_pedregulho_0.png`, etc.

Nao sobrescrevi esses arquivos. As novas folhas ficaram em uma pasta separada para teste seguro.

## Recomendacao para o Claude

Criar um importador/recortador que transforme essas folhas em sprites individuais seguindo o padrao atual do projeto. Depois, substituir gradualmente os personagens antigos por esses novos, conferindo escala e animacao em batalha.

Testar:

- idle;
- caminhada;
- direcao frente/costas/lados;
- ataque;
- magia;
- dano;
- derrota;
- vitoria;
- troca de arma quando o sistema permitir;
- escala com o tile;
- escala com monstros;
- integracao com HUD.

## Criterio de Aceitacao

O jogo deve parecer um RPG tatico de PS1 com arte mais polida: personagens pequenos, bonitos, nitidos e expressivos, sem perder a linguagem de Arc the Lad III.
