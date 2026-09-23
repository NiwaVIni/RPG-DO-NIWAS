@echo off
chcp 65001 >nul
setlocal enabledelayedexpansion
title Cronicas de Aurethis - testar a rodada de 22/09
cd /d "%~dp0.."

rem ---------------------------------------------------------------------------
rem  A rodada que o cliente pediu em 22/09/2026, numa ordem so: caminhada sem
rem  deslizar, mapa-mundi andado, masmorra explorada, cidade densa, tabuleiro
rem  de esferas, inventario com tres slots, loja e o Lucca so com invocacoes.
rem
rem  Sem acento neste arquivo: cmd com chcp 65001 nao e confiavel com acento em
rem  `echo` nem em argumento.
rem ---------------------------------------------------------------------------

set "GODOT=godot"
where godot >nul 2>&1 || set "GODOT=%LOCALAPPDATA%\Microsoft\WinGet\Links\godot.exe"

:MENU
cls
echo.
echo   ================================================================
echo    CRONICAS DE AURETHIS - a rodada de 22/09
echo   ================================================================
echo.
echo    NUMEROS
echo    [1]  As sete suites de teste                      (~15 min)
echo         Em 23/09 deu 468+375+114+500+37+35+18 = 1547, ZERO falhas.
echo    [2]  Medida da caminhada: todo mundo anda de verdade a 60 fps
echo         e a maquina mede se o pe desliza                (~2 min)
echo.
echo    ANDAR E CORRER
echo    [3]  Andar e correr numa vila (voce joga)
echo    [4]  Desfile: os 16 herois andando lado a lado
echo.
echo    MUNDO
echo    [5]  Mapa-mundi ANDADO: sem clique, o boneco anda
echo    [6]  Masmorra explorada: salas, baus, patrulha e chefe
echo    [7]  Cidade densa: ruas estreitas, becos e praca
echo.
echo    FICHA E PROGRESSAO
echo    [8]  Tabuleiro de esferas: AP, passos e nos que acendem
echo    [9]  Acampamento: equipar Arma, Armadura e Acessorio
echo    [10] Lucca: so as 16 invocacoes e o Atacar
echo.
echo    BATALHA
echo    [11] Chefe com o segundo padrao abaixo de metade da vida
echo    [12] Moeda e espolio ao fim da batalha
echo.
echo    [0]  Sair
echo.
set "OP="
set /p "OP=   Escolha: "

if "%OP%"=="1" goto SUITES
if "%OP%"=="2" goto MEDIDA
if "%OP%"=="3" goto ANDAR
if "%OP%"=="4" goto DESFILE
if "%OP%"=="5" goto MUNDO
if "%OP%"=="6" goto MASMORRA
if "%OP%"=="7" goto CIDADE
if "%OP%"=="8" goto ESFERAS
if "%OP%"=="9" goto EQUIPAR
if "%OP%"=="10" goto LUCCA
if "%OP%"=="11" goto CHEFE
if "%OP%"=="12" goto ESPOLIO
if "%OP%"=="0" exit /b 0
goto MENU

rem ---------------------------------------------------------------------------
:SUITES
cls
echo.
echo   As sete suites. Cada uma termina com "N passou, M falhou".
echo   Se o numero mudar e as falhas forem ZERO, foi teste novo que entrou.
echo.
for %%S in (TacticsTests ProgressionTests BalancoTests CenariosTests Tests InvocacoesTests AnimacoesTests) do (
  echo   ---------------- %%S ----------------
  "%GODOT%" --headless --path . res://tests/%%S.tscn 2>nul | findstr /C:"passou" /C:"FALHA"
  echo.
)
pause
goto MENU

rem ---------------------------------------------------------------------------
:MEDIDA
cls
echo.
echo   A maquina faz TODO MUNDO andar de verdade a 60 quadros por segundo e
echo   mede, quadro a quadro, se o pe escorrega no chao.
echo.
echo   O que olhar no fim: a conta de unidades e ZERO falha na caminhada.
echo   O --fixed-fps 60 nao e enfeite: sem ele o relogio e o do computador
echo   e a medida sai diferente a cada vez.
echo.
pause
"%GODOT%" --headless --path . --fixed-fps 60 res://tools/ConfereCaminhada.tscn 2>nul
echo.
pause
goto MENU

rem ---------------------------------------------------------------------------
:ANDAR
cls
echo.
echo   Voce joga numa vila. O QUE OLHAR - era a sua queixa principal:
echo.
echo     - o pe NAO desliza: a passada casa com a distancia andada;
echo     - o ciclo tem oito quadros (contato, recuo, passagem, elevacao);
echo     - o corpo sobe e desce de leve, e os bracos vao ao contrario
echo       das pernas;
echo     - SEGURE a seta: depois de uma casa o grupo passa a CORRER, com
echo       ciclo proprio, e nao com a caminhada acelerada;
echo     - solte a seta: tem um quadro de freio antes de parar.
echo.
echo   Os herois ainda usam as folhas de 4 quadros de hoje; os 8 quadros
echo   desenhados estao com o Codex. Nos bichos ja da para ver os 8.
echo.
pause
"%GODOT%" --path . -- --demo-tela vila --demo-vila pomar_alto
goto MENU

rem ---------------------------------------------------------------------------
:DESFILE
cls
echo.
echo   Os 16 herois andando lado a lado, para comparar um com o outro.
echo   Ninguem pode deslizar, e ninguem pode andar mais rapido que a passada.
echo.
pause
"%GODOT%" --path . res://tools/DesfileCaminhada.tscn
goto MENU

rem ---------------------------------------------------------------------------
:MUNDO
cls
echo.
echo   MAPA-MUNDI ANDADO. Acabou o clique nas linhas entre cidades.
echo.
echo   Setas / WASD / controle   andar pelo mapa
echo   Enter                     entrar no lugar onde voce parou
echo   Esc                       voltar
echo.
echo   O QUE CONFERIR
echo   - o boneco do heroi anda pela pintura do mapa;
echo   - cidade e masmorra sao pontos: chegue perto e confirme;
echo   - a barca e o salvo-conduto continuam mandando aonde da para ir;
echo   - a provisao NAO e mais gasta para viajar (decisao sua de hoje).
echo.
pause
"%GODOT%" --path . -- --demo-tela mundo --mundo-livre
goto MENU

rem ---------------------------------------------------------------------------
:MASMORRA
cls
echo.
echo   Setas / WASD andar   Enter lutar ou abrir bau   Esc sair
echo.
echo   O QUE CONFERIR
echo   - planta com salas, corredores, bifurcacoes e sala do chefe no fundo;
echo   - uns bichos guardam parados, outros patrulham uma rota;
echo   - chegue a 4 casas de um que anda e ele vem atras;
echo   - encostar OU apertar Enter de frente comeca a batalha NO PROPRIO
echo     mapa; vencida, o grupo volta para a mesma casa e o bicho some;
echo   - os 4 baus abrem com Enter e ficam abertos;
echo   - nenhum bicho nasce perto da entrada.
echo.
echo    [1] Santuario das Raizes      [2] Observatorio das Mares
echo    [3] Necropole das Areias      [4] Forja sob a Geleira
echo    [5] Cidadela do Coracao de Cinza
echo.
set "MA="
set /p "MA=   Qual? "
if "%MA%"=="1" set "LUGAR=santuario_raizes"
if "%MA%"=="2" set "LUGAR=observatorio_mares"
if "%MA%"=="3" set "LUGAR=necropole_areias"
if "%MA%"=="4" set "LUGAR=forja_geleira"
if "%MA%"=="5" set "LUGAR=cidadela_cinza"
if not defined LUGAR goto MENU
"%GODOT%" --path . -- --demo-tela vila --demo-vila %LUGAR%
set "LUGAR="
goto MENU

rem ---------------------------------------------------------------------------
:CIDADE
cls
echo.
echo   CIDADE DENSA, no padrao de Arc the Lad III.
echo.
echo   O QUE CONFERIR
echo   - rua estreita, do tamanho de uma casa, e becos entre elas;
echo   - casas coladas, com telhado em duas alturas;
echo   - praca no meio;
echo   - barril, caixa, banca e lampiao pela rua;
echo   - o jeito da cidade continua o mesmo: futurista com medieval.
echo.
echo    [1] Pomar Alto     [2] Ravena     [3] Porto Aurora     [4] Oasis de Tamara
echo.
set "CI="
set /p "CI=   Qual? "
if "%CI%"=="1" set "VI=pomar_alto"
if "%CI%"=="2" set "VI=ravena_praca"
if "%CI%"=="3" set "VI=porto_aurora"
if "%CI%"=="4" set "VI=oasis_tamara"
if not defined VI goto MENU
"%GODOT%" --path . -- --demo-tela vila --demo-vila %VI%
set "VI="
goto MENU

rem ---------------------------------------------------------------------------
:ESFERAS
cls
echo.
echo   TABULEIRO DE ESFERAS, no lugar do ponto por nivel.
echo.
echo   O QUE CONFERIR
echo   - a batalha da AP, e o AP vira PASSOS no tabuleiro;
echo   - andar pelo tabuleiro NAO acende nada: o no so acende gastando
echo     uma esfera do tipo dele (forca, magia, defesa, velocidade,
echo     habilidade);
echo   - o caminho de cada heroi e o dele, e nao muda;
echo   - o save antigo continua abrindo: o ponto guardado virou passo.
echo.
pause
"%GODOT%" --path . -- --demo-tela rede --demo-quem Bradesko
goto MENU

rem ---------------------------------------------------------------------------
:EQUIPAR
cls
echo.
echo   No acampamento, abra a ficha de um heroi.
echo.
echo   O QUE CONFERIR
echo   - tres encaixes: Arma, Armadura e Acessorio;
echo   - ao escolher uma peca, a tela mostra a ficha ANTES e DEPOIS, com o
echo     que sobe e o que desce;
echo   - a bolsa separa consumivel, item-chave e equipamento.
echo.
pause
"%GODOT%" --path . -- --demo-tela acampamento
goto MENU

rem ---------------------------------------------------------------------------
:LUCCA
cls
echo.
echo   O kit do Lucca tem que ter SO as 16 invocacoes e o Atacar.
echo   Nenhuma outra habilidade, nem no menu da batalha nem no tabuleiro.
echo   Os nos de ATRIBUTO continuam (decisao sua): sem eles ele nao teria
echo   Anima para pagar as proprias invocacoes.
echo.
pause
"%GODOT%" --path . -- --grupo Lucca,Reger,Niwa,Alan
goto MENU

rem ---------------------------------------------------------------------------
:CHEFE
cls
echo.
echo   A maquina joga os dois lados; voce assiste.
echo.
echo   O QUE CONFERIR
echo   - acima da metade da vida o chefe usa a assinatura dele no grupo;
echo   - abaixo da metade ele MUDA: passa a mirar quem cura e a fechar a
echo     guarda. Sao dois atos no mesmo encontro.
echo.
echo    [1] O Cantor de Pedra    [2] Vhorn, o Rei-Vespa
echo    [3] Ysbra, a Wyrm Branca [4] A Boca da Enseada
echo.
set "CH="
set /p "CH=   Qual? "
if "%CH%"=="1" set "ARQ=O_Cantor_de_Pedra"
if "%CH%"=="2" set "ARQ=Vhorn_o_Rei_Vespa"
if "%CH%"=="3" set "ARQ=Ysbra_a_Wyrm_Branca"
if "%CH%"=="4" set "ARQ=A_Boca_da_Enseada"
if not defined ARQ goto MENU
"%GODOT%" --path . -- --bicho %ARQ% --demo-auto
set "ARQ="
goto MENU

rem ---------------------------------------------------------------------------
:ESPOLIO
cls
echo.
echo   Uma batalha inteira, jogada pela maquina, so para ver o fim.
echo.
echo   O QUE CONFERIR
echo   - cada inimigo derrubado da MOEDA, e a soma aparece no fim;
echo   - o espolio aparece na faixa de VITORIA junto com a EXP;
echo   - o nome da moeda ainda e provisorio: voce ainda vai escolher.
echo.
pause
"%GODOT%" --path . -- --demo-auto
goto MENU
