# Glossário

Termos do universo e do projeto. Quando um termo tem um nome no código e outro
na conversa, os dois estão aqui — é a tradução que evita mal-entendido entre uma
sessão e outra.

## Do universo do jogo

| Termo | O que é |
|---|---|
| **Aurethis** | o mundo do jogo. Dá nome ao título e aos Picos de Aurethis |
| **Ânima** | o recurso mágico. É o nome do MP neste jogo — habilidade nenhuma deve dizer "MP" na tela |
| **Vigor** | vida máxima (MHP na tabela de atributos) |
| **Guarda** | defesa física (DEF). Também é o nome de uma condição temporária |
| **Arcano** | magia de ataque (MAT) |
| **Assinatura** | a habilidade única e intransferível de cada herói. Não repete entre os 16 e continua reconhecível mesmo quando a árvore cresce |
| **Traço** | a passiva de identidade de cada herói (Rocha, Brasa Viva, Rapina, Caçador de Ecos…). Única por pessoa |
| **Adereço** | a peça de cabeça/silhueta que identifica o herói de longe. Única por pessoa |
| **Eco** | elemento de som/ressonância — e também a família de monstros dos mortos-vivos ecoantes |
| **Brasa** | o elemento de fogo deste jogo. Não se escreve "Fogo" |

## Os sete elementos

`Físico`, `Brasa`, `Gelo`, `Terra`, `Luz`, `Sombra`, `Eco`.
Fonte: `scripts/tactics/Elements.gd`. Multiplicadores: Imune 0,0 · Forte 0,55 ·
Neutro 1,0 · Fraco 1,55.

## As catorze condições temporárias

Fonte: `scripts/tactics/Condicoes.gd`. **Quatro** famílias: as que causam dano
por turno, as que multiplicam um atributo, as que reduzem dano recebido e as
MARCAS, cuja regra não cabe num número e mora no `TacticsBattle` — por isso a
receita de cada marca traz `lida_por`, dizendo em que arquivo a regra está.

> **Eram sete até 29/10/2026, neste documento.** A tabela do jogo tinha catorze
> desde antes disso, e uma cobrança vermelha do `TacticsTests` perguntou por
> semanas qual dos dois estava velho — sem responder sozinha, porque ancorar em
> catorze "porque é o que tem" seria a tabela escrevendo o próprio gabarito. O
> cliente decidiu: o documento estava velho. As sete que faltavam estão abaixo.

| Condição | Família | Turnos | Efeito |
|---|---|---|---|
| Veneno | dano | 3 | perde vida no começo de cada turno (fatia 0,35, Sombra) |
| Queimadura | dano | 2 | queima forte e curto (fatia 0,55, Brasa) |
| Bênção | modificador | 3 | ATK ×1,20 |
| Guarda | modificador | 3 | DEF ×1,20 |
| Fragilidade | modificador | 3 | DEF ×0,80 |
| Foco | modificador | 3 | MAT ×1,20 |
| Lentidão | modificador | 3 | **mexe no alcance de movimento, não em AGI** |
| Cegueira | modificador | 2 | ATK ×0,55 — quem não enxerga não mira |
| Silêncio | modificador | 2 | MAT ×0,55. **Pedida como bloqueio de magia e negada assim:** bloquear ação seria a única condição que impede em vez de piorar |
| Pés de Gelo | modificador | 2 | alcance de movimento ×0,35. **Pedida como `congelamento`** (perder o turno) e negada pela mesma razão; o nome diz o que acontece — congela os pés, não o turno |
| Proteção | redução | 3 | sofre **metade** do dano físico |
| Barreira | redução | 3 | sofre **metade** do dano mágico |
| Reflexo | marca | 3 | a magia de dano mirada nele volta para quem lançou, uma vez, recalculada contra a defesa do lançador (`TacticsBattle.usar_habilidade`) |
| Pressa | marca | **1** | age antes de todos os inimigos na próxima rodada. Dura um turno de propósito: vale por UMA rodada (`TacticsBattle._nova_rodada`) |

> Lentidão mexe em movimento por medição, não por gosto: pendurada em AGI ela
> deu 17,6 turnos contra 17,6 em cem batalhas — conteúdo morto. Num jogo de
> grade, "lento" quer dizer alcançar menos casas.

## Do projeto e do processo

| Termo | O que é |
|---|---|
| **Fase** | uma das 6 etapas de desenvolvimento. Ver [`04-Desenvolvimento/`](../04-Desenvolvimento/) |
| **Processo** | um trabalho dentro de uma fase, com checklist próprio |
| **Divisão / Frente** | o time (ou a sessão de IA) responsável por uma área. Nomenclatura do histórico — ver [Log de Sessões](../06-Logs/Log-Sessoes-IA.md) |
| **Folha de contato** | uma imagem com os 16 (ou os 83 bichos) lado a lado, gerada por ferramenta em `tools/`. **É onde a arte se julga** — nunca na captura do jogo |
| **Captura** | print gerado pelo harness com `--snap <caminho>`, guardado em `capturas/` |
| **Prova visual ou numérica** | a captura ou a saída de ferramenta que acompanha uma entrega. Afirmar sem mostrar não conta como entrega |
| **Conferido por reversão** | teste que só conta depois de reprovar com o conserto desfeito. Teste que passa antes e depois não testa nada |
| **Célula** | um quadro de pose dentro da folha de sprite importada |
| **Nó marco** | nó de evolução importante na árvore de progressão, oposto ao nó de atributo |
| **Meio de travessia** | como o grupo passa de um campo a outro: `a_pe`, `barca`, `corda`, `tunel`. Só `a_pe` é grátis |
| **Macrobioma** | um dos 4 territórios do mapa (floresta, deserto, planície, montanha nevada). **Ainda não existe como camada no código** |

## Nomes canônicos dos 16

Escreva assim, sempre: **Alan, Bill, Bradesko, Gabideus, Juka, Kobbin, Léo, Lu,
Lucca, MV, Mirim, Niwa, Reger, Ronin, Thauan, Tico.**

O **Mirim** (Alquimista) entrou em 13/09/2026 na vaga do **Vicent**, que saiu do
projeto (ADR-017 e ADR-018).

Nomes antigos que **não devem voltar**: `Hanz` (virou Thauan) e `Mirin` (virou
Tico). `Mirin`, com N, não é o `Mirim`, com M. Cuidado com duas grafias que sobrevivem em arquivos:
`data/characters/Bradesco.tres` e os ids `bradesco_*` usam **c**, enquanto o
nome exibido é **Bradesko** com **k**. Ver a pendência de grafia no
[Registro de Decisões](Registro-de-Decisoes.md).
