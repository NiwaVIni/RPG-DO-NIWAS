@echo off
chcp 65001 >nul
setlocal enabledelayedexpansion
title Cronicas de Aurethis - DEMO do ciclo
cd /d "%~dp0.."

rem ---------------------------------------------------------------------------
rem  DEMO - pedido do cliente, 11/10/2026.
rem
rem  Este .bat NAO e o TESTAR.bat. A diferenca importa:
rem
rem    TESTES\TESTAR.bat  = o catalogo INTEIRO, que so cresce. 23 opcoes de
rem                         tudo que ja foi ajustado desde setembro.
rem    Demo\DEMO.bat      = SO o ciclo atual. E reescrito a cada ciclo fechado,
rem                         e o que saiu do ciclo anterior sai daqui.
rem
rem  Regra: so entra aqui o que esta FECHADO e conferido. O que ainda esta
rem  sendo medido fica na lista do fim, para o cliente nao procurar o que
rem  ainda nao existe.
rem
rem  Sem acento neste arquivo: cmd com chcp 65001 nao e confiavel com acento
rem  em `echo` nem em argumento.
rem ---------------------------------------------------------------------------

set "CICLO=10 e 11 de outubro de 2026"

set "GODOT=godot"
where godot >nul 2>&1 || set "GODOT=%LOCALAPPDATA%\Microsoft\WinGet\Links\godot.exe"

:MENU
cls
echo.
echo   ================================================================
echo    CRONICAS DE AURETHIS - DEMO
echo    Ciclo de %CICLO%
echo   ================================================================
echo.
echo    O QUE FECHOU NESTE CICLO
echo    [1]  A estalagem cobra pela noite, e o acampamento nao cura mais
echo    [2]  A estalagem do Oasis, por dentro
echo    [3]  O mar do Valeclaro fecha: nao se anda na agua
echo    [4]  Muralha: quem a IA move perde o bonus de defesa
echo.
echo    SEM ROTEIRO
echo    [5]  Abrir o jogo, e mais nada
echo.
echo    [9]  O que AINDA NAO esta aqui
echo    [0]  Sair
echo.
set "OP="
set /p "OP=   Escolha: "

if "%OP%"=="1" goto ESTALAGEM
if "%OP%"=="2" goto OASIS
if "%OP%"=="3" goto MAR
if "%OP%"=="4" goto MURALHA
if "%OP%"=="5" goto JOGAR
if "%OP%"=="9" goto PENDENTE
if "%OP%"=="0" exit /b 0
goto MENU

rem ---------------------------------------------------------------------------
:ESTALAGEM
cls
echo.
echo   A ESTALAGEM PAGA. Voce anda em Aguas Claras.
echo.
echo   O QUE MUDOU
echo   Antes, sair do acampamento para a batalha curava o grupo inteiro de
echo   graca, e sair pelo mapa-mundi nao curava nada - as duas portas da
echo   mesma tela discordavam. Agora NENHUMA das duas cura, e o descanso
echo   mudou para a estalagem, pago.
echo.
echo   O QUE CONFERIR
echo   - fale com a Dona da hospedaria na praca;
echo   - o balcao mostra os cinco herois linha a linha, com vida e anima;
echo   - o preco e PROPORCIONAL ao que falta: grupo inteiro no chao custa
echo     125 aures, um heroi com meia anima custa 10, grupo intacto custa
echo     ZERO e ela nao cobra nada;
echo   - com dinheiro curto ela NAO recusa: diz quanto fecha. "A noite
echo     inteira custa 79 aures. Com 60 aures, fecha 76%% do que falta.";
echo   - pague com pouco e confira que cada barra subiu a mesma fracao.
echo.
echo   AVISO HONESTO
echo   Esta opcao SEMEIA o desgaste antes de abrir o balcao - 70%% de vida,
echo   55%% de anima, o caido em 50%% - porque com o grupo inteiro a
echo   estalagem diz "nada a pagar" e voce nao veria nada. O numero nao e
echo   de uma luta de verdade; a REGRA do preco e.
echo.
pause
"%GODOT%" --path . -- --demo-tela vila --demo-vila aguas_claras --demo-estalagem
goto MENU

rem ---------------------------------------------------------------------------
:OASIS
cls
echo.
echo   A SEGUNDA ESTALAGEM. Voce entra na estalagem do Oasis Tamara.
echo.
echo   O QUE CONFERIR
echo   - a mesma regra de preco vale aqui, e o balcao escolhe sozinho um
echo     canto da tela que nao tape ninguem;
echo   - PENDENCIA SUA: quem atende se chama "Contratadora de guias". A sala
echo     e estalagem e a pessoa nao. Ninguem renomeou porque nome de morador
echo     e texto seu - voce decide se muda a pessoa ou a sala.
echo   - o desgaste aqui tambem e SEMEADO, pelo mesmo motivo da opcao 1.
echo.
echo   O QUE AINDA NAO E VERDADE
echo   So DUAS vilas tem onde dormir - esta e Aguas Claras. As outras nao
echo   tem estalagem, e isso e colocacao de conteudo, nao regra. E o preco
echo   esta calibrado contra o desgaste MEDIO: com a severa ele sobe sozinho.
echo.
pause
"%GODOT%" --path . -- --demo-tela vila --demo-vila oasis_tamara_estalagem --demo-estalagem
goto MENU

rem ---------------------------------------------------------------------------
:MAR
cls
echo.
echo   O MAR FECHADO. Voce anda no mapa-mundi, no Valeclaro.
echo.
echo   O QUE MUDOU
echo   Seu apontamento 1 tinha duas metades: nao andar no mar, e nao
echo   atravessar fora da estrada. Esta e a PRIMEIRA metade, e so no
echo   Valeclaro.
echo.
echo   O QUE CONFERIR
echo   - va para o mar em qualquer direcao: o boneco para na praia;
echo   - o RIO continua atravessavel de proposito - ele e vadeavel;
echo   - a espuma da arrebentacao e o raso da praia nao sao parede.
echo.
echo   O QUE AINDA NAO E VERDADE
echo   - andar fora da estrada continua liberado, nos quatro mapas;
echo   - nos outros tres mapas o mar NAO fecha. Derivar a regra da cor
echo     funciona num mapa de quatro e nao tem conserto nos outros tres;
echo     a saida e a camada de caminhada, que espera a sua decisao.
echo.
pause
"%GODOT%" --path . -- --demo-tela mundo --mundo-livre
goto MENU

rem ---------------------------------------------------------------------------
:MURALHA
cls
echo.
echo   MURALHA. Uma batalha jogada pela maquina, com o Kobbin no grupo.
echo.
echo   O QUE MUDOU
echo   A marca de "esta unidade andou" so era escrita no caminho do JOGADOR.
echo   Entao uma unidade movida pela maquina atravessava o tabuleiro inteiro
echo   e continuava com o bonus de defesa de quem ficou parado - e a propria
echo   IA descontava por um bonus que nunca perdia, o que a fazia ficar
echo   parada mais vezes do que devia.
echo.
echo   O QUE CONFERIR
echo   - a maquina joga os dois lados; olhe o Kobbin;
echo   - PARADO ele quase nao toma dano; ANDANDO, toma - e antes andar era
echo     de graca. O dano contra ele parado encosta no minimo, entao o que
echo     voce sente e ele SAIR DO PISO, nao 40%% a mais;
echo   - e um ajuste de numero, nao de desenho: da para sentir na vida que
echo     some, nao na tela.
echo.
pause
"%GODOT%" --path . -- --demo-auto --grupo Kobbin,Reger,Niwa,Alan
goto MENU

rem ---------------------------------------------------------------------------
:JOGAR
"%GODOT%" --path .
goto MENU

rem ---------------------------------------------------------------------------
:PENDENTE
cls
echo.
echo   O QUE AINDA NAO ESTA NESTA DEMO
echo   ----------------------------------------------------------------
echo.
echo   EM MEDICAO, nao entra sem fechar
echo   - os bichos por regiao: hoje, fora das cinco masmorras, TODA batalha
echo     do jogo e contra os mesmos cinco bichos. A fonte ja foi construida
echo     (25 regioes, de 6 a 20 fichas cada) e falta liga-la a batalha;
echo   - o dano dos bichos: o alvo e derrubar um heroi em ~8 golpes do
echo     comeco ao fim da campanha. Medido, falta cravar o numero.
echo.
echo   ESPERANDO VOCE DECIDIR
echo   - desgaste SEVERA: ela existe e funciona, mas com ela o piso some -
echo     quem cai reentra com ZERO de vida. Com a estalagem paga e moeda so
echo     vindo de vitoria, grupo no chao sem aure nao tem saida. Nao foi
echo     gravada esperando voce escolher um chao minimo;
echo   - a camada de caminhada dos quatro mapas;
echo   - as 112 pinturas de cidade;
echo   - os Ancestrais parados no nivel 20 enquanto as faixas vao a 24;
echo   - um Colosso Comum de nivel 5 marcado como mini-chefe na Cidadela.
echo.
pause
goto MENU
