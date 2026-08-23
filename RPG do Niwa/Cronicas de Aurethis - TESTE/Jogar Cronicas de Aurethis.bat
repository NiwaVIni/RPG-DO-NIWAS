@echo off
rem Inicia o protótipo de batalha de Crônicas de Aurethis.
rem Pasta portátil: leva o binário do Godot junto, não precisa instalar nada.
cd /d "%~dp0"
start "" "%~dp0godot.exe" --path "%~dp0jogo"
