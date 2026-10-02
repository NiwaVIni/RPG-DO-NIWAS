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
echo    CONFERENCIA
echo    [13] As sete suites de teste                      (~15 min)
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
if "%OP%"=="15" goto APOIO
if "%OP%"=="16" goto INTERIORES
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
:SUITES
cls
echo.
echo   As sete suites. Cada uma termina com "N passou, M falhou".
echo   O que importa e o ZERO em falhou. Se o numero de passou CAIR muito,
echo   nao e teste a menos: e arquivo que nao compila.
echo.
echo   A saida vai para ARQUIVO, e nao por cano. Motivo medido em 30/09/2026:
echo   a TacticsTests passa 496 com ZERO falhas e o motor morre DEPOIS, no
echo   desligamento (await de batalha pendurado quando a arvore sai). Com a
echo   saida canalizada a queda levava o buffer junto, e a suite aparecia em
echo   BRANCO no menu - parecendo sumida, estando verde. Por isso cada uma
echo   tambem vem CONTADA: conta o que chegou ao arquivo antes da queda.
echo.
for %%S in (TacticsTests ProgressionTests BalancoTests CenariosTests Tests InvocacoesTests AnimacoesTests) do (
  echo   ---------------- %%S ----------------
  "%GODOT%" --headless --path . res://tests/%%S.tscn > "%TEMP%\aurethis_%%S.txt" 2>&1
  findstr /C:"passou," /C:"FALHA" "%TEMP%\aurethis_%%S.txt"
  powershell -NoProfile -Command "$f='%TEMP%\aurethis_%%S.txt'; $o=(Select-String -Path $f -SimpleMatch '  ok ').Count; $r=(Select-String -Path $f -SimpleMatch 'FALHA').Count; Write-Host ('      contadas no arquivo: {0} ok, {1} FALHA' -f $o,$r)"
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
