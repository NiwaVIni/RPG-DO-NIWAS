# Pedido ao Codex — MV andando de LADO com o quadro de pernas juntas

Queixa do cliente (18/09/2026): de lado, os heróis "estão se movendo pulando sem mexer de fato os pés". A causa: nas folhas de caminhada, os quatro quadros de perfil têm a passada ABERTA. Nenhum deles mostra as pernas se cruzando embaixo do corpo, e sem isso o que se vê andando é o corpo subindo e descendo.

Em catorze heróis o conserto foi feito por código (`tools/passada_lateral.py`), aprovado pelo cliente no Niwa. **No MV não deu certo:** ele tem capa e saiote de placas até o joelho, e a espada desce na frente até o chão. Nas três tentativas o desenho estragou: a placa borrou, a bota esticou ou sobrou um pedaço solto no ar. Então ele precisa do quadro desenhado.

Captura dos quatro quadros de hoje: `capturas/pedido_passagem_mv/mv_perfil_atual.png`.

## O que precisa

- A mesma folha de hoje (`art/herois_movimento_aprovacao/03-16/mv-andar-v1.png`), 4 linhas × 4 colunas.
- Só as duas linhas de PERFIL mudam (esquerda e direita), com o ciclo nesta ordem:
  1. contato A: passo aberto, pé direito à frente;
  2. passagem: pernas juntas embaixo do quadril, com a bota de trás passando atrás da de apoio;
  3. contato B: passo aberto, pé esquerdo à frente;
  4. passagem: de novo pernas juntas, com a outra perna passando.
- A capa e o saiote acompanham o passo: abrem no contato e fecham na passagem. A espada fica na mesma mão e no mesmo ângulo nos quatro quadros.
- Mesma roupa, mesma estatura, mesma resolução (~310 px por quadro), fundo transparente, sem sombra pintada.
- Gravar como `mv-andar-v2.png` na mesma pasta. A v1 não é apagada.

## Quando chegar

A Arte recorta em HD (`ESCALA_HD=2 python tools/recorta_caminhada_herois.py`), tira `mv_final` de `FICA_COMO_ESTA` em `tools/passada_lateral.py` e de `PASSADA_LATERAL_PENDENTE` em `tests/TacticsTests.gd`, roda TacticsTests e a AuditoriaMovimento e manda a captura ao cliente.
