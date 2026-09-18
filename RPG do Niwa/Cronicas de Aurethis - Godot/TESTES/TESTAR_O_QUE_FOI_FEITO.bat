@echo off
chcp 65001 >nul
setlocal enabledelayedexpansion
title Cronicas de Aurethis - testar o que foi feito (17 e 18/09)
cd /d "%~dp0.."

rem ---------------------------------------------------------------------------
rem  Tudo o que as quatro sessoes fizeram em 17 e 18/09/2026, numa ordem so.
rem  Cada opcao diz O QUE OLHAR antes de abrir, porque o numero sozinho nao diz.
rem
rem  Sem acento neste arquivo: cmd com chcp 65001 nao e confiavel com acento em
rem  `echo` nem em argumento. Por isso o grupo da opcao 3 nao leva o Leo - o
rem  jogo descartaria o nome com acento estragado sem avisar.
rem ---------------------------------------------------------------------------

set "GODOT=godot"
where godot >nul 2>&1 || set "GODOT=%LOCALAPPDATA%\Microsoft\WinGet\Links\godot.exe"

:MENU
cls
echo.
echo   ================================================================
echo    CRONICAS DE AURETHIS - testar o que foi feito em 17 e 18/09
echo   ================================================================
echo.
echo    NUMEROS
echo    [1]  As sete suites de teste                       (~8 min)
echo         Deve dar 1413 e ZERO falhas.
echo.
echo    HABILIDADES E COMBATE
echo    [2]  Animacoes de habilidade: antes e depois, e as dos chefes
echo    [3]  Guarda so da guarda (jogar com Bill, MV, Thauan, Reger, Mirim)
echo    [4]  Bichos com magia: cura, barreira e estouro      (so assistir)
echo    [5]  Chefes: cada um com o seu golpe                 (so assistir)
echo    [6]  Papeis dos bichos: tanque, rapido, espiritos    (so assistir)
echo    [7]  O Aritmetico do Bradesko acerta "todo o campo"
echo.
echo    BICHOS DESENHADOS
echo    [8]  Os 50 inimigos comuns, e a escala ao lado de um heroi
echo.
echo    MUNDO
echo    [9]  Cidades com a cara das fotos
echo    [10] Masmorras: grutas com o bicho a vista
echo    [11] Fotos de todas as vilas e masmorras de uma vez  (~1 min)
echo.
echo    DEFEITO QUE VOCE ACHOU
echo    [12] Acampamento: a rede de habilidades abre, compra e fecha
echo.
echo    ARTE DOS HEROIS
echo    [13] Passada de lado: as pernas cruzam, em 14 herois
echo.
echo    [0]  Sair
echo.
set "OP="
set /p "OP=   Escolha: "

if "%OP%"=="1" goto SUITES
if "%OP%"=="2" goto ANIMACOES
if "%OP%"=="3" goto GUARDA
if "%OP%"=="4" goto MAGIAS
if "%OP%"=="5" goto CHEFES
if "%OP%"=="6" goto PAPEIS
if "%OP%"=="7" goto ARITMETICO
if "%OP%"=="8" goto BICHOS
if "%OP%"=="9" goto CIDADES
if "%OP%"=="10" goto MASMORRAS
if "%OP%"=="11" goto FOTOS
if "%OP%"=="13" goto NIWA
if "%OP%"=="12" goto ACAMPAMENTO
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
echo   Esperado em 18/09: 443 + 344 + 64 + 475 + 37 + 32 + 18 = 1413, e ZERO falhas.
echo   Se aparecer um numero diferente com zero falhas, alguem acrescentou
echo   teste - o que importa e o ZERO.
echo.
pause
goto MENU

rem ---------------------------------------------------------------------------
:ANIMACOES
cls
echo.
echo   Duas folhas vao abrir.
echo.
echo   1) ANTES E DEPOIS: vinte animacoes que contavam outra coisa depois que
echo      as habilidades mudaram. Em cima a antiga, embaixo a de hoje, e ao
echo      lado do nome o que ela contava errado.
echo.
echo   2) BESTIARIO: os 10 golpes de chefe e as 3 magias de bicho. Olhe:
echo      - bicho nao tem arma: o golpe sai do corpo - a boca que fecha no
echo        Tragar, o punho de pedra, o gancho, os ferroes do enxame;
echo      - a cura do bicho sobe, mas em verde-oliva apagado. Nao pode
echo        parecer a luz do Reger;
echo      - golpe repetido tem ciclo curto: toca uma vez por golpe.
echo.
if exist "capturas\_layout\animacoes_antes_e_depois.png" start "" "capturas\_layout\animacoes_antes_e_depois.png"
if exist "capturas\_layout\animacoes_bestiario.png" start "" "capturas\_layout\animacoes_bestiario.png"
pause
goto MENU

rem ---------------------------------------------------------------------------
:GUARDA
cls
echo.
echo   Voce joga. O que olhar:
echo.
echo     - BILL: use Fio Torto num aliado. Acende ESCUDO, nao cura. A vida e
echo       a Anima do aliado NAO mudam; so aparece a guarda na ficha.
echo     - MV (Luz de Amparo) e THAUAN (Cantiga de Muralha): mesma coisa.
echo     - REGER: e o UNICO que acende o efeito de cura.
echo     - MIRIM: os frascos de Eter continuam devolvendo Anima. Foi
echo       decisao sua, e e a unica excecao.
echo.
pause
"%GODOT%" --path . -- --grupo Bill,MV,Thauan,Reger,Mirim
goto MENU

rem ---------------------------------------------------------------------------
:MAGIAS
cls
echo.
echo   A maquina joga os dois lados; voce so assiste. O que olhar:
echo.
echo     - o Eco Coral CURA um Eco ferido (Sutura Rapida, verde apagado);
echo     - ele ergue o Anteparo de Bruma num OUTRO Eco: escudo, sem cura;
echo     - os Ecos magicos lancam o Estouro Arcano em AREA.
echo.
pause
"%GODOT%" --path . -- --familia Ecos --demo-auto
goto MENU

rem ---------------------------------------------------------------------------
:CHEFES
cls
echo.
echo   Um chefe por vez. A maquina joga; voce assiste.
echo   Atencao: aqui entram CINCO copias do chefe. E para conferir o golpe,
echo   nao e o encontro de verdade.
echo.
echo    [1]  O Cantor de Pedra    - Cantico Fundo: cala uma area inteira
echo    [2]  Vhorn, o Rei-Vespa   - Enxame Real: quatro ferroadas
echo    [3]  Ysbra, a Wyrm Branca - Sopro do Inverno: uma fila de quatro
echo    [4]  A Boca da Enseada    - Tragar: leva 1/4 da vida que resta
echo    [0]  Voltar
echo.
echo   Em todos, olhe tambem: o chefe age no ritmo do grupo, e nao sempre
echo   por ultimo; e alem do golpe dele, cura, ergue barreira e fere em area.
echo.
set "CH="
set /p "CH=   Qual: "
set "ARQ="
if "%CH%"=="1" set "ARQ=O_Cantor_de_Pedra"
if "%CH%"=="2" set "ARQ=Vhorn_o_Rei_Vespa"
if "%CH%"=="3" set "ARQ=Ysbra_a_Wyrm_Branca"
if "%CH%"=="4" set "ARQ=A_Boca_da_Enseada"
if "%ARQ%"=="" goto MENU
"%GODOT%" --path . -- --bicho %ARQ% --demo-auto
goto CHEFES

rem ---------------------------------------------------------------------------
:PAPEIS
cls
echo.
echo   A maquina joga; voce assiste. Uma familia por vez.
echo.
echo    [1]  Guardioes de Pedra      - o TANQUE: Postura de Parede puxa o
echo                                   golpe para ele e fecha a guarda
echo    [2]  Trapaceiros das Sombras - o RAPIDO: Investida Dupla, dois numeros
echo                                   no mesmo turno; o Dourado cega quem chega
echo    [3]  Espiritos Elementais    - cada um com o seu: fogo que queima, gelo
echo                                   que prende, vento em linha, terra que
echo                                   racha a guarda
echo    [0]  Voltar
echo.
set "PA="
set /p "PA=   Qual: "
set "FAM="
if "%PA%"=="1" set "FAM=Guardioes de Pedra"
if "%PA%"=="2" set "FAM=Trapaceiros das Sombras"
if "%PA%"=="3" set "FAM=Espiritos Elementais"
if "%FAM%"=="" goto MENU
"%GODOT%" --path . -- --familia "%FAM%" --demo-auto
goto PAPEIS

rem ---------------------------------------------------------------------------
:ARITMETICO
cls
echo.
echo   Abre a rede de habilidades do Bradesko. O que olhar:
echo.
echo     - as habilidades do Aritmetico dizem "Todo o campo";
echo     - na batalha, a conta dele acerta tambem o ALIADO que cumpre a
echo       regra. E de proposito: e o Aritmetico do Final Fantasy.
echo.
pause
"%GODOT%" --path . -- --demo-tela rede --demo-quem Bradesko
goto MENU

rem ---------------------------------------------------------------------------
:BICHOS
cls
echo.
echo   Refazendo as duas folhas dos bichos...
python tools\gera_bichos.py --folha >nul 2>&1
echo.
echo   O que olhar:
echo.
echo     - cada inimigo comum tem desenho proprio. So Eco Comum/Elite e
echo       Trapaceiro Comum/Elite dividem folha, como voce autorizou;
echo     - o tamanho segue o heroi: larva e filhote pequenos; afogado,
echo       salteador e ossada do tamanho de gente; colosso, guardiao
echo       ancestral e wyrm ancestral cerca de um terco maiores;
echo     - NENHUM pode sair cortado na borda do quadro;
echo     - os 8 chefes continuam com os desenhos de antes.
echo.
echo   Andando, eles mexem pernas, patas, asas ou cauda: isso se ve em
echo   qualquer batalha (TESTES\JOGAR.bat).
echo.
if exist "capturas\bichos\bestiario.png" start "" "capturas\bichos\bestiario.png"
if exist "capturas\bichos\escala.png" start "" "capturas\bichos\escala.png"
pause
goto MENU

rem ---------------------------------------------------------------------------
:CIDADES
cls
echo.
echo   Voce anda. Setas ou WASD, Enter fala, Esc sai. O que olhar:
echo.
echo     - ande ate o FUNDO da rua: la ha uma fileira de fachadas de frente.
echo       Pedra clara, venezianas de madeira e azul, cano descendo na quina;
echo     - a calcada lisa corre colada nos predios e o calcamento cinza fica
echo       no meio da rua;
echo     - no Pomar Alto e na Campina do Sol ha um pinheiro no canteiro;
echo     - fale com o lojista: no fim da conversa abre o balcao
echo       (setas, Enter compra, Esc sai);
echo     - toda vila ganhou uma porta a mais.
echo.
echo    [1]  Pomar Alto          [2]  Campina do Sol
echo    [3]  Porto Aurora        [4]  Oasis Tamara
echo    [0]  Voltar
echo.
set "CI="
set /p "CI=   Qual: "
set "VI="
if "%CI%"=="1" set "VI=pomar_alto"
if "%CI%"=="2" set "VI=ravena_praca"
if "%CI%"=="3" set "VI=porto_aurora"
if "%CI%"=="4" set "VI=oasis_tamara"
if "%VI%"=="" goto MENU
"%GODOT%" --path . -- --demo-tela vila --demo-vila %VI%
goto CIDADES

rem ---------------------------------------------------------------------------
:MASMORRAS
cls
echo.
echo   Voce anda. O que olhar:
echo.
echo     - e uma GRUTA fechada: paredao alto de rocha manchada so nos lados,
echo       pedras baixas por dentro e o escuro comendo as bordas;
echo     - cada regiao tem a sua cor: verde, areia, azul e vermelha;
echo     - os bichos rondam a vista. Chegue a quatro casas e eles vem atras;
echo       encostar abre a preparacao da batalha;
echo     - um passo para tras, na entrada, sai da masmorra.
echo.
echo    [1]  Santuario das Raizes (verde)
echo    [2]  Observatorio das Mares Afogadas (verde)
echo    [3]  Necropole das Areias Cantantes (areia)
echo    [4]  Forja sob a Geleira (azul)
echo    [5]  Cidadela do Coracao de Cinza (vermelha)
echo    [0]  Voltar
echo.
set "MA="
set /p "MA=   Qual: "
set "VI="
if "%MA%"=="1" set "VI=santuario_raizes"
if "%MA%"=="2" set "VI=observatorio_mares"
if "%MA%"=="3" set "VI=necropole_areias"
if "%MA%"=="4" set "VI=forja_geleira"
if "%MA%"=="5" set "VI=cidadela_cinza"
if "%VI%"=="" goto MENU
"%GODOT%" --path . -- --demo-tela vila --demo-vila %VI%
goto MASMORRAS

rem ---------------------------------------------------------------------------
:FOTOS
cls
echo.
echo   Tirando as fotos das 16 vilas e das 5 masmorras...
"%GODOT%" --path . --script res://tools/FotoVilas.gd -- capturas/conferencia >nul 2>&1
echo.
echo   A pasta vai abrir. Cada vila tem duas fotos: a entrada e o FUNDO da
echo   rua, onde ficam as fachadas. Cada masmorra tem a entrada e a RONDA,
echo   com o bicho andando.
echo   Os saloes do trono com tochas e estandartes ficam no Paco do Porto,
echo   na Fortaleza Rubra e no Solar da Nascente - esses se veem andando.
echo.
start "" "capturas\conferencia"
pause
goto MENU

rem ---------------------------------------------------------------------------
:ACAMPAMENTO
cls
echo.
echo   O defeito que voce achou: entrando na rede pelo acampamento, voce
echo   ficava preso - nao comprava nem saia. O acampamento, aberto por baixo,
echo   engolia cada tecla antes de a rede ver.
echo.
echo   Voce joga. Faca nesta ordem:
echo.
echo     1. o acampamento ja abre sozinho;
echo     2. escolha um heroi e aperte Enter: abre a rede dele;
echo     3. ande com as setas ate um no LIVRE e aperte Enter: abre a caixa
echo        "Gastar BP em...";
echo     4. aperte Enter de novo: tem de COMPRAR (Esc ali so fecha a caixa);
echo     5. aperte Esc: tem de SAIR da rede e voltar ao acampamento;
echo     6. a lista do acampamento NAO pode andar enquanto a rede esta aberta.
echo.
echo   No bloqueado, a rede recusa com um aviso. Isso e certo, nao e travar.
echo.
pause
"%GODOT%" --path . -- --demo-tela acampamento
goto MENU

rem ---------------------------------------------------------------------------
:NIWA
cls
echo.
echo   Voce reclamou que, de lado, os herois andavam pulando sem mexer os pes.
echo   Aprovado no Niwa, o conserto foi aplicado em 14 herois: agora o passo
echo   tem o quadro em que as pernas se cruzam embaixo do corpo.
echo.
echo   O que olhar: ande de lado com qualquer heroi, numa vila ou na batalha.
echo   A MV ainda anda do jeito antigo - capa, saiote e espada estragavam no
echo   conserto automatico, e o quadro dela foi pedido ao Codex.
echo.
echo   Vai abrir o GIF do Niwa (antes e depois) e a folha dos 16 andando.
echo.
if exist "capturas\passada_lateral\niwa_antes_depois.gif" start "" "capturas\passada_lateral\niwa_antes_depois.gif"
if exist "capturas\_auditoria_movimento\folha_herois.png" start "" "capturas\_auditoria_movimento\folha_herois.png"
pause
goto MENU