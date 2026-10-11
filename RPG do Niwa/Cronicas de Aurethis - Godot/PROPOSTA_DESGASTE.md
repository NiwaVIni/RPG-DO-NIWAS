# Proposta: desgaste — o que atravessa a porta da batalha

> **FECHADA PELO CLIENTE EM 02/10/2026: nível MÉDIO, e `PROVISAO_POR_VITORIA`
> vai a zero.** As duas juntas, porque uma sem a outra não muda nada. Isto
> deixa de ser proposta e passa a ser ordem de serviço — quem esbarrar nela
> aplica, e não se rediscute sem o cliente dizer o contrário para o diretor.
>
> Ressalva que o cliente já conhece e decidiu assim mesmo: enquanto o bestiário
> parar no nível 14, o desgaste só tem efeito nos trechos II e III. Nos trechos
> IV a VII não existe bicho não-chefe, e lá as lutas continuam cobrando 2%. As
> ~20 fichas novas são o que dá efeito a esta decisão nos outros cinco trechos.

**Frente:** Balanceamento · **Data:** 02/10/2026 · **Estado:** **IMPLEMENTADO em
03/10/2026 pelo SISTEMAS.** A proposta abaixo fica como foi escrita, por ser o
raciocínio que levou à decisão; o que mudou está na nota de fechamento, no fim.

Instrumento: `scripts/previews/_prova_desgaste.gd`. Descida de seis lutas em
sequência, cinco sementes fixas, IA nos dois lados, em **dois cenários**.

---

## O desgaste é impossível hoje, e são TRÊS travas, não uma

1. **O recurso se restaura na montagem.** `UnitFactory` faz `u.hp = u.max_hp` e
   `u.mp = u.max_mp` em **seis** pontos (124-125, 149-150, 268-269, 441,
   476-477). Toda batalha começa cheia.
2. **O save não guarda o recurso.** `ProgressoMundo` persiste região, vencidos,
   provisões, moedas e bolsa — nunca HP nem MP. Não há onde o desgaste morar
   entre duas lutas.
3. **Vencer REPÕE o remédio.** `ProgressoMundo.vencer()` soma
   `PROVISAO_POR_VITORIA = 2` por vitória. Resolvidas as duas travas acima,
   ganhar a luta ainda devolveria a cura gasta nela.

A terceira é a que se esquece, porque não está em `UnitFactory`: é a economia
desfazendo o desgaste pela porta dos fundos.

*(Correção a um levantamento anterior: a bolsa comprada **já chega** à batalha —
`TacticsScene.gd:690` chama `bolsa_de_batalha()`, `:2441` chama `acertar_bolsa()`.
O comentário em `Lojas.gd:24` que diz o contrário está velho.)*

---

## Um erro meu, antes dos números — porque ele é a lição da rodada

Medi primeiro a necrópole **como está**: bichos de nível 3, 8 e 5 contra um grupo
de 19. Deu 2% de MP por luta e 96% de vida no fim de seis batalhas, mesmo sem
recuperação nenhuma. Concluí e cheguei a escrever que *"MP não é o recurso escasso
deste jogo — é o recurso ocioso"* e que o desgaste teria de ser de HP.

**Estava errado, e a medição dentro da faixa me desmentiu em todos os números.**
O que eu havia medido não era o desgaste: era o efeito de lutar contra bicho seis
níveis abaixo. A ressalva que eu mesma escrevi no topo do instrumento era o
resultado, e eu passei por cima dela.

É a mesma armadilha da régua que satura, de outra forma: **medir no cenário errado
é tão enganoso quanto medir a grandeza errada.**

---

## Os números que valem: luta DENTRO da faixa

Trecho III, grupo no nível esperado (13), contra os melhores bichos que o bestiário
tem naquela faixa (Geleiforme Elite 12, Ossada Coroada 14, Mãe-Esporo 13). **É a
única medição honesta de desgaste que o jogo permite hoje**, porque acima do nível
14 não existe bicho não-chefe (ver `LISTA_DE_TROCA_MASMORRAS.md`).

### Com o Reger

| regra de carregar | rodadas | MP/luta | MP no fim | HP no fim | chega ao chefe? |
|---|---|---|---|---|---|
| **HOJE** (tudo cheio) | 8,9 | 17% | 100% | 100% | de pé |
| brando (MP, metade volta) | 9,0 | 16% | 82% | 100% | de pé |
| **médio** (os dois, meia volta) | 9,6 | 16% | **60%** | **91%** | de pé |
| severo (nada volta) | 16,5 | 12% | 30% | **13%** | **para na luta 5,6 de 6** |

### Sem curandeiro

| regra de carregar | rodadas | MP/luta | MP no fim | HP no fim | chega ao chefe? |
|---|---|---|---|---|---|
| HOJE | 6,7 | 14% | 100% | 100% | de pé |
| brando | 6,7 | 14% | 82% | 100% | de pé |
| **médio** | 6,9 | 11% | **66%** | **83%** | de pé |
| severo | 10,0 | 10% | 36% | **5%** | **para na luta 4,4 de 6** |

### O que isso diz

- **A luta em faixa dura o dobro** da fora de faixa (8,9 contra 4,0 rodadas) e
  cobra **oito vezes mais MP** (17% contra 2%).
- **MP já é um recurso de verdade em faixa.** 17% por luta: seis batalhas
  consomem o pote inteiro. Não precisa inventar custo nenhum.
- **O severo mata a descida.** Chegar ao chefe com 13% de vida (5% sem curandeiro)
  é chegar morto com um passo a mais.
- **O médio é a faixa útil:** sai da masmorra com 60% de ânima e 91% de vida, e
  isso é pressão com saída.

### O teto do jogador, para enquadrar o 17%

A IA mede o piso: ela ataca de graça quase sempre. Então medi o outro extremo, por
aritmética e sem IA — cada herói usando a habilidade mais cara em todo turno que a
recarga permite, em quatro rodadas:

| grupo | pote de MP | gasto no teto | % do pote |
|---|---|---|---|
| com Reger | 1087 | 103 | 9% |
| sem curandeiro | 887 | 119 | 13% |

O 17% medido em faixa está **acima** desse teto porque a luta real dura 8,9 rodadas,
e não 4. Os dois números se encaixam, e juntos dizem que o custo por luta hoje fica
entre 10% e 20% do pote quando o inimigo é do nível certo.

### A assimetria que ainda decide o desenho

| herói | pote de MP | gasto no teto | % do PRÓPRIO pote |
|---|---|---|---|
| **Lu** | 91 | 32 | **35%** |
| Juka | 91 | 32 | **35%** |
| Kobbin | 189 | 15 | 8% |
| Mirim | 232 | 20 | 9% |
| Bill | 284 | 20 | 7% |
| Reger | 291 | 16 | 5% |

O pote varia **3,2 vezes**, e o gasto não acompanha. Uma regra global de "o MP
atravessa a porta" **pesa sobre os físicos e quase não toca os magos**: a Lu seca
em três lutas, o Reger em vinte. Isso não é desgaste — é imposto sobre quem tem o
pote pequeno. Se o MP for persistido, os potes precisam ser nivelados na mesma
rodada, ou o custo precisa ser proporcional ao pote.

---

## O que eu proponho

**Nível médio**, com HP e MP atravessando a porta e parte do perdido voltando
entre lutas (a conta exata está na nota de fechamento: **metade do buraco de vida
e um quarto do de ânima**, e não "metade" nos dois). Medido: 60% de ânima e 91% de vida ao fim de seis batalhas, com
curandeiro; 66% e 83% sem. É pressão real, e o grupo ainda chega ao chefe podendo
lutar — que é exatamente o que o cliente pediu: a conquista é chegar inteiro, e
chegar inteiro continua possível.

E **`PROVISAO_POR_VITORIA` vai a zero**. Sem isso o desgaste se anula. Isso faz da
provisão algo que só se compra, e liga a dificuldade à economia — desejável, mas é
decisão do cliente porque muda o valor do dinheiro.

### Os três níveis, lado a lado, para a escolha ser dele

| | o que volta | resultado medido | o que o cliente perde |
|---|---|---|---|
| **brando** | metade do HP e do MP | 82% MP, 100% HP | quase nada muda; é lembrete, não pressão |
| **médio** *(recomendo)* | metade dos dois, e o acampamento entre masmorras | 60% MP, 91% HP | a descida passa a ter plano; item de cura vira rotina (ver abaixo) |
| **severo** | nada | 30% MP, 13% HP, **para antes do chefe** | o Reger vira obrigatório e a descida vira tentativa e erro |

---

## O que quebra, e o cliente precisa saber ANTES

1. **O item de cura deixa de ser último recurso.** A ADR-024 diz que ele cura
   menos que a magia e é emergência. No médio, usar item em toda luta passa a ser
   a jogada certa: a régua dos 55% continua verdadeira e o espírito da ADR deixa
   de ser.
2. **O Reger não vira obrigatório no médio, e vira no severo.** Medido: sem
   curandeiro o médio termina em 83% de vida (contra 91% com ele) — diferença
   pequena. No severo, 5% contra 13%: os dois chegam mortos, e o grupo sem
   curandeiro para uma luta e meia antes.
3. **Com o Reger a luta DURA MAIS.** 8,9 rodadas contra 6,7 sem ele, e 16,5 no
   severo: ele cura, a luta se estende, e o desgaste cobra mais turnos. Desgaste
   forte transforma o curandeiro em quem alonga a batalha em vez de encurtá-la, e
   isso é o contrário do que uma pessoa espera sentir.
4. **A dificuldade passa a depender do dinheiro**, se a provisão só se compra.
5. **O save muda de versão**: guardar HP e MP por herói pede migração, como a v9.

---

## Dependências que não são minhas

- **As cinco masmorras fora da faixa vêm antes**, e isto é mais grave do que
  parecia: tudo acima deste documento só vale porque medi no trecho III.

  > **CORREÇÃO, 10/10/2026 — a frase que estava aqui era falsa e precisa ficar
  > registrada, não apagada.** Este parágrafo afirmava que *"nos trechos IV a VII
  > não existe bicho não-chefe (o bestiário pára no nível 14)"* e concluía que o
  > desgaste não teria efeito nenhum lá, valendo "em dois trechos de sete".
  > **Errado por dez níveis.** O bestiário vai até o **nível 24**, e **34 das 83
  > fichas estão no nível 15 ou acima** — contadas uma a uma, não estimadas. A
  > conclusão que se tirava disso — que não valia medir desgaste no fim da
  > campanha — era o contrário da verdade.
  >
  > E o dano desta frase não foi ela estar errada: foi ela ser **o motivo
  > escrito** pelo qual ninguém mediu desgaste tardio durante semanas. Uma
  > afirmação falsa dentro de um documento de proposta não fica parada; ela
  > dispensa o trabalho que a desmentiria. Quando a medição foi feita (ver
  > `_prova_desgaste.gd`, seções da regra severa contra o nível e no trecho
  > tardio), o trecho tardio tinha bicho, tinha luta longa e tinha desgaste a
  > cobrar.
  >
  > Fica aqui em vez de ser apagada porque **documento com acusação errada dentro
  > é pior que documento faltando** — mas documento com a correção dentro é melhor
  > que os dois.
- Mexer em quando o herói se cura toca o acampamento, a masmorra, a loja e o save
  — era a razão de isto ser proposta e não conserto. **Foi implementado em
  03/10/2026; ver a nota de fechamento.**

---

## Nota de fechamento — o que foi implementado (SISTEMAS, 03/10/2026)

Texto escrito pelo SISTEMAS a meu pedido e **conferido por mim no código**, com três
correções minhas apontadas abaixo.

Ao fim de cada combate, `ProgressoMundo.guardar_desgaste` guarda por herói a
**fração** de vida e de ânima com que ele saiu, e `UnitFactory._aplicar_desgaste` a
aplica ao montar o grupo seguinte. Fração e não valor absoluto, para o desgaste
sobreviver a uma mudança de vida máxima. Save na **versão 10**
(`PartyLoadout.VERSAO_COM_DESGASTE`): partida de versão 9 ou menor não tem o campo,
cai em vazio, e **vazio quer dizer cheio** — a migração não converte nada, ela só
não inventa.

**A volta NÃO é "metade do perdido", e também não é "metade da vida e um quarto da
ânima".** As duas frases são o nome da regra, não a regra. A conta é
`sobrou + (1 − sobrou) × volta`, com `VOLTA_DE_VIDA := 0.5` e
`VOLTA_DE_ANIMA := 0.25`: **volta metade do BURACO de vida e um quarto do BURACO de
ânima.** Quem termina com 40% recomeça com **70% de vida e 55% de ânima**. A ânima
dói mais que a vida, de propósito.

**O herói caído não tem regra própria** e não precisa: ele cai na mesma conta —
perdeu tudo, parte de tudo volta, e ele levanta nessa parte. Era a borda que mais
preocupava, porque fração zero guardada faria o grupo entrar na luta seguinte com
um morto em campo.

> **Correção minha ao rascunho:** ele dizia que guardar na derrota era de propósito
> *"senão o jogador aprende a perder para se curar"*. **Essa razão não está no
> código** e eu não a escrevo aqui — o comentário de `guardar_desgaste` dá outra, a
> do morto em campo, e é a que vale.

> **Defeito achado nesta conferência, e é no código do SISTEMAS, não aqui:** o
> comentário de `ProgressoMundo.guardar_desgaste` exemplifica *"quem terminou com
> 40% de ânima recomeça com 70%"* — isso é a ânima com o fator da **vida**. Com
> `VOLTA_DE_ANIMA := 0.25` o valor é **55%**. É o mesmo erro de nome-da-regra que
> esta nota corrige, um nível abaixo. Não toquei no arquivo deles; está relatado.

**O que NÃO foi implementado, e é decisão do cliente:** a brecha do acampamento; os
potes de MP sem nível (Mirim 100%, Lu 30%); a ADR-024; e o preço do Aure por cidade.
