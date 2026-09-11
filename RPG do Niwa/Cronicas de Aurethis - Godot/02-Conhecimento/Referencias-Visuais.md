# Referências Visuais

## A referência é uma só

**Arc the Lad III (PS1).** Não se usa mais Final Fantasy Resonance nem
The Adventures of Elliot.

**O que se estuda dela:** proporção, escala, ritmo de animação, leitura de
silhueta, enquadramento de câmera, peso de cor.
**O que nunca atravessa:** forma, pose, nome, sprite, ícone, retrato, cenário,
composição, logo. Nem de Arc the Lad, nem de Chrono Cross, nem de Final Fantasy.

O jogo pode ser publicado porque tudo é autoral. Ver ADR-002 no
[Registro de Decisões](../00-Coordenacao/Registro-de-Decisoes.md).

---

## A linguagem visual

**Diorama tático:** personagens 2D pequenos em billboard sobre cenário 3D simples
de aparência PS1.

| Item | Regra |
|---|---|
| Proporção | SD/chibi — corpo de **2 a 2,5 cabeças** |
| Altura em pé | **105 a 115 px** |
| A arma | **nunca define a escala do corpo** |
| Canvas por pose | **128 × 160 px** |
| Sombreamento | chapado, cel-shading simples |
| Contorno | escuro, limpo e **consistente entre todos** |
| Paleta | limitada e contrastada |
| Sombra | oval pequena, aplicada na cena (o billboard não projeta sombra) |

> As células passaram de 64×80 para **128×160** quando o recorte deixou de jogar
> resolução fora. O gerador procedural ainda sai em 64×80 — **misturar as duas
> resoluções na mesma tela já foi rejeitado pelo cliente uma vez.**

**Todo sprite novo segue o mesmo canvas, paleta, contorno e sombreamento dos que
já existem.** Arte importada se pole e se integra; não se transforma os heróis em
modelos 3D modernos.

---

## As poses

Nove estados principais no conjunto ativo. As folhas expandidas de design
organizam até **13 poses**: parado, costas, perfis, caminhada, guarda, ataque,
magia, dano, derrota e vitória. Cada pose existe em três vistas — frente,
costas e perfil.

**Mudar o formato obriga a adaptar o importador e a animação.** Não é ajuste de
desenho, é mudança de contrato.

### O que já foi medido, e não se remede por gosto

- **As cinco poses do golpe foram medidas quadro a quadro no vídeo de
  referência.** Não se mexe nelas.
- A passada da caminhada sai da **altura do corpo**, não de um número fixo de
  pixels: 3,5% da altura é o que dá passo visível nas duas resoluções. Número
  fixo em cima de duas resoluções diferentes acerta em uma e erra na outra.
- A queda é **horizontal** — isso só apareceu pondo as cinco lado a lado.
- Nem todo herói veio com o mesmo número de células. Quando a célula pedida não
  existe, o quadro é **reconstruído**, não apenas recuado.

---

## Cor, medida no vídeo

As cores de interior foram tiradas do vídeo de referência quadro a quadro:

| Superfície | RGB |
|---|---|
| chão | 0,26 / 0,21 / 0,15 |
| móvel escuro | 0,15 / 0,13 / 0,08 |
| barril | 0,18 / 0,15 / 0,14 |
| pano da mesa | 0,55 / 0,53 / 0,44 |
| luz da janela | 0,61 / 0,58 / 0,57 |

**O que a tabela diz importa mais que os números: o cômodo é escuro, e só três
coisas são claras** — o pano, a louça e a janela. A paleta anterior tinha o chão
com o dobro do brilho da referência, e por isso nada dentro dela se destacava.

---

## Câmera

- **No campo** a câmera segue a unidade, porque o tabuleiro é maior que a tela.
- **No interior** ela não segue ninguém: um cômodo cabe inteiro, e seguir a
  pessoa faz a sala escorregar e sobrar um terço de tela preta embaixo.
  `VIES_SALA` 0,88 e `DIST_SALA` 7,4.
- Girar a câmera é decisão do jogador, não automatismo.

---

## Onde a arte se julga

**Na folha de contato, nunca na captura do jogo.** As ferramentas em `tools/`
geram as folhas:

| Ferramenta | O que fotografa |
|---|---|
| `FolhaElenco` | os 16 lado a lado |
| `FolhaPolimento` | detalhe de acabamento, com zoom e vista |
| `FolhaGolpe` | as poses de ataque |
| `FolhaBestiario` / `FolhaFamiliasNovas` / `FolhaFormas` | os 60 e suas famílias |
| `FolhaMoradores` | os NPCs de vila |
| `FolhaArmas` | as armas alinhadas |
| `FolhaEventos` | poses de evento |
| `FolhaMundo` | os campos |

As folhas saem em `capturas/`.

---

## Onde a arte mora

| Pasta | Conteúdo |
|---|---|
| `art/importado/` | as folhas dos 16 em uso (977 arquivos entre PNG e `.import`) |
| `art/importado_1x/` | a versão anterior, em 1× |
| `art/codex_hd_sprites/` | material HD vindo do Codex |
| `art/units/` | células já recortadas |
| `art/importado_backup_*` | **9 pastas de backup datadas** — nada se apaga sem confirmação |
| `capturas/` | as folhas e provas visuais, por sessão |

O recorte é feito por `tools/corta_folhas.py`; a ligação célula→pose é do
`scripts/tactics3d/ArteImportada.gd`.

---

## O pedido de arte

O que ainda falta desenhar, medido e escrito:
[Pedido-de-Arte.md](../04-Desenvolvimento/Fase-1-Pre-Producao/Processo-Estilo-Visual/Pedido-de-Arte.md).
