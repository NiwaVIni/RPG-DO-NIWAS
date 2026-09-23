@echo off
chcp 65001 >nul
title Cronicas de Aurethis - caminhada de oito quadros
cd /d "%~dp0.."

rem ---------------------------------------------------------------------------
rem  A caminhada nova de 22/09/2026: ciclo de oito quadros, corrida com folha
rem  propria e quadro de freio.
rem
rem  1) mede o motor: todo mundo anda de verdade num trecho plano e o programa
rem     cobra o ritmo (quadros de mesma duracao), a passada (o pe nao desliza) e
rem     a ordem andar - correr - andar - freio - parado;
rem  2) monta o FILME: cada quadro de tela vira um quadro de GIF, com o boneco
rem     sobre uma regua de casas. E onde se ve o pe preso ao chao.
rem
rem  O --fixed-fps 60 nao e enfeite: sem ele o delta e o relogio de parede e a
rem  contagem sai da amostragem em vez do motor.
rem ---------------------------------------------------------------------------

if not exist capturas\caminhada mkdir capturas\caminhada

echo.
echo [1/2] medindo a caminhada de todo mundo...
godot --headless --path . --fixed-fps 60 res://tools/ConfereCaminhada.tscn -- --filme capturas/caminhada/filme.json
echo.
echo [2/2] montando o filme de Niwa e de dois bichos...
python tools\filme_caminhada.py Niwa "Afogado Raso" "Lobo da Nevoa"

echo.
echo As imagens estao em capturas\caminhada.
start "" "capturas\caminhada"
pause
