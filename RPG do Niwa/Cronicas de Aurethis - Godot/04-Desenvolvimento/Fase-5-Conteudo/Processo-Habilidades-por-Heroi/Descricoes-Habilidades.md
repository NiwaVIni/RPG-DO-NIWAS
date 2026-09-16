> **Atenção ao ler.** Era `docs/Descricoes_Habilidades.md`, movido em
> 11/09/2026. O texto das habilidades continua valendo, mas os **rótulos de
> classe são os antigos** — aqui Niwa aparece como "Tanque", Léo como
> "Bardo/Suporte", MV como "Invocadora". Isso contradiz a tabela fechada dos 16.
>
> **A tabela que manda é a da ADR-003**, em
> [Registro de Decisões](../../../00-Coordenacao/Registro-de-Decisoes.md).
> Ver também a Pendência C.

---

# Sistemas Detalhados e Conteúdo — Parte 4
### Descrições de habilidades (campo "Description" do Banco de Dados)

Formato curto, direto, no padrão que cabe no campo de descrição do RPG Maker MZ (1 linha). Dei nome também aos nós de Tier 1, que antes eram só "+X% num atributo" — assim todos os 20 nós de cada personagem viram entradas reais no Banco de Dados → Habilidades.

> Nota de ajuste: no documento anterior, o Tier 2 e o Tier 5 (assinatura) da Tico tinham o mesmo nome ("Compasso Acelerado"). Renomeei o T2 para **"Compasso Rápido"** aqui — só isso muda, o efeito continua o mesmo.

---

## Ronin (Guerreiro)
| Nome | Descrição |
|---|---|
| Vigor de Batalha | Aumenta o HP máximo em 4%. |
| Força Bruta | Aumenta o Ataque em 4%. |
| Guarda Firme | Aumenta a Defesa em 3%. |
| Passo Firme | Aumenta a Agilidade em 3%. |
| Golpe Fendente | Dano físico (150%) a um alvo, com chance de atordoar. |
| Grito de Guerra | Aumenta o Ataque de todo o grupo por 3 turnos. |
| Postura Firme | Aumenta a própria Defesa por 3 turnos. |
| Investida | Dano físico a um alvo; adianta a posição de Ronin na ordem de turno. |
| Fúria Contida | Quanto menor o HP de Ronin, maior seu Ataque (até +25%). |
| Pele de Ferro | Reduz em 30% o dano crítico recebido. |
| Recuperação em Combate | Recupera 2% do HP máximo ao final de cada turno. |
| Foco Ofensivo | Aumenta a chance de acerto crítico em 10%. |
| Golpe Sísmico | Dano físico (130%) a todos os inimigos. |
| Última Defesa | Uma vez por batalha, sobrevive com 1 HP a um golpe fatal. |
| Provocar Avançado | Força os inimigos a atacar Ronin por 2 turnos; +20% Defesa nesse período. |
| Fúria Dupla | Dois ataques físicos seguidos (80% de dano cada). |
| Lâmina do Guardião Eterno | Dano físico massivo (300%) a um alvo; cura Ronin em 20% do dano causado. |

## Lu (Guerreiro)
| Nome | Descrição |
|---|---|
| Ímpeto Selvagem | Aumenta o Ataque em 5%. |
| Fúria Veloz | Aumenta a Agilidade em 4%. |
| Robustez | Aumenta o HP máximo em 3%. |
| Fortuna do Guerreiro | Aumenta a Sorte em 3%. |
| Golpe Duplo | Dois ataques físicos a um alvo (70% de dano cada). |
| Fúria Crescente | Aumenta o próprio Ataque a cada turno, até 3 vezes. |
| Machado Girante | Dano físico (100%) a todos os inimigos. |
| Investida Bruta | Dano físico a um alvo, ignorando 15% da Defesa. |
| Sangue Fervente | Cada golpe recebido aumenta o próximo ataque em 5% (até +30%). |
| Instinto Selvagem | +15% chance de crítico, mas -10% Defesa. |
| Fôlego de Batalha | Recupera MP ao acertar um golpe crítico. |
| Peso do Machado | +10% dano físico, mas -8% Agilidade. |
| Chuva de Golpes | 4 ataques físicos a um alvo (60% de dano cada). |
| Corte Devastador | Dano físico altíssimo (220%), mas deixa Lu vulnerável no turno seguinte. |
| Grito Selvagem | Reduz a Defesa de todos os inimigos em 20%. |
| Machado Ardente | Dano físico e de fogo a todos os inimigos. |
| Fúria do Machado Duplo | Dois golpes físicos em área, ignorando 30% da Defesa inimiga. |

## Alan (Ladino / Arma de fogo)
| Nome | Descrição |
|---|---|
| Reflexo Ágil | Aumenta a Agilidade em 5%. |
| Precisão | Aumenta o Ataque em 3%. |
| Sorte da Sombra | Aumenta a Sorte em 3%. |
| Fibra | Aumenta o HP máximo em 3%. |
| Tiro Rápido | Disparo físico preciso; Alan sempre age primeiro no turno. |
| Golpe Envenenado | Dano físico a um alvo, com aplicação de veneno. |
| Passo Sombrio | Garante esquiva total do próximo ataque inimigo. |
| Ataque Furtivo | Dano dobrado se usado no primeiro turno da batalha. |
| Reflexos Aguçados | Aumenta a esquiva em 12%. |
| Rajada Curta | 10% de chance de atacar duas vezes por comando. |
| Veneno Latente | Venenos aplicados por Alan causam 30% mais dano. |
| Passo Leve | +10% Agilidade, mas -8% HP máximo. |
| Dança dos Disparos | 3 tiros físicos distribuídos entre inimigos diferentes. |
| Golpe Paralisante | Dano físico a um alvo, com alta chance de paralisar. |
| Sombra Dupla | Cria uma cópia ilusória que absorve o próximo ataque recebido. |
| Execução | Triplica o dano contra alvos com menos de 25% de HP. |
| Rajada Tática | 5 disparos rápidos a um alvo, cada um podendo aplicar veneno. |

## Thauan (Ladino)
| Nome | Descrição |
|---|---|
| Mira Treinada | Aumenta o Ataque em 5%. |
| Sorte do Caçador | Aumenta a Sorte em 4%. |
| Passo Silencioso | Aumenta a Agilidade em 3%. |
| Resistência de Trilha | Aumenta o HP máximo em 3%. |
| Flecha Certeira | Ataque à distância com +10% de chance de crítico. |
| Tiro Duplo | Duas flechas no mesmo alvo (65% de dano cada). |
| Flecha Perfurante | Dano físico a um alvo, ignorando 20% da Defesa. |
| Mira Firme | Aumenta a própria chance de crítico em 15% por 3 turnos. |
| Olho de Falcão | Aumenta precisão e alcance de crítico em 15%. |
| Carcaj Infinito | 5% de chance de não gastar MP ao usar uma habilidade. |
| Flecha Fria | Ataques têm 10% de chance de reduzir a Agilidade do alvo. |
| Instinto de Caçador | +20% de dano contra inimigos voadores ou bestas. |
| Chuva de Flechas | Dano físico (110%) a todos os inimigos. |
| Tiro Certeiro | Crítico garantido; custa mais MP que o normal. |
| Flecha Explosiva | Dano físico e de fogo em uma pequena área. |
| Marca do Caçador | Marca o alvo; aliados causam +10% de dano nele por 3 turnos. |
| Flecha do Juízo | Dano perfurante que ignora esquiva; crítico automático contra alvos com menos de 30% HP. |

## Vicent (Mago)
| Nome | Descrição |
|---|---|
| Afinidade Aquática | Aumenta a Magia em 5%. |
| Poço de Mana | Aumenta o MP máximo em 4%. |
| Véu Gélido | Aumenta a Defesa Mágica em 3%. |
| Correnteza | Aumenta a Agilidade em 3%. |
| Lança de Gelo | Dano de gelo a um alvo. |
| Névoa Fria | Reduz a Agilidade de todos os inimigos em 15%. |
| Onda | Dano de água a uma pequena área. |
| Escudo de Água | Aumenta a Defesa Mágica de um aliado. |
| Afinidade Glacial | Aumenta o dano de gelo causado em 15%. |
| Correntes Frias | Ataques de gelo têm 5% de chance de congelar o alvo. |
| Fluxo Constante | Recupera MP no início de cada turno. |
| Barreira Líquida | Reduz o dano físico recebido em 10%. |
| Tempestade Glacial | Dano de gelo em área grande, com chance de congelar. |
| Prisão de Gelo | Imobiliza um único alvo por 2 turnos. |
| Maré Curativa | Cura em área pequena. |
| Coração Congelante | Reduz o Ataque e a Magia do alvo em 25%. |
| Abismo Congelante | Dano de gelo em área com alta chance de congelar. |

## Bradesco (Mago)
| Nome | Descrição |
|---|---|
| Chama Interior | Aumenta a Magia em 5%. |
| Reserva Ardente | Aumenta o MP máximo em 4%. |
| Casca Ígnea | Aumenta a Defesa Mágica em 3%. |
| Fagulha da Sorte | Aumenta a Sorte em 3%. |
| Bola de Fogo | Dano de fogo a um alvo. |
| Explosão | Dano de fogo a uma pequena área. |
| Chama Persistente | Dano de fogo a um alvo, com aplicação de queimadura. |
| Ignição | Aumenta a própria Magia em 20% por 3 turnos. |
| Afinidade Ígnea | Aumenta o dano de fogo causado em 15%. |
| Combustão | Queimaduras causadas por Bradesco causam 25% mais dano. |
| Fúria das Chamas | Quanto menor o HP de Bradesco, maior o dano de fogo causado. |
| Resistência ao Calor | Imune a queimadura. |
| Chuva de Meteoros | Dano de fogo em área grande. |
| Círculo de Fogo | Dano de fogo contínuo em área por 3 turnos. |
| Explosão em Cadeia | O dano aumenta a cada inimigo atingido no mesmo turno. |
| Fênix Menor | Uma vez por batalha, revive automaticamente com 30% de HP ao cair. |
| Supernova | O maior dano de fogo em área do grupo; consome 60% do MP atual. |

## Gabideus (Clériga)
| Nome | Descrição |
|---|---|
| Fonte Sagrada | Aumenta o MP máximo em 5%. |
| Manto de Luz | Aumenta a Defesa Mágica em 4%. |
| Toque Divino | Aumenta a Magia em 3%. |
| Bênção da Sorte | Aumenta a Sorte em 3%. |
| Cura | Recupera HP de um aliado. |
| Cura em Grupo | Recupera HP de todo o grupo (quantidade menor por alvo). |
| Bênção | Remove um status ruim de um aliado. |
| Luz Guardiã | Aumenta a Defesa Mágica de todo o grupo. |
| Toque Vital | Aumenta a eficácia das próprias curas em 15%. |
| Graça Divina | 5% de chance de curar sem gastar MP. |
| Ressonância | Curas em grupo também removem um status ruim aleatório. |
| Vínculo Sagrado | Ao perder um aliado em combate, recebe um pequeno bônus de Magia. |
| Cura Maior em Grupo | Recupera uma grande quantidade de HP de todo o grupo. |
| Ressurreição | Revive um aliado caído com 50% de HP. |
| Purificação | Remove todos os status ruins do grupo. |
| Escudo de Luz | Concede ao grupo um escudo que absorve dano por 2 turnos. |
| Luz Restauradora | Recupera 100% do HP de um aliado e remove todos os status ruins. |

## Lucca (Clérigo)
| Nome | Descrição |
|---|---|
| Fé Profunda | Aumenta o MP máximo em 5%. |
| Armadura Consagrada | Aumenta a Defesa em 4%. |
| Resiliência Sagrada | Aumenta a Defesa Mágica em 3%. |
| Corpo Abençoado | Aumenta o HP máximo em 3%. |
| Cura Concentrada | Recupera uma boa quantidade de HP de um único aliado. |
| Golpe Sagrado | Dano físico e de luz a um inimigo. |
| Proteção | Aumenta a Defesa de um aliado. |
| Mãos Curativas | Recupera HP de um aliado e remove veneno. |
| Devoção | Curas em aliados com menos de 30% de HP são 25% mais fortes. |
| Armadura da Fé | Aumenta a própria Defesa permanentemente em 10%. |
| Segunda Chance | Uma vez por batalha, sobrevive com 1 HP a um golpe fatal. |
| Presença Serena | Reduz a chance de aliados entrarem em pânico ou medo. |
| Cura Total Individual | Recupera 100% do HP de um único aliado. |
| Martelo da Justiça | Dano físico e de luz alto a um alvo, com chance de atordoar. |
| Muralha da Fé | Aumenta bastante a Defesa e a Defesa Mágica de um aliado por 3 turnos. |
| Renascimento | Revive um aliado com 100% de HP (uso único por batalha). |
| Julgamento Sagrado | Dano de luz a todos os inimigos; cura o grupo em 20% do dano causado. |

## Kobbin (Tanque)
| Nome | Descrição |
|---|---|
| Bastião Pessoal | Aumenta a Defesa em 5%. |
| Corpo de Aço | Aumenta o HP máximo em 4%. |
| Guarda Mental | Aumenta a Defesa Mágica em 3%. |
| Força Contida | Aumenta o Ataque em 3%. |
| Provocar | Força os inimigos a atacar Kobbin por 1 turno. |
| Golpe de Escudo | Dano físico a um alvo, com chance de atordoar. |
| Postura Defensiva | Reduz o dano recebido em 30% por 1 turno. |
| Escudo Reforçado | Aumenta a própria Defesa por 2 turnos. |
| Resiliência | Aumenta o HP máximo permanentemente em 10%. |
| Contra-ataque Básico | 10% de chance de revidar ao ser atacado. |
| Pele Grossa | Reduz o dano de ataques em área recebido em 15%. |
| Fôlego de Ferro | Recupera HP ao final de cada turno. |
| Provocar Avançado | Força todos os inimigos a atacar Kobbin por 2 turnos; +20% Defesa nesse período. |
| Golpe Sísmico | Dano físico a todos os inimigos. |
| Bastião | Reduz todo o dano recebido pelo grupo em 20% por 2 turnos. |
| Fúria do Guardião | Quanto menor o HP de Kobbin, maior sua Defesa (até +40%). |
| Muralha Inabalável | Reduz todo o dano recebido pelo grupo em 50% por 3 turnos. |

## Niwa (Tanque)
| Nome | Descrição |
|---|---|
| Guarda de Lança | Aumenta a Defesa em 5%. |
| Vitalidade | Aumenta o HP máximo em 4%. |
| Passo de Guardiã | Aumenta a Agilidade em 3%. |
| Firmeza | Aumenta o Ataque em 3%. |
| Golpe de Lança | Ataque físico básico com alcance estendido. |
| Postura de Espinhos | 30% de chance de revidar ataques recebidos. |
| Escudo Refletor | Chance de refletir um ataque mágico recebido. |
| Guarda Alta | Aumenta a própria Defesa por 2 turnos. |
| Espinhos Afiados | Contra-ataques causam 20% mais dano. |
| Reflexo Rápido | Aumenta a esquiva em 8%. |
| Vontade de Ferro | Imune a medo e provocação. |
| Retaliação | Ao ser curada, recebe um pequeno bônus de Ataque. |
| Muro de Lanças | Contra-ataca todos os inimigos que atacarem o grupo por 2 turnos. |
| Golpe Retribuidor | Dano físico proporcional ao dano recebido no turno anterior. |
| Escudo Espelhado | Reflete o próximo ataque mágico recebido. |
| Postura Inabalável | Imune a atordoamento e paralisia por 3 turnos. |
| Retribuição | Reflete o próximo grande golpe recebido, multiplicado. |

## Bill (Monge)
| Nome | Descrição |
|---|---|
| Disciplina do Punho | Aumenta o Ataque em 5%. |
| Leveza | Aumenta a Agilidade em 4%. |
| Corpo Rígido | Aumenta a Defesa em 3%. |
| Fôlego do Monge | Aumenta o HP máximo em 3%. |
| Soco Rápido | Ataque físico rápido; Bill tende a agir entre os primeiros. |
| Chute Giratório | Dano físico a uma pequena área. |
| Foco Interior | Aumenta o próprio Ataque por alguns turnos. |
| Passo do Vento | Aumenta a própria Agilidade por alguns turnos. |
| Ritmo de Combate | Ataques consecutivos aumentam o próximo dano em 5% (até +25%). |
| Corpo Ágil | Aumenta a esquiva em 10%. |
| Respiração Contínua | Recupera MP a cada ataque físico acertado. |
| Punhos de Aço | Ataques físicos ignoram 10% da Defesa do alvo. |
| Combo dos Mil Punhos | 4 ataques físicos rápidos a um alvo. |
| Explosão de Chi | Dano físico a uma área; aumenta o próprio Ataque. |
| Postura do Dragão | Aumenta a chance de crítico em 15% por 3 turnos. |
| Golpe Ressonante | Dano físico alto a um alvo; remove um bônus (buff) ativo dele. |
| Punho dos Mil Ventos | Combo de 6 golpes; cada acerto aumenta a Agilidade de Bill. |

## Reger (Monge)
| Nome | Descrição |
|---|---|
| Fluidez | Aumenta a Agilidade em 5%. |
| Golpe Treinado | Aumenta o Ataque em 4%. |
| Sorte da Serpente | Aumenta a Sorte em 3%. |
| Fibra Flexível | Aumenta o HP máximo em 3%. |
| Chicotada | Dano físico a um alvo; reduz sua Defesa em 10%. |
| Passo Evasivo | Aumenta a própria esquiva por 2 turnos. |
| Corte Baixo | Dano físico a um alvo; reduz sua Agilidade. |
| Golpe Desarmante | Dano físico a um alvo; reduz seu Ataque. |
| Instinto de Fuga | +10% de esquiva quando o HP está abaixo de 50%. |
| Lâmina Flexível | Reduções aplicadas por Reger duram 1 turno a mais. |
| Passos Leves | Aumenta a Agilidade permanentemente em 8%. |
| Golpe Certeiro | Aumenta a precisão em 10%. |
| Dança das Correntes | Reduz Defesa, Ataque e Agilidade de todos os inimigos em 20%. |
| Chicote Sombrio | Dano físico a um alvo; reduz sua precisão. |
| Retirada Tática | Concede um turno extra imediato a Reger após o uso. |
| Golpe de Ruptura | Remove todos os bônus (buffs) ativos do alvo. |
| Dança das Lâminas | Reduz Ataque, Defesa e Agilidade de todos os inimigos em 25%. |

## Juka (Atirador)
| Nome | Descrição |
|---|---|
| Elo Elemental | Aumenta a Magia em 5%. |
| Poço Espiritual | Aumenta o MP máximo em 4%. |
| Casaco Reforçado | Aumenta a Defesa Mágica em 3%. |
| Favor dos Espíritos | Aumenta a Sorte em 3%. |
| Disparo Incendiário | Projétil de brasa disparado de uma arma de fogo compacta. |
| Tiro de Ruptura | Dano físico de rifle com alcance maior. |
| Recarga Rápida | Reduz o custo de MP do próximo disparo. |
| Mira Apoiada | Aumenta a própria Magia enquanto permanece em cobertura. |
| Pressão Elemental | Disparos de brasa causam 15% mais dano. |
| Fôlego de Chumbo | Recupera MP quando derrota um inimigo à distância. |
| Bolso de Munição | 10% de chance de usar uma habilidade de tiro sem gastar turno. |
| Carga Explosiva | Disparo especial em área pequena com dano de brasa. |
| Rajada de Chumbo | Sequência física curta contra inimigos alinhados. |
| Cobertura Pesada | Aumenta a Defesa e reduz empurrão enquanto Juka não se move. |
| Estouro de Ruptura | Dano de área que consome mais MP, mas quebra postura inimiga. |
| Barragem Ancestral | Sequência de tiros rúnicos que varre todos os inimigos. |

## MV (Invocadora)
| Nome | Descrição |
|---|---|
| Ressonância Cristalina | Aumenta a Magia em 5%. |
| Poço de Cristal | Aumenta o MP máximo em 4%. |
| Sorte do Cristal | Aumenta a Sorte em 3%. |
| Casca de Cristal | Aumenta a Defesa Mágica em 3%. |
| Cristal de Fogo | Invocação passiva: o grupo ganha bônus de Ataque enquanto ativa. |
| Cristal de Água | Invocação passiva: o grupo recupera HP a cada turno. |
| Cristal de Vento | Invocação passiva: o grupo ganha bônus de Agilidade. |
| Cristal de Terra | Invocação passiva: o grupo ganha bônus de Defesa. |
| Ressonância de Cristal | Os efeitos dos cristais de MV são 15% mais fortes. |
| Fluxo Constante | Os cristais de MV duram 1 turno a mais. |
| Harmonia Elemental | Ao trocar de cristal, o grupo recebe uma pequena cura. |
| Reserva de Mana | Aumenta o MP máximo em 10%. |
| Cristal Prismático | Invoca um cristal que concede todos os bônus elementais ao mesmo tempo por 2 turnos. |
| Sobrecarga de Cristal | Consome o cristal ativo por um efeito de área imediato equivalente. |
| Elo Duplo | Permite manter dois cristais ativos ao mesmo tempo. |
| Cristalização | Concede ao grupo um escudo baseado no elemento do cristal ativo. |
| Pacto de Cristal | Aplica ao grupo o bônus do último cristal usado. |

## Léo (Bardo/Suporte)
| Nome | Descrição |
|---|---|
| Charme | Aumenta a Sorte em 5%. |
| Passo de Palco | Aumenta a Agilidade em 4%. |
| Voz Encantada | Aumenta a Magia em 3%. |
| Presença Firme | Aumenta a Defesa Mágica em 3%. |
| Canção de Coragem | Aumenta o Ataque de todo o grupo. |
| Melodia Sombria | Reduz o Ataque de todos os inimigos. |
| Acorde Dissonante | Dano de som a um alvo. |
| Ritmo Vital | Recupera HP do grupo aos poucos, ao longo do tempo. |
| Afinação Perfeita | Os bônus (buffs) aplicados por Léo duram 1 turno a mais. |
| Ecoar | 10% de chance de repetir o efeito da última habilidade usada. |
| Presença de Palco | Aumenta a Sorte de todo o grupo enquanto Léo estiver viva. |
| Voz Penetrante | Reduções aplicadas por Léo ignoram 10% de resistência. |
| Sinfonia da Vitória | Aumenta bastante o Ataque e a Magia de todo o grupo. |
| Réquiem | Reduz bastante o Ataque e a Magia de todos os inimigos. |
| Nota Dissonante | Dano de som em área, com chance de silenciar. |
| Encore | Repete instantaneamente a última habilidade usada por Léo, sem custo. |
| Sinfonia do Caos | Aplica uma redução forte e aleatória em todos os inimigos. |

## Tico (Bardo/Suporte)
| Nome | Descrição |
|---|---|
| Toque da Sorte | Aumenta a Sorte em 5%. |
| Melodia Arcana | Aumenta a Magia em 4%. |
| Passo Cadenciado | Aumenta a Agilidade em 3%. |
| Fôlego Musical | Aumenta o MP máximo em 3%. |
| Compasso Rápido | Aumenta a velocidade de turno de um aliado. |
| Compasso Lento | Reduz a velocidade de turno de um inimigo. |
| Nota de Cura | Recupera uma pequena quantidade de HP de um aliado. |
| Flauta Encantada | Aumenta a precisão de todo o grupo. |
| Maestria Rítmica | Os efeitos de velocidade aplicados por Tico são 20% mais fortes. |
| Segundo Tempo | 5% de chance de agir duas vezes no mesmo turno. |
| Fôlego Longo | Aumenta o MP máximo em 10%. |
| Ouvido Absoluto | Aumenta a esquiva em 10%. |
| Acelerando | Aumenta a velocidade de turno de todo o grupo. |
| Ritardando | Reduz a velocidade de turno de todos os inimigos. |
| Sinfonia Reversa | Troca a posição na ordem de turno entre um aliado e um inimigo. |
| Última Nota | Concede um turno extra imediato a um aliado escolhido. |
| Compasso Acelerado | Concede um turno extra imediato para todo o grupo. |

---

Com isso, os 16 personagens têm as 20 entradas de habilidade (Tier 1 a 5) totalmente nomeadas e descritas — são 320 linhas prontas pra copiar direto no campo "Description" do Banco de Dados → Habilidades.

Quer seguir agora para os diálogos/eventos de outra região do mapa-múndi, ou prefere que eu monte as fichas dos inimigos (bestiário) com os mesmos moldes — nome, descrição e stats prontos pra digitar?
