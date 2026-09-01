@echo off
chcp 65001 >nul
setlocal enabledelayedexpansion
cd /d "%~dp0"

rem ---------------------------------------------------------------------------
rem  Cronicas de Aurethis - roteiro de teste
rem
rem  Feito para a conferencia do cliente. Cada opcao responde UMA pergunta, e
rem  a pergunta esta escrita no menu - o numero sozinho nao diz o que se olha.
rem ---------------------------------------------------------------------------

set "GODOT=godot"
where godot >nul 2>&1 || set "GODOT=%LOCALAPPDATA%\Microsoft\WinGet\Links\godot.exe"

:MENU
cls
echo.
echo   ================================================================
echo    CRONICAS DE AURETHIS - o que esta pronto para conferir
echo   ================================================================
echo.
echo    [1]  Rodar as cinco suites de teste          (~2 min)
echo         Deve dar 1124 e zero falhas.
echo.
echo    [2]  Folha de POLIMENTO dos 16               (~1 min)
echo         Os pes batem na linha? A altura fecha? O contorno esta limpo?
echo         A Vicent sai 5,6%% mais baixa de perfil - e a pose, nao o corte.
echo.
echo    [3]  Folha de ANIMACAO dos 16                (~1 min)
echo         Conta as IMAGENS de verdade, nao as poses da tabela.
echo         Antes: magia 2, dano 1, vitoria 1.  Agora: 4, 2 e 2.
echo.
echo    [4]  Folha do ELENCO                         (~1 min)
echo         Os dezesseis lado a lado, para julgar silhueta e paleta.
echo.
echo    [5]  ABRIR O JOGO
echo         Uma batalha de verdade. O que olhar esta na tela seguinte.
echo.
echo    [6]  Simulacao de 40 batalhas sem interface  (~3 min)
echo         Conta o que a IA ESCOLHE. E aqui que se ve se uma habilidade
echo         existe no papel e nunca acontece em campo.
echo.
echo    [7]  Outras folhas: ARMAS e POSES DE EVENTO
echo         As doze armas equipaveis; e erra / corre / sobe / cai.
echo.
echo    [0]  Sair
echo.
set /p "OP=   Escolha: "

if "%OP%"=="1" goto TESTES
if "%OP%"=="2" goto POLIMENTO
if "%OP%"=="3" goto ANIMACAO
if "%OP%"=="4" goto ELENCO
if "%OP%"=="5" goto JOGO
if "%OP%"=="6" goto SIMULACAO
if "%OP%"=="7" goto OUTRAS
if "%OP%"=="0" exit /b 0
goto MENU

rem ---------------------------------------------------------------------------
:TESTES
cls
echo.
echo   As cinco suites. Cada uma imprime "N passou, M falhou" no fim.
echo   Qualquer FALHA aparece em vermelho no texto, com o nome do que falhou.
echo.
for %%S in (TacticsTests ProgressionTests BalancoTests CenariosTests Tests) do (
  echo   ---------------- %%S ----------------
  "%GODOT%" --headless --path . res://tests/%%S.tscn
  echo.
)
echo.
echo   Somando as cinco: o esperado e 1124 e ZERO falhas.
pause
goto MENU

rem ---------------------------------------------------------------------------
:POLIMENTO
cls
echo.
echo   Gerando a folha de polimento (perfil, ampliada 5x)...
echo.
"%GODOT%" --headless --path . res://tools/FolhaPolimento.tscn -- --vista perfil --zoom 5
echo.
echo   Abrindo. O que olhar:
echo     - a linha horizontal e o chao: os dezesseis pisam nela
echo     - a altura das cabecas: fecham, MENOS a Vicent
echo     - o contorno: sem cacos soltos e sem franja de compressao
echo.
if exist "capturas\folha_polimento.png" start "" "capturas\folha_polimento.png"
pause
goto MENU

rem ---------------------------------------------------------------------------
:ANIMACAO
cls
echo.
echo   Gerando a folha de animacao...
echo.
"%GODOT%" --headless --path . res://tools/FolhaGolpe.tscn -- --vista perfil --zoom 4
echo.
echo   O texto acima conta, por heroi, quantas IMAGENS distintas cada gesto
echo   tem. O esperado agora:
echo.
echo       golpe    2/5   (esperado - cinco tempos, duas celulas de arte)
echo       magia    4/4
echo       dano     2/2
echo       vitoria  2/2
echo.
echo   "golpe 2/5" NAO e defeito: a animacao e de quadro segurado.
echo   O que era defeito, e sumiu, era dano 1 e vitoria 1.
echo.
if exist "capturas\folha_golpe.png" start "" "capturas\folha_golpe.png"
pause
goto MENU

rem ---------------------------------------------------------------------------
:ELENCO
cls
echo.
"%GODOT%" --headless --path . res://tools/FolhaElenco.tscn
echo.
if exist "capturas\folha_elenco.png" start "" "capturas\folha_elenco.png"
pause
goto MENU

rem ---------------------------------------------------------------------------
:JOGO
cls
echo.
echo   ================================================================
echo    O QUE OLHAR NESTA BATALHA
echo   ================================================================
echo.
echo    1. GANHE a batalha e olhe a comemoracao.
echo       Antes era um boneco parado tres segundos. Agora ele ergue,
echo       assenta duas vezes e sustenta.
echo.
echo    2. LEVE dano e olhe a reacao.
echo       Antes o "segundo quadro mais brando" era o primeiro de novo.
echo.
echo    3. Deixe um GUARDIAO DE PEDRA inimigo sem ninguem ao alcance.
echo       Ele agora se blinda. Antes a habilidade estava no menu dele e
echo       era escolhida zero vezes em 40 batalhas.
echo.
echo    4. No ACAMPAMENTO, abra a arvore de habilidades de alguem.
echo       Agora e a arvore DAQUELA PESSOA, nao mais a roda generica de
echo       tres trilhas. Troque de personagem e confira que a arvore muda.
echo       Compre nos e olhe a ficha: os numeros e as habilidades mudam.
echo.
echo    5. No ACAMPAMENTO, clique em "Mapa do mundo".
echo       Botao novo, AO LADO de "Comecar a batalha" e nao no lugar dele.
echo       Escolha uma regiao: a batalha acontece no campo que voce clicou.
echo       Esc no mapa devolve ao acampamento.
echo.
pause
"%GODOT%" --path .
goto MENU

rem ---------------------------------------------------------------------------
:SIMULACAO
cls
echo.
echo   Rodando 40 batalhas sem interface. Demora alguns minutos.
echo   No fim sai a contagem do que a IA OFERECEU e do que ela ESCOLHEU.
echo   Habilidade com "oferecida N, escolhida 0" e habilidade que nao existe
echo   na pratica.
echo.
"%GODOT%" --headless --path . res://tools/Simulacao.tscn
echo.
pause
goto MENU

rem ---------------------------------------------------------------------------
:OUTRAS
cls
echo.
echo   As doze armas equipaveis...
"%GODOT%" --headless --path . res://tools/FolhaArmas.tscn
if exist "capturas\folha_armas.png" start "" "capturas\folha_armas.png"
echo.
echo   As poses de evento - erra, corre, sobe, cai...
"%GODOT%" --headless --path . res://tools/FolhaEventos.tscn
if exist "capturas\folha_eventos.png" start "" "capturas\folha_eventos.png"
echo.
pause
goto MENU
