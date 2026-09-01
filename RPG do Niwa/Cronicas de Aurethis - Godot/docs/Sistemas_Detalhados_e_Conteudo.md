# Sistemas Detalhados e Conteúdo — Parte 2

Complemento do `GDD_Projeto_RPG.md`. Aqui vão os números prontos pra digitar no banco de dados, as árvores de BP, os notetags dos plugins e uma base de conteúdo narrativo.

---

## 1. Fichas de atributos — as 8 classes

Cada classe tem uma fórmula `Base + Crescimento × (Nível − 1)`. Coloque o **Base** e o **Crescimento** direto na aba de parâmetros da classe (Banco de Dados → Classes → aba de Parâmetros, campo "Curva"). A tabela mostra o resultado em três níveis-chave só pra você conferir se bateu certo.

> Legenda: MHP=HP máx, MMP=MP máx, ATK=Ataque, DEF=Defesa, MAT=Magia, MDF=Defesa Mágica, AGI=Agilidade, LUK=Sorte

### Guerreiro (Ronin, Lu)
| Stat | Base | Crescimento/nível | Lv1 | Lv30 | Lv99 |
|---|---|---|---|---|---|
| MHP | 150 | +28 | 150 | 962 | 2.894 |
| MMP | 20 | +2 | 20 | 78 | 216 |
| ATK | 18 | +3,2 | 18 | 111 | 332 |
| DEF | 16 | +2,6 | 16 | 91 | 271 |
| MAT | 8 | +1,0 | 8 | 37 | 106 |
| MDF | 10 | +1,6 | 10 | 56 | 167 |
| AGI | 12 | +1,3 | 12 | 50 | 139 |
| LUK | 10 | +1,2 | 10 | 45 | 128 |

### Ladino (Alan, Hanz)
| Stat | Base | Crescimento/nível | Lv1 | Lv30 | Lv99 |
|---|---|---|---|---|---|
| MHP | 110 | +20 | 110 | 690 | 2.070 |
| MMP | 25 | +2,2 | 25 | 89 | 240 |
| ATK | 15 | +2,6 | 15 | 90 | 270 |
| DEF | 10 | +1,6 | 10 | 56 | 167 |
| MAT | 8 | +1,0 | 8 | 37 | 106 |
| MDF | 9 | +1,4 | 9 | 50 | 146 |
| AGI | 18 | +2,6 | 18 | 93 | 273 |
| LUK | 14 | +1,8 | 14 | 66 | 190 |

### Mago (Vicent, Bradesco)
| Stat | Base | Crescimento/nível | Lv1 | Lv30 | Lv99 |
|---|---|---|---|---|---|
| MHP | 80 | +14 | 80 | 486 | 1.452 |
| MMP | 50 | +5,5 | 50 | 210 | 589 |
| ATK | 8 | +1,2 | 8 | 43 | 126 |
| DEF | 7 | +1,1 | 7 | 39 | 115 |
| MAT | 20 | +3,6 | 20 | 124 | 373 |
| MDF | 14 | +2,2 | 14 | 78 | 230 |
| AGI | 11 | +1,4 | 11 | 52 | 148 |
| LUK | 12 | +1,5 | 12 | 55 | 159 |

### Clérigo (Gabideus, Lucca)
| Stat | Base | Crescimento/nível | Lv1 | Lv30 | Lv99 |
|---|---|---|---|---|---|
| MHP | 95 | +16 | 95 | 559 | 1.663 |
| MMP | 45 | +5,0 | 45 | 190 | 535 |
| ATK | 9 | +1,3 | 9 | 47 | 137 |
| DEF | 10 | +1,5 | 10 | 54 | 158 |
| MAT | 16 | +2,8 | 16 | 97 | 290 |
| MDF | 18 | +3,0 | 18 | 105 | 312 |
| AGI | 9 | +1,1 | 9 | 41 | 118 |
| LUK | 14 | +1,7 | 14 | 63 | 181 |

### Tanque (Kobbin, Niwa)
| Stat | Base | Crescimento/nível | Lv1 | Lv30 | Lv99 |
|---|---|---|---|---|---|
| MHP | 170 | +32 | 170 | 1.098 | 3.306 |
| MMP | 15 | +1,6 | 15 | 62 | 172 |
| ATK | 12 | +2,2 | 12 | 76 | 228 |
| DEF | 22 | +3,8 | 22 | 132 | 394 |
| MAT | 6 | +0,8 | 6 | 29 | 84 |
| MDF | 16 | +2,6 | 16 | 91 | 271 |
| AGI | 7 | +0,8 | 7 | 30 | 85 |
| LUK | 9 | +1,1 | 9 | 41 | 117 |

### Monge (Bill, Reger)
| Stat | Base | Crescimento/nível | Lv1 | Lv30 | Lv99 |
|---|---|---|---|---|---|
| MHP | 120 | +22 | 120 | 758 | 2.276 |
| MMP | 22 | +2,0 | 22 | 80 | 218 |
| ATK | 17 | +3,0 | 17 | 104 | 311 |
| DEF | 13 | +2,0 | 13 | 71 | 209 |
| MAT | 9 | +1,2 | 9 | 44 | 126 |
| MDF | 11 | +1,7 | 11 | 60 | 178 |
| AGI | 17 | +2,4 | 17 | 87 | 253 |
| LUK | 11 | +1,4 | 11 | 52 | 148 |

### Invocador (Juka, MV)
| Stat | Base | Crescimento/nível | Lv1 | Lv30 | Lv99 |
|---|---|---|---|---|---|
| MHP | 85 | +15 | 85 | 520 | 1.555 |
| MMP | 55 | +6,0 | 55 | 229 | 643 |
| ATK | 7 | +1,0 | 7 | 36 | 105 |
| DEF | 8 | +1,2 | 8 | 43 | 126 |
| MAT | 19 | +3,4 | 19 | 118 | 353 |
| MDF | 13 | +2,0 | 13 | 71 | 209 |
| AGI | 10 | +1,2 | 10 | 45 | 128 |
| LUK | 13 | +1,6 | 13 | 59 | 170 |

### Bardo/Suporte (Léo, Mirin)
| Stat | Base | Crescimento/nível | Lv1 | Lv30 | Lv99 |
|---|---|---|---|---|---|
| MHP | 100 | +17 | 100 | 593 | 1.766 |
| MMP | 38 | +4,0 | 38 | 154 | 430 |
| ATK | 10 | +1,5 | 10 | 54 | 158 |
| DEF | 11 | +1,6 | 11 | 57 | 168 |
| MAT | 13 | +2,2 | 13 | 77 | 229 |
| MDF | 13 | +2,1 | 13 | 74 | 219 |
| AGI | 13 | +1,7 | 13 | 62 | 179 |
| LUK | 17 | +2,2 | 17 | 81 | 233 |

### Como diferenciar os dois personagens da mesma classe
Aplique um pequeno modificador (via **Traits** do Ator, não mexendo na classe) em cima da mesma base:
- O "mais ofensivo" da dupla: **+8% ATK/MAT, −8% DEF/MDF** (ex: Lu, Hanz, Bradesco...)
- O "mais estável" da dupla: **+8% DEF/MDF, −8% ATK/MAT** (ex: Ronin, Alan, Vicent...)

Isso mantém a fórmula de classe idêntica (fácil de balancear) e ainda dá identidade própria a cada um dos 16.

---

## 2. Árvore de BP — modelo + os 16 personagens

### 2.1 Estrutura padrão (use para todos os 16)
5 tiers, ~4 nós por tier = 20 nós no total.

| Tier | Custo (BP) | Tipo | O que colocar |
|---|---|---|---|
| T1 (×4 nós) | 8 BP cada | Passivo | +3% a +5% num atributo (HP, ATK, DEF, etc.) |
| T2 (×4 nós) | 18 BP cada | Ativo | Habilidade básica de classe (dano/cura simples com efeito extra pequeno) |
| T3 (×4 nós) | 30 BP cada | Passivo | Traço único (ex: "10% chance de ataque duplo", "cura recebida +15%") |
| T4 (×4 nós) | 45 BP cada | Ativo | Habilidade avançada (dano em área, cura em grupo, debuff forte) |
| T5 (×1 nó) | 70 BP | Ativo (ultimate) | **Habilidade de assinatura**, única do personagem |

Custo total pra "zerar" a árvore de um personagem: `4×8 + 4×18 + 4×30 + 4×45 + 70 = 494 BP`.

### 2.2 Exemplo completo — Ronin (Guerreiro)
- **T1**: +4% MHP · +4% ATK · +3% DEF · +3% AGI
- **T2**: *Golpe Fendente* (dano físico 150%, chance de Atordoar) · *Grito de Guerra* (buff de ATK do grupo, 3 turnos) · *Postura Firme* (buff próprio de DEF, 3 turnos) · *Investida* (dano físico + move Ronin pra frente do turno)
- **T3**: *Fúria Contida* (quanto menor o HP de Ronin, maior o ATK, até +25%) · *Pele de Ferro* (reduz dano crítico recebido em 30%) · *Recuperação em Combate* (recupera 2% do MHP a cada turno) · *Foco Ofensivo* (+10% chance de crítico)
- **T4**: *Golpe Sísmico* (dano físico em área 130%) · *Última Defesa* (uma vez por batalha, sobrevive com 1 HP a um golpe fatal) · *Provocar Avançado* (força todos os inimigos a mirar em Ronin por 2 turnos, +20% DEF nesse período) · *Fúria Dupla* (dois ataques físicos seguidos, 80% dano cada)
- **T5 (assinatura)**: *Lâmina do Guardião Eterno* — dano físico massivo (300%) em um alvo + cura Ronin em 20% do dano causado.

### 2.3 Os outros 15 — resumo (Tier 1–4 seguem o padrão da seção 2.1; aqui só a assinatura T5, pra você já ter o "gancho" de cada personagem)

| Personagem | Habilidade de assinatura (T5) | Efeito |
|---|---|---|
| Lu | Fúria do Machado Duplo | 2 golpes físicos em área, ignora 30% da DEF inimiga |
| Alan | Mil Cortes | 5 hits rápidos em um alvo, cada um pode aplicar veneno |
| Hanz | Flecha do Juízo | Dano perfurante que ignora esquiva e crítica automaticamente se o alvo estiver com <30% HP |
| Vicent | Abismo Congelante | Dano de gelo em área + chance alta de congelar (pula 1 turno) |
| Bradesco | Supernova | Maior dano de fogo em área do jogo, mas consome 60% do MP atual |
| Gabideus | Luz Restauradora | Cura total (100% HP) + remove todos os status ruins do grupo |
| Lucca | Julgamento Sagrado | Dano de luz em área + cura o grupo em 20% do dano causado |
| Kobbin | Muralha Inabalável | Reduz todo dano do grupo em 50% por 3 turnos |
| Niwa | Retribuição | Reflete o próximo grande golpe recebido de volta multiplicado |
| Bill | Punho dos Mil Ventos | Combo de 6 hits, cada acerto aumenta a velocidade de Bill |
| Reger | Dança das Lâminas | Reduz ATK/DEF/AGI de todos os inimigos em 25% |
| Juka | Convocação Ancestral | Invoca um espírito elemental que luta por 3 turnos |
| MV | Pacto de Cristal | Buffa todo o grupo com o elemento da última invocação usada |
| Léo | Sinfonia do Caos | Aplica um debuff aleatório forte em todos os inimigos |
| Mirin | Compasso Acelerado | Concede um turno extra imediato para todo o grupo |

---

## 3. Plugins e como configurar (com aviso de precisão)

Antes de tudo: **os notetags exatos** (a grafia entre `< >`) mudam um pouco entre versões dos plugins da VisuStella, e eu não tenho 100% de certeza de reproduzir a sintaxe perfeita de cabeça sem risco de erro de digitação. A boa notícia: **cada plugin da VisuStella já vem com a documentação completa embutida** — no Plugin Manager (F10), clique duas vezes no nome do plugin instalado e a ajuda com todos os notetags corretos abre na tela. Use o que descrevo abaixo como roteiro do que procurar lá dentro:

### 3.1 Party System VisuStella MZ
- Instale e ative. Nos **Plugin Parameters** do próprio plugin, procure a opção de **"Max Battle Members"** e defina `3`.
- Procure a opção equivalente a **"Free Range Switching"** (trocar personagem em batalha sem gastar o turno) e deixe **ativada** — é exatamente o comportamento estilo FFX que você quer.
- Na tela de organização de grupo (menu fora de batalha), esse plugin já adiciona automaticamente a lista de reserva com os 16 personagens.

### 3.2 Battle Core VisuStella MZ
- É o plugin "pai" — instale antes dos outros de batalha (ordem importa: Core Engine → Battle Core → os demais).
- Ative o "Damage Style" para deixar os números de dano mais dinâmicos visualmente (ex: estilo "JS" ou "Soft" — teste os presets no parâmetro correspondente).

### 3.3 Skill Learn System VisuStella MZ (pra usar como sua árvore de BP)
- Esse plugin tem dois "pontos" configuráveis: **Ability Points (AP)** e **Skill Points (SP)**. Renomeie um deles para "BP" nos Plugin Parameters (campo de vocabulário/nome customizável).
- No Banco de Dados → Habilidades, cada uma das habilidades da sua árvore (seção 2) recebe uma nota de custo em BP e uma nota de "habilidade pré-requisito" — os nomes exatos das tags (algo como custo de aprendizado e pré-requisito de habilidade anterior) aparecem na ajuda embutida do plugin, procure pela seção de "Learnable Skills" e "Skill Learn Cost".
- Ganho de BP por batalha: configure via **Plugin Command** no evento de "fim de batalha" (ou direto no parâmetro de ganho automático, se o plugin tiver essa opção) usando a fórmula da seção 4.2 do GDD principal.

### 3.4 Elements and Status Menu Core VisuStella MZ
- Usa notetags nos próprios inimigos (Banco de Dados → Inimigos → campo de notas) pra marcar fraquezas/resistências elementais — a sintaxe exata (algo no formato de "elemento: multiplicador") está documentada na ajuda embutida do plugin.

### 3.5 Escala de inimigos por nível (sem plugin específico de "level scaling")
Não encontrei um plugin oficial da VisuStella chamado exatamente "Level Scaling" — o jeito mais confiável de fazer isso é **manual, com Common Events**, o que também te dá controle total:
1. Crie uma **Variável** chamada `NivelMedioGrupo`.
2. No evento de "antes da batalha" (ou num Common Event chamado automaticamente via Troop's "Battle Start" page), calcule a média de nível do grupo com o comando **Control Variables → Script**: `$gameVariables.setValue(ID_DA_VARIAVEL, Math.round($gameParty.members().reduce((a,b)=>a+b.level,0)/$gameParty.members().length));`
3. Na aba **Traits/Notas** de cada inimigo "elite" ou chefe, use uma nota customizada (ex: `<ScaleRef: 20>`) e, via um plugin simples ou script de evento, multiplique MHP/ATK/DEF do inimigo em tempo real pela fórmula da seção 6 do GDD (`1 + 0,12 × (NivelMedioGrupo − ScaleRef)`).
- Se preferir não mexer em código, dá pra simplificar criando **3 a 4 versões pré-cadastradas de cada chefe** (fraco/médio/forte/muito forte) e um Common Event que troca qual versão entra na batalha de acordo com o nível do grupo — mais trabalho manual, mas zero risco de erro de fórmula.

---

## 4. Conteúdo narrativo inicial

### 4.1 Estrutura do mapa-múndi (6 regiões)
1. **Vale de Sonhar** — região inicial, vilarejos costeiros, clima ameno. (Ronin e Gabideus começam aqui)
2. **Arquipélago de Maré-Alta** — ilhas conectadas por barcos, tema aquático. (Feras da Maré, Alan)
3. **Terras Ecoantes** — ruínas antigas, névoa constante, tema de mortos-vivos (Ecos).
4. **Picos de Aurethis** — montanhas, Guardiões de Pedra, clima frio.
5. **Floresta Sussurrante** — vento constante, Trapaceiros das Sombras, Bill e Reger.
6. **O Fim do Tempo** — região final, onde o "eco paralelo" do mundo (referência ao tema de tempo/dimensões paralelas, sem copiar cena nenhuma) se sobrepõe ao mundo normal — ideal pro clímax da história.

### 4.2 Cena de abertura (rascunho de diálogo, 100% original)

> **[Vale de Sonhar — Praia ao amanhecer]**
>
> **Ronin**: Essa neblina não é normal. Ontem à noite o vale inteiro parecia... duplicado.
>
> **Gabideus**: Duplicado como assim?
>
> **Ronin**: Como se eu tivesse visto a mesma vila, mas com quinze anos de diferença. As mesmas pessoas, os mesmos lugares — só que nada batia.
>
> **Gabideus**: Isso soa com as lendas do Fim do Tempo. Achei que fossem só histórias pra assustar criança.
>
> **Ronin**: Eu também achava. Até ontem.
>
> *(O jogador ganha controle do personagem aqui, com o primeiro objetivo: investigar a névoa na entrada da vila.)*

### 4.3 Nomes de NPCs e lugares de apoio (banco pra usar livremente)
- **Vilas**: Portomar, Vale Cinza, Aldeia do Junco, Cume Solitário
- **NPCs recorrentes**: Ferreiro Dorian, Comerciante Yssa, Ancião Bregor, Curandeira Fael
- **Itens-chave de enredo**: Fragmento do Eco, Bússola de Aurethis, Selo dos Dois Tempos

---

Quer que eu continue detalhando alguma dessas partes — por exemplo, escrever a árvore de BP completa (T1–T4) dos outros 15 personagens nó a nó, ou expandir os diálogos de uma região específica?
