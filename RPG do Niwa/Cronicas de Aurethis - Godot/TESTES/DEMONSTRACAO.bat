@echo off
chcp 65001 >nul
title Cronicas de Aurethis - demonstracao
cd /d "%~dp0.."

rem ---------------------------------------------------------------------------
rem  A porta de entrada para quem chega de fora.
rem
rem  Irmao de JOGAR.bat e TESTAR.bat, e diferente dos dois de proposito:
rem
rem    JOGAR.bat   abre o jogo, e mais nada.
rem    TESTAR.bat  e a conferencia tecnica do cliente: fala em "1169 testes",
rem                "folha de polimento", "a Vicent sai 5,6%% mais baixa de
rem                perfil". Um amigo que nunca viu o projeto nao tem como
rem                julgar nada disso, e mostrar por ele transformaria uma
rem                demonstracao numa auditoria.
rem    este        um roteiro de dez minutos, em ordem, escrito para quem
rem                esta MOSTRANDO. O que apontar, e em que momento.
rem
rem  A party abre ja jogada - nos comprados, habilidades na ficha, BP sobrando
rem  para comprar um no na frente de quem assiste. Isso vem do sinalizador
rem  --demonstracao, que grava num arquivo separado: o save de verdade nao e
rem  lido nem escrito aqui.
rem
rem  Sem acento neste arquivo, como nos outros dois: cmd com chcp 65001 nao e
rem  confiavel com acento em `echo`.
rem ---------------------------------------------------------------------------

set "GODOT=godot"
where godot >nul 2>&1 || set "GODOT=%LOCALAPPDATA%\Microsoft\WinGet\Links\godot.exe"

cls
echo.
echo   ================================================================
echo    CRONICAS DE AURETHIS
echo    Um RPG tatico de turnos, em grade, com camera de tres quartos.
echo   ================================================================
echo.
echo    Dezesseis personagens desenhados a mao, cada um com sua propria
echo    arvore de habilidades. Cinco entram em campo; os outros esperam
echo    no banco e podem entrar no meio da batalha.
echo.
echo    CONTROLES
echo      Setas       mover o cursor
echo      Enter       confirmar
echo      Esc         voltar
echo      P           abrir a arvore de progressao
echo.
pause

cls
echo.
echo   ================================================================
echo    ROTEIRO DE DEZ MINUTOS - o que mostrar, nesta ordem
echo   ================================================================
echo.
echo    1. A BATALHA, primeiro. Antes de qualquer menu.
echo       Ande com alguem, ataque, deixe o inimigo responder.
echo       Aponte: a camera fica parada e quem vira e o BONECO. Ele
echo       troca de vista conforme a direcao em que anda, e o jogo
echo       pergunta para onde olhar quando o turno acaba.
echo.
echo    2. TROQUE DE PERSONAGEM NO MEIO DA BATALHA.
echo       No menu da unidade: "Trocar". Quem esta no banco entra em campo.
echo       E a coisa que quase nenhum tatico deixa fazer.
echo.
echo    3. GANHE a batalha e espere a comemoracao.
echo       Cada um dos dezesseis comemora com a animacao dele.
echo.
echo    4. NO ACAMPAMENTO, abra a arvore de alguem. Depois troque de
echo       pessoa e abra de novo.
echo       Aponte: sao arvores DIFERENTES. Nao e uma roda generica com
echo       nomes trocados - cada um dos dezesseis tem a sua.
echo.
echo    5. COMPRE UM NO ali, na frente de todo mundo, e volte na ficha.
echo       Os numeros mudam, e a habilidade nova aparece no menu de combate.
echo       Sobrou BP em todo mundo justamente para isto caber aqui.
echo.
echo    6. TERMINE NO MAPA DO MUNDO.
echo       Acampamento, botao "Mapa do mundo". Doze regioes, e as estradas
echo       entre elas. E a tela que mostra o tamanho do que vem.
echo.
echo   ----------------------------------------------------------------
echo    Fechar a janela do jogo devolve para ca. Nada do que for feito
echo    nesta demonstracao encosta no save de verdade.
echo   ----------------------------------------------------------------
echo.
pause

"%GODOT%" --path . -- --demonstracao
if errorlevel 1 (
  echo.
  echo   Nao consegui abrir o jogo. Confira se o Godot 4.7.2 esta instalado
  echo   e acessivel pelo terminal: digite  godot --version
  pause
)
