@echo off
chcp 65001 >nul
setlocal enabledelayedexpansion
title Cronicas de Aurethis - conferir as mudancas
cd /d "%~dp0.."

rem ---------------------------------------------------------------------------
rem  Conferencia das mudancas de 11 e 12/09/2026.
rem
rem  Cada opcao responde UMA pergunta, e a pergunta esta escrita no menu - o
rem  numero sozinho nao diz o que se olha. As folhas saem em capturas\_layout e
rem  abrem sozinhas no fim.
rem
rem  O que AINDA NAO esta aqui, porque ainda nao existe: o traco Corte Seguinte
rem  da Niwa (em construcao) e as rodas de Thauan, Tico e Vicent.
rem
rem  Sem acento neste arquivo, como nos outros: cmd com chcp 65001 nao e
rem  confiavel com acento em `echo` nem em argumento.
rem ---------------------------------------------------------------------------

set "GODOT=godot"
where godot >nul 2>&1 || set "GODOT=%LOCALAPPDATA%\Microsoft\WinGet\Links\godot.exe"

:MENU
cls
echo.
echo   ================================================================
echo    CRONICAS DE AURETHIS - conferir as mudancas de 11 e 12/09
echo   ================================================================
echo.
echo    [1]  As sete suites de teste                  (~6 min)
echo         Deve dar 1373 e ZERO falhas.
echo.
echo    [2]  O BILL aparece? O retrato do RONIN e o rosto?   (~1 min)
echo         Folha do elenco: os dezesseis, com retrato e poses.
echo.
echo    [3]  VICENT e LUCCA olham para onde sao mandados?    (~1 min)
echo         Os dezesseis nas quatro direcoes, lado a lado.
echo.
echo    [4]  As PERNAS andam? Andar e correr sao diferentes? (~2 min)
echo         Folha da passada e a medicao por dentro do ciclo.
echo.
echo    [5]  LEO paladino e NIWA samurai?             (~1 min)
echo         O que mudou neles e onde conferir, ja sem boneco gerado.
echo.
echo    [6]  A FICHA dos dezesseis, em numeros        (~30 s)
echo         O que cada um vira em campo - nao o que o arquivo diz.
echo.
echo    [7]  JOGAR, com o roteiro do que olhar
echo         Camera, pernas, direcao, troca de personagem e as
echo         habilidades novas de cada classe.
echo.
echo    [8]  Simulacao de 40 batalhas                 (~3 min)
echo         Quanto o grupo vence, depois das classes novas.
echo.
echo    [0]  Sair
echo.
set "OP="
set /p "OP=   Escolha: "

if "%OP%"=="1" goto SUITES
if "%OP%"=="2" goto ELENCO
if "%OP%"=="3" goto DIRECAO
if "%OP%"=="4" goto PERNAS
if "%OP%"=="5" goto LEO
if "%OP%"=="6" goto FICHA
if "%OP%"=="7" goto JOGAR
if "%OP%"=="8" goto SIMULACAO
if "%OP%"=="0" exit /b 0
goto MENU

rem ---------------------------------------------------------------------------
:SUITES
cls
echo.
echo   As sete suites. Cada uma termina com "N passou, M falhou".
echo   Qualquer FALHA aparece no texto com o nome do que falhou.
echo.
for %%S in (TacticsTests ProgressionTests BalancoTests CenariosTests Tests InvocacoesTests AnimacoesTests) do (
  echo   ---------------- %%S ----------------
  "%GODOT%" --headless --path . res://tests/%%S.tscn 2>nul | findstr /C:"passou" /C:"FALHA"
  echo.
)
echo   Esperado em 17/09: 434 + 344 + 59 + 449 + 37 + 32 + 18 = 1373, sem falha.
echo   A AnimacoesTests entrou nesta lista hoje: e ela que pega quando um
echo   desenho de habilidade deixa de bater com o que a habilidade faz.
echo   Se aparecer um numero diferente com zero falhas, alguem acrescentou
echo   teste - o que importa e o ZERO.
echo.
pause
goto MENU

rem ---------------------------------------------------------------------------
:ELENCO
cls
echo.
echo   Gerando a folha do elenco...
echo.
"%GODOT%" --headless --path . res://tools/FolhaElenco.tscn >nul 2>&1
echo   O que olhar. Cada linha e um heroi; a primeira coluna e o RETRATO.
echo.
echo     - BILL (linha 2): inteiro, com contorno. Antes 40%% do desenho
echo       dele sumia no jogo e ele ficava invisivel no campo.
echo     - RONIN (linha 13): o retrato e o ROSTO dele. Antes era uma
echo       tira vertical da lanca.
echo     - RONIN, ultima coluna (magia): sem caixa azul-escura atras.
echo.
echo   Aviso honesto: a pose de PERFIL do Bill continua esburacada. Isso
echo   e a arte de origem, nao o jogo - vai para o pedido de arte.
echo.
rem A folha e gravada na pasta de dados do Godot, cujo nome tem acento.
rem O curinga evita escrever o acento aqui.
for /d %%D in ("%APPDATA%\Godot\app_userdata\Cr*nicas de Aurethis") do (
  if exist "%%D\folha_elenco.png" start "" "%%D\folha_elenco.png"
)
pause
goto MENU

rem ---------------------------------------------------------------------------
:DIRECAO
cls
echo.
echo   Gerando a folha de direcoes...
echo.
"%GODOT%" --headless --path . res://tools/FolhaFacing.tscn 2>nul | findstr /C:"linha"
echo.
echo   Colunas: ESQUERDA, DIREITA, COSTAS, FRENTE. A regra: o desenho da
echo   coluna 1 olha para a esquerda e o da coluna 2 para a direita.
echo.
echo     - VICENT (linha 16) e LUCCA (linha 8): eram os dois que olhavam
echo       para o lado contrario. As folhas deles vieram desenhadas ao
echo       contrario das outras catorze; o jogo agora endireita na carga.
echo.
if exist "capturas\_layout\facing.png" start "" "capturas\_layout\facing.png"
pause
goto MENU

rem ---------------------------------------------------------------------------
:PERNAS
cls
echo.
echo   De quem? Alan Bill Bradesko Gabideus Juka Kobbin Lu Lucca
echo            MV Niwa Reger Ronin Thauan Tico Vicent
echo   (o Leo fica fora desta lista so porque o nome dele tem acento)
echo.
set "QUEM="
set /p "QUEM=   Nome (Enter para Lu): "
if "%QUEM%"=="" set "QUEM=Lu"
echo.
echo   --- CAMINHADA: rota de 3 casas ---
"%GODOT%" --headless --path . res://tools/MedirCaminhada.tscn -- --quem %QUEM% --casas 3 2>nul | findstr /C:"[%QUEM%"
echo.
echo   --- CORRIDA: rota de 6 casas ---
"%GODOT%" --headless --path . res://tools/MedirCaminhada.tscn -- --quem %QUEM% --casas 6 2>nul | findstr /C:"[%QUEM%"
echo.
echo   A primeira linha de cada bloco tem de dizer CAMINHADA e CORRIDA.
echo   O numero que importa e "imagens distintas": se os dois modos derem
echo   o mesmo, a corrida nao existe. Lu da 5 andando e 3 correndo.
echo.
echo   Gerando a folha da passada...
"%GODOT%" --headless --path . res://tools/FolhaPassada.tscn -- --quem %QUEM% >nul 2>&1
echo.
echo   Na folha: as duas pernas abrem para fora e voltam. Os oito quadros
echo   tem a MESMA altura - ate hoje dois deles saiam como um boneco
echo   pequeno no canto, e o defeito era da folha, nao do jogo.
echo.
if exist "capturas\_layout\passada_perfil.png" start "" "capturas\_layout\passada_perfil.png"
if exist "capturas\_layout\passada_frente.png" start "" "capturas\_layout\passada_frente.png"
pause
goto MENU

rem ---------------------------------------------------------------------------
:LEO
cls
echo.
echo   A folha de aderecos do boneco GERADO foi eliminada em 13/09/2026:
echo   heroi e morador so aparecem com arte desenhada. Confira LEO e NIWA
echo   pela folha do elenco (opcao 2).
echo.
echo   O resto se confere jogando (opcao 7) ou na rede (P):
echo     LEO: espada longa, Luz, assinatura Ronda do Juramento.
echo     NIWA: katana, assinatura Vento Cortante, agora FISICA.
echo.
pause
goto MENU

rem ---------------------------------------------------------------------------
:FICHA
cls
echo.
"%GODOT%" --headless --path . res://tools/Ficha.tscn 2>nul | findstr /V /C:"Godot Engine" /C:"ERROR" /C:"WARNING" /C:"   at:"
echo.
echo   Numeros para bater:
echo     - KOBBIN: MAT 37. Quase se decidiu o papel dele achando que era 6.
echo     - NIWA: ATQ 44 e MAT 23 - uma guerreira, nao uma maga.
echo     - LEO: o maior HP e a maior DEF do elenco.
echo.
pause
goto MENU

rem ---------------------------------------------------------------------------
:JOGAR
cls
echo.
echo   ================================================================
echo    O QUE OLHAR JOGANDO
echo   ================================================================
echo.
echo    Controles: Setas mover ^| Enter confirmar ^| Esc voltar ^| P rede
echo.
echo    1. A CAMERA NAO GIRA. Quem vira e o personagem.
echo.
echo    2. AS PERNAS. Ande tres casas (caminhada) e depois quatro ou
echo       mais (corrida). Os dois tem de parecer diferentes.
echo.
echo    3. O VICENT no fim do turno. Mande olhar para a esquerda: ele
echo       tem de olhar para a esquerda. Idem para a direita.
echo.
echo    4. TROQUE DE PERSONAGEM (menu da unidade, "Trocar") e confira:
echo       - BILL: aparece inteiro em campo.
echo       - LEO: use "Lamina Arremessada" - os inimigos passam a ir
echo         nele. E a provocacao, que o jogo nao tinha.
echo       - KOBBIN: o ataque comum e fisico, com o megafone.
echo       - NIWA: o Vento Cortante sai fisico - bate bem mais forte que
echo         a magia de gelo que era.
echo.
echo    5. APERTE P e leia as habilidades novas de cada classe:
echo       - LUCCA: dezesseis invocacoes (Duende, Perun e Aion no lugar
echo         dos tres nomes da Square). O menu dele ROLA.
echo       - KOBBIN (Orador), LEO (Paladino), LU (Ladina),
echo         MV (Cavaleira Sagrada), REGER (White Mage), RONIN (Lancer).
echo       - MV: assinatura Luz de Amparo, traco Guarda Estendida.
echo.
echo    6. No ACAMPAMENTO, o retrato do RONIN e o rosto dele.
echo.
pause
"%GODOT%" --path .
goto MENU

rem ---------------------------------------------------------------------------
:SIMULACAO
cls
echo.
echo   Rodando 40 batalhas sem interface. Demora alguns minutos.
echo.
"%GODOT%" --headless --path . res://tools/Simulacao.tscn -- --n 40 2>nul | findstr /V /C:"ERROR" /C:"WARNING" /C:"   at:"
echo.
echo   Referencia: antes das classes novas o grupo vencia 85%% das
echo   batalhas. Uma diferenca grande para cima ou para baixo e sinal de
echo   balanco a olhar - nao e defeito por si so.
echo.
pause
goto MENU
