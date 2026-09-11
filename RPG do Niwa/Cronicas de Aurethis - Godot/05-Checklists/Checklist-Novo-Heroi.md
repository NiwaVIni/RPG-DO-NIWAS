# Checklist — Novo Herói

> **Aviso.** O elenco de 16 está **fechado** pela ADR-003. Este checklist existe
> para o caso de o cliente decidir abrir o elenco — e para servir de referência
> ao refazer qualquer um dos 16 existentes. **Criar um 17º herói não é decisão
> de IA.**

## Antes de qualquer coisa

- `[ ]` O cliente autorizou explicitamente?
- `[ ]` Nome definido pelo cliente
- `[ ]` Categoria: DPS Ranged · DPS Físico · DPS Mágico · Tank · Healer
- `[ ]` Especialidade/identidade definida

## Identidade — tudo único, sem exceção

Há teste que **cobra** que nada se repete entre os heróis.

- `[ ]` **Arma** de identidade, que ninguém mais usa
- `[ ]` **Adereço** de cabeça/silhueta — é o que se reconhece de longe
- `[ ]` **Traço** (passiva de identidade), com efeito real e nome próprio
- `[ ]` **Assinatura** (habilidade única): id, nome, elemento, descrição, custo
  de Ânima, alcance mín/máx, recarga, forma, tamanho, alvo, tipo, poder, FX, cor
- `[ ]` Cadastrado em `scripts/tactics/Identidades.gd`
- `[ ]` `tools/ConfereElenco.gd` passa

## Dados

- `[ ]` Recurso em `data/characters/<Nome>.tres`
- `[ ]` **Atenção à Pendência C** — o campo `role_name` hoje contradiz a tabela
  dos 16 em 11 casos. Confirme qual camada manda antes de preencher
- `[ ]` `UnitFactory.gd` monta a unidade sem erro
- `[ ]` Nome do arquivo e nome exibido conferem (ver Pendência F)

## Progressão

- `[ ]` Entrada em `NodeCatalog.CLASSE_DO_GRID` e `CATEGORIA_DO_GRID`
- `[ ]` Perfil de identidade: 8 atributos ordenados + 3 passivas
  `[efeito real, nome, descrição]`
- `[ ]` Formato de grid próprio (lobos, amplitude, torção, rotação, escala) —
  **nenhum formato igual ao de outro herói**
- `[ ]` Árvore de 25 a 35 nós, com habilidade forte afastada do núcleo
- `[ ]` `ProgressionGraph.obter(nome)` devolve a árvore certa
- `[ ]` `tests/ProgressionTests.gd` passa: árvore diferente das outras e
  alcançável no ritmo de 2 batalhas por nível
- `[ ]` Toda habilidade nova tem Ânima para ser usada

## Arte

- `[ ]` Pedido escrito e **medido** ao Codex — ver
  [Prompts-Codex](../03-Agentes/Prompts-Codex.md)
- `[ ]` Canvas 128×160, 2–2,5 cabeças, 105–115 px em pé
- `[ ]` A arma **não** define a escala do corpo
- `[ ]` Folha com todas as poses e as três vistas
- `[ ]` Recortada por `tools/corta_folhas.py` e ligada em `ArteImportada.gd`
- `[ ]` **Julgada na folha de contato, ao lado dos outros** — mesma altura,
  mesmo contorno, mesmo peso de sombra, pés no chão
- `[ ]` Retrato do HUD legível

## Integração

- `[ ]` Aparece na preparação de batalha
- `[ ]` Entra em campo e age
- `[ ]` Aparece na troca em campo
- `[ ]` A ficha e a árvore são **alcançáveis** a partir de outra tela
- `[ ]` Aparece na folha de elenco gerada

## Fechamento

- `[ ]` [Definition of Done](Definition-of-Done.md) inteira
- `[ ]` Tabela da ADR-003 atualizada
- `[ ]` `STATUS.md` e [Changelog](../06-Logs/Changelog.md) atualizados
