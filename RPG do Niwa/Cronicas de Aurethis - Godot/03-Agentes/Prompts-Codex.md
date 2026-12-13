# Prompts padrão — Codex

O Codex **desenha e gera arte**. Ver
[Roteamento de IAs](../00-Coordenacao/Roteamento-de-IAs.md).

## Cabeçalho que vai em todo pedido

```
Projeto: Crônicas de Aurethis — RPG tático, Godot 4.7.2.
Referência visual: Arc the Lad III (PS1) — SOMENTE proporção, escala e ritmo.
NADA de forma, pose, nome, sprite, ícone ou composição de jogo existente.
Tudo autoral; o jogo será publicado.

Formato obrigatório:
- canvas 256×320 px por pose
- corpo SD/chibi de 2 a 2,5 cabeças, 210–230 px de altura em pé
- A ARMA NÃO DEFINE A ESCALA DO CORPO
- contorno escuro limpo e consistente, sombreamento chapado (cel-shading simples)
- paleta limitada e contrastada; fundo transparente
- pés apoiados na linha de base da célula

O desenho novo tem que caber ao lado dos que já existem em art/importado/
sem destoar em altura, contorno, paleta ou peso de sombra.
```

## Pedido de folha de personagem

```
[CABEÇALHO]

Personagem: <nome>
Categoria: <DPS Ranged | DPS Físico | DPS Mágico | Tank | Healer>
Especialidade: <da tabela dos 16>
Arma de identidade: <arma>
Adereço: <peça de cabeça/silhueta — é o que se reconhece de longe>

Poses pedidas, uma célula cada, nesta ordem:
<lista explícita — parado, costas, perfil, caminhada A/B, guarda,
 ataque 1..5, magia, dano, derrota, vitória>

Vistas: frente, costas, perfil.

Entregar como folha única, células do mesmo tamanho, em grade regular,
sem espaço variável entre elas — o recortador corta por grade.
```

## Pedido de silhueta de bestiário

```
[CABEÇALHO]

Criatura: <nome>  ·  Família: <família>  ·  Elemento: <dos 7>

O requisito é a SILHUETA, não o acabamento: a 30 pixels, com a cor já
ilegível, a forma tem que dizer que bicho é. Duas famílias diferentes
não podem ter a mesma silhueta.

Traço da família: <o que distingue esta família das outras 23>
Eixo: <vertical | serpenteante | horizontal>
Escala relativa a um herói em pé (105–115 px): <maior | igual | menor>

Poses: <lista>
```

## Regras que o Codex não pode quebrar

1. **Nenhum asset de terceiros**, em nenhuma etapa, nem como base.
2. **Não mudar o formato do canvas nem o número de poses** sem passar pela
   ADR-007. Mudar o formato obriga a adaptar importador e animação — não é
   ajuste de desenho, é mudança de contrato.
3. **Não inventar arma, adereço, assinatura ou traço.** Eles são únicos por
   herói e estão fixados em `scripts/tactics/Identidades.gd`. Repetir entre dois
   heróis reprova em teste.
4. **Não redesenhar o que está aprovado.** Quando o pedido diz *polir*, é polir:
   pés no chão, altura consistente, contorno limpo, ruído de compressão
   removido. As cinco poses do golpe foram medidas no vídeo e não se mexem.
5. **Entregar em `art/importado/`**, mantendo a convenção de nome já usada
   (`<nome>_final_<n>.png`).

## Como o desenho é conferido

Na **folha de contato**, com os 16 lado a lado — nunca numa captura do jogo.
Quem gera a folha é o Claude Code, com as ferramentas de `tools/`. Se o desenho
destoar de altura, contorno ou peso de sombra, é ali que aparece.

## O que está pedido agora

[Pedido-de-Arte.md](../04-Desenvolvimento/Fase-1-Pre-Producao/Processo-Estilo-Visual/Pedido-de-Arte.md)
— medido e escrito, em ordem de valor.
