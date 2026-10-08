# Proposta: escalonamento híbrido

**Frente:** Balanceamento · **Data:** 30/09/2026 · **Estado:** proposta, nada implementado.

Instrumento da medição: `scripts/previews/_prova_escalonamento.gd`
(`godot --headless --path . --script res://scripts/previews/_prova_escalonamento.gd`).
810 batalhas, IA nos dois lados, dez sementes fixas por caso, grupo de cinco
(Lu, Bill, Reger, Mirim, Kobbin), três regiões (trechos I, IV e VII).

---

## O pedido

> O inimigo acompanhar o nível do grupo dentro de um piso e teto por região,
> para região fraca continuar fácil, região forte continuar perigosa para quem
> chegou cedo, e o leveling nunca perder sentido.

São três objetivos, e eles medem coisas diferentes. Este documento responde aos
três com número, e diz onde o pedido, como chegou, faz o contrário do que quer.

---

## Três coisas que a medição achou antes do desenho

### 1. `Escalonamento.gd` não está ligado em nada

Hoje ela é **tabela de auditoria**, e não de regra: fora do próprio teste e da
ferramenta `fora_da_faixa`, nenhum arquivo do jogo a consulta. O nível do bicho
em campo sai do `.tres` dele e de mais nada.

Ou seja: o híbrido não seria uma mudança no escalonamento. Seria a **primeira
vez** que o escalonamento existe em campo. Isso é bom — não há comportamento
antigo para quebrar — mas muda o tamanho da tarefa.

### 2. Mexer no nível do bicho não faz nada

`UnitFactory.do_inimigo` copia `atk`, `def`, `mat`, `mdf`, `agi` e `mhp` do
`.tres` como números **absolutos**, e `u.level` é só um rótulo (usado pelas
regras de nível do Bradesko e pela conferência de faixa).

Então "o bicho acompanha o nível do grupo" **não pode** ser feito ajustando o
nível dele: não mudaria uma única conta de dano. Tem de ser um **multiplicador
de atributo**, aplicado na montagem.

### 3. O projeto já tentou isto, e a fórmula que ficou é perigosa

`StatFormulas.scale_enemy_stat` (do GDD, seções 4.1/6) já faz híbrido:

```
atributo = base * (1 + fator * (nivel_medio_grupo - nivel_referencia))
fator = 0,12 comum · 0,18 chefe
```

Ela é do motor **antigo** (`scripts/core/`, usada por `Combatant.gd` e
`BattleTest.gd`), e a batalha tática atual não a chama. Dois defeitos, e os dois
importam se alguém religar isso como está:

- **Não tem trava.** Grupo de nível 40 no trecho I (referência 10) daria
  `1 + 0,12 × 30 = ×4,6`. A região fraca ficaria mais dura que o fim do jogo.
- **Vai a negativo.** Grupo de nível 5 no trecho VII (referência 24) daria
  `1 + 0,12 × (−19) = −1,28`. Atributo negativo.

E o fator 0,12 é **doze vezes** o que a medição abaixo aceita.

---

## O desenho proposto

```
multiplicador = clamp(1 + TAXA × (nivel_do_grupo − referencia_da_regiao),
                      1,00,
                      TETO_DA_REGIAO)

TAXA = 0,01
```

Aplicado aos atributos na montagem do inimigo, e **não** ao nível dele.
`referencia_da_regiao` é o topo de `Escalonamento.faixa_do_grupo(regiao)`, que
já existe.

### O piso é 1,00, e nunca menos — o pedido está invertido aqui

Piso abaixo de 1 deixa o bicho **mais fraco do que foi desenhado** para quem
chegou cedo, que é o oposto de "região forte continuar perigosa para quem chegou
cedo". Medido, com piso 0,85 no trecho I: o grupo de nível 7 saía com **87%** de
vida onde o fixo de hoje deixava **75%**. Entrar cedo tinha ficado mais fácil.

E entrar cedo **já dói hoje**, sem híbrido nenhum — é a própria ficha do bicho
que cobra. O piso não tem trabalho a fazer: o trabalho é todo do teto.

| trecho | nível do grupo | rodadas | vida que sobra |
|---|---|---|---|
| I | 7 (quatro abaixo) | 6,7 | **75%** |
| I | 11 (no roteiro) | 5,1 | 91% |
| IV | 15 (quatro abaixo) | 6,6 | **90%** |
| IV | 19 (no roteiro) | 5,3 | 97% |

### O teto é por região, e apertado nas primeiras

Teto único de 1,60 fazia a região I cobrar ×1,48 de um grupo nível 19 — e a
região fraca deixava de ser passeio, que é exatamente o prêmio que não se quer
perder. Proposto: **I: ×1,10 · IV: ×1,15 · VII: ×1,10**.

---

## A TAXA: a medição que escolheu o número

A pergunta é uma só — **quem subiu oito níveis acima do esperado continua
sentindo que está mais forte?** A régua principal é **rodadas para vencer**;
a vida que sobra entra como secundária, e a razão está abaixo.

| taxa | trecho I | trecho IV | trecho VII |
|---|---|---|---|
| 0,00 (hoje) | −0,8 rodadas | −0,8 rodadas | −0,2 rodadas |
| **0,01** | **−0,7** | **−0,5** | **−0,1** |
| 0,02 | −0,3 | −0,2 | **+0,1** ✗ |
| 0,03 | −0,1 ✗ | −0,0 ✗ | −0,0 ✗ |
| 0,04 | −0,1 ✗ | +0,1 ✗ | +0,5 ✗ |
| 0,06 | −0,1 ✗ | +0,5 ✗ | +0,5 ✗ |

(Negativo = a batalha acaba mais rápido com oito níveis a mais, ou seja, o
prêmio existe. ✗ = o prêmio acabou.)

**0,01 preserva o prêmio nas três regiões. 0,02 já o zera no trecho VII. De 0,03
para cima ele morre em todas.** O 0,12 do GDD está muito além disso.

Para comparação, o grupo ganha entre **+4,0% e +5,9% de atributo por nível**
(medido: soma de atk+mat+mhp do grupo, níveis 12 a 24). A taxa do bicho tem de
ficar bem abaixo disso, e não colada nela — porque o multiplicador do bicho pega
**todos** os atributos de uma vez, inclusive vida, enquanto o ganho do grupo se
reparte entre atacar, conjurar e aguentar.

### Por que a vida que sobra não serve de régua principal

Ela **satura**. No roteiro, o grupo já termina as batalhas comuns com 91% a 97%
da vida, e acima de 95% não existe folga para o prêmio aparecer. Foi assim que o
trecho IV apareceu com "leveling morto" na **taxa zero** — que é o jogo de hoje,
sem híbrido nenhum. O defeito estava na régua, e não no jogo. Registro isto
porque foi o meu próprio erro na primeira leitura desta prova: medi um trecho só,
dei 0,02 como seguro, e a tabela seguinte me desmentiu.

---

## A configuração recomendada, medida contra o fixo de hoje

| trecho | desvio | mult | FIXO (hoje) | HÍBRIDO proposto |
|---|---|---|---|---|
| I (teto 1,10) | −4 | ×1,00 | 6,7 rodadas · vida 75% | **idêntico** |
| I | +0 | ×1,00 | 5,1 rodadas · vida 91% | **idêntico** |
| I | +8 | ×1,08 | 4,3 rodadas · vida 96% | 4,4 rodadas · vida 95% |
| IV (teto 1,15) | −4 | ×1,00 | 6,6 rodadas · vida 90% | **idêntico** |
| IV | +0 | ×1,00 | 5,3 rodadas · vida 97% | **idêntico** |
| IV | +8 | ×1,08 | 4,5 rodadas · vida 97% | 4,8 rodadas · vida 97% |
| VII (teto 1,10) | −4 | ×1,00 | 4,9 rodadas · vida 95% | **idêntico** |
| VII | +0 | ×1,00 | 4,1 rodadas · vida 95% | **idêntico** |
| VII | +8 | ×1,08 | 3,9 rodadas · vida 97% | 4,0 rodadas · vida 96% |

Quem está no roteiro e quem chegou cedo jogam **exatamente o jogo de hoje** — o
piso 1,00 garante isso, e é o que torna a mudança segura. Só o grupo adiantado
sente, e sente pouco: uma fração de rodada. O prêmio é **aparado, e não
apagado**.

---

## O que eu recomendo que o cliente decida junto

**1. O chefe fica fora, ou entra com taxa menor ainda.**
A medição mostra que a batalha comum **não tem folga**: 100% de vitória em todos
os casos medidos, dos dois sistemas, e a vida sobrando acima de 90%. No trecho
VII o prêmio de oito níveis já é quase nada **hoje** (−0,2 rodadas). Quem cobra
o nível do jogador é o chefe — é lá que "estou mais forte" se sente, e é lá que o
híbrido faria diferença de verdade. Aplicar híbrido ao chefe com o fator 0,18 do
GDD apagaria justamente o único lugar onde o leveling ainda pesa.

**2. Isto não conserta as faixas, e elas estão erradas hoje.**
`fora_da_faixa()` **acusava** 15 bichos fora quando isto foi escrito — inclusive
comuns de nível 5 e 9 no trecho VII, cuja faixa é 22-24. **E o 15 estava errado
para baixo:** a régua lia a chave `bicho`, o líder, enquanto a batalha nasce de
`grupo`, com até quatro. Medindo a lista de combate eram **41 colocações em 26 dos
30 encontros** — o pior caso, um comum de nível 3 escoltando o chefe do trecho IV,
faixa 15-18. Régua consertada em 06/10 (`Escalonamento.lista_de_combate`) e a troca
das masmorras zerou as duas contas. **O argumento desta seção não muda — fica mais
forte:** o híbrido multiplicaria o atributo de bichos no lugar errado, e eram quase
três vezes mais do que se pensava. O híbrido multiplicaria o
atributo de um bicho que está no lugar errado, e um bicho de nível 5 × 1,08
continua sendo um bicho de nível 5. **A colocação vem primeiro.**

**3. Se entrar, entra com teste de reversão nas duas pontas.**
O piso 1,00 e o teto por região são os dois números que seguram o desenho. Cada
um precisa de um teste que reprove quando ele for removido — senão o piso volta a
0,85 numa rodada distraída e entrar cedo fica fácil de novo, sem ninguém notar.

---

## Onde isto encostaria no código, se aprovado

| arquivo | o que entra |
|---|---|
| `scripts/tactics/Escalonamento.gd` | `TAXA`, `teto` por região na tabela `POR_REGIAO`, e `multiplicador(regiao, nivel_do_grupo)` |
| `scripts/tactics/UnitFactory.gd` | `do_inimigo` passa a aceitar o multiplicador e aplicá-lo aos atributos |
| quem monta a batalha | precisa passar o nível médio do grupo, que hoje não chega até ali |
| `tests/BalancoTests.gd` | piso, teto, a taxa, e o prêmio do leveling |

Nada disso foi escrito. **Aguardando a decisão do cliente.**
