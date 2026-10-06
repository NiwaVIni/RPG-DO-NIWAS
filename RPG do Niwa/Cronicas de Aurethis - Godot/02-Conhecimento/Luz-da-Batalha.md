# A luz da batalha: o número

**03/10/2026.** Medição e alvo, para quem for aplicar em
`scenes/tactics/TacticsScene.gd`. **Eu não toquei no arquivo** — ele não é meu.
O que está aqui é o número e como conferi-lo depois.

---

## 1. O alvo, medido na foto do cliente

As duas fotos de batalha da referência (`20.19.22` e `20.19.04`), medidas pixel
a pixel:

| Medida | Foto 1 | Foto 2 | **Alvo** |
|---|---|---|---|
| Calor (R − B do quadro) | +0,131 | +0,149 | **+0,10 a +0,15** |
| Saturação mediana | 0,43 | 0,45 | **0,42 a 0,46** |
| Luminância mediana | 0,33 | 0,35 | **0,32 a 0,36** |
| Quadro acima de 0,6 de luz | 2,1 % | 2,5 % | **2 % a 3 %** |

**O campo de batalha é o lugar MAIS quente e MAIS colorido da referência.** Ele
é mato e terra; a regra de dessaturar vale para a pedra — rua e interior, em
0,15 a 0,20 —, e aqui ela é o contrário. Ver
[Guia de Estilo dos Cenários](Guia-de-Estilo-Cenarios.md), seção 1.

## 2. Onde nós estamos

| Medida | Nós | Alvo | Distância |
|---|---|---|---|
| Calor | **−0,022** | +0,10 a +0,15 | **frio**, e é a maior distância das três cenas |
| Saturação | 0,29 | 0,42 a 0,46 | **baixa** demais |
| Luminância mediana | 0,27 | 0,32 a 0,36 | um pouco escura |
| Acima de 0,6 | 4,7 % | 2 % a 3 % | **alta** demais |

> **Ressalva honesta sobre estes quatro números.** Eles saíram de
> `capturas/tres/2_vitoria_batalha_normal.png`, que é uma captura com a faixa da
> HUD, o letreiro de vitória e a **grade azul** por cima do chão. A grade puxa o
> calor para baixo e os brancos da interface inflam o "acima de 0,6". Tentei
> capturar um campo limpo e não consegui: `-- --mapa <id>` escolhe o campo, mas
> a cena abre no mapa-múndi e não entra sozinha na batalha. **Quem for aplicar,
> tire a captura limpa primeiro** (seção 4) — o sinal de que a cena está fria é
> seguro, a casa decimal não.

## 3. De onde vem o frio, e é conta, não opinião

A luz da batalha tem três termos:

| Termo | Cor | Energia | R − B da cor | Contribuição |
|---|---|---|---|---|
| sol | `(1,00 0,94 0,84)` | 1,75 | +0,160 | **+0,280** |
| luz fria | `(0,68 0,78 1,00)` | 0,62 | **−0,320** | **−0,198** |
| ambiente | do CÉU (`AMBIENT_SOURCE_SKY`), horizonte de baixo `(0,27 0,24 0,27)` | 0,98 | **0,000** | **~0,000** |

O sol já é quente. **Quem come o calor é a luz fria**, que devolve dois terços
do que o sol dá, e o **ambiente, que é o termo de maior peso depois do sol,
chega neutro** — ele vem do céu, e a cor de baixo do céu é cinza-violeta.
Resultado: a soma das direcionais fica em +0,082 e o ambiente não ajuda.
E ambiente é o que pinta tudo o que está na sombra, que é a maior parte do
quadro.

## 4. O que fazer, na ordem — e a armadilha que já custou uma tentativa

**Primeiro tire o frio, depois ponha o calor.** Não é a mesma coisa.

| Passo | Mexer em | De | Para | Efeito esperado no calor |
|---|---|---|---|---|
| 1 | cor da **luz fria** | `(0,68 0,78 1,00)` | `(0,84 0,86 0,94)` | −0,198 → −0,062 (**+0,136**) |
| 2 | **medir** | — | — | se já estiver em +0,10, **pare aqui** |
| 3 | horizonte de baixo do céu | `(0,27 0,24 0,27)` | `(0,30 0,26 0,22)` | **+0,078** no termo de ambiente |
| 4 | **medir de novo** | — | — | — |

> **A armadilha, e eu caí nela ontem na vila.** Esquentar o AMBIENTE com um
> tinte forte sobe a saturação de todas as superfícies junto: na vila o calor
> entrou na faixa (+0,040 → +0,066) e a saturação saiu dela (0,19 → 0,28), e eu
> desfiz. **A referência é quente com o calor na LUZ, não na superfície.**
> Na batalha a saturação precisa subir (0,29 contra 0,43), então aqui os dois
> andam juntos — mas o teto continua valendo.

**Regras de parada, qualquer uma que estoure manda voltar um passo:**

- saturação acima de **0,48**;
- quadro acima de 0,6 de luz passando de **3,5 %** (já estamos em 4,7 %: isto
  tem de **cair**, não subir);
- luminância mediana acima de **0,38**.

## 5. Como se mede, para conferir depois

1. **Captura limpa**, sem HUD, sem letreiro e **sem a grade azul** — ela é
   interface, e medir com ela dentro mede a interface junto. Campo de mata
   (`clareira` ou `mata`), que é o que a referência mostra.
2. Sobre a imagem inteira: média de R, G e B; **calor = média(R) − média(B)**;
   saturação e luminância **medianas** (HSV e 0,2126 R + 0,7152 G + 0,0722 B);
   e a fração de pixels acima de 0,6 de luminância.
3. Comparar com a tabela da seção 1.

O mesmo procedimento que mediu a água dos povoados e os interiores; os números
deste documento e os do guia saíram todos dele, e por isso são comparáveis entre
si.

---

**Resumo em uma linha, para quem for aplicar:** esfrie menos antes de esquentar
mais — a luz fria de `(0,68 0,78 1,00)` é o termo que está comendo o calor, e
mexer nela sozinha já deve pôr a cena dentro da faixa.
