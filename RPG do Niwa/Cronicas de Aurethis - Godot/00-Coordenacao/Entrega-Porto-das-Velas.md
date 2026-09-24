# Porto das Velas — entregue para teste

Pedido atual ao Claude Diretor: [testar movimentação de heróis e NPCs](../CLAUDE_PORTO_DAS_VELAS_TESTES.md).

Referência visual atual: [cidade com sete destinos e efeitos](../art/areas_conectadas/porto_v2/EXPLORAR.html).

Status (15/09/2026): cena Godot atualizada e os 8 cenários testados com os 36 do cadastro (16 heróis e 20 moradores); `tests/porto_continuo_test.gd` 79/0. GIFs em `capturas/porto/` conferidos pelo Diretor. Abre pelo `TESTES/TESTAR.bat`, que desde 24/09/2026 é o único .bat do projeto. Escala contra as portas (cenário 2): o cliente decidiu MANTER os 22,5% em 15/09/2026.

## Correções do piso feitas pela Arte (15/09/2026)

Cenário 5 do pedido: o piso do exterior atravessava objetos pintados. Corrigido em `cidade.json` e no espelho `cidade-data.js`. Os originais estão em `art/areas_conectadas/porto_v2_backup_poligono_20260915/`. O `verificar-rotas.cjs` passou depois da correção: 49 pares, 10.217 passos e 4 portas.

- **Ponta do cais:** `walk_polygon` começava em x 0,035, em cima do poste da grua e do caixote. Agora começa em x 0,055.
- **Tina da Oficina:** o pé da tina (x 0,15–0,18, y 0,55–0,60) estava dentro do piso. A borda desce para y 0,603–0,606 nesse trecho.
- **Barraca de peixe e barril do Mercado:** a borda subia em diagonal de (0,40; 0,61) para (0,47; 0,50) e cobria a base de pedra da barraca e o barril. Agora segue a base: (0,40; 0,615) → (0,455; 0,60) → (0,495; 0,568) → (0,515; 0,545) → (0,53; 0,50).
- **Corredor da Botica** (`walk_corridors[1]`): o lado esquerdo pegava o vaso ao lado da escada. Agora vai de x 0,53 a 0,565.
- **Nó 5 da `route`:** (0,515; 0,525) ficou fora do piso novo. Passou para (0,535; 0,53); a contagem e a ordem dos nós não mudaram.
- **Barril com planta da Casa do Pescador:** o pé do barril (x 0,774–0,807, y 0,58–0,63) estava dentro do piso. A borda desvia por baixo: (0,774; 0,577) → (0,774; 0,636) → (0,81; 0,636) → (0,815; 0,612).
- **À direita da Estalagem:** os caixotes, o cesto e o pé do barril grande estavam dentro do piso (x 0,88–0,952). O piso agora termina em x 0,879 atrás dos caixotes, com uma faixa na frente deles até x 0,93 (y 0,768–0,797).

Poço, barril e caixote junto ao poço e postes de amarração não mudam o piso: eles ganham camada de oclusão na cena Godot.

## Cena Godot e testes do elenco — terminado pela Arte (15/09/2026)

A cena `scenes/previews/PortoContinuo.tscn` foi refeita e abre pelo `TESTES/TESTAR.bat`. Ela reproduz a referência: sete destinos, a rua contínua com as três câmeras e a escala de 22,5%, com água, lanternas, fogo, vapor e poeira. Andam nela os 16 heróis de `Identidades.HEROIS` e os 20 moradores de `Moradores.LISTA`, com as células de caminhada do jogo.

A regra de piso, rota, portas e passo fica em `scripts/previews/PortoModelo.gd`; a oclusão, em `scripts/previews/porto_oclusao.json`. O teste é `tests/porto_continuo_test.gd` e termina com 79 verificações passando e nenhuma falhando. As evidências em movimento estão em `capturas/porto/*.gif`, geradas por `tools/FotoPorto.tscn` e `tools/porto_gif.py`.

| Cenário | Resultado | Evidência |
|---|---|---|
| 1. Andar, parar e retomar | Os 36 passam, cada um testado separadamente: poses nas três vistas, desenho próprio, quatro direções, parada limpa e retomada. Moradores não foram aprovados pelo teste do Alan. | `herois.gif`, `moradores.gif` |
| 2. Altura | O adulto tem a mesma altura na tela na rua e nos interiores, e a criança fica menor (90 contra 112 px de corpo). **Achado:** o adulto mede 163 px na pintura. Isso é a altura da porta da Casa (162 px), 90% da porta da Estalagem (180 px) e mais que a porta de 130 px ao lado da barraca. Dentro, balcão e mesa ficam na proporção certa. A escala de 22,5% não foi alterada. | `altura.gif`, `altura/*.png` |
| 3. Cais ↔ Mercado ↔ Lares | 49 pares de destinos e 10.217 passos, sem sair do piso, sem salto e sem sair da câmera. A troca de câmera não mexe na posição. | `rua.gif` |
| 4. Quatro interiores | Entra e sai de cada um pela mesma porta, cai no piso da sala e volta à soleira de onde saiu, fora da água. | `portas.gif` |
| 5. Piso contra a arte | Corrigido (ver acima). Os 10 objetos pintados ficaram fora do piso. Com o piso antigo, 8 deles reprovam. | `piso.gif` |
| 6. Profundidade e oclusão | Ordem de desenho pela linha do pé. Poço, barril e caixote do poço, postes, vasos, caixotes da Estalagem e batentes dos interiores são recortados da própria pintura. O entalhe do piso em volta do poço quase não deixa ninguém passar atrás dele; a oclusão aparece nas laterais e nos postes. | `oclusao.gif` |
| 7. Moradores e encontros | Os moradores passeiam sozinhos, sempre no piso e sem parar em soleira. Espalhamento: 0,40 pares colados por instante, contra 4,93 antes da correção. A escala se mantém nas trocas de câmera. | `encontros.gif` |
| 8. Efeitos | A água ondula só dentro do polígono da água e nunca sobre o cais. Fogo e vapor ficam no ponto da arte. Os efeitos ficam atrás dos bonecos. | `efeitos.gif` |

**Achado para a batalha:** algumas células de caminhada vieram com o pé 2 a 4 px fora da linha 152. São Reger e Léo de costas, Thauan e Lucca de perfil; o parado do Ronin tem sombra pintada. No porto, cada quadro é assentado pelo próprio pé. A batalha ainda assenta pelo 152.
