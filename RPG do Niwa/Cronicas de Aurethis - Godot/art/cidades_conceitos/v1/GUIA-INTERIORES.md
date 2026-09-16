# Interiores das cidades

As artes desta pasta representam o interior urbano das cidades no mesmo ponto de vista elevado usado nas referências enviadas. A versão de teste `01-porto-das-velas-interior-v2.png` aplica o enquadramento mais próximo aprovado para a adaptação: fachadas grandes cortando as bordas, rua estreita, portas e vitrines visíveis, praça pequena e distância compatível com os sprites. As construções são casas e lojas voltadas para ruas navegáveis; os objetos, balcões e oficinas indicam a função dos estabelecimentos sem depender de texto desenhado. Os mapas foram pensados para receber os sprites dos heróis, NPCs e crianças já criados, em escala de caminhada entre as fachadas e praças.

## Cidades geradas

| Cidade | Bioma | Arte |
|---|---|---|
| Porto das Velas | Costa temperada | [Imagem](01-porto-das-velas.png) |
| Pomar Alto | Costa temperada | [Imagem](02-pomar-alto.png) |
| Águas Claras | Costa temperada | [Imagem](03-aguas-claras.png) |
| Campina do Sol | Costa temperada | [Imagem](04-campina-do-sol.png) |
| Oásis de Tamara | Deserto e cânions | [Imagem](05-oasis-de-tamara.png) |
| Pedra Clara | Deserto e cânions | [Imagem](06-pedra-clara.png) |
| Passo das Caravanas | Deserto e cânions | [Imagem](07-passo-das-caravanas.png) |
| Terraços da Nascente | Deserto e cânions | [Imagem](08-terracos-da-nascente.png) |
| Porto da Aurora | Neve e fiordes | [Imagem](09-porto-da-aurora.png) |
| Pinho Branco | Neve e fiordes | [Imagem](10-pinho-branco.png) |
| Veio de Ferro | Neve e fiordes | [Imagem](11-veio-de-ferro.png) |
| Águas de Bruma | Neve e fiordes | [Imagem](12-aguas-de-bruma.png) |
| Enxofre Baixo | Vulcânico | [Imagem](13-enxofre-baixo.png) |

## Adaptação aos sprites

Os heróis devem ocupar os trechos abertos das ruas, praças e cais, com ponto de apoio no chão. NPCs devem usar os sprites de moradores em locais próximos às portas, bancas, oficinas e caminhos, sem bloquear as entradas. As fachadas foram deixadas maiores que os personagens para preservar leitura; interiores de casas e lojas podem ser cenas separadas acessadas por portas.

Para cada cidade, a implantação sugerida é:

- uma praça ou ponto central para encontros e orientação;
- casas residenciais em ruas laterais;
- uma hospedaria próxima da entrada;
- loja geral, ferraria ou oficina de acordo com o bioma;
- um espaço de trabalho que explique a identidade local;
- duas saídas de mapa para manter circulação entre regiões.

As imagens são artes estáticas de referência e ainda precisam de colisões, pontos de entrada, navegação, portas e cenas internas no Godot. As três cidades que ficaram pendentes por limite temporário do gerador são **Sentinela Rubra**, **Terraços da Nascente** e **Lago de Vidro**.
