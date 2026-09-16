# Porto das Velas — sete destinos e ambiente animado

Abra EXPLORAR.html e escolha um destino. “Caminhar até lá” percorre a cidade e as portas, sem saltar entre locais. WASD ou setas controlam o personagem; E funciona perto de uma porta. É possível desligar os efeitos em “Animar o ambiente”.

## Lugares conectados

Cais ↔ Mercado ↔ Rua dos Lares formam uma rua contínua. As mesmas fachadas, o chão e a mureta permanecem nas mesmas coordenadas; somente o enquadramento muda.

- Oficina Naval: entrada pelo galpão aberto no cais; casco em construção, redes e ferramentas.
- Botica das Ervas: entrada entre os vasos da fachada central; ervas, frascos, balcão e destilador.
- Casa do Pescador: entrada na fachada residencial antes da estalagem; cama, lareira e mesa de família.
- Estalagem: porta sob o toldo claro; balcões, mesas e lareira.

Todos os interiores retornam à própria porta. As posições e limites estão em cidade.json.

## Proporção e movimento

Alan aparece com altura visível de 22,5% da tela, antes 13%, usando recorte da margem transparente. A escala é mantida nas trocas de câmera. As poses existentes de frente, costas e perfil são usadas para a direção; o perfil alterna dois quadros ao andar. A referência não contém ciclo completo frontal/traseiro nem validação de todos os heróis e NPCs.

Na prévia há ondulações e reflexos restritos à água, brilho oscilante das lanternas, fogo nas lareiras, vapor na botica e partículas discretas. Os efeitos usam coordenadas do cenário para continuar coerentes durante a troca de câmera. As imagens PNG permanecem estáticas; as animações são reproduzidas pela prévia.

## Arquivos

- porto-exterior-continuo.png: exterior aprovado, 2172 × 724.
- porto-estalagem.png, porto-oficina.png, porto-botica.png, porto-casa.png: interiores, 1448 × 1086.
- cidade.json: conexões, parâmetros e prompts completos das artes geradas com a ferramenta integrada.
- cidade-data.js, porto-core.js e porto-view.js: dados, percurso e apresentação da prévia.
- verificar-rotas.cjs: teste reproduzível dos percursos.
- *-camera.tres: recortes externos da mesma textura para Godot.

## Verificação e integração

O teste da prévia passou nas 49 combinações entre destinos, em 10.187 passos e nas quatro portas de ida e volta. A escala externa e a entrada na botica foram conferidas no navegador.

A cena Godot scenes/previews/PortoContinuo.tscn ainda é a versão anterior com quatro áreas e sem os novos efeitos. A atualização Godot e os testes de movimentação do elenco foram solicitados ao Diretor em CLAUDE_PORTO_DAS_VELAS_TESTES.md, na raiz do projeto. Não há confirmação de leitura. A campanha, NPCs, lojas funcionais e diálogos não foram alterados.

Os arquivos anteriores EXPLORAR-v2-anterior.html e cidade-v2-anterior.json foram preservados para comparação.
