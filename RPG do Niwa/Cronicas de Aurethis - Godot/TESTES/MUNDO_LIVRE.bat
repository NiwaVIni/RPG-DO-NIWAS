@echo off
chcp 65001 >nul
title Cronicas de Aurethis - Mapa-mundi livre (teste)
cd /d "%~dp0.."

rem Abre o mapa-mundi em MODO LIVRE: clicar em qualquer cidade, castelo ou
rem masmorra leva o grupo ate la na hora, sem estrada, sem provisao e sem
rem precisar vencer o castelo do bioma anterior.
rem
rem So existe para TESTE. No jogo normal (JOGAR.bat) o clique no mapa tambem
rem funciona, mas segue as regras da viagem: estrada direta, meio de
rem transporte e provisao, e cada bioma so abre depois do castelo do anterior.

set GODOT=godot
where /q godot || set GODOT="%LOCALAPPDATA%\Microsoft\WinGet\Links\godot.exe"

cls
echo.
echo   Cronicas de Aurethis - mapa-mundi livre (teste)
echo   ------------------------------------------------
echo.
echo   Clique      escolhe a cidade, o castelo ou a masmorra no mapa
echo   Q / E       troca de bioma (as quatro pinturas)
echo   Esc         fecha o mapa
echo.
echo   Depois de escolher, use o botao ao lado do mapa:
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
