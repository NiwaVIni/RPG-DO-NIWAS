@echo off
chcp 65001 >nul
setlocal enabledelayedexpansion
title Cronicas de Aurethis - testar
cd /d "%~dp0.."

rem ---------------------------------------------------------------------------
rem  O UNICO .bat do projeto (pedido do cliente, 24/09/2026).
rem
rem  Os doze .bat antigos foram apagados. Este fica sempre apontando para os
rem  ajustes MAIS RECENTES, e e atualizado a cada rodada.
rem
rem  Sem acento neste arquivo: cmd com chcp 65001 nao e confiavel com acento em
rem  `echo` nem em argumento.
rem ---------------------------------------------------------------------------

set "GODOT=godot"
where godot >nul 2>&1 || set "GODOT=%LOCALAPPDATA%\Microsoft\WinGet\Links\godot.exe"

:MENU
cls
echo.
echo   ================================================================
echo    CRONICAS DE AURETHIS - testar os ajustes
echo   ================================================================
echo.
echo    JOGAR
echo    [1]  Abrir o jogo, e mais nada
echo.
echo    OS AJUSTES QUE VOCE PEDIU
echo    [2]  Camera: nao se mexe mais sozinha
echo    [3]  Pernas: o pe nao desliza, e segurar a seta corre
echo    [4]  Ficha da batalha sem ATQ, DEF, MOV e ALC
echo    [5]  Tela de vitoria: so fecha quando VOCE mandar
echo    [6]  Bill nao cura mais, e o Lucca tem as invocacoes
echo    [7]  Preparacao: a lista sai na ordem da vez, pela Presteza
echo    [8]  Item de cura: cura menos que a magia, e so do lado
echo    [15] As quatro invocacoes de apoio do Lucca
echo.
echo    O MUNDO
echo    [9]  Mapa-mundi andado, sem clique
echo    [10] Masmorra explorada: baus, patrulha e sala de chefe
echo    [11] Cidade densa
echo    [12] As 16 cidades, para escolher nivel e loja
echo    [16] Interiores: as 38 salas no padrao da sua foto
echo.
echo    O QUE MUDOU NAS RODADAS DE 02 A 08/10
echo    [17] Desgaste: a anima nao volta cheia entre as lutas
echo    [18] Mapa-mundi: as pernas andam, e indo para a esquerda ele APARECE
echo    [19] Interiores: sombra sob os pes, e chao de pedra corrida
echo    [20] Bau de equipamento: a linha de comandos nao fica mais cortada
echo    [21] Tela de titulo: a arte do cliente, e o menu que nao mente
echo    [22] Masmorras: o bicho certo para o trecho, escolta inclusive
echo    [23] Interiores: a sala diz o OFICIO, e nao so tem a peca
echo.
echo    O QUE MUDOU NA RODADA DE 29/10
echo    [24] Opcoes, pausa e saida: teclas, volume e resolucao
echo.
echo    CONFERENCIA
echo    [13] As oito suites de teste                      (~15 min)
echo    [14] Medida da caminhada: todos andando a 60 fps   (~2 min)
echo.
echo    [0]  Sair
echo.
set "OP="
set /p "OP=   Escolha: "

if "%OP%"=="1" goto JOGAR
if "%OP%"=="2" goto CAMERA
if "%OP%"=="3" goto PERNAS
if "%OP%"=="4" goto FICHA
if "%OP%"=="5" goto VITORIA
if "%OP%"=="6" goto BILL
if "%OP%"=="7" goto PREPARACAO
if "%OP%"=="8" goto CURA
if "%OP%"=="9" goto MUNDO
if "%OP%"=="10" goto MASMORRA
if "%OP%"=="11" goto CIDADE
if "%OP%"=="12" goto CIDADES_FOTO
if "%OP%"=="13" goto SUITES
if "%OP%"=="14" goto MEDIDA
if "%OP%"=="21" goto TITULO
if "%OP%"=="22" goto MASMORRAS
if "%OP%"=="23" goto OFICIOS
if "%OP%"=="15" goto APOIO
if "%OP%"=="16" goto INTERIORES
if "%OP%"=="17" goto DESGASTE
if "%OP%"=="18" goto PERNA_MUNDO
if "%OP%"=="19" goto SOMBRA
if "%OP%"=="20" goto BAU
if "%OP%"=="24" goto OPCOES
if "%OP%"=="0" exit /b 0
goto MENU

rem ---------------------------------------------------------------------------
:JOGAR
"%GODOT%" --path .
goto MENU

rem ---------------------------------------------------------------------------
:CAMERA
cls
echo.
echo   CAMERA (ajuste de 24/09). Voce joga uma batalha.
echo.
echo   O QUE CONFERIR
echo   - PARE de mexer por um minuto: a camera tem de ficar EXATAMENTE onde
echo     voce deixou. Antes, com seis segundos parado, ela saia passeando
echo     sozinha - trocava o que olhava, subia, descia e se afastava;
echo   - ela nao gira em situacao nenhuma;
echo   - Shift+setas deslizam a vista, a roda do mouse aproxima e afasta,
echo     C centraliza em quem esta na vez;
echo   - afaste a roda ate o fim: o campo inteiro aparece e a lente NAO
echo     recua para tras das ruinas. Antes ela ia parar atras da pedra.
echo.
pause
"%GODOT%" --path .
goto MENU

rem ---------------------------------------------------------------------------
:PERNAS
cls
echo.
echo   CAMINHADA E CORRIDA. Voce anda numa cidade.
echo.
echo   O QUE CONFERIR
echo   - o pe NAO desliza: a passada casa com a distancia andada;
echo   - as pernas se mexem de verdade, com oito desenhos por volta;
echo   - SEGURE a seta: depois de uma casa o grupo passa a CORRER, com
echo     ciclo proprio - nao e a caminhada acelerada;
echo   - solte: tem um quadro de freio antes de parar.
echo.
echo   Onze herois ja usam a corrida desenhada pelo Codex. Niwa, Lucca,
echo   Leo, Ronin e MV ainda nao: o desenho que chegou nao era o mesmo
echo   personagem da caminhada, e o pedido de correcao ja foi escrito.
echo.
pause
"%GODOT%" --path . -- --demo-tela vila --demo-vila ravena_praca
goto MENU

rem ---------------------------------------------------------------------------
:FICHA
cls
echo.
echo   A FICHA DA BATALHA, no rodape a esquerda.
echo.
echo   O QUE CONFERIR
echo   - ficaram: retrato, nome, nivel, classe, EXP, HP e Anima;
echo   - sumiram: ATQ, DEF, MOV e ALC, como voce pediu.
echo.
pause
"%GODOT%" --path .
goto MENU

rem ---------------------------------------------------------------------------
:VITORIA
cls
echo.
echo   TELA DE VITORIA. A maquina joga a batalha inteira; voce so assiste
echo   ate o fim.
echo.
echo   O QUE CONFERIR
echo   - quando o campo fica limpo, a faixa de VITORIA aparece com a EXP e
echo     o espolio e FICA NA TELA. Ela nao sai sozinha;
echo   - ela so fecha quando voce apertar Enter ou clicar, e a propria
echo     tela diz isso;
echo   - cada heroi comemora do SEU jeito: o Niwa vira de costas e
echo     embainha, o Leo crava a espada, o Lucca deixa o livro escapar e
echo     corre atras, o Reger reza, o Tico da dois socos no ar. Sao
echo     dezesseis coreografias, montadas com os desenhos que cada um ja
echo     tem - pose nova e desenho, e desenho e pedido ao Codex.
echo.
pause
"%GODOT%" --path . -- --demo-auto
goto MENU

rem ---------------------------------------------------------------------------
:BILL
cls
echo.
echo   BILL E LUCCA (as regressoes que voce achou). Voce joga.
echo.
echo   O QUE CONFERIR
echo   - BILL: nenhuma habilidade dele cura. Ele da GUARDA, e a vida do
echo     aliado nao sobe. A cura vinha de um item de kit que entrava por
echo     fora da regra e escapava do teste;
echo   - REGER: continua o unico que cura de verdade;
echo   - LUCCA: abra o menu dele. Tem de ter as invocacoes mais o Atacar,
echo     e nada alem disso. Ele chega com o Duende desde o comeco.
echo.
pause
"%GODOT%" --path . -- --grupo Bill,Reger,Lucca,Niwa
goto MENU

rem ---------------------------------------------------------------------------
:PREPARACAO
cls
echo.
echo   A TELA DE PREPARACAO, antes da luta (o "escolher quem comeca").
echo.
echo   O QUE CONFERIR
echo   - a lista NAO sai mais em ordem alfabetica: sai na ordem da VEZ;
echo   - cada linha mostra a posicao (1o, 2o...) e a PRESTEZA;
echo   - o cabecalho diz que a vez sai da Presteza;
echo   - andar com as setas NAO muda a ordem de ninguem. Antes parecia
echo     que mudava, e era so a tela prometendo o que nao existia.
echo.
pause
"%GODOT%" --path . -- --demo-tela preparacao
goto MENU

rem ---------------------------------------------------------------------------
:CURA
cls
echo.
echo   ITEM DE CURA (decisao sua de 23/09). Voce joga contra os
echo   Salteadores, que sao uma das familias que bebe frasco.
echo.
echo   O QUE CONFERIR
echo   - o frasco cura POUCO: no maximo 55%% do que a magia do Reger
echo     devolve naquele momento. A Erva caiu de 90 para 28;
echo   - o item so alcanca quem esta AO LADO; a magia do Reger cruza o
echo     campo. E a diferenca que mais se sente;
echo   - a provisao agora cura 25, e nao e mais gasta para viajar;
echo   - INIMIGO tambem bebe, e so abaixo de 35%% de vida. Golem, eco,
echo     wyrm e fungo nao usam item: nao tem mao nem boca para isso.
echo.
pause
"%GODOT%" --path . -- --grupo Reger,Bill,Niwa,Alan --familia "Salteadores da Enseada"
goto MENU

rem ---------------------------------------------------------------------------
:MUNDO
cls
echo.
echo   MAPA-MUNDI ANDADO. Acabou o clique nas linhas entre cidades.
echo.
echo   Setas / WASD / controle   andar     Enter   entrar no lugar
echo.
echo   O QUE CONFERIR
echo   - o boneco do heroi anda pela pintura do mapa;
echo   - cidade e masmorra sao pontos: chegue perto e confirme;
echo   - a barca e o salvo-conduto continuam mandando aonde da para ir;
echo   - a provisao NAO e mais gasta para viajar.
echo.
pause
"%GODOT%" --path . -- --demo-tela mundo --mundo-livre
goto MENU

rem ---------------------------------------------------------------------------
:MASMORRA
cls
echo.
echo   Setas / WASD andar   Enter lutar ou abrir bau   Esc sair
echo.
echo   O QUE CONFERIR
echo   - salas, corredores, bifurcacoes e a sala do chefe no fundo;
echo   - uns bichos guardam parados, outros patrulham uma rota;
echo   - encostar OU apertar Enter de frente comeca a batalha NO PROPRIO
echo     mapa; vencida, o grupo volta para a mesma casa e o bicho some;
echo   - os 4 baus abrem com Enter e ficam abertos;
echo   - nenhum bicho nasce perto da entrada.
echo.
echo    [1] Santuario das Raizes      [2] Observatorio das Mares
echo    [3] Necropole das Areias      [4] Forja sob a Geleira
echo    [5] Cidadela do Coracao de Cinza
echo.
set "MA="
set /p "MA=   Qual? "
if "%MA%"=="1" set "LUGAR=santuario_raizes"
if "%MA%"=="2" set "LUGAR=observatorio_mares"
if "%MA%"=="3" set "LUGAR=necropole_areias"
if "%MA%"=="4" set "LUGAR=forja_geleira"
if "%MA%"=="5" set "LUGAR=cidadela_cinza"
if not defined LUGAR goto MENU
"%GODOT%" --path . -- --demo-tela vila --demo-vila %LUGAR%
set "LUGAR="
goto MENU

rem ---------------------------------------------------------------------------
:CIDADE
cls
echo.
echo   CIDADE DENSA, no padrao de Arc the Lad III.
echo.
echo   O QUE CONFERIR
echo   - rua estreita, do tamanho de uma casa, e becos entre elas;
echo   - casas coladas, com telhado em duas alturas;
echo   - praca no meio, e barril, caixa, banca e lampiao pela rua;
echo   - o jeito da cidade continua o mesmo: futurista com medieval.
echo.
echo    [1] Pomar Alto   [2] Ravena   [3] Porto Aurora   [4] Oasis de Tamara
echo.
set "CI="
set /p "CI=   Qual? "
if "%CI%"=="1" set "VI=pomar_alto"
if "%CI%"=="2" set "VI=ravena_praca"
if "%CI%"=="3" set "VI=porto_aurora"
if "%CI%"=="4" set "VI=oasis_tamara"
if not defined VI goto MENU
"%GODOT%" --path . -- --demo-tela vila --demo-vila %VI%
set "VI="
goto MENU

rem ---------------------------------------------------------------------------
:CIDADES_FOTO
cls
echo.
echo   As 16 cidades do mundo, todas na MESMA escala, para voce decidir o
echo   nivel de cada uma e quais terao loja.
echo.
echo   Escreva a sua decisao no LEIA-ME.txt da pasta, nas linhas
echo   "nivel: ____" e "loja: ____".
echo.
pause
if exist "capturas\cidades_do_mundo\TODAS.png" start "" "capturas\cidades_do_mundo\TODAS.png"
start "" "capturas\cidades_do_mundo"
goto MENU

rem ---------------------------------------------------------------------------
:INTERIORES
cls
echo.
echo   INTERIORES (02/10). As 38 salas refeitas contra a SUA foto de loja.
echo   A foto foi medida pixel a pixel ANTES de eu desenhar: a conta esta
echo   em 02-Conhecimento\Especificacao-Interiores.md.
echo.
echo   O QUE CONFERIR, entrando em qualquer casa, loja ou salao
echo   - o chao nao tem mais GRADE: e pedra corrida, sem quadriculado;
echo   - a sala e cinza, e a unica coisa colorida na tela e a gente;
echo   - quinze a vinte e tres coisas por sala, e nao seis; ha movel no
echo     PRIMEIRO PLANO, e uma peca passa da cabeca em cada comodo;
echo   - o salao de castelo perdeu o quadriculado tambem;
echo   - a lente esta mais perto e mais de cima, e nao se ve mais a borda
echo     do cenario nem o vazio atras dela.
echo.
echo   Abre primeiro a folha com as sete rodadas lado a lado, e depois o jogo.
echo.
pause
if exist "capturas\interiores_r5\folha_das_rodadas.png" start "" "capturas\interiores_r5\folha_das_rodadas.png"
"%GODOT%" --path .
goto MENU

rem ---------------------------------------------------------------------------
:DESGASTE
cls
echo.
echo   DESGASTE (decisao sua de 02/10, nivel MEDIO). Voce joga uma masmorra.
echo.
echo   O QUE CONFERIR
echo   - entre numa masmorra, lute DUAS vezes seguidas sem sair, e repare que a
echo     anima e a vida gastas na primeira luta voltam so pela METADE na
echo     segunda. Antes todo mundo entrava cheio em toda luta;
echo   - vencer NAO enche mais a provisao: ela so se compra;
echo   - o acampamento, entre uma masmorra e outra, devolve tudo.
echo.
echo   DUAS COISAS QUE VOCE AINDA NAO DECIDIU, e que voce vai sentir aqui
echo   - a Lu e o Juka gastam 35 por cento do proprio pote de anima por luta,
echo     e o Reger gasta 5. Com o recurso atravessando a porta, eles secam
echo     muito antes dos outros. Nivelar os potes, cobrar proporcional ao
echo     pote, ou deixar assim de proposito, e decisao sua;
echo   - o jogo ABRE no acampamento, e o acampamento descansa. Entao sair do
echo     jogo e voltar cura tudo. Ou o acampamento deixa de ser a porta de
echo     entrada, ou descansar passa a custar alguma coisa.
echo.
pause
"%GODOT%" --path .
goto MENU

rem ---------------------------------------------------------------------------
:PERNA_MUNDO
cls
echo.
echo   MAPA-MUNDI: A PERNA ANDA (conserto de 03/10). Voce anda pela pintura.
echo.
echo   Era isto que voce relatou: "o boneco desliza com a perna parada". O
echo   mapa segurava o quadro de PARADO o trajeto inteiro. Os desenhos de
echo   andar sempre estiveram no disco - nove de cada dez nunca apareceram.
echo.
echo   O QUE CONFERIR
echo   - ande um trecho da trilha e repare que as pernas se ALTERNAM;
echo   - solte a tecla: ele fica de pe, e nao parado com a perna aberta;
echo   - ande para a ESQUERDA: ele aparece virado para la. Antes o boneco
echo     sumia e so a sombra dele andava pelo mapa;
echo   - encoste de leve na direcao: o desenho avanca devagar, sem piscar.
echo.
pause
"%GODOT%" --path . -- --demo-tela mundo --mundo-livre
goto MENU

rem ---------------------------------------------------------------------------
:SOMBRA
cls
echo.
echo   SOMBRA DE CONTATO E CHAO DE PEDRA (03/10). Voce anda numa vila.
echo.
echo   A sombra existia no codigo desde sempre e nunca apareceu na tela: ela
echo   estava exatamente na mesma altura do chao, e o chao ganhava.
echo.
echo   O QUE CONFERIR
echo   - entre em qualquer casa, loja ou salao e repare em duas coisas: ha uma
echo     mancha escura no chao sob os pes de cada pessoa, que antes nao
echo     existia, e o chao nao tem mais quadriculado - e pedra corrida, com
echo     coisa encostada em todas as paredes e movel no primeiro plano;
echo   - a mancha NAO sobe junto com o corpo num degrau: ela fica no chao e
echo     diminui, que e o sinal de que o pe saiu do chao.
echo.
pause
"%GODOT%" --path . -- --demo-tela vila --demo-vila ravena_praca
goto MENU

rem ---------------------------------------------------------------------------
:BAU
cls
echo.
echo   BAU DE EQUIPAMENTO (03/10). Abra o bau pelo acampamento.
echo.
echo   O QUE CONFERIR
echo   - a linha de comandos la embaixo ("setas escolher / Enter equipar /
echo     Esc voltar") aparece INTEIRA. Antes ela ficava cortada pela borda de
echo     baixo da tela, e voce nao tinha como saber que dava para trocar de
echo     lugar com as setas;
echo   - equipe uma armadura e troque de lugar varias vezes: nada trava.
echo.
pause
"%GODOT%" --path .
goto MENU

rem ---------------------------------------------------------------------------
:OPCOES
cls
echo.
echo   OPCOES, PAUSA E SAIDA (29/10). Tres coisas que o jogo nao tinha.
echo.
echo   ANTES DESTA RODADA, medido: o jogo so tinha UM lugar que o fechava (a
echo   opcao Sair do titulo), nenhum ajuste de volume, nenhuma tela cheia, e
echo   nenhuma forma de sair de uma batalha comecada. Esc em combate cancelava
echo   a selecao e mais nada.
echo.
echo   O QUE CONFERIR, na ordem
echo   - no TITULO entrou "OPCOES", entre "NOVO JOGO" e "SAIR". Abra;
echo   - VIDEO: as setas para o lado trocam a resolucao, e "Tela cheia" alterna
echo     com Enter. A escolha fica gravada: feche o jogo e abra de novo;
echo   - SOM: tres barras, Geral, Musica e Efeitos. A de Musica diz "sem musica
echo     ainda" porque nao ha musica ainda - os canais existem e esperam voce;
echo   - CONTROLES: escolha uma linha, aperte Enter, e aperte a tecla nova. Ela
echo     vale na hora, em TODA tela. Esc desiste da troca;
echo   - tente por em "Cima" a unica tecla que sobrou em "Voltar": ele RECUSA e
echo     diz por que, em vez de deixar voce sem como voltar;
echo   - "Restaurar o padrao" devolve tudo, inclusive as teclas;
echo   - no jogo, aperte F10 (ou Start no controle): abre a PAUSA, e o mundo
echo     para de verdade. Continuar, Opcoes, Voltar ao titulo, Sair do jogo;
echo   - dentro de uma batalha, Esc sem nada selecionado tambem abre a pausa;
echo   - "Voltar ao titulo" e "Sair do jogo" GRAVAM a partida antes de sair.
echo.
echo   O QUE AINDA NAO E VERDADE
echo   - nao ha som para ouvir: so os canais e o volume;
echo   - o controle foi escrito e NAO foi medido - nao ha controle na maquina
echo     onde isto foi feito. Se o seu nao responder, e defeito e eu quero saber;
echo   - o manche analogico nao esta mapeado de proposito. O direcional, sim.
echo.
pause
"%GODOT%" --path .
goto MENU

rem ---------------------------------------------------------------------------
:TITULO
cls
echo.
echo   TELA DE TITULO (06/10). E a PRIMEIRA tela: o jogo abre nela.
echo.
echo   O QUE CONFERIR
echo   - a arte que voce mandou esta la, e o nome do jogo e o subtitulo
echo     "O Santuario do Luar" sao os PINTADOS na arte;
echo   - o menu do canto de baixo NAO e o pintado na maquete. O pintado foi
echo     apagado e um menu de verdade entrou no mesmo lugar, com a mesma cara;
echo   - SEM partida salva: aparecem so "NOVO JOGO" e "SAIR". CONTINUAR nao
echo     aparece, nem apagado. A maquete mostrava CONTINUAR sempre - e essa e
echo     a mentira que a gente tirou da tela na rodada passada;
echo   - COM partida salva: "CONTINUAR" entra na frente e ja vem escolhido;
echo   - "OPCOES" ENTROU em 29/10, entre NOVO JOGO e SAIR: a tela de opcoes
echo     passou a existir, e so por isso o botao entrou. Ver o item [24].
echo.
pause
"%GODOT%" --path .
goto MENU

rem ---------------------------------------------------------------------------
:MASMORRAS
cls
echo.
echo   MASMORRAS: O BICHO CERTO PARA O TRECHO (07/10).
echo.
echo   O QUE CONFERIR
echo   - entre numa masmorra adiantada e repare em QUEM vem junto. Antes, 26
echo     dos 30 encontros tinham bicho de comeco de jogo no lugar errado - e o
echo     pior era um chefe do trecho IV escoltado por bicho de NIVEL 3;
echo   - a conta velha dizia 15 porque so olhava o LIDER do grupo. Quem luta e
echo     o grupo inteiro, ate quatro. Hoje a medida da ZERO fora da faixa;
echo   - 23 especies de bicho NOVAS entraram, niveis 12 a 24. Elas moram nos
echo     trechos adiantados, entao e la que aparecem.
echo.
pause
"%GODOT%" --path .
goto MENU

rem ---------------------------------------------------------------------------
:OFICIOS
cls
echo.
echo   INTERIORES: A SALA DIZ O OFICIO (07 e 08/10).
echo.
echo   O QUE CONFERIR, e esta e a parte que teste nenhum pega
echo   - entre em casas de vilas diferentes e pergunte: DA PARA DIZER o que se
echo     faz aqui? Antes nao dava - seis pecas apareciam nas 38 salas e uma so
echo     tinha objeto proprio;
echo   - agora cada sala tem uma peca de oficio (13 distintas, no maximo 4
echo     salas por peca): tear, bigorna, alambique, forno, mo, tina, sino...
echo.
echo   DUAS SALAS SAO DIFERENTES DE PROPOSITO, e nao e descuido
echo   - em "terracos_cinza_casa_peneira" e "pinho_branco_casa_resina" a peca
echo     esta no CENTRO da sala, e nas outras 36 esta na parede. Sao os dois
echo     testes: a pergunta aberta e se vale mudar as outras 26;
echo   - compare as duas com qualquer outra e diga qual le melhor. O achado foi
echo     que o que faz a sala falar nao e a posicao - e ter uma mancha CLARA.
echo.
pause
"%GODOT%" --path .
goto MENU

rem ---------------------------------------------------------------------------
:SUITES
cls
echo.
echo   As sete suites. Cada uma termina com "N passou, M falhou".
echo   NAO olhe so a coluna das falhas. Em 02/10/2026 a CenariosTests imprimiu
echo   505 passou, ZERO falhou - e estava QUEBRADA: um arquivo nao compilava e
echo   levou 26 cobrancas junto, inclusive quatro que estavam VERMELHAS. O verde
echo   ficou mais verde porque o codigo quebrou. Por isso cada suite agora vem
echo   comparada com a MARCA do ultimo fechamento, e grita quando o total CAI.
echo.
echo   A saida vai para ARQUIVO, e nao por cano. Motivo medido em 30/09/2026:
echo   a TacticsTests passa 496 com ZERO falhas e o motor morre DEPOIS, no
echo   desligamento (await de batalha pendurado quando a arvore sai). Com a
echo   saida canalizada a queda levava o buffer junto, e a suite aparecia em
echo   BRANCO no menu - parecendo sumida, estando verde. Por isso cada uma
echo   tambem vem CONTADA: conta o que chegou ao arquivo antes da queda.
echo.
rem POR QUE CADA SUITE TEM LIMITE DE TEMPO, medido em 30/10/2026 com uma sonda
rem descartavel: o `get_tree().quit()` de uma suite e a ULTIMA linha do _ready.
rem Erro de EXECUCAO no meio - nao cobranca vermelha, ERRO - aborta o _ready, o
rem quit() nunca roda, e a cena fica sentada com o laco principal girando vazio.
rem A sonda saiu com codigo 124, morta pelo limite, e o total NUNCA foi impresso.
rem
rem Sem limite isso pendura a corrida INTEIRA: oito chamadas em serie, e quem
rem clicou aqui espera para sempre sem uma linha dizendo por que. O total em
rem branco nao daria falso verde - o findstr nao acha nada -, mas tambem nao
rem daria nada: daria espera.
rem
rem A REGUA PARA DISTINGUIR, que vale fora daqui: tempo de CPU separa LENTO de
rem PARADO, e relogio de parede nao separa. Processo com 6 min de relogio e 5
rem min de CPU trabalha; com 6 min de relogio e 0,8 s de CPU esta parado. E ela
rem so vale lida por NOME no mesmo instante, e nunca por PID guardado de uma
rem consulta anterior: PID e reaproveitado, e em 30/10 uma leitura dessas pegou
rem um grep que havia herdado o numero de um Godot que ja tinha saido.
rem
rem A SUITE `Tests` SAIU EM 03/11/2026: ela cobrava 37 coisas da batalha antiga
rem e morta (stamina, combo, carga elemental), e o sistema inteiro foi removido
rem por decisao da cliente - 16 arquivos, 4.669 linhas. Medido antes de apagar:
rem aquela suite citava ZERO sistema vivo (Tactics, Opcoes, Controles,
rem Povoamento, Escalonamento, TacticalUnit, UnitFactory, todos em zero).
rem Sao SETE suites agora.
for %%S in (TacticsTests ProgressionTests BalancoTests CenariosTests InvocacoesTests AnimacoesTests OpcoesTests) do (
  echo   ---------------- %%S ----------------
  rem COM LIMITE DE TEMPO: ver a nota logo acima do laco.
  rem CIRCUNFLEXO ANTES DE BARRA VERTICAL NAO E ESCAPE DENTRO DE ASPAS.
  rem As duas linhas abaixo passam um -Command entre aspas ao PowerShell. As
  rem aspas ja protegem a barra do cmd, entao o circunflexo NAO e consumido:
  rem ele chega literal ao PowerShell, que o le como argumento solto e mata a
  rem tubulacao. Medido em 06/11/2026 com teste discriminante: barra nua
  rem funciona dentro e fora do laco, circunflexo mais barra falha nos dois.
  rem O QUE ISSO CUSTOU, calado, por semanas:
  rem   1. o Get-Content do .err nunca foi juntado ao log, e o .err e apagado
  rem      na mesma linha -- erro de motor em stderr sumia sem deixar rastro;
  rem   2. a linha de resumo imprimia sempre zero, falhas menos um e marca
  rem      zero, entao as duas guardas que comparam com a marca NUNCA
  rem      dispararam. A do CAIU com zero falhas e a que avisa que um arquivo
  rem      nao compila e levou o bloco inteiro junto.
  rem Guarda que nunca disparou nao e guarda: e enfeite que da confianca.
  rem Quem editar estas linhas: rode o teste do rotulo antes de acreditar.
  powershell -NoProfile -Command "$o='%TEMP%\aurethis_%%S.txt'; $e=$o+'.err'; $p=Start-Process -FilePath '%GODOT%' -ArgumentList @('--headless','--path','.','res://tests/%%S.tscn') -RedirectStandardOutput $o -RedirectStandardError $e -PassThru -NoNewWindow; if (-not $p.WaitForExit(900000)) { try { $p.Kill(); $p.WaitForExit() } catch {}; Add-Content $o ''; Add-Content $o 'PENDUROU: passou de 15 minutos e foi encerrada. Suite nao reprova por erro de EXECUCAO: ela para no erro, nunca alcanca o quit() do fim, e a cena fica viva. A ultima linha do log e onde ela parou.' }; Get-Content $e -ErrorAction SilentlyContinue | Add-Content $o; Remove-Item $e -ErrorAction SilentlyContinue"
  findstr /C:"passou," /C:"FALHA" "%TEMP%\aurethis_%%S.txt"
  rem O ROTULO TEM DE DIZER DE QUE E O NUMERO.
  rem O grupo 1 do padrao abaixo e o de passou, logo $n sao APROVADAS e nao
  rem cobrancas. Ate 06/11/2026 esta linha imprimia cobrancas: N, e TRES
  rem sessoes erraram a mesma conta no mesmo dia por causa dela -- somaram
  rem delta de cobranca a total de aprovada. Ninguem desconfia da legenda da
  rem propria regua, entao rotulo errado num instrumento ensina a equipe
  rem inteira, sete vezes por corrida.
  rem Pela mesma razao a mensagem do subiu nao afirma mais a causa: total
  rem que sobe pode ser cobranca nova que passa OU falha consertada sem
  rem cobranca nenhuma. A marca mede saude, nao tamanho.
  powershell -NoProfile -Command "$f='%TEMP%\aurethis_%%S.txt'; $b='%~dp0cobrancas_esperadas.txt'; $t=(Select-String -Path $f -Pattern '([0-9]+) passou, ([0-9]+) falhou' | Select-Object -Last 1); if ($t) { $n=[int]$t.Matches[0].Groups[1].Value; $r=[int]$t.Matches[0].Groups[2].Value } else { $n=0; $r=-1 }; $v=0; if (Test-Path $b) { $l=(Select-String -Path $b -Pattern '^%%S=([0-9]+)$' | Select-Object -Last 1); if ($l) { $v=[int]$l.Matches[0].Groups[1].Value } }; Write-Host ('      aprovadas: ' + $n + '   falhas: ' + $r + '   marca: ' + $v); if ($v -gt 0 -and $n -lt $v) { Write-Host ('      ATENCAO: CAIU de ' + $v + ' para ' + $n + '. Total que cai NAO e teste a menos. DUAS causas, e esta linha nao sabe qual: arquivo que NAO COMPILA e levou o bloco junto, OU cobranca que deixou de correr porque um return antecipado disparou num estado degenerado. Com ZERO falhas as duas sao possiveis. LEIA O LOG.') }; if ($v -gt 0 -and $n -gt $v) { Write-Host ('      (subiu de ' + $v + ' para ' + $n + ' - cobranca nova que PASSA, ou falha consertada sem cobranca nenhuma. A marca se atualiza no fechamento.)') }"
  echo      log completo: %TEMP%\aurethis_%%S.txt
  echo.
)
pause
goto MENU

rem ---------------------------------------------------------------------------
:APOIO
cls
echo.
echo   AS QUATRO INVOCACOES DE APOIO DO LUCCA (24/09). Voce joga com ele.
echo.
echo   Todas valem no GRUPO INTEIRO, sem mirar, por 3 turnos.
echo.
echo   O QUE CONFERIR
echo   - CARBUNCULO: com ele aceso, a magia do inimigo VOLTA em quem
echo     lancou, uma vez so, e quem estava protegido nao sofre nada. Repare
echo     que o inimigo passa a EVITAR lancar magia em quem espelha;
echo   - FADA: na rodada seguinte os quatro aliados agem ANTES de qualquer
echo     inimigo. Olhe a fila de turnos mudar;
echo   - GOLEM: o dano de ARMA que o grupo recebe cai pela metade;
echo   - DUENDE: o dano de MAGIA cai pela metade. Ele nao deixa mais o
echo     braco firme - trocou de efeito, como voce mandou;
echo   - os precos subiram: o Duende era 8 de Anima e agora custa 26, com
echo     quatro turnos de recarga.
echo.
pause
"%GODOT%" --path . -- --grupo Lucca,Reger,Niwa,Alan
goto MENU

rem ---------------------------------------------------------------------------
:MEDIDA
cls
echo.
echo   A maquina faz TODO MUNDO andar de verdade a 60 quadros por segundo
echo   e mede, quadro a quadro, se o pe escorrega no chao.
echo.
echo   O que olhar no fim: a conta de unidades e ZERO falha.
echo.
pause
"%GODOT%" --headless --path . --fixed-fps 60 res://tools/ConfereCaminhada.tscn 2>nul
echo.
pause
goto MENU
