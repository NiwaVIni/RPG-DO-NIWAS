@echo off
chcp 65001 >nul
title Cronicas de Aurethis - suites de teste
cd /d "%~dp0"

rem Roda as cinco suites e mostra o placar de cada uma.
rem
rem Sao os testes que sustentam as correcoes: se alguma linha aqui disser
rem "falhou" com numero diferente de zero, alguma coisa quebrou.

set GODOT=godot
where /q godot || set GODOT="%LOCALAPPDATA%\Microsoft\WinGet\Links\godot.exe"

echo.
echo   Rodando as cinco suites. Leva cerca de um minuto.
echo.

for %%S in (TacticsTests ProgressionTests Tests CenariosTests BalancoTests) do (
  echo   ---- %%S
  %GODOT% --headless --path . res://tests/%%S.tscn 2>nul | findstr /C:"passou"
)

echo.
echo   Folhas de conferencia ^(saem em capturas/ e no user:// do Godot^):
echo     godot --headless --path . res://tools/FolhaGolpe.tscn    o golpe e a magia, contados em imagens
echo     godot --headless --path . res://tools/FolhaElenco.tscn   os dezesseis, um por linha
echo     godot --headless --path . res://tools/FolhaArmas.tscn    as doze armas equipaveis
echo     godot --headless --path . res://tools/FolhaEventos.tscn  as poses de evento: erra, corre, sobe, cai
echo.
pause
