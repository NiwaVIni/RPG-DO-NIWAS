# Lista de troca das masmorras — completa

**Frente:** Balanceamento · **Data:** 06/10/2026 · **Para:** Designer Maps, via Diretor.
**Eu não toquei em `Vilas.gd`.** Este documento é só a lista. A gravação é de quem
é dono do arquivo.

Substitui a `LISTA_DE_TROCA_MASMORRAS.md` de 30/09, que conseguia consertar 4 de
15 porque o bestiário parava no nível 14. Com as 20 fichas de 15 a 24 no lugar,
**as cinco masmorras fecham: zero bicho fora da faixa.** Medido, não estimado.

---

## Primeiro, uma correção na lista antiga: ela estava medindo o lugar errado

A lista de 30/09 falava de "15 colocações fora da faixa". Esse 15 vem de
`Escalonamento.fora_da_faixa()`, e ao reler a função para montar esta lista achei
o seguinte: ela lê, de cada entrada, **só a chave `bicho`** — o líder do encontro.

A batalha não. Em `VilaCena._comecar_encontro` quem monta a luta é a outra chave,
`grupo`, e é ela que vai para o campo pelo sinal `encontrou_inimigo`. O jogador
encosta no boneco que anda pelo corredor, e quem aparece na tela é a lista `grupo`
inteira — até quatro bichos. A conferência olha o primeiro e ignora os outros três.

| o que se mede | fora da faixa |
|---|---|
| líderes (o que a ferramenta devolve) | **15** |
| encontros com alguém fora da faixa, contando a lista de combate | **26 de 30** |

Não é que o 15 esteja errado; é que ele não é o número que o jogador sente. O caso
mais claro é o `areias_chefe`: o chefe da Necrópole, trecho IV, entra escoltado por
`Ossada_Rasa` **nível 3**. A escolta é 3 dos 4 bonecos na tela e nunca foi medida.

Isto é da mesma família dos defeitos que já me pegaram duas vezes nesta rodada:
**a cobrança estava no campo onde a resposta já era fixa.** Por isso esta lista
troca o líder **e a lista de combate** de cada encontro, e é por isso que ela tem
30 linhas e não 15.

Uma consequência, e ela é da frente de Sistemas, não minha: enquanto
`fora_da_faixa()` ler só `bicho`, ela vai dizer "nenhum" numa masmorra cuja escolta
esteja toda errada. Deixo registrado; não mexi.

---

## As cinco masmorras, encontro por encontro

Cada masmorra tem 6 encontros: 4 bichos comuns, 1 ancestral/mini-chefe e 1 chefe.
Chefe e mini-chefe são isentos da faixa por regra (`Escalonamento.cabe`) — é deles
o direito de passar. Marco **em negrito** o que muda.

### `observatorio_mares` — trecho II, faixa 9–13

| encontro | antes | depois |
|---|---|---|
| mares_afogado | Afogado Raso (comum, **nv 6**) | **Fera da Maré Elite** (rápido, nv 12) |
| mares_peixe | Peixe-Lanterna (raro, nv 12) | — fica |
| mares_coral | Afogado de Coral (tanque, nv 11) | — fica |
| mares_eco | Eco Coral (suporte, nv 9) | — fica |
| mares_timoneiro | Timoneiro Afogado · Afogado Raso (**nv 6**) · Peixe-Lanterna | Timoneiro Afogado · **Fera da Maré Elite** · Peixe-Lanterna |
| mares_chefe | A Coroa Afogada · Afogado de Coral · Eco Coral · Afogado Raso (**nv 6**) | A Coroa Afogada · Afogado de Coral · Eco Coral · **Fera da Maré Elite** |

**Mudei minha própria recomendação de 30/09.** Lá eu indicava o Besteiro de
Enseada (mágico, nv 9). A Fera da Maré Elite é melhor por dois motivos que eu não
tinha pesado: é bicho de maré num observatório afogado, e o Besteiro é salteador de
gente — ele pertence à enseada dos piratas, não ao fundo do mar. O papel muda de
comum para rápido; não existe comum nenhum na faixa 9–13 que caiba aqui sem ser
bicho de gelo.

### `santuario_raizes` — trecho III, faixa 12–15

**Esta seção mudou em 06/10, depois de o cliente pedir as três fichas fúngicas.**
A versão anterior povoava o Santuário com gelo, eco e areia porque não havia
fungo na faixa. Agora há: **Coifa Parda** (comum, nv 12), **Trombeta Surda**
(mágico, nv 14) e **Orelha de Pau** (tanque, nv 15), todas da família Fungos da
Mata, que já morava aqui.

| encontro | antes | depois |
|---|---|---|
| raizes_mofo | Sopro de Mofo (mágico, **nv 10**) · Larva de Casca (**nv 3**) · Chapéu Cinzento (**nv 4**) | **Trombeta Surda** · **Coifa Parda** · **Orelha de Pau** |
| raizes_larva | Larva de Casca (**nv 3**) ×2 · Chapéu Cinzento (**nv 4**) | **Coifa Parda** ×2 · **Trombeta Surda** |
| raizes_mae | Mãe-Esporo · Sopro de Mofo (**nv 10**) · Larva de Casca (**nv 3**) | Mãe-Esporo · **Trombeta Surda** · **Coifa Parda** |
| raizes_chapeu | Chapéu Cinzento (**nv 4**) · Sopro de Mofo (**nv 10**) · Larva de Casca (**nv 3**) | **Orelha de Pau** · **Coifa Parda** ×2 |
| raizes_sentinela | Mãe-Esporo · Chapéu Cinzento (**nv 4**) ×2 | **Vespa Rainha** (mini-chefe, nv 13) · **Coifa Parda** · **Trombeta Surda** — *espera palavra do cliente, ver abaixo* |
| raizes_chefe | A Mãe-Esporo Antiga · Mãe-Esporo · Sopro de Mofo (**nv 10**) · Larva de Casca (**nv 3**) | A Mãe-Esporo Antiga · Mãe-Esporo · **Orelha de Pau** · **Trombeta Surda** |

Resultado: **nenhuma ficha estrangeira sobra no Santuário.** Os quatro não-chefes
são Coifa Parda (comum), Trombeta Surda (mágico), Mãe-Esporo (suporte) e Orelha
de Pau (tanque) — quatro papéis diferentes, nenhum repetido.

**A linha da Vespa Rainha ainda não está fechada, e o motivo não é de faixa.**
Ao recontar as vagas eu achei um erro meu por um: a versão anterior desta lista
dizia "três fichas fúngicas", mas depois do swap sobravam **quatro** vagas
não-fúngicas, não três — eu tinha esquecido de contar o Guardião de Pedra Elite
que eu mesmo havia posto no `raizes_sentinela` para consertar a Mãe-Esporo
repetida. Três fichas não fecham quatro vagas.

A saída não foi uma quarta ficha. **O Santuário é a única das cinco masmorras sem
mini-chefe:** tem 5 comuns e 1 chefe, enquanto as outras quatro têm 4 + 1 + 1. A
Vespa Rainha (mini-chefe, nv 13) está na faixa e é nativa do lugar — a Larva de
Casca que morava aqui é da mesma família, o Vespário. Pondo ela no `sentinela`, o
Santuário ganha a forma 4+1+1 das outras e as três fichas fecham as vagas.

Mas isso **muda a forma de uma masmorra**, não só quem mora nela, e por isso vai
ao cliente como aviso antes de ser gravado. Enquanto ele não responder, esta linha
é proposta, não decisão.

### `necropole_areias` — trecho IV, faixa 15–18

| encontro | antes | depois |
|---|---|---|
| areias_ossada | Ossada Rasa (comum, **nv 3**) | **Ossada Lacrada** (comum, nv 17) |
| areias_armada | Ossada Armada (comum, **nv 8**) | **Manto de Areia** (comum, nv 15) |
| areias_eco | Eco Comum (mágico, **nv 5**) | **Garganta de Duna** (mágico, nv 16) |
| areias_coroada | Ossada Coroada (mágico, **nv 14**) | **Dorso de Gesso** (tanque, nv 18) |
| areias_trapaceiro | Trapaceiro Ancestral · Ossada Rasa (**nv 3**) · Eco Comum (**nv 5**) | Trapaceiro Ancestral · **Ossada Lacrada** · **Serpe de Areia** (rápido, nv 16) |
| areias_chefe | Eco Ancestral · Ossada Coroada (**nv 14**) · Ossada Armada (**nv 8**) · Ossada Rasa (**nv 3**) | Eco Ancestral · **Dorso de Gesso** · **Garganta de Duna** · **Manto de Areia** |

**Esta masmorra sai perfeita, e é a prova de que valeu escrever as fichas.** As
quatro Areias Cantantes foram desenhadas para ela, e a Ossada Lacrada mantém a
linhagem de ossos que já morava aqui — o jogador vê a mesma família que viu no
trecho I, agora adulta. Papéis: comum, comum, mágico, tanque, com o rápido na
escolta do mini-chefe. Cinco fichas distintas, nenhuma repetida como líder.

O Dorso de Gesso vai no `areias_coroada` de propósito: é a casa mais funda (célula
18,3, junto da sala do chefe) e é a ficha de nível mais alto. O lugar mais difícil
fica com o bicho mais duro.

### `forja_geleira` — trecho VII, faixa 22–24

| encontro | antes | depois |
|---|---|---|
| forja_geleiforme | Geleiforme Comum (comum, **nv 5**) | **Geleiforme Nutriz** (suporte, nv 23) |
| forja_espirito | Espírito Glacial (mágico, **nv 9**) | **Boca de Fornalha** (mágico, nv 23) |
| forja_guardiao | Guardião de Pedra Comum (tanque, **nv 5**) | **Bigorna Cega** (tanque, nv 22) |
| forja_telurico | Espírito Telúrico (mágico, **nv 9**) | **Borralho Andante** (comum, nv 22) |
| forja_geleiforme_velho | Geleiforme Ancestral · Espírito Glacial (**nv 9**) · Geleiforme Comum (**nv 5**) | Geleiforme Ancestral · **Boca de Fornalha** · **Geleiforme Nutriz** |
| forja_chefe | Guardião de Pedra Ancestral · Espírito Glacial (**nv 9**) · Espírito Telúrico (**nv 9**) · Guardião de Pedra Comum (**nv 5**) | Guardião de Pedra Ancestral · **Bigorna Cega** · **Boca de Fornalha** · **Borralho Andante** |

Papéis: suporte, mágico, tanque, comum — a melhor distribuição das cinco. E as duas
famílias casam com o lugar sem esforço: a Forja Viva é a forja, o Ferro Doente é o
metal que ela estragou, e a Geleiforme Nutriz mantém a linhagem de gelo que já era
daqui — ela é da mesma família do Geleiforme Comum que sai.

### `cidadela_cinza` — trecho VII, faixa 22–24

| encontro | antes | depois |
|---|---|---|
| cinza_igneo | Espírito Ígneo (mágico, **nv 9**) | **Boca de Fornalha** (mágico, nv 23) |
| cinza_wyrm | Wyrm Comum (comum, **nv 8**) | **Borralho Andante** (comum, nv 22) |
| cinza_colosso | Colosso Comum (mini-chefe, **nv 5**) | **Colosso Elite** (nv 12) — ver ressalva |
| cinza_eco | Eco Elite (mágico, **nv 12**) | **Fagulha Tecida** (rápido, nv 22) |
| cinza_wyrm_velho | Wyrm Ancestral · Espírito Ígneo (**nv 9**) · Wyrm Comum (**nv 8**) | Wyrm Ancestral · **Boca de Fornalha** · **Fagulha Tecida** |
| cinza_chefe | Colosso Ancestral · Colosso Comum (**nv 5**) · Espírito Ígneo (**nv 9**) · Eco Elite (**nv 12**) | Colosso Ancestral · **Colosso Elite** · **Boca de Fornalha** · **Borralho Andante** |

Duas coisas para decidir aqui, e as duas são de quem desenha o jogo, não minhas.

**1. O mini-chefe de nível 5 na última masmorra.** O `Colosso Comum` é `mini_chefe`
e tem nível 5. `Escalonamento.cabe()` isenta mini-chefe da faixa — com razão — e
por isso ele nunca apareceu nos 15. Mas mini-chefe de nível 5 na cidadela final
está errado de qualquer jeito. O Colosso Elite (nv 12) é o único Colosso acima dele
que existe, e **ainda fica dez níveis abaixo da faixa.** A troca melhora e não
resolve. O conserto de verdade é **uma** ficha nova: um Colosso mini-chefe por
volta do nível 22. Uma, não vinte.

**2. O Vidro Chorado (raro, nv 24) não recebeu casa, e foi de propósito.** Ele cabe
na faixa e é da Forja Viva, então seria o encaixe óbvio. Mas raro em ronda fixa de
masmorra paga **94 de EXP toda vez que o jogador desce** — e ele pode descer
quantas vezes quiser. Raro é para aparecer pouco. Enquanto não existir decisão do
cliente sobre encontro aleatório, prefiro deixá-lo sem ronda a transformá-lo numa
torneira de EXP. Se o cliente quiser o contrário, é uma linha.

Por isso a Cidadela sai com três papéis (mágico, comum, rápido) contra os quatro da
Forja, e repete duas fichas com ela — Boca de Fornalha e Borralho Andante. A faixa
22–24 tem seis fichas não-chefe e os dois últimos lugares pedem oito. A regra do
cliente é "sem repetir no mesmo lugar", e nenhuma se repete dentro da mesma
masmorra; mas as duas masmorras do fim vão ter cara parecida, e isso é consequência
de o trecho VII ter duas masmorras e uma faixa só.

---

## O resultado, medido

Rodei a conta sobre os 30 encontros com as trocas aplicadas, lendo a lista de
combate e não só o líder:

| | antes | depois |
|---|---|---|
| líderes fora da faixa | 15 | **0** |
| encontros com alguém fora da faixa | 26 de 30 | **0** |
| ficha repetida como líder no mesmo lugar | 1 | **0** |

Não é a suíte — é a mesma aritmética que a `Escalonamento.cabe()` faz, reproduzida
por fora para eu poder conferir antes de pedir gravação. Quem gravar deve rodar a
suíte de Cenários depois.

---

## Dez das vinte fichas ficam sem casa, e isso não é desperdício

| ficha | nv | papel | por quê |
|---|---|---|---|
| Lanceiro de Bronze | 17 | comum | trecho V não tem masmorra |
| Fundidor Cego | 18 | comum | trecho V não tem masmorra |
| Arauto do Enxofre | 19 | mágico | trecho V não tem masmorra |
| Boticário de Enxofre | 19 | suporte | trecho V não tem masmorra |
| Wyrm de Enxofre | 20 | rápido | trecho V não tem masmorra |
| Nódulo de Ferrugem | 19 | comum | trecho VI não tem masmorra |
| Agulha de Mina | 20 | rápido | trecho VI não tem masmorra |
| Pústula de Óxido | 21 | mágico | trecho VI não tem masmorra |
| Guardião de Veio | 21 | mágico | trecho VI não tem masmorra |
| Vidro Chorado | 24 | raro | sem ronda por decisão, ver acima |

**As nove primeiras são exatamente os trechos V (17–20) e VI (19–22), e nenhum dos
dois tem masmorra construída.** As fichas estão prontas e esperando o mapa, não
sobrando. Quando a Forja de Bronze e o Veio de Ferro existirem, cada um tem quatro
ou cinco fichas na faixa, por papel, prontas para povoar.

Elas também já servem hoje para encontro de **região**, que é a outra metade do
`Escalonamento`: `Vilas.VILAS[...]["bichos"]` ainda não está ligado às faixas, e
isso é pendência antiga do cliente. Com estas nove, as regiões de bronze e de ferro
têm com o que ser povoadas no dia em que a ligação for feita.

---

## O que eu peço, em ordem de tamanho

1. **Gravar as 30 linhas acima em `Vilas.gd`** — não é meu arquivo. Líder *e* lista
   de combate; trocar só o líder deixa 11 encontros errados.
2. **Três fichas fúngicas de nível 12 a 15**, para o Santuário das Raízes parar de
   ser povoado por gelo e areia. É o único vão que as minhas 20 não cobriram.
3. **Uma ficha de Colosso mini-chefe por volta do nível 22**, para a cidadela final
   não ter um mini-chefe de nível 5.
4. **Decisão do cliente sobre o Vidro Chorado**: ronda fixa (e 94 de EXP por
   descida, repetível) ou encontro raro de verdade.
5. **Para Sistemas, e não é meu:** `Escalonamento.fora_da_faixa()` mede o líder e o
   jogo luta o grupo. Enquanto for assim, ela diz "nenhum" em masmorra de escolta
   toda errada.

---

## O que o cliente vê com os olhos

Entrar na **Necrópole das Areias Cantantes** e na **Cidadela do Coração de Cinza** e
olhar a barra de ânima do grupo no fim da luta. Era 2% por batalha nos dois
lugares, porque os bichos eram de nível 5 e 9. Agora é a mesma aritmética que já
apertava nos trechos II e III.

E, na Necrópole, olhar quem aparece junto com o chefe. Antes eram três esqueletos
de nível 3, 8 e 14 escoltando um ancestral de nível 20. Agora são os três bichos da
areia que o jogador aprendeu a temer no caminho até lá.
