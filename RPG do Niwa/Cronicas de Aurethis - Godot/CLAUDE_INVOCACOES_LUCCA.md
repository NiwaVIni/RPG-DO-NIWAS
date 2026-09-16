# Entrega das invocações do Lucca — 13/09/2026

## Regra solicitada pelo usuário

Ao usar uma invocação, Lucca faz a criatura entrar no campo de batalha. A criatura executa UMA habilidade, o efeito é resolvido, e ela vai embora. A saída da invocação encerra o turno do Lucca. A criatura é uma manifestação temporária dessa ação; não permanece como unidade controlável e não recebe turno próprio. A sequência a implementar é: entrada → habilidade/efeito → saída → encerramento do turno do Lucca.

## Mensagem ao Claude / chat diretor

Os sprites das 16 invocações do Lucca foram salvos em `art/invocacoes_generated/originais/`. Adicione-os às habilidades de invocação do personagem Lucca seguindo a regra acima. Há três poses por invocação (48 poses no total). O mapeamento entre arquivo, nome e habilidade interna está em `art/invocacoes_generated/manifesto.json`; os nomes conferidos no projeto incluem Moogle → Duende, Ramuh → Perun e Zodiark/Zodiac → Aion.

Também foram copiados `LEIA-ME.md`, `verificacao.json` e `invocacoes-16-originais.zip`. As 16 cópias PNG e os demais arquivos foram comparados por SHA-256 com a entrega de origem, sem diferenças.

As folhas ainda precisam de recorte, alinhamento, revisão de bordas/escala e configuração de animação no Godot; não são animações já integradas. Leia o LEIA-ME antes de importar e não presuma três células automaticamente iguais. Preserve as regras de custo, alvo e efeito das habilidades existentes, aplicando a sequência de turno explicitamente solicitada acima.

## Estado da comunicação

Este arquivo registra a entrega no projeto. Não constitui confirmação de envio ao chat diretor. O acesso ao Claude pelo navegador disponível parou na tela de login, portanto a mensagem no chat ainda está pendente.

