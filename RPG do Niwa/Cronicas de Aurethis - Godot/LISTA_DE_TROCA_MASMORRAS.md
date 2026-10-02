# Lista de troca: as cinco masmorras fora da faixa

**Frente:** Balanceamento · **Data:** 30/09/2026 · **Para:** Designer Maps, via Diretor.
**Eu não toquei em `Vilas.gd`.** Este documento é só a lista.

Medido com `Escalonamento.fora_da_faixa()` e
`scripts/previews/_sonda_bestiario_por_faixa.gd`. Bestiário: 60 fichas.

---

## O problema é maior do que a colocação

**O bestiário não tem inimigo comum acima do nível 14.** Teto por papel, medido:

| papel | fichas | faixa de nível | o mais alto |
|---|---|---|---|
| comum | 11 | 2 – **12** | Geleiforme Elite |
| tanque | 4 | 5 – **12** | Capanga de Porao |
| rápido | 8 | 4 – **12** | Fera da Mare Elite |
| raro | 2 | 10 – **12** | Peixe-Lanterna |
| suporte | 3 | 9 – **13** | Mae-Esporo |
| mágico | 10 | 5 – **14** | Ossada Coroada |
| mini-chefe | 12 | 5 – 20 | Eco Ancestral |
| chefe | 10 | 8 – 22 | Ysbra, a Wyrm Branca |

As faixas da campanha vão até 24. Confronto:

| trecho | faixa dos bichos | existe bicho não-chefe nessa faixa? |
|---|---|---|
| I | 5 – 9 | sim |
| II | 9 – 13 | sim |
| III | 12 – 15 | sim, mas **um só** comum (Geleiforme Elite, nv 12) |
| IV | 15 – 18 | **nenhum** |
| V | 17 – 20 | **nenhum** |
| VI | 19 – 22 | **nenhum** |
| VII | 22 – 24 | **nenhum** |

**Quatro dos sete trechos não têm bestiário comum.** Por isso as masmorras do fim
estão povoadas com bicho de nível 5 e 9: não é descuido de colocação — é que não
havia o que colocar. Trocar não resolve onde não existe substituto.

---

## O que DÁ para trocar agora (4 dos 15)

### `observatorio_mares` — trecho II, faixa 9 a 13 · 1 fora

| sai | entra | por quê |
|---|---|---|
| Afogado Raso (comum, **nv 6**) | **Besteiro de Enseada** (mágico, nv 9) | cabe na faixa e é da enseada, como o resto da masmorra |

Se o papel tiver de continuar **comum**, a única opção do bestiário é Geleiforme
Elite (nv 12) — que é bicho de gelo numa masmorra de afogados. Eu prefiro trocar
o papel e manter o tema; a escolha é do Designer Maps.

### `santuario_raizes` — trecho III, faixa 12 a 15 · 3 fora

| sai | entra | por quê |
|---|---|---|
| Sopro de Mofo (mágico, **nv 10**) | **Ossada Coroada** (mágico, nv 14) | mesmo papel, topo da faixa |
| Larva de Casca (comum, **nv 3**) | **Geleiforme Elite** (comum, nv 12) | é o ÚNICO comum da faixa |
| Chapeu Cinzento (comum, **nv 4**) | **Fera da Mare Elite** (rápido, nv 12) | o comum da faixa já foi usado acima; sem trocar o papel, repetiria a mesma ficha duas vezes |

Ressalva de tema, e é real: nenhum dos três é de mofo, raiz ou fungo. O
santuário tem dois `Mae-Esporo` (nv 13) que cabem — a identidade fúngica do lugar
está só neles, e o resto vira genérico. Se o cliente quiser o tema preservado,
isto vira pedido de ficha nova, e não troca.

---

## O que NÃO dá para trocar (11 dos 15, e mais um escondido)

### `necropole_areias` — trecho IV, faixa 15 a 18

Ossada Rasa (nv 3) · Ossada Armada (nv 8) · Eco Comum (nv 5) · Ossada Coroada (nv 14).

Na faixa 15-18 o bestiário tem **só chefes e mini-chefes**. Zero comuns, zero
tanques, zero mágicos. Não há substituto para nenhum dos quatro.

### `forja_geleira` — trecho VII, faixa 22 a 24

Geleiforme Comum (nv 5) · Espirito Glacial (nv 9) · Guardiao de Pedra Comum (nv 5) ·
Espirito Telurico (nv 9).

Na faixa 22-24 existe **uma** ficha no bestiário inteiro: Ysbra, a Wyrm Branca
(nv 22), que é chefe. Não há substituto para nenhum dos quatro.

### `cidadela_cinza` — trecho VII, faixa 22 a 24

Espirito Igneo (nv 9) · Wyrm Comum (nv 8) · Eco Elite (nv 12). Mesma situação.

**E o caso que a ferramenta esconde:** `Colosso Comum`, **nível 5**, é `mini_chefe`
na cidadela final. `Escalonamento.cabe()` isenta chefe e mini-chefe da conferência
— com razão, porque é deles o direito de passar da faixa — e por isso ele não
entra na conta dos 15. Mas um mini-chefe de nível 5 na última masmorra do jogo
está errado de qualquer jeito. O mais alto que o bestiário oferece é nível 20
(Eco Ancestral, Geleiforme Ancestral, Wyrm Ancestral, Trapaceiro Ancestral), e a
cidadela já usa o Wyrm Ancestral. Trocar por um nv 20 melhora, e ainda fica dois
níveis abaixo da faixa.

---

## O que eu recomendo pedir ao cliente

A troca conserta 4 de 16. O resto é **ficha que não existe**. Para os trechos IV
a VII o bestiário precisa de inimigo não-chefe entre os níveis **15 e 24** —
pelos papéis que o balanço já cobra (comum, tanque, rápido, mágico, suporte),
são cerca de **vinte fichas novas**, quatro ou cinco por trecho.

Duas coisas a favor de fazer isto antes de qualquer outra mudança de balanço:

1. **O escalonamento híbrido não substitui isto.** Multiplicar por 1,08 um bicho
   de nível 5 no trecho VII continua dando um bicho de nível 5. Ver
   `PROPOSTA_ESCALONAMENTO_HIBRIDO.md`.
2. **Metade do jogo hoje não tem oposição.** Medido em 810 batalhas: o grupo vence
   **100%** das batalhas comuns em todos os trechos, com mais de 90% da vida
   sobrando. No trecho VII isso é consequência direta desta tabela — o grupo está
   no nível 22 e enfrenta bichos de nível 5 e 9.
