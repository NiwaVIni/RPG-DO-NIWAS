@echo off
chcp 65001 >nul
setlocal enabledelayedexpansion
title Cronicas de Aurethis - instalar
cd /d "%~dp0"

rem ---------------------------------------------------------------------------
rem  INSTALADOR DA DEMO. Escrito em 12/12/2026, a pedido da cliente, para ela
rem  passar o jogo a amigos.
rem
rem  NAO PRECISA DE ADMINISTRADOR, e isso e de proposito: instala dentro da
rem  pasta do proprio usuario. Instalador que pede admin assusta quem recebe um
rem  jogo caseiro por link, e com razao.
rem
rem  Sem acento neste arquivo: cmd com chcp 65001 nao e confiavel com acento.
rem ---------------------------------------------------------------------------

set "ORIGEM=%~dp0"
set "PADRAO=%LOCALAPPDATA%\Cronicas de Aurethis"

echo.
echo   CRONICAS DE AURETHIS - DEMO
echo   ===========================
echo.

rem Confere que os dois arquivos estao aqui ANTES de perguntar qualquer coisa:
rem instalar metade do jogo e pior que nao instalar.
if not exist "%ORIGEM%Cronicas de Aurethis.exe" goto :faltou
if not exist "%ORIGEM%Cronicas de Aurethis.pck" goto :faltou

echo   Onde instalar?  (Enter aceita o padrao)
echo   Padrao: %PADRAO%
echo.
set "DESTINO="
set /p "DESTINO=   Pasta: "
if "!DESTINO!"=="" set "DESTINO=%PADRAO%"

echo.
echo   Instalando em: !DESTINO!
if not exist "!DESTINO!" mkdir "!DESTINO!" 2>nul
if not exist "!DESTINO!" goto :semPasta

copy /y "%ORIGEM%Cronicas de Aurethis.exe" "!DESTINO!\" >nul || goto :falhouCopia
copy /y "%ORIGEM%Cronicas de Aurethis.pck" "!DESTINO!\" >nul || goto :falhouCopia
if exist "%ORIGEM%COMO JOGAR.txt" copy /y "%ORIGEM%COMO JOGAR.txt" "!DESTINO!\" >nul

rem CONFERE O QUE COPIOU, em vez de confiar no codigo de saida do copy: disco
rem cheio e pasta protegida ja deram "ok" e arquivo truncado nesta casa.
for %%A in ("%ORIGEM%Cronicas de Aurethis.pck") do set "TAM_ORIG=%%~zA"
for %%A in ("!DESTINO!\Cronicas de Aurethis.pck") do set "TAM_DEST=%%~zA"
if not "!TAM_ORIG!"=="!TAM_DEST!" goto :truncou

rem O atalho na Area de Trabalho, por PowerShell porque o cmd nao faz atalho.
set "ATALHO=%USERPROFILE%\Desktop\Cronicas de Aurethis.lnk"
powershell -NoProfile -Command ^
  "$s=(New-Object -ComObject WScript.Shell).CreateShortcut('%ATALHO%');" ^
  "$s.TargetPath='!DESTINO!\Cronicas de Aurethis.exe';" ^
  "$s.WorkingDirectory='!DESTINO!';" ^
  "$s.Description='Cronicas de Aurethis - demo';" ^
  "$s.Save()" >nul 2>&1

echo.
if exist "%ATALHO%" (
  echo   PRONTO. Ha um atalho "Cronicas de Aurethis" na sua Area de Trabalho.
) else (
  echo   PRONTO - mas o atalho na Area de Trabalho nao foi criado.
  echo   Abra o jogo por: !DESTINO!\Cronicas de Aurethis.exe
)
echo.
echo   Para DESINSTALAR: apague a pasta !DESTINO! e o atalho. O jogo nao
echo   escreve em mais lugar nenhum, fora o save em:
echo   %APPDATA%\Godot\app_userdata\
echo.
pause
exit /b 0

:faltou
echo   NAO ACHEI O JOGO nesta pasta.
echo.
echo   Este instalador tem de ficar NA MESMA PASTA que os dois arquivos:
echo     Cronicas de Aurethis.exe
echo     Cronicas de Aurethis.pck
echo.
echo   Se voce descompactou so o INSTALAR.bat, descompacte o zip inteiro.
echo.
pause
exit /b 1

:semPasta
echo.
echo   NAO CONSEGUI CRIAR A PASTA. Escolha outro lugar - por exemplo uma
echo   pasta dentro de Documentos.
echo.
pause
exit /b 1

:falhouCopia
echo.
echo   A COPIA FALHOU. O disco pode estar cheio, ou a pasta protegida.
echo   Tente instalar em outro lugar.
echo.
pause
exit /b 1

:truncou
echo.
echo   O ARQUIVO CHEGOU INCOMPLETO: origem !TAM_ORIG! bytes, copia !TAM_DEST!.
echo   Quase sempre e disco cheio. Libere espaco e rode de novo.
echo.
pause
exit /b 1
