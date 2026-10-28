@echo off
chcp 65001 >nul
setlocal enabledelayedexpansion
title Cronicas de Aurethis - JOGAR
cd /d "%~dp0.."

rem ---------------------------------------------------------------------------
rem  JOGAR - pedido do cliente, 28/10/2026:
rem  "um .bat para testar todas as alteracoes, porem como se fosse uma pessoa
rem   jogando o projeto pronto".
rem
rem  Por isso este .bat NAO tem atalho nenhum. Ele abre o jogo SEM BANDEIRA:
rem  sem --demo-tela, sem --mundo-livre, sem --grupo. O caminho e o do jogador:
rem  titulo -> acampamento -> mapa do mundo -> cidade/masmorra -> batalha.
rem
rem  Os outros dois .bat continuam sendo outra coisa:
rem    TESTES\TESTAR.bat  = o catalogo de conferencias (telas isoladas, suites).
rem    Demo\DEMO.bat      = o ciclo atual, com roteiro curto por item.
rem    Demo\JOGAR.bat     = ESTE: o jogo inteiro, como ele e hoje.
rem
rem  O roteiro - o que olhar, em que ordem, e o que ja se sabe que falta -
rem  esta em Demo\ROTEIRO-DE-JOGO.txt, que a tecla R abre ao lado.
rem
rem  Sem acento neste arquivo: cmd com chcp 65001 nao e confiavel com acento.
rem ---------------------------------------------------------------------------

set "GODOT=godot"
where godot >nul 2>&1 || set "GODOT=%LOCALAPPDATA%\Microsoft\WinGet\Links\godot.exe"

rem A pasta do save tem acento no nome ("Cronicas"), e este arquivo e ASCII.
rem O curinga acha a pasta sem precisar escrever o acento.
set "SAVE="
for /d %%D in ("%APPDATA%\Godot\app_userdata\C*nicas de Aurethis") do set "SAVE=%%D\loadout.json"

:MENU
cls
echo.
echo   ================================================================
echo    CRONICAS DE AURETHIS - jogar como jogador
echo   ================================================================
echo.
echo    Abre o jogo sem atalho nenhum. Comeca na tela de titulo.
echo.
echo    [1]  JOGAR
echo    [2]  Jogar, e abrir o roteiro ao lado
echo    [R]  So ler o roteiro (o que olhar, e o que ja se sabe que falta)
echo.
echo    [V]  Voltar o save que eu guardei (desfaz um "novo jogo")
echo    [0]  Sair
echo.
if not defined SAVE echo    (nao achei save nenhum ainda - normal antes da primeira partida)
echo.
set "OP="
set /p "OP=   Escolha: "

if /i "%OP%"=="1" goto JOGAR
if /i "%OP%"=="2" goto JOGAR_COM_ROTEIRO
if /i "%OP%"=="R" goto ROTEIRO
if /i "%OP%"=="V" goto VOLTAR
if "%OP%"=="0" exit /b 0
goto MENU

rem ---------------------------------------------------------------------------
:GUARDAR
rem Copia o save antes de abrir o jogo. Copia, nunca apaga: se voce escolher
rem "NOVO JOGO" na tela de titulo, a sua partida de antes e sobrescrita no
rem primeiro salvamento, e e esta copia que a traz de volta.
if not defined SAVE goto :eof
if not exist "%SAVE%" goto :eof
copy /y "%SAVE%" "%SAVE%.guardado" >nul
echo   Save guardado em: %SAVE%.guardado
goto :eof

rem ---------------------------------------------------------------------------
:JOGAR
call :GUARDAR
echo.
echo   Abrindo o jogo. Se ele fechar sozinho, a mensagem de erro vai embora
echo   junto com a janela: rode TESTES\TESTAR.bat opcao [13], as sete suites.
echo.
"%GODOT%" --path .
goto MENU

rem ---------------------------------------------------------------------------
:JOGAR_COM_ROTEIRO
start "" notepad "Demo\ROTEIRO-DE-JOGO.txt"
goto JOGAR

rem ---------------------------------------------------------------------------
:ROTEIRO
start "" notepad "Demo\ROTEIRO-DE-JOGO.txt"
goto MENU

rem ---------------------------------------------------------------------------
:VOLTAR
if not defined SAVE goto MENU
if not exist "%SAVE%.guardado" (
  echo.
  echo   Nao ha copia guardada. A copia e feita quando voce escolhe JOGAR.
  echo.
  pause
  goto MENU
)
copy /y "%SAVE%.guardado" "%SAVE%" >nul
echo.
echo   Save voltado.
echo.
pause
goto MENU
