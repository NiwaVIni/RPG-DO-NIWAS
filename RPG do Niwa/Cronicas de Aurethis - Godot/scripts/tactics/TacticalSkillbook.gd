class_name TacticalSkillbook
extends RefCounted

## Habilidades dos INIMIGOS, por família do bestiário.
##
## As habilidades dos personagens não estão aqui: elas pertencem à build (ver
## `BuildLibrary`), porque quem decide o que um aliado sabe fazer é o jogador.
## Inimigo é o contrário — a família é o design, e o jogador não mexe nela.
##
## Toda família do bestiario TEM de ter entrada aqui, e a chave é a string
## `family` do .tres, LITERAL.
##
## O comentário anterior dizia que família sem entrada é um estado válido.
## Era uma desculpa escrita em cima de um defeito: duas famílias inteiras
## — seis inimigos — entravam em campo só com o ataque básico, e outras
## três ficavam de fora por o nome aqui estar abreviado. `Dictionary.get`
## devolve nulo calado, então nada disso aparecia como erro. Se um dia um
## bicho realmente não precisar de truque, isso tem de estar DITO aqui, e
## não ser a ausência de uma linha.

## Habilidade por PAPEL, quando o papel manda mais que a família.
##
## Só o suporte precisa disto hoje, e por uma razão de desenho: um Eco que
## cura não pode ter o mesmo truque de um Eco que fere, senão o papel é só uma
## etiqueta na ficha. A chave é a string literal do papel (`Bestiario.PAPEIS`),
## escrita à mão para não criar referência circular entre os dois arquivos —
## `Bestiario` já pergunta a habilidade a este aqui.
const POR_PAPEL := {
	"suporte": {
		"id": "remendo", "elemento": Elements.LUZ, "recarga": 2, "nome": "Remendo",
		"descricao": "Costura de volta o que ainda dá para costurar.",
		"custo_mp": 12.0, "alcance_min": 0, "alcance_max": 3,
		"forma": "losango", "tamanho": 1, "alvo": "aliado", "tipo": "cura",
		"poder": 1.35, "fx": "cura", "cor": Color(0.72, 0.95, 0.80),
		## 1,35 e nao 1,10: os ancestrais ficaram mais duros em 17/09/2026 (um
		## mini-chefe que caia em cinco golpes nao era mini-chefe), a vida tipica
		## da familia subiu junto, e uma cura que nao acompanha vira so demora.
	},
	## O TANQUE aguentava o dobro e não fazia nada com isso: o grupo passava por
	## ele e batia em quem cai fácil. Aguentar só vale se ALGUÉM tiver de bater
	## nele, então a habilidade do papel é a que puxa o golpe e fecha a guarda.
	"tanque": {
		"id": "postura_de_parede", "elemento": Elements.TERRA, "recarga": 3,
		"nome": "Postura de Parede",
		"descricao": "Planta os pés, fecha a guarda e chama a briga para si.",
		"custo_mp": 10.0, "alcance_min": 0, "alcance_max": 0,
		"forma": "unico", "tamanho": 1, "alvo": "aliado", "tipo": "mp",
		"poder": 0.0, "condicao": "guarda", "provoca": 2,
		"fx": "cura", "cor": Color(0.74, 0.68, 0.52),
	},
	## O RÁPIDO chega antes, e chegar antes só conta se o primeiro turno pesar.
	## Dois golpes no mesmo turno é a forma que o motor já tem para isso
	## (`golpes`), e cada um rola o próprio acerto.
	"rapido": {
		"id": "investida_dupla", "elemento": Elements.FISICO, "recarga": 2,
		"nome": "Investida Dupla",
		"descricao": "Entra e sai duas vezes antes de o outro erguer a guarda.",
		"custo_mp": 8.0, "alcance_min": 1, "alcance_max": 2,
		"forma": "unico", "tamanho": 1, "alvo": "inimigo", "tipo": "fisico",
		"poder": 1.00, "golpes": 2, "fx": "impacto", "cor": Color(0.92, 0.86, 0.60),
	},
	## O RARO cai em dois golpes e paga muito: a promessa é "reconheça e
	## concentre fogo". O truque dele não é ferir, é atrapalhar a mira de quem
	## veio buscá-lo — quem demora a acertar não recebe.
	"raro": {
		"id": "brilho_de_fuga", "elemento": Elements.LUZ, "recarga": 3,
		"nome": "Brilho de Fuga",
		"descricao": "Um clarão curto na cara de quem se aproximou demais.",
		"custo_mp": 10.0, "alcance_min": 1, "alcance_max": 2,
		"forma": "losango", "tamanho": 1, "alvo": "tile", "tipo": "magico",
		"poder": 0.40, "condicao": "cegueira",
		"fx": "eco", "cor": Color(0.98, 0.94, 0.72),
	},
}


## A habilidade do papel, ou nulo se aquele papel não tem uma própria.
static func do_papel(papel: String) -> TacticalSkill:
	var d: Variant = POR_PAPEL.get(papel, null)
	if d == null:
		return null
	return TacticalSkill.criar(d)


const POR_FAMILIA := {
	"Ecos": {
		"id": "lamento", "elemento": Elements.ECO, "recarga": 2, "nome": "Lamento",
		"descricao": "Um som que não deveria existir aqui.",
		"custo_mp": 8.0, "alcance_min": 1, "alcance_max": 3,
		"forma": "unico", "tamanho": 1, "alvo": "inimigo", "tipo": "magico",
		"poder": 1.10, "fx": "eco", "cor": Color(0.65, 0.70, 0.95),
	},
	"Chefes": {
		"id": "pisada", "elemento": Elements.TERRA, "recarga": 2, "nome": "Pisada",
		"descricao": "O peso desce e a laje racha em volta.",
		"custo_mp": 10.0, "alcance_min": 0, "alcance_max": 0,
		"forma": "losango", "tamanho": 1, "alvo": "tile", "tipo": "fisico",
		"poder": 0.90, "fx": "terra", "cor": Color(0.70, 0.60, 0.45),
	},
	"Guardioes de Pedra": {
		"id": "lasca", "elemento": Elements.FISICO, "recarga": 1, "nome": "Lasca",
		"descricao": "Arranca um naco do próprio corpo e arremessa.",
		"custo_mp": 6.0, "alcance_min": 2, "alcance_max": 3,
		"forma": "unico", "tamanho": 1, "alvo": "inimigo", "tipo": "fisico",
		"poder": 1.05, "fx": "terra", "cor": Color(0.66, 0.62, 0.55),
	},
	"Espiritos Elementais": {
		"id": "sopro_frio", "elemento": Elements.GELO, "recarga": 2, "nome": "Sopro Frio",
		"descricao": "O ar para de servir para respirar.",
		"custo_mp": 9.0, "alcance_min": 1, "alcance_max": 3,
		"forma": "losango", "tamanho": 1, "alvo": "tile", "tipo": "magico",
		"poder": 0.95, "fx": "gelo", "cor": Color(0.62, 0.86, 0.95),
		"condicao": "lentidao",
	},
	"Trapaceiros das Sombras": {
		"id": "bote_torto", "elemento": Elements.SOMBRA, "recarga": 1, "nome": "Bote Torto",
		"descricao": "Vem de um ângulo que não devia dar para vir.",
		"custo_mp": 5.0, "alcance_min": 1, "alcance_max": 1,
		"forma": "unico", "tamanho": 1, "alvo": "inimigo", "tipo": "fisico",
		"poder": 1.30, "fx": "corte", "cor": Color(0.80, 0.65, 0.40),
		"condicao": "veneno",
	},
	## Geleiformes: o corpo se derrama e castiga quem está colado. Cobre a
	## cruz inteira em volta — é o único do bestiario que pune formação
	## apertada, e existe para isso.
	"Geleiformes": {
		"id": "derrame", "elemento": Elements.GELO, "recarga": 2, "nome": "Derrame",
		"descricao": "O corpo se espalha e o chão em volta congela junto.",
		"custo_mp": 9.0, "alcance_min": 0, "alcance_max": 0,
		"forma": "cruz", "tamanho": 1, "alvo": "tile", "tipo": "magico",
		"poder": 0.85, "fx": "gelo", "cor": Color(0.70, 0.92, 1.00),
		"condicao": "fragilidade",
	},
	## Feras da Maré: correm e mordem. Alcance curto de propósito — a
	## ameaça delas já é o passo 5, o maior do bestiario; dar alcance longo
	## por cima faria um bicho que não tem contrapartida nenhuma.
	"Feras da Mare": {
		"id": "arranco", "elemento": Elements.FISICO, "recarga": 1, "nome": "Arranco",
		"descricao": "Fecha a distância num salto só e morde no caminho.",
		"custo_mp": 6.0, "alcance_min": 1, "alcance_max": 2,
		"forma": "unico", "tamanho": 1, "alvo": "inimigo", "tipo": "fisico",
		"poder": 1.25, "fx": "corte", "cor": Color(0.62, 0.90, 0.84),
	},
	"Wyrms": {
		"id": "bafo", "elemento": Elements.BRASA, "recarga": 3, "nome": "Bafo",
		"descricao": "Uma linha de calor que atravessa a formação inteira.",
		"custo_mp": 14.0, "alcance_min": 1, "alcance_max": 2,
		"forma": "losango", "tamanho": 1, "alvo": "tile", "tipo": "magico",
		"poder": 1.20, "fx": "chama", "cor": Color(1.00, 0.48, 0.30),
		"condicao": "queimadura",
	},

	## --- As dezesseis famílias novas ------------------------------------------
	##
	## Oito de criatura e oito de chefe. A regra do par continua valendo e é o
	## que mais custou a montar: **um golpe de perto e um de longe**, ou **um em
	## alvo único e um em área**. Par que serve à mesma situação é um golpe só
	## com dois nomes, e a IA — que pontua os dois e escolhe — não teria escolha
	## nenhuma para fazer.
	##
	## Cada chefe tem família própria de propósito. No bestiário antigo os três
	## Colossos dividiam `pisada` e `arremesso` com tudo o mais que fosse
	## "Chefes": um chefe que usa o truque do bicho comum não é um chefe, é um
	## comum grande.

	## Vespário: ferroa colado. O par dele castiga formação APERTADA e formação
	## ESPALHADA com golpes diferentes.
	"Vespario": {
		"id": "ferroada", "elemento": Elements.FISICO, "recarga": 1, "nome": "Ferroada",
		"descricao": "Entra, deixa o ferrão e sai antes da resposta.",
		"custo_mp": 5.0, "alcance_min": 1, "alcance_max": 1,
		"forma": "unico", "tamanho": 1, "alvo": "inimigo", "tipo": "fisico",
		"poder": 1.15, "fx": "corte", "cor": Color(0.92, 0.84, 0.36),
		"condicao": "veneno",
	},
	## Alcateia: abocanha. O passo dela já é 6 — o maior do bestiário —, então o
	## golpe de perto não precisa de alcance nenhum para chegar.
	"Alcateia da Nevoa": {
		"id": "abocanhar", "elemento": Elements.FISICO, "recarga": 1, "nome": "Abocanhar",
		"descricao": "Fecha os dentes e puxa para trás.",
		"custo_mp": 6.0, "alcance_min": 1, "alcance_max": 1,
		"forma": "unico", "tamanho": 1, "alvo": "inimigo", "tipo": "fisico",
		"poder": 1.35, "fx": "corte", "cor": Color(0.78, 0.80, 0.86),
	},
	## Asas da Falésia: mergulha de cima. Alcance 2 porque ela voa, e voar tem
	## de valer alguma coisa que andar não tenha.
	"Asas da Falesia": {
		"id": "mergulho", "elemento": Elements.FISICO, "recarga": 1, "nome": "Mergulho",
		"descricao": "Cai de cima com o peso todo e sobe de novo.",
		"custo_mp": 6.0, "alcance_min": 1, "alcance_max": 2,
		"forma": "unico", "tamanho": 1, "alvo": "inimigo", "tipo": "fisico",
		"poder": 1.25, "fx": "corte", "cor": Color(0.72, 0.56, 0.62),
	},
	## Afogados: agarram e SEGURAM. Passo 2 é o segundo mais lento do jogo; a
	## lentidão que eles penduram existe para o jogador não simplesmente andar
	## para longe e esquecer que eles estão ali.
	"Afogados": {
		"id": "agarrao", "elemento": Elements.FISICO, "recarga": 2, "nome": "Agarrão",
		"descricao": "A mão fecha no tornozelo e não abre.",
		"custo_mp": 7.0, "alcance_min": 1, "alcance_max": 1,
		"forma": "unico", "tamanho": 1, "alvo": "inimigo", "tipo": "fisico",
		"poder": 1.00, "fx": "impacto", "cor": Color(0.46, 0.62, 0.66),
		"condicao": "lentidao",
	},
	## Ossada: talho seco, barato, sem condição. É o golpe mais simples do
	## bestiário e tem de ser: Ossada aparece de quatro em quatro.
	"Ossada": {
		"id": "talho", "elemento": Elements.FISICO, "recarga": 1, "nome": "Talho",
		"descricao": "Lâmina cega, braço que não cansa.",
		"custo_mp": 4.0, "alcance_min": 1, "alcance_max": 1,
		"forma": "unico", "tamanho": 1, "alvo": "inimigo", "tipo": "fisico",
		"poder": 1.20, "fx": "corte", "cor": Color(0.86, 0.84, 0.76),
	},
	## Fungos: esporo em área, de longe. O único do bestiário que ataca sem
	## nunca sair do lugar — o passo dele é 1.
	"Fungos da Mata": {
		"id": "esporo", "elemento": Elements.SOMBRA, "recarga": 2, "nome": "Esporo",
		"descricao": "Solta a nuvem e deixa ela trabalhar.",
		"custo_mp": 9.0, "alcance_min": 2, "alcance_max": 4,
		"forma": "losango", "tamanho": 1, "alvo": "tile", "tipo": "magico",
		"poder": 0.85, "fx": "eco", "cor": Color(0.68, 0.76, 0.48),
		"condicao": "veneno",
	},
	## Cardume: cerco em cruz. Fraco por alvo e forte pelo número — é a
	## tradução do bicho que só existe em bando.
	"Cardume": {
		"id": "cerco", "elemento": Elements.GELO, "recarga": 2, "nome": "Cerco",
		"descricao": "Fecham em volta e mordem todos ao mesmo tempo.",
		"custo_mp": 8.0, "alcance_min": 0, "alcance_max": 0,
		"forma": "cruz", "tamanho": 1, "alvo": "tile", "tipo": "fisico",
		"poder": 0.70, "fx": "gelo", "cor": Color(0.66, 0.86, 0.94),
	},
	## Salteadores: facada colada. São gente, e gente briga de perto e barato.
	"Salteadores da Enseada": {
		"id": "facada", "elemento": Elements.FISICO, "recarga": 1, "nome": "Facada",
		"descricao": "Curta, rápida, e por baixo da guarda.",
		"custo_mp": 5.0, "alcance_min": 1, "alcance_max": 1,
		"forma": "unico", "tamanho": 1, "alvo": "inimigo", "tipo": "fisico",
		"poder": 1.30, "fx": "corte", "cor": Color(0.84, 0.72, 0.46),
	},

	## --- Os oito chefes -------------------------------------------------------

	## Grahl fecha distância em um turno. O golpe de perto dele abre a guarda de
	## quem apanhou, e é isso que faz o segundo turno doer mais que o primeiro.
	"Alcateia de Grahl": {
		"id": "investida_de_grahl", "elemento": Elements.FISICO, "recarga": 1,
		"nome": "Investida", "descricao": "Vem do nevoeiro e já está em cima.",
		"custo_mp": 10.0, "alcance_min": 1, "alcance_max": 2,
		"forma": "unico", "tamanho": 1, "alvo": "inimigo", "tipo": "fisico",
		"poder": 1.50, "fx": "corte", "cor": Color(0.82, 0.86, 0.92),
		"condicao": "fragilidade",
	},
	## Kaelor grita ordem e o bando bate mais forte. Matar o chefe primeiro é a
	## resposta certa aqui, e é a única luta do jogo em que ela é.
	"Contramestre": {
		"id": "ordem_no_conves", "elemento": Elements.FISICO, "recarga": 3,
		"nome": "Ordem no Convés", "descricao": "Uma palavra, e todo mundo aperta.",
		"custo_mp": 14.0, "alcance_min": 0, "alcance_max": 3,
		"forma": "losango", "tamanho": 1, "alvo": "aliado", "tipo": "cura",
		"poder": 0.20, "fx": "cura", "cor": Color(0.96, 0.80, 0.42),
		"condicao": "bencao",
	},
	## Vhorn cobre meio tabuleiro de veneno. É o chefe que obriga a ESPALHAR,
	## e um dos dois cuja área tem tamanho 2.
	"Rei Vespa": {
		"id": "enxame", "elemento": Elements.SOMBRA, "recarga": 3, "nome": "Enxame",
		"descricao": "O ar fica sólido de asa e ferrão.",
		"custo_mp": 16.0, "alcance_min": 1, "alcance_max": 4,
		"forma": "losango", "tamanho": 2, "alvo": "tile", "tipo": "magico",
		"poder": 0.80, "fx": "eco", "cor": Color(0.88, 0.82, 0.34),
		"condicao": "veneno",
	},
	## A Boca engole. É o golpe de alvo único mais forte do bestiário, e existe
	## para quem estiver na frente dela ter de sair da frente dela.
	"Boca da Enseada": {
		"id": "engolir", "elemento": Elements.FISICO, "recarga": 2, "nome": "Engolir",
		"descricao": "A água sobe, a boca abre, e o chão some por baixo.",
		"custo_mp": 14.0, "alcance_min": 1, "alcance_max": 2,
		"forma": "unico", "tamanho": 1, "alvo": "inimigo", "tipo": "fisico",
		"poder": 1.80, "fx": "gelo", "cor": Color(0.44, 0.72, 0.78),
	},
	## A Mãe-Esporo CURA os bichos dela. Tem de morrer antes deles, e é a
	## primeira luta do jogo que ensina isso.
	"Mae Esporo": {
		"id": "rebrota", "elemento": Elements.LUZ, "recarga": 2, "nome": "Rebrota",
		"descricao": "O que caiu volta a encher, do pé para cima.",
		"custo_mp": 15.0, "alcance_min": 0, "alcance_max": 4,
		"forma": "losango", "tamanho": 1, "alvo": "aliado", "tipo": "cura",
		"poder": 1.30, "fx": "cura", "cor": Color(0.74, 0.92, 0.66),
	},
	## A Coroa chama de volta o que já caiu. Levantar o morto é o mesmo
	## mecanismo da cura — o corpo caído volta com o que ela empurrar nele.
	"Coroa Afogada": {
		"id": "chamado_da_coroa", "elemento": Elements.SOMBRA, "recarga": 3,
		"nome": "Chamado da Coroa", "descricao": "Ninguém afunda enquanto ela mandar.",
		"custo_mp": 16.0, "alcance_min": 0, "alcance_max": 4,
		"forma": "losango", "tamanho": 1, "alvo": "aliado", "tipo": "cura",
		"poder": 1.20, "fx": "cura", "cor": Color(0.58, 0.80, 0.84),
		"condicao": "bencao",
	},
	## O Cantor cobre o tabuleiro de eco e abre a guarda de todo mundo. A
	## batalha vira braço puro — que é exatamente o que o Colosso já cobrava ao
	## contrário, e por isso os dois nunca aparecem juntos.
	"Cantor de Pedra": {
		"id": "cantico_de_pedra", "elemento": Elements.ECO, "recarga": 3,
		"nome": "Cântico", "descricao": "A pedra lembra o som e devolve ele inteiro.",
		"custo_mp": 18.0, "alcance_min": 1, "alcance_max": 4,
		"forma": "losango", "tamanho": 2, "alvo": "tile", "tipo": "magico",
		"poder": 0.90, "fx": "eco", "cor": Color(0.72, 0.70, 0.86),
		"condicao": "fragilidade",
	},
	## Ysbra sopra em linha. É a única do jogo que resiste a gelo E a brasa: o
	## jogador chega nela com o bestiário inteiro aprendido e nada serve.
	"Wyrm Branca": {
		"id": "sopro_branco", "elemento": Elements.GELO, "recarga": 3,
		"nome": "Sopro Branco", "descricao": "Uma linha de frio que atravessa a formação.",
		"custo_mp": 18.0, "alcance_min": 1, "alcance_max": 3,
		"forma": "linha", "tamanho": 3, "alvo": "tile", "tipo": "magico",
		"poder": 1.30, "fx": "gelo", "cor": Color(0.86, 0.96, 1.00),
		"condicao": "lentidao",
	},

	## --- As quatro linhagens do fim do jogo (02/10/2026) ---------------------
	##
	## O bestiário parava no nível 14 e a campanha vai até 24: dos sete trechos,
	## quatro não tinham um único bicho que não fosse chefe. Estas quatro famílias
	## são a oposição dos trechos IV a VII, e cada uma precisa de DUAS
	## habilidades, porque é isso que `BalancoTests` cobra de toda família — o
	## golpe e o par.
	##
	## Cada truque aqui foi escolhido por uma pergunta que o trecho ainda não
	## fazia ao jogador. Repetir pergunta é pior que não ter truque: o bestiário
	## de hoje já cobra veneno, fragilidade, lentidão e silêncio, então o que
	## estas quatro acrescentam é ONDE e QUANDO, não uma condição nova.

	## Areia Cantante: a areia canta e cega. É o primeiro bicho do jogo que
	## ataca a MIRA do grupo em área — a cegueira só existia no Brilho de Fuga do
	## raro, que é um bicho que o jogador quase nunca deixa agir.
	"Areia Cantante": {
		"id": "canto_de_areia", "elemento": Elements.TERRA, "recarga": 2,
		"nome": "Canto de Areia",
		"descricao": "A duna respira, e o grão chega antes do som.",
		"custo_mp": 11.0, "alcance_min": 1, "alcance_max": 3,
		"forma": "losango", "tamanho": 1, "alvo": "tile", "tipo": "magico",
		"poder": 0.95, "fx": "terra", "cor": Color(0.90, 0.82, 0.56),
		"condicao": "cegueira",
	},

	## Vigia de Bronze: a ordem que ainda guarda os terraços. Gente de armadura,
	## lança na mão — e por isso é a única das quatro que alcança de longe com o
	## ataque básico (ver `UnitFactory.ALCANCE_BASICO`).
	"Vigia de Bronze": {
		"id": "lanca_de_sol", "elemento": Elements.LUZ, "recarga": 1,
		"nome": "Lança de Sol",
		"descricao": "O ferro pega o sol de cima e entrega embaixo.",
		"custo_mp": 8.0, "alcance_min": 1, "alcance_max": 2,
		"forma": "unico", "tamanho": 1, "alvo": "inimigo", "tipo": "fisico",
		"poder": 1.25, "fx": "impacto", "cor": Color(0.96, 0.84, 0.44),
	},

	## Ferro Doente: minério que corroeu até se mexer. Alcance 2-3 com o segundo
	## mais lento passo do bestiário (2) é de propósito: ele não alcança ninguém
	## andando, então o que ele tem é a lasca.
	"Ferro Doente": {
		"id": "esquirola", "elemento": Elements.FISICO, "recarga": 1,
		"nome": "Esquírola",
		"descricao": "Solta um naco do próprio óxido e deixa ele voar.",
		"custo_mp": 7.0, "alcance_min": 2, "alcance_max": 3,
		"forma": "unico", "tamanho": 1, "alvo": "inimigo", "tipo": "fisico",
		"poder": 1.10, "fx": "corte", "cor": Color(0.80, 0.50, 0.30),
	},

	## Forja Viva: o que nasceu dentro das fornalhas. Queimadura em área, que é
	## a única condição de DANO que o bestiário nunca pendurou — o veneno do
	## Trapaceiro era a única, e em alvo único.
	"Forja Viva": {
		"id": "baforada", "elemento": Elements.BRASA, "recarga": 2,
		"nome": "Baforada",
		"descricao": "Abre a boca e o ar em volta pega.",
		"custo_mp": 12.0, "alcance_min": 1, "alcance_max": 3,
		"forma": "losango", "tamanho": 1, "alvo": "tile", "tipo": "magico",
		"poder": 1.00, "fx": "chama", "cor": Color(1.00, 0.58, 0.26),
		"condicao": "queimadura",
	},
}


## O SEGUNDO golpe de cada família.
##
## Até aqui cada família tinha um truque só, e todo bicho dela usava aquele
## truque a batalha inteira. O jogador aprendia o bestiario num encontro e
## nunca mais era surpreendido: o Eco lamenta, o Guardião lasca, o Trapaceiro
## dá o bote, sempre, na mesma ordem, até o MP acabar.
##
## Dois não são "mais conteúdo": são uma ESCOLHA para a IA fazer, e ela já sabe
## fazer escolha — pontua as duas e usa a que rende mais naquele tabuleiro. O
## par de cada família foi montado para que a escolha exista de verdade, e não
## para haver dois botões: **um de perto e um de longe**, ou **um em alvo único
## e um em área**. Duas habilidades que servem à mesma situação são uma só com
## dois nomes.
const SEGUNDO := {
	## O Eco lamenta de longe; de perto, ele CALA — queima o ânimo de quem está
	## colado. É a única coisa do bestiario que ataca MP, e existe para o jogador
	## ter um motivo para não encostar num Eco só porque ele é frágil.
	"Ecos": {
		"id": "silencio", "elemento": Elements.SOMBRA, "recarga": 3, "nome": "Silêncio",
		"descricao": "O som some, e leva junto a vontade de conjurar.",
		"custo_mp": 10.0, "alcance_min": 1, "alcance_max": 1,
		"forma": "unico", "tamanho": 1, "alvo": "inimigo", "tipo": "magico",
		"poder": 0.70, "fx": "eco", "cor": Color(0.58, 0.52, 0.86),
		"condicao": "fragilidade",
	},
	## O chefe pisa em volta; de longe, ele ARREMESSA. Sem isto, sair de perto
	## dele era imunidade total, e um chefe que se resolve andando para trás é
	## um chefe que não é um.
	"Chefes": {
		"id": "arremesso", "elemento": Elements.TERRA, "recarga": 3, "nome": "Arremesso",
		"descricao": "Levanta a laje que rachou e devolve para quem fugiu.",
		"custo_mp": 12.0, "alcance_min": 2, "alcance_max": 4,
		"forma": "unico", "tamanho": 1, "alvo": "inimigo", "tipo": "fisico",
		"poder": 1.35, "fx": "terra", "cor": Color(0.74, 0.58, 0.42),
	},
	## O Guardião lasca de longe; parado, ele se FECHA. É o único do bestiario
	## que se protege, e casa com o papel de tanque — um tanque que só bate é
	## um comum com mais vida.
	"Guardioes de Pedra": {
		"id": "fechar_pedra", "elemento": Elements.TERRA, "recarga": 3, "nome": "Fechar",
		"descricao": "As placas encaixam e o vão entre elas desaparece.",
		"custo_mp": 8.0, "alcance_min": 0, "alcance_max": 0,
		"forma": "unico", "tamanho": 1, "alvo": "aliado", "tipo": "cura",
		"poder": 0.25, "fx": "terra", "cor": Color(0.72, 0.68, 0.60),
		"condicao": "guarda",
	},
	## O Espírito congela a área; num alvo só, ele PERFURA. Alvo único contra
	## área é a escolha, e o de alvo único bate bem mais forte.
	"Espiritos Elementais": {
		"id": "estilhaco", "elemento": Elements.GELO, "recarga": 2, "nome": "Estilhaço",
		"descricao": "Uma agulha de gelo que encontra a junta da armadura.",
		"custo_mp": 8.0, "alcance_min": 2, "alcance_max": 4,
		"forma": "unico", "tamanho": 1, "alvo": "inimigo", "tipo": "magico",
		"poder": 1.30, "fx": "gelo", "cor": Color(0.70, 0.92, 1.00),
	},
	## O Trapaceiro dá o bote colado; de longe, ele CEGA. O par dele é o mais
	## claro do bestiario: um só funciona grudado, o outro só funciona longe.
	"Trapaceiros das Sombras": {
		"id": "po_nos_olhos", "elemento": Elements.SOMBRA, "recarga": 2, "nome": "Pó nos Olhos",
		"descricao": "Um punhado de nada, jogado no lugar certo.",
		"custo_mp": 7.0, "alcance_min": 2, "alcance_max": 3,
		"forma": "unico", "tamanho": 1, "alvo": "inimigo", "tipo": "magico",
		"poder": 0.55, "fx": "eco", "cor": Color(0.72, 0.62, 0.50),
		"condicao": "lentidao",
	},
	## O Geleiforme derrama em volta; de longe, ele CUSPE. Curto e longo.
	"Geleiformes": {
		"id": "cuspe_gelado", "elemento": Elements.GELO, "recarga": 2, "nome": "Cuspe Gelado",
		"descricao": "Solta um pedaço do próprio corpo e ele viaja.",
		"custo_mp": 7.0, "alcance_min": 2, "alcance_max": 4,
		"forma": "unico", "tamanho": 1, "alvo": "inimigo", "tipo": "magico",
		"poder": 1.05, "fx": "gelo", "cor": Color(0.74, 0.94, 1.00),
	},
	## A Fera arranca num alvo; cercada, ela RODOPIA. Único contra área, e a de
	## área é mais fraca por alvo — cercar a fera passa a ter preço.
	"Feras da Mare": {
		"id": "rodopio", "elemento": Elements.FISICO, "recarga": 3, "nome": "Rodopio",
		"descricao": "Gira inteira e pega tudo que estiver ao alcance da cauda.",
		"custo_mp": 10.0, "alcance_min": 0, "alcance_max": 0,
		"forma": "cruz", "tamanho": 1, "alvo": "tile", "tipo": "fisico",
		"poder": 0.80, "fx": "corte", "cor": Color(0.66, 0.92, 0.86),
	},
	## O Wyrm baforada em área; de perto, ele MORDE. A mordida não tem elemento
	## de fogo de propósito: quem se prepara para brasa contra Wyrm continua
	## precisando aguentar uma dentada física.
	"Wyrms": {
		"id": "dentada", "elemento": Elements.FISICO, "recarga": 1, "nome": "Dentada",
		"descricao": "Fecha a boca no que estiver mais perto.",
		"custo_mp": 6.0, "alcance_min": 1, "alcance_max": 1,
		"forma": "unico", "tamanho": 1, "alvo": "inimigo", "tipo": "fisico",
		"poder": 1.45, "fx": "corte", "cor": Color(0.92, 0.62, 0.44),
	},

	## --- O par das dezesseis famílias novas -----------------------------------
	##
	## Cada uma abaixo é o CONTRÁRIO da primeira: onde a primeira é de perto,
	## esta é de longe; onde a primeira é de alvo único, esta é de área. Montar
	## assim não é simetria decorativa — é o que faz a IA ter duas situações
	## diferentes para pontuar em vez de dois botões para o mesmo caso.

	## O Vespário ferroa colado; de longe, ele ZUMBE e o barulho embola quem
	## está junto. Perto/longe, e a de longe é a que castiga formação apertada.
	"Vespario": {
		"id": "zumbido", "elemento": Elements.ECO, "recarga": 2, "nome": "Zumbido",
		"descricao": "O som entra pelo ouvido e o passo perde o rumo.",
		"custo_mp": 8.0, "alcance_min": 2, "alcance_max": 4,
		"forma": "cruz", "tamanho": 1, "alvo": "tile", "tipo": "magico",
		"poder": 0.65, "fx": "eco", "cor": Color(0.90, 0.86, 0.52),
		"condicao": "lentidao",
	},
	## A Alcateia abocanha um; junta, ela UIVA e o bando inteiro bate mais
	## forte. É a única família de criatura comum que se fortalece — e é por
	## isso que uma alcateia grande é pior que a soma dos lobos dela.
	"Alcateia da Nevoa": {
		"id": "uivo", "elemento": Elements.FISICO, "recarga": 3, "nome": "Uivo",
		"descricao": "Um chama, e os outros lembram que são muitos.",
		"custo_mp": 9.0, "alcance_min": 0, "alcance_max": 3,
		"forma": "losango", "tamanho": 1, "alvo": "aliado", "tipo": "cura",
		"poder": 0.10, "fx": "cura", "cor": Color(0.86, 0.88, 0.94),
		"condicao": "bencao",
	},
	## A Asa mergulha; parada no alto, ela GRITA e abre a guarda de longe.
	"Asas da Falesia": {
		"id": "grito_de_asa", "elemento": Elements.ECO, "recarga": 2,
		"nome": "Grito", "descricao": "Um som fino que faz a armadura parecer fina também.",
		"custo_mp": 8.0, "alcance_min": 2, "alcance_max": 4,
		"forma": "unico", "tamanho": 1, "alvo": "inimigo", "tipo": "magico",
		"poder": 0.75, "fx": "eco", "cor": Color(0.78, 0.62, 0.72),
		"condicao": "fragilidade",
	},
	## O Afogado agarra colado; em volta, ele deixa a MARÉ subir. Ele é lento
	## demais para perseguir, então a área existe para ele alcançar alguma
	## coisa sem andar.
	"Afogados": {
		"id": "mare_baixa", "elemento": Elements.GELO, "recarga": 3,
		"nome": "Maré Baixa", "descricao": "A água que ele traz junto não escorre.",
		"custo_mp": 10.0, "alcance_min": 0, "alcance_max": 0,
		"forma": "cruz", "tamanho": 1, "alvo": "tile", "tipo": "magico",
		"poder": 0.80, "fx": "gelo", "cor": Color(0.52, 0.70, 0.74),
		"condicao": "lentidao",
	},
	## A Ossada talha de perto; sem braço para talhar, ela ARREMESSA a própria
	## costela. Barato e de longe: um encontro de Ossada nunca é seguro de
	## nenhuma distância.
	"Ossada": {
		"id": "costela_lancada", "elemento": Elements.FISICO, "recarga": 2,
		"nome": "Costela Lançada", "descricao": "Arranca uma do peito e joga.",
		"custo_mp": 6.0, "alcance_min": 2, "alcance_max": 4,
		"forma": "unico", "tamanho": 1, "alvo": "inimigo", "tipo": "fisico",
		"poder": 1.00, "fx": "corte", "cor": Color(0.90, 0.88, 0.80),
	},
	## O Fungo esporeia de longe; colado, ele ENRAÍZA. O par dele é o inverso
	## de todos os outros — a área é a de longe e o alvo único é a de perto —,
	## e é o que faz encostar num Fungo ser uma decisão de verdade.
	"Fungos da Mata": {
		"id": "raizes", "elemento": Elements.TERRA, "recarga": 2, "nome": "Raízes",
		"descricao": "O chão fecha em volta do pé e não devolve.",
		"custo_mp": 7.0, "alcance_min": 1, "alcance_max": 1,
		"forma": "unico", "tamanho": 1, "alvo": "inimigo", "tipo": "fisico",
		"poder": 1.10, "fx": "terra", "cor": Color(0.58, 0.50, 0.34),
		"condicao": "lentidao",
	},
	## O Cardume cerca em cruz; sozinho, um deles ainda dá uma DENTADINHA. É o
	## golpe mais fraco do bestiário de propósito: o último peixe vivo tem de
	## continuar sendo um problema pequeno.
	"Cardume": {
		"id": "dentadinha", "elemento": Elements.FISICO, "recarga": 1,
		"nome": "Dentadinha", "descricao": "Pouco, mas todo turno.",
		"custo_mp": 4.0, "alcance_min": 1, "alcance_max": 1,
		"forma": "unico", "tamanho": 1, "alvo": "inimigo", "tipo": "fisico",
		"poder": 0.95, "fx": "corte", "cor": Color(0.72, 0.90, 0.96),
	},
	## O Salteador dá a facada colado; de longe, ele solta o VIROTE. Gente que
	## sabe usar as duas distâncias é o que separa esta família dos bichos.
	"Salteadores da Enseada": {
		"id": "virote", "elemento": Elements.FISICO, "recarga": 2, "nome": "Virote",
		"descricao": "Besta armada devagar e solta de uma vez.",
		"custo_mp": 7.0, "alcance_min": 2, "alcance_max": 5,
		"forma": "unico", "tamanho": 1, "alvo": "inimigo", "tipo": "fisico",
		"poder": 1.20, "fx": "arco", "cor": Color(0.88, 0.78, 0.54),
	},

	## --- O segundo golpe dos oito chefes --------------------------------------

	## Grahl investe de perto; espalhado, ele UIVA e chama o bando. Um chefe que
	## se resolve mantendo distância não é um chefe: o uivo é o que impede isso.
	"Alcateia de Grahl": {
		"id": "uivo_de_guerra", "elemento": Elements.FISICO, "recarga": 3,
		"nome": "Uivo de Guerra", "descricao": "A névoa devolve o uivo três vezes.",
		"custo_mp": 12.0, "alcance_min": 0, "alcance_max": 4,
		"forma": "losango", "tamanho": 2, "alvo": "aliado", "tipo": "cura",
		"poder": 0.15, "fx": "cura", "cor": Color(0.90, 0.92, 0.98),
		"condicao": "bencao",
	},
	## Kaelor comanda de longe; encurralado, ele usa o GANCHO. É a única coisa
	## que ele faz sozinho, e o jogador só a vê se cercar o chefe.
	"Contramestre": {
		"id": "gancho", "elemento": Elements.FISICO, "recarga": 1, "nome": "Gancho",
		"descricao": "Ferro curvo de subir carga, usado no que estiver por perto.",
		"custo_mp": 8.0, "alcance_min": 1, "alcance_max": 2,
		"forma": "unico", "tamanho": 1, "alvo": "inimigo", "tipo": "fisico",
		"poder": 1.55, "fx": "corte", "cor": Color(0.86, 0.72, 0.40),
	},
	## Vhorn enxameia a área; num alvo só, o FERRÃO REAL. Área contra alvo
	## único, e o de alvo único é o que mata quem ficou sozinho fugindo do
	## enxame — as duas metades cobram posições opostas.
	"Rei Vespa": {
		"id": "ferrao_real", "elemento": Elements.FISICO, "recarga": 1,
		"nome": "Ferrão Real", "descricao": "Entra até o cabo e sai limpo.",
		"custo_mp": 10.0, "alcance_min": 1, "alcance_max": 1,
		"forma": "unico", "tamanho": 1, "alvo": "inimigo", "tipo": "fisico",
		"poder": 1.60, "fx": "corte", "cor": Color(0.94, 0.86, 0.40),
		"condicao": "veneno",
	},
	## A Boca engole um; toda a enseada, ela VAGALHÃO. A área é o tabuleiro
	## inteiro perto dela, e é o que transforma o terreno no inimigo.
	"Boca da Enseada": {
		"id": "vagalhao", "elemento": Elements.GELO, "recarga": 3, "nome": "Vagalhão",
		"descricao": "A enseada inteira sobe de uma vez e desce em cima.",
		"custo_mp": 18.0, "alcance_min": 0, "alcance_max": 3,
		"forma": "losango", "tamanho": 2, "alvo": "tile", "tipo": "magico",
		"poder": 0.95, "fx": "gelo", "cor": Color(0.52, 0.80, 0.86),
		"condicao": "lentidao",
	},
	## A Mãe-Esporo rebrota os dela; sem ninguém para curar, ela SOPRA a névoa.
	## Cura contra dano em área: o jogador escolhe se mata os bichos primeiro e
	## come a névoa, ou mata ela primeiro e come os bichos.
	"Mae Esporo": {
		"id": "nevoa_de_esporo", "elemento": Elements.SOMBRA, "recarga": 3,
		"nome": "Névoa de Esporo", "descricao": "O ar fica verde e continua verde.",
		"custo_mp": 16.0, "alcance_min": 1, "alcance_max": 4,
		"forma": "losango", "tamanho": 2, "alvo": "tile", "tipo": "magico",
		"poder": 0.85, "fx": "eco", "cor": Color(0.70, 0.82, 0.50),
		"condicao": "veneno",
	},
	## A Coroa levanta os dela; de longe, a MÃO DO FUNDO puxa um. Apoio contra
	## alvo único, e o alvo único abre a guarda de quem ela escolher.
	"Coroa Afogada": {
		"id": "mao_do_fundo", "elemento": Elements.SOMBRA, "recarga": 2,
		"nome": "Mão do Fundo", "descricao": "Vem de baixo do chão que não é chão.",
		"custo_mp": 12.0, "alcance_min": 2, "alcance_max": 4,
		"forma": "unico", "tamanho": 1, "alvo": "inimigo", "tipo": "magico",
		"poder": 1.25, "fx": "eco", "cor": Color(0.44, 0.60, 0.68),
		"condicao": "fragilidade",
	},
	## O Cantor canta em área; parado, ele LASCA como os Guardiões — só que a
	## lasca dele é de monólito inteiro.
	"Cantor de Pedra": {
		"id": "lasca_maior", "elemento": Elements.TERRA, "recarga": 1,
		"nome": "Lasca Maior", "descricao": "Um naco do próprio corpo, do tamanho de um homem.",
		"custo_mp": 10.0, "alcance_min": 2, "alcance_max": 4,
		"forma": "unico", "tamanho": 1, "alvo": "inimigo", "tipo": "fisico",
		"poder": 1.45, "fx": "terra", "cor": Color(0.70, 0.66, 0.60),
	},
	## Ysbra sopra em linha; colada, a CAUDA. O sopro é de gelo e a cauda é
	## física de propósito: quem se preparou só para o frio ainda apanha.
	"Wyrm Branca": {
		"id": "cauda_branca", "elemento": Elements.FISICO, "recarga": 1,
		"nome": "Cauda", "descricao": "Gira uma vez e limpa o que estava colado.",
		"custo_mp": 12.0, "alcance_min": 0, "alcance_max": 0,
		"forma": "cruz", "tamanho": 1, "alvo": "tile", "tipo": "fisico",
		"poder": 1.10, "fx": "impacto", "cor": Color(0.92, 0.96, 1.00),
	},

	## --- O par das quatro linhagens do fim do jogo (02/10/2026) --------------
	##
	## A regra do par, aqui, é a mesma que vale para as vinte e quatro de cima: o
	## primeiro truque é o que o bicho faz de longe ou em área, e o SEGUNDO é o
	## que ele faz quando a distância muda. Uma família com um truque só se
	## resolve com uma posição, e o jogador aprende o encontro na primeira vez.

	## A areia canta de longe; de perto, ela ATOLA. É a única punição de movimento
	## do bestiário que não é gelo — e importa que não seja, porque o trecho IV é
	## deserto e o jogador chega nele sem nada preparado para frio.
	"Areia Cantante": {
		"id": "atolo", "elemento": Elements.TERRA, "recarga": 3,
		"nome": "Atolo",
		"descricao": "O chão cede devagar, e a perna fica.",
		"custo_mp": 13.0, "alcance_min": 0, "alcance_max": 0,
		"forma": "losango", "tamanho": 1, "alvo": "tile", "tipo": "fisico",
		"poder": 0.70, "fx": "terra", "cor": Color(0.84, 0.74, 0.50),
		"condicao": "lentidao",
	},

	## O Vigia perfura com a lança; recuado, ele solta o FUMO. O veneno aqui é
	## enxofre, não lâmina suja: é a mesma condição com outra causa, e é a
	## primeira vez que ela chega em ÁREA — o Bote Torto do Trapaceiro é em alvo
	## único, e por isso o grupo aprendeu a tratá-lo como azar de um corpo só.
	"Vigia de Bronze": {
		"id": "fumo_de_enxofre", "elemento": Elements.BRASA, "recarga": 3,
		"nome": "Fumo de Enxofre",
		"descricao": "Abre o frasco contra o vento e deixa descer.",
		"custo_mp": 14.0, "alcance_min": 1, "alcance_max": 3,
		"forma": "losango", "tamanho": 1, "alvo": "tile", "tipo": "magico",
		"poder": 0.80, "fx": "chama", "cor": Color(0.90, 0.88, 0.40),
		"condicao": "veneno",
	},

	## O Ferro lasca de longe; parado, ele FLORESCE. Cruz em volta de si mesmo,
	## como o Derrame do Geleiforme, mas com fragilidade em vez de frio: quem
	## encosta num bloco de óxido sai com a guarda comida.
	"Ferro Doente": {
		"id": "ferrugem_viva", "elemento": Elements.TERRA, "recarga": 3,
		"nome": "Ferrugem Viva",
		"descricao": "A crosta abre em volta e procura metal para comer.",
		"custo_mp": 13.0, "alcance_min": 0, "alcance_max": 0,
		"forma": "cruz", "tamanho": 1, "alvo": "tile", "tipo": "magico",
		"poder": 0.75, "fx": "terra", "cor": Color(0.78, 0.46, 0.26),
		"condicao": "fragilidade",
	},

	## A Forja bafora de longe; colada, ela ENCOSTA o vidro quente. É o maior
	## poder de alvo único das oito habilidades novas (1,40) e cobra o preço
	## certo por isso: alcance 1, nenhuma folga.
	"Forja Viva": {
		"id": "vidro_quente", "elemento": Elements.BRASA, "recarga": 2,
		"nome": "Vidro Quente",
		"descricao": "Encosta o que ainda está mole e deixa esfriar em cima.",
		"custo_mp": 10.0, "alcance_min": 1, "alcance_max": 1,
		"forma": "unico", "tamanho": 1, "alvo": "inimigo", "tipo": "fisico",
		"poder": 1.40, "fx": "chama", "cor": Color(1.00, 0.72, 0.38),
		"condicao": "queimadura",
	},
}


## Habilidade de UM bicho, quando nem o papel nem o sangue o distinguem.
##
## Existe pelos quatro Espíritos Elementais: mesma ficha, mesma família, mesmo
## par de truques, e a única diferença entre eles era o nome. Um espírito de
## fogo que não queima não é um espírito de fogo — o elemento estava escrito e
## não acontecia em campo.
const POR_INIMIGO := {
	## --- Os dez chefes ----------------------------------------------------------
	##
	## Um chefe é "páreo para o grupo inteiro", e até aqui o que ele tinha para
	## cumprir isso eram os dois golpes da própria família — os mesmos que o
	## bicho comum daquela família usa. Ele era um saco de vida com o truque do
	## irmão pequeno, e o encontro virava aritmética: bater até acabar.
	##
	## Cada um ganha UMA assinatura, e ela é a razão de o encontro ser lembrado:
	## a que engole, a que reúne a alcateia, a que cala o campo, a que gela a
	## fila. Todas cabem no que o motor já sabe fazer — fração da vida, golpes
	## repetidos, condição em área —, porque chefe com regra secreta é chefe que
	## ninguém consegue ler no primeiro turno.
	"A Boca da Enseada": {
		"id": "tragar", "elemento": Elements.FISICO, "recarga": 4, "nome": "Tragar",
		"descricao": "A boca fecha em volta de quem chegou perto e leva um quarto do que ainda havia.",
		"custo_mp": 18.0, "alcance_min": 1, "alcance_max": 1,
		"forma": "unico", "tamanho": 1, "alvo": "inimigo", "tipo": "fisico",
		"poder": 1.00, "fracao_da_vida": 0.25, "fx": "impacto",
		"cor": Color(0.42, 0.56, 0.62),
	},
	"A Coroa Afogada": {
		"id": "mare_de_coroa", "elemento": Elements.GELO, "recarga": 4,
		"nome": "Maré de Coroa",
		"descricao": "A água sobe de uma vez e arrasta o pé de todos que estavam juntos.",
		"custo_mp": 22.0, "alcance_min": 1, "alcance_max": 4,
		"forma": "losango", "tamanho": 2, "alvo": "tile", "tipo": "magico",
		"poder": 1.15, "condicao": "lentidao", "fx": "gelo",
		"cor": Color(0.56, 0.78, 0.92),
	},
	"A Mae-Esporo Antiga": {
		"id": "manto_de_esporos", "elemento": Elements.TERRA, "recarga": 4,
		"nome": "Manto de Esporos",
		"descricao": "O ar fica denso e verde, e continua trabalhando dentro de quem respirou.",
		"custo_mp": 20.0, "alcance_min": 1, "alcance_max": 3,
		"forma": "losango", "tamanho": 2, "alvo": "tile", "tipo": "magico",
		"poder": 0.95, "condicao": "veneno", "fx": "terra",
		"cor": Color(0.62, 0.78, 0.48),
	},
	"Colosso Ancestral": {
		"id": "terremoto", "elemento": Elements.TERRA, "recarga": 4, "nome": "Terremoto",
		"descricao": "A laje inteira racha, e a guarda de quem estava em pé racha junto.",
		"custo_mp": 24.0, "alcance_min": 0, "alcance_max": 2,
		"forma": "losango", "tamanho": 2, "alvo": "tile", "tipo": "fisico",
		"poder": 1.30, "condicao": "fragilidade", "fx": "terra",
		"cor": Color(0.70, 0.62, 0.48),
	},
	"Colosso Elite": {
		"id": "punho_de_pedra", "elemento": Elements.TERRA, "recarga": 3,
		"nome": "Punho de Pedra",
		"descricao": "Dois punhos, um atrás do outro, no mesmo lugar.",
		"custo_mp": 16.0, "alcance_min": 1, "alcance_max": 2,
		"forma": "unico", "tamanho": 1, "alvo": "inimigo", "tipo": "fisico",
		"poder": 1.40, "golpes": 2, "fx": "impacto", "cor": Color(0.74, 0.66, 0.52),
	},
	"Grahl, o Alfa de Nevoa": {
		"id": "chamado_da_alcateia", "elemento": Elements.SOMBRA, "recarga": 4,
		"nome": "Chamado da Alcateia",
		"descricao": "O uivo junta os seus, e a matilha inteira passa a morder mais fundo.",
		"custo_mp": 18.0, "alcance_min": 0, "alcance_max": 3,
		"forma": "losango", "tamanho": 2, "alvo": "tile", "tipo": "apoio",
		"poder": 0.0, "condicao": "bencao", "fx": "apoio",
		"cor": Color(0.66, 0.62, 0.74),
	},
	"Kaelor, o Contramestre": {
		"id": "gancho_duplo", "elemento": Elements.FISICO, "recarga": 3,
		"nome": "Gancho Duplo",
		"descricao": "Dois ganchos lançados juntos: o primeiro fisga, o segundo arrasta.",
		"custo_mp": 16.0, "alcance_min": 2, "alcance_max": 3,
		"forma": "unico", "tamanho": 1, "alvo": "inimigo", "tipo": "fisico",
		"poder": 1.20, "golpes": 2, "condicao": "lentidao", "fx": "impacto",
		"cor": Color(0.82, 0.70, 0.48),
	},
	"O Cantor de Pedra": {
		"id": "cantico_fundo", "elemento": Elements.ECO, "recarga": 4,
		"nome": "Cântico Fundo",
		"descricao": "A nota desce até a rocha, e ninguém que a ouve consegue conjurar direito.",
		"custo_mp": 22.0, "alcance_min": 1, "alcance_max": 4,
		"forma": "losango", "tamanho": 2, "alvo": "tile", "tipo": "magico",
		"poder": 1.05, "condicao": "silencio", "fx": "eco",
		"cor": Color(0.68, 0.66, 0.86),
	},
	"Vhorn, o Rei-Vespa": {
		"id": "enxame_real", "elemento": Elements.FISICO, "recarga": 4,
		"nome": "Enxame Real",
		"descricao": "Quatro ferroadas no mesmo fôlego, cada uma buscando a própria brecha.",
		"custo_mp": 20.0, "alcance_min": 1, "alcance_max": 3,
		"forma": "unico", "tamanho": 1, "alvo": "inimigo", "tipo": "fisico",
		"poder": 1.60, "golpes": 4, "condicao": "veneno", "fx": "impacto",
		"cor": Color(0.90, 0.78, 0.40),
	},
	"Ysbra, a Wyrm Branca": {
		"id": "sopro_do_inverno", "elemento": Elements.GELO, "recarga": 4,
		"nome": "Sopro do Inverno",
		"descricao": "O sopro desce em linha e o que estava na frente dela vira estátua de geada.",
		"custo_mp": 26.0, "alcance_min": 1, "alcance_max": 4,
		"forma": "linha", "tamanho": 4, "alvo": "tile", "tipo": "magico",
		"poder": 1.45, "condicao": "lentidao", "fx": "gelo",
		"cor": Color(0.82, 0.92, 1.00),
	},
	"Espirito Igneo": {
		"id": "labareda_viva", "elemento": Elements.BRASA, "recarga": 3,
		"nome": "Labareda Viva",
		"descricao": "O corpo dele abre e o fogo sai junto — e continua queimando.",
		"custo_mp": 12.0, "alcance_min": 1, "alcance_max": 3,
		"forma": "unico", "tamanho": 1, "alvo": "inimigo", "tipo": "magico",
		"poder": 1.20, "condicao": "queimadura", "fx": "chama",
		"cor": Color(0.96, 0.55, 0.30),
	},
	"Espirito Glacial": {
		"id": "nevasca_curta", "elemento": Elements.GELO, "recarga": 3,
		"nome": "Nevasca Curta",
		"descricao": "O ar fecha de branco e o chão vira vidro sob os pés.",
		"custo_mp": 12.0, "alcance_min": 1, "alcance_max": 3,
		"forma": "losango", "tamanho": 1, "alvo": "tile", "tipo": "magico",
		"poder": 1.00, "condicao": "lentidao", "fx": "gelo",
		"cor": Color(0.66, 0.86, 0.98),
	},
	"Espirito Eolico": {
		"id": "rajada_cortante", "elemento": Elements.FISICO, "recarga": 3,
		"nome": "Rajada Cortante",
		"descricao": "O vento passa em linha e leva junto quem estava na frente.",
		"custo_mp": 12.0, "alcance_min": 1, "alcance_max": 3,
		"forma": "linha", "tamanho": 3, "alvo": "tile", "tipo": "magico",
		"poder": 1.00, "fx": "eco", "cor": Color(0.80, 0.94, 0.88),
	},
	"Espirito Telurico": {
		"id": "tremor_fundo", "elemento": Elements.TERRA, "recarga": 3,
		"nome": "Tremor Fundo",
		"descricao": "A laje sobe de uma vez e a guarda de quem estava em pé racha.",
		"custo_mp": 12.0, "alcance_min": 1, "alcance_max": 3,
		"forma": "losango", "tamanho": 1, "alvo": "tile", "tipo": "magico",
		"poder": 1.05, "condicao": "fragilidade", "fx": "terra",
		"cor": Color(0.72, 0.60, 0.44),
	},
}


## O LIVRO DE MAGIAS do bestiário: dano, cura e barreira.
##
## Até aqui, o inimigo que conjurava tinha um truque de família e pronto: o
## mágico batia de longe, o suporte costurava, e ninguém erguia proteção em
## ninguém. O grupo aprendia um encontro na primeira vez e repetia a mesma
## resposta para sempre, porque o bicho só sabia uma coisa.
##
## As três famílias de magia existem para o campo ter as três perguntas que o
## jogador já sabe fazer, virando pergunta do outro lado: QUEM ESTÁ FERIDO
## (cura), QUEM VAI SER ALVO (barreira) e ONDE TODOS ESTÃO JUNTOS (dano em
## área). A barreira é `tipo "apoio"` — nem vida, nem Ânima, só a guarda —,
## como as do elenco.
const MAGIAS := {
	"estouro_arcano": {
		"id": "estouro_arcano", "elemento": Elements.SOMBRA, "recarga": 3,
		"nome": "Estouro Arcano",
		"descricao": "A conjuração estoura no meio da formação, e não num alvo só.",
		"custo_mp": 14.0, "alcance_min": 2, "alcance_max": 4,
		"forma": "losango", "tamanho": 1, "alvo": "tile", "tipo": "magico",
		"poder": 1.05, "fx": "eco", "cor": Color(0.62, 0.54, 0.88),
	},
	"anteparo_de_bruma": {
		"id": "anteparo_de_bruma", "elemento": Elements.LUZ, "recarga": 3,
		"nome": "Anteparo de Bruma",
		"descricao": "A bruma fecha em volta de um dos seus, e o golpe seguinte entra raso.",
		"custo_mp": 12.0, "alcance_min": 1, "alcance_max": 3,
		"forma": "unico", "tamanho": 1, "alvo": "aliado", "tipo": "apoio",
		"poder": 0.0, "condicao": "guarda", "fx": "escudo",
		"cor": Color(0.78, 0.86, 0.94),
	},
	"sutura_rapida": {
		"id": "sutura_rapida", "elemento": Elements.LUZ, "recarga": 2,
		"nome": "Sutura Rápida",
		"descricao": "Fecha a ferida de um dos seus antes que ela custe o turno.",
		"custo_mp": 10.0, "alcance_min": 1, "alcance_max": 3,
		"forma": "unico", "tamanho": 1, "alvo": "aliado", "tipo": "cura",
		"poder": 0.90, "fx": "cura", "cor": Color(0.72, 0.95, 0.80),
	},
}

## Que magias cada papel leva, além do truque do papel e do sangue da família.
##
## O tanque ergue a barreira nos OUTROS (ele já fecha a própria guarda com a
## Postura de Parede), o mágico ganha o estouro em área, e o suporte passa a ter
## as duas metades do ofício: costura e protege.
## O CHEFE leva as três: ele é a batalha inteira, e uma batalha inteira tem as
## três perguntas. O mini-chefe leva só o estouro — ele é o tenente, não o ato
## final, e dar-lhe cura faria o encontro andar para trás.
const MAGIAS_DO_PAPEL := {
	"magico": ["estouro_arcano", "sutura_rapida"],
	"suporte": ["anteparo_de_bruma"],
	"tanque": ["anteparo_de_bruma"],
	"mini_chefe": ["estouro_arcano"],
	"chefe": ["estouro_arcano", "sutura_rapida", "anteparo_de_bruma"],
}


## UMA magia do livro, montada. Vale para quem pede pelo id — o degrau ELITE do
## bestiario (`Bestiario.MAGIA_DO_ELITE`) e o unico hoje.
static func magia(id: String) -> TacticalSkill:
	var d: Variant = MAGIAS.get(id, null)
	return null if d == null else TacticalSkill.criar(d)


## As magias deste papel, montadas.
static func magias_do_papel(papel: String) -> Array[TacticalSkill]:
	var saida: Array[TacticalSkill] = []
	for id: String in MAGIAS_DO_PAPEL.get(papel, []):
		var d: Variant = MAGIAS.get(id, null)
		if d != null:
			saida.append(TacticalSkill.criar(d))
	return saida


## A habilidade própria deste bicho, ou nulo se ele não tem uma.
static func do_inimigo(nome: String) -> TacticalSkill:
	var d: Variant = POR_INIMIGO.get(nome, null)
	if d == null:
		return null
	return TacticalSkill.criar(d)


static func da_familia(family: String) -> TacticalSkill:
	var d: Variant = POR_FAMILIA.get(family, null)
	if d == null:
		return null
	return TacticalSkill.criar(d)


## As duas habilidades da família, na ordem em que a ficha as mostra.
static func todas_da_familia(family: String) -> Array[TacticalSkill]:
	var saida: Array[TacticalSkill] = []
	var a := da_familia(family)
	if a != null:
		saida.append(a)
	var d: Variant = SEGUNDO.get(family, null)
	if d != null:
		saida.append(TacticalSkill.criar(d))
	return saida
