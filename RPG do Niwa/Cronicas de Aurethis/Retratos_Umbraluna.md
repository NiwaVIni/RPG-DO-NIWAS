# Retratos de Umbraluna — atores existentes e NPCs

## Os 16 heróis existentes

Os heróis mantêm seus rostos originais do projeto, em `img/faces/Actor1.png`, `Actor2.png` e `Actor3.png`. Restaurei `faceName` e `faceIndex` dos 16 atores ao mapeamento original de `data/Actors.json`, para que o menu de status use a arte já associada a cada personagem. As imagens são os retratos nativos do elenco do jogo; nenhum design novo foi atribuído aos heróis.

| Herói | Arquivo original | Índice |
|---|---|---:|
| Kael | `Actor1.png` | 0 |
| Brenna | `Actor2.png` | 0 |
| Sable | `Actor3.png` | 0 |
| Rook | `Actor3.png` | 1 |
| Ondina | `Actor1.png` | 1 |
| Pyrrhus | `Actor1.png` | 2 |
| Wren | `Actor2.png` | 1 |
| Tobias | `Actor2.png` | 2 |
| Garrik | `Actor1.png` | 3 |
| Ymira | `Actor2.png` | 3 |
| Fenn | `Actor3.png` | 2 |
| Kiri | `Actor3.png` | 3 |
| Orin | `Actor1.png` | 4 |
| Sela | `Actor2.png` | 4 |
| Vex | `Actor3.png` | 4 |
| Nyla | `Actor3.png` | 5 |

Para falas de heróis, selecione o arquivo e o índice acima no comando **Mostrar Texto**. O menu de status usa os valores do ator automaticamente.

## NPCs e chefes

Estas folhas adicionais são reservadas a NPCs e inimigos falantes. Cada folha mede **576×288 px**, com quatro posições de 144×144 px por linha. As duas folhas com retratos antes agrupados junto aos heróis foram refeitas para conter somente NPCs.

| Arquivo | Índice | Personagem |
|---|---:|---|
| `Umbraluna_NPC_Centro.png` | 0 | Ilyra Voss / Cartógrafa |
| `Umbraluna_NPC_Centro.png` | 1 | Marechal Odran Vey |
| `Umbraluna_NPC_Apoio.png` | 0 | Sister Maelis |
| `Umbraluna_NPC_Apoio.png` | 1 | Ancião Bregor |
| `Umbraluna_05_NPCs.png` | 0 | Mara |
| `Umbraluna_05_NPCs.png` | 1 | Edran Voss |
| `Umbraluna_05_NPCs.png` | 2 | Dorian |
| `Umbraluna_05_NPCs.png` | 3 | Yssa |
| `Umbraluna_06_Ordem.png` | 0 | Fael |
| `Umbraluna_06_Ordem.png` | 1 | Comandante Sera Vane |
| `Umbraluna_06_Ordem.png` | 2 | Arquivista Pell |
| `Umbraluna_06_Ordem.png` | 3 | Capitã Neris |
| `Umbraluna_07_Chefes.png` | 0 | Testemunha Afogada |
| `Umbraluna_07_Chefes.png` | 1 | Matriarca dos Ecos |
| `Umbraluna_07_Chefes.png` | 2 | Vigia de Basalto |
| `Umbraluna_07_Chefes.png` | 3 | Wyrm-Coro |

No comando **Mostrar Texto**, selecione a face do NPC correspondente. Para chefes que falam durante a batalha, adicione o comando na página de evento da tropa. O RPG Maker MZ não vincula automaticamente rostos aos inimigos.

