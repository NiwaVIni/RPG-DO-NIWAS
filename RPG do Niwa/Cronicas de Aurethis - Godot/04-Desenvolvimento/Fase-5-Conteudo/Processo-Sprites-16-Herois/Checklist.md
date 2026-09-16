# Checklist — Sprites dos 16 Heróis

**Fase 5 — Conteúdo** · **Estado: 🔄 em curso** · atualizado em 11/09/2026

Formato e regras: [Referências Visuais](../../../02-Conhecimento/Referencias-Visuais.md).
O que está pedido ao Codex: [Pedido-de-Arte.md](../../Fase-1-Pre-Producao/Processo-Estilo-Visual/Pedido-de-Arte.md).

## Definição

Está pronto quando os 16 aparecem lado a lado na folha de contato e nenhum
destoa — mesma altura, mesmo contorno, mesmo peso de sombra, pés no chão.

## Etapas

- `[x]` **1.** Arte importada dos 16, recortada em células.
  - prova: `art/importado/`; `tools/corta_folhas.py`
- `[x]` **2.** Resolução dobrada: células de 64×80 para **128×160**.
  - prova: `ArteImportada.gd`
- `[x]` **3.** Folha de contato ampliada com os 16 lado a lado — **é onde se
  julga, nunca na captura do jogo**.
  - prova: `tools/FolhaElenco.tscn`; `capturas/folha_polimento.png`
- `[x]` **4.** As cinco poses do golpe, medidas quadro a quadro no vídeo.
  - prova: `tools/FolhaGolpe.tscn`
- `[x]` **5.** Animações de magia, dano e vitória.
  - prova: capturas; a magia deixou de sair idêntica a um ataque físico
- `[x]` **6.** Queda e derrota desenhadas para todos — doze caem desenhados, e o
  corpo caído é horizontal.
  - prova: as cinco quedas postas lado a lado
- `[x]` **7.** Caminhada com passada saindo da **altura do corpo** (3,5%), não de
  pixel fixo.
  - prova: `tools/MedirPoses.tscn`; caminhada provada em imagem
- `[x]` **7b.** **As pernas ABREM de frente e de costas** (11/09/2026). A folha
  só traz passada desenhada de perfil; nas outras duas vistas a derivada
  `_passada` agora desloca linha a linha, com abertura horizontal e curva
  quadrática da cintura ao pé, e deixa a sombra de contato parada no chão.
  - prova: `capturas/_passada_20260911/`; teste que mede a largura da silhueta
    no tornozelo ao longo do ciclo
- `[x]` **8.** Poses de evento.
  - prova: `tools/FolhaEventos.tscn`
- `[x]` **9.** Arma alinhada e legível; a etiqueta da arma virou **dado**, e não
  comentário.
  - prova: `tools/VerificaArmasAlanJuka.tscn` (a `FolhaArmas` saiu em 13/09/2026
    junto com o boneco gerado de gente: a arma equipada não troca mais o desenho)
- `[~]` **10.** Polimento da arte importada: pés no chão, altura consistente,
  contorno limpo, ruído de compressão removido. **Polir, não refazer.**
- `[ ]` **11.** Animação das habilidades que as 16 árvores criaram.
  - **só abre quando a lista de habilidades fechar** — ver
    [Processo-Habilidades-por-Heroi](../Processo-Habilidades-por-Heroi/Checklist.md)
- `[ ]` **12.** Alinhamento da arma no HUD — dívida herdada.

## Decisões já tomadas que fecham discussão

- **A arte da Vicent sai 5,6% mais baixa de perfil.** A causa é a **pose**, não o
  recorte; uniformizar seria refazer. Decisão: **fica**.
- **Folha de arte nova: não por agora.** Primeiro o FX próprio — pedir desenho
  antes de ver o que o FX resolve é pedir no escuro.

## O que NÃO faz parte deste processo

Desenhar. Isso é do Codex. Aqui se recorta, importa, liga célula a pose, mede e
gera folha.

## Armadilhas conhecidas

- **O gerador sai em 64×80 e a arte desenhada em 128×160.** Misturar as duas na
  mesma tela já foi rejeitado pelo cliente uma vez.
- **Nem todo herói veio com o mesmo número de células.** Alguns têm seis, outros
  sete numa linha só. Quando a célula pedida não existe, o quadro é
  **reconstruído** — recuar mais fundo não conserta, porque o desenho não existe.
- **Recuo por vista tem ordem certa:** o dano recua primeiro para o desenho que
  **mantém a direção**. A derrota é o caso oposto e está escrita ao contrário —
  procura a célula de dano antes da célula da vista, porque num corpo caído o que
  ainda se lê é a postura de origem.
- **Ninguém gira para a câmera ao apanhar.** Recuo é por vista, não por rotação.
- Uma pose emprestada de quem não está no elenco, só trocando de cor, já passou
  despercebida.
- **Quatro imagens distintas não são uma passada, e essa foi a mais cara.** O
  teste "o ciclo tem quatro imagens" ficou VERDE durante todo o tempo em que o
  cliente reclamava que ninguém mexia as pernas — porque a derivada descia a
  banda das pernas em bloco, o que muda bytes suficientes para quatro imagens
  diferentes e na tela lê como o corpo respirando. Byte diferente não é gesto
  diferente; agora há um segundo teste que mede a ABERTURA, e ele reprova
  exatamente onde o primeiro passava.
