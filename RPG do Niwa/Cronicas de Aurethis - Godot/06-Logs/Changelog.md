# Changelog

O que mudou, por dia. Gerado do histórico de commits em 11/09/2026 e mantido à
mão a partir daqui: **toda entrega deixa uma linha aqui.**

As mensagens seguem o estilo do projeto — dizem o que mudou de verdade, não o
arquivo que foi tocado. O relato longo de cada passada, com o porquê e as
medições, está no [Diário de Desenvolvimento](Diario-de-Desenvolvimento.md).

---

## 15/09/2026

**Porto das Velas no Godot, testado com o elenco inteiro.** Pela sessão de arte,
a pedido do cliente. A cena `PortoContinuo` reproduz a referência do Codex (sete
destinos, água, lanternas, fogo e vapor) e os 36 do cadastro passaram nos oito
cenários do pedido, cada um testado separadamente. O piso do Codex atravessava
dez objetos pintados e foi corrigido, com backup e `verificar-rotas.cjs`. A
oclusão é recortada da pintura, cada quadro assenta pelo próprio pé e os
moradores passeiam espalhados (0,40 par colado por instante, antes 4,93).
`tests/porto_continuo_test.gd` 79/0, com três reversões. O Diretor conferiu os
GIFs em `capturas/porto/`. Novo `TESTAR_TUDO.bat`: jogo completo, batalha direta,
mapa do mundo, vilas e Porto. Ficam dois pontos. A escala do adulto contra as
portas foi mantida por decisão do cliente. O pé 2 a 4 px fora da linha em algumas células de
batalha foi mandado corrigir.

## 14/09/2026

**Respostas do cliente.** O Mirim tem categoria própria, **Alquimista**, e não
Healer (ADR-003 e ADR-018 atualizadas; o código fica com a sessão de classes). O
Codex continua fazendo todos os sprites, então `ArteMovimento.gd` e os testes dele
ficam. Os macrobiomas (Pendência D) continuam com o Codex.

**As duas falhas de rota "de sempre" eram o próprio teste.** Em
`ProgressionTests._varrer_telas`, o `split` recebia uma quebra de linha
LITERAL dentro das aspas, e o arquivo é CRLF: o separador virava "\r\n", e os
.gd do jogo, que são LF, nunca eram quebrados em linhas. A varredura lia lixo
como nome de tela. Agora é `split("\n")`. ProgressionTests 348/0, e as seis
suítes somam 1294 com zero falhas (`CONFERIR_MUDANCAS.bat` atualizado). É a
mesma armadilha de quebra de linha mista já anotada no kit.

## 13/09/2026

**Sem builds: uma rede por herói, e a tela antes da batalha só mostra quem vai.**
Pedido do cliente, reafirmando a ADR-004. Saíram os dois slots por herói, a
escolha de build e a de trilha, na preparação, no acampamento, na rede (sessão
HERÓIS GIRD), na troca em campo, no menu de batalha e no save. `PartyLoadout`
foi para a versão 8, com `redes` no lugar de `slots`/`ativos`; o save antigo
fica com a rede do slot que estava ATIVO. `UnitFactory.do_personagem(nome, nivel,
progresso, arma)` não recebe mais build. A preparação ("Quem vai para a
batalha") lista os cinco de campo com retrato, classe e ficha; quem vai se
escolhe no acampamento (C). Demos de slot e build saíram da TacticsScene.
Verificação:
- `RetiradaVicentTests` 19/0; com o slot ativo ignorado na migração, 18/1.
- TacticsTests 415/0 (sete testes de build saíram), Cenários 417/0, Balanço
  45/0, Tests 37/0, Invocações 32/0.
- Capturas: `capturas/_prep_sem_build.png` e `capturas/_acamp_sem_build.png`.

**HUD de batalha: menu no canto e ficha em caixa pequena.** Pedido do cliente,
com a captura da faixa antiga ao lado de uma referência. O menu de ações fica
preso ao canto superior direito (`TacticsHUD.MENU_NO_CANTO`), com a descrição
logo abaixo e o título em linha própria (lado a lado, "Estocada Sombria" saía
"Estoca"). A faixa preta de ponta a ponta virou uma caixa de 340 px no canto
inferior esquerdo: retrato, nome, nível e papel, EXP, ATQ/DEF, HP/MP e MOV/ALC.
Novo `_testar_menu_no_canto`. A reversão (menu flutuante e ficha de 2000 px)
reprovou 2. TacticsTests 422/0; `_prova_layout` OK em 1920x1080, 1280x720 e
540x960. Captura em `capturas/_hud_depois.png` (a de antes não saiu, porque o
BattleFX não compilava na hora). Para jogar com os três ajustes do dia:
`TESTAR_AJUSTES.bat`.

**Sem tela de preparação.** Pedido do cliente: a batalha começa direto do
acampamento e do mapa (`_ao_sair_do_acampamento` e `_ao_escolher_campo`). A demo
`acamp_fluxo` passou a trocar o slot pelo loadout. Captura em
`capturas/_fluxo_sem_prep.png`; TacticsTests 422/0. O arquivo `BattlePrepScreen.gd`
continua no projeto: era o único lugar para trocar o slot ativo e a ordem de
entrada, e isso espera a decisão do cliente.

**Câmera do jogador: anda e aproxima, sem girar.** Pedido do cliente: "um
sistema de movimentação de câmeras porém sem alterar as posições dos
personagens em campo". Shift + setas (ou WASD), ou o botão do meio arrastando,
movem o olhar; a roda do mouse (ou PageUp/PageDown) aproxima e afasta; C ou
Home centraliza em quem joga. Nada gira, e a ADR-011 continua de pé: o desenho
de cada boneco sai do ângulo, e o ângulo não é tocado. A foto
`capturas/_layout/camera_antes.png` / `camera_depois.png` mostra 8 de 8
unidades com casa, direção e vista iguais depois de arrastar e aproximar. O
pivô fica preso ao mesmo anel que afasta o cenário alto, o passeio ocioso não
começa enquanto a câmera está na mão do jogador, e o começo do turno
recentraliza mas mantém a aproximação escolhida. Teste novo, verificado por
reversão em três plantios.

**Um defeito antigo achado pela reversão: o afastamento não tinha teto.**
`aproximar` só respeitava `_dist_confortavel() * 2.2`, que não sabe onde o
cenário começa: PageDown levava a lente a 33,89 com o cenário alto em 11,28,
ou seja, coluna de ruína entre a lente e o campo. O teto do cenário, que
`focar_unidade` já usava, passou a valer no zoom também.

**Só o Reger cura — agora cobrado de verdade.** O teste de curandeiro olhava só
as rodas. Passou a contar as assinaturas e a proibir QUALQUER `tipo: "cura"`
fora de `Identidades.CURANDEIROS`, como o cliente decidiu. Reversão: cura fraca
plantada na assinatura da MV reprova a regra nova; cura cheia reprova as duas.

**Herói "sem se movimentar" no começo do turno: NÃO reproduzido.** Ferramenta
nova, `tools/MedirInicioDeTurno.tscn`, que joga a batalha de verdade e aperta
teclas reais pela viewport: em 10 turnos de herói, todos respiraram (2
quadros, balanço de 0,083), a seta moveu o cursor e o Enter fez andar. Ela
entra pelo atalho `--test-lucca`, sem passar por acampamento e preparação, e
não usa o mouse — esses dois caminhos continuam sem medição. Pergunta de volta
ao cliente antes de mexer.

**Pernas: a causa é de arte, não de código.** Cada folha dos dezesseis tem UM
desenho de passo (perfil) e nenhum de frente ou de costas; o resto é derivado
deslocando 2–4 px, que a batalha a 540 de altura apaga. Pedido de sprites
melhores repassado à sessão ANIMAÇÕES, com os defeitos conhecidos e as travas
dos testes; ela manda o plano antes de sobrescrever arte.

**Herói e morador só com arte desenhada (ADR-016), pela sessão f9.** O gerador
de gente saiu do `SpriteFactory` (1590 linhas), com `CharacterModel3D`,
`FolhaModelos`, `FolhaArmas` e `FolhaAdereco`. Equipar arma não troca mais o
desenho; a arma muda só na ficha. Os adereços do boneco gerado que tinham
entrado em 12/09 saíram junto. Os 20 moradores passaram a ser os desenhados,
com três quadros de caminhada por direção; auditoria de movimento de moradores
e vilas sem falha.

**Polimento de três heróis sem arte nova, pela sessão ANIMAÇÕES.** Pedido do
cliente para melhorar a qualidade dos sprites. Tudo por
`tools/polimento_herois.py`, que lê do backup
(`art/importado_backup_polimento_herois_20260913`) e pode rodar de novo sem
acumular:
- **Ronin**, célula 3 (passo de perfil): estava 13% maior que a célula parada, e
  o boneco inchava a cada passada. Reescalada por 0,883, ancorada nos pés.
- **Juka**, células 0–8: o PNG de origem era esfumado, e o corte de alfa do
  sprite apagava de 286 a 1045 px por célula, deixando furinhos no peito e na
  calça. Alfa binarizado em 30, sem mexer em cor nem em desenho.
- **Lucca**, células 0–9: escala 0,966 até o corpo de 112 do elenco, base em
  152, largura 128 onde cabe (a 5 fica em 188 por causa do círculo e a 7 em 158,
  a queda). Medido: os pés ficam entre −4 e +2,5 px do centro em todas as dez, a
  mesma faixa que já havia entre as células de largura igual, então a largura
  misturada não cria pulo de lado.
Suítes 1292/0 depois de cada item, e auditoria de movimento dos heróis sem
falha. Dois backups antigos do Lucca, sem `.gdignore`, eram importados junto
com a arte atual (aviso "UID duplicate") e ganharam o `.gdignore`.

**Invocações do Lucca em campo, pela sessão das classes.** A criatura surge, faz
UMA habilidade, o efeito resolve, ela sai, e só então o turno do Lucca acaba —
não vira unidade e não tem turno. Custo, alvo e efeito continuam decididos em
`batalha.usar_habilidade`, antes de a criatura aparecer; a cena só encena. Arte
nova em `art/invocacoes/` (48 recortes), com `Invocacoes.gd` e `InvocacaoCena.gd`
e uma suíte própria, `InvocacoesTests`, a SEXTA. Conferido no log com Ifrit,
Bahamut, Golem, Duende, Aion, Fada e Salamandra. Reversão em três plantios:
turno fechando antes da saída, jogador sem desvio e câmera do viewport. Dois
achados de ligação que a suíte não pegava: a cena desenha num SubViewport, onde
`get_viewport().get_camera_3d()` devolvia nulo, e os lambdas de conexão de disparo
único não podem ter `await`. Em aberto, só na ferramenta: `--snap` com a
invocação no meio grava a imagem e o processo cai na saída (código 139).

**O movimento que travava no começo do turno: achado e consertado.** Relato do
cliente: "às vezes no início do turno eu não consigo movimentar, preciso abrir o
grid e fechar". O cursor nasce em cima do herói; Enter ali é "ficar parado", a
rota tem uma casa só, e `UnitSprite3D.andar` emitia `animacao_terminou` DENTRO
da própria chamada — antes de a cena chegar no `await`. A espera nunca acabava,
a batalha ficava em ESPERA, e só a rede, ao fechar, reabria o menu. Reproduzido
com `tools/MedirInicioDeTurno -- --enter-na-casa` (turno 1 travou); com o sinal
adiado para o fim do quadro, 10 de 10 turnos caem no menu. Teste novo, reprovado
com o sinal de volta na hora.

**Trocar de herói não custa mais o turno, também na tela.** A batalha já dava o
turno a quem entra desde 11/09 (ADR-005), mas a cena esperava a entrada e
chamava `_encerrar_turno()`. Agora quem entra começa o turno pelo mesmo caminho
de quem recebe a vez. Teste novo, reprovado com a linha antiga de volta.

**O Vicent sai do projeto (ADR-017).** Removido pelo Codex às 10:39 com aval do
cliente, que manda um herói novo para a vaga. Até lá o elenco tem 15.

Suítes ao fim: **1314 passaram, 2 falharam** (394 + 390 + 45 + 417 + 37 + 31).
As duas falhas são as rotas de tela em `ProgressionTests` ("sem rota:
ArmoryScreen" e rotas apontando para telas que existem), num arquivo gravado
fora das sessões às 10:44, enquanto a remoção da tela de builds está em
discussão com o cliente. Não foram tocadas.

**O Mirim, Alquimista, entra na vaga do Vicent (ADR-018).** Elenco de novo em
16. O cliente escolheu: sem cura (só o Reger cura), custo em MP, e ataque básico
de frasco arremessado, "somente dano bruto" — a pistola da folha fica fora.
- *Cadastro (DIRETOR):* `Identidades` com arma `frascos`, adereço
  `cinto_de_frascos`, traço Braço de Boticário (itens da bolsa +2 casas) e
  assinatura Antídoto; perfil de suporte frágil; `data/characters/Mirim.tres`;
  `Frascos de Arremesso` em `Armory`; cor no `CharacterPortrait`.
- *Roda e traço (sessão das classes):* Éter, Remédio, Água Benta, Éter
  Concentrado e Elixir; classe Alquimista, categoria Healer, formato Alambique;
  `TacticsBattle.item_de` é a porta única do item na mão de quem usa, e a mira da
  cena passa por ela. Verificado por reversão.
- *Arte:* `tools/recorta_mirim.py` tira o xadrez pintado das seis folhas do Codex
  e grava as células em `art/importado/mirim_alquimista_*` (escala por linha da
  folha, pés em 152, alfa binário). `ArteImportada.FOLHA_COMPLETA` liga cada pose
  a um quadro desenhado por vista — andar, correr, frasco (ataque, habilidade e
  item), defesa, dano, esquiva, queda e vitória —, e vale para batalha e
  exploração. Sem uso: a pistola, beber, ajoelhar/levantar, a linha esquerda.
  `FolhaFacing` confere as quatro direções; `AuditoriaMovimento` sem falhas.
- *Save versão 7:* o Mirim herda a posição do Vicent em campo, ou entra no banco;
  arma do Vicent volta ao baú; progresso e equipamento dos outros intactos.
  `tests/RetiradaVicentTests.gd` cobre os três casos.
- *Testes:* dois de `TacticsTests` supunham célula canônica (tornozelo e "ninguém
  gira ao apanhar") e passaram a cobrar a folha completa pelo desenho e pela
  linha. A reversão pegou um deles lendo a própria tabela que devia cobrar; hoje
  a linha esperada é pino. Nova opção de conferência: `--grupo Mirim,Lu,...`.
- *Limitação:* a IA não usa apoio mirando aliado à distância.

Suítes ao fim: **1316 passaram, 2 falharam** (396 + 390 + 45 + 417 + 37 + 31),
mais `RetiradaVicentTests` 19/0. As duas falhas continuam as de rota de tela.

**A caminhada desenhada dos catorze entra, e a do Mirim anda para a frente.**
Pedido do cliente à sessão de animações. As folhas do Codex em
`art/herois_movimento_aprovacao/03-16/` eram cortadas na hora em 64x80 pelo
`ArteMovimento`, e a redução apagava a passada de costas do Lucca e do MV.
`tools/recorta_caminhada_herois.py` grava 168 células 128x160
(`<arquétipo>_200..215`), e `ArteImportada.CAMINHADA_DESENHADA` as liga; o
`ArteMovimento` só responde por quem não está na lista. O ciclo passou a ser um
passo por casa — no Mirim o ciclo ímpar tocava a folha de trás para frente e o
mesmo pé pisava duas vezes. Teste novo `_teste_a_passada_segue_em_frente`,
reprovado com o vai-e-volta de volta. `DESFILE.bat` põe os dezesseis andando
juntos no campo. Suítes: **1317 passaram, 2 falharam** (397 + 390 + 45 + 417 +
37 + 31); `ArteMovimentoTests` e `AuditoriaMovimento` sem falhas. O Alan ainda
não tem caminhada desenhada.

**Todo mundo anda mais devagar.** Pedido do cliente. `UnitSprite3D.VEL_PASSO`
foi de 6,6 para 4,6 casas por segundo e `CORRIDA_VEL` de 1,55 para 1,4 (a corrida
cai de ~10,2 para ~6,4 casas por segundo). Vale para batalha, vila e mundo, que
usam o mesmo boneco. A vila e o mundo não precisaram de ajuste: pedem o passo
seguinte só quando o anterior termina. Suítes: **1317 passaram, 2 falharam** (as
rotas de tela); `AuditoriaMovimento` completa e `DesfileCaminhada --medir` sem
falhas.

**Nomes originais, elemento fora do menu e a cura redesenhada.** Três pedidos do
cliente, feitos pela sessão das classes.
- *Nomes:* só o nome exibido mudou; ids e saves ficam. "Originais, mas sem
  perderem a base". Lucca: Shiva → Morana, Ifrit → Surt, Odin → Wotan, Bahamut →
  Ladon, e as descrições sem golpe da Square (Geada Fina, Trovão de Perun, Corte
  do Céu, Sopro Rei...). Mirim: Elixir → Quintessência. Niwa: Primeiro Floco,
  Talho Carmim, Olhar Sereno, Leque de Cinco Cortes, Três Marcas. Ronin: Estocada
  Rasgante, Queda da Serpe. MV: Gume da Sentença, Corte de Expiação, Astro Guia,
  Trovão Votivo, Queda dos Céus. Lu: Roda de Punhais. Thauan: Hino da Sentinela,
  Cantiga de Muralha. Reger: Clarão Santo. Ficaram as palavras comuns e a
  mitologia genérica (Cura, Éter, Antídoto, Titan, Lich, Leviatã...). O manifesto
  das invocações não foi tocado; `InvocacoesTests` declara as renomeadas.
- *Elemento:* sai do resumo da habilidade e da ficha. Os dados ficam.
- *Efeito:* `BattleFX.fx_de` escolhe pela AÇÃO — "cura" só em quem cura de
  verdade, "escudo" para guarda, "apoio" para bênção e foco. A cura virou anéis
  subindo em volta do corpo e cruzes, sem a coluna alta que tapava o alvo. Isso
  fecha a pergunta da coluna de luz em habilidade que não cura. O Troco em Dobro
  do Gabideus, que é golpe e herdava fx de cura, passou a "arco".
Suítes: **1327 passaram, 2 falharam** (406 + 390 + 45 + 417 + 37 + 32); reversão
dos três pontos reprovou 4 em Tactics e 3 em Invocações. Depois das capturas
(`capturas/_fx_cura_nova.png`, `capturas/_fx_escudo_novo.png`) a cura ficou com
brilho menor e cruzes maiores, e o escudo virou seis placas em volta do corpo com
um anel que fecha (a cúpula saía como cone de luz); TacticsTests seguiu 406/0.
O pedido de animações das 109 habilidades, de escudo e de cura foi para a
sessão de animações em `CLAUDE_ANIMACOES_HABILIDADES.md`.

---

## 12/09/2026

**Três sprites quebrados, relatados pelo cliente.** Todos achados com a mesma
folha nova de contato, `tools/FolhaFacing.tscn`, e todos com teste que reprova
se voltarem.

**O Bill invisível.** A folha dele chegou recortada com alfa esfumado de ponta
a ponta — 40% dos pixels desenhados abaixo do corte de 0,5, contra 12% do
elenco típico e 22% do segundo pior. O sprite de campo desenha com
`ALPHA_CUT_DISCARD`, então quase metade dele simplesmente não era desenhada:
sem contorno, sem sombra de contato, roupa branca esburacada sobre piso claro.
As nove células passaram por `tools/firma_alfa.py` (novo) e o número foi a 0%.
Por que nada tinha acusado: as folhas de contato 2D **compõem** o esfumado em
vez de cortá-lo, e mostravam um Bill inteiro enquanto o jogo mostrava um
fantasma.

**O Vicent virado ao contrário.** Catorze folhas desenham o perfil olhando
para a direita e o campo espelha para a esquerda. Duas chegaram desenhadas ao
contrário, e com elas o espelho passou a errar nas duas direções — o cliente
mandava para a esquerda e o boneco olhava para a direita.
`ArteImportada.PERFIL_INVERTIDO` declara quais são e `textura()` endireita na
carga. **O Lucca tinha o mesmo defeito e ninguém tinha relatado**; entrou junto.

**O retrato do Ronin.** No acampamento ele aparecia como uma tira vertical da
lança. `_caixa_da_cabeca` pega a coluna com mais tinta na faixa de cima, e o
comentário dela dizia que uma haste "preenche dois pixels" — o que vale para
pena de chapéu e não para lança erguida, que desce reta e é a coluna **mais**
cheia que existe ali. Agora a caixa alta e estreita é recusada e a busca
recomeça: medida nos dezesseis, a razão altura/largura de um rosto fica entre
0,76 e 1,57 e a do Ronin quebrado dava 5,1.

**De quebra:** a célula de magia do Ronin tinha um retângulo azul quase preto
de fundo, sobra do recorte, que aparecia atrás dele em campo
(`tools/tira_fundo.py`, novo). Varri as 144 células do elenco atrás do mesmo
defeito — é a única.

**`MOVIMENTO.bat`** (novo, na raiz): menu para jogar a batalha e conferir a
movimentação — pernas, andar contra correr, câmera parada, e a folha de
direções.

Ao fim dessa primeira metade do dia: 1264 passaram, 0 falharam.

**A ferramenta que julgava a passada estava mentindo.** `FolhaPassada`
reescrevia o cache do `ArteImportada` enquanto o lia: `tex.get_image()` devolve
a imagem de dentro da `ImageTexture` e `resize()` altera no lugar. Como o ciclo
repete poses (`andar_a` abre o par e fecha o ímpar), a segunda visita recebia a
imagem já ampliada e ampliava de novo — célula de 1152 px em vez de 384, e dois
dos oito quadros saíam como um boneco pequeno no canto de cima. A folha dizia
que o personagem encolhe duas vezes por passada; o jogo nunca fez isso. Estava
assim desde `189eac64`. `FolhaBestiario` já copiava por ter levado o mesmo
tombo; `FolhaFacing` levou com `flip_x` no lugar de `resize` e foi consertada no
mesmo dia.

**O Léo deixa de ser três pessoas.** O cliente desempatou: *"paladino tank para
segurar os danos e chamar atenção para si, ele é um guerreiro da luz"*. O
rótulo e a paleta já diziam paladino de luz, a ficha dizia lâmina negra e
Sombra, e os nomes por baixo eram de bardo fúnebre. Quem estava certo o tempo
todo era a ARTE — `leo_final` desenha placa branca e dourada com espada clara,
e a divergência estava declarada em `DIVERGENCIA_ACEITA` esperando decisão. A
ficha passou a seguir o desenho: `espada_longa`, elemento LUZ, assinatura
*Ronda do Juramento* com a mecânica intacta (cruz 1, poder 0,95, 10 MP, recarga
2). `Leo.tres` trocou `Bardo.tres` por `Tanque.tres` — leitura, não balanço:
`UnitFactory` ignora `class_data` desde a ADR-004. Continua errado, e anotado:
o adereço `mascara_de_osso`, que exige desenhar peça nova.

**Regressão minha, pega pela sessão par e revertida.** Restringi o
cisalhamento de `_passada` às colunas que pisam no chão, achando que era isso
que estragava o Bill de perfil. Não era, e o pé parou de abrir em quatro heróis
(`Bill/frente 1 px`, `Bill/costas 0 px`, `Lu/frente 1 px`, `Vicent/costas
1 px`). O comentário dentro da própria função avisava do recorte de faixa.
Revertido inteiro.

**A célula de perfil do Bill é arte ruim de origem.** O casaco vem esburacado e
a cabeça mordida dentro do PNG — o arquivo e a textura que sai do jogo são
idênticos. Nenhum piso de alfa recupera. Vai para o pedido de arte.

**Cinco classes reescritas pelas fontes (Lucca, Kobbin, Léo, Lu, MV).** Relato
da sessão par, que fez o trabalho. O Lucca passou a ter as dezesseis invocações
do Summoner de Tactics com os nomes da fonte, uma condição em dez delas e seis
de poder puro; a repartição exigiu `HABILIDADES_POR_ANEL`, porque pela regra da
sobra o anel 6 receberia doze de uma vez e a roda deixaria de ser roda — o
layout não mudou, `[0,5,6,6,6,5,4]` segue de pé. Três nomes eram invenção da
Square e viraram Duende, Perun e Aion (ADR-002 emendada). O Kobbin virou Orador
de Speechcraft: as quatro falas que na fonte mexem em Bravery e Faith caíram
inteiras aqui, porque Bravery e Faith são `atk` e `mat` com outro nome. O Léo
virou Paladino de XIV e trouxe **mecânica nova**: `TacticalSkill.provoca`,
`TacticalUnit.provocando` e `TacticsAI.PESO_PROVOCADO` — a IA escolhia alvo só
por dano esperado, o que fazia do muro justamente a pessoa que ninguém atacava.
A Lu virou Rogue de XIV **sem campo novo nenhum**, porque costas e emboscada já
eram regra do motor. A MV recebeu a lista Holy Sword inteira, física e de
alcance — a única do elenco que bate longe com ATQ, o que a separa do Reger e
do Lucca. Também consertados no caminho: a assinatura do Kobbin (martelo →
megafone, mesmo número), a da Lu (uma palavra), o `fx` de cura em golpes de
inimigo no Léo e na MV, e o menu de ação, que não tinha rolagem e não caberia
nas 23 linhas do Lucca.

**A MV deixa de ser bardo por baixo.** Mesmo empilhamento do Léo, em escala
menor: rótulo de Cavaleira Sagrada com "Nota Sustentada", elemento ECO e um
traço chamado "Cântico Firme". Aqui a arte não desempatou como desempatou no
Léo — `mv_final` desenha um florete e a ficha já dizia florete, então a arma
fica. O que cedeu foi a ficção: **Luz de Amparo**, elemento LUZ, e o traço
virou **Guarda Estendida** — só a etiqueta, porque "aliados colados nela sofrem
15% menos dano" já era bandeira de cavaleira com precisão. A constante continua
`CANTICO_FIRME`: ela é chave de código, e renomear chave por causa de etiqueta
é trocar o número da casa para combinar com a cor da porta. `MV.tres` trocou
`Invocador.tres` por `Guerreiro.tres` e o elemento por Luz. Nenhum número mudou
em nenhum dos dois.

**O Léo termina de virar Paladino.** Pedido do cliente: *"vamos mudar o Leo
para o Paladino"*. A batalha já era de paladino; sobravam três resíduos, e os
três saíram. **O adereço** — `mascara_de_osso` virou `aro_de_juramento`, peça
nova desenhada nas duas escalas do gerador: cabelo à mostra (a folha dele
desenha a cabeça descoberta, então elmo seria mentira), aro de ouro escuro e
uma cruz de pé, que é o que o separa do diadema do Tico. A primeira versão
desenhava uma camada de cabelo por cima e cobria os olhos de frente, e o aro
no ouro da paleta sumia no cabelo loiro; a folha nova `tools/FolhaAdereco.tscn`
pegou os dois. **Os nomes-base da roda** em `NodeCatalog` ainda eram de bardo
fúnebre, todos SOMBRA, por baixo das cinco habilidades de paladino que o jogo
mostra; agora dizem o mesmo que a roda, com os números da base intactos.
**O caminho de batalha antigo** (`SkillDatabase`) tinha Canção de Coragem e
Sinfonia do Caos na cor "preto", que ali é Trevas; viraram Juramento de Coragem
e Veredito da Luz, cor "branco", alvo e efeito como estavam.

**A Niwa vira samurai.** Decisão do cliente, com três respostas. Ela era uma
maga de gelo debaixo do rótulo Samurai — cajado torto, capuz de pele, elemento
gelo, assinatura mágica — com a ficha medida dando ATQ 44 e MAT 23. Quem
desempatou foi a arte: `niwa_final` desenha katana e tranças. **Katana** entrou
como peça nova (nome e desenho), porque `espada_longa`, o rótulo mais próximo,
virou a arma do Léo no mesmo dia; `ARMA_DESENHADA` passou a dizer katana e a
divergência dela saiu da lista. **Tranças** entraram como adereço novo — e o
capuz de pele FICOU, porque um morador de vila ainda o usa; a primeira rodada do
script mandava apagá-lo e parou antes de gravar. **A paleta "gelo" não existia**
em `SpriteFactory.PALETAS`: a Niwa caía calada na "aco", vermelha; agora é
"ferro". **A assinatura** virou *Vento Cortante*, física, com o mesmo poder 1,10
e o mesmo alcance, área, custo e recarga — e por sair do ATQ 44 em vez do MAT 23
ela bate quase o dobro em dano bruto, o que fica anotado para a medição de
balanço. `Niwa.tres` trocou Tanque por Guerreiro.

**O traço "Gelo Eterno" não fazia nada desde a ADR-015** (ninguém tem
resistência, e ele só agia sobre resistência). O cliente aprovou o substituto
**Corte Seguinte** — ao derrubar um inimigo, as recargas dela andam um turno —,
em construção pela sessão das classes, com teste por reversão e medido junto da
passiva Zanshin, que gasta a mesma moeda.

**Um teste que punia conserto.** `_teste_etiqueta_da_arma` exigia pelo menos 7
divergências declaradas entre arte e ficha. O Léo desceu a lista de 8 para 7 e
passou raspando; a Niwa a levaria a 6. As outras duas checagens já cobram que
toda divergência esteja declarada e que nenhuma declaração sobre; o piso só
reprovava quem resolvia divergência. Saiu, e no lugar entrou a checagem de
declaração órfã.

**Reger e Ronin** refeitos pela sessão das classes: Reger como White Mage de XIV
(o kit antigo tinha os nomes certos e os números de um ladino — "Cure" curava a
uma casa), aprovado pelo cliente; Ronin como Lancer/Dragoon de XIV, com alcance
de haste e o Salto como golpe à distância que não move ninguém. A camada de
dados do Reger (adagas, Sombra, traço Sombra Fiel) ainda espera decisão.

**`CONFERIR_MUDANCAS.bat`** (novo, na raiz): um menu para conferir o que mudou
em 11 e 12/09 — suítes, o Bill visível, a direção do Vicent e do Lucca, as
pernas, as peças novas do Léo e da Niwa, a ficha em números, um roteiro de jogo
e a simulação.

**Heróis virando ao contrário no fim do turno: o defeito era por CÉLULA.**
Relato do cliente: "o Reger e qualquer outro que esteja assim". A tabela da
manhã espelhava folhas inteiras. A auditoria das cinco células de lado dos
dezesseis, lidas no arquivo cru pelo corpo (andar e direção da arma), e não
pelo rosto, mostrou que várias folhas desenham cada pose para um lado: Kobbin e
Niwa têm parado e dano olhando para a esquerda e andar, guarda e ataque para a
direita. `PERFIL_INVERTIDO` virou tabela de colunas: Vicent com a folha
inteira, Reger `[2, 3]`, Kobbin `[2, 6]`, Niwa `[2, 6]`. A relação "fora da
tabela o jogo desenha o espelho do arquivo, dentro desenha o arquivo" foi MEDIDA
por silhueta nos dezesseis (IoU 0,99–1,00).

**Um erro meu, desfeito no mesmo dia: o Lucca.** Ele entrou na tabela de manhã
por uma leitura do rosto, que é estilizado e enganou três leituras seguidas. A
leitura da caminhada mostrou que, com ele na tabela, o Lucca mandado olhar para
a esquerda caminhava para a direita. O arquivo dele já seguia a convenção; saiu
da tabela. Regra de leitura desde então: **para saber para onde um boneco olha,
olhe a célula de andar, não o rosto.**

**Pernas que não se mexiam em campo: o render, não o desenho.** A batalha
renderiza rebaixada (540 de altura) e o sprite passa por mipmap: a passada
derivada abre uns 2 px na textura e isso cai abaixo de um pixel de tela. De
frente e de costas some, e em quem veste túnica não há perna para ver.
`UnitSprite3D` ganhou movimento de CORPO a cada passo — dois quiques por casa,
um por pé, e um balanço de peso perpendicular à direção do passo —, que
sobrevive à resolução baixa. Não mexe em pose, desenho nem teste.

**Corte Seguinte** (Niwa) entrou pela sessão das classes, verificado por
reversão. Consequências do código: conta também a recarga do golpe que derrubou;
é por abate e não por ação; veneno que mata no turno do inimigo não conta. Com a
passiva Zanshin, Neve, Lua e Flor pode voltar em 2 turnos depois de dois abates.

**Thauan e Tico** refeitos pela sessão das classes. Thauan (Bardo): a canção
Peã da Guardiã limpa as condições ruins do aliado, ligada a
`limpar_condicoes`, que existia sem chamador — aprovado pelo cliente. Tico
(Monge): cinco golpes de corpo a corpo; o Mantra, que curava, virou Postura da
Terra, de apoio sem cura. Nenhuma das canções nem a postura é `tipo: "cura"`:
usam `tipo: "mp"`, que aplica condição a aliado sem curar vida. Limitação
conhecida: a IA não usa habilidade de aliado com alcance em batalha automática.

**Achado da cura, ainda aberto.** A regra "só o Reger cura com força cheia" era
cobrada só nas rodas, e as assinaturas passavam por fora: a do Tico curava 1,35
a quatro casas, a da MV 1,00. O cliente decidiu que **só o Reger terá magia de
cura**; o alcance da frase para o resto do elenco, e o teste que cobre as
assinaturas, esperam essa confirmação.

Suítes ao fim do dia: **1269 passaram, 0 falharam** (370 + 401 + 45 + 416 + 37).

---

## 11/09/2026

**Reorganização da documentação.** `docs/` deu lugar à estrutura numerada
`00-Coordenacao` a `99-Templates`. O RPG Maker saiu do projeto por decisão do
cliente: `GDD_Projeto_RPG.md` e `Sistemas_Detalhados_e_Conteudo.md` foram
removidos (recuperáveis no histórico), com a parte narrativa resgatada. Oito
comentários em `.gd` que apontavam para `docs/...` foram atualizados — **só
comentário, nenhuma linha de lógica**. As contradições entre decisão fechada e
código foram **registradas como Pendências A a F, não resolvidas**.

No mesmo lote entrou o trabalho do Codex em arte (resolução 2x, poses de
evento), elenco (`Hanz` virou Thauan, `Mirin` virou Tico) e progressão.

Ao rodar as 5 suítes para conferir a reorganização: **1213 passaram, 5
falharam** — e as falhas revelaram que o kit do Bill usa ~40 nomes do Sage de
Final Fantasy XIV (Pendência G) e que a ficha do Ronin diverge do desenho
(Pendência H). Nada foi corrigido: as duas foram registradas.

**Consertos das pendências, mesma data.** A câmera parou de girar em todas as
cenas (ADR-011); a troca em campo deixou de custar o turno e ganhou uma janela
explícita de uma troca por rodada; as 16 fichas `.tres` passaram a dizer a
especialidade da tabela; Ronin, Lu e Kobbin destrocaram as armas e o megafone
virou arma de verdade; `Bradesco.tres` virou `Bradesko.tres`. E a busca por nome
de habilidade, que não enxergava a camada de identidade, foi de 69 para 222
nomes conhecidos. **1218 testes passam, 3 falham** — as 3 são do kit do Bill,
que ficou com o Codex.

**As pernas passaram a andar.** O cliente relatou pela terceira vez que os
personagens nao mexem as pernas em batalha, e desta vez a causa foi medida: a
derivada de caminhada que socorre as vistas de frente e de costas — onde a folha
so tem uma celula — deslocava a banda das pernas em BLOCO e so na vertical. Isso
da quatro imagens byte a byte distintas (e o teste que cobrava isso ficava
verde) e na tela le como o corpo subindo e descendo. Agora o deslocamento e
linha a linha, com abertura horizontal e curva quadratica da cintura ao pe, e a
sombra de contato fica parada no chao. Teste novo cobra a ABERTURA no tornozelo.

**Os elementos sairam do jogo.** Ninguem tem mais resistencia elemental — nem
heroi nem monstro. Sairam `Elements.POR_BUILD`, `POR_FAMILIA` e as duas linhas
de `UnitFactory` que as serviam. A maquina continua de pe e testada, sem ser
alimentada por ninguem: a unica excecao que o cliente manteve sao as invocacoes
do Lucca, e e por isso que `resistencias`, `resistencia_a()` e o caminho de dano
elemental nao foram apagados (ADR-015). Medido: 93,3% para 85,0% de vitoria do
grupo, duracao igual.

**O corpo passou a ser da pessoa.** A curva de atributos, a mobilidade, o
alcance e a paleta saiam da BUILD que o jogador pendurava em cada heroi; agora
saem de `Identidades.PERFIL`, um perfil por pessoa derivado da especialidade da
tabela dos dezesseis. A tela de trocar build saiu junto — tela que promete
decidir a curva e nao decide nada e pior que tela nenhuma. Encerra a Pendencia B
(ADR-013). O cliente corrigiu o perfil do Bill no meio: o Sage e classe magica e
as laminas dele disparam, entao ele virou conjurador de alcance 2 (ADR-014).

Medido por reversao para nao ser rebalanceamento as cegas: com o perfil ligado,
a simulacao de 120 batalhas foi de 95,8% para 93,3% de vitoria e de 34,9 para
35,2 turnos. O salto grande do dia — de 10% para 96% — veio do trabalho de
identidade e da saida dos elementos, e nao daqui.

- Salva revisoes finais dos checklists do projeto (`945b8048`)
- Sincroniza checklists transversais adicionados durante o envio (`b4c11774`)
- Inclui checklists adicionais da documentacao do projeto (`04dbda82`)
- Salva projeto Godot completo: sprites, grids e documentacao (`11e829be`)

## 04/09/2026

- A costa deixa de ser uma escada, e o mar ganha tres aguas (`1e726528`)
- O sexto lugar: "de proposito" passa a ser uma linha escrita, e nao uma ausencia (`e8503ae2`)
- A busca por nome deixa de ter uma lista escrita a mao pela metade (`cc81be1a`)
- A linha de tres, fotografada: a unica forma nova do bestiario sai limpa (`c856e60e`)
- A captura da mira passa a fotografar o PIOR caso, e nao o primeiro (`ebdeb5a4`)
- Duas silhuetas que eu tinha escrito sem nunca ter visto (`83c2a022`)
- A mira de area vira contorno, e a acao passa a ter dono na tela (`c67c889e`)
- A ilha ganha luz de dia, uma lente que chega perto, e nuvens que passam (`c368f7de`)
- O bestiario passa de vinte e sete para sessenta, e seis lobos deixam de ser um so (`f99da3f6`)

## 03/09/2026

- A copa fecha, a espuma quebra, e o gerador passa a conferir a propria ilha (`1ff7e536`)
- A falesia sai da altura, e a mata deixa de pisar em terra batida (`ef691e9f`)
- A praia, a mata e o marco: a ilha para de ser uma toalha verde (`47fd9ec5`)
- A caminhada provada em imagem, e o quadro do corpo no ar (`bd3724d6`)
- O mundo deixa de ser uma lista e vira uma ilha (`3bf98892`)
- As pernas andam de frente, e a fresta que ninguem via ha meses (`189eac64`)
- Vinte moradores para vinte esquinas, e o telhado entra no quadro (`63e45f8a`)
- A segunda leva de moradores, e a bengala que ja existia no arsenal (`28294a49`)
- Os moradores deixam de ser herois repintados (`664afa9d`)
- Dez moradores para a vila, e o gerador aprende a nao ter arma (`f3691f29`)
- O poste, o banco e a floreira, que e o que diz que ali passa gente (`3b25e28e`)
- Tira do repositorio a sonda que nao era para ter entrado (`c02b6b10`)
- A rua com fachada, e o predio que deixou de ser caixa (`8c5ba5fe`)
- A rua escura e a casa clara, que era o contrario (`ae1a89d4`)

## 02/09/2026

- O pedido de arte para de pedir o que ja foi resolvido (`7811a42c`)
- A queda vem emprestada de quem nao esta no elenco, e so troca de cor (`a8b36f45`)
- As cinco quedas ficam do tamanho da que o cliente apontou (`22645eb9`)
- O corpo caido e horizontal, e foi so pondo lado a lado que isso apareceu (`50af73c8`)
- A queda sai das costas, e a magia sai do rastro que sobrava (`9a9b85c5`)
- O pedido das sete linhas que faltam, medido e nao chutado (`a61a70d6`)
- O Niwa conjurava parado e atacava conjurando (`26c5f45e`)
- Desfaz a queda girada e devolve ao Kobbin o clarao que ele tinha (`1ae09a21`)
- Os quatro que faltavam caem, girando o proprio quadro de dano (`68a2b201`)
- Todo mundo apanha desenhado, e doze caem desenhados (`c66a3e81`)
- A etiqueta da arma vira dado, porque comentario ninguem confere (`0c2a0cc2`)
- Cinco corpos novos, e as duas poses que ninguem tinha (`b6ede057`)

## 01/09/2026

- A praca com casas de verdade, e a roda que coube em cinco (`e120ef23`)

## 31/08/2026

- O atalho que abre a praca sem passar por vinte telas (`3a19db8b`)
- O boneco preso ao chao, e a praca onde alguem fala (`f641dff5`)
- A porta de entrada de quem chega de fora (`610f3a1d`)
- Tres defeitos que so existiam no meio do movimento (`fc8be8d4`)
- Consolidacao numa sessao so, e o estado escrito onde se le (`0398408d`)
- A gramatica de remate, e o ladino que ceifava com pose de mago (`ab46006e`)
- A tecla M para o mapa, que o botao tinha esquecido (`15ba9881`)
- A prova de layout aprovava telas VAZIAS (`5ec10a3d`)
- Seis remates que acendiam a mesma figura na mesma cor (`69545db1`)
- A regra de commit que faltava: add com caminho nomeado (`9b19af74`)
- 5.3 aplicado: o acampamento chega ao mapa, e o mapa escolhe o campo (`d1931f60`)

## 30/08/2026

- 5.3: o botao do mapa, e o teste que acha tela orfa sozinho (`ae7d4abd`)
- Tira a sonda _arv.gd, que entrou por engano (`3ae5bbe0`)
- 5.2: a arvore pessoal chega na ficha (`9a41aa6a`)
- As dezesseis arvores, e o que estava no menu sem nunca acontecer (`830c14b5`)
- `mundo` ao lado de `_mundo`, e o que a prova de layout nao promete (`4a555b21`)
- O mapa da tela nao tinha os nomes das regioes (`79add8e6`)
- A tela do mapa-mundi (`dad02b85`)

## 26/08/2026

- O mundo: vinte campos, doze regioes e quatro meios de travessia (`c2d5b562`)

## 25/08/2026

- O medidor lia o campo errado, e a roster mudava a resposta (`eef1f7ed`)
- Medir se as poses aparecem, em vez de afirmar que aparecem (`d5dcb308`)
- Limpeza: 60 MB de arquivo que ninguem lia (`c908da79`)
- Testes que testam: duas tautologias, e uma mina no cortador (`f6d82a30`)
- Recuo por vista: ninguem gira para a camera ao apanhar (`4db7c1e5`)
- Arte a 2x, poses de evento, e o restante da arvore pendente (`cd1e78ea`)

## 22/08/2026

- Fix conference mode condition formatting (`e61d2c1f`)
- Save latest Godot script changes (`302c4e61`)
- Initial project upload (`7c56a260`)
