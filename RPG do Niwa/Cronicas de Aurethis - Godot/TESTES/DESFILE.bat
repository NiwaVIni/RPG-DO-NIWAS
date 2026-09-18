@echo off
chcp 65001 >nul
title Cronicas de Aurethis - desfile da caminhada
cd /d "%~dp0.."

rem ---------------------------------------------------------------------------
rem  O elenco inteiro andando ao mesmo tempo no campo de batalha.
rem
rem  Cada heroi da voltas num quadrado de tres casas (direita, frente,
rem  esquerda, costas), entao as quatro vistas aparecem sem girar a camera.
rem  E a mesma placa, o mesmo terreno e a mesma camera da batalha; so nao ha
rem  turno.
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
echo    DESFILE DA CAMINHADA - todos andando no campo de batalha
echo   ================================================================
echo.
echo    [1]  VER o desfile                           (o principal)
echo         Abre o campo com todo mundo andando em volta. F12 tira
echo         foto, Esc fecha.
echo.
echo    [2]  MEDIR as pernas de todos                (~1 min)
echo         Cada heroi da uma volta; sai quantos desenhos passaram em
echo         cada lado e quanto as pernas mudaram, e abre a folha com
echo         os desenhos de cada um, na ordem em que apareceram.
echo.
echo    [0]  Sair
echo.
set /p "OP=   Escolha: "

if "%OP%"=="1" goto VER
if "%OP%"=="2" goto MEDIR
if "%OP%"=="0" exit /b 0
goto MENU

:VER
cls
echo.
echo   O QUE OLHAR
echo.
echo    1. AS PERNAS. Cada passo tem de trocar o pe da frente: contato,
echo       pernas cruzadas no alto do pulinho, o outro pe no chao.
echo    2. AS QUATRO VISTAS. Andando para a direita e para a esquerda o
echo       heroi aparece de lado; para baixo, de frente; para cima, de costas.
echo    3. O TAMANHO. Parar e voltar a andar nao pode mudar a altura de
echo       ninguem.
echo.
pause
"%GODOT%" --path . res://tools/DesfileCaminhada.tscn
goto MENU

:MEDIR
cls
echo.
echo   Medindo...
echo.
"%GODOT%" --headless --path . --fixed-fps 60 res://tools/DesfileCaminhada.tscn -- --medir
echo.
echo   Cada linha e um heroi. "img" e quantos desenhos diferentes passaram
echo   naquele lado; "pernas" e quantos pixels das pernas mudaram entre um
echo   desenho e o seguinte (menos de 40 e perna parada).
echo.
if exist "capturas\_desfile\folha_desfile.png" start "" "capturas\_desfile\folha_desfile.png"
pause
goto MENU
