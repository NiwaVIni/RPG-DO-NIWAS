# A cura fraca, e o Refrão de Vigília

**Frente:** Balanceamento · **Data:** 30/09–02/10/2026
**Estado: DECIDIDO E APLICADO em 02/10/2026.**

> **Decisão do cliente: a cura fraca é LIBERADA, pela FORÇA e só por ela.**
> Qualquer um pode ter anteparo que devolve pouco, venha de assinatura, âncora,
> roda ou cântico. Cura de verdade (`poder >= 1,0`) continua só do Reger.
> O **Refrão de Vigília fica como está**, com os seus 0,90.
>
> O argumento aceito foi o da tabela abaixo: **a força é princípio, a origem é
> acidente.**

Aplicado: um filtro só em `UnitFactory._habilidades`, no fim da montagem, sobre as
quatro portas. O teste de 23/09 passou a cobrar força em vez de procedência, e
ganhou a metade que faltava — que o anteparo fraco **continue** no kit de quem não
cura. As duas pontas são cobradas no mesmo lugar, e cinco reversões confirmaram as
duas (TacticsTests 503, ProgressionTests 375).

Os cinco nós da trilha `guardiao` continuam como estavam. Nada precisou virar outra
coisa, e as opções que eu havia proposto para o Refrão (guarda ou foco em área)
ficaram sem uso — estão preservadas no fim deste documento porque a pergunta pode
voltar se o cliente mudar de ideia sobre o `fx` de cura em quem não cura.

O texto abaixo é o levantamento que levou à decisão, mantido como registro.

Medido com `scripts/previews/_sonda_cura_na_roda.gd` e
`scripts/previews/_sonda_anteparo.gd`.

---

## A pergunta não é sobre o Refrão

O pedido que chegou foi "o Refrão de Vigília vira o quê?". Fui implementar o
filtro único de cura e descobri que a pergunta é maior, porque **dois nós do jogo
são a mesma coisa com permissões opostas**:

| | `abrigo_de_luz` | `refrao_de_vigilia` |
|---|---|---|
| vem de | trilha `guardiao` (roda) | âncora `cantico` |
| hoje | **permitido** | **proibido** (teste de 23/09) |
| tipo | `cura` | `cura` |
| poder | 0,85 | 0,90 |
| condição | nenhuma | nenhuma |
| fx | `cura` | `cura` |
| forma | losango 2, alvo tile | losango 1, alvo tile |
| o que faz | devolve vida ao grupo | devolve vida ao grupo |

Tirando cinco centésimos de poder e um anel de área, são indistinguíveis. A
única diferença real é **por qual porta entraram no kit.**

`guarda_interna` (tipo cura, poder 0,55, sem condição) é o mesmo caso, menor.

Testei e descartei a hipótese que salvaria a régua — "cura que pendura condição é
anteparo": `abrigo_de_luz` e `guarda_interna` não penduram nada. Já
`postura_firme` (0,60 + `guarda`), `foco_vital` (0,95 + `foco`) e `eco_curativo`
(0,70 + `bencao`) curam **e** dão buff: essas são híbridas de verdade.

### Consequência prática

**Nenhuma regra escrita sobre tipo, força, condição ou fx separa as duas.** Então
um filtro único mata as duas ou passa as duas. É por isso que hoje existem DOIS
filtros em `UnitFactory._habilidades`, com réguas diferentes:

- assinatura e âncora → régua do **tipo** (severa);
- roda → régua da **força** (`Identidades.CURA_DE_VERDADE`, 1,0).

Isso não é arquitetura que eu defenda. É a única forma de reproduzir a regra que
existe hoje, e está escrito no código como posição provisória. Um filtro por
porta vai perder a porta que alguém abrir amanhã — essa crítica é correta.

---

## A decisão do cliente

> **Não-curandeiro pode ter cura fraca de grupo?**

### Se NÃO (só o Reger devolve vida, em qualquer força)

Muda o Refrão **e** a trilha `guardiao`: `abrigo_de_luz` e `guarda_interna` saem
da cura, e as três híbridas param de curar e ficam só com o buff. Em troca, o
filtro vira **um só**, no fim da montagem, com a régua do tipo — uma linha, e
cobre toda porta presente e futura. É o desenho mais limpo, e o mais caro: toca
seis habilidades.

### Se SIM (cura fraca é anteparo, e vale para todos)

Quem muda é o teste de 23/09, o Refrão fica como está, e "só o Reger cura" passa
a significar **"só o Reger cura forte"**. Também dá filtro único, com a régua da
força. É o desenho mais barato, e aceita que `fx: "cura"` e descrições como
"reanima quem está por perto" fiquem em quem não é curandeiro.

Qualquer das duas respostas me deixa entregar o filtro único. O que não dá é
decidir isto dentro do código.

---

## O que o Refrão vira, se a resposta for NÃO

Mantendo nome, custo 9, recarga 2, alcance 0-2, losango 1, e passando a
`tipo: "apoio"` com poder 0,0.

### (a) Recomendado — `guarda` em losango 1

O cântico que fecha a guarda do grupo. Encaixa na regra do cliente ("os suportes
usam apenas defesa e aumento de status"), não inventa condição nova, e para o
**Kobbin é inédito** — ele não tem nenhuma `guarda` no kit. O Thauan já tem duas,
mas âncora é a base que todo mundo com `cantico` recebe, e sobrepor a própria
roda é normal.

### (c) Alternativa — `foco` em losango 1

O cântico que afina a conjuração. O Kobbin tem `foco` só em alvo único (Prédica);
em área seria novo para os dois. Mais distintivo, e menos óbvio para algo
chamado "Vigília".

### Descartados, e por quê

- **`bencao` em área**: a Balada de Coragem do Thauan já é `bencao` em cruz 1 —
  quase a mesma habilidade.
- **`protecao` / `barreira`**: são as invocações de apoio do Lucca. Repetir
  identidade é pior que perder efeito — foi o argumento que tirou o veneno do
  Mirim, e vale igual aqui.

### Custo de aplicar

`scripts/tactics/BuildLibrary.gd` (a habilidade da âncora) e regerar a folha de
`refrao_de_vigilia` (ADR-022). Os dois são do Balanceamento.

---

## O que ficou aplicado

Uma régua só, `Identidades.CURA_DE_VERDADE` (1,0), num filtro só, no fim da
montagem. As quatro portas passam por ele.

E as duas pontas cobradas juntas, que é o que torna o conserto confiável:

- **ninguém fora do Reger entra em campo com cura de força cheia** — a regra;
- **o anteparo fraco CONTINUA no kit de quem não cura** — a metade que faltava.

Sem a segunda, apertar a régua de volta para o tipo passaria verde, e foi
exatamente esse o erro cometido em 30/09: cinco nós da trilha `guardiao` caíram e
só a ProgressionTests percebeu. Reversão medida: com a régua de volta ao tipo, a
TacticsTests reprova **só** nessa asserção nova (502/1).

## Registro: as opções que não foram usadas

Se algum dia o cliente decidir que `fx: "cura"` e descrições como "reanima quem
está por perto" não podem ficar em quem não é curandeiro, o Refrão precisaria
mudar, e estas eram as propostas (mantendo nome, custo 9, recarga 2, alcance 0-2,
losango 1, virando `tipo: "apoio"` com poder 0,0):

- **`guarda` em losango 1** — o cântico que fecha a guarda do grupo. Era a
  recomendação: encaixa na regra dos suportes, não inventa condição, e para o
  Kobbin seria inédito.
- **`foco` em losango 1** — o cântico que afina a conjuração. Mais distintivo,
  menos óbvio para algo chamado "Vigília".

Descartados na época, e as razões seguem valendo: **`bencao` em área** repetiria a
Balada de Coragem do Thauan (`bencao` em cruz 1), e **`protecao`/`barreira`** são
as invocações de apoio do Lucca — repetir identidade é pior que perder efeito.
