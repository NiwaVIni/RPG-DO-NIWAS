@echo off
chcp 65001 >nul
setlocal enabledelayedexpansion
title Cronicas de Aurethis - movimentacao da batalha
cd /d "%~dp0.."

rem ---------------------------------------------------------------------------
rem  Como esta a movimentacao da batalha.
rem
rem  Este arquivo existe por causa de um defeito que a suite verde nao pegou:
rem  os dezesseis tinham arte de perna, a troca de quadro acontecia, e mesmo
rem  assim ninguem mexia as pernas andando. As imagens eram diferentes byte a
rem  byte e IGUAIS como gesto. Nenhum teste sabia a diferenca; olho sabia.
rem
rem  Por isso a opcao 1 e JOGAR, e nao medir. O resto do menu existe para
rem  quando o olho achar algo estranho e a pergunta virar "quanto".
rem
rem  Sem acento neste arquivo, como nos outros: cmd com chcp 65001 nao e
rem  confiavel com acento em `echo`.
rem ---------------------------------------------------------------------------

set "GODOT=godot"
where godot >nul 2>&1 || set "GODOT=%LOCALAPPDATA%\Microsoft\WinGet\Links\godot.exe"

:MENU
cls
echo.
echo   ================================================================
echo    MOVIMENTACAO DA BATALHA - o que esta em jogo hoje
echo   ================================================================
echo.
echo    [1]  JOGAR A BATALHA                         (o principal)
echo         Ande com todo mundo e olhe as pernas. A lista do que
echo         conferir aparece antes de abrir.
echo.
echo    [2]  A PASSADA de um heroi, em folha         (~1 min)
echo         Os quadros da caminhada lado a lado, nas tres vistas.
echo         Serve para julgar a ABERTURA: se as duas pernas abrem para
echo         fora, e passada; se o corpo inteiro escorrega, e translado.
echo.
echo    [3]  MEDIR a caminhada, por dentro           (~30 s)
echo         Anda tres casas e conta quantas IMAGENS distintas sairam.
echo         Tres casas ficam abaixo do limite de corrida, entao isto
echo         mede caminhada mesmo.
echo.
echo    [4]  MEDIR a corrida, por dentro             (~30 s)
echo         O mesmo, com seis casas: a partir de quatro o corpo corre,
echo         e o ciclo e outro. Medir corrida achando que e caminhada ja
echo         escondeu este defeito uma vez.
echo.
echo    [5]  FOTOGRAFAR a batalha parada             (~1 min)
echo         Abre o jogo, espera e salva a tela. Para comparar depois,
echo         ou para mandar a imagem para alguem.
echo.
echo    [6]  PARA ONDE CADA UM OLHA                 (~1 min)
echo         Os dezesseis, nas quatro direcoes, lado a lado. Foi assim
echo         que o Vicent virado ao contrario apareceu - e o Lucca
echo         junto com ele, que ninguem tinha relatado.
echo.
echo    [0]  Sair
echo.
set /p "OP=   Escolha: "

if "%OP%"=="1" goto JOGAR
if "%OP%"=="2" goto FOLHA
if "%OP%"=="3" goto ANDAR
if "%OP%"=="4" goto CORRER
if "%OP%"=="5" goto FOTO
if "%OP%"=="6" goto FACING
if "%OP%"=="0" exit /b 0
goto MENU

rem ---------------------------------------------------------------------------
:JOGAR
cls
echo.
echo   ================================================================
echo    O QUE OLHAR NA MOVIMENTACAO
echo   ================================================================
echo.
echo    Controles:  Setas mover  ^|  Enter confirmar  ^|  Esc voltar
echo                P abre a rede de progressao
echo.
echo    1. AS PERNAS, andando. E o motivo deste arquivo.
echo       Escolha alguem, mande andar TRES ou mais casas e olhe de
echo       perto. As duas pernas tem de ABRIR, uma para cada lado, e
echo       fechar de novo. Se o boneco deslizar inteiro, sem tesoura,
echo       o defeito voltou.
echo.
echo    2. ANDAR contra CORRER. Sao ciclos diferentes.
echo       Rota curta ^(ate tres casas^) = caminhada, passo mais lento e
echo       mais quadros. Rota longa ^(quatro ou mais^) = corrida, passo
echo       curto e rapido. Se os dois parecerem a mesma coisa, anote.
echo.
echo    3. A CAMERA ANDA E APROXIMA, MAS NAO GIRA.
echo       Shift + setas ^(ou botao do meio arrastando^) move a camera.
echo       Roda do mouse ^(ou PageUp/PageDown^) aproxima e afasta.
echo       C centraliza de novo em quem esta jogando.
echo       Mexa a camera a vontade: NINGUEM do campo pode trocar de
echo       casa nem de desenho. O proximo turno volta a centralizar,
echo       mas a aproximacao escolhida continua.
echo.
echo    4. O FIM DO TURNO. Pare e olhe para onde ele olha.
echo       Ao acabar de andar o jogo pergunta a direcao. A vista tem de
echo       bater com a resposta, e a pose parada tem de assentar - sem
echo       ficar travada no ultimo quadro do passo.
echo.
echo    5. A RESPIRACAO, parado. Ninguem fica estatua.
echo       Deixe o turno aberto uns segundos sem mexer.
echo.
pause
"%GODOT%" --path .
goto MENU

rem ---------------------------------------------------------------------------
:FOLHA
cls
echo.
echo   De quem? Os dezesseis:
echo.
echo     Alan  Bill  Bradesko  Gabideus  Juka  Kobbin  Leo  Lu
echo     Lucca  MV  Niwa  Reger  Ronin  Thauan  Tico  Vicent
echo.
set "QUEM="
set /p "QUEM=   Nome (Enter para Lu): "
if "%QUEM%"=="" set "QUEM=Lu"
echo.
echo   Gerando a folha da passada de %QUEM%...
echo.
"%GODOT%" --headless --path . res://tools/FolhaPassada.tscn -- --quem %QUEM%
echo.
echo   Abrindo as tres vistas. O que olhar em cada folha:
echo     - de PERFIL a tesoura aparece melhor: uma perna vai a frente
echo       enquanto a outra vai atras
echo     - de FRENTE e de COSTAS o que se ve e o afastamento dos pes
echo     - a sombra no chao NAO acompanha a perna; ela fica onde esta
echo.
if exist "capturas\_layout\passada_perfil.png" start "" "capturas\_layout\passada_perfil.png"
if exist "capturas\_layout\passada_frente.png" start "" "capturas\_layout\passada_frente.png"
if exist "capturas\_layout\passada_costas.png" start "" "capturas\_layout\passada_costas.png"
pause
goto MENU

rem ---------------------------------------------------------------------------
:ANDAR
cls
echo.
set "QUEM="
set /p "QUEM=   Nome (Enter para Lu): "
if "%QUEM%"=="" set "QUEM=Lu"
echo.
echo   Andando tres casas e contando o que saiu...
echo.
"%GODOT%" --headless --path . res://tools/MedirCaminhada.tscn -- --quem %QUEM% --casas 3
echo.
echo   Como ler o texto acima:
echo     - a primeira linha tem de dizer CAMINHADA
echo     - "poses" e quantas vezes a tabela trocou de quadro
echo     - "imagens distintas" e quantos desenhos DIFERENTES sairam
echo.
echo   O numero que importa e o segundo. Poses altas com imagens baixas
echo   e exatamente o defeito antigo: a troca acontecia e o desenho era
echo   o mesmo. Com a passada nova, Lu sai com 5 de frente e 4 de perfil.
echo.
pause
goto MENU

rem ---------------------------------------------------------------------------
:CORRER
cls
echo.
set "QUEM="
set /p "QUEM=   Nome (Enter para Lu): "
if "%QUEM%"=="" set "QUEM=Lu"
echo.
echo   Andando seis casas - a partir de quatro o corpo corre...
echo.
"%GODOT%" --headless --path . res://tools/MedirCaminhada.tscn -- --quem %QUEM% --casas 6
echo.
echo   A primeira linha tem de dizer CORRIDA. O ciclo de corrida e mais
echo   curto de proposito: Lu sai com 3 imagens distintas de frente,
echo   contra 5 da caminhada. Menos desenho, passo mais rapido.
echo.
echo   Se os dois modos derem o MESMO numero, os dois estao lendo o
echo   mesmo ciclo e a corrida nao existe.
echo.
pause
goto MENU

rem ---------------------------------------------------------------------------
:FACING
cls
echo.
echo   Gerando a folha de direcoes dos dezesseis...
echo.
"%GODOT%" --headless --path . res://tools/FolhaFacing.tscn
echo.
echo   Cada linha e um heroi; as colunas sao ESQUERDA, DIREITA, COSTAS e
echo   FRENTE, nesta ordem. A regra e simples: o desenho da coluna 1 tem de
echo   olhar para a esquerda, e o da coluna 2 para a direita.
echo.
echo   Catorze folhas vem desenhadas olhando para a direita e o jogo espelha.
echo   Duas vieram ao contrario - Vicent e Lucca - e com elas o espelho
echo   trabalhava invertido. Estao declaradas em ArteImportada.
echo.
if exist "capturas\_layout\facing.png" start "" "capturas\_layout\facing.png"
pause
goto MENU

rem ---------------------------------------------------------------------------
:FOTO
cls
echo.
echo   Abrindo o jogo so para fotografar. Ele fecha sozinho.
echo.
"%GODOT%" --path . -- --snap "res://capturas/_layout/movimento.png" --snap-atraso 2.5
echo.
if exist "capturas\_layout\movimento.png" (
  start "" "capturas\_layout\movimento.png"
) else (
  echo   A captura nao saiu. Rode a opcao 1 e olhe ao vivo.
)
pause
goto MENU
