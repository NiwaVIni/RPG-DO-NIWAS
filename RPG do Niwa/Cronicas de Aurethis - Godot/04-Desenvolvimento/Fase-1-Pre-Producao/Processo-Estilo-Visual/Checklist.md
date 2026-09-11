# Checklist — Estilo Visual

**Fase 1 — Pré-produção** · **Estado: ✅ concluída** · atualizado em 11/09/2026

O pedido de arte em aberto vive ao lado, em
[Pedido-de-Arte.md](Pedido-de-Arte.md).

## Definição

Está pronto quando a linguagem visual é uma regra escrita e medida, que qualquer
desenho novo pode cumprir sem adivinhar.

## Etapas

- `[x]` **1.** Referência única fixada: Arc the Lad III (PS1).
  - prova: ADR-002
- `[x]` **2.** Proporção medida: 2 a 2,5 cabeças, 105–115 px em pé.
  - prova: `tools/MedirPoses.tscn`
- `[x]` **3.** Canvas fixado em 128×160 px por pose.
  - prova: `ArteImportada.gd`; a passagem de 64×80 para 128×160 está registrada
- `[x]` **4.** Contorno, sombreamento e paleta definidos e consistentes.
  - prova: `capturas/folha_polimento.png`
- `[x]` **5.** Conjunto de poses definido: 9 estados ativos, até 13 nas folhas
  expandidas, em 3 vistas.
  - prova: tabela de poses em `ArteImportada.gd`
- `[x]` **6.** As 5 poses do golpe medidas quadro a quadro no vídeo.
  - prova: `capturas/folha_golpe.png`
- `[x]` **7.** Cores de interior medidas no vídeo, quadro a quadro.
  - prova: tabela em [Referências Visuais](../../../02-Conhecimento/Referencias-Visuais.md)
- `[x]` **8.** Regra de enquadramento: câmera segue a unidade no campo, não segue
  ninguém no interior.
  - prova: `VIES_SALA` 0,88, `DIST_SALA` 7,4

## O que NÃO faz parte deste processo

Desenhar. Isso é do Codex, e o que está pedido está em
[Pedido-de-Arte.md](Pedido-de-Arte.md).

## A regra que não se quebra

**Mudar o canvas ou o número de poses não é ajuste de desenho — é mudança de
contrato**, e obriga a adaptar importador e animação. Passa pela ADR-007.

## Armadilhas conhecidas

- O gerador procedural sai em **64×80** e a arte desenhada em **128×160**.
  Misturar as duas na mesma tela **já foi rejeitado pelo cliente uma vez**.
- Passo de caminhada em pixel fixo acerta numa resolução e erra na outra. Sai da
  altura do corpo (3,5%).
- A arte da Vicent sai 5,6% mais baixa de perfil. É a **pose**, não o recorte —
  e a decisão foi **fica**, porque a ordem é polir, não refazer.
