@echo off
chcp 65001 >nul
title Cronicas de Aurethis - Vilas
cd /d "%~dp0.."

rem Abre um povoado direto, sem passar pelo mapa-mundi.
rem
rem O caminho do jogador ate uma vila e acampamento -> mapa do mundo -> regiao
rem -> povoado. Isso esta certo e continua funcionando; este atalho existe
rem porque conferir o desenho de cinco vilas por esse caminho sao vinte telas,
rem e vinte telas e uma conferencia que ninguem repete.
rem
rem O "cd /d" da linha 4 e o que faz o "--path ." funcionar: sem ele o Godot
rem procura projeto na pasta de onde o terminal foi aberto, nao acha nada, e
rem abre o Gerenciador de Projetos vazio.

set GODOT=godot
where /q godot || set GODOT="%LOCALAPPDATA%\Microsoft\WinGet\Links\godot.exe"

:MENU
cls
echo.
echo   Cronicas de Aurethis - as vilas
echo   -------------------------------
echo.
echo   Setas / WASD   andar
echo   Enter          falar (de frente ou em cima do morador; o lojista abre a loja)
echo   Esc            sair da vila
echo.
echo   Pisar na casa de saida tambem sai. O rodape avisa quando ela
echo   esta na sua frente.
echo.
echo   [ 1]  Porto das Velas          cidade
echo   [ 2]  Campina do Sol           vila
echo   [ 3]  Passo das Caravanas      posto
echo   [ 4]  Sentinela Rubra          posto
echo   [ 5]  Veio de Ferro            vila
echo   [ 6]  Pomar Alto               vila
echo   [ 7]  Aguas Claras             vila
echo   [ 8]  Oasis de Tamara          vila
echo   [ 9]  Pedra Clara              posto
echo   [10]  Terracos da Nascente     vila
echo   [11]  Porto da Aurora          vila
echo   [12]  Pinho Branco             posto
echo   [13]  Aguas de Bruma           vila
echo   [14]  Enxofre Baixo            vila
echo   [15]  Terracos da Cinza        posto
echo   [16]  Lago de Vidro            vila
echo.
echo   [0]  Sair
echo.
set /p ESCOLHA=  Qual? 

if "%ESCOLHA%"=="1" set VILA=selane_docas& goto ABRIR
if "%ESCOLHA%"=="2" set VILA=ravena_praca& goto ABRIR
if "%ESCOLHA%"=="3" set VILA=marcos_posto& goto ABRIR
if "%ESCOLHA%"=="4" set VILA=kernvalt_guarda& goto ABRIR
if "%ESCOLHA%"=="5" set VILA=corvan_bocamina& goto ABRIR
if "%ESCOLHA%"=="6" set VILA=pomar_alto& goto ABRIR
if "%ESCOLHA%"=="7" set VILA=aguas_claras& goto ABRIR
if "%ESCOLHA%"=="8" set VILA=oasis_tamara& goto ABRIR
if "%ESCOLHA%"=="9" set VILA=pedra_clara& goto ABRIR
if "%ESCOLHA%"=="10" set VILA=terracos_nascente& goto ABRIR
if "%ESCOLHA%"=="11" set VILA=porto_aurora& goto ABRIR
if "%ESCOLHA%"=="12" set VILA=pinho_branco& goto ABRIR
if "%ESCOLHA%"=="13" set VILA=aguas_bruma& goto ABRIR
if "%ESCOLHA%"=="14" set VILA=enxofre_baixo& goto ABRIR
if "%ESCOLHA%"=="15" set VILA=terracos_cinza& goto ABRIR
if "%ESCOLHA%"=="16" set VILA=lago_de_vidro& goto ABRIR
if "%ESCOLHA%"=="0" goto FIM
goto MENU

:ABRIR
echo.
echo   Abrindo %VILA%...
%GODOT% --path . scenes/tactics/TacticsScene.tscn -- --demo-tela vila --demo-vila %VILA%
if errorlevel 1 (
  echo.
  echo   Nao consegui abrir. Confira se o Godot 4.7.2 esta instalado e
  echo   acessivel pelo terminal ^(digite: godot --version^).
  pause
)
goto MENU

:FIM
