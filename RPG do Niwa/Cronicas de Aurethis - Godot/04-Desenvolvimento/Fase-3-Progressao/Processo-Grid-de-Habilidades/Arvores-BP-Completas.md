> **Atenção ao ler.** Era `docs/Arvores_BP_Completas.md`, movido em 11/09/2026.
> É o **contrato das dezesseis árvores** e continua sendo referência — o
> `scripts/tactics/Condicoes.gd` aponta para ele.
>
> Mas está escrito por **classe antiga** (Guerreiro, Ladino, Mago, Clérigo,
> Tanque, Monge, Atirador/Invocador, Bardo), e essa camada contradiz a tabela
> fechada dos 16. **A tabela que manda é a da ADR-003.** Ver a Pendência C em
> [Registro de Decisões](../../../00-Coordenacao/Registro-de-Decisoes.md).
>
> O documento "anterior" citado logo abaixo era `Sistemas_Detalhados_e_Conteudo.md`,
> removido com a saída do RPG Maker (ADR-001).

---

# Sistemas Detalhados e Conteúdo — Parte 3
### Árvores de BP completas (Tier 1–4) dos 15 personagens restantes

Segue o mesmo modelo da seção 2.1 do documento anterior (T1 = 4 passivos de +3-5% em atributo, 8 BP cada · T2 = 4 ativos básicos, 18 BP cada · T3 = 4 passivos de traço único, 30 BP cada · T4 = 4 ativos avançados, 45 BP cada). A assinatura T5 de cada um já estava definida na tabela da Parte 2 — não repeti aqui pra não duplicar.

---

## Guerreiro

### Lu (dano explosivo, baixa defesa)
- **T1**: +5% ATK · +4% AGI · +3% MHP · +3% LUK
- **T2**: *Golpe Duplo* (dois ataques físicos, 70% dano cada) · *Fúria Crescente* (buff próprio de ATK, aumenta a cada turno até 3x) · *Machado Girante* (dano físico em área, 100%) · *Investida Bruta* (dano físico + ignora 15% da DEF do alvo)
- **T3**: *Sangue Fervente* (cada golpe recebido aumenta seu próximo ataque em 5%, acumula até 30%) · *Instinto Selvagem* (+15% chance de crítico, mas -10% DEF) · *Fôlego de Batalha* (recupera MP ao acertar críticos) · *Peso do Machado* (dano físico +10%, mas -8% AGI)
- **T4**: *Chuva de Golpes* (4 ataques físicos em um alvo, 60% dano cada) · *Corte Devastador* (dano físico massivo, 220%, mas Lu fica vulnerável no turno seguinte) · *Grito Selvagem* (debuffa DEF de todos os inimigos em 20%) · *Machado Ardente* (dano físico + fogo em área)

---

## Ladino

### Alan (velocidade, disparos múltiplos)
- **T1**: +5% AGI · +3% ATK · +3% LUK · +3% MHP
- **T2**: *Tiro Rápido* (disparo físico + sempre age primeiro no turno) · *Projétil Envenenado* (dano físico + aplica veneno) · *Passo Sombrio* (esquiva garantida no próximo ataque inimigo) · *Ataque Furtivo* (dano dobrado se usado no primeiro turno da batalha)
- **T3**: *Reflexos Aguçados* (+12% de esquiva) · *Rajada Curta* (10% de chance de atacar duas vezes por comando) · *Veneno Latente* (venenos causados por Alan causam 30% a mais de dano) · *Passo Leve* (AGI +10%, mas -8% MHP)
- **T4**: *Dança dos Disparos* (3 tiros físicos distribuídos entre inimigos diferentes) · *Golpe Paralisante* (dano físico + chance alta de paralisar) · *Sombra Dupla* (cria uma cópia ilusória que absorve um ataque) · *Execução* (dano triplicado contra alvos com menos de 25% HP)

### Thauan (dano à distância, mira crítica)
- **T1**: +5% ATK · +4% LUK · +3% AGI · +3% MHP
- **T2**: *Flecha Certeira* (ataque à distância com +10% de chance de crítico) · *Tiro Duplo* (duas flechas no mesmo alvo, 65% dano cada) · *Flecha Perfurante* (ignora 20% da DEF do alvo) · *Mira Firme* (buff próprio: +15% crítico por 3 turnos)
- **T3**: *Olho de Falcão* (+15% de precisão e alcance de crítico) · *Carcaj Infinito* (5% de chance de não gastar munição/MP) · *Flecha Fria* (ataques têm 10% de chance de reduzir AGI do alvo) · *Instinto de Caçador* (dano +20% contra inimigos voadores/bestas)
- **T4**: *Chuva de Flechas* (ataque em área, 110% dano) · *Tiro Certeiro* (crítico garantido, mas custa mais MP) · *Flecha Explosiva* (dano físico + fogo em pequena área) · *Marca do Caçador* (aplica uma marca no alvo; todos os aliados causam +10% de dano nele por 3 turnos)

---

## Mago

### Vicent (água/gelo, controle de área)
- **T1**: +5% MAT · +4% MMP · +3% MDF · +3% AGI
- **T2**: *Lança de Gelo* (dano de gelo em um alvo) · *Névoa Fria* (reduz AGI de todos os inimigos em 15%) · *Onda* (dano de água em área pequena) · *Escudo de Água* (buff de MDF em um aliado)
- **T3**: *Afinidade Glacial* (dano de gelo +15%) · *Correntes Frias* (5% de chance de congelar em qualquer ataque de gelo) · *Fluxo Constante* (recupera MP no início de cada turno) · *Barreira Líquida* (reduz dano físico recebido em 10%)
- **T4**: *Tempestade Glacial* (dano de gelo em área grande + chance de congelar) · *Prisão de Gelo* (imobiliza um único alvo por 2 turnos) · *Maré Curativa* (cura em área pequena, bônus por ser Maga de água) · *Coração Congelante* (debuff: reduz ATK e MAT do alvo em 25%)

### Bradesco (fogo, dano em área)
- **T1**: +5% MAT · +4% MMP · +3% MDF · +3% LUK
- **T2**: *Bola de Fogo* (dano de fogo em um alvo) · *Explosão* (dano de fogo em área pequena) · *Chama Persistente* (aplica queimadura) · *Ignição* (buff próprio: +20% MAT por 3 turnos)
- **T3**: *Afinidade Ígnea* (dano de fogo +15%) · *Combustão* (queimaduras causadas por Bradesco causam +25% de dano) · *Fúria das Chamas* (quanto menor o HP de Bradesco, maior o dano de fogo) · *Resistência ao Calor* (imune a queimadura)
- **T4**: *Chuva de Meteoros* (maior dano em área de fogo do grupo, exceto assinatura) · *Círculo de Fogo* (dano contínuo em área por 3 turnos) · *Explosão em Cadeia* (dano aumenta a cada inimigo atingido no mesmo turno) · *Fênix Menor* (uma vez por batalha, revive automaticamente com 30% HP se cair)

---

## Clérigo

### Gabideus (cura em área, ressurreição)
- **T1**: +5% MMP · +4% MDF · +3% MAT · +3% LUK
- **T2**: *Cura* (recupera HP de um aliado) · *Cura em Grupo* (recupera HP de todo o grupo, quantidade menor) · *Bênção* (remove um status ruim) · *Luz Guardiã* (buff de MDF em grupo)
- **T3**: *Toque Vital* (curas +15% de eficácia) · *Graça Divina* (5% de chance de curar de graça, sem gastar MP) · *Ressonância* (curas em grupo também removem um status ruim aleatório) · *Vínculo Sagrado* (quando um aliado morre, Gabideus recebe um pequeno buff de MAT por vingança)
- **T4**: *Cura Maior em Grupo* (cura grande em todo o grupo) · *Ressurreição* (revive um aliado caído com 50% HP) · *Purificação* (remove todos os status ruins do grupo) · *Escudo de Luz* (grupo recebe um escudo que absorve dano por 2 turnos)

### Lucca (cura single-target + tank leve)
- **T1**: +5% MMP · +4% DEF · +3% MDF · +3% MHP
- **T2**: *Cura Concentrada* (cura forte em um único aliado) · *Golpe Sagrado* (dano físico + luz em um inimigo) · *Proteção* (buff de DEF em um aliado) · *Mãos Curativas* (cura + remove veneno)
- **T3**: *Devoção* (curas em aliados com menos de 30% HP são 25% mais fortes) · *Armadura da Fé* (+10% DEF permanente) · *Segunda Chance* (uma vez por batalha, sobrevive com 1 HP a um golpe fatal) · *Presença Serena* (reduz chance de aliados entrarem em pânico/medo)
- **T4**: *Cura Total Individual* (recupera 100% HP de um único aliado) · *Martelo da Justiça* (dano físico + luz alto em um alvo, chance de atordoar) · *Muralha da Fé* (buff forte de DEF/MDF em um aliado por 3 turnos) · *Renascimento* (revive um aliado com 100% HP, uso único por batalha)

---

## Tanque

### Kobbin (provocar, redução de dano)
- **T1**: +5% DEF · +4% MHP · +3% MDF · +3% ATK
- **T2**: *Provocar* (força inimigos a mirar em Kobbin por 1 turno) · *Golpe de Escudo* (dano físico + chance de atordoar) · *Postura Defensiva* (reduz dano recebido em 30% por 1 turno) · *Escudo Reforçado* (buff de DEF próprio)
- **T3**: *Resiliência* (+10% MHP permanente) · *Contra-ataque Básico* (10% de chance de revidar ao ser atacado) · *Pele Grossa* (reduz dano de área recebido em 15%) · *Fôlego de Ferro* (recupera HP ao final de cada turno)
- **T4**: *Provocar Avançado* (todos os inimigos miram em Kobbin por 2 turnos, +20% DEF nesse período) · *Golpe Sísmico* (dano físico em área) · *Bastião* (reduz todo dano do grupo em 20% por 2 turnos) · *Fúria do Guardião* (quanto menor o HP de Kobbin, maior sua DEF, até +40%)

### Niwa (contra-ataque, reflexo de dano)
- **T1**: +5% DEF · +4% MHP · +3% AGI · +3% ATK
- **T2**: *Golpe de Lança* (ataque físico básico com alcance) · *Postura de Espinhos* (30% de chance de revidar ataques recebidos) · *Escudo Refletor* (chance de refletir um ataque mágico) · *Guarda Alta* (buff de DEF por 2 turnos)
- **T3**: *Espinhos Afiados* (contra-ataques causam +20% de dano) · *Reflexo Rápido* (+8% de esquiva) · *Vontade de Ferro* (imune a medo/provocação) · *Retaliação* (ao ser curada, ganha um pequeno buff de ATK)
- **T4**: *Muro de Lanças* (contra-ataca todos os inimigos que atacarem o grupo por 2 turnos) · *Golpe Retribuidor* (dano físico proporcional ao dano recebido no turno anterior) · *Escudo Espelhado* (reflete o próximo ataque mágico recebido) · *Postura Inabalável* (imune a atordoamento/paralisia por 3 turnos)

---

## Monge

### Bill (combos, buffs próprios)
- **T1**: +5% ATK · +4% AGI · +3% DEF · +3% MHP
- **T2**: *Soco Rápido* (ataque físico rápido, sempre entre os primeiros a agir) · *Chute Giratório* (dano físico em área pequena) · *Foco Interior* (buff próprio de ATK) · *Passo do Vento* (buff próprio de AGI)
- **T3**: *Ritmo de Combate* (cada ataque consecutivo de Bill aumenta seu próximo dano em 5%, até 25%) · *Corpo Ágil* (+10% de esquiva) · *Respiração Contínua* (recupera MP a cada ataque físico acertado) · *Punhos de Aço* (ataques físicos ignoram 10% da DEF)
- **T4**: *Combo dos Mil Punhos* (4 ataques físicos rápidos em um alvo) · *Explosão de Chi* (dano físico em área + buff próprio de ATK) · *Postura do Dragão* (por 3 turnos, todos os ataques de Bill têm +15% de crítico) · *Golpe Ressonante* (dano físico alto + remove um buff do alvo)

### Reger (debuffs físicos, mobilidade)
- **T1**: +5% AGI · +4% ATK · +3% LUK · +3% MHP
- **T2**: *Chicotada* (ataque físico + reduz DEF do alvo em 10%) · *Passo Evasivo* (buff próprio de esquiva por 2 turnos) · *Corte Baixo* (dano físico + reduz AGI do alvo) · *Golpe Desarmante* (dano físico + reduz ATK do alvo)
- **T3**: *Instinto de Fuga* (+10% de esquiva quando HP abaixo de 50%) · *Lâmina Flexível* (debuffs causados por Reger duram 1 turno a mais) · *Passos Leves* (+8% AGI permanente) · *Golpe Certeiro* (+10% precisão)
- **T4**: *Dança das Correntes* (reduz DEF, ATK e AGI de todos os inimigos em 20%) · *Chicote Sombrio* (dano físico + escurece a visão do alvo, reduzindo sua precisão) · *Retirada Tática* (Reger ganha um turno extra imediato após usar esta habilidade) · *Golpe de Ruptura* (remove todos os buffs do alvo)

---

## Atirador / Invocador

### Juka (arma de fogo pesada e cobertura)
- **T1**: +5% ATK · +4% MHP · +3% DEF · +3% LUK
- **T2**: *Disparo Incendiário* (projétil de brasa em alvo único) · *Tiro de Ruptura* (dano físico de rifle com alcance maior) · *Recarga Rápida* (reduz o custo de MP do próximo disparo) · *Postura de Cobertura* (buff defensivo enquanto mantém posição)
- **T3**: *Mira Apoiada* (+10% de dano quando não se move antes de atirar) · *Pressão Elemental* (disparos de brasa causam +15% de dano) · *Fôlego de Chumbo* (recupera MP ao derrubar inimigo à distância) · *Bolso de Munição* (10% de chance de habilidade de tiro não gastar turno)
- **T4**: *Carga Explosiva* (tiro de brasa em área pequena) · *Rajada de Chumbo* (sequência física contra inimigos alinhados) · *Cobertura Pesada* (DEF alta enquanto segura posição) · *Estouro de Ruptura* (dano de área que quebra postura inimiga)

### MV (buffs de equipe via invocações)
- **T1**: +5% MAT · +4% MMP · +3% LUK · +3% MDF
- **T2**: *Cristal de Fogo* (invocação passiva: grupo ganha +ATK enquanto ativa) · *Cristal de Água* (invocação passiva: grupo recupera HP por turno) · *Cristal de Vento* (invocação passiva: grupo ganha +AGI) · *Cristal de Terra* (invocação passiva: grupo ganha +DEF)
- **T3**: *Ressonância de Cristal* (efeitos dos cristais de MV são 15% mais fortes) · *Fluxo Constante* (cristais duram +1 turno) · *Harmonia Elemental* (ao trocar de cristal, o grupo recebe uma cura pequena) · *Reserva de Mana* (MMP +10%)
- **T4**: *Cristal Prismático* (invoca um cristal que concede todos os 4 bônus ao mesmo tempo, por 2 turnos) · *Sobrecarga de Cristal* (consome o cristal ativo para um efeito de área imediato equivalente) · *Elo Duplo* (permite dois cristais ativos simultaneamente) · *Cristalização* (dá ao grupo um escudo baseado no elemento do cristal ativo)

---

## Bardo/Suporte

### Léo (buffs/debuffs em massa)
- **T1**: +5% LUK · +4% AGI · +3% MAT · +3% MDF
- **T2**: *Canção de Coragem* (buff de ATK em grupo) · *Melodia Sombria* (debuff de ATK nos inimigos) · *Acorde Dissonante* (dano de som em um alvo) · *Ritmo Vital* (cura pequena em grupo ao longo do tempo)
- **T3**: *Afinação Perfeita* (buffs de Léo duram +1 turno) · *Ecoar* (10% de chance de repetir o efeito da última habilidade usada) · *Presença de Palco* (+10% LUK do grupo enquanto Léo estiver viva) · *Voz Penetrante* (debuffs de Léo ignoram 10% de resistência)
- **T4**: *Sinfonia da Vitória* (buff grande de ATK/MAT em todo o grupo) · *Réquiem* (debuff grande de ATK/MAT em todos os inimigos) · *Nota Dissonante* (dano de som em área + chance de silenciar) · *Encore* (repete instantaneamente a última habilidade usada por Léo, sem custo)

### Tico (controle de turno, haste/slow)
- **T1**: +5% LUK · +4% MAT · +3% AGI · +3% MMP
- **T2**: *Compasso Acelerado* (aumenta a velocidade de turno de um aliado) · *Compasso Lento* (reduz a velocidade de turno de um inimigo) · *Nota de Cura* (cura pequena em um aliado) · *Flauta Encantada* (buff de precisão em grupo)
- **T3**: *Maestria Rítmica* (efeitos de velocidade de Tico são 20% mais fortes) · *Segundo Tempo* (5% de chance de agir duas vezes no mesmo turno) · *Fôlego Longo* (MMP +10%) · *Ouvido Absoluto* (+10% de esquiva)
- **T4**: *Acelerando* (aumenta a velocidade de turno de todo o grupo) · *Ritardando* (reduz a velocidade de turno de todos os inimigos) · *Sinfonia Reversa* (troca a posição de turno de um aliado com a de um inimigo) · *Última Nota* (concede um turno extra imediato para um único aliado à sua escolha)

---

Com isso, os 16 personagens estão com as árvores de BP completas (T1 a T5) e prontos pra digitar no Skill Learn System. Quer que eu escreva agora os textos de descrição de cada habilidade (pra colocar direto no campo de descrição do Banco de Dados), ou prefere seguir para os eventos/diálogos de outra região do mapa-múndi?
