@echo off
chcp 65001 >nul
title Cronicas de Aurethis - testar batalha, mapa e vilas
cd /d "%~dp0.."

rem Um so atalho para testar as tres partes do jogo: batalha, mapa-mundi e
rem andar nas vilas (e o Porto das Velas). Cada opcao abre o Godot e, ao fechar
rem a janela do jogo, volta para este menu.
rem
rem As opcoes 2 a 4 entram direto na tela pedida e usam um save de teste
rem (loadout_demo.json) que recomeca do zero a cada abertura: o save de verdade
rem so muda na opcao 1. A opcao 5 e a cena do Porto das Velas, separada do jogo:
rem os oito testes pedidos pelo Codex passaram em 15/09/2026 (79 verificacoes,
rem GIFs em capturas\porto).

set GODOT=godot
where /q godot || set GODOT="%LOCALAPPDATA%\Microsoft\WinGet\Links\godot.exe"

:MENU
cls
echo.
echo   Cronicas de Aurethis - testar
echo   -----------------------------
echo.
echo   [1]  Jogo completo    acampamento, quem vai, batalha, mapa, vilas
echo   [2]  Batalha direta   Lu, Thauan, Alan, Gabideus e Lucca
echo   [3]  Mapa do mundo    as 4 regioes pintadas pelo Codex
echo   [4]  Andar numa vila  escolher o povoado
echo   [5]  Porto das Velas  sete destinos, 16 herois e 20 moradores
echo.
echo   [0]  Sair
echo.
set ESCOLHA=
set /p ESCOLHA=  Qual?

if "%ESCOLHA%"=="1" goto JOGO
if "%ESCOLHA%"=="2" goto BATALHA
if "%ESCOLHA%"=="3" goto MUNDO
if "%ESCOLHA%"=="4" goto VILAS
if "%ESCOLHA%"=="5" goto PORTO
if "%ESCOLHA%"=="0" goto FIM
goto MENU

:JOGO
cls
echo.
echo   Jogo completo
echo   -------------
echo   Acampamento: setas escolhem, C campo/banco, R rede de habilidades,
echo   A trocar arma, M mapa do mundo, B comecar.
echo   Antes da batalha aparece so quem vai. Enter comeca, Esc volta.
echo.
call :BATALHA_TECLAS
%GODOT% --path . scenes/tactics/TacticsScene.tscn
goto DEPOIS

:BATALHA
cls
echo.
echo   Batalha direta
echo   --------------
call :BATALHA_TECLAS
%GODOT% --path . scenes/tactics/TacticsScene.tscn -- --grupo Lu,Thauan,Alan,Gabideus,Lucca
goto DEPOIS

:MUNDO
cls
echo.
echo   Mapa do mundo
echo   -------------
echo   Q / E trocam a regiao do mapa. Clique no lado direito: vila, batalha
echo   ou viajar. Esc volta.
echo.
%GODOT% --path . scenes/tactics/TacticsScene.tscn -- --demo-tela mundo
goto DEPOIS

:VILAS
cls
echo.
echo   Andar numa vila
echo   ---------------
echo   Setas / WASD andar, Enter falar, Esc sair da vila.
echo.
echo   Costa de Valeclaro               Escarpas de Ambar
echo   [1]  Porto das Velas             [5]  Oasis de Tamara
echo   [2]  Campina do Sol              [6]  Pedra Clara
echo   [3]  Pomar Alto                  [7]  Terracos da Nascente
echo   [4]  Aguas Claras                [8]  Passo das Caravanas
echo.
echo   Coroa dos Fiordes                Caldeiras do Veu Rubro
echo   [9]  Porto da Aurora             [13] Enxofre Baixo
echo   [10] Pinho Branco                [14] Terracos da Cinza
echo   [11] Aguas de Bruma              [15] Lago de Vidro
echo   [12] Veio de Ferro               [16] Sentinela Rubra
echo.
echo   [0]  Voltar
echo.
set VILA=
set /p VILA=  Qual?
if "%VILA%"=="1" set VILA=selane_docas& goto ABRIR_VILA
if "%VILA%"=="2" set VILA=ravena_praca& goto ABRIR_VILA
if "%VILA%"=="3" set VILA=pomar_alto& goto ABRIR_VILA
if "%VILA%"=="4" set VILA=aguas_claras& goto ABRIR_VILA
if "%VILA%"=="5" set VILA=oasis_tamara& goto ABRIR_VILA
if "%VILA%"=="6" set VILA=pedra_clara& goto ABRIR_VILA
if "%VILA%"=="7" set VILA=terracos_nascente& goto ABRIR_VILA
if "%VILA%"=="8" set VILA=marcos_posto& goto ABRIR_VILA
if "%VILA%"=="9" set VILA=porto_aurora& goto ABRIR_VILA
if "%VILA%"=="10" set VILA=pinho_branco& goto ABRIR_VILA
if "%VILA%"=="11" set VILA=aguas_bruma& goto ABRIR_VILA
if "%VILA%"=="12" set VILA=corvan_bocamina& goto ABRIR_VILA
if "%VILA%"=="13" set VILA=enxofre_baixo& goto ABRIR_VILA
if "%VILA%"=="14" set VILA=terracos_cinza& goto ABRIR_VILA
if "%VILA%"=="15" set VILA=lago_de_vidro& goto ABRIR_VILA
if "%VILA%"=="16" set VILA=kernvalt_guarda& goto ABRIR_VILA
if "%VILA%"=="0" goto MENU
goto VILAS
:ABRIR_VILA
%GODOT% --path . scenes/tactics/TacticsScene.tscn -- --demo-tela vila --demo-vila %VILA%
goto DEPOIS

:PORTO
cls
echo.
echo   Porto das Velas
echo   ---------------
echo   Setas / WASD andar, E porta, 1 a 7 ir a um destino, Tab trocar heroi,
echo   N moradores, F efeitos, Esc sair.
echo.
%GODOT% --path . res://scenes/previews/PortoContinuo.tscn
goto DEPOIS

:BATALHA_TECLAS
echo   Batalha:
echo     Setas       andar com o heroi da vez, casa a casa, so na area azul
echo     Enter/Esc   abre o menu de acoes (canto superior direito)
echo     No menu     setas escolhem, Enter confirma, Esc volta a andar
echo     Shift+setas mexe a camera, roda do mouse aproxima
echo.
exit /b

:DEPOIS
if errorlevel 1 (
  echo.
  echo   Nao consegui abrir. Confira se o Godot 4.7.2 esta instalado e
  echo   acessivel pelo terminal ^(digite: godot --version^).
  pause
)
goto MENU

:FIM
