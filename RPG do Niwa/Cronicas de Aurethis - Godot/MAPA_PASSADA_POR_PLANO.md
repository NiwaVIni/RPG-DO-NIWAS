# Mapa: qual plano do gerador lê `esp["passada"]`

**Frente:** Balanceamento · **Data:** 06/10/2026 · **Para:** Animações, via Diretor.
**Eu não escrevo em `tools/bicho_corpos*.py`.** Isto é o mapa; o conserto é de quem
é dono do gerador.

Pedido para evitar descobrir um bloqueio por rodada. **A resposta é melhor do que o
esperado: falta ligar UM plano, não cinco.**

---

## O mapa

As 23 espécies (as 20 de 15-24 mais as três fúngicas de hoje) usam **sete** dos nove
planos. Medido função por função, somando o corpo do plano aos ajudantes que ele
chama — porque o `bipede` não lê a chave no corpo dele, lê dentro de `_pose_bipede`,
e um grep ingênuo diria que ele não lê.

> ## ⚠ ESTE DOCUMENTO ESTAVA DESATUALIZADO ATÉ 07/10
>
> Ele dizia que o `fungo` **não** lia a chave e que era "o único conserto que falta".
> **As duas coisas eram verdade quando escrevi e deixaram de ser no mesmo dia**: a
> frente do gerador ligou o plano e eu não reescrevi o arquivo, porque o conserto me
> chegou **por mensagem**. Hoje **quatro planos leem** `esp["passada"]`, pela tabela
> única `PASSADA_PADRAO` em `bicho_pincel.py:50` — `bipede` (`bicho_corpos.py:146`),
> `quadrupede` (`:86`), `fungo` (`:669`) e `colosso` (`:916`). A tabela abaixo já está
> corrigida; o texto que descreve o defeito do `fungo` fica como história, não como
> pedido.

| plano | lê a chave | tem perna que balança | espécies minhas | veredito |
|---|---|---|---|---|
| `bipede` | **sim** (`PASSADA_PADRAO`) | sim | 5 | pronto |
| `quadrupede` | **sim** (`PASSADA_PADRAO`) | sim | 3 | pronto |
| `colosso` | **sim** (`PASSADA_PADRAO`) | sim | 4 | pronto |
| `fungo` | **sim** (`PASSADA_PADRAO`) | sim | 4 | **pronto — ligado em 06/10** |
| `amorfo` | não | não | 4 | nada a fazer |
| `serpente` | não | não | 2 | nada a fazer |
| `alado` | não | não | 1 | nada a fazer |
| `larva` | não | não | 0 | nada a fazer |
| `peixe` | não | não | 0 | nada a fazer |

**O conserto ERA de uma linha, no mesmo lugar onde o colosso tinha sido consertado.**
Em `fungo()`, pose `andar`, era assim — e hoje já não é:

```python
ang = (_cos(fase) * 0.5 * (-lado)) if pose == "andar" else lado * 0.12
```

O `0.5` é o que o `0.38` era no colosso. Virando `esp.get("passada", 0.5)`, os
quatro fúngicos passam a andar pela ficha.

---

## Por que os outros cinco NÃO são bloqueio

Esta é a parte que me obrigou a desconfiar da minha própria medição. A primeira
varredura marcou `amorfo`, `alado` e `peixe` como bloqueio junto com o `fungo` —
**eram falso positivo do meu regex**, que casava a palavra "perna" em comentário e
o "pode" de "pseudopode". Fui ver o que cada um de fato anima:

| plano | o que ele move por fase | tem passada? |
|---|---|---|
| `amorfo` | `espreme` / `estica` / `balanca` — esmaga e alonga | não; é bolha, não tem perna |
| `alado` | `bate` (asa) e `deriva` | não; as pernas são "curtas penduradas", estáticas de propósito — ele voa |
| `peixe` | `rabo` por cosseno | não; tem cauda, não perna |
| `serpente` | nada por fase | não |
| `larva` | nada, e não cita membro nenhum | não |

Nos cinco, declarar `passada` seria enfeite que ninguém lê. **Então não há mais nada
escondido:** quatro planos leem e cinco não têm perna.

---

## Uma correção minha, e ela custou um valor

Em `BESTIARIO_15_A_24.md` eu escrevi, sobre os planos que não andam:

> "Amorfo, serpente, alado, **fungo**, larva e peixe não têm coxa nem joelho na
> montagem, e um número ali seria enfeite que ninguém lê."

**A parte do `fungo` está errada.** Ele tem perna à mostra — o comentário do próprio
gerador diz "Talo curto e grosso, perna à mostra" — e balança ela na pose `andar`.
Eu generalizei "plano estranho" para "plano sem perna" sem abrir os seis, e por
isso **deixei a Pústula de Óxido sem passada declarada** por um motivo que não
existia.

Fica declarada agora, e é o décimo terceiro valor:

| espécie | plano | passada |
|---|---|---|
| `bicho_pustula_oxido` | fungo | **0,46** |

Pústula de Óxido é mágica de agi 20 — anda mais solta que as três do Santuário
(0,42 / 0,38 / 0,30), que são de agi 12, 10 e 8. Com ela, o plano `fungo` tem quatro
espécies esperando a mesma linha de conserto.

---

## O que isto muda na fila

1. **Uma reversão só, num plano só.** Era o pedido: ligar todos de uma vez. Só que
   "todos" é um.
2. **Depois do conserto, medir com a chave declarada de verdade.** Continua valendo o
   que eu já tinha pedido e o Diretor aceitou: `grep -c passada tools/bicho_especies.py`
   dá **zero** hoje. Nenhuma linha do gerador já passou por esse caminho, nem a do
   bípede. "O código aceita `**kw`" é leitura, não medida.
3. **O Lote A (trechos IV e V, nove espécies) pode sair em seguida.** Dos nove, cinco
   são bípedes e dois colossos — planos que já leem. Nenhum deles espera o conserto
   do `fungo`.
