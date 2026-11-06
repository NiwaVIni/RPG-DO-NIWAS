# Umbraluna — brief de retratos de rosto

**Status:** 40 retratos PNG originais em 512×512 foram exportados em `art/portraits/umbraluna/` e preservados. Suas versões de interface em 1024×1024 ficam em `art/portraits/umbraluna_hd/`, com o espaço transparente recortado e ampliado por vizinho mais próximo para manter o pixel art. A seleção HD está conectada ao status e a caixa de diálogo resolve os retratos disponíveis pelo nome do falante; prévias e manifestos ficam junto dos assets. O Primeiro Cartógrafo permanece uma silhueta simbólica derivada do arquétipo encapuzado, pois o projeto não tem arte própria dele.

## Direção de arte comum

- Retrato frontal ou três quartos, cabeça e ombros, leitura clara em caixa de diálogo e menu de status.
- Ilustração de personagem fantasia original, consistente com a arte já existente no projeto; não imitar personagem ou marca de outra obra.
- Usar a arte/sprite do personagem do projeto como referência principal. Preservar rosto, cabelo, idade aparente, roupa, paleta, proporções, arma e adereços. Não substituir identidade por interpretação genérica.
- Composição centrada, expressão legível, luz suave que separe silhueta do fundo; fundo simples contextual em baixa saturação ou transparente se a interface aceitar alpha.
- PNG quadrado 512×512 ou tamanho compatível com o painel existente após inspeção da UI. Sem texto, moldura, letras, marcas d'água ou UI desenhada dentro da imagem.
- Arte final deve parecer da mesma coleção; fixar paleta, enquadramento, contraste e pincel/line-art após primeiro piloto aprovado internamente. Gerar cada retrato como tarefa separada; não pedir contact sheet que embaralhe identidades.

## Heróis — 16 retratos para conversa e status

Para **cada** item abaixo: localizar o personagem em `data/characters/<Nome>.tres`, encontrar sua arte/sprite real no projeto e usar esse visual como referência obrigatória. Se a referência não mostra o rosto com clareza suficiente, parar e marcar para revisão; não inventar cabelo/rosto.

| Arquivo sugerido | Personagem | Ancoragem visual segura (do resource) |
|---|---|---|
| `alan.png` | Alan | Machinista, pistola, elemento Brasa |
| `bill.png` | Bill | Sage, espada curva, Físico |
| `bradesko.png` | Bradesko | Aritmético, rapieira, Brasa |
| `gabideus.png` | Gabideus | Marauder de Retalhação, chicote, Físico |
| `juka.png` | Juka | Atirador, rifle, Físico |
| `kobbin.png` | Kobbin | Orador, megafone, Terra |
| `leo.png` | Leo | Paladino Muralha, espada longa, Luz |
| `lu.png` | Lu | Ladino, espada de ferro, Físico |
| `lucca.png` | Lucca | Invocador, grimório, Eco |
| `mirim.png` | Mirim | Alquimista, frascos, Neutro |
| `mv.png` | MV | Cavaleiro Sagrado, florete, Luz |
| `niwa.png` | Niwa | Samurai, katana, Físico |
| `reger.png` | Reger | White Mage, cajado de luz, Luz |
| `ronin.png` | Ronin | Lancer, lança, Físico |
| `thauan.png` | Thauan | Bardo de Suporte, violão, Eco |
| `tico.png` | Tico | Monge, punhos, Físico |

## Chefes — 10 retratos de inimigo para cenas e bestiário

Usar arte de combate/bestiário já existente como referência. Os retratos são da **criatura que existe**; não humanizar nem mudar espécie/silhueta. Enquadrar olhos/cabeça/face frontal reconhecível. Se o inimigo não possuir rosto humano, usar frente da criatura e expressão legível. Filtro de diálogo pode usar moldura própria do jogo fora do PNG.

| Arquivo | Identidade | Nota para retrato |
|---|---|---|
| `grahl_o_alfa_de_nevoa.png` | Grahl, o Alfa de Névoa | manter anatomia e paleta do Alfa de Névoa existente; névoa discreta |
| `kaelor_o_contramestre.png` | Kaelor, o Contramestre | seguir fielmente recurso/arte atual do contramestre; capangas ficam fora do retrato |
| `colosso_elite.png` | Colosso Elite | pedra/silhueta do sprite, sem rosto humano inventado |
| `vhorn_o_rei_vespa.png` | Vhorn, o Rei-Vespa | rosto frontal de vespa conforme sprite/bestiário |
| `a_boca_da_enseada.png` | A Boca da Enseada | enquadrar a abertura/forma viva do recurso; não dar face humana |
| `a_mae_esporo_antiga.png` | A Mãe-Esporo Antiga | face/estrutura do organismo conforme bestiário, esporos discretos |
| `a_coroa_afogada.png` | A Coroa Afogada | preservar forma de chefe; coroa e água só se presentes na arte de origem |
| `o_cantor_de_pedra.png` | O Cantor de Pedra | criatura/rocha segundo sprite, marcas sonoras sem texto |
| `colosso_ancestral.png` | Colosso Ancestral | forma e paleta do recurso; pode parecer maior que elite |
| `ysbra_a_wyrm_branca.png` | Ysbra, a Wyrm Branca | rosto frontal da Wyrm existente; gelo/brasa apenas luz ambiente sutil |

## NPCs importantes — retratos para falas de história

Retratar as **pessoas existentes em `Vilas.gd`**; selecionar a arte mais próxima em `Moradores.LISTA`/`art/npcs_generated/` e manter esse arquétipo reconhecível. Não substituir os sprites. Se o sistema do jogo usa os nomes funcionais como nome na caixa, o arquivo pode seguir ID do diálogo.

- `mestra_do_cais.png` — `selane_mestra`, mulher adulta no cais.
- `cartografo.png` — `marcos_cartografo`, profissional com mapa/caneta, adulto.
- `carroceira.png` — `marcos_carroceira`, viajante adulta.
- `lanterneira.png` — `corvan_lanterneira`, adulta com lanterna.
- `mae_do_garoto.png` — `corvan_mae`, mulher adulta.
- `garoto_da_carroca.png` — `corvan_garoto`, menino, manter aparência infantil.
- `comandante_rubra.png` — comandante do forte; usar arte de guarda feminina adulta.
- `recruta_rubra.png` — jovem guarda/mensageiro; aparência baseada no sprite de guarda existente.
- `herborista.png` — `pomar_alto_2`, adulta com sinais discretos de trabalho botânico.
- `menina_do_pomar.png` — `pomar_alto_3`, criança, não envelhecer.
- `zeladora_das_termas.png` — `aguas_bruma_1`, trabalhadora adulta.
- `vidreiro.png` — `lago_de_vidro_1`, artesão adulto.
- `polidora_de_lentes.png` — `lago_de_vidro_2`, artesã adulta.

## Prompt base para cada imagem

> Use case: stylized-concept. Asset type: retrato de rosto/ombros para diálogo e menu de RPG tático. Input image: arte original do projeto do personagem indicado; use-a como referência de identidade, não copie outro personagem. Primary request: produzir um retrato original limpo, legível em tamanho pequeno, cabeça e ombros, expressão coerente com a ficha, preservar todos os traços identificadores visíveis. Composition: rosto centrado, leve ângulo três quartos, sem cortar queixo/topo, fundo simples de baixa distração. Style: casar com as artes já entregues do projeto; manter uma única direção visual em toda a coleção. Output: PNG 512×512, sem texto, sem lettering, sem moldura, sem logo, sem watermark. Avoid: redesign, roupa/arma nova, mudança de idade/gênero/etnia, alteração de cabelo, redesign humanoide de monstro, mosaico/contact sheet, múltiplas cabeças, mãos cobrindo o rosto, fundo detalhado que prejudique a UI.

Os retratos-base ficam em `art/portraits/umbraluna/{herois,viloes,npcs}/`; os prontos para status/diálogo ficam em `art/portraits/umbraluna_hd/{herois,viloes,npcs}/`. O `manifest_hd.json` relaciona nome, tipo, caminho e resolução. Estes arquivos são recortes ampliados em pixel art, não pinturas/redesenhos. Para retratos ilustrados novos, use o briefing acima e sprites originais como referência, salve em arquivos separados e preserve as versões existentes.

