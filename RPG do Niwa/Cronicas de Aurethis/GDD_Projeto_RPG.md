# Documento de Design — RPG estilo Chrono Cross / Final Fantasy
### (Título provisório: "Crônicas de Aurethis" — sinta-se livre para renomear)

---

## 0. Antes de começar — o que este documento é (e não é)

Não existe "gerar o jogo pronto" — o RPG Maker é um editor visual, então o trabalho real (montar mapas, desenhar sprites, escrever diálogos, testar batalhas) precisa ser feito dentro do programa. O que eu posso entregar aqui é o **projeto completo no papel**: engine certa, sistemas balanceados com fórmulas prontas, os 16 personagens, o bestiário e um passo a passo prático para você montar tudo isso no editor. Depois, posso ir te ajudando módulo por módulo (ex: "monta a ficha do personagem X no banco de dados", "escreve o diálogo da vila inicial").

Também preciso ser transparente sobre dois pontos antes de entrar nos sistemas:

1. **Cenários "iguais" a Chrono Cross e personagens "parecidos" com os do Final Fantasy**: não posso recriar cenas específicas de Chrono Cross nem replicar o design de personagens reais da Square Enix — são obras protegidas por direito autoral, mesmo dentro de um fangame não comercial. O que fiz foi pegar a **essência** desses jogos (o clima de ilhas/tempo paralelo do Chrono Cross, os arquétipos de classe do FF) e transformar em algo original, que você pode usar livremente, inclusive comercialmente se quiser.
2. **A lista de monstros do link que você mandou**: é uma cópia digitalizada de um livro comercial (Livro do Jogador de D&D 5E) hospedada num site de terceiros — não posso acessar nem usar esse tipo de fonte. Em vez disso, montei um bestiário original inspirado nos **arquétipos clássicos e genéricos** de fantasia (limos, goblins, elementais, mortos-vivos, dragões etc.) que qualquer RPG de fantasia usa — livres de direitos autorais — com nomes e variações próprias.

Combinado isso, bora para o projeto.

---

## 1. Engine recomendada: RPG Maker MZ

Pesquisei a situação atual (agosto/2026) antes de recomendar:

| Versão | Situação | Por que (não) usar |
|---|---|---|
| **RPG Maker MZ** | ✅ **Recomendada** — versão estável mais atual da linha "clássica" 2D (lançada em 2020, ainda a mais robusta para RPG top-down) | Editor de mapas com camadas, gerador de personagens, motor de batalha por comandos (like FF clássico), maior acervo de assets, e é o alvo de praticamente 100% dos plugins da comunidade (VisuStella, Yanfly) — essencial pros sistemas que você pediu (troca de party, escala de inimigos, etc.) |
| RPG Maker Unite | Existe, mas roda sobre a Unity e o fluxo de trabalho é bem diferente (mais voltado a jogos de ação/híbridos) | Curva de aprendizado maior, comunidade de plugins bem menor |
| RPG Maker WITH | Focada em consoles (Switch/PS4/PS5) | Não é o fluxo ideal para desenvolvimento solo em PC |
| RPG MAKER U2U | Anunciado em março/2026 com visual **HD-2D** (estilo Octopath Traveler / remakes de Dragon Quest) — visualmente seria o mais parecido com o clima de Chrono Cross | **Ainda não foi lançado**, sem data confirmada. Vale ficar de olho, mas hoje não dá pra desenvolver nele |

**Conclusão prática:** comece no **RPG Maker MZ** agora. Se o U2U lançar mais pra frente e você quiser o visual HD-2D, dá pra portar a estrutura de sistemas (fórmulas, banco de dados) — o trabalho de design deste documento não se perde.

Custo: RPG Maker MZ custa ~US$79,99 na Steam (às vezes com desconto/trial gratuito por tempo limitado). Depois de exportado, o jogo é seu, sem royalties.

---

## 2. Direção de arte (inspirada, não copiada)

Para capturar o clima "Chrono Cross" sem copiar cenas:
- **Paleta de cores saturada e quente**, com uso forte de luz (praias, ruínas ao entardecer, vilas costeiras) — é a marca registrada visual do jogo, e paleta de cores não é protegida por copyright.
- **Tilesets recomendados**: o RTP (Runtime Package) do MZ já traz bastante coisa; para o clima tropical/costeiro procure packs como *Time Fantasy*, *Pixel Chest ISLAND*, ou *Nostalgia World Map* na loja oficial ou no Itch.io (todos com licença de uso comercial).
- **Personagens**: use o *Character Generator* do MZ como base (permite milhares de combinações de cabelo/roupa/acessório) e depois ajuste paletas de cor por personagem para dar identidade única — isso já evita qualquer semelhança direta com designs registrados.

---

## 3. Os 16 personagens jogáveis

Distribuí em 8 papéis de combate, 2 personagens por papel — isso é o que garante o balanceamento: ninguém é "o melhor", cada um é o melhor **dentro do seu papel**, e times variados sempre têm vantagens/desvantagens diferentes.

| # | Nome | Papel | Arma | Elemento | Estilo de jogo |
|---|---|---|---|---|---|
| 1 | Kael | Guerreiro | Espada longa | Físico | Dano sustentado, alta HP |
| 2 | Brenna | Guerreira | Machado duplo | Físico | Dano explosivo, baixa defesa |
| 3 | Sable | Ladino | Adagas gêmeas | Físico/Veneno | Velocidade, ataques múltiplos |
| 4 | Rook | Ladino | Arco | Físico | Dano à distância, mira crítica |
| 5 | Ondina | Maga | Cajado | Água/Gelo | Controle de área, lentidão |
| 6 | Pyrrhus | Mago | Grimório | Fogo | Dano em área, queimadura |
| 7 | Wren | Clériga | Cajado sagrado | Luz/Cura | Cura em área, ressurreição |
| 8 | Tobias | Clérigo | Martelo sagrado | Luz/Cura | Cura single-target + tank leve |
| 9 | Garrik | Tanque | Escudo e maça | Terra | Provocar, redução de dano |
| 10 | Ymira | Tanque | Lança e escudo | Terra | Contra-ataque, reflexo de dano |
| 11 | Fenn | Monge | Punhos | Vento | Combos, buffs próprios |
| 12 | Kiri | Monge | Chicote-lâmina | Vento | Debuffs físicos, mobilidade |
| 13 | Orin | Invocador | Totem | Elemental variável | Invoca aliados temporários |
| 14 | Sela | Invocadora | Cristal | Elemental variável | Buffs de equipe via invocações |
| 15 | Vex | Bardo/Support | Alaúde | Som/Status | Buffs/debuffs em massa |
| 16 | Nyla | Bardo/Support | Flauta | Som/Status | Controle de turno (haste/slow) |

> Cada dupla de papel tem uma pequena diferença de subestilo (ex: Kael tanka melhor sustentado, Brenna arrisca mais por dano) — assim você tem 16 escolhas reais, não 8 clones duplicados.

---

## 4. Sistema de progressão: Nível, XP e BP

### 4.1 Curva de Experiência (XP)
Fórmula clássica JRPG ajustada para ritmo "quero continuar jogando":

```
XP necessário para o nível N = 20 × N^2.5
```

- Nível 2: ~113 XP
- Nível 10: ~6.325 XP
- Nível 30: ~98.590 XP
- Nível 50: ~353.550 XP

Isso cria uma curva que começa rápida (primeiros levels em 1-2 batalhas) e desacelera gradualmente — sensação de progresso constante sem virar grind chato.

### 4.2 Battle Points (BP) — a alma da build
Além de XP (que sobe nível/HP/MP/atributos base), toda batalha também dá **BP**, uma moeda separada usada numa **Grade de Habilidades** (parecido com a Sphere Grid de FFX, mas mais simples e linear por personagem):

- BP ganho por batalha = `5 + (nível médio dos inimigos × 2)` — bônus por batalhas difíceis, não só por grind.
- Cada personagem tem sua própria árvore com ~20 nós: habilidades ativas, passivas, e pequenos bônus de atributo.
- Nó barato (5-10 BP): bônus pequenos de atributo.
- Nó médio (15-25 BP): nova habilidade ativa.
- Nó caro (40-60 BP): habilidade de assinatura (uma por personagem, no fim da árvore).

**Por que isso resolve o balanceamento:** XP sobe os números (todos crescem igual, por classe/papel), mas o **BP decide o estilo de jogo** — o jogador escolhe em que ordem desenvolver o personagem, então dois jogadores podem ter o "mesmo" Kael jogando bem diferente. Isso também é o gancho de diversão que você pediu: cada batalha rende duas recompensas com propósitos diferentes.

### 4.3 Por que nenhum personagem fica "melhor"
- Todos os 16 personagens sobem os **mesmos multiplicadores de atributo por papel** (ex: todo Guerreiro ganha a mesma curva de HP/Ataque, toda Maga a mesma curva de MP/Magia).
- Dano de habilidades é balanceado por **custo de MP/tempo de recarga**, não por número bruto — um golpe forte do Guerreiro custa "tempo de turno", um feitiço forte do Mago custa MP escasso.
- Não existe "arma final" que só um personagem pode usar — equipamentos são por **categoria de arma** (espada, cajado, arco...), então há sempre 2+ personagens competindo pelo mesmo equipamento, forçando você a variar.

---

## 5. Sistema de batalha: troca livre de party (estilo FFX)

No vídeo que você mandou, o ponto chave da FFX é: batalha por turnos onde você troca o personagem ativo **sem perder o turno atual do time**, e os inimigos reagem à troca.

Como implementar no RPG Maker MZ:
- O motor de batalha padrão do MZ só suporta 4 personagens fixos em campo. Para ter 16 personagens com **troca livre em batalha** você vai precisar do plugin gratuito **VisuStella MZ — Party System** (comunidade RPG Maker, licença de uso livre com crédito).
- Configuração recomendada:
  - Party ativa: 3 personagens em campo.
  - Reserva: até 13 personagens disponíveis para troca instantânea, sem gastar o turno (ative a opção "Free Party Switch" do plugin).
  - Ao trocar, o personagem que entra recebe metade do "Turn Gauge" do que saiu — evita abuso de troca infinita, mas mantém fluidez.
- Combine com o **VisuStella — Battle Core** para visual de bônus/fraqueza elemental visíveis (o "Break" de FFX), e o **Elements & Status Menu Core** para deixar claro fraquezas dos inimigos assim que você os vê pela primeira vez (scan automático opcional).

---

## 6. Inimigos e chefes que escalam com o seu nível

Pedido: quanto mais eu subo de nível, mais inimigos e chefes evoluem.

Fórmula sugerida (aplicada via Common Event no MZ, com o plugin **VisuStella — Level Scale/Enemy Reinforcement**, ou manualmente com variáveis):

```
Atributo do inimigo = Atributo base × (1 + 0,12 × (Nível médio do grupo − Nível de referência da área))
```

- `Nível de referência da área` = o nível "esperado" para aquela zona do mapa (definido por você no design de mundo).
- Isso significa: se você voltar a uma área antiga muito mais forte, os inimigos comuns continuam fracos (nível de referência baixo) — só **chefes e inimigos "elite"** têm essa fórmula ativa, para não punir backtracking.
- Chefes usam a mesma fórmula, mas com multiplicador maior (0,18 em vez de 0,12) e ganham uma **fase extra de habilidades a cada 10 níveis acima do nível de referência do chefe** — ou seja, o próprio chefe "aprende" novos ataques quanto mais forte você fica, criando a sensação de desafio real.

---

## 7. Bestiário original (inspirado em arquétipos clássicos)

Famílias de monstros, com variações de cor/elemento por região (não copiadas de nenhuma obra específica — são arquétipos genéricos de fantasia usados livremente há décadas em RPGs):

1. **Geleiformes** (equivalente a limos) — fracos individualmente, perigosos em grupo, dividem-se ao receber dano físico.
2. **Trapaceiros das Sombras** (equivalente a goblins/kobolds) — rápidos, roubam itens, fogem com HP baixo.
3. **Espíritos Elementais** — 4 variações (fogo/água/terra/vento), imunes ao próprio elemento, fracos ao oposto.
4. **Ecos** (equivalente a mortos-vivos) — imunes a veneno/sono, fracos à luz, ressuscitam uma vez se não forem derrotados com dano de Luz.
5. **Feras da Maré** — inimigos aquáticos, só aparecem perto de água, fortes contra fogo.
6. **Guardiões de Pedra** — alta defesa física, fracos a magia, lentos.
7. **Wyrms** (dragões menores, não-chefe) — inimigos de elite de meio de jogo, múltiplos ataques por turno.
8. **Chefes únicos** — cada um com mecânica própria (fases, padrões de ataque telegrafados), sem reaproveitar assets dos inimigos comuns.

Cada família tem 3 variações de nível (comum → elite → variante regional), então você não precisa desenhar centenas de sprites — 8 famílias × 3 variações já dão ~24 inimigos, o suficiente para uma campanha longa combinando com os chefes únicos.

---

## 8. Passo a passo prático no RPG Maker MZ

1. **Instale o RPG Maker MZ** (Steam ou site oficial) e crie um novo projeto em branco.
2. **Instale os plugins gratuitos da VisuStella MZ** (baixe do site oficial deles): Core Engine, Battle Core, Party System, Elements & Status Menu Core, Level/Enemy Scaling. Coloque os arquivos `.js` na pasta `js/plugins` do projeto e ative pelo Gerenciador de Plugins (F10 → Plugin Manager).
3. **Banco de Dados → Classes**: crie as 8 classes (Guerreiro, Ladino, Mago, Clérigo, Tanque, Monge, Invocador, Bardo) com as curvas de atributo da seção 4.3.
4. **Banco de Dados → Atores**: crie os 16 personagens, associando cada um à sua classe e configurando a arma/elemento inicial.
5. **Banco de Dados → Habilidades**: crie a árvore de BP de cada personagem como "habilidades aprendidas por evento" em vez de "por nível" — use o comando de evento `Change Skills` disparado pela tela de gasto de BP (dá pra montar essa tela com o plugin *Skill Learn System* da VisuStella).
6. **Banco de Dados → Inimigos e Grupos (Troops)**: cadastre as 8 famílias × 3 variações do bestiário, aplicando a fórmula de escala da seção 6 via *Notetags* do plugin de scaling.
7. **Configurar o Party System**: no Plugin Manager, defina `Max Battle Members = 3`, `Free Party Switch = true`, conforme a seção 5.
8. **Testar balanceamento**: jogue os primeiros 10 níveis com times diferentes e ajuste os multiplicadores de dano — é normal precisar reequilibrar 2-3 vezes.

---

## 9. Próximos passos

Esse documento é a fundação. A partir daqui, posso ajudar de forma bem específica, por exemplo:
- Escrever as fichas completas (stats número por número) dos 16 personagens para você digitar no banco de dados.
- Montar as árvores de BP nó a nó.
- Escrever os notetags exatos dos plugins de escala/party system.
- Ajudar com diálogos, nomes de lugares, estrutura do mapa-múndi.

Me diga por onde quer começar.
