# Checklist — Definição dos Heróis

**Fase 1 — Pré-produção** · **Estado: ✅ concluída** · atualizado em 11/09/2026

Legenda: `[ ]` não começou · `[~]` em curso · `[x]` entregue e conferido ·
`[?]` aguarda o cliente

## Definição

Está pronto quando os 16 existem como identidades distintas, sem repetição
entre eles, e o código carrega essa identidade.

## Etapas

- `[x]` **1.** Os 16 nomes fixados, com categoria e especialidade.
  - prova: tabela na ADR-003; `NodeCatalog.CLASSE_DO_GRID` e `CATEGORIA_DO_GRID`
- `[x]` **2.** Arma de identidade única por herói.
  - prova: `Identidades.gd`; teste de não-repetição
- `[x]` **3.** Adereço único por herói — é o que se reconhece de longe.
  - prova: idem
- `[x]` **4.** Habilidade de assinatura única por herói, com elemento, alcance,
  forma, custo e recarga.
  - prova: idem
- `[x]` **5.** Traço (passiva de identidade) único por herói.
  - prova: idem
- `[x]` **6.** Teste que **cobra** que nada se repete entre os 16.
  - prova: `tests/TacticsTests.gd`
- `[x]` **7.** Nomes antigos retirados: `Hanz` → Thauan, `Mirin` → Tico.
  - prova: `tools/ConfereElenco.gd`

## O que NÃO faz parte deste processo

Os números de atributo (isso é balanço), a árvore de progressão (Fase 3), o
desenho (Processo-Estilo-Visual) e a história de cada um (`[A DEFINIR]`).

## Dívidas que sobraram deste processo

- `[?]` **Pendência C** — `data/characters/*.tres` ainda traz as 8 classes
  antigas e contradiz a tabela dos 16 em 11 casos. Aguarda o cliente.
- `[?]` **Pendência F** — `Bradesko` com k no nome exibido, `Bradesco` com c no
  arquivo e nos ids.
- `[ ]` História e papel narrativo de cada herói: `[A DEFINIR]`.

## Onde está no código

| Arquivo | Papel |
|---|---|
| `scripts/tactics/Identidades.gd` | arma, adereço, assinatura, traço |
| `scripts/progression/NodeCatalog.gd` | classe e categoria do grid |
| `data/characters/*.tres` | recursos por herói (camada em conflito) |
| `scripts/tactics/UnitFactory.gd` | monta a unidade a partir dos dois |
| `tools/ConfereElenco.gd` | confere o elenco inteiro |
