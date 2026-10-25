@echo off
chcp 65001 >nul
setlocal enabledelayedexpansion
title Cronicas de Aurethis - DEMO do ciclo
cd /d "%~dp0.."

rem ---------------------------------------------------------------------------
rem  DEMO - pedido do cliente, 11/10/2026.
rem
rem  Este .bat NAO e o TESTAR.bat:
rem    TESTES\TESTAR.bat  = o catalogo INTEIRO, que so cresce.
rem    Demo\DEMO.bat      = SO o ciclo atual. Reescrito a cada ciclo fechado.
rem
rem  So entra aqui o que esta FECHADO e conferido. O que ainda esta sendo
rem  medido fica na lista do fim.
rem
rem  Sem acento neste arquivo: cmd com chcp 65001 nao e confiavel com acento.
rem ---------------------------------------------------------------------------

set "CICLO=14 a 25 de outubro de 2026"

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
echo    O MAPA-MUNDI - seu apontamento 1, as duas metades
echo    [1]  Nao se anda no mar, no canion nem na lava
echo    [2]  So se anda na ESTRADA
echo.
echo    A BATALHA
echo    [3]  Cada regiao tem os seus bichos
echo    [4]  Desgaste severo: nada volta entre as lutas
echo.
echo    SEM ROTEIRO
echo    [5]  Abrir o jogo, e mais nada
echo.
echo    [9]  O que AINDA NAO esta aqui
echo    [0]  Sair
echo.
set "OP="
set /p "OP=   Escolha: "

if "%OP%"=="1" goto CAMADA
if "%OP%"=="2" goto ESTRADA
if "%OP%"=="3" goto BICHOS
if "%OP%"=="4" goto SEVERA
if "%OP%"=="5" goto JOGAR
if "%OP%"=="9" goto PENDENTE
if "%OP%"=="0" exit /b 0
goto MENU

rem ---------------------------------------------------------------------------
:CAMADA
cls
echo.
echo   A CAMADA DE CAMINHADA. Voce anda no mapa-mundi.
echo.
echo   O QUE MUDOU
echo   Antes, so o mar do Valeclaro fechava, e os outros tres mapas nao
echo   tinham barreira nenhuma - dava para andar dentro da lava e dentro
echo   do canion. A deteccao por cor achava 0,1%% do Ambar e 0,0%% do Veu
echo   Rubro. Agora cada mapa tem uma camada desenhada por cima, que diz
echo   onde se anda.
echo.
echo   O QUE CONFERIR, mapa por mapa
echo   - Valeclaro: o mar fecha seguindo a costa; o RIO continua
echo     atravessavel de proposito - ele e vadeavel;
echo   - Ambar: o CANION fecha. E a primeira vez que aquele mapa tem
echo     barreira, e a estrada atravessa ele inteiro;
echo   - Veu Rubro: a LAVA fecha, e o lago turquesa do meio tambem;
echo   - Fiordes: o mar fecha e a FLORESTA nao. Era o caso dificil: a
echo     conifera escura tem a mesma assinatura de cor do mar.
echo.
pause
"%GODOT%" --path . -- --demo-tela mundo --mundo-livre
goto MENU

rem ---------------------------------------------------------------------------
:ESTRADA
cls
echo.
echo   SO NA ESTRADA. A segunda metade do seu apontamento 1.
echo.
echo   O QUE MUDOU
echo   Antes, fora da estrada se andava a vontade - duna, campo, neve.
echo   Agora o personagem anda SO na estrada pintada.
echo.
echo   O QUE CONFERIR
echo   - saia da trilha em qualquer direcao: o boneco para;
echo   - siga a estrada de uma cidade a outra: todas as 25 regioes do
echo     jogo sao alcancaveis a pe, pela estrada;
echo   - a largura da estrada (2 celulas) foi MEDIDA no seu desenho, nao
echo     escolhida - e a mediana do traco nas quatro pinturas.
echo.
echo   DECISAO SUA, 25/10, tomada com as duas capturas na frente
echo   A malha e MINIMA: existe UM caminho entre cada par de cidades.
echo   Ir de A a C passa por B, e voltar e refazer o trecho. Nao ha
echo   atalho nem volta por fora. A alternativa (malha cheia, com rotas
echo   alternativas) foi medida e recusada: deixava o mapa teiado.
echo.
echo   CONSEQUENCIA VISIVEL, para nao parecer defeito
echo   No centro dos Fiordes ha uma estrada pintada, larga, descendo da
echo   ponte - e ela NAO esta na malha. Voce vai ve-la e andar em volta.
echo   E a malha minima funcionando.
echo.
pause
"%GODOT%" --path . -- --demo-tela mundo --mundo-livre
goto MENU

rem ---------------------------------------------------------------------------
:BICHOS
cls
echo.
echo   OS BICHOS DE CADA REGIAO. Uma batalha jogada pela maquina.
echo.
echo   O QUE MUDOU
echo   Antes, FORA das cinco masmorras, toda batalha do jogo era contra
echo   os mesmos cinco bichos - do primeiro trecho ao ultimo, escritos
echo   fixos no codigo. Por isso 40 das 83 fichas do bestiario nunca
echo   apareciam: nao havia de onde elas sairem.
echo.
echo   O QUE CONFERIR
echo   - cada regiao sorteia de 6 a 20 fichas, pela faixa de nivel dela;
echo   - os cinco inimigos saem DIFERENTES entre si - o sorteio nao
echo     repete enquanto a lista der. Antes, numa regiao magra, uma em
echo     cada cinco batalhas tinha tres bichos identicos.
echo.
pause
"%GODOT%" --path . -- --demo-auto --demo-onde bastiao_fornalhas --grupo Kobbin,Reger,Niwa,Alan
goto MENU

rem ---------------------------------------------------------------------------
:SEVERA
cls
echo.
echo   DESGASTE SEVERO. Voce desce uma masmorra e faz lutas seguidas.
echo.
echo   O QUE MUDOU
echo   Antes, entre uma luta e outra o grupo recuperava metade da vida
echo   perdida e um quarto da anima. Agora nao recupera NADA - o que
echo   sobrou e o que entra na proxima.
echo.
echo   O QUE CONFERIR
echo   - faca duas ou tres lutas seguidas sem passar por estalagem;
echo   - a diferenca aparece da segunda luta em diante;
echo   - as lutas ficam 20%% a 45%% mais longas, e o grupo passa a viver
echo     no chao: secos, lutando no tapa. Mesmas vitorias, outro folego.
echo.
echo   O CHAO, e por que ele existe
echo   Ninguem fica abaixo de 30%% das barras. Sem esse chao a severa
echo   trancava o jogo: quem cai reentra em zero, perde de novo, e moeda
echo   so vem de vitoria. A noite na estalagem caiu de 40 para 25 aures
echo   por heroi, porque a severa dobra o buraco.
echo.
pause
"%GODOT%" --path .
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
echo   ESPERANDO VOCE DECIDIR
echo   - AS CONDICOES: os documentos dizem SETE, o codigo tem CATORZE.
echo     Qual dos dois esta certo? A suite carrega uma reprovada de
echo     proposito ate voce responder;
echo   - o dano dos bichos: a campanha e desigual, e o quanto depende de
echo     QUEM esta no grupo. Com um time o meio e o fim pedem o mesmo;
echo     com outro, o meio e mole e o fim ja morde. Medido, sem causa
echo     conhecida - e a decisao e se a dificuldade deve depender disso;
echo   - os Ancestrais parados no nivel 20 enquanto as faixas vao a 24;
echo   - um Colosso Comum de nivel 5 marcado como mini-chefe na Cidadela;
echo   - seis fichas abaixo da primeira faixa, que nao aparecem em lugar
echo     nenhum - parecem o bestiario de um comeco mais manso;
echo   - as 112 pinturas de cidade.
echo.
echo   ESCRITO E NAO LIGADO
echo   - a habilidade de custo zero de cada heroi. Esta pronta e cobrada,
echo     e nenhum heroi a tem em campo ainda - de proposito, para nao
echo     contaminar a medida do dano.
echo.
echo   RETOQUE QUE AINDA FALTA
echo   - a estalagem do Oasis chama-se estalagem, e quem atende e a
echo     "Contratadora de guias". Nome de morador e texto seu.
echo.
pause
goto MENU
