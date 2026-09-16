# Invocações — Crônicas de Aurethis

16 folhas PNG com fundo transparente e 3 poses por criatura (48 poses): manifestação, uso do poder e recuperação. Artes geradas com novos conceitos visuais, sem utilizar sprites extraídos de Final Fantasy como referência de imagem.

## Nomes verificados no projeto

As decisões em `00-Coordenacao/Registro-de-Decisoes.md` e o catálogo `scripts/progression/NodeCatalog.gd` confirmam Moogle → Duende, Ramuh → Perun e Zodiark/Zodiac → Aion.

| Arquivo | Nome no jogo | Referência nominal FFT | Habilidade interna |
|---|---|---|---|
| originais/01-duende.png | Duende | Moogle | lucca_chamado_duende |
| originais/02-shiva.png | Shiva | Shiva | lucca_chamado_shiva |
| originais/03-perun.png | Perun | Ramuh | lucca_chamado_perun |
| originais/04-ifrit.png | Ifrit | Ifrit | lucca_pagina_marcada |
| originais/05-sylph.png | Sylph | Sylph | lucca_nota_de_rodape |
| originais/06-titan.png | Titan | Titan | lucca_chamado_titan |
| originais/07-carbunculo.png | Carbúnculo | Carbuncle | lucca_chamado_carbunculo |
| originais/08-fada.png | Fada | Fairy | lucca_erro_util |
| originais/09-golem.png | Golem | Golem | lucca_ultimo_capitulo |
| originais/10-lich.png | Lich | Lich | lucca_chamado_lich |
| originais/11-salamandra.png | Salamandra | Salamander | lucca_chamado_salamandra |
| originais/12-leviata.png | Leviatã | Leviathan | lucca_chamado_leviata |
| originais/13-odin.png | Odin | Odin | lucca_chamado_odin |
| originais/14-bahamut.png | Bahamut | Bahamut | lucca_chamado_bahamut |
| originais/15-ciclope.png | Ciclope | Cyclops | lucca_chamado_ciclope |
| originais/16-aion.png | Aion | Zodiark / Zodiac | lucca_indice_remissivo |

## Estado dos arquivos

São folhas de arte com poses principais, não animações já integradas. As dimensões variam e estão registradas em `verificacao.json`. Os 16 PNGs abrem como ARGB, com canto transparente e sem pixels com alfa acima de 128 na borda externa. Conferência visual feita nas gerações. Isso não certifica alinhamento ou limpeza perfeita das bordas: há franjas de cor nos efeitos e variações entre poses que merecem revisão na escala final.

Antes do uso em produção, recortar cada pose por região, ajustar escala e ponto de apoio, limpar eventuais franjas, configurar animações no Godot e testar sobre os cenários. Não presumir divisão automática em três células iguais; algumas larguras não são divisíveis por três. Não foram alteradas habilidades, nomes ou cenas do jogo nesta entrega.

## Direção visual e direitos

Foram propostos materiais, silhuetas e trajes próprios: Duende de madeira e sementes, Perun ligado a carvalho e bronze, Aion com anéis orbitais, entre outros. O manifesto contém os prompts para rastreabilidade. Novas artes e alterações de nome não são garantia de ausência de conflito de direitos autorais ou marcas; este pacote não é uma liberação jurídica. Ideias e expressão visual têm tratamentos distintos: https://www.copyright.gov/what-is-copyright/ .

