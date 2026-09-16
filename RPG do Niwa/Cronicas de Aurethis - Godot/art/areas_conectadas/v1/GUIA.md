# Áreas conectadas — primeiro conjunto

Foram entregues 12 fundos: uma cena aprovada reutilizada e 11 novas artes. Cada local tem quatro telas, preservando a câmera próxima. Os demais locais ainda não foram ampliados neste formato.

Abra EXPLORAR.html para percorrer as conexões propostas e sobrepor Alan como referência de escala. Isso é uma prévia visual, não uma cena jogável do Godot.

## Direção visual

Câmera elevada em três quartos, texturas retrô e fachadas próximas inspiradas na apresentação dos RPGs da era PlayStation. Os cenários usam composições próprias. A extensão vem da sequência de áreas; as telas não foram feitas para formar uma imagem contínua sem emendas.

## Áreas

### Porto das Velas — Mercado

Arquivo: porto-01-mercado.png

Praça comercial de Porto das Velas. Calçamento gasto, poço e fachadas próximas estabelecem a escala da cidade. Ponto inicial para seguir às docas ou ao bairro residencial.

Conexões propostas: Porto das Velas — Cais; Porto das Velas — Rua dos Lares.

### Porto das Velas — Cais

Arquivo: porto-02-cais.png

Cais de trabalho com armazém, oficina naval e faixa de água na borda. Cargas e ferramentas ficam junto às construções, deixando a passagem central disponível.

Conexões propostas: Porto das Velas — Mercado; Porto das Velas — Rua dos Lares.

### Porto das Velas — Rua dos Lares

Arquivo: porto-03-rua-dos-lares.png

Rua residencial com casas, plantas, roupas no varal e entrada da estalagem. A composição mais doméstica diferencia o bairro da atividade comercial do mercado.

Conexões propostas: Porto das Velas — Mercado; Porto das Velas — Cais; Porto das Velas — Estalagem e Armazém.

### Porto das Velas — Estalagem e Armazém

Arquivo: porto-04-estalagem.png

Salão da estalagem com lareira, balcão de atendimento e setor de mercadorias. O centro livre permite distribuir visitantes; a escada sugere um andar futuro, ainda não produzido.

Conexões propostas: Porto das Velas — Rua dos Lares.

### Castelo da Vigília Verde — Portão

Arquivo: castelo-01-portao.png

Acesso fortificado pela ponte sobre o fosso. O portão elevado enquadra a passagem ao pátio; brasões dourados e estandartes azuis identificam a fortaleza.

Conexões propostas: Castelo da Vigília Verde — Pátio de Armas.

### Castelo da Vigília Verde — Pátio de Armas

Arquivo: castelo-02-patio.png

Pátio de armas com alvos, suportes de lanças, fonte e abrigo de cavalos. As portas laterais distribuem o fluxo aos alojamentos e à sala de audiências.

Conexões propostas: Castelo da Vigília Verde — Portão; Castelo da Vigília Verde — Sala de Audiências; Castelo da Vigília Verde — Alojamentos da Guarda.

### Castelo da Vigília Verde — Sala de Audiências

Arquivo: castelo-03-sala-de-audiencias.png

Sala de audiências com trono em pequeno estrado, tapete azul e mesa do conselho. Um corredor central amplo recebe a comitiva; a porta lateral oferece ligação aos alojamentos.

Conexões propostas: Castelo da Vigília Verde — Pátio de Armas; Castelo da Vigília Verde — Alojamentos da Guarda.

### Castelo da Vigília Verde — Alojamentos da Guarda

Arquivo: castelo-04-alojamentos.png

Alojamentos da guarda com beliches, baús, lareira, mesa de refeições e armas guardadas. O espaço central conecta o pátio ao corredor do salão.

Conexões propostas: Castelo da Vigília Verde — Pátio de Armas; Castelo da Vigília Verde — Sala de Audiências.

### Santuário das Raízes — Entrada

Arquivo: santuario-01-entrada.png

Vestíbulo em ruínas com escadaria, arcos e raízes sobre a alvenaria. O arco principal leva ao jardim; o lateral serve como atalho de retorno proposto.

Conexões propostas: Santuário das Raízes — Jardim das Comportas; Santuário das Raízes — Câmara do Altar.

### Santuário das Raízes — Jardim das Comportas

Arquivo: santuario-02-jardim.png

Jardim de ervas com três comportas, canais rasos e caminho de pedra. Os mecanismos oferecem uma possibilidade de enigma; a lógica ainda será implementada.

Conexões propostas: Santuário das Raízes — Entrada; Santuário das Raízes — Biblioteca Submersa.

### Santuário das Raízes — Biblioteca Submersa

Arquivo: santuario-03-biblioteca.png

Biblioteca parcialmente alagada, com livros, pergaminhos e mesa de estudo. A água ocupa a lateral, preservando um trajeto seco até a câmara do altar.

Conexões propostas: Santuário das Raízes — Jardim das Comportas; Santuário das Raízes — Câmara do Altar.

### Santuário das Raízes — Câmara do Altar

Arquivo: santuario-04-altar.png

Câmara final com altar, raízes antigas e selo turquesa no piso. O centro amplo foi reservado para encontro ou batalha; o arco lateral permite retornar à entrada.

Conexões propostas: Santuário das Raízes — Biblioteca Submersa; Santuário das Raízes — Entrada.

## Integração pendente

Os PNGs estão na pasta de arte do projeto. Criar uma cena por tela, polígonos de chão e colisão, pontos de chegada e gatilhos de saída conforme conexoes.json. Conferir os pontos na imagem antes de posicionar gatilhos. Portas decorativas e escadas sem destino não devem iniciar transições.

Separar elementos de primeiro plano em camadas se o personagem precisar passar atrás deles. Ajustar escala de sprites e profundidade por cenário; a sobreposição de Alan na galeria é apenas uma referência. Água, fogo, mecanismos e elementos vivos presentes nos fundos são estáticos. Não foram adicionados NPCs, encontros, enigmas ou batalhas funcionais.

O atalho Altar ↔ Entrada pode ser liberado após o encontro final. A galeria permite usá-lo imediatamente para revisar as imagens. Todos os demais vínculos são bidirecionais.

Os prompts completos e caminhos de origem estão em conexoes.json. Os arquivos anteriores foram preservados.

