# Animações de habilidade — pedido para a sessão de arte (f9)

Pedido do cliente em 13/09/2026: criar animações **para escudos, para curas e para as habilidades de todos os heróis**. A lista abaixo é a ficha EFETIVA que o jogo usa hoje (base + ajustes), tirada da própria engine: 16 heróis, 109 habilidades, já com os **nomes novos** (originais, sem nome da Square).

**Quem integra:** a sessão das classes (Claude), em `BattleFX` e `TacticsScene`. A arte chega pronta e documentada; ninguém da arte liga nada no Godot.

## O que já existe hoje (referência, não a meta)
Os efeitos atuais são procedurais (malha + Label3D, aditivos, PS1). Desde 13/09 a família sai do que a habilidade FAZ (`BattleFX.fx_de`):
- **cura** — só as 4 do Reger (e itens de cura): anéis subindo em volta do corpo, cruzes "+" subindo. Captura: `capturas/_fx_cura_nova.png`.
- **escudo** — tudo que deixa **guarda**: anel que fecha até o corpo + placas que encostam e apagam. Captura: `capturas/_fx_escudo_novo.png`.
- **apoio** — bênção (+20% ATQ) e foco (+20% magia): anel largo e faíscas.
- **golpes** — famílias `arco`, `chama`, `terra`, `eco`, `gelo`, `frasco` e o clarão padrão.

## Regras de leitura (decisões fechadas)
- **Só o Reger cura.** Nada fora das 4 curas dele (e dos itens de cura) pode ter cara de cura: coluna de luz verde/branca subindo, "+" subindo, ferida fechando.
- **Escudo não é cura:** guarda FECHA de fora para dentro e PARA; cura SOBE. O sentido do movimento é o que separa as duas antes da cor.
- **Elementos saíram do jogo** (exceto nas invocações do Lucca, que já têm arte própria em `art/invocacoes/`). Golpe de fogo/gelo/trovão aqui é temático, não elemento com número.
- **Invocações do Lucca:** a criatura já entra, age e sai; a animação dele é o EFEITO que acontece sobre o alvo enquanto a criatura está na pose de poder.
- **Toda habilidade sai da arma do dono** (regra com teste). A animação deve mostrar a arma: pistola do Alan, espada curva do Bill, rapieira do Bradesko, chicote do Gabideus, rifle do Juka, megafone do Kobbin, espada da Lu, espada longa do Léo, frascos do Mirim, katana da Niwa, lança do Ronin, violão do Thauan, punhos do Tico etc.
- **Não perder turno, não mover ninguém:** nenhuma habilidade move quem usa (o "Salto" do Ronin sobe e VOLTA para a mesma casa).

## Formato pedido (para eu conseguir integrar)
- **Fundo transparente de verdade.** Nas entregas de 13/09 o gerador desenhou o xadrez no fundo (sem alfa). Alfa binário (cheio ou vazio), sem borda semitransparente.
- **Folha horizontal por habilidade**, quadros do mesmo tamanho, de 6 a 10 quadros. Tamanho sugerido 192×192 por quadro (área e remates podem ir a 256×256). Densidade de pixel igual à dos heróis (128×160 a meia escala).
- **Âncora:** o centro do quadro na base = a casa do alvo (o chão). Diga em qual quadro acontece o IMPACTO (é nele que o número de dano/cura sobe).
- **Nomes de arquivo pelo id** da lista (`reger_punhalada.png`, `bill_fio_torto.png`...). Os ids não mudam; os nomes exibidos mudaram.
- **Pasta:** `art/animacoes_habilidades_generated/<heroi>/`, com `manifesto.json` (id, nome, arquivo, quadros, largura, altura, quadro_de_impacto, família) e `LEIA-ME.md`.
- **Prioridade sugerida:** (1) as famílias ESCUDO (15) e CURA (4) e APOIO (6), (2) os remates e golpes de área, (3) o resto por herói.
- **Antes de qualquer `--import`**, avise as sessões (Direção 1a e classes) e espere o "pode". Não grave em `scripts/` nem em `scenes/`.

## As 120 habilidades, por herói

Refeita por `tools/gera_animacoes_habilidades.py --lista` a partir de
`tools/kit_das_habilidades.json`, que sai da engine. A linha de dados de cada
habilidade NÃO se escreve à mão: mudou o kit, esta lista muda junto. A linha
de baixo, a prosa, é escrita por gente e fica.

Legenda da família: CURA · ESCUDO · LIMPEZA + ESCUDO · APOIO (bênção/foco) ·
FRASCO de apoio · GOLPE FÍSICO · GOLPE MÁGICO.

### Alan — Machinista (DPS Ranged) · arma: pistola
- **Disparo Rapina** (`disparo_rapina`, assinatura) — GOLPE FÍSICO · alvo inimigo, alvo único, alcance 2–4  
  Um tiro curto que rouba calor do alvo e devolve fôlego ao atirador.
- **Tiro em Cadência** (`alan_labareda`, anel 2) — GOLPE FÍSICO · alvo inimigo, alvo único, alcance 2–4  
  Dois disparos secos, um atrás do outro, sem tirar o olho da mira.
- **Broca de Ar** (`alan_asa_de_brasa`, anel 3) — GOLPE FÍSICO · alvo inimigo, alvo único, alcance 2–3  
  A ferramenta pesada morde a placa de perto e deixa o rombo aberto.
- **Dispersor Tóxico** (`alan_bafo`, anel 4) — GOLPE FÍSICO · alvo tile, cruz 1, alcance 1–3 · deixa veneno  
  Um leque de carga suja que fica no ar e entra por onde der.
- **Fogo Cruzado** (`alan_forno`, anel 5) — GOLPE FÍSICO · alvo tile, losango 1, alcance 2–4 · deixa queimadura  
  Marca a área e despeja a câmara inteira até o ar ondular.
- **Bala Calibrada** (`alan_ferro_em_brasa`, anel 6) — GOLPE FÍSICO · alvo inimigo, alvo único, alcance 2–5  
  Um tiro só, medido com calma, do lugar mais longe que ele alcança.

### Bestiário — chefes e magias de papel · arma: 
- **Tragar** (`tragar`, assinatura de A Boca da Enseada) — GOLPE FÍSICO · alvo inimigo, alvo único, alcance 1–1  
- **Maré de Coroa** (`mare_de_coroa`, assinatura de A Coroa Afogada) — GOLPE MÁGICO · alvo tile, losango 2, alcance 1–4 · deixa lentidao  
- **Manto de Esporos** (`manto_de_esporos`, assinatura de A Mae-Esporo Antiga) — GOLPE MÁGICO · alvo tile, losango 2, alcance 1–3 · deixa veneno  
- **Terremoto** (`terremoto`, assinatura de Colosso Ancestral) — GOLPE FÍSICO · alvo tile, losango 2, alcance 0–2 · deixa fragilidade  
- **Punho de Pedra** (`punho_de_pedra`, assinatura de Colosso Elite) — GOLPE FÍSICO · alvo inimigo, alvo único, alcance 1–2  
- **Chamado da Alcateia** (`chamado_da_alcateia`, assinatura de Grahl, o Alfa de Nevoa) — APOIO (bênção) · alvo tile, losango 2, alcance 0–3 · deixa bencao  
- **Gancho Duplo** (`gancho_duplo`, assinatura de Kaelor, o Contramestre) — GOLPE FÍSICO · alvo inimigo, alvo único, alcance 2–3 · deixa lentidao  
- **Cântico Fundo** (`cantico_fundo`, assinatura de O Cantor de Pedra) — GOLPE MÁGICO · alvo tile, losango 2, alcance 1–4 · deixa silencio  
- **Enxame Real** (`enxame_real`, assinatura de Vhorn, o Rei-Vespa) — GOLPE FÍSICO · alvo inimigo, alvo único, alcance 1–3 · deixa veneno  
- **Sopro do Inverno** (`sopro_do_inverno`, assinatura de Ysbra, a Wyrm Branca) — GOLPE MÁGICO · alvo tile, linha 4, alcance 1–4 · deixa lentidao  
- **Estouro Arcano** (`estouro_arcano`, magia de papel) — GOLPE MÁGICO · alvo tile, losango 1, alcance 2–4  
- **Anteparo de Bruma** (`anteparo_de_bruma`, magia de papel) — ESCUDO · alvo aliado, alvo único, alcance 1–3 · deixa guarda  
- **Sutura Rápida** (`sutura_rapida`, magia de papel) — CURA · alvo aliado, alvo único, alcance 1–3  

### Bill — Sage (Healer) · arma: espada_curva
- **Corte de Passagem** (`corte_de_passagem`, assinatura) — GOLPE FÍSICO · alvo inimigo, alvo único, alcance 1–1  
  Um talho dado de raspão, sem parar de andar.
- **Meia-Lua de Guarda** (`bill_meia_lua`, anel 2) — ESCUDO · alvo aliado, alvo único, alcance 1–3 · deixa guarda  
  Risca uma meia-lua na frente de um aliado e deixa a marca acesa: enquanto ela durar, todo golpe que o Bill acertar vira guarda em quem foi marcado.
- **Fio Torto** (`bill_fio_torto`, anel 3) — ESCUDO · alvo aliado, alvo único, alcance 1–3 · deixa guarda  
  Um corte de esguelha que nao fere ninguem: para no ar e endurece diante de um aliado.
- **Repique** (`bill_repique`, anel 4) — GOLPE FÍSICO · alvo inimigo, alvo único, alcance 1–2  
  A lamina bate de chapa e volta pelo mesmo caminho. E o unico ataque da roda dele, e e o que acende a marca da Meia-Lua.
- **Crescente Dobrado** (`bill_crescente_dobrado`, anel 5) — ESCUDO · alvo aliado, alvo único, alcance 1–3 · deixa guarda  
  A lamina passa duas vezes no mesmo arco e deixa duas cascas de guarda, uma sob a outra. E a protecao mais forte que ele poe em uma pessoa so.
- **Anteparo de Lua Nova** (`bill_lua_nova`, anel 6) — ESCUDO · alvo tile, cruz 2, alcance 0–3 · deixa guarda  
  O gume some no escuro e a formacao inteira amanhece coberta. E o maior anteparo do jogo, e nao fecha ferida nenhuma: cura e do Reger.

### Bradesko — Aritmético (DPS Mágico) · arma: rapieira
- **Corte Ardente** (`corte_ardente`, assinatura) — GOLPE FÍSICO · alvo inimigo, alvo único, alcance 1–1  
  O gume sai quente e o corte continua queimando.
- **Conta dos Primos** (`bradesco_estocada_quente`, anel 2) — GOLPE MÁGICO · alvo tile, regra_nivel_primo, alcance 0–0  
  A conta mais barata que ele sabe, e por isso a que ele nunca para de fazer.
- **Múltiplo de Três** (`bradesco_faisca`, anel 3) — GOLPE MÁGICO · alvo tile, regra_nivel_3, alcance 0–0  
  Resolve para os três lados de uma vez.
- **Múltiplo de Quatro** (`bradesco_bote_reto`, anel 4) — GOLPE MÁGICO · alvo tile, regra_nivel_4, alcance 0–0  
  A sequência entra pela fila e não para no primeiro.
- **Múltiplo de Cinco** (`bradesco_incendio_curto`, anel 5) — GOLPE MÁGICO · alvo tile, regra_nivel_5, alcance 0–0  
  Cobre tanto chão quanto a maior invocação do jogo, por menos da metade do preço — e acerta fraco em cada um. A conta vale pela largura, não pelo número.
- **Medida da Altura** (`bradesco_gume_branco`, anel 6) — GOLPE MÁGICO · alvo tile, regra_altura_3, alcance 0–0  
  A única vez que ele concentra a conta num alvo só — e para isso precisa chegar perto.

### Gabideus — Marauder de Retalhação (Tank) · arma: chicote
- **Laço Longo** (`laco_longo`, assinatura) — GOLPE FÍSICO · alvo inimigo, alvo único, alcance 2–3  
  O açoite chega onde o braço não chega.
- **Laçada de Aviso** (`gabideus_estalo`, anel 2) — GOLPE FÍSICO · alvo inimigo, alvo único, alcance 1–3 · provoca  
  O estalo que chama a briga para ele, e abre a guarda de quem atende.
- **Fúria de Couro** (`gabideus_laco`, anel 3) — APOIO (bênção) · alvo aliado, alvo único, alcance 0–0 · deixa bencao  
  O acoite enrola e segura: o alvo fica preso onde ele quer.
- **Couro Tensionado** (`gabideus_chibata`, anel 4) — ESCUDO · alvo aliado, alvo único, alcance 0–0 · deixa guarda  
  Ele se planta e endurece antes de levar. A guarda e nele mesmo.
- **Rodada de Açoite** (`gabideus_vendaval`, anel 5) — GOLPE FÍSICO · alvo tile, cruz 1, alcance 1–2  
  Gira o chicote na altura da cintura e acerta todos em volta de uma vez.
- **Açoite de Tormenta** (`gabideus_rodopio`, anel 6) — GOLPE FÍSICO · alvo inimigo, alvo único, alcance 1–2  
  O revide, e o maior numero dele — cobrado de perto, de quem chegou perto.

### Juka — Atirador (DPS Ranged) · arma: rifle
- **Tiro de Ruptura** (`tiro_de_ruptura`, assinatura) — GOLPE FÍSICO · alvo inimigo, alvo único, alcance 2–4  
  Apoia o rifle no ombro e dispara contra a junta da armadura.
- **Tiro na Perna** (`juka_encontrao`, anel 2) — GOLPE FÍSICO · alvo inimigo, alvo único, alcance 2–4 · deixa lentidao  
  O tiro entra na coxa e tira o passo: o alvo continua de pé, mas não chega a lugar nenhum.
- **Tiro no Braço** (`juka_muro_vivo`, anel 3) — GOLPE FÍSICO · alvo inimigo, alvo único, alcance 2–4 · deixa cegueira  
  Acerta o braço que segura a guarda. O alvo passa a se defender pior do que sabe.
- **Saque de Couraça** (`juka_escudo_lancado`, anel 4) — GOLPE FÍSICO · alvo inimigo, alvo único, alcance 2–3 · deixa fragilidade  
  Escolhe a pedra certa antes de trocar tiro. Quem atira de abrigo apanha menos.
- **Saque de Estrada** (`juka_pedra_angular`, anel 5) — GOLPE FÍSICO · alvo inimigo, alvo único, alcance 2–3 · rouba vida  
  O tiro serve para abrir a bolsa alheia: acertou, o que o alvo carregava passa a ser do grupo.
- **Rajada** (`juka_baluarte`, anel 6) — GOLPE FÍSICO · alvo inimigo, alvo único, alcance 2–4  
  Quatro tiros no mesmo fôlego, cada um levando um quarto do estrago. Cada tiro acerta por conta própria — é raro errar tudo, e o crítico aparece quatro vezes mais fácil.

### Kobbin — Orador (DPS Ranged) · arma: megafone
- **Grito de Praça** (`grito_de_praca`, assinatura) — GOLPE FÍSICO · alvo tile, cruz 1, alcance 1–2  
  O sopro sai do megafone e bate na laje e no peito de quem estava perto.
- **Elogio Público** (`kobbin_escudo_de_aurethis`, anel 2) — APOIO (bênção) · alvo aliado, alvo único, alcance 1–3 · deixa bencao  
  Diz em voz alta, para todos ouvirem, o que o outro fez de melhor. Quem e elogiado na frente da tropa bate mais forte no turno seguinte.
- **Ameaça Velada** (`kobbin_investida_de_ferro`, anel 3) — GOLPE MÁGICO · alvo inimigo, alvo único, alcance 1–3 · deixa cegueira  
  Nao grita: conta baixinho o que costuma acontecer com quem insiste. O inimigo passa a errar a mira, e o braco dele sai quase pela metade.
- **Prédica** (`kobbin_broquel_erguido`, anel 4) — APOIO (foco) · alvo aliado, alvo único, alcance 1–3 · deixa foco  
  Explica ao aliado a natureza do milagre ate ele acreditar de verdade. Fe que se entende vira arcano que pesa.
- **Argumento Frio** (`kobbin_juramento_de_pedra`, anel 5) — GOLPE MÁGICO · alvo inimigo, alvo único, alcance 1–3 · deixa silencio  
  Logica seca e doutrina de gente grande, ditas na hora errada: a conjuracao do alvo perde a conviccao e sai pela metade.
- **Impropério** (`kobbin_ferro_batido`, anel 6) — GOLPE MÁGICO · alvo inimigo, alvo único, alcance 1–3 · deixa fragilidade  
  A fala mais baixa do megafone, e a mais cara. Quem perde a cabeca avanca sem guarda — e e ai que o resto da tropa entra.

### Lu — Ladino (DPS Físico) · arma: espada_ferro
- **Furo de Linha** (`furo_de_linha`, assinatura) — GOLPE FÍSICO · alvo tile, linha 2, alcance 1–2  
  A lâmina entra pelo vão da formação e alcança quem está atrás.
- **Punhalada Oportuna** (`lu_estocada_longa`, anel 2) — GOLPE FÍSICO · alvo inimigo, alvo único, alcance 1–1  
  Entra no instante em que o alvo expoe o flanco, e sai antes de ele fechar. Barata e sem recarga longa: e com ela que a rodada dela comeca.
- **Punhal Arremessado** (`lu_varredura`, anel 3) — GOLPE FÍSICO · alvo inimigo, alvo único, alcance 2–4  
  Corta abaixo do joelho. Nao derruba, e nao e para derrubar — quem levou continua agindo, so nao alcanca mais quem estava fugindo dela.
- **Mão Leve** (`lu_bencao_do_alvorecer`, anel 4) — GOLPE FÍSICO · alvo inimigo, alvo único, alcance 1–1 · rouba vida  
  Um amago de golpe que nao vem. O inimigo se compromete com a defesa errada e passa a bater quase pela metade — o unico alcance longo que ela tem, e ele nao serve para ferir.
- **Roda de Punhais** (`lu_lanca_do_alvorecer`, anel 5) — GOLPE FÍSICO · alvo tile, cruz 1, alcance 0–0  
  Gira no lugar com as duas laminas abertas e pega todo mundo que estava colado. E o turno em que estar cercada deixa de ser problema e vira conta.
- **Golpe Traiçoeiro** (`lu_estandarte`, anel 6) — GOLPE FÍSICO · alvo inimigo, alvo único, alcance 1–1 · deixa fragilidade  
  O maior numero do kit dela, e ele fica maior ainda pelas costas — o bonus nao esta escrito aqui porque o jogo ja o da a quem chega por tras. Com Primeiro Sangue em cima de um alvo intacto, e o golpe de abertura mais pesado do elenco.

### Lucca — Invocador (DPS Mágico) · arma: livro
- **Página Errada** (`pagina_errada`, assinatura) — GOLPE MÁGICO · alvo tile, losango 1, alcance 1–4  
  Lê o trecho que não devia e alguma coisa acontece.
- **Duende** (`lucca_chamado_duende`, anel 2) — APOIO (bênção) · alvo tile, cruz 1, alcance 1–4 · deixa bencao  
  Um duende atravessa a linha aliada soprando po de cristal e deixa o braco mais firme — nao fecha ferida, que isso e do Reger. E a pagina mais barata do pacto, e a unica que cabe em todo turno.
- **Morana** (`lucca_chamado_shiva`, anel 2) — GOLPE MÁGICO · alvo tile, losango 1, alcance 2–4  
  Geada Fina. O ar congela antes de tocar o chao, e quem estava correndo passa a arrastar os pes: nao perde o turno, perde o campo.
- **Perun** (`lucca_chamado_perun`, anel 2) — GOLPE MÁGICO · alvo tile, losango 1, alcance 2–4  
  Trovao de Perun. O clarao vem antes do trovao — quem olhou para cima erra a mira, e o golpe fisico dele sai quase pela metade.
- **Surt** (`lucca_pagina_marcada`, anel 2) — GOLPE MÁGICO · alvo tile, losango 1, alcance 2–4  
  Chao em Brasa. A fera de fogo cai sobre a area e deixa o chao queimando. Bate menos que Morana e Perun de proposito: a queimadura cobra a diferenca nos dois turnos seguintes.
- **Sylph** (`lucca_nota_de_rodape`, anel 3) — GOLPE MÁGICO · alvo tile, losango 1, alcance 2–4 · deixa silencio  
  Sopro Calado. O espirito do ar entra pela boca de quem conjura, e a magia do alvo passa a sair pela metade. E a resposta do Lucca a um mago inimigo.
- **Titan** (`lucca_chamado_titan`, anel 3) — GOLPE MÁGICO · alvo tile, losango 1, alcance 2–4  
  Chao Partido. O punho arrebenta o chao sob os pes do inimigo e a guarda dele racha junto: o proximo golpe de qualquer aliado entra vinte por cento mais fundo.
- **Carbunculo** (`lucca_chamado_carbunculo`, anel 3) — APOIO (foco) · alvo tile, cruz 1, alcance 0–4 · deixa foco  
  Brilho da Joia. Na fonte ela devolve magia, e reflexo este jogo nao tem — aqui a joia empurra o arcano de quem esta perto. Nao cura nada: o que ela entrega e o Foco.
- **Fada** (`lucca_erro_util`, anel 3) — APOIO (bênção) · alvo tile, losango 1, alcance 1–4 · deixa bencao  
  Po de Asa. Asas de vidro passam raso pela formacao e quem estiver no losango bate mais forte. Nao fecha ferida: a fada anima, e cura e do Reger.
- **Golem** (`lucca_ultimo_capitulo`, anel 4) — ESCUDO · alvo tile, losango 2, alcance 0–4 · deixa guarda  
  Parede Viva. O colosso nao ataca: senta no meio da formacao e vira parede para todo mundo atras dele. Cobre a maior area de apoio do jogo e soma guarda a quem ja estava inteiro.
- **Lich** (`lucca_chamado_lich`, anel 4) — GOLPE MÁGICO · alvo tile, losango 1, alcance 2–4  
  Podridao Lenta. O que desce nao e golpe, e apodrecimento: o veneno come vida por tres turnos, e e o unico dano do Lucca que continua depois que ele ja andou.
- **Salamandra** (`lucca_chamado_salamandra`, anel 4) — GOLPE MÁGICO · alvo tile, losango 1, alcance 2–4  
  Lingua de Fogo. Sem truque e sem condicao: e a chama mais bruta que o pacto tem, e existe para o turno em que nao ha nada a preparar.
- **Leviata** (`lucca_chamado_leviata`, anel 5) — GOLPE MÁGICO · alvo tile, losango 2, alcance 2–4 · deixa lentidao  
  Maremoto. A onda cobre a maior area do jogo e leva o chao dos pes de quem estava em pe. Bate menos que Salamandra por causa do tamanho — treze casas contra cinco.
- **Wotan** (`lucca_chamado_odin`, anel 5) — GOLPE MÁGICO · alvo tile, losango 2, alcance 2–4  
  Corte do Ceu. Uma lamina so, do ceu ao chao, e a area inteira dentro do corte. Nao carrega elemento nem condicao: e o corte limpo.
- **Ladon** (`lucca_chamado_bahamut`, anel 5) — GOLPE MÁGICO · alvo tile, losango 2, alcance 2–4  
  Sopro Rei. O sopro do dragao nao pertence a elemento nenhum e bate igual em tudo que estiver na area. Ate aqui, a pagina mais cara que da para repetir numa batalha.
- **Ciclope** (`lucca_chamado_ciclope`, anel 6) — GOLPE MÁGICO · alvo tile, losango 1, alcance 2–4  
  Olho Unico. Area menor e golpe mais pesado: e a pagina que se abre quando UM alvo precisa cair agora, e nao quando o campo precisa ser limpo.
- **Aion** (`lucca_indice_remissivo`, anel 6) — GOLPE MÁGICO · alvo tile, losango 2, alcance 2–4  
  Hora Parada. A ultima pagina, e a mais cara do jogo: sessenta de anima de uma vez, sobre a maior area, com o maior poder. O Lucca cabe duas por batalha, e e isso que a torna uma decisao.

### Léo — Paladino Muralha (Tank) · arma: espada_longa
- **Ronda do Juramento** (`ceifa`, assinatura) — GOLPE FÍSICO · alvo tile, cruz 1, alcance 0–0  
  A espada varre um círculo em volta dos pés: quem está colado nele apanha.
- **Clarão do Juramento** (`leo_corte_faminto`, anel 2) — GOLPE MÁGICO · alvo inimigo, alvo único, alcance 1–3  
  Nao e para ferir, e para parar: a ponta entra na coxa de quem vinha correndo e o passo seguinte dele encolhe.
- **Lâmina Arremessada** (`leo_sangria`, anel 3) — GOLPE FÍSICO · alvo inimigo, alvo único, alcance 2–4 · provoca  
  A unica coisa que ele alcanca longe. Solta a lamina, ela vai, e volta para a mao — e a muralha deixa de ser inutil contra quem se recusa a chegar perto.
- **Manto do Juramento** (`leo_fio_de_luto`, anel 4) — ESCUDO · alvo tile, cruz 1, alcance 0–2 · deixa guarda  
  Ergue a lamina e a luz abre em volta: todo mundo que estava atras dele amanhece coberto. E a fala inteira da classe em uma habilidade so.
- **Clemência** (`leo_ceifa`, anel 5) — ESCUDO · alvo aliado, alvo único, alcance 1–3 · deixa guarda  
  Estende o juramento sobre um aliado a ate tres casas, e o golpe seguinte nele entra raso. Nao fecha ferida, que isso e do Reger: o paladino protege quem o corpo dele nao alcanca.
- **Lâmina Perfurante** (`leo_lamina_muda`, anel 6) — GOLPE FÍSICO · alvo inimigo, alvo único, alcance 1–1 · deixa veneno  
  Entra e torce antes de sair. O corte nao fecha sozinho, e continua cobrando por tres turnos — o unico dano dele que trabalha enquanto ele segura a posicao.

### MV — Cavaleiro Sagrado (DPS Físico) · arma: florete
- **Luz de Amparo** (`nota_sustentada`, assinatura) — ESCUDO · alvo tile, losango 1, alcance 0–2 · deixa guarda  
  A luz abre em volta dela e endurece diante de quem está ao alcance do escudo.
- **Gume da Sentença** (`mv_estribilho`, anel 2) — GOLPE FÍSICO · alvo tile, losango 1, alcance 1–3 · deixa pes_de_gelo  
  A luz sai pela espada e cai a tres casas de distancia. Quem levou continua agindo e para de andar — o preco do juizo e ficar onde esta.
- **Corte de Expiação** (`mv_contracanto`, anel 3) — GOLPE FÍSICO · alvo inimigo, alvo único, alcance 1–3 · deixa veneno  
  Na fonte ele anuncia a hora da morte do alvo. Aqui a sentenca vem devagar: o corte nao fecha e cobra por tres turnos.
- **Astro Guia** (`mv_floreio`, anel 4) — GOLPE FÍSICO · alvo inimigo, alvo único, alcance 1–3  
  O golpe que na fonte simplesmente mata. Aqui nao mata de graca — leva o maior numero de alvo unico que ela tem, e nenhuma condicao junto: e so a estocada, inteira.
- **Trovão Votivo** (`mv_coro_final`, anel 5) — GOLPE FÍSICO · alvo tile, losango 1, alcance 1–3 · deixa silencio  
  Puxa o trovao do ceu pela ponta da lamina e abre em area. A conjuracao de quem estava embaixo sai pela metade pelos dois turnos seguintes.
- **Queda dos Céus** (`mv_desafinada`, anel 6) — GOLPE FÍSICO · alvo tile, linha 3, alcance 1–4 · deixa cegueira  
  Na fonte ela sai nas quatro direcoes e cobre cinco casas — aqui e uma LINHA aberta a frente, que e a mesma ideia numa grade que ja sabe desenhar linha. O maior golpe dela, e o unico que pega fila inteira.

### Mirim — Alquimista (Alquimista) · arma: frascos
- **Antídoto** (`antidoto`, assinatura) — FRASCO de apoio · alvo aliado, alvo único, alcance 0–2 · limpa o mal  
  Um frasco verde jogado em quem precisa. Veneno, queimadura, cegueira: tudo que é ruim sai, e o que era bom fica. Não cura vida.
- **Éter** (`mirim_eter`, anel 2) — FRASCO de apoio · alvo aliado, alvo único, alcance 1–3  
  Um frasco azul jogado na mao de quem conjura. Devolve vinte de anima. Nao fecha ferida.
- **Remédio** (`mirim_remedio`, anel 3) — FRASCO de apoio · alvo tile, losango 1, alcance 0–3 · limpa o mal  
  Estoura um frasco de ervas amargas no meio da formacao. Veneno, queimadura, cegueira: tudo que e ruim sai de quem esta no losango, e o que era bom fica. Nao cura vida.
- **Água Benta** (`mirim_agua_benta`, anel 4) — FRASCO de apoio · alvo aliado, alvo único, alcance 0–3 · limpa o mal  
  Na fonte, a agua benta devolve a voz a quem foi calado. Tira o mal de um aliado e deixa a magia dele vinte por cento maior por tres turnos. Nao cura vida.
- **Éter Concentrado** (`mirim_eter_concentrado`, anel 5) — FRASCO de apoio · alvo aliado, alvo único, alcance 1–3  
  O mesmo eter, destilado tres vezes. Devolve cinquenta de anima de uma vez. Nao fecha ferida.
- **Quintessência** (`mirim_elixir`, anel 6) — FRASCO de apoio · alvo aliado, alvo único, alcance 1–3 · limpa o mal  
  O frasco guardado para o pior momento. Enche a anima inteira de um aliado e tira todo mal de cima dele. Nao cura vida: cura e so do Reger.

### Niwa — Samurai (DPS Físico) · arma: katana
- **Vento Cortante** (`sopro_do_norte`, assinatura) — GOLPE FÍSICO · alvo tile, linha 3, alcance 2–4  
  A lâmina sai da bainha e o corte segue em linha até quem achava que estava longe.
- **Primeiro Floco** (`niwa_lasca`, anel 2) — GOLPE FÍSICO · alvo inimigo, alvo único, alcance 1–1  
  O corte mais curto da escola, e o primeiro que se ensina. Barato e sem recarga longa: a primeira marca abre a sequencia, e as outras duas ainda estao por vir.
- **Talho Carmim** (`niwa_geada`, anel 3) — GOLPE FÍSICO · alvo inimigo, alvo único, alcance 1–2 · deixa veneno  
  O corte que floresce vermelho. A lamina sai da bainha a duas casas, e o corte fica aberto sangrando por tres turnos.
- **Olhar Sereno** (`niwa_estilhaco`, anel 4) — ESCUDO · alvo aliado, alvo único, alcance 0–0 · deixa guarda  
  Ve o golpe antes de ele sair e deixa o corpo onde ele nao vai cair. Nao ataca: e o turno em que ela deixa de ser o alvo mais facil do campo.
- **Leque de Cinco Cortes** (`niwa_inverno`, anel 5) — GOLPE FÍSICO · alvo tile, cruz 1, alcance 0–0  
  A lamina desenha um circulo inteiro em volta dela e pega todo mundo que estava colado. E o que a tira de um cerco.
- **Três Marcas** (`niwa_mudez_branca`, anel 6) — GOLPE FÍSICO · alvo inimigo, alvo único, alcance 1–2  
  As tres marcas gastas num corte so. Na fonte e critico garantido; aqui e o maior numero de alvo unico do elenco, e a recarga mais longa de uma lamina.

### Reger — White Mage (Healer) · arma: cajado_luz
- **Prece Breve** (`duas_luas`, assinatura) — CURA · alvo aliado, alvo único, alcance 0–3  
  Uma frase só, dita sem parar de andar, e a ferida de quem está perto fecha.
- **Cura** (`reger_punhalada`, anel 2) — CURA · alvo aliado, alvo único, alcance 1–4  
  A primeira coisa que um mago branco aprende, e a que ele mais usa. Alcanca quatro casas e passa da linha que so ele pode passar.
- **Luz que Fere** (`reger_passo_de_sombra`, anel 3) — GOLPE MÁGICO · alvo inimigo, alvo único, alcance 2–4 · deixa veneno  
  O ataque de quem nao tem ninguem para curar neste turno. Bate pouco na hora e continua queimando por tres turnos — ele nao precisa voltar ao alvo para o dano seguir.
- **Clarão Santo** (`reger_gume_duplo`, anel 4) — GOLPE MÁGICO · alvo tile, losango 1, alcance 0–0 · deixa pes_de_gelo  
  A luz abre em volta DELE, e nao a distancia: e a resposta do curandeiro a quem chegou perto demais. Quem estava colado para de andar, e a linha de tras respira.
- **Cura em Círculo** (`reger_noite_curta`, anel 5) — CURA · alvo tile, losango 1, alcance 1–4  
  Cai no meio da formacao e fecha todo mundo que estiver ali. Cura em area de curandeiro de verdade: mais que a Fada do Lucca, e mais barata.
- **Graça Plena** (`reger_carteada`, anel 6) — CURA · alvo aliado, alvo único, alcance 1–4  
  Na fonte devolve a vida inteira de uma vez. Aqui e a maior cura do jogo, com a recarga mais longa dele: e o turno em que alguem estava a um golpe de cair e deixou de estar.

### Ronin — Lancer (DPS Físico) · arma: lanca
- **Guarda Alta** (`guarda_alta`, assinatura) — GOLPE FÍSICO · alvo inimigo, alvo único, alcance 1–1  
  Espera o golpe vir e responde por cima dele.
- **Estocada Certeira** (`ronin_guarda_aberta`, anel 2) — GOLPE FÍSICO · alvo inimigo, alvo único, alcance 1–2  
  O primeiro movimento da haste, e o mais barato. Alcanca duas casas: o inimigo que achou que estava fora do alcance de uma arma branca estava errado.
- **Salto** (`ronin_revide`, anel 3) — GOLPE FÍSICO · alvo inimigo, alvo único, alcance 2–4  
  Sobe, cai sobre o alvo com o peso inteiro e volta para onde estava. Bate de longe sem sair da linha — e por isso nao abre a formacao.
- **Lança Perfurante** (`ronin_talho_largo`, anel 4) — GOLPE FÍSICO · alvo tile, linha 3, alcance 1–1  
  A ponta nao para no primeiro. Atravessa a fila inteira a frente dele, que e o poder que a fonte diz que define a classe.
- **Estocada Rasgante** (`ronin_golpe_de_misericordia`, anel 5) — GOLPE FÍSICO · alvo inimigo, alvo único, alcance 1–2 · deixa veneno  
  Entra torcendo e deixa a ferida aberta por tres turnos. Pelas costas entra mais fundo, como qualquer golpe deste jogo — e a fonte diz que e dali que ela deve vir.
- **Queda da Serpe** (`ronin_lamina_erguida`, anel 6) — GOLPE FÍSICO · alvo tile, losango 1, alcance 2–4 · deixa queimadura  
  Salta alto e desce em fogo sobre o alvo e sobre quem estiver em volta dele. O golpe maior do lanceiro, e o unico de area que cai a distancia.

### Thauan — Bardo de Suporte (Suporte) · arma: violao
- **Acorde Medido** (`acorde_medido`, assinatura) — GOLPE MÁGICO · alvo inimigo, alvo único, alcance 2–4  
  Dedilha uma nota seca que atravessa o campo e quebra a concentração do alvo.
- **Balada de Coragem** (`thauan_tiro_medido`, anel 2) — APOIO (bênção) · alvo tile, cruz 1, alcance 0–3 · deixa bencao  
  O refrao que a tropa canta junto. Quem esta na cruz em volta do alvo bate vinte por cento mais forte, e ninguem ganha vida com isso: a cancao anima, nao fecha ferida.
- **Acorde Dissonante** (`thauan_flecha_dupla`, anel 3) — GOLPE MÁGICO · alvo inimigo, alvo único, alcance 2–4 · deixa veneno  
  A nota errada de proposito, tocada na cara de quem nao devia ouvir. Bate pouco na hora e continua doendo por tres turnos.
- **Hino da Sentinela** (`thauan_flecha_farpada`, anel 4) — LIMPEZA + ESCUDO · alvo aliado, alvo único, alcance 0–4 · deixa guarda  
  Tira o mal de um aliado: veneno, queimadura, cegueira, tudo que e ruim sai, e o que era bom fica. Depois deixa guarda no lugar. Nao cura vida.
- **Cantiga de Muralha** (`thauan_chuva_de_flechas`, anel 5) — ESCUDO · alvo tile, losango 1, alcance 0–3 · deixa guarda  
  Um ritmo firme que a formacao inteira acompanha. Todo mundo no losango apanha menos pelos tres turnos seguintes.
- **Refrão Final** (`thauan_tiro_de_cobertura`, anel 6) — GOLPE MÁGICO · alvo tile, linha 3, alcance 1–4  
  O acorde que atravessa a fila inteira a frente dele. E o maior golpe do bardo, e com o Cacador de Ecos entra ainda mais fundo em quem ja estava caindo.

### Tico — Monge (DPS Físico) · arma: punhos
- **Punho de Vento** (`toque_distante`, assinatura) — GOLPE FÍSICO · alvo inimigo, alvo único, alcance 1–2  
  O soco para no ar, e o vento dele segue até o alvo.
- **Punho do Macaco** (`tico_lanca_de_luz`, anel 2) — GOLPE FÍSICO · alvo inimigo, alvo único, alcance 1–1  
  O primeiro golpe da primeira forma: rapido, barato e sem recarga longa. E com ele que a sequencia do monge comeca.
- **Postura da Terra** (`tico_aurora`, anel 3) — ESCUDO · alvo aliado, alvo único, alcance 0–0 · deixa guarda  
  Planta os pes, fecha a guarda e deixa o golpe vir. Nao cura: e o turno em que o monge decide apanhar menos em vez de bater.
- **Punho Demolidor** (`tico_mao_que_fecha`, anel 4) — GOLPE FÍSICO · alvo inimigo, alvo único, alcance 1–1 · deixa veneno  
  O golpe que desmonta a guarda: entra onde a armadura cede e deixa a guarda aberta para quem vier depois.
- **Quebra-Rocha** (`tico_julgamento_claro`, anel 5) — GOLPE FÍSICO · alvo tile, cruz 1, alcance 0–0  
  Bate o punho no chao e a onda pega todo mundo que estava colado nele. E o que tira o monge de um cerco.
- **Chute Tornado** (`tico_manto_de_manha`, anel 6) — GOLPE FÍSICO · alvo inimigo, alvo único, alcance 1–1  
  O golpe final da sequencia: gira e acerta o alvo e quem estiver em volta dele. O maior numero do monge, e a recarga mais longa.
