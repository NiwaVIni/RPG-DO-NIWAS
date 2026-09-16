# Diretor — testar Porto das Velas com heróis e NPCs

Pedido do usuário: assim que um local ficar pronto, salvar no projeto e pedir ao Claude Diretor que teste a movimentação dos NPCs e heróis no mapa.

## Entrega disponível

A referência atual é art/areas_conectadas/porto_v2/EXPLORAR.html. O arquivo abre diretamente no navegador, sem depender de servidor. O servidor local, quando ativo, usa http://127.0.0.1:8766/EXPLORAR.html.

Sete destinos: Cais, Mercado, Rua dos Lares, Estalagem, Oficina Naval, Botica das Ervas e Casa do Pescador. As três áreas externas usam a mesma pintura contínua e coordenadas mundiais; os quatro interiores têm portas específicas e retorno pelo mesmo ponto.

As artes estão salvas nesta pasta. Novas imagens: porto-oficina.png, porto-botica.png e porto-casa.png, todas 1448 × 1086. A base externa aprovada foi preservada.

## Estado real

- A prévia HTML tem os sete destinos, caminhos, limites básicos, Alan ampliado de 13% para 22,5% da altura do quadro visível, poses existentes 0–3, água ondulante, luzes oscilantes, fogo e vapor.
- A escala usa a área visível do sprite, descontando a margem transparente. Não aplicar essa porcentagem à folha inteira.
- As três câmeras externas e suas sobreposições permanecem conforme cidade.json.
- Os novos efeitos e interiores estão na referência HTML. A cena scenes/previews/PortoContinuo.tscn e scripts/previews/PortoContinuo.gd ainda representam a demonstração Godot anterior, com quatro áreas, escala antiga e sem estes novos efeitos. NÃO considerar a campanha atualizada.
- A prévia usa apenas Alan para comparação. NPCs e os demais heróis ainda NÃO foram validados neste mapa.
- A caminhada horizontal usa as poses de perfil existentes. Frente e costas não têm ciclo completo nesta prévia.
- Compras, diálogos, colisões entre personagens e oclusão refinada não fazem parte da referência HTML.

## Pedido ao Diretor

Por favor, confira as artes e reproduza a referência atual na cena de teste Godot antes de validar o elenco. Preserve a rua contínua e a câmera próxima aprovadas.

Teste os heróis e NPCs já cadastrados no projeto (usar o cadastro real, sem inferir número de personagens a partir de mensagens antigas):
1. Caminhar nas direções disponíveis, parar e retomar sem trocar de identidade, perder pés ou deslizar.
2. Comparar altura com portas, balcões, mesas e outros personagens, respeitando diferenças de adulto e criança.
3. Percorrer Cais ↔ Mercado ↔ Rua dos Lares sem teleporte do personagem ou salto de escala.
4. Entrar e sair de cada um dos quatro interiores pela mesma porta, sem reaparecer em parede, água ou obstáculo.
5. Verificar caminhos junto ao poço, barcos, mercadorias e móveis; corrigir polígonos conforme a arte, e não apenas conforme testes numéricos.
6. Conferir profundidade e oclusão, especialmente atrás do poço e junto às fachadas, com mais de um personagem.
7. Conferir NPCs andando e parados, encontros entre NPCs e heróis e permanência da escala nas mudanças de câmera.
8. Conferir água, lanternas, lareiras e vapor em movimento no Godot; nenhum efeito deve deformar a rua, as paredes ou os personagens.

Entregue resultado por cenário/personagem, erros encontrados e evidência visual em movimento. Não registrar aprovação de NPCs com base no teste do Alan.

## Evidência disponível

verificar-rotas.cjs validou as 49 combinações entre sete destinos, 10.187 passos dentro do piso e ida/volta nas quatro portas, sem falha. Esse teste pertence à prévia HTML e NÃO comprova a movimentação de NPCs ou a integração Godot.

Para repetir, executar Node no arquivo art/areas_conectadas/porto_v2/verificar-rotas.cjs. A referência visual foi aberta no navegador e a entrada na botica foi conferida.

cidade.json contém portas, retornos, regiões de câmera, polígonos e prompts das artes. cidade-data.js espelha esses dados para a prévia sem servidor. porto-core.js é a navegação da referência e porto-view.js contém a apresentação e os efeitos.

Este pedido foi deixado nos arquivos de coordenação do projeto. Não há confirmação de leitura ou execução pelo Diretor.

