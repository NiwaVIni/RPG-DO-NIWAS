# NPCs importados — aviso para Claude

Os 20 NPCs de caminhada foram colocados no projeto em `art/importado/` como células PNG prontas para leitura, com 128×160 px e alpha transparente. Há 12 células por NPC, totalizando 240 arquivos no padrão `npc_<id>_<frame>.png`.

As folhas-fonte completas ficam em `art/npcs_generated/`, junto de `cells-manifest.json`. A ordem da folha é 3 colunas × 4 linhas: frente, esquerda, direita e costas; em cada linha, contato com perna esquerda, passagem e contato com perna direita.

Os IDs e nomes estão no manifesto. A arte ainda é uma primeira passagem e usa fundo magenta removido durante a conversão; revise escala, recorte e ciclo no Godot antes de substituir os moradores procedurais. O código atual continua apontando os moradores para `SpriteFactory`; esta cópia não altera a lógica automaticamente.

Distribuição: 8 mulheres adultas, 8 homens adultos, 2 meninas e 2 meninos.
