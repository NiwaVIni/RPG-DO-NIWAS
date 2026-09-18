@echo off
chcp 65001 >nul
title Cronicas de Aurethis - ajustes de 13/09
cd /d "%~dp0.."

rem Abre o jogo com os ajustes de 13/09/2026 juntos:
rem   1. menu de acoes preso ao canto superior direito;
rem   2. ficha de status em caixa pequena no canto inferior esquerdo;
rem   3. andar livre pelas setas dentro da area azul ate agir;
rem   4. sem builds: antes da batalha aparece so quem vai; cada heroi tem uma rede.

set GODOT=godot
where /q godot || set GODOT="%LOCALAPPDATA%\Microsoft\WinGet\Links\godot.exe"

echo.
echo   Cronicas de Aurethis - ajustes para testar
echo   ------------------------------------------
echo   1. Menu de acoes no canto superior direito, descricao logo abaixo.
echo   2. Ficha de status pequena no canto inferior esquerdo.
echo   3. Andar livre: o heroi anda pelas setas, casa a casa, so no azul.
echo   4. Sem builds: antes da batalha aparece so quem vai (C no acampamento
echo      escolhe quem vai a campo). Cada heroi tem uma rede so.
echo.
echo   Setas       andar com o heroi da vez (segurar = continua andando)
echo   Enter/Esc   abre o menu de acoes  -  no menu, Esc volta a andar
echo   P           ver a rede de progressao
echo.

%GODOT% --path . scenes/tactics/TacticsScene.tscn
if errorlevel 1 (
  echo.
  echo   Nao consegui abrir o jogo. Confira se o Godot 4.7.2 esta instalado
  echo   e acessivel pelo terminal ^(digite: godot --version^).
  pause
)
