# Campanha Umbraluna — o que entrou no jogo

Atualizado em 05/11/2026.

A cliente entregou em 05/11 o `UMBRALUNA_PACOTE_COMPLETO.md`, com a bíblia da
campanha **Umbraluna: A Outra Margem**, os diálogos completos, a especificação
dos retratos e as salvaguardas de integração. Esta página diz **o que já está
no jogo, o que ainda não está, e por que** — para ninguém procurar no código
uma peça que não foi feita, nem refazer uma que já foi.

---

## 1. O que está no jogo e funciona

| Peça | Onde mora | Estado |
|---|---|---|
| Estado da campanha | `scripts/narrativa/Campanha.gd` | 8 capítulos, 5 missões, 3 finais, cenas vistas |
| O estado é salvo | `scripts/tactics/PartyLoadout.gd` (save v11) | grava e carrega |
| As falas dos capítulos | `scripts/narrativa/FalasDaCampanha.gd` | 19 conversas |
| Onde cada cena acontece | `scripts/narrativa/GatilhosDaCampanha.gd` | 8 lugares reais |
| A cena abre ao chegar | `TacticsScene._cena_da_campanha` | funciona, com captura |
| As falas das 5 missões | `scripts/narrativa/FalasDaCampanha.gd` | 13 conversas |
| A missão abre ao chegar | `GatilhosDaCampanha.missao_de_chegada` | funciona, com captura |
| A escolha da missão | `scripts/vila/EscolhaPainel.gd` | **fecha a missão**, com captura |
| O prólogo (texto) | `scripts/narrativa/TelaDeAbertura.gd` | toca e é pulável |
| O prólogo (animação) | — | **não existe**, ver 2-B |
| Moradores reagem | `FalasDaCampanha.REACOES` | 15 escritas, **3 tocam hoje** |

### Os oito lugares, que são reais e já existiam

Nenhum lugar foi criado para a campanha — a salvaguarda §10 proíbe, e não foi
preciso. Em quatro deles o NPC que FALA na cena também já existia:

| Capítulo | Lugar (`Vilas.VILAS`) | NPC que já existia |
|---|---|---|
| I — A linha que falta | `marcos_posto` | `marcos_cartografo` |
| II — Debaixo do ferro | `corvan_bocamina` | `corvan_lanterneira`, `corvan_garoto` |
| III — O pomar de duas chuvas | `pomar_alto` | — |
| IV — A muralha por dentro | `kernvalt_guarda` | `kernvalt_guarda_loja` (o Intendente) |
| V — A maré que lembra | `observatorio_mares` | — |
| VI — A rainha do outro lado | `lago_de_vidro` | — |
| VII — A canção sem voz | `necropole_areias` | — |
| VIII — A outra Aurethis | `forja_geleira` | — |

### A regra de disparo, numa frase

**A cena de um capítulo abre quando o jogador chega ao lugar dela, uma vez só, e
desde que as cenas dos capítulos anteriores já tenham aberto.**

A primeira versão dizia "abre quando o lugar for o do capítulo ATUAL" e travava:
o capítulo atual só anda quando um capítulo FECHA, capítulo fecha na batalha
dele, e a batalha dos capítulos ainda não está roteada (seção 2). Com aquela
regra a cena do capítulo I tocaria e as outras sete nunca tocariam — e o defeito
apareceria como **silêncio**, que é a forma mais difícil de perceber.

### Conferência não grava no save do jogador

`--demo-cena` abre a cena numa captura, de propósito, para existir foto dela.
Mas uma captura que marcasse a cena como vista escreveria no
`user://loadout.json` de verdade, e a cliente abriria o jogo com a cena do
capítulo I já consumida — perdida, sem erro na tela e sem jeito de descobrir por
quê. Está barrado no `_cena_da_campanha`, e foi conferido por md5 do save antes
e depois de uma corrida.

---

## 2. O que NÃO está no jogo, e o motivo de cada um

### 2.1 As cenas de pós-batalha não disparam

As sete falas de fechamento (`m01_cartografo_pos` e as outras seis) estão
escritas e endereçáveis, e **nada as chama**. Isso é decisão, não esquecimento, e
os dois motivos são medidos:

**Os chefes não estão onde o pacote os roteia.** O pacote propõe a rota e diz
que ela "deve ser confirmada e mapeada a IDs reais na integração". Onde eles
estão hoje:

| chefe | capítulo no pacote | onde está hoje |
|---|---|---|
| `Colosso_Elite` | I, no Passo | `santuario_raizes` |
| `A_Mae_Esporo_Antiga` | III | `santuario_raizes` |
| `Vhorn_o_Rei_Vespa` | IV, área vulcânica | `santuario_raizes` |
| `Kaelor_o_Contramestre`, `A_Boca_da_Enseada` | V | `observatorio_mares` |
| `A_Coroa_Afogada` | VI | `observatorio_mares` |
| `O_Cantor_de_Pedra` | VII | `necropole_areias` |
| `Colosso_Ancestral` | VII | `cidadela_cinza` |
| `Ysbra_a_Wyrm_Branca` | VIII | `forja_geleira` |

Ligar a cena ao chefe faria a fala de fechamento do capítulo I — que é sobre o
Passo das Caravanas — tocar dentro do Santuário das Raízes.

**E batalha de vila não volta para a vila.** Só masmorra volta
(`TacticsScene._voltar_a_masmorra` só guarda a volta quando `Vilas.e_masmorra`);
vila devolve ao mapa-múndi. Quatro dos oito lugares de capítulo são vila.

Mover chefe de masmorra muda a dificuldade de três masmorras: é decisão da
cliente, não minha.

### 2.2 Nenhum capítulo FECHA ainda

Pelo mesmo motivo. E por um segundo, que importa: `capitulo_atual()` é
`fechados + 1`, então fechar o capítulo VI sozinho — o único sem batalha — faria
o jogo dizer "capítulo 2". Estado falso é pior que estado parado.

**Consequência direta: os três finais não são alcançáveis**, porque
`escolher_final` exige os oito capítulos fechados.

### 2.3 Ainda fora

- **A ANIMAÇÃO da abertura** de 4 a 6 minutos. O texto dela já toca (ver 2-B);
  o que falta é a sequência animada e o tutorial tático na doca.
- **Os PASSOS das cinco missões** e a tela de escolha que as fecha (ver 2-A).
- **As doze reações de vila que esperam** cena de pós-batalha ou missão fechada
  (ver 2-C), e os 16 *barks* de herói do fim do capítulo VI, que precisam de uma
  superfície de fala em combate ou acampamento.
- **Os 39 retratos** (16 heróis, 10 chefes, 13 NPCs), 512×512. O pacote proíbe
  retrato de rascunho apresentado como final.

---

## 2-A. As cinco missões secundárias

Entraram em 05/11, logo depois das cenas de capítulo.

### Os treze NPCs já existiam — todos

Nenhum morador foi criado. Dez estão na praça da missão; três moram num
interior dela, e é por isso que eles não aparecem na lista de NPCs da praça:

| NPC do pacote | id real | onde mora |
|---|---|---|
| Lanterneira | `corvan_lanterneira` | praça de `corvan_bocamina` |
| Garoto da carroça | `corvan_garoto` | praça de `corvan_bocamina` |
| Mãe | `corvan_mae` | **dentro** de `corvan_casa` |
| Cartógrafo | `marcos_cartografo` | praça de `marcos_posto` |
| Carroceira | `marcos_carroceira` | praça de `marcos_posto` |
| Herborista | `pomar_alto_2` | praça de `pomar_alto` |
| Colhedor | `pomar_alto_1` | praça de `pomar_alto` |
| Menina do pomar | `pomar_alto_3` | praça de `pomar_alto` |
| Zeladora das termas | `aguas_bruma_1` | praça de `aguas_bruma` |
| Tratadora de trenós | `pinho_branco_2` | praça de `pinho_branco` |
| Serrador | `pinho_branco_serraria_dono` | **dentro** da serraria |
| Mestra do cais | `selane_mestra` | praça de `selane_docas` |
| Recruta | `kernvalt_recruta` | praça de `kernvalt_guarda` |
| Comandante rubra | `kernvalt_fortaleza_dono` | **dentro** do salão da fortaleza |

Os cinco heróis citados — Gabideus, Bradesko, Mirim, Thauan e Ronin — estão nos
16. Conferido com padrão que aceita acento, pela razão de sempre: `[A-Za-z]+`
não encontra **Léo**.

### Onde cada missão começa, e a ordem com o capítulo

| Missão | Começa em | Também é lugar de |
|---|---|---|
| `sq01_lanterna` | `corvan_bocamina` | capítulo II |
| `sq02_mapa` | `marcos_posto` | capítulo I |
| `sq03_pomar` | `pomar_alto` | capítulo III |
| `sq04_fogo` | `aguas_bruma` | — |
| `sq05_carta` | `selane_docas` | — |

Três começam onde um capítulo acontece. **O capítulo tem prioridade na
chegada**, então a missão é oferecida numa visita seguinte. Isso não é uma
regra à parte: sai da ordem em que `_cena_da_campanha` faz as duas perguntas.

### A escolha é guardada, e é a mesma palavra do id

Cada missão tem duas saídas: `deixar`/`trazer`, `ambas`/`conhecida`,
`plantar`/`consumir`, `termas`/`ponte`, `guardar`/`destruir`. A escolha vira o
sufixo da conversa de conclusão (`sq03_pomar_fim_plantar`), então a escolha e a
fala que ela produz usam o mesmo texto — trocar uma sem a outra apaga a fala.

Uma missão fechada guarda estado **e** escolha no mesmo lugar. Se o save trouxer
uma escolha que não existe mais, a missão volta **aberta**, e não fechada sem
escolha: missão terminada que não sabe como terminou é um buraco que ninguém
preenche jogando.

### A sq05 não fecha com fala, e isso é a fonte

A conferência reprovou na primeira corrida cobrando conclusão das cinco. **A
cobrança é que estava errada.** O pacote dá à `sq05_carta` uma conversa de
entrada e uma consequência no EPÍLOGO — "se guardada, o epílogo da Porta Aberta
confirma que a letra é de Ronin; se destruída, o ciclo permanece sem prova" —
e nenhuma fala de fechamento. A ausência é o conteúdo. A cobrança agora exige
conclusão das quatro e exige que a `sq05` **não** tenha.

### AS MISSÕES FECHAM — a tela de escolha entrou em 07/11

`scripts/vila/EscolhaPainel.gd`: duas opções, cima e baixo escolhem, Enter
confirma, **Esc decide depois** (a missão continua aberta — prender o jogador
até ele decidir transformaria uma conversa numa armadilha).

**O laço completo:** o jogador chega ao lugar → a conversa de entrada toca e a
missão abre → ele volta a falar com o **dono da missão** → a tela pergunta → ele
escolhe → a missão fecha com a escolha gravada → toca a conclusão daquela
escolha → e a reação do morador acende.

O dono nem sempre é quem abriu, nem sempre no mesmo lugar: a `sq05_carta`
começa no Porto das Velas e fecha com o **Recruta**, na Sentinela Rubra — o
pacote escreve "Porto das Velas / Sentinela Rubra" porque ela atravessa os dois.

| missão | fecha com | onde |
|---|---|---|
| `sq01_lanterna` | Lanterneira | Corvan |
| `sq02_mapa` | Cartógrafo | Passo das Caravanas |
| `sq03_pomar` | Herborista | Pomar Alto |
| `sq04_fogo` | Zeladora das termas | Águas da Bruma |
| `sq05_carta` | Recruta | **Sentinela Rubra** |

**Os textos das opções são MEUS** — a única coisa em toda a transcrição que não
saiu da boca da cliente. O pacote descreve as escolhas em prosa; uma tela precisa
de pergunta curta e dois rótulos. Escrevi o mais perto possível da frase dela,
sem acrescentar consequência que ela não tenha escrito. Trocar a redação é
trocar o texto; **os ids não podem mudar** sem migrar save.

**E uma coisa que só a captura pegou:** a primeira versão do painel fixava
largura E altura, e a moldura ficava com o dobro da altura do conteúdo, texto
encostado no topo e um vazio enorme por baixo. Nenhuma cobrança veria — não há
nada errado no estado. Agora a altura vem do conteúdo.

### O que ainda falta nas missões

**Os PASSOS não existem:** decifrar três padrões de luz, proteger a equipe de
levantamento, conter a criatura sem destruir as sementes. Cada missão é uma hora
de jogo no pacote; o que está montado é o começo, a decisão e o fim.

Então a missão hoje é: conversa de entrada, voltar a falar, escolher, conclusão.
É um laço inteiro e curto — **não é a missão de uma hora**, e isso tem de estar
escrito aqui para ninguém a marcar como feita.

---

## 2-B. O prólogo — "A carta que chega molhada"

Entrou em 06/11.

### O que existe

`scripts/narrativa/TelaDeAbertura.gd`: uma tela preta com a caixa de diálogo do
jogo por cima. Toca **entre o título e o acampamento**, uma vez, e vale para
quem começa de novo **e** para quem continua um save antigo — save de antes de
06/11 é de um jogo em que a campanha não existia, e quem jogou aquilo nunca viu
a abertura.

Depois das seis falas entra o cartaz **UMBRALUNA / A OUTRA MARGEM**, que é a
última imagem da sequência no pacote.

**Enter** anda caixa a caixa; **Esc** pula tudo. As duas saídas marcam a
abertura como vista: quem pulou VIU a abertura e decidiu não assistir, e
fazê-la voltar na próxima partida seria cobrar duas vezes pela mesma decisão.

Logo depois, na primeira chegada ao **Porto das Velas**, toca a `cin01_docas` —
Ronin, Gabideus e a Mestra do cais. Ela vem **antes** da missão da carta, que
começa no mesmo lugar: sem essa ordem, o jogador conheceria a missão da carta
antes de saber que uma carta chegou.

### O que isto NÃO é, dito sem rodeio

O pacote pede **quatro a seis minutos de animação**: o mapa desenhado a tinta, a
segunda linha atravessando as cidades, o eclipse, a cidade submersa, o barco que
chega sem tripulação, a água subindo pelo casco. **Nada disso existe**, e nada
disso se escreve em GDScript — é arte.

O que está no jogo é o TEXTO dessa sequência. A tela preta não é estilo: é a
ausência da animação, assumida em vez de disfarçada. Pôr ali uma imagem
qualquer do jogo seria pior, porque daria a impressão de que a cena foi
dirigida.

E falta o resto do prólogo: o **tutorial tático na doca** (proteger civis de
ecos de baixa ameaça, experimentar terreno e troca de personagem) não existe.

### Dois retratos ditos pelo caminho, e por quê

A caixa acha o retrato sozinha pelo nome de quem fala. Em dois casos isso falha,
e os dois estão resolvidos pela chave `retrato`, que é entrada legítima da mesma
função:

- **Recruta** → o arquivo chama-se `recruta_rubra.png`. **A captura do Porto das
  Velas mostrou a falha antes de qualquer código acusar**: a fala apareceu sem
  rosto. O lugar certo deste conserto é a tabela de apelidos da própria
  `CaixaDeDialogo`; não foi feito lá porque aquele arquivo está sendo editado
  por outra mão, e reescrever trecho em árvore compartilhada some com trabalho
  alheio sem dar erro.
- **Rainha Maereth** → usa o retrato da **Coroa Afogada**, que é a mesma
  personagem séculos depois. O rosto está adiantado no tempo. Mostrei assim
  porque o Primeiro Cartógrafo TEM retrato, e deixar só a rainha sem rosto na
  mesma conversa lê como esquecimento. Reverter é apagar uma chave.

### Três nomes de quem fala que estavam errados

Achados pela mesma varredura — cada nome de quem fala conferido contra os 40
retratos:

1. **"Garoto"** no capítulo II, em vez de **"Garoto da carroça"**: era o mesmo
   personagem com dois nomes, e o segundo nome não tinha rosto.
2. **"Comandante Rubra"** e **"Comandante rubra"** no mesmo arquivo: a mesma
   pessoa escrita de dois jeitos.
3. O Recruta, acima.

Sobram quatro falantes sem retrato, e os quatro são por falta de arte, não por
nome errado: **Intendente**, **Serrador**, **Pai-eco** e **Timoneiro afogado**.
A **carta** não tem rosto de propósito.

---

## 2-C. Os moradores reagem à história

Entrou em 06/11, e **o prólogo é que destravou isto**.

### A leitura que estava errada

O pacote escreve as condições como "pós-cap. V", "pós-SQ01", "pós-prólogo". Eu
li todas como *"depois de o capítulo FECHAR"* — e capítulo não fecha ainda, então
as quinze falas seriam letra morta.

Mas várias não são sobre o capítulo ter fechado: são sobre o jogador ter
**visto** aquilo. A Menina do balde reage ao barco-reflexo, que é a cena das
docas. O Cartógrafo e a Polidora de lentes reagem à lente do Lago de Vidro, que é
a cena do capítulo VI — e o VI é conversa, não luta, então não existe "depois da
luta" nele. Nesses casos **cena vista é a condição certa**, não um substituto.

Onde a fala é mesmo sobre o que aconteceu *depois da batalha* — a carroceira que
volta com três pessoas, a mãe que passa a contar a verdade inteira — a condição é
a cena de pós-batalha, e essas esperam. **Preferi a fala que espera à fala que
toca cedo:** uma é pendência, a outra conta a história errada.

### Três tocam, doze esperam

| Toca hoje | Condição |
|---|---|
| Menina do balde (Porto) | cena das docas |
| Cartógrafo (Passo) | cena do capítulo VI |
| Polidora de lentes (Lago de Vidro) | cena do capítulo VI |

As outras doze esperam cenas de pós-batalha (6) ou o fechamento de uma missão (6).

**A fala cotidiana não é substituída.** Sem condição satisfeita, o morador diz o
que sempre disse — é o pedido explícito do §8 do pacote. E a regra é *a última
condição satisfeita ganha*, não a primeira: senão um morador com duas reações
ficaria preso na mais antiga para sempre.

### Uma divergência do pacote, para a cliente decidir

O §8 traz cinco destas falas com redação **diferente** da lista que eu usei. O
Herborista, por exemplo, diz aqui *"A raiz não cura saudade. Ensina a lembrar sem
arrancar"* e no §8 *"Não cura. Ensina a lembrar sem arrancar a raiz"*. Mesmo
sentido, duas escritas. Usei a lista de retorno porque é a que já vem com o id do
NPC — a que a cliente já mapeou. Trocar é só trocar o texto; as condições não
mudam.

### O que foi conferido, e o que NÃO foi

Conferido por ferramenta: os quinze moradores existem, exatamente uma reação
dispara com a cena das docas vista, e **nenhuma dispara sem campanha** — que é o
que garante que a fala de sempre continua a ser a fala de sempre. Mais a ida e
volta pelo arquivo de save de verdade (cena vista e escolha de missão
sobrevivem) e um save **sem** a chave `campanha` abrindo com a campanha não
começada.

**Não conferido por captura.** Não há foto de um morador dizendo a fala nova: a
captura precisaria de um gancho que pusesse o estado da campanha e pusesse o
grupo de frente para aquele morador, e eu não o construí nesta rodada. O que
existe é medida e leitura, não imagem.

---

## 3. Como se confere

```
godot --headless --path . --script res://tools/ConfereGatilhosDaCampanha.gd
```

Vinte conferências, saída 0 quando passa. A que mais vale é a quarta: **com save
zerado, exatamente uma cena pode abrir.** Se a trava de ordem morrer, esse
número vira 8 — é ele que separa "funciona" de "abre tudo de uma vez".

As duas capturas de 05/11, que provam na tela o que a ferramenta prova no
estado: a cena do Cartógrafo abrindo no Passo das Caravanas, e o Porto das
Velas — que não é lugar de capítulo — abrindo sem caixa nenhuma.

```
godot --path . -- --demo-tela vila --demo-vila marcos_posto --demo-cena --snap <arquivo.png> --snap-frames 90
```

**O `--snap` vai DEPOIS do `--`.** Antes do `--` ele é argumento do motor, o
`Snapshot.pedido()` não o enxerga, e o jogo abre a vila e fica aberto para
sempre sem capturar nada. Custou três minutos de janela parada para descobrir.
