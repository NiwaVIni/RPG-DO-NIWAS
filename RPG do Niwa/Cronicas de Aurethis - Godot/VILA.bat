@echo off
chcp 65001 >nul
title Cronicas de Aurethis - Vilas
cd /d "%~dp0"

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
echo   Q / E          girar a camera
echo   Enter          falar com quem estiver na sua frente
echo   Esc            sair da vila
echo.
echo   Pisar na casa de saida tambem sai. O rodape avisa quando ela
echo   esta na sua frente.
echo.
echo   [1]  Docas de Selane      cidade, quatro moradores
echo   [2]  Praca de Ravena      vila, tres moradores
echo   [3]  Posto dos Marcos     posto, dois moradores
echo   [4]  Guarda de Kernvalt   posto, dois moradores
echo   [5]  Boca da Mina         vila, tres moradores
echo.
echo   [0]  Sair
echo.
set /p ESCOLHA=  Qual? 

if "%ESCOLHA%"=="1" set VILA=selane_docas& goto ABRIR
if "%ESCOLHA%"=="2" set VILA=ravena_praca& goto ABRIR
if "%ESCOLHA%"=="3" set VILA=marcos_posto& goto ABRIR
if "%ESCOLHA%"=="4" set VILA=kernvalt_guarda& goto ABRIR
if "%ESCOLHA%"=="5" set VILA=corvan_bocamina& goto ABRIR
if "%ESCOLHA%"=="0" goto FIM
goto MENU

:ABRIR
echo.
echo   Abrindo %VILA%...
%GODOT% --path . -- --demo-tela vila --demo-vila %VILA%
if errorlevel 1 (
  echo.
  echo   Nao consegui abrir. Confira se o Godot 4.7.2 esta instalado e
  echo   acessivel pelo terminal ^(digite: godot --version^).
  pause
)
goto MENU

:FIM
