# Prompt para Claude — implementar Umbraluna no jogo

Copie o texto abaixo para o Claude Code aberto na pasta do projeto:

```text
Trabalhe diretamente no projeto RPG Maker MZ em:
C:\Users\Jennifer\Documents\Codex - Project\RPG do Niwa\Cronicas de Aurethis

Quero que você IMPLEMENTE o conteúdo no jogo, não apenas devolva um plano. Antes de editar, leia as instruções AGENTS.md existentes e estes documentos do projeto:
- GDD_Projeto_RPG.md
- Sistemas_Detalhados_e_Conteudo.md
- Biblia_Narrativa_Umbraluna.md
- Retratos_Umbraluna.md
- Icones_Umbraluna.md
- Arvores_BP_Completas.md e Descricoes_Habilidades.md, se precisar mapear habilidades

Também inspecione o estado real de `data/`, `img/`, plugins e mapas. O jogo usa RPG Maker MZ. Preserve o conteúdo e os recursos que já existem. Faça cópias de segurança dos arquivos de dados que for modificar e não substitua assets sem verificar onde são usados.

## Objetivo narrativo

Implemente a campanha “Umbraluna: Crônicas de Aurethis” descrita na bíblia: prólogo cinematográfico jogável, história principal de cerca de 40 horas nos seis territórios, dez side quests conectadas que somam cerca de 5 horas, diálogos principais e opcionais, reatividade dos NPCs, chefes e três decisões de final. Use os mapas e sistemas existentes sempre que forem adequados; se faltarem mapas, crie-os no formato correto do RPG Maker MZ e conecte as transições. Não comprima a campanha inteira em uma única cena ou mapa. Preserve nomes, cronologia, motivações e revelações da bíblia.

Implemente as cenas em eventos utilizáveis: gatilhos de entrada, páginas condicionais, switches/variáveis nomeadas, escolhas, mudanças de estado do mundo, batalhas de chefe e retorno dos NPCs depois de cada virada. Use os diálogos escritos na bíblia como texto do jogo e complete apenas as falas que forem necessárias para conectar eventos, mantendo a voz e o sentido do cânone. Side quests devem alterar alguma fala, rota, prova ou resolução; não as transforme em tarefas genéricas sem consequência.

## Prólogo cinematográfico

Transforme “A praia que lembra” na abertura real do jogo, com 4–5 minutos de cena antes do primeiro objetivo, depois devolva controle ao jogador para a exploração/tutorial e retome a cena no farol. Use movimento de eventos, parallax/imagens, fades, sons e legendas de acordo com os recursos realmente presentes. Não dependa de áudio de voz que não existe. Inclua a luta do Eco de Kael e a fuga. A cena não deve recomeçar quando o jogador volta ao título ou carrega um save; adicione opção de pular a recapitulação após a primeira conclusão.

## Retratos

Os 16 heróis já existem e usam os rostos originais `img/faces/Actor1.png`, `Actor2.png` e `Actor3.png`. Preserve `faceName`, `faceIndex`, `characterName` e `characterIndex` originais dos atores. O catálogo `Retratos_Umbraluna.md` mapeia cada índice de herói e os retratos novos, exclusivos de NPCs e chefes, em `img/faces/Umbraluna_*.png`. Use as faces originais dos heróis nos diálogos e as faces do catálogo para NPCs e inimigos falantes. O RPG Maker não atribui face automaticamente a inimigo; inclua a seleção de face nos momentos em que cada chefe ou oficial fala. Não renomeie as folhas originais nem altere o RTP.

## Templates de heróis e sprites

Não invente nem redesenhe os 16 heróis. Use os sprites e retratos que já existem no projeto. Não altere `characterName`/`characterIndex` nem gere novos sprites ou retratos de heróis. A arte adicional feita para esta campanha deve ser apenas para NPCs e chefes.

## Ícones de itens, magias e equipamentos

`img/system/IconSet_Umbraluna.png` é uma folha complementar de 512×96 px, três linhas de ícones 32×32. `Icones_Umbraluna.md` lista a ordem exata e os índices planejados 496–543. O `IconSet.png` atual tem 512×992 px (31 linhas); preserve cada pixel existente e acrescente a extensão de três linhas no final, gerando 512×1088 px. Não sobrescreva os índices antigos.

Depois, associe os índices a itens, habilidades e armas correspondentes em `data/Items.json`, `data/Skills.json`, `data/Weapons.json` e `data/Armors.json`. Primeiro localize IDs e nomes atuais; altere somente `iconIndex` dos registros que tenham correspondência inequívoca. Use a linha de armas para as 16 armas dos heróis. Para armaduras e acessórios sem ícone novo dedicado, preserve o ícone existente em vez de atribuir uma arma incorretamente. Não altere efeitos, custos, fórmulas, parâmetros, nomes ou balanceamento para acomodar os ícones. Não crie objetos duplicados; se um item narrativo da bíblia não existir no banco de dados, anote a lacuna para uma etapa posterior em vez de inventar estatísticas.

## Regras de implementação

- Preserve todo conteúdo existente que não conflite diretamente com a campanha e não remova mapas, plugins ou assets de terceiros.
- Use o sistema de eventos e plugins realmente instalados. Não invente comandos de plugin, notetags ou chamadas que não estejam documentados no projeto.
- Use nomes claros para switches, variáveis, eventos comuns e páginas; registre os novos IDs/names num arquivo de implementação.
- As escolhas do jogador devem exibir consequências já observadas; nenhuma opção final deve depender de uma flag invisível.
- Mantenha legendas para todas as cenas, acessibilidade para pular a introdução após a primeira vez e um save antes do final.
- Não use personagens, ícones ou cenários copiados de franquias comerciais. As referências visuais em `referencias_visuais_umbraluna` são as fontes de design autorais do projeto.

## Fechamento e verificação

Trabalhe em etapas coerentes e conclua a integração possível. Valide o JSON alterado, confirme que todos os arquivos de imagem citados existem e têm dimensões/formato aceitos pelo MZ, confira os IDs de mapas e eventos e faça uma inicialização/smoke test do projeto se o RPG Maker/playtest estiver disponível. Corrija erros encontrados. No fim, me informe objetivamente quais arquivos foram alterados, o que já pode ser jogado, quais mapas/eventos foram criados e qualquer lacuna concreta que dependa de edição visual manual no RPG Maker.
```

