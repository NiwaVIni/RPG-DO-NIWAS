# Especificação do Campo de Batalha

Escrita em 05/11/2026, pelo método de 30/09: **medir a referência, três
diferenças por rodada, capturas como prova.**

A cliente abriu o `.exe` de verificação em 05/11 e disse que o cenário de
batalha está muito feio. Ela tem razão, e o diagnóstico é de ORIGEM: os bonecos
são arte desenhada e o cenário é geometria gerada por código. Lado a lado, a
diferença fica brutal.

Esta página existe porque a pendência nunca atravessou da nota para o documento
da cliente. A decisão de 23/09/2026 diz *"Cidade e batalha: PENDENTES"*, e nem
a `Falta-Para-o-Beta.md` nem o `Registro-de-Decisoes.md` carregam uma linha
sobre isso — procurei nos dois. Não é tarefa atrasada: é tarefa que ninguém
podia pegar, porque não estava onde se procura trabalho.

---

## 1. A referência, medida

Duas das doze capturas que a cliente entregou em 23/09/2026 são de batalha.
Ficam fora da árvore, em `Pictures\WOLRD MAP\`, porque são capturas de um jogo
comercial — **deste documento só atravessam medidas e palavras**, nunca a
imagem.

| | A referência | O nosso campo em 05/11 |
|---|---|---|
| Árvore | **~2 H**, tronco visível, copa em camadas | **0,8 H** — lê como arbusto |
| Onde ela fica | fora da área de andar, emoldurando | espalhada **dentro** da arena |
| Chão | superfície contínua, trilha e grama como manchas grandes e moles | xadrez de alta frequência |
| Grade | **invisível, zero linha** | linha escura em cada casa |
| O que bloqueia | massas grandes nas laterais, saindo do quadro | peças pequenas no meio do caminho |
| Cor | cenário **dessaturado**; só os bonecos têm cor forte | cenário e bonecos competem |
| Sombra | mancha escura mole sob cada unidade | a conferir |

---

## 2. As duas coisas que NÃO se pode fazer, e por que

Estas duas estavam na primeira versão do plano e caíram ao ler a história
medida do `scripts/tactics3d/TerrainBuilder.gd`. Ficam escritas para ninguém
as propor de novo.

### 2.1 A moldura não vem para perto

A câmera tática orbita a até `raio * 1.35 * 2.2` do centro. Qualquer parede mais
próxima que isso passa a ficar **entre a lente e o campo**, e metade do quadro
vira um paredão. A primeira versão da gruta pôs o anel a **duas** unidades da
borda e está registrada no próprio arquivo como *"o pior erro visual deste
trabalho"*; hoje os anéis começam a **dezesseis**.

**O que fecha um espaço não é a parede estar perto — é ela ser alta e não ter
céu por cima dela.** A moldura pode subir (o que está fora do campo já vai a 13
e 18 unidades). Aproximar, não.

### 2.2 A arena não se esvazia

As casas que bloqueiam vêm do desenho ASCII em `TerrainMaps.gd`, e o desenho
ASCII é **geografia**: o que custa quanto, o que bloqueia, quem está em cima de
quê. Isso é regra de jogo, cobrada pela `CenariosTests` (casas pisáveis,
conexo, pontos de partida). Tirar as peças de dentro muda a batalha, não a
aparência.

O bioma diz a **matéria** de que a geografia é feita, e isso é desenho. É aí
que se mexe.

---

## 3. O defeito de verdade: a peça anã é uma CONTRADIÇÃO, não um tamanho errado

Há uma regra medida e correta: **nenhum obstáculo de arena passa de 0,8 H**
(1 H = 1,31 unidades de mundo). Acima disso a peça esconde um personagem e o
jogador perde a própria unidade atrás do cenário. A regra fica.

O erro não é a altura — é ter escolhido uma **árvore** para caber nela. Árvore
de 0,8 H não existe no mundo, então o olho lê maquete. Pedra, toco, moita,
tronco caído e coluna quebrada têm essa altura **de verdade**, e leem certo sem
nenhuma regra ser quebrada.

A referência não encolhe a árvore: ela **tira a árvore de dentro do tabuleiro**
e a deixa crescer na moldura, onde não há ninguém para esconder.

Biomas com `"bloqueio": "arvore"` hoje: mata e a praia de `entorno` oceano.

---

## 4. O que esta rodada muda — três diferenças, como manda o método

### 4.1 A grade NÃO some — e esta é a terceira coisa que não se pode fazer

Estava no plano e caiu ao ler o comentário que vive ao lado da linha que eu ia
mexer, em `_montar_tile`:

> *"com tampa por tile, a mesma textura de 32 pixels se repete casa a casa e o
> olho acha a grade na hora — num campo de batalha isso é DESEJÁVEL, porque a
> grade É a regra do jogo. Numa rua é defeito."*

E `_chao_continuo()` já existe como a alternativa, usada nas ruas. Ou seja: a
escolha foi feita, por campo, com os dois lados implementados.

**A referência é de um jogo cujas batalhas não têm grade tática** — os bonecos
andam livres por uma trilha. O nosso é um jogo de grade: o jogador precisa ver
onde cada casa começa para decidir o turno. Copiar "grade invisível" ficaria
mais bonito e pior de jogar, e nenhuma suíte pegaria isso, porque não é defeito
de código: é informação de regra apagada da tela.

**A lição geral, que vale para o resto desta conversão:** a referência e o nosso
jogo não têm as mesmas regras. O que atravessa é matéria, luz, cor e escala. O
que NÃO atravessa é o que a tela precisa dizer ao jogador.

### 4.2 O que esta rodada muda de fato

1. **O ruído de dentro da casa se acalma, e a borda dela continua legível.** São
   duas coisas que hoje saem da mesma textura: o contorno da casa (que é regra e
   fica) e o chiado de alta frequência dentro dela (que é sujeira e sai). Separar
   as duas é o conserto; apagar as duas junto é o erro de 4.1.
2. **A peça de dentro fica honesta.** Onde o bloqueio é `arvore`, dentro da
   arena passa a ser toco / moita / tronco caído, que são objetos de 0,8 H de
   verdade. A árvore inteira continua existindo — na moldura, onde já está e
   onde pode ser alta.
3. **A moldura sobe.** O que está fora do campo não tem teto, e hoje a mata em
   volta nasce a `raio + 2,6` com escala 2,4. Subir sem aproximar é o único eixo
   livre, e é o que faz a mata CERCAR em vez de enfeitar o fundo.

Fora desta rodada, anotado e não feito: dessaturar a paleta do cenário para os
bonecos carregarem a cor.

---

## 5. O que isto destrava, e que vale mais que as três

O cenário pintado — a decisão de 23/09 — parou por causa da **máscara de
profundidade**: dizer pixel a pixel a partir de que linha o cenário passa à
frente do boneco. Nunca foi construída aqui.

**Cenário que vive na moldura nunca se sobrepõe a ninguém**, porque está fora
do tabuleiro e atrás de todo mundo. Para a moldura, a máscara não é necessária.
Então o caminho pintado pode começar pela moldura e pelo chão — as duas
superfícies que ninguém atravessa — sem resolver antes o problema que o travou.

A recomendação escrita na `PROPOSTA_INTERIORES_PINTADOS.md` continua valendo
para o resto: sala-piloto antes de decidir, e converter tudo ou nada, nunca só
as telas importantes.

---

## 6. Como se confere

- **Captura antes e depois do mesmo campo**, no mesmo enquadramento. Número não
  decide isto; o olho na captura decide, e foi o olho que pegou que cortar a
  altura sem mexer na largura transforma o cone da árvore num disco.
- **As sete suítes**, porque a `CenariosTests` cobra 17 coisas por campo e
  nenhuma delas é sobre beleza — se alguma reprovar, a mudança saiu da matéria
  e entrou na geografia, que é o que não pode.
- **Duas armadilhas já medidas para quem for fotografar:** a `TacticsCamera`
  reescreve a pose da lente todo quadro, então câmera própria pede
  `set_process(false)`; e folha de contato montada em GDScript sai preta,
  porque `Image.load_from_file` não lê PNG gravado na MESMA execução — monte
  com Pillow.
