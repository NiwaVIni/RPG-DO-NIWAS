@echo off
chcp 65001 >nul
title Cronicas de Aurethis - Porto das Velas
cd /d "%~dp0.."

rem Abre o Porto das Velas direto: sete destinos, rua continua, efeitos e o
rem elenco de verdade (os heróis do cadastro e os vinte moradores).
rem Cena: scenes/previews/PortoContinuo.tscn. Teste: tests/porto_continuo_test.gd.

set GODOT=godot
where /q godot || set GODOT="%LOCALAPPDATA%\Microsoft\WinGet\Links\godot.exe"

echo.
echo   Porto das Velas
echo   ---------------
echo.
echo   Setas / WASD   andar
echo   E              entrar ou sair pela porta
echo   1 a 7          caminhar ate um destino
echo   Tab            trocar de heroi
echo   N              mostrar ou esconder os moradores
echo   F              ligar ou desligar os efeitos
echo   Esc            sair
echo.

%GODOT% --path . res://scenes/previews/PortoContinuo.tscn
if errorlevel 1 (
  echo.
  echo   Nao consegui abrir. Confira se o Godot 4.7.2 esta instalado e
  echo   acessivel pelo terminal ^(digite: godot --version^).
  pause
)
