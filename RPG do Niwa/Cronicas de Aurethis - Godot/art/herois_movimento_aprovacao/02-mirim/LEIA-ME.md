# Mirim — Alquimista

Decisão do usuário: Mirim substitui Vicent. Referência de aparência: foto fornecida pelo usuário; cabelo preto médio, rosto sem barba e traje próprio de alquimista em verde-petróleo, couro e frascos. Referência funcional: Chemist de Final Fantasy Tactics, focado em itens de suporte e arremesso de itens (https://finalfantasy.fandom.com/wiki/Chemist_%28Tactics%29). Esta entrega não define valores de balanceamento ou implementa um sistema de inventário de combate.

## Folhas geradas

Todas contêm 4 linhas por 4 colunas. Linhas pretendidas: frente, esquerda, direita, costas.

| Folha | Colunas da esquerda para direita |
|---|---|
| 01-mirim-andar.png | Quatro fases da caminhada |
| 02-mirim-correr.png | Quatro fases da corrida |
| 03-mirim-guarda-dano-esquiva.png | Prontidão, defesa, dano, esquiva |
| 04-mirim-itens.png | Frasco pronto, preparar arremesso, lançar, beber tônico |
| 05-mirim-pistola.png | Mirar, disparar, baixar arma, recarregar |
| 06-mirim-queda-vitoria.png | Ajoelhar, caído, levantar, vitória |

São 96 poses desenhadas, não 96 animações completas. Ações de combate precisam de duração e transições configuradas. Algumas poses frontais/traseiras arremessam ou miram de lado e exigem revisão da orientação antes do uso.

## Estado técnico verificado

Os seis PNGs têm 1254×1254 pixels, RGB sem transparência; o xadrez é desenhado. Necessário remover fundo, recortar, alinhar pontos de apoio e revisar movimentos em reprodução. NÃO dividir automaticamente por quatro sem revisar regiões: 1254 não é divisível por quatro, e a folha de queda possui espaçamento diferente. Não estão plugados nas animações de batalha/exploração.

## Cadastro do personagem

Nome e classe estão registrados nesta entrega para substituir Vicent. O cadastro jogável, a árvore de habilidades, os custos/itens e os testes de Mirim ainda precisam de implementação. O elenco em execução continua com os 15 heróis da retirada anterior; Mirim elevará o elenco novamente a 16 quando integrado. Não reativar o kit Dark Knight do Vicent.

## Alan

O usuário aprovou o Alan nesta mensagem. Aprovação visual registrada; a folha aprovada ainda necessita de remoção do fundo quadriculado e recorte para integração. Os demais heróis continuam no fluxo de um por vez para aprovação.

