# Proposta: migrar os interiores para fundo pintado?

Avaliação pedida pelo Diretor em 30/09/2026. **Nada foi migrado, e nada será
migrado antes da resposta do cliente.** O que está escrito aqui é o que eu
mediria e pagaria, e o que eu recomendo.

A pergunta, nas palavras dela: vale migrar os interiores para **fundo pintado
com colisão e portas por cima** — como o mapa-múndi já é —, tudo ou só nas salas
mais importantes?

---

## Resposta curta

**Vale, e não agora.** Vale porque é literalmente a técnica da referência, e
porque cada defeito que sobrou na sala refeita é um defeito que a pintura não
tem. Não agora porque o que decide o custo — a **máscara de profundidade** — é
uma peça que nós ainda não construímos nenhuma vez, e chutar o preço dela seria
o mesmo que chutar o prazo.

**E, se for, é tudo — nunca "só as salas importantes".** Duas técnicas de
cenário na mesma vila é a mistura que o cliente já recusou uma vez, quando
sprites de duas resoluções apareceram na mesma tela.

O caminho que proponho: **uma sala-piloto pintada, medida contra a mesma sala
gerada.** Uma semana de trabalho responde o que três páginas de estimativa não
respondem, e a decisão do cliente passa a ser entre duas imagens e dois custos,
não entre duas promessas.

---

## O que a pintura resolve (e é bastante)

Os cinco itens que sobraram da rodada de hoje (ver
[Especificação dos Interiores](02-Conhecimento/Especificacao-Interiores.md),
seção 10) são, todos, problemas de **quantidade de detalhe por pixel**:

| O que sobrou hoje | O que a pintura faz com isso |
|---|---|
| Família clara em 1,8 % contra 4,1 % da foto | some: a luz da janela e a louça são pintadas onde se quer |
| Móvel 30 % mais escuro que o da referência | some: não há tonalização por face a compensar |
| Sem sombra de contato sob ninguém | continua — é do sprite, não do cenário |
| Só 15 objetos, contra 18 | some: objeto pintado custa pincelada, não malha |
| Textura de parede pobre | some |

E há um ganho que nem estava na lista: **cada sala poderia ser diferente da
outra.** Hoje as vinte salas são a mesma caixa de 7 × 6 com a mobília trocada,
porque desenhar vinte plantas em código é caro. Vinte pinturas são vinte
lugares.

---

## O que ela custa

### 1. A máscara de profundidade — o item que decide tudo

No 3D, quando o grupo passa atrás da estante, o motor resolve sozinho. Numa
pintura chapada não existe "atrás": é preciso dizer, por pixel, **a partir de
que linha do chão aquele pedaço de cenário passa à frente de quem anda**. Isso é
uma segunda imagem por sala, e um pedaço de código que ainda não existe aqui.

É a peça que faz um cômodo pintado ler como cômodo em vez de ler como papel de
parede, e é a única coisa desta lista cujo custo eu não sei estimar com
honestidade. Por isso o piloto.

### 2. Duas fontes de verdade onde hoje há uma

Hoje o mapa ASCII de 7 × 6 é o cenário **e** a colisão **e** o lugar das portas,
dos móveis e de quem atende. Com a pintura, o ASCII vira só a colisão, e ele
passa a ter de bater com a pintura **célula a célula**. Duas coisas que precisam
concordar e moram em arquivos diferentes desencontram — é a armadilha que já
custou capturas neste projeto mais de uma vez (objeto declarado numa célula,
desenhado na vizinha).

Dá para cobrar por teste: a célula bloqueada tem de ter coisa pintada em cima.
Mas o teste precisa de uma marcação na pintura, e isso é mais trabalho de autoria
por sala.

### 3. A arte: vinte imagens, e quem as faz

Vinte salas. A pintura tem de sair no mesmo ângulo, na mesma paleta e na mesma
escala — e a especificação de hoje já é exatamente essa folha de instruções, o
que torna este o momento mais barato de começar. Ainda assim é arte nova, e arte
nova é o gargalo conhecido deste projeto.

### 4. O que se perde

- **Girar a câmera** (Q/E) dentro de casa acaba: pintura tem um ângulo só. A
  referência do cliente também tem um ângulo só por cômodo, então isto é mais
  perda de recurso do que perda de qualidade — mas é uma decisão dele, não minha.
- **Sala e masmorra deixam de ser a mesma coisa.** Hoje vila, casa, salão e
  masmorra são o mesmo tipo de lugar, com o mesmo construtor e a mesma grade, e
  a batalha da masmorra acontece no próprio cenário. Pintar as salas parte essa
  abstração em duas. Não é impeditivo — só é preciso saber que é o preço.
- **A luz da janela** deixa de ser luz e vira tinta. Nenhuma perda visual; perde
  quem quisesse, um dia, mudar a hora do dia.

---

## O que eu recomendo, em ordem

1. **Terminar as dezenove salas geradas no padrão de hoje.** É barato — a paleta
   e a lente já são as novas; falta a densidade, que é dado, não código. Isso
   entrega vinte cômodos aceitáveis independentemente da decisão maior, e não é
   trabalho jogado fora: a planta densa de cada sala é o esboço da pintura dela.

2. **Uma sala-piloto pintada**, o próprio Armazém do cais, com máscara de
   profundidade de verdade e portas por cima. Sai a foto das duas lado a lado e
   o custo medido, não estimado.

3. **O cliente decide entre as duas imagens.** Se for pintura, converte-se
   **tudo**, na ordem em que o jogador visita.

**O que eu não recomendo:** pintar "só as salas importantes". Uma taberna
pintada e a casa ao lado gerada, na mesma vila, a dois passos de distância, é
exatamente o tipo de diferença que o olho pega na primeira porta.
