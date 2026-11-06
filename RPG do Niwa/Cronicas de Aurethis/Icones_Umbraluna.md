# Ícones de Umbraluna — catálogo e índices planejados

Folha complementar pronta em `img/system/IconSet_Umbraluna.png`, tamanho **512×96 px** (16 colunas × 3 linhas, células de 32×32). O IconSet original mede 512×992 px, com 31 linhas completas; portanto, ao anexar a folha no final sem alterar os pixels existentes, os novos índices são **496–543**.

| Linha nova | Índices | Categoria |
|---|---:|---|
| 1 | 496–511 | Itens e relíquias |
| 2 | 512–527 | Magias e técnicas |
| 3 | 528–543 | Armas dos heróis |

Os números seguem a ordem de leitura da folha: esquerda para direita. A categoria avança de cima para baixo.

## Itens e relíquias — 496 a 511

| Índice | Ícone |
|---:|---|
| 496 | Poção de cura pequena |
| 497 | Poção de cura grande |
| 498 | Poção de mana |
| 499 | Elixir de recuperação total |
| 500 | Erva antídoto |
| 501 | Folha prateada de purificação da memória |
| 502 | Fragmento violeta do Eco |
| 503 | Selo dos Dois Tempos |
| 504 | Bússola de Aurethis |
| 505 | Concha iridescente da nona maré |
| 506 | Carta selada com cera |
| 507 | Lanterna azul de viagem |
| 508 | Chave da ilha afogada |
| 509 | Cristal de registro de memória |
| 510 | Semente luminosa da floresta |
| 511 | Selo negro e dourado do Meridiano |

## Magias e técnicas — 512 a 527

| Índice | Ícone |
|---:|---|
| 512 | Faísca de fogo |
| 513 | Onda de chamas |
| 514 | Supernova |
| 515 | Estilhaço de gelo |
| 516 | Coroa congelante |
| 517 | Runa sísmica |
| 518 | Muralha de pedra |
| 519 | Espiral de vento |
| 520 | Punho dos Mil Ventos |
| 521 | Sol de cura |
| 522 | Barreira de proteção do grupo |
| 523 | Raio de julgamento sagrado |
| 524 | Nuvem venenosa |
| 525 | Onda musical |
| 526 | Cristal de invocação elemental |
| 527 | Portal de Eco e tempo dividido |

## Armas dos heróis — 528 a 543

| Índice | Ícone |
|---:|---|
| 528 | Espada longa do guardião |
| 529 | Machados duplos |
| 530 | Adagas gêmeas |
| 531 | Arco longo do cartógrafo |
| 532 | Cajado de água e cristal |
| 533 | Grimório de fogo |
| 534 | Cajado sagrado |
| 535 | Martelo clerical |
| 536 | Maça e escudo redondo |
| 537 | Lança e escudo |
| 538 | Faixas de punho do monge |
| 539 | Chicote-lâmina segmentado |
| 540 | Totem entalhado do invocador |
| 541 | Foco de cristal |
| 542 | Alaúde de viagem |
| 543 | Flauta de madeira |

### Aplicação no banco de dados

A folha é uma extensão visual, não substitui `img/system/IconSet.png` sozinha. Para utilizá-la no MZ, anexar as três linhas sob a folha original, sem reordenar ícones antigos, e então usar os índices acima nos registros de `Items.json`, `Skills.json`, `Weapons.json` e `Armors.json`. Atribuir os novos índices só aos registros correspondentes; preservar fórmulas, custos, efeitos e parâmetros de todos os objetos.

Os ícones foram gerados em estilo pixel art de alto contraste sobre transparência e reduzidos para o tamanho nativo de 32×32. Os sheets originais estão em `referencias_visuais_umbraluna/Icones_*_Originais.png`.

