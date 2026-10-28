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

set "CICLO=26 e 27 de outubro de 2026"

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
echo    A SUA QUEIXA DE ONTEM
echo    [1]  Andar no mapa sem ficar agarrado
echo    [2]  Entrar na cidade, e passar por cima dela
echo.
echo    TEXTO NA TELA
echo    [3]  O bau voltou a falar portugues
echo.
echo    SEM ROTEIRO
echo    [4]  Abrir o jogo, e mais nada
echo.
echo    [8]  O que esta ESPERANDO VOCE decidir
echo    [9]  O que ainda NAO esta aqui
echo    [0]  Sair
echo.
set "OP="
set /p "OP=   Escolha: "

if "%OP%"=="1" goto ANDAR
if "%OP%"=="2" goto ENTRAR
if "%OP%"=="3" goto BAU
if "%OP%"=="4" goto JOGAR
if "%OP%"=="8" goto DECIDIR
if "%OP%"=="9" goto PENDENTE
if "%OP%"=="0" exit /b 0
goto MENU

rem ---------------------------------------------------------------------------
:ANDAR
cls
echo.
echo   ANDAR NO MAPA. Era a sua queixa: "fico agarrado na cidade".
echo.
echo   O QUE ESTAVA ACONTECENDO
echo   Nao era a cidade. Era a ESTRADA. Ela tinha duas celulas de largura
echo   num mapa de 181, e fora dela tudo barrava. Voce saia da praca, dava
echo   tres passos e morria ali.
echo.
echo   Medido: um jogador que so segura uma direcao chegava a ZERO dos 50
echo   trechos entre cidades. Agora chega a 27 - e os 23 que faltam TEM
echo   caminho, so exigem virar a tecla. Nenhuma cidade ficou ilhada.
echo.
echo   E a suite estava VERDE, porque o teste dela procurava caminho a cada
echo   quadro. Voce nao procura nada: segura uma tecla. O teste tinha um
echo   poder que o jogo nao da a ninguem. Aquelas 49 linhas de busca foram
echo   APAGADAS, nao remendadas.
echo.
echo   O QUE CONFERIR
echo   - saia de qualquer cidade e ande em linha reta: voce atravessa campo,
echo     duna e neve;
echo   - siga a costa: o mar continua fechado;
echo   - no Ambar, tente entrar no CANION: continua fechado;
echo   - no Veu Rubro, tente entrar na LAVA: continua fechada;
echo   - Q e E folheiam as outras pinturas.
echo.
echo   O QUE AINDA NAO BARRA, e espera a sua palavra: MONTANHA. Ela nunca
echo   barrou - em dois dos quatro mapas a unica coisa barrada e o mar. Veja
echo   a opcao [8].
echo.
pause
"%GODOT%" --path . -- --demo-tela mundo --mundo-livre
goto MENU

rem ---------------------------------------------------------------------------
:ENTRAR
cls
echo.
echo   ENTRAR NA CIDADE. Voce pediu um comando; ele ja existia.
echo.
echo   O QUE ESTAVA ACONTECENDO
echo   Enter (ou A no controle) sempre entrou, e chegar perto NUNCA entrou
echo   sozinho. Isso foi conferido com tecla de verdade e nao com chamada
echo   de funcao. O defeito era a DICA: doze pixels no pe da tela, enquanto
echo   voce estava ocupado descobrindo que nao conseguia andar.
echo.
echo   O QUE MUDOU
echo   O convite passou a ser desenhado EM CIMA DA CIDADE, junto do ponto
echo   do lugar - "Enter / A: entrar em Porto das Velas". O verbo mora num
echo   lugar so, para o rodape e o mapa nao poderem dizer coisas diferentes.
echo.
echo   O QUE CONFERIR
echo   - ande ate uma cidade: o convite aparece sobre ela;
echo   - passe POR CIMA dela sem apertar nada: nao entra, e e isso que voce
echo     pediu;
echo   - afaste-se um pouco: o convite some. Ele nao vale de longe.
echo.
pause
"%GODOT%" --path . -- --demo-tela mundo --mundo-livre
goto MENU

rem ---------------------------------------------------------------------------
:BAU
cls
echo.
echo   O BAU VOLTOU A FALAR PORTUGUES.
echo.
echo   O QUE ESTAVA ACONTECENDO
echo   Abrir um bau escrevia a palavra "provisoes" com o acento estourado
echo   em dois caracteres latinos - logo depois de um "Bau" perfeito na
echo   mesma frase. Parecia fonte quebrada, e por isso ninguem reclamou.
echo.
echo   Entrou ANTEONTEM, num commit que nao mexia nesse arquivo: 135 linhas
echo   tiradas e 135 postas, sem uma mudanca de sentido. O arquivo foi
echo   reescrito inteiro por uma ferramenta que nao tinha o que mudar nele.
echo.
echo   E O CONSERTO ACHOU UM SEGUNDO DEFEITO que o primeiro escondia: a
echo   frase dizia "1 provisoes". Ninguem le a concordancia de uma palavra
echo   quebrada. Agora sai "1 provisao" e "3 provisoes", cada uma na sua.
echo.
echo   O QUE CONFERIR
echo   Abre o Santuario das Raizes. Ha quatro baus: um com 40 aures, um com
echo   uma essencia, um com TRES PROVISOES - e esse e o que mostra a palavra
echo   certa - e um com pedra e moeda juntas. Ande de frente para o bau e
echo   aperte Enter.
echo.
echo   Agora ha duas cobrancas na suite para isso nao voltar, e nenhuma das
echo   duas acredita no proprio verde: as duas foram provadas com defeito
echo   plantado de proposito antes de virarem guarda.
echo.
pause
"%GODOT%" --path . -- --demo-tela vila --demo-vila santuario_raizes
goto MENU

rem ---------------------------------------------------------------------------
:JOGAR
"%GODOT%" --path .
goto MENU

rem ---------------------------------------------------------------------------
:DECIDIR
cls
echo.
echo   ESPERANDO VOCE DECIDIR
echo   ----------------------------------------------------------------
echo.
echo   TRES PALAVRAS SOBRE O MAPA. Nenhuma camada sera gravada antes delas.
echo.
echo   MONTANHA - voce rabisca, ou nos pintamos?
echo     Montanha nunca barrou, e nao da para descobrir onde ela esta
echo     olhando a sua pintura: brilho, cor e textura da serra se sobrepoem
echo     aos da duna, da mata e do basalto. Nenhum limiar separa.
echo     Caminho 1 (recomendado): voce abre uma copia de cada mapa e passa
echo     um pincel grosso, de qualquer cor, por cima das serras. Sem
echo     precisao - a casa binariza o rabisco. A ferramenta que le isso ja
echo     esta pronta, e acha o rabisco por DIFERENCA contra a arte, entao
echo     qualquer cor serve.
echo     Caminho 2: nos pintamos a mao e voce confere por captura.
echo     O motivo da recomendacao: onde acaba a serra e comeca o pe dela e
echo     decisao de autor, nao de medida.
echo.
echo   VAU - fica aberto, ou o rio fecha?
echo     A agua de dentro dos mapas JA fecha. O unico rio aberto nos quatro
echo     e o vau do Valeclaro, 7,8%% do mapa, aberto de proposito.
echo     E uma coisa mudou desde ontem: a sua arte TEM PONTE PINTADA sobre
echo     o rio, no alto a direita do Valeclaro. Entao fechar o rio nao pede
echo     mais inventar travessia - pede marcar a que voce ja desenhou.
echo.
echo   PASSO - a estrada atravessa a serra, ou a serra corta a estrada?
echo     Medido nos dois sentidos. Com a estrada atravessando, a serra pega
echo     4,2%% do mapa e nada fica inalcancavel. Com a serra cortando,
echo     QUATRO cidades do Valeclaro ficam sem caminho.
echo     Recomendado: a estrada atravessa. Pela sua propria frase - "fora
echo     dos caminhos corretos" -, estrada subindo a serra E o caminho
echo     correto: e um passo de montanha.
echo.
echo   ----------------------------------------------------------------
echo.
echo   E AS TRES DE ANTES, que continuam abertas
echo.
echo   AS CONDICOES - sete nos documentos, catorze na tabela, e as catorze
echo     estao em uso. Cortar para sete apaga o efeito de mais de trinta
echo     habilidades, a cegueira do Mirim e o veneno em treze kits.
echo     Diga: catorze, sete (nomeando quais), ou tirar as quatro avulsas
echo     (protecao, barreira, reflexo, pressa - uma aparicao cada, nenhuma
echo     em bicho), que leva a dez.
echo.
echo   O DESENHO DO DEGRAU - a habilidade de graca desenha como a
echo     habilidade de onde veio? Sim: o Mirim volta a jogar frasco, o
echo     Lucca volta a invocar, e o jogo tem dezessete invocacoes. Nao:
echo     ficar seco e visualmente mais pobre de proposito, e sao dezesseis.
echo     Recomendado: sim. O balanco ja confirmou que e seguro.
echo.
echo   O DEGRAU CHEGA NO NIVEL 1, porque mora no nucleo da roda. E
echo     consequencia correta do desenho - o nucleo e o unico no que todos
echo     ja tem aceso -, mas chega mais cedo do que parece. Se for cedo
echo     demais para o seu gosto, e decisao sua e nao conserto.
echo.
pause
goto MENU

rem ---------------------------------------------------------------------------
:PENDENTE
cls
echo.
echo   O QUE AINDA NAO ESTA NESTA DEMO
echo   ----------------------------------------------------------------
echo.
echo   SENDO MEDIDO AGORA
echo   - o dano dos bichos. UMA contagem resistiu a duas correcoes, e e a
echo     que vale: no MEIO da campanha, entre 50%% e 55%% dos golpes de
echo     bicho saem no dano MINIMO. A defesa do heroi absorve metade dos
echo     golpes por completo.
echo.
echo     RETIRADO em 27/10, e fica escrito porque esteve nesta tela: "no
echo     fim da campanha 100%% dos golpes sao magicos" era falso. Saiu de
echo     uma classificacao por APROXIMACAO que errava 29%% dos golpes. O
echo     numero certo e cerca de 70%%, e os 30%% fisicos sao os golpes
echo     mais duros do jogo inteiro.
echo.
echo     E com a classificacao exata o defeito e UM SO, e nao uma
echo     inclinacao de campanha: a MAGIA DO MEIO DA CAMPANHA derruba um
echo     heroi em 20 golpes contra um alvo de 8 - e PIORA com o
echo     investimento, indo a 33 com a roda cheia. As outras tres metades
echo     (fisico do meio, fisico do fim, magia do fim) estao no alvo ou
echo     perto dele.
echo     Consequencia: a rampa de dano e UM BOTAO so, que move ataque e
echo     magia juntos, e um botao nao conserta uma metade sem estragar a
echo     outra. A rampa continua FORA do jogo.
echo     As bancadas que a decidiram montavam heroi SEM progresso, mais
echo     pobre do que o seu, e isso tambem esta sendo remedido.
echo.
echo   DIVIDA DE CONTEUDO, achada no censo
echo   - a regua que confere o nivel dos bichos nao pode reprovar: ela
echo     ISENTA chefe e mini-chefe, e 10 das 11 colocacoes isentas estao
echo     fora da faixa. Quatro delas estao ABAIXO - mini-chefe mais fraco
echo     que o bicho comum da regiao nao e mini-chefe;
echo   - os sete Ancestrais parados no nivel 20 enquanto as faixas vao a 24;
echo   - um Colosso Comum de nivel 5 marcado como mini-chefe na Cidadela,
echo     numa regiao de faixa 22 a 24;
echo   - seis fichas abaixo da primeira faixa do mundo, que nao aparecem em
echo     lugar nenhum.
echo.
echo   NAO COMECADO
echo   - as 112 pinturas de cidade;
echo   - os niveis e as lojas das 16 cidades;
echo   - os 5 rostos de NPC, as 5 folhas de corrida e os 5 corpos.
echo.
echo   RETOQUE QUE AINDA FALTA
echo   - a estalagem do Oasis chama-se estalagem, e quem atende e a
echo     "Contratadora de guias". Nome de morador e texto seu.
echo.
pause
goto MENU
