@echo off
chcp 65001 >nul
title Cronicas de Aurethis - Masmorras
cd /d "%~dp0.."

rem Abre uma das cinco masmorras direto, sem passar pelo mapa-mundi.
rem
rem Desde 22/09/2026 cada masmorra tem SALAS, corredores, bifurcacoes, baus e
rem a sala do chefe no fundo. Os bichos ficam a vista: uns parados guardando o
rem posto, outros patrulhando uma rota. Nao ha encontro ao acaso — a briga
rem comeca por contato ou com Enter de frente. A batalha acontece no proprio
rem mapa da masmorra e, vencida, o grupo volta para a mesma casa.

set GODOT=godot
where /q godot || set GODOT="%LOCALAPPDATA%\Microsoft\WinGet\Links\godot.exe"

:MENU
cls
echo.
echo   Cronicas de Aurethis - as masmorras
echo   -----------------------------------
echo.
echo   Setas / WASD   andar
echo   Esc            sair da masmorra
echo.
echo   Enter          luta com o bicho da frente, ou abre o bau da frente
echo.
echo   O QUE CONFERIR
echo   - A planta: salas, corredores, bifurcacoes e a sala do chefe no fundo.
echo   - Uns bichos ficam parados guardando; outros patrulham uma rota.
echo   - Chegue a 4 casas de um que anda e ele vem atras.
echo   - Encostar OU apertar Enter de frente comeca a batalha, no proprio
echo     mapa da masmorra; vencida, o grupo volta para a mesma casa.
echo   - Os baus abrem com Enter de frente e dao moedas, provisao ou item.
echo     Aberto uma vez, fica aberto (fica salvo).
echo   - O chefe do fundo, vencido, nao nasce de novo.
echo   - Nenhum bicho nasce perto da entrada: da para olhar a gruta antes.
echo.
echo   [1]  Santuario das Raizes             Valeclaro   fungos e larvas
echo   [2]  Observatorio das Mares Afogadas  Valeclaro   afogados e coral
echo   [3]  Necropole das Areias Cantantes   Ambar       ossadas
echo   [4]  Forja sob a Geleira              Fiordes     geleiformes e espiritos
echo   [5]  Cidadela do Coracao de Cinza     Veu Rubro   igneos, wyrms, colosso
echo.
echo   [8]  Fotos do bau (fechado e aberto) e da sala do chefe das cinco
echo.
echo   [9]  Conferencia automatica: o jogo anda ate um bicho de cada masmorra,
echo        abre a preparacao, comeca a batalha e diz se deu certo
echo.
echo   [0]  Sair
echo.
set /p ESCOLHA=  Qual?

if "%ESCOLHA%"=="1" set LUGAR=santuario_raizes& goto ABRIR
if "%ESCOLHA%"=="2" set LUGAR=observatorio_mares& goto ABRIR
if "%ESCOLHA%"=="3" set LUGAR=necropole_areias& goto ABRIR
if "%ESCOLHA%"=="4" set LUGAR=forja_geleira& goto ABRIR
if "%ESCOLHA%"=="5" set LUGAR=cidadela_cinza& goto ABRIR
if "%ESCOLHA%"=="8" goto FOTOS
if "%ESCOLHA%"=="9" goto CONFERIR
if "%ESCOLHA%"=="0" goto FIM
goto MENU

:ABRIR
echo.
echo   Abrindo %LUGAR%...
%GODOT% --path . scenes/tactics/TacticsScene.tscn -- --demo-tela vila --demo-vila %LUGAR%
if errorlevel 1 (
  echo.
  echo   Nao consegui abrir. Confira se o Godot 4.7.2 esta instalado e
  echo   acessivel pelo terminal ^(digite: godot --version^).
  pause
)
goto MENU

:FOTOS
echo.
%GODOT% --path . --script res://tools/FotoMasmorra.gd -- capturas/masmorra
echo.
echo   As fotos ficam em capturas\masmorra.
pause
goto MENU

:CONFERIR
echo.
for %%M in (santuario_raizes observatorio_mares necropole_areias forja_geleira cidadela_cinza) do (
  echo   --- %%M
  %GODOT% --path . --script res://tools/ConfereEncontro.gd -- --demo-tela vila --demo-vila %%M 2>nul | findstr /C:"  ok" /C:"FALHA" /C:"ENCONTRO"
)
echo.
echo   As fotos de cada etapa ficam em capturas\encontro.
pause
goto MENU

:FIM
