@echo off
chcp 65001 >nul
title Cronicas de Aurethis - Masmorras
cd /d "%~dp0.."

rem Abre uma das cinco masmorras direto, sem passar pelo mapa-mundi.
rem
rem E para conferir os BICHOS: eles andam pela gruta, veem o grupo a quatro
rem casas e vem atras. Encostar num bicho (voce nele ou ele em voce) abre a
rem tela de preparacao, e a batalha que sai dali e contra o grupo daquele bicho,
rem no campo daquela masmorra. Depois da luta o jogo volta ao mapa-mundi.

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
echo   O QUE CONFERIR
echo   - A gruta e fechada: paredao de rocha manchada nos lados, escuro
echo     nas bordas, e a cor da regiao (verde, areia, azul ou vermelha).
echo   - Os bichos andam sozinhos. Chegue a 4 casas de um e ele vem atras.
echo   - Encostar num bicho abre a PREPARACAO da batalha. Confirme e a luta
echo     comeca contra o grupo daquele bicho.
echo   - Nenhum bicho nasce perto da entrada: da para olhar a gruta antes.
echo.
echo   [1]  Santuario das Raizes             Valeclaro   fungos e larvas
echo   [2]  Observatorio das Mares Afogadas  Valeclaro   afogados e coral
echo   [3]  Necropole das Areias Cantantes   Ambar       ossadas
echo   [4]  Forja sob a Geleira              Fiordes     geleiformes e espiritos
echo   [5]  Cidadela do Coracao de Cinza     Veu Rubro   igneos, wyrms, colosso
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
