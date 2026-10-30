# Crônicas de Aurethis

RPG tático por turnos em grade, feito em **Godot 4.7.2**. Personagens 2D em
billboard sobre cenário 3D de aparência PS1 — um diorama tático. A referência de
escala, ritmo e leitura é **Arc the Lad III (PS1)**; nenhum asset, nome, pose ou
composição vem de lá. Tudo no projeto é autoral.

**Onde o projeto está agora:** [STATUS.md](STATUS.md).
**Contexto para uma nova sessão de IA:** [CLAUDE.md](CLAUDE.md).

---

## Rodar

Na raiz do projeto, com o Godot instalado:

| Arquivo | O que faz |
|---|---|
| `JOGAR.bat` | abre o jogo |
| `TESTAR.bat` | roteiro de conferência: as 5 suítes e as folhas de contato |
| `DEMONSTRACAO.bat` | passeio guiado pelos sistemas |
| `VILA.bat` | abre direto na cena de vila |

Ou pela linha de comando:

```bash
godot --path . --headless --import          # importar sem abrir a janela
godot --headless --path . tests/Tests.tscn  # uma suíte
```

## O que já roda

- Combate tático em grade com alcance, terreno, elementos, condições temporárias, IA e troca de personagem em campo.
- 16 heróis com identidade fixa — arma, adereço, assinatura e traço únicos por pessoa.
- Grid de progressão individual por herói, 32 nós em anéis, estilo Sphere Grid.
- Mapa-múndi navegável: 12 regiões, 20 campos, 4 meios de travessia.
- Vila com ruas, fachadas, interiores mobiliados, moradores e diálogo.
- Bestiário de 83 fichas: 61 criaturas, 12 mini-chefes e 10 chefes, em 28 famílias.
- 5 suítes de teste e 22 ferramentas de captura que fotografam o estado real do jogo.

## Como a documentação está organizada

O projeto é dividido em **fases**; dentro de cada fase ficam os **processos**;
dentro de cada processo fica um **checklist** que diz quando ele está pronto.

| Pasta | O que guarda |
|---|---|
| [`00-Coordenacao/`](00-Coordenacao/) | glossário, decisões fechadas, roteamento entre as IAs, handoff |
| [`01-Planejamento/`](01-Planejamento/) | visão, arquitetura, ordem de desenvolvimento, backlog, riscos |
| [`02-Conhecimento/`](02-Conhecimento/) | a engine, as convenções de GDScript, as referências visuais, os plugins |
| [`03-Agentes/`](03-Agentes/) | prompts padrão para Codex e para Claude Code |
| [`04-Desenvolvimento/`](04-Desenvolvimento/) | as 6 fases e seus processos |
| [`05-Checklists/`](05-Checklists/) | checklists transversais e a definição de pronto |
| [`06-Logs/`](06-Logs/) | changelog, diário de desenvolvimento, log das sessões de IA |
| [`99-Templates/`](99-Templates/) | moldes para processo, checklist e decisão |

Pastas do Godot (`scenes/`, `scripts/`, `data/`, `assets/`, `addons/`, `tests/`,
`tools/`, `art/`, `capturas/`) seguem a estrutura nativa da engine e não são
tocadas pela organização acima.

## Terceiros

Componentes de terceiros e suas licenças: [TERCEIROS.md](TERCEIROS.md).
Resumo: os shaders PS1 vêm de addons de terceiros com licença compatível; **arte,
sprites, nomes, cenários e código do jogo são originais**.
