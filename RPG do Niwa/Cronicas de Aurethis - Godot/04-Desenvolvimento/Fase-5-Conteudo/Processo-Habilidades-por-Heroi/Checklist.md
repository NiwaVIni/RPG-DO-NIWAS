# Checklist — Habilidades por Herói

**Fase 5 — Conteúdo** · **Estado: 🔄 em curso** · atualizado em 11/09/2026

O texto de cada habilidade está ao lado em
[Descricoes-Habilidades.md](Descricoes-Habilidades.md).
As árvores, em [Arvores-BP-Completas.md](../../Fase-3-Progressao/Processo-Grid-de-Habilidades/Arvores-BP-Completas.md).

## Definição

Está pronto quando **toda habilidade escrita faz alguma coisa no jogo** — e o
jogador entende o que, sem ter jogado outro RPG antes.

## Etapas

- `[x]` **1.** Habilidade de assinatura única por herói, com elemento, alcance,
  forma, alvo, custo e recarga.
  - prova: `Identidades.gd`; teste de não-repetição
- `[x]` **2.** As 48 habilidades das 16 árvores, cadastradas.
  - prova: `NodeCatalog.gd`; `CatalogoDeHabilidades.gd`
- `[x]` **3.** Toda habilidade diz se é `ATIVA` ou `PASSIVA` e explica o efeito.
  - prova: `NodeCatalog.gd`
- `[x]` **4.** Toda habilidade tem **Ânima** para ser usada — a falha de
  `mmp = 0` não volta.
  - prova: `tests/BalancoTests.gd`; `tools/MedirMP.tscn`
- `[x]` **5.** Gramática de remate, com FX por elemento — seis remates deixaram
  de acender a mesma figura na mesma cor.
  - prova: capturas
- `[x]` **6.** As 14 condições temporárias implementadas e medidas.
  - prova: `Condicoes.gd`
- `[~]` **7.** **Os efeitos que ainda só têm nome e descrição.** A lista
  documentada é maior que o que `TacticalSkill`/`TacticalCombat` suportam:
  - `[ ]` invocação
  - `[ ]` algumas condições além das 7 da tabela
  - `[ ]` reflexo de dano
  - `[ ]` alteração de ordem de turno
  - `[ ]` efeitos persistentes em campo
  - **prioridade:** os nós que mudam a estratégia de verdade primeiro
- `[ ]` **8.** Cada efeito novo com teste **conferido por reversão** e medição
  de que não é conteúdo morto.
- `[ ]` **9.** Animação de cada habilidade nova.
  - atravessa para [Processo-Sprites-16-Herois](../Processo-Sprites-16-Herois/Checklist.md)

## A regra que separa "existe" de "funciona"

Uma habilidade **cadastrada, alcançável e nunca escolhida** é conteúdo morto, e
nenhuma suíte verde detecta isso. Antes de marcar um efeito como pronto:

1. o teste reprova com o conserto desfeito?
2. a simulação mostra diferença mensurável com e sem ele?

A Muralha estava morta e nenhum teste podia saber. Lentidão em AGI deu 17,6
turnos contra 17,6. **Efeito novo se mede, não se afirma.**

## Travessias obrigatórias

| Avisa | Sobre |
|---|---|
| Sprites | toda habilidade nova vira um pedido de animação |
| Progressão | o nó que concede a habilidade precisa continuar alcançável |
| Bestiário | o inimigo não pode prometer recompensa que a conta não paga |

## Armadilha conhecida

**O texto da habilidade é escrito para quem nunca jogou.** "Reduz AGI em 20%" não
diz nada; "alcança menos casas neste turno" diz. E o recurso mágico chama-se
**Ânima** na tela — nunca "MP".
