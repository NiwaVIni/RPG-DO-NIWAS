# Checklist — Cidades e Vilas

**Fase 4 — Mundo** · **Estado: 🔄 em curso** · atualizado em 11/09/2026

## Definição

Está pronto quando entrar numa vila é uma ação que vale a pena: há ruas, há
gente, há portas, e atravessar uma porta muda o que se sabe.

## Etapas

- `[x]` **1.** Cena de vila navegável, reaproveitando terreno, câmera e sprites
  do jogo.
  - prova: `scripts/vila/VilaCena.gd`; `TESTES/TESTAR.bat`
- `[x]` **2.** Movimento contínuo de caminhada, com o boneco preso ao **chão** e
  não à tela.
  - prova: captura; o defeito só apareceu no meio do movimento
- `[x]` **3.** Rua com fachadas de verdade — o prédio deixou de ser caixa; a rua
  escura e a casa clara, que estava ao contrário.
  - prova: `Fachadas.gd`; capturas
- `[x]` **4.** Mobília de rua: poste, banco, floreira — o que diz que ali passa
  gente.
  - prova: `MobiliaRua.gd`
- `[x]` **5.** Porta que abre, com soleira que se pisa andando pela rota real.
  - prova: teste que **anda** até a soleira, não que chama `entrar_em` direto
- `[x]` **6.** Interiores mobiliados: 8 peças de chão e 4 de parede, cada móvel
  com nó, malha e material próprios.
  - prova: `MoveisInterior.gd`; capturas
- `[x]` **7.** Paleta de interior medida no vídeo — o cômodo é escuro e só três
  coisas são claras: o pano, a louça e a janela.
  - prova: tabela de cor; ambiente de 0,86 para 0,44
- `[x]` **8.** Câmera de interior que **não segue** a pessoa (`VIES_SALA` 0,88,
  `DIST_SALA` 7,4).
  - prova: captura
- `[x]` **9.** 20 moradores com identidade própria — deixaram de ser heróis
  repintados — e falas provisórias.
  - prova: `Moradores.gd`, `Falas.gd`; `tools/FolhaMoradores.tscn`
- `[x]` **10.** Sistema de diálogo: caixa em camada, nome de quem fala,
  indicador de "há mais texto", máquina de escrever com pulo, pausa por código.
  - prova: `CaixaDeDialogo.gd`, `Dialogo.gd`
- `[ ]` **11.** Ponto de entrada de vila a partir do mapa-múndi, para todas as
  vilas — não só a primeira.
- `[ ]` **12.** Definir quantas vilas existem, em que regiões, e o que cada uma é.
- `[ ]` **13.** Teste: toda fala tem dono, toda vila tem saída, nenhum diálogo
  prende o jogador.

## O que NÃO faz parte desta rodada

**Loja, sistema de missões e entregador de tarefas — por decisão do cliente.**

## A regra das falas provisórias

Cada fala diz **do lugar**, e nenhuma diz de enredo. Quem está dentro de casa
sabe algo que quem está na rua não sabe — **é o único motivo pelo qual
atravessar a porta é uma ação.** Falas assim não contradizem a história que
ainda vai ser escrita.

## Armadilhas conhecidas

- **O primeiro teste de porta passou de primeira, e isso era suspeito.** Ele
  chamava `entrar_em` direto e passava até com a soleira desligada — provava que
  a porta funciona para quem já sabe abri-la, que é a única pessoa que não
  precisa de porta. Refeito, ele **anda** até a soleira pela rota real.
- **Dentro de casa a regra do `MultiMesh` se inverte.** Um cômodo onde todo
  obstáculo tem a mesma forma não é um cômodo, é um depósito.
- Quatro defeitos que só a captura pegou: soleira verde (terreno "musgo"
  herdando cor de mato), louça atrás da face do vão (móvel virando bloco preto),
  móvel mais escuro que a parede em que encosta, e assoalho listrando.
- **Errar o sentido da parede é silencioso:** a sala continua fechada, só que o
  jogador vê o avesso dela.
