@echo off
chcp 65001 >nul
title Cronicas de Aurethis - Mapa-mundi livre (teste)
cd /d "%~dp0.."

rem Abre o mapa-mundi em MODO LIVRE. Desde 22/09/2026 nao ha mais clique: o
rem grupo ANDA pela pintura com WASD, setas ou controle, e confirma em cima da
rem cidade, do castelo ou da masmorra para entrar. No modo livre todo lugar
rem abre, sem barca e sem precisar vencer o castelo do bioma anterior.
rem
rem So existe para TESTE. No jogo normal (JOGAR.bat) anda-se igual, mas o lugar
rem so abre com o que o grupo ja ganhou.

set GODOT=godot
where /q godot || set GODOT="%LOCALAPPDATA%\Microsoft\WinGet\Links\godot.exe"

cls
echo.
echo   Cronicas de Aurethis - mapa-mundi livre (teste)
echo   ------------------------------------------------
echo.
echo   WASD/setas  andam com o boneco pela pintura (controle tambem)
echo   Enter / A   entra no lugar em que o boneco esta
echo   F / Y       segue a fronteira para a pintura vizinha
echo   Q / E       olham as outras pinturas
echo   Esc         fecha o mapa
echo.
echo   Com o lugar escolhido, use o botao ao lado do mapa:
echo     "Vila"      entra na cidade
echo     "Masmorra"  desce na masmorra (os bichos estao la dentro)
echo     os campos   comecam uma batalha direto
echo.
pause
%GODOT% --path . scenes/tactics/TacticsScene.tscn -- --demo-tela mundo --mundo-livre
if errorlevel 1 (
  echo.
  echo   Nao consegui abrir. Confira se o Godot 4.7.2 esta instalado e
  echo   acessivel pelo terminal ^(digite: godot --version^).
  pause
)
