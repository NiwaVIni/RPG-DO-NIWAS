@echo off
chcp 65001 >nul
title Cronicas de Aurethis
cd /d "%~dp0"

rem Roda o jogo com o Godot instalado na maquina.
rem
rem Nao e um executavel independente: para gerar um .exe que roda sem o Godot
rem sao precisos os "export templates" da versao 4.7.2, que sao um download
rem separado de quase um giga. Este atalho existe para o teste poder acontecer
rem agora, sem esperar por isso.

set GODOT=godot
where /q godot || set GODOT="%LOCALAPPDATA%\Microsoft\WinGet\Links\godot.exe"

echo.
echo   Cronicas de Aurethis
echo   --------------------
echo   Setas       mover o cursor
echo   Enter       confirmar
echo   Esc         voltar
echo   Q / E       girar a camera
echo   P           ver a rede de progressao
echo.
echo   No menu da unidade: Atacar, habilidades, Item, Trocar (troca de
echo   personagem em campo, com os onze do banco), Status e Ver rede.
echo.

%GODOT% --path . scenes/tactics/TacticsScene.tscn
if errorlevel 1 (
  echo.
  echo   Nao consegui abrir o jogo. Confira se o Godot 4.7.2 esta instalado
  echo   e acessivel pelo terminal ^(digite: godot --version^).
  pause
)
