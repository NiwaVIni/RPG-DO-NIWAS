# Riscos

Ordenados por **exposição** (probabilidade × impacto). Risco que já se
materializou fica marcado — é o mais confiável dos avisos, porque já cobrou.

---

## R-01 · A arte do bestiário é o gargalo do projeto
**Probabilidade:** alta · **Impacto:** alto

60 fichas existem com números, testes e balanço, mas boa parte da arte é
silhueta emprestada ou recoloração procedural. Com a câmera afastada, a cor
morre e Alcateia e Cardume voltam a ser o mesmo bicho. É trabalho de desenho, e
nenhum número no código resolve.

**Mitigação:** o pedido já está medido e escrito, não descrito por cima. Os 10
chefes vêm antes das famílias comuns, porque chefe sem silhueta própria é o que
mais se nota.

---

## R-02 · Decisão fechada e código divergirem em silêncio
**Probabilidade:** alta · **Impacto:** alto · **JÁ ACONTECEU — cinco vezes**

Cinco divergências foram achadas em 11/09/2026: a troca em campo, o sistema de
builds, a tabela de classes, os nomes do kit do Bill e a arma do Ronin. As três
primeiras nunca apareceram em teste nenhum — passaram por meses de suíte verde.
Quatro foram consertadas no mesmo dia; **a do sistema de builds continua
aberta**, porque consertá-la é rebalancear o elenco.

**Mitigação:** as divergências viraram Pendências, com ADR e teste, no
[Registro de Decisões](../00-Coordenacao/Registro-de-Decisoes.md). A regra nova é
que quem encontra contradição **registra e pergunta**, nunca escolhe qual está
certa.

---

## R-03 · Suíte verde dar falsa segurança
**Probabilidade:** alta · **Impacto:** médio · **JÁ ACONTECEU**

Onze personagens completos não apareciam em lugar nenhum, e todos os testes
passavam. Uma prova de layout aprovava telas vazias. Um teste de porta passava
com a soleira desligada.

**Mitigação:** toda entrega leva prova visual ou numérica, e todo teste novo é
**conferido por reversão** — desfaz o conserto e vê o teste reprovar. Ver
[Definition of Done](../05-Checklists/Definition-of-Done.md).

---

## R-04 · Duas IAs na mesma árvore de trabalho
**Probabilidade:** média · **Impacto:** alto

Codex e Claude Code editam o mesmo repositório. Em 11/09/2026 havia ~30
arquivos modificados e não commitados de uma sessão, enquanto a outra trabalhava
— e os dois trabalhos acabaram no mesmo lote de commits. Um `git add -A` de
qualquer uma das duas leva junto o trabalho inacabado da outra.

**Mitigação:** `git add` sempre com caminho nomeado, nunca `-A` nem `.`. O
[Roteamento de IAs](../00-Coordenacao/Roteamento-de-IAs.md) separa quem toca o
quê. Commitar cedo, em pedaços pequenos.

---

## R-05 · O escopo dos 16 multiplicar todo trabalho por dezesseis
**Probabilidade:** média · **Impacto:** alto

Dezesseis pessoas × dezesseis poses × três vistas × doze armas são milhares de
combinações. Cada habilidade nova é um pedido de animação. Cada nó novo é
dezesseis nós.

**Mitigação:** identidade fixa em vez de builds reduz a combinatória de propósito.
O gerador procedural cobre o que a folha desenhada não cobre. A ordem por
dependência impede que se anime o que ainda vai mudar.

---

## R-06 · Falhar em silêncio no GDScript
**Probabilidade:** média · **Impacto:** médio · **JÁ ACONTECEU**

`Dictionary.get(chave, padrao)` devolve o padrão sem reclamar quando a chave está
errada — já deixou dez inimigos sem habilidade. `for k in [0.0, 1.0]` produz `k`
sem tipo e derruba a inferência do arquivo inteiro sem erro visível. Valor neutro
(um multiplicador em 1,0) parece configurado e não está.

**Mitigação:** as três armadilhas estão escritas em
[GDScript-Convenções](../02-Conhecimento/GDScript-Convencoes.md), e há testes que
cobram chave existente.

---

## R-07 · O peso do repositório
**Probabilidade:** média · **Impacto:** baixo

`art/` tem 53 MB com **9 pastas de backup datadas**; `capturas/` tem 84 MB em 25
subpastas; `artifacts/`, 12 MB. Já houve uma limpeza de 60 MB de arquivo que
ninguém lia.

**Mitigação:** item P3 no [Backlog](Backlog.md). Nada se apaga sem confirmação
do cliente — backup de arte é barato comparado a redesenhar.

---

## R-08 · A referência virar cópia
**Probabilidade:** alta · **Impacto:** muito alto · **JÁ ACONTECEU**

Arc the Lad III é referência de escala e ritmo. Se um asset, pose ou nome
atravessar a fronteira, o jogo deixa de poder ser publicado.

**E já atravessou:** o kit inteiro do Bill em `NodeCatalog.gd` usa ~40 nomes
copiados do job Sage de Final Fantasy XIV — Kardia, Dosis, Eukrasian Diagnosis,
Haima, Physis, Soteria, Pneuma e outros, 63 ocorrências. A descrição em
português por cima torna o problema menos visível na tela, mas o nome exibido
continua sendo o da Square Enix. Ver **Pendência G**.

**Mitigação:** ADR-002 é explícita — proporção e ritmo podem ser estudados,
forma e nome não. Existe auditoria de texto de referência em
`tests/ReferenceTextAudit.gd`, e ela **não pegou este caso** — vale estendê-la
para cobrir nome de habilidade, e não só texto de referência.

---

## R-09 · A história ainda não existe
**Probabilidade:** alta · **Impacto:** médio

Há um eixo narrativo em rascunho e falas provisórias de morador, mas o arco da
campanha, os antagonistas e o papel dos 10 chefes estão `[A DEFINIR]`. Conteúdo
feito antes da história pode precisar ser refeito por ela.

**Mitigação:** as falas provisórias dizem **do lugar** e nunca do enredo — assim
não contradizem uma história que ainda vai ser escrita.
