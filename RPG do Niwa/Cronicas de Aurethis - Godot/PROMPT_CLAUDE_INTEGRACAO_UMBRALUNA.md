# Prompt para Claude — integrar Umbraluna ao Godot

Você está trabalhando no projeto existente:
`C:\Users\Jennifer\Documents\Codex - Project\RPG do Niwa\Cronicas de Aurethis - Godot`

## Leia estes documentos antes de editar

1. `UMBRALUNA_BIBLIA_CAMPANHA.md` — trama, capítulos de 40 h, NPCs, chefes, finais e cinco side quests (+5 h).
2. `UMBRALUNA_DIALOGOS_COMPLETOS.md` — cenas, linhas de diálogo, estados, IDs propostos e falas de retorno.
3. `PROMPTS_RETRATOS_UMBRALUNA.md` — direção de arte e briefing dos retratos.
4. `DOSSIE_ELENCO_HEROIS_VILOES_NPCS.md` — elenco real e fontes do projeto.

## Objetivo

Integrar a campanha **Umbraluna: A Outra Margem** ao RPG tático existente, começando pela cena cinematográfica de abertura e seguindo pelo prólogo, capítulos, diálogos, missões secundárias, retratos e finais. Não entregue apenas um plano: faça a implementação concreta no projeto e deixe as mudanças salvas.

## Restrições de identidade e continuidade

- Existem exatamente **16 heróis jogáveis já definidos**. Preserve nomes, fichas, classes, armas, elementos, habilidades, progressão, sprites e IDs. Não crie, substitua, funda nem renomeie herói.
- Use os dez chefes existentes e suas fichas/mecânicas: Grahl, Kaelor, Colosso Elite, Vhorn, Boca da Enseada, Mãe-Esporo Antiga, Coroa Afogada, Cantor de Pedra, Colosso Ancestral e Ysbra. Não transforme monstros em humanos nem troque recursos de combate.
- Use os NPCs, regiões, cidades e sprites já cadastrados. Mapeie cada cena para os IDs reais em `MundoMapa.gd`, `Vilas.gd` e recursos de combate. Se um nome do documento for de rascunho antigo ou não existir no build, não crie uma vila paralela: substitua pelo lugar existente mais coerente e registre a adaptação.
- A narrativa inicial de seis regiões é rascunho antigo. O mundo ativo é o mapa atual do projeto. Não copie nomes de locais antigos como se já estivessem implementados.
- Os arcos e falas de Umbraluna são conteúdo novo proposto, pois a campanha e antagonistas estavam marcados `[A DEFINIR]`. Não afirme que já eram canon aprovado.

## Passos de implementação

1. Faça uma inspeção breve das cenas de início, ciclo de mapa/combate, save, `scripts/npc/Falas.gd`, `scripts/npc/Vilas.gd`, `scripts/ui/CharacterPortrait.gd`, menus de status, assets e fluxo de cenas. Reaproveite os padrões atuais; evite reescrever sistemas que já funcionam.
2. Implemente uma abertura cinematográfica de 4–6 minutos com planos/legendas/áudio visual ou animações usando recursos existentes quando possível. Deve ser pulável, legível sem áudio, apresentar título e devolver controle ao tutorial tático do Porto das Velas.
3. Adicione diálogos por evento com IDs estáveis, preservando conversas e NPCs preexistentes. Cada balão mantém o nome do falante e o retrato correto. Fala de chefe deve aceitar retrato de criatura ou fallback apropriado.
4. Implemente progressão persistente para capítulos, escolhas de side quest e finais. Save antiga deve continuar carregável com campanha não iniciada. Use mecanismo existente se houver; caso contrário, modele estados serializados pequenos no padrão do projeto.
5. Integre 8 capítulos principais e 5 side quests ao ciclo atual. O tempo-alvo 40+5 h é de jogo completo, não duração de texto. Não crie regiões sem mapa ou arte. Não prometa conteúdo de gameplay que não esteja implementado.
6. Dê reatividade de diálogo nas vilas após capítulos e side quests; limitar repetições conforme o documento. Preservar falas cotidianas que ensinam travessia e história local.
7. Os **40 retratos HD** estão em `art/portraits/umbraluna_hd/` (16 heróis, 11 antagonistas incluindo a silhueta simbólica do Primeiro Cartógrafo, e 13 NPCs), com originais preservados em `art/portraits/umbraluna/`. A seleção do status já prioriza os arquivos HD em `scripts/tactics3d/SpriteFactory.gd`; a caixa de diálogo já resolve retratos por nome e aceita `retrato` explícito em `scripts/npc/CaixaDeDialogo.gd`. Confira `manifest_hd.json` e as prévias. Preserve esses caminhos e não duplique nem substitua as artes. As imagens são pixel art ampliadas com recorte transparente, sem redesenhar identidades. O Cartógrafo permanece uma silhueta simbólica. Se a campanha introduzir outros falantes, use o campo `retrato` ou acrescente aliases ao resolvedor.
8. Apresente os três finais como escolhas após a sequência final. Reações das vilas e texto devem refletir o final escolhido. Se uma consequência exigir sistema inexistente e não puder ser implementada de forma segura, mantenha a escolha narrativa explícita e registre a limitação.
9. Atualize documentação de conteúdo/IDs para refletir o que entrou e o que ficou pendente. Não altere a bíblia para ocultar lacunas.

## Critérios de conclusão

- Jogo continua carregando e o fluxo inicial abre a cena Umbraluna, que pode ser pulada.
- Nenhum herói, recurso de inimigo, mapa ou sprite original foi removido/substituído.
- Diálogos do prólogo, história, chefes, missões e finais estão conectados a estados e eventos do jogo; sem caixas vazias nem IDs órfãos.
- Retornos de NPC variam após os estados documentados; escolhas persistem após save/load.
- Retratos disponíveis aparecem no painel de conversa e status com enquadramento legível; faltantes são listados por nome.
- No relatório final, forneça arquivos alterados, cenas/eventos conectados, recursos de retrato criados, limitações e o que não está integrado. Não diga “40 horas implementadas” só porque existe um roteiro: distinga roteiro integrado de duração comprovada.
- Não adicione nem execute testes automatizados sem solicitação explícita. Não apague assets antigos; crie novos arquivos versionados.

